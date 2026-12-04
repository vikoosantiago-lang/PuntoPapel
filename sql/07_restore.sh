#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="$ROOT/config/mysql-backup.cnf"
DESTINO="puntopapel_prueba_restore"

command -v mysql >/dev/null 2>&1 || {
    echo "ERROR: mysql no está disponible en PATH."
    exit 1
}

[[ -f "$CONFIG" ]] || {
    echo "ERROR: falta config/mysql-backup.cnf."
    exit 1
}

# Elegir el respaldo más reciente.
shopt -s nullglob
ARCHIVOS=("$ROOT"/backups/puntopapel_*.sql)

if (( ${#ARCHIVOS[@]} == 0 )); then
    echo "ERROR: no hay respaldos disponibles."
    exit 1
fi

RESPALDO="${ARCHIVOS[0]}"

for archivo in "${ARCHIVOS[@]}"; do
    if [[ "$archivo" -nt "$RESPALDO" ]]; then
        RESPALDO="$archivo"
    fi
done

[[ -s "$RESPALDO" ]] || {
    echo "ERROR: el respaldo está vacío."
    exit 1
}

MYSQL=(mysql --defaults-extra-file="$CONFIG")

EXISTE="$("${MYSQL[@]}" --batch --skip-column-names \
    -e "SELECT COUNT(*) FROM information_schema.SCHEMATA
        WHERE SCHEMA_NAME = '$DESTINO';")"

if [[ "$EXISTE" != "0" ]]; then
    echo "ERROR: $DESTINO ya existe."
    echo "No se sobrescribió ninguna base."
    exit 1
fi

"${MYSQL[@]}" -e \
    "CREATE DATABASE \`$DESTINO\`
     CHARACTER SET utf8mb4
     COLLATE utf8mb4_0900_ai_ci;"

echo "Restaurando: $RESPALDO"
echo "Destino: $DESTINO"

if ! "${MYSQL[@]}" "$DESTINO" < "$RESPALDO"; then
    echo "ERROR: restauración incompleta."
    echo "Revisar la base de prueba antes de reintentar."
    exit 1
fi

"${MYSQL[@]}" "$DESTINO" -e \
    "SHOW TABLES;
     SELECT COUNT(*) AS ventas_restauradas FROM ventas;"

echo "Importación terminada."
echo "Revisar datos y definidores antes de utilizar las rutinas."