#!/usr/bin/env python3
"""Parse task_struct layout from llvm-dwarfdump output, resolving anonymous aggregates."""
import re
import sys

lines = open(sys.argv[1]).read().splitlines()

# Find the task_struct DIE
idx = None
base = None
for i, l in enumerate(lines):
    m = re.match(r"^0x[0-9a-f]+:(\s+)DW_TAG_structure_type", l)
    if m:
        for j in range(i, min(i + 6, len(lines))):
            if "DW_AT_name" in lines[j] and "task_struct" in lines[j]:
                idx = i
                base = len(m.group(1))
                break
        if idx is not None:
            break

# Parse DIEs with a stack of (depth, kind, name, offset)
stack = []
members = []
cur = None
for l in lines[idx + 1:]:
    m = re.match(r"^0x[0-9a-f]+:(\s+)(DW_TAG_\w+)", l)
    if m:
        depth = len(m.group(1))
        kind = m.group(2)
        if depth <= base:
            break
        while stack and stack[-1][0] >= depth:
            stack.pop()
        cur = {"depth": depth, "kind": kind, "name": None, "loc": None}
        stack.append((depth, kind, cur))
        continue
    if not stack:
        continue
    top = stack[-1][2]
    if "DW_AT_name" in l:
        mm = re.search(r'"([^"]*)"', l)
        if mm:
            top["name"] = mm.group(1)
    elif "DW_AT_data_member_location" in l:
        mm = re.search(r"\((0x[0-9a-f]+|\d+)\)", l)
        if mm:
            top["loc"] = int(mm.group(1), 0)
    elif "DW_AT_byte_size" in l:
        mm = re.search(r"\((0x[0-9a-f]+|\d+)\)", l)
        if mm:
            top["size"] = int(mm.group(1), 0)

# Walk the tree to compute absolute offsets
def walk(depth, base_off, prefix):
    i = 0
    while i < len(stack):
        i += 1
    return

# Re-parse into a tree
root = {"children": [], "depth": base}
node_stack = [root]
for l in lines[idx + 1:]:
    m = re.match(r"^0x[0-9a-f]+:(\s+)(DW_TAG_\w+)", l)
    if m:
        depth = len(m.group(1))
        kind = m.group(2)
        if depth <= base:
            break
        node = {"kind": kind, "name": None, "loc": None, "size": None, "children": [], "depth": depth}
        while node_stack and node_stack[-1]["depth"] >= depth:
            node_stack.pop()
        node_stack[-1]["children"].append(node)
        node_stack.append(node)
        continue
    if len(node_stack) <= 1:
        continue
    top = node_stack[-1]
    if "DW_AT_name" in l:
        mm = re.search(r'"([^"]*)"', l)
        if mm:
            top["name"] = mm.group(1)
    elif "DW_AT_data_member_location" in l:
        mm = re.search(r"\((0x[0-9a-f]+|\d+)\)", l)
        if mm:
            top["loc"] = int(mm.group(1), 0)
    elif "DW_AT_byte_size" in l:
        mm = re.search(r"\((0x[0-9a-f]+|\d+)\)", l)
        if mm:
            top["size"] = int(mm.group(1), 0)

out = []

def walk(node, base_off, prefix):
    for ch in node["children"]:
        if ch["kind"] == "DW_TAG_member":
            off = base_off + (ch["loc"] or 0)
            name = ch["name"] or "<anon>"
            full = prefix + name
            if ch["children"]:
                walk(ch, off, full + ".")
            else:
                out.append((off, full))
        elif ch["kind"] in ("DW_TAG_union_type", "DW_TAG_structure_type"):
            walk(ch, base_off, prefix)

walk(root, 0, "")
out.sort()
for off, name in out:
    if 3200 <= off <= 3700 or "migration" in name or "pf_io" in name or "sysv" in name or "kabi" in name:
        print("%5d 0x%04x %s" % (off, off, name))
