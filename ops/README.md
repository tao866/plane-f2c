# Plane F2C Ops

This folder keeps the deployment and maintenance layer for the `tao866/plane-f2c` fork.
The source branch can stay small and rebase-friendly, while production runs the official
Plane release compose file plus a small override for custom UI images.

## Local maintenance

Initialize the production branch from the current stable Plane release:

```bash
ops/scripts/init-maintenance.sh v1.3.1
```

When Plane publishes a new stable release:

```bash
ops/scripts/sync-release.sh v1.3.2 v1.3.1
```

After resolving conflicts and verifying the build, merge the sync branch back into
`custom/prod`, then create a custom release tag:

```bash
ops/scripts/release-tag.sh tao-v1.3.2-1
git push origin custom/prod tao-v1.3.2-1
```

Pushing `custom/prod` or a `tao-v*` tag runs `.github/workflows/custom-ui-images.yml`.
The workflow publishes:

```text
ghcr.io/tao866/plane-f2c-frontend:<tag>
ghcr.io/tao866/plane-f2c-admin:<tag>
ghcr.io/tao866/plane-f2c-space:<tag>
```

## Server install

On the server, clone this repo or copy the `ops` folder, then run:

```bash
sudo ops/scripts/server-install.sh v1.3.1 /opt/plane-f2c
sudo editor /opt/plane-f2c/plane.env
```

Use long random values for `SECRET_KEY`, `LIVE_SERVER_SECRET_KEY`, database password,
RabbitMQ password, and MinIO credentials. If your GHCR packages are private, log in:

```bash
docker login ghcr.io -u tao866
```

Install Docker Compose v2 on production if possible. The scripts also fall back
to the legacy `docker-compose` command for older hosts.

Deploy:

```bash
sudo ops/scripts/deploy.sh /opt/plane-f2c
```

The default template makes Plane listen on `127.0.0.1:8080` through the Plane proxy.
Put Caddy, Nginx, or Traefik in front of it. A Caddy example is in
`ops/proxy/Caddyfile.example`.

## Backup

Run a backup before every upgrade:

```bash
sudo ops/scripts/backup.sh /opt/plane-f2c
```

Backups are written to `/opt/plane-f2c/backups/<timestamp>` and include a Postgres
SQL dump, key Docker volumes, compose files, and `plane.env`.

## Upgrade checklist

1. Run `ops/scripts/sync-release.sh <new-tag> <old-tag>` locally.
2. Resolve conflicts and verify the app.
3. Push `custom/prod` or a `tao-v*` tag and wait for GHCR images.
4. On the server, run `ops/scripts/backup.sh /opt/plane-f2c`.
5. Update `/opt/plane-f2c/plane.env`: `APP_RELEASE=<new-official-tag>` and
   `CUSTOM_RELEASE=<new-custom-tag>`.
6. Refresh the official compose file:
   `sudo ops/scripts/server-install.sh <new-official-tag> /opt/plane-f2c`.
7. Deploy with `sudo ops/scripts/deploy.sh /opt/plane-f2c`.
