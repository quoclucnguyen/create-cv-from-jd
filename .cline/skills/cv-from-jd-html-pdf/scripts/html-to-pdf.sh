#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "Usage: bash .cline/skills/cv-from-jd-html-pdf/scripts/html-to-pdf.sh <input.html> <output.pdf>" >&2
  exit 1
fi

INPUT_HTML="$1"
OUTPUT_PDF="$2"

if [ ! -f "$INPUT_HTML" ]; then
  echo "Error: input HTML not found: $INPUT_HTML" >&2
  exit 1
fi

mkdir -p "$(dirname "$OUTPUT_PDF")"

abs_path() {
  python3 - "$1" <<'PY'
import os
import sys
print(os.path.abspath(sys.argv[1]))
PY
}

INPUT_HTML_ABS="$(abs_path "$INPUT_HTML")"
OUTPUT_PDF_ABS="$(abs_path "$OUTPUT_PDF")"
INPUT_URL="file://$INPUT_HTML_ABS"

choose_browser() {
  for cmd in chromium chromium-browser google-chrome google-chrome-stable chrome; do
    if command -v "$cmd" >/dev/null 2>&1; then
      echo "$cmd"
      return 0
    fi
  done
  return 1
}

ensure_non_empty_pdf() {
  if [ ! -s "$OUTPUT_PDF_ABS" ]; then
    echo "Error: PDF was not generated or is empty: $OUTPUT_PDF_ABS" >&2
    exit 1
  fi
}

if BROWSER="$(choose_browser)"; then
  "$BROWSER" \
    --headless \
    --disable-gpu \
    --no-sandbox \
    --no-pdf-header-footer \
    --print-to-pdf-no-header \
    --print-to-pdf="$OUTPUT_PDF_ABS" \
    "$INPUT_URL" >/dev/null 2>&1 || {
      echo "Error: browser-based PDF generation failed with $BROWSER" >&2
      exit 1
    }

  ensure_non_empty_pdf
  echo "✅ PDF generated with $BROWSER: $OUTPUT_PDF_ABS"
  exit 0
fi

if command -v wkhtmltopdf >/dev/null 2>&1; then
  wkhtmltopdf --enable-local-file-access "$INPUT_HTML_ABS" "$OUTPUT_PDF_ABS" >/dev/null 2>&1 || {
    echo "Error: wkhtmltopdf failed" >&2
    exit 1
  }

  ensure_non_empty_pdf
  echo "✅ PDF generated with wkhtmltopdf: $OUTPUT_PDF_ABS"
  exit 0
fi

echo "Error: no supported HTML->PDF tool found." >&2
echo "Install one of: chromium/google-chrome OR wkhtmltopdf." >&2
exit 1
