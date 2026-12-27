#!/usr/bin/env bash
# Kompiluje i WYKONUJE testy logiki z tests/logic/*.sma.
#
# Wymaga:
#   PAWNCC    - ścieżka do kompilatora pawncc (np. zbudowanego z compuphase/Pawn)
#   PAWN_SRC  - katalog źródeł compuphase/Pawn (amx/, linux/, include/)
#
# Każdy test jest kompilowany z -d2, bo asercje są usuwane przy niższym poziomie debugowania.
# Skrypt kończy się kodem 1, jeśli którykolwiek test się nie wykona poprawnie.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PAWNCC="${PAWNCC:?Ustaw PAWNCC na ścieżkę do pawncc}"
PAWN_SRC="${PAWN_SRC:?Ustaw PAWN_SRC na katalog źródeł compuphase/Pawn}"
BUILD="${RUNNER_TEMP:-/tmp}/cod-logic-tests"

rm -rf "$BUILD"
mkdir -p "$BUILD"

gcc -std=gnu17 -O1 -Wall -Wno-parentheses -Wno-unused-result -o "$BUILD/cod_test_runner" \
    "$ROOT/tests/runner/cod_test_runner.c" \
    "$PAWN_SRC/amx/amx.c" "$PAWN_SRC/amx/amxcore.c" \
    "$PAWN_SRC/amx/amxaux.c" "$PAWN_SRC/amx/amxfloat.c" \
    -I"$PAWN_SRC/amx" -I"$PAWN_SRC/linux" \
    -DPAWN_CELL_SIZE=32 -DAMX_NODYNALOAD -lm

python3 "$ROOT/tests/check_assertion_count.py" || exit 1

failed=0
shopt -s nullglob
tests=("$ROOT"/tests/logic/*.sma)
if [ "${#tests[@]}" -eq 0 ]; then
    echo "Brak testów w tests/logic" >&2
    exit 1
fi

for src in "${tests[@]}"; do
    name="$(basename "$src" .sma)"
    "$PAWNCC" "$src" -d2 -i"$ROOT/scripting/include" -i"$PAWN_SRC/include" -o"$BUILD/$name.amx"
    if "$BUILD/cod_test_runner" "$BUILD/$name.amx"; then
        echo "PASS $name"
    else
        echo "FAIL $name"
        failed=1
    fi
done

exit "$failed"
