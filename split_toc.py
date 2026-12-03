import pathlib
import re

d = pathlib.Path(__file__).resolve().parent
MASTER_PATH = d / "auto_quest.lua"
src = MASTER_PATH.read_text(encoding="utf-8")

m1 = "\nlocal GROTTO_NODES = {"
m2 = "\nlocal ensureCaveState"
m3 = "\nlocal function autoOptimizeRoots("
m4 = "\nlocal function tryBreakthrough("
m5 = "\nlocal function evadeLethalBossIfNeeded("
markers = [m1, m2, m3, m4, m5]
idx = [src.find(m) for m in markers]
assert all(x != -1 for x in idx) and idx == sorted(idx), f"markers invalid: {idx}"
i1, i2, i3, i4, i5 = idx

p1_bridge = """

getgenv().__TocEnv = {
    CAVE_ORIGIN = CAVE_ORIGIN, CAVE_ENTRANCE_POS = CAVE_ENTRANCE_POS, CAVE_GALLERY_POS = CAVE_GALLERY_POS,
    MAX_SURFACE_RADIUS = MAX_SURFACE_RADIUS, R = R, RARITY_RANK = RARITY_RANK, Remotes = Remotes,
    SEA_Y = SEA_Y, SECT_HALL_DOOR = SECT_HALL_DOOR, SECT_HALL_LAND = SECT_HALL_LAND, WORLD_CENTER = WORLD_CENTER,
    buildNavExcludes = buildNavExcludes, clearFlightAttrs = clearFlightAttrs, computeGridPath = computeGridPath,
    ensureFlight = ensureFlight, ensureWaterRunning = ensureWaterRunning, findEscapePoint = findEscapePoint,
    firePillPause = firePillPause, getChar = getChar, getDangerMobs = getDangerMobs, getFlightSkillId = getFlightSkillId,
    hasFlightClearance = hasFlightClearance, isActivelyTraining = isActivelyTraining, isCavePos = isCavePos,
    isCrawlZonePos = isCrawlZonePos, isFlightBusyOrResidual = isFlightBusyOrResidual, isFlyingNow = isFlyingNow, isInCaveNow = isInCaveNow,
    isInTrialOrBreakthrough = isInTrialOrBreakthrough, isInWaterForDash = isInWaterForDash,
    isInsideSectHall = isInsideSectHall, isLegitAnchor = isLegitAnchor, isTrappedInGeometry = isTrappedInGeometry,
    leaveStation = leaveStation, lp = lp, pillMatchesStat = pillMatchesStat, rayCeiling = rayCeiling,
    rayCollidable = rayCollidable, rayFloor = rayFloor, rescueIfUnderground = rescueIfUnderground,
    resolvePath = resolvePath, safeInvoke = safeInvoke, safeRequestStreamAround = safeRequestStreamAround,
    scanBestDirection = scanBestDirection, setFlightBKey = setFlightBKey, setFlightWKey = setFlightWKey,
    sphereCollidable = sphereCollidable, state = state, syncAutoPausePills = syncAutoPausePills,
    toVec3 = toVec3, touchLoopBeat = touchLoopBeat, unstickAnchor = unstickAnchor,
}"""

p2_head = """local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local HttpService,Players,ReplicatedStorage=game:GetService("HttpService"),game:GetService("Players"),game:GetService("ReplicatedStorage")
local R,Remotes,SEA_Y,buildNavExcludes,clearFlightAttrs,ensureFlight,getChar,getDangerMobs,getFlightSkillId,isCavePos=E.R,E.Remotes,E.SEA_Y,E.buildNavExcludes,E.clearFlightAttrs,E.ensureFlight,E.getChar,E.getDangerMobs,E.getFlightSkillId,E.isCavePos
local isCrawlZonePos,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,isInsideSectHall,lp,rayCeiling,rayCollidable,rayFloor=E.isCrawlZonePos,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.isInsideSectHall,E.lp,E.rayCeiling,E.rayCollidable,E.rayFloor
local safeInvoke,scanBestDirection,setFlightBKey,setFlightWKey,sphereCollidable,state,syncAutoPausePills,touchLoopBeat=E.safeInvoke,E.scanBestDirection,E.setFlightBKey,E.setFlightWKey,E.sphereCollidable,E.state,E.syncAutoPausePills,E.touchLoopBeat

"""

p2_bridge = """

E.autoSaveNearestShrine,E.closeShrinePanel,E.computeCaveWaypoints,E.computeLearnedWaypoints,E.getPromptPos,E.getShrineCatalog,E.isFlightSegmentClear=autoSaveNearestShrine,closeShrinePanel,computeCaveWaypoints,computeLearnedWaypoints,getPromptPos,getShrineCatalog,isFlightSegmentClear
E.isRouteSegmentClear,E.linkGraphNodes,E.maybeAutoCaveFlightFloatingSword,E.penalizeRouteEdge,E.recordLearnedRoute,E.stepFlightControl=isRouteSegmentClear,linkGraphNodes,maybeAutoCaveFlightFloatingSword,penalizeRouteEdge,recordLearnedRoute,stepFlightControl
E.tryShrineFastTravel,E.trySmartRespawnReturn=tryShrineFastTravel,trySmartRespawnReturn"""

p3_head = """local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ProximityPromptService,ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ProximityPromptService"),game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local CAVE_ENTRANCE_POS,MAX_SURFACE_RADIUS,R,RARITY_RANK,Remotes,SEA_Y,SECT_HALL_DOOR,SECT_HALL_LAND=E.CAVE_ENTRANCE_POS,E.MAX_SURFACE_RADIUS,E.R,E.RARITY_RANK,E.Remotes,E.SEA_Y,E.SECT_HALL_DOOR,E.SECT_HALL_LAND
local WORLD_CENTER,buildNavExcludes,clearFlightAttrs,computeCaveWaypoints,computeGridPath,computeLearnedWaypoints,ensureFlight,ensureWaterRunning=E.WORLD_CENTER,E.buildNavExcludes,E.clearFlightAttrs,E.computeCaveWaypoints,E.computeGridPath,E.computeLearnedWaypoints,E.ensureFlight,E.ensureWaterRunning
local findEscapePoint,getChar,getDangerMobs,getPromptPos,hasFlightClearance,isCavePos,isFlightBusyOrResidual,isFlightSegmentClear=E.findEscapePoint,E.getChar,E.getDangerMobs,E.getPromptPos,E.hasFlightClearance,E.isCavePos,E.isFlightBusyOrResidual,E.isFlightSegmentClear
local isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,isInWaterForDash,isInsideSectHall,isRouteSegmentClear,isTrappedInGeometry,leaveStation=E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.isInWaterForDash,E.isInsideSectHall,E.isRouteSegmentClear,E.isTrappedInGeometry,E.leaveStation
local linkGraphNodes,lp,maybeAutoCaveFlightFloatingSword,penalizeRouteEdge,rayCeiling,rayCollidable,rayFloor,recordLearnedRoute=E.linkGraphNodes,E.lp,E.maybeAutoCaveFlightFloatingSword,E.penalizeRouteEdge,E.rayCeiling,E.rayCollidable,E.rayFloor,E.recordLearnedRoute
local rescueIfUnderground,safeInvoke,safeRequestStreamAround,scanBestDirection,state,stepFlightControl,touchLoopBeat,tryShrineFastTravel=E.rescueIfUnderground,E.safeInvoke,E.safeRequestStreamAround,E.scanBestDirection,E.state,E.stepFlightControl,E.touchLoopBeat,E.tryShrineFastTravel
local trySmartRespawnReturn,unstickAnchor=E.trySmartRespawnReturn,E.unstickAnchor

"""

p3_bridge = """

E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.claimAllRewards=autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,claimAllRewards
E.ensureCaveState,E.equipBestRoots,E.talkToNpc,E.travelTo,E.triggerPrompt=ensureCaveState,equipBestRoots,talkToNpc,travelTo,triggerPrompt"""

p4_head = """local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local R,Remotes,SEA_Y,autoEquipBestTitle,autoOptimizeBloodline,buildNavExcludes,clearFlightAttrs=E.R,E.Remotes,E.SEA_Y,E.autoEquipBestTitle,E.autoOptimizeBloodline,E.buildNavExcludes,E.clearFlightAttrs
local ensureCaveState,ensureFlight,equipBestRoots,firePillPause,getChar,isActivelyTraining,isFlightBusyOrResidual,isInCaveNow=E.ensureCaveState,E.ensureFlight,E.equipBestRoots,E.firePillPause,E.getChar,E.isActivelyTraining,E.isFlightBusyOrResidual,E.isInCaveNow
local isInTrialOrBreakthrough,leaveStation,lp,pillMatchesStat,rayFloor,safeInvoke,setFlightWKey,state=E.isInTrialOrBreakthrough,E.leaveStation,E.lp,E.pillMatchesStat,E.rayFloor,E.safeInvoke,E.setFlightWKey,E.state
local toVec3,touchLoopBeat,travelTo,triggerPrompt=E.toVec3,E.touchLoopBeat,E.travelTo,E.triggerPrompt

"""

p4_bridge = """

E.autoOptimizeRoots,E.autoUpgradeMeridians,E.checkMerchantForManuals,E.clearTrialFlightAttrs,E.ensurePillBuff,E.equipBestManual,E.evalTrialHazards=autoOptimizeRoots,autoUpgradeMeridians,checkMerchantForManuals,clearTrialFlightAttrs,ensurePillBuff,equipBestManual,evalTrialHazards
E.hasAffordableManualUpgrade,E.maybeMeasureStele,E.seekAndAttemptTribulation,E.setTrialBlock,E.stepDuelTrial,E.stepFlightTrial=hasAffordableManualUpgrade,maybeMeasureStele,seekAndAttemptTribulation,setTrialBlock,stepDuelTrial,stepFlightTrial
E.stepMountainTrial,E.stepTraversePlatforms=stepMountainTrial,stepTraversePlatforms"""

p5_head = """local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local MAX_SURFACE_RADIUS,R,Remotes,SEA_Y,WORLD_CENTER,autoEquipBestTitle,autoOptimizeBloodline,autoSaveNearestShrine=E.MAX_SURFACE_RADIUS,E.R,E.Remotes,E.SEA_Y,E.WORLD_CENTER,E.autoEquipBestTitle,E.autoOptimizeBloodline,E.autoSaveNearestShrine
local autoUpgradeMeridians,claimAllRewards,clearTrialFlightAttrs,ensureCaveState,ensureFlight,ensurePillBuff,equipBestManual,equipBestRoots=E.autoUpgradeMeridians,E.claimAllRewards,E.clearTrialFlightAttrs,E.ensureCaveState,E.ensureFlight,E.ensurePillBuff,E.equipBestManual,E.equipBestRoots
local evalTrialHazards,getChar,getDangerMobs,hasAffordableManualUpgrade,isCavePos,isFlightBusyOrResidual,isFlyingNow,isInCaveNow=E.evalTrialHazards,E.getChar,E.getDangerMobs,E.hasAffordableManualUpgrade,E.isCavePos,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow
local isInTrialOrBreakthrough,isLegitAnchor,leaveStation,lp,rayFloor,rescueIfUnderground,resolvePath,safeInvoke=E.isInTrialOrBreakthrough,E.isLegitAnchor,E.leaveStation,E.lp,E.rayFloor,E.rescueIfUnderground,E.resolvePath,E.safeInvoke
local safeRequestStreamAround,seekAndAttemptTribulation,setTrialBlock,state,stepDuelTrial,stepFlightTrial,stepMountainTrial,stepTraversePlatforms=E.safeRequestStreamAround,E.seekAndAttemptTribulation,E.setTrialBlock,E.state,E.stepDuelTrial,E.stepFlightTrial,E.stepMountainTrial,E.stepTraversePlatforms
local syncAutoPausePills,toVec3,touchLoopBeat,travelTo,triggerPrompt=E.syncAutoPausePills,E.toVec3,E.touchLoopBeat,E.travelTo,E.triggerPrompt

"""

p5_bridge = """

E.SAFEZONE_SHRINE_POS,E.castSkill,E.castSkillFast,E.collectMapChests,E.collectReadyBosses,E.ensureCombatBuffs=SAFEZONE_SHRINE_POS,castSkill,castSkillFast,collectMapChests,collectReadyBosses,ensureCombatBuffs
E.farmStonesForManual,E.fireSkillRemote,E.getUnlockedStations,E.hasReadyMapChest,E.isBossMob,E.isCharSkillReady,E.pickFastestStatToFarm=farmStonesForManual,fireSkillRemote,getUnlockedStations,hasReadyMapChest,isBossMob,isCharSkillReady,pickFastestStatToFarm
E.refreshSkillMeta,E.setCombatBlock,E.shouldFarmStonesForManual,E.stopCombatBuffs,E.trainAtStation,E.trainWithTool=refreshSkillMeta,setCombatBlock,shouldFarmStonesForManual,stopCombatBuffs,trainAtStation,trainWithTool
E.tryBreakthrough=tryBreakthrough"""

p6_head = """local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local CoreGui,ReplicatedStorage,RunService=game:GetService("CoreGui"),game:GetService("ReplicatedStorage"),game:GetService("RunService")
local CAVE_ENTRANCE_POS,CAVE_GALLERY_POS,R,SAFEZONE_SHRINE_POS,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots=E.CAVE_ENTRANCE_POS,E.CAVE_GALLERY_POS,E.R,E.SAFEZONE_SHRINE_POS,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots
local autoSaveNearestShrine,autoUpgradeMeridians,castSkill,castSkillFast,checkMerchantForManuals,claimAllRewards,clearFlightAttrs,collectMapChests=E.autoSaveNearestShrine,E.autoUpgradeMeridians,E.castSkill,E.castSkillFast,E.checkMerchantForManuals,E.claimAllRewards,E.clearFlightAttrs,E.collectMapChests
local collectReadyBosses,ensureCaveState,ensureCombatBuffs,ensureFlight,equipBestManual,equipBestRoots,farmStonesForManual,fireSkillRemote=E.collectReadyBosses,E.ensureCaveState,E.ensureCombatBuffs,E.ensureFlight,E.equipBestManual,E.equipBestRoots,E.farmStonesForManual,E.fireSkillRemote
local getChar,getDangerMobs,getUnlockedStations,hasReadyMapChest,isBossMob,isCavePos,isCharSkillReady,isFlyingNow,isInCaveNow=E.getChar,E.getDangerMobs,E.getUnlockedStations,E.hasReadyMapChest,E.isBossMob,E.isCavePos,E.isCharSkillReady,E.isFlyingNow,E.isInCaveNow
local isInTrialOrBreakthrough,isInWaterForDash,isLegitAnchor,leaveStation,lp,maybeMeasureStele,pickFastestStatToFarm,rayCollidable=E.isInTrialOrBreakthrough,E.isInWaterForDash,E.isLegitAnchor,E.leaveStation,E.lp,E.maybeMeasureStele,E.pickFastestStatToFarm,E.rayCollidable
local rayFloor,refreshSkillMeta,rescueIfUnderground,resolvePath,safeInvoke,setCombatBlock,shouldFarmStonesForManual,state=E.rayFloor,E.refreshSkillMeta,E.rescueIfUnderground,E.resolvePath,E.safeInvoke,E.setCombatBlock,E.shouldFarmStonesForManual,E.state
local stopCombatBuffs,syncAutoPausePills,talkToNpc,toVec3,touchLoopBeat,trainAtStation,trainWithTool,travelTo=E.stopCombatBuffs,E.syncAutoPausePills,E.talkToNpc,E.toVec3,E.touchLoopBeat,E.trainAtStation,E.trainWithTool,E.travelTo
local triggerPrompt,tryBreakthrough=E.triggerPrompt,E.tryBreakthrough

"""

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

def compact_chunk(text):
    out_lines = []
    for raw in text.replace("\r\n", "\n").splitlines():
        line = strip_lua_comment(raw)
        s = line.lstrip(" ")
        if not s:
            continue
        indent = (len(line) - len(s)) // 4
        out_lines.append((" " if (indent > 0 and s.startswith("local ")) else "") + s)
    return "\n".join(out_lines) + "\n"

p1 = compact_chunk(src[:i1] + p1_bridge)
p2 = compact_chunk(p2_head + src[i1 + 1:i2] + p2_bridge)
p3 = compact_chunk(p3_head + src[i2 + 1:i3] + p3_bridge)
p4 = compact_chunk(p4_head + src[i3 + 1:i4] + p4_bridge)
p5 = compact_chunk(p5_head + src[i4 + 1:i5] + p5_bridge)
p6 = compact_chunk(p6_head + src[i5 + 1:])

chunks = [
    ("toc_auto_quest.lua", p1),
    ("toc_part2.lua", p2),
    ("toc_part3.lua", p3),
    ("toc_part4.lua", p4),
    ("toc_part5.lua", p5),
    ("toc_part6.lua", p6),
]

combined = ["-- TOC Full Auto (all 6 parts combined)\nlocal __r\n"]
for idx_chunk, (name, text) in enumerate(chunks, 1):
    (d / name).write_text(text, encoding="utf-8", newline="\n")
    b = len(text.encode("utf-8"))
    top_locals = len(re.findall(r"^local\s+", text, flags=re.MULTILINE))
    assert b < 63800, f"{name} too big: {b}"
    assert top_locals < 180, f"{name} too many locals: {top_locals}"
    print(f"{name}: {len(text.splitlines())} lines, {b} bytes, {top_locals} top-level locals")
    combined.append(f"-- ===== part {idx_chunk}: {name} =====\n__r = (function(...)\n{text}\nend)()\n")

combined.append("return __r\n")
(d / "toc_all.lua").write_text("".join(combined), encoding="utf-8", newline="\n")
print(f"toc_all.lua: {(d / 'toc_all.lua').stat().st_size} bytes")
