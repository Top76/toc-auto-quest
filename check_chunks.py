import pathlib, re

d = pathlib.Path(__file__).resolve().parent
MASTER_PATH = d / "auto_quest.lua"
src = MASTER_PATH.read_text(encoding="utf-8")

# Collect all top-level/nested local declarations in full auto_quest.lua
src_clean = re.sub(r"--.*", "", src)
all_locals = set(re.findall(r"\blocal\s+(?:function\s+)?([A-Za-z_]\w*)", src_clean))
for m in re.finditer(r"\blocal\s+([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)+)", src_clean):
    for nm in m.group(1).split(","):
        all_locals.add(nm.strip())

# Collect what E exports in each file
PART_FILES = sorted(
    [p.name for p in d.glob("toc_part*.lua")],
    key=lambda nm: int(re.search(r"toc_part(\d+)\.lua", nm).group(1)),
)
ALL_CHUNKS = ["toc_auto_quest.lua"] + PART_FILES

exported = set()
m_env = re.search(r"getgenv\(\)\.__TocEnv\s*=\s*\{(.*?)\n\}", (d / "toc_auto_quest.lua").read_text(encoding="utf-8"), re.S)
if m_env:
    exported.update(re.findall(r"\b([A-Za-z_]\w*)\s*=", m_env.group(1)))
for fn in PART_FILES:
    txt = (d / fn).read_text(encoding="utf-8")
    for line in txt.splitlines():
        if line.startswith("E.") and "=" in line:
            exported.update(re.findall(r"E\.([A-Za-z_]\w*)", line.split("=")[0]))

# Better: inspect each chunk independently with per-chunk local scope + check every identifier >= 1 call or reference
for fn in ALL_CHUNKS:
    txt = (d / fn).read_text(encoding="utf-8")
    # check all E.foo reads in header
    e_reads = set(re.findall(r"\bE\.([A-Za-z_]\w*)\b", "\n".join(txt.splitlines()[:25])))
    missing_from_e = sorted(e_reads - exported)

    # find any declared locals in this chunk
    c = re.sub(r"--.*", "", txt)
    c = re.sub(r'"(?:\\.|[^"\\])*"', '""', c)
    c = re.sub(r"'(?:\\.|[^'\\])*'", "''", c)
    chunk_locals = set(re.findall(r"\blocal\s+(?:function\s+)?([A-Za-z_]\w*)", c))
    for m in re.finditer(r"\blocal\s+([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)+)", c):
        for nm in m.group(1).split(","):
            chunk_locals.add(nm.strip())
    for m in re.finditer(r"\bfor\s+([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)\s+(?:=|in\b)", c):
        for nm in m.group(1).split(","):
            chunk_locals.add(nm.strip())
    for m in re.finditer(r"function(?:\s+[A-Za-z_]\w*(?:[.:][A-Za-z_]\w*)?)?\s*\(([^)]*)\)", c):
        for p in m.group(1).split(","):
            p = p.strip()
            if p and p != "...":
                chunk_locals.add(p)

    # Check every call `ident(` or direct identifier matching all_locals
    issues = {}
    for ln, line in enumerate(txt.splitlines(), 1):
        lc = re.sub(r"--.*", "", line)
        lc = re.sub(r'"(?:\\.|[^"\\])*"', '""', lc)
        lc = re.sub(r"'(?:\\.|[^'\\])*'", "''", lc)
        for m in re.finditer(r"(?<![.:A-Za-z0-9_])([A-Za-z_]\w*)(?![A-Za-z0-9_])", lc):
            w = m.group(1)
            if w in all_locals and w not in chunk_locals:
                after = lc[m.end():].lstrip()
                if after.startswith("=") and not after.startswith("=="):
                    continue
                issues.setdefault(w, []).append(ln)
    print(f"=== {fn} ===")
    if missing_from_e:
        print("  BAD E.reads:", missing_from_e)
    for k, v in sorted(issues.items()):
        print(f"  MISSING local {k}: lines {v[:8]}")

# Check for cross-chunk forward-declared nil exports (e.g., `local foo` at end of chunk N, `foo = function` in chunk N+1)
bare_decls = {}
for fn in ALL_CHUNKS:
    txt = (d / fn).read_text(encoding="utf-8")
    for line in txt.splitlines():
        m = re.match(r"^local\s+([A-Za-z_]\w*)\s*$", line.strip())
        if m:
            nm = m.group(1)
            # Check if assigned in the same chunk
            if not re.search(rf"\b{re.escape(nm)}\s*=", txt):
                bare_decls[nm] = fn
if bare_decls:
    print("!!! CROSS-CHUNK NIL FORWARD-DECL BUG:", bare_decls)
    raise SystemExit(1)
