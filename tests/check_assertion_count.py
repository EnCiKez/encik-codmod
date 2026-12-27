#!/usr/bin/env python3
"""Sprawdza, czy testy Pawn naprawdę wykonują tyle asercji, ile deklarują.

Zasady (stosowane po usunięciu komentarzy i zawartości literałów tekstowych):
- każde wywołanie Check(...) to asercja; definicja Check(bool:...) nią nie jest;
- dokładnie jedno `assert g_iPassed == N;` w pliku, na końcu main();
- N musi być równe liczbie wywołań Check();
- main() kończy się `return COD_TEST_COMPLETE;` i nie ma wcześniejszych `return`;
- brak `#if 0` (kod wyłączony ukrywałby asercje).

Tryb `--selftest` uruchamia mutacje i sprawdza, że każda z nich jest wykrywana.
Dzięki temu komentarz z Check() albo sentinel w komentarzu nie da fałszywego PASS.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEST_DIR = ROOT / "tests" / "logic"

SENTINEL = re.compile(r"\bassert\s+g_iPassed\s*==\s*(\d+)\s*;")
CHECK_CALL = re.compile(r"\bCheck\s*\(")
CHECK_DEFINITION = re.compile(r"\bCheck\s*\(\s*bool\s*:")
COMPLETE = re.compile(r"\breturn\s+COD_TEST_COMPLETE\s*;")
DISABLED = re.compile(r"^\s*#\s*if\s+(0|false)\b", re.M)


def strip_code(source):
    """Zostawia tylko kod: usuwa komentarze i zawartość literałów tekstowych."""
    out = []
    i, n = 0, len(source)
    while i < n:
        c = source[i]
        if source.startswith("//", i):
            end = source.find("\n", i)
            i = n if end == -1 else end
            continue
        if source.startswith("/*", i):
            end = source.find("*/", i + 2)
            i = n if end == -1 else end + 2
            out.append(" ")
            continue
        if c == '"':
            out.append('""')
            i += 1
            while i < n and source[i] != '"':
                i += 2 if source[i] == "\\" else 1
            i += 1
            continue
        if c == "'":
            out.append("''")
            i += 1
            while i < n and source[i] != "'":
                i += 2 if source[i] == "\\" else 1
            i += 1
            continue
        out.append(c)
        i += 1
    return "".join(out)


def main_body(code):
    """Zwraca treść main() (od nawiasu klamrowego do pasującego)."""
    match = re.search(r"\bmain\s*\(\s*\)\s*\{", code)
    if not match:
        return None
    depth, start = 0, match.end() - 1
    for index in range(start, len(code)):
        if code[index] == "{":
            depth += 1
        elif code[index] == "}":
            depth -= 1
            if depth == 0:
                return code[start + 1:index]
    return None


def check_source(source):
    """Zwraca listę błędów dla jednego pliku testu."""
    errors = []
    code = strip_code(source)

    if DISABLED.search(source):
        errors.append("wykryto #if 0 / #if false (kod wyłączony ukrywa asercje)")

    calls = len(CHECK_CALL.findall(code)) - len(CHECK_DEFINITION.findall(code))
    sentinels = SENTINEL.findall(code)
    if len(sentinels) != 1:
        errors.append(f"oczekiwano jednego sentinela `assert g_iPassed == N;` w kodzie, znaleziono {len(sentinels)}")
        return errors, calls

    declared = int(sentinels[0])
    if declared != calls:
        errors.append(f"sentinel N={declared}, a wywołań Check() jest {calls}")

    body = main_body(code)
    if body is None:
        errors.append("nie znaleziono main()")
        return errors, calls

    tail = r"\bassert\s+g_iPassed\s*==\s*" + str(declared) + r"\s*;\s*return\s+COD_TEST_COMPLETE\s*;\s*$"
    if not re.search(tail, body.rstrip()):
        errors.append("sentinel nie jest ostatnią instrukcją main() przed return COD_TEST_COMPLETE")

    if not COMPLETE.search(body):
        errors.append("brak `return COD_TEST_COMPLETE;` w main()")

    returns = re.findall(r"\breturn\b", body)
    if len(returns) != 1:
        errors.append(f"main() ma {len(returns)} instrukcji return; dozwolona jest tylko końcowa")

    return errors, calls


def check_files():
    files = sorted(TEST_DIR.glob("*.sma"))
    if not files:
        print("FAIL: brak plików testów w tests/logic", file=sys.stderr)
        return 1
    failed = False
    for path in files:
        errors, calls = check_source(path.read_text(encoding="utf-8"))
        if errors:
            failed = True
            for line in errors:
                print(f"FAIL {path.name}: {line}", file=sys.stderr)
        else:
            print(f"OK {path.name}: {calls} asercji")
    return 1 if failed else 0


GOOD = """
#define COD_TEST_COMPLETE 49374
Check(bool:condition, const name[])
{
    #pragma unused name
    assert condition;
}
main()
{
    Check(1 == 1, "a");
    Check(2 == 2, "b");
    assert g_iPassed == 2;
    return COD_TEST_COMPLETE;
}
"""


def selftest():
    cases = [
        ("poprawny plik", GOOD, None),
        ("Check w komentarzu nie liczy się", GOOD.replace('    Check(2 == 2, "b");', '    // Check(2 == 2, "b");'), "sentinel N=2, a wywołań Check() jest 1"),
        ("Check w literale nie liczy się", GOOD.replace('"b");', '"Check(3 == 3)");'), None),
        ("sentinel w komentarzu nie wystarcza", GOOD.replace("    assert g_iPassed == 2;", "    // assert g_iPassed == 2;"), "oczekiwano jednego sentinela"),
        ("brak Check przy sentinelu", GOOD.replace('    Check(2 == 2, "b");', ""), "sentinel N=2, a wywołań Check() jest 1"),
        ("Check w if jest liczony", GOOD.replace('    Check(2 == 2, "b");', '    if (true) Check(2 == 2, "b");'), None),
        ("#if 0 wykryte", GOOD.replace("main()", "#if 0\nmain()", 1) + "\n#endif\n", "#if 0"),
        ("wczesny return wykryty", GOOD.replace('    Check(1 == 1, "a");', '    if (false) return 0;\n    Check(1 == 1, "a");'), "instrukcji return"),
        ("brak znacznika ukończenia", GOOD.replace("    return COD_TEST_COMPLETE;", "    return 0;"), "brak `return COD_TEST_COMPLETE;`"),
        ("sentinel nie na końcu", GOOD.replace("    assert g_iPassed == 2;\n    return COD_TEST_COMPLETE;", "    assert g_iPassed == 2;\n    Check(3 == 3, \"c\");\n    return COD_TEST_COMPLETE;"), "sentinel N=2, a wywołań Check() jest 3"),
        ("brak sentinela", GOOD.replace("    assert g_iPassed == 2;\n", ""), "oczekiwano jednego sentinela"),
        ("nieprawidłowy N", GOOD.replace("== 2;", "== 3;"), "sentinel N=3"),
    ]
    failures = 0
    for label, source, expected in cases:
        errors, _ = check_source(source)
        if expected is None:
            ok = not errors
        else:
            ok = any(expected in e for e in errors)
        status = "OK  " if ok else "BAD "
        if not ok:
            failures += 1
        print(f"{status}{label}: {errors if errors else 'bez błędów'}")
    return 1 if failures else 0


if __name__ == "__main__":
    if "--selftest" in sys.argv:
        sys.exit(selftest())
    sys.exit(check_files())
