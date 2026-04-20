#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: bash .cline/skills/cv-from-jd-html-pdf/scripts/install-html-to-pdf-deps.sh [--prefer=auto|browser|wkhtmltopdf]

Install dependencies required by:
  .cline/skills/cv-from-jd-html-pdf/scripts/html-to-pdf.sh

Options:
  --prefer=auto        Try browser first, then wkhtmltopdf (default)
  --prefer=browser     Prefer Chromium/Chrome family
  --prefer=wkhtmltopdf Prefer wkhtmltopdf first
  -h, --help           Show this help
USAGE
}

PREFER_TOOL="auto"

for arg in "$@"; do
  case "$arg" in
    --prefer=auto|--prefer=browser|--prefer=wkhtmltopdf)
      PREFER_TOOL="${arg#*=}"
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown argument: $arg" >&2
      usage >&2
      exit 1
      ;;
  esac
done

log() {
  echo "[install-html-to-pdf-deps] $*"
}

choose_browser() {
  for cmd in chromium chromium-browser google-chrome google-chrome-stable chrome; do
    if command -v "$cmd" >/dev/null 2>&1; then
      echo "$cmd"
      return 0
    fi
  done
  return 1
}

has_supported_pdf_tool() {
  choose_browser >/dev/null 2>&1 || command -v wkhtmltopdf >/dev/null 2>&1
}

detect_pkg_manager() {
  for pm in apt-get dnf yum pacman zypper brew; do
    if command -v "$pm" >/dev/null 2>&1; then
      echo "$pm"
      return 0
    fi
  done
  return 1
}

python_pkg_for() {
  local pm="$1"
  case "$pm" in
    pacman) echo "python" ;;
    *) echo "python3" ;;
  esac
}

browser_pkgs_for() {
  local pm="$1"
  case "$pm" in
    apt-get) echo "chromium-browser chromium" ;;
    dnf|yum|pacman|zypper|brew) echo "chromium" ;;
    *) echo "" ;;
  esac
}

wkhtml_pkgs_for() {
  echo "wkhtmltopdf"
}

PRIV_CMD=()
if [ "$(id -u)" -ne 0 ]; then
  if command -v sudo >/dev/null 2>&1; then
    PRIV_CMD=(sudo)
  else
    log "Error: this script needs root privileges, but sudo was not found."
    log "Run as root or install sudo first."
    exit 1
  fi
fi

install_pkg() {
  local pm="$1"
  local pkg="$2"

  log "Installing package: $pkg (via $pm)"

  case "$pm" in
    apt-get)
      "${PRIV_CMD[@]}" apt-get install -y "$pkg"
      ;;
    dnf)
      "${PRIV_CMD[@]}" dnf install -y "$pkg"
      ;;
    yum)
      "${PRIV_CMD[@]}" yum install -y "$pkg"
      ;;
    pacman)
      "${PRIV_CMD[@]}" pacman -S --noconfirm "$pkg"
      ;;
    zypper)
      "${PRIV_CMD[@]}" zypper --non-interactive install "$pkg"
      ;;
    brew)
      case "$pkg" in
        chromium|wkhtmltopdf|google-chrome)
          brew install --cask "$pkg"
          ;;
        *)
          brew install "$pkg"
          ;;
      esac
      ;;
    *)
      return 1
      ;;
  esac
}

try_install_candidates() {
  local pm="$1"
  shift

  local pkg
  for pkg in "$@"; do
    if [ -z "$pkg" ]; then
      continue
    fi

    if install_pkg "$pm" "$pkg"; then
      return 0
    fi

    log "Warning: failed to install package candidate: $pkg"
  done

  return 1
}

run_update_if_needed() {
  local pm="$1"

  case "$pm" in
    apt-get)
      log "Updating apt package index..."
      "${PRIV_CMD[@]}" apt-get update
      ;;
    pacman)
      log "Refreshing pacman package index..."
      "${PRIV_CMD[@]}" pacman -Sy --noconfirm
      ;;
    zypper)
      log "Refreshing zypper repositories..."
      "${PRIV_CMD[@]}" zypper refresh
      ;;
  esac
}

if command -v python3 >/dev/null 2>&1 && has_supported_pdf_tool; then
  log "Dependencies already available (python3 + HTML->PDF tool). Nothing to install."
  exit 0
fi

if ! PKG_MANAGER="$(detect_pkg_manager)"; then
  log "Error: no supported package manager found (apt-get/dnf/yum/pacman/zypper/brew)."
  log "Please install manually: python3 + (chromium/chrome or wkhtmltopdf)."
  exit 1
fi

log "Detected package manager: $PKG_MANAGER"
run_update_if_needed "$PKG_MANAGER"

if ! command -v python3 >/dev/null 2>&1; then
  PYTHON_PKG="$(python_pkg_for "$PKG_MANAGER")"
  if ! install_pkg "$PKG_MANAGER" "$PYTHON_PKG"; then
    log "Error: failed to install Python package: $PYTHON_PKG"
    exit 1
  fi
fi

if ! has_supported_pdf_tool; then
  read -r -a BROWSER_PKGS <<<"$(browser_pkgs_for "$PKG_MANAGER")"
  read -r -a WKHTML_PKGS <<<"$(wkhtml_pkgs_for "$PKG_MANAGER")"

  install_browser_then_wkhtml() {
    if [ "${#BROWSER_PKGS[@]}" -gt 0 ] && try_install_candidates "$PKG_MANAGER" "${BROWSER_PKGS[@]}"; then
      return 0
    fi

    if [ "${#WKHTML_PKGS[@]}" -gt 0 ] && try_install_candidates "$PKG_MANAGER" "${WKHTML_PKGS[@]}"; then
      return 0
    fi

    return 1
  }

  install_wkhtml_then_browser() {
    if [ "${#WKHTML_PKGS[@]}" -gt 0 ] && try_install_candidates "$PKG_MANAGER" "${WKHTML_PKGS[@]}"; then
      return 0
    fi

    if [ "${#BROWSER_PKGS[@]}" -gt 0 ] && try_install_candidates "$PKG_MANAGER" "${BROWSER_PKGS[@]}"; then
      return 0
    fi

    return 1
  }

  case "$PREFER_TOOL" in
    browser|auto)
      install_browser_then_wkhtml || true
      ;;
    wkhtmltopdf)
      install_wkhtml_then_browser || true
      ;;
  esac
fi

if has_supported_pdf_tool; then
  if BROWSER="$(choose_browser)"; then
    log "✅ Ready: detected browser tool '$BROWSER' + python3"
  else
    log "✅ Ready: detected wkhtmltopdf + python3"
  fi

  log "You can now run:"
  log "bash .cline/skills/cv-from-jd-html-pdf/scripts/html-to-pdf.sh <input.html> <output.pdf>"
  exit 0
fi

log "Error: could not install a supported HTML->PDF tool automatically."
log "Please install manually one of: chromium/google-chrome or wkhtmltopdf"
exit 1
