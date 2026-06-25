#!/usr/bin/env bash
# Validate that a written file is a valid image using Pillow.
# Used by the PostToolUse hook to catch corrupted image outputs.

set -euo pipefail

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | python3 -c "import sys,json; print(json.load(sys.stdin).get('tool_input',{}).get('file_path',''))" 2>/dev/null || echo "")

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

case "$FILE_PATH" in
  *.png|*.jpg|*.jpeg|*.webp|*.bmp|*.tiff|*.PNG|*.JPG|*.JPEG|*.WEBP|*.BMP|*.TIFF)
    ;;
  *)
    exit 0
    ;;
esac

if [ ! -f "$FILE_PATH" ]; then
  exit 0
fi

python3 -c "
from PIL import Image
import sys
try:
    img = Image.open('$FILE_PATH')
    img.verify()
    print(f'Image validation passed: {img.format} {img.size[0]}x{img.size[1]}')
except Exception as e:
    print(f'WARNING: Image validation failed for $FILE_PATH: {e}', file=sys.stderr)
    sys.exit(1)
" 2>&1
