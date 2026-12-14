# SmartishFairy - notes for agents

KiCad 10 project. Schematic roots: `SmartishFairy.kicad_sch` (main board) and the plug-in modules in `modules/{boost,buck,link}/`.

## KiCad CLI
- `scripts/setup-kicad.sh` installs KiCad 10 (`kicad-cli`) from the official KiCad PPA on Ubuntu, plus stock symbol/footprint libraries and the global library tables. Idempotent, about 30 s. In cloud sessions the `.claude/settings.json` SessionStart hook runs it automatically (needs root/sudo and outbound access to `ppa.launchpadcontent.net`, `api.launchpad.net`, `keyserver.ubuntu.com`).
- `scripts/erc.sh` runs ERC on every schematic root; reports land in `build/erc/` (git-ignored). Exit status 1 on any error.
- Single sheet: `kicad-cli sch erc --severity-all -o out.rpt <file>.kicad_sch`
- Schematic PDF: `kicad-cli sch export pdf -o out.pdf SmartishFairy.kicad_sch`
- Do not hand-edit `.kicad_pcb` layout; Jeremy lays out the board himself. Pull before changing anything.

## Expected ERC baseline (KiCad 10.0.9 stock libs)
Modules: 0 violations. Main board: 9 warnings, no errors: stock-library drift (`lib_symbol_mismatch` for Crystal_GND24, RP2040, Conn_ARM_JTAG_SWD_10, LED x3, W25Q128JVS; USB_C_Receptacle_USB2.0 missing from `Connector`; SOIC-8 footprint name in `Package_SO`). Anything beyond that is a real finding.
