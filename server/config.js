const path = require('path');
require('dotenv').config({ path: path.resolve(__dirname, '../.env') });
require('dotenv').config();

const isProduction = process.env.NODE_ENV === 'production' || Boolean(process.env.VERCEL);

const JWT_SECRET = process.env.JWT_SECRET || (isProduction ? null : 'thsd-multitech-dev-secret-change-me');
if (!JWT_SECRET) {
  throw new Error('JWT_SECRET doit être défini dans les variables d\'environnement');
}

const ADMIN_EMAIL = (process.env.ADMIN_EMAIL || 'admin@thsd-multitech.com').toLowerCase().trim();
const ADMIN_PASSWORD = process.env.ADMIN_PASSWORD || (isProduction ? null : 'admin123');
if (!ADMIN_PASSWORD) {
  throw new Error('ADMIN_PASSWORD doit être défini dans les variables d\'environnement');
}

module.exports = { isProduction, JWT_SECRET, ADMIN_EMAIL, ADMIN_PASSWORD };
