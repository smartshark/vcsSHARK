#!/bin/bash
set -euo pipefail

current=$(pwd)
rm -rf /tmp/vcsSHARK/
mkdir -p /tmp/vcsSHARK/
cp -R ../pyvcsshark /tmp/vcsSHARK/
cp ../setup.py /tmp/vcsSHARK/
cp ../vcsshark.py /tmp/vcsSHARK/
cp ../vcsSHARK.def /tmp/vcsSHARK/
cp * /tmp/vcsSHARK/
cd /tmp/vcsSHARK/

if [ -f "$current/vcsSHARK_plugin.tar" ]; then
    rm "$current/vcsSHARK_plugin.tar"
fi
tar -cvf "$current/vcsSHARK_plugin.tar" --exclude=*.tar --exclude=build_plugin.sh --exclude=*/tests --exclude=*/__pycache__ --exclude=*.pyc *
