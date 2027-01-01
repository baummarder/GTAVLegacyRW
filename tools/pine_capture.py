#!/usr/bin/env python3
"""Minimal PCSX2 PINE client: wait for boot, save-state, extract its screenshot.

No macOS screen-recording permission is needed because the image is rendered
by PCSX2 itself and stored inside the save state.
"""
from __future__ import annotations

import argparse
import glob
import os
import socket
import struct
import sys
import time
import zipfile
from pathlib import Path

CMD_READ8, CMD_VERSION, CMD_SAVE, CMD_TITLE, CMD_ID, CMD_STATUS = 0, 8, 9, 0xB, 0xC, 0xF


def socket_path() -> str:
    candidates = []
    if os.environ.get("TMPDIR"):
        candidates.append(os.path.join(os.environ["TMPDIR"], "pcsx2.sock"))
    candidates += ["/tmp/pcsx2.sock"]
    candidates += sorted(glob.glob("/var/folders/**/pcsx2.sock", recursive=True))
    for path in candidates:
        if os.path.exists(path):
            return path
    return candidates[0]


def recv_all(sock: socket.socket, timeout: float = 3.0) -> bytes:
    sock.settimeout(timeout)
    data = b""
    try:
        while True:
            chunk = sock.recv(65536)
            if not chunk:
                break
            data += chunk
            if len(data) >= 4:
                total = struct.unpack("<I", data[:4])[0]
                if len(data) >= total:
                    break
    except socket.timeout:
        pass
    return data


def send_cmd(path: str, payload: bytes, read: bool = True) -> bytes:
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
        s.connect(path)
        packet = struct.pack("<I", 4 + len(payload)) + payload
        s.sendall(packet)
        return recv_all(s) if read else b""


def wait_for_socket(path: str, timeout: float = 90) -> None:
    end = time.time() + timeout
    while time.time() < end:
        if os.path.exists(path):
            return
        time.sleep(0.5)
    raise SystemExit(f"PINE socket not found: {path}")


def wait_for_boot(log: Path | None, extra: float, timeout: float = 200) -> None:
    if log is None:
        time.sleep(extra)
        return
    end = time.time() + timeout
    saw = False
    while time.time() < end:
        try:
            text = log.read_text(errors="replace")
        except OSError:
            text = ""
        if "Into TheGame!!!" in text:
            saw = True
            break
        if "TLB Miss" in text or "R5900 Exception" in text:
            raise SystemExit("Game crashed before capture (see log).")
        time.sleep(1.0)
    if not saw:
        print("warning: boot marker not seen; capturing anyway", file=sys.stderr)
    time.sleep(extra)


def newest_state(states_dir: Path, before: set[str], timeout: float = 25) -> Path:
    end = time.time() + timeout
    while time.time() < end:
        files = [p for p in states_dir.glob("*") if p.is_file() and str(p) not in before]
        p2s = [p for p in files if p.suffix.lower() in (".p2s", ".zip")]
        if p2s:
            newest = max(p2s, key=lambda p: p.stat().st_mtime)
            if newest.stat().st_size > 10000:
                return newest
        time.sleep(0.7)
    # fallback: newest p2s regardless
    all_states = sorted(states_dir.glob("*.p2s"), key=lambda p: p.stat().st_mtime)
    if all_states:
        return all_states[-1]
    raise SystemExit(f"No save state appeared in {states_dir}")


def extract_image(state: Path, out: Path) -> Path:
    if zipfile.is_zipfile(state):
        with zipfile.ZipFile(state) as z:
            imgs = [n for n in z.namelist() if n.lower().endswith((".png", ".jpg", ".jpeg", ".bmp"))]
            if imgs:
                name = imgs[0]
                data = z.read(name)
                ext = Path(name).suffix.lower()
                target = out.with_suffix(ext if ext in (".png", ".jpg", ".jpeg", ".bmp") else ".png")
                target.write_bytes(data)
                return target
    # Maybe a sibling screenshot with the same stem.
    for sib in state.parent.glob(state.stem + "*.png"):
        out.write_bytes(sib.read_bytes())
        return out
    raise SystemExit(f"No image found inside {state} (entries: {zipfile.ZipFile(state).namelist() if zipfile.is_zipfile(state) else 'raw'})")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--log", type=Path, default=None)
    ap.add_argument("--states-dir", type=Path,
                    default=Path.home() / "Library/Application Support/PCSX2/sstates")
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--slot", type=int, default=1)
    ap.add_argument("--extra", type=float, default=14.0)
    args = ap.parse_args()

    path = socket_path()
    print("socket:", path)
    wait_for_socket(path)

    try:
        info = send_cmd(path, bytes([CMD_ID]))
        print("ID resp:", info[:120])
        title = send_cmd(path, bytes([CMD_TITLE]))
        print("TITLE resp:", title[:200])
    except OSError as e:
        print("info command failed:", e, file=sys.stderr)

    wait_for_boot(args.log, args.extra)

    before = {str(p) for p in args.states_dir.glob("*")}
    print("sending save-state slot", args.slot)
    send_cmd(path, bytes([CMD_SAVE, args.slot & 0xFF]), read=True)
    state = newest_state(args.states_dir, before)
    print("state:", state, state.stat().st_size, "bytes")
    img = extract_image(state, args.out)
    print("IMAGE:", img, img.stat().st_size, "bytes")


if __name__ == "__main__":
    main()
