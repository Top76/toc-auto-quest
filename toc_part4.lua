local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local R,Remotes,SEA_Y,autoEquipBestTitle,buildNavExcludes,clearFlightAttrs,ensureCaveState,ensureFlight=E.R,E.Remotes,E.SEA_Y,E.autoEquipBestTitle,E.buildNavExcludes,E.clearFlightAttrs,E.ensureCaveState,E.ensureFlight
local equipBestRoots,firePillPause,getChar,isActivelyTraining,isFlightBusyOrResidual,isInCaveNow,isInTrialOrBreakthrough,leaveStation=E.equipBestRoots,E.firePillPause,E.getChar,E.isActivelyTraining,E.isFlightBusyOrResidual,E.isInCaveNow,E.isInTrialOrBreakthrough,E.leaveStation
local lp,pillMatchesStat,rayFloor,safeInvoke,setFlightWKey,state,toVec3,touchLoopBeat=E.lp,E.pillMatchesStat,E.rayFloor,E.safeInvoke,E.setFlightWKey,E.state,E.toVec3,E.touchLoopBeat
local travelTo,triggerPrompt=E.travelTo,E.triggerPrompt
local function autoOptimizeBloodline(context)
if not state.autoUpgrade or isInTrialOrBreakthrough() then return end
if os.clock() - (state.lastBloodlineCheck or 0) < 22 and context ~= "Combat" and context == state.lastBloodlineContext then return end
state.lastBloodlineCheck = os.clock()
state.lastBloodlineContext = context
 local br = R.BloodlineRequest or Remotes:FindFirstChild("BloodlineRequest")
if not br then return end
 local okCfg, BC = pcall(function() return require(ReplicatedStorage.Modules.BloodlineConfig) end)
if not okCfg or type(BC) ~= "table" or type(BC.Bloodlines) ~= "table" then return end
 local okP, r1, r2, r3 = safeInvoke(br, 5.5, "state")
if not okP or not r1 then return end
 local bs = (type(r3) == "table" and r3) or (type(r2) == "table" and r2)
if type(bs) ~= "table" or not bs.ready then return end
 local function scoreBloodline(id, purity)
 local cfg = BC.Bloodlines[id]
if not cfg or cfg.adminOnly then return -1 end
 local frac = math.clamp((tonumber(purity) or 0) / 100, 0, 1)
 local b = cfg.bonuses or {}
 local qB = ((tonumber(b.qi) or 1) - 1) * frac
 local pB = ((tonumber(b.physique) or 1) - 1) * frac
 local dB = (tonumber(b.damage) or 0) * frac
 local rB = (tonumber(b.regen) or 0) * frac
 local w = context == "Qi" and {120, 30, 80, 40} or (context == "Combat" and {40, 70, 260, 60} or {30, 120, 90, 40})
return qB * w[1] + pB * w[2] + dB * w[3] + rB * w[4]
end
 local ess = type(bs.essence) == "table" and bs.essence or {}
 local owned = type(bs.owned) == "table" and bs.owned or {}
 local cap = math.floor(tonumber(bs.cap) or 30)
 local candidates = {}
for id, cfg in pairs(BC.Bloodlines) do
if type(cfg) == "table" and not cfg.adminOnly then
 local have = owned[id]
 local curP = have and (tonumber(type(have) == "table" and have.purity or 0) or 0) or 100
table.insert(candidates, {id = id, cfg = cfg, sc = scoreBloodline(id, curP), pot = scoreBloodline(id, 100)})
end
end
table.sort(candidates, function(a, b) return a.pot > b.pot end)
 local needAwaken, needSwitch, needPurify, needExtraPurify = false, false, false, false
 local bestOwnedId, bestOwnedScore = nil, -1
for _, item in ipairs(candidates) do
 local id, cfg = item.id, item.cfg
 local have = owned[id]
 local eAmt = math.floor(tonumber(ess[id]) or 0)
if not have and cfg.awakenCost and eAmt >= cfg.awakenCost then
needAwaken = true
end
if have then
if item.sc > bestOwnedScore then
bestOwnedScore = item.sc
bestOwnedId = id
end
 local curP = math.floor(tonumber(type(have) == "table" and have.purity or 0) or 0)
 local pCost = tonumber(cfg.essencePerPurity) or 1
if curP < cap and curP < 100 and eAmt >= pCost * 12 then
needExtraPurify = true
end
end
end
 local actInfo = bs.active and owned[bs.active]
 local actScore = actInfo and scoreBloodline(bs.active, tonumber(type(actInfo) == "table" and actInfo.purity or 0) or 0) or -1
if bestOwnedId and bs.active ~= bestOwnedId and bestOwnedScore > actScore * 1.01 and (tonumber(bs.switchCooldown) or 0) <= 0 then
needSwitch = true
end
 local purifyTarget = bestOwnedId or bs.active
if purifyTarget and owned[purifyTarget] then
 local cfg = BC.Bloodlines[purifyTarget]
 local info = owned[purifyTarget]
 local curPur = math.floor(tonumber(type(info) == "table" and info.purity or 0) or 0)
 local perP = cfg and tonumber(cfg.essencePerPurity) or 1
 local eAmt = math.floor(tonumber(ess[purifyTarget]) or 0)
 local _, _, cHrp = getChar()
 local bloodAltar = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("BloodlineAltar")
 local nearAltar = cHrp and bloodAltar and (cHrp.Position - bloodAltar:GetPivot().Position).Magnitude <= 140
if curPur < cap and curPur < 100 and eAmt >= perP * ((isInCaveNow() and nearAltar) and 6 or 10) then
needPurify = true
end
end
if not needAwaken and not needSwitch and not needPurify and not (isInCaveNow() and needExtraPurify) then return end
 local altar = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("BloodlineAltar")
if not altar then return end
 local altarPos = altar:GetPivot().Position
if not isInCaveNow() then
if not needAwaken and not needPurify then return end
if not ensureCaveState(true) then return end
end
 local _, _, hrp = getChar()
if not hrp then return end
if (hrp.Position - altarPos).Magnitude > 14 then
if isInCaveNow() and (hrp.Position - altarPos).Magnitude > 140 and not needAwaken and not needSwitch and not needPurify and not needExtraPurify then
return
end
state.statusText = "Visiting Bloodline Altar..."
if not travelTo(altarPos + Vector3.new(0, 1.5, -4)) then return end
end
for _, item in ipairs(candidates) do
 local id, cfg = item.id, item.cfg
 local have = owned[id]
 local eAmt = math.floor(tonumber(ess[id]) or 0)
if not have and cfg.awakenCost and eAmt >= cfg.awakenCost then
 local aOk, aRes = safeInvoke(br, 5.5, "awaken", id)
if aOk and aRes then
state.statusText = "Awakened Bloodline: " .. tostring(cfg.displayName or id)
task.wait(0.3)
 local p2, s2, t2, u2 = safeInvoke(br, 5.5, "state")
 local ns = p2 and s2 and ((type(u2) == "table" and u2) or (type(t2) == "table" and t2))
if type(ns) == "table" then
bs = ns
owned = type(bs.owned) == "table" and bs.owned or {}
ess = type(bs.essence) == "table" and bs.essence or {}
end
end
end
end
bestOwnedId, bestOwnedScore = nil, -1
for _, item in ipairs(candidates) do
 local have = owned[item.id]
if have then
 local scNow = scoreBloodline(item.id, tonumber(type(have) == "table" and have.purity or 0) or 0)
if scNow > bestOwnedScore then
bestOwnedScore = scNow
bestOwnedId = item.id
end
end
end
if bestOwnedId and bs.active ~= bestOwnedId and (tonumber(bs.switchCooldown) or 0) <= 0 then
safeInvoke(br, 5.5, "setActive", bestOwnedId)
task.wait(0.25)
end
 local function absorbForId(targetId, maxLoops)
 local cfg, info = BC.Bloodlines[targetId], owned[targetId]
if not cfg or not info then return end
 local curPur = math.floor(tonumber(type(info) == "table" and info.purity or 0) or 0)
 local perP = tonumber(cfg.essencePerPurity) or 1
 local eAmt = math.floor(tonumber(ess[targetId]) or 0)
 local loops = 0
while curPur < cap and curPur < 100 and eAmt >= perP and loops < (maxLoops or 20) do
loops += 1
 local rOk, rRet = safeInvoke(br, 5.5, "absorb", targetId)
if not rOk or not rRet then break end
eAmt -= perP
curPur += 1
task.wait(0.12)
end
end
 local refineTarget = bestOwnedId or bs.active
if refineTarget and owned[refineTarget] then
absorbForId(refineTarget, 25)
end
for _, item in ipairs(candidates) do
if item.id ~= refineTarget and owned[item.id] then
absorbForId(item.id, 15)
end
end
end
local function autoOptimizeRoots(forceVisit, context)
if not state.autoUpgrade or isInTrialOrBreakthrough() then return end
if lp:GetAttribute("TrainingType") == "RootAwakening" then return end
 local tokens = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("RootAwakeningTokens") and lp.Stats.RootAwakeningTokens.Value or 0
 local essence = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("RootEssence") and lp.Stats.RootEssence.Value or 0
if (tokens <= 0 and essence < 10) or (not forceVisit and isInCaveNow()) then
equipBestRoots(context)
return
end
 local altarPart = workspace:FindFirstChild("Altar") and workspace.Altar:FindFirstChild("AltarStation") and workspace.Altar.AltarStation:FindFirstChild("Interaction")
if not altarPart then return end
 local _, _, hrp = getChar()
if not hrp then return end
 local dist = (hrp.Position - altarPart.Position).Magnitude
 local readyAway = (tokens >= 5 or essence >= 50)
 local readyNear = (dist <= 650 and (tokens >= 2 or essence >= 20))
if not forceVisit and not readyAway and not readyNear then
equipBestRoots(context)
return
end
state.statusText = "Awakening Spiritual Roots..."
if not travelTo(altarPart.Position + Vector3.new(0, 1.5, -4)) then return end
 local fails = 0
 local batchRolls = 0
while state.running and state.autoUpgrade and not isInTrialOrBreakthrough() and batchRolls < 45 do
touchLoopBeat()
 local tok = lp.Stats.RootAwakeningTokens.Value
 local ess = lp.Stats.RootEssence.Value
 local mode = (tok > 0 and "Token") or (ess >= 10 and "Essence") or nil
if not mode then break end
 local ok, succ = safeInvoke(R.RootAltarAwaken, 5.5, altarPart, mode)
if ok and succ then
fails = 0
batchRolls = batchRolls + 1
 local wtR = os.clock()
while lp:GetAttribute("TrainingType") == "RootAwakening" and os.clock() - wtR < 4.5 do
task.wait(0.2)
end
task.wait(1.0)
else
fails = fails + 1
if fails >= 3 then break end
task.wait(1.8)
end
end
pcall(function() R.RootAltarLeave:FireServer() end)
 local wt = os.clock()
while lp:GetAttribute("TrainingType") == "RootAwakening" and os.clock() - wt < 4 do
task.wait(0.15)
end
task.wait(0.3)
equipBestRoots(context)
end
local function maybeMeasureStele()
if not state.autoUpgrade or isInCaveNow() or isInTrialOrBreakthrough() then return end
if os.clock() - (state.lastSteleAttempt or 0) < 90 then return end
 local okCfg, SC = pcall(function() return require(ReplicatedStorage.Modules.SteleConfig) end)
 local stats = lp:FindFirstChild("Stats")
 local qVal = stats and stats:FindFirstChild("Qi") and tonumber(stats.Qi.Value) or 0
 local pVal = stats and stats:FindFirstChild("Physique") and tonumber(stats.Physique.Value) or 0
 local bestStat = math.max(qVal, pVal)
 local qualTier, ownedTier = 0, 0
if okCfg and type(SC) == "table" and type(SC.Tiers) == "table" then
for _, tier in pairs(SC.Tiers) do
 local idx = tonumber(tier.index) or 0
if bestStat >= (tonumber(tier.min) or math.huge) and idx > qualTier then
qualTier = idx
end
end
 local getR = R.GetTitleState or Remotes:FindFirstChild("GetTitleState")
if getR then
 local okT, ts = safeInvoke(getR, 5.5)
if okT and type(ts) == "table" and type(ts.owned) == "table" then
for _, tier in pairs(SC.Tiers) do
 local idx = tonumber(tier.index) or 0
if tier.id and ts.owned[tier.id] and idx > ownedTier then
ownedTier = idx
end
end
if ts.owned.SteleBreaker then
state.lastSteleAttempt = os.clock() + 3600
return
end
end
end
end
if qualTier < 2 or qualTier <= ownedTier then
state.lastSteleAttempt = os.clock()
return
end
state.lastSteleAttempt = os.clock()
state.statusText = "Testing Heaven-Measuring Stele..."
leaveStation()
 local gEnv = getgenv and getgenv().__TocEnv
 local function stopFly() if gEnv and gEnv.isFlyingNow and gEnv.isFlyingNow() and gEnv.ensureFlight then gEnv.ensureFlight(false) end end
 local function getPr() return workspace:FindFirstChild("TitleTest") and workspace.TitleTest:FindFirstChild("StelePrompt", true) end
stopFly()
 local stPr = getPr()
 local stelePos = (stPr and stPr.Parent and (stPr.Parent:IsA("BasePart") and stPr.Parent.Position or stPr.Parent:GetPivot().Position)) or Vector3.new(1003.4, 79.5, 70.6)
if gEnv and gEnv.evadeLethalBossIfNeeded and gEnv.evadeLethalBossIfNeeded(nil, {dest = stelePos}) then
state.lastSteleAttempt = os.clock() - 75
return
end
if not stPr then travelTo(stelePos + Vector3.new(0, 2, 5)); stPr = getPr() end
if stPr and stPr.Enabled and stPr.Parent then
 local steleEv, armed, gotResult = R.SteleEvent or Remotes:FindFirstChild("SteleEvent"), false, false
 local scConn = steleEv and steleEv.OnClientEvent:Connect(function(kind, a1, a2)
if kind == "Armed" and (a2 == lp or a1 == lp or tostring(a1) == "TitleTest") then armed = true
elseif kind == "Result" or kind == "Cancelled" or kind == "Denied" then gotResult = true end
end)
if triggerPrompt(stPr, Vector3.new(0, 1.5, 5)) then
autoEquipBestTitle("Combat")
if gEnv and gEnv.equipBestManual then pcall(gEnv.equipBestManual, "Combat") end
 local w = os.clock()
while not armed and not gotResult and os.clock() - w < 2.2 and state.running do task.wait(0.08) end
if armed or lp:GetAttribute("SteleVerdictActive") == true then
stopFly()
 local _, _, hrp = getChar()
if hrp then
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.CFrame = CFrame.lookAt(Vector3.new(stelePos.X, stelePos.Y, stelePos.Z + 4.5), stelePos)
end
if lp:GetAttribute("Skill_QiStrengthening_Active") ~= true then pcall(function() R.RequestSkill:FireServer("QiStrengthening", "ToggleForm") end) end
if gEnv and gEnv.castSkillFast then
for _, sid in ipairs({"BonePatriarchPalm", "RiftSlash", "AzureSword", "HeavenlyThunder", "PineFellingFist", "DragonVeinRush"}) do
if not gotResult and state.running and gEnv.castSkillFast(sid, stelePos) then task.wait(0.12) end
end
end
 local h0 = os.clock()
while not gotResult and os.clock() - h0 < 5.0 and state.running do
touchLoopBeat()
state.comboIdx, state.swingId = (state.comboIdx % 4) + 1, (state.swingId or 0) + 1
pcall(function() R.BasicCombatAttack:FireServer(state.comboIdx, state.swingId) end)
task.wait(0.2)
end
end
 local t = os.clock()
while not gotResult and (lp:GetAttribute("SteleVerdictActive") == true or os.clock() - t < 2.5) and os.clock() - t < 6 and state.running do task.wait(0.2) end
autoEquipBestTitle("Combat")
end
if scConn then scConn:Disconnect() end
end
end
local function autoUpgradeMeridians()
if not state.autoUpgrade or isInTrialOrBreakthrough() then return end
 local pts = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("MeridianPoints") and lp.Stats.MeridianPoints.Value or 0
if pts <= 0 then return end
 local ok, ms = safeInvoke(R.GetMeridianState, 5.5)
if not ok or type(ms) ~= "table" then return end
 local maxTier = tonumber(ms.meridianTierUnlocked) or 1
 local cleansed = ms.cleansedMeridians or {}
 local list = {}
for id, info in pairs(ms.meridians or {}) do
 local curT = tonumber(cleansed[id]) or 0
if curT < maxTier then
 local cost = info.tierCosts and info.tierCosts[curT + 1] or 999
 local bonus = info.tierBonuses and info.tierBonuses[curT + 1]
 local gain = bonus and ((bonus.qi or 0) + (bonus.physique or 0)) or 0
if cost <= pts then
table.insert(list, {id = id, ratio = gain / math.max(cost, 1), cost = cost})
end
end
end
table.sort(list, function(a, b) return a.ratio > b.ratio end)
for _, item in ipairs(list) do
if lp.Stats.MeridianPoints.Value >= item.cost then
R.RequestCleanseMeridian:FireServer(item.id)
task.wait(0.35)
end
end
end
local function scaledManualMult(base, rarity, level, mState)
 local b = tonumber(base) or 1
if b <= 1 then return 1 end
 local scales = type(mState.rarityScales) == "table" and mState.rarityScales or {}
 local rScale = tonumber(scales[rarity]) or 1.5
 local maxLv = tonumber(mState.maxLevel) or 10
 local frac = maxLv > 1 and math.clamp((level - 1) / (maxLv - 1), 0, 1) or 0
return 1 + (b - 1) * (1 + (rScale - 1) * frac)
end
local function equipBestManual(statType)
 local ok, mState = safeInvoke(R.GetManualState, 5.5)
if not ok or type(mState) ~= "table" or type(mState.ownedManuals) ~= "table" then return end
 local mastery = type(mState.manualMastery) == "table" and mState.manualMastery or {}
 local bestId, bestScore = mState.equippedManual, -1
for id, owned in pairs(mState.ownedManuals) do
if owned then
 local info = mState.manuals and mState.manuals[id]
if info then
 local mLv = mastery[id] and tonumber(mastery[id].level) or 1
 local rar = info.rarity or "Common"
 local pMult = scaledManualMult(info.basePhysiqueMultiplier or info.physiqueMultiplier, rar, mLv, mState)
 local qMult = scaledManualMult(info.baseQiMultiplier or info.qiMultiplier, rar, mLv, mState)
 local eMult = scaledManualMult(info.baseExpMultiplier or info.expMultiplier, rar, mLv, mState)
 local dmgM = tonumber(info.damageMultiplier) or 1
 local score = 1
if statType == "Physique" then
score = pMult * 1000 + eMult * 15 + dmgM * 5 + qMult * 2
elseif statType == "Qi" then
score = qMult * 1000 + eMult * 15 + dmgM * 5 + pMult * 2
else
score = dmgM * 1000 + (pMult + qMult) * 5 + mLv
end
if score > bestScore then
bestScore = score
bestId = id
end
end
end
end
if bestId and bestId ~= mState.equippedManual then
R.RequestEquipManual:FireServer(bestId)
end
end
local MANUAL_BUY_PRIORITY = {
"primordialOrigin",
"nineHeavens",
"dragonBone",
"starforgeBreathing",
"celestialRiver",
"titanMarrow",
"thunderPulse",
"vajraBody",
"flowingCloud",
"ironBody",
}
local function needsManualUpgrade(mid, mState)
 local owned = mState and mState.ownedManuals
 local manuals = mState and mState.manuals
if not owned or owned[mid] or not manuals then return false end
 local cand = manuals[mid]
if not cand or cand.merchantDisabled then return false end
 local cQi = tonumber(cand.baseQiMultiplier or cand.qiMultiplier) or 1
 local cPhys = tonumber(cand.basePhysiqueMultiplier or cand.physiqueMultiplier) or 1
 local maxQi, maxPhys, maxHyb = 1, 1, 1
for oid, have in pairs(owned) do
 local oi = have and manuals[oid]
if oi then
 local oq = tonumber(oi.baseQiMultiplier or oi.qiMultiplier) or 1
 local op = tonumber(oi.basePhysiqueMultiplier or oi.physiqueMultiplier) or 1
if oq > maxQi then maxQi = oq end
if op > maxPhys then maxPhys = op end
if oi.statType == "Hybrid" then
maxHyb = math.max(maxHyb, math.min(oq, op))
end
end
end
if cand.statType == "Qi" then return cQi > math.max(maxQi, maxHyb) end
if cand.statType == "Physique" then return cPhys > math.max(maxPhys, maxHyb) end
return math.max(cQi, cPhys) > maxHyb
end
local function hasAffordableManualUpgrade()
if not state.autoManuals or isInTrialOrBreakthrough() then return false end
 local stones = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("SpiritStones") and lp.Stats.SpiritStones.Value or 0
if stones < 25000 then return false end
 local okM, ms = safeInvoke(R.GetManualState, 5.5)
 local needTop = false
if okM and type(ms) == "table" and type(ms.ownedManuals) == "table" then
for _, mid in ipairs(MANUAL_BUY_PRIORITY) do
if needsManualUpgrade(mid, ms) then
needTop = true
break
end
end
end
 local nowClk = os.clock()
if state.lastMerchantCheck == 0 then return not isInCaveNow() end
if state.autoPills and not isInCaveNow() and stones >= 250000 and (nowClk - state.lastMerchantCheck >= 240)
and (state.lastMerchantSawTopPill ~= false or nowClk >= (state.lastMerchantPillResetAt or 0)) then
 local okI, inv = safeInvoke(R.GetPillInventory, 5.5)
 local ownP = okI and type(inv) == "table" and inv.owned or nil
if ownP and ((tonumber(ownP.FortunePill) or 0) + (tonumber(ownP.MysticPill) or 0)) < 2 then
return true
end
end
if not needTop then return false end
if (state.lastMerchantManualResetAt or 0) > 0 and nowClk >= state.lastMerchantManualResetAt and (nowClk - state.lastMerchantCheck >= 45) then
return not isInCaveNow() or stones >= 1500000
end
 local offer = state.merchantTargetOffer
if not offer or not offer.price then return false end
if isInCaveNow() and stones < math.max(offer.price, 1500000) then
return false
end
if stones >= offer.price and (nowClk - state.lastMerchantCheck >= 45) then
return true
end
return false
end
local function checkMerchantForManuals(forceVisit)
if not state.autoManuals or isInTrialOrBreakthrough() then return end
 local stones = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("SpiritStones") and lp.Stats.SpiritStones.Value or 0
if stones < 20000 then return end
 local function getMp()
 local sh = workspace.World1:FindFirstChild("Shops")
 local pv = sh and sh:FindFirstChild("PillPavilion")
return pv and pv.Counter:FindFirstChild("MerchantPrompt")
end
 local mp = getMp()
 local _, _, hrp = getChar()
if not hrp then return end
 local mpPos = (mp and mp.Parent and mp.Parent.Position) or Vector3.new(-1110, 158, 672)
 local near = (hrp.Position - mpPos).Magnitude <= 7.5 and math.abs(hrp.Position.Y - mpPos.Y) <= 5
if not near and not forceVisit and not hasAffordableManualUpgrade() then
return
end
if not near then
 local prevMerchantStatus = state.statusText
state.statusText = "Visiting Merchant for OP Manuals/Pills..."
 local _, groundEx = buildNavExcludes()
 local function computeStandPos()
 local so = (mp and mp.Parent and mp.Parent:IsA("BasePart")) and (mp.Parent.CFrame.LookVector * 4.5) or Vector3.new(0, 0, -4.5)
 local rawStand = mpPos + so
 local fl = rayFloor(Vector3.new(rawStand.X, mpPos.Y + 6, rawStand.Z), -24, groundEx)
 local gy = fl and (fl.Position.Y + 3) or math.max(SEA_Y + 3, mpPos.Y - 3)
return Vector3.new(rawStand.X, gy, rawStand.Z), so
end
 local standPos, standOff = computeStandPos()
if (hrp.Position - mpPos).Magnitude > 35 then
 local app = standPos + standOff * 3.5
travelTo(Vector3.new(app.X, standPos.Y, app.Z))
end
if not travelTo(standPos) then
state.statusText = prevMerchantStatus
return
end
mp = getMp()
if mp and mp.Parent then
mpPos = mp.Parent.Position
standPos, standOff = computeStandPos()
end
 local _, hmM, hrpM = getChar()
if isFlightBusyOrResidual(hmM, hrpM) then
ensureFlight(false)
_, hmM, hrpM = getChar()
end
if hrpM and ((hrpM.Position - mpPos).Magnitude > 8 or math.abs(hrpM.Position.Y - standPos.Y) > 5) then
hrpM.AssemblyLinearVelocity = Vector3.zero
hrpM.CFrame = CFrame.new(standPos)
if hmM then hmM:MoveTo(standPos) end
task.wait(0.15)
end
end
if not mp or not mp.Parent then return end
state.lastMerchantCheck = os.clock()
state.lastMerchantStonesSnap = stones
 local ok, okSrv, rMsg, rData = safeInvoke(R.MerchantRequest, 5.5, "GetState", nil, nil)
 local data = (type(rData) == "table" and rData) or (type(rMsg) == "table" and rMsg)
if not ok or not okSrv or type(data) ~= "table" then
state.lastMerchantCheck = os.clock() - 165
return
end
 local minMissing = math.huge
 local boughtAny = false
 local bestMissingOffer = nil
state.lastBuyManualDebug = nil
 local okMS, msSnap = safeInvoke(R.GetManualState, 5.5)
 local validMs = okMS and type(msSnap) == "table" and type(msSnap.ownedManuals) == "table"
if type(data.manuals) == "table" then
 local byId = {}
 local prioritySet = {}
for _, mid in ipairs(MANUAL_BUY_PRIORITY) do prioritySet[mid] = true end
for _, offer in ipairs(data.manuals.offers or {}) do
byId[offer.id] = offer
 local wantThis = (validMs and needsManualUpgrade(offer.id, msSnap))
or (not validMs and not offer.owned and (prioritySet[offer.id] or (tonumber(offer.physiqueMultiplier) or 1) >= 1.8 or (tonumber(offer.qiMultiplier) or 1) >= 1.8))
if wantThis then
 local p = tonumber(offer.price) or math.huge
if p < minMissing and p > stones then
minMissing = p
bestMissingOffer = { id = offer.id, name = tostring(offer.displayName or offer.id), price = p }
end
end
end
for _, mid in ipairs(MANUAL_BUY_PRIORITY) do
 local offer = byId[mid]
 local wantBuy = offer and not offer.owned and (not validMs or needsManualUpgrade(mid, msSnap))
if wantBuy then
 local price = tonumber(offer.price) or math.huge
if price <= stones then
task.wait(0.7)
 local bOk, sOk, bMsg
for tryBuy = 1, 3 do
bOk, sOk, bMsg = safeInvoke(R.MerchantRequest, 5.5, "BuyManual", offer.id, 1)
if bOk and sOk then break end
if not tostring(bMsg):lower():find("slow") then break end
task.wait(0.9)
end
if bOk and sOk then
stones -= price
boughtAny = true
offer.owned = true
if validMs then msSnap.ownedManuals[mid] = true end
state.statusText = "Bought OP Manual: " .. tostring(offer.displayName or offer.id)
task.wait(0.7)
else
state.lastBuyManualDebug = {id = offer.id, ok = bOk, srv = sOk, msg = tostring(bMsg)}
end
elseif price < minMissing then
minMissing = price
bestMissingOffer = { id = offer.id, name = tostring(offer.displayName or offer.id), price = price }
end
end
end
end
 local manualEndsIn = (type(data.manuals) == "table" and tonumber(data.manuals.endsIn)) or 900
state.lastMerchantManualResetAt = os.clock() + math.max(15, manualEndsIn) + 3
state.lastMerchantMinMissingCost = minMissing
state.merchantTargetOffer = bestMissingOffer
state.lastMerchantSnapshot = data.manuals and data.manuals.offers
 local pillOffersRaw = type(data.pills) == "table" and data.pills.offers or {}
 local pillEndsIn = (type(data.pills) == "table" and tonumber(data.pills.endsIn)) or 300
state.lastMerchantPillResetAt = os.clock() + math.max(30, pillEndsIn) + 3
 local sawTopPill = false
for _, offer in ipairs(pillOffersRaw) do
 local oid = tostring(offer.id or "")
if (oid == "FortunePill" or oid == "MysticPill") and (tonumber(offer.left) or 0) > 0 then
sawTopPill = true
break
end
end
state.lastMerchantSawTopPill = sawTopPill
if state.autoPills and type(data.pills) == "table" and stones > 40000 then
 local pillOffers = {}
for _, offer in ipairs(pillOffersRaw) do
table.insert(pillOffers, offer)
end
table.sort(pillOffers, function(a, b)
return (tonumber(a.multiplier) or 1) > (tonumber(b.multiplier) or 1)
end)
 local missingTargetManual = false
if validMs then
for _, mid in ipairs(MANUAL_BUY_PRIORITY) do
if mid ~= "ironBody" and needsManualUpgrade(mid, msSnap) then
missingTargetManual = true
break
end
end
end
 local saveGoal = (minMissing < math.huge) and minMissing or 0
 local savingForManual = (minMissing < 1e9) or (missingTargetManual and stones < 50000000)
for _, offer in ipairs(pillOffers) do
 local mult = tonumber(offer.multiplier) or 1
 local owned = tonumber(offer.owned) or 0
 local left = tonumber(offer.left) or 0
 local price = tonumber(offer.price) or math.huge
 local isWeakPill = mult <= 1.5
 local maxWant = (stones >= 5000000 and mult >= 2.0) and 8 or (savingForManual and 2 or 4)
if owned < maxWant and left > 0 and not (isWeakPill and (price > 20000 or savingForManual or stones >= 300000)) then
 local allowBuy = false
if not savingForManual then
allowBuy = (price * 2 <= stones)
elseif stones >= saveGoal + price then
allowBuy = true
elseif mult >= 2.0 and owned < 2 and price <= stones * 0.08 and stones >= 150000 then
allowBuy = true
end
if allowBuy then
 local qty = math.min(maxWant - owned, left, math.floor(stones / math.max(price, 1)))
if qty > 0 and not (savingForManual and saveGoal > 0 and (stones - price * qty) < saveGoal and price * qty > stones * 0.12) then
task.wait(0.75)
safeInvoke(R.MerchantRequest, 5.5, "BuyPill", offer.id, qty)
stones -= price * qty
task.wait(0.3)
end
end
end
end
end
if boughtAny then
equipBestManual("Qi")
else
state.statusText = "Merchant checked"
end
end
local function ensurePillBuff(statType)
if not state.autoPills then return end
if state.autoPausePills and not isActivelyTraining() then return end
if os.clock() - state.lastPillCheck < 5 then return end
state.lastPillCheck = os.clock()
 local activeBuffs = lp:FindFirstChild("ActiveBuffs")
 local bestPausedName, bestPausedMult = nil, -1
if activeBuffs then
for _, b in ipairs(activeBuffs:GetChildren()) do
 local rem = tonumber(b:GetAttribute("RemainingTime")) or 1
if rem > 0 and pillMatchesStat(b, statType) then
if b:GetAttribute("Paused") ~= true then
return
end
 local m = tonumber(b:GetAttribute("Multiplier")) or 1
if m > bestPausedMult then
bestPausedMult = m
bestPausedName = b.Name
end
end
end
end
if bestPausedName and R.SetPillPaused then
if firePillPause(bestPausedName, false) then
state.autoPausedByScript[bestPausedName] = nil
task.wait(0.15)
end
return
end
 local ok, inv = safeInvoke(R.GetPillInventory, 5.5)
if not ok or type(inv) ~= "table" or type(inv.owned) ~= "table" then return end
 local qR = lp.Stats and lp.Stats:FindFirstChild("QiRealm") and lp.Stats.QiRealm.Value or 0
 local pR = lp.Stats and lp.Stats:FindFirstChild("PhysiqueRealm") and lp.Stats.PhysiqueRealm.Value or 0
 local useTopFirst = (math.max(qR, pR) >= 3)
 local fortuneCount = tonumber(inv.owned.FortunePill) or 0
 local saveFortune = fortuneCount <= 5 and not (state.bossRecovery ~= nil and math.max(qR, pR) >= 8)
 local order
if useTopFirst then
if saveFortune then
order = statType == "Physique"
and {"MysticPill", "FirePill", "IcePill", "FortunePill"}
or {"MysticPill", "LightningPill", "JadePill", "FortunePill"}
else
order = statType == "Physique"
and {"FortunePill", "MysticPill", "FirePill", "IcePill"}
or {"FortunePill", "MysticPill", "LightningPill", "JadePill"}
end
else
order = statType == "Physique"
and {"FirePill", "IcePill", "MysticPill", "FortunePill"}
or {"LightningPill", "JadePill", "MysticPill", "FortunePill"}
end
for _, pillId in ipairs(order) do
if (tonumber(inv.owned[pillId]) or 0) > 0 then
R.ActivatePill:FireServer(pillId)
task.wait(0.2)
return
end
end
end
local TrialRunService = game:GetService("RunService")
table.insert(state.conns, R.BreakthroughTrial.OnClientEvent:Connect(function(kind, data)
if kind == "Result" or kind == "End" or kind == "Cancel" then
state.circuitTrialActive = false
state.circuitToken = nil
pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game) end)
return
end
if not state.running or not state.autoBreakthrough then return end
if kind ~= "Start" or type(data) ~= "table" or type(data.schedule) ~= "table" then return end
state.statusText = "Solving Breakthrough Trial!"
 local tok = {}
state.circuitToken = tok
state.circuitTrialActive = true
 local sched = data.schedule
 local lead = tonumber(data.lead) or 2.6
 local startAt = os.clock() + lead + 0.015
task.spawn(function()
 local holding = false
for _, p in ipairs(sched.prompts or {}) do
touchLoopBeat()
if not state.running or not state.autoBreakthrough or state.circuitToken ~= tok then break end
if p.kind == "tap" or p.kind == "hold" then
 local hitAt = startAt + p.t
while os.clock() < hitAt - 0.05 and state.running and state.circuitToken == tok do
task.wait(0.02)
end
while os.clock() < hitAt and state.running and state.circuitToken == tok do
TrialRunService.Heartbeat:Wait()
end
if not state.running or state.circuitToken ~= tok then break end
holding = true
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
 local relAfter = p.kind == "hold" and (tonumber(p.len) or 1.4) or 0.045
 local relAt = os.clock() + relAfter
while os.clock() < relAt - 0.04 and state.running and state.circuitToken == tok do
task.wait(0.02)
end
while os.clock() < relAt and state.running and state.circuitToken == tok do
TrialRunService.Heartbeat:Wait()
end
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
holding = false
end
end
if holding then
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
end
if state.circuitToken == tok then
state.circuitTrialActive = false
end
end)
end))
local function setTrialBlock(trial, wantBlock)
if not trial then return end
if wantBlock and not trial.blocking then
trial.blocking = true
pcall(function() R.RequestSkill:FireServer("Block", "Start") end)
elseif not wantBlock and trial.blocking then
trial.blocking = false
pcall(function() R.RequestSkill:FireServer("Block", "Stop") end)
end
end
local function clearTrialFlightAttrs()
pcall(function() RunService:UnbindFromRenderStep("TocTrialFlightSteer") end)
if state.activeTrial then
state.activeTrial.steerBound = nil
state.activeTrial.steerAim = nil
end
clearFlightAttrs()
end
local function getTrialAttackTarget(trial)
 local _, _, myRoot = getChar()
for _, nm in ipairs({"HeartDemon", "StoneSage"}) do
 local m = workspace:FindFirstChild(nm)
if m and m:IsA("Model") then
 local ssi = m:FindFirstChild("ServerStandIn")
 local standIn = ssi and ssi:IsA("ObjectValue") and ssi.Value or nil
 local sHum = standIn and standIn:FindFirstChildOfClass("Humanoid")
 local owner = standIn and standIn:GetAttribute("SparStandInFor")
if standIn then
if (owner == nil or owner == lp.UserId) and (not sHum or sHum.Health > 0) then
 local r = m:FindFirstChild("HumanoidRootPart") or standIn:FindFirstChild("HumanoidRootPart")
if r then return r end
end
elseif m:GetAttribute("LockOnTarget") == true then
 local r = m:FindFirstChild("HumanoidRootPart")
 local mHum = m:FindFirstChildOfClass("Humanoid")
if r and (not mHum or mHum.Health > 0) and (not myRoot or (r.Position - myRoot.Position).Magnitude < 250) then
return r
end
end
end
end
 local sparF = workspace:FindFirstChild("SparStandIns")
if sparF then
for _, d in ipairs(sparF:GetChildren()) do
 local owner = d:GetAttribute("SparStandInFor")
 local hum = d:FindFirstChildOfClass("Humanoid")
 local r = d:FindFirstChild("HumanoidRootPart")
if (owner == nil or owner == lp.UserId) and hum and hum.Health > 0 and r then
return r
end
end
end
 local folders = {workspace:FindFirstChild("ActiveTrial")}
if trial and (trial.engine == "Duel" or trial.trialId == "HeartDemon") then
 local ms = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("MobSpawns")
if ms and ms:FindFirstChild("ActiveMobs") then table.insert(folders, ms.ActiveMobs) end
end
 local activeTrialF = workspace:FindFirstChild("ActiveTrial")
for _, f in ipairs(folders) do
if f then
for _, d in ipairs(f:GetChildren()) do
 local hum = d:FindFirstChildOfClass("Humanoid")
 local r = d:FindFirstChild("HumanoidRootPart")
if hum and hum.Health > 0 and r and d ~= lp.Character and (not myRoot or (r.Position - myRoot.Position).Magnitude < 250) then
if not trial or trial.trialId ~= "HeartDemon" or d.Name:find("Demon") or d:GetAttribute("IsHeartDemon") or f == activeTrialF then
return r
end
end
end
end
end
return nil
end
local function findTraverseTarget(trialId)
 local atFolder = workspace:FindFirstChild("ActiveTrial")
if not atFolder then return nil end
 local _, _, hrp = getChar()
if not hrp then return nil end
 local bestMote, bestDist = nil, math.huge
 local corePos, bflyPos, ringPos = nil, nil, nil
for _, d in ipairs(atFolder:GetDescendants()) do
if d:IsA("BasePart") and (d.Transparency < 1 or d.Name == "Core" or d.Name == "Butterfly" or d.Name == "Mote") then
 local nm = d.Name
if nm == "Mote" then
 local dist = (d.Position - hrp.Position).Magnitude
if dist < bestDist then
bestDist = dist
bestMote = d.Position
end
elseif nm == "Butterfly" then
bflyPos = d.Position
elseif nm == "Core" then
corePos = d.Position
elseif trialId == "GravityFormation" and (nm == "GoldRing" or nm == "JadeRing" or (d.Parent and (d.Parent.Name == "JadeRing" or d.Parent.Name == "GoldRing"))) then
 local col = d.Color
if nm == "GoldRing" or (col and col.G > col.R) then
 local dist = (d.Position - hrp.Position).Magnitude
if dist < bestDist then
bestDist = dist
ringPos = d.Position
end
end
end
elseif d:IsA("Model") and trialId == "GravityFormation" and (d.Name == "JadeRing" or d.Name == "GoldRing") then
 local p = d:GetPivot().Position
 local dist = (p - hrp.Position).Magnitude
if dist > 4 and dist < bestDist then
bestDist = dist
ringPos = p
end
end
end
if trialId == "GravityFormation" then return ringPos end
if trialId == "ButterflyDream" then return bflyPos or corePos end
return bestMote or corePos
end
local function evalTrialHazards(trial, hum, hrp, nowSrv)
 local needBlock, lookTarget, holdStill, absorbTarget, soonestAbsorb = false, nil, false, nil, math.huge
 local dodgeVec = Vector3.zero
for hid, h in pairs(trial.hazards) do
 local hAt = h.at or nowSrv
 local expAt = h.kind == "wave" and (hAt + (h.maxRadius or 30) / math.max(1, h.speed or 14) + 0.4) or (hAt + 0.58)
if nowSrv > expAt then
trial.hazards[hid] = nil
elseif h.kind == "press" then
if hAt - nowSrv <= 0.65 and nowSrv <= hAt + 0.28 then
holdStill = true
end
elseif h.kind == "wave" then
 local wPos = toVec3(h.pos)
if wPos and nowSrv >= hAt - 0.15 then
 local curR = math.max(0, (nowSrv - hAt) * (h.speed or 14))
 local dist = Vector2.new(hrp.Position.X - wPos.X, hrp.Position.Z - wPos.Z).Magnitude
if curR <= (h.maxRadius or 30) + 1 and math.abs(dist - curR) <= 5.5 and hum then
hum.Jump = true
end
end
elseif h.kind == "band" then
 local bPos, bDir = toVec3(h.pos), toVec3(h.dir)
if bPos and bDir then
 local fdir = Vector3.new(bDir.X, 0, bDir.Z)
fdir = fdir.Magnitude > 0.05 and fdir.Unit or Vector3.new(0, 0, -1)
 local rel = Vector3.new(hrp.Position.X - bPos.X, 0, hrp.Position.Z - bPos.Z)
 local proj = rel:Dot(fdir)
 local perp = rel - fdir * proj
 local halfW = (h.width or 4) * 0.5 + 2.5
if proj >= -2 and proj <= (h.length or 40) + 2 and perp.Magnitude < halfW then
 local inGap = h.gap and h.gapAt and math.abs(proj - h.gapAt) < math.max(1.5, h.gap * 0.45)
if not inGap then
dodgeVec = dodgeVec + (perp.Magnitude > 0.2 and perp.Unit or Vector3.new(-fdir.Z, 0, fdir.X))
end
end
end
elseif h.kind == "absorb" then
 local aPos = toVec3(h.pos)
if aPos then
if hAt < soonestAbsorb then
soonestAbsorb = hAt
absorbTarget = aPos
end
if hAt - nowSrv <= 0.65 and (hrp.Position - aPos).Magnitude <= (h.radius or 7) + 2.5 then
needBlock = true
lookTarget = aPos
end
end
elseif h.kind == "shot" or h.kind == "seeker" or h.kind == "great" or h.kind == "strike" then
if hAt - nowSrv <= 0.48 and nowSrv <= hAt + 0.16 then
needBlock = true
lookTarget = toVec3(h.from or h.pos)
end
elseif h.pos then
 local hPos = toVec3(h.pos)
if hPos then
 local rad = (h.radius or 7) + 3.5
 local diff = Vector3.new(hrp.Position.X - hPos.X, 0, hrp.Position.Z - hPos.Z)
if diff.Magnitude < rad then
dodgeVec = dodgeVec + (diff.Magnitude > 0.2 and diff.Unit or Vector3.new(1, 0, 0))
end
end
end
end
return needBlock, lookTarget, holdStill, absorbTarget, dodgeVec
end
local function getPadLivePos(trial, idx)
 local plats = trial.layout and trial.layout.platforms
 local pl = plats and plats[idx]
if not pl or pl.rotten then return nil, tonumber(pl and pl.r) or 3, true end
 local base = toVec3(pl.p)
if not base then return nil, 3, false end
 local ps = trial.padState and trial.padState[idx]
if ps and ps.fallen then return nil, tonumber(pl.r) or 3, true end
 local nowSrv = workspace:GetServerTimeNow()
 local yOff = 0
if pl.bob and pl.bob.period and pl.bob.amp then
yOff = yOff + pl.bob.amp * math.sin(nowSrv * 2 * math.pi / pl.bob.period + (pl.bob.phase or 0))
end
 local sunk = false
if ps and ps.sinkAt and nowSrv >= ps.sinkAt then
 local sk = trial.layout.sink or {down = 1, hold = 3.5, up = 1.2}
 local depth = trial.layout.sinkDepth or 9
 local el = nowSrv - ps.sinkAt
if el < sk.down then
yOff = yOff - depth * (el / math.max(0.1, sk.down))
sunk = true
elseif el < sk.down + sk.hold then
yOff = yOff - depth
sunk = true
elseif el < sk.down + sk.hold + sk.up then
yOff = yOff - depth * (1 - (el - sk.down - sk.hold) / math.max(0.1, sk.up))
if el < sk.down + sk.hold + sk.up * 0.75 then sunk = true end
else
ps.sinkAt = nil
end
end
if ps and ps.crumbleAt and nowSrv >= ps.crumbleAt then
ps.fallen = true
return nil, tonumber(pl.r) or 3, true
end
return Vector3.new(base.X, base.Y + yOff, base.Z), tonumber(pl.r) or 3, sunk
end
local function stepTraversePlatforms(trial, hum, hrp)
if lp:GetAttribute("IsSprinting") == true then
pcall(function() R.SetSprinting:FireServer(false) end)
end
if not trial.go then
hum.WalkSpeed = 16
hum:MoveTo(hrp.Position)
return
end
 local plats = trial.layout and trial.layout.platforms
if type(plats) ~= "table" or #plats == 0 then
 local dp = findTraverseTarget(trial.trialId)
if dp then
hum.WalkSpeed = 20
hum:MoveTo(dp)
if dp.Y > hrp.Position.Y + 3.5 then hum.Jump = true end
end
return
end
hum.WalkSpeed = 22
 local curIdx = math.clamp(trial.padIdx or 1, 1, #plats)
if curIdx >= #plats then
 local gp = getPadLivePos(trial, #plats)
if gp then hum:MoveTo(gp) end
return
end
 local nextIdx = curIdx + 1
while nextIdx < #plats do
 local pl = plats[nextIdx]
 local ps = trial.padState and trial.padState[nextIdx]
if (pl and pl.rotten) or (ps and ps.fallen) then
nextIdx = nextIdx + 1
else
break
end
end
 local curPos, curR = getPadLivePos(trial, curIdx)
 local nextPos, nextR, nextBad = getPadLivePos(trial, nextIdx)
if not nextPos then return end
 local hrpPos = hrp.Position
 local flatToNext = Vector2.new(nextPos.X - hrpPos.X, nextPos.Z - hrpPos.Z).Magnitude
 local grounded = (hum.FloorMaterial ~= Enum.Material.Air)
if grounded then
trial.airJumpsOnPad = 0
end
 local needMote = trial.moteSet and trial.moteSet[nextIdx] and not (trial.takenMotes and trial.takenMotes[nextIdx])
 local reachTol = needMote and math.min(1.5, math.max(1.0, nextR * 0.50)) or math.max(1.5, nextR * 0.72)
if flatToNext <= reachTol and math.abs(hrpPos.Y - nextPos.Y) <= 6.5 and grounded then
trial.padIdx = nextIdx
trial.landedAt = os.clock()
trial.airJumpsOnPad = 0
hum:MoveTo(nextPos)
return
end
if curPos and trial.moteSet and trial.moteSet[curIdx] and not (trial.takenMotes and trial.takenMotes[curIdx])
and os.clock() - (trial.landedAt or 0) < 0.75 then
hum:MoveTo(curPos)
return
end
 local isHeavy = trial.gravityEpoch ~= nil and workspace:GetServerTimeNow() >= trial.gravityEpoch and hum.JumpHeight < 5.5
 local flatToCur = curPos and Vector2.new(curPos.X - hrpPos.X, curPos.Z - hrpPos.Z).Magnitude or 99
if grounded and curPos and flatToCur <= curR + 0.9 then
if os.clock() - (trial.landedAt or 0) < 0.10 then
hum:MoveTo(curPos)
return
end
 local curCrumbleSoon = trial.padState and trial.padState[curIdx] and trial.padState[curIdx].crumbleAt
and (trial.padState[curIdx].crumbleAt - workspace:GetServerTimeNow() < 0.7)
if not curCrumbleSoon and (nextBad or isHeavy) then
hum:MoveTo(curPos)
return
end
hum:MoveTo(nextPos)
 local edgeTrigger = math.max(0.25, math.min(curR * 0.55, curR - 1.55))
if flatToCur >= edgeTrigger and (flatToNext > 4.0 or nextPos.Y > hrpPos.Y + 0.5) then
hum.Jump = true
end
return
end
if not grounded then
if flatToNext <= 1.35 then
hum:MoveTo(Vector3.new(hrpPos.X, nextPos.Y, hrpPos.Z))
else
hum:MoveTo(nextPos)
end
 local vy = hrp.AssemblyLinearVelocity.Y
if vy < 6 and hrpPos.Y <= nextPos.Y + 6.5 and flatToNext > nextR * 0.72
and os.clock() - (trial.lastAirJumpAt or 0) >= 0.36
and (trial.airJumpsOnPad or 0) < 4 then
trial.lastAirJumpAt = os.clock()
trial.airJumpsOnPad = (trial.airJumpsOnPad or 0) + 1
task.spawn(function()
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
task.wait(0.05)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
end)
end
else
if flatToCur > curR + 1.5 and flatToNext > nextR + 1.5 then
for pi = 1, #plats do
 local pp = getPadLivePos(trial, pi)
 local pr = tonumber(plats[pi].r) or 3
if pp and Vector2.new(pp.X - hrpPos.X, pp.Z - hrpPos.Z).Magnitude <= pr + 0.8 and math.abs(hrpPos.Y - pp.Y) <= 5.5 then
trial.padIdx = pi
trial.landedAt = os.clock()
trial.airJumpsOnPad = 0
hum:MoveTo(pp)
return
end
end
end
hum:MoveTo(nextPos)
if flatToNext > 4.5 or nextPos.Y > hrpPos.Y + 1.0 then
hum.Jump = true
end
end
end
local function getRingLivePos(ring, nowSrv)
 local p = toVec3(ring.p)
if not p or not ring.drift then return p end
 local n = toVec3(ring.n) or Vector3.new(0, 0, -1)
 local v1 = Vector3.new(0, 1, 0):Cross(n)
v1 = v1.Magnitude > 0.05 and v1.Unit or Vector3.new(1, 0, 0)
 local v2 = n:Cross(v1).Unit
 local ang = nowSrv * ring.drift.w + ring.drift.ph
return p + (v1 * math.cos(ang) + v2 * math.sin(ang)) * ring.drift.a
end
local function nearestOnPolyline(pts, pos)
 local best, bestD = nil, math.huge
for i = 1, #pts - 1 do
 local a, b = toVec3(pts[i]), toVec3(pts[i + 1])
if a and b then
 local ab = b - a
 local ab2 = ab:Dot(ab)
 local u = ab2 > 0.01 and math.clamp((pos - a):Dot(ab) / ab2, 0, 1) or 0
 local cp = a + ab * u
 local d = (pos - cp).Magnitude
if d < bestD then
bestD = d
best = cp
end
end
end
return best
end
local function computeFlightDodge(trial, pos, ourVel, fwd, distToTarget, isDirectRing, ringRadius, nowSrv)
 local dodgeVec = Vector3.zero
for sid, s in pairs(trial.shots) do
 local sFrom, sTo = toVec3(s.from), toVec3(s.to)
 local sAt = tonumber(s.at) or nowSrv
 local spd = tonumber(s.speed) or 86
 local segVec = (sFrom and sTo) and (sTo - sFrom) or nil
 local segLen = segVec and segVec.Magnitude or 0
 local expAt = s.homing and (sAt + (tonumber(s.life) or 2.6) + 0.5)
or (segVec and (sAt + segLen / math.max(spd, 1) + 0.6) or (sAt + 4.5))
if nowSrv > expAt then
trial.shots[sid] = nil
else
 local sp, sv = toVec3(s.p), toVec3(s.v)
 local tMin, tMax = 0, 0.85
if (not sp or not sv) and sFrom and segVec and segLen > 0.1 then
sv = (segVec / segLen) * spd
tMin = math.max(0, sAt - nowSrv)
tMax = math.min(0.95, sAt + segLen / math.max(spd, 1) - nowSrv)
sp = sFrom + sv * (nowSrv - sAt)
end
if sp and sv and tMax >= tMin then
 local dv = ourVel - sv
 local dp = pos - sp
 local dv2 = dv:Dot(dv)
 local tau = dv2 > 1 and math.clamp(-dp:Dot(dv) / dv2, tMin, tMax) or tMin
 local rel = (pos + ourVel * tau) - (sp + sv * tau)
 local safeR = (tonumber(s.r) or 5) + 6.5
if rel.Magnitude < safeR then
 local away = rel - fwd * rel:Dot(fwd)
if away.Magnitude < 0.25 then
away = fwd:Cross(Vector3.yAxis)
if away.Magnitude < 0.25 then away = Vector3.xAxis end
end
dodgeVec = dodgeVec + away.Unit * math.clamp((safeR + 3.5 - rel.Magnitude) * 2.0, 8, 20)
end
end
end
end
if dodgeVec.Magnitude <= 0.1 then return dodgeVec end
if isDirectRing and distToTarget < 24 then
 local maxRingShift = math.max(2.0, math.min(ringRadius * 0.55, 4.8))
if dodgeVec.Magnitude > maxRingShift then
dodgeVec = dodgeVec.Unit * maxRingShift
end
elseif dodgeVec.Magnitude > 22 then
dodgeVec = dodgeVec.Unit * 22
end
 local line = trial.layout and trial.layout.line
if type(line) == "table" and #line >= 2 then
 local nearPt = nearestOnPolyline(line, pos + dodgeVec)
 local corridor = tonumber(trial.layout.corridor) or 50
if nearPt and (pos + dodgeVec - nearPt).Magnitude > corridor - 14 then
 local inDir = nearPt - pos
inDir = inDir - fwd * inDir:Dot(fwd)
if inDir.Magnitude > 0.25 then
dodgeVec = inDir.Unit * math.min(dodgeVec.Magnitude, 14)
end
end
end
return dodgeVec
end
local function stepFlightTrial(trial, hum, hrp, nowSrv)
 local hasFlightSpeed = lp:GetAttribute("TrialFlightSpeed") ~= nil
 local courseGo = trial.courseEpoch ~= nil and nowSrv >= trial.courseEpoch
if not hasFlightSpeed and not courseGo then
clearTrialFlightAttrs()
if hum then hum:Move(Vector3.zero, false) end
return
end
if not trial.steerBound then
trial.steerBound = true
pcall(function() RunService:UnbindFromRenderStep("TocFlightSteer") end)
pcall(function() RunService:UnbindFromRenderStep("TocTrialFlightSteer") end)
RunService:BindToRenderStep("TocTrialFlightSteer", Enum.RenderPriority.Camera.Value + 5, function()
if not trial.steerAim or not state.running or not state.autoBreakthrough
or state.activeTrial ~= trial or not trial.active then
return
end
if lp:GetAttribute("Skill_Flight_Active") ~= true then return end
 local cam = workspace.CurrentCamera
if not cam or cam.CameraType == Enum.CameraType.Scriptable then return end
 local cp = cam.CFrame.Position
 local sm = cam.CFrame.LookVector:Lerp(trial.steerAim, 0.72)
 local dir = sm.Magnitude > 0.01 and sm.Unit or trial.steerAim
cam.CFrame = CFrame.lookAt(cp, cp + dir)
end)
end
 local targetPos = nil
 local ringRadius = 9.0
 local isDirectRing = true
 local rings = trial.layout and trial.layout.rings
if type(rings) == "table" and #rings > 0 then
 local idx = math.clamp(trial.ringIdx or 1, 1, #rings)
 local directPos = getRingLivePos(rings[idx], nowSrv)
ringRadius = tonumber(rings[idx].r) or 8.5
if directPos and (directPos - hrp.Position).Magnitude > 145 and #rings >= 3 then
 local nearIdx, nearDist = idx, math.huge
for i = 1, #rings do
 local rp = getRingLivePos(rings[i], nowSrv)
if rp then
 local d = (rp - hrp.Position).Magnitude
if d < nearDist then
nearDist = d
nearIdx = i
end
end
end
if math.abs(nearIdx - idx) >= 2 then
isDirectRing = false
if nearDist > 26 then
targetPos = getRingLivePos(rings[nearIdx], nowSrv)
else
 local stepIdx = nearIdx > idx and (nearIdx - 1) or (nearIdx + 1)
targetPos = getRingLivePos(rings[stepIdx], nowSrv)
end
end
end
if not targetPos then targetPos = directPos end
end
if not targetPos then
targetPos = findTraverseTarget("GravityFormation")
end
if not targetPos or not hum then return end
 local toTarget = targetPos - hrp.Position
 local distToTarget = toTarget.Magnitude
 local fwd = distToTarget > 0.1 and toTarget.Unit or Vector3.new(0, 0, -1)
 local ourVel = hrp.AssemblyLinearVelocity
 local dodgeVec = computeFlightDodge(trial, hrp.Position, ourVel, fwd, distToTarget, isDirectRing, ringRadius, nowSrv)
 local carrotDist = math.clamp(distToTarget, 6, 30)
 local aim = ((isDirectRing and distToTarget < 24) or distToTarget <= carrotDist)
and (targetPos + dodgeVec) or (hrp.Position + fwd * carrotDist + dodgeVec)
 local diff = aim - hrp.Position
trial.steerAim = diff.Magnitude > 0.1 and diff.Unit or fwd
 local flat = Vector3.new(diff.X, 0, diff.Z)
 local flatMag = flat.Magnitude
hum:Move(flatMag > 0.2 and flat.Unit or Vector3.zero, false)
setFlightWKey(lp:GetAttribute("Skill_Flight_Active") == true and flatMag > 0.2)
 local slope = diff.Y / math.max(flatMag, 1)
 local wantUp = diff.Y > 1.0 and (slope > 0.12 or flatMag < 14)
 local wantDown = (not wantUp) and diff.Y < -1.0 and (slope < -0.12 or flatMag < 14)
lp:SetAttribute("FlightUpHeld", wantUp and true or nil)
lp:SetAttribute("FlightDownHeld", wantDown and true or nil)
 local cam = workspace.CurrentCamera
 local camAligned = (not cam) or cam.CFrame.LookVector:Dot(trial.steerAim) > 0.65
 local wantBoost = (flatMag >= 8 or math.abs(diff.Y) < 7) and camAligned
lp:SetAttribute("FlightBoostHeld", wantBoost and true or nil)
if not hasFlightSpeed and lp:GetAttribute("Skill_Flight_Active") ~= true then
hum.WalkSpeed = 24
hum:MoveTo(aim)
if diff.Y > 3.5 then hum.Jump = true end
end
end
local DUEL_SKILL_ORDER = {"PineFellingFist", "BonePatriarchPalm", "RiftSlash", "AzureSword", "DragonVeinRush", "QiBallBarrage"}
local function stepDuelTrial(trial, hum, hrp, nowSrv, lastAtk)
 local needBlock, lookTarget, holdStill, _, dodgeVec = evalTrialHazards(trial, hum, hrp, nowSrv)
 local da = trial.duelAction
if da then
 local expAt = (da.parryCueAt or da.at or nowSrv) + 0.25
if nowSrv > expAt then
trial.duelAction = nil
elseif da.parryCueAt and nowSrv >= da.parryCueAt - 0.16 and nowSrv <= da.parryCueAt + 0.18 then
needBlock = true
elseif da.at and not da.parryCueAt and nowSrv >= da.at - 0.24 and nowSrv <= da.at + 0.12 then
needBlock = true
end
end
 local enemy = getTrialAttackTarget(trial)
 local enemyPos = enemy and enemy.Position or (trial.duel and toVec3(trial.duel.position))
if holdStill then
if hum then hum:MoveTo(hrp.Position) end
setTrialBlock(trial, needBlock)
return lastAtk
end
if needBlock then
 local lt = lookTarget or enemyPos
if lt and Vector3.new(lt.X - hrp.Position.X, 0, lt.Z - hrp.Position.Z).Magnitude > 0.1 then
hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(lt.X, hrp.Position.Y, lt.Z))
end
if hum then hum:MoveTo(hrp.Position) end
setTrialBlock(trial, true)
return lastAtk
end
setTrialBlock(trial, false)
if dodgeVec.Magnitude > 0.1 and hum then
hum:MoveTo(hrp.Position + dodgeVec.Unit * 10)
return lastAtk
end
if not enemyPos then return lastAtk end
 local flat = Vector3.new(enemyPos.X - hrp.Position.X, 0, enemyPos.Z - hrp.Position.Z)
if flat.Magnitude > 5.5 and hum then
hum:MoveTo(enemyPos)
elseif hum then
hum:MoveTo(hrp.Position)
if flat.Magnitude > 0.1 then
hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(enemyPos.X, hrp.Position.Y, enemyPos.Z))
end
end
if os.clock() - (trial.lastSkillPoll or 0) >= 0.8 then
trial.lastSkillPoll = os.clock()
 local okS, sState = safeInvoke(R.GetSkillState, 5.5)
if okS and type(sState) == "table" then
trial.cachedSkills = sState
if sState.ownedSkills and sState.ownedSkills.QiStrengthening and lp:GetAttribute("Skill_QiStrengthening_Active") ~= true then
pcall(function() R.RequestSkill:FireServer("QiStrengthening", "ToggleForm") end)
end
end
end
if flat.Magnitude <= 12 and not (trial.duel and trial.duel.blocking) and os.clock() - (trial.lastDuelSkill or 0) >= 0.75 then
 local castFn = getgenv and getgenv().__TocEnv and getgenv().__TocEnv.castSkill
 local skills = trial.cachedSkills and trial.cachedSkills.skills
if castFn and type(skills) == "table" then
for _, sid in ipairs(DUEL_SKILL_ORDER) do
 local ready = false
for _, sk in ipairs(skills) do
if sk.id == sid and sk.owned and not sk.replaced then
 local cd = tonumber(sk.cooldown) or 0
 local lastUse = state.lastSkillUse[sid]
if cd <= 0 or not lastUse or (os.clock() - lastUse) >= cd then
ready = true
end
break
end
end
if ready and castFn(sid, enemyPos) then
trial.lastDuelSkill = os.clock()
break
end
end
end
end
if flat.Magnitude <= 9.5 and os.clock() - lastAtk >= 0.2 then
lastAtk = os.clock()
state.comboIdx = (state.comboIdx % 4) + 1
state.swingId = state.swingId + 1
R.BasicCombatAttack:FireServer(state.comboIdx, state.swingId)
end
return lastAtk
end
local function seekAndAttemptTribulation(tribId)
 local rb = Remotes:FindFirstChild("BeginSeekingTribulation")
if type(lp:GetAttribute("SeekingTribulation")) ~= "string" and rb and tribId then
pcall(function() rb:FireServer(tribId) end)
task.wait(0.8)
end
 local routePos = lp:GetAttribute("TribulationRoutePosition")
if typeof(routePos) ~= "Vector3" then
 local tg = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("TribulationGrounds")
routePos = tg and tg:GetAttribute("Ground1At")
end
if typeof(routePos) == "Vector3" then
state.statusText = "Heading to Tribulation Ground..."
travelTo(routePos + Vector3.new(0, 2, 0))
task.wait(0.35)
 local tg = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("TribulationGrounds")
 local pr = tg and tg:FindFirstChild("LocalTribulationPrompt", true)
 local inter = tg and tg:FindFirstChild("Interaction", true)
if pr then
triggerPrompt(pr, Vector3.new(0, 1.5, 0))
elseif inter and Remotes:FindFirstChild("AttemptTribulationAtGround") then
pcall(function() Remotes.AttemptTribulationAtGround:FireServer(inter) end)
end
task.wait(1.2)
end
end
local function stepMountainTrial(trial, hum, hrp, nowSrv, lastAtk)
if trial.duel ~= nil or trial.engine == "Duel" or getTrialAttackTarget(trial) ~= nil then
return stepDuelTrial(trial, hum, hrp, nowSrv, lastAtk)
end
 local atFolder = workspace:FindFirstChild("ActiveTrial")
if not atFolder or not hum then return lastAtk end
 local mossList, wayList, peakPos = {}, {}, nil
for _, d in ipairs(atFolder:GetDescendants()) do
if d:IsA("BasePart") then
 local nm = d.Name
if nm:match("^Moss%d+$") then
table.insert(mossList, d)
elseif nm:match("^Step%d+$") or nm:match("^Ledge%d+$") or nm:match("^Ridge%d+$") then
table.insert(wayList, { pos = Vector3.new(d.Position.X, d.Position.Y + d.Size.Y * 0.5, d.Position.Z), part = d })
elseif nm == "Peak" then
peakPos = Vector3.new(d.Position.X, d.Position.Y + d.Size.Y * 0.5 + 1, d.Position.Z)
elseif nm == "PeakGlow" and not peakPos then
peakPos = d.Position
end
end
end
table.sort(wayList, function(a, b) return a.pos.Y < b.pos.Y end)
if peakPos then table.insert(wayList, { pos = peakPos }) end
 local activeMoss = nil
for _, m in ipairs(mossList) do
 local v4 = hrp.Position.Z - (m.Position.Z - 0.12)
 local v5 = math.abs(hrp.Position.X - m.Position.X)
 local dy = hrp.Position.Y - m.Position.Y
if v4 > -0.6 and v4 < 3.4 and v5 <= m.Size.X * 0.5 + 0.8 and dy >= -m.Size.Y * 0.5 - 3.4 and dy <= m.Size.Y * 0.5 + 3.6 then
activeMoss = m
break
end
end
 local boulderDodgeX = 0
for bid, b in pairs(trial.boulders) do
if nowSrv > (b.at or nowSrv) + 8 then
trial.boulders[bid] = nil
else
 local bFrom, bTo = toVec3(b.from), toVec3(b.to)
if bFrom and bTo then
 local bDir = bTo - bFrom
 local bLen = bDir.Magnitude
if bLen > 0.1 then
 local unit = bDir / bLen
 local tHit = math.clamp((hrp.Position - bFrom):Dot(unit), 0, bLen)
 local closest = bFrom + unit * tHit
if (hrp.Position - closest).Magnitude < (b.r or 3) + 4.2 and math.abs(hrp.Position.X - closest.X) < (b.r or 3) + 3.2 then
boulderDodgeX = boulderDodgeX + (hrp.Position.X >= closest.X and 1 or -1)
end
end
end
end
end
 local inQuake = trial.quakeStart and nowSrv >= trial.quakeStart - 0.35 and nowSrv < (trial.quakeEnd or 0)
if inQuake then
if activeMoss and not hum.PlatformStand then
hum:Move(Vector3.new(0, 0, -1), false)
else
hum:Move(Vector3.zero, false)
end
return lastAtk
end
if activeMoss and hum.PlatformStand then
if boulderDodgeX ~= 0 then
hum:Move(Vector3.new(math.sign(boulderDodgeX), 0, -0.25).Unit, false)
else
hum:Move(Vector3.new(0, 0, -1), false)
end
return lastAtk
end
if boulderDodgeX ~= 0 then
hum:Move(Vector3.new(math.sign(boulderDodgeX), 0, 0), false)
return lastAtk
end
 local targetWp = peakPos
for _, wp in ipairs(wayList) do
if wp.pos.Y > hrp.Position.Y - 1.5 and (wp.pos - hrp.Position).Magnitude > 3.5 then
targetWp = wp.pos
break
end
end
if not targetWp then return lastAtk end
if targetWp.Y - hrp.Position.Y > 6 then
 local bestMoss, bestMD = nil, math.huge
for _, m in ipairs(mossList) do
 local topY = m.Position.Y + m.Size.Y * 0.5
 local botY = m.Position.Y - m.Size.Y * 0.5
if topY >= hrp.Position.Y + 2 and botY <= hrp.Position.Y + 8 then
 local d = (m.Position - hrp.Position).Magnitude
if d < bestMD then bestMD = d; bestMoss = m end
end
end
if bestMoss then
 local facePt = Vector3.new(bestMoss.Position.X, hrp.Position.Y, bestMoss.Position.Z + 1.4)
if (hrp.Position - facePt).Magnitude <= 3.5 then
hum:Move(Vector3.new(0, 0, -1), false)
if hrp.Position.Y < bestMoss.Position.Y - bestMoss.Size.Y * 0.5 + 3 and hum.FloorMaterial ~= Enum.Material.Air then
hum.Jump = true
end
else
hum:MoveTo(facePt)
if bestMoss.Position.Y - bestMoss.Size.Y * 0.5 > hrp.Position.Y + 1.5 then hum.Jump = true end
end
return lastAtk
end
end
hum:MoveTo(targetWp)
if targetWp.Y > hrp.Position.Y + 1.8 then hum.Jump = true end
return lastAtk
end
E.autoOptimizeBloodline,E.autoOptimizeRoots,E.autoUpgradeMeridians,E.checkMerchantForManuals,E.clearTrialFlightAttrs,E.ensurePillBuff=autoOptimizeBloodline,autoOptimizeRoots,autoUpgradeMeridians,checkMerchantForManuals,clearTrialFlightAttrs,ensurePillBuff
E.equipBestManual,E.evalTrialHazards,E.hasAffordableManualUpgrade,E.maybeMeasureStele,E.seekAndAttemptTribulation,E.setTrialBlock=equipBestManual,evalTrialHazards,hasAffordableManualUpgrade,maybeMeasureStele,seekAndAttemptTribulation,setTrialBlock
E.stepDuelTrial,E.stepFlightTrial,E.stepMountainTrial,E.stepTraversePlatforms=stepDuelTrial,stepFlightTrial,stepMountainTrial,stepTraversePlatforms
