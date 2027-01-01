#!/usr/bin/env python3
"""Repack the stock RMX3630 boot.img with a new kernel Image (gzip) and AVB hash footer."""
import os
import struct
import subprocess
import sys

PAGE = 4096
PARTITION_SIZE = 64 * 1024 * 1024


def align(x, a=PAGE):
    return (x + a - 1) // a * a


def main():
    stock_path, image_path, out_dir = sys.argv[1], sys.argv[2], sys.argv[3]
    avbtool = sys.argv[4]
    key = sys.argv[5]
    os.makedirs(out_dir, exist_ok=True)

    stock = open(stock_path, "rb").read()
    assert stock[:8] == b"ANDROID!", "not an Android boot image"
    ksize, rsize, osver, hsize = struct.unpack_from("<4I", stock, 8)
    header_version = struct.unpack_from("<I", stock, 40)[0]
    sig_size = struct.unpack_from("<I", stock, 1580)[0]
    assert header_version == 4 and sig_size == 4096, (header_version, sig_size)
    r0 = PAGE + align(ksize)
    ramdisk = stock[r0:r0 + rsize]
    assert len(ramdisk) == rsize

    image_gz = os.path.join(out_dir, "Image.gz")
    with open(image_gz, "wb") as fh:
        subprocess.run(["gzip", "-9", "-n", "-c", image_path], stdout=fh, check=True)
    kernel = open(image_gz, "rb").read()
    print(f"Image: {os.path.getsize(image_path)} bytes, gzip: {len(kernel)} bytes")

    hdr = bytearray(stock[:PAGE])
    struct.pack_into("<I", hdr, 8, len(kernel))
    # ramdisk_size, os_version, header_size, header_version, cmdline, signature_size stay stock

    raw = bytearray()
    raw += hdr
    raw += kernel
    raw += b"\0" * (align(len(kernel)) - len(kernel))
    raw += ramdisk
    raw += b"\0" * (align(len(ramdisk)) - len(ramdisk))
    raw += b"\0" * sig_size
    raw_path = os.path.join(out_dir, "boot-raw.img")
    open(raw_path, "wb").write(raw)
    print(f"raw boot image: {len(raw)} bytes (stock raw: {struct.unpack_from('>Q', stock[-64:], 12)[0]})")

    out_path = os.path.join(out_dir, "boot.img")
    if os.path.exists(out_path):
        os.remove(out_path)
    subprocess.run([
        sys.executable, avbtool, "add_hash_footer",
        "--image", raw_path,
        "--partition_name", "boot",
        "--partition_size", str(PARTITION_SIZE),
        "--algorithm", "SHA256_RSA2048",
        "--key", key,
        "--prop", "com.android.build.boot.os_version:12",
        "--prop", "com.android.build.boot.security_patch:2025-01-01",
    ], check=True)
    os.replace(raw_path, out_path)
    print(f"boot.img: {os.path.getsize(out_path)} bytes")


if __name__ == "__main__":
    main()
