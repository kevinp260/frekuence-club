#!/usr/bin/env bash
set -Eeuo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${repository_root}"

environment_file="${FREKUENCE_PROD_ENV_FILE:-.env.prod}"

fail() {
  echo "Production deployment stopped: $*" >&2
  exit 1
}

for dependency in docker git curl sha256sum; do
  command -v "${dependency}" >/dev/null 2>&1 || fail "required command '${dependency}' is unavailable"
done

[[ -f "${environment_file}" ]] || fail "${environment_file} was not found; create it from .env.example and protect it with chmod 600"
environment_mode="$(stat -Lc '%a' "${environment_file}")"
[[ "${environment_mode}" =~ ^[0-7]{3,4}$ ]] || fail "could not verify permissions on ${environment_file}"
(( (8#${environment_mode} & 8#077) == 0 )) || fail "${environment_file} must not be readable or writable by group or other users; run chmod 600 ${environment_file}"

read_environment_value() {
  local key="$1"
  local line value

  if [[ -v "${key}" ]]; then
    printf '%s' "${!key}"
    return
  fi

  line="$(grep -E "^[[:space:]]*(export[[:space:]]+)?${key}=" "${environment_file}" | tail -n 1 || true)"
  [[ -n "${line}" ]] || return 0
  value="${line#*=}"
  value="${value%$'\r'}"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  if [[ "${value}" == \"*\" && "${value}" == *\" ]] ||
    [[ "${value}" == \'*\' && "${value}" == *\' ]]; then
    value="${value:1:${#value}-2}"
  fi
  printf '%s' "${value}"
}

require_exact_setting() {
  local key="$1"
  local expected="$2"
  local actual
  actual="$(read_environment_value "${key}")"
  [[ "${actual}" == "${expected}" ]] || fail "${key} must be ${expected} in ${environment_file}"
}

require_exact_setting DJANGO_ENVIRONMENT production
require_exact_setting DJANGO_DEBUG false
require_exact_setting DJANGO_SECURE_SSL_REDIRECT true
require_exact_setting DJANGO_SECURE_COOKIES true
require_exact_setting FREKUENCE_EVENT_API_ORIGIN http://backend:8000

gateway_port="$(read_environment_value FREKUENCE_GATEWAY_PORT)"
[[ "${gateway_port}" =~ ^[0-9]+$ ]] || fail "FREKUENCE_GATEWAY_PORT must be an explicit numeric port in ${environment_file}"
((gateway_port >= 1 && gateway_port <= 65535)) || fail "FREKUENCE_GATEWAY_PORT must be between 1 and 65535"

allowed_hosts="$(read_environment_value DJANGO_ALLOWED_HOSTS)"
public_host="${allowed_hosts%%,*}"
public_host="${public_host//[[:space:]]/}"
[[ -n "${public_host}" && "${public_host}" != "backend" && "${public_host}" != "localhost" && "${public_host}" != "127.0.0.1" ]] ||
  fail "DJANGO_ALLOWED_HOSTS must begin with the public hostname"
[[ "${public_host}" =~ ^[A-Za-z0-9.-]+$ ]] || fail "the first DJANGO_ALLOWED_HOSTS entry is not a valid public hostname"

csrf_origins="$(read_environment_value DJANGO_CSRF_TRUSTED_ORIGINS)"
csrf_origins="${csrf_origins//[[:space:]]/}"
[[ ",${csrf_origins}," == *,"https://${public_host}",* ]] ||
  fail "DJANGO_CSRF_TRUSTED_ORIGINS must include https://${public_host}"

secret_key="$(read_environment_value DJANGO_SECRET_KEY)"
[[ ${#secret_key} -ge 32 && "${secret_key}" != replace-* && "${secret_key}" != development-* ]] ||
  fail "DJANGO_SECRET_KEY is missing or still uses a documented development placeholder"

database_name="$(read_environment_value POSTGRES_DB)"
database_user="$(read_environment_value POSTGRES_USER)"
database_password="$(read_environment_value POSTGRES_PASSWORD)"
[[ -n "${database_name}" && "${database_name}" != "frekuence" ]] || fail "POSTGRES_DB must use a non-default production value"
[[ -n "${database_user}" && "${database_user}" != "frekuence" ]] || fail "POSTGRES_USER must use a non-default production value"
[[ -n "${database_password}" && "${database_password}" != replace-* && "${database_password}" != development-* ]] ||
  fail "POSTGRES_PASSWORD is missing or still uses a documented development placeholder"

backup_root="${FREKUENCE_BACKUP_DIR:-$(read_environment_value FREKUENCE_BACKUP_DIR)}"
[[ "${backup_root}" == /* && "${backup_root}" != "/" ]] ||
  fail "FREKUENCE_BACKUP_DIR must be an absolute private backup directory"
[[ "${backup_root}" != "/absolute/private/encrypted/frekuence-backups" ]] ||
  fail "FREKUENCE_BACKUP_DIR still uses the documented placeholder"
case "${backup_root}/" in
  "${repository_root}/"*) fail "FREKUENCE_BACKUP_DIR must be outside the Git worktree" ;;
  /tmp/*) fail "FREKUENCE_BACKUP_DIR must not use temporary storage" ;;
esac

if [[ -n "$(git status --porcelain)" ]]; then
  fail "the Git worktree is not clean; commit or remove local changes before deploying"
fi

release_tag="${FREKUENCE_RELEASE_TAG:-$(git rev-parse --verify HEAD)}"
[[ "${release_tag}" =~ ^[A-Za-z0-9_][A-Za-z0-9_.-]{0,127}$ ]] || fail "the release tag is not a valid immutable Docker tag"
[[ "${release_tag}" != "local" && "${release_tag}" != "latest" ]] || fail "production requires an immutable release tag"

export FREKUENCE_GATEWAY_TAG="${release_tag}"
export FREKUENCE_WEB_TAG="${release_tag}"
export FREKUENCE_BACKEND_TAG="${release_tag}"

compose=(docker compose --env-file "${environment_file}")

deployment_failed() {
  local status=$?
  trap - ERR
  echo "Production deployment failed for release ${release_tag}. Existing data and the new backup were not deleted." >&2
  "${compose[@]}" ps >&2 || true
  exit "${status}"
}
trap deployment_failed ERR

echo "Validating production Compose configuration for ${public_host} on loopback port ${gateway_port}..."
"${compose[@]}" config --quiet

echo "Building immutable application images tagged ${release_tag}..."
"${compose[@]}" build --pull gateway web backend
"${compose[@]}" run --rm --no-deps gateway nginx -t

echo "Starting PostgreSQL without exposing it on the host..."
"${compose[@]}" up -d --wait db

backup_timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
backup_directory="${backup_root%/}/${backup_timestamp}-${release_tag}"
umask 077
mkdir -p "${backup_root}"
mkdir "${backup_directory}"

echo "Creating matched database and media backup at ${backup_directory}..."
"${compose[@]}" exec -T db sh -ec \
  'pg_dump --username="$POSTGRES_USER" --dbname="$POSTGRES_DB" --format=custom' \
  >"${backup_directory}/frekuence.dump"
"${compose[@]}" run --rm --no-deps -T backend python -c \
  'import sys, tarfile; archive = tarfile.open(fileobj=sys.stdout.buffer, mode="w|gz"); archive.add("/vol/media", arcname="."); archive.close()' \
  >"${backup_directory}/frekuence-media.tar.gz"
(
  cd "${backup_directory}"
  sha256sum frekuence.dump frekuence-media.tar.gz >SHA256SUMS
)

echo "Reviewing and applying database migrations with the same backend image..."
"${compose[@]}" --profile tools run --rm backend-migrate python manage.py showmigrations --plan
"${compose[@]}" --profile tools run --rm backend-migrate

echo "Collecting Django static files as an explicit deployment job..."
"${compose[@]}" --profile tools run --rm backend-static

echo "Starting the release and waiting for all service health checks..."
"${compose[@]}" up -d --no-build --wait backend web gateway
"${compose[@]}" ps

echo "Verifying internal service health..."
"${compose[@]}" exec -T gateway wget -q -O - http://127.0.0.1:8080/healthz >/dev/null
"${compose[@]}" exec -T web node -e \
  "fetch('http://127.0.0.1:8080/about/').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"
"${compose[@]}" exec -T backend python -c \
  "import os, urllib.request; host=os.environ['DJANGO_ALLOWED_HOSTS'].split(',')[0].strip(); request=urllib.request.Request('http://127.0.0.1:8000/healthz/', headers={'Host':host, 'X-Forwarded-Proto':'https'}); urllib.request.urlopen(request, timeout=2)"
"${compose[@]}" exec -T db sh -ec 'pg_isready --username="$POSTGRES_USER" --dbname="$POSTGRES_DB"' >/dev/null

gateway_binding="$("${compose[@]}" port gateway 8080)"
[[ "${gateway_binding}" == "127.0.0.1:${gateway_port}" ]] ||
  fail "gateway binding is ${gateway_binding}; expected 127.0.0.1:${gateway_port}"

request_headers=(-H "Host: ${public_host}" -H 'X-Forwarded-Proto: https')
gateway_url="http://${gateway_binding}"

echo "Verifying representative public routes through the gateway..."
for route in / /en/ /events/ /sitemap.xml /api/v1/events/?locale=sq\&when=upcoming\&limit=6\&offset=0; do
  curl --fail --silent --show-error --output /dev/null "${request_headers[@]}" "${gateway_url}${route}"
done

not_found_status="$(curl --silent --show-error --output /dev/null --write-out '%{http_code}' \
  "${request_headers[@]}" "${gateway_url}/deployment-not-found-check/")"
[[ "${not_found_status}" == "404" ]] || fail "the real 404 check returned ${not_found_status}"

api_headers="$(curl --fail --silent --show-error --dump-header - --output /dev/null \
  "${request_headers[@]}" "${gateway_url}/api/v1/events/?locale=sq&when=upcoming&limit=1&offset=0")"
etag="$(printf '%s\n' "${api_headers}" | awk 'BEGIN { IGNORECASE=1 } /^ETag:/ { sub(/^[^:]*:[[:space:]]*/, ""); sub(/\r$/, ""); print; exit }')"
[[ -n "${etag}" ]] || fail "the public events API did not return an ETag"
conditional_status="$(curl --silent --show-error --output /dev/null --write-out '%{http_code}' \
  "${request_headers[@]}" -H "If-None-Match: ${etag}" \
  "${gateway_url}/api/v1/events/?locale=sq&when=upcoming&limit=1&offset=0")"
[[ "${conditional_status}" == "304" ]] || fail "the conditional API request returned ${conditional_status} instead of 304"

trap - ERR
echo "Production release ${release_tag} is healthy at ${gateway_binding}."
echo "Matched backup: ${backup_directory}"
echo "Host Nginx, public TLS, external monitoring, and an off-host encrypted copy remain operator responsibilities."
