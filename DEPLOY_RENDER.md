# Deploy vCards to Render (Complete Guide)

## Step 1: Push Code to GitHub

```bash
git remote add origin https://github.com/YOUR_GITHUB_USERNAME/vcards.git
git branch -M main
git push -u origin main
```

Replace `YOUR_GITHUB_USERNAME` with your actual GitHub username.

---

## Step 2: Enable GitHub Container Registry (GHCR) Access

1. Go to your repo settings: `https://github.com/YOUR_USERNAME/vcards/settings/actions`
2. Under "Actions" → "General", allow GitHub Actions to write to packages.
3. Go to repo root, push code to trigger workflow:
   ```bash
   git add .
   git commit -m "Add deployment files"
   git push origin main
   ```
4. Watch Actions tab: https://github.com/YOUR_USERNAME/vcards/actions
   - Wait for "Build and Push Docker Image" to complete (green checkmark).

---

## Step 3: Create Render Account & Link GitHub

1. Go to https://render.com
2. Sign up with GitHub (recommended) or email.
3. Grant Render access to your GitHub repositories.

---

## Step 4: Create Web Service on Render

1. Click **New +** → **Web Service**
2. Select your `vcards` repository and connect it.
3. Fill in:
   - **Name:** `vcards-app`
   - **Runtime:** Docker
   - **Region:** Singapore (or closest to your users)
   - **Plan:** Free (or Starter for production)
4. Click **Create Web Service**

---

## Step 5: Add PostgreSQL Database

1. In Render dashboard, click **New +** → **PostgreSQL**
2. Fill in:
   - **Name:** `vcards-db`
   - **Database:** `vcards_prod`
   - **User:** `vcards_user`
   - **Region:** Same as Web Service
   - **Plan:** Free
3. Click **Create Database**
4. Copy the **Internal Database URL** (looks like `postgres://user:pass@...`). You'll need this in Step 7.

---

## Step 6: Set Web Service to Use GHCR Image

On your Render Web Service page:

1. Go to **Settings**
2. Under "Docker", change:
   - **Docker Registry:** GitHub Container Registry (GHCR)
   - **Image URL:** `ghcr.io/YOUR_GITHUB_USERNAME/vcards:latest`
   - **Build Command:** Leave blank (image is pre-built)
   - **Start Command:** Leave blank
3. Click **Save Changes**

---

## Step 7: Configure Environment Variables

On your Render Web Service page:

1. Go to **Environment** tab
2. Add these key-value pairs:

```
APP_ENV=production
APP_DEBUG=false
APP_KEY=base64:REPLACE_WITH_YOUR_KEY
APP_URL=https://codeviharapp.onrender.com
DB_CONNECTION=pgsql
DB_HOST=Replace_with_database_internal_hostname
DB_PORT=5432
DB_DATABASE=vcards_prod
DB_USERNAME=vcards_user
DB_PASSWORD=REPLACE_WITH_DB_PASSWORD
REDIS_HOST=127.0.0.1
MAIL_MAILER=log
MAIL_FROM_ADDRESS=hello@codeviharapp.com
```

**Where to get these values:**
- `APP_KEY`: Run locally: `php artisan key:generate` (copy the key after `base64:`)
- `DB_HOST`, `DB_PASSWORD`: From your PostgreSQL service page (Internal Database URL)
- `DB_PASSWORD`: Extract password from the PostgreSQL URL

3. Click **Save**

---

## Step 8: Run Database Migrations

1. On your Web Service, click the **"Shell"** tab (or "Console")
2. Run:
   ```bash
   php artisan migrate --force
   php artisan storage:link
   ```

---

## Step 9: Verify Deployment

1. Your app is live at: **https://vcards-app.onrender.com** (or your custom domain)
2. Go to the URL and verify the app loads.
3. Check logs: Web Service → **Logs** tab for any errors.

---

## Step 10 (Optional): Add Custom Domain

1. On Render Web Service → **Settings**
2. Under "Custom Domain", enter `codeviharapp.com`
3. Update your DNS provider (GoDaddy, Namecheap, etc.):
   - Add **CNAME record**: `codeviharapp.com` → `vcards-app.onrender.com`
4. Wait 5-30 min for DNS to propagate.

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| **"image not found"** | Make sure GitHub Actions workflow completed successfully; manually rebuild on Render. |
| **"database connection error"** | Double-check DB_HOST, DB_PASSWORD from PostgreSQL service page. |
| **"500 error on load"** | Check logs; likely config cache issue. Run `php artisan config:cache` in Shell. |
| **"storage permission denied"** | Run `php artisan storage:link` in Shell. |

---

## Live Link (after deployment)

```
https://codeviharapp.onrender.com
```

Or if you add a custom domain:

```
https://codeviharapp.com
```
