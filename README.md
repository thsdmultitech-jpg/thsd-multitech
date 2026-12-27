# THSD Multitech

Site vitrine et espace d'administration pour **THSD Multitech** (Développement Web, Graphic Design, Maintenance Informatique, Formation, E-commerce, Réseau & Sécurité, Marketing Digital, UI/UX, Mobile, Hébergement & Cloud).

## Stack technique

- **Frontend** : React 19, Vite 8, Bootstrap 5, React Router 7, React Icons
- **Backend** : Node.js, Express 5, Sequelize + MySQL, JWT, bcryptjs
- **Notifications** : Nodemailer (Gmail) et API SMS Orange (optionnel)
- **Déploiement** : Vercel (frontend statique + fonction serverless `api/index.js`)

## Structure

```
api/index.js            Point d'entrée serverless Vercel
client/                 Application React (Vite)
server/                 API Express + modèles Sequelize + seed
server/data.json        Jeu de données de secours utilisé sur Vercel
.env.example            Variables d'environnement
start.ps1               Démarrage local Windows (MySQL + API + Vite)
vercel.json             Rewrite SPA + /api/*
```

## Démarrage local

Prérequis : Node.js 20+ et MySQL 8 (ou `DATABASE_URL`).

```powershell
Copy-Item .env.example .env
npm run install:all
npm run dev
```

Ou sur Windows : `.\start.ps1` (installe les dépendances manquantes et démarre MySQL, l'API et Vite).

- Frontend : http://localhost:5174
- API : http://localhost:5000/api/health
- Login admin : http://localhost:5174/login

En développement, si `ADMIN_EMAIL` / `ADMIN_PASSWORD` ne sont pas définis, les identifiants par défaut sont `admin@thsd-multitech.com` / `admin123`. **En production (`NODE_ENV=production` ou `VERCEL`), `JWT_SECRET` et `ADMIN_PASSWORD` sont obligatoires.**

## Variables d'environnement

Voir `.env.example` : `PORT`, `JWT_SECRET`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`, `DB_*` ou `DATABASE_URL`, `EMAIL_*`, `ORANGE_*`, `SMS_TO`, `VITE_API_URL` (laisser vide si l'API est servie sur la même origine).

## Scripts

| Commande | Description |
| --- | --- |
| `npm run install:all` | Installe les dépendances de `server` et `client` |
| `npm run dev` | Lance l'API et Vite en parallèle |
| `npm run start` | Lance uniquement l'API |
| `npm run build` | Installe les dépendances du client et génère `client/dist` |
| `npm --prefix client run lint` | Vérifie le code React avec ESLint |
| `npm --prefix server run seed` | Crée l'admin et les 10 services dans MySQL |

## API

- `POST /api/auth/login`, `GET /api/auth/me`
- `GET /api/services`, `POST /api/services`, `PUT /api/services/:id`, `DELETE /api/services/:id`
- `GET /api/messages`, `POST /api/messages`, `PUT /api/messages/:id/read`, `DELETE /api/messages/:id`
- `GET /api/subscribers`, `POST /api/subscribers`, `DELETE /api/subscribers/:id`
- `GET /api/health`

Sauf `GET /api/services`, `POST /api/messages` et `POST /api/subscribers`, les routes nécessitent `Authorization: Bearer <token>`.

## Déploiement Vercel

1. Importer ce dépôt dans Vercel (build command `npm run build`, output `client/dist` détectés depuis `vercel.json`).
2. Définir les variables d'environnement de production : `NODE_ENV=production`, `JWT_SECRET`, `ADMIN_PASSWORD`, `EMAIL_USER`, `EMAIL_PASS` (et `EMAIL_TO` si besoin).
3. Sur Vercel sans `DATABASE_URL`, `server/models/index.js` utilise `server/store.js` (stockage en mémoire initialisé depuis `server/data.json`, non persistant entre les invocations). Pour une persistance durable, définir `DATABASE_URL` vers une base MySQL externe : Sequelize prend alors le relais automatiquement.

### Déploiement automatique depuis GitHub

Les variables de dépôt `VERCEL_ORG_ID` et `VERCEL_PROJECT_ID` sont déjà configurées. Pour activer `.github/workflows/deploy.yml` (déploiement à chaque push sur `main`), créer un **Project Access Token** Vercel limité au projet `thsd-multitech` (https://vercel.com/account/tokens) puis l'ajouter comme secret `VERCEL_TOKEN` dans **GitHub → Settings → Secrets and variables → Actions**.
