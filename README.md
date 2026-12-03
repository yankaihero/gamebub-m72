# Irem M72 Arcade Core for Game Bub

An FPGA port of the **Irem M72** arcade hardware core for the **Game Bub (Rev 4)** handheld, adapted from the MiSTer FPGA Arcade-IremM72 core to AMD/Xilinx FPGA architecture.

## Features

- **Cycle-Accurate NEC V30 CPU** running with full microcode ROM support (v30_core).
- **Full-Screen 720x480 Display (Exact 3:2 Fit)**: Native 384x256 output scaled at an exact 15:8 (1.875x) ratio in HandheldTop.scala, filling the entire 720x480 screen without cropping HUD elements.
- **Full Audio Pipeline**: YM2151 (JT51) + sample DAC audio at 48 kHz stereo, with an optional hardware audio filter.
- **SDRAM Architecture**: 32 MB SDRAM (single chip) running at 96 MHz for CPU/tile/sprite/sample ROMs, with work RAM and MCU data in Block RAM.
- **On-Device Settings Menu**: Switch between native **55Hz** and **60Hz** refresh rates and toggle the **Audio Filter** directly from the Game Bub menu.
- **Upright Cabinet Default**: Configured to Upright mode (dip_sw = 16'hFDFF) to prevent automatic cocktail screen flipping.

## Preparing ROMs (`.m72`)

Game Bub uses the `.m72` extension to associate Irem M72 arcade games with this core. A `.m72` file is a single concatenated binary ROM image generated from a **MiSTer `.mra` file** and the matching **MAME `.zip` ROM set** (using the same binary layout as MiSTer / Analogue Pocket).

### How to Generate `.m72` Files

1. Make sure **Python 3** is installed on your PC.
2. Obtain the MiSTer `.mra` file for your game (from the [MiSTer Irem M72 repository](https://github.com/MiSTer-devel/Arcade-IremM72_MiSTer)) along with the corresponding MAME `.zip` ROM set(s).
3. Run the included Python script (`mra2m72.py` / `tools/`):
   ```bash
   python3 mra2m72.py <path/to/game.mra> <path/to/mame_roms> <output.m72>
   
## Tested Games

- *R-Type*
- *Image Fight*

*(Other Irem M72 / M84 board games in single-file .m72 format are supported by the core's memory maps and board configuration header.)*

## Installation

1. Download the latest release ZIP (gamebub-m72-v1.0.0-gamebub_rev4.zip) from the **Releases** page.
2. Extract the yank.m72 folder to the cores/ directory on your Game Bub SD card:
```text
SD:/
└── cores/
    └── yank.m72/
        ├── M72Core-gamebub_rev4.bit
        ├── core.json
        ├── files.json
        └── settings.json
```
3. Place your .m72 ROM files in your Game Bub ROM directory and launch them with the **Irem M72** core.

> **Note:** No copyrighted ROM files are included in this repository or release packages.

## Controls

| Game Bub Button | Arcade Function |
| :--- | :--- |
| **D-Pad** | 8-Way Joystick |
| **B** | Button 1 (Primary Fire / Beam) |
| **A** | Button 2 (Force / Secondary) |
| **Y** | Button 3 |
| **X** | Button 4 |
| **Select** | Coin (1P) |
| **Start** | 1P Start |

## Core Settings

Open the Game Bub in-game menu and select **Settings**:

- **Refresh Rate**: 55Hz (Native) / 60Hz
- **Audio Filter**: Off / On

## Building from Source

### Prerequisites
- Linux / WSL2 (Ubuntu recommended)
- AMD Vivado (2024.x / 2026.1+) in PATH
- Java (JDK 17+) & Mill build tool

### Build Steps
```bash
git clone --recursive https://github.com/yankaihero/gamebub-m72.git
cd gamebub-m72

# If framework is a clean submodule, apply the 720x480 fractional scaling patch:
# git -C framework apply ../patches/handheld_top_fullscreen_scaling.patch

./build_bitstream.sh
```
The compiled bitstream will be generated at:
build/M72Core-gamebub_rev4/M72Core-gamebub_rev4.bit

## Credits & Acknowledgments

- **MiSTer FPGA Arcade-IremM72 Team** (wickerwaka and contributors) for the original Irem M72 RTL and cycle-accurate V30 core.
- **JOTEGO (jt51)** for the YM2151 FM synthesis core.
- **Game Bub** hardware and FPGA framework developers.

## License

This project is licensed under the **GNU General Public License v3.0 (GPL-3.0-or-later)** — matching the upstream MiSTer Arcade-IremM72 core.

### Windows (No Python Required — Recommended)
1. Download `tools/convert_m72.bat`.
2. Place `convert_m72.bat`, your MiSTer `.mra` file(s), and the matching MAME `.zip` ROM sets into the same folder.
3. Double-click `convert_m72.bat`. The converted `.m72` files will be generated in a `rom/` subfolder automatically.

