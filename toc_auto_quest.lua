local _prevSt = getgenv().__TocAutoQuestState
local _curLp = game:GetService("Players").LocalPlayer
local _curIbt = _curLp and _curLp:GetAttribute("InBreakthroughTrial")
if _prevSt and _prevSt.activeTrial and _curIbt ~= nil and _curIbt ~= false and _curIbt ~= "" and _prevSt.activeTrial.trialId == tostring(_curIbt) then
getgenv().__TocSavedTrial = _prevSt.activeTrial
else
getgenv().__TocSavedTrial = nil
end
if _prevSt and _prevSt._travelCleanup then
pcall(_prevSt._travelCleanup)
end
if getgenv().__TocActiveTravelCleanups then
for fn in pairs(getgenv().__TocActiveTravelCleanups) do
pcall(fn)
end
end
getgenv().__TocActiveTravelCleanups = {}
if getgenv().__TocAutoQuestStop then
pcall(getgenv().__TocAutoQuestStop)
end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local lp = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local R = {
GetQuestState = Remotes:WaitForChild("GetQuestState"),
QuestDialogueClosed = Remotes:WaitForChild("QuestDialogueClosed"),
QuestRewardsClaim = Remotes:WaitForChild("QuestRewardsClaim"),
TrainingStationAction = Remotes:WaitForChild("TrainingStationAction"),
LeaveTrainingStation = Remotes:WaitForChild("LeaveTrainingStation"),
BasicCombatAttack = Remotes:WaitForChild("BasicCombatAttack"),
RequestSkill = Remotes:WaitForChild("RequestSkill"),
GetSkillState = Remotes:WaitForChild("GetSkillState"),
GetBreakthroughInfo = Remotes:WaitForChild("GetBreakthroughInfo"),
RequestBreakthrough = Remotes:WaitForChild("RequestBreakthrough"),
BreakthroughTrial = Remotes:WaitForChild("BreakthroughTrial"),
ActiveTrial = Remotes:WaitForChild("ActiveTrial"),
GetPillInventory = Remotes:WaitForChild("GetPillInventory"),
ActivatePill = Remotes:WaitForChild("ActivatePill"),
SetPillPaused = Remotes:FindFirstChild("SetPillPaused"),
GetManualState = Remotes:WaitForChild("GetManualState"),
RequestEquipManual = Remotes:WaitForChild("RequestEquipManual"),
MerchantRequest = Remotes:WaitForChild("MerchantRequest"),
GetMeridianState = Remotes:WaitForChild("GetMeridianState"),
RequestCleanseMeridian = Remotes:WaitForChild("RequestCleanseMeridian"),
SevenStarsAltar = Remotes:WaitForChild("SevenStarsAltar"),
SetSprinting = Remotes:WaitForChild("SetSprinting"),
GetRewardsState = Remotes:WaitForChild("GetRewardsState"),
ClaimReward = Remotes:WaitForChild("ClaimReward"),
GetTalentState = Remotes:WaitForChild("GetTalentState"),
RequestRollAptitude = Remotes:WaitForChild("RequestRollAptitude"),
TalentRollResult = Remotes:WaitForChild("TalentRollResult"),
AptitudeRevealFinished = Remotes:WaitForChild("AptitudeRevealFinished"),
GetRootState = Remotes:WaitForChild("GetRootState"),
EquipRoot = Remotes:WaitForChild("EquipRoot"),
RootAltarInfo = Remotes:FindFirstChild("RootAltarInfo"),
RootAltarAwaken = Remotes:WaitForChild("RootAltarAwaken"),
RootAltarLeave = Remotes:WaitForChild("RootAltarLeave"),
EquipTitle = Remotes:FindFirstChild("EquipTitle"),
SetBonusTitle = Remotes:FindFirstChild("SetBonusTitle"),
GetTitleState = Remotes:FindFirstChild("GetTitleState"),
BloodlineRequest = Remotes:FindFirstChild("BloodlineRequest"),
MobActionFX = Remotes:FindFirstChild("MobActionFX"),
BlockFX = Remotes:FindFirstChild("BlockFX"),
ShowTribulationDialogue = Remotes:FindFirstChild("ShowTribulationDialogue"),
FaceHeartDemon = Remotes:FindFirstChild("FaceHeartDemon"),
ShrineAction = Remotes:FindFirstChild("ShrineAction"),
}
local RARITY_RANK = {Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5, Secret = 6}
local state = {
running = true,
autoQuest = getgenv().__TocStartPaused ~= true,
autoPills = true,
autoPausePills = true,
autoManuals = true,
autoBreakthrough = true,
autoUpgrade = true,
autoSaveShrine = true,
autoRespawnReturn = true,
autoFastTravel = true,
autoFlight = true,
autoCaveFlight = true,
autoCaveFlightSword = true,
autoScanAvoid = true,
autoJumpTravel = true,
autoNoclip = false,
autoBossHunt = true,
autoChests = true,
autoBlockParry = true,
autoRouteMemory = true,
bossSafetyVersion = 5,
chestCooldowns = {},
lastChestCheck = 0,
bossDeaths = _prevSt and _prevSt.bossDeaths or {},
bossHuntCooldowns = _prevSt and _prevSt.bossHuntCooldowns or {},
bossRecovery = (_prevSt and _prevSt.bossRecovery and not _prevSt.bossRecovery.targetQi) and _prevSt.bossRecovery or nil,
combatRetryAfter = 0,
savedShrineId = _curLp and _curLp:GetAttribute("SpawnShrine") or nil,
savedShrinePos = nil,
statusText = "Starting...",
questText = "-",
objText = "-",
swingId = 1000,
comboIdx = 0,
lastMerchantCheck = 0,
lastMerchantStonesSnap = 0,
lastMerchantMinMissingCost = 25000,
lastMerchantManualResetAt = 0,
lastPillCheck = 0,
lastPillPauseReq = {},
autoPausedByScript = {},
lastStationActionAt = 0,
isToolTraining = false,
toolTrainingStat = nil,
lastRewardCheck = 0,
lastAutoBtCheck = 0,
lastTitleCheck = 0,
lastTitleFetchAt = 0,
lastTitleRemoteAt = 0,
lastTitleContext = nil,
lastTitleTargetKey = nil,
lastDomainToggleAt = 0,
lastBloodlineCheck = 0,
lastBloodlineContext = nil,
lastRecoverMaint = 0,
lastRecoverChest = 0,
lastCharSpawnAt = os.clock(),
lastHurtAt = 0,
lastShrineTravelAt = 0,
comboShrineTargetId = nil,
lastSteleAttempt = 0,
lastBossHunt = 0,
flightCheckedAt = 0,
flightSkillId = nil,
flightSkills = nil,
dashSkillId = "QiDash",
lastSkillUse = {},
skippedQuests = {},
stationLockCooldown = {},
stationSkipUntil = {},
conns = {},
hurtConn = nil,
lastAptRoll = nil,
activeTrial = nil,
circuitTrialActive = false,
mobTells = {},
combatBlocking = false,
lastParrySuccessAt = 0,
ownedGoldenBell = false,
skillMeta = nil,
routeGraph = _prevSt and _prevSt.routeGraph or nil,
routeLastSave = 0,
rootAnywhereUnlocked = nil,
rootAnywhereCheckedAt = 0,
lastSmartRespawnAt = 0,
respawnTeleporting = false,
loopGen = 0,
lastLoopBeat = 0,
}
local function isInTrialOrBreakthrough()
if lp:GetAttribute("IsBreakingThrough") == true then return true end
 local ibt = lp:GetAttribute("InBreakthroughTrial")
if ibt ~= nil and ibt ~= false and ibt ~= "" then return true end
if lp:GetAttribute("InHeartDemonArena") ~= nil then return true end
if state.circuitTrialActive then return true end
if state.activeTrial and state.activeTrial.active then return true end
return false
end
getgenv().__TocAutoQuestState = state
table.insert(state.conns, R.TalentRollResult.OnClientEvent:Connect(function(payload)
state.lastAptRoll = payload
if type(payload) == "table" and payload.rollId then
R.AptitudeRevealFinished:FireServer(payload.rollId)
end
end))
local function bindCharHurtTracker(char)
if state.hurtConn then
pcall(function() state.hurtConn:Disconnect() end)
state.hurtConn = nil
end
if not char then return end
task.spawn(function()
 local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 6)
if not hum or not state.running then return end
 local prevHp = hum.Health
state.hurtConn = hum.HealthChanged:Connect(function(newHp)
if newHp < prevHp - 0.5 and newHp > 0 then
state.lastHurtAt = os.clock()
end
prevHp = newHp
end)
end)
end
table.insert(state.conns, lp.CharacterAdded:Connect(function(char)
state.lastCharSpawnAt = os.clock()
bindCharHurtTracker(char)
end))
if lp.Character then
bindCharHurtTracker(lp.Character)
end
if R.MobActionFX then
table.insert(state.conns, R.MobActionFX.OnClientEvent:Connect(function(mob, actionKind, info)
if not state.running or typeof(mob) ~= "Instance" then return end
 local now = os.clock()
 local act = type(actionKind) == "string" and actionKind:lower() or ""
 local mHrp = mob:FindFirstChild("HumanoidRootPart")
 local mPos = mHrp and mHrp.Position or (type(info) == "table" and info.position)
 local rank = tostring(mob:GetAttribute("MobRank") or "")
 local mh = mob:FindFirstChildOfClass("Humanoid")
 local c = lp.Character
 local myHum = c and c:FindFirstChildOfClass("Humanoid")
 local myHrp = c and c:FindFirstChild("HumanoidRootPart")
if (rank == "SuperBoss" or (mh and myHum and mh.MaxHealth > myHum.MaxHealth * 4.5))
and mob ~= state.activeFightMob and myHrp and mPos and (mPos - myHrp.Position).Magnitude <= 235 then
state.dangerAlert = {mob = mob, pos = mPos, at = now, untilAt = now + 5.5, reason = tostring(actionKind)}
end
if not state.autoBlockParry and mob == state.activeFightMob then return end
 local tell = type(info) == "table" and type(info.tell) == "table" and info.tell or nil
if tell then
 local impact = tonumber(tell.impact or tell.delay or tell.windup) or 0.6
if tell.peril or type(tell.leap) == "table" or act:find("skyfall") or act:find("maelstrom") or act:find("breath") then
 local rad = type(tell.leap) == "table" and (tonumber(tell.leap.radius) or 14) or (tonumber(tell.waveRadius or tell.radius) or 22)
state.mobTells[mob] = {
perilUntil = now + impact + 0.55,
leapRad = rad,
kind = actionKind,
}
else
state.mobTells[mob] = {
parryStart = now + math.max(0, impact - 0.22),
parryEnd = now + impact + 0.20,
kind = actionKind,
}
end
elseif act ~= "" then
if act:find("skyfall") or act:find("maelstrom") or act:find("breath") or act:find("roar") then
 local rad = act:find("skyfall") and 92 or (act:find("maelstrom") and 46 or 52)
state.mobTells[mob] = {perilUntil = now + 2.6, leapRad = rad, kind = actionKind}
elseif act:find("lance") or act:find("thunder") then
state.mobTells[mob] = {perilUntil = now + 1.35, leapRad = 24, kind = actionKind}
elseif act:find("attack") or act:find("swing") or act:find("punch") or act:find("slash")
or act:find("combo") or act:find("heavy") or act:find("rush") or act:find("whirl")
or act:find("slam") or act:find("stomp") or act:find("cleave") or act:find("shot")
or act:find("blast") or act:find("strike") or act:find("tail") then
 local impact = (act:find("heavy") or act:find("slam") or act:find("cleave")) and 0.62 or 0.36
state.mobTells[mob] = {
parryStart = now + math.max(0, impact - 0.22),
parryEnd = now + impact + 0.20,
kind = actionKind,
}
end
end
end))
end
if R.BlockFX then
table.insert(state.conns, R.BlockFX.OnClientEvent:Connect(function(kind, payload)
if not state.running then return end
 local isMe = type(payload) == "table" and (payload.defenderModel == lp.Character or payload.userId == lp.UserId)
if isMe and kind == "Parry" then
state.lastParrySuccessAt = os.clock()
state.combatBlocking = false
pcall(function() R.RequestSkill:FireServer("Block", "Stop") end)
elseif isMe and kind == "GuardBreak" then
state.guardBrokenUntil = os.clock() + 1.5
state.combatBlocking = false
pcall(function() R.RequestSkill:FireServer("Block", "Stop") end)
end
end))
end
local skillResEv = Remotes:FindFirstChild("SkillResult")
if skillResEv and skillResEv:IsA("RemoteEvent") then
table.insert(state.conns, skillResEv.OnClientEvent:Connect(function(ok, sk, msg)
if not state.running or type(sk) ~= "string" then return end
if ok == false and type(msg) == "string" then
if msg:find("cooldown", 1, true) then
state.lastSkillUse[sk] = math.max(state.lastSkillUse[sk] or 0, os.clock())
elseif sk == "Block" and (msg:find("guard", 1, true) or msg:find("tired", 1, true)) then
state.guardBrokenUntil = math.max(state.guardBrokenUntil or 0, os.clock() + 1.2)
state.combatBlocking = false
end
end
end))
end
local function getChar()
 local char = lp.Character
if not char or not char.Parent then return nil end
 local hum = char:FindFirstChildOfClass("Humanoid")
 local hrp = char:FindFirstChild("HumanoidRootPart")
if not hum or not hrp or hum.Health <= 0 then return nil end
return char, hum, hrp
end
local function resolvePath(pathStr)
if type(pathStr) ~= "string" or pathStr == "" then return nil end
 local cur = workspace
for seg in pathStr:gmatch("[^%.]+") do
cur = cur and cur:FindFirstChild(seg)
end
return cur
end
local function toVec3(v)
if typeof(v) == "Vector3" then return v end
if type(v) == "table" and v.x and v.y and v.z then
return Vector3.new(v.x, v.y, v.z)
end
return nil
end
local function touchLoopBeat()
state.lastLoopBeat = os.clock()
end
local function safeRequestStreamAround(pos, timeout)
if not pos then return false end
 local done = false
task.spawn(function()
pcall(function() lp:RequestStreamAroundAsync(pos) end)
done = true
end)
 local lim = tonumber(timeout) or 0
if lim <= 0 then return false end
 local t0 = os.clock()
while not done and state.running and os.clock() - t0 < lim do
task.wait(0.05)
end
return done
end
local function safeInvoke(remote, timeout, ...)
if not remote then return false, "missing" end
 local args = table.pack(...)
 local done, ok, res = false, false, nil
task.spawn(function()
res = table.pack(pcall(function()
return remote:InvokeServer(table.unpack(args, 1, args.n))
end))
ok = res[1]
done = true
end)
 local t0 = os.clock()
 local lim = tonumber(timeout) or 5.5
while not done and state.running and os.clock() - t0 < lim do
task.wait(0.05)
end
if not done then
return false, state.running and "timeout" or "stopped"
end
if not ok then
return false, res[2]
end
return true, table.unpack(res, 2, res.n)
end
local syncAutoPausePills
local function leaveStation()
if state.autoPausePills and syncAutoPausePills then
syncAutoPausePills(true)
end
if lp:GetAttribute("CurrentTrainingStation") ~= nil then
R.LeaveTrainingStation:FireServer()
 local t = os.clock()
 local lastRefire = t
while lp:GetAttribute("CurrentTrainingStation") ~= nil and os.clock() - t < 5.5 do
 local stState = lp:GetAttribute("TrainingStationState")
if stState ~= "Entering" and stState ~= "Exiting" and os.clock() - lastRefire > 0.8 then
lastRefire = os.clock()
R.LeaveTrainingStation:FireServer()
end
task.wait(0.05)
end
task.wait(0.15)
end
end
local function ensureWaterRunning()
if lp:GetAttribute("Skill_WaterRunning_Active") ~= true then
pcall(function()
 local ok, sState = safeInvoke(R.GetSkillState, 5.5)
if ok and sState and sState.ownedSkills and sState.ownedSkills.WaterRunning then
R.RequestSkill:FireServer("WaterRunning", "Toggle")
end
end)
end
end
local SEA_Y = 36
local WORLD_CENTER = Vector3.new(-475, 0, -15)
local MAX_SURFACE_RADIUS = 5950
local CAVE_ORIGIN = Vector3.new(-24000, 600, 0)
local CAVE_ENTRANCE_POS = Vector3.new(-329.15, 38.5, -166.5)
local CAVE_GALLERY_POS = Vector3.new(-23522, 595, 58)
local SCAN_ANGLES = {-156, -132, -108, -88, -70, -54, -38, -24, -12, 0, 12, 24, 38, 54, 70, 88, 108, 132, 156, 180}
local function isCavePos(v)
return v ~= nil and v.X < -10000
end
local function getCaveConfig()
if state._caveCfg == nil then
 local mods = ReplicatedStorage:FindFirstChild("Modules")
 local cc = mods and mods:FindFirstChild("CaveConfig")
 local okC, resC = pcall(function() return cc and require(cc) end)
state._caveCfg = (okC and type(resC) == "table" and resC.crawlAt) and resC or false
end
return state._caveCfg ~= false and state._caveCfg or nil
end
local function isCrawlZonePos(pos, destPos, destTol)
if not pos or not isCavePos(pos) then return false end
if destPos and Vector2.new(pos.X - destPos.X, pos.Z - destPos.Z).Magnitude <= (destTol or 14) then
return false
end
 local cfg = getCaveConfig()
return cfg ~= nil and cfg.crawlAt(pos) ~= nil
end
local SECT_HALL_LAND = Vector3.new(1000, 79.5, -88)
local SECT_HALL_DOOR = {
Vector3.new(1000, 91.5, -115),
Vector3.new(1000, 91.5, -135),
Vector3.new(1000, 91.5, -158),
}
local function isInsideSectHall(v)
return v ~= nil and v.X >= 960 and v.X <= 1040 and v.Z >= -210 and v.Z <= -134.5 and v.Y >= 84 and v.Y <= 118
end
local function isInCaveNow()
if lp:GetAttribute("InCave") == true then return true end
 local _, _, hrp = getChar()
return hrp ~= nil and hrp.Position.X < -10000 and ProximityPromptService.Enabled and not hrp.Anchored
end
local function isFlyingNow()
return lp:GetAttribute("Skill_SwordFlight_Active") == true
or lp:GetAttribute("Skill_Flight_Active") == true
or lp:GetAttribute("IsFlying") == true
end
local function pillMatchesStat(b, statType)
if not statType then return true end
 local stLow = string.lower(tostring(b:GetAttribute("StatType") or b.Name))
 local nLow = string.lower(b.Name)
return string.find(stLow, string.lower(statType), 1, true) ~= nil
or string.find(stLow, "both", 1, true) ~= nil
or string.find(nLow, "mystic", 1, true) ~= nil
or string.find(nLow, "fortune", 1, true) ~= nil
end
local function firePillPause(pillName, paused)
if not R.SetPillPaused then return false end
 local now = os.clock()
 local prev = state.lastPillPauseReq[pillName]
if prev and prev.paused == paused and now - prev.at < 1.2 then
return false
end
state.lastPillPauseReq[pillName] = {paused = paused, at = now}
R.SetPillPaused:FireServer(pillName, paused)
return true
end
local function isActivelyTraining()
if lp:GetAttribute("IsBreakingThrough") == true or isInTrialOrBreakthrough() then
state.lastStationActionAt = 0
return false, nil
end
 local curSt = lp:GetAttribute("CurrentTrainingStation")
 local stState = lp:GetAttribute("TrainingStationState")
if curSt ~= nil and stState ~= "Exiting" then
 local stStat = lp:GetAttribute("StationStatType")
 local statHint = (stStat == "Qi" or stStat == "Physique") and stStat or nil
if stState == "Action" then
state.lastStationActionAt = os.clock()
return true, statHint
end
if stState == "Idle" and (os.clock() - (state.lastStationActionAt or 0) < 2.5) then
return true, statHint
end
else
state.lastStationActionAt = 0
end
if state.isToolTraining and not isFlyingNow() then
return true, state.toolTrainingStat
end
return false, nil
end
syncAutoPausePills = function(forcePause)
if not state.autoPausePills or not R.SetPillPaused then return end
 local activeBuffs = lp:FindFirstChild("ActiveBuffs")
if not activeBuffs then return end
 local training, statCap = false, nil
if forcePause then
state.lastStationActionAt = 0
else
training, statCap = isActivelyTraining()
end
 local bestResumeName, bestResumeMult, hasRunningMatch = nil, -1, false
for _, b in ipairs(activeBuffs:GetChildren()) do
if (tonumber(b:GetAttribute("RemainingTime")) or 0) > 0 then
 local isPaused = b:GetAttribute("Paused") == true
 local matches = training and pillMatchesStat(b, statCap)
if not matches then
if not isPaused and firePillPause(b.Name, true) then
state.autoPausedByScript[b.Name] = true
end
elseif not isPaused then
hasRunningMatch = true
state.autoPausedByScript[b.Name] = nil
elseif state.autoPausedByScript[b.Name] or state.autoPills then
 local m = tonumber(b:GetAttribute("Multiplier")) or 1
if m > bestResumeMult then
bestResumeMult = m
bestResumeName = b.Name
end
end
end
end
if training and not hasRunningMatch and bestResumeName and firePillPause(bestResumeName, false) then
state.autoPausedByScript[bestResumeName] = nil
end
end
local wFlightHeld = false
local bFlightHeld = false
local function setFlightWKey(hold)
if hold and bFlightHeld then
bFlightHeld = false
pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.S, false, game) end)
end
if hold == wFlightHeld then return end
wFlightHeld = hold
pcall(function()
VirtualInputManager:SendKeyEvent(hold, Enum.KeyCode.W, false, game)
end)
end
local function setFlightBKey(hold)
if hold and wFlightHeld then
wFlightHeld = false
pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.W, false, game) end)
end
if hold == bFlightHeld then return end
bFlightHeld = hold
pcall(function()
VirtualInputManager:SendKeyEvent(hold, Enum.KeyCode.S, false, game)
end)
end
local function clearFlightAttrs()
setFlightWKey(false)
setFlightBKey(false)
pcall(function()
lp:SetAttribute("FlightUpHeld", nil)
lp:SetAttribute("FlightDownHeld", nil)
lp:SetAttribute("FlightBoostHeld", nil)
end)
end
local function getFlightSkillId(_forCave)
 local now = os.clock()
if not state.flightSkills or now - (state.flightCheckedAt or 0) >= 30 then
state.flightCheckedAt = now
 local ok, sState = safeInvoke(R.GetSkillState, 5.5)
if ok and type(sState) == "table" and type(sState.ownedSkills) == "table" then
state.flightSkills = {
Flight = sState.ownedSkills.Flight == true,
SwordFlight = sState.ownedSkills.SwordFlight == true,
}
state.dashSkillId = sState.ownedSkills.VoidStep and "VoidStep" or "QiDash"
end
end
 local fs = state.flightSkills
if not fs then return nil end
if fs.Flight then return "Flight" end
if fs.SwordFlight then return "SwordFlight" end
return nil
end
local function isLegitAnchor()
if isInTrialOrBreakthrough() then return true end
if lp:GetAttribute("CurrentTrainingStation") ~= nil then return true end
if lp:GetAttribute("TrainingType") ~= nil then return true end
return false
end
local function isFlightBusyOrResidual(hum, hrp)
if isFlyingNow() then return true end
if lp:GetAttribute("FlightStartPending") ~= nil or lp:GetAttribute("SwordFlightBusy") == true then
return true
end
if hum and hum.Parent and not isLegitAnchor() and hum:GetState() == Enum.HumanoidStateType.Physics then
return true
end
if hrp and hrp.Parent and (hrp:FindFirstChild("SwordFlightGravityForce") or hrp:FindFirstChild("SwordFlightGravityAttachment")) then
return true
end
return false
end
local function unstickAnchor(hum, hrp, fromFlight)
if not isFlyingNow() and lp:GetAttribute("FlightStartPending") == nil and not isLegitAnchor() then
 local fixed = false
 local wasPhysics = hum and hum.Parent and hum:GetState() == Enum.HumanoidStateType.Physics
if hrp and hrp.Anchored then
pcall(function() hrp.Anchored = false end)
fixed = true
end
if hum and hum.Parent then
if hum.PlatformStand then
pcall(function() hum.PlatformStand = false end)
fixed = true
end
if wasPhysics then
pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
fixed = true
end
if (fromFlight or wasPhysics) and hum.WalkSpeed <= 0 and hum.Health > 0 then
pcall(function()
hum.WalkSpeed = 16
if hum.JumpPower <= 0 then hum.JumpPower = 50 end
hum.AutoRotate = true
end)
fixed = true
end
end
if lp:GetAttribute("SwordFlightBusy") ~= nil then
pcall(function() lp:SetAttribute("SwordFlightBusy", nil) end)
fixed = true
end
return fixed
end
return false
end
local rayCollidable
local function buildNavExcludes()
 local char = lp.Character
 local wallEx = char and {char} or {}
 local groundEx = char and {char} or {}
 local w1 = workspace:FindFirstChild("World1")
 local am = w1 and w1:FindFirstChild("MobSpawns") and w1.MobSpawns:FindFirstChild("ActiveMobs")
if am then
table.insert(wallEx, am)
table.insert(groundEx, am)
end
 local npcs = w1 and w1:FindFirstChild("NPCs")
if npcs then
table.insert(wallEx, npcs)
table.insert(groundEx, npcs)
end
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= lp and plr.Character then
table.insert(wallEx, plr.Character)
table.insert(groundEx, plr.Character)
end
end
 local mapTerrain = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Terrain")
if mapTerrain and mapTerrain:FindFirstChild("Trees") then
table.insert(groundEx, mapTerrain.Trees)
end
 local caveFolder = w1 and w1:FindFirstChild("Cave")
if caveFolder and caveFolder:FindFirstChild("Foliage") then
table.insert(groundEx, caveFolder.Foliage)
end
return wallEx, groundEx
end
local caveNoQCache = { folder = nil, dirty = true, builtAt = 0, buckets = {}, parts = {}, addConn = nil, remConn = nil }
local CAVE_NOQ_CELL = 32
local function getCaveNoQGrid()
 local w1 = workspace:FindFirstChild("World1")
 local cave = w1 and w1:FindFirstChild("Cave")
if not cave then return nil end
 local now = os.clock()
if cave ~= caveNoQCache.folder then
if caveNoQCache.addConn then pcall(function() caveNoQCache.addConn:Disconnect() end) end
if caveNoQCache.remConn then pcall(function() caveNoQCache.remConn:Disconnect() end) end
caveNoQCache.folder = cave
caveNoQCache.dirty = true
caveNoQCache.addConn = cave.DescendantAdded:Connect(function(d)
if d:IsA("BasePart") then caveNoQCache.dirty = true end
end)
caveNoQCache.remConn = cave.DescendantRemoving:Connect(function(d)
if d:IsA("BasePart") then caveNoQCache.dirty = true end
end)
end
if not caveNoQCache.dirty and (now - caveNoQCache.builtAt) < 2.5 then
return caveNoQCache.buckets
end
if caveNoQCache.dirty and (now - caveNoQCache.builtAt) < 0.25 then
return caveNoQCache.buckets
end
 local buckets, parts = {}, {}
 local idx = 0
for _, d in ipairs(cave:GetDescendants()) do
if d:IsA("BasePart") and d.CanCollide and not d.CanQuery then
idx += 1
 local cf, sz = d.CFrame, d.Size
 local pos = cf.Position
 local rad = sz.Magnitude * 0.5
 local top = d
while top.Parent and top.Parent ~= cave do top = top.Parent end
 local entry = {
id = idx, part = d, cf = cf, hs = sz * 0.5, pos = pos, rad = rad,
isBox = d:IsA("Part") or d.Name == "CarvedPillar" or d.Name == "LanternPost" or top.Name == "CrawlMouths",
isShell = top.Name == "Shell",
}
parts[idx] = entry
 local minGx = math.floor((pos.X - rad) / CAVE_NOQ_CELL)
 local maxGx = math.floor((pos.X + rad) / CAVE_NOQ_CELL)
 local minGz = math.floor((pos.Z - rad) / CAVE_NOQ_CELL)
 local maxGz = math.floor((pos.Z + rad) / CAVE_NOQ_CELL)
for gx = minGx, maxGx do
for gz = minGz, maxGz do
 local bk = gx * 65536 + gz
 local arr = buckets[bk]
if not arr then arr = {}; buckets[bk] = arr end
table.insert(arr, entry)
end
end
end
end
caveNoQCache.buckets = buckets
caveNoQCache.parts = parts
caveNoQCache.builtAt = now
caveNoQCache.dirty = false
return buckets
end
local function isPartExcluded(part, baseExclude)
if not baseExclude then return false end
for _, ex in ipairs(baseExclude) do
if part == ex or (typeof(ex) == "Instance" and part:IsDescendantOf(ex)) then
return true
end
end
return false
end
local function obbHitSegment(entry, origin, vec, radius)
 local hs = entry.hs
 local r = radius or 0
 local o = entry.cf:PointToObjectSpace(origin)
 local d = entry.cf:VectorToObjectSpace(vec)
 local ex, ey, ez = hs.X + r, hs.Y + r, hs.Z + r
 local tmin, tmax = 0, 1
 local hitAx, hitSign = 0, 1
for ax = 1, 3 do
 local oa = ax == 1 and o.X or (ax == 2 and o.Y or o.Z)
 local da = ax == 1 and d.X or (ax == 2 and d.Y or d.Z)
 local h = ax == 1 and ex or (ax == 2 and ey or ez)
if math.abs(da) < 1e-6 then
if oa < -h or oa > h then return nil end
else
 local t1 = (-h - oa) / da
 local t2 = (h - oa) / da
 local s1 = -1
if t1 > t2 then t1, t2 = t2, t1; s1 = 1 end
if t1 > tmin then
tmin = t1
hitAx = ax
hitSign = s1
end
if t2 < tmax then tmax = t2 end
if tmin > tmax then return nil end
end
end
if tmin > tmax or tmax < 0 or tmin > 1 then return nil end
if tmin <= 0.0005 then
 local vLen = vec.Magnitude
 local step = math.min(1.0, vLen * 0.5) / math.max(0.01, vLen)
 local o2 = o + d * step
 local pen0 = math.max(math.abs(o.X) - ex, math.abs(o.Y) - ey, math.abs(o.Z) - ez)
 local pen2 = math.max(math.abs(o2.X) - ex, math.abs(o2.Y) - ey, math.abs(o2.Z) - ez)
if pen2 > pen0 + 0.08 or (not entry.isBox and r > 0 and math.max(math.abs(o.X) - hs.X, math.abs(o.Y) - hs.Y, math.abs(o.Z) - hs.Z) > 0.1) then
return nil
end
 local axX, axY, axZ = math.abs(o.X) - ex, math.abs(o.Y) - ey, math.abs(o.Z) - ez
 local locN
if axX >= axY and axX >= axZ then
locN = Vector3.new(o.X >= 0 and 1 or -1, 0, 0)
elseif axY >= axZ then
locN = Vector3.new(0, o.Y >= 0 and 1 or -1, 0)
else
locN = Vector3.new(0, 0, o.Z >= 0 and 1 or -1)
end
return 0, entry.cf:VectorToWorldSpace(locN), origin
end
 local locN = hitAx == 1 and Vector3.new(hitSign, 0, 0) or (hitAx == 2 and Vector3.new(0, hitSign, 0) or Vector3.new(0, 0, hitSign))
return tmin, entry.cf:VectorToWorldSpace(locN), origin + vec * tmin
end
local function raycastCaveNoQ(origin, vec, baseExclude, radius)
if not (isCavePos(origin) or isCavePos(origin + vec)) then return nil end
 local buckets = getCaveNoQGrid()
if not buckets then return nil end
 local r = radius or 0
 local minGx = math.floor((math.min(origin.X, origin.X + vec.X) - r - 2) / CAVE_NOQ_CELL)
 local maxGx = math.floor((math.max(origin.X, origin.X + vec.X) + r + 2) / CAVE_NOQ_CELL)
 local minGz = math.floor((math.min(origin.Z, origin.Z + vec.Z) - r - 2) / CAVE_NOQ_CELL)
 local maxGz = math.floor((math.max(origin.Z, origin.Z + vec.Z) + r + 2) / CAVE_NOQ_CELL)
 local bestT, bestHit = 2, nil
 local seen = {}
 local len = vec.Magnitude
for gx = minGx, maxGx do
for gz = minGz, maxGz do
 local arr = buckets[gx * 65536 + gz]
if arr then
for _, entry in ipairs(arr) do
if not seen[entry.id] then
seen[entry.id] = true
if entry.part.Parent and entry.part.CanCollide and not isPartExcluded(entry.part, baseExclude) then
 local t, norm, hp = obbHitSegment(entry, origin, vec, r)
if t and t < bestT then
bestT = t
bestHit = {
Instance = entry.part,
Position = hp,
Normal = norm,
Distance = t * len,
Material = entry.part.Material,
}
end
end
end
end
end
end
end
return bestHit
end
local function rayCeiling(pos, maxH, baseExclude)
return rayCollidable(pos + Vector3.new(0, 2.0, 0), Vector3.new(0, maxH or 110, 0), baseExclude)
end
local function hasFlightClearance(pos, excludeList, inCave, groundEx)
if not inCave then
 local gEx = groundEx or select(2, buildNavExcludes())
return rayCeiling(pos, 120, gEx) == nil
end
 local ex = excludeList or select(1, buildNavExcludes())
return rayCeiling(pos, 7.2, ex) == nil
end
local function ensureFlight(wantActive)
if wantActive and (lp:GetAttribute("IsAbsoluteZeroDomainGrowing") == true or lp:GetAttribute("IsSoulflameDomainGrowing") == true or os.clock() - (state.lastDomainToggleAt or 0) < 1.35) then
return false
end
 local function dismountAll()
if state._dismountActive then
 local wt = os.clock()
while state._dismountActive and os.clock() - wt < 1.9 do
task.wait(0.04)
end
 local _, humW, hrpW = getChar()
if not isFlightBusyOrResidual(humW, hrpW) then
return true
end
end
state._dismountActive = true
 local ok = pcall(function()
clearFlightAttrs()
 local stopTry = 0
 local function sendStopRemotes()
stopTry = stopTry + 1
 local sfActive = lp:GetAttribute("Skill_SwordFlight_Active") == true or lp:GetAttribute("SwordFlightBusy") == true
 local flActive = lp:GetAttribute("Skill_Flight_Active") == true or lp:GetAttribute("FlightStartPending") ~= nil
if sfActive and flActive then
pcall(function() R.RequestSkill:FireServer(stopTry % 2 == 1 and "Flight" or "SwordFlight", "Stop") end)
elseif sfActive then
pcall(function() R.RequestSkill:FireServer("SwordFlight", "Stop") end)
elseif flActive then
pcall(function() R.RequestSkill:FireServer("Flight", "Stop") end)
elseif lp:GetAttribute("IsFlying") == true then
 local fid = (stopTry % 2 == 1) and "Flight" or "SwordFlight"
pcall(function() R.RequestSkill:FireServer(fid, "Stop") end)
end
end
 local _, hum, hrp = getChar()
if isFlightBusyOrResidual(hum, hrp) then
sendStopRemotes()
end
 local t = os.clock()
 local lastStopSent = t
while os.clock() - t < 2.15 do
_, hum, hrp = getChar()
 local busy = isFlyingNow()
or lp:GetAttribute("FlightStartPending") ~= nil
or lp:GetAttribute("SwordFlightBusy") == true
or (hum and hum.Parent and not isLegitAnchor() and hum:GetState() == Enum.HumanoidStateType.Physics)
if not busy then break end
if os.clock() - lastStopSent >= 0.45 then
lastStopSent = os.clock()
sendStopRemotes()
end
task.wait(0.05)
end
task.wait(0.08)
_, hum, hrp = getChar()
unstickAnchor(hum, hrp, true)
 local fallT = os.clock()
while hum and hum.Parent and hrp and hrp.Parent and not isFlyingNow() and not isLegitAnchor() and os.clock() - fallT < 0.65 do
 local stNow = hum:GetState()
if hum.FloorMaterial ~= Enum.Material.Air or stNow == Enum.HumanoidStateType.Running or stNow == Enum.HumanoidStateType.Landed then
break
end
if stNow ~= Enum.HumanoidStateType.Freefall and stNow ~= Enum.HumanoidStateType.Jumping then
break
end
if os.clock() - fallT >= 0.16 and math.abs(hrp.AssemblyLinearVelocity.Y) < 1.5 then
break
end
task.wait(0.04)
end
_, hum, hrp = getChar()
unstickAnchor(hum, hrp, true)
end)
state._dismountActive = false
if not ok then
 local _, hErr, rErr = getChar()
unstickAnchor(hErr, rErr, true)
end
return not isFlyingNow()
end
if not wantActive then
return dismountAll()
end
 local inCave = isInCaveNow()
if not state.autoFlight or isInTrialOrBreakthrough() then
return false
end
if inCave and not state.autoCaveFlight then
return false
end
 local fid = getFlightSkillId(inCave)
if not fid then
return false
end
if isFlyingNow() then
 local activeAttr = "Skill_" .. fid .. "_Active"
if lp:GetAttribute(activeAttr) == true then
return true
end
dismountAll()
end
 local _, hum, hrp = getChar()
if not hrp or not hum then
return false
end
 local wallEx = buildNavExcludes()
if not hasFlightClearance(hrp.Position, wallEx, inCave) then
return false
end
 local canHopAir = hum.FloorMaterial ~= Enum.Material.Air
and hum:GetStateEnabled(Enum.HumanoidStateType.Jumping)
and (not inCave or rayCeiling(hrp.Position, 8.8, wallEx) == nil)
if canHopAir then
hum.Jump = true
task.spawn(function()
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
task.wait(0.05)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
end)
 local jt = os.clock()
while hum.FloorMaterial ~= Enum.Material.Air and os.clock() - jt < 0.28 do
task.wait(0.02)
end
if fid == "SwordFlight" then
if hum.FloorMaterial == Enum.Material.Air then
 local apexWait = (not inCave or rayCeiling(hrp.Position, 11, wallEx) == nil) and 0.11 or 0.05
task.wait(apexWait)
end
if not hasFlightClearance(hrp.Position, wallEx, inCave) or hum.FloorMaterial ~= Enum.Material.Air then
return false
end
end
elseif fid == "SwordFlight" and hum.FloorMaterial ~= Enum.Material.Air then
return false
end
pcall(function() R.RequestSkill:FireServer(fid, "Toggle") end)
 local t = os.clock()
while not isFlyingNow() and os.clock() - t < 1.35 do
if fid == "SwordFlight" and hum and hum.Parent and hum.FloorMaterial ~= Enum.Material.Air and hum:GetStateEnabled(Enum.HumanoidStateType.Jumping) then
hum.Jump = true
end
task.wait(0.04)
end
if not isFlyingNow() then
 local _, h2, r2 = getChar()
unstickAnchor(h2, r2)
end
return isFlyingNow()
end
local function castCollidable(origin, vec, baseExclude, radius)
if vec.Magnitude < 0.05 then return nil end
 local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.IgnoreWater = true
 local ex = baseExclude and {table.unpack(baseExclude)} or {}
 local nativeHit = nil
for _ = 1, 6 do
rp.FilterDescendantsInstances = ex
 local hit = radius and workspace:Spherecast(origin, radius, vec, rp) or workspace:Raycast(origin, vec, rp)
if not hit then break end
 local nm = hit.Instance.Name
if hit.Instance.CanCollide and nm ~= "LocalWaterRunningSupport" and nm ~= "LocalAirWalkSupport" then
nativeHit = hit
break
end
table.insert(ex, hit.Instance)
end
 local noQHit = raycastCaveNoQ(origin, vec, baseExclude, radius)
if noQHit and (not nativeHit or noQHit.Distance < nativeHit.Distance) then
return noQHit
end
return nativeHit
end
rayCollidable = function(origin, vec, baseExclude)
return castCollidable(origin, vec, baseExclude, nil)
end
local function sphereCollidable(origin, vec, radius, baseExclude)
return castCollidable(origin, vec, baseExclude, radius or 1.35)
end
local function rayFloor(origin, depth, baseExclude)
 local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.IgnoreWater = false
 local ex = baseExclude and {table.unpack(baseExclude)} or {}
 local nativeHit = nil
for _ = 1, 6 do
rp.FilterDescendantsInstances = ex
 local hit = workspace:Raycast(origin, Vector3.new(0, depth, 0), rp)
if not hit then break end
 local nm = hit.Instance.Name
if nm ~= "LocalWaterRunningSupport" and nm ~= "LocalAirWalkSupport"
and (hit.Material == Enum.Material.Water or hit.Instance.CanCollide) then
nativeHit = hit
break
end
table.insert(ex, hit.Instance)
end
 local noQHit = raycastCaveNoQ(origin, Vector3.new(0, depth, 0), baseExclude, nil)
if noQHit and (not nativeHit or noQHit.Distance < nativeHit.Distance) then
return noQHit
end
return nativeHit
end
local function isGroundInstance(inst)
if not inst then return false end
 local full = inst:GetFullName():lower()
for _, k in ipairs({"ground", "paving", "terrain", "floor", "grass", "rock", "cliff", "hill", "path", "road", "island"}) do
if full:find(k, 1, true) then return true end
end
return false
end
local function rescueIfUnderground(refPos)
 local c, hum, hrp = getChar()
if not c or not hum or not hrp or hum.Health <= 0 then return false end
if isInCaveNow() or isInsideSectHall(hrp.Position) or isInTrialOrBreakthrough() or isFlyingNow() then
return false
end
if hrp.Anchored or lp:GetAttribute("CurrentTrainingStation") ~= nil or lp:GetAttribute("TrainingType") == "RootAwakening" then
return false
end
 local pos = hrp.Position
 local _, groundEx = buildNavExcludes()
 local upHit = rayCollidable(pos + Vector3.new(0, 1.5, 0), Vector3.new(0, 180, 0), groundEx)
if not upHit then return false end
if refPos ~= nil and refPos.Y < upHit.Position.Y - 2.0 then
return false
end
 local flHere = rayFloor(pos + Vector3.new(0, 2, 0), -12, groundEx)
if refPos == nil and flHere and flHere.Material == Enum.Material.Water and (upHit.Position.Y - pos.Y) >= 8 then
return false
end
 local skyHit = rayFloor(Vector3.new(pos.X, upHit.Position.Y + 120, pos.Z), -145, groundEx)
if not skyHit or skyHit.Position.Y <= pos.Y + 2.5 then return false end
if rayCeiling(skyHit.Position + Vector3.new(0, 2, 0), 120, groundEx) ~= nil then return false end
 local groundTrap = isGroundInstance(upHit.Instance) or isGroundInstance(skyHit.Instance)
or (refPos ~= nil and refPos.Y >= skyHit.Position.Y - 6 and (upHit.Position.Y - pos.Y) <= 65)
if not groundTrap then return false end
 local saved = {}
for _, d in ipairs(c:GetDescendants()) do
if d:IsA("BasePart") then
saved[d] = d.CanCollide
d.CanCollide = false
end
end
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.CFrame = CFrame.new(pos.X, skyHit.Position.Y + 3.6, pos.Z)
task.wait(0.06)
for part, orig in pairs(saved) do
if part and part.Parent then pcall(function() part.CanCollide = orig end) end
end
hrp.AssemblyLinearVelocity = Vector3.zero
pcall(function()
hum:ChangeState(Enum.HumanoidStateType.Landed)
hum:MoveTo(hrp.Position)
end)
return true
end
local function isInWaterForDash(hum, hrp, groundEx)
if not hum or not hrp then return true end
if hum:GetState() == Enum.HumanoidStateType.Swimming or hum.FloorMaterial == Enum.Material.Water then
return true
end
if lp:GetAttribute("InWater") == true or lp:GetAttribute("IsSwimming") == true then
return true
end
if hrp.Position.Y <= SEA_Y + 4.5 or hum.FloorMaterial == Enum.Material.Air then
 local fl = rayFloor(hrp.Position + Vector3.new(0, 2, 0), -12, groundEx)
if fl and fl.Material == Enum.Material.Water and (hrp.Position.Y - fl.Position.Y) <= 5.5 then
return true
end
end
return false
end
local function getDangerMobs(ignoredMob)
 local now = os.clock()
 local cached = state._dangerCache
if cached and cached.ignored == ignoredMob and now - cached.at < 0.25 then
return cached.list
end
 local _, myHum = getChar()
 local myHp = myHum and myHum.MaxHealth or 100000
 local am = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("MobSpawns") and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")
 local list = {}
if am then
for _, m in ipairs(am:GetChildren()) do
if m ~= ignoredMob then
 local mh = m:FindFirstChildOfClass("Humanoid")
 local mr = m:FindFirstChild("HumanoidRootPart")
if mh and mh.Health > 0 and mr then
 local rank = tostring(m:GetAttribute("MobRank") or "")
 local ratio = mh.MaxHealth / math.max(1, myHp)
if (rank == "SuperBoss" and ratio > 1.8) or ratio > 3.5 then
 local inC = m:GetAttribute("MobInCombat") == true
 local isSup = rank == "SuperBoss"
table.insert(list, {
mob = m,
pos = mr.Position,
rank = rank,
ratio = ratio,
inCombat = inC,
avoidRad = isSup and (inC and 235 or 195) or (inC and 140 or 115),
criticalRad = isSup and (inC and 175 or 130) or 75,
})
end
end
end
end
end
state._dangerCache = {at = now, ignored = ignoredMob, list = list}
return list
end
local function isTrappedInGeometry(pos, _wallExclude, char)
 local c = char or lp.Character
if not pos or not c then return false end
 local ov = OverlapParams.new()
ov.FilterType = Enum.RaycastFilterType.Exclude
 local ex = {c}
 local ms = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("MobSpawns")
if ms then table.insert(ex, ms) end
ov.FilterDescendantsInstances = ex
 local probePos = pos + Vector3.new(0, 0.6, 0)
for _, p in ipairs(workspace:GetPartBoundsInRadius(probePos, 0.95, ov)) do
if p.CanCollide and p.Name ~= "Terrain" and p.Name ~= "LocalWaterRunningSupport" and p.Name ~= "LocalAirWalkSupport" then
 local topY = p.Position.Y + p.Size.Y * 0.5
 local isGnd = isGroundInstance(p)
if (not isGnd and topY > pos.Y - 1.15)
or (isGnd and topY > pos.Y + 0.5 and (math.max(p.Size.X, p.Size.Y, p.Size.Z) <= 20 or rayCollidable(pos + Vector3.new(0, 1.5, 0), Vector3.new(0, 3.5, 0), ex) ~= nil)) then
return true
end
end
end
if isCavePos(pos) then
 local buckets = getCaveNoQGrid()
 local arr = buckets and buckets[math.floor(pos.X / CAVE_NOQ_CELL) * 65536 + math.floor(pos.Z / CAVE_NOQ_CELL)]
if arr then
for _, entry in ipairs(arr) do
 local p = entry.part
if p.Parent and p.CanCollide and (p.Position.Y + entry.hs.Y) > pos.Y - 1.15 then
 local loc = entry.cf:PointToObjectSpace(probePos)
 local margin = entry.isShell and -0.8 or 0.85
if math.abs(loc.X) <= entry.hs.X + margin and math.abs(loc.Y) <= entry.hs.Y + margin and math.abs(loc.Z) <= entry.hs.Z + margin then
return true
end
end
end
end
end
return false
end
local function findEscapePoint(pos, goalPos, wallExclude, groundExclude, inCave, wantAir, char)
 local bestPt, bestScore = nil, -math.huge
 local goalFlat = goalPos and Vector3.new(goalPos.X - pos.X, 0, goalPos.Z - pos.Z)
 local goalDir = (goalFlat and goalFlat.Magnitude > 0.5) and goalFlat.Unit or Vector3.new(1, 0, 0)
 local yOffs = wantAir and {0, 12, 24, -8} or (inCave and {0, 6, -4} or {0, 8, -4})
 local cardDirs = {Vector3.new(5.5, 0, 0), Vector3.new(-5.5, 0, 0), Vector3.new(0, 0, 5.5), Vector3.new(0, 0, -5.5)}
for _, rad in ipairs({10, 18, 30}) do
for deg = 0, 315, 45 do
 local r = math.rad(deg)
 local dir = Vector3.new(math.cos(r), 0, math.sin(r))
for _, dy in ipairs(yOffs) do
 local cand = pos + dir * rad + Vector3.new(0, dy, 0)
 local testPt = cand
 local valid = true
if not wantAir then
 local fl = rayFloor(cand + Vector3.new(0, 6, 0), -24, groundExclude)
if not fl or (inCave and fl.Position.Y < 475) then
valid = false
else
testPt = Vector3.new(cand.X, fl.Position.Y + 3, cand.Z)
end
end
if valid and not isTrappedInGeometry(testPt, wallExclude, char) then
 local openSides = 0
for _, cd in ipairs(cardDirs) do
if not rayCollidable(testPt + Vector3.new(0, 0.6, 0), cd, wallExclude) then
openSides += 1
end
end
if openSides >= 2 then
 local losClear = not rayCollidable(testPt + Vector3.new(0, 0.6, 0), dir * 4, wallExclude)
 local sc = openSides * 15 + (losClear and 18 or 0) + dir:Dot(goalDir) * 14 - rad * 0.45 - math.abs(dy) * 0.35
if sc > bestScore then
bestScore = sc
bestPt = testPt
end
end
end
end
end
if bestPt and bestScore >= 40 then break end
end
if not bestPt and not inCave then
 local upHit = rayCollidable(pos + Vector3.new(0, 1.5, 0), Vector3.new(0, 180, 0), wallExclude)
 local skyHit = upHit and rayFloor(Vector3.new(pos.X, upHit.Position.Y + 120, pos.Z), -145, groundExclude) or nil
if skyHit and skyHit.Position.Y > pos.Y + 2 then
bestPt = Vector3.new(pos.X, skyHit.Position.Y + 3.6, pos.Z)
else
bestPt = pos + Vector3.new(0, 16, 0)
end
end
return bestPt
end
local function scanBestDirection(cur, dest, wallExclude, groundExclude, prefSide, inCave, prevDir, isFly, skipIdleDanger)
 local flatGoal = Vector3.new(dest.X - cur.X, 0, dest.Z - cur.Z)
 local flatDist = flatGoal.Magnitude
if flatDist < 0.05 then
return Vector3.new(0, 0, -1), 0, true, false, 16, 16, false
end
 local goalDir = flatGoal.Unit
 local scanDist = inCave
and (isFly and math.min(34, math.max(12, flatDist)) or math.min(22, math.max(8, flatDist)))
or math.min(isFly and 48 or 24, math.max(8, flatDist))
 local probeRadius = isFly and 1.4 or 1.15
 local waterReady = lp:GetAttribute("Skill_WaterRunning_Active") == true
 local ceilHere = rayCeiling(cur, 18, wallExclude)
 local ceilRoom = ceilHere and (ceilHere.Position.Y - cur.Y) or 99
 local surfCeil = (not inCave) and rayCeiling(cur + Vector3.new(0, 1.0, 0), 32, wallExclude) or nil
 local effCeilRoom = surfCeil and (surfCeil.Position.Y - cur.Y) or ceilRoom
 local floorProbeTop = math.min(inCave and 5.0 or 12.0, math.max(1.5, effCeilRoom - 1.2))
 local scanDangers = getDangerMobs(nil)
 local ignoreIdleDanger = skipIdleDanger or isInsideSectHall(cur) or isInsideSectHall(dest)
 local flatGoalVec = Vector3.new(dest.X - cur.X, 0, dest.Z - cur.Z)
 local scanGoalDir = flatGoalVec.Magnitude > 0.5 and flatGoalVec.Unit or Vector3.new(1, 0, 0)
 local nRays = #SCAN_ANGLES
 local rays = table.create(nRays)
 local directClear = true
 local directLowCurb = false
 local fwdClr0 = scanDist
 local canFlyOver = false
 local slideDir = nil
for i, ang in ipairs(SCAN_ANGLES) do
 local rad = math.rad(ang)
 local c, s = math.cos(rad), math.sin(rad)
 local candDir = Vector3.new(goalDir.X * c - goalDir.Z * s, 0, goalDir.X * s + goalDir.Z * c)
 local bodyHit = sphereCollidable(cur + Vector3.new(0, isFly and 2.5 or 2.9, 0), candDir * scanDist, probeRadius, wallExclude)
 local clr = bodyHit and bodyHit.Distance or scanDist
 local overOpen = false
if not isFly then
 local kneeHit = rayCollidable(cur + Vector3.new(0, 1.35, 0), candDir * scanDist, wallExclude)
if ang == 0 then
directLowCurb = (kneeHit ~= nil and (not bodyHit or kneeHit.Distance + 2.0 < bodyHit.Distance))
end
if kneeHit and kneeHit.Distance < clr then
 local stepRoom = bodyHit and (bodyHit.Distance - kneeHit.Distance) or (scanDist - kneeHit.Distance)
if stepRoom < 3.5 then
clr = kneeHit.Distance
end
end
end
if clr < scanDist - 0.5 and ceilRoom >= (isFly and 9.5 or 7.2) then
 local overDist = math.min(scanDist, clr + 14)
 local overHit = sphereCollidable(cur + Vector3.new(0, isFly and 6.5 or 5.2, 0), candDir * overDist, 1.05, wallExclude)
if not overHit then
overOpen = true
end
end
if ang == 0 then
fwdClr0 = clr
directClear = (clr >= scanDist - 0.5)
canFlyOver = (clr < scanDist - 0.5) and overOpen
if bodyHit then
 local nFlat = Vector3.new(bodyHit.Normal.X, 0, bodyHit.Normal.Z)
if nFlat.Magnitude > 0.1 then
 local nu = nFlat.Unit
 local tang = goalDir - nu * goalDir:Dot(nu)
if tang.Magnitude > 0.12 then
slideDir = tang.Unit
end
end
end
end
 local probeDist = math.min(10, math.max(3.5, clr - 1))
 local aheadFloor = rayFloor(cur + candDir * probeDist + Vector3.new(0, floorProbeTop, 0), inCave and -80 or -90, groundExclude)
 local floorPenalty = 0
if inCave then
if not aheadFloor or aheadFloor.Position.Y < 475 then
floorPenalty = -280
elseif not isFly and (isCrawlZonePos(cur + candDir * 5, dest)
or isCrawlZonePos(Vector3.new(cur.X + candDir.X * probeDist, aheadFloor.Position.Y + 3, cur.Z + candDir.Z * probeDist), dest)) then
floorPenalty = -280
end
elseif aheadFloor and aheadFloor.Material == Enum.Material.Water and not waterReady and not isFly and cur.Y > SEA_Y + 4 then
floorPenalty = -25
end
rays[i] = {
ang = ang,
dir = candDir,
clr = clr,
eff = overOpen and math.max(clr, math.min(scanDist, clr + 10)) or clr,
floorPenalty = floorPenalty,
}
end
 local bestScore = -math.huge
 local bestDir = goalDir
 local bestAngle = 0
 local bestClearance = 0
 local maxFwdClr = 0
for i = 1, nRays do
 local r = rays[i]
if math.abs(r.ang) <= 88 and r.floorPenalty >= 0 and r.eff > maxFwdClr then
maxFwdClr = r.eff
end
end
 local blockReverse = maxFwdClr >= (isFly and 7.0 or 5.5)
for i = 1, nRays do
 local r = rays[i]
 local left = (i > 1 and rays[i - 1].floorPenalty >= 0) and rays[i - 1].eff or r.eff * 0.45
 local right = (i < nRays and rays[i + 1].floorPenalty >= 0) and rays[i + 1].eff or r.eff * 0.45
 local smoothClr = 0.52 * r.eff + 0.24 * left + 0.24 * right
 local alignScore = r.dir:Dot(goalDir) * 28
 local gDot = r.dir:Dot(scanGoalDir)
 local backPen = 0
if gDot < 0 then
if blockReverse then
backPen = (gDot < -0.35) and -90 or -45
elseif gDot < -0.92 then
backPen = -12
end
end
 local dangerPen = 0
if scanDangers and #scanDangers > 0 then
 local candPos = cur + r.dir * 20
for _, dg in ipairs(scanDangers) do
if (dest - dg.pos).Magnitude > 55 and not (ignoreIdleDanger and not dg.inCombat) then
 local dNow = Vector2.new(cur.X - dg.pos.X, cur.Z - dg.pos.Z).Magnitude
 local dNext = Vector2.new(candPos.X - dg.pos.X, candPos.Z - dg.pos.Z).Magnitude
if dNext < dg.avoidRad then
dangerPen += math.max(0, (dg.avoidRad - dNext) * 0.45) + (dNext < dNow and 14 or -6)
end
end
end
end
 local slideBonus = (slideDir and r.dir:Dot(slideDir) > 0) and (r.dir:Dot(slideDir) * 14) or 0
 local momBonus = prevDir and (r.dir:Dot(prevDir) * ((blockReverse and gDot < 0) and 3 or 12)) or 0
 local hugBonus = (prefSide ~= 0 and (r.ang * prefSide > 0)) and 10 or 0
 local straightBonus = (r.ang == 0 and r.clr >= scanDist - 0.5 and smoothClr >= scanDist * 0.72) and 10 or 0
 local clrTerm = (r.eff / scanDist) * 44 + (smoothClr / scanDist) * 40
 local nearWallPen = (r.clr < 4.5) and (-75 + r.clr * 8) or 0
 local score = clrTerm + nearWallPen + alignScore + slideBonus + momBonus + hugBonus + straightBonus + r.floorPenalty + backPen - dangerPen
if score > bestScore then
bestScore = score
bestDir = r.dir
bestAngle = r.ang
bestClearance = r.clr
end
end
return bestDir, bestAngle, directClear, directLowCurb, bestClearance, fwdClr0, canFlyOver
end
local GRID_DIRS = {{1,0}, {-1,0}, {0,1}, {0,-1}, {1,1}, {1,-1}, {-1,1}, {-1,-1}}
local function computeGridPath(startPos, destPos, wallExclude, groundExclude, inCave, allowFlyHop)
wallExclude = wallExclude or {}
groundExclude = groundExclude or {}
 local flat = Vector3.new(destPos.X - startPos.X, 0, destPos.Z - startPos.Z)
 local totalDist = flat.Magnitude
if totalDist < 16 then return nil end
 local gridFlatDist = Vector2.new(destPos.X - startPos.X, destPos.Z - startPos.Z).Magnitude
 local STEP = inCave and 8 or (gridFlatDist <= 240 and 8 or 16)
 local gridDangers = getDangerMobs(nil)
 local maxSpan = inCave and 360 or 340
 local localGoal = totalDist > maxSpan and (startPos + flat.Unit * (maxSpan - 30)) or destPos
 local gxTarget = math.floor((localGoal.X - startPos.X) / STEP + 0.5)
 local gzTarget = math.floor((localGoal.Z - startPos.Z) / STEP + 0.5)
 local function key(gx, gz) return gx * 2001 + gz end
 local function hCost(gx, gz)
 local dx, dz = (gx - gxTarget) * STEP, (gz - gzTarget) * STEP
return math.sqrt(dx * dx + dz * dz)
end
 local open = {{gx = 0, gz = 0, x = startPos.X, y = startPos.Y, z = startPos.Z, h = 99, g = 0, f = hCost(0, 0) * 1.18}}
 local gScore = {[key(0, 0)] = 0}
 local cameFrom = {}
 local posMap = {[key(0, 0)] = startPos}
 local cellCache = {}
 local closed = {}
 local expanded = 0
 local maxExpand = inCave and 540 or 480
 local bestGoalKey = nil
 local closestKey, closestDist = key(0, 0), totalDist
while #open > 0 and expanded < maxExpand do
 local bestIdx = 1
for i = 2, #open do
if open[i].f < open[bestIdx].f then bestIdx = i end
end
 local cur = table.remove(open, bestIdx)
 local ck = key(cur.gx, cur.gz)
if not closed[ck] then
closed[ck] = true
expanded = expanded + 1
 local dToGoal = Vector2.new(cur.x - localGoal.X, cur.z - localGoal.Z).Magnitude
if dToGoal < closestDist then
closestDist = dToGoal
closestKey = ck
end
if dToGoal <= STEP * 1.45 then
bestGoalKey = ck
break
end
for _, d in ipairs(GRID_DIRS) do
 local ngx, ngz = cur.gx + d[1], cur.gz + d[2]
 local nk = key(ngx, ngz)
if not closed[nk] then
 local nx = startPos.X + ngx * STEP
 local nz = startPos.Z + ngz * STEP
 local cell = cellCache[nk]
if cell == nil then
 local gEx = groundExclude or wallExclude
 local pTop
 local ch = rayCeiling(Vector3.new(nx, cur.y + 1.0, nz), inCave and 38 or 110, inCave and wallExclude or gEx)
if inCave then
pTop = ch and math.min(cur.y + 18, ch.Position.Y - 1.2) or (cur.y + 18)
elseif ch then
pTop = math.min(cur.y + 10, ch.Position.Y - 1.2)
else
pTop = math.abs(cur.y - destPos.Y) <= 12 and (math.max(cur.y, destPos.Y) + 8) or math.max(cur.y + 34, destPos.Y + 28)
end
 local fl = rayFloor(Vector3.new(nx, pTop, nz), inCave and -85 or -180, groundExclude)
if inCave then
if fl and fl.Position.Y >= 475 then
 local inCrawl = isCrawlZonePos(Vector3.new(nx, fl.Position.Y + 3, nz), destPos, 18)
if inCrawl then
cell = false
else
 local ceilAt = rayCeiling(Vector3.new(nx, fl.Position.Y + 1.5, nz), 28, wallExclude)
 local hh = ceilAt and (ceilAt.Position.Y - fl.Position.Y) or 99
cell = (hh >= 5.0) and {y = fl.Position.Y, h = hh} or false
end
else
cell = false
end
else
 local blockedByDanger = false
if gridDangers and #gridDangers > 0 and Vector2.new(nx - destPos.X, nz - destPos.Z).Magnitude > 42 then
for _, dg in ipairs(gridDangers) do
if dg.rank == "SuperBoss" and Vector2.new(nx - dg.pos.X, nz - dg.pos.Z).Magnitude < math.min(105, dg.criticalRad * 0.78) then
blockedByDanger = true
break
end
end
end
if blockedByDanger then
cell = false
else
 local nY = fl and (fl.Material == Enum.Material.Water and (SEA_Y + 3) or fl.Position.Y) or SEA_Y
 local ceilAt = rayCeiling(Vector3.new(nx, nY + 1.5, nz), 110, gEx)
 local hh = ceilAt and (ceilAt.Position.Y - nY) or 99
cell = (hh >= 4.8) and {y = nY, h = hh} or false
end
end
cellCache[nk] = cell
end
if cell then
 local rise = cell.y - cur.y
 local maxRise = allowFlyHop and 30 or 24
if rise <= maxRise then
 local fromP = Vector3.new(cur.x, cur.y + 3.0, cur.z)
 local toP = Vector3.new(nx, cell.y + 3.2, nz)
 local blocked = sphereCollidable(fromP, toP - fromP, 1.05, wallExclude)
 local wpPos = Vector3.new(nx, cell.y + 3.5, nz)
 local flyOverPen = 0
if blocked and allowFlyHop and cell.h >= 12 and (cur.h or 99) >= 12 then
 local hopY = math.max(cur.y, cell.y) + 7.2
if not sphereCollidable(Vector3.new(cur.x, hopY, cur.z), Vector3.new(nx - cur.x, 0, nz - cur.z), 1.05, wallExclude) then
blocked = nil
wpPos = Vector3.new(nx, hopY, nz)
flyOverPen = 5
end
end
if not blocked then
 local stepLen = (d[1] ~= 0 and d[2] ~= 0) and (STEP * 1.414) or STEP
 local slopePen = rise > 14 and (rise * 2.2) or math.max(0, rise) * 0.35
 local tightPen = (inCave and cell.h < 10) and 6 or 0
 local ng = cur.g + stepLen + slopePen + tightPen + flyOverPen
if not gScore[nk] or ng < gScore[nk] then
gScore[nk] = ng
cameFrom[nk] = ck
posMap[nk] = wpPos
table.insert(open, {gx = ngx, gz = ngz, x = nx, y = cell.y, z = nz, h = cell.h, g = ng, f = ng + hCost(ngx, ngz) * 1.18})
end
end
end
end
end
end
end
end
 local endKey = bestGoalKey or ((closestDist < totalDist * 0.72) and closestKey or nil)
if not endKey then return nil end
 local rev = {}
 local k = endKey
while k and cameFrom[k] do
table.insert(rev, posMap[k])
k = cameFrom[k]
end
if #rev == 0 then return nil end
 local rawWps = {}
for i = #rev, 1, -1 do
table.insert(rawWps, rev[i])
end
if bestGoalKey then
table.insert(rawWps, localGoal)
end
if #rawWps <= 2 then return rawWps end
 local smoothed = {rawWps[1]}
 local idx = 1
while idx < #rawWps do
 local a = rawWps[idx]
 local picked = idx + 1
for probe = #rawWps, idx + 2, -1 do
 local b = rawWps[probe]
 local span = (b - a).Magnitude
if span <= (inCave and 96 or 160) and (not inCave or math.abs(b.Y - a.Y) <= 14) then
if not sphereCollidable(a, b - a, 1.05, wallExclude) then
if not inCave then
picked = probe
break
end
 local mid = (a + b) * 0.5
 local mfl = rayFloor(mid + Vector3.new(0, 6, 0), -80, groundExclude)
if mfl and mfl.Position.Y >= 475 then
picked = probe
break
end
end
end
end
table.insert(smoothed, rawWps[picked])
idx = picked
end
return smoothed
end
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
}
