import sharp from 'sharp';

// Calibrado con fotos reales del sistema: nítidas 1.8–2.8, desenfocadas 0.2–0.7
const MIN_SIDE = 300;
const MIN_SHARPNESS = 0.7;
const MIN_BRIGHTNESS = 40;
const MAX_BRIGHTNESS = 225;

/**
 * Revisa resolución, nitidez y exposición de una imagen.
 * @param {Buffer} buffer
 * @returns {Promise<{ok: boolean, issues: string[], width: number, height: number, sharpness: number, brightness: number} | null>}
 */
export async function checkImageQuality(buffer) {
  try {
    const { width = 0, height = 0 } = await sharp(buffer).metadata();
    const grey = await sharp(buffer)
      .rotate()
      .resize({ width: 640, height: 640, fit: 'inside', withoutEnlargement: true })
      .greyscale()
      .toBuffer();
    const { channels, sharpness } = await sharp(grey).stats();
    const brightness = channels[0].mean;

    const issues = [];
    if (Math.min(width, height) < MIN_SIDE) issues.push('low_resolution');
    if (sharpness < MIN_SHARPNESS) issues.push('blurry');
    if (brightness < MIN_BRIGHTNESS) issues.push('too_dark');
    if (brightness > MAX_BRIGHTNESS) issues.push('overexposed');

    return {
      ok: issues.length === 0,
      issues,
      width,
      height,
      sharpness: Number(sharpness.toFixed(2)),
      brightness: Math.round(brightness)
    };
  } catch (error) {
    console.error('Error en control de calidad de imagen:', error.message);
    return null;
  }
}
