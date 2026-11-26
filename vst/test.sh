#!/usr/bin/env bash
# Hosttest (x86, ASan/UBSan): der Standard-Porttest aus mpc-vst-plugins plus test/timing_test.c
# (Note mit deltaFrames D muss bei Frame D erklingen, prüft "SAMPLE_ACCURATE": 1 des Wrappers).
set -euo pipefail
cd "$(dirname "$0")/.."
: "${MPC_VST:=../mpc-vst-plugins}"
MPC_VST="$(cd "$MPC_VST" && pwd)"
bash "$MPC_VST/tools/test_port.sh" vst/vst.json
# test_port.sh hat vst/build/params.h geschrieben
CMD="gcc -fsanitize=address,undefined -g -O1 -std=gnu11 -D_DEFAULT_SOURCE -w -Ivst/build -Isrc -I/mvw \
src/kcb_engine.c src/mpc_adapter.c /mvw/vst2_wrap.c test/timing_test.c -lm -lpthread -ldl -o vst/build/timing_test \
&& ./vst/build/timing_test"
if command -v gcc >/dev/null; then
  bash -c "${CMD//\/mvw/$MPC_VST/wrapper}"
else
  docker run --rm -v "$PWD":/b -v "$MPC_VST/wrapper":/mvw:ro -w /b gcc:12 bash -c "$CMD"
fi
