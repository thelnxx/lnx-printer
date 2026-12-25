#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="${PREFIX:-/usr/local}"
TARGET="${PREFIX}/bin/lnx-printer"

# Mode parameter:
#   default / "install" : Installs lnx-printer into ${PREFIX}/bin/lnx-printer (mode 0755).
#   "--uninstall"       : Removes ${PREFIX}/bin/lnx-printer.
MODE="${1:-install}"

case "$MODE" in
  install)
    if [[ ! -f "${SCRIPT_DIR}/lnx-printer" ]]; then
      echo "[FAIL] lnx-printer script not found in ${SCRIPT_DIR}" >&2
      exit 1
    fi
    sudo install -Dm755 "${SCRIPT_DIR}/lnx-printer" "${TARGET}"
    echo "[ OK ] Installed ${TARGET}"
    echo "[INFO] Run 'lnx-printer' to view info and supported models."
    ;;
  --uninstall)
    sudo rm -f "${TARGET}"
    echo "[ OK ] Removed ${TARGET}"
    ;;
  *)
    echo "Usage: ./install.sh [install|--uninstall]" >&2
    exit 1
    ;;
esac