import express from 'express';
import multer from 'multer';
import mongoose from 'mongoose';
import fs from 'fs/promises';
import os from 'os';
import axios from 'axios';
import Scan from '../models/Scan.js';
import Setting from '../models/Setting.js';
import TrainingSample, { SAMPLE_LABELS, BODY_REGIONS } from '../models/TrainingSample.js';
import User from '../models/User.js';
import { protect, requireAdmin, requireOwner, isOwner, OWNER_EMAIL } from '../middleware/auth.js';
import { uploadImage } from '../utils/cloudinary.js';
import { checkImageQuality } from '../utils/image_quality.js';
import { extractVideoFrames, uploadToTrainingDataset, trainingProject } from '../utils/training.js';
import { analyzeWithModel, LESION_MODEL_SETTING } from '../utils/roboflow.js';

const router = express.Router();
router.use(protect, requireAdmin);

const MAX_IMAGES = 20;
const MAX_VIDEO_FRAMES = 20;

const upload = multer({
  storage: multer.diskStorage({ destination: os.tmpdir() }),
  limits: { fileSize: 100 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    const mime = (file.mimetype || '').toLowerCase();
    const ok = file.fieldname === 'video'
      ? mime.startsWith('video/') || /\.(mp4|mov|m4v|webm|avi)$/i.test(file.originalname || '')
      : mime.startsWith('image/') || /\.(jpe?g|png|webp)$/i.test(file.originalname || '');
    cb(ok ? null : new Error('Tipo de archivo no permitido'), ok);
  }
});

function parseSampleMeta(body) {
  const label = body?.label;
  const bodyRegion = body?.bodyRegion || 'other';
  if (!SAMPLE_LABELS.includes(label)) {
    return { error: `label debe ser uno de: ${SAMPLE_LABELS.join(', ')}` };
  }
  if (!BODY_REGIONS.includes(bodyRegion)) {
    return { error: `bodyRegion debe ser uno de: ${BODY_REGIONS.join(', ')}` };
  }
  const notes = typeof body.notes === 'string' ? body.notes.trim().slice(0, 500) : undefined;
  return { label, bodyRegion, notes };
}

/** Guarda una imagen como muestra: Cloudinary + Roboflow (si está configurado) + MongoDB */
async function createSample(buffer, { label, bodyRegion, notes, source, scan, videoSecond, user }) {
  const imageUrl = await uploadImage(buffer, 'training');
  const name = `${label}_${Date.now()}.jpg`;
  const roboflow = await uploadToTrainingDataset(buffer, { name, label, bodyRegion });
  return TrainingSample.create({
    imageUrl,
    label,
    bodyRegion,
    notes,
    source,
    scan,
    videoSecond,
    uploadedBy: user,
    roboflow
  });
}

/**
 * GET /api/admin/overview
 * Resumen para el panel: muestras, revisiones y modelo activo
 */
router.get('/overview', async (req, res) => {
  try {
    const [total, byLabel, byStatus, reviews, sentScanIds, lesionSetting] = await Promise.all([
      TrainingSample.countDocuments(),
      TrainingSample.aggregate([{ $group: { _id: '$label', count: { $sum: 1 } } }]),
      TrainingSample.aggregate([{ $group: { _id: '$roboflow.status', count: { $sum: 1 } } }]),
      Scan.aggregate([
        { $match: { 'review.verdict': { $exists: true } } },
        { $group: { _id: '$review.verdict', count: { $sum: 1 } } }
      ]),
      TrainingSample.distinct('scan', { scan: { $ne: null } }),
      Setting.findOne({ key: LESION_MODEL_SETTING }).lean()
    ]);
    const reviewedTotal = reviews.reduce((a, r) => a + r.count, 0);
    const toObject = (arr) => Object.fromEntries(arr.map(x => [x._id || 'stored', x.count]));

    res.json({
      success: true,
      samples: { total, byLabel: toObject(byLabel), byStatus: toObject(byStatus) },
      reviews: { ...toObject(reviews), total: reviewedTotal, sentToTraining: sentScanIds.length },
      lesionModel: lesionSetting?.value || null,
      trainingProject,
      isOwner: isOwner(req.user),
      labels: SAMPLE_LABELS,
      regions: BODY_REGIONS
    });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Error al obtener resumen', error: error.message });
  }
});

/**
 * GET /api/admin/samples
 */
router.get('/samples', async (req, res) => {
  try {
    const limit = Math.min(parseInt(req.query.limit, 10) || 60, 200);
    const samples = await TrainingSample.find().sort({ createdAt: -1 }).limit(limit).lean();
    res.json({ success: true, count: samples.length, samples });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Error al obtener muestras', error: error.message });
  }
});

/**
 * GET /api/admin/samples/export
 * CSV con todas las muestras para entrenar en cualquier plataforma
 */
router.get('/samples/export', async (req, res) => {
  try {
    const samples = await TrainingSample.find().sort({ createdAt: 1 }).lean();
    const esc = (v) => `"${String(v ?? '').replace(/"/g, '""')}"`;
    const rows = [
      ['image_url', 'label', 'body_region', 'source', 'notes', 'created_at'].join(','),
      ...samples.map(s => [s.imageUrl, s.label, s.bodyRegion, s.source, s.notes, s.createdAt?.toISOString()].map(esc).join(','))
    ];
    res.setHeader('Content-Type', 'text/csv; charset=utf-8');
    res.setHeader('Content-Disposition', 'attachment; filename="cattleguard_training_samples.csv"');
    res.send(rows.join('\n'));
  } catch (error) {
    res.status(500).json({ success: false, message: 'Error al exportar', error: error.message });
  }
});

/**
 * POST /api/admin/samples
 * multipart: images (hasta 20) y/o video (1), label, bodyRegion, notes, everySeconds
 */
router.post('/samples', upload.fields([
  { name: 'images', maxCount: MAX_IMAGES },
  { name: 'video', maxCount: 1 }
]), async (req, res) => {
  const files = [...(req.files?.images || []), ...(req.files?.video || [])];
  try {
    const meta = parseSampleMeta(req.body);
    if (meta.error) {
      return res.status(400).json({ success: false, message: meta.error });
    }
    if (files.length === 0) {
      return res.status(400).json({ success: false, message: 'Envía imágenes (images) o un video (video)' });
    }

    const base = { ...meta, user: req.user._id };
    const created = [];
    const skipped = [];

    for (const file of req.files?.images || []) {
      const buffer = await fs.readFile(file.path);
      created.push(await createSample(buffer, { ...base, source: 'image' }));
    }

    const video = req.files?.video?.[0];
    if (video) {
      const everySeconds = Math.min(Math.max(parseFloat(req.body.everySeconds) || 2, 0.5), 30);
      const frames = await extractVideoFrames(video.path, { everySeconds, maxFrames: MAX_VIDEO_FRAMES });
      for (const frame of frames) {
        const quality = await checkImageQuality(frame.buffer);
        if (quality && !quality.ok) {
          skipped.push({ second: frame.second, issues: quality.issues });
          continue;
        }
        created.push(await createSample(frame.buffer, { ...base, source: 'video', videoSecond: frame.second }));
      }
    }

    res.status(201).json({ success: true, count: created.length, samples: created, skipped });
  } catch (error) {
    console.error('Error al subir muestras:', error.message);
    res.status(500).json({ success: false, message: 'Error al subir muestras', error: error.message });
  } finally {
    await Promise.all(files.map(f => fs.rm(f.path, { force: true })));
  }
});

/**
 * DELETE /api/admin/samples/:id
 */
router.delete('/samples/:id', async (req, res) => {
  try {
    if (!mongoose.Types.ObjectId.isValid(req.params.id)) {
      return res.status(400).json({ success: false, message: 'ID inválido' });
    }
    const deleted = await TrainingSample.findByIdAndDelete(req.params.id);
    if (!deleted) {
      return res.status(404).json({ success: false, message: 'Muestra no encontrada' });
    }
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Error al borrar muestra', error: error.message });
  }
});

/**
 * GET /api/admin/reviewed-scans
 * Escaneos con revisión veterinaria, indicando si ya se enviaron a entrenamiento
 */
router.get('/reviewed-scans', async (req, res) => {
  try {
    const scans = await Scan.find({ 'review.verdict': { $exists: true } })
      .sort({ 'review.reviewedAt': -1 })
      .limit(100)
      .select('images.rgb review aiResults.combined.classification aiResults.combined.summary.headline aiResults.combined.summary.statusLabel aiResults.combined.summary.message createdAt')
      .lean();
    const sent = new Set((await TrainingSample.distinct('scan', { scan: { $in: scans.map(s => s._id) } })).map(String));
    res.json({
      success: true,
      count: scans.length,
      scans: scans.map(s => ({ ...s, sentToTraining: sent.has(String(s._id)) }))
    });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Error al obtener escaneos revisados', error: error.message });
  }
});

/**
 * POST /api/admin/scans/:id/training
 * Body: { label, bodyRegion, notes? } — convierte un escaneo revisado en muestra de entrenamiento
 */
router.post('/scans/:id/training', async (req, res) => {
  try {
    if (!mongoose.Types.ObjectId.isValid(req.params.id)) {
      return res.status(400).json({ success: false, message: 'ID inválido' });
    }
    const meta = parseSampleMeta(req.body);
    if (meta.error) {
      return res.status(400).json({ success: false, message: meta.error });
    }
    const scan = await Scan.findById(req.params.id).lean();
    if (!scan?.images?.rgb) {
      return res.status(404).json({ success: false, message: 'Escaneo no encontrado' });
    }
    if (await TrainingSample.exists({ scan: scan._id })) {
      return res.status(409).json({ success: false, message: 'Este escaneo ya está en entrenamiento' });
    }

    const { data } = await axios.get(scan.images.rgb, { responseType: 'arraybuffer' });
    const sample = await createSample(Buffer.from(data), {
      ...meta,
      notes: meta.notes || scan.review?.notes,
      source: 'scan',
      scan: scan._id,
      user: req.user._id
    });
    res.status(201).json({ success: true, sample });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Error al enviar a entrenamiento', error: error.message });
  }
});

/**
 * PUT /api/admin/lesion-model
 * Body: { model: "proyecto/versión" } activa un modelo entrenado; { model: "" } vuelve al modelo por defecto
 */
router.put('/lesion-model', async (req, res) => {
  try {
    const model = String(req.body?.model || '').trim();

    if (model) {
      if (!/^[\w-]+\/\d+$/.test(model)) {
        return res.status(400).json({ success: false, message: 'Formato esperado: proyecto/versión (ej. cattleguard-nws/1)' });
      }
      // Probar el modelo con una imagen real antes de activarlo
      const probe = await Scan.findOne({ 'images.rgb': { $exists: true } }).sort({ createdAt: -1 }).select('images.rgb').lean()
        || await TrainingSample.findOne().sort({ createdAt: -1 }).select('imageUrl').lean();
      const probeUrl = probe?.images?.rgb || probe?.imageUrl;
      if (probeUrl) {
        try {
          await analyzeWithModel(probeUrl, `https://detect.roboflow.com/${model}`, 'probe');
        } catch (error) {
          return res.status(400).json({ success: false, message: `El modelo no respondió: ${error.message}` });
        }
      }
    }

    await Setting.findOneAndUpdate(
      { key: LESION_MODEL_SETTING },
      { value: model || null },
      { upsert: true }
    );
    res.json({ success: true, lesionModel: model || null });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Error al activar modelo', error: error.message });
  }
});

/**
 * GET /api/admin/admins (solo dueño)
 */
router.get('/admins', requireOwner, async (req, res) => {
  try {
    const admins = await User.find({ role: 'admin' }).select('name email createdAt').sort({ createdAt: 1 }).lean();
    res.json({
      success: true,
      admins: admins.map(a => ({ ...a, isOwner: a.email === OWNER_EMAIL }))
    });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Error al obtener administradores', error: error.message });
  }
});

/**
 * POST /api/admin/admins (solo dueño)
 * Body: { email } — el usuario debe estar registrado
 */
router.post('/admins', requireOwner, async (req, res) => {
  try {
    const email = String(req.body?.email || '').toLowerCase().trim();
    if (!email) {
      return res.status(400).json({ success: false, message: 'Falta el correo' });
    }
    const user = await User.findOneAndUpdate({ email }, { role: 'admin' }, { new: true }).select('name email');
    if (!user) {
      return res.status(404).json({ success: false, message: 'No existe un usuario con ese correo. Debe registrarse primero.' });
    }
    res.json({ success: true, admin: user });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Error al nombrar administrador', error: error.message });
  }
});

/**
 * DELETE /api/admin/admins/:id (solo dueño) — regresa el usuario a rol rancher
 */
router.delete('/admins/:id', requireOwner, async (req, res) => {
  try {
    if (!mongoose.Types.ObjectId.isValid(req.params.id)) {
      return res.status(400).json({ success: false, message: 'ID inválido' });
    }
    const user = await User.findById(req.params.id);
    if (!user || user.role !== 'admin') {
      return res.status(404).json({ success: false, message: 'Administrador no encontrado' });
    }
    if (user.email === OWNER_EMAIL) {
      return res.status(400).json({ success: false, message: 'No se puede quitar al dueño del sistema' });
    }
    user.role = 'rancher';
    await user.save();
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Error al quitar administrador', error: error.message });
  }
});

export default router;
