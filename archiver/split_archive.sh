#!/usr/bin/env bash
# split_archive.sh - 高性能打包并按大小分割归档
# Usage: split_archive.sh -s SIZE -o OUTNAME [--use-pigz] <paths...>
# Example: split_archive.sh -s 500M -o backup.tar.gz /home/user/data

set -euo pipefail
IFS=$'\n\t'

SIZE="500M"
OUTNAME="backup.tar.gz"
USE_PIGZ=auto

print_usage(){
  cat <<EOF
Usage: $0 -s SIZE -o OUTNAME [--use-pigz|--no-pigz] <paths...>

Options:
  -s SIZE       Split size (e.g., 500M, 2G)
  -o OUTNAME    Output base name (e.g., backup.tar.gz)
  --use-pigz    Force use pigz for parallel compression
  --no-pigz     Force gzip instead of pigz

The script creates a compressed tar archive streamed to split(1) to produce parts: OUTNAME.partaa, OUTNAME.partab, ...
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -s) SIZE="$2"; shift 2;;
    -o) OUTNAME="$2"; shift 2;;
    --use-pigz) USE_PIGZ=true; shift;;
    --no-pigz) USE_PIGZ=false; shift;;
    -h|--help) print_usage; exit 0;;
    --) shift; break;;
    -* ) echo "Unknown option: $1"; print_usage; exit 2;;
    *) break;;
  esac
done

if [[ $# -lt 1 ]]; then
  echo "No paths provided to archive."; print_usage; exit 2
fi

# choose compressor
if [[ "$USE_PIGZ" == "auto" ]]; then
  if command -v pigz >/dev/null 2>&1; then
    COMPRESSOR="pigz"
  else
    COMPRESSOR="gzip"
  fi
elif [[ "$USE_PIGZ" == "true" ]]; then
  COMPRESSOR="pigz"
else
  COMPRESSOR="gzip"
fi

echo "Compressor: $COMPRESSOR"

# create stream and split
TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

PART_PREFIX="$OUTNAME."  # final files: OUTNAME.aa, OUTNAME.ab by split default

# Use tar c, pipe to compressor, pipe to split
# Use --sparse to handle sparse files efficiently

echo "Archiving to parts of size $SIZE"

tar -C / -cf - --sparse "$@" 2>/dev/null | $COMPRESSOR -c | split -b "$SIZE" - "$PART_PREFIX" || { echo "Archive failed"; exit 1; }

# Rename split outputs to have extension-style suffix (.partaa -> .partaa etc.)
for f in "$PART_PREFIX"*; do
  [[ -e "$f" ]] || continue
  mv -v "$f" "${f}"
done

echo "Created parts with prefix: $PART_PREFIX*"
