# Render Deployment Checklist for vCards

## ✅ Completed Steps

### 1. Dockerfile Updated
**Status:** ✅ DONE
- Updated to include nginx + PHP-FPM in single container
- Added PostgreSQL support
- Configured to expose port 80
- Ready for Render deployment

### 2. render.yaml Updated  
**Status:** ✅ DONE
- GitHub username set to: `Rushirajkorde`
- Image registry configured: `ghcr.io/Rushirajkorde/vcards`
- Environment variables configured
- Secrets defined for sensitive data
- PostgreSQL database configuration included

### 3. GitHub Actions Workflow
**Status:** ✅ READY
- Workflow file: `.github/workflows/docker-image.yml`
- Automatically builds and pushes Docker image to GHCR on push to main
- Triggers on every push to the main branch

### 4. APP_KEY Generated
**Status:** ✅ READY
- Current APP_KEY: `base64:/VR7itPRMggN281EBagG3/F3YV+RaTb8u973wcwHc/U=`
- This will be used as a secret in Render

---

## 🔴 Next Steps (Requires User Action)

### STEP 1: Push Code to GitHub
```bash
cd "/Users/macbook/Downloads/vcards 5"
git push origin main
```
**Note:** You need to use your GitHub account with push access to this repository.
- SSH key: Generated at `~/.ssh/id_ed25519.pub` (may need to add to GitHub)
- Or: Use Personal Access Token with HTTPS

### STEP 2: Monitor GitHub Actions
1. Go to: https://github.com/Rushirajkorde/vcards/actions
2. Wait for "Build and Push Docker Image" workflow to complete (green checkmark)
3. Image will be pushed to: `ghcr.io/Rushirajkorde/vcards:latest`

### STEP 3: Create Render Account
1. Visit: https://render.com
2. Sign up with GitHub (recommended)
3. Grant Render access to your GitHub repositories

### STEP 4: Create Web Service on Render
1. Click: **New +** → **Web Service**
2. Select `vcards` repository
3. Fill in:
   - **Name:** `vcards-web`
   - **Runtime:** Docker
   - **Region:** Singapore (or closest to users)
   - **Plan:** Starter ($7/month) or Free
4. Click **Create Web Service**

### STEP 5: Set Docker Image
In Render Web Service **Settings**:
1. Under "Docker":
   - **Docker Registry:** GitHub Container Registry (GHCR)
   - **Image URL:** `ghcr.io/Rushirajkorde/vcards:latest`
   - **Build Command:** Leave blank
   - **Start Command:** Leave blank
2. Click **Save**

### STEP 6: Create PostgreSQL Database
1. In Render: **New +** → **PostgreSQL**
2. Fill in:
   - **Name:** `vcards-db`
   - **Database:** `vcards_prod`
   - **User:** `vcards_user`
   - **Region:** Same as Web Service
   - **Plan:** Free
3. Click **Create Database**
4. Copy the **Internal Database URL**

### STEP 7: Add Environment Variables to Web Service
In Render Web Service **Environment** tab, add:

| Key | Value / Source |
|-----|-----------------|
| APP_ENV | `production` |
| APP_DEBUG | `false` |
| APP_KEY | `base64:/VR7itPRMggN281EBagG3/F3YV+RaTb8u973wcwHc/U=` |
| APP_URL | `https://vcards-web.onrender.com` (update after domain is generated) |
| DB_CONNECTION | `pgsql` |
| DB_HOST | Extract from PostgreSQL Internal URL |
| DB_PORT | `5432` |
| DB_DATABASE | `vcards_prod` |
| DB_USERNAME | `vcards_user` |
| DB_PASSWORD | Extract from PostgreSQL Internal URL |
| CACHE_DRIVER | `database` or `redis` |
| SESSION_DRIVER | `database` or `redis` |
| QUEUE_CONNECTION | `database` or `sync` |

**How to extract DB values from PostgreSQL URL:**
```
Format: postgresql://user:password@host:port/database
Example: postgresql://vcards_user:mypass123@dpg-xxx.internal:5432/vcards_prod

Extract:
- DB_HOST: dpg-xxx.internal
- DB_PASSWORD: mypass123
```

### STEP 8: Run Database Migrations
1. In Render Web Service → **Shell** tab
2. Run:
   ```bash
   php artisan config:cache
   php artisan migrate --force
   php artisan storage:link
   ```

### STEP 9: Verify Deployment
1. Visit: `https://vcards-web.onrender.com`
2. Verify the app loads
3. Check logs for errors: Web Service → **Logs**

### STEP 10 (Optional): Add Custom Domain
1. Web Service → **Settings** → **Custom Domain**
2. Enter your domain: `yourdomain.com`
3. Update DNS with CNAME: `yourdomain.com` → `vcards-web.onrender.com`

---

## Files Modified

- ✅ `Dockerfile` - Updated for Render
- ✅ `deploy/render.yaml` - Updated with correct settings
- ✅ `.github/workflows/docker-image.yml` - Ready to use

## Ready to Deploy!

**Current Status:**
- ✅ Code changes committed locally
- ⏳ Waiting for: Git push to GitHub
- ⏳ Waiting for: GitHub Actions to build docker image
- ⏳ Waiting for: User to create Render account and services

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| "image not found" on Render | Wait for GitHub Actions to complete, then manually trigger Render rebuild |
| "database connection error" | Double-check DB_HOST, DB_PASSWORD match PostgreSQL service |
| "500 error" | Check logs in Render Shell and run `php artisan config:cache` |
| "Permission denied" on git push | Add SSH key to GitHub or use Personal Access Token |

