<div align="center">

```
╔══════════════════════════════════════════════════════════════════╗
║   GTA V LEGACY  ·  PlayStation 2  ·  Los Santos / San Andreas    ║
║   GTA-V-Assets für GTA: San Andreas (PS2) — inoffizieller Mod    ║
╚══════════════════════════════════════════════════════════════════╝
```

**Status:** Closed Alpha · **Ziel:** NTSC-U v1.03 (`SLUS_209.46`) · **Standard:** automatischer **Freeroam**

> Die vollständige, maßgebliche Dokumentation ist die englische **[README.md](README.md)**.
> Diese deutsche Kurzfassung fasst den aktuellen Stand, den Start und den DVD-/OPL-Weg zusammen.

</div>

---

## ▌Schnellstart

```bash
python3 -m pip install -r requirements.txt
python3 build.py --iso "Grand Theft Auto - San Andreas (USA) (v1.03).iso"
```

Ergebnis: **`SLUS_209.46.GTA V Legacy NTSC-U Alpha.iso`** (3,63 GiB).
Auf dem Mac: **`GTA V Legacy PS2 starten.command`** doppelklicken oder `tools/play.sh` nutzen.

Der Build startet **direkt in einen automatischen Los-Santos-Freeroam** – die San-Andreas-Story startet nicht. Kein Menü nötig.

---

## ▌Zwei Skript-Profile

| Profil | Was es ist | Status |
|---|---|---|
| **`freeroam`** (Standard) | Kleines Skript nur mit Standard-Opcodes: Spieler wird erzeugt, Charakter-Modell/Kleidung werden aufgebaut, Welt lädt, Kamera + HUD + Steuerung an, endloses Freeroam. **Stock-PS2-Code** (keine CLEO-Patches) → beste PS2-/OPL-Kompatibilität. | In PCSX2 boot-verifiziert (`Into TheGame`, 3D-Rendering, kein TLB-Absturz, keine Story-Cutscenes). |
| `legacy` | Der komplette GTA-V-Skript-/CLEO-/Overlay-Umbau (Handy, Charakterwechsel, Missionen, Radio). | Erreicht die Engine, stürzt danach aber im Custom-Opcode-/Thread-Stack ab. Nur für Entwicklung: `--main-script legacy`. |

Das Freeroam-Skript liegt in [`src/data/SCRIPT/freeroam.sc`](src/data/SCRIPT/freeroam.sc) und wird zu `MAIN_FREEROAM.SCM` kompiliert.

**Wichtiger Fix:** Der Spieler rendert nur dann korrekt (sonst **grünes Dreieck**), wenn nach `CREATE_PLAYER` die Kleidungs-/Model-Sequenz `GIVE_PLAYER_CLOTHES_OUTSIDE_SHOP` + `BUILD_PLAYER_MODEL` läuft – das ist im aktuellen Freeroam-Skript enthalten.

---

## ▌Voraussetzungen

- Python 3.9+ und `pip install -r requirements.txt`
- Original **GTA: San Andreas (USA, NTSC-U v1.03)** mit `SLUS_209.46`
  - MD5 `c383c015065f8060343032480928d08d` · SHA1 `66cb01a8281cc132e023a1e52afc75d1fad3fbe1`
- ~15 GB freier Speicher; optional PCSX2 2.8.x mit eigener PS2-BIOS-Datei

PAL (`SLES_529.27`) ist vorübergehend deaktiviert (hart codierte NTSC-Adressen in den Overlays).

---

## ▌DVD brennen · echte PS2 · OPL

Das erzeugte Image ist ein **echtes PS2-DVD-Abbild** (UDF + ISO9660-Brücke, Boot-Sektoren, Pfadtabellen LBA 257/259, `PLAYSTATION`-Systemkennung) und wird vom Build selbst verifiziert.

```
Größe ............. 3,63 GiB (3.902.472.192 Bytes)
DVD-R Single Layer  4,707 GB Limit  ->  OK
FAT32-Dateilimit ... 4,295 GB Limit  ->  OK   (USB-OPL)
OPL-Name .......... SLUS_209.46.*    ->  OK
```

**DVD:** `.iso` als **Image** (nicht als entpackte Dateien) mit **4× oder langsamer** auf eine **DVD-R** brennen und prüfen. Eine unmodifizierte PS2 kann gebrannte Medien nicht starten – es braucht **Modchip, FreeDVDBoot oder ESR**.

**OPL (Open PS2 Loader):**

1. Dateiname **`SLUS_209.46.GTA V Legacy NTSC-U Alpha.iso`** beibehalten.
2. **USB:** FAT32 formatieren, ISO in den Ordner `DVD/`, bei Bedarf defragmentieren.
3. **SMB:** Freigabe-Ordner `DVD` mit der ISO.
4. In OPL zunächst alle Kompatibilitätsmodi / GSM auf Standard lassen; Spiel ist NTSC-U.

Das **Freeroam-Profil** ist der beste Hardware-/OPL-Kandidat, weil der riskante CLEO-/`.dep`/`relocator.nm`-Stack dort nicht enthalten ist.

`tools/dvd_ready.sh` prüft Größe, FAT32/DVD-Eignung, OPL-Präfix und MD5.

---

## ▌Werkzeuge & Tests

```bash
python3 -m unittest discover -s tests     # 16 Tests
tools/play.sh                             # ISO in PCSX2 starten
tools/pcsx2_boot_check.sh                 # Log-basierter Boot-/Absturz-Test
tools/pine_capture.py                     # echtes PS2-Frame per PINE/Save-State
tools/compile_scripts.sh                  # gta3sc bauen + freeroam.sc kompilieren
tools/dvd_ready.sh                        # DVD-/OPL-/Checksum-Check
```

---

## ▌Rechtliches & Credits

Kein Spiel und kein BIOS liegen bei. ISO und BIOS müssen aus legal erworbenen eigenen Kopien stammen. Code: MIT (© Daniel Santos; Fortführung baummarder); `mkps2iso` GPL-2.0. GTA/GTA V © Rockstar Games/Take-Two, PS2 © Sony. Inoffizielles Fan-Projekt ohne Zugehörigkeit zu Rockstar, Take-Two oder Sony.
