#!/usr/bin/env python3
"""Package the M500 OrangeFox recovery. Run from the OrangeFox source root."""

import argparse
import hashlib
from pathlib import Path
import re
import struct
import subprocess
import tempfile


DEVICE = Path(__file__).resolve().parents[1]
HOST = Path('out/host/linux-x86/bin')
AVB = ['python3', 'external/avb/avbtool.py']
LZ4 = str(HOST / 'lz4')
PAGE_SIZE = 4096
STOCK_OS_VERSION_AND_PATCH = 0x1A00018C  # Android 13.0.0, December 2024
TERMINAL_ENTRIES = {
    'system/etc/terminfo/l', 'system/etc/terminfo/l/linux',
    'system/etc/terminfo/v', 'system/etc/terminfo/v/vt100',
    'system/etc/terminfo/x', 'system/etc/terminfo/x/xterm',
}
REMOVED = {
    'sbin/logcapture.sh', 'sbin/magiskboot', 'sbin/nano',
    'system/bin/update_engine_sideload', 'system/etc/m500-startup-trace',
    'twres/fonts/wqy-microhei.ttf', 'twres/fonts/wqy-microhei_README.txt',
    'twres/translators.txt',
}
CRYPTO_FILES = {
    'system/etc/recovery.fstab',
    'system/etc/vintf/manifest.xml', 'vendor/etc/vintf/manifest.xml',
    'vendor/etc/gpfspath_oem_config.xml',
    'vendor/lib64/libdrmtime.so', 'vendor/lib64/libtime_genoff.so', 'vendor/lib64/libqisl.so',
    'vendor/lib64/librpmb.so', 'vendor/lib64/libgpt.so',
    'vendor/lib64/libGPreqcancel_svc.so', 'vendor/lib64/libGPreqcancel.so',
    'vendor/lib64/libGPreqcancel.so.1', 'vendor/lib64/libspl.so', 'vendor/lib64/libssd.so',
    'vendor/lib64/hw/android.hardware.gatekeeper@1.0-impl-qti.so',
    'vendor/lib64/hw/vendor.qti.hardware.qteeconnector@1.0-impl.so',
}
CRYPTO_SERVICES = {
    'android.hardware.security.keymint-service-qti.rc',
    'android.hardware.gatekeeper@1.0-service-qti.rc',
    'qseecomd.rc',
    'vendor.qti.hardware.qteeconnector@1.0-service.rc',
}


def align(size, boundary=4):
    return (size + boundary - 1) & ~(boundary - 1)


def read_image(path):
    with path.open('rb') as stream:
        header = bytearray(stream.read(PAGE_SIZE))
        kernel_size, ramdisk_size = struct.unpack_from('<II', header, 8)
        version = struct.unpack_from('<I', header, 40)[0]
        if header[:8] != b'ANDROID!' or kernel_size != 0 or version != 4:
            raise ValueError('Expected a kernel-less Android boot v4 recovery image')
        payload = stream.read(ramdisk_size)
        stream.read(align(ramdisk_size, PAGE_SIZE) - ramdisk_size)
        signature = stream.read(struct.unpack_from('<I', header, 1580)[0])
        if any(signature):
            raise ValueError('Expected an unsigned v4 boot signature region')
    return header, subprocess.check_output([LZ4, '-dqc'], input=payload), signature


def entries(archive):
    offset = 0
    while True:
        header = archive[offset:offset + 110]
        if header[:6] != b'070701':
            raise ValueError('Expected a newc recovery archive')
        size = int(header[54:62], 16)
        name_end = offset + 110 + int(header[94:102], 16)
        name = archive[offset + 110:name_end - 1].decode()
        data_start = align(name_end)
        end = align(data_start + size)
        yield name, header, archive[data_start:data_start + size], archive[offset:end]
        if name == 'TRAILER!!!':
            if any(archive[end:]):
                raise ValueError('Unexpected data after archive trailer')
            return
        offset = end


def entry(name, header, data):
    path = name.encode() + b'\0'
    header = header[:54] + f'{len(data):08x}'.encode() + header[62:94] + f'{len(path):08x}'.encode() + header[102:]
    metadata = header + path
    return metadata + bytes(-len(metadata) % 4) + data + bytes(-len(data) % 4)


def init_with_adb(data):
    stock = b'service adbd /system/bin/adbd --root_seclabel=u:r:su:s0 --device_banner=recovery'
    if data.count(stock) != 1:
        raise ValueError('OrangeFox ADB service differs from the expected base')
    data = data.replace(stock, b'service adbd /system/bin/adbd --device_banner=recovery')
    data, removed = re.subn(
        rb'^on (?:property:ro.debuggable=1|fs && property:ro.debuggable=1)\n(?:[ \t]+[^\n]+\n)+',
        b'', data, flags=re.M,
    )
    action = b'on property:sys.usb.config=adb && property:sys.usb.ffs.ready=1 && property:sys.usb.configfs=1\n'
    adb_mount = b'mount functionfs adb /dev/usb-ffs/adb uid=2000,gid=2000'
    if removed != 2 or data.count(action) != 1 or data.count(adb_mount) != 1:
        raise ValueError('OrangeFox FunctionFS triggers differ from the expected base')
    data = data.replace(adb_mount, adb_mount + b',no_disconnect=1')
    return data.replace(action, action + b'    wait /sys/class/udc/${sys.usb.controller} 5\n')


def crypto_properties(data):
    values = {
        b'ro.build.version.release': b'14',
        b'ro.build.version.security_patch': b'2025-09-03',
        b'ro.vendor.build.security_patch': b'2024-12-05',
    }
    # These values match the system and vendor images tested on the M500.
    for key, value in values.items():
        data, count = re.subn(rb'^' + re.escape(key) + rb'=.*$', key + b'=' + value, data, flags=re.M)
        if not count:
            data += b'\n' + key + b'=' + value + b'\n'
    return data


def repack(archive, recovery_binary):
    files = {name for name, _, _, _ in entries(archive)}
    required = {'system/bin/recovery', 'system/bin/adbd', 'system/etc/init/hw/init.rc',
                'init.recovery.usb.rc', 'init.recovery.qcom.rc', 'twres/ui.xml'}
    if missing := required - files:
        raise ValueError(f'Missing expected recovery entries: {sorted(missing)}')

    rebuilt = bytearray()
    root = DEVICE / 'recovery/root'
    overlays = ({f'vendor/etc/init/{name}' for name in CRYPTO_SERVICES}
                | {'vendor/lib64/libion.so'} | CRYPTO_FILES)
    absent = overlays - files
    next_inode = 1 + max(int(header[6:14], 16) for _, header, _, _ in entries(archive))
    for name, header, data, record in entries(archive):
        if name in REMOVED or (name.startswith('system/etc/terminfo/') and name not in TERMINAL_ENTRIES):
            continue
        if name.startswith('twres/languages/') and name != 'twres/languages/en.xml':
            continue
        if name in overlays:
            record = entry(name, header, (root / name).read_bytes())
        elif name == 'system/bin/recovery' and recovery_binary:
            record = entry(name, header, recovery_binary.read_bytes())
        elif name == 'system/etc/init/hw/init.rc':
            record = entry(name, header, init_with_adb(data))
        elif name == 'init.recovery.usb.rc':
            record = entry(name, header, (DEVICE / 'tools/m500-adb-recovery.rc').read_bytes())
        elif name == 'prop.default':
            record = entry(name, header, crypto_properties(data))
        elif name == 'init.recovery.qcom.rc':
            data = (root / 'init.recovery.qcom.rc').read_bytes()
            data = re.sub(rb'\nservice logcapture /system/bin/sh /sbin/logcapture\.sh\n(?:    [^\n]*\n)+', b'\n', data)
            data += (DEVICE / 'tools/m500-crypto-recovery.rc').read_bytes()
            record = entry(name, header, data)
        if name == 'TRAILER!!!':
            for directory in sorted({str(Path(extra).parent) for extra in absent} - files):
                fields = (next_inode, 0o40755, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0)
                header_data = b'070701' + ''.join(f'{value:08x}' for value in fields).encode()
                rebuilt += entry(directory, header_data, b'')
                next_inode += 1
            for extra in sorted(absent):
                fields = (next_inode, 0o100644, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0)
                extra_header = b'070701' + ''.join(f'{value:08x}' for value in fields).encode()
                rebuilt += entry(extra, extra_header, (root / extra).read_bytes())
                next_inode += 1
        rebuilt += record
    rebuilt += bytes(align(len(rebuilt), 512) - len(rebuilt))
    return rebuilt


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('input', type=Path)
    parser.add_argument('output', type=Path)
    parser.add_argument('--recovery-binary', type=Path,
                        help='replace the recovery binary for an incremental local build')
    args = parser.parse_args()
    checksum = args.output.with_suffix('.img.sha256')
    if args.output.exists() or checksum.exists():
        parser.error('the output image or checksum already exists')
    if args.input.stat().st_size != 100_663_296:
        parser.error('expected a 100,663,296-byte M500 recovery image')

    header, archive, signature = read_image(args.input)
    updated = repack(archive, args.recovery_binary)
    packed = subprocess.check_output([LZ4, '-l', '-12', '--favor-decSpeed', '-qc'], input=updated)
    if len(packed) >= 31 * 1024 * 1024:
        raise ValueError('Compressed ramdisk exceeds the packaging limit')
    struct.pack_into('<I', header, 12, len(packed))
    struct.pack_into('<I', header, 16, STOCK_OS_VERSION_AND_PATCH)

    with tempfile.TemporaryDirectory(prefix='.m500-package-', dir=args.output.parent) as directory:
        candidate = Path(directory) / 'recovery.img'
        with candidate.open('wb') as stream:
            for blob in (header, packed, bytes(-len(packed) % PAGE_SIZE), signature):
                stream.write(blob)
        subprocess.run(AVB + ['add_hash_footer', '--image', str(candidate), '--partition_name',
                              'recovery', '--partition_size', str(args.input.stat().st_size)], check=True)
        subprocess.run(AVB + ['verify_image', '--image', str(candidate)], check=True)
        if read_image(candidate)[1] != updated:
            raise ValueError('Packaged recovery ramdisk failed verification')
        candidate.rename(args.output)

    with args.output.open('rb') as stream:
        digest = hashlib.file_digest(stream, 'sha256').hexdigest()
    with checksum.open('x') as stream:
        stream.write(f'{digest}  {args.output.name}\n')
    print(f'{args.output}: {len(packed)} compressed ramdisk bytes')


if __name__ == '__main__':
    main()
