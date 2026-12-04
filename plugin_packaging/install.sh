#!/usr/bin/env bash
set -euo pipefail

PLUGIN_PATH="${1:?plugin_path is required}"
cd "$PLUGIN_PATH"

export APPTAINER_CONFIGDIR="/shared/$USER/.apptainer"
export APPTAINER_TMPDIR="/local/$USER/apptainer_tmp"
export APPTAINER_CACHEDIR="/local/$USER/apptainer_cache"
mkdir -p "$APPTAINER_CONFIGDIR" "$APPTAINER_TMPDIR" "$APPTAINER_CACHEDIR"

VCSSHARK_SIF="$PLUGIN_PATH/vcsshark.sif"
apptainer build --force "$VCSSHARK_SIF" "$PLUGIN_PATH/vcsSHARK.def"
