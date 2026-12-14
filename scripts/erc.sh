#!/usr/bin/env bash
# Run ERC on every schematic root (main board + plug-in modules). Reports go to build/erc/.
# Usage: scripts/erc.sh   (exit 1 if any ERROR-severity violation is found)
set -uo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/erc
rc=0
for f in SmartishFairy.kicad_sch modules/*/*.kicad_sch; do
  out="build/erc/$(basename "$f" .kicad_sch).rpt"
  kicad-cli sch erc --severity-all -o "$out" "$f" | tail -2 | head -1
  errs=$(grep -c '; error' "$out" || true)
  echo "  $f: $errs error(s), $(grep -c '; warning' "$out" || true) warning(s) -> $out"
  [ "$errs" -gt 0 ] && rc=1
done
exit $rc
