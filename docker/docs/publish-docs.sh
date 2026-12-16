#!/bin/sh
set -eu

REVISION=""
DIRTY="false"
FORCE="false"
OUTPUT_ROOT="/output"

while [ "$#" -gt 0 ]; do
    case "$1" in
        --revision)
            if [ "$#" -lt 2 ]; then
                echo "[docs] ERROR: --revision requiere un valor." >&2
                exit 2
            fi
            REVISION="$2"
            shift 2
            ;;
        --dirty)
            DIRTY="true"
            shift
            ;;
        --force)
            FORCE="true"
            shift
            ;;
        --output-root)
            if [ "$#" -lt 2 ]; then
                echo "[docs] ERROR: --output-root requiere un valor." >&2
                exit 2
            fi
            OUTPUT_ROOT="$2"
            shift 2
            ;;
        *)
            echo "[docs] ERROR: argumento desconocido: $1" >&2
            exit 2
            ;;
    esac
done

if ! printf '%s' "$REVISION" | grep -Eq '^[0-9a-f]{40}$'; then
    echo "[docs] ERROR: --revision debe ser un SHA Git completo de 40 caracteres hexadecimales." >&2
    exit 2
fi

FINGERPRINT="$(python3 - "$REVISION" "$DIRTY" <<'PY'
import hashlib
import os
import sys
from pathlib import Path

revision = sys.argv[1]
dirty = sys.argv[2]
workspace = Path("/workspace")
targets = [
    "docs",
    "PROJECT_STATUS.md",
    "README.md",
    "experiments",
    "scripts/build-docs.py",
    ".trivyignore",
    "docker/php/Dockerfile",
    "manifest",
]

h = hashlib.sha256()
h.update(f"rev={revision}\ndirty={dirty}\n".encode("utf-8"))

files = []
for rel in targets:
    p = workspace / rel
    if p.is_file():
        files.append(p)
    elif p.is_dir():
        for root, dirs, filenames in os.walk(p):
            dirs[:] = sorted(d for d in dirs if d != "__pycache__")
            for name in sorted(filenames):
                files.append(Path(root) / name)

for f in sorted(set(files)):
    rel_path = f.relative_to(workspace).as_posix()
    h.update(rel_path.encode("utf-8"))
    h.update(b"\0")
    h.update(f.read_bytes())
    h.update(b"\0")

print(h.hexdigest())
PY
)"

META_FILE="$OUTPUT_ROOT/.build-meta.json"
CURRENT_LINK="$OUTPUT_ROOT/current"

if [ "$FORCE" = "false" ] && [ -f "$META_FILE" ] && [ -f "$CURRENT_LINK/index.html" ]; then
    CACHED_FP="$(python3 - "$META_FILE" <<'PY'
import json
import sys
try:
    data = json.load(open(sys.argv[1], encoding="utf-8"))
    print(data.get("fingerprint", ""))
except Exception:
    print("")
PY
)"
    if [ "$CACHED_FP" = "$FINGERPRINT" ]; then
        SHORT_FP="$(printf '%s' "$FINGERPRINT" | cut -c1-12)"
        echo "[docs] Fuentes sin cambios ($SHORT_FP); se omite reconstrucción."
        exit 0
    fi
fi

mkdir -p "$OUTPUT_ROOT/releases"
BUILD_ID="$(date -u +%Y%m%dT%H%M%SZ)-$$"
STAGING="$OUTPUT_ROOT/.staging-$BUILD_ID"
NEXT_LINK="$OUTPUT_ROOT/.current.next.$BUILD_ID"

cleanup() {
    rm -rf "$STAGING" "$NEXT_LINK" "$OUTPUT_ROOT/.build-meta.json.tmp" 2>/dev/null || true
}
trap cleanup EXIT

set +e
if [ "$DIRTY" = "true" ]; then
    python3 /workspace/scripts/build-docs.py --output "$STAGING" --revision "$REVISION" --dirty
else
    python3 /workspace/scripts/build-docs.py --output "$STAGING" --revision "$REVISION"
fi
BUILD_EXIT="$?"
set -e

if [ "$BUILD_EXIT" -ne 0 ]; then
    if [ -f "$CURRENT_LINK/index.html" ]; then
        echo "[docs] ERROR: La generación documental falló (código $BUILD_EXIT). Se conserva la última versión válida anterior en $CURRENT_LINK (NO refleja los cambios actuales)." >&2
    else
        echo "[docs] ERROR: La generación documental falló (código $BUILD_EXIT) y no existe una versión válida previa." >&2
    fi
    exit "$BUILD_EXIT"
fi

chmod -R a+rX "$STAGING"
mv "$STAGING" "$OUTPUT_ROOT/releases/$BUILD_ID"
ln -sfn "releases/$BUILD_ID" "$NEXT_LINK"
mv -Tf "$NEXT_LINK" "$CURRENT_LINK"

python3 - "$OUTPUT_ROOT/.build-meta.json.tmp" "$FINGERPRINT" "$REVISION" "$DIRTY" "$BUILD_ID" <<'PY'
import datetime
import json
import sys

payload = {
    "fingerprint": sys.argv[2],
    "revision": sys.argv[3],
    "dirty": sys.argv[4] == "true",
    "build_id": sys.argv[5],
    "built_at": datetime.datetime.now(datetime.timezone.utc).isoformat(),
}
with open(sys.argv[1], "w", encoding="utf-8") as fh:
    json.dump(payload, fh, indent=2)
    fh.write("\n")
PY
mv -f "$OUTPUT_ROOT/.build-meta.json.tmp" "$META_FILE"

for entry in "$OUTPUT_ROOT/releases/"*; do
    [ -e "$entry" ] || continue
    if [ "$(basename "$entry")" != "$BUILD_ID" ]; then
        rm -rf "$entry"
    fi
done
for stale in "$OUTPUT_ROOT"/.staging-*; do
    [ -e "$stale" ] || continue
    rm -rf "$stale"
done

SHORT_REV="$(printf '%s' "$REVISION" | cut -c1-12)"
echo "[docs] Documentación publicada atómicamente en $CURRENT_LINK (rev=$SHORT_REV, dirty=$DIRTY)."
