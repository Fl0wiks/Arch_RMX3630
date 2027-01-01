#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
DIST="$B/dist"
STOCK="/mnt/c/Users/ssbul/.capy/files/file_01MAVMZM4F0W36KNRV27FM1QVY/boot.img"
python3 - "$DIST/boot.img" "$STOCK" <<'PY'
import struct, sys, gzip, zlib, hashlib
new = open(sys.argv[1], 'rb').read()
stock = open(sys.argv[2], 'rb').read()
def parts(d):
    ks, rs = struct.unpack_from('<2I', d, 8)
    k = d[4096:4096+ks]
    r0 = 4096 + ((ks + 4095)//4096)*4096
    r = d[r0:r0+rs]
    return k, r
nk, nr = parts(new)
sk, sr = parts(stock)
print('ramdisk identical to stock:', nr == sr, hashlib.sha256(nr).hexdigest()[:16])
img = gzip.decompress(nk)
print('kernel decompressed:', len(img), 'bytes')
i = img.find(b'Linux version 5.10.209')
print('version:', img[i:i+160].split(b'\0')[0].decode())
j = img.find(b'IKCFG_ST')
cfg = zlib.decompressobj(31).decompress(img[j+8:]).split(b'IKCFG_ED')[0]
for opt in [b'CONFIG_SYSVIPC=y', b'CONFIG_POSIX_MQUEUE=y', b'CONFIG_IPC_NS=y', b'CONFIG_PID_NS=y', b'CONFIG_USER_NS=y', b'CONFIG_DEVTMPFS=y', b'CONFIG_MACVLAN=y', b'CONFIG_IP6_NF_NAT=y', b'CONFIG_NETFILTER_XT_MATCH_ADDRTYPE=y', b'CONFIG_LOCALVERSION="-android12-9-o-gae960139474e"']:
    print(opt.decode(), ':', opt in cfg)
f = new[-64:]
orig, vboff, vbsz = struct.unpack_from('>QQQ', f, 12)
print('avb footer: orig', orig, 'vbmeta_off', vboff, 'vbmeta_size', vbsz, 'file size', len(new))
print('sha256 boot.img:', hashlib.sha256(new).hexdigest())
PY
