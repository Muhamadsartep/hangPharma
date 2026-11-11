# Hang Pharma — Production Deployment Guide (Linux VPS)

This guide walks through deploying the Hang Pharma full-stack application (Express 5 backend + React 19 Vite PWA) to a Linux VPS (Ubuntu 22.04 / 24.04 LTS) using PM2, PostgreSQL, and Cloudflare Tunnel.

---

## 1. VPS Prerequisites

Ensure your Linux VPS has the required runtime tools installed:

```bash
# 1. Update system packages
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl git build-essential

# 2. Install Node.js (v20 LTS or v22 LTS recommended)
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt install -y nodejs

# Verify versions
node -v   # Should be >= v20.0.0
npm -v

# 3. Install PM2 globally
sudo npm install -g pm2

# 4. Install & Configure PostgreSQL (if running locally on the VPS)
sudo apt install -y postgresql postgresql-contrib
sudo systemctl enable postgresql
sudo systemctl start postgresql

# Create database and user
sudo -u postgres psql -c "CREATE USER hang_user WITH PASSWORD 'YOUR_STRONG_PASSWORD';"
sudo -u postgres psql -c "CREATE DATABASE hang_pharma OWNER hang_user;"
sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE hang_pharma TO hang_user;"
```

---

## 2. Deploy Code to VPS

### Option A: Via Git (Recommended)
```bash
cd /var/www
sudo git clone <YOUR_GIT_REPO_URL> hang-pharma
sudo chown -R $USER:$USER /var/www/hang-pharma
cd /var/www/hang-pharma
```

### Option B: Via Rsync from Local Machine
From your development workstation:
```bash
rsync -avz --exclude 'node_modules' --exclude 'web/node_modules' --exclude '.git' --exclude 'dist' --exclude 'web/dist' --exclude '.env' ./ user@your-vps-ip:/var/www/hang-pharma/
```

---

## 3. Environment Variables Configuration

Copy `.env.example` to `.env` in the project root:

```bash
cd /var/www/hang-pharma
cp .env.example .env
nano .env
```

Ensure the following variables are configured:

```env
NODE_ENV=production
PORT=3005

# PostgreSQL connection string
DATABASE_URL="postgresql://hang_user:YOUR_STRONG_PASSWORD@localhost:5432/hang_pharma?schema=public"
DB_POOL_MAX=20

# Generate a strong 48+ char secret with: node -e "console.log(require('crypto').randomBytes(48).toString('base64url'))"
JWT_ACCESS_SECRET="GENERATE_AND_PASTE_YOUR_MINIMUM_48_CHAR_SECRET_HERE"

# Exact origin used by clients (Cloudflare Tunnel domain)
APP_ORIGIN="https://hang.gmc-kalar.com"

# 1 hop for reverse proxies / Cloudflare Tunnel
TRUST_PROXY_HOPS=1
```

---

## 4. Install Dependencies & Build

```bash
cd /var/www/hang-pharma

# 1. Install root dependencies (Express, Prisma, TypeScript)
npm install

# 2. Install web dependencies (Vite, React, Tailwind)
npm --prefix web install

# 3. Sync Database Schema
npx prisma db push
# or run formal migrations:
# npm run db:migrate

# 4. (Optional) Seed initial admin user if new database
# npm run db:seed

# 5. Build Backend (compiles TypeScript to dist/)
npm run build

# 6. Build Frontend PWA (compiles React to web/dist/)
npm --prefix web run build
```

The Express server serves static assets and handles client-side routing fallback directly from `web/dist/`.

---

## 5. Process Management with PM2

Start and daemonize the Hang Pharma backend using PM2:

```bash
cd /var/www/hang-pharma

# Start the application using ecosystem configuration
pm2 start ecosystem.config.js
# (or 'pm2 start ecosystem.config.cjs' depending on your PM2 version)

# Save PM2 process list to persist across server reboots
pm2 save

# Generate and configure systemd startup script
pm2 startup
# (Run the sudo env PATH... command that PM2 outputs)

# Verify process status and live logs
pm2 status
pm2 logs hang-pharma-api
```

### Useful PM2 Commands
- **Restart app**: `pm2 restart hang-pharma-api`
- **Reload with zero downtime**: `pm2 reload hang-pharma-api`
- **Stop app**: `pm2 stop hang-pharma-api`
- **View logs**: `pm2 logs hang-pharma-api --lines 100`

---

## 6. Cloudflare Tunnel Configuration

To map `https://hang.gmc-kalar.com` directly to `http://localhost:3005`:

1. Install Cloudflare Tunnel agent on the VPS:
   ```bash
   curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | sudo tee /usr/share/keyrings/cloudflare-main.gpg >/dev/null
   echo 'deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared jammy main' | sudo tee /etc/apt/sources.list.d/cloudflared.list
   sudo apt update && sudo apt install -y cloudflared
   ```
2. Log in and create the tunnel:
   ```bash
   cloudflared tunnel login
   cloudflared tunnel create hang-pharma
   ```
3. In `/etc/cloudflared/config.yml` (or via the Cloudflare Zero Trust Dashboard):
   ```yaml
   tunnel: <TUNNEL_UUID>
   credentials-file: /root/.cloudflared/<TUNNEL_UUID>.json

   ingress:
     - hostname: hang.gmc-kalar.com
       service: http://localhost:3005
     - service: http_status:404
   ```
4. Start and enable the tunnel service:
   ```bash
   sudo cloudflared service install
   sudo systemctl enable cloudflared
   sudo systemctl start cloudflared
   ```

---

## 7. Zero-Downtime Update Routine

Whenever you push code updates:

```bash
cd /var/www/hang-pharma

# 1. Pull latest changes
git pull origin main

# 2. Update dependencies
npm install
npm --prefix web install

# 3. Apply any database migrations
npx prisma db push

# 4. Rebuild backend & frontend
npm run build
npm --prefix web run build

# 5. Reload Node process gracefully
pm2 reload hang-pharma-api
```

