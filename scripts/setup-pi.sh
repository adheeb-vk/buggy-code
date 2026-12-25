#!/usr/bin/env bash
# Recreate this project's Python environment after a fresh Pi OS install.
# Run from the repository root: bash scripts/setup-pi.sh --install-service

set -Eeuo pipefail

project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
install_service=false

if [[ "${1:-}" == "--install-service" ]]; then
    install_service=true
elif [[ $# -ne 0 ]]; then
    echo "Usage: bash scripts/setup-pi.sh [--install-service]" >&2
    exit 2
fi

command -v python3 >/dev/null || {
    echo "python3 is required. Install python3 and python3-venv, then retry." >&2
    exit 1
}

cd "$project_dir"
python3 -m venv venv
venv/bin/python -m pip install --upgrade pip
venv/bin/python -m pip install -r requirements.txt
mkdir -p data

if "$install_service"; then
    sudo install -m 644 deploy/buggy-assist.service /etc/systemd/system/buggy-assist.service
    sudo systemctl daemon-reload
    sudo systemctl enable buggy-assist
    echo "Service installed. Start it with: sudo systemctl start buggy-assist"
fi

echo "Setup complete. Test with: venv/bin/python main.py --mock --no-voice"
