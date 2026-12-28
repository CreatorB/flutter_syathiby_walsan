#!/usr/bin/env bash
# Deploy web Walsan ke server Hestia.
#
# Pakai:
#   bash scripts/deploy.sh staging [--dry-run]
#   bash scripts/deploy.sh prod [--dry-run]
#
# Yang dilakukan:
# 1. Build web dengan flavor sesuai lingkungan (staging -> aplikasidev.syathiby.id,
#   prod -> walsan.syathiby.id).
# 2. Tempel stempel build ke version.json dan cache-buster di index.html.
# 3. Ganti nama file font ikon supaya cache browser tidak memakai font lama.
# 4. Unggah build ke server dan tukar folder web.
#
# Rahasia (sandi sudo VPS) dibaca dari folder secrets workspace, bukan dari repo ini.

set -euo pipefail

ENVIRONMENT="${1:-}"
DRY_RUN=0
for arg in "$@"; do
  case "$arg" in
    staging|prod) ENVIRONMENT="$arg" ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      sed -n '2,15p' "${BASH_SOURCE[0]}"
      exit 0
      ;;
    *)
      echo "Argumen tidak dikenal: $arg" >&2
      exit 2
      ;;
  esac
done

case "$ENVIRONMENT" in
  staging)
    DOMAIN="walsandev.syathiby.id"
    FLAVOR="staging"
    OUTPUT="build/web-staging"
    ;;
  prod)
    DOMAIN="walsan.syathiby.id"
    FLAVOR="prod"
    OUTPUT="build/web-prod"
    ;;
  *)
    echo "Lingkungan wajib: staging atau prod" >&2
    exit 2
    ;;
esac

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="$(cd "${APP_DIR}/../.." && pwd)"
DEPLOY_SCRIPT="${WORKSPACE}/work/scripts/deploy-web-hestia.sh"

if [ ! -f "${DEPLOY_SCRIPT}" ]; then
  echo "Skrip deploy workspace tidak ada: ${DEPLOY_SCRIPT}" >&2
  exit 2
fi

echo "== Rencana =="
echo "  build     : fvm flutter build web --release --base-href / --dart-define=FLAVOR=${FLAVOR} --output ${OUTPUT}"
echo "  stempel   : python -I tool/set_build_stamp.py ${OUTPUT}"
echo "  font ikon : python -I tool/versi_font_web.py ${OUTPUT}"
echo "  server    : ${DOMAIN} (folder web publik Hestia)"
echo "  repo artefak: ${WORKSPACE}/apps/flutterweb-walsan-syathiby (salin hasil build, lalu commit dan push)"

if [ "$DRY_RUN" -eq 1 ]; then
  echo "Dry-run: tidak ada yang dijalankan."
  exit 0
fi

cd "${APP_DIR}"

echo "== 1. Build =="
fvm flutter build web --release --base-href / --dart-define=FLAVOR="${FLAVOR}" --output "${OUTPUT}"

echo "== 2. Stempel build =="
python -I tool/set_build_stamp.py "${OUTPUT}"

echo "== 3. Versi font ikon =="
python -I tool/versi_font_web.py "${OUTPUT}"

echo "== 4. Deploy ke server =="
bash "${DEPLOY_SCRIPT}" "${DOMAIN}" "${OUTPUT}"

echo "== 5. Verifikasi =="
curl -s -o /dev/null -w "halaman: %{http_code}\n" "https://${DOMAIN}/"
curl -s "https://${DOMAIN}/version.json" | grep -o '"buildStamp":[^,]*'

echo "== 6. Repo artefak (manual) =="
echo "  Salin isi ${OUTPUT} ke ${WORKSPACE}/apps/flutterweb-walsan-syathiby, lalu commit dan push di repo itu."
echo "  Jangan ikut commit berkas .env yang berisi kunci asli."
