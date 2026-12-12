#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Check the Debian test bundle without installing or executing it."""
from pathlib import Path
import sys
import tarfile

source = Path(__file__).resolve().parents[1]
bundle = Path(sys.argv[1]) if len(sys.argv) > 1 else source / "build-riscv64/fllm-debian-riscv64.tar.gz"
with tarfile.open(bundle) as archive:
    files = {m.name.removeprefix("./"): m for m in archive if m.isfile()}
    binaries = set()
    for path, member in files.items():
        assert path.startswith(("usr/", "etc/pam.d/")) or path == "preview-vf2", path
        header = archive.extractfile(member).read(64)
        if header.startswith(b"\x7fELF"):
            assert header[4:6] == b"\x02\x01" and header[18:20] == b"\xf3\0", path
            assert header[48] & 6 == 4, f"{path} does not use the double-float ABI"
            binaries.add(path)
    for exe in ("bin/fllm", "bin/plasma-keyboard", "bin/startplasma-login-wayland",
                "bin/plasma-login-wallpaper", "libexec/plasma-login-greeter",
                "libexec/fllm-memory-supervisor", "libexec/plasmalogin-helper"):
        assert f"usr/{exe}" in binaries, exe
    for directory in ("qml", "plugins"):
        assert any(p.startswith(f"usr/lib/riscv64-linux-gnu/qt6/{directory}/") for p in binaries)
    for policy in (source / "data/pam/debian").glob("plasmalogin*"):
        assert archive.extractfile(files[f"etc/pam.d/{policy.name}"]).read() == policy.read_bytes()
    assert files["preview-vf2"].mode & 0o111
    assert "usr/lib/systemd/system/fllm.service" in files
    assert "usr/lib/systemd/user/plasma-login.service" in files
    assert any(p.endswith("-source.tar.gz") for p in files)
    print(f"PASS: {len(binaries)} riscv64 LP64D binaries, Qt paths, Debian PAM, services and source")
