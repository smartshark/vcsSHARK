#!/usr/bin/env bash
set -euo pipefail

PLUGIN_PATH="${1:?plugin_path is required}"
REPOSITORY_PATH="${2:?repository_path is required}"
PROJECT_NAME="${3:?project_name is required}"
LOG_LEVEL="${4:-}"
DB_HOSTNAME="${5:?db_hostname is required}"
DB_PORT="${6:?db_port is required}"
DB_DATABASE="${7:?db_database is required}"
DB_USER="${8:-}"
DB_PASSWORD="${9:-}"
DB_AUTH="${10:-}"
SSL_ENABLED="${11:-}"
CORES_PER_JOB="${12:-}"

NEW_UUID=$(cat /proc/sys/kernel/random/uuid)
SHM_REPO="/dev/shm/$NEW_UUID"
cp -R "$REPOSITORY_PATH" "$SHM_REPO"
trap 'rm -rf "$SHM_REPO"' EXIT

ARGS=(
    --project-name "$PROJECT_NAME"
    --db-hostname "$DB_HOSTNAME"
    --db-port "$DB_PORT"
    --db-database "$DB_DATABASE"
    --db-driver mongo
    --path "$SHM_REPO"
)

if [ -n "$LOG_LEVEL" ] && [ "$LOG_LEVEL" != "None" ]; then
    ARGS+=(--log-level "$LOG_LEVEL")
fi
if [ -n "$DB_USER" ] && [ "$DB_USER" != "None" ]; then
    ARGS+=(--db-user "$DB_USER")
fi
if [ -n "$DB_PASSWORD" ] && [ "$DB_PASSWORD" != "None" ]; then
    ARGS+=(--db-password "$DB_PASSWORD")
fi
if [ -n "$DB_AUTH" ] && [ "$DB_AUTH" != "None" ]; then
    ARGS+=(--db-authentication "$DB_AUTH")
fi
if [ -n "$SSL_ENABLED" ] && [ "$SSL_ENABLED" != "None" ]; then
    ARGS+=(--ssl)
fi
if [ -n "$CORES_PER_JOB" ] && [ "$CORES_PER_JOB" != "None" ]; then
    ARGS+=(--cores-per-job "$CORES_PER_JOB")
fi

APPTAINER_ARGS=(
    --no-home
    --bind "/shared/$USER:/shared/$USER"
    --bind "/dev/shm:/dev/shm"
)

if [ -n "${PYCOSHARK_DEV:-}" ]; then
    if [ ! -d "$PYCOSHARK_DEV" ]; then
        echo "ERROR: PYCOSHARK_DEV directory does not exist: $PYCOSHARK_DEV" >&2
        exit 1
    fi
    APPTAINER_ARGS+=(--bind "$PYCOSHARK_DEV:/pycoSHARK:ro" --env PYTHONPATH=/pycoSHARK)
fi

apptainer exec \
    "${APPTAINER_ARGS[@]}" \
    "$PLUGIN_PATH/vcsshark.sif" \
    python3 /vcsSHARK/vcsshark.py "${ARGS[@]}"
