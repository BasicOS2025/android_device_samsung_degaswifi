#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Compatibility entry point for the shared SM-T230 image packer."""

from pathlib import Path
import runpy


device_tree = Path(__file__).resolve().parents[3]
shared_packer = device_tree / "bootimg" / "pack_degas_boot.py"
runpy.run_path(str(shared_packer), run_name="__main__")
