#!/usr/bin/env python3
"""Compare a built kernel's Module.symvers against the stock RMX3630 kernel/modules."""
import sys
import collections

def load_symvers(path):
    out = {}
    with open(path, errors="replace") as fh:
        for line in fh:
            parts = line.rstrip("\n").split("\t")
            if len(parts) < 3:
                continue
            try:
                crc = int(parts[0], 16)
            except ValueError:
                continue
            name, module = parts[1], parts[2]
            # prefer vmlinux export over module export
            if name not in out or module == "vmlinux":
                out[name] = (crc, module)
    return out

def load_pairs(path):
    out = {}
    with open(path) as fh:
        for line in fh:
            line = line.strip()
            if not line:
                continue
            name, crc = line.split("\t")
            out[name] = int(crc, 16)
    return out

def load_refs(path):
    out = collections.defaultdict(list)
    with open(path) as fh:
        for line in fh:
            line = line.strip()
            if not line:
                continue
            module, name, crc = line.split("\t")
            out[module].append((name, int(crc, 16)))
    return out

def main():
    built_path = sys.argv[1]
    stock_symvers = sys.argv[2]
    expected_dir = sys.argv[3]
    built = load_symvers(built_path)
    stock = load_symvers(stock_symvers)
    required = load_pairs(expected_dir + "/stock_kernel_required.tsv")
    refs = load_refs(expected_dir + "/stock_module_versions.tsv")

    stock_vmlinux = {n: c for n, (c, m) in stock.items() if m == "vmlinux"}
    built_vmlinux = {n: c for n, (c, m) in built.items() if m == "vmlinux"}

    print("== full vmlinux export comparison ==")
    print(f"stock vmlinux exports: {len(stock_vmlinux)}")
    print(f"built vmlinux exports: {len(built_vmlinux)}")
    common = set(stock_vmlinux) & set(built_vmlinux)
    same = [n for n in common if stock_vmlinux[n] == built_vmlinux[n]]
    diff = [n for n in common if stock_vmlinux[n] != built_vmlinux[n]]
    only_stock = set(stock_vmlinux) - set(built_vmlinux)
    only_built = set(built_vmlinux) - set(stock_vmlinux)
    print(f"  same CRC: {len(same)}")
    print(f"  different CRC: {len(diff)}")
    print(f"  only in stock: {len(only_stock)}")
    print(f"  only in built: {len(only_built)}")

    # symbols required by stock modules that the stock kernel itself exports
    req_kernel = {n: c for n, c in required.items() if n in stock_vmlinux}
    req_module = {n: c for n, c in required.items() if n not in stock_vmlinux}
    print()
    print("== stock-module-required symbols exported by stock vmlinux ==")
    print(f"required from vmlinux: {len(req_kernel)}")
    ok, mism, miss = [], [], []
    for n, c in req_kernel.items():
        e = built_vmlinux.get(n)
        if e is None:
            miss.append(n)
        elif e != c:
            mism.append((n, c, e))
        else:
            ok.append(n)
    print(f"  match: {len(ok)}  mismatch: {len(mism)}  missing: {len(miss)}")
    if mism:
        print("  mismatches (symbol, stock, built):")
        for n, c, e in sorted(mism)[:200]:
            print(f"    {n}: stock {c:08x} built {e:08x}")
    if miss:
        print("  missing:", ", ".join(sorted(miss)[:100]))

    # symbols required by stock modules that stock modules export themselves
    print()
    print("== stock-module-required symbols exported by stock modules ==")
    print(f"required from modules: {len(req_module)}")
    ok2, mism2, miss2 = [], [], []
    for n, c in req_module.items():
        e = built.get(n)
        if e is None:
            miss2.append(n)
        elif e[0] != c:
            mism2.append((n, c, e[0], e[1]))
        else:
            ok2.append(n)
    print(f"  match: {len(ok2)}  mismatch: {len(mism2)}  missing: {len(miss2)}")
    if mism2:
        print("  mismatches (symbol, stock, built, built-by):")
        for n, c, e, m in sorted(mism2)[:100]:
            print(f"    {n}: stock {c:08x} built {e:08x} ({m})")
    if miss2:
        print("  missing:", ", ".join(sorted(miss2)[:100]))

    # per-module impact
    bad = []
    for module, entries in refs.items():
        mm = []
        for n, c in entries:
            if n in req_kernel:
                e = built_vmlinux.get(n)
                if e is None:
                    mm.append((n, "missing"))
                elif e != c:
                    mm.append((n, "crc"))
        if mm:
            bad.append((module, mm))
    bad.sort(key=lambda x: (-len(x[1]), x[0]))
    print()
    print(f"stock modules that would fail to load: {len(bad)} / {len(refs)}")
    for module, mm in bad[:60]:
        print(f"  {module}: {len(mm)} [{', '.join(n for n, _ in mm[:6])}]")

    # write full mismatch list for later patching
    with open("crc_mismatches.tsv", "w") as fh:
        for n, c, e in sorted(mism):
            fh.write(f"{n}\t{c:08x}\t{e:08x}\n")
    print("\nwrote crc_mismatches.tsv")

if __name__ == "__main__":
    main()
