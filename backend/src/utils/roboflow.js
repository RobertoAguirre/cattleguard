import axios from 'axios';
import Setting from '../models/Setting.js';
import {
  getDiagnosisInfo,
  buildDiagnosticoGeneral,
  buildSummaryCopy,
  buildActionPlan,
  certaintyLevel,
  pickLang
} from './diagnosis_i18n.js';

const ROBOFLOW_API_KEY = process.env.ROBOFLOW_API_KEY;

if (!ROBOFLOW_API_KEY) {
  console.warn('⚠️  ROBOFLOW_API_KEY no está configurada');
}

// Modelo 1: cattle-diseases
// V1 API solo usa 2 segmentos: https://detect.roboflow.com/{project_id}/{version}
const MODEL1_PROJECT = process.env.ROBOFLOW_PROJECT || 'cattle-diseases';
const MODEL1_VERSION = process.env.ROBOFLOW_VERSION || '1';
const MODEL1_URL = `https://detect.roboflow.com/${MODEL1_PROJECT}/${MODEL1_VERSION}`;

// Modelo 2: cow-diseases
const MODEL2_PROJECT = process.env.ROBOFLOW_MODEL2_PROJECT || 'cow-diseases';
const MODEL2_VERSION = process.env.ROBOFLOW_MODEL2_VERSION || '1';
const MODEL2_URL = `https://detect.roboflow.com/${MODEL2_PROJECT}/${MODEL2_VERSION}`;

// Modelo 3: Wound Object Detection (heridas - Roboflow Universe)
const WOUND_PROJECT = process.env.ROBOFLOW_WOUND_PROJECT || 'wound-object-detection';
const WOUND_VERSION = process.env.ROBOFLOW_WOUND_VERSION || '1';
const WOUND_URL = `https://detect.roboflow.com/${WOUND_PROJECT}/${WOUND_VERSION}`;

// Modelo 4: detector general COCO, solo para verificar que hay una vaca en la foto
const CATTLE_MODEL = process.env.ROBOFLOW_CATTLE_MODEL || 'coco/3';
const CATTLE_URL = `https://detect.roboflow.com/${CATTLE_MODEL}`;

// El modelo de heridas por defecto está entrenado con heridas humanas: sus hallazgos nunca son "critical".
// Solo el modelo propio (activado desde administración) puede marcar crítico con CRITICAL_LESIONS.
export const THRESHOLDS = {
  diseaseMin: 0.5,
  diseaseCritical: 0.8,
  woundMin: 0.5,
  lesionCritical: 0.6,
  cattleMin: 0.4
};

export const LESION_MODEL_SETTING = 'lesionModel';
const NON_FINDING_LESIONS = ['healthy_skin', 'healed_scar'];
const CRITICAL_LESIONS = ['myiasis_suspect', 'larvae_visible'];

/** Modelo propio de lesiones activo ("proyecto/versión") o null para usar el de Universe */
async function activeLesionModel() {
  try {
    const setting = await Setting.findOne({ key: LESION_MODEL_SETTING }).lean();
    return setting?.value || null;
  } catch {
    return null;
  }
}

const HEALTHY_CLASSES = ['healthy', 'normal', 'sano', 'unlabeled'];
const isHealthyClass = (name) => HEALTHY_CLASSES.includes(String(name || '').toLowerCase());

const MODEL_VERSIONS = {
  disease1: `${MODEL1_PROJECT}/${MODEL1_VERSION}`,
  disease2: `${MODEL2_PROJECT}/${MODEL2_VERSION}`,
  wound: `${WOUND_PROJECT}/${WOUND_VERSION}`,
  cattle: CATTLE_MODEL
};

/**
 * Analiza una imagen con un modelo específico de Roboflow
 * @param {string} imageUrl - URL de la imagen a analizar
 * @param {string} modelUrl - URL del endpoint del modelo
 * @param {string} modelName - Nombre del modelo (para logging)
 * @returns {Promise<{detections: Array, confidence: number, classes: Array}>}
 */
export async function analyzeWithModel(imageUrl, modelUrl, modelName) {
  try {
    if (!ROBOFLOW_API_KEY) {
      throw new Error('ROBOFLOW_API_KEY no está configurada');
    }

    if (!imageUrl || typeof imageUrl !== 'string') {
      throw new Error('imageUrl debe ser una URL válida');
    }

    // Roboflow Hosted API espera la URL de la imagen como query param, no en el body
    const response = await axios.post(
      modelUrl,
      null,
      {
        params: {
          api_key: ROBOFLOW_API_KEY,
          image: imageUrl
        },
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded'
        }
      }
    );

    // La respuesta puede tener diferentes formatos según el modelo
    const data = response.data || {};
    
    // Intentar obtener predictions de diferentes formatos posibles
    let predictions = [];
    let topPrediction = null;
    
    if (Array.isArray(data.predictions)) {
      // Formato de detección de objetos: array de detecciones
      predictions = data.predictions;
    } else if (data.predictions && typeof data.predictions === 'object') {
      // Formato de clasificación: objeto { className: { confidence, class_id } }
      predictions = Object.entries(data.predictions).map(([className, pred]) => ({
        class: className,
        confidence: pred.confidence,
        class_id: pred.class_id
      }));
      
      // Obtener la clase con mayor confianza
      if (predictions.length > 0) {
        topPrediction = predictions.reduce((max, p) => 
          p.confidence > max.confidence ? p : max, predictions[0]);
      }
    }
    
    // Si hay predicted_classes, usarlo como referencia
    const predictedClasses = data.predicted_classes || [];

    // Calcular confianza: usar la del top prediction si es clasificación, o promedio si es detección
    let avgConfidence = 0;
    if (topPrediction) {
      avgConfidence = topPrediction.confidence;
    } else {
      const confidences = predictions.map(p => p.confidence).filter(c => typeof c === 'number');
      avgConfidence = confidences.length > 0
        ? confidences.reduce((a, b) => a + b, 0) / confidences.length
        : 0;
    }

    // Clases predichas: en clasificación solo cuentan las que Roboflow marca (o la ganadora)
    let classes;
    if (predictedClasses.length > 0) {
      classes = predictedClasses;
    } else if (topPrediction) {
      classes = [topPrediction.class];
    } else {
      classes = [...new Set(predictions.map(p => p.class).filter(Boolean))];
    }

    const imageWidth = data.image?.width ?? null;
    const imageHeight = data.image?.height ?? null;

    console.log(`Roboflow ${modelName}: ${predictions.length} predicciones, clases: ${classes.join(', ') || '—'}`);

    return {
      type: topPrediction ? 'classification' : 'detection',
      detections: predictions || [],
      confidence: avgConfidence,
      classes,
      imageWidth,
      imageHeight
    };
  } catch (error) {
    console.error(`Error en Roboflow API (${modelName}):`, error.response?.data || error.message);
    throw new Error(`Error al analizar imagen con ${modelName}: ${error.message}`);
  }
}

/**
 * Analiza una imagen con el modelo 1 (cattle-diseases)
 * @param {string} imageUrl - URL de la imagen a analizar
 * @returns {Promise<{detections: Array, confidence: number, classes: Array}>}
 */
export async function analyzeWithModel1(imageUrl) {
  return analyzeWithModel(imageUrl, MODEL1_URL, 'cattle-diseases');
}

/**
 * Analiza una imagen con el modelo 2 (cow-diseases)
 * @param {string} imageUrl - URL de la imagen a analizar
 * @returns {Promise<{detections: Array, confidence: number, classes: Array}>}
 */
export async function analyzeWithModel2(imageUrl) {
  return analyzeWithModel(imageUrl, MODEL2_URL, 'cow-diseases');
}

/**
 * Analiza una imagen con el modelo de heridas (Wound Object Detection)
 * @param {string} imageUrl - URL de la imagen a analizar
 * @returns {Promise<{detections: Array, confidence: number, classes: Array}>}
 */
export async function analyzeWithWoundModel(imageUrl) {
  return analyzeWithModel(imageUrl, WOUND_URL, 'wound-detection');
}

/**
 * Hallazgos de enfermedad de un modelo: en clasificación solo las clases predichas,
 * en detección todas las cajas; en ambos casos sin clases sanas y sobre el umbral.
 */
function diseaseFindings(result, modelName) {
  const candidates = result.type === 'classification'
    ? result.detections.filter(d => result.classes.includes(d.class))
    : result.detections;
  return candidates
    .filter(d => d.class && !isHealthyClass(d.class) && d.confidence >= THRESHOLDS.diseaseMin)
    .map(d => ({ name: d.class, confidence: d.confidence, model: modelName }));
}

/**
 * Analiza una imagen con los tres modelos (enfermedades + heridas) y combina resultados
 * @param {string} imageUrl - URL de la imagen a analizar
 * @param {{ lang?: string, imageQuality?: Object|null }} [options]
 * @returns {Promise<{model1: Object, model2: Object, wound: Object, combined: Object}>}
 */
export async function analyzeWithBothModels(imageUrl, options = {}) {
  const lang = pickLang(options.lang);
  const lesionModel = await activeLesionModel();
  try {
    // Analizar con los modelos en paralelo
    const [result1, result2, resultWound, resultCattle] = await Promise.allSettled([
      analyzeWithModel1(imageUrl),
      analyzeWithModel2(imageUrl),
      lesionModel
        ? analyzeWithModel(imageUrl, `https://detect.roboflow.com/${lesionModel}`, 'cattleguard-lesions')
        : analyzeWithWoundModel(imageUrl),
      analyzeWithModel(imageUrl, CATTLE_URL, 'cattle-check')
    ]);

    // Extraer resultados (o valores por defecto si falló)
    const model1Result = result1.status === 'fulfilled' 
      ? result1.value 
      : { detections: [], confidence: 0, classes: [] };
    
    const model2Result = result2.status === 'fulfilled'
      ? result2.value
      : { detections: [], confidence: 0, classes: [] };

    const woundResult = resultWound.status === 'fulfilled'
      ? resultWound.value
      : { detections: [], confidence: 0, classes: [] };

    const imageDimensions = (woundResult.imageWidth && woundResult.imageHeight)
      ? { width: woundResult.imageWidth, height: woundResult.imageHeight }
      : null;

    // Heridas detectadas (object detection: cada detección tiene class, confidence, x, y, width, height)
    const wounds = woundResult.detections
      .filter(d => d.confidence >= THRESHOLDS.woundMin && !NON_FINDING_LESIONS.includes(d.class))
      .map(d => ({
        class: d.class || 'wound',
        confidence: d.confidence,
        x: d.x,
        y: d.y,
        width: d.width,
        height: d.height
      }))
      .sort((a, b) => b.confidence - a.confidence);

    // Combinar resultados de enfermedades
    const allDetections = [...model1Result.detections, ...model2Result.detections];
    const allClasses = [...new Set([...model1Result.classes, ...model2Result.classes])];
    
    const diseases = [
      ...diseaseFindings(model1Result, 'cattle-diseases'),
      ...diseaseFindings(model2Result, 'cow-diseases')
    ];

    // Eliminar duplicados y mantener la mayor confianza
    const uniqueDiseases = {};
    diseases.forEach(disease => {
      if (!uniqueDiseases[disease.name] || uniqueDiseases[disease.name].confidence < disease.confidence) {
        uniqueDiseases[disease.name] = disease;
      }
    });
    
    const sortedDiseases = Object.values(uniqueDiseases)
      .sort((a, b) => b.confidence - a.confidence);

    const isHealthy = sortedDiseases.length === 0 && wounds.length === 0;

    const topConfidence = sortedDiseases[0]?.confidence || 0;
    const topWoundConfidence = wounds[0]?.confidence || 0;

    const isCriticalLesion = (w) => Boolean(lesionModel) &&
      CRITICAL_LESIONS.includes(w.class) && w.confidence >= THRESHOLDS.lesionCritical;
    const woundSeverity = (w) => isCriticalLesion(w) ? 'critical' : 'suspicious';

    // Clasificación final: crítico con enfermedad de alta confianza o larvas/miasis del modelo propio
    let classification = 'healthy';
    if (topConfidence >= THRESHOLDS.diseaseCritical || wounds.some(isCriticalLesion)) {
      classification = 'critical';
    } else if (!isHealthy) {
      classification = 'suspicious';
    }

    // Verificación de foto: calidad (si se recibió) + presencia de ganado
    const cattle = resultCattle.status === 'fulfilled'
      ? resultCattle.value.detections.filter(d => d.class === 'cow')
      : null;
    const cattleConfidence = cattle ? Math.max(0, ...cattle.map(d => d.confidence)) : null;
    const cattleDetected = cattle ? cattleConfidence >= THRESHOLDS.cattleMin : null;
    const imageQuality = options.imageQuality || null;
    const qualityIssues = [...(imageQuality?.issues || [])];
    if (cattleDetected === false) qualityIssues.push('no_cattle');
    const quality = {
      ok: qualityIssues.length === 0,
      issues: qualityIssues,
      cattleDetected,
      cattleConfidence,
      sharpness: imageQuality?.sharpness ?? null,
      brightness: imageQuality?.brightness ?? null
    };

    const combinedConfidence = isHealthy 
      ? model1Result.confidence 
      : Math.max(topConfidence, topWoundConfidence);

    // Resumen de indicadores para frontend (sin quitar detalle existente)
    const hasWounds = wounds.length > 0;
    const hasDiseases = sortedDiseases.length > 0;
    const { statusLabel, message, healthyDiagnosis } = buildSummaryCopy({
      classification,
      isHealthy,
      hasWounds,
      hasDiseases,
      wounds,
      sortedDiseases,
      lang
    });

    // Consenso entre modelos de enfermedades (mejora credibilidad / precisión percibida)
    const model1HasFindings = (model1Result.classes || []).some(c => !isHealthyClass(c));
    const model2HasFindings = (model2Result.classes || []).some(c => !isHealthyClass(c));
    const modelsAgree = model1HasFindings === model2HasFindings;

    const diseaseSeverity = (c) => c >= THRESHOLDS.diseaseCritical ? 'critical' : 'suspicious';

    const indicators = [];
    const diagnoses = [];

    wounds.forEach(w => {
      const info = getDiagnosisInfo(w.class, lang);
      const precisionPercent = Math.round(w.confidence * 100);
      indicators.push({
        type: 'wound',
        id: w.class,
        label: info.label,
        value: precisionPercent.toString() + '%',
        severity: woundSeverity(w),
        rawConfidence: w.confidence
      });
      diagnoses.push({
        type: 'wound',
        id: w.class,
        diagnosisLabel: info.label,
        precisionPercent,
        certainty: certaintyLevel(w.confidence),
        symptoms: info.symptoms,
        recommendation: info.recommendation,
        severity: woundSeverity(w)
      });
    });

    sortedDiseases.forEach(d => {
      const info = getDiagnosisInfo(d.name, lang);
      const precisionPercent = Math.round(d.confidence * 100);
      indicators.push({
        type: 'disease',
        id: d.name,
        label: info.label,
        value: precisionPercent.toString() + '%',
        severity: diseaseSeverity(d.confidence),
        rawConfidence: d.confidence
      });
      diagnoses.push({
        type: 'disease',
        id: d.name,
        diagnosisLabel: info.label,
        precisionPercent,
        certainty: certaintyLevel(d.confidence),
        symptoms: info.symptoms,
        recommendation: info.recommendation,
        severity: diseaseSeverity(d.confidence)
      });
    });

    if (indicators.length === 0 && isHealthy) {
      const precisionPercent = Math.round(combinedConfidence * 100);
      indicators.push({
        type: 'healthy',
        id: 'healthy',
        label: healthyDiagnosis.noFindingsLabel,
        value: precisionPercent.toString() + '%',
        severity: 'healthy',
        rawConfidence: combinedConfidence
      });
      diagnoses.push({
        type: 'healthy',
        id: 'healthy',
        diagnosisLabel: healthyDiagnosis.diagnosisLabel,
        precisionPercent,
        certainty: certaintyLevel(combinedConfidence),
        symptoms: healthyDiagnosis.symptoms,
        recommendation: healthyDiagnosis.recommendation,
        severity: 'healthy'
      });
    }

    const diagnosticoGeneral = buildDiagnosticoGeneral({
      classification,
      combinedConfidence,
      wounds,
      sortedDiseases,
      isHealthy,
      lang
    });

    const { headline, actions } = buildActionPlan({
      classification,
      hasWounds,
      hasDiseases,
      qualityIssues,
      lang
    });

    const summary = {
      status: classification,
      statusLabel,
      headline,
      actions,
      message,
      diagnosticoGeneral,
      hasWounds,
      woundsCount: wounds.length,
      hasDiseases,
      diseasesCount: sortedDiseases.length,
      topWound: wounds[0] ? { class: wounds[0].class, confidence: wounds[0].confidence } : null,
      topDiseases: sortedDiseases.slice(0, 3).map(d => ({ name: d.name, confidence: d.confidence })),
      indicators,
      diagnoses,
      confidencePercent: (combinedConfidence * 100).toFixed(0) + '%',
      modelsAgree
    };

    return {
      model1: model1Result,
      model2: model2Result,
      wound: woundResult,
      combined: {
        detections: allDetections,
        classification,
        confidence: combinedConfidence,
        predictedClasses: allClasses,
        diseases: sortedDiseases,
        wounds,
        woundsCount: wounds.length,
        imageDimensions,
        isHealthy,
        quality,
        modelVersions: {
          ...MODEL_VERSIONS,
          wound: lesionModel || MODEL_VERSIONS.wound,
          thresholds: THRESHOLDS
        },
        summary
      }
    };
  } catch (error) {
    console.error('Error al analizar con todos los modelos:', error);
    throw error;
  }
}

