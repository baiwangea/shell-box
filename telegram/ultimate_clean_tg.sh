#!/usr/bin/env bash
# ultimate_clean_tg.sh - 安全清理 Telegram 客户端缓存与未使用媒体
# Usage: ultimate_clean_tg.sh [--dry-run] [--apply] [--min-size SIZE] [--dirs DIR1,DIR2]
# Example: ultimate_clean_tg.sh --dry-run --min-size 10M

set -euo pipefail
IFS=$'\n\t'

DRY_RUN=true
MIN_SIZE_BYTES=10485760  # 10M
CUSTOM_DIRS=()
LOGFILE="/tmp/ultimate_clean_tg.log"

print_usage(){
  cat <<EOF
Usage: $0 [--dry-run] [--apply] [--min-size SIZE] [--dirs dir1,dir2]

Options:
  --dry-run      (default) Show what would be removed
  --apply        Actually delete files
  --min-size SIZE Minimum file size to consider (e.g., 10M, 500K)
  --dirs DIRS    Comma-separated additional dirs to consider
EOF
}

# parse args
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=true; shift;;
    --apply) DRY_RUN=false; shift;;
    --min-size)
      size="$2"; shift 2
      # convert to bytes
      unit=${size: -1}
      if [[ "$unit" =~ [KkMmGg] ]]; then
        num=${size:0:-1}
        case "$unit" in
          [Kk]) MIN_SIZE_BYTES=$((num * 1024));;
          [Mm]) MIN_SIZE_BYTES=$((num * 1024 * 1024));;
          [Gg]) MIN_SIZE_BYTES=$((num * 1024 * 1024 * 1024));;
        esac
      else
        MIN_SIZE_BYTES=$((size))
      fi
      ;;
    --dirs)
      IFS=',' read -r -a CUSTOM_DIRS <<< "$2"; shift 2;;
    -h|--help) print_usage; exit 0;;
    *) echo "Unknown arg: $1"; print_usage; exit 2;;
  esac
done

# common Telegram dirs (Linux and macOS)
CANDIDATES=(
  "$HOME/.local/share/TelegramDesktop/Telegram Desktop"
  "$HOME/Library/Application Support/Telegram"   # macOS
  "$HOME/Library/Containers/ru.keepcoder.Telegram" # alternate macOS bundle
  "$HOME/Library/Application Support/Telegram Desktop"
  "$HOME/.local/share/TelegramDesktop"
  "$HOME/Telegram" # sometimes
)

# append custom
for d in "${CUSTOM_DIRS[@]:-}"; do
  [[ -n "$d" ]] && CANDIDATES+=("$d")
done

FOUND_DIRS=()
for d in "${CANDIDATES[@]}"; do
  [[ -d "$d" ]] && FOUND_DIRS+=("$d")
done

if [[ ${#FOUND_DIRS[@]} -eq 0 ]]; then
  echo "No Telegram directories found from candidates. Provide --dirs if needed."; exit 0
fi

echo "Found Telegram dirs:"; printf ' - %s\n' "${FOUND_DIRS[@]}"

echo "Logging to $LOGFILE"
: > "$LOGFILE"

# Build list of files to remove: large files over MIN_SIZE_BYTES and not matching keep patterns
TO_REMOVE=()
for d in "${FOUND_DIRS[@]}"; do
  echo "Scanning: $d"
  # find files larger than threshold
  while IFS= read -r -d $'\0' f; do
    # whitelist patterns: keep .tdb, .sqlite, config and thumbnails small files
    case "${f}" in
      *.tdb|*.sqlite|*map*|*emoji*|*/tdata/*)
        continue;;
    esac
    size=$(stat -f%z "$f" 2>/dev/null || stat -c%s "$f" 2>/dev/null || echo 0)
    if [[ $size -ge $MIN_SIZE_BYTES ]]; then
      TO_REMOVE+=("$f")
    fi
  done < <(find "$d" -type f -print0)
done

if [[ ${#TO_REMOVE[@]} -eq 0 ]]; then
  echo "No candidate files found for removal."; exit 0
fi

echo "Candidates to remove (count=${#TO_REMOVE[@]}):" | tee -a "$LOGFILE"
for f in "${TO_REMOVE[@]}"; do
  echo "$f" | tee -a "$LOGFILE"
done

if [[ "$DRY_RUN" == true ]]; then
  echo "Dry-run mode; no files deleted. Check $LOGFILE for details."; exit 0
fi

# apply deletion
for f in "${TO_REMOVE[@]}"; do
  if rm -f "$f"; then
    echo "Deleted: $f" | tee -a "$LOGFILE"
  else
    echo "Failed to delete: $f" | tee -a "$LOGFILE"
  fi
done

echo "Done. See $LOGFILE for details."
