"""Una corrida completa en cinco procesos coordinadores. Solo Python estándar."""
import hashlib
import json
import platform
import statistics
import subprocess
import sys
import time
from pathlib import Path
from verifier import evaluate

ROOT = Path(__file__).resolve().parent

def round_cases():
    rows = []
    for case_id, variant, criterion, label in json.loads((ROOT / "cases.json").read_text()):
        with subprocess.Popen([sys.executable, str(ROOT / "fixture.py"), variant],
                              stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True) as fixture:
            try:
                port = fixture.stdout.readline().strip()
                if not port:
                    reason = fixture.stderr.read().strip()
                    out = dict(veredicto="bloqueado", motivo=reason, intercambios=[], checks=[])
                else:
                    out = evaluate(f"http://127.0.0.1:{int(port)}", criterion)
            finally:
                fixture.terminate()
                fixture.wait(timeout=5)
        rows.append(dict(caso=case_id, variante=variant, criterio=criterion, etiqueta=label, **out))
    return rows

def main():
    if sys.argv[1:] == ["--round"]:
        print(json.dumps(round_cases(), ensure_ascii=True))
        return
    if len(sys.argv) != 2:
        sys.exit("Uso: python run.py ARCHIVO_NUEVO.json")
    output = Path(sys.argv[1])
    if output.exists():
        sys.exit("Seleccioná un archivo nuevo para preservar corridas anteriores.")
    durations, rounds = [], []
    for _ in range(5):
        start = time.perf_counter()
        raw = subprocess.check_output([sys.executable, str(ROOT / "run.py"), "--round"])
        durations.append(round(time.perf_counter() - start, 4))
        rounds.append(json.loads(raw))
    files = ["run.py", "fixture.py", "verifier.py", "cases.json"]
    digests = {f: hashlib.sha256((ROOT / f).read_bytes()).hexdigest() for f in files}
    result = dict(python=sys.version.split()[0], entorno=platform.platform(), arquitectura=platform.machine(),
                  sha256=digests, segundos_por_ronda=durations, mediana_segundos=statistics.median(durations),
                  rondas=rounds)
    with output.open("x", encoding="utf-8") as stream:
        json.dump(result, stream, ensure_ascii=False, indent=2)
    print(output, durations, "bytes", output.stat().st_size)

if __name__ == "__main__":
    main()
