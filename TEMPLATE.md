# TEMPLATE: Kimai 2.74 Time Tracking (MySQL)

## Services

| Service | Source | Public | Healthcheck | Volume | Restart |
|---|---|---|---|---|---|
| Kimai | repo `baranberkay96/kimai-railway`, root `/services/kimai` (`FROM kimai/kimai2:2.74.0@sha256:66538f22…`, pushed 2026-11-28) | 8001 | `/en/login`, 900 s | `/opt/kimai/var` | ALWAYS |
| MySQL | `mysql:8.4.13@sha256:8c233bad…`, buffer pool 256M | no | — | `/var/lib/mysql` | ON_FAILURE |

Generated: `ADMINPASS` (24), `APP_SECRET` (64 hex), MySQL passwords. No required inputs.

## Design

- `railway-start.sh` (root): seeds `/opt/kimai/var` from the image skeleton (`cp -an`), validates `ADMINMAIL`/`ADMINPASS` (8.29: bad mail → placeholder, short password → not applied, a random one is used if `admin` does not exist yet), then `exec /entrypoint.sh` (upstream: wait for DB → `kimai:install` → `kimai:user:create --ignore-existing admin … ROLE_SUPER_ADMIN` → `kimai:reload` → Apache). Admin exists before Apache serves (8.37).
- Password reset: `KIMAI_ADMIN_LOGIN_VERSION` bump → `kimai:user:password admin` as www-data after install.
- `APP_SECRET` set from a variable, so the upstream auto-secret file is not used.

## Improvements over market templates

- `E3MdZb` (79 deploys): `kimai2:apache` unpinned, MySQL 9 as root, no volume (invoices/plugins lost), `TRUSTED_HOSTS=nginx,localhost` and empty admin variables → no admin.
- `kimai`: unpinned, `RAILWAY_RUN_UID=0`, empty admin. `kimai-2`: closest (pinned 2.72.1, volume) but no password handling, no reset path.

## Resources

| Service | Idle RAM | Typical |
|---|---|---|
| Kimai | ~0.15 GB | 0.2–0.5 GB |
| MySQL | ~0.35 GB | 0.4–0.6 GB |

≈ $5–9/month + volumes. Each fits Trial 1 GB; Hobby recommended.

## Verification checklist

- `/en/login` 200; login `admin`/`ADMINPASS`; create customer/project/activity and a timesheet; it survives a redeploy.
- `ADMINPASS=abc` → SUCCESS with warning; old password works.

## Open questions

- No mail without SMTP (Pro). Kimai has no scheduled jobs that need a cron service.
