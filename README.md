# Deploy and Host Kimai with Railway

Kimai is an open-source time tracker for freelancers and teams: timesheets, customers, projects, activities, budgets, reports and invoices. This community template runs Kimai 2.74 with MySQL 8.4, creates the `admin` account from generated variables and keeps all uploads and settings on a persistent volume.

## About Hosting Kimai

Kimai is a Symfony (PHP) application served by Apache. It stores all timesheet data in MySQL or MariaDB and keeps its cache, logs, invoice templates, plugins and generated files under `var/`. This template builds on the official Kimai image, pinned by digest. A small start script seeds the `var/` volume, checks the admin variables and then hands over to Kimai's own entrypoint, which waits for MySQL, runs the installer/migrations and creates the super-admin before Apache starts. Public self-registration is off by default in Kimai, so nobody else can sign up.

## Common Use Cases

- Freelancers tracking billable hours per customer and project and exporting invoices
- Agencies and small companies recording team timesheets with approval and budgets
- Replacing Toggl Track, Harvest or Clockify with a self-hosted tool
- Time reporting via the REST API or the Kimai mobile/desktop apps

## Dependencies for Kimai Hosting

- MySQL 8.4 (Railway service with a volume)
- A Railway volume for `/opt/kimai/var`

### Deployment Dependencies

- Kimai: https://www.kimai.org
- Source code: https://github.com/kimai/kimai
- Docker documentation: https://www.kimai.org/documentation/docker.html
- Configuration: https://www.kimai.org/documentation/configurations.html

### Implementation Details

| Service | What it does |
|---|---|
| Kimai | Apache + PHP on port 8001, healthcheck `/en/login`, volume `/opt/kimai/var` |
| MySQL | Timesheets, users, customers, projects |

**First login:** open the public URL and sign in with the user name `admin` and the password in the Kimai service variable `ADMINPASS`. Create your customers, projects and activities, then add users under System > Users.

**Password reset:** set a new `ADMINPASS` (8+ characters), raise `KIMAI_ADMIN_LOGIN_VERSION` by 1 and redeploy. An invalid value never fails the deploy; it is ignored with a warning in the logs.

**E-mail:** off by default (`MAILER_URL=null://null`). Password-reset mails need an SMTP DSN; outbound SMTP on Railway requires the Pro plan.

**Plugins:** copy plugin folders to `/opt/kimai/var/plugins` on the volume and redeploy; the start runs `kimai:reload`.

**Upgrades:** the version is pinned in `services/kimai/Dockerfile` (tag and digest). Change both and redeploy; Kimai migrates the database at start. Back up MySQL first.

**Scaling:** one replica (the volume holds files and sessions).

### Why Deploy Kimai on Railway?

Railway runs Kimai and MySQL in one private project with automatic HTTPS, generated secrets and persistent volumes. You get a ready time tracker in a few minutes, pay only for what it uses and can upgrade by changing one line.
