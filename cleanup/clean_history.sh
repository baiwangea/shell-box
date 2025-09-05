#!/usr/bin/env bash
# clean_history.sh - 安全清理 shell 历史（bash/zsh）
# Usage: clean_history.sh [--dry-run] [--purge] [--keep-last N]
#
# Features:
# - 支持 dry-run、实际删除（--purge）、保留最近 N 条 (--keep-last)
# - 备份原始历史文件到 /tmp
# - 去重并裁剪大文件

set -euo pipefail
IFS=$'\n\t'

DRY_RUN=true
PURGE=false
KEEP_LAST=1000
BACKUP_DIR="/tmp/clean_history_backup_$(date +%s)"
FILES_TO_CLEAN=()

print_usage(){
  cat <<EOF
Usage: $0 [--dry-run] [--apply|--purge] [--keep-last N]

Options:
  --dry-run      Show what would be changed (default)
  --apply/--purge Actually modify files (destructive)
  --keep-last N  Keep last N lines of history (default 1000)
EOF
}

# parse args
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true; shift;;
    --apply|--purge)
      DRY_RUN=false; PURGE=true; shift;;
    --keep-last)
      KEEP_LAST="$2"; shift 2;;
    -h|--help)
      print_usage; exit 0;;
    *)
      echo "Unknown arg: $1"; print_usage; exit 2;;
  esac
done

# detect history files
[[ -f "$HOME/.bash_history" ]] && FILES_TO_CLEAN+=("$HOME/.bash_history")
[[ -f "$HOME/.zsh_history" ]] && FILES_TO_CLEAN+=("$HOME/.zsh_history")

if [[ ${#FILES_TO_CLEAN[@]} -eq 0 ]]; then
  echo "No history files found in home directory. Exiting."; exit 0
fi

mkdir -p "$BACKUP_DIR"

echo "Dry-run: $DRY_RUN"; echo "Keep last: $KEEP_LAST"; echo "Backup dir: $BACKUP_DIR"

for f in "${FILES_TO_CLEAN[@]}"; do
  echo "Processing: $f"
  bname=$(basename "$f")
  cp -a "$f" "$BACKUP_DIR/$bname"
  echo "Backed up to: $BACKUP_DIR/$bname"

  # produce cleaned file in temp
  tmpfile=$(mktemp)
  # For zsh history which may contain timestamps prefixed with : 162..., try to strip timestamps
  if [[ "$f" == *".zsh_history" ]]; then
    # remove leading :12345:0; and keep command part
    sed -E 's/^: [0-9]+:[0-9];//' "$f" > "$tmpfile".raw || true
    mv "$tmpfile".raw "$tmpfile"
  else
    cp -a "$f" "$tmpfile"
  fi

  # remove blank lines and trim
  awk 'NF' "$tmpfile" > "$tmpfile".1 || true
  mv "$tmpfile".1 "$tmpfile"

  # deduplicate while preserving order
  awk '!seen[$0]++' "$tmpfile" > "$tmpfile".2 || true
  mv "$tmpfile".2 "$tmpfile"

  # keep only last N lines
  tail -n "$KEEP_LAST" "$tmpfile" > "$tmpfile".final || true

  echo "Original size: $(wc -c < "$f") bytes"
  echo "New size: $(wc -c < "$tmpfile".final) bytes"

  if [[ "$DRY_RUN" == true ]]; then
    echo "DRY-RUN: would replace $f with cleaned version"
    ls -lh "$BACKUP_DIR/$bname"
  else
    # safe replace
    mv "$tmpfile".final "$f"
    echo "Replaced $f"
  fi

  # cleanup tmp if exists
  rm -f "$tmpfile" || true
done

echo "Done. Backups are in $BACKUP_DIR" 
