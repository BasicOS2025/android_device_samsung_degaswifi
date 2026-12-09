#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Build SM-T230 boot/recovery images with the PXA1088 PXA-DT layout.

The table and header layout follow the public SM-T230NU reference linked in
the device-tree README. The packer is an independent Python implementation;
it does not need a stock boot-image template or the reference C utilities.
"""

import argparse
import hashlib
import json
import struct
from pathlib import Path


PAGE_SIZE = 2048
BOOT_HEADER_SIZE = 1640
BOOT_MAGIC = b"ANDROID!"
PXA_DT_MAGIC = b"PXA-DT"
PXA_DT_VERSION = 1
EXPECTED_IDENTITIES = set(
    (platform, revision)
    for platform in (3911, 3912)
    for revision in (1, 2, 3)
)


def align(value, alignment=PAGE_SIZE):
    return (value + alignment - 1) // alignment * alignment


def read_fdt_identity(blob):
    """Read root pxa,rev-id = <platform revision> from a flattened DTB."""
    if len(blob) < 40:
        raise ValueError("DTB is shorter than an FDT header")
    fields = struct.unpack_from(">10I", blob, 0)
    magic, total_size, struct_offset, strings_offset = fields[:4]
    strings_size, struct_size = fields[8:10]
    if magic != 0xD00DFEED:
        raise ValueError("DTB has invalid FDT magic")
    if (total_size > len(blob) or struct_offset + struct_size > total_size or
            strings_offset + strings_size > total_size):
        raise ValueError("DTB has invalid FDT bounds")

    strings = blob[strings_offset:strings_offset + strings_size]
    position = struct_offset
    struct_end = struct_offset + struct_size
    depth = 0
    identity = None

    while position + 4 <= struct_end:
        token = struct.unpack_from(">I", blob, position)[0]
        position += 4
        if token == 1:  # FDT_BEGIN_NODE
            end = blob.find(b"\0", position, struct_end)
            if end < 0:
                raise ValueError("DTB contains an unterminated node name")
            position = align(end + 1, 4)
            depth += 1
        elif token == 2:  # FDT_END_NODE
            if depth == 0:
                raise ValueError("DTB has an unbalanced node end")
            depth -= 1
        elif token == 3:  # FDT_PROP
            if depth == 0 or position + 8 > struct_end:
                raise ValueError("DTB contains an invalid property")
            length, name_offset = struct.unpack_from(">II", blob, position)
            position += 8
            if name_offset >= len(strings):
                raise ValueError("DTB property name is outside its string table")
            name_end = strings.find(b"\0", name_offset)
            if name_end < 0 or position + length > struct_end:
                raise ValueError("DTB property exceeds its structure block")
            name = strings[name_offset:name_end]
            value = blob[position:position + length]
            if depth == 1 and name == b"pxa,rev-id":
                if len(value) != 8:
                    raise ValueError("root pxa,rev-id must contain two cells")
                identity = struct.unpack(">II", value)
            position = align(position + length, 4)
        elif token == 4:  # FDT_NOP
            continue
        elif token == 9:  # FDT_END
            if depth != 0:
                raise ValueError("DTB ended before all nodes were closed")
            if identity is None:
                raise ValueError("DTB root has no pxa,rev-id property")
            return identity
        else:
            raise ValueError("DTB contains an unknown FDT token")

    raise ValueError("DTB has no FDT_END token")


def make_pxa_dt(dtbs):
    entries = []
    seen = set()
    for path in dtbs:
        blob = path.read_bytes()
        identity = read_fdt_identity(blob)
        if identity not in EXPECTED_IDENTITIES:
            raise ValueError("unsupported Wi-Fi DTB identity %r in %s" %
                             (identity, path))
        if identity in seen:
            raise ValueError("duplicate DTB identity %r" % (identity,))
        seen.add(identity)
        entries.append((identity, blob))

    if seen != EXPECTED_IDENTITIES:
        missing = sorted(EXPECTED_IDENTITIES - seen)
        raise ValueError("expected all six Wi-Fi DTBs; missing %r" % missing)
    entries.sort(key=lambda entry: entry[0])

    table_end = 14 + 16 * len(entries) + 4
    dtb_offset = align(table_end)
    table = bytearray(PXA_DT_MAGIC)
    table += struct.pack("<II", PXA_DT_VERSION, len(entries))
    data_blocks = []
    for (platform, revision), blob in entries:
        padded_size = align(len(blob))
        table += struct.pack("<4I", platform, revision, dtb_offset, padded_size)
        data_blocks.append(blob + bytes(padded_size - len(blob)))
        dtb_offset += padded_size
    table += struct.pack("<I", 0)  # PXA-DT table terminator
    table += bytes(align(len(table)) - len(table))
    image = bytes(table) + b"".join(data_blocks)
    return image, [(identity[0], identity[1]) for identity, _ in entries]


def make_boot_image(kernel, ramdisk, dt_image, board, cmdline):
    board_bytes = board.encode("ascii")
    command = cmdline.encode("ascii")
    if len(board_bytes) >= 24:
        raise ValueError("board name must be shorter than 24 ASCII bytes")
    if len(command) > 512 + 1024 - 2:
        raise ValueError("kernel command line is too long for the PXA header")

    base = 0x10000000
    kernel_offset = 0x00008000
    ramdisk_offset = 0x01000000
    second_offset = 0x00F00000
    tags_offset = 0x00000100
    unknown = 0x03000000

    header = bytearray(BOOT_HEADER_SIZE)
    header[:8] = BOOT_MAGIC
    struct.pack_into(
        "<10I", header, 8,
        len(kernel), base + kernel_offset,
        len(ramdisk), base + ramdisk_offset,
        0, base + second_offset,
        len(dt_image), unknown,
        base + tags_offset, PAGE_SIZE,
    )
    header[48:48 + len(board_bytes)] = board_bytes
    # Match pxa1088-mkbootimg: reserve the last primary byte for NUL.
    primary = command[:511]
    extra = command[511:]
    header[72:72 + len(primary)] = primary
    header[616:616 + len(extra)] = extra

    digest = hashlib.sha1()
    for payload in (kernel, ramdisk, b"", dt_image):
        digest.update(payload)
        digest.update(struct.pack("<I", len(payload)))
    header[584:604] = digest.digest()

    page_header = bytes(header) + bytes(PAGE_SIZE - len(header))
    image = page_header
    for payload in (kernel, ramdisk, dt_image):
        image += payload + bytes(align(len(payload)) - len(payload))
    return image


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernel", type=Path, required=True)
    parser.add_argument("--ramdisk", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--dtb", type=Path, action="append", required=True)
    parser.add_argument("--board", default="degaswifi")
    parser.add_argument("--cmdline", default="")
    args = parser.parse_args()

    kernel = args.kernel.read_bytes()
    ramdisk = args.ramdisk.read_bytes()
    dt_image, identities = make_pxa_dt(args.dtb)
    image = make_boot_image(kernel, ramdisk, dt_image, args.board, args.cmdline)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_bytes(image)
    print(json.dumps({
        "output": str(args.out),
        "bytes": len(image),
        "dt_bytes": len(dt_image),
        "dtb_identities": identities,
        "sha256": hashlib.sha256(image).hexdigest(),
    }, indent=2))


if __name__ == "__main__":
    main()

