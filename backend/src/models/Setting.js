import mongoose from 'mongoose';

// Configuración editable desde administración (clave → valor)
const settingSchema = new mongoose.Schema({
  key: {
    type: String,
    required: true,
    unique: true
  },
  value: {
    type: mongoose.Schema.Types.Mixed
  }
}, {
  timestamps: true
});

export default mongoose.model('Setting', settingSchema);
