import pathlib
import re

d = pathlib.Path(__file__).resolve().parent
MASTER_PATH = d / "auto_quest.lua"
src = MASTER_PATH.read_text(encoding="utf-8")

markers = [
    "\nlocal function isNearStuckPocket(",
    "\nlocal function getPromptPos(",
    "\nlocal function finishDialogue(",
    "\nlocal function checkMerchantForManuals(",
    "\nlocal function getUnlockedStations(",
    "\nlocal BOSS_DROP_DEFS = {",
    "\nlocal function ensureCombatBuffs(",
    "\nlocal function isObjComplete(",
    "\nlocal function hasUrgentUpdate1Work(",
]
idx = [src.find(m) for m in markers]
assert all(x != -1 for x in idx) and idx == sorted(idx), f"markers invalid: {idx}"

# Symbols dynamically looked up via getgenv().__TocEnv at runtime or during live tests
DYNAMIC_EXPORTS = {
    "travelTo", "triggerPrompt", "ensureCaveState", "ensureYellowSpringsState", "tryShrineFastTravel", "evadeLethalBossIfNeeded",
    "isFlyingNow", "ensureFlight", "equipBestManual", "castSkillFast", "castSkill", "isChestAllowed",
    "fightMobs", "huntOpBossDrops", "trainWithTool", "maybeSaveTrainShrine", "periodicTrainMaint",
    "isInsideSectHall", "WORLD_CENTER", "MAX_SURFACE_RADIUS", "buildNavExcludes", "hasFlightClearance",
    "SECT_HALL_DOOR", "SECT_HALL_LAND", "state", "GROTTO_NODES", "computeCaveWaypoints",
    "computeGridPath", "pickClearApproachPos", "CAVE_GALLERY_POS",
    "hasUrgentUpdate1Work", "autoUpgradePathsAndLaws", "grindPathAndLaw",
    "runAutoMining", "runForgeUpgradeCycle", "checkAndMendGear",
    "stepSoulProjection", "getUpdate1Snapshot", "gatherSpiritWood", "ensurePathWeaponReady",
}
SERVICES = [
    "CoreGui", "HttpService", "Players", "ProximityPromptService",
    "ReplicatedStorage", "RunService", "VirtualInputManager",
]


def clean_for_scan(txt):
    c = re.sub(r"--.*", "", txt)
    c = re.sub(r'"(?:\\.|[^"\\])*"', '""', c)
    c = re.sub(r"'(?:\\.|[^'\\])*'", "''", c)
    return c


def top_level_decls(body):
    decls = set()
    for line in body.splitlines():
        if line.startswith("local "):
            lc = clean_for_scan(line)
            m = re.match(r"local\s+function\s+([A-Za-z_]\w*)", lc)
            if m:
                decls.add(m.group(1))
            else:
                m2 = re.match(r"local\s+([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)", lc)
                if m2:
                    for nm in m2.group(1).split(","):
                        decls.add(nm.strip())
    return decls


def chunk_declared_locals(body):
    c = clean_for_scan(body)
    locs = set(re.findall(r"\blocal\s+(?:function\s+)?([A-Za-z_]\w*)", c))
    for m in re.finditer(r"\blocal\s+([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)+)", c):
        for nm in m.group(1).split(","):
            locs.add(nm.strip())
    for m in re.finditer(r"\bfor\s+([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)\s+(?:=|in\b)", c):
        for nm in m.group(1).split(","):
            locs.add(nm.strip())
    for m in re.finditer(r"function(?:\s+[A-Za-z_]\w*(?:[.:][A-Za-z_]\w*)?)?\s*\(([^)]*)\)", c):
        for p in m.group(1).split(","):
            p = p.strip()
            if p and p != "...":
                locs.add(p)
    return locs


def referenced_idents(body):
    refs = set()
    for line in body.splitlines():
        lc = clean_for_scan(line)
        for m in re.finditer(r"(?<![.:A-Za-z0-9_])([A-Za-z_]\w*)(?![A-Za-z0-9_])", lc):
            w = m.group(1)
            after = lc[m.end():].lstrip()
            if after.startswith("=") and not after.startswith("=="):
                continue
            refs.add(w)
    return refs


def strip_lua_comment(line):
    in_q = None
    i, n = 0, len(line)
    while i < n:
        ch = line[i]
        if in_q:
            if ch == "\\":
                i += 2
                continue
            if ch == in_q:
                in_q = None
        else:
            if ch in ('"', "'"):
                in_q = ch
            elif ch == "-" and i + 1 < n and line[i + 1] == "-":
                return line[:i].rstrip()
        i += 1
    return line


SAFE_TIGHT = set(",;(){}[]+*=/<>~%:")


def tighten_code(line):
    out = []
    in_q = None
    i, n = 0, len(line)
    while i < n:
        ch = line[i]
        if in_q:
            out.append(ch)
            if ch == "\\" and i + 1 < n:
                out.append(line[i + 1])
                i += 2
                continue
            if ch == in_q:
                in_q = None
            i += 1
            continue
        if ch in ('"', "'"):
            in_q = ch
            out.append(ch)
            i += 1
            continue
        if ch == " ":
            while i + 1 < n and line[i + 1] == " ":
                i += 1
            prev_c = out[-1] if out else ""
            next_c = line[i + 1] if i + 1 < n else ""
            next2 = line[i + 1:i + 3]
            prev2 = "".join(out[-2:])
            if not out:
                out.append(" ")
            elif prev_c in SAFE_TIGHT or next_c in SAFE_TIGHT:
                if next_c == "[" and prev_c in ("[", "="):
                    out.append(" ")
                elif next_c == "=" and "".join(out).startswith("for "):
                    out.append(" ")
            elif next_c == "-" and prev_c != "-":
                pass
            elif prev_c == "-" and next_c != "-" and (len(out) < 2 or out[-2] != "-"):
                pass
            elif next2 == ".." and not prev_c.isdigit() and prev_c != ".":
                pass
            elif prev2 == ".." and (len(out) < 3 or out[-3] != ".") and next_c != ".":
                pass
            elif prev_c in ('"', "'") and (next_c.isalpha() or next_c == "_"):
                pass
            else:
                out.append(" ")
            i += 1
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def compact_chunk(text):
    out_lines = []
    for raw in text.replace("\r\n", "\n").splitlines():
        line = strip_lua_comment(raw)
        s = line.lstrip(" ")
        if not s:
            continue
        indent = (len(line) - len(s)) // 4
        t = tighten_code(s)
        is_ind_local = (indent > 0 and s.startswith("local "))
        ln = (" " if is_ind_local else "") + t
        if (
            out_lines
            and not ln.startswith("local ")
            and not ln.startswith("E.")
            and not out_lines[-1].startswith("E.")
            and not out_lines[-1].startswith("local E=")
            and len(out_lines[-1]) + len(ln) <= 450
        ):
            prev = out_lines[-1]
            pc, nc = prev[-1], ln[0]
            if is_ind_local and not re.search(r"\breturn\b", clean_for_scan(prev)) or (is_ind_local and prev.endswith("end")):
                if pc in (")", "}", "]", '"', "'"):
                    out_lines[-1] = prev + t
                else:
                    out_lines[-1] = prev + ln
                continue
            if (
                pc in (",", "{", "(", "=", "+", "*")
                or nc in (")", "}", "]", ",", ";")
                or (pc in (")", "}", "]", '"', "'") and (nc.isalpha() or nc == "_"))
            ) and not (nc == "[" and pc in ("[", "=")) and not (pc == "=" and nc == "="):
                out_lines[-1] = prev + ln
                continue
        out_lines.append(ln)
    return "\n".join(out_lines) + "\n"


bounds = [0] + [i + 1 for i in idx] + [len(src)]
bodies = [src[bounds[k]:bounds[k + 1]] for k in range(len(bounds) - 1)]
n_chunks = len(bodies)

defined = [top_level_decls(b) for b in bodies]
all_prev = [set()]
for k in range(1, n_chunks):
    all_prev.append(all_prev[-1] | defined[k - 1])

needed_imports = [([], [])]
for k in range(1, n_chunks):
    locs = chunk_declared_locals(bodies[k])
    refs = referenced_idents(bodies[k])
    imp = (refs - locs) & all_prev[k]
    svcs = (refs - locs) & set(SERVICES)
    imp -= set(SERVICES)
    needed_imports.append((sorted(svcs), sorted(imp)))

needed_by_later = set()
for k in range(1, n_chunks):
    needed_by_later |= set(needed_imports[k][1])

exports = [
    sorted(defined[j] & ((needed_by_later | DYNAMIC_EXPORTS) - set(SERVICES)))
    for j in range(n_chunks - 1)
]

chunk_names = ["toc_auto_quest.lua"] + [f"toc_part{i}.lua" for i in range(2, n_chunks + 1)]

chunks = []
for k, name in enumerate(chunk_names):
    head = ""
    if k > 0:
        svcs, imps = needed_imports[k]
        head = 'local E=assert(getgenv().__TocEnv,"Missing __TocEnv")\n'
        if svcs:
            head += "local " + ",".join(svcs) + "=" + ",".join(f'game:GetService("{s}")' for s in svcs) + "\n"
        for start in range(0, len(imps), 10):
            grp = imps[start:start + 10]
            head += "local " + ",".join(grp) + "=" + ",".join(f"E.{g}" for g in grp) + "\n"
        head += "\n"
    bridge = ""
    if k == 0:
        bridge = "\n\ngetgenv().__TocEnv = {\n    " + ", ".join(f"{x} = {x}" for x in exports[0]) + "\n}"
    elif k < n_chunks - 1 and exports[k]:
        lines_b = []
        for start in range(0, len(exports[k]), 8):
            grp = exports[k][start:start + 8]
            lines_b.append(",".join(f"E.{g}" for g in grp) + "=" + ",".join(grp))
        bridge = "\n\n" + "\n".join(lines_b)
    chunks.append((name, compact_chunk(head + bodies[k] + bridge)))

def count_top_level_locals(text):
    total = 0
    for line in text.splitlines():
        if line.startswith("local function "):
            total += 1
        elif line.startswith("local "):
            lhs = clean_for_scan(line[6:]).split("=", 1)[0]
            total += len([x for x in lhs.split(",") if x.strip()])
    return total


combined = [f"-- TOC Full Auto (all {n_chunks} parts combined)\nlocal __r\n"]
for idx_chunk, (name, text) in enumerate(chunks, 1):
    (d / name).write_text(text, encoding="utf-8", newline="\n")
    b = len(text.encode("utf-8"))
    top_locals = count_top_level_locals(text)
    assert b < 63800, f"{name} too big: {b}"
    assert top_locals < 180, f"{name} too many locals: {top_locals}"
    print(f"{name}: {len(text.splitlines())} lines, {b} bytes, {top_locals} top-level locals")
    combined.append(f"-- ===== part {idx_chunk}: {name} =====\n__r = (function(...)\n{text}\nend)()\n")

combined.append("return __r\n")
(d / "toc_all.lua").write_text("".join(combined), encoding="utf-8", newline="\n")
print(f"toc_all.lua: {(d / 'toc_all.lua').stat().st_size} bytes")
