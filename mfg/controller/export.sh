#!/usr/bin/env bash
set -euo pipefail

KICAD="${BACKPLANE_KICAD_CLI:-/Applications/KiCad/KiCad.app/Contents/MacOS/kicad-cli}"
ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
PROJ_DIR="$ROOT_DIR/boards/controller"
MFG_DIR="$ROOT_DIR/mfg/controller"
SCH="$PROJ_DIR/controller.kicad_sch"
PCB="$PROJ_DIR/controller.kicad_pcb"

mkdir -p "$MFG_DIR/gerbers"

"$KICAD" version

"$KICAD" sch erc \
  --output "$MFG_DIR/controller-erc.rpt" \
  --format report --units mm \
  --severity-all --exit-code-violations "$SCH"

"$KICAD" pcb drc \
  --output "$MFG_DIR/controller-drc.rpt" \
  --format report --units mm \
  --severity-all --refill-zones --schematic-parity --exit-code-violations "$PCB"

"$KICAD" pcb export gerbers \
  --output "$MFG_DIR/gerbers" \
  --layers "F.Cu,B.Cu,F.Paste,B.Paste,F.Silkscreen,B.Silkscreen,F.Mask,B.Mask,Edge.Cuts" \
  --subtract-soldermask --check-zones --precision 5 "$PCB"

"$KICAD" pcb export drill \
  --output "$MFG_DIR/gerbers" \
  --format excellon --drill-origin absolute --excellon-units mm \
  --generate-map --map-format gerberx2 "$PCB"

rm -f "$MFG_DIR/controller-gerbers.zip"
(cd "$MFG_DIR/gerbers" && zip -q -r "$MFG_DIR/controller-gerbers.zip" .)

"$KICAD" sch export bom \
  --output "$MFG_DIR/controller-bom.csv" \
  --fields "Value,Reference,QUANTITY,MPN,Manufacturer,Footprint,Description,LCSC" \
  --labels "Comment,Designator,Qty,MPN,Manufacturer,Footprint,Description,LCSC" \
  --group-by "Value,MPN,Footprint,LCSC" --sort-field "Reference" --ref-range-delimiter "" "$SCH"

"$KICAD" pcb export pos \
  --output "$MFG_DIR/controller-pos-raw.csv" \
  --format csv --units mm --side both --exclude-dnp "$PCB"

python3 -c "
import csv
with open('$MFG_DIR/controller-pos-raw.csv') as fin, open('$MFG_DIR/controller-cpl.csv', 'w', newline='') as fout:
    r = csv.DictReader(fin)
    w = csv.writer(fout)
    w.writerow(['Designator', 'Mid X', 'Mid Y', 'Layer', 'Rotation'])
    for row in r:
        lyr = 'T' if row['Side'].lower().startswith('t') else 'B'
        w.writerow([row['Ref'], row['PosX'], row['PosY'], lyr, row['Rot']])
"
rm -f "$MFG_DIR/controller-pos-raw.csv"

"$KICAD" sch export pdf --output "$MFG_DIR/controller-schematic.pdf" "$SCH"
"$KICAD" pcb export step --output "$MFG_DIR/controller.step" --force --subst-models --no-dnp "$PCB"

echo "Manufacturing package exported cleanly to $MFG_DIR"
