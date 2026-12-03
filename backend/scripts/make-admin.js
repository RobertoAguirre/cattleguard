// Uso: node scripts/make-admin.js correo@dominio.com
// Asigna el rol admin a un usuario ya registrado.
import 'dotenv/config';
import mongoose from 'mongoose';
import User from '../src/models/User.js';

const email = (process.argv[2] || '').toLowerCase().trim();
if (!email) {
  console.error('Uso: node scripts/make-admin.js correo@dominio.com');
  process.exit(1);
}

await mongoose.connect(process.env.MONGODB_URI);
const user = await User.findOneAndUpdate({ email }, { role: 'admin' }, { new: true });
console.log(user ? `✅ ${user.email} ahora es admin` : `❌ No existe un usuario con ${email}. Regístralo primero en la app.`);
await mongoose.disconnect();
