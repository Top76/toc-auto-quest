local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local CoreGui,ReplicatedStorage,RunService=game:GetService("CoreGui"),game:GetService("ReplicatedStorage"),game:GetService("RunService")
local CAVE_ENTRANCE_POS,CAVE_GALLERY_POS,R,SAFEZONE_SHRINE_POS,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots=E.CAVE_ENTRANCE_POS,E.CAVE_GALLERY_POS,E.R,E.SAFEZONE_SHRINE_POS,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots
local autoSaveNearestShrine,autoUpgradeMeridians,castSkill,castSkillFast,checkMerchantForManuals,claimAllRewards,clearFlightAttrs,collectMapChests=E.autoSaveNearestShrine,E.autoUpgradeMeridians,E.castSkill,E.castSkillFast,E.checkMerchantForManuals,E.claimAllRewards,E.clearFlightAttrs,E.collectMapChests
local collectReadyBosses,ensureCaveState,ensureCombatBuffs,ensureFlight,equipBestManual,equipBestRoots,farmStonesForManual,fireSkillRemote=E.collectReadyBosses,E.ensureCaveState,E.ensureCombatBuffs,E.ensureFlight,E.equipBestManual,E.equipBestRoots,E.farmStonesForManual,E.fireSkillRemote
local getChar,getDangerMobs,getUnlockedStations,hasReadyMapChest,isBossMob,isCavePos,isCharSkillReady,isFlyingNow,isInCaveNow=E.getChar,E.getDangerMobs,E.getUnlockedStations,E.hasReadyMapChest,E.isBossMob,E.isCavePos,E.isCharSkillReady,E.isFlyingNow,E.isInCaveNow
local isInTrialOrBreakthrough,isInWaterForDash,isLegitAnchor,leaveStation,lp,maybeMeasureStele,pickFastestStatToFarm,rayCollidable=E.isInTrialOrBreakthrough,E.isInWaterForDash,E.isLegitAnchor,E.leaveStation,E.lp,E.maybeMeasureStele,E.pickFastestStatToFarm,E.rayCollidable
local rayFloor,refreshSkillMeta,rescueIfUnderground,resolvePath,safeInvoke,setCombatBlock,shouldFarmStonesForManual,state=E.rayFloor,E.refreshSkillMeta,E.rescueIfUnderground,E.resolvePath,E.safeInvoke,E.setCombatBlock,E.shouldFarmStonesForManual,E.state
local stopCombatBuffs,syncAutoPausePills,talkToNpc,toVec3,touchLoopBeat,trainAtStation,trainWithTool,travelTo=E.stopCombatBuffs,E.syncAutoPausePills,E.talkToNpc,E.toVec3,E.touchLoopBeat,E.trainAtStation,E.trainWithTool,E.travelTo
local triggerPrompt,tryBreakthrough=E.triggerPrompt,E.tryBreakthrough
local function evadeLethalBossIfNeeded(curMob, opts)
if not state.running or state.evadingDanger or isInTrialOrBreakthrough() then return false end
 local _, hm, hrp = getChar()
if not hrp or not hm or hm.Health <= 0 then return false end
 local now = os.clock()
 local travelChk = opts and opts.travelCheck
 local trainingChk = opts and opts.training
 local checkPos = (opts and opts.dest) or hrp.Position
 local gEnv = getgenv and getgenv().__TocEnv
 local p = hrp.Position
 local inSect = gEnv and gEnv.isInsideSectHall and gEnv.isInsideSectHall(p)
 local inSectZone = inSect or (p.X >= 960 and p.X <= 1040 and p.Z >= -142 and p.Z <= -60 and p.Y >= 72 and p.Y <= 120)
 local dangers = getDangerMobs(curMob)
 local dangerNow = lp:GetAttribute("DangerKind") == "Mob"
 local hpDrop = hm.Health < hm.MaxHealth * 0.90
if trainingChk and lp:GetAttribute("CurrentTrainingStation") ~= nil and not (hm.Health < hm.MaxHealth * 0.95) then
return false
end
if travelChk and state.rushMountUntil and now < state.rushMountUntil and not hpDrop then
return false
end
 local threat, threatDist = nil, math.huge
for _, dg in ipairs(dangers) do
 local dHere = (dg.pos - p).Magnitude
 local dRef = (dg.pos - checkPos).Magnitude
 local alerted = state.dangerAlert and now < state.dangerAlert.untilAt
and (state.dangerAlert.mob == dg.mob or state.dangerAlert.mob == nil)
 local isSup = dg.rank == "SuperBoss" and dg.ratio >= 5.0
 local hot = alerted or dg.inCombat or (dangerNow and (isSup or dHere <= 145)) or (hpDrop and isSup and dHere <= 215)
 local maxTrig = hot and (isSup and 220 or 135)
or ((trainingChk or travelChk) and (isSup and 92 or 65) or (isSup and 125 or 85))
if not ((inSectZone or (travelChk and isFlyingNow())) and not hot) and (dHere <= maxTrig or (not travelChk and dRef <= maxTrig * 0.9)) and dHere < threatDist then
if not travelChk or hot or dg.pos.Y > p.Y - 95 then
threat = dg
threatDist = dHere
end
end
end
if not threat then return false end
if opts and opts.dryRun then return true end
state.evadingDanger = true
state.lastDangerEvade = now
 local dName = threat.mob and (threat.mob:GetAttribute("MobDisplayName") or threat.mob.Name) or "Boss"
state.statusText = "Evading " .. tostring(dName) .. "!"
 local okRun = pcall(function()
stopCombatBuffs()
leaveStation()
 local surf = not isInCaveNow()
 local toShrine = Vector3.new(SAFEZONE_SHRINE_POS.X - hrp.Position.X, 0, SAFEZONE_SHRINE_POS.Z - hrp.Position.Z)
 local toThreat = Vector3.new(threat.pos.X - hrp.Position.X, 0, threat.pos.Z - hrp.Position.Z)
 local shrinePathClear = true
if toShrine.Magnitude > 30 and toThreat.Magnitude > 5 and toThreat.Magnitude < toShrine.Magnitude + 40 then
 local sDir = toShrine.Unit
 local proj = math.clamp(toThreat:Dot(sDir), 0, toShrine.Magnitude)
 local closestPt = Vector3.new(hrp.Position.X, 0, hrp.Position.Z) + sDir * proj
if (closestPt - Vector3.new(threat.pos.X, 0, threat.pos.Z)).Magnitude < 135 then
shrinePathClear = false
end
end
 local useShrine = surf and shrinePathClear
and ((hrp.Position - SAFEZONE_SHRINE_POS).Magnitude <= 550)
and ((threat.pos - SAFEZONE_SHRINE_POS).Magnitude >= 245)
 local fleeDest
if useShrine then
fleeDest = SAFEZONE_SHRINE_POS
else
 local away = Vector3.new(hrp.Position.X - threat.pos.X, 0, hrp.Position.Z - threat.pos.Z)
 local dir = away.Magnitude > 1 and away.Unit or Vector3.new(1, 0, 0)
 local rawFlee = threat.pos + dir * 390
 local wCenter = gEnv and gEnv.WORLD_CENTER or Vector3.new(0, 0, 0)
 local maxRad = (gEnv and gEnv.MAX_SURFACE_RADIUS or 2200) - 40
if surf and Vector2.new(rawFlee.X - wCenter.X, rawFlee.Z - wCenter.Z).Magnitude > maxRad then
 local toCtr = Vector3.new(wCenter.X - threat.pos.X, 0, wCenter.Z - threat.pos.Z)
dir = toCtr.Magnitude > 1 and toCtr.Unit or Vector3.new(0, 0, 1)
rawFlee = threat.pos + dir * 390
end
fleeDest = Vector3.new(rawFlee.X, math.max(hrp.Position.Y + 45, threat.pos.Y + 95, surf and 240 or 505), rawFlee.Z)
end
 local evadeDashId = state.dashSkillId or "QiDash"
if not inSect and not isFlyingNow() and lp:GetAttribute("IsFlightBoosting") ~= true and lp:GetAttribute("FlightBoostHeld") ~= true
and (evadeDashId ~= "QiDash" or not isInWaterForDash(hm, hrp, nil)) then
pcall(function() castSkillFast(evadeDashId, fleeDest) end)
end
 local tStart = os.clock()
 local lastSafeOut = false
while state.running and os.clock() - tStart < 8.5 do
touchLoopBeat()
 local _, chm, chr = getChar()
if not chr or not chm or chm.Health <= 0 then break end
 local mRoot = threat.mob and threat.mob.Parent and threat.mob:FindFirstChild("HumanoidRootPart")
 local dPosNow = mRoot and mRoot.Position or threat.pos
 local distNow = (chr.Position - dPosNow).Magnitude
 local atSafeShrine = useShrine and ((chr.Position - SAFEZONE_SHRINE_POS).Magnitude <= 35)
lastSafeOut = atSafeShrine or distNow >= 255
 local stillHot = (threat.mob and threat.mob:GetAttribute("MobInCombat") == true)
or (lp:GetAttribute("DangerKind") == "Mob")
or (state.dangerAlert and os.clock() < state.dangerAlert.untilAt)
if (atSafeShrine or distNow >= 350) and not stillHot then
if isFlyingNow() and gEnv and gEnv.ensureFlight then gEnv.ensureFlight(false) end
chr.AssemblyLinearVelocity = Vector3.zero
break
end
if atSafeShrine or distNow >= 350 then
if isFlyingNow() and gEnv and gEnv.ensureFlight then gEnv.ensureFlight(false) end
task.wait(0.35)
else
if state.autoFlight and surf and not isFlyingNow() and gEnv and gEnv.buildNavExcludes and gEnv.hasFlightClearance and gEnv.ensureFlight then
 local wallEx = gEnv.buildNavExcludes()
if gEnv.hasFlightClearance(chr.Position, wallEx, false) then
gEnv.ensureFlight(true)
end
end
if isFlyingNow() then
travelTo(fleeDest, function()
 local _, _, r2 = getChar()
if not state.running or not r2 then return true end
return os.clock() - tStart >= 7.5 or (r2.Position - dPosNow).Magnitude >= 360
or (useShrine and (r2.Position - SAFEZONE_SHRINE_POS).Magnitude <= 32)
end, true)
else
 local sd = (gEnv and gEnv.isInsideSectHall and gEnv.isInsideSectHall(chr.Position))
and gEnv.SECT_HALL_DOOR and gEnv.SECT_HALL_DOOR[2] or fleeDest
chm.WalkSpeed = 40
if sd.Y > chr.Position.Y + 3.5 then chm.Jump = true end
chm:MoveTo(sd)
task.wait(0.18)
end
end
end
if lastSafeOut and isFlyingNow() and gEnv and gEnv.ensureFlight then gEnv.ensureFlight(false) end
end)
state.evadingDanger = false
state.lastCombatBuffCheck = 0
state.dangerAlert = nil
state.statusText = "Safe from " .. tostring(dName)
if not okRun then task.wait(0.5) end
return true
end
if getgenv and getgenv().__TocEnv then
getgenv().__TocEnv.evadeLethalBossIfNeeded = evadeLethalBossIfNeeded
end
local function gatherHerbs(stopCond)
leaveStation()
 local folder = workspace.World1:FindFirstChild("SpiritHerbs")
if not folder then return false end
while state.running and state.autoQuest and not (stopCond and stopCond()) do
touchLoopBeat()
 local _, _, hrp = getChar()
if not hrp then break end
 local bestHerb, bestPrompt, bestPos, bestDist = nil, nil, nil, math.huge
for _, herb in ipairs(folder:GetChildren()) do
if herb:GetAttribute("PickedLocally") == nil then
 local prompt = herb:FindFirstChildWhichIsA("ProximityPrompt", true)
if prompt and prompt.Enabled then
 local pos = prompt.Parent:IsA("BasePart") and prompt.Parent.Position or herb:GetPivot().Position
 local d = (pos - hrp.Position).Magnitude
if d < bestDist then
bestDist = d
bestHerb = herb
bestPrompt = prompt
bestPos = pos
end
end
end
end
if not bestHerb then break end
state.statusText = "Gathering " .. bestHerb.Name
if travelTo(bestPos + Vector3.new(0, 1.5, -2.5), stopCond) then
task.wait(0.2)
 local _, _, curHrp = getChar()
if curHrp and bestPrompt.Enabled then
workspace.CurrentCamera.CFrame = CFrame.lookAt(curHrp.Position + Vector3.new(0, 3, -4), bestPos)
task.wait(0.25)
fireproximityprompt(bestPrompt)
task.wait(0.5)
if bestHerb:GetAttribute("PickedLocally") == nil and bestPrompt.Enabled then
 local dur = bestPrompt.HoldDuration or 2.9
pcall(function() bestPrompt:InputHoldBegin() end)
task.wait(dur + 0.15)
pcall(function() bestPrompt:InputHoldEnd() end)
task.wait(0.4)
end
end
end
end
end
local function findMatchingMob(mobSet, wantCave, matchFn, ignoreGuardDanger)
 local char, myHum, hrp = getChar()
if not hrp then return nil end
 local am = workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")
if not am then return nil end
 local dangers = getDangerMobs(nil)
 local myMaxHp = myHum and myHum.MaxHealth or 100000
 local best, bestScore = nil, math.huge
for _, m in ipairs(am:GetChildren()) do
 local mobId = m:GetAttribute("MobId")
if (matchFn and matchFn(m) or mobSet[mobId]) then
 local hum = m:FindFirstChildOfClass("Humanoid")
 local mhrp = m:FindFirstChild("HumanoidRootPart")
if hum and hum.Health > 0 and mhrp and (wantCave == nil or isCavePos(mhrp.Position) == wantCave) then
 local d = (mhrp.Position - hrp.Position).Magnitude
 local ratio = hum.MaxHealth / math.max(1, myMaxHp)
 local rank = tostring(m:GetAttribute("MobRank") or "")
 local dangerPenalty = 0
if ratio > 2 then
dangerPenalty = 100000 + math.min(ratio, 1000) * 1000
end
if rank == "SuperBoss" then
dangerPenalty = dangerPenalty + 500000
elseif rank == "Boss" then
dangerPenalty = dangerPenalty + 150000
end
if dangerPenalty == 0 then
for _, dg in ipairs(dangers) do
if dg.mob ~= m and not (ignoreGuardDanger and dg.mob:GetAttribute("WorldInheritanceGuard") ~= nil) then
 local md = (mhrp.Position - dg.pos).Magnitude
if md < dg.avoidRad then
dangerPenalty = dg.rank == "SuperBoss" and 250000 or 40000
break
end
end
end
end
 local score = d + dangerPenalty
if score < bestScore then
bestScore = score
best = m
end
end
end
end
return best
end
local function resolveMobFallback(obj, wantCave)
 local pos = toVec3(obj.targetPosition)
if not pos and obj.markerTargetPath then
 local inst = resolvePath(obj.markerTargetPath)
if inst then
pos = inst:IsA("BasePart") and inst.Position or inst:GetPivot().Position
end
end
if not pos then
 local qbt = workspace:FindFirstChild("QuestBeamTarget")
if qbt then
 local qPos = qbt:IsA("BasePart") and qbt.Position or qbt:GetPivot().Position
if wantCave == nil or isCavePos(qPos) == wantCave then
pos = qPos
end
end
end
if not pos and wantCave then
pos = CAVE_GALLERY_POS
end
return pos
end
local function huntOpBossDrops(allowCave)
 local gEnv = getgenv and getgenv().__TocEnv
 local fightFn = gEnv and gEnv.fightMobs
if not fightFn then return false end
 local am = workspace.World1:FindFirstChild("MobSpawns") and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")
if not am then return false end
 local readyList = collectReadyBosses(allowCave)
if #readyList == 0 then return false end
 local anyKilled = false
 local lockCave = nil
 local kills = 0
for _, item in ipairs(readyList) do
touchLoopBeat()
 local def = item.def
if (lockCave == nil or lockCave == def.cave) and kills < 3 then
 local mSet = {[def.mob] = true}
for _, v in ipairs(def.variants or {}) do mSet[v] = true end
 local tracked = {}
for _, m in ipairs(am:GetChildren()) do
if mSet[m:GetAttribute("MobId")] then
 local mh = m:FindFirstChildOfClass("Humanoid")
if mh and mh.Health > 0 then tracked[m] = mh end
end
end
if next(tracked) then
if def.cave then state.lastCaveBossHunt = os.clock() end
lockCave = def.cave
 local candRoot = item.mob and item.mob:FindFirstChild("HumanoidRootPart")
 local targetPos = def.cave and (candRoot and candRoot.Position or def.fallbackPos) or nil
 local killed = false
fightFn({
mob = def.mob,
variants = def.variants,
targetPosition = targetPos,
text = "Boss Drop Hunt: " .. def.mob,
}, function()
if not state.running or not state.autoQuest or not state.autoBossHunt then return true end
for tm, tmh in pairs(tracked) do
if not tm.Parent or tmh.Health <= 0 then
killed = true
return true
end
end
return false
end, nil)
state.bossHuntCooldowns[item.cid] = os.clock() + (def.cd or 90)
if killed then
anyKilled = true
kills += 1
state.dropNeedSnap = nil
if not item.fast then break end
end
end
end
end
state.lastBossHunt = os.clock()
return anyKilled
end
local BOSS_MAX_HP_RATIO = 4.5
local function bossRecoveryPlan(reason, deaths, baseHp, bossHp, healthMultiplier, now)
 local targetHp = 0
if reason == "tooStrong" or reason == "noDamage" or deaths >= 2 or bossHp > baseHp * healthMultiplier * BOSS_MAX_HP_RATIO then
 local growth = reason == "death" and 1.35 or (reason == "tooStrong" or reason == "retreat") and 1.15 or 1.2
targetHp = math.max(baseHp * growth, bossHp / (BOSS_MAX_HP_RATIO * healthMultiplier))
end
return targetHp, now
end
local function baseCombatHealth(hum)
 local multiplier = math.max(1, tonumber(lp:GetAttribute("ActiveSkillHealthMultiplier")) or 1)
return hum.MaxHealth / multiplier, multiplier
end
local function combatResourcesReady(minFrac)
 local frac = minFrac or 0.25
 local stats = lp:FindFirstChild("Stats")
for _, pair in ipairs({{"CurrentStamina", "MaxStamina"}, {"CurrentQiEnergy", "MaxQiEnergy"}}) do
 local cur = stats and stats:FindFirstChild(pair[1])
 local max = stats and stats:FindFirstChild(pair[2])
if cur and max and max.Value > 0 and cur.Value < max.Value * frac then return false end
end
return true
end
local function getCombatGroundExclude(char, mob)
 local ex = {char, mob}
 local mapTerrain = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Terrain")
if mapTerrain and mapTerrain:FindFirstChild("Trees") then
table.insert(ex, mapTerrain.Trees)
end
 local caveFolder = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("Cave")
if caveFolder and caveFolder:FindFirstChild("Foliage") then
table.insert(ex, caveFolder.Foliage)
end
return ex
end
local function safeCombatGroundPos(fromPos, wantedXZ, groundEx, wallEx)
 local floor = rayFloor(wantedXZ + Vector3.new(0, 14, 0), -42, groundEx)
if not floor then return nil end
if isInCaveNow() and floor.Position.Y < 480 then return nil end
 local dest = Vector3.new(wantedXZ.X, floor.Position.Y + 3, wantedXZ.Z)
 local origin = Vector3.new(fromPos.X, math.max(fromPos.Y, dest.Y) + 1.5, fromPos.Z)
 local delta = Vector3.new(dest.X - origin.X, 0, dest.Z - origin.Z)
if delta.Magnitude > 1 and rayCollidable(origin, delta, wallEx) then
return nil
end
return dest
end
local function queueBossRecovery(mob, targetHum, hum, questId, reason, attemptBaseHp, attemptMultiplier)
 local id = tostring(mob:GetAttribute("MobId") or mob.Name)
if reason == "death" and state.bossForceAttempt then
state.bossForceAttempt[id] = nil
end
 local deaths = state.bossDeaths[id] or 0
if reason ~= "tooStrong" then
deaths = deaths + 1
state.bossDeaths[id] = deaths
end
if not questId then
state.bossHuntCooldowns[id] = os.clock() + 180
return false
end
 local baseHp, multiplier = baseCombatHealth(hum)
if reason == "death" and attemptBaseHp then
baseHp, multiplier = attemptBaseHp, attemptMultiplier
end
 local ratio = targetHum.MaxHealth / math.max(1, baseHp * multiplier)
if deaths < 2 and reason ~= "noDamage" and reason ~= "tooStrong" and ratio <= BOSS_MAX_HP_RATIO then
return false
end
 local targetHp, retryAt = bossRecoveryPlan(reason, deaths, baseHp, targetHum.MaxHealth, multiplier, os.clock())
 local stats = lp:FindFirstChild("Stats")
 local qR = stats and stats:FindFirstChild("QiRealm") and stats.QiRealm.Value or 0
 local pR = stats and stats:FindFirstChild("PhysiqueRealm") and stats.PhysiqueRealm.Value or 0
 local qVal = stats and stats:FindFirstChild("Qi") and stats.Qi.Value or 0
 local pVal = stats and stats:FindFirstChild("Physique") and stats.Physique.Value or 0
 local now = os.clock()
 local dur = (reason == "noDamage") and 60 or (ratio > BOSS_MAX_HP_RATIO * 2 and 240 or 120)
state.bossRecovery = {
name = mob:GetAttribute("MobDisplayName") or mob.Name,
mobId = id,
questId = questId,
bossHp = targetHum.MaxHealth,
healthMultiplier = multiplier,
startHp = baseHp * multiplier,
startStatsSum = qVal + pVal,
targetHp = targetHp,
needBreakthrough = (reason == "noDamage"),
startQiRealm = qR,
startPhysRealm = pR,
lastQiRealm = qR,
lastPhysRealm = pR,
retryAt = retryAt,
untilAt = now + dur,
extensions = 0,
}
state.statusText = string.format("Training before %s (%.1fx HP)", state.bossRecovery.name, ratio)
return true
end
local function recoverForBoss(plan)
touchLoopBeat()
 local _, hum = getChar()
 local name = plan.name
if not hum or hum.Health <= 0 or os.clock() < plan.retryAt or isInTrialOrBreakthrough() then
state.statusText = "Recovering before retrying " .. name
task.wait(0.6)
return
end
if os.clock() - (state.lastRecoverMaint or 0) >= 20 then
state.lastRecoverMaint = os.clock()
pcall(claimAllRewards)
pcall(autoUpgradeMeridians)
pcall(autoOptimizeAptitude)
pcall(autoOptimizeRoots, false, "Qi")
pcall(checkMerchantForManuals, false)
end
if state.autoChests and not isInCaveNow() and os.clock() - (state.lastRecoverChest or 0) >= 180 and hasReadyMapChest(true, true) then
state.lastRecoverChest = os.clock()
pcall(collectMapChests, true)
end
 local stats = lp:FindFirstChild("Stats")
 local qR = stats and stats:FindFirstChild("QiRealm") and stats.QiRealm.Value or 0
 local pR = stats and stats:FindFirstChild("PhysiqueRealm") and stats.PhysiqueRealm.Value or 0
 local qVal = stats and stats:FindFirstChild("Qi") and stats.Qi.Value or 0
 local pVal = stats and stats:FindFirstChild("Physique") and stats.Physique.Value or 0
 local curBaseHp, curMult = baseCombatHealth(hum)
 local curEffHp = math.max(hum.MaxHealth, curBaseHp * (plan.healthMultiplier or curMult or 1))
 local curRatio = plan.bossHp and (plan.bossHp / math.max(1, curEffHp)) or 0
 local realmGained = qR > (plan.startQiRealm or qR) or pR > (plan.startPhysRealm or pR)
 local realmStep = qR > (plan.lastQiRealm or plan.startQiRealm or qR) or pR > (plan.lastPhysRealm or plan.startPhysRealm or pR)
 local hpReady = curBaseHp >= (plan.targetHp or 0)
 local safeEnough = (not plan.bossHp) or (curRatio <= 5.2)
 local timedOut = os.clock() >= (plan.untilAt or math.huge)
if realmStep and not hpReady and not safeEnough then
plan.lastQiRealm = qR
plan.lastPhysRealm = pR
plan.extensions = 0
plan.untilAt = os.clock() + 180
plan.startHp = math.max(plan.startHp or 0, curEffHp)
plan.startStatsSum = math.max(plan.startStatsSum or 0, qVal + pVal)
timedOut = false
elseif timedOut and not hpReady and not safeEnough then
 local madeProgress = realmGained
or (curEffHp > (plan.startHp or 0) * 1.04)
or ((qVal + pVal) > (plan.startStatsSum or 0) * 1.05)
 local maxExt = (curRatio > 12 or plan.needBreakthrough) and 8 or 2
if madeProgress and (plan.extensions or 0) < maxExt then
plan.extensions = (plan.extensions or 0) + 1
plan.untilAt = os.clock() + 180
plan.startHp = math.max(plan.startHp or 0, curEffHp)
plan.startStatsSum = math.max(plan.startStatsSum or 0, qVal + pVal)
timedOut = false
end
end
if (hpReady and not plan.needBreakthrough)
or (realmGained and safeEnough and not plan.needBreakthrough)
or (realmGained and not plan.bossHp)
or timedOut then
if timedOut and not hpReady and not safeEnough and curRatio > 15 then
plan.untilAt = os.clock() + 120
return
end
if hum.Health < hum.MaxHealth * 0.90 or not combatResourcesReady(0.25) then
state.statusText = "Recovering HP & energy before retrying " .. name
task.wait(0.6)
return
end
if timedOut and not safeEnough and plan.mobId then
state.bossForceAttempt = state.bossForceAttempt or {}
state.bossForceAttempt[plan.mobId] = os.clock() + 210
end
if plan.mobId then
state.bossDeaths[plan.mobId] = (realmGained or hpReady) and nil or math.min(state.bossDeaths[plan.mobId] or 0, 1)
end
state.bossRecovery = nil
state.bossRetryQuest = plan.questId
return
end
state.questText = "Powering up for " .. name
 local okB, bInfo = safeInvoke(R.GetBreakthroughInfo, 5.5)
 local stat = "Physique"
if okB and type(bInfo) == "table" then
 local pInfo = bInfo.Physique
if plan.needBreakthrough or (pInfo and pInfo.requiredQiRealm and qR < pInfo.requiredQiRealm and (pInfo.percent or 0) >= 0.98) then
stat = pickFastestStatToFarm(bInfo)
if stat ~= "qi" and plan.needBreakthrough and bInfo.Qi and bInfo.Qi.cost then
stat = "qi"
end
stat = (stat == "qi") and "Qi" or "Physique"
elseif pInfo and pInfo.canBreakthrough ~= true and not pInfo.cost then
stat = "Qi"
end
end
state.objText = string.format("Train %s (HP %.3g / %.3g)", stat, curBaseHp, plan.targetHp or 0)
if os.clock() - (state.lastAutoBtCheck or 0) >= 8 then
state.lastAutoBtCheck = os.clock()
if tryBreakthrough("Physique") or tryBreakthrough("Qi") then
return
end
end
if stat == "Physique" and isInCaveNow() then
 local gEnv = getgenv and getgenv().__TocEnv
if gEnv and gEnv.ensureCaveState then
gEnv.ensureCaveState(false, function() return not state.running or not state.autoQuest end)
end
end
 local deadline = math.min(os.clock() + 30, plan.untilAt or (os.clock() + 30))
 local trained = trainAtStation(stat:lower(), nil, nil, function()
 local _, currentHum = getChar()
if not state.running or not state.autoQuest or isInTrialOrBreakthrough() then return true end
if not currentHum or currentHum.Health <= 0 or os.clock() >= deadline then return true end
if not plan.needBreakthrough and baseCombatHealth(currentHum) >= (plan.targetHp or 0) then return true end
 local okC, bi = safeInvoke(R.GetBreakthroughInfo, 5.5)
if okC and bi then
if (bi.Physique and bi.Physique.canBreakthrough)
or (bi.Qi and (bi.Qi.canBreakthrough or (bi.Qi.requiresTribulation and bi.Qi.canAttemptTribulation))) then
return true
end
end
return false
end)
if not trained then task.wait(2) end
end
local function combatReadiness(mob, hum, questId)
 local mh = mob and mob:FindFirstChildOfClass("Humanoid")
if not hum or hum.Health <= 0 or not mh or mh.Health <= 0 then return false, "No living character/target" end
 local baseHp, multiplier = baseCombatHealth(hum)
 local effectiveHp = math.max(hum.MaxHealth, baseHp * multiplier)
 local ratio = mh.MaxHealth / math.max(1, effectiveHp)
if isBossMob(mob, mh, hum) then
 local id = tostring(mob:GetAttribute("MobId") or mob.Name)
 local huntCap = state.autoBlockParry and 4.6 or 3.2
if not questId and ratio > huntCap then
return false, string.format("Boss too strong (%.1fx HP): skipping", ratio), "tooStrong"
end
 local forceUntil = state.bossForceAttempt and state.bossForceAttempt[id] or 0
if questId and os.clock() < forceUntil then
return true
end
 local rank = tostring(mob:GetAttribute("MobRank") or "")
 local deaths = state.bossDeaths[id] or 0
 local tooStrongThresh = (rank == "SuperBoss") and 5.5 or 6.5
if questId and (ratio > tooStrongThresh or (deaths >= 1 and ratio > BOSS_MAX_HP_RATIO)) then
return false, string.format("Boss too strong (%.1fx HP): train first", ratio), "tooStrong"
end
end
return true
end
getgenv().__TocCombatReadiness = combatReadiness
local function classifyTitleTarget(mob, isBoss)
 local id = tostring(mob:GetAttribute("MobId") or mob.Name)
 local style = tostring(mob:GetAttribute("MobCombatStyle") or "")
 local full = mob:GetFullName()
 local isSS = full:find("SwordSect", 1, true) ~= nil
or id == "SwordMasterBao" or id == "GiftedSwordDisciple" or id == "SwordPatriarch"
or id:find("SwordDisciple", 1, true) ~= nil
 local isBD = id:find("Bandit", 1, true) ~= nil
 local isBS = (style == "Beast")
return {
isBoss = isBoss == true,
SwordSect = isSS, Bandit = isBD, Beast = isBS,
key = (isBoss and "B:" or "M:") .. (isSS and "SS" or isBD and "BD" or isBS and "BS" or "G"),
}
end
local function fightMobs(obj, stopCond, questId)
leaveStation()
autoOptimizeBloodline("Combat")
equipBestRoots("Combat")
equipBestManual("Combat")
ensureCombatBuffs(true)
 local mobSet = {}
if obj.mob then mobSet[obj.mob] = true end
for _, id in ipairs(obj.mobs or {}) do mobSet[id] = true end
for _, id in ipairs(obj.variants or {}) do mobSet[id] = true end
 local wantCave = false
if obj.markerTargetPath and tostring(obj.markerTargetPath):find("NineBendsGrotto") then
wantCave = true
elseif obj.text and tostring(obj.text):lower():find("nine bends grotto") then
wantCave = true
elseif isCavePos(toVec3(obj.targetPosition)) then
wantCave = true
end
if wantCave and not isInCaveNow() then
autoSaveNearestShrine(CAVE_ENTRANCE_POS, 850)
if not ensureCaveState(true, stopCond) then
stopCombatBuffs()
task.wait(0.8)
return
end
elseif not wantCave and isInCaveNow() then
if not ensureCaveState(false, stopCond) then
stopCombatBuffs()
task.wait(0.8)
return
end
end
 local fallbackPos = resolveMobFallback(obj, wantCave)
if not wantCave then
autoSaveNearestShrine(fallbackPos, 850)
end
 local COMBAT_SKILLS = {
{id = "BonePatriarchPalm", cd = 16.2},
{id = "RiftSlash", cd = 10.2},
{id = "AzureSword", cd = 9.2},
{id = "HeavenlyThunder", cd = 8.2},
{id = "DragonVeinRush", cd = 5.2},
{id = "PineFellingFist", cd = 6.2},
{id = "QiBallBarrage", cd = 8.2},
{id = "QiBlast", cd = 2.2},
}
while state.running and state.autoQuest and not stopCond() do
touchLoopBeat()
if not getChar() then break end
 local mob = findMatchingMob(mobSet, wantCave, obj.matchFn, obj.ignoreGuardDanger)
if not mob then
fallbackPos = resolveMobFallback(obj, wantCave) or fallbackPos
state.statusText = wantCave and "Moving inside Nine Bends Grotto..." or "Waiting for mob spawn..."
if fallbackPos then
travelTo(fallbackPos + Vector3.new(0, 3, 0), stopCond)
end
task.wait(0.5)
else
 local mHrp = mob:FindFirstChild("HumanoidRootPart")
 local mHum = mob:FindFirstChildOfClass("Humanoid")
 local _, readyHum = getChar()
 local bossFight = isBossMob(mob, mHum, readyHum)
 local ready, reason, reasonCode = combatReadiness(mob, readyHum, questId)
if not ready then
stopCombatBuffs()
state.statusText = reason
if bossFight and readyHum and mHum then
if not questId then
state.bossHuntCooldowns[tostring(mob:GetAttribute("MobId") or mob.Name)] = os.clock() + 180
return false
end
if queueBossRecovery(mob, mHum, readyHum, questId, reasonCode or "recover") then
return false
end
end
task.wait(0.8)
return false
end
 local regenStart = os.clock()
while state.running and state.autoQuest and readyHum and readyHum.Health > 0
and (readyHum.Health < readyHum.MaxHealth * 0.85 or (not combatResourcesReady(0.25) and mHum and mHum.MaxHealth * 8 > readyHum.MaxHealth))
and os.clock() - regenStart < 6 and not stopCond() do
touchLoopBeat()
state.statusText = readyHum.Health < readyHum.MaxHealth * 0.85 and "Recovering HP before fight..." or "Recovering energy before fight..."
task.wait(0.3)
_, readyHum = getChar()
end
if not readyHum or readyHum.Health <= 0 then
stopCombatBuffs()
return false
end
state.statusText = "Fighting " .. (mob:GetAttribute("MobDisplayName") or mob.Name)
autoEquipBestTitle("Combat", classifyTitleTarget(mob, bossFight))
if mHrp and mHum then
state.activeFightMob = mob
 local extOk, extSize = pcall(function() return mob:GetExtentsSize() end)
 local mobRad = extOk and extSize and math.clamp(math.max(extSize.X, extSize.Z) * 0.42, 2.5, 6.5) or 3.5
 local meleeDist = mobRad + (bossFight and 3.8 or 2.8)
 local attemptBaseHp, attemptMultiplier = baseCombatHealth(readyHum)
 local approachPos = mHrp.Position - mHrp.CFrame.LookVector * meleeDist + Vector3.new(0, 0.5, 0)
 local travelFails = 0
 local preRespawnAt = state.lastSmartRespawnAt
 local initTravelOk = travelTo(approachPos, function()
return (not state.respawnTeleporting and preRespawnAt == state.lastSmartRespawnAt and readyHum.Health <= 0) or stopCond() or not mob.Parent or mHum.Health <= 0
end)
if preRespawnAt ~= state.lastSmartRespawnAt then
 local _, freshHum = getChar()
if freshHum then
readyHum = freshHum
attemptBaseHp, attemptMultiplier = baseCombatHealth(readyHum)
end
end
if not initTravelOk and mob.Parent and mHum.Health > 0 and readyHum.Health > 0 and not stopCond() then
travelFails = 1
end
if readyHum.Health <= 0 then
state.activeFightMob = nil
if bossFight then
if queueBossRecovery(mob, mHum, readyHum, questId, "death", attemptBaseHp, attemptMultiplier) then
stopCombatBuffs()
return false
end
end
stopCombatBuffs()
task.wait(1.0)
return false
end
if evadeLethalBossIfNeeded(mob) then
state.activeFightMob = nil
stopCombatBuffs()
return false
end
if isFlyingNow() then
ensureFlight(false)
end
ensureCombatBuffs(true, mHum)
 local lastAttack, lastLauncher, lastSkill = 0, 0, 0
 local lastBuffCheck = os.clock()
 local previousHealth, previousMaxHealth = readyHum.Health, readyHum.MaxHealth
 local lowestBossHp, lastBossDamageAt, engaged = mHum.Health, os.clock(), false
 local RANGED_SKILLS = {{id = "QiBlast", cd = 2.2}, {id = "QiBallBarrage", cd = 8.2, range = 55}, {id = "AzureSword", cd = 9.2}, {id = "HeavenlyThunder", cd = 8.2}}
 local function tryGoldenBell(humNow, frac, nowT)
if state.autoBlockParry and state.ownedGoldenBell and humNow.Health < humNow.MaxHealth * frac
and nowT - (state.lastSkillUse["GoldenBell"] or 0) > 12.4 then
setCombatBlock(false)
state.lastSkillUse["GoldenBell"] = nowT
task.spawn(function()
pcall(function() R.RequestSkill:FireServer("GoldenBell", "Start") end)
task.wait(0.65)
pcall(function() R.RequestSkill:FireServer("GoldenBell", "Stop") end)
end)
end
end
 local function tryRangedPoke(hrpNow, mRootNow, nowT, minCd, includeThunder)
if nowT - lastSkill < minCd then return end
lastSkill = nowT
 local dist = (hrpNow.Position - mRootNow.Position).Magnitude
for _, sk in ipairs(RANGED_SKILLS) do
if (includeThunder or sk.id ~= "HeavenlyThunder") and dist <= (sk.range or 92) and nowT - (state.lastSkillUse[sk.id] or 0) > sk.cd then
if castSkillFast(sk.id, mRootNow.Position) then break end
end
end
end
while state.running and state.autoQuest and readyHum.Health > 0
and not stopCond() and mob.Parent and mHum.Health > 0 do
touchLoopBeat()
 local char, hum, hrp = getChar()
if not hrp or not hum or hum ~= readyHum then
break
end
if evadeLethalBossIfNeeded(mob) then
state.activeFightMob = nil
stopCombatBuffs()
return false
end
if os.clock() - lastBuffCheck >= 3 then
lastBuffCheck = os.clock()
ensureCombatBuffs(true, mHum)
end
 local burst = previousMaxHealth == hum.MaxHealth and previousHealth - hum.Health or 0
previousHealth, previousMaxHealth = hum.Health, hum.MaxHealth
if bossFight and mHum.Health < lowestBossHp then
lowestBossHp = mHum.Health
lastBossDamageAt = os.clock()
end
 local stalled = bossFight and engaged and (os.clock() - lastBossDamageAt >= 25)
 local lowHpThresh = bossFight and 0.42 or 0.30
 local burstThresh = bossFight and 0.38 or 0.50
if hum.Health < hum.MaxHealth * lowHpThresh
or (burst >= hum.MaxHealth * burstThresh and hum.Health < hum.MaxHealth * 0.68)
or stalled then
setCombatBlock(false)
if not stalled then tryGoldenBell(hum, 1.0, os.clock()) end
state.statusText = stalled and "Boss took no damage (25s) - resetting" or "Low HP - kiting & poking..."
 local gEx = getCombatGroundExclude(char, mob)
if stalled then
 local awayDir = (hrp.Position - mHrp.Position)
 local flatAway = Vector3.new(awayDir.X, 0, awayDir.Z)
 local dirUnit = flatAway.Magnitude > 0.1 and flatAway.Unit or Vector3.new(1, 0, 0)
 local retreatPos = hrp.Position + dirUnit * 44
 local safePt = safeCombatGroundPos(hrp.Position, retreatPos, gEx, {char, mob})
if safePt then
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.CFrame = CFrame.lookAt(safePt, Vector3.new(mHrp.Position.X, safePt.Y, mHrp.Position.Z))
else
travelTo(retreatPos, stopCond)
end
if queueBossRecovery(mob, mHum, readyHum, questId, "noDamage", attemptBaseHp, attemptMultiplier) then
stopCombatBuffs()
return false
end
stopCombatBuffs()
return false
end
if bossFight and not questId then
state.bossHuntCooldowns[tostring(mob:GetAttribute("MobId") or mob.Name)] = os.clock() + 180
stopCombatBuffs()
return false
end
 local rt = os.clock()
 local kiteDur = bossFight and 8.5 or 5.5
while state.running and state.autoQuest and not stopCond() and mob.Parent and mHum.Health > 0
and hum.Parent and hum.Health > 0 and hum.Health < hum.MaxHealth * 0.78 and os.clock() - rt < kiteDur do
touchLoopBeat()
 local nowK = os.clock()
 local kTell = state.mobTells[mob]
 local kParry = state.autoBlockParry and kTell and kTell.parryStart and not kTell.perilUntil
and nowK >= kTell.parryStart and nowK <= kTell.parryEnd
and (hrp.Position - mHrp.Position).Magnitude <= 30
if kParry then
hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(mHrp.Position.X, hrp.Position.Y, mHrp.Position.Z))
setCombatBlock(true)
else
setCombatBlock(false)
 local away = Vector3.new(hrp.Position.X - mHrp.Position.X, 0, hrp.Position.Z - mHrp.Position.Z)
 local radDir = away.Magnitude > 0.5 and away.Unit or Vector3.new(1, 0, 0)
 local strafeDir = Vector3.new(-radDir.Z, 0, radDir.X)
 local kGoal = mHrp.Position + radDir * 44 + strafeDir * (math.sin(nowK * 1.8) * 18)
 local safeK = safeCombatGroundPos(hrp.Position, kGoal, gEx, {char, mob})
if safeK then
hum.WalkSpeed = 36
hum:MoveTo(safeK)
else
hum:MoveTo(hrp.Position + radDir * 24)
end
tryRangedPoke(hrp, mHrp, nowK, 0.9, true)
end
task.wait(0.08)
end
setCombatBlock(false)
 local bossFrac = mHum.Health / math.max(1, mHum.MaxHealth)
if bossFight and (hum.Health <= 0 or (hum.Health < hum.MaxHealth * 0.45 and not (bossFrac <= 0.15 and hum.Health > hum.MaxHealth * 0.12))) then
if queueBossRecovery(mob, mHum, readyHum, questId, hum.Health <= 0 and "death" or "retreat", attemptBaseHp, attemptMultiplier) then
stopCombatBuffs()
return false
end
end
end
 local now = os.clock()
 local gEx = getCombatGroundExclude(char, mob)
 local action = bossFight and tostring(mob:GetAttribute("MobAction") or ""):lower() or ""
 local tell = state.mobTells[mob]
if tell and now > math.max(tell.parryEnd or 0, tell.perilUntil or 0) + 0.5 then
state.mobTells[mob] = nil
tell = nil
end
 local perilActive = tell and tell.perilUntil and now < tell.perilUntil
 local parryActive = state.autoBlockParry and not perilActive and tell and tell.parryStart
and now >= tell.parryStart and now <= tell.parryEnd
and (now - (state.lastParrySuccessAt or 0) > 0.12)
and (hrp.Position - mHrp.Position).Magnitude <= 30
 local dangerous = perilActive or (bossFight and not tell and (
action:find("swing", 1, true) or action:find("slash", 1, true)
or action:find("rush", 1, true) or action:find("whirl", 1, true)
or action:find("slam", 1, true) or action:find("stomp", 1, true)
or action:find("cleave", 1, true)
))
 local bossStaggered = mob:GetAttribute("ParryStaggered") == true or mob:GetAttribute("GuardBroken") == true
 local bossBlocking = mob:GetAttribute("IsBlocking") == true
if dangerous and not parryActive then
setCombatBlock(false)
tryGoldenBell(hum, 0.65, now)
 local delta = hrp.Position - mHrp.Position
 local flat = Vector3.new(delta.X, 0, delta.Z)
if flat.Magnitude < 1 then flat = -mHrp.CFrame.LookVector end
 local side = Vector3.new(-flat.Z, 0, flat.X).Unit
 local dodgeDist = (tell and tell.leapRad and (tell.leapRad + 8)) or 26
 local dodgeDir = (flat.Unit * dodgeDist + side * math.sin(now * 2.2) * 10).Unit
 local safePt = safeCombatGroundPos(hrp.Position, mHrp.Position + dodgeDir * dodgeDist, gEx, {char, mob})
if safePt and not hrp.Anchored then
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.CFrame = CFrame.lookAt(safePt, Vector3.new(mHrp.Position.X, safePt.Y, mHrp.Position.Z))
end
if not bossBlocking then tryRangedPoke(hrp, mHrp, now, 0.45, false) end
elseif parryActive then
hrp.AssemblyLinearVelocity = Vector3.zero
 local lookVec = Vector3.new(mHrp.Position.X - hrp.Position.X, 0, mHrp.Position.Z - hrp.Position.Z)
if lookVec.Magnitude > 0.15 then
hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(mHrp.Position.X, hrp.Position.Y, mHrp.Position.Z))
end
setCombatBlock(true)
tryGoldenBell(hum, 0.45, now)
else
setCombatBlock(false)
if bossFight and now - (state.lastSkillUse["SpiritualPressure"] or 0) > 40.5 then
castSkillFast("SpiritualPressure", hrp.Position)
end
 local desired = mHrp.CFrame * CFrame.new(0, 0, meleeDist)
 local fl = rayFloor(Vector3.new(desired.X, math.max(mHrp.Position.Y, hrp.Position.Y) + 8, desired.Z), -28, gEx)
 local targetY = fl and math.max(mHrp.Position.Y, fl.Position.Y + 3) or mHrp.Position.Y
 local pos = Vector3.new(desired.X, targetY, desired.Z)
 local distToBoss = Vector2.new(mHrp.Position.X - hrp.Position.X, mHrp.Position.Z - hrp.Position.Z).Magnitude
 local distToPos = (hrp.Position - pos).Magnitude
if distToPos > 52 then
 local chaseOk = travelTo(pos, function() return readyHum.Health <= 0 or stopCond() or not mob.Parent or mHum.Health <= 0 end)
if chaseOk then
travelFails = 0
else
travelFails = travelFails + 1
if travelFails >= 2 then
if bossFight and not questId then
state.bossHuntCooldowns[tostring(mob:GetAttribute("MobId") or mob.Name)] = os.clock() + 180
end
state.activeFightMob = nil
stopCombatBuffs()
return false
end
end
elseif distToBoss > meleeDist + 7 or distToBoss < mobRad * 0.85 then
if distToPos > 14 and now - (state.lastSkillUse["CombatGap"] or 0) >= 1.7
and not state.combatBlocking and lp:GetAttribute("IsBlocking") ~= true then
 local gapId = (state.skillMeta and state.skillMeta.owned and state.skillMeta.owned.RiftTear and (now - (state.lastSkillUse["RiftTear"] or 0) > 6.2)) and "RiftTear" or (state.dashSkillId or "QiDash")
if gapId ~= "QiDash" or not isInWaterForDash(hum, hrp, gEx) then
state.lastSkillUse["CombatGap"] = now
castSkillFast(gapId, pos)
end
end
hum.WalkSpeed = 38
hum:MoveTo(pos)
if not bossBlocking then tryRangedPoke(hrp, mHrp, now, 0.45, false) end
else
engaged = true
hrp.AssemblyLinearVelocity = Vector3.zero
 local snapPos = distToPos > 2.5 and pos or hrp.Position
 local lookVec = Vector3.new(mHrp.Position.X - snapPos.X, 0, mHrp.Position.Z - snapPos.Z)
if lookVec.Magnitude > 0.15 then
hrp.CFrame = CFrame.lookAt(snapPos, Vector3.new(mHrp.Position.X, snapPos.Y, mHrp.Position.Z))
else
hrp.CFrame = CFrame.new(snapPos)
end
if bossBlocking and now - lastLauncher >= 4.2 then
lastLauncher = now
state.swingId += 1
R.BasicCombatAttack:FireServer("Launcher", state.swingId)
elseif now - lastAttack >= 0.20 then
lastAttack = now
state.comboIdx = (state.comboIdx % 4) + 1
state.swingId += 1
R.BasicCombatAttack:FireServer(state.comboIdx, state.swingId)
end
 local skillInterval = bossStaggered and 0.25 or 0.55
if now - lastSkill >= skillInterval then
lastSkill = now
for _, sk in ipairs(COMBAT_SKILLS) do
 local isProj = (sk.id == "QiBlast" or sk.id == "QiBallBarrage" or sk.id == "AzureSword")
if (not bossBlocking or not isProj) and now - (state.lastSkillUse[sk.id] or 0) > sk.cd then
if castSkillFast(sk.id, mHrp.Position) then
break
end
end
end
end
end
end
task.wait(0.05)
end
state.activeFightMob = nil
if bossFight then
 local mobId = tostring(mob:GetAttribute("MobId") or mob.Name)
if mHum.Health <= 0 then
state.bossDeaths[mobId] = nil
state.bossHuntCooldowns[mobId] = nil
elseif readyHum.Health <= 0 then
if queueBossRecovery(mob, mHum, readyHum, questId, "death", attemptBaseHp, attemptMultiplier) then
stopCombatBuffs()
return false
end
task.wait(1.0)
end
end
end
end
end
stopCombatBuffs()
end
local function isObjComplete(obj)
if obj.complete == true then return true end
 local target = tonumber(obj.target) or 1
 local cur = tonumber(obj.current) or 0
return cur >= target
end
local function getQuestById(qs, qid)
for _, q in ipairs(qs.quests or {}) do
if q.id == qid then return q end
end
return nil
end
local function processQuest(quest)
 local qid = quest.id
state.questText = tostring(quest.displayName or qid)
if quest.status == "Available" then
if quest.npcName then
talkToNpc(quest.npcName)
task.wait(0.3)
 local okQ, qsNow = safeInvoke(R.GetQuestState, 5.5)
if okQ and qsNow then
 local qNow = getQuestById(qsNow, qid)
if qNow and qNow.status == "Available" then
state.skippedQuests[qid] = os.clock() + 300
end
end
end
return
end
if quest.status == "Ready" then
state.objText = "Return to " .. tostring(quest.npcName or "NPC")
if quest.npcName then
talkToNpc(quest.npcName)
else
R.QuestRewardsClaim:FireServer(qid)
end
return
end
 local targetObj, targetIdx = nil, nil
for idx, obj in ipairs(quest.objectiveStates or {}) do
if not isObjComplete(obj) then
targetObj = obj
targetIdx = idx
break
end
end
if not targetObj then
if quest.npcName then talkToNpc(quest.npcName) end
return
end
state.objText = targetObj.target ~= nil
and string.format("%s (%s/%s)", tostring(targetObj.text or targetObj.objectiveType), tostring(math.floor(targetObj.current or 0)), tostring(targetObj.target))
or tostring(targetObj.text or targetObj.objectiveType)
 local oType = targetObj.objectiveType or targetObj.type
 local function objDone()
if not state.running or not state.autoQuest then return true end
if oType == "StatAtLeast" then
 local sName = targetObj.stat == "qi" and "Qi" or "Physique"
 local val = lp.Stats and lp.Stats:FindFirstChild(sName) and lp.Stats[sName].Value or 0
if val >= (tonumber(targetObj.target) or 0) then return true end
elseif oType == "RealmAtLeast" then
 local rName = (targetObj.realmType or "Physique") .. "Realm"
 local val = lp.Stats and lp.Stats:FindFirstChild(rName) and lp.Stats[rName].Value or 0
if val >= (tonumber(targetObj.target) or 0) then return true end
end
return false
end
 local lastPoll = 0
 local cachedDone = false
 local function pollObjDone()
if objDone() then return true end
if os.clock() - lastPoll < 1.2 then return cachedDone end
lastPoll = os.clock()
 local ok, qs = safeInvoke(R.GetQuestState, 5.5)
if ok and qs then
 local q = getQuestById(qs, qid)
if not q or q.status == "Completed" or q.status == "Ready" then
cachedDone = true
return true
end
 local o = q.objectiveStates and q.objectiveStates[targetIdx]
if not o or isObjComplete(o) then
cachedDone = true
return true
end
state.objText = string.format("%s (%s/%s)", tostring(o.text), tostring(math.floor(o.current or 0)), tostring(o.target))
end
return false
end
if oType == "SkillUsed" then
leaveStation()
if isFlyingNow() then ensureFlight(false) end
setCombatBlock(false)
state.statusText = "Casting " .. tostring(targetObj.skill)
if not castSkill(targetObj.skill) then
task.wait(0.6)
end
task.wait(0.8)
elseif oType == "MeridianCleansed" then
autoUpgradeMeridians()
 local ok, ms = safeInvoke(R.GetMeridianState, 5.5)
if ok and type(ms) == "table" and (ms.meridianPoints or 0) > 0 then
for mId, _ in pairs(ms.meridians or {}) do
if not (ms.cleansedMeridians and ms.cleansedMeridians[mId]) then
R.RequestCleanseMeridian:FireServer(mId)
task.wait(0.4)
break
end
end
else
 local altar = resolvePath(targetObj.markerTargetPath)
 local pr = altar and altar:FindFirstChildWhichIsA("ProximityPrompt", true)
if pr then triggerPrompt(pr) end
task.wait(1)
end
elseif oType == "StatAtLeast" then
trainAtStation(targetObj.stat, nil, targetObj.markerTargetPath, pollObjDone, toVec3(targetObj.targetPosition), true)
elseif oType == "Trained" then
if targetObj.tool then
 local mi = targetObj.markerTargetPath and resolvePath(targetObj.markerTargetPath) or nil
 local tPos = toVec3(targetObj.targetPosition) or (mi and (mi:IsA("BasePart") and mi.Position or mi:GetPivot().Position)) or nil
 local toolStat = (targetObj.tool == "Qi Gathering") and "Qi" or "Physique"
if not targetObj.trainArea and getUnlockedStations then
 local bestZ = nil
for _, item in ipairs(getUnlockedStations(toolStat, nil, true)) do
if item.isZone and not item.skipped then
bestZ = item
break
end
end
if bestZ and bestZ.pos then
trainWithTool(targetObj.tool, bestZ.pos, pollObjDone, { areaName = bestZ.areaName, mult = bestZ.mult }, nil, true)
else
trainWithTool(targetObj.tool, tPos, pollObjDone, { areaName = mi and mi.Name, mult = 1 }, nil, true)
end
else
trainWithTool(targetObj.tool, tPos, pollObjDone, (targetObj.trainArea or (mi and mi.Name)) and { areaName = targetObj.trainArea or mi.Name } or nil)
end
else
 local filter = {}
if targetObj.stations then
for _, s in ipairs(targetObj.stations) do filter[s] = true end
elseif targetObj.station then
filter[targetObj.station] = true
end
 local multi = type(targetObj.stations) == "table" and #targetObj.stations > 1
 local filterOrNil = next(filter) and filter or nil
trainAtStation(targetObj.stat, filterOrNil, targetObj.markerTargetPath, pollObjDone, toVec3(targetObj.targetPosition), (not filterOrNil) or multi)
end
elseif oType == "MobDefeated" then
fightMobs(targetObj, pollObjDone, qid)
elseif oType == "RealmAtLeast" then
 local rType = targetObj.realmType or "Physique"
if not tryBreakthrough(rType) and not isInTrialOrBreakthrough() then
 local okPre, bPre = safeInvoke(R.GetBreakthroughInfo, 5.5)
 local preEntry = okPre and bPre and bPre[rType]
if preEntry and preEntry.canBreakthrough == true and (not preEntry.cooldownEndsAt or os.time() >= preEntry.cooldownEndsAt) then
tryBreakthrough(rType)
return
end
 local lastBtCheck = 0
 local hintPos = toVec3(targetObj.trainAtPosition or ((targetObj.trainAt or targetObj.trainArea) and targetObj.targetPosition))
trainAtStation(string.lower(rType), nil, nil, function()
if isInTrialOrBreakthrough() or pollObjDone() then return true end
if os.clock() - lastBtCheck < 1.5 then return false end
lastBtCheck = os.clock()
 local ok, bInfo = safeInvoke(R.GetBreakthroughInfo, 5.5)
 local entry = ok and bInfo and bInfo[rType]
return entry and (entry.canBreakthrough == true or (entry.requiresTribulation == true and entry.canAttemptTribulation == true))
and (not entry.cooldownEndsAt or os.time() >= entry.cooldownEndsAt)
end, hintPos, true)
tryBreakthrough(rType)
end
elseif oType == "NpcSpoken" then
talkToNpc(targetObj.npcName)
elseif oType == "Deed" then
if targetObj.id == "GatherHerb" then
gatherHerbs(pollObjDone)
else
 local inst = resolvePath(targetObj.markerTargetPath)
 local pos = toVec3(targetObj.targetPosition)
if not pos and inst then
pos = inst:IsA("BasePart") and inst.Position or inst:GetPivot().Position
end
if pos then
state.statusText = "Visiting " .. tostring(targetObj.text)
travelTo(pos + Vector3.new(0, 2, 0), pollObjDone)
 local pr = inst and inst:FindFirstChildWhichIsA("ProximityPrompt", true)
if pr then triggerPrompt(pr) end
task.wait(1.2)
else
state.statusText = "Missing Deed target: " .. tostring(targetObj.id)
task.wait(1.2)
end
end
elseif oType == "ConstellationChosen" then
 local ok, ss = safeInvoke(R.SevenStarsAltar, 5.5, "state")
 local sData = ok and type(ss) == "table" and (ss.state or ss)
if not (sData and (sData.canChoose or sData.chosen ~= nil)) then
 local lastCheck = 0
trainAtStation("qi", nil, nil, function()
if pollObjDone() then return true end
if os.clock() - lastCheck < 2.5 then return false end
lastCheck = os.clock()
 local o2, s2 = safeInvoke(R.SevenStarsAltar, 5.5, "state")
 local d2 = o2 and type(s2) == "table" and (s2.state or s2)
return d2 and (d2.canChoose or d2.chosen ~= nil)
end)
ok, ss = safeInvoke(R.SevenStarsAltar, 5.5, "state")
sData = ok and type(ss) == "table" and (ss.state or ss)
end
if sData and sData.canChoose and sData.chosen == nil then
 local altar = resolvePath(targetObj.markerTargetPath)
 local pr = altar and altar:FindFirstChildWhichIsA("ProximityPrompt", true)
if pr then triggerPrompt(pr) end
 local okCfg, sc = pcall(function() return require(ReplicatedStorage.Modules.StarConfig) end)
 local c1 = okCfg and sc and sc.Constellations and sc.Constellations[1]
 local cid = (type(c1) == "table" and c1.id) or c1 or "AzureDragon"
safeInvoke(R.SevenStarsAltar, 5.5, "choose", cid)
end
task.wait(1)
elseif oType == "HeartDemonDefeated" then
if lp:GetAttribute("InHeartDemonArena") == nil and not isInTrialOrBreakthrough() then
 local okB, bInfo = safeInvoke(R.GetBreakthroughInfo, 5.5)
 local qiEntry = okB and type(bInfo) == "table" and bInfo.Qi or nil
 local qiTarget = qiEntry and tonumber(qiEntry.cost)
 local qiCur = (qiEntry and tonumber(qiEntry.currentAmount)) or (lp.Stats and lp.Stats:FindFirstChild("Qi") and tonumber(lp.Stats.Qi.Value) or 0)
 local isQiPlace = type(targetObj.markerTargetPath) == "string" and targetObj.markerTargetPath:find("QiAreas", 1, true) ~= nil
 local needQi = (qiTarget ~= nil and qiCur < qiTarget)
or (qiTarget == nil and (isQiPlace or tostring(targetObj.text or ""):lower():find("hold", 1, true) ~= nil))
if needQi then
 local lastQiCheck, qiDone = os.clock(), false
trainAtStation("qi", nil, nil, function()
if pollObjDone() or lp:GetAttribute("InHeartDemonArena") ~= nil or isInTrialOrBreakthrough() then
return true
end
if os.clock() - lastQiCheck < 1.5 then return qiDone end
lastQiCheck = os.clock()
if qiTarget then
 local qNow = lp.Stats and lp.Stats:FindFirstChild("Qi") and tonumber(lp.Stats.Qi.Value) or 0
if qNow >= qiTarget then qiDone = true; return true end
end
 local ok2, bi2 = safeInvoke(R.GetBreakthroughInfo, 5.5)
 local qe2 = ok2 and type(bi2) == "table" and bi2.Qi or nil
if qe2 and ((qe2.cost and (qe2.currentAmount or 0) >= qe2.cost) or qe2.canAttemptTribulation == true) then
qiDone = true
return true
end
return false
end, toVec3(targetObj.targetPosition), true)
if pollObjDone() or lp:GetAttribute("InHeartDemonArena") ~= nil or isInTrialOrBreakthrough() then return end
 local okPost, bPost = safeInvoke(R.GetBreakthroughInfo, 5.5)
 local qPost = okPost and type(bPost) == "table" and bPost.Qi or nil
 local curAfter = (qPost and tonumber(qPost.currentAmount)) or (lp.Stats and lp.Stats:FindFirstChild("Qi") and tonumber(lp.Stats.Qi.Value) or 0)
 local costAfter = (qPost and tonumber(qPost.cost)) or qiTarget
if not costAfter or curAfter < costAfter then
return
end
 local okQs, qsFresh = safeInvoke(R.GetQuestState, 5.5)
 local qFresh = okQs and qsFresh and getQuestById(qsFresh, qid)
 local oFresh = qFresh and qFresh.objectiveStates and qFresh.objectiveStates[targetIdx]
if oFresh then targetObj = oFresh end
end
end
state.statusText = "Facing Heart Demon..."
 local markerPath = (type(targetObj.markerTargetPath) == "string" and not targetObj.markerTargetPath:find("QiAreas", 1, true))
and targetObj.markerTargetPath or "World1.TribulationNPCs.MahayanaElder.Interaction"
 local inst = resolvePath(markerPath) or resolvePath("World1.TribulationNPCs.MahayanaElder.Interaction")
 local pos = (markerPath == targetObj.markerTargetPath and toVec3(targetObj.targetPosition))
or (inst and (inst:IsA("BasePart") and inst.Position or inst:GetPivot().Position))
 local tribId = (inst and inst:GetAttribute("TribulationId")) or "Mahayana"
 local dlgEv = R.ShowTribulationDialogue
 local dlgConn = dlgEv and dlgEv.OnClientEvent:Connect(function(payload)
if type(payload) == "table" and type(payload.tribulationId) == "string" then
tribId = payload.tribulationId
end
end)
if pos then
travelTo(pos + Vector3.new(0, 2, 0), pollObjDone)
end
 local pr = inst and inst:FindFirstChildWhichIsA("ProximityPrompt", true)
if pr then
triggerPrompt(pr)
task.wait(0.35)
end
if dlgConn then dlgConn:Disconnect() end
 local fhd = R.FaceHeartDemon
if fhd and lp:GetAttribute("InHeartDemonArena") == nil then
pcall(function() fhd:FireServer(tribId) end)
end
 local wt = os.clock()
while state.running and state.autoQuest and not pollObjDone()
and (lp:GetAttribute("InHeartDemonArena") ~= nil or isInTrialOrBreakthrough() or os.clock() - wt < 6) do
touchLoopBeat()
task.wait(0.35)
end
else
state.statusText = "Unhandled objective: " .. tostring(oType)
task.wait(1.5)
end
end
local function createGui()
 local parentGui = (gethui and gethui()) or CoreGui
 local existing = parentGui:FindFirstChild("TocAutoQuestGui")
if existing then existing:Destroy() end
 local sg = Instance.new("ScreenGui")
sg.Name = "TocAutoQuestGui"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
 local okP = pcall(function() sg.Parent = parentGui end)
if not okP or not sg.Parent then
parentGui = lp:WaitForChild("PlayerGui")
 local ex2 = parentGui:FindFirstChild("TocAutoQuestGui")
if ex2 then ex2:Destroy() end
sg.Parent = parentGui
end
 local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(310, 620)
frame.Position = UDim2.new(0, 16, 0.5, -310)
frame.BackgroundColor3 = Color3.fromRGB(22, 20, 26)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = sg
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
 local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(212, 168, 86)
stroke.Thickness = 1.5
 local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 28)
title.Position = UDim2.fromOffset(10, 4)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextColor3 = Color3.fromRGB(245, 214, 145)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "FULL AUTO MAX FARM"
title.Parent = frame
 local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(24, 24)
closeBtn.Position = UDim2.new(1, -28, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Parent = frame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
 local infoLbl = Instance.new("TextLabel")
infoLbl.Size = UDim2.new(1, -20, 0, 72)
infoLbl.Position = UDim2.fromOffset(10, 34)
infoLbl.BackgroundColor3 = Color3.fromRGB(32, 30, 38)
infoLbl.Font = Enum.Font.Gotham
infoLbl.TextSize = 12
infoLbl.TextColor3 = Color3.fromRGB(230, 230, 235)
infoLbl.TextXAlignment = Enum.TextXAlignment.Left
infoLbl.TextYAlignment = Enum.TextYAlignment.Top
infoLbl.TextWrapped = true
infoLbl.Text = "Loading..."
infoLbl.Parent = frame
Instance.new("UICorner", infoLbl).CornerRadius = UDim.new(0, 6)
 local pad = Instance.new("UIPadding", infoLbl)
pad.PaddingLeft = UDim.new(0, 8)
pad.PaddingTop = UDim.new(0, 6)
pad.PaddingRight = UDim.new(0, 8)
 local function makeToggle(label, y, key)
 local btn = Instance.new("TextButton")
btn.Size = UDim2.new(1, -20, 0, 24)
btn.Position = UDim2.fromOffset(10, y)
btn.Font = Enum.Font.GothamSemibold
btn.TextSize = 12
btn.TextColor3 = Color3.new(1, 1, 1)
btn.Parent = frame
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
 local function refresh()
btn.BackgroundColor3 = state[key] and Color3.fromRGB(52, 140, 82) or Color3.fromRGB(70, 70, 82)
btn.Text = label .. ": " .. (state[key] and "ON" or "OFF")
end
btn.Activated:Connect(function()
state[key] = not state[key]
if key == "autoQuest" and not state[key] then
leaveStation()
elseif key == "autoPausePills" and state[key] then
pcall(syncAutoPausePills)
end
refresh()
end)
refresh()
end
 local y = 114
for _, t in ipairs({
{"Auto Quest", "autoQuest"}, {"Auto Pills", "autoPills"}, {"Auto Pause Pills", "autoPausePills"},
{"Auto Breakthrough", "autoBreakthrough"}, {"Auto Buy Manuals/Pills", "autoManuals"},
{"Auto Apt/Roots/Gear", "autoUpgrade"}, {"Auto Save Spawn", "autoSaveShrine"}, {"Smart Respawn Return", "autoRespawnReturn"}, {"Fast Travel Shrines", "autoFastTravel"},
{"Auto Flight (High)", "autoFlight"}, {"Scan & Avoid", "autoScanAvoid"}, {"Jump & Dash Boost", "autoJumpTravel"},
{"Noclip Fallback", "autoNoclip"}, {"Hunt OP Boss Drops", "autoBossHunt"}, {"Auto Collect Chests", "autoChests"}, {"Auto Block & Parry", "autoBlockParry"},
{"Route Memory", "autoRouteMemory"}, {"Cave Flight", "autoCaveFlight"},
}) do
makeToggle(t[1], y, t[2])
y += 28
end
closeBtn.Activated:Connect(function()
if getgenv().__TocAutoQuestStop then getgenv().__TocAutoQuestStop() end
end)
task.spawn(function()
while state.running and sg.Parent do
infoLbl.Text = string.format("Quest: %s\nTask: %s\nStatus: %s", state.questText, state.objText, state.statusText)
task.wait(0.25)
end
end)
return sg
end
local gui = createGui()
getgenv().__TocAutoQuestStop = function()
state.running = false
state.autoQuest = false
state.loopGen = (state.loopGen or 0) + 1
if state._travelCleanup then pcall(state._travelCleanup) end
if getgenv().__TocActiveTravelCleanups then
for fn in pairs(getgenv().__TocActiveTravelCleanups) do
pcall(fn)
end
end
if state._watchdogThread and state._watchdogThread ~= coroutine.running() then
pcall(task.cancel, state._watchdogThread)
end
state._watchdogThread = nil
if state._mainThread and state._mainThread ~= coroutine.running() then
pcall(task.cancel, state._mainThread)
end
state._mainThread = nil
state.isToolTraining = false
state.toolTrainingStat = nil
state.respawnTeleporting = false
state.comboShrineTargetId = nil
state.evadingDanger = false
if state.hurtConn then
pcall(function() state.hurtConn:Disconnect() end)
state.hurtConn = nil
end
for _, c in ipairs(state.conns) do
pcall(function() c:Disconnect() end)
end
pcall(function() RunService:UnbindFromRenderStep("TocFlightSteer") end)
pcall(function() RunService:UnbindFromRenderStep("TocTrialFlightSteer") end)
pcall(clearFlightAttrs)
pcall(function() ensureFlight(false) end)
pcall(leaveStation)
if gui and gui.Parent then gui:Destroy() end
end
do
 local gEnv = getgenv and getgenv().__TocEnv
if gEnv then
gEnv.fightMobs = fightMobs
gEnv.huntOpBossDrops = huntOpBossDrops
end
end
for _, attrName in ipairs({"CurrentTrainingStation", "TrainingStationState", "IsBreakingThrough", "InBreakthroughTrial"}) do
table.insert(state.conns, lp:GetAttributeChangedSignal(attrName):Connect(function()
pcall(syncAutoPausePills)
end))
end
local function startMainLoop()
state.loopGen = (state.loopGen or 0) + 1
 local myGen = state.loopGen
if state._travelCleanup then pcall(state._travelCleanup) end
if getgenv().__TocActiveTravelCleanups then
for fn in pairs(getgenv().__TocActiveTravelCleanups) do
pcall(fn)
end
end
if state._mainThread and state._mainThread ~= coroutine.running() then
pcall(task.cancel, state._mainThread)
end
state.lastLoopBeat = os.clock()
state._mainThread = task.spawn(function()
 local function runLoopMaintenance(withStele)
pcall(claimAllRewards)
pcall(autoUpgradeMeridians)
if withStele then pcall(maybeMeasureStele) end
pcall(autoEquipBestTitle, "Qi")
pcall(autoOptimizeBloodline, "Qi")
pcall(autoOptimizeAptitude)
pcall(autoOptimizeRoots, false, "Qi")
pcall(checkMerchantForManuals, false)
end
runLoopMaintenance(false)
while state.running and state.loopGen == myGen do
touchLoopBeat()
if not state.autoQuest then
state.statusText = "Paused"
task.wait(0.4)
elseif state.bossRecovery then
 local ok, err = pcall(recoverForBoss, state.bossRecovery)
if not ok then
state.statusText = "Boss training error: " .. tostring(err)
task.wait(5)
end
else
pcall(rescueIfUnderground, nil)
runLoopMaintenance(true)
if not state.savedShrineId then
pcall(autoSaveNearestShrine, nil, 650)
end
if state.autoBreakthrough and os.clock() - (state.lastAutoBtCheck or 0) > 10 then
state.lastAutoBtCheck = os.clock()
if not tryBreakthrough("Physique") then
tryBreakthrough("Qi")
end
end
 local ok, qs = safeInvoke(R.GetQuestState, 5.5)
if not ok or type(qs) ~= "table" then
state.statusText = "Waiting for QuestState..."
task.wait(1)
else
 local nextQuest = state.bossRetryQuest and getQuestById(qs, state.bossRetryQuest)
state.bossRetryQuest = nil
if nextQuest and nextQuest.status ~= "Active" and nextQuest.status ~= "Ready" then nextQuest = nil end
 local nowT = os.clock()
 local sideOrder = {"SideSpiritHerbs", "SideMingLetter", "SideQiPilgrimage", "SideDragonPeak"}
 local function pickMain(st, chkSkip)
for _, q in ipairs(qs.quests or {}) do
if q.questType == "Main" and q.status == st and (not chkSkip or (state.skippedQuests[q.id] or 0) < nowT) then
return q
end
end
end
 local function pickSide(sts, chkSkip)
for _, sid in ipairs(sideOrder) do
 local sq = getQuestById(qs, sid)
if sq and sts[sq.status] and (not chkSkip or (state.skippedQuests[sid] or 0) < nowT) then
return sq
end
end
end
nextQuest = nextQuest or pickMain("Ready") or pickSide({Ready = true, Active = true})
or pickSide({Available = true}, true) or pickMain("Active") or pickMain("Available", true)
if state.autoBossHunt and not state.bossRecovery and os.clock() - (state.lastBossHunt or 0) >= 90 then
state.lastBossHunt = os.clock()
pcall(huntOpBossDrops)
end
if state.autoChests and not state.bossRecovery and hasReadyMapChest(true) then
pcall(collectMapChests)
end
if shouldFarmStonesForManual() then
pcall(farmStonesForManual)
pcall(checkMerchantForManuals, false)
elseif nextQuest then
 local okRun, err = pcall(processQuest, nextQuest)
if not okRun then
state.statusText = "Err: " .. tostring(err)
task.wait(1)
end
else
state.questText = "Max Farm / Endgame"
state.objText = "Fastest Realm & Gear Grind"
maybeMeasureStele()
 local didBreak = tryBreakthrough("Physique") or tryBreakthrough("Qi")
if not didBreak then
 local huntedBoss = false
if state.autoBossHunt and os.clock() - (state.lastBossHunt or 0) > 90 then
state.lastBossHunt = os.clock()
 local huntOk, huntResult = pcall(huntOpBossDrops)
huntedBoss = huntOk and huntResult == true
end
if state.autoChests and not state.bossRecovery and hasReadyMapChest(true) then
pcall(collectMapChests)
end
if not huntedBoss and not state.bossRecovery then
 local okB, bInfo = safeInvoke(R.GetBreakthroughInfo, 5.5)
 local statToFarm = pickFastestStatToFarm(okB and bInfo or nil)
trainAtStation(statToFarm, nil, nil, function()
if not state.autoQuest then return true end
 local okC, bi = safeInvoke(R.GetBreakthroughInfo, 5.5)
if okC and bi then
if (bi.Physique and bi.Physique.canBreakthrough)
or (bi.Qi and (bi.Qi.canBreakthrough or (bi.Qi.requiresTribulation and bi.Qi.canAttemptTribulation))) then
return true
end
end
return false
end)
end
end
end
end
end
touchLoopBeat()
task.wait(0.25)
end
end)
end
state._watchdogThread = task.spawn(function()
while state.running do
pcall(syncAutoPausePills)
if state.autoQuest and state.lastLoopBeat and state.lastLoopBeat > 0
and not isInTrialOrBreakthrough() and lp:GetAttribute("TrainingType") ~= "RootAwakening"
and os.clock() - state.lastLoopBeat >= 35 then
state.lastLoopBeat = os.clock()
state.isToolTraining = false
state.toolTrainingStat = nil
state.combatBlocking = false
state._dismountActive = false
state.evadingDanger = false
state.respawnTeleporting = false
state.comboShrineTargetId = nil
if state._travelCleanup then state._travelCleanup() end
pcall(function() RunService:UnbindFromRenderStep("TocFlightSteer") end)
pcall(clearFlightAttrs)
pcall(function() ensureFlight(false) end)
pcall(leaveStation)
state.statusText = "Watchdog: restarted stalled loop"
startMainLoop()
end
task.wait(0.45)
end
end)
startMainLoop()
return "FullAutoStarted"
