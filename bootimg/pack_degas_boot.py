#!/usr/bin/env python3
import argparse, hashlib, struct
PAGE = 2048
FDT_MAGIC = bytes([0xd0, 0x0d, 0xfe, 0xed])

def align(n):
    return (n + PAGE - 1) // PAGE * PAGE

def u32(buf, off):
    return struct.unpack_from('<I', buf, off)[0]

def put32(buf, off, value):
    struct.pack_into('<I', buf, off, value)

def main():
    ap = argparse.ArgumentParser(description='Pack Samsung Degas custom boot image')
    ap.add_argument('--template', required=True)
    ap.add_argument('--kernel', required=True)
    ap.add_argument('--ramdisk', required=True)
    ap.add_argument('--out', required=True)
    ap.add_argument('--dtb', action='append', default=[])
    ap.add_argument('--board', default='degaswifi')
    ap.add_argument('--cmdline')
    args = ap.parse_args()
    template = bytearray(open(args.template, 'rb').read())
    if len(template) < PAGE:
        raise SystemExit('template is smaller than one page')
    old_kernel_size = u32(template, 8)
    old_ramdisk_size = u32(template, 16)
    dt_size = u32(template, 32)
    page_size = u32(template, 44) or PAGE
    if page_size != PAGE:
        raise SystemExit('unsupported target page size: %d' % page_size)
    old_dt_start = align(align(PAGE + old_kernel_size) + old_ramdisk_size)
    dt_area = bytearray(template[old_dt_start:old_dt_start + dt_size])
    if len(dt_area) != dt_size:
        raise SystemExit('template dt area truncated')
    slots = []
    pos = 0
    while True:
        at = dt_area.find(FDT_MAGIC, pos)
        if at < 0:
            break
        if at + 8 > len(dt_area):
            break
        size = struct.unpack_from('>I', dt_area, at + 4)[0]
        if size < 40 or at + size > len(dt_area):
            break
        slots.append((at, size))
        pos = at + size
    if args.dtb:
        if len(args.dtb) != len(slots):
            raise SystemExit('expected %d DTBs, got %d' % (len(slots), len(args.dtb)))
        for (at, old_size), path in zip(slots, args.dtb):
            new = open(path, 'rb').read()
            new_size = struct.unpack_from('>I', new, 4)[0] if new[:4] == FDT_MAGIC else len(new)
            if new_size > old_size:
                raise SystemExit('%s is %d bytes, slot is %d' % (path, new_size, old_size))
            dt_area[at:at + old_size] = b'\0' * old_size
            dt_area[at:at + len(new)] = new
    kernel = open(args.kernel, 'rb').read()
    ramdisk = open(args.ramdisk, 'rb').read()
    header = bytearray(template[:PAGE])
    put32(header, 8, len(kernel))
    put32(header, 16, len(ramdisk))
    put32(header, 32, dt_size)
    board = args.board.encode('ascii')[:23]
    header[48:72] = board + b'\0' * (24 - len(board))
    if args.cmdline is not None:
        raw = args.cmdline.encode('ascii')[:512]
        header[72:584] = raw + b'\0' * (512 - len(raw))
    ident = hashlib.sha1(kernel + ramdisk + dt_area).digest()
    header[584:604] = ident
    image = bytes(header) + kernel + b'\0' * (align(len(kernel)) - len(kernel))
    image += ramdisk + b'\0' * (align(len(ramdisk)) - len(ramdisk))
    image += bytes(dt_area)
    open(args.out, 'wb').write(image)
    print('wrote %s (%d bytes), kernel=%d ramdisk=%d dt=%d sha1=%s' % (args.out, len(image), len(kernel), len(ramdisk), dt_size, ident.hex()))
    print('dt-slots=%s' % slots)

if __name__ == '__main__':
    main()
