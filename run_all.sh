#!/usr/bin/env bash
# Run all Task 3-9 download scripts in sequence, logging each.
# Usage: bash run_all.sh
set -u

# Interpreter: PYTHON=/path/to/python bash run_all.sh (default python3)
PYTHON="${PYTHON:-python3}"

# A relative path is made absolute now, because each task runs from its own folder. A bare name
# (python3) still resolves through PATH; symlinks are left alone so a venv's python stays itself.
case "$PYTHON" in
  /* | [A-Za-z]:*) ;;
  */*) PYTHON="$PWD/$PYTHON" ;;
esac

HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE"

mkdir -p logs

TASKS=(
  "03_gutenberg"
  "04_direct_downloads"
  "05_ccel"
  "07_latin_and_franciscan"
  "08_liturgical_and_hymns"
  "09_archive_and_misc"
)

echo "=========================================================="
echo "CatholicCorpus — running all download scripts"
echo "=========================================================="

for dir in "${TASKS[@]}"; do
  if [[ ! -f "$dir/download_script.py" ]]; then
    echo "⚠  $dir: no download_script.py, skipping"
    continue
  fi
  echo
  echo "▶ $dir"
  logfile="logs/${dir}.log"
  (cd "$dir" && "$PYTHON" download_script.py) 2>&1 | tee "$logfile"
  echo "  → log: $logfile"
done

echo
echo "=========================================================="
echo "Task 6 (Catholic Encyclopedia) is ~3 hours — run it separately:"
echo "  cd 06_catholic_encyclopedia && nohup \"$PYTHON\" download_script.py > crawl.log 2>&1 &"
echo "=========================================================="
