// Uso: node scripts/make-admin.js
// Asigna el rol admin al dueño del sistema (OWNER_EMAIL), que debe estar registrado.
// Los demás administradores los nombra el dueño desde la app.
import 'dotenv/config';
import mongoose from 'mongoose';
import User from '../src/models/User.js';
import { OWNER_EMAIL } from '../src/middleware/auth.js';

await mongoose.connect(process.env.MONGODB_URI);
const user = await User.findOneAndUpdate({ email: OWNER_EMAIL }, { role: 'admin' }, { new: true });
console.log(user ? `✅ ${user.email} ahora es admin (dueño)` : `❌ No existe un usuario con ${OWNER_EMAIL}. Regístralo primero en la app.`);
await mongoose.disconnect();
