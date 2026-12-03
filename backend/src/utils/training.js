import { spawn } from 'child_process';
import fs from 'fs/promises';
import os from 'os';
import path from 'path';
import axios from 'axios';
import ffmpegPath from 'ffmpeg-static';

const ROBOFLOW_API_KEY = process.env.ROBOFLOW_API_KEY;
// Proyecto de Roboflow donde se acumulan muestras; vacío = solo se guardan en nuestro sistema
const TRAINING_PROJECT = process.env.ROBOFLOW_TRAINING_PROJECT || '';

export const trainingProject = TRAINING_PROJECT || null;

/**
 * Extrae cuadros JPG de un video cada `everySeconds`, máximo `maxFrames`.
 * @param {string} videoPath
 * @returns {Promise<Array<{second: number, buffer: Buffer}>>}
 */
export async function extractVideoFrames(videoPath, { everySeconds = 2, maxFrames = 20 } = {}) {
  if (!ffmpegPath) {
    throw new Error('ffmpeg no está disponible en el servidor');
  }
  const dir = await fs.mkdtemp(path.join(os.tmpdir(), 'cg-frames-'));
  try {
    await new Promise((resolve, reject) => {
      const proc = spawn(ffmpegPath, [
        '-hide_banner', '-loglevel', 'error',
        '-i', videoPath,
        '-vf', `fps=1/${everySeconds},scale='min(1280,iw)':-2`,
        '-frames:v', String(maxFrames),
        '-q:v', '3',
        path.join(dir, 'f_%03d.jpg')
      ]);
      let stderr = '';
      proc.stderr.on('data', (d) => { stderr += d; });
      proc.on('error', reject);
      proc.on('close', (code) => {
        if (code === 0) resolve();
        else reject(new Error(`No se pudo leer el video: ${stderr.trim().slice(0, 200)}`));
      });
    });

    const files = (await fs.readdir(dir)).filter(f => f.endsWith('.jpg')).sort();
    return Promise.all(files.map(async (f, i) => ({
      second: i * everySeconds,
      buffer: await fs.readFile(path.join(dir, f))
    })));
  } finally {
    await fs.rm(dir, { recursive: true, force: true });
  }
}

/**
 * Sube una imagen al dataset de Roboflow (sin anotaciones: se etiquetan en Roboflow Annotate).
 * Si no hay proyecto configurado devuelve status 'stored'.
 */
export async function uploadToTrainingDataset(buffer, { name, label, bodyRegion }) {
  if (!TRAINING_PROJECT || !ROBOFLOW_API_KEY) {
    return { status: 'stored' };
  }
  try {
    const params = new URLSearchParams({
      api_key: ROBOFLOW_API_KEY,
      name,
      split: 'train',
      batch: 'cattleguard-admin'
    });
    params.append('tag', label);
    if (bodyRegion) params.append('tag', `region:${bodyRegion}`);

    const { data } = await axios.post(
      `https://api.roboflow.com/dataset/${TRAINING_PROJECT}/upload?${params}`,
      buffer.toString('base64'),
      { headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, maxBodyLength: Infinity }
    );
    return data?.id
      ? { status: 'uploaded', id: data.id }
      : { status: 'failed', error: JSON.stringify(data).slice(0, 200) };
  } catch (error) {
    return { status: 'failed', error: (error.response?.data?.error?.message || error.message).slice(0, 200) };
  }
}
