#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
VENV_DIR="$ROOT_DIR/.venv"
REQ_FILE="$ROOT_DIR/requirements.txt"

echo "[setup-ai-env] Preparing Python environment"

if ! command -v python3 >/dev/null 2>&1; then
	echo "[setup-ai-env] python3 is not installed. Skipping AI environment setup."
	exit 0
fi

if [ ! -d "$VENV_DIR" ]; then
	python3 -m venv "$VENV_DIR"
	echo "[setup-ai-env] Created virtual environment: $VENV_DIR"
fi

"$VENV_DIR/bin/python" -m pip install --upgrade pip >/dev/null

if [ -s "$REQ_FILE" ]; then
	"$VENV_DIR/bin/pip" install -r "$REQ_FILE"
	echo "[setup-ai-env] Installed requirements from $REQ_FILE"
else
	echo "[setup-ai-env] requirements.txt is empty, nothing to install"
fi
