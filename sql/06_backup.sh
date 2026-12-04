#!/usr/bin/env bash
set -Eeuo pipefail

# Ubicación del proyecto, independiente de la carpeta actual.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="$ROOT/config/mysql-backup.cnf"
DESTINO="$ROOT/backups"

if ! command -v mysqldump >/dev/null 2>&1; then
    echo "ERROR: mysqldump no está disponible en PATH."
    exit 1
fi

if [[ ! -f "$CONFIG" ]]; then
    echo "ERROR: falta config/mysql-backup.cnf."
    exit 1
fi

mkdir -p "$DESTINO"

FECHA="$(date +%Y%m%d_%H%M%S)"
TEMPORAL="$(mktemp "$DESTINO/.respaldo_XXXXXX")"
ARCHIVO="$DESTINO/puntopapel_${FECHA}_$(basename "$TEMPORAL").sql"

# Eliminar el archivo incompleto si ocurre un error.
trap 'rm -f -- "$TEMPORAL"' EXIT

mysqldump \
    --defaults-extra-file="$CONFIG" \
    --single-transaction \
    --routines \
    --triggers \
    --events \
    --no-tablespaces \
    --set-gtid-purged=OFF \
    --default-character-set=utf8mb4 \
    --result-file="$TEMPORAL" \
    puntopapel

if [[ ! -s "$TEMPORAL" ]]; then
    echo "ERROR: el respaldo está vacío."
    exit 1
fi

mv -- "$TEMPORAL" "$ARCHIVO"
trap - EXIT

echo "Respaldo creado correctamente:"
echo "$ARCHIVO"