import mongoose from 'mongoose';

export const SAMPLE_LABELS = [
  'fresh_wound',
  'myiasis_suspect',
  'larvae_visible',
  'healed_scar',
  'healthy_skin',
  'lumpy_skin',
  'other'
];

export const BODY_REGIONS = [
  'navel',
  'ear',
  'head',
  'neck_back',
  'flank',
  'legs_hooves',
  'tail_genital',
  'udder',
  'full_body',
  'other'
];

const trainingSampleSchema = new mongoose.Schema({
  imageUrl: {
    type: String,
    required: true
  },
  label: {
    type: String,
    enum: SAMPLE_LABELS,
    required: true
  },
  bodyRegion: {
    type: String,
    enum: BODY_REGIONS,
    default: 'other'
  },
  notes: {
    type: String,
    maxlength: 500
  },
  source: {
    type: String,
    enum: ['image', 'video', 'scan'],
    required: true
  },
  // Escaneo de origen (cuando viene de un escaneo revisado)
  scan: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Scan'
  },
  // Segundo del video del que se extrajo el cuadro
  videoSecond: Number,
  uploadedBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  // Sincronización con el dataset de Roboflow (opcional)
  roboflow: {
    status: {
      type: String,
      enum: ['stored', 'uploaded', 'failed'],
      default: 'stored'
    },
    id: String,
    error: String
  }
}, {
  timestamps: true
});

trainingSampleSchema.index({ createdAt: -1 });
trainingSampleSchema.index({ scan: 1 });

export default mongoose.model('TrainingSample', trainingSampleSchema);
