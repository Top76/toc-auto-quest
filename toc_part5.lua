local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local MAX_SURFACE_RADIUS,R,Remotes,SEA_Y,WORLD_CENTER,autoEquipBestTitle,autoOptimizeBloodline,autoSaveNearestShrine=E.MAX_SURFACE_RADIUS,E.R,E.Remotes,E.SEA_Y,E.WORLD_CENTER,E.autoEquipBestTitle,E.autoOptimizeBloodline,E.autoSaveNearestShrine
local autoUpgradeMeridians,claimAllRewards,clearTrialFlightAttrs,ensureCaveState,ensureFlight,ensurePillBuff,equipBestManual,equipBestRoots=E.autoUpgradeMeridians,E.claimAllRewards,E.clearTrialFlightAttrs,E.ensureCaveState,E.ensureFlight,E.ensurePillBuff,E.equipBestManual,E.equipBestRoots
local evalTrialHazards,getChar,getDangerMobs,hasAffordableManualUpgrade,isCavePos,isFlightBusyOrResidual,isFlyingNow,isInCaveNow=E.evalTrialHazards,E.getChar,E.getDangerMobs,E.hasAffordableManualUpgrade,E.isCavePos,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow
local isInTrialOrBreakthrough,leaveStation,lp,rayFloor,rescueIfUnderground,resolvePath,safeInvoke,safeRequestStreamAround=E.isInTrialOrBreakthrough,E.leaveStation,E.lp,E.rayFloor,E.rescueIfUnderground,E.resolvePath,E.safeInvoke,E.safeRequestStreamAround
local seekAndAttemptTribulation,setTrialBlock,state,stepDuelTrial,stepFlightTrial,stepMountainTrial,stepTraversePlatforms,syncAutoPausePills=E.seekAndAttemptTribulation,E.setTrialBlock,E.state,E.stepDuelTrial,E.stepFlightTrial,E.stepMountainTrial,E.stepTraversePlatforms,E.syncAutoPausePills
local toVec3,touchLoopBeat,travelTo,triggerPrompt=E.toVec3,E.touchLoopBeat,E.travelTo,E.triggerPrompt
local function startActiveTrialLoop(trial)
task.spawn(function()
 local lastAttack = 0
while state.running and state.autoBreakthrough and state.activeTrial == trial and trial.active do
touchLoopBeat()
 local now = workspace:GetServerTimeNow()
 local _, hum, hrp = getChar()
if hrp then
if trial.trialId == "WoodenMen" then
 local urgentHazard = nil
 local soonestStrike = math.huge
for hid, h in pairs(trial.hazards) do
if now > h.at + 0.15 then
trial.hazards[hid] = nil
elseif h.kind == "strike" and h.at - now < soonestStrike then
soonestStrike = h.at - now
urgentHazard = h
end
end
if urgentHazard and urgentHazard.at - now <= 0.42 and now <= urgentHazard.at + 0.14 then
 local dPos = urgentHazard.dummy and trial.dummies[urgentHazard.dummy] and trial.dummies[urgentHazard.dummy].pos
if dPos then
if hum then hum:MoveTo(hrp.Position) end
 local lv = Vector3.new(dPos.X - hrp.Position.X, 0, dPos.Z - hrp.Position.Z)
if lv.Magnitude > 0.1 then
hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(dPos.X, hrp.Position.Y, dPos.Z))
end
end
setTrialBlock(trial, true)
else
setTrialBlock(trial, false)
 local openDummy = nil
for _, d in pairs(trial.dummies) do
if not d.broken and (d.openUntil or 0) > now + 0.05 then
openDummy = d
break
end
end
if openDummy and openDummy.pos then
 local dPos = openDummy.pos
 local flatDir = Vector3.new(hrp.Position.X - dPos.X, 0, hrp.Position.Z - dPos.Z)
 local dist = flatDir.Magnitude
if dist > 5.2 then
 local standPos = dPos + (dist > 0.1 and flatDir.Unit or Vector3.new(0, 0, 1)) * 4.0
if hum then hum:MoveTo(Vector3.new(standPos.X, hrp.Position.Y, standPos.Z)) end
else
if hum then hum:MoveTo(hrp.Position) end
if dist > 0.1 then
hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(dPos.X, hrp.Position.Y, dPos.Z))
end
end
if dist <= 7.5 and os.clock() - lastAttack >= 0.16 then
lastAttack = os.clock()
state.comboIdx = (state.comboIdx % 4) + 1
state.swingId = state.swingId + 1
R.BasicCombatAttack:FireServer(state.comboIdx, state.swingId)
end
elseif urgentHazard and urgentHazard.dummy and trial.dummies[urgentHazard.dummy] then
 local dPos = trial.dummies[urgentHazard.dummy].pos
 local flatDir = Vector3.new(hrp.Position.X - dPos.X, 0, hrp.Position.Z - dPos.Z)
 local dist = flatDir.Magnitude
if dist > 6.5 and hum then
 local standPos = dPos + (dist > 0.1 and flatDir.Unit or Vector3.new(0, 0, 1)) * 4.8
hum:MoveTo(Vector3.new(standPos.X, hrp.Position.Y, standPos.Z))
else
if hum then hum:MoveTo(hrp.Position) end
if dist > 0.1 then
hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(dPos.X, hrp.Position.Y, dPos.Z))
end
end
end
end
elseif trial.engine == "Duel" or trial.trialId == "HeartDemon" or lp:GetAttribute("InHeartDemonArena") ~= nil or trial.duel ~= nil then
lastAttack = stepDuelTrial(trial, hum, hrp, now, lastAttack)
elseif trial.engine == "Traverse" or trial.trialId == "SoulBirth" or trial.trialId == "ButterflyDream" or trial.trialId == "PlumPoles" then
setTrialBlock(trial, false)
if hum then
stepTraversePlatforms(trial, hum, hrp)
end
elseif trial.engine == "Flight" or trial.trialId == "GravityFormation" then
setTrialBlock(trial, false)
stepFlightTrial(trial, hum, hrp, now)
elseif trial.engine == "Mountain" or trial.trialId == "StoneSage" then
setTrialBlock(trial, false)
lastAttack = stepMountainTrial(trial, hum, hrp, now, lastAttack)
elseif (trial.engine == "Insight" or trial.trialId == "InkWash") and not (trial.go and hum) then
setTrialBlock(trial, false)
else
 local isIns = trial.engine == "Insight" or trial.trialId == "InkWash"
 local needBlock, lookTarget, holdStill, absorbTarget, dodgeVec = evalTrialHazards(trial, hum, hrp, now)
if holdStill then
if hum then hum:MoveTo(hrp.Position) end
setTrialBlock(trial, needBlock)
elseif needBlock then
if lookTarget and Vector3.new(lookTarget.X - hrp.Position.X, 0, lookTarget.Z - hrp.Position.Z).Magnitude > 0.1 then
hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(lookTarget.X, hrp.Position.Y, lookTarget.Z))
end
setTrialBlock(trial, true)
else
setTrialBlock(trial, false)
if dodgeVec.Magnitude > 0.1 and hum then
hum:MoveTo(hrp.Position + dodgeVec.Unit * (isIns and 10 or 11))
elseif absorbTarget and hum then
hum:MoveTo(absorbTarget)
elseif isIns and trial.inkTargetPhase and trial.layout and type(trial.layout.circles) == "table" then
for _, c in ipairs(trial.layout.circles) do
if c.phase == trial.inkTargetPhase and c.pos then
hum:MoveTo(toVec3(c.pos) or c.pos)
break
end
end
end
end
end
end
if trial.engine == "Traverse" or trial.trialId == "SoulBirth" or trial.trialId == "ButterflyDream" or trial.trialId == "PlumPoles"
or trial.engine == "Flight" or trial.trialId == "GravityFormation" or trial.engine == "Mountain" or trial.trialId == "StoneSage" then
task.wait()
else
task.wait(0.05)
end
end
setTrialBlock(trial, false)
clearTrialFlightAttrs()
end)
end
table.insert(state.conns, R.ActiveTrial.OnClientEvent:Connect(function(kind, a2, a3)
if kind == "Begin" and type(a3) == "table" then
 local moteSet = {}
if a3.layout and type(a3.layout.motes) == "table" then
for _, idx in ipairs(a3.layout.motes) do
moteSet[idx] = true
end
end
 local btModOk, btMod = pcall(function() return require(ReplicatedStorage.Modules.BreakthroughTrials) end)
 local btDef = btModOk and btMod and btMod.List and btMod.List[a3.trialId]
 local trial = {
id = a2,
trialId = a3.trialId,
engine = a3.engine or (btDef and btDef.engine),
arena = a3.arena,
layout = a3.layout or {},
dummies = {},
hazards = {},
shots = {},
boulders = {},
padState = {},
moteSet = moteSet,
takenMotes = {},
padIdx = 1,
ringIdx = 1,
landedAt = 0,
go = false,
active = true,
blocking = false,
}
if type(trial.layout.dummies) == "table" then
for i, pos in ipairs(trial.layout.dummies) do
trial.dummies[i] = { index = i, pos = pos, openUntil = 0, broken = false }
end
end
state.activeTrial = trial
if state.running and state.autoBreakthrough then
state.statusText = "Active Trial: " .. tostring(a3.trialId)
startActiveTrialLoop(trial)
end
return
end
 local trial = state.activeTrial
if not trial and kind ~= "Ending" and kind ~= "Result" then
 local ibt = lp:GetAttribute("InBreakthroughTrial")
if ibt ~= nil and ibt ~= false and ibt ~= "" then
 local btModOk, btMod = pcall(function() return require(ReplicatedStorage.Modules.BreakthroughTrials) end)
 local btDef = btModOk and btMod and btMod.List and btMod.List[tostring(ibt)]
trial = {
id = a2,
trialId = tostring(ibt),
engine = btDef and btDef.engine,
dummies = {},
hazards = {},
shots = {},
boulders = {},
padState = {},
moteSet = {},
takenMotes = {},
padIdx = 1,
ringIdx = 1,
landedAt = 0,
go = true,
active = true,
blocking = false,
}
 local atFolder = workspace:FindFirstChild("ActiveTrial")
if atFolder then
 local idx = 0
for _, d in ipairs(atFolder:GetDescendants()) do
if d:IsA("BasePart") and d.Name == "WingChunDummy" then
idx = idx + 1
trial.dummies[idx] = { index = idx, pos = d.Position, openUntil = 0, broken = false }
end
end
end
state.activeTrial = trial
if state.running and state.autoBreakthrough then
state.statusText = "Active Trial: " .. tostring(ibt)
startActiveTrialLoop(trial)
end
end
end
if not trial or trial.id ~= a2 then return end
if kind == "Go" then
trial.go = true
trial.landedAt = os.clock()
return
elseif kind == "Missed" then
return
elseif kind == "Summit" then
trial.summitReached = true
return
elseif kind == "Returned" then
trial.quakeEnd = 0
return
end
if type(a3) ~= "table" then return end
if kind == "Hazard" then
 local hid = a3.id or a3.hid or tostring(os.clock())
trial.hazards[hid] = a3
elseif kind == "Resolve" then
if a3.hid then trial.hazards[a3.hid] = nil end
elseif kind == "Mote" then
if a3.index then
trial.takenMotes[a3.index] = true
 local padForMote = trial.layout and type(trial.layout.motes) == "table" and trial.layout.motes[a3.index]
if padForMote then
trial.takenMotes[padForMote] = true
end
end
elseif kind == "Sink" and a3.index then
trial.padState[a3.index] = trial.padState[a3.index] or {}
trial.padState[a3.index].sinkAt = a3.at or workspace:GetServerTimeNow()
elseif kind == "Crumble" and a3.index then
trial.padState[a3.index] = trial.padState[a3.index] or {}
trial.padState[a3.index].crumbleAt = a3.at or workspace:GetServerTimeNow()
elseif kind == "Restore" and a3.index then
trial.padState[a3.index] = nil
elseif kind == "Reached" and (a3.furthest or a3.index) then
 local rIdx = tonumber(a3.furthest or a3.index) or 1
if rIdx > (trial.padIdx or 1) and not (trial.moteSet and trial.moteSet[trial.padIdx] and not trial.takenMotes[trial.padIdx]) then
trial.padIdx = rIdx
end
elseif kind == "Gravity" then
trial.gravityEpoch = a3.epoch or workspace:GetServerTimeNow()
elseif kind == "Course" then
trial.courseEpoch = a3.epoch or workspace:GetServerTimeNow()
trial.ringIdx = 1
elseif kind == "Ring" then
 local rIdx = tonumber(a3.index) or (trial.ringIdx or 1)
trial.ringIdx = rIdx + 1
elseif kind == "Shot" then
 local sid = a3.id or tostring(os.clock())
trial.shots[sid] = a3
elseif kind == "Steer" then
 local s = a3.id and trial.shots[a3.id]
if s then
if a3.p then s.p = a3.p end
if a3.v then s.v = a3.v end
if a3.at then s.at = a3.at end
end
elseif kind == "Struck" then
if a3.id then trial.shots[a3.id] = nil end
elseif kind == "Boulder" then
trial.boulders[tostring(a3.at or os.clock()) .. "_" .. tostring(#trial.boulders + 1)] = a3
elseif kind == "Quake" then
 local at = tonumber(a3.at) or workspace:GetServerTimeNow()
trial.quakeStart = at
trial.quakeEnd = at + (tonumber(a3.dur) or 1.5)
elseif kind == "Duel" then
trial.engine = "Duel"
trial.duel = a3
elseif kind == "DuelAction" then
trial.engine = "Duel"
trial.duelAction = a3
elseif kind == "DuelPhase" then
trial.duelPhase = a3.phase
elseif kind == "DuelParried" then
trial.duelAction = nil
elseif kind == "Ask" and a3.from and a3.rel then
 local okBT, btMod = pcall(function() return require(ReplicatedStorage.Modules.BreakthroughTrials) end)
if okBT and btMod then
 local want = nil
if a3.rel == "gen" and btMod.generates then
want = btMod.generates(a3.from)
elseif a3.rel == "over" and btMod.overcomes then
want = btMod.overcomes(a3.from)
elseif (a3.rel == "genBy" or a3.rel == "overBy") and trial.layout and type(trial.layout.circles) == "table" then
 local fn = (a3.rel == "genBy") and btMod.generates or btMod.overcomes
for _, c in ipairs(trial.layout.circles) do
if fn and fn(c.phase) == a3.from then
want = c.phase
break
end
end
end
trial.inkTargetPhase = want
end
elseif kind == "Answer" then
trial.inkTargetPhase = nil
elseif kind == "Dummy" then
 local d = trial.dummies[a3.index]
if d then
if a3.openUntil and not a3.struck then
d.openUntil = a3.openUntil
elseif a3.struck then
d.openUntil = a3.openUntil or 0
end
if a3.broken then d.broken = true end
end
elseif kind == "Ending" or kind == "Result" then
trial.active = false
setTrialBlock(trial, false)
clearTrialFlightAttrs()
end
end))
do
 local savedT = getgenv().__TocSavedTrial
 local curIbt = lp:GetAttribute("InBreakthroughTrial")
if savedT and curIbt ~= nil and curIbt ~= false and curIbt ~= "" and tostring(curIbt) == tostring(savedT.trialId) then
getgenv().__TocSavedTrial = nil
savedT.active = true
savedT.blocking = false
savedT.shots = savedT.shots or {}
savedT.boulders = savedT.boulders or {}
if type(savedT.layout) == "table" and type(savedT.layout.motes) == "table" then
savedT.moteSet = savedT.moteSet or {}
savedT.takenMotes = savedT.takenMotes or {}
for mi, pi in ipairs(savedT.layout.motes) do
savedT.moteSet[pi] = true
if savedT.takenMotes[mi] then savedT.takenMotes[pi] = true end
end
end
state.activeTrial = savedT
if state.running and state.autoBreakthrough then
state.statusText = "Active Trial: " .. tostring(savedT.trialId)
startActiveTrialLoop(savedT)
end
end
end
local function tryBreakthrough(pathType)
if not state.autoBreakthrough then return false end
 local wt = os.clock()
while lp:GetAttribute("TrainingType") == "RootAwakening" and os.clock() - wt < 5 do
task.wait(0.2)
end
 local ok, info = safeInvoke(R.GetBreakthroughInfo, 5.5)
if not ok or type(info) ~= "table" then return false end
 local entry = info[pathType]
if not entry then return false end
 local prevRealm = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild(pathType .. "Realm") and lp.Stats[pathType .. "Realm"].Value or 0
if isInTrialOrBreakthrough() then
elseif type(lp:GetAttribute("SeekingTribulation")) == "string" then
leaveStation()
seekAndAttemptTribulation(lp:GetAttribute("SeekingTribulation"))
elseif entry.requiresTribulation == true and entry.canAttemptTribulation == true then
if entry.cooldownEndsAt and os.time() < entry.cooldownEndsAt then return false end
leaveStation()
seekAndAttemptTribulation(entry.tribulationId or "Mahayana")
elseif entry.canBreakthrough == true then
if entry.cooldownEndsAt and os.time() < entry.cooldownEndsAt then
return false
end
leaveStation()
state.statusText = "Breaking through (" .. pathType .. ")!"
R.RequestBreakthrough:FireServer(pathType)
else
return false
end
 local t = os.clock()
 local sawStarted = false
while os.clock() - t < 240 and state.running do
touchLoopBeat()
 local active = isInTrialOrBreakthrough()
if active then sawStarted = true end
 local curRealm = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild(pathType .. "Realm") and lp.Stats[pathType .. "Realm"].Value or 0
if curRealm > prevRealm and not active then
break
end
if not active and (sawStarted or os.clock() - t > 8.0) then
break
end
task.wait(0.25)
end
if state.activeTrial then
state.activeTrial.active = false
setTrialBlock(state.activeTrial, false)
end
clearTrialFlightAttrs()
task.wait(1.0)
 local newRealm = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild(pathType .. "Realm") and lp.Stats[pathType .. "Realm"].Value or 0
return newRealm > prevRealm
end
local function isReqUnlocked(curR, curS, curV, reqR, reqS, reqV)
reqR = tonumber(reqR) or 0
if curR > reqR then return true end
if curR < reqR then return false end
reqS = tonumber(reqS)
if reqS then return curS >= reqS end
reqV = tonumber(reqV) or 0
return reqV <= 0 or curV >= reqV
end
local function hasTrainingTool(toolName)
 local c = lp.Character
return (lp.Backpack and lp.Backpack:FindFirstChild(toolName) ~= nil)
or (c and c:FindFirstChild(toolName) ~= nil)
end
local function getUnlockedStations(statType, filterSet, allowZones)
if allowZones == nil then allowZones = (filterSet == nil) end
 local statsF = lp:FindFirstChild("Stats")
 local curRealm = statsF and statsF:FindFirstChild(statType .. "Realm") and statsF[statType .. "Realm"].Value or 0
 local curStage = lp:GetAttribute(statType .. "Stage") or 1
 local curVal = statsF and statsF:FindFirstChild(statType) and tonumber(statsF[statType].Value) or 0
state.knownStations = state.knownStations or {}
state.knownStations[statType] = state.knownStations[statType] or {}
 local cache = state.knownStations[statType]
 local candidates, loadedTypes = {}, {}
 local _, _, hrpNow = getChar()
 local refPos = hrpNow and hrpNow.Position
 local world = workspace:FindFirstChild("World1")
 local stations = world and world:FindFirstChild("TrainingStations")
if stations then
for _, d in ipairs(stations:GetDescendants()) do
if d:IsA("ProximityPrompt") and d.Parent then
 local p = d.Parent
 local stType = p:GetAttribute("StationType")
 local stStat = p:GetAttribute("StationStat")
if stType and stStat == statType then
 local reqRealm = p:GetAttribute("StationRealm") or 0
 local reqStage = p:GetAttribute("RequiredStage") or 1
 local mult = p:GetAttribute("StationMultiplier") or 1
 local pos = p:IsA("BasePart") and p.Position or p:GetPivot().Position
 local prev = cache[stType]
if not prev or mult >= (prev.mult or 0) then
cache[stType] = {
stationType = stType, mult = mult, reqR = reqRealm, reqS = reqStage,
pos = pos, inCave = isCavePos(pos),
}
end
if (not filterSet or filterSet[stType]) and isReqUnlocked(curRealm, curStage, curVal, reqRealm, reqStage, 0) then
loadedTypes[stType] = true
table.insert(candidates, {
prompt = d, stationType = stType, mult = mult, pos = pos, inCave = isCavePos(pos),
})
end
end
end
end
end
 local cat = ReplicatedStorage:FindFirstChild("TrainingStationCatalog")
if cat then
 local catBest = {}
for _, cfg in ipairs(cat:GetChildren()) do
 local stType = cfg:GetAttribute("StationType")
 local stStat = cfg:GetAttribute("Stat") or cfg:GetAttribute("RealmType")
if stType and stStat == statType and not loadedTypes[stType] and (not filterSet or filterSet[stType]) then
 local reqR = cfg:GetAttribute("Realm") or 0
 local reqS = cfg:GetAttribute("Stage")
 local reqV = cfg:GetAttribute("RequiredStat") or 0
 local mult = cfg:GetAttribute("Multiplier") or 1
 local pos = toVec3(cfg:GetAttribute("Position"))
if pos and isReqUnlocked(curRealm, curStage, curVal, reqR, reqS, reqV) then
 local cave = isCavePos(pos)
 local prev = catBest[stType]
 local dNew = refPos and (pos - refPos).Magnitude or 0
 local dPrev = prev and refPos and (prev.pos - refPos).Magnitude or math.huge
if not prev or mult > prev.mult or (mult == prev.mult and ((not cave and prev.inCave) or (cave == prev.inCave and dNew < dPrev))) then
catBest[stType] = { stationType = stType, mult = mult, pos = pos, inCave = cave, catalog = true }
end
end
end
end
for stType, item in pairs(catBest) do
loadedTypes[stType] = true
table.insert(candidates, item)
end
end
for stType, info in pairs(cache) do
if not loadedTypes[stType] and (not filterSet or filterSet[stType]) then
if isReqUnlocked(curRealm, curStage, curVal, info.reqR or 0, info.reqS or 1, 0) then
table.insert(candidates, {
prompt = nil, stationType = stType, mult = info.mult, pos = info.pos, inCave = info.inCave, cached = true,
})
end
end
end
if allowZones or filterSet then
 local toolName = statType == "Qi" and "Qi Gathering" or "Body Tempering"
 local qiSense = ReplicatedStorage:FindFirstChild("QiSense")
 local places = qiSense and qiSense:FindFirstChild("Places")
if places and (statType ~= "Qi" or curRealm >= 1) and hasTrainingTool(toolName) then
for _, pl in ipairs(places:GetChildren()) do
if pl:GetAttribute("Kind") == "Zone" and pl:GetAttribute("Stat") == statType then
 local zn = pl:GetAttribute("Name") or pl.Name
if (allowZones or (filterSet and filterSet[zn]))
and isReqUnlocked(curRealm, curStage, curVal, pl:GetAttribute("Realm") or 0, pl:GetAttribute("Stage"), pl:GetAttribute("RequiredStat") or 0) then
 local pos = toVec3(pl:GetAttribute("Position"))
 local rc = toVec3(pl:GetAttribute("RingCenter"))
if rc then
 local rIn = tonumber(pl:GetAttribute("RingInner")) or 6000
 local rOut = tonumber(pl:GetAttribute("RingOuter")) or 7000
 local flat = refPos and Vector3.new(refPos.X - rc.X, 0, refPos.Z - rc.Z) or Vector3.new(1, 0, 0)
 local dir = flat.Magnitude > 1 and flat.Unit or Vector3.new(1, 0, 0)
pos = Vector3.new(rc.X, SEA_Y + 2, rc.Z) + dir * math.clamp((rIn + math.min(rOut, 6500)) * 0.5, rIn + 120, math.min(rOut - 120, 6400))
end
if pos then
table.insert(candidates, {
isZone = true, isRing = (rc ~= nil), areaName = zn, stationType = zn,
toolName = toolName, mult = tonumber(pl:GetAttribute("Multiplier")) or 1,
pos = pos, inCave = isCavePos(pos),
})
end
end
end
end
end
end
table.sort(candidates, function(a, b)
if a.mult ~= b.mult then return a.mult > b.mult end
if (a.inCave == true) ~= (b.inCave == true) then return not a.inCave end
if (a.prompt ~= nil) ~= (b.prompt ~= nil) then return a.prompt ~= nil end
if refPos and a.pos and b.pos then
return (a.pos - refPos).Magnitude < (b.pos - refPos).Magnitude
end
return false
end)
return candidates
end
local function pickFastestStatToFarm(bInfo)
if type(bInfo) ~= "table" then return "physique" end
 local q, p = bInfo.Qi, bInfo.Physique
 local qRealm = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("QiRealm") and lp.Stats.QiRealm.Value or 0
 local pRealm = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("PhysiqueRealm") and lp.Stats.PhysiqueRealm.Value or 0
 local qReadyAmount = q and q.cost and (q.currentAmount or 0) >= q.cost
 local pReadyAmount = p and p.cost and (p.currentAmount or 0) >= p.cost
if qReadyAmount and not pReadyAmount then
return "physique"
end
if pReadyAmount and not qReadyAmount then
return "qi"
end
if q and q.requiredPhysiqueRealm and pRealm < q.requiredPhysiqueRealm and (q.percent or 0) >= 0.99 then
return "physique"
end
if p and p.requiredQiRealm and qRealm < p.requiredQiRealm and (p.percent or 0) >= 0.99 then
return "qi"
end
if q and not q.cost then return "physique" end
if p and not p.cost then return "qi" end
 local qSt = getUnlockedStations("Qi")[1]
 local pSt = getUnlockedStations("Physique")[1]
 local statsF = lp:FindFirstChild("Stats")
 local qAreaMult = math.max(1, tonumber(lp:GetAttribute("CurrentQiAreaMultiplier")) or 1)
 local pAreaMult = math.max(1, tonumber(lp:GetAttribute("CurrentPhysiqueAreaMultiplier")) or 1)
 local qGain = (statsF and statsF:FindFirstChild("TotalQiGain") and tonumber(statsF.TotalQiGain.Value) or 1) / qAreaMult
 local pGain = (statsF and statsF:FindFirstChild("TotalPhysiqueGain") and tonumber(statsF.TotalPhysiqueGain.Value) or 1) / pAreaMult
 local qRem = q and math.max(0, (q.cost or 1) - (q.currentAmount or 0)) or math.huge
 local pRem = p and math.max(0, (p.cost or 1) - (p.currentAmount or 0)) or math.huge
 local qEta = qRem / math.max(1, qGain * (qSt and qSt.mult or 1))
 local pEta = pRem / math.max(1, pGain * (pSt and pSt.mult or 1))
return (qEta <= pEta) and "qi" or "physique"
end
local BOSS_DROP_DEFS = {
{mob = "HeartDemon", cave = false, minHpRatio = 0.25, cd = 90, titles = {"UnshakenDaoHeart"}, skills = {"RiftSlash", "DharmaAvatar", "RiftTear"}, blood = {"HeartDemon", "WhiteTiger", "AzureDragon"}},
{mob = "AzureDragon", cave = false, minHpRatio = 0.25, cd = 90, titles = {"AzureDragonSlayer"}, skills = {"HeavenlyThunder", "AzureSword"}, blood = {"AzureDragon", "VermillionBird"}},
{mob = "SwordPatriarch", cave = false, minHpRatio = 0.25, cd = 90, blood = {"Celestial", "AzureDragon", "WhiteTiger", "VermillionBird"}},
{mob = "Xuemang", variants = {"SeaSerpent"}, cave = true, minHpRatio = 0.22, cd = 90, fallbackPos = Vector3.new(-24494, 513, 309), titles = {"BloodMistSlayer"}, blood = {"BloodMistPython", "VermillionBird", "TideStalker"}},
{mob = "SwordMasterBao", cave = false, minHpRatio = 0.25, cd = 90, titles = {"SwordHeart"}, blood = {"WhiteTiger", "Celestial", "NineTailedFox"}},
{mob = "GiftedSwordDisciple", cave = false, minHpRatio = 0.25, cd = 90, titles = {"SwordHeart"}, blood = {"Celestial"}},
{mob = "TideStalker", cave = true, minHpRatio = 0.25, cd = 90, fallbackPos = Vector3.new(-23750, 535, 650), titles = {"TideWalker"}, blood = {"TideStalker"}},
{mob = "BanditBossZheng", cave = false, minHpRatio = 0.25, cd = 150, onlyMissing = true, titles = {"BanditKing"}, blood = {"SpiritWolf"}},
{mob = "RogueSectLeader", cave = false, minHpRatio = 0.25, cd = 150, onlyMissing = true, blood = {"HeartDemon"}},
}
local function getDropNeedSnapshot()
 local now, prev = os.clock(), state.dropNeedSnap
if prev and (now - prev.at < 12) then return prev end
 local ts0 = state.cachedTitleState
 local snap = {
at = now,
titles = (ts0 and ts0.owned) or (prev and prev.titles) or {},
skills = prev and prev.skills or {},
bloodOwned = prev and prev.bloodOwned or {},
bloodEss = prev and prev.bloodEss or {},
activeBlood = prev and prev.activeBlood,
cap = prev and prev.cap or 30,
}
 local getT = R.GetTitleState or Remotes:FindFirstChild("GetTitleState")
if getT then
 local okT, ts = safeInvoke(getT, 5.5)
if okT and type(ts) == "table" and type(ts.owned) == "table" then
snap.titles = ts.owned
state.cachedTitleState = ts
end
end
 local okS, ss = safeInvoke(R.GetSkillState, 5.5)
if okS and type(ss) == "table" and type(ss.ownedSkills) == "table" then snap.skills = ss.ownedSkills end
 local br = R.BloodlineRequest or Remotes:FindFirstChild("BloodlineRequest")
if br then
 local okB, r1, r2, r3 = safeInvoke(br, 5.5, "state")
 local bs = okB and r1 and ((type(r3) == "table" and r3) or (type(r2) == "table" and r2))
if type(bs) == "table" then
if type(bs.owned) == "table" then snap.bloodOwned = bs.owned end
if type(bs.essence) == "table" then snap.bloodEss = bs.essence end
snap.activeBlood = bs.active
snap.cap = math.floor(tonumber(bs.cap) or 30)
end
end
state.dropNeedSnap = snap
return snap
end
local function collectReadyBosses(allowCave)
 local _, myHum = getChar()
if not myHum or myHum.Health <= 0 then return {} end
 local myHp = myHum.MaxHealth
 local am = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("MobSpawns") and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")
if not am then return {} end
 local now = os.clock()
 local inCave = isInCaveNow()
if allowCave == nil then
allowCave = inCave or (now - (state.lastCaveBossHunt or 0) >= 150)
end
 local snap = getDropNeedSnapshot()
 local dangers = getDangerMobs(nil)
 local okTC, TC = pcall(function() return require(ReplicatedStorage.Modules.TitleConfig) end)
 local titleMap = okTC and type(TC) == "table" and TC.Titles or nil
 local out = {}
for _, def in ipairs(BOSS_DROP_DEFS) do
if allowCave or not def.cave then
 local needScore, majorNeed, hardNeed = 0, false, false
for _, tid in ipairs(def.titles or {}) do
if not snap.titles[tid] then
 local b = titleMap and titleMap[tid] and titleMap[tid].bonus
if b and b.kind == "maxHealth" then
needScore += 6
else
needScore += 40
majorNeed = true
end
end
end
for _, sid in ipairs(def.skills or {}) do
if not snap.skills[sid] then needScore += 45; majorNeed = true; hardNeed = true end
end
for _, bid in ipairs(def.blood or {}) do
 local bo = snap.bloodOwned[bid]
if not bo then
needScore += ((tonumber(snap.bloodEss[bid]) or 0) >= 30 and 50 or 35)
majorNeed = true
hardNeed = true
else
 local pur = tonumber(type(bo) == "table" and bo.purity or 0) or 0
if pur < snap.cap then
if snap.activeBlood == bid then
needScore += 22
majorNeed = true
else
needScore += 8
end
end
end
end
if (not inCave or def.cave or majorNeed) and (not def.onlyMissing or needScore >= 25) then
 local mSet = {[def.mob] = true}
for _, v in ipairs(def.variants or {}) do mSet[v] = true end
 local bestMob, bestHp = nil, -1
for _, m in ipairs(am:GetChildren()) do
if mSet[m:GetAttribute("MobId")] then
 local mh = m:FindFirstChildOfClass("Humanoid")
 local mr = m:FindFirstChild("HumanoidRootPart")
if mh and mh.Health > 0 and mh.MaxHealth > bestHp then
 local nearDanger = false
if mr then
for _, dg in ipairs(dangers) do
if dg.mob ~= m and ((dg.rank == "SuperBoss" and (mr.Position - dg.pos).Magnitude < 320)
or (dg.ratio >= 5 and (mr.Position - dg.pos).Magnitude < 125)) then
nearDanger = true
break
end
end
end
if not nearDanger then
bestMob = m
bestHp = mh.MaxHealth
end
end
end
end
if bestMob then
 local cid = tostring(bestMob:GetAttribute("MobId") or bestMob.Name)
if myHp >= bestHp * def.minHpRatio and (state.bossHuntCooldowns[cid] or 0) <= now then
 local speedBonus = (bestHp <= myHp * 0.05 and 25) or (bestHp <= myHp * 0.40 and 12 or 0)
table.insert(out, {def = def, mob = bestMob, cid = cid, hp = bestHp, fast = (bestHp <= myHp * 0.45), majorNeed = majorNeed, hardNeed = hardNeed, score = needScore + speedBonus})
end
end
end
end
end
table.sort(out, function(a, b) return a.score > b.score end)
return out
end
local function isBossMob(mob, mHum, myHum)
if not mob then return false end
 local rank = tostring(mob:GetAttribute("MobRank") or "")
if rank == "Boss" or rank == "SuperBoss" or rank == "MiniBoss" then
return true
end
if mHum and myHum and mHum.MaxHealth >= myHum.MaxHealth * 2.5 then
return true
end
return false
end
local function hasReadyOpBossHunt(forTrainInterrupt)
if not state.autoBossHunt or state.bossRecovery or isInTrialOrBreakthrough() then return false end
 local elapsed = os.clock() - (state.lastBossHunt or 0)
 local minCd = forTrainInterrupt and 240 or 90
if elapsed < minCd then
if not forTrainInterrupt or elapsed < 120 then return false end
for _, item in ipairs(collectReadyBosses(nil)) do
if item.hardNeed then return true end
end
return false
end
 local list = collectReadyBosses(nil)
if forTrainInterrupt then
 local caveElapsed = os.clock() - (state.lastCaveBossHunt or 0)
for _, item in ipairs(list) do
if item.majorNeed and (not item.def.cave or caveElapsed >= 240) then
return true
end
end
return false
end
return #list > 0
end
local function shouldFarmStonesForManual()
if not state.autoManuals or state.bossRecovery or isInTrialOrBreakthrough() then return false end
 local offer = state.merchantTargetOffer
if not offer or not offer.price then return false end
 local resetAt = state.lastMerchantManualResetAt or 0
 local now = os.clock()
if resetAt <= 0 or (resetAt - now) < 150 then return false end
 local stones = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("SpiritStones") and lp.Stats.SpiritStones.Value or 0
if stones >= offer.price then return false end
return stones >= offer.price * 0.45 or (offer.price - stones) <= 15000000
end
local function farmStonesForManual()
 local offer = state.merchantTargetOffer
if not offer then return false end
autoEquipBestTitle("Stones")
 local gEnv = getgenv and getgenv().__TocEnv
 local fightFn = gEnv and gEnv.fightMobs
 local huntFn = gEnv and gEnv.huntOpBossDrops
 local deadline = math.min(os.clock() + 180, (state.lastMerchantManualResetAt or (os.clock() + 180)) - 75)
while state.running and state.autoQuest and shouldFarmStonesForManual() and os.clock() < deadline do
 local stones = lp.Stats.SpiritStones.Value
state.questText = "Smart Farm: " .. tostring(offer.name)
state.objText = string.format("Spirit Stones %.3g / %.3g", stones, offer.price)
if huntFn and huntFn(nil) then
elseif fightFn then
 local _, myHum = getChar()
 local myHp = myHum and myHum.MaxHealth or 1000
 local am = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("MobSpawns") and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")
 local bestId, bestHp = nil, -1
if am then
 local dangers = getDangerMobs(nil)
for _, m in ipairs(am:GetChildren()) do
 local mId = tostring(m:GetAttribute("MobId") or m.Name)
 local mh = m:FindFirstChildOfClass("Humanoid")
 local mr = m:FindFirstChild("HumanoidRootPart")
if mh and mh.Health > 0 then
 local nearDanger = false
if mr then
for _, dg in ipairs(dangers) do
if dg.mob ~= m and ((dg.rank == "SuperBoss" and (mr.Position - dg.pos).Magnitude < 320)
or (dg.ratio >= 5 and (mr.Position - dg.pos).Magnitude < 125)) then
nearDanger = true
break
end
end
end
 local bossM = isBossMob(m, mh, myHum)
 local maxRatio = bossM and 2.5 or 1.25
if not nearDanger and mh.MaxHealth <= myHp * maxRatio and mh.MaxHealth > bestHp then
bestHp = mh.MaxHealth
bestId = mId
end
end
end
end
if not bestId then
task.wait(1)
break
end
fightFn({mob = bestId, text = "Farming Spirit Stones: " .. bestId}, function()
 local curS = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("SpiritStones") and lp.Stats.SpiritStones.Value or 0
return not state.running or not state.autoQuest or curS >= offer.price or os.clock() >= deadline
or isInTrialOrBreakthrough() or hasReadyOpBossHunt()
end, nil)
else
break
end
end
return true
end
local function isChestClaimMine(model)
 local claimSide = model:GetAttribute("ClaimSide")
if claimSide ~= nil then
 local sid = lp:GetAttribute("SectId")
 local mySide = (sid ~= nil and sid ~= "" and sid ~= 0) and ("sect:" .. tostring(sid)) or ("solo:" .. tostring(lp.UserId))
if claimSide ~= mySide then return false end
end
 local cu = model:GetAttribute("ClaimUsers")
return type(cu) ~= "string" or cu:find("," .. tostring(lp.UserId) .. ",", 1, true) ~= nil
end
local function isChestUnavailable(ch, srvNow)
if not ch or not ch.Parent or ch:GetAttribute("OpenedAt") ~= nil or ch:GetAttribute("VanishAt") ~= nil then
return true
end
return (tonumber(ch:GetAttribute("ClaimUntil")) or 0) > (srvNow or workspace:GetServerTimeNow()) and not isChestClaimMine(ch)
end
local function getReadyMapChests()
if not state.autoChests or state.bossRecovery or isInTrialOrBreakthrough() then return {} end
 local _, myHum, myHrp = getChar()
if not myHum or myHum.Health <= 0 or not myHrp then return {} end
 local myHp, now, srvNow = myHum.MaxHealth, os.clock(), workspace:GetServerTimeNow()
 local curQiR = lp.Stats and lp.Stats:FindFirstChild("QiRealm") and lp.Stats.QiRealm.Value or 0
 local maxSurfRad = (curQiR >= 9) and 7050 or MAX_SURFACE_RADIUS
 local dangers = getDangerMobs(nil)
 local am = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("MobSpawns") and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")
 local list, seenPos = {}, {}
 local function canVisitPos(pos, ignoreGuards)
if not pos or isCavePos(pos) or Vector2.new(pos.X - WORLD_CENTER.X, pos.Z - WORLD_CENTER.Z).Magnitude > maxSurfRad then
return false
end
for _, dg in ipairs(dangers) do
if not (ignoreGuards and dg.mob:GetAttribute("WorldInheritanceGuard") ~= nil) then
 local d = (dg.pos - pos).Magnitude
if (dg.rank == "SuperBoss" and d < 280) or (dg.ratio >= 5 and d < 110) then
return false
end
end
end
return true
end
 local wi = workspace:FindFirstChild("WorldInheritance")
if wi then
for _, ch in ipairs(wi:GetChildren()) do
if ch:IsA("Model") and ch:GetAttribute("Live") ~= false and not isChestUnavailable(ch, srvNow) then
 local body = ch:FindFirstChild("Body")
 local pp = ch:FindFirstChild("OpenPrompt", true)
 local pos = (body and body:IsA("BasePart") and body.Position) or ch:GetPivot().Position
 local isGuarded = (ch:GetAttribute("Guarded") == true and (tonumber(ch:GetAttribute("GuardsLeft")) or 0) > 0) or ch:GetAttribute("Sealed") == true
 local isSealedEvent = ch:GetAttribute("Event") ~= nil and (isGuarded or not (pp and pp.Enabled))
if pos then table.insert(seenPos, pos) end
if pos and not isSealedEvent and (not pp or pp.Enabled or isGuarded) and canVisitPos(pos, isGuarded) then
 local key = string.format("WI:%s:%s:%d:%d", ch.Name, tostring(ch:GetAttribute("SpawnedAt") or 0), math.floor(pos.X + 0.5), math.floor(pos.Z + 0.5))
if (state.chestCooldowns[key] or 0) <= now then
 local safeGuards = true
if isGuarded and am then
for _, m in ipairs(am:GetChildren()) do
if m:GetAttribute("WorldInheritanceGuard") ~= nil then
 local mh = m:FindFirstChildOfClass("Humanoid")
 local mr = m:FindFirstChild("HumanoidRootPart")
if mh and mh.Health > 0 and mr and (mr.Position - pos).Magnitude <= 125 and mh.MaxHealth > myHp * 2.8 then
safeGuards = false; break
end
end
end
end
if safeGuards then
 local tier = tonumber(ch:GetAttribute("Tier")) or 1
 local jade = ch:GetAttribute("GivesJade") == true
 local dist = (pos - myHrp.Position).Magnitude
table.insert(list, {
key = key, model = ch, prompt = pp, pos = pos, guarded = isGuarded, dist = dist,
score = (jade and 180 or 0) + tier * 35 + (isGuarded and -80 or 200) - dist * 0.03,
})
else
state.chestCooldowns[key] = now + 90
end
end
end
end
end
end
 local pres = ReplicatedStorage:FindFirstChild("QiSense") and ReplicatedStorage.QiSense:FindFirstChild("Presences")
if pres then
for _, cfg in ipairs(pres:GetChildren()) do
if cfg:GetAttribute("Kind") == "Chest" and cfg.Name ~= "SealEvent" then
 local pathTarget = cfg:GetAttribute("Path")
 local m = pathTarget and resolvePath(pathTarget) or nil
 local pos = toVec3(cfg:GetAttribute("Position"))
if not pos and m then
 local body = m:FindFirstChild("Body")
pos = (body and body:IsA("BasePart") and body.Position) or (m:IsA("Model") and m:GetPivot().Position) or (m:IsA("BasePart") and m.Position) or nil
end
 local key = pos and string.format("QP:%s:%d:%d", cfg.Name, math.floor(pos.X + 0.5), math.floor(pos.Z + 0.5))
if key and (not pathTarget or not pathTarget:find("SealEvent", 1, true)) and (state.chestCooldowns[key] or 0) <= now and canVisitPos(pos, false) then
 local dup = false
for _, sp in ipairs(seenPos) do
if (sp - pos).Magnitude <= 28 then dup = true; break end
end
if not dup and (not m or (m:IsA("Model") and not isChestUnavailable(m, srvNow))) then
 local dist = (pos - myHrp.Position).Magnitude
table.insert(list, {key = key, model = m, path = pathTarget, pos = pos, guarded = false, dist = dist, score = 160 - dist * 0.03})
end
end
end
end
end
 local bq = workspace:FindFirstChild("BuriedQi")
if bq then
for _, part in ipairs(bq:GetChildren()) do
if part.Name == "MapChest" and part:IsA("BasePart") then
 local pos = part.Position
 local key = string.format("MC:%d:%d", math.floor(pos.X + 0.5), math.floor(pos.Z + 0.5))
if (state.chestCooldowns[key] or 0) <= now and canVisitPos(pos, false) then
 local dist = (pos - myHrp.Position).Magnitude
table.insert(list, {key = key, model = part, prompt = part:FindFirstChildWhichIsA("ProximityPrompt"), pos = pos, isBuried = true, dist = dist, score = 260 - dist * 0.03})
end
end
end
end
table.sort(list, function(a, b) return a.score > b.score end)
return list
end
local function hasReadyMapChest(force, allowDuringRecovery)
if not state.autoChests or (state.bossRecovery and not allowDuringRecovery) or isInTrialOrBreakthrough() or isInCaveNow() then
state._chestReadyHint = false
return false
end
 local now = os.clock()
if not force and not state._chestReadyHint and now - (state.lastChestCheck or 0) < 8 then
return false
end
state.lastChestCheck = now
 local ready = #getReadyMapChests() > 0
state._chestReadyHint = ready
return ready
end
local function collectMapChests(allowDuringRecovery)
state._chestReadyHint = false
if not state.autoChests or (state.bossRecovery and not allowDuringRecovery) or isInTrialOrBreakthrough() or isInCaveNow() then
return false
end
 local openedAny = false
for _ = 1, 4 do
touchLoopBeat()
if not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough() then break end
 local item = getReadyMapChests()[1]
if not item then break end
leaveStation()
 local gEnv = getgenv and getgenv().__TocEnv
if item.guarded then
 local fightFn = gEnv and gEnv.fightMobs
 local ch, cPos, guardEnd = item.model, item.pos, os.clock() + 65
if not fightFn or not ch or not ch.Parent then
state.chestCooldowns[item.key] = os.clock() + 90
item = nil
else
fightFn({
targetPosition = cPos, ignoreGuardDanger = true, text = "Chest Guards: " .. ch.Name,
matchFn = function(m)
 local mr = m:FindFirstChild("HumanoidRootPart")
return m:GetAttribute("WorldInheritanceGuard") ~= nil and m:GetAttribute("MobInvulnerable") ~= true
and mr ~= nil and (mr.Position - cPos).Magnitude <= 135
end,
}, function()
return not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough()
or os.clock() >= guardEnd or isChestUnavailable(ch)
or ((tonumber(ch:GetAttribute("GuardsLeft")) or 0) <= 0 and ch:GetAttribute("Sealed") ~= true)
end, nil)
if isChestUnavailable(ch) or (tonumber(ch:GetAttribute("GuardsLeft")) or 0) > 0 or ch:GetAttribute("Sealed") == true then
state.chestCooldowns[item.key] = os.clock() + 90
item = nil
end
end
end
if item then
 local targetModel = item.model or (item.path and resolvePath(item.path))
state.statusText = "Collecting " .. (item.isBuried and "Buried Map Chest" or (targetModel and targetModel.Name or "Inheritance Chest"))
 local function stopCh()
if not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough() then return true end
if item.isBuried then return targetModel ~= nil and not targetModel.Parent end
return targetModel ~= nil and isChestUnavailable(targetModel)
end
travelTo(item.pos + Vector3.new(0, 3.5, -2.5), stopCh)
if not targetModel and item.path then targetModel = resolvePath(item.path) end
 local pp, wtP = item.prompt, os.clock()
while (not pp or not pp.Parent or (item.isBuried and not pp.Enabled)) and os.clock() - wtP < 2.0 and not stopCh() do
if targetModel then pp = targetModel:FindFirstChildWhichIsA("ProximityPrompt", true) end
task.wait(0.1)
end
 local gotIt = false
if pp and pp.Parent and pp.Enabled and not stopCh() then
for _ = 1, 2 do
triggerPrompt(pp, Vector3.new(0, 2.5, -2.8), true)
task.wait(0.35)
if item.isBuried then
if not targetModel or not targetModel.Parent then gotIt = true; break end
elseif not targetModel or not targetModel.Parent or targetModel:GetAttribute("OpenedAt") ~= nil or not pp.Parent or not pp.Enabled then
gotIt = true; break
end
end
end
if gotIt then openedAny = true; task.wait(0.25) else state.chestCooldowns[item.key] = os.clock() + 120 end
end
end
state.lastChestCheck = os.clock()
return openedAny
end
local trainWithTool
local function maybeSaveTrainShrine(pos)
if not pos then return end
for _, dg in ipairs(getDangerMobs(nil)) do
if dg.rank == "SuperBoss" and (dg.pos - pos).Magnitude <= 420 then
return
end
end
autoSaveNearestShrine(pos, 750)
end
local function periodicTrainMaint(statCap, mult)
claimAllRewards()
autoUpgradeMeridians()
autoEquipBestTitle(statCap)
autoOptimizeBloodline(statCap)
equipBestRoots(statCap)
equipBestManual(statCap)
return hasAffordableManualUpgrade() or hasReadyOpBossHunt((mult or 1) >= 1000) or shouldFarmStonesForManual() or hasReadyMapChest()
end
local function trainAtStation(statType, filterSet, markerPath, stopCond, targetPos, preferBest)
 local statCap = statType == "qi" and "Qi" or "Physique"
autoEquipBestTitle(statCap)
autoOptimizeBloodline(statCap)
equipBestRoots(statCap)
equipBestManual(statCap)
 local function readCurProgress()
 local curRealm = lp.Stats and lp.Stats:FindFirstChild(statCap .. "Realm") and lp.Stats[statCap .. "Realm"].Value or 0
 local curStage = lp:GetAttribute(statCap .. "Stage") or 1
return curRealm, curStage
end
 local grottoHint = type(markerPath) == "string" and markerPath:find("NineBendsGrotto", 1, true) ~= nil
if isInCaveNow() and not grottoHint then
 local curR = readCurProgress()
 local wantExit = (targetPos ~= nil and not isCavePos(targetPos))
or (statCap == "Physique" and (not filterSet or filterSet.GrottoPillar ~= true) and curR >= 4)
if wantExit then
leaveStation()
ensureCaveState(false, stopCond)
task.wait(0.35)
end
end
 local function findChosenStation()
 local curRealm, curStage = readCurProgress()
 local sawLockedTarget = false
 local markerCand = nil
if markerPath then
 local targetInst = resolvePath(markerPath)
if targetInst then
 local pr = targetInst:FindFirstChildWhichIsA("ProximityPrompt", true)
if pr and pr.Parent then
 local reqRealm = pr.Parent:GetAttribute("StationRealm") or 0
 local reqStage = pr.Parent:GetAttribute("RequiredStage") or 1
if (curRealm > reqRealm) or (curRealm == reqRealm and curStage >= reqStage) then
markerCand = {
prompt = pr,
stationType = pr.Parent:GetAttribute("StationType") or pr.Parent.Parent.Name,
mult = pr.Parent:GetAttribute("StationMultiplier") or 1,
pos = pr.Parent:IsA("BasePart") and pr.Parent.Position or pr.Parent:GetPivot().Position,
}
markerCand.inCave = isCavePos(markerCand.pos)
else
sawLockedTarget = true
end
end
end
end
 local cands = getUnlockedStations(statCap, filterSet)
if markerCand then
 local best = cands[1]
if best and best.mult > markerCand.mult and (preferBest or (filterSet and filterSet[best.stationType])) then
return best, false
end
return markerCand, false
end
if cands[1] then
 local best = cands[1]
if not best.prompt and not best.isZone and not preferBest and markerPath and targetPos and isCavePos(targetPos) == best.inCave then
best.pos = targetPos
end
return best, false
end
if targetPos then
 local world = workspace:FindFirstChild("World1")
 local stations = world and world:FindFirstChild("TrainingStations")
if stations then
 local bestNear, bestDist = nil, 55
for _, d in ipairs(stations:GetDescendants()) do
if d:IsA("ProximityPrompt") and d.Parent then
 local p = d.Parent
 local stType = p:GetAttribute("StationType")
 local stStat = p:GetAttribute("StationStat")
if stType and stStat == statCap and (not filterSet or filterSet[stType]) then
 local pos = p:IsA("BasePart") and p.Position or p:GetPivot().Position
 local dist = (pos - targetPos).Magnitude
if dist < bestDist then
 local reqR = p:GetAttribute("StationRealm") or 0
 local reqS = p:GetAttribute("RequiredStage") or 1
if (curRealm > reqR) or (curRealm == reqR and curStage >= reqS) then
bestDist = dist
bestNear = { prompt = d, stationType = stType, mult = p:GetAttribute("StationMultiplier") or 1, pos = pos, inCave = isCavePos(pos) }
else
sawLockedTarget = true
end
end
end
end
end
if bestNear then return bestNear, false end
end
end
return nil, sawLockedTarget
end
 local function armStationRush(goalPos)
 local _, _, r0 = getChar()
 local d = (r0 and goalPos) and (r0.Position - goalPos).Magnitude or 1600
 local cap = (goalPos and not isCavePos(goalPos)) and 38 or 24
state.rushMountUntil = math.max(state.rushMountUntil or 0, os.clock() + math.clamp(d / 85 + 16, 18, cap))
end
 local chosen, sawLocked = findChosenStation()
if not chosen and not sawLocked and (targetPos ~= nil or grottoHint) then
 local cdKey = tostring(markerPath or targetPos)
if (state.stationLockCooldown[cdKey] or 0) < os.clock() then
leaveStation()
state.statusText = "Heading to quest station..."
if targetPos then
armStationRush(targetPos)
travelTo(targetPos + Vector3.new(0, 2, 0), stopCond)
else
 local gEnv = getgenv and getgenv().__TocEnv
if gEnv and gEnv.ensureCaveState then gEnv.ensureCaveState(true, stopCond) end
end
 local wt = os.clock()
while os.clock() - wt < 2.5 and not (markerPath and resolvePath(markerPath)) do
task.wait(0.1)
end
chosen, sawLocked = findChosenStation()
if not chosen and sawLocked then
state.stationLockCooldown[cdKey] = os.clock() + 20
end
end
end
 local usedFallback = false
if not chosen and (filterSet or markerPath) then
 local fb = getUnlockedStations(statCap, nil)
chosen = fb[1]
usedFallback = true
end
if not chosen then
state.rushMountUntil = nil
state.statusText = "No unlocked " .. statCap .. " station!"
task.wait(1)
return false
end
if chosen.isZone then
state.rushMountUntil = nil
return trainWithTool(chosen.toolName, chosen.pos, stopCond, chosen, usedFallback and nil or filterSet, preferBest or usedFallback)
end
if (chosen.inCave == true) ~= isInCaveNow() then
 local gEnv = getgenv and getgenv().__TocEnv
if gEnv and gEnv.ensureCaveState then
leaveStation()
if not gEnv.ensureCaveState(chosen.inCave == true, stopCond) then
state.rushMountUntil = nil
return false
end
end
end
if not chosen.prompt or not chosen.prompt.Parent then
if chosen.pos then
leaveStation()
state.statusText = "Heading to " .. tostring(chosen.stationType or statCap) .. "..."
armStationRush(chosen.pos)
travelTo(chosen.pos + Vector3.new(0, 2, 0), stopCond)
 local wt = os.clock()
while os.clock() - wt < 2.5 do
for _, c in ipairs(getUnlockedStations(statCap, nil)) do
if c.stationType == chosen.stationType and c.prompt and c.prompt.Parent then
chosen = c
break
end
end
if chosen.prompt and chosen.prompt.Parent then break end
task.wait(0.1)
end
end
if not chosen.prompt or not chosen.prompt.Parent then
state.rushMountUntil = nil
return false
end
end
state.statusText = string.format(
usedFallback and "Pre-farming %s @ %s (x%s)" or "Training %s @ %s (x%s)",
statCap, tostring(chosen.stationType), tostring(chosen.mult)
)
if lp:GetAttribute("CurrentTrainingStation") ~= chosen.stationType then
leaveStation()
 local _, hmPre, rpPre = getChar()
if isFlightBusyOrResidual(hmPre, rpPre) then
ensureFlight(false)
end
maybeSaveTrainShrine(chosen.pos)
armStationRush(chosen.pos)
 local function tryMountPrompt()
return triggerPrompt(chosen.prompt, Vector3.new(0, 1.5, 0), true)
or triggerPrompt(chosen.prompt, Vector3.new(0, 1.5, -3.5), true)
end
 local mounted = tryMountPrompt()
if not mounted then
 local _, hmRetry, rpRetry = getChar()
if isFlightBusyOrResidual(hmRetry, rpRetry) then
ensureFlight(false)
mounted = tryMountPrompt()
end
end
if not mounted then
state.rushMountUntil = nil
return false
end
 local t = os.clock()
while lp:GetAttribute("CurrentTrainingStation") == nil and os.clock() - t < 2.5 do
task.wait(0.03)
end
if lp:GetAttribute("CurrentTrainingStation") == nil then
 local _, hmWait, rpWait = getChar()
if isFlightBusyOrResidual(hmWait, rpWait) then
ensureFlight(false)
if tryMountPrompt() then
 local t2 = os.clock()
while lp:GetAttribute("CurrentTrainingStation") == nil and os.clock() - t2 < 2.0 do
task.wait(0.03)
end
end
end
end
state.rushMountUntil = nil
end
if lp:GetAttribute("CurrentTrainingStation") == nil then
 local _, hmStuck, rpStuck = getChar()
if isFlightBusyOrResidual(hmStuck, rpStuck) then
ensureFlight(false)
end
state.rushMountUntil = nil
return false
end
 local startRealm, startStage = readCurProgress()
 local lastCheck = os.clock()
 local lastUnlockCheck = os.clock()
 local lastUpdCheck = os.clock()
 local lastDangerT = 0
 local didEntryPill = false
while state.running and state.autoQuest and not isInTrialOrBreakthrough() and not stopCond() do
touchLoopBeat()
if lp:GetAttribute("CurrentTrainingStation") == nil then
break
end
 local nowT = os.clock()
if nowT - lastDangerT >= 0.45 or lp:GetAttribute("DangerKind") == "Mob" or (state.dangerAlert and nowT < state.dangerAlert.untilAt) then
lastDangerT = nowT
 local gEv = getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded
if gEv and gEv(nil, {training = true}) then
return false
end
end
if isFlyingNow() then
ensureFlight(false)
end
if lp:GetAttribute("TrainingStationState") == "Idle" and lp:GetAttribute("IsBreakingThrough") ~= true then
R.TrainingStationAction:FireServer()
end
if not didEntryPill and lp:GetAttribute("TrainingStationState") == "Action" and lp:GetAttribute("IsBreakingThrough") ~= true then
didEntryPill = true
state.lastPillCheck = 0
ensurePillBuff(statCap)
end
if os.clock() - lastUnlockCheck > 2.5 then
lastUnlockCheck = os.clock()
 local nowUnlocked = false
 local curR, curS = readCurProgress()
if usedFallback then
if curR > startRealm or curS > startStage then
nowUnlocked = true
elseif markerPath then
 local tInst = resolvePath(markerPath)
 local pr = tInst and tInst:FindFirstChildWhichIsA("ProximityPrompt", true)
if pr and pr.Parent then
 local reqR = pr.Parent:GetAttribute("StationRealm") or 0
 local reqS = pr.Parent:GetAttribute("RequiredStage") or 1
nowUnlocked = (curR > reqR) or (curR == reqR and curS >= reqS)
end
elseif filterSet then
nowUnlocked = #getUnlockedStations(statCap, filterSet) > 0
end
elseif not markerPath or preferBest or (filterSet and next(filterSet)) then
 local bestNow = getUnlockedStations(statCap, filterSet)[1]
if bestNow and bestNow.mult > (chosen.mult or 1) and bestNow.stationType ~= chosen.stationType then
nowUnlocked = true
end
end
if nowUnlocked then break end
end
if os.clock() - lastCheck > 4 then
lastCheck = os.clock()
ensurePillBuff(statCap)
end
if os.clock() - lastUpdCheck > 18 then
lastUpdCheck = os.clock()
if periodicTrainMaint(statCap, chosen.mult) then
break
end
end
task.wait(0.04)
end
leaveStation()
return true
end
trainWithTool = function(toolName, targetPos, stopCond, zoneInfo, zoneFilter, zonePreferBest)
leaveStation()
 local statCap = toolName == "Qi Gathering" and "Qi" or "Physique"
 local areaLabel = tostring((zoneInfo and (zoneInfo.areaName or zoneInfo.stationType)) or toolName)
 local origPos = targetPos
 local landPos = targetPos
if origPos then
state.statusText = "Heading to " .. areaLabel .. "..."
 local fl0 = rayFloor(origPos + Vector3.new(0, 40, 0), -180)
if fl0 and fl0.Position.Y >= origPos.Y - 28 then
landPos = fl0.Position
end
if not travelTo(landPos + Vector3.new(0, 3.5, 0), stopCond) then return false end
safeRequestStreamAround(origPos, 0.45)
 local _, _, hrpLand = getChar()
 local probeY = math.max(origPos.Y + 80, (hrpLand and hrpLand.Position.Y or origPos.Y) + 120)
 local fl1 = rayFloor(Vector3.new(origPos.X, probeY, origPos.Z), -300)
 local wtS = os.clock()
while (not fl1 or fl1.Position.Y < origPos.Y - 28) and os.clock() - wtS < 0.6 do
task.wait(0.1)
fl1 = rayFloor(Vector3.new(origPos.X, probeY, origPos.Z), -300)
end
if fl1 and (fl1.Position.Y >= origPos.Y - 28 or not fl0) then
landPos = fl1.Position
end
if rescueIfUnderground(landPos) then
_, _, hrpLand = getChar()
end
if hrpLand and (hrpLand.Position - landPos).Magnitude > 12 then
travelTo(landPos + Vector3.new(0, 3.5, 0), stopCond)
rescueIfUnderground(landPos)
end
maybeSaveTrainShrine(landPos)
end
 local _, hmPre, rpPre = getChar()
if isFlightBusyOrResidual(hmPre, rpPre) then
ensureFlight(false)
end
 local char, hum = getChar()
if not char or not hum then return false end
 local tool = lp.Backpack:FindFirstChild(toolName) or char:FindFirstChild(toolName)
if not tool then return false end
autoEquipBestTitle(statCap)
autoOptimizeBloodline(statCap)
equipBestRoots(statCap)
equipBestManual(statCap)
hum:EquipTool(tool)
if zoneInfo and zoneInfo.mult then
state.statusText = string.format("Training %s @ %s (x%s)", statCap, tostring(zoneInfo.areaName or zoneInfo.stationType), tostring(zoneInfo.mult))
elseif zoneInfo and zoneInfo.areaName then
state.statusText = "Training " .. statCap .. " @ " .. tostring(zoneInfo.areaName)
else
state.statusText = "Tool training: " .. toolName
end
 local function finishTool()
state.isToolTraining = false
state.toolTrainingStat = nil
if state.autoPausePills then
syncAutoPausePills(true)
end
 local _, hEnd = getChar()
if hEnd then pcall(function() hEnd:UnequipTools() end) end
 local tEx = os.clock()
while lp:GetAttribute("TrainingState") == "Exiting" and os.clock() - tEx < 0.8 do
task.wait(0.05)
end
end
 local lastPillT, lastUnlockT, lastUpdT, lastDangerT = os.clock(), os.clock(), os.clock(), 0
if state.running and state.autoQuest and not isInTrialOrBreakthrough() and not stopCond() then
state.isToolTraining = true
state.toolTrainingStat = statCap
state.lastPillCheck = 0
ensurePillBuff(statCap)
end
while state.running and state.autoQuest and not isInTrialOrBreakthrough() and not stopCond() do
touchLoopBeat()
 local c2, h2, r2 = getChar()
if not c2 or not h2 or h2.Health <= 0 then break end
 local nowT = os.clock()
if nowT - lastDangerT >= 0.45 or lp:GetAttribute("DangerKind") == "Mob" or (state.dangerAlert and nowT < state.dangerAlert.untilAt) then
lastDangerT = nowT
 local gEv = getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded
if gEv and gEv(nil, {training = true}) then
finishTool()
return false
end
end
if isFlyingNow() then
ensureFlight(false)
end
if landPos and r2 and r2.Position.Y < landPos.Y - 2.5 then
rescueIfUnderground(landPos)
_, _, r2 = getChar()
end
if landPos and r2 and (r2.Position - landPos).Magnitude > 28 and not isFlyingNow() then
pcall(function() h2:UnequipTools() end)
state.statusText = "Returning to " .. areaLabel .. "..."
travelTo(landPos + Vector3.new(0, 3.5, 0), stopCond)
ensureFlight(false)
rescueIfUnderground(landPos)
end
if not tool or not tool.Parent then
tool = lp.Backpack:FindFirstChild(toolName) or c2:FindFirstChild(toolName)
if not tool then break end
end
if tool.Parent ~= c2 then
pcall(function() h2:EquipTool(tool) end)
end
if toolName ~= "Qi Gathering" or (lp:GetAttribute("TrainingState") ~= "Training" and lp:GetAttribute("TrainingState") ~= "Entering") then
pcall(function() tool:Activate() end)
end
if zoneInfo and zoneInfo.mult and (not zoneFilter or zonePreferBest) and nowT - lastUnlockT > 2.5 then
lastUnlockT = nowT
 local bestNow = getUnlockedStations(statCap, zoneFilter)[1]
if bestNow and bestNow.mult > (zoneInfo.mult or 1) and bestNow.stationType ~= (zoneInfo.areaName or zoneInfo.stationType) then
break
end
end
if nowT - lastPillT > 4 then
lastPillT = nowT
ensurePillBuff(statCap)
end
if nowT - lastUpdT > 18 then
lastUpdT = nowT
if periodicTrainMaint(statCap, zoneInfo and zoneInfo.mult or 1) then
break
end
end
task.wait(0.12)
end
finishTool()
return true
end
local function refreshSkillMeta(force)
 local now = os.clock()
if not force and state.skillMeta and (now - (state.skillMeta.at or 0) < 2.5) then
return state.skillMeta
end
 local ok, sState = safeInvoke(R.GetSkillState, 5.5)
if ok and type(sState) == "table" then
 local byId = {}
for _, s in ipairs(sState.skills or {}) do
byId[s.id] = s
end
state.skillMeta = { at = now, raw = sState, byId = byId, owned = sState.ownedSkills or {} }
state.ownedGoldenBell = state.skillMeta.owned.GoldenBell == true
state.dashSkillId = state.skillMeta.owned.VoidStep and "VoidStep" or "QiDash"
end
return state.skillMeta
end
local function fireSkillRemote(...)
 local args = table.pack(...)
return pcall(function()
R.RequestSkill:FireServer(table.unpack(args, 1, args.n))
end)
end
local function isCharSkillReady(hm, hrp)
return hm and hrp and hrp.Parent and hm.Health > 0
and hm:GetState() ~= Enum.HumanoidStateType.Dead
and lp:GetAttribute("RespawnCovered") ~= true
and (os.clock() - (state.lastCharSpawnAt or 0) >= 0.75)
end
local function castSkillImpl(skillId, aimPos, isAsync)
if isAsync and (lp:GetAttribute("IsAbsoluteZeroDomainGrowing") == true or lp:GetAttribute("IsSoulflameDomainGrowing") == true
or state.combatBlocking or lp:GetAttribute("IsBlocking") == true) then
return false
end
 local meta = isAsync and refreshSkillMeta(false) or refreshSkillMeta(true)
 local info = meta and meta.byId and meta.byId[skillId]
if not info or not info.owned or info.replaced == true then return false end
 local baseCd = tonumber(info.cooldown) or 0
 local lastUse = state.lastSkillUse[skillId]
if baseCd > 0 and lastUse and (os.clock() - lastUse) < baseCd then
return false
end
if not isAsync and (state.combatBlocking or lp:GetAttribute("IsBlocking") == true) then
state.combatBlocking = false
fireSkillRemote("Block", "Stop")
end
 local _, hm, hrp = getChar()
if not hrp then return false end
if (skillId == "SoulflameDomain" or skillId == "AbsoluteZeroDomain") and not isCharSkillReady(hm, hrp) then
return false
end
 local tPos = aimPos or (hrp.Position + hrp.CFrame.LookVector * 20)
 local dir = (tPos - hrp.Position)
dir = dir.Magnitude > 0.1 and dir.Unit or hrp.CFrame.LookVector
 local payload
if skillId == "QiDash" or skillId == "VoidStep" then
 local lv, rv = hrp.CFrame.LookVector, hrp.CFrame.RightVector
 local f, rt = dir:Dot(Vector3.new(lv.X, 0, lv.Z)), dir:Dot(Vector3.new(rv.X, 0, rv.Z))
 local dStr = math.abs(f) >= math.abs(rt) and (f >= 0 and "Forward" or "Backward") or (rt >= 0 and "Right" or "Left")
payload = { direction = dStr, lockTarget = nil }
else
payload = { aimOrigin = hrp.Position, aimDirection = dir, targetPosition = tPos, targetInstance = nil }
end
if skillId == "QiBlast" then
fireSkillRemote("QiBlast", "PrepareCast", payload)
 local function releaseBlast()
if isAsync and not state.running then return end
state.lastSkillUse["QiBlast"] = os.clock()
 local _, _, rNow = getChar()
 local pNow = (isAsync and rNow) and { aimOrigin = rNow.Position, aimDirection = (tPos - rNow.Position).Magnitude > 0.1 and (tPos - rNow.Position).Unit or dir, targetPosition = tPos, targetInstance = nil } or payload
fireSkillRemote("QiBlast", "QuickRelease", pNow)
end
if isAsync then task.delay(0.08, releaseBlast) else task.wait(0.08); releaseBlast() end
elseif info.skillType == "Toggle" then
fireSkillRemote(skillId, info.category == "Form" and "ToggleForm" or "Toggle")
elseif info.skillType == "Channel" then
fireSkillRemote(skillId, "Start")
 local dur = skillId == "HeavenlyThunder" and 0.65 or (isAsync and 0.35 or 0.25)
if isAsync then
task.delay(dur, function() fireSkillRemote(skillId, "Stop") end)
else
task.wait(dur)
fireSkillRemote(skillId, "Stop")
end
else
fireSkillRemote(skillId, "Cast", payload)
end
state.lastSkillUse[skillId] = os.clock()
return true
end
local function castSkillFast(skillId, aimPos) return castSkillImpl(skillId, aimPos, true) end
local function castSkill(skillId, aimPos) return castSkillImpl(skillId, aimPos, false) end
if getgenv and getgenv().__TocEnv then
getgenv().__TocEnv.castSkill = castSkill
end
E.castSkill,E.castSkillFast,E.collectMapChests,E.collectReadyBosses,E.farmStonesForManual,E.fireSkillRemote=castSkill,castSkillFast,collectMapChests,collectReadyBosses,farmStonesForManual,fireSkillRemote
E.hasReadyMapChest,E.isBossMob,E.isCharSkillReady,E.pickFastestStatToFarm,E.refreshSkillMeta,E.shouldFarmStonesForManual=hasReadyMapChest,isBossMob,isCharSkillReady,pickFastestStatToFarm,refreshSkillMeta,shouldFarmStonesForManual
E.trainAtStation,E.trainWithTool,E.tryBreakthrough=trainAtStation,trainWithTool,tryBreakthrough
