# NM-CYD-C5 Retro-Go 14-Button I²C Game Controller

An open-source, SNES-inspired **14-button I²C game controller PCB** designed for the **NM-CYD-C5** (ESP32-C5 "Cheap Yellow Display") and built to work drop-in with the [`nm-cyd-c5` branch of Retro-Go](https://github.com/AshirogiMaxx/retro-go/tree/nm-cyd-c5).

| Front (Top) 3D View | Back (Bottom) 3D View |
| :---: | :---: |
| ![Controller PCB 3D Front View](docs/controller-3d-front.png) | ![Controller PCB 3D Back View](docs/controller-3d-back.png) |

## What It Does

The NM-CYD-C5's built-in XPT2046 resistive panel only supports single-touch input, which makes simultaneous D-pad + action button combos impossible. This board solves that over a single **4-wire 3.3 V I²C bus** (`CN1`) using a **TI PCA9555DB** 16-bit I²C GPIO expander:

- Adds **14 physical tactile buttons**: full 4-way D-pad, `A`/`B`/`X`/`Y` face buttons, `SELECT`/`START`, dedicated `MENU`/`OPTION` keys for Retro-Go, and **90° right-angle `L`/`R` shoulder buttons** on the top edge.
- Supports **full multi-button chords and diagonals** (e.g., Up+Right + A + shoulder) with active-LOW logic and individual hardware pull-ups on every line.
- Works **alongside or instead of** the touchscreen in Retro-Go (`--input both` or `--input i2c`) while leaving SPI (ST7789 display, XPT2046 touch, microSD) and GPIO26 PWM speaker audio untouched.
- Enables the direct **Gamepad** controls profile for SNES in Retro-Go (1:1 mapping for A/B/X/Y, L/R, Start/Select, and D-pad).

---

## Latest Design Overview (`boards/controller/` — Rev 2.0)

The active KiCad 10 design lives in [`boards/controller/`](boards/controller/) (`controller.kicad_pro`, `controller.kicad_sch`, `controller.kicad_pcb`) and targets a clean, single-sided SMD assembly with a classic SNES ergonomic form factor.

### Key Specifications

| Parameter | Value |
| --- | --- |
| **Revision** | Rev 2.0 (KiCad 10.0.8) |
| **Dimensions** | 144.0 mm × 59.0 mm (SNES silhouette matching `control.jpeg`) |
| **Stackup / Finish** | 2-layer FR-4, 1.6 mm thickness, 1 oz copper, green soldermask, lead-free HASL |
| **I²C Expander** | Texas Instruments `PCA9555DB` (SSOP-24, `U1`) |
| **Supply Voltage** | 3.3 V (powered from host `CN1`; green power LED `D1` + `100 nF`/`4.7 µF` decoupling) |
| **Default I²C Address** | `0x20` (7-bit, 100 kHz), configurable `0x20`–`0x27` via solder jumpers `JP1`–`JP3` |
| **Buttons** | 12 × top-actuated 6×6 mm SMD switches (`SW1`–`SW12`) + 2 × 90° right-angle THT shoulder switches (`SW13`, `SW14`) |
| **Host Connectors** | `J1` (1.25 mm Molex PicoBlade), `J2` (1.0 mm JST-SH Qwiic/STEMMA QT), `J3` (2.54 mm 1×5 pin header) |
| **Mounting** | 8 × M2.5 non-plated mounting holes (`H1`–`H8`) |
| **Design Checks** | 0 ERC errors/warnings, 0 DRC violations, 0 unconnected pads |

### Highlights in Rev 2.0

- **Three parallel I²C connector options** (`J1`, `J2`, `J3`) along the top center so you can wire directly to NM-CYD-C5 `CN1` with a 1.25 mm PicoBlade cable, plug in a standard 1.0 mm Qwiic / STEMMA QT cable, or use 2.54 mm DuPont jumpers (with optional `INT_N` interrupt on `J3` pin 5).
- **Forward-facing 90° shoulder triggers** (`SW13` = `L 90°`, `SW14` = `R 90°`) using through-hole C&K `PTS645VL39-2 LFS` switches positioned along the top edge for mechanical strength.
- **No floating inputs**: All 14 button channels have 10 kΩ pull-ups (`R8`–`R21`), unused expander pins `IO1_6`/`IO1_7` are tied HIGH via 10 kΩ (`R22`/`R23`), and `INT_N` is pulled HIGH via `R3` (10 kΩ).
- **Host-friendly I²C pull-ups (`R1`, `R2` DNP)**: The 4.7 kΩ `SDA`/`SCL` pull-up footprints `R1` and `R2` are marked **DNP (Do Not Populate)** because the NM-CYD-C5 already provides `R32`/`R33` on `CN1`. Populate `R1`/`R2` only when connecting to a host without bus pull-ups.
  > **Note:** Earlier prototype notes in `retro-go/docs/NM-CYD-C5-I2C-CONTROLLER.md` refer to the DNP I²C pull-ups as `R15`/`R16` and the 2.54 mm header as `J1`. On Rev 2.0 in `boards/controller/`, the electrical circuit and register map are 100% identical, while the DNP I²C pull-ups are **`R1`/`R2`** and the connectors are **`J1` (1.25 mm), `J2` (Qwiic 1.0 mm), and `J3` (2.54 mm)**.
- **Configurable I²C address (`JP1`–`JP3`)**: `A0`, `A1`, and `A2` are pulled LOW by `R5`–`R7` (10 kΩ) for default address `0x20`. Bridging solder jumpers `JP1` (`A0`), `JP2` (`A1`), or `JP3` (`A2`) to `+3V3` selects `0x20 + 4×A2 + 2×A1 + A0` (`0x20`–`0x27`).
- **Back silkscreen reference & artwork**: All components sit on the top side; the bottom silkscreen features custom octopus artwork flanked by a complete pinout legend (`J1`/`J2`/`J3`, `R1/R2 DNP`) and the 14-button active-LOW I²C bit map.

---

## Wiring & Connector Pinouts

Connect any **one** of `J1`, `J2`, or `J3` to the **CN1** I²C connector on the NM-CYD-C5 (3.3 V logic only):

| Signal | NM-CYD-C5 `CN1` | ESP32-C5 Pin | `J1` (1.25 mm PicoBlade) | `J3` (2.54 mm Header) | `J2` (1.0 mm Qwiic / STEMMA QT) |
| --- | --- | --- | --- | --- | --- |
| **3.3 V** | Pin 1 | 3.3 V | Pin 1 | Pin 1 (square pad) | **Pin 2** |
| **SDA** | Pin 2 | `GPIO9` | Pin 2 | Pin 2 | **Pin 3** |
| **SCL** | Pin 3 | `GPIO8` | Pin 3 | Pin 3 | **Pin 4** |
| **GND** | Pin 4 | GND | Pin 4 | Pin 4 | **Pin 1** |
| **INT_N** | — | *(unused)* | — | Pin 5 *(optional)* | — |

> **Caution:**
> - `J2` follows the standard SparkFun Qwiic / Adafruit STEMMA QT pin order (`1:GND, 2:3V3, 3:SDA, 4:SCL`), which differs from `J1`/`J3`/`CN1` (`1:3V3, 2:SDA, 3:SCL, 4:GND`). Always verify wire-to-pin continuity with power off before connecting.
> - Do **not** plug into the NM-CYD-C5's 4-pin `P1` port (which carries `GPIO4`, `GPIO8`, `GPIO26/SPEAK_IN`, `GND`). Use **`CN1`**.

---

## 14-Button PCA9555DB Bit Map

All buttons are **active-LOW** (`0` = pressed, `1` = released). Retro-Go reads Input Port 0 (`0x00`) and Input Port 1 (`0x01`) in a single 2-byte I²C transaction every ~10 ms (with 2-sample ~20 ms debounce):

| Switch | Label | PCA9555 Pin | Register / Bit | Retro-Go Constant | Function |
| --- | --- | --- | --- | --- | --- |
| `SW1` | `UP` | `IO0_0` (pin 4) | Reg `0x00` / Bit 0 | `RG_KEY_UP` | D-Pad Up |
| `SW2` | `RT` | `IO0_1` (pin 5) | Reg `0x00` / Bit 1 | `RG_KEY_RIGHT` | D-Pad Right |
| `SW3` | `DN` | `IO0_2` (pin 6) | Reg `0x00` / Bit 2 | `RG_KEY_DOWN` | D-Pad Down |
| `SW4` | `LT` | `IO0_3` (pin 7) | Reg `0x00` / Bit 3 | `RG_KEY_LEFT` | D-Pad Left |
| `SW5` | `SELECT` | `IO0_4` (pin 8) | Reg `0x00` / Bit 4 | `RG_KEY_SELECT` | Select |
| `SW6` | `START` | `IO0_5` (pin 9) | Reg `0x00` / Bit 5 | `RG_KEY_START` | Start |
| `SW7` | `MENU` | `IO0_6` (pin 10) | Reg `0x00` / Bit 6 | `RG_KEY_MENU` | Retro-Go Game Menu |
| `SW8` | `OPT` | `IO0_7` (pin 11) | Reg `0x00` / Bit 7 | `RG_KEY_OPTION` | Retro-Go Options |
| `SW9` | `A` | `IO1_0` (pin 13) | Reg `0x01` / Bit 8 | `RG_KEY_A` | Face A |
| `SW10` | `B` | `IO1_1` (pin 14) | Reg `0x01` / Bit 9 | `RG_KEY_B` | Face B |
| `SW11` | `X` | `IO1_2` (pin 15) | Reg `0x01` / Bit 10 | `RG_KEY_X` | Face X |
| `SW12` | `Y` | `IO1_3` (pin 16) | Reg `0x01` / Bit 11 | `RG_KEY_Y` | Face Y |
| `SW13` | `L 90°` | `IO1_4` (pin 17) | Reg `0x01` / Bit 12 | `RG_KEY_L` | Left Shoulder (90° edge) |
| `SW14` | `R 90°` | `IO1_5` (pin 18) | Reg `0x01` / Bit 13 | `RG_KEY_R` | Right Shoulder (90° edge) |
| — | *(spare)* | `IO1_6` (pin 19) | Reg `0x01` / Bit 14 | — | Pulled HIGH (`R22`, 10 kΩ) |
| — | *(spare)* | `IO1_7` (pin 20) | Reg `0x01` / Bit 15 | — | Pulled HIGH (`R23`, 10 kΩ) |

---

## Using with Retro-Go (`nm-cyd-c5`)

This controller is engineered for the **`nm-cyd-c5`** target in **[AshirogiMaxx/retro-go (`nm-cyd-c5` branch)](https://github.com/AshirogiMaxx/retro-go/tree/nm-cyd-c5)** (local checkout: `/Users/rubenponcemartinez/Documents/retro-go`).

### Firmware Driver Configuration

In `components/retro-go/targets/nm-cyd-c5/config.h`, enabling the I²C gamepad configures:

- `RG_GPIO_I2C_SDA = GPIO_NUM_9`, `RG_GPIO_I2C_SCL = GPIO_NUM_8`
- `RG_I2C_CLOCK_HZ = 100000`, `RG_I2C_TIMEOUT_MS = 20`
- `RG_I2C_GPIO_DRIVER = 6` (PCA9555 / PCA9555DB), `RG_I2C_GPIO_ADDR = 0x20`
- All 14 `RG_GAMEPAD_I2C_MAP` entries matching bits `0..13` above (active-LOW).

If the controller is unplugged or absent at boot, Retro-Go keeps running without hanging and retries detection roughly once per second (leaving touch usable in `--input both` mode).

### Build & Flash (ESP-IDF 5.5.3)

`nm-cyd-c5` defaults to `--input touch` when `--input` is omitted, so pass **`--input both`** (touchscreen + I²C gamepad) or **`--input i2c`** (I²C gamepad only):

```sh
# 1. Activate ESP-IDF 5.5.3 (do not use ESP-IDF 6.x)
source ~/.config/espressif/esp-idf-5.5.3.sh
cd ~/Documents/retro-go

# 2. Build the full multi-app image with touchscreen + PCA9555DB gamepad enabled
python rg_tool.py --target nm-cyd-c5 --input both build-img all
# (Or use --input i2c to disable touch polling)

# 3. Identify the serial port and flash the complete .img at 0x0
python -m serial.tools.list_ports
python -m esptool --chip esp32c5 --port /dev/cu.usbmodemXXXX --baud 460800 \
  write_flash --flash_size detect 0x0 retro-go_*_nm-cyd-c5.img
```

For full toolchain setup, flash backup instructions, PWM speaker audio details, and host regression tests (`tools/test_nm_cyd_c5.py` and `tools/test_nm_cyd_c5_i2c.py`), see the Retro-Go repository docs:

- `docs/NM-CYD-C5.md`
- `docs/NM-CYD-C5-I2C-CONTROLLER.md`

---

## Bill of Materials (BOM)

Summary of the populated components in [`mfg/controller/controller-bom.csv`](mfg/controller/controller-bom.csv) (also exported in [`boards/controller/controller.csv`](boards/controller/controller.csv)):

| Designator | Qty | Value / Comment | Footprint | MPN | LCSC | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| `U1` | 1 | `PCA9555DB` | SSOP-24 (`5.3×8.2 mm`, P0.65) | `PCA9555DB` (TI) | `C1542499` | 16-bit I²C GPIO expander |
| `SW1`–`SW12` | 12 | Face / D-Pad / Utility | `SW_SPST_PTS645Sx43SMTR92` | `PTS645SM43SMTR92 LFS` (C&K) | `C221880` | 6×6 mm H4.3 mm SMD tactile |
| `SW13`, `SW14` | 2 | `BTN_L_90DEG`, `BTN_R_90DEG` | `SW_Tactile_SPST_Angled_PTS645Vx39-2LFS` | `PTS645VL39-2 LFS` (C&K) | — | 90° right-angle THT shoulder |
| `J1` | 1 | `CYD_I2C_1.25mm` | Molex PicoBlade 1×4 1.25 mm | `53261-0471` (Molex) | `C240847` | Matches NM-CYD-C5 `CN1` 1:1 |
| `J2` | 1 | `QWIIC_I2C_1.0mm` | JST-SH 1×4 1.00 mm | `SM04B-SRSS-TB(LF)(SN)` (JST) | `C160404` | Qwiic / STEMMA QT |
| `J3` | 1 | `CN1_HDR_2.54` | PinHeader 1×5 2.54 mm Vert | `PZ254V-11-05P` (XFCN) | `C492404` | Pins 1–4 = `CN1`, Pin 5 = `INT_N` |
| `R3`, `R5`–`R23` | 20 | `10kR` | 0603 | `0603WAF1002T5E` (UNI-ROYAL) | `C25804` | Pull-ups (`INT_N`, btns, spares) & `A0`–`A2` pull-downs |
| `R4` | 1 | `1kR` | 0603 | `0603WAF1001T5E` (UNI-ROYAL) | `C21190` | Power LED current limit |
| `R1`, `R2` | 2 | `4.7kR_DNP` | 0603 | — | — | **DNP** for NM-CYD-C5 `CN1` |
| `C1` | 1 | `100nF` | 0603 | `CC0603KRX7R9BB104` (YAGEO) | `C14663` | `U1` VDD decoupling |
| `C2` | 1 | `4.7uF` | 0603 | `CL10A475KO8NNNC` (Samsung) | `C19666` | Bulk 3.3 V decoupling |
| `D1` | 1 | `PWR_GRN` | LED 0603 | `19-217/GHC-YR1S2/3T` (EVERLIGHT) | `C72043` | 3.3 V power indicator |

---

## Repository Structure & Manufacturing Exports

```text
.
├── boards/
│   ├── controller/                 # Latest KiCad 10 design (Rev 2.0)
│   │   ├── controller.kicad_pro    # KiCad project
│   │   ├── controller.kicad_sch    # Schematic
│   │   ├── controller.kicad_pcb    # 2-layer PCB with updated back silkscreen & map
│   │   ├── controller.fab.json     # Fab spec metadata (144x59 mm, 2L, 1.6 mm, HASL)
│   │   ├── controller.csv          # Exported BOM CSV
│   │   └── controller-*.g*         # Latest Gerber layers plotted from KiCad
│   └── controller-all-pos.csv      # Full component placement coordinates
├── docs/
│   ├── controller-3d-front.png     # 3D raytraced top view rendered from KiCad 10
│   └── controller-3d-back.png      # 3D raytraced bottom view (silkscreen artwork & pinout map)
├── mfg/
│   ├── controller/                 # Complete fabrication & assembly package
│   │   ├── export.sh               # Automated KiCad CLI ERC/DRC/Gerber/BOM/CPL/PDF/STEP export
│   │   ├── controller-gerbers.zip  # Zipped Gerbers + Excellon drill files
│   │   ├── controller-bom.csv      # Assembly BOM with MPN & LCSC part numbers
│   │   ├── controller-cpl.csv      # Pick-and-place CPL (excludes DNP)
│   │   ├── controller-schematic.pdf# Rendered schematic PDF
│   │   ├── controller.step         # 3D STEP model for enclosure design
│   │   ├── controller-erc.rpt      # ERC report (0 errors, 0 warnings)
│   │   └── controller-drc.rpt      # DRC report (0 violations, 0 unconnected)
│   └── 20261126-0940/              # Earlier archived fabrication snapshot
└── control.jpeg                    # Mechanical / ergonomic reference image
```

To regenerate all checks and manufacturing files from `boards/controller/` with KiCad 10 CLI:

```sh
./mfg/controller/export.sh
```

---

## Assembly & Bring-Up Checklist

1. **Before powering on**: Confirm `R1`/`R2` are left unpopulated for NM-CYD-C5 `CN1`, `JP1`–`JP3` are open (address `0x20`), there is no short between `3V3` and `GND`, and your cable matches pin 1 (`3V3`) through pin 4 (`GND`) end-to-end.
2. **Power check**: Connect to `CN1` and power the NM-CYD-C5 — `D1` (green `PWR` LED) should illuminate.
3. **Serial log check**: Open the serial monitor (`python rg_tool.py --target nm-cyd-c5 --port /dev/cu.usbmodemXXXX monitor launcher`) and confirm:
   - `I2C driver ready (SDA:9 SCL:8)`
   - `PCA9555 controller connected (CN1, addr:0x20)`
4. **Functional test**: Verify D-pad, `A`/`B`, `MENU`, and `OPTION` in the Retro-Go launcher, then verify `X`/`Y`, `L`/`R`, `SELECT`/`START`, and diagonal + multi-button combos in an SNES game under the **Gamepad** controls profile.
