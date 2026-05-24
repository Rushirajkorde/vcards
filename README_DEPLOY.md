Deployment checklist and CI/CD instructions

1) Local Docker quickstart

Install Docker Desktop and run:

```bash
docker-compose up -d --build
```

Then visit http://localhost and run migration/seed steps inside the `app` container:

```bash
docker-compose exec app php artisan migrate --force
docker-compose exec app php artisan storage:link
```

2) GitHub Actions -> Docker Hub

- Create Docker Hub account and repository.
- Add GitHub secrets: `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN` (Personal Access Token), and `DOCKERHUB_REPO` (e.g. `username/repo`).
- Push to `main` — Actions will build and push the image.

3) Deploy to your host

Option A — Render / DigitalOcean App Platform: point the service to the pushed Docker image `DOCKERHUB_REPO:latest` and configure environment variables from your `.env` and secrets (DB, mail, storage).

Option B — VPS: pull the image on your server and run with `docker-compose` or `docker run` and configure persistent volumes and environment.

4) Production checklist

- Set `APP_ENV=production` and `APP_DEBUG=false`.
- Generate app key: `php artisan key:generate`.
- Configure DB, Redis credentials and storage (S3 or remote disk).
- Run `php artisan migrate --force` and `php artisan config:cache`.
- Configure a cron job for `schedule:run` or run a scheduler container.
