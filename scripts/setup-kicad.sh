#!/usr/bin/env bash
# Install KiCad 10 (kicad-cli) on Ubuntu 22.04/24.04 from the official KiCad PPA.
# Idempotent. Needs root (or sudo). Usage: scripts/setup-kicad.sh
set -euo pipefail

# Global library tables: without them kicad-cli reports every stock library as missing.
setup_lib_tables() {
  local d="${XDG_CONFIG_HOME:-$HOME/.config}/kicad/10.0"
  mkdir -p "$d"
  for t in sym-lib-table fp-lib-table; do
    [ -f "$d/$t" ] || cp "/usr/share/kicad/template/$t" "$d/$t"
  done
}

if command -v kicad-cli >/dev/null && kicad-cli version 2>/dev/null | grep -q '^10\.'; then
  setup_lib_tables
  echo "kicad-cli $(kicad-cli version) already installed"; exit 0
fi

SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
CODENAME="$(. /etc/os-release && echo "$VERSION_CODENAME")"
PPA="kicad/kicad-10.0-releases"
KEYRING=/usr/share/keyrings/kicad-10.gpg

export DEBIAN_FRONTEND=noninteractive
$SUDO apt-get update -qq || true   # tolerate unrelated broken repos
$SUDO apt-get install -y -qq gnupg curl ca-certificates

# Look up the PPA signing key via the Launchpad API and download it over HTTPS from keyserver.ubuntu.com.
FPR="$(curl -fsS "https://api.launchpad.net/devel/~${PPA%%/*}/+archive/ubuntu/${PPA##*/}" \
  | grep -o '"signing_key_fingerprint": *"[0-9A-F]*"' | grep -o '[0-9A-F]\{40\}')"
curl -fsS "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x${FPR}" \
  | gpg --dearmor | $SUDO tee "$KEYRING" >/dev/null

echo "deb [signed-by=$KEYRING] https://ppa.launchpadcontent.net/${PPA}/ubuntu ${CODENAME} main" \
  | $SUDO tee /etc/apt/sources.list.d/kicad-10.list >/dev/null

$SUDO apt-get update -qq
# kicad-cli is in the main package; symbols+footprints are needed for lib lookups in ERC. Skips 3D models/docs.
$SUDO apt-get install -y -qq --no-install-recommends kicad kicad-symbols kicad-footprints
setup_lib_tables
kicad-cli version
