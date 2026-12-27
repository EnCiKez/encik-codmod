#!/usr/bin/env python3
"""Sprawdza, czy sentinel liczby asercji w testach Pawn zgadza się z liczbą wywołań Check().

Każdy plik tests/logic/*.sma używa Check(...) do asercji i na końcu deklaruje
`assert g_iPassed == N`. Jeśli ktoś doda Check() bez aktualizacji N (albo odwrotnie),
test przestaje być wiarygodny: licznik mógłby się nie zgadzać z tym, co naprawdę jest sprawdzane.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEST_DIR = ROOT / "tests" / "logic"

CALL = re.compile(r"^\s*Check\(", re.M)
DEFINITION = re.compile(r"^\s*Check\(bool:", re.M)
SENTINEL = re.compile(r"assert\s+g_iPassed\s*==\s*(\d+)\s*;")


def main():
    files = sorted(TEST_DIR.glob("*.sma"))
    if not files:
        print("FAIL: brak plików testów w tests/logic", file=sys.stderr)
        return 1

    errors = []
    for path in files:
        source = path.read_text(encoding="utf-8")
        # Definicja funkcji Check(bool:...) nie jest asercją.
        calls = len(CALL.findall(source)) - len(DEFINITION.findall(source))
        match = SENTINEL.findall(source)
        if len(match) != 1:
            errors.append(f"{path.name}: oczekiwano dokładnie jednego sentinela, znaleziono {len(match)}")
            continue
        declared = int(match[0])
        if declared != calls:
            errors.append(f"{path.name}: sentinel={declared}, wywołań Check()={calls}")
        else:
            print(f"OK {path.name}: {calls} asercji")

    if errors:
        for line in errors:
            print("FAIL " + line, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
