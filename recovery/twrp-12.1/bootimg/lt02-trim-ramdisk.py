#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Make the recovery ramdisk fit the 12 MiB RECOVERY partition.

Reads the build's xz-compressed newc cpio and
 - drops tools this tablet cannot use (no dynamic partitions, so no fastbootd;
   no EROFS tools, editor or fsck.f2fs needed) and libraries only they used,
 - keeps only a few languages in the localized text images,
then recompresses with the ARM-Thumb filter (host xz: the prebuilt one lacks BCJ).
"""
import struct
import subprocess
import sys
import zlib

XZ = '/usr/bin/xz'
DROP = {
    'system/bin/fastbootd',
    'system/bin/nano',
    'system/bin/mkfs.erofs',
    'system/bin/fsck.erofs',
    'system/bin/dump.erofs',
    'system/bin/sload_f2fs',
    'system/bin/fsck.f2fs',
    'system/bin/resize2fs',
    'system/bin/tune2fs',
    'system/bin/ziptool',
    'system/lib/libncurses_recovery.so',
    'system/lib/liblz4.so',
    'system/lib/libasyncio.so',
    'system/lib/android.hardware.fastboot@1.0.so',
    'system/lib/android.hardware.fastboot@1.1.so',
    'system/lib/android.hardware.fastboot-V1-ndk.so',
    'res/images/fastbootd.png',
}
DROP_PREFIX = ('system/etc/terminfo/', 'system/etc/nano/')
LANGUAGES = ('en', 'nl', 'de', 'fr', 'es', 'it')


def png_chunks(png):
    off = 8
    while off < len(png):
        n, kind = struct.unpack('>I4s', png[off:off + 8])
        yield kind, png[off + 8:off + 8 + n]
        off += 12 + n


def png_rows(png):
    """Decode an 8-bit grayscale, non-interlaced PNG into a list of rows."""
    chunks = list(png_chunks(png))
    w, h, depth, colour, _, _, interlace = struct.unpack('>IIBBBBB', chunks[0][1])
    assert (depth, colour, interlace) == (8, 0, 0), 'unexpected PNG format'
    raw = zlib.decompress(b''.join(d for k, d in chunks if k == b'IDAT'))
    rows, prev = [], bytearray(w)
    for y in range(h):
        kind = raw[y * (w + 1)]
        row = bytearray(raw[y * (w + 1) + 1:(y + 1) * (w + 1)])
        for x in range(w):
            a = row[x - 1] if x else 0
            b = prev[x]
            c = prev[x - 1] if x else 0
            if kind == 1:
                row[x] = (row[x] + a) & 255
            elif kind == 2:
                row[x] = (row[x] + b) & 255
            elif kind == 3:
                row[x] = (row[x] + (a + b) // 2) & 255
            elif kind == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                row[x] = (row[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        rows.append(bytes(row))
        prev = row
    return w, rows


def png_pack(w, rows):
    def chunk(kind, data):
        return struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data))
    return (b'\x89PNG\r\n\x1a\n'
            + chunk(b'IHDR', struct.pack('>IIBBBBB', w, len(rows), 8, 0, 0, 0, 0))
            + chunk(b'IDAT', zlib.compress(b''.join(b'\0' + r for r in rows), 9))
            + chunk(b'IEND', b''))


def trim_localized(png):
    """Each block is a header row (width, height, flag, locale string) and `height` rows."""
    w, rows = png_rows(png)
    keep, y, found = [], 0, []
    while y < len(rows):
        head = rows[y]
        height = head[2] | head[3] << 8
        locale = head[5:head.index(0, 5)].decode('ascii')
        assert 0 < height and y + 1 + height <= len(rows), 'bad localized image'
        if locale.replace('_', '-').split('-')[0] in LANGUAGES:
            keep.extend(rows[y:y + 1 + height])
            found.append(locale)
        y += 1 + height
    assert any(l.startswith('en') for l in found), 'no English text left'
    return png_pack(w, keep)


def entries(data):
    off = 0
    while off < len(data):
        head = data[off:off + 110]
        assert head[:6] in (b'070701', b'070702'), 'not a newc cpio at %d' % off
        size = int(head[54:62], 16)
        namesize = int(head[94:102], 16)
        name = data[off + 110:off + 110 + namesize - 1].decode()
        body = (off + 110 + namesize + 3) & ~3
        yield name, data[off:body], data[body:body + size]
        if name == 'TRAILER!!!':
            return
        off = (body + size + 3) & ~3


def main(src, dst):
    data = subprocess.run([XZ, '-dc', src], check=True, stdout=subprocess.PIPE).stdout
    out, dropped, trimmed = [], 0, 0
    for name, head, body in entries(data):
        if name in DROP or name.startswith(DROP_PREFIX):
            dropped += 1
            continue
        if name.startswith('res/images/') and name.endswith('_text.png'):
            body = trim_localized(body)
            head = head[:54] + b'%08X' % len(body) + head[62:]
            trimmed += 1
        out.append(head + body + b'\0' * (-len(body) % 4))
    cpio = b''.join(out)
    cpio += b'\0' * (-len(cpio) % 512)
    packed = subprocess.run(
        [XZ, '-c', '--check=crc32', '--armthumb', '--lzma2=preset=9e,dict=32MiB'],
        input=cpio, check=True, stdout=subprocess.PIPE).stdout
    with open(dst, 'wb') as f:
        f.write(packed)
    print('recovery ramdisk trimmed: dropped %d entries, %d text images, %d bytes'
          % (dropped, trimmed, len(packed)))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
