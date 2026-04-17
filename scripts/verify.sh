#!/usr/bin/env bash
# verify.sh — draft-render a HyperFrames project and extract thumbnails for visual QA.
#
# Usage (from inside a hyperframes project, i.e. beside hyperframes.json):
#   bash /path/to/skill/scripts/verify.sh               # 6 thumbs into ./verify/
#   bash /path/to/skill/scripts/verify.sh 10            # 10 thumbs
#   bash /path/to/skill/scripts/verify.sh 10 /tmp/frames # 10 thumbs to /tmp/frames
#
# Exit codes: 0 success, 1 prereq missing, 2 render failed, 3 ffprobe/ffmpeg failed.

set -euo pipefail

THUMB_COUNT="${1:-6}"
THUMB_DIR="${2:-./verify}"

command -v node >/dev/null 2>&1    || { echo "verify: node missing"    >&2; exit 1; }
command -v ffmpeg >/dev/null 2>&1  || { echo "verify: ffmpeg missing"  >&2; exit 1; }
command -v ffprobe >/dev/null 2>&1 || { echo "verify: ffprobe missing" >&2; exit 1; }

if [[ ! -f hyperframes.json ]]; then
  echo "verify: run this from inside a hyperframes project (no hyperframes.json here)" >&2
  exit 1
fi

echo "verify: linting…"
npx --yes hyperframes@latest lint || {
  echo "verify: lint reported errors — fix them before rendering" >&2
  exit 2
}

echo "verify: draft render (30 fps)…"
npx --yes hyperframes@latest render --quality draft --fps 30 >/dev/null 2>&1 || {
  echo "verify: render failed" >&2
  exit 2
}

LATEST="$(ls -t renders/*.mp4 2>/dev/null | head -n 1 || true)"
if [[ -z "${LATEST}" ]]; then
  echo "verify: no MP4 produced in renders/" >&2
  exit 2
fi

DURATION="$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "${LATEST}")"
if [[ -z "${DURATION}" ]]; then
  echo "verify: ffprobe failed to read ${LATEST}" >&2
  exit 3
fi

mkdir -p "${THUMB_DIR}"

# Evenly spaced thumbnails, skipping the first and last 3% (avoids pure-black frames).
awk -v d="${DURATION}" -v n="${THUMB_COUNT}" 'BEGIN{
  pad=d*0.03;
  start=pad; end=d-pad;
  for (i=0;i<n;i++) printf("%.3f\n", start + (end-start) * (i/(n-1)));
}' | while read -r t; do
  out="${THUMB_DIR}/frame-${t}s.jpg"
  ffmpeg -hide_banner -loglevel error -y -ss "${t}" -i "${LATEST}" -frames:v 1 -q:v 2 "${out}"
done

echo ""
echo "verify: rendered ${LATEST} (${DURATION}s)"
echo "verify: ${THUMB_COUNT} thumbnails in ${THUMB_DIR}/"
ls -la "${THUMB_DIR}"/
