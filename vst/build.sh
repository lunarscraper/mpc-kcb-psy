#!/usr/bin/env bash
# Baut das Plugin mit den Tools aus open-mpc/mpc-vst-plugins (Docker + QEMU nötig).
# MPC_VST zeigt auf einen Checkout davon (in CI automatisch gesetzt).
# Samplegenaue Notenstarts liefert der Wrapper inzwischen selbst ("SAMPLE_ACCURATE": 1 in vst.json),
# der frühere Patch vst/wrap_fix.py ist damit überflüssig.
# Der Force-Look entsteht danach in vst/force_look.py ("skin_post" in vst.json, braucht Pillow; läuft im Generator-Container).
set -euo pipefail
cd "$(dirname "$0")/.."
: "${MPC_VST:=../mpc-vst-plugins}"
MPC_VST="$(cd "$MPC_VST" && pwd)"
bash "$MPC_VST/tools/build_port.sh" vst/vst.json
