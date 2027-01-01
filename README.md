<div align="center">

```
╔══════════════════════════════════════════════════════════════════╗
║                                                                  ║
║    ██████╗ ████████╗ █████╗      ██╗   ██╗    ██╗      ██████╗   ║
║   ██╔════╝ ╚══██╔══╝██╔══██╗     ██║   ██║    ██║     ██╔════╝   ║
║   ██║  ███╗   ██║   ███████║     ╚██╗ ██╔╝    ██║     ██║  ███╗  ║
║   ██║   ██║   ██║   ██╔══██║      ╚████╔╝     ██║     ██║   ██║  ║
║   ╚██████╔╝   ██║   ██║  ██║       ╚██╔╝      ███████╗╚██████╔╝  ║
║    ╚═════╝    ╚═╝   ╚═╝  ╚═╝        ╚═╝       ╚══════╝ ╚═════╝   ║
║                                                                  ║
║              L E G A C Y   ·   P L A Y S T A T I O N  2          ║
║        Los Santos  ·  San Andreas  ·  GTA V assets on PS2       ║
╚══════════════════════════════════════════════════════════════════╝
```

![status](https://img.shields.io/badge/status-CLOSED%20ALPHA-orange?style=flat-square)
![target](https://img.shields.io/badge/target-PlayStation%202-003791?style=flat-square&logo=playstation&logoColor=white)
![region](https://img.shields.io/badge/region-NTSC--U%20v1.03%20%C2%B7%20SLUS__209.46-00439c?style=flat-square)
![build](https://img.shields.io/badge/build-Python%203.9%2B-yellow?style=flat-square&logo=python&logoColor=white)
![mode](https://img.shields.io/badge/default%20mode-AUTO%20FREEROAM-39ff14?style=flat-square)

```
  BOOT ............ GTA V Legacy PS2
  DISC ............ SLUS_209.46  ·  NTSC-U v1.03
  PROFILE ......... FREEROAM (auto)
  IMAGE ........... 3.63 GiB  ·  DVD-R / FAT32 READY
  EMULATION ....... PCSX2 2.8.x  [ BOOT-VERIFIED ]
  HARDWARE ........ PS2 + OPL     [ STRUCTURE READY · NEEDS HW TEST ]
```

</div>

---

## ▌00 · BOOT SEQUENCE — QUICK START

```text
[1]  python3 -m pip install -r requirements.txt
[2]  place  Grand Theft Auto - San Andreas (USA) (v1.03).iso  in this folder
[3]  python3 build.py --iso "Grand Theft Auto - San Andreas (USA) (v1.03).iso"
[4]  open   SLUS_209.46.GTA V Legacy NTSC-U Alpha.iso  in PCSX2
            └─ or burn to DVD-R / copy to an OPL USB drive
```

The default build boots **straight into an automatic Los Santos free-roam** — the San Andreas story missions never start. No in-game menu or button is required.

> **Just want to play on this Mac?** Double-click **`GTA V Legacy PS2 starten.command`** on the Desktop, or run `tools/play.sh`.

---

## ▌01 · WHAT THIS IS

**GTA V Legacy** is an unofficial conversion that brings selected **GTA V vehicles, weapons, characters, HUD/phone art, audio and visual assets** to **GTA: San Andreas on the PlayStation 2**. A cross-platform Python tool merges the project files into a compatible retail ISO and writes a bootable PS2 DVD image.

This repository continues the legacy of the original **[DanielSant0s/GTAVLegacy](https://github.com/DanielSant0s/GTAVLegacy)** (build system, asset conversions, PS2 overlays) maintained by **[baummarder](https://github.com/baummarder/GTAVLegacyRW)**.

```
   GTA V  ──assets──▶  GTA: San Andreas (PS2 engine)  ──▶  GTA V Legacy disc
```

It is a **closed alpha**: assets and features are incomplete and crashes are possible. It is not affiliated with Rockstar Games, Take-Two Interactive or Sony.

---

## ▌02 · CURRENT STATUS

| Area | State | Notes |
|---|:--:|---|
| Build pipeline (macOS / Linux / Windows) | ✅ | Pure-Python ISO extractor, IMG writer and bundled `mkps2iso`. |
| Unit / smoke tests | ✅ | `16` tests, incl. a full miniature-ISO build + verify. |
| NTSC-U v1.03 input (`SLUS_209.46`) | ✅ | Checksum-verified release; the only supported region. |
| GTA V boot clips (`VLOGOS.RGM`, `VLOAD.RGM`) | ✅ | Replace the stock SA movies; decode in PCSX2. |
| **`freeroam` script profile** | ✅ | **Default.** Auto-spawns the player, builds the character model, fades into the world; no SA story. Boot-verified in PCSX2. |
| GTA V assets / IMG merge | ✅ | `gta3.img` 16 251 entries (695 replaced), `gta_int.img` 2 478 entries. |
| `legacy` full CLEO script profile | ⚠️ | Boots clips + engine, then hits an R5900/TLB null jump in the custom opcode/thread stack. Kept for development via `--main-script legacy`. |
| PAL (`SLES_529.27`) | ⛔ | Temporarily disabled — hard-coded NTSC addresses in overlays. See `experimental/pal/`. |
| PCSX2 visual QA | 🟡 | Boot/engine/render verified by log + internal frame capture; full in-world texture pass ongoing. |
| Real PS2 / OPL / burned DVD | 🟡 | Image is structurally PS2/OPL-ready and uses stock code in freeroam; **hardware verification still needed**. |

---

## ▌03 · TWO SCRIPT PROFILES

The disc's `DATA/SCRIPT/MAIN.SCM` decides what happens after the logos. The builder offers two profiles:

### 🟢 `freeroam` — default, recommended

A deliberately small, **standard-opcode-only** script compiled from [`src/data/SCRIPT/freeroam.sc`](src/data/SCRIPT/freeroam.sc):

1. fades to black while the area streams,
2. creates the player at the project's Los Santos beach spawn (`223.35, -1753.37, 4.67`),
3. assembles the skinned character from the `PLAYER.IMG` clothes components (`GIVE_PLAYER_CLOTHES_OUTSIDE_SHOP` + `BUILD_PLAYER_MODEL`),
4. loads collision/scene, sets time and camera,
5. fades in with HUD/radar/control enabled and idles in free roam forever.

No mission thread is launched, so the **San Andreas storyline cannot start**. Because it uses the **stock PS2 code overlays** (the custom `INIT.NM`/`FILELOAD.NM`/CLEO stack is removed), it is also the profile closest to retail GTA:SA behaviour on real hardware and OPL.

### 🔴 `legacy` — full mod, development only

The complete GTA V Legacy experience: phone, character switching, custom missions, radio wheel, CLEO opcodes and patched PS2 overlays. It is selected with `--main-script legacy`. In current PCSX2 it reaches `Into TheGame!!!` and then crashes with an `R5900`/TLB null-pointer jump inside the custom script/opcode stack. The native overlays + plugins themselves are stable with the stock `MAIN.SCM`; the fault is in the full custom script.

```bash
python3 build.py --iso "....iso"                         # freeroam (default)
python3 build.py --iso "....iso" --main-script legacy    # full custom script
```

---

## ▌04 · REQUIREMENTS

| Need | Detail |
|---|---|
| **Python** | 3.9 or newer (tested with 3.14 on macOS). |
| **Packages** | `pycdlib`, `py7zr` — installed via `pip install -r requirements.txt`. |
| **Original ISO** | **GTA: San Andreas (USA, NTSC-U v1.03)** — `SLUS_209.46` only. |
| **Disk** | ~15 GB free for ISO + extraction + output. |
| **Emulator (optional)** | PCSX2 2.8.x with your own PS2 BIOS dump. |

The supported input is identified and checksum-checked against:

```text
MD5   c383c015065f8060343032480928d08d
SHA1  66cb01a8281cc132e023a1e52afc75d1fad3fbe1
```

`--allow-modded` skips checksum verification only; PAL and other revisions remain rejected.

---

## ▌05 · BUILD THE ISO

```bash
python3 -m pip install -r requirements.txt

# interactive wizard (drag the ISO into the terminal when asked)
python3 build.py

# or fully non-interactive
python3 build.py --iso "Grand Theft Auto - San Andreas (USA) (v1.03).iso"
```

The wizard/config default is already **freeroam**. `config.ini` exposes the same setting:

```ini
[DEFAULT]
iso_name    = Grand Theft Auto - San Andreas (USA) (v1.03).iso
output      = SLUS_209.46.GTA V Legacy NTSC-U Alpha.iso
project_path = ./src
build_path   = ./build
main_script = freeroam      ; freeroam (stable) | legacy (full custom script)
```

### Build stages

```text
[1/8] preflight ... ISO region + checksum, packages, disk space
[2/8] prepare ..... clean build/ (unless --reuse-build)
[3/8] extract ..... original ISO -> build/
[4/8] overlay ..... src/ + boot clips + script profile + stale-art prune
[5/8] audio ....... join + extract STREAMS.7z.001..085
[6/8] images ...... merge assets into gta3.img / gta_int.img
[7/8] package ..... mkps2iso -> PS2 DVD image (UDF + ISO9660 bridge)
[8/8] verify ...... boot records, path tables LBA 257/259, UDF, files
```

Useful flags: `--only overlay,package,verify`, `--skip audio`, `--reuse-build`, `--clean`, `-v`, `--dry-run`.

> The builder automatically removes stale `*.png/*.psd` source art and any file whose name exceeds the ISO9660 31-character limit from a reused `build/` tree, so incremental repackaging does not break `mkps2iso`.

---

## ▌06 · PLAY

### PCSX2 (Mac / Linux / Windows)

```bash
tools/play.sh                         # launch the built ISO (GUI)
tools/play.sh --nogui                 # headless boot
tools/pcsx2_boot_check.sh             # timed log-based boot/crash test
```

Or open PCSX2 → **Start ISO** → choose `SLUS_209.46.GTA V Legacy NTSC-U Alpha.iso`. PCSX2 needs your own PS2 BIOS dump (e.g. `scph39001.bin` for USA).

- **F8** saves a screenshot to PCSX2's `snaps/`.
- `tools/pine_capture.py` talks to PCSX2's internal **PINE** socket, triggers a save state and extracts its embedded frame — real PS2 images **without** macOS Screen Recording permission.

### macOS double-click

`GTA V Legacy PS2 starten.command` (Desktop) or the repo's `play.command` launches the ISO in the bundled PCSX2.

---

## ▌07 · BURN TO DVD · PLAY ON A REAL PS2 · OPL

The output is a genuine **PS2 DVD image**, not a folder of files: the build writes the UDF volume sequence + anchor, the ISO9660 bridge, the `PLAYSTATION` system identifier and the Type-L/Type-M path tables at sectors **257 / 259**, then re-opens the image to verify them.

```text
Image size ......... 3.63 GiB  (3,902,472,192 bytes)
DVD-R single layer . 4.707 GB limit  ->  OK
FAT32 file limit ... 4.295 GB limit  ->  OK   (USB OPL)
OPL serial prefix .. SLUS_209.46.*   ->  OK
```

Run `tools/dvd_ready.sh [file.iso]` to re-check size, serial, FAT32/DVD fit and MD5.

### 🔥 Burn a DVD

1. Use a **single-layer DVD-R** (DVD+R works on many consoles but DVD-R has the best PS2 compatibility).
2. Burn the `.iso` as an **image** (Disk Utility / ImgBurn / `growisofs`), **not** as extracted files.
3. Burn at **4× or slower** and verify the disc/checksum.
4. An unmodified PS2 cannot run burned discs — you need a **modchip**, **FreeDVDBoot**, or an **ESR-patched** setup.

### 🎮 OPL (Open PS2 Loader)

The recommended no-disc route is OPL from **USB**, **SMB** or **HDD**:

1. Keep the OPL name: **`SLUS_209.46.GTA V Legacy NTSC-U Alpha.iso`** (the `SLUS_209.46.` prefix is required for automatic identification).
2. **USB:** format the drive **FAT32**, place the ISO in the `DVD/` folder, and **defragment** the ISO if your OPL build asks for it. The file fits FAT32's 4 GiB limit.
3. **SMB:** share a `DVD` folder containing the ISO.
4. In OPL leave compatibility modes / GSM at defaults for the first test; the game is **NTSC-U**.

> The **freeroam** profile is the best OPL/hardware candidate because it runs **stock PS2 code overlays** — the custom CLEO/`.dep`/`relocator.nm` stack (the riskiest part on real hardware) is absent. The `legacy` profile's patched overlays contain hard-coded NTSC addresses and are untested on hardware.

---

## ▌08 · SCRIPTING

The game logic lives in `src/data/SCRIPT/`:

| File | Role |
|---|---|
| `freeroam.sc` | **Default entry** — minimal standard-opcode free roam. |
| `MAIN_FREEROAM.SCM` | Compiled binary shipped as `DATA/SCRIPT/MAIN.SCM` in freeroam builds. |
| `main.sc` + `main/` | Full legacy GTA V script source (7 800+ lines) and streamed missions. |
| `MAIN.SCM` / `SCRIPT.IMG` | Pre-compiled legacy script + streamed `.scm` archive. |

Recompile the minimal entry after editing:

```bash
tools/compile_scripts.sh        # builds gta3sc if needed, compiles freeroam.sc
```

`gta3sc` target is `gtasa` with `--guesser -fcleo`; the compiled `.SCM` is committed so normal ISO builds need no compiler.

---

## ▌09 · TOOLBOX

| Tool | Purpose |
|---|---|
| `build.py` / `buildiso.py` | CLI, wizard and the 8 build stages. |
| `imgtool.py` | Streaming VER2 IMG reader/writer (sector-safe). |
| `tools/mkps2iso/{macos,linux-x64,windows-x64}` | Bundled PS2 DVD image writer (GPL-2.0). |
| `tools/play.sh` / `play.command` | Launch the built ISO in PCSX2. |
| `tools/pcsx2_boot_check.sh` | Timed log-based boot / crash test. |
| `tools/pine_capture.py` | Extract a real PS2 frame via PCSX2 PINE + save-state. |
| `tools/dvd_ready.sh` | DVD-R / FAT32 / OPL-name / checksum readiness report. |
| `tools/compile_scripts.sh` | Reproducible `gta3sc` build + script compile. |

---

## ▌10 · TESTS

```bash
python3 -m unittest discover -s tests -v
```

The suite builds a tiny synthetic ISO, runs the full pipeline (extract → overlay → IMG merge → PS2 packaging → verify), checks ISO9660 names, IMG round-trips, region rejection, the freeroam script swap and the boot-movie replacement.

---

## ▌11 · TROUBLESHOOTING

| Symptom | Fix |
|---|---|
| Checksum / region error | Use the exact NTSC-U v1.03 dump; `--allow-modded` only skips the hash, not the region. |
| `File name ... more than 31 characters` | Re-run the overlay/package stage — stale source art is auto-pruned; or use a clean build. |
| Player is a **green triangle** | The player model wasn't assembled — use the current `freeroam` script (includes `GIVE_PLAYER_CLOTHES_*` + `BUILD_PLAYER_MODEL`). |
| White/black screen in OPL | Keep the `SLUS_209.46.` name, default GSM/compat, FAT32 + defrag USB; try the freeroam profile. |
| `Can't Load Module ... IOPAUDIO.IRX` loop in PCSX2 | Close other PCSX2 instances / free the audio device, then relaunch. |
| Legacy profile crashes after logos | Known custom-script/CLEO crash — use default `freeroam`; see `experimental/pal/` for PAL work. |
| Missing radio | Ensure all `STREAMS.7z.001..085` parts are present; the builder joins them automatically. |
| Huge memory/disk use | Audio parts are joined into one temporary `result.7z`; keep ~15 GB free. |

---

## ▌12 · PROJECT LAYOUT

```text
GTAVLegacyRW/
├─ build.py                 # entry point / wizard / CLI
├─ buildiso.py              # the 8 build stages + PS2 packaging
├─ imgtool.py               # VER2 IMG reader/writer
├─ config.ini               # paths + main_script profile
├─ play.command             # macOS double-click launcher
├─ tools/                   # mkps2iso binaries + play/test/capture/dvd scripts
├─ tests/test_smoke.py      # end-to-end synthetic build tests
├─ src/                     # source of truth (copied into the ISO)
│  ├─ data/SCRIPT/          # freeroam.sc + legacy main.sc / MAIN.SCM / SCRIPT.IMG
│  ├─ assets/               # vehicles, weapons, peds, map, radar, vegetation ...
│  ├─ models/  anim/  text/ intro/  audio/
│  ├─ overlays/             # PS2 INIT/FILELOAD/relocator (legacy profile)
│  └─ plugins/              # CLEO .dep modules (legacy profile)
├─ experimental/pal/        # paused PAL investigation
└─ legalize/  music-installer/  sfx-tool/  IMGconsole_32-bit/   # legacy helpers
```

`build/` and output ISOs are generated artifacts and are not the source of truth.

---

## ▌13 · LEGAL & CREDITS

- **GTA: San Andreas** and **GTA V** are © Rockstar Games / Take-Two Interactive. **PlayStation 2** is © Sony Interactive Entertainment.
- This repository contains **no complete game and no BIOS**. You must supply your own legally acquired PS2 game ISO and BIOS dump.
- Code is released under the **MIT License** (© 2023 Daniel Santos; continuation © baummarder). `mkps2iso` is bundled under GPL-2.0 (see `tools/mkps2iso/LICENSE`).
- Credits: **Daniel Santos** (original GTAVLegacy, asset conversion, PS2 overlays), **baummarder** (continuation, Python build, maintenance), **fastman92** (IMG Console legacy), the **mkps2iso** authors, **pycdlib**/**py7zr**, and the **PCSX2** team.
- AI pair-programming co-authors are credited per commit.

---

<div align="center">

```
        ▓▒░  INSERT DISC · PRESS START · LOS SANTOS AWAITS  ░▒▓
```

*Unofficial fan project — not affiliated with Rockstar Games, Take-Two or Sony.*

</div>
