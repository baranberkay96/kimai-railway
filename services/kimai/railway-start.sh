#!/bin/bash
# Railway start script for Kimai (runs as root, then hands over to /entrypoint.sh).
set -u
log() { echo "railway-start: $*"; }
VAR=/opt/kimai/var
STATE=$VAR/data/.railway

# Railway mounts an empty volume over /opt/kimai/var: seed it (never overwrite data).
rm -rf "$VAR/lost+found"
cp -an /opt/railway-var-skeleton/. "$VAR/"
mkdir -p "$VAR/data" "$VAR/log" "$VAR/cache" "$VAR/plugins" "$STATE"
chown -R www-data:www-data "$VAR"
chmod 0700 "$STATE"

# Admin e-mail: an invalid value falls back to a placeholder (STANDARD 8.29).
if [[ ! "${ADMINMAIL:-}" =~ ^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$ ]]; then
  log "ADMINMAIL is not an e-mail address, using admin@example.com"
  export ADMINMAIL=admin@example.com
fi

# Admin password: Kimai needs 8+ characters. Invalid -> not applied; a fresh
# install then gets a random password nobody knows (fail closed, deploy succeeds).
pw="${ADMINPASS:-}"
if (( ${#pw} < 8 || ${#pw} > 4096 )); then
  log "WARNING: ADMINPASS must have at least 8 characters; it was not applied."
  log "Set a valid ADMINPASS and raise KIMAI_ADMIN_LOGIN_VERSION by 1 to apply it."
  pw=""
fi
version="${KIMAI_ADMIN_LOGIN_VERSION:-1}"
if [[ -z "$pw" ]]; then
  # Only used if 'admin' does not exist yet (the entrypoint passes --ignore-existing).
  export ADMINPASS=$(head -c 48 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 32)
else
  export ADMINPASS="$pw"
  if [[ -f "$STATE/admin-version" && "$(cat "$STATE/admin-version")" != "$version" ]]; then
    printf '%s' "$pw" > "$STATE/admin-password"; chmod 0600 "$STATE/admin-password"
  elif [[ ! -f "$STATE/admin-version" ]]; then
    echo "$version" > "$STATE/admin-version"
  fi
fi
unset pw
rm -f "$VAR/installed"   # written again by the entrypoint once Kimai is installed/updated

# Apply a pending password reset once the console works (after kimai:install).
(
  [[ -f "$STATE/admin-password" ]] || exit 0
  for _ in $(seq 1 120); do
    [[ -f "$VAR/installed" ]] && break
    sleep 5
  done
  sleep 5
  if setpriv --reuid=www-data --regid=www-data --init-groups /opt/kimai/bin/console kimai:user:password admin "$(cat "$STATE/admin-password")" >/dev/null 2>&1; then
    echo "$version" > "$STATE/admin-version"
    log "admin password re-applied (login version $version)"
  else
    log "could not re-apply the admin password"
  fi
  rm -f "$STATE/admin-password"
) &

exec /entrypoint.sh
