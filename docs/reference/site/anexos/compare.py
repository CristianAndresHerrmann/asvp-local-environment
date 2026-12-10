"""Comprueba integridad local, etiquetas y repetición semántica."""
import hashlib
import json
import sys
from pathlib import Path

def load(path):
    return json.loads(Path(path).read_text(encoding="utf-8"))

def main():
    if len(sys.argv) != 3:
        sys.exit("Uso: python compare.py observado.json repeticion.json")
    root = Path(__file__).resolve().parent
    expected = load(root / "cases.json")
    ref, replay = map(load, sys.argv[1:])
    for report in (ref, replay):
        for name in ("run.py", "fixture.py", "verifier.py", "cases.json"):
            if hashlib.sha256((root / name).read_bytes()).hexdigest() != report["sha256"][name]:
                sys.exit("Insumo distinto: " + name)
        if len(report["rondas"]) != 5:
            sys.exit("Se esperaban cinco rondas")
        for rows in report["rondas"]:
            observed = [[r["caso"], r["variante"], r["criterio"], r["veredicto"]] for r in rows]
            if observed != expected or rows != ref["rondas"][0]:
                sys.exit("Diferencia de etiquetas u observaciones")
    print("Coinciden insumos, diez etiquetas y observaciones de las cinco rondas.")

if __name__ == "__main__":
    main()
