-- Tale of Cultivation: FULL-AUTO MAX-SPEED EDITION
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
    autoUpgrade = true, -- Aptitude, Roots, Meridians, Titles, Bloodlines, Rewards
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

-- Map-calibrated travel (SEA_LEVEL = 36): Real-time Scan & Avoid (13-ray fan + ground probe) + Climb + Optional Noclip Fallback
local SEA_Y = 36
local WORLD_CENTER = Vector3.new(-475, 0, -15)
local MAX_SURFACE_RADIUS = 5950 -- stay safely inside WorldBoundsConfig (CLOUD_INNER=6050, WARN=7300, JUDGE=8000)
local CAVE_ORIGIN = Vector3.new(-24000, 600, 0)
local CAVE_ENTRANCE_POS = Vector3.new(-329.15, 38.5, -166.5) -- Map.Props.Other.CaveArch.z2.Cube.CavePrompt
local CAVE_GALLERY_POS = Vector3.new(-23522, 595, 58) -- Howling Gallery past Fox Crawl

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
        -- Hold training=true across brief ~0.25s Idle gaps between 1.8s station ticks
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
    -- Prefer hover Flight everywhere (including caves: fast lift, no STARTUP_LAND freeze); fall back to SwordFlight if Flight is unowned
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
        -- Allow steering out when skimming/overlapping an OBB corner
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
        -- Wrong skill active (e.g. SwordFlight active while Flight is owned): swap cleanly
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
                -- Skip SwordFlight STARTUP_LAND ground anchor when jump could not enter mid-air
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
    -- String-pull raw grid points into smooth long straight legs down corridor centers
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

local GROTTO_NODES = {
    arch        = Vector3.new(-24090, 606, -2),
    altar       = Vector3.new(-23992, 602, 12),
    entE        = Vector3.new(-23964, 601, 12),
    galW        = Vector3.new(-23824, 601, 12),
    galM        = Vector3.new(-23796, 600, 40),
    galE        = Vector3.new(-23698, 599, 54),
    galEnd      = Vector3.new(-23572, 594, 68),
    den         = Vector3.new(-23460, 594, 124),
    denExit     = Vector3.new(-23404, 590, 180),
    ramp1       = Vector3.new(-23390, 576, 250),
    ramp2       = Vector3.new(-23376, 558, 320),
    coilsN      = Vector3.new(-23362, 552, 376),
    coilsM      = Vector3.new(-23348, 552, 432),
    coilsS      = Vector3.new(-23446, 552, 530),
    lakeGate    = Vector3.new(-23544, 542, 586),
    lakeEntry   = Vector3.new(-23600, 537, 628),
    lakeE       = Vector3.new(-23628, 536, 642),
    lakeCenter  = Vector3.new(-23754, 536, 648),
    lakeW       = Vector3.new(-23880, 528, 656),
    lakeSW      = Vector3.new(-23908, 528, 684),
    hallApp     = Vector3.new(-23936, 537, 698),
    hallEntry   = Vector3.new(-24062, 527, 712),
    stillBreath = Vector3.new(-24104, 524, 698),
    hallCenter  = Vector3.new(-24146, 524, 656),
    hallWest    = Vector3.new(-24230, 524, 684),
    hallNW      = Vector3.new(-24230, 524, 656),
    abyssRamp   = Vector3.new(-24300, 522, 586),
    abyssTurn   = Vector3.new(-24370, 516, 474),
    abyssSlope  = Vector3.new(-24384, 514, 432),
    abyssMid    = Vector3.new(-24398, 514, 320),
    abyss       = Vector3.new(-24398, 508, 194),
    abyssSouth  = Vector3.new(-24440, 514, 110),
    abyssYanluo = Vector3.new(-24468, 514, 54),
    veiledE     = Vector3.new(-23646, 541, 563),
    veiled1     = Vector3.new(-23716, 542, 523),
    veiled2     = Vector3.new(-23796, 541, 523),
    veiled      = Vector3.new(-23866, 539, 513),
    veiled4     = Vector3.new(-23926, 537, 563),
    veiledW     = Vector3.new(-23976, 532, 623),
    veiledExit  = Vector3.new(-24006, 529, 673),
    hollowEntry = Vector3.new(-24356, 522, 726),
    hollowMid   = Vector3.new(-24440, 520, 824),
    hollow      = Vector3.new(-24524, 517, 894),
    hollowW     = Vector3.new(-24622, 517, 964),
    coffin      = Vector3.new(-24720, 512, 1062),
    coffinS     = Vector3.new(-24776, 511, 1132),
    puppetEntry = Vector3.new(-24776, 506, 1258),
    puppet      = Vector3.new(-24790, 506, 1272),
}

local GROTTO_EDGES = {}
do
    local function addChain(list, closed)
        for i = 1, #list - 1 do
            local a, b = list[i], list[i + 1]
            GROTTO_EDGES[a] = GROTTO_EDGES[a] or {}
            GROTTO_EDGES[b] = GROTTO_EDGES[b] or {}
            table.insert(GROTTO_EDGES[a], b)
            table.insert(GROTTO_EDGES[b], a)
        end
        if closed and #list >= 2 then
            local a, b = list[1], list[2]
            -- no-op; caller supplies explicit links
        end
    end
    addChain({"arch", "altar", "entE", "galW", "galM", "galE", "galEnd", "den", "denExit", "ramp1", "ramp2", "coilsN", "coilsM", "coilsS", "lakeGate", "lakeEntry", "lakeE", "lakeCenter", "lakeW", "lakeSW", "hallApp", "hallEntry", "stillBreath", "hallCenter", "hallNW", "abyssRamp", "abyssTurn", "abyssSlope", "abyssMid", "abyss", "abyssSouth", "abyssYanluo"})
    addChain({"stillBreath", "hallWest", "hallNW"})
    addChain({"hallWest", "hollowEntry", "hollowMid", "hollow", "hollowW", "coffin", "coffinS", "puppetEntry", "puppet"})
    addChain({"lakeGate", "veiledE", "veiled1", "veiled2", "veiled", "veiled4", "veiledW", "veiledExit", "hallEntry"})
    addChain({"veiledExit", "hallApp"})
end

local function isCaveLegClear(a, b, wallExclude, groundExclude, isFly)
    local ab = b - a
    local len = ab.Magnitude
    if len <= 0.5 then return true end
    if len > (isFly and 170 or 140) or math.abs(b.Y - a.Y) > (isFly and 26 or 14) then
        return false
    end
    local probeY = isFly and 4.5 or 2.8
    if sphereCollidable(a + Vector3.new(0, probeY, 0), ab, isFly and 1.35 or 1.05, wallExclude) then
        return false
    end
    local gEx = groundExclude or wallExclude
    local steps = math.clamp(math.ceil(len / (isFly and 24 or 10)), 2, isFly and 8 or 16)
    for i = 1, steps - 1 do
        local p = a + ab * (i / steps)
        local fl = rayFloor(p + Vector3.new(0, 14, 0), -46, gEx)
        if not fl or fl.Position.Y < 480 then return false end
        if not isFly and isCrawlZonePos(Vector3.new(p.X, fl.Position.Y + 3, p.Z), b) then return false end
        if isFly then
            local cl = rayCeiling(Vector3.new(p.X, fl.Position.Y + 2.0, p.Z), 60, wallExclude)
            if cl and (cl.Position.Y - fl.Position.Y) < 6.8 then return false end
        end
    end
    return true
end

local function nearestGrottoNode(pos, wallExclude)
    local bestId, bestCost = nil, math.huge
    for id, np in pairs(GROTTO_NODES) do
        local dy = math.abs(np.Y - pos.Y)
        local d = (np - pos).Magnitude + (dy > 20 and dy * 12 or 0)
        if wallExclude and d <= 220 then
            local off = Vector3.new(0, 3.5, 0)
            if rayCollidable(pos + off, (np + off) - (pos + off), wallExclude) then
                d = d + 160
            end
        end
        if d < bestCost then
            bestCost = d
            bestId = id
        end
    end
    return bestId
end

local function computeCaveWaypoints(startPos, destPos, wallExclude, groundExclude, isFly)
    if not wallExclude or not groundExclude then
        wallExclude, groundExclude = buildNavExcludes()
    end
    local flat = destPos - startPos
    if flat.Magnitude <= 170 and isCaveLegClear(startPos, destPos, wallExclude, groundExclude, isFly ~= false) then
        return {destPos}
    end
    if flat.Magnitude < 55 and math.abs(destPos.Y - startPos.Y) <= 14 then
        return nil
    end
    local sId = nearestGrottoNode(startPos, wallExclude)
    local gId = nearestGrottoNode(destPos, wallExclude)
    if not sId or not gId or sId == gId then
        return nil
    end

    local dist = {[sId] = 0}
    local prev = {}
    local unvisited = {}
    for id in pairs(GROTTO_NODES) do unvisited[id] = true end

    while next(unvisited) do
        local u, uDist = nil, math.huge
        for id in pairs(unvisited) do
            local d = dist[id] or math.huge
            if d < uDist then
                uDist = d
                u = id
            end
        end
        if not u or u == gId or uDist >= math.huge then break end
        unvisited[u] = nil
        for _, v in ipairs(GROTTO_EDGES[u] or {}) do
            if unvisited[v] then
                local alt = uDist + (GROTTO_NODES[u] - GROTTO_NODES[v]).Magnitude
                if alt < (dist[v] or math.huge) then
                    dist[v] = alt
                    prev[v] = u
                end
            end
        end
    end

    if not prev[gId] then return nil end
    local rev = {}
    local curId = gId
    while curId do
        table.insert(rev, GROTTO_NODES[curId])
        curId = prev[curId]
    end
    local wps = {}
    for i = #rev, 1, -1 do
        table.insert(wps, rev[i])
    end
    local entrySkip = 1
    for probe = math.min(#wps, 4), 2, -1 do
        if isCaveLegClear(startPos, wps[probe], wallExclude, groundExclude, isFly ~= false) then
            entrySkip = probe
            break
        end
    end
    for _ = 1, entrySkip - 1 do
        table.remove(wps, 1)
    end
    if #wps >= 1 and (wps[#wps] - destPos).Magnitude < 18 then
        table.remove(wps, #wps)
    end
    table.insert(wps, destPos)
    if #wps <= 2 then return wps end
    local pulled = {wps[1]}
    local idx = 1
    while idx < #wps do
        local pick = idx + 1
        for probe = math.min(#wps, idx + 5), idx + 2, -1 do
            if isCaveLegClear(wps[idx], wps[probe], wallExclude, groundExclude, isFly ~= false) then
                pick = probe
                break
            end
        end
        table.insert(pulled, wps[pick])
        idx = pick
    end
    return pulled
end

local function getRouteFilePath()
    if isfolder and pcall(function() return isfolder("dex-explorer/bridge-files") end) and isfolder("dex-explorer/bridge-files") then
        return "dex-explorer/bridge-files/toc_routes.json"
    end
    if isfile and pcall(function() return isfile("dex-explorer/bridge-files/toc_auto_quest.lua") end) and isfile("dex-explorer/bridge-files/toc_auto_quest.lua") then
        return "dex-explorer/bridge-files/toc_routes.json"
    end
    return "toc_routes.json"
end

local function ensureRouteGraph()
    local g = state.routeGraph
    if type(g) ~= "table" or type(g.nodes) ~= "table" then
        g = { nextId = 1, nodes = {}, edges = {}, caveVer = 2 }
        if isfile and readfile then
            local path = getRouteFilePath()
            if isfile(path) then
                local okR, raw = pcall(readfile, path)
                if okR and type(raw) == "string" and #raw > 2 then
                    local okD, dec = pcall(function() return HttpService:JSONDecode(raw) end)
                    if okD and type(dec) == "table" and type(dec.nodes) == "table" and type(dec.edges) == "table" then
                        g.nextId = tonumber(dec.nextId) or 1
                        g.caveVer = tonumber(dec.caveVer) or 1
                        for k, n in pairs(dec.nodes) do
                            g.nodes[tostring(k)] = n
                        end
                        for k, eMap in pairs(dec.edges) do
                            g.edges[tostring(k)] = eMap
                        end
                    end
                end
            end
        end
        state.routeGraph = g
    end
    if g.caveVer ~= 2 then
        g.caveVer = 2
        local drop = {}
        for k, n in pairs(g.nodes) do
            if type(n) == "table" and n.cave == true then
                drop[k] = true
                g.nodes[k] = nil
                if g.edges then g.edges[k] = nil end
            end
        end
        if type(g.edges) == "table" then
            for _, eMap in pairs(g.edges) do
                if type(eMap) == "table" then
                    for id in pairs(drop) do eMap[id] = nil end
                end
            end
        end
        if writefile then
            local okE, encoded = pcall(function() return HttpService:JSONEncode(g) end)
            if okE and encoded then pcall(writefile, getRouteFilePath(), encoded) end
        end
    end
    return g
end

local function saveRouteGraph(force)
    local now = os.clock()
    if not force and now - (state.routeLastSave or 0) < 6 then return end
    local g = state.routeGraph
    if not g or not writefile then return end
    state.routeLastSave = now
    -- Cap stored nodes cleanly at 420 by dropping oldest low-hit nodes
    local count = 0
    for _ in pairs(g.nodes) do count += 1 end
    if count > 420 then
        local arr = {}
        for id, n in pairs(g.nodes) do
            table.insert(arr, {id = id, hits = n.hits or 1})
        end
        table.sort(arr, function(a, b) return a.hits < b.hits end)
        for i = 1, count - 380 do
            local deadId = arr[i].id
            g.nodes[deadId] = nil
            g.edges[deadId] = nil
            for _, eMap in pairs(g.edges) do
                eMap[deadId] = nil
            end
        end
    end
    local okE, encoded = pcall(function() return HttpService:JSONEncode(g) end)
    if okE and encoded then
        pcall(writefile, getRouteFilePath(), encoded)
    end
end

local function findNearestGraphNode(pos, inCave, maxDist)
    local g = ensureRouteGraph()
    local bestId, bestNode, bestCost = nil, nil, math.huge
    local maxDy = inCave and 24 or 55
    for id, n in pairs(g.nodes) do
        if (n.cave == true) == (inCave == true) then
            local dy = math.abs(n.y - pos.Y)
            if dy <= maxDy then
                local np = Vector3.new(n.x, n.y, n.z)
                local d = (np - pos).Magnitude
                if d <= maxDist and d < bestCost then
                    bestCost = d
                    bestId = id
                    bestNode = n
                end
            end
        end
    end
    return bestId, bestNode, bestCost
end

local function addGraphNode(pos, inCave)
    local g = ensureRouteGraph()
    local mergeR = inCave and 16 or 24
    local existId, existNode = findNearestGraphNode(pos, inCave, mergeR)
    if existId and existNode then
        existNode.hits = (existNode.hits or 1) + 1
        return existId, existNode
    end
    local id = tostring(g.nextId)
    g.nextId = g.nextId + 1
    local node = { x = math.floor(pos.X * 10 + 0.5) / 10, y = math.floor(pos.Y * 10 + 0.5) / 10, z = math.floor(pos.Z * 10 + 0.5) / 10, cave = inCave == true, hits = 1 }
    g.nodes[id] = node
    return id, node
end

local function linkGraphNodes(idA, idB, dist)
    if not idA or not idB or idA == idB then return end
    local g = ensureRouteGraph()
    g.edges[idA] = g.edges[idA] or {}
    g.edges[idB] = g.edges[idB] or {}
    local eA = g.edges[idA][idB]
    if eA then
        eA.cost = math.min(eA.cost or dist, dist)
        eA.fails = 0
    else
        g.edges[idA][idB] = { cost = math.floor(dist * 10 + 0.5) / 10, fails = 0 }
    end
    local eB = g.edges[idB][idA]
    if eB then
        eB.cost = math.min(eB.cost or dist, dist)
        eB.fails = 0
    else
        g.edges[idB][idA] = { cost = math.floor(dist * 10 + 0.5) / 10, fails = 0 }
    end
end

local function penalizeRouteEdge(idA, idB)
    if not idA or not idB or not state.routeGraph then return end
    local g = state.routeGraph
    for _, pair in ipairs({{idA, idB}, {idB, idA}}) do
        local eMap = g.edges[pair[1]]
        local e = eMap and eMap[pair[2]]
        if e then
            e.fails = (e.fails or 0) + 1
            if e.fails >= 2 then
                eMap[pair[2]] = nil
            end
        end
    end
    saveRouteGraph(false)
end

local function isRouteSegmentClear(a, b, wallExclude, groundExclude, inCave)
    local ab = b - a
    local len = ab.Magnitude
    if len <= 0.5 then return true end
    local maxLen = inCave and 240 or 260
    if len > maxLen then return false end
    local maxDy = inCave and 14 or 16
    if math.abs(b.Y - a.Y) > maxDy then return false end
    if rayCollidable(a + Vector3.new(0, 2.0, 0), ab, wallExclude)
        or rayCollidable(a + Vector3.new(0, 4.2, 0), ab, wallExclude) then
        return false
    end
    local gEx = groundExclude or wallExclude
    local samples = math.clamp(math.ceil(len / (inCave and 9 or 14)), 2, inCave and 28 or 12)
    local prevY = a.Y - 3
    for i = 1, samples - 1 do
        local t = i / samples
        local p = a + ab * t
        local rayTop = p.Y + (inCave and 4.5 or 6.5)
        local rayDepth = inCave and -24 or -26
        local fl = rayFloor(Vector3.new(p.X, rayTop, p.Z), rayDepth, gEx)
        if not fl then
            return false
        end
        if inCave and (fl.Position.Y < 480 or isCrawlZonePos(Vector3.new(p.X, fl.Position.Y + 3, p.Z), b)) then
            return false
        end
        if not inCave and fl.Position.Y <= SEA_Y + 0.5 and a.Y > SEA_Y + 3 and b.Y > SEA_Y + 3 then
            return false
        end
        if math.abs(fl.Position.Y - prevY) > (inCave and 9 or 11) then
            return false
        end
        prevY = fl.Position.Y
    end
    return true
end

local function computeLearnedWaypoints(startPos, destPos, inCave, wallExclude, groundExclude)
    if not state.autoRouteMemory then return nil, nil end
    if (destPos - startPos).Magnitude < 45 then return nil, nil end
    local g = ensureRouteGraph()
    local searchR = inCave and 115 or 130
    local maxDy = inCave and 24 or 55
    local dist, prev, open, goalCost = {}, {}, {}, {}
    local hasStart, hasGoal = false, false

    for id, n in pairs(g.nodes) do
        if (n.cave == true) == (inCave == true) then
            local v = Vector3.new(n.x, n.y, n.z)
            if math.abs(n.y - startPos.Y) <= maxDy then
                local ds = (v - startPos).Magnitude
                if ds <= searchR and (ds <= 16 or not rayCollidable(startPos + Vector3.new(0, 2, 0), v - startPos, wallExclude)) then
                    dist[id] = ds * 0.5
                    open[id] = true
                    hasStart = true
                end
            end
            if math.abs(n.y - destPos.Y) <= maxDy then
                local de = (v - destPos).Magnitude
                if de <= searchR and (de <= 16 or not rayCollidable(destPos + Vector3.new(0, 2, 0), v - destPos, wallExclude)) then
                    goalCost[id] = de * 0.5
                    hasGoal = true
                end
            end
        end
    end
    if not hasStart or not hasGoal then return nil, nil end

    local bestGoal, bestScore = nil, math.huge
    while next(open) do
        local u, uDist = nil, math.huge
        for id in pairs(open) do
            local d = dist[id] or math.huge
            if d < uDist then uDist = d; u = id end
        end
        if not u or uDist >= math.huge or uDist >= bestScore then break end
        open[u] = nil
        if goalCost[u] then
            local sc = uDist + goalCost[u]
            if sc < bestScore then
                bestScore = sc
                bestGoal = u
            end
        end
        for v, edge in pairs(g.edges[u] or {}) do
            if g.nodes[v] and (edge.fails or 0) < 2 then
                local alt = uDist + (edge.cost or 1)
                if alt < (dist[v] or math.huge) then
                    dist[v] = alt
                    prev[v] = u
                    open[v] = true
                end
            end
        end
    end
    if not bestGoal then return nil, nil end

    local revIds = {}
    local cur = bestGoal
    while cur do
        table.insert(revIds, cur)
        cur = prev[cur]
    end
    if #revIds < 1 then return nil, nil end
    local wps, nodeIds = {}, {}
    for i = #revIds, 1, -1 do
        local nid = revIds[i]
        local n = g.nodes[nid]
        table.insert(wps, Vector3.new(n.x, n.y, n.z))
        table.insert(nodeIds, nid)
    end
    -- Skip directly to the furthest line-of-sight entry waypoint from startPos
    local entrySkip = 1
    for probe = math.min(#wps, 8), 2, -1 do
        if isRouteSegmentClear(startPos, wps[probe], wallExclude, groundExclude, inCave) then
            entrySkip = probe
            break
        end
    end
    for _ = 1, entrySkip - 1 do
        table.remove(wps, 1)
        table.remove(nodeIds, 1)
    end
    -- Skip late trailing waypoints if an earlier waypoint has clear line of sight straight to destPos
    for probe = math.max(1, #wps - 7), #wps do
        if isRouteSegmentClear(wps[probe], destPos, wallExclude, groundExclude, inCave) then
            while #wps > probe do
                table.remove(wps, #wps)
                table.remove(nodeIds, #nodeIds)
            end
            break
        end
    end
    if #wps >= 1 and (wps[#wps] - destPos).Magnitude < 16 then
        table.remove(wps, #wps)
        table.remove(nodeIds, #nodeIds)
    end
    table.insert(wps, destPos)

    -- String-pull consecutive waypoints and persist newly discovered direct shortcuts
    local pulledWps, pulledIds = {}, {}
    local idx = 1
    local graphUpdated = false
    while idx <= #wps do
        table.insert(pulledWps, wps[idx])
        table.insert(pulledIds, nodeIds[idx])
        if idx == #wps then break end
        local nextIdx = idx + 1
        for probe = math.min(#wps, idx + 8), idx + 2, -1 do
            if isRouteSegmentClear(wps[idx], wps[probe], wallExclude, groundExclude, inCave) then
                nextIdx = probe
                if nodeIds[idx] and nodeIds[probe] then
                    linkGraphNodes(nodeIds[idx], nodeIds[probe], (wps[probe] - wps[idx]).Magnitude)
                    graphUpdated = true
                end
                break
            end
        end
        idx = nextIdx
    end
    if graphUpdated then
        saveRouteGraph(false)
    end
    return pulledWps, pulledIds
end

local function recordLearnedRoute(pts, inCave, wallExclude, groundExclude)
    if not state.autoRouteMemory or #pts < 2 then return end
    local simp = {pts[1]}
    local anchor = 1
    local maxSeg = inCave and 240 or 260
    while anchor < #pts do
        local nextIdx = anchor + 1
        local a = pts[anchor]
        local lim = math.min(#pts, anchor + 18)
        for probe = lim, anchor + 2, -1 do
            local b = pts[probe]
            if (b - a).Magnitude <= maxSeg and isRouteSegmentClear(a, b, wallExclude, groundExclude, inCave) then
                nextIdx = probe
                break
            end
        end
        table.insert(simp, pts[nextIdx])
        anchor = nextIdx
    end
    local g = ensureRouteGraph()
    local added = {}
    local prevId, prevPos = nil, nil
    for _, pt in ipairs(simp) do
        local id, node = addGraphNode(pt, inCave)
        local nVec = Vector3.new(node.x, node.y, node.z)
        table.insert(added, {id = id, pos = nVec})
        if prevId and prevId ~= id and (nVec - prevPos).Magnitude <= maxSeg
            and isRouteSegmentClear(prevPos, nVec, wallExclude, groundExclude, inCave) then
            linkGraphNodes(prevId, id, (nVec - prevPos).Magnitude)
        end
        prevId = id
        prevPos = nVec
    end
    -- Cross-link nearby existing nodes in the same zone so intersecting trips form direct shortcuts
    local maxCross = inCave and 140 or 165
    local crossBudget = 60
    for _, item in ipairs(added) do
        if crossBudget <= 0 then break end
        local existingEdges = g.edges[item.id]
        for otherId, otherNode in pairs(g.nodes) do
            if crossBudget <= 0 then break end
            if otherId ~= item.id and (otherNode.cave == true) == (inCave == true)
                and (not existingEdges or not existingEdges[otherId]) then
                local oVec = Vector3.new(otherNode.x, otherNode.y, otherNode.z)
                local d = (oVec - item.pos).Magnitude
                if d >= 10 and d <= maxCross and isRouteSegmentClear(item.pos, oVec, wallExclude, groundExclude, inCave) then
                    linkGraphNodes(item.id, otherId, d)
                    crossBudget = crossBudget - 1
                end
            end
        end
    end
    saveRouteGraph(true)
end

local function shortcutRouteGraph(inCave, wallExclude, groundExclude, maxChecks)
    local g = ensureRouteGraph()
    local ids = {}
    for id, n in pairs(g.nodes) do
        if inCave == nil or (n.cave == true) == (inCave == true) then
            table.insert(ids, id)
        end
    end
    local maxCross = inCave and 150 or 175
    local budget = maxChecks or 450
    local linked = 0
    for i = 1, #ids do
        if budget <= 0 then break end
        local idA = ids[i]
        local nA = g.nodes[idA]
        if nA then
            local vA = Vector3.new(nA.x, nA.y, nA.z)
            local eA = g.edges[idA]
            for j = i + 1, #ids do
                if budget <= 0 then break end
                local idB = ids[j]
                local nB = g.nodes[idB]
                if nB and (nB.cave == true) == (nA.cave == true) and (not eA or not eA[idB]) then
                    local vB = Vector3.new(nB.x, nB.y, nB.z)
                    local d = (vB - vA).Magnitude
                    if d >= 10 and d <= maxCross then
                        budget = budget - 1
                        if isRouteSegmentClear(vA, vB, wallExclude, groundExclude, nA.cave == true) then
                            linkGraphNodes(idA, idB, d)
                            linked = linked + 1
                        end
                    end
                end
            end
        end
    end
    if linked > 0 then
        saveRouteGraph(true)
    end
    return linked
end

local function isFlightSegmentClear(a, b, wallExclude, groundExclude, inCave)
    local ab = b - a
    local len = ab.Magnitude
    if len <= 0.5 then return true end
    local maxLen = inCave and 180 or 320
    if len > maxLen then return false end
    if inCave and math.abs(b.Y - a.Y) > 32 then return false end
    local gEx = groundExclude or wallExclude
    if not inCave then
        return rayCollidable(a + Vector3.new(0, 5, 0), ab, wallExclude) == nil
    end
    local samples = math.clamp(math.ceil(len / 30), 2, 7)
    local minClearHeight = 999
    for i = 0, samples do
        local p = a + ab * (i / samples)
        local fl = rayFloor(p + Vector3.new(0, 16, 0), -90, gEx)
        if not fl or fl.Position.Y < 475 then
            return false
        end
        local fy = fl.Position.Y
        local cl = rayCeiling(Vector3.new(p.X, fy + 2.0, p.Z), 95, wallExclude)
        if cl then
            local h = cl.Position.Y - fy
            if h < 6.8 then return false end
            if h < minClearHeight then minClearHeight = h end
        end
    end
    local offY = math.min(5.0, math.max(2.6, minClearHeight * 0.45))
    if sphereCollidable(a + Vector3.new(0, offY, 0), ab, 1.1, wallExclude) then
        if minClearHeight < 12 or sphereCollidable(a + Vector3.new(0, math.min(8.5, minClearHeight - 3.2), 0), ab, 1.1, wallExclude) then
            return false
        end
    end
    return true
end

local function handleFlightLandOrDismount(cur, root, hm, landDest, isFinalLeg, inCave, groundExclude, flyCtx, now, finalFlatDist, horizSpd, toFinal)
    local wantFid = getFlightSkillId(inCave)
    local dismountOnly = (inCave and not state.autoCaveFlight)
        or (not inCave and not state.autoFlight)
        or (wantFid ~= nil and lp:GetAttribute("Skill_" .. wantFid .. "_Active") ~= true)
        or isInTrialOrBreakthrough()
    if dismountOnly then
        clearFlightAttrs()
        flyCtx.landingMode = false
        hm:MoveTo(cur)
        if not flyCtx.dismountPending and now - flyCtx.lastFlightToggle > 0.85 then
            flyCtx.lastFlightToggle = now
            flyCtx.dismountPending = true
            task.spawn(function()
                pcall(function() ensureFlight(false) end)
                flyCtx.dismountPending = false
            end)
        end
        return true, nil
    end

    local rushing = state.rushMountUntil and now < state.rushMountUntil
    local enterRadius = inCave and 14 or (rushing and 24 or 30)
    local exitRadius = inCave and 32 or (rushing and 65 or 85)
    local canStartLand = (isFinalLeg or not inCave) and finalFlatDist <= enterRadius
    if canStartLand and not inCave and cur.Y < landDest.Y - 10 then
        local roofBlock = rayCeiling(cur, math.min(90, (landDest.Y - cur.Y) + 4), groundExclude)
        if roofBlock then
            canStartLand = false
        end
    end
    if flyCtx.landingMode then
        if finalFlatDist > exitRadius then
            flyCtx.landingMode = false
            flyCtx.hoverDescendSince = 0
            flyCtx.landingStallSince = 0
            flyCtx.landingMinY = nil
        elseif not inCave and cur.Y < landDest.Y - 12 then
            local roofBlock = rayCeiling(cur, math.min(90, (landDest.Y - cur.Y) + 4), groundExclude)
            if roofBlock then
                flyCtx.landingMode = false
                flyCtx.hoverDescendSince = 0
                flyCtx.landingStallSince = 0
                flyCtx.landingMinY = nil
            end
        end
    elseif canStartLand then
        flyCtx.landingMode = true
    end
    if not flyCtx.landingMode then
        return false, nil
    end

    lp:SetAttribute("FlightBoostHeld", nil)
    lp:SetAttribute("FlightUpHeld", nil)
    setFlightBKey(false)
    local vFlat = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z)
    local toDir = finalFlatDist > 0.2 and toFinal.Unit or Vector3.zero
    local fwdVel = vFlat:Dot(toDir)
    local maxClosing = math.clamp(finalFlatDist * 2.0, 20, 75)
    if finalFlatDist > 11 and horizSpd < maxClosing and fwdVel < maxClosing * 0.85 then
        setFlightWKey(true)
        hm:MoveTo(Vector3.new(landDest.X, cur.Y, landDest.Z))
    elseif finalFlatDist > 5.5 and horizSpd < 28 then
        setFlightWKey(false)
        hm:MoveTo(Vector3.new(landDest.X, cur.Y, landDest.Z))
    else
        setFlightWKey(false)
        hm:MoveTo(cur)
    end

    local hoverTol = inCave and 5.5 or 14
    local below = rayFloor(cur + Vector3.new(0, 2, 0), -18, groundExclude)
    local floorUnder = below and below.Position.Y or nil
    local needDismount = (cur.Y <= landDest.Y + hoverTol) and (horizSpd <= 75 or finalFlatDist <= 10)
    if cur.Y > landDest.Y + hoverTol then
        if flyCtx.hoverDescendSince == 0 then flyCtx.hoverDescendSince = now end
        lp:SetAttribute("FlightDownHeld", true)
        -- Track actual vertical position drop rather than constraint velocity, since LinearVelocity stays non-zero against blocked foliage/colliders.
        if not flyCtx.landingMinY or cur.Y <= flyCtx.landingMinY - 2.0 then
            flyCtx.landingMinY = cur.Y
            flyCtx.landingStallSince = now
        end
        local closeToGround = not inCave and floorUnder ~= nil and (
            cur.Y <= floorUnder + 9.5 and (floorUnder > landDest.Y + 6 or cur.Y <= landDest.Y + 22)
        )
        local nearHeightStalled = (cur.Y <= landDest.Y + 28) and (now - flyCtx.hoverDescendSince > 2.0)
        local vertStalled = flyCtx.landingStallSince > 0 and (now - flyCtx.landingStallSince > (horizSpd > 75 and 1.10 or (inCave and 0.70 or 0.85)))
        local hardTimeout = (now - flyCtx.hoverDescendSince) > (inCave and 2.5 or 4.8)
        if closeToGround or nearHeightStalled or vertStalled or hardTimeout then
            needDismount = true
        end
    else
        flyCtx.landingStallSince = 0
        flyCtx.landingMinY = nil
        lp:SetAttribute("FlightDownHeld", nil)
    end
    if needDismount and not flyCtx.dismountPending and now - flyCtx.lastFlightToggle > 0.85 then
        clearFlightAttrs()
        flyCtx.lastFlightToggle = now
        flyCtx.dismountPending = true
        task.spawn(function()
            pcall(function() ensureFlight(false) end)
            flyCtx.dismountPending = false
        end)
    end
    return true, (finalFlatDist > 8 and toDir or nil)
end

local function evalFlightVertical(cur, rawDir, probeAhead, activeTarget, landDest, finalFlatDist, inCave, wallHit, wallExclude, groundExclude, flyCtx, now)
    local floorHere, floorAhead, floorMid, safeFloor, cruiseY = SEA_Y, SEA_Y, SEA_Y, SEA_Y, cur.Y
    local headroom, maxSafeY = 999, 9999
    if inCave then
        local chHit = rayCeiling(cur, 110, wallExclude)
        local cmHit = rayCeiling(cur + rawDir * (probeAhead * 0.48), 110, wallExclude)
        local caHit = rayCeiling(cur + rawDir * probeAhead, 110, wallExclude)
        local chY = chHit and chHit.Position.Y or nil
        local cmY = cmHit and cmHit.Position.Y or nil
        local caY = caHit and caHit.Position.Y or nil
        local topHere = chY and math.min(cur.Y + 5, chY - 1.2) or (cur.Y + 5)
        local topMid = cmY and math.min(cur.Y + 8, cmY - 1.2) or (cur.Y + 8)
        local topAhead = caY and math.min(cur.Y + 10, caY - 1.2) or (cur.Y + 10)
        local gHere = rayFloor(Vector3.new(cur.X, topHere, cur.Z), -160, groundExclude)
        local gMid = rayFloor(Vector3.new(cur.X + rawDir.X * (probeAhead * 0.48), topMid, cur.Z + rawDir.Z * (probeAhead * 0.48)), -160, groundExclude)
        local gAhead = rayFloor(Vector3.new(cur.X + rawDir.X * probeAhead, topAhead, cur.Z + rawDir.Z * probeAhead), -160, groundExclude)
        floorHere = (gHere and gHere.Position.Y >= 475) and gHere.Position.Y or activeTarget.Y
        floorMid = (gMid and gMid.Position.Y >= 475) and gMid.Position.Y or floorHere
        floorAhead = (gAhead and gAhead.Position.Y >= 475) and gAhead.Position.Y or floorMid
        safeFloor = math.max(floorHere, floorMid, floorAhead)
        local ceilMin = math.min(chY or 999, cmY or 999, caY or 999)
        local headroomHere = (chY or 999) - floorHere
        headroom = ceilMin - safeFloor
        if headroomHere < 5.8 then
            if flyCtx.lowHeadroomSince == 0 then flyCtx.lowHeadroomSince = now end
            if now - flyCtx.lowHeadroomSince > 0.65 and not flyCtx.dismountPending and now - flyCtx.lastFlightToggle > 0.85 then
                clearFlightAttrs()
                flyCtx.lastFlightToggle = now
                flyCtx.dismountPending = true
                task.spawn(function()
                    pcall(function() ensureFlight(false) end)
                    flyCtx.dismountPending = false
                end)
                return floorHere, safeFloor, floorMid, floorAhead, headroom, maxSafeY, cur.Y, true
            end
        else
            flyCtx.lowHeadroomSince = 0
        end
        local minSafeY = safeFloor + (headroom >= 14 and 4.8 or 3.6)
        local ceilCap = (ceilMin < 999) and (ceilMin - 4.0) or (safeFloor + 18)
        maxSafeY = math.min(ceilCap, safeFloor + 14)
        local desiredY = (headroom < 14)
            and (safeFloor + math.max(3.8, headroom * 0.44))
            or math.clamp(math.max(safeFloor + 6.2, activeTarget.Y + 3.5), safeFloor + 4.8, math.min(ceilCap, safeFloor + 11.5))
        if wallHit and (ceilMin - cur.Y) > 8.5 and (wallHit.Distance or 99) < 22 then
            desiredY = math.max(desiredY, cur.Y + 4.0)
        end
        cruiseY = math.clamp(desiredY, minSafeY, math.max(minSafeY, maxSafeY))
    else
        flyCtx.lowHeadroomSince = 0
        local surfCeilHere = rayCeiling(cur + Vector3.new(0, 1.0, 0), 110, groundExclude)
        local surfCeilMid = rayCeiling(cur + Vector3.new(rawDir.X * (probeAhead * 0.5), 1.0, rawDir.Z * (probeAhead * 0.5)), 110, groundExclude)
        local surfCeilAhead = rayCeiling(cur + Vector3.new(rawDir.X * math.min(probeAhead, 18), 1.0, rawDir.Z * math.min(probeAhead, 18)), 110, groundExclude)
        local surfCeilMin = 9999
        for _, ch in ipairs({surfCeilHere, surfCeilMid, surfCeilAhead}) do
            if ch and ch.Position.Y < surfCeilMin then
                surfCeilMin = ch.Position.Y
            end
        end
        local underCeiling = (surfCeilHere ~= nil) or (surfCeilMid ~= nil and surfCeilAhead ~= nil and (surfCeilMin - cur.Y) < 32)
        local topProbeY = underCeiling and math.min(cur.Y + 24, surfCeilMin - 1.2) or math.max(cur.Y + 260, landDest.Y + 220)
        local probeSpan = underCeiling and -140 or -520
        local gAhead = rayFloor(Vector3.new(cur.X + rawDir.X * probeAhead, topProbeY, cur.Z + rawDir.Z * probeAhead), probeSpan, groundExclude)
        local gMid = rayFloor(Vector3.new(cur.X + rawDir.X * (probeAhead * 0.5), topProbeY, cur.Z + rawDir.Z * (probeAhead * 0.5)), probeSpan, groundExclude)
        local gHere = rayFloor(Vector3.new(cur.X, topProbeY, cur.Z), probeSpan, groundExclude)
        floorAhead = gAhead and gAhead.Position.Y or SEA_Y
        floorMid = gMid and gMid.Position.Y or SEA_Y
        floorHere = gHere and gHere.Position.Y or SEA_Y
        safeFloor = math.max(floorAhead, floorMid, floorHere, SEA_Y)
        if underCeiling and surfCeilMin < 9999 then
            headroom = surfCeilMin - cur.Y
            maxSafeY = surfCeilMin - 4.0
            local minHover = (surfCeilMin - floorHere >= 11.5) and (floorHere + 7.2) or (floorHere + 5.6)
            local capMax = math.max(minHover, maxSafeY)
            local desiredSurfY = (finalFlatDist > 95) and math.min(maxSafeY, math.max(cur.Y, floorHere + 14)) or math.min(landDest.Y + 8, maxSafeY)
            cruiseY = math.clamp(math.max(minHover, desiredSurfY), minHover, capMax)
        else
            if surfCeilMin < 9999 then
                headroom = math.min(headroom, surfCeilMin - cur.Y)
                maxSafeY = math.min(maxSafeY, surfCeilMin - 4.0)
            end
            local rushing = state.rushMountUntil and now < state.rushMountUntil
            local approachBand = rushing and 145 or 135
            local highCruise = math.max(landDest.Y + 90, safeFloor + 65, 380)
            for _, dg in ipairs(getDangerMobs(nil)) do
                if dg.rank == "SuperBoss" then
                    local dCur = Vector2.new(cur.X - dg.pos.X, cur.Z - dg.pos.Z).Magnitude
                    local midX, midZ = (cur.X + landDest.X) * 0.5, (cur.Z + landDest.Z) * 0.5
                    local dMid = Vector2.new(midX - dg.pos.X, midZ - dg.pos.Z).Magnitude
                    if dCur < dg.avoidRad or dMid < dg.avoidRad then
                        highCruise = math.max(highCruise, dg.pos.Y + 195)
                    end
                end
            end
            if surfCeilMin < 9999 then
                highCruise = math.min(highCruise, maxSafeY)
            end
            if finalFlatDist > approachBand then
                cruiseY = highCruise
            else
                local lowStart = rushing and 16 or 20
                local t = math.clamp((finalFlatDist - lowStart) / math.max(1, approachBand - lowStart), 0, 1)
                local lowTarget = math.max(landDest.Y + 5.5, floorHere + 5.5, SEA_Y + 5)
                cruiseY = lowTarget + math.max(0, highCruise - lowTarget) * (t ^ 1.25)
                if surfCeilMin < 9999 then
                    cruiseY = math.min(cruiseY, maxSafeY)
                end
            end
        end
    end
    flyCtx.lastHeadroom = headroom
    return floorHere, safeFloor, floorMid, floorAhead, headroom, maxSafeY, cruiseY, false
end

local function stepFlightControl(cur, root, hm, activeTarget, landDest, isFinalLeg, inCave, wallExclude, groundExclude, flyCtx)
    local now = os.clock()
    local toFinal = Vector3.new(landDest.X - cur.X, 0, landDest.Z - cur.Z)
    local finalFlatDist = toFinal.Magnitude
    local horizSpd = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
    local handled, earlyAim = handleFlightLandOrDismount(cur, root, hm, landDest, isFinalLeg, inCave, groundExclude, flyCtx, now, finalFlatDist, horizSpd, toFinal)
    if handled then return earlyAim end

    flyCtx.hoverDescendSince = 0
    local toActive = Vector3.new(activeTarget.X - cur.X, 0, activeTarget.Z - cur.Z)
    local activeFlatDist = toActive.Magnitude
    local rawDir = activeFlatDist > 0.05 and toActive.Unit or Vector3.new(0, 0, -1)
    local probeAhead = inCave and math.min(34, math.max(10, activeFlatDist * 0.85)) or math.min(48, math.max(12, activeFlatDist * 0.65))
    local wallHit = sphereCollidable(cur + Vector3.new(0, inCave and 2.5 or 3.5, 0), rawDir * probeAhead, inCave and 1.35 or 1.55, wallExclude)

    local floorHere, safeFloor, floorMid, floorAhead, headroom, maxSafeY, cruiseY, ceilAborted = evalFlightVertical(
        cur, rawDir, probeAhead, activeTarget, landDest, finalFlatDist, inCave, wallHit, wallExclude, groundExclude, flyCtx, now
    )
    if ceilAborted then return nil end

    local flyDir = rawDir
    local pauseForward = false
    local canFlyOver = false
    if wallHit or (activeFlatDist > (inCave and 12 or 10) and (now - (flyCtx.lastScanT or 0) >= 0.10)) or headroom < 24 then
        if inCave and (wallHit or now - (flyCtx.lastScanT or 0) >= 0.10) then
            flyCtx.lastScanT = now
            local scanDir, scanAng, _, _, scanClr, fwdClr, overOk = scanBestDirection(cur, activeTarget, wallExclude, groundExclude, flyCtx.prefSide, true, flyCtx.prevDir, true)
            flyCtx.lastScanDir = scanDir
            flyCtx.lastScanAng = scanAng
            flyCtx.lastScanClr = scanClr
            flyCtx.lastFwdClr = fwdClr
            flyCtx.lastOverOk = overOk
        elseif not inCave then
            flyCtx.lastScanT = now
            local scanDir, scanAng, _, _, scanClr, fwdClr, overOk = scanBestDirection(cur, activeTarget, wallExclude, groundExclude, flyCtx.prefSide, false, flyCtx.prevDir, true)
            flyCtx.lastScanDir = scanDir
            flyCtx.lastScanAng = scanAng
            flyCtx.lastScanClr = scanClr
            flyCtx.lastFwdClr = fwdClr
            flyCtx.lastOverOk = overOk
        end
        local scanDir = flyCtx.lastScanDir or rawDir
        local scanAng = flyCtx.lastScanAng or 0
        local scanClr = flyCtx.lastScanClr or probeAhead
        local fwdClr = flyCtx.lastFwdClr or probeAhead
        canFlyOver = flyCtx.lastOverOk == true
        if inCave then
            if canFlyOver and headroom >= 11 then
                cruiseY = math.min(maxSafeY, math.max(cruiseY, cur.Y + 6.0))
                flyDir = scanDir
            elseif scanClr >= 12 then
                flyDir = scanDir
                if flyCtx.prefSide == 0 and math.abs(scanAng) >= 12 then
                    flyCtx.prefSide = (scanAng > 0) and 1 or -1
                end
            elseif fwdClr < 9 and scanClr < 9 and (maxSafeY - cur.Y) >= 4.0 then
                pauseForward = true
            else
                flyDir = scanDir
            end
        else
            local underRoof = headroom < 26 or maxSafeY < cur.Y + 12
            if wallHit and (wallHit.Distance or 99) < 26 then
                if scanClr >= (underRoof and 12 or 22) and math.abs(scanAng) <= (underRoof and 140 or 92) then
                    flyDir = scanDir
                elseif underRoof then
                    flyDir = scanDir
                else
                    pauseForward = true
                end
            else
                flyDir = scanDir
            end
        end
        if not wallHit then
            flyCtx.clearSteps = (flyCtx.clearSteps or 0) + 1
            if flyCtx.clearSteps > 8 then flyCtx.prefSide = 0 end
        else
            flyCtx.clearSteps = 0
        end
    elseif inCave and flyCtx.lastScanDir and (now - (flyCtx.lastScanT or 0) < 0.14) and activeFlatDist > 12 then
        flyDir = flyCtx.lastScanDir
        canFlyOver = flyCtx.lastOverOk == true
    elseif inCave then
        flyCtx.clearSteps = (flyCtx.clearSteps or 0) + 1
        if flyCtx.clearSteps > 8 then flyCtx.prefSide = 0 end
    end
    flyCtx.prevDir = flyDir

    local errY = cruiseY - cur.Y
    -- Guard Flight auto-land (< ~5.5 stud floorDist when FlightDownHeld is set while not boosting)
    local usingFlight = (lp:GetAttribute("Skill_Flight_Active") == true)
    local canSafeDescend = (not usingFlight) or (inCave and (cur.Y - math.max(floorHere, floorMid, floorAhead)) >= 8.2 or (not inCave and (cur.Y - floorHere) >= 6.8))
    local canRiseSurf = headroom >= 9.5 and cur.Y < maxSafeY - 3.5
    local nearLanding = (not inCave) and isFinalLeg and finalFlatDist <= 42
    local climbingOver = (not inCave) and canRiseSurf and (
        (now < flyCtx.forceClimbUntil)
        or (wallHit ~= nil and pauseForward)
        or ((not nearLanding) and finalFlatDist > 54 and cur.Y < math.min(cruiseY - 10, safeFloor + 28) and math.max(floorAhead, floorMid) > cur.Y - 4)
    )
    local blockUpNearLand = nearLanding and wallHit == nil and cur.Y > math.max(floorHere + 5.5, landDest.Y + 5.5)
    if inCave and cur.Y > maxSafeY - 0.5 then
        lp:SetAttribute("FlightUpHeld", nil)
        lp:SetAttribute("FlightDownHeld", canSafeDescend and true or nil)
    elseif (not blockUpNearLand) and (climbingOver or (inCave and (pauseForward or canFlyOver)) or errY > 2.3) and (not inCave or cur.Y < maxSafeY - 1.1) then
        lp:SetAttribute("FlightUpHeld", true)
        lp:SetAttribute("FlightDownHeld", nil)
    elseif errY < -2.3 and canSafeDescend then
        lp:SetAttribute("FlightUpHeld", nil)
        lp:SetAttribute("FlightDownHeld", true)
    else
        lp:SetAttribute("FlightUpHeld", nil)
        lp:SetAttribute("FlightDownHeld", nil)
    end

    if pauseForward then
        lp:SetAttribute("FlightBoostHeld", nil)
        if horizSpd > 22 then
            setFlightBKey(true)
        else
            setFlightBKey(false)
        end
        setFlightWKey(false)
        hm:MoveTo(cur)
        return nil
    end
    setFlightBKey(false)

    local alignDot = flyDir:Dot(rawDir)
    local wantBoost = false
    if lp:GetAttribute("DangerNoBoost") ~= true and not wallHit and alignDot >= 0.88 and not state.evadingDanger and not flyCtx.landingMode then
        if inCave then
            wantBoost = (activeFlatDist > 26) and (finalFlatDist > 32) and (headroom >= 9.5) and ((flyCtx.lastFwdClr or 34) >= 24) and (math.abs(flyCtx.lastScanAng or 0) <= 22)
        else
            wantBoost = (finalFlatDist > 300) and (cur.Y >= safeFloor + 18) and (horizSpd < 220 or finalFlatDist > 450)
        end
    end
    lp:SetAttribute("FlightBoostHeld", wantBoost and true or nil)
    if wantBoost and lp:GetAttribute("IsFlightBoosting") == true then
        setFlightWKey(false)
    elseif nearLanding and horizSpd > math.clamp(finalFlatDist * 2.2, 32, 95) then
        setFlightWKey(false)
    else
        setFlightWKey(true)
    end
    local steerLen = math.min(35, math.max(10, activeFlatDist))
    hm:MoveTo(Vector3.new(cur.X + flyDir.X * steerLen, cur.Y, cur.Z + flyDir.Z * steerLen))
    local pitchY = math.clamp(errY / math.max(activeFlatDist, 10), -0.45, 0.45)
    return Vector3.new(flyDir.X, pitchY, flyDir.Z).Unit
end

local function maybeAutoCaveFlightFloatingSword()
    if not state.running or not state.autoQuest or not state.autoCaveFlight or state.autoCaveFlightSword == false then return end
    if state.evadingDanger or state.bossRecovery or isInTrialOrBreakthrough() then return end
    local now = os.clock()
    if state.rushMountUntil ~= nil then return end
    if lp:GetAttribute("CurrentTrainingStation") ~= nil then return end
    if not (isInCaveNow() and isFlyingNow()) then return end
    if lp:GetAttribute("IsAbsoluteZeroDomainGrowing") == true or lp:GetAttribute("IsSoulflameDomainGrowing") == true then return end
    if lp:GetAttribute("Skill_FloatingSword_Active") == true then return end
    if now - (state.lastCaveSwordCheck or 0) < 0.35 then return end
    state.lastCaveSwordCheck = now
    if now - (state.lastSkillUse["FloatingSword"] or 0) < 10.5 then return end

    local _, myHum, hrp = getChar()
    if not hrp or not myHum or myHum.Health <= 0 then return end
    local curPos = hrp.Position
    local myHp = myHum.MaxHealth

    local meta = state.skillMeta
    if not meta or not meta.owned then
        if now - (state.lastSkillMetaFetchAt or 0) >= 15 then
            state.lastSkillMetaFetchAt = now
            local okS, sState = safeInvoke(R.GetSkillState, 5.5)
            if okS and type(sState) == "table" then
                local byId = {}
                for _, s in ipairs(sState.skills or {}) do byId[s.id] = s end
                state.skillMeta = { at = now, raw = sState, byId = byId, owned = sState.ownedSkills or {} }
                meta = state.skillMeta
            end
        end
    end
    if not (meta and meta.owned and meta.owned.FloatingSword) then return end

    for _, dg in ipairs(getDangerMobs(nil)) do
        if isCavePos(dg.pos) or (dg.pos - curPos).Magnitude <= math.max((dg.avoidRad or 195) + 90, 280) then
            return
        end
    end

    local w1 = workspace:FindFirstChild("World1")
    local shrines = w1 and w1:FindFirstChild("SpawnShrines")
    if shrines then
        for _, s in ipairs(shrines:GetChildren()) do
            local sp = s:IsA("BasePart") and s.Position or s:GetPivot().Position
            if sp and (sp - curPos).Magnitude <= 140 then
                return
            end
        end
    end
    local shops = w1 and w1:FindFirstChild("Shops")
    local pv = shops and shops:FindFirstChild("PillPavilion")
    local mp = pv and pv:FindFirstChild("Counter") and pv.Counter:FindFirstChild("MerchantPrompt")
    local mpPos = (mp and mp.Parent and mp.Parent:IsA("BasePart") and mp.Parent.Position) or Vector3.new(-1110, 158, 672)
    if (mpPos - curPos).Magnitude <= 140 then return end

    local ms = w1 and w1:FindFirstChild("MobSpawns")
    local am = ms and ms:FindFirstChild("ActiveMobs")
    if not am then return end
    local aimPos, bestDist = nil, 130
    for _, m in ipairs(am:GetChildren()) do
        local mh = m:FindFirstChildOfClass("Humanoid")
        local mr = m:FindFirstChild("HumanoidRootPart")
        if mh and mh.Health > 0 and mr then
            local d = (mr.Position - curPos).Magnitude
            if d <= bestDist and mh.MaxHealth <= myHp * 0.45 then
                bestDist = d
                aimPos = mr.Position
            end
        end
    end
    if not aimPos then return end

    state.lastSkillUse["FloatingSword"] = os.clock()
    local dir = aimPos - curPos
    dir = dir.Magnitude > 0.1 and dir.Unit or hrp.CFrame.LookVector
    pcall(function()
        R.RequestSkill:FireServer("FloatingSword", "Cast", {
            aimOrigin = curPos,
            aimDirection = dir,
            targetPosition = aimPos,
            targetInstance = nil,
        })
    end)
end

local SHRINE_FALLBACK_POS = {
    MortalOrigin = Vector3.new(-162, 115, 131),
    SpiritRoot = Vector3.new(-1135, 152, 632),
    SectIsle = Vector3.new(1269, 78, -12),
}

local function closeShrinePanel()
    local pg = lp:FindFirstChild("PlayerGui")
    local sp = pg and pg:FindFirstChild("ShrinePanel")
    if sp and sp.Enabled then
        local ex = sp:FindFirstChild("ExitButton", true)
        if ex and firesignal then
            pcall(function() firesignal(ex.Activated) end)
            task.wait(0.03)
        end
        if lp:GetAttribute("ShrinePanelOpen") ~= nil then
            local uiEv = ReplicatedStorage:FindFirstChild("UIEvents")
            local closeAll = uiEv and uiEv:FindFirstChild("CloseAllMenus")
            if closeAll and closeAll:IsA("BindableEvent") then
                pcall(function() closeAll:Fire("__CloseShrine__") end)
            end
        end
        local tw = os.clock()
        while sp.Parent and sp.Enabled and os.clock() - tw < 0.45 do
            task.wait(0.05)
        end
        if sp.Parent and sp.Enabled then
            sp.Enabled = false
            local mainF = sp:FindFirstChild("Main")
            if mainF and mainF:IsA("GuiObject") then mainF.Visible = false end
        end
        local mb = game:GetService("Lighting"):FindFirstChild("MenuBlur")
        if mb and mb:GetAttribute("MenuOwner") == "ShrinePanel" then
            pcall(function()
                mb:SetAttribute("MenuOwner", nil)
                mb.Size = 0
                mb.Enabled = false
            end)
        end
    end
    if lp:GetAttribute("ShrinePanelOpen") ~= nil then
        local actR = R.ShrineAction or (ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("ShrineAction"))
        if actR then
            pcall(function() actR:InvokeServer("Close") end)
        end
        pcall(function() lp:SetAttribute("ShrinePanelOpen", nil) end)
    end
end

local function getShrineCatalog()
    local okSc, sc = pcall(function() return require(ReplicatedStorage.Modules.ShrineConfig) end)
    local unlocked = okSc and type(sc) == "table" and type(sc.unlockedSet) == "function" and sc.unlockedSet(lp) or nil
    if not unlocked then
        unlocked = {MortalOrigin = true}
        local attr = lp:GetAttribute("ShrinesUnlocked")
        if type(attr) == "string" then
            for id in string.gmatch(attr, "[^,]+") do
                unlocked[id] = true
            end
        end
    end
    local byId = {}
    if okSc and type(sc) == "table" and type(sc.byId) == "table" then
        for id, info in pairs(sc.byId) do
            if typeof(info.position) == "Vector3" then
                byId[id] = {id = id, pos = info.position, arrivalPos = info.position, unlocked = unlocked[id] == true}
            end
        end
    end
    for id, fbPos in pairs(SHRINE_FALLBACK_POS) do
        if not byId[id] then
            byId[id] = {id = id, pos = fbPos, arrivalPos = fbPos, unlocked = unlocked[id] == true}
        end
    end
    local w1 = workspace:FindFirstChild("World1")
    local folder = w1 and w1:FindFirstChild("SpawnShrines")
    if folder then
        for _, s in ipairs(folder:GetChildren()) do
            local id = s:GetAttribute("ShrineId") or s.Name
            local pr = s:FindFirstChild("SetSpawnPrompt", true) or s:FindFirstChildWhichIsA("ProximityPrompt", true)
            local pPos = (pr and pr.Parent and (pr.Parent:IsA("Attachment") and pr.Parent.WorldPosition or (pr.Parent:IsA("BasePart") and pr.Parent.Position or pr.Parent:GetPivot().Position)))
                or (s:IsA("BasePart") and s.Position or s:GetPivot().Position)
            local arr = s:FindFirstChild("Arrival")
            local arrPos = (arr and arr:IsA("BasePart") and arr.Position) or pPos
            local item = byId[id] or {id = id, unlocked = unlocked[id] == true}
            if pPos then item.pos = pPos end
            if arrPos then item.arrivalPos = arrPos end
            item.shrine = s
            item.prompt = pr
            byId[id] = item
        end
    end
    local list = {}
    for _, item in pairs(byId) do
        table.insert(list, item)
    end
    return list
end

local function getSpawnShrineInfo()
    local spawnId = lp:GetAttribute("SpawnShrine") or "MortalOrigin"
    for _, item in ipairs(getShrineCatalog()) do
        if item.id == spawnId then
            return spawnId, item.arrivalPos or item.pos
        end
    end
    return spawnId, SHRINE_FALLBACK_POS[spawnId]
end

local function trySmartRespawnReturn(dest, stopCond)
    if not state.autoRespawnReturn or not state.running or not state.autoQuest then return false end
    if state.evadingDanger or state.respawnTeleporting or isInTrialOrBreakthrough() then return false end
    if isInCaveNow() or isCavePos(dest) then return false end
    if not Players.CharacterAutoLoads then return false end
    if os.clock() - (state.lastSmartRespawnAt or 0) < 12 then return false end
    if lp:GetAttribute("IsBreakingThrough") == true
        or lp:GetAttribute("IsAwakeningRoot") == true
        or lp:GetAttribute("IsRollingAptitude") == true
        or lp:GetAttribute("TrainingType") == "RootAwakening" then
        return false
    end
    if lp:GetAttribute("InCombat") == true
        or lp:GetAttribute("DangerKind") ~= nil
        or (state.dangerAlert and os.clock() < state.dangerAlert.untilAt) then
        return false
    end
    local char, hum, hrp = getChar()
    if not char or not hum or not hrp or hum.Health <= 0 or (hrp.Anchored and not isFlyingNow()) then
        return false
    end
    if hum:GetStateEnabled(Enum.HumanoidStateType.Dead) == false then return false end
    if isInsideSectHall(hrp.Position) then return false end
    for _, dg in ipairs(getDangerMobs(nil)) do
        if (dg.pos - hrp.Position).Magnitude <= 140 then
            return false
        end
    end
    local spawnId, spawnPos = getSpawnShrineInfo()
    if not spawnPos then return false end
    local curDist = (hrp.Position - dest).Magnitude
    local spawnDist = (spawnPos - dest).Magnitude
    local directOk = curDist >= 3500 and spawnDist <= 1500 and (curDist - spawnDist) >= 2500
    local comboTargetId = nil
    if not directOk and state.autoFastTravel and curDist >= 4800
        and lp:GetAttribute("ShrinesTaught") == true
        and (R.ShrineAction or (ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("ShrineAction")))
        and (os.clock() - (state.lastHurtAt or 0) >= 4.0) then
        local spawnSafe = true
        for _, dg in ipairs(getDangerMobs(nil)) do
            if (dg.pos - spawnPos).Magnitude <= 140 then
                spawnSafe = false
                break
            end
        end
        if spawnSafe then
            local bestDestDist = math.huge
            for _, item in ipairs(getShrineCatalog()) do
                if item.unlocked and item.id ~= spawnId and item.arrivalPos then
                    local d = (item.arrivalPos - dest).Magnitude
                    if d < bestDestDist then
                        bestDestDist = d
                        comboTargetId = item.id
                    end
                end
            end
            if not comboTargetId or bestDestDist > 1200 or (curDist - bestDestDist) < 3800 then
                comboTargetId = nil
            end
        end
    end
    if not directOk and not comboTargetId then
        return false
    end
    if stopCond and stopCond() then return false end

    clearFlightAttrs()
    if isFlyingNow() then
        ensureFlight(false)
        char, hum, hrp = getChar()
        if not char or not hum or not hrp or hum.Health <= 0 then return false end
    end
    pcall(function() hum:UnequipTools() end)
    state.isToolTraining = false
    state.toolTrainingStat = nil
    if state.autoPausePills then
        pcall(syncAutoPausePills, true)
    end
    if stopCond and stopCond() then return false end

    local prevStatus = state.statusText
    state.respawnTeleporting = true
    state.lastSmartRespawnAt = os.clock()
    state.statusText = comboTargetId
        and string.format("Smart Respawn -> %s -> %s", tostring(spawnId), tostring(comboTargetId))
        or string.format("Smart Respawn -> %s (-%.0f studs)", tostring(spawnId), curDist - spawnDist)

    local newChar, newHrp, newHum = nil, nil, nil
    local conn = lp.CharacterAdded:Connect(function(c)
        newChar = c
    end)
    pcall(function() hum.Health = 0 end)

    local t0 = os.clock()
    while state.running and os.clock() - t0 < 12 do
        touchLoopBeat()
        if newChar and newChar.Parent then
            newHrp = newChar:FindFirstChild("HumanoidRootPart")
            newHum = newChar:FindFirstChildOfClass("Humanoid")
            if newHrp and newHum and newHum.Health > 0 then
                break
            end
        end
        task.wait(0.05)
    end
    if conn then conn:Disconnect() end

    if newChar and newHrp and newHum then
        local tCov = os.clock()
        while state.running and lp:GetAttribute("RespawnCovered") == true and os.clock() - tCov < 6 do
            touchLoopBeat()
            task.wait(0.05)
        end
    end
    task.wait(0.15)
    state.lastSmartRespawnAt = os.clock()
    state.respawnTeleporting = false
    state.statusText = prevStatus
    local okRespawn = newChar ~= nil and newHrp ~= nil and newHum ~= nil and newHum.Health > 0
    state.comboShrineTargetId = okRespawn and comboTargetId or nil
    return okRespawn
end

local function getPromptPos(pr)
    if not pr or not pr.Parent then return nil end
    if pr.Parent:IsA("BasePart") then return pr.Parent.Position end
    if pr.Parent:IsA("Attachment") then return pr.Parent.WorldPosition end
    if pr.Parent:IsA("Model") then return pr.Parent:GetPivot().Position end
    return nil
end

local function invokeShrineActionAt(shrineId, shrinePos, prompt, action, arg, stopCond)
    local actR = R.ShrineAction or Remotes:FindFirstChild("ShrineAction")
    if not actR then return false, "NoShrineAction" end
    local _, _, hrp = getChar()
    if not hrp then return false, "NoChar" end
    local gEnv = getgenv and getgenv().__TocEnv
    local ttFn = gEnv and gEnv.travelTo
    local tpFn = gEnv and gEnv.triggerPrompt
    local usePos = prompt and getPromptPos(prompt) or shrinePos
    if usePos and (hrp.Position - usePos).Magnitude > 11 then
        if not ttFn or not ttFn(usePos + Vector3.new(0, 1.5, -3), stopCond, false, true) then
            _, _, hrp = getChar()
            if not hrp or (hrp.Position - usePos).Magnitude > 11.5 then
                return false, "TooFar"
            end
        end
    end
    local _, hmNow, hrpNow = getChar()
    if isFlightBusyOrResidual(hmNow, hrpNow) then
        ensureFlight(false)
    end
    local pRef = prompt
    if not pRef or not pRef.Parent then
        local folder = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("SpawnShrines")
        if folder then
            for _, s in ipairs(folder:GetChildren()) do
                if (s:GetAttribute("ShrineId") or s.Name) == shrineId then
                    pRef = s:FindFirstChild("SetSpawnPrompt", true) or s:FindFirstChildWhichIsA("ProximityPrompt", true)
                    break
                end
            end
        end
    end
    if lp:GetAttribute("ShrinePanelOpen") ~= shrineId then
        if not pRef or not pRef.Enabled then
            return false, "PromptDisabled"
        end
        if not tpFn or not tpFn(pRef, Vector3.new(0, 2, -3.5), true) then
            return false, "PromptFailed"
        end
        local tw = os.clock()
        while state.running and lp:GetAttribute("ShrinePanelOpen") ~= shrineId and os.clock() - tw < 1.2 do
            task.wait(0.04)
        end
        if lp:GetAttribute("ShrinePanelOpen") ~= shrineId then
            closeShrinePanel()
            return false, "PanelNotOpen"
        end
    end
    local okCall, okSrv, msg = safeInvoke(actR, 5.0, action, arg)
    closeShrinePanel()
    return okCall and (okSrv == true), msg
end

local function tryShrineFastTravel(dest, stopCond)
    local wantCombo = state.comboShrineTargetId
    state.comboShrineTargetId = nil
    if not state.autoFastTravel or not state.running or not state.autoQuest then return false end
    if state.evadingDanger or state.respawnTeleporting or isInTrialOrBreakthrough() then return false end
    if isInCaveNow() or isCavePos(dest) or lp:GetAttribute("ShrinesTaught") ~= true then return false end
    local actR = R.ShrineAction or Remotes:FindFirstChild("ShrineAction")
    if not actR then return false end
    if lp:GetAttribute("InCombat") == true or lp:GetAttribute("DangerKind") ~= nil
        or (state.dangerAlert and os.clock() < state.dangerAlert.untilAt) then
        return false
    end
    local _, _, hrp = getChar()
    if not hrp or isInsideSectHall(hrp.Position) then return false end
    for _, dg in ipairs(getDangerMobs(nil)) do
        if (dg.pos - hrp.Position).Magnitude <= 140 then
            return false
        end
    end

    local catalog = getShrineCatalog()
    local fromShrine, fromDist = nil, math.huge
    local toShrine, toDist = nil, math.huge
    for _, s in ipairs(catalog) do
        local sd = s.pos and (hrp.Position - s.pos).Magnitude or math.huge
        if sd < fromDist then
            fromDist = sd
            fromShrine = s
        end
    end
    if not fromShrine or not fromShrine.pos or fromDist > 550 then return false end
    for _, s in ipairs(catalog) do
        if s.unlocked and s.id ~= fromShrine.id and s.arrivalPos then
            local dd = (s.arrivalPos - dest).Magnitude
            if dd < toDist then
                toDist = dd
                toShrine = s
            end
        end
    end
    if not toShrine then return false end
    local curDist = (hrp.Position - dest).Magnitude
    local okGain = (toDist + 180 < curDist) and (
        (fromDist <= 20 and curDist >= 600 and (curDist - toDist) >= 450)
        or (curDist >= 1100 and (curDist - (fromDist + toDist)) >= 750)
    )
    if not okGain then return false end
    for _, dg in ipairs(getDangerMobs(nil)) do
        if dg.rank == "SuperBoss" and (dg.pos - fromShrine.pos).Magnitude <= 180 then
            return false
        end
    end

    local prevStatus = state.statusText
    local needWait = math.max(
        0,
        4.25 - (os.clock() - (state.lastShrineTravelAt or 0)),
        6.35 - (os.clock() - (state.lastCharSpawnAt or 0)),
        6.35 - (os.clock() - (state.lastHurtAt or 0))
    )
    local allowWait = (wantCombo == toShrine.id) or (fromDist <= 30 and (curDist - toDist) >= 1800)
    if needWait > 0.15 and (not allowWait or needWait > 6.5) then
        return false
    end
    local gEnv = getgenv and getgenv().__TocEnv
    local ttFn = gEnv and gEnv.travelTo
    if fromDist > 11 then
        state.statusText = "Heading to Shrine (" .. tostring(fromShrine.id) .. ")..."
        if not ttFn or not ttFn(fromShrine.pos + Vector3.new(0, 1.5, -3), stopCond, false, true) then
            state.statusText = prevStatus
            return false
        end
    end
    local unlockAt = math.max(
        (state.lastShrineTravelAt or 0) + 4.25,
        (state.lastCharSpawnAt or 0) + 6.35,
        (state.lastHurtAt or 0) + 6.35
    )
    while state.running and state.autoQuest and os.clock() < unlockAt do
        if (stopCond and stopCond()) or isInTrialOrBreakthrough() or lp:GetAttribute("DangerKind") ~= nil or lp:GetAttribute("InCombat") == true then
            state.statusText = prevStatus
            return false
        end
        touchLoopBeat()
        state.statusText = string.format("Fast Travel ready in %.1fs -> %s", math.max(0.1, unlockAt - os.clock()), tostring(toShrine.id))
        task.wait(0.12)
        unlockAt = math.max(
            (state.lastShrineTravelAt or 0) + 4.25,
            (state.lastCharSpawnAt or 0) + 6.35,
            (state.lastHurtAt or 0) + 6.35
        )
    end
    if (stopCond and stopCond()) or not state.running or not state.autoQuest then
        state.statusText = prevStatus
        return false
    end
    state.statusText = "Fast Travel -> " .. tostring(toShrine.id)
    local okTravel, msg = invokeShrineActionAt(fromShrine.id, fromShrine.pos, fromShrine.prompt, "Travel", toShrine.id, stopCond)
    if okTravel then
        state.lastShrineTravelAt = os.clock()
        task.wait(0.15)
    elseif type(msg) == "string" and msg:lower():find("fighting", 1, true) then
        state.lastHurtAt = os.clock()
    end
    state.statusText = prevStatus
    return okTravel
end

local function autoSaveNearestShrine(refPos, maxDist)
    if not state.autoSaveShrine or not state.running or not state.autoQuest then return false end
    if isInCaveNow() or isCavePos(refPos) or isInTrialOrBreakthrough() then return false end
    if lp:GetAttribute("ShrinesTaught") ~= true or lp:GetAttribute("TrainingType") == "RootAwakening" then return false end
    local folder = workspace.World1:FindFirstChild("SpawnShrines")
    if not folder then return false end
    local _, _, hrp = getChar()
    if not hrp then return false end
    local anchor = refPos or hrp.Position

    local bestShrine, bestPrompt, bestPos, bestId, bestDist = nil, nil, nil, nil, maxDist or math.huge
    for _, s in ipairs(folder:GetChildren()) do
        local pr = s:FindFirstChild("SetSpawnPrompt", true) or s:FindFirstChildWhichIsA("ProximityPrompt", true)
        if pr and pr.Enabled and pr.Parent then
            local pPos = getPromptPos(pr)
            if pPos then
                local d = (pPos - anchor).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestShrine = s
                    bestPrompt = pr
                    bestPos = pPos
                    bestId = s:GetAttribute("ShrineId") or s.Name
                end
            end
        end
    end

    local curSpawn = lp:GetAttribute("SpawnShrine")
    if not bestShrine or not bestId or curSpawn == bestId or state.savedShrineId == bestId then
        return false
    end
    if bestPos then
        for _, dg in ipairs(getDangerMobs(nil)) do
            if dg.rank == "SuperBoss" and (dg.pos - bestPos).Magnitude <= 300 then
                return false
            end
        end
    end

    local prevStatus = state.statusText
    state.statusText = "Saving spawn @ " .. tostring(bestShrine:GetAttribute("ShrineName") or bestShrine.Name)
    local okSrv = invokeShrineActionAt(bestId, bestPos, bestPrompt, "SetSpawn", nil)
    local okSave = okSrv or (lp:GetAttribute("SpawnShrine") == bestId)
    if okSave then
        state.savedShrineId = bestId
        state.savedShrinePos = bestPos
        task.wait(0.2)
    end
    state.statusText = prevStatus
    return okSave
end

table.insert(state.conns, lp.CharacterAdded:Connect(function(char)
    task.spawn(function()
        local hrp = char:WaitForChild("HumanoidRootPart", 8)
        task.wait(0.4)
        local srvSpawn = lp:GetAttribute("SpawnShrine")
        if srvSpawn then
            state.savedShrineId = srvSpawn
        elseif hrp and state.savedShrinePos and (hrp.Position - state.savedShrinePos).Magnitude > 140 then
            state.savedShrineId = nil
        end
    end)
end))

local ensureCaveState

local function travelTo(dest, stopCond, _skipCaveCheck, _skipFastTravel)
    if not state.running or not state.autoQuest then return false end
    local wt = os.clock()
    while state.running and state.autoQuest and (not ProximityPromptService.Enabled) and os.clock() - wt < 15 do
        task.wait(0.1)
    end
    local char, hum, hrp = getChar()
    if not hrp then return false end
    leaveStation()
    unstickAnchor(hum, hrp)
    if hrp.Anchored and not isFlyingNow() then return false end

    if not _skipCaveCheck then
        local wantCave = isCavePos(dest)
        if wantCave ~= isInCaveNow() then
            local ecs = ensureCaveState or (getgenv().__TocEnv and getgenv().__TocEnv.ensureCaveState)
            if not ecs or not ecs(wantCave, stopCond) then
                return false
            end
            char, hum, hrp = getChar()
            if not hrp then return false end
        end
    end

    if not isInCaveNow() then
        local flatR = Vector2.new(dest.X - WORLD_CENTER.X, dest.Z - WORLD_CENTER.Z).Magnitude
        local statsF = lp:FindFirstChild("Stats")
        local qR = statsF and statsF:FindFirstChild("QiRealm") and statsF.QiRealm.Value or 0
        -- Kun of the Cloud Sea sits in the 6000..7000 ring (still inside WorldBoundsConfig.WARN = 7300)
        if flatR > (qR >= 9 and 7050 or MAX_SURFACE_RADIUS) then
            state.statusText = "Blocked unsafe out-of-bounds target"
            return false
        end
    end

    local p0 = hrp.Position
    if (p0 - dest).Magnitude <= 5 then
        if isFlightBusyOrResidual(hum, hrp) then ensureFlight(false) end
        return true
    end
    if not _skipFastTravel and not _skipCaveCheck and not state.evadingDanger then
        local ftFn = tryShrineFastTravel or (getgenv().__TocEnv and getgenv().__TocEnv.tryShrineFastTravel)
        if ftFn and ftFn(dest, stopCond) then
            char, hum, hrp = getChar()
            if not hrp then return false end
            p0 = hrp.Position
            if (p0 - dest).Magnitude <= 5 then
                if isFlightBusyOrResidual(hum, hrp) then ensureFlight(false) end
                return true
            end
        elseif trySmartRespawnReturn(dest, stopCond) then
            char, hum, hrp = getChar()
            if not hrp then return false end
            p0 = hrp.Position
            if (p0 - dest).Magnitude <= 5 then
                if isFlightBusyOrResidual(hum, hrp) then ensureFlight(false) end
                return true
            end
            if ftFn and ftFn(dest, stopCond) then
                char, hum, hrp = getChar()
                if not hrp then return false end
                p0 = hrp.Position
                if (p0 - dest).Magnitude <= 5 then
                    if isFlightBusyOrResidual(hum, hrp) then ensureFlight(false) end
                    return true
                end
            end
        end
    end

    ensureWaterRunning()
    local prevWalkSpeed = (hum.WalkSpeed > 0 and not isFlyingNow() and lp:GetAttribute("FlightStartPending") == nil) and hum.WalkSpeed or 16
    local wallExclude, groundExclude = buildNavExcludes()
    local initDist3D = (p0 - dest).Magnitude
    local initFlatDist = Vector2.new(dest.X - p0.X, dest.Z - p0.Z).Magnitude
    local inCaveInit = isInCaveNow()
    local inSectInit = (not inCaveInit) and isInsideSectHall(p0)
    local destInSect = (not inCaveInit) and isInsideSectHall(dest)
    local roofedDest = destInSect
    local landDest = dest
    if not inCaveInit then
        if destInSect and not inSectInit then
            landDest = SECT_HALL_LAND
        elseif not destInSect then
            local roofHit = rayCeiling(dest + Vector3.new(0, 1.5, 0), 120, groundExclude)
                or rayFloor(dest + Vector3.new(0, 120, 0), -110, groundExclude)
            if roofHit and roofHit.Position.Y > dest.Y + 6.5 then
                roofedDest = true
                local approachFrom = Vector3.new(p0.X - dest.X, 0, p0.Z - dest.Z)
                local baseAng = approachFrom.Magnitude > 1 and math.atan2(approachFrom.Z, approachFrom.X) or 0
                local bestLand, bestScore = nil, -math.huge
                for stepDeg = 0, 337.5, 22.5 do
                    local rad = baseAng + math.rad(stepDeg)
                    local dir = Vector3.new(math.cos(rad), 0, math.sin(rad))
                    for _, radDist in ipairs({24, 36, 48, 64, 82, 100}) do
                        local candXZ = Vector3.new(dest.X + dir.X * radDist, dest.Y + 2, dest.Z + dir.Z * radDist)
                        if rayCeiling(candXZ + Vector3.new(0, 1.5, 0), 120, groundExclude) == nil then
                            local fl = rayFloor(candXZ + Vector3.new(0, 14, 0), -36, groundExclude)
                            if fl and fl.Position.Y >= SEA_Y - 1 then
                                local pathClear = not rayCollidable(dest + Vector3.new(0, 2, 0), Vector3.new(dir.X * radDist, 0, dir.Z * radDist), wallExclude)
                                local sc = (pathClear and 120 or 0) - math.abs(fl.Position.Y - dest.Y) - radDist * 0.25 - (stepDeg == 0 and 0 or 5)
                                if sc > bestScore then
                                    bestScore = sc
                                    bestLand = Vector3.new(candXZ.X, fl.Position.Y + 2, candXZ.Z)
                                end
                            end
                        end
                    end
                end
                if bestLand then
                    landDest = bestLand
                end
            end
        end
    end
    local allowFlightInit = state.autoFlight and (not inCaveInit or state.autoCaveFlight) and not isInTrialOrBreakthrough()
    local initLandDist = (landDest ~= dest) and (p0 - landDest).Magnitude or initFlatDist
    if allowFlightInit then
        local rushingInit = state.rushMountUntil and os.clock() < state.rushMountUntil
        local elevDrop = math.abs(dest.Y - p0.Y) > 25 and initFlatDist > 30
        local mountDist = inCaveInit and 28 or (rushingInit and 45 or (elevDrop and 55 or 95))
        local dismountDist = inCaveInit and 16 or (rushingInit and 12 or 38)
        if not (inSectInit and not destInSect) and (initDist3D > mountDist or initLandDist > mountDist) and initLandDist > dismountDist and hasFlightClearance(p0, wallExclude, inCaveInit, groundExclude) then
            ensureFlight(true)
            char, hum, hrp = getChar()
            if not hrp then return false end
            p0 = hrp.Position
        elseif initFlatDist <= dismountDist and isFlightBusyOrResidual(hum, hrp) then
            ensureFlight(false)
            char, hum, hrp = getChar()
            if not hrp then return false end
            p0 = hrp.Position
        end
    elseif isFlightBusyOrResidual(hum, hrp) then
        ensureFlight(false)
        char, hum, hrp = getChar()
        if not hrp then return false end
        p0 = hrp.Position
    end
    safeRequestStreamAround(dest, 0)

    local savedCollide = {}
    local noclipActive = false
    local emergencyNoclipUntil = 0
    local escapeTarget, escapeUntil = nil, 0
    local function setCharNoclip(on)
        local c = lp.Character
        if not c then return end
        if on and not noclipActive then
            noclipActive = true
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("BasePart") then
                    if savedCollide[d] == nil then savedCollide[d] = d.CanCollide end
                    d.CanCollide = false
                end
            end
        elseif not on and noclipActive then
            noclipActive = false
            for part, origCollide in pairs(savedCollide) do
                if part and part.Parent then
                    pcall(function() part.CanCollide = origCollide end)
                end
            end
            savedCollide = {}
        end
    end

    -- Cancellation skips the normal travelTo epilogue. Keep one explicit owner
    -- for both callbacks so a restarted loop cannot leave old flight inputs alive.
    local reg = getgenv().__TocActiveTravelCleanups
    if not reg then
        reg = {}
        getgenv().__TocActiveTravelCleanups = reg
    end
    for prevCleanup in pairs(reg) do
        pcall(prevCleanup)
    end
    if state._travelCleanup then state._travelCleanup() end
    local myLoopGen = state.loopGen
    local conn, noclipConn
    local travelClosed = false
    local cleanupTravel
    cleanupTravel = function()
        if travelClosed then return end
        travelClosed = true
        reg[cleanupTravel] = nil
        if conn then conn:Disconnect() end
        if noclipConn then noclipConn:Disconnect() end
        setCharNoclip(false)
        if state._travelCleanup == cleanupTravel then
            state._travelCleanup = nil
        end
        pcall(function() RunService:UnbindFromRenderStep("TocFlightSteer") end)
        clearFlightAttrs()
    end
    state._travelCleanup = cleanupTravel
    reg[cleanupTravel] = true
    noclipConn = RunService.Stepped:Connect(function()
        if travelClosed or not state.running or not state.autoQuest or state.loopGen ~= myLoopGen then
            cleanupTravel()
            return
        end
        local nowS = os.clock()
        local wantNoclip = state.autoNoclip or (nowS < emergencyNoclipUntil)
        if not state.autoNoclip then
            local c = lp.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            if r then
                if isTrappedInGeometry(r.Position, wallExclude, c) then
                    emergencyNoclipUntil = math.max(emergencyNoclipUntil, nowS + 0.45)
                    wantNoclip = true
                    local esc = (escapeTarget and nowS < escapeUntil) and escapeTarget
                        or findEscapePoint(r.Position, dest, wallExclude, groundExclude, isInCaveNow(), isFlyingNow(), c)
                    if esc then
                        escapeTarget = esc
                        escapeUntil = nowS + 0.85
                        local h = c:FindFirstChildOfClass("Humanoid")
                        if isFlyingNow() then
                            r.CFrame = CFrame.new(r.Position:Lerp(esc, math.min(0.45, 12 / math.max(1, (esc - r.Position).Magnitude))))
                        elseif h and h.Health > 0 then
                            h.WalkSpeed = math.max(h.WalkSpeed, 32)
                            h:MoveTo(esc)
                        end
                    end
                elseif not wantNoclip then
                    escapeTarget = nil
                end
            end
        end
        if wantNoclip then
            if not noclipActive then setCharNoclip(true) end
            local c = lp.Character
            if c then
                for _, d in ipairs(c:GetDescendants()) do
                    if d:IsA("BasePart") and d.CanCollide then
                        if savedCollide[d] == nil then savedCollide[d] = true end
                        d.CanCollide = false
                    end
                end
                local r = c:FindFirstChild("HumanoidRootPart")
                if r and not isFlyingNow() and not isInCaveNow() and not roofedDest then
                    local surfHit = rayFloor(Vector3.new(r.Position.X, math.max(r.Position.Y + 8, dest.Y + 14), r.Position.Z), -32, groundExclude)
                    if surfHit and dest.Y >= surfHit.Position.Y - 4 and r.Position.Y < surfHit.Position.Y + 2.8 then
                        local v = r.AssemblyLinearVelocity
                        r.AssemblyLinearVelocity = Vector3.new(v.X, math.max(0, v.Y), v.Z)
                        r.CFrame = CFrame.new(r.Position.X, surfHit.Position.Y + 3.2, r.Position.Z)
                    end
                end
            end
        elseif noclipActive then
            setCharNoclip(false)
        end
    end)

    if lp:GetAttribute("IsSprinting") ~= true then
        pcall(function() R.SetSprinting:FireServer(true) end)
    end

    local flyWasActive = isFlyingNow()
    local prevFlyingFrame = flyWasActive
    local travelStart = os.clock()
    local speed = 38
    local useCFrame = false
    local arrived = false
    local done = false
    local lastStream = 0
    local lastScan = 0
    local lastJump = 0
    local lastAirJump = 0
    local airJumps = 0
    local lastDash = 0
    local lastLookahead = 0
    local lastSmartDetour = 0
    local mountPending = false
    local steerAim = nil
    local lastProgressT = os.clock()
    local lastProgressPos = hrp.Position
    local anchorT = os.clock()
    local anchorPos = hrp.Position
    local wallHitDist = nil
    local clearSince = 0
    local stuckStage = 0
    local flyCtx = {
        prefSide = 0,
        hoverDescendSince = 0,
        landingMode = false,
        landingStallSince = 0,
        forceClimbUntil = 0,
        lastFlightToggle = os.clock(),
        dismountPending = false,
        lowHeadroomSince = 0,
        walkGridDone = false,
    }

    local waypoints = nil
    local wpNodeIds = nil
    local wpIdx = 1
    local hasCaveRoute = false
    local hasLearnedRoute = false
    local recordedPts = (state.autoRouteMemory and not flyWasActive and hrp) and { p0 } or {}

    local function spliceSmartDetour(cur, inCave, allowHop)
        local hopTarget = (waypoints and wpIdx <= #waypoints) and waypoints[wpIdx] or dest
        local replaceIdx = false
        if waypoints and wpIdx < #waypoints then
            local wpFlat = Vector2.new(hopTarget.X - cur.X, hopTarget.Z - cur.Z).Magnitude
            if wpFlat < 40 then
                hopTarget = waypoints[wpIdx + 1]
                replaceIdx = true
            end
        end
        local hop = computeGridPath(cur, hopTarget, wallExclude, groundExclude, inCave, allowHop)
        if not hop then return false end
        if waypoints and wpIdx <= #waypoints then
            if replaceIdx then table.remove(waypoints, wpIdx) end
            for ri = #hop, 1, -1 do
                table.insert(waypoints, wpIdx, hop[ri])
            end
        else
            waypoints = hop
            wpIdx = 1
        end
        return true
    end

    local landedForRoof = false
    local hasRoofWaypoints = false
    local function buildDoorInWaypoints(curPos)
        if destInSect and not isInsideSectHall(curPos) then
            local wps = {}
            if curPos.Z < -134 or math.abs(curPos.X - 1000) > 55 then
                local pre = computeGridPath(curPos, SECT_HALL_DOOR[1], wallExclude, groundExclude, false, false)
                if pre then
                    for _, pt in ipairs(pre) do table.insert(wps, pt) end
                else
                    table.insert(wps, landDest)
                end
            end
            if curPos.Z > -112 or curPos.Z < -134 or math.abs(curPos.X - 1000) > 55 then
                table.insert(wps, SECT_HALL_DOOR[1])
            end
            if curPos.Z > -131 or curPos.Z < -134 or math.abs(curPos.X - 1000) > 55 then
                table.insert(wps, SECT_HALL_DOOR[2])
            end
            table.insert(wps, SECT_HALL_DOOR[3])
            table.insert(wps, dest)
            return wps
        elseif roofedDest then
            return computeGridPath(curPos, dest, wallExclude, groundExclude, false, false)
        end
        return nil
    end

    if inSectInit and not destInSect then
        waypoints = { SECT_HALL_DOOR[3], SECT_HALL_DOOR[2], SECT_HALL_DOOR[1], dest }
        hasRoofWaypoints = true
    elseif not flyWasActive and (destInSect or roofedDest) and not inSectInit then
        waypoints = buildDoorInWaypoints(p0)
        hasRoofWaypoints = waypoints ~= nil
    end
    if not waypoints and inCaveInit then
        waypoints = computeCaveWaypoints(p0, dest, wallExclude, groundExclude, flyWasActive)
        if waypoints then
            hasCaveRoute = true
        end
    end
    if not waypoints and not (destInSect and not inSectInit) and state.autoRouteMemory and not flyWasActive then
        waypoints, wpNodeIds = computeLearnedWaypoints(p0, dest, inCaveInit, wallExclude, groundExclude)
        if waypoints then
            hasLearnedRoute = true
        end
    end
    if not waypoints and not (destInSect and not inSectInit) and state.autoScanAvoid and not state.autoNoclip then
        local initFlat = Vector2.new(dest.X - p0.X, dest.Z - p0.Z).Magnitude
        local surfCheck = (not inCaveInit) and (not flyWasActive or initFlat <= 150)
        local surfRoofed = surfCheck and (rayCeiling(p0 + Vector3.new(0, 1.0, 0), 110, groundExclude) ~= nil or rayCeiling(dest + Vector3.new(0, 1.0, 0), 110, groundExclude) ~= nil)
        local flatVec = Vector3.new(dest.X - p0.X, 0, dest.Z - p0.Z)
        local surfBlocked = surfCheck and initFlat <= 260 and flatVec.Magnitude > 6
            and rayCollidable(p0 + Vector3.new(0, 2.0, 0), flatVec.Unit * math.min(55, initFlat), wallExclude) ~= nil
        local surfNearDanger = false
        if surfCheck then
            for _, dg in ipairs(getDangerMobs(state.activeFightMob)) do
                if dg.rank == "SuperBoss" and (Vector2.new(p0.X - dg.pos.X, p0.Z - dg.pos.Z).Magnitude < dg.avoidRad + 40
                    or Vector2.new((p0.X + dest.X) * 0.5 - dg.pos.X, (p0.Z + dest.Z) * 0.5 - dg.pos.Z).Magnitude < dg.avoidRad) then
                    surfNearDanger = true
                    break
                end
            end
        end
        if inCaveInit or surfRoofed or surfBlocked or surfNearDanger or (not flyWasActive and initFlat <= 260) or (not flyWasActive and dest.Y - p0.Y > 18 and initFlat <= 380) then
            waypoints = computeGridPath(p0, dest, wallExclude, groundExclude, inCaveInit, flyWasActive)
        end
    end

    local cachedDir = Vector3.new(dest.X - p0.X, 0, dest.Z - p0.Z)
    cachedDir = cachedDir.Magnitude > 0.05 and cachedDir.Unit or Vector3.new(0, 0, -1)
    local cachedDirectClear = true
    local cachedLowCurb = false
    local cachedClearance = 16

    pcall(function() RunService:UnbindFromRenderStep("TocFlightSteer") end)
    RunService:BindToRenderStep("TocFlightSteer", Enum.RenderPriority.Input.Value, function()
        if steerAim and state.running and state.autoQuest and isFlyingNow() then
            local cam = workspace.CurrentCamera
            if cam then
                local cp = cam.CFrame.Position
                local curLook = cam.CFrame.LookVector
                local smoothAlpha = isInCaveNow() and 0.78 or 0.55
                local smoothLook = curLook:Lerp(steerAim, smoothAlpha)
                if smoothLook.Magnitude > 0.01 then
                    cam.CFrame = CFrame.lookAt(cp, cp + smoothLook.Unit)
                else
                    cam.CFrame = CFrame.lookAt(cp, cp + steerAim)
                end
            end
        end
    end)

    conn = RunService.Heartbeat:Connect(function(dt)
        if travelClosed or done or not state.running or not state.autoQuest or state.loopGen ~= myLoopGen then
            done = true
            cleanupTravel()
            return
        end
        if not _skipCaveCheck and isInTrialOrBreakthrough() then
            done = true
            cleanupTravel()
            return
        end
        if stopCond and stopCond() then
            done = true
            cleanupTravel()
            return
        end
        local c, hm, root = getChar()
        if not root then
            done = true
            cleanupTravel()
            return
        end
        hm.Sit = false
        hm.PlatformStand = false
        local cur = root.Position
        local flat = Vector3.new(dest.X - cur.X, 0, dest.Z - cur.Z)
        local flatDist = flat.Magnitude
        local fullDist = (dest - cur).Magnitude
        local flying = isFlyingNow()
        if flying then
            flyWasActive = true
            recordedPts = {}
        end

        if not flying and (fullDist <= 5 or (flatDist <= 5 and math.abs(cur.Y - dest.Y) <= 10)) then
            root.AssemblyLinearVelocity = Vector3.zero
            if fullDist <= 6 then
                local flArr = (not isInCaveNow()) and rayFloor(Vector3.new(dest.X, dest.Y + 10, dest.Z), -24, groundExclude) or nil
                local safeY = (flArr and dest.Y >= flArr.Position.Y - 4) and math.max(dest.Y, flArr.Position.Y + 3.2) or dest.Y
                root.CFrame = CFrame.new(dest.X, safeY, dest.Z)
            end
            arrived = true
            done = true
            cleanupTravel()
            return
        end

        local inCave = isInCaveNow()
        local now = os.clock()
        if prevFlyingFrame and not flying and not inCave and not hasLearnedRoute and not hasCaveRoute then
            if destInSect or roofedDest then
                landedForRoof = true
                waypoints = buildDoorInWaypoints(cur)
                hasRoofWaypoints = waypoints ~= nil
                wpIdx = 1
                flyCtx.walkGridDone = true
            else
                waypoints = nil
                wpIdx = 1
                flyCtx.walkGridDone = false
            end
        end
        prevFlyingFrame = flying

        if waypoints and wpIdx <= #waypoints then
            local wpTolXZ = flying and ((inCave and wpIdx < #waypoints) and 22 or 15)
                or ((hasRoofWaypoints and wpIdx < #waypoints) and 5.0 or ((inCave and wpIdx < #waypoints) and 18 or 11))
            local wpUpY = (flying and not inCave) and 600 or (flying and 26 or 18)
            local wpDnY = (inCave or flying) and 24 or 999
            while wpIdx <= #waypoints do
                local wp = waypoints[wpIdx]
                if Vector2.new(wp.X - cur.X, wp.Z - cur.Z).Magnitude <= wpTolXZ
                    and cur.Y <= wp.Y + wpUpY and cur.Y >= wp.Y - wpDnY then
                    wpIdx = wpIdx + 1
                else
                    break
                end
            end
            if not (hasRoofWaypoints and wpIdx < #waypoints) then
                if not flying then
                    local curToDest = Vector2.new(dest.X - cur.X, dest.Z - cur.Z)
                    while wpIdx < #waypoints do
                        local wp = waypoints[wpIdx]
                        local nextWp = waypoints[wpIdx + 1]
                        local curToWp = Vector2.new(wp.X - cur.X, wp.Z - cur.Z)
                        local wpToDest = Vector2.new(dest.X - wp.X, dest.Z - wp.Z)
                        if curToDest.Magnitude > 1 and curToDest.Magnitude < wpToDest.Magnitude + 4 and curToWp:Dot(curToDest) < -20 then
                            if isRouteSegmentClear(cur, nextWp, wallExclude, groundExclude, inCave) then
                                wpIdx = wpIdx + 1
                            else
                                break
                            end
                        else
                            break
                        end
                    end
                end
                local lookaheadInt = flying and 0.16 or 0.25
                if wpIdx < #waypoints and stuckStage == 0 and now - lastLookahead >= lookaheadInt then
                    lastLookahead = now
                    local clearFn = flying and isFlightSegmentClear or isRouteSegmentClear
                    for probe = math.min(#waypoints, wpIdx + 6), wpIdx + 1, -1 do
                        if clearFn(cur, waypoints[probe], wallExclude, groundExclude, inCave) then
                            if not flying and hasLearnedRoute and wpNodeIds and wpNodeIds[wpIdx - 1] and wpNodeIds[probe] then
                                linkGraphNodes(wpNodeIds[wpIdx - 1], wpNodeIds[probe], (waypoints[probe] - waypoints[wpIdx - 1]).Magnitude)
                            end
                            wpIdx = probe
                            break
                        end
                    end
                end
            end
        end

        local activeTarget = (waypoints and wpIdx <= #waypoints) and waypoints[wpIdx] or dest
        local isFinalLeg = (not waypoints) or (wpIdx >= #waypoints)

        if flying then
            local flyTarget = isFinalLeg and landDest or activeTarget
            steerAim = stepFlightControl(cur, root, hm, flyTarget, landDest, isFinalLeg, inCave, wallExclude, groundExclude, flyCtx)
            local flyFlat = Vector2.new(flyTarget.X - cur.X, flyTarget.Z - cur.Z).Magnitude
            if state.autoScanAvoid and not (state.autoNoclip or now < emergencyNoclipUntil)
                and flyFlat > (inCave and 20 or 16) and now - lastSmartDetour >= 1.5
                and (flyCtx.lastFwdClr or 99) < (inCave and 16 or 20)
                and (not flyCtx.lastOverOk or (flyCtx.lastHeadroom or 99) < 18)
                and ((flyCtx.lastScanClr or 99) < 17 or math.abs(flyCtx.lastScanAng or 0) > 65) then
                lastSmartDetour = now
                if not spliceSmartDetour(cur, inCave, true) and (flyCtx.lastScanClr or 99) < 7 then
                    local esc = findEscapePoint(cur, dest, wallExclude, groundExclude, inCave, true, lp.Character)
                    if esc then
                        emergencyNoclipUntil = now + 0.9
                        setCharNoclip(true)
                        flyCtx.escapeUntil = now + 0.9
                    end
                end
            end
        else
            steerAim = nil
            flyCtx.hoverDescendSince = 0
            flyCtx.landingMode = false
            flyCtx.landingStallSince = 0
            flyCtx.landingMinY = nil
            flyCtx.lowHeadroomSince = 0
            flyCtx.prevDir = nil
            flyCtx.lastFwdClr = nil
            flyCtx.lastScanClr = nil
            flyCtx.lastScanAng = nil
            flyCtx.lastOverOk = nil
            clearFlightAttrs()
            local blockRoofFly = landedForRoof or (hasRoofWaypoints and wpIdx < #waypoints)
                or ((destInSect and not inSectInit) and cur.Y <= landDest.Y + 26 and (cur - landDest).Magnitude <= 140)
            local allowFlightNow = state.autoFlight and (not inCave or state.autoCaveFlight) and not useCFrame and not isInTrialOrBreakthrough() and not blockRoofFly
            local mountDist = inCave and 28 or (flyWasActive and 135 or 95)
            local flatMountDist = inCave and 24 or (flyWasActive and 130 or 90)
            local verticalDropOnly = (not inCave) and flatDist <= 65 and cur.Y >= landDest.Y - 12
            if allowFlightNow
                and (not verticalDropOnly)
                and (fullDist > mountDist or flatDist > flatMountDist)
                and not mountPending and now - flyCtx.lastFlightToggle > 1.4
                and hasFlightClearance(cur, wallExclude, inCave, groundExclude) then
                flyCtx.lastFlightToggle = now
                mountPending = true
                task.spawn(function()
                    pcall(function() ensureFlight(true) end)
                    mountPending = false
                end)
            end
            if not waypoints and state.autoScanAvoid and not state.autoNoclip and not useCFrame then
                if inCave then
                    waypoints = computeCaveWaypoints(cur, dest, wallExclude, groundExclude, false)
                    if waypoints then
                        hasCaveRoute = true
                    else
                        waypoints = computeGridPath(cur, dest, wallExclude, groundExclude, inCave, false)
                    end
                    wpIdx = 1
                elseif not flyCtx.walkGridDone then
                    local flatWalkVec = Vector3.new(dest.X - cur.X, 0, dest.Z - cur.Z)
                    local needWalkGrid = (dest.Y - cur.Y > 18 and flatDist <= 380)
                        or (flatDist <= 140 and (rayCeiling(dest + Vector3.new(0, 1.0, 0), 110, groundExclude) ~= nil
                            or (flatWalkVec.Magnitude > 6 and rayCollidable(cur + Vector3.new(0, 2.5, 0), flatWalkVec.Unit * math.min(48, flatDist), wallExclude) ~= nil)))
                    if needWalkGrid then
                        flyCtx.walkGridDone = true
                        waypoints = computeGridPath(cur, dest, wallExclude, groundExclude, false, false)
                        wpIdx = 1
                    end
                end
            end
            activeTarget = (waypoints and wpIdx <= #waypoints) and waypoints[wpIdx] or dest
            local activeFlat = Vector3.new(activeTarget.X - cur.X, 0, activeTarget.Z - cur.Z)
            local activeFlatDist = activeFlat.Magnitude

            local useScan = state.autoScanAvoid and not (state.autoNoclip or now < emergencyNoclipUntil)
            local scanInterval = hasLearnedRoute and 0.14 or 0.08

            if useScan then
                if activeFlatDist < 7 then
                    cachedDir = activeFlatDist > 0.05 and activeFlat.Unit or flat.Unit
                    cachedDirectClear = true
                    cachedLowCurb = false
                    cachedClearance = activeFlatDist
                elseif now - lastScan >= scanInterval then
                    lastScan = now
                    local bestDir, bestAng, dirClr, lowCurb, clr, fwdClr, overOk = scanBestDirection(cur, activeTarget, wallExclude, groundExclude, flyCtx.prefSide, inCave, cachedDir, false, hasRoofWaypoints and wpIdx < #waypoints)
                    cachedDir = bestDir
                    cachedDirectClear = dirClr
                    cachedLowCurb = lowCurb
                    cachedClearance = clr
                    if dirClr then
                        if clearSince == 0 then clearSince = now end
                        -- Bug2 contour lock: only unlock wall-follow once truly closer or clearly open past obstacle
                        if (not wallHitDist or flatDist < wallHitDist - 10) and now - clearSince > 0.45 then
                            flyCtx.prefSide = 0
                            wallHitDist = nil
                        end
                    else
                        clearSince = 0
                        if not wallHitDist then wallHitDist = flatDist end
                        if flyCtx.prefSide == 0 and bestAng ~= 0 then
                            flyCtx.prefSide = (bestAng > 0) and 1 or -1
                        end
                        if not (hasRoofWaypoints and wpIdx < #waypoints) and not lowCurb and not overOk and activeFlatDist > 16 and now - lastSmartDetour >= 1.5
                            and (fwdClr or clr) < 13 and (clr < 12 or math.abs(bestAng) > 65) then
                            lastSmartDetour = now
                            local okDet = spliceSmartDetour(cur, inCave, false)
                            if not okDet and clr < 6.5 then
                                local esc = findEscapePoint(cur, dest, wallExclude, groundExclude, inCave, false, lp.Character)
                                if esc then
                                    emergencyNoclipUntil = now + 1.0
                                    setCharNoclip(true)
                                    hm:MoveTo(esc)
                                end
                            end
                            if okDet then
                                activeTarget = (waypoints and wpIdx <= #waypoints) and waypoints[wpIdx] or dest
                                activeFlat = Vector3.new(activeTarget.X - cur.X, 0, activeTarget.Z - cur.Z)
                                activeFlatDist = activeFlat.Magnitude
                            end
                        end
                    end
                end
            else
                cachedDir = activeFlatDist > 0.05 and activeFlat.Unit or flat.Unit
                cachedDirectClear = true
                cachedLowCurb = false
                cachedClearance = 16
            end

            if not useCFrame then
                hm.WalkSpeed = (hasLearnedRoute and stuckStage == 0) and 44 or (inCave and 40 or speed)
                local steerDist = math.min(activeFlatDist, 20)
                local targetY = cur.Y < (SEA_Y + 1) and math.max(activeTarget.Y, SEA_Y + 4) or activeTarget.Y
                hm:MoveTo(Vector3.new(cur.X + cachedDir.X * steerDist, targetY, cur.Z + cachedDir.Z * steerDist))
                if hm.FloorMaterial ~= Enum.Material.Air then
                    airJumps = 0
                end
                local onWater = (cur.Y < SEA_Y + 1.5 and lp:GetAttribute("Skill_WaterRunning_Active") == true)
                local needHop = onWater or cachedLowCurb
                local roofWalk = (hasRoofWaypoints and wpIdx < #waypoints) or isInsideSectHall(cur)
                if not inCave and state.autoJumpTravel then
                    if activeTarget.Y > cur.Y + 3.5 or (not roofWalk and ((not cachedDirectClear) or (flatDist > 22 and now - lastJump >= 1.05))) then
                        needHop = true
                    end
                    if not roofWalk and hm.FloorMaterial == Enum.Material.Air and airJumps < 4 and now - lastAirJump >= 0.45
                        and (not cachedDirectClear or activeTarget.Y > cur.Y + 4 or stuckStage >= 1) then
                        lastAirJump = now
                        airJumps = airJumps + 1
                        task.spawn(function()
                            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                            task.wait(0.05)
                            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
                        end)
                    end
                end
                if cachedDirectClear and activeFlatDist >= 26 and flatDist > 26
                    and (inCave or (state.autoJumpTravel and cachedClearance >= 14))
                    and not roofWalk and not cachedLowCurb
                    and math.abs(activeTarget.Y - cur.Y) <= (inCave and 18 or 8)
                    and hm.FloorMaterial ~= Enum.Material.Air
                    and now - lastDash >= (hasLearnedRoute and 1.55 or 1.7)
                    and lp:GetAttribute("IsFlightBoosting") ~= true
                    and lp:GetAttribute("FlightBoostHeld") ~= true
                    and lp:GetAttribute("IsAbsoluteZeroDomainGrowing") ~= true
                    and lp:GetAttribute("IsSoulflameDomainGrowing") ~= true then
                    local dashProbeLen = inCave and 38 or 24
                    local dashOk = not rayCollidable(cur + Vector3.new(0, 2.2, 0), cachedDir * dashProbeLen, wallExclude)
                    if dashOk and inCave then
                        local midFl = rayFloor(cur + cachedDir * 20 + Vector3.new(0, 12, 0), -36, groundExclude)
                        if not midFl or midFl.Position.Y < 480 then
                            dashOk = false
                        end
                    end
                    local dashId = state.dashSkillId or "QiDash"
                    if dashOk and not state.combatBlocking and lp:GetAttribute("IsBlocking") ~= true
                        and (dashId ~= "QiDash" or not isInWaterForDash(hm, root, groundExclude)) then
                        lastDash = now
                        state.lastSkillUse[dashId] = now
                        local lv, rv = root.CFrame.LookVector, root.CFrame.RightVector
                        local f = cachedDir:Dot(Vector3.new(lv.X, 0, lv.Z))
                        local rt = cachedDir:Dot(Vector3.new(rv.X, 0, rv.Z))
                        local dStr = math.abs(f) >= math.abs(rt) and (f >= 0 and "Forward" or "Backward") or (rt >= 0 and "Right" or "Left")
                        pcall(function()
                            R.RequestSkill:FireServer(dashId, "Cast", {
                                direction = dStr,
                                lockTarget = nil,
                            })
                        end)
                    end
                end
                if needHop then
                    lastJump = now
                    hm.Jump = true
                end
            else
                local stepSpeed = math.min(speed, 28)
                local maxStep = stepSpeed * math.min(dt, 0.05)
                local stepDir = cachedDir
                local noclipNow = state.autoNoclip or (now < emergencyNoclipUntil)
                local fwdHit = (not noclipNow) and rayCollidable(cur + Vector3.new(0, 1.5, 0), stepDir * 4.5, wallExclude) or nil
                local moveVec
                if fwdHit then
                    local topClimb = (not inCave) and rayFloor(cur + stepDir * 4 + Vector3.new(0, 35, 0), -50, groundExclude) or nil
                    if topClimb and topClimb.Position.Y > cur.Y + 2 and topClimb.Position.Y <= cur.Y + 26 and activeTarget.Y > cur.Y + 6 then
                        moveVec = (stepDir * 0.45 + Vector3.new(0, 0.9, 0)).Unit * maxStep
                    else
                        local rVec = Vector3.new(-stepDir.Z, 0, stepDir.X)
                        local side = (flyCtx.prefSide ~= 0) and (rVec * flyCtx.prefSide) or rVec
                        if rayCollidable(cur + Vector3.new(0, 1.5, 0), side * 5, wallExclude) then
                            side = -side
                        end
                        moveVec = (side * 0.85 + Vector3.new(0, 0.45, 0)).Unit * maxStep
                    end
                elseif noclipNow and math.abs(cur.Y - activeTarget.Y) > 6 and activeFlatDist <= 28 then
                    local toDest = activeTarget - cur
                    moveVec = toDest.Magnitude > maxStep and (toDest.Unit * maxStep) or toDest
                else
                    local step = stepDir * maxStep
                    local nx = cur.X + step.X
                    local nz = cur.Z + step.Z
                    local rayStartY = inCave and (cur.Y + 12) or (math.abs(cur.Y - activeTarget.Y) <= 12 and (math.max(cur.Y, activeTarget.Y) + 7) or math.max(cur.Y + 45, activeTarget.Y + 15))
                    local rayDepth = inCave and -95 or -350
                    local gRay = rayFloor(Vector3.new(nx, rayStartY, nz), rayDepth, groundExclude)
                    local groundY = gRay and gRay.Position.Y or (inCave and cur.Y or SEA_Y)
                    local safeY = inCave and math.max(groundY + 3.2, 495) or math.max(groundY + 3.2, SEA_Y + 2.95)
                    local dy = safeY - cur.Y
                    if activeFlatDist < 20 then
                        local alpha = math.clamp(1 - (activeFlatDist / 20), 0, 1)
                        dy = (safeY + (activeTarget.Y - safeY) * alpha) - cur.Y
                    end
                    moveVec = Vector3.new(step.X, math.clamp(dy, -maxStep, maxStep), step.Z)
                    if moveVec.Magnitude > maxStep then
                        moveVec = moveVec.Unit * maxStep
                    end
                end
                root.AssemblyLinearVelocity = Vector3.zero
                root.CFrame = CFrame.new(cur + moveVec)
            end
        end

        if state.autoRouteMemory and not flying and not noclipActive and stuckStage < 2
            and inCave == inCaveInit then
            local lastRec = recordedPts[#recordedPts]
            local minStep = inCave and 16 or 28
            if hm.FloorMaterial ~= Enum.Material.Air or rayFloor(cur, -8, groundExclude) ~= nil then
                if not lastRec or (cur - lastRec).Magnitude >= minStep then
                    table.insert(recordedPts, cur)
                end
            end
        end

        if now - lastStream > 2.5 then
            lastStream = now
            safeRequestStreamAround(root.Position, 0)
        end

        local progressInterval = inCave and 0.9 or 0.8
        if now - lastProgressT > progressInterval then
            local moved = (root.Position - lastProgressPos).Magnitude
            local minMoved = inCave and 2.5 or 3.5
            if not flying then
                if moved < minMoved and flatDist > 10 then
                    hm.Jump = true
                elseif moved >= 12 and useCFrame and cachedDirectClear then
                    useCFrame = false
                end
            end
            lastProgressT = now
            lastProgressPos = root.Position
        end

        if flying and root.Anchored and (now - flyCtx.lastFlightToggle) < 5.5 then
            anchorT = now
            anchorPos = root.Position
        end
        local stallWindow = flying and 2.0 or 1.8
        if now - anchorT >= stallWindow then
            local anchorDist = (root.Position - anchorPos).Magnitude
            if anchorDist < 6 and fullDist > 6 then
                stuckStage = stuckStage + 1
                if flying then
                    if stuckStage == 1 then
                        if inCave and hasLearnedRoute and wpNodeIds then
                            penalizeRouteEdge(wpNodeIds[wpIdx - 1], wpNodeIds[wpIdx])
                            hasLearnedRoute = false
                            wpNodeIds = nil
                            local cw = computeCaveWaypoints(cur, dest, wallExclude, groundExclude, flying)
                            if cw then hasCaveRoute = true end
                            waypoints = cw or computeGridPath(cur, dest, wallExclude, groundExclude, true, true)
                            wpIdx = 1
                        elseif inCave then
                            if not spliceSmartDetour(cur, true, true) then
                                local cw = computeCaveWaypoints(cur, dest, wallExclude, groundExclude, flying)
                                if cw then hasCaveRoute = true end
                                waypoints = cw or computeGridPath(cur, dest, wallExclude, groundExclude, true, true)
                                wpIdx = 1
                            end
                        else
                            flyCtx.forceClimbUntil = now + 1.4
                        end
                    elseif stuckStage >= 2 and not flyCtx.dismountPending and now - flyCtx.lastFlightToggle > 0.85 then
                        clearFlightAttrs()
                        flyCtx.lastFlightToggle = now
                        flyCtx.dismountPending = true
                        task.spawn(function()
                            pcall(function() ensureFlight(false) end)
                            flyCtx.dismountPending = false
                        end)
                        local cw = inCave and computeCaveWaypoints(cur, dest, wallExclude, groundExclude, flying) or nil
                        if cw then hasCaveRoute = true end
                        waypoints = inCave and (cw or computeGridPath(cur, dest, wallExclude, groundExclude, true, false)) or nil
                        wpIdx = 1
                    end
                elseif stuckStage == 1 then
                    if hasRoofWaypoints and wpIdx < #waypoints and destInSect and not isInsideSectHall(cur) then
                        waypoints = buildDoorInWaypoints(cur)
                        wpIdx = 1
                    elseif hasRoofWaypoints and wpIdx < #waypoints and not destInSect and isInsideSectHall(cur) then
                        waypoints = { SECT_HALL_DOOR[3], SECT_HALL_DOOR[2], SECT_HALL_DOOR[1], dest }
                        wpIdx = 1
                    elseif hasLearnedRoute and wpNodeIds then
                        penalizeRouteEdge(wpNodeIds[wpIdx - 1], wpNodeIds[wpIdx])
                        hasLearnedRoute = false
                        wpNodeIds = nil
                        local cw = inCave and computeCaveWaypoints(cur, dest, wallExclude, groundExclude, flying) or nil
                        if cw then hasCaveRoute = true end
                        waypoints = cw or computeGridPath(cur, dest, wallExclude, groundExclude, inCave, false)
                        wpIdx = 1
                    elseif flatDist <= 22 and cur.Y > dest.Y + 8 and not inCave then
                        local offPt = nil
                        for a = 0, 315, 45 do
                            local r = math.rad(a)
                            local cand = Vector3.new(cur.X + math.cos(r) * 40, dest.Y + 2, cur.Z + math.sin(r) * 40)
                            local cRoof = rayCeiling(cand + Vector3.new(0, 1.5, 0), 120, groundExclude) or rayFloor(cand + Vector3.new(0, 120, 0), -110, groundExclude)
                            local fl = rayFloor(cand + Vector3.new(0, 14, 0), -36, groundExclude)
                            if (not cRoof or cRoof.Position.Y <= dest.Y + 8) and fl and fl.Position.Y <= dest.Y + 8
                                and not rayCollidable(cur + Vector3.new(0, 2, 0), Vector3.new(math.cos(r) * 40, 0, math.sin(r) * 40), wallExclude) then
                                offPt = Vector3.new(cand.X, fl.Position.Y + 2, cand.Z)
                                break
                            end
                        end
                        waypoints = offPt and {offPt, dest} or (landDest ~= dest and {landDest, dest} or nil)
                        wpIdx = 1
                        if not waypoints then useCFrame = true end
                    else
                        if inCave and hasCaveRoute and waypoints and wpIdx < #waypoints then
                            local nextChamber = waypoints[wpIdx]
                            local hopWps = computeGridPath(cur, nextChamber, wallExclude, groundExclude, inCave)
                            if hopWps then
                                for ri = #hopWps, 1, -1 do
                                    table.insert(waypoints, wpIdx, hopWps[ri])
                                end
                            else
                                useCFrame = true
                            end
                        else
                            local newWps = computeGridPath(cur, dest, wallExclude, groundExclude, inCave)
                            if newWps then
                                waypoints = newWps
                                wpIdx = 1
                            else
                                if not inCave then waypoints = nil end
                                useCFrame = true
                            end
                        end
                    end
                    lastScan = 0
                elseif stuckStage == 2 then
                    if not inCave then
                        waypoints = nil
                    elseif not (waypoints and wpIdx <= #waypoints) then
                        waypoints = computeCaveWaypoints(cur, dest, wallExclude, groundExclude, flying)
                        if waypoints then hasCaveRoute = true end
                        wpIdx = 1
                    end
                    if flatDist <= 24 and cur.Y > dest.Y + 8 and not inCave then
                        useCFrame = true
                        emergencyNoclipUntil = now + 2.5
                    elseif not useCFrame then
                        useCFrame = true
                    else
                        flyCtx.prefSide = (flyCtx.prefSide ~= 0) and -flyCtx.prefSide or 1
                        wallHitDist = flatDist
                    end
                    lastScan = 0
                elseif stuckStage >= 3 then
                    emergencyNoclipUntil = now + 2.5
                    useCFrame = true
                    flyCtx.prefSide = (flyCtx.prefSide ~= 0) and -flyCtx.prefSide or 1
                    lastScan = 0
                end
            elseif anchorDist >= 9 then
                stuckStage = 0
            end
            anchorT = now
            anchorPos = root.Position
        end
    end)

    local evadeTriggered = false
    while not done and not travelClosed do
        touchLoopBeat()
        local nowLoop = os.clock()
        if nowLoop - travelStart > (flyWasActive and 65 or 45) then
            done = true
            break
        end
        local gEv = (not state.evadingDanger) and (getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded)
        if gEv and (nowLoop - (state.lastTravelDangerChk or 0) >= 0.35) then
            state.lastTravelDangerChk = nowLoop
            if gEv(state.activeFightMob, {travelCheck = true, dest = dest, dryRun = true}) then
                evadeTriggered = true
                done = true
                break
            end
        end
        maybeAutoCaveFlightFloatingSword()
        task.wait(0.05)
    end
    steerAim = nil
    if travelClosed and not done then return false end
    cleanupTravel()
    if evadeTriggered then
        local gEv = getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded
        if gEv then
            gEv(state.activeFightMob, {travelCheck = true, dest = dest})
        end
        if isFlyingNow() then ensureFlight(false) end
        pcall(function()
            if not isInTrialOrBreakthrough() then
                hum.WalkSpeed = prevWalkSpeed
                if hrp and hrp.Parent then hum:MoveTo(hrp.Position) end
            end
        end)
        return false
    end
    local dt0 = os.clock()
    while flyCtx.dismountPending and os.clock() - dt0 < 1.9 do
        task.wait(0.03)
    end
    local _, humLand, hrpLand = getChar()
    if isFlightBusyOrResidual(humLand, hrpLand) then
        ensureFlight(false)
    end
    pcall(function()
        local _, hNow, rNow = getChar()
        if hNow then hum = hNow end
        if rNow then hrp = rNow end
        if not isInTrialOrBreakthrough() then
            hum.WalkSpeed = prevWalkSpeed
            if hrp and hrp.Parent then
                if flyWasActive then hrp.AssemblyLinearVelocity = Vector3.zero end
                hum:MoveTo(hrp.Position)
            end
        end
    end)
    local lastPt = recordedPts[#recordedPts]
    if state.autoRouteMemory and #recordedPts >= 2 and (not inCaveInit or not flyWasActive) and not (inSectInit or destInSect) then
        if arrived and (dest - p0).Magnitude >= 40 then
            if not rayCollidable(lastPt + Vector3.new(0, 2, 0), dest - lastPt, wallExclude) then
                table.insert(recordedPts, dest)
            end
            recordLearnedRoute(recordedPts, inCaveInit, wallExclude, groundExclude)
        elseif not arrived and #recordedPts >= 5 and (lastPt - p0).Magnitude >= 80 and hum and hum.Health > 0 then
            recordLearnedRoute(recordedPts, inCaveInit, wallExclude, groundExclude)
        end
    end
    if arrived then
        local rushing = state.rushMountUntil and os.clock() < state.rushMountUntil
        if flyWasActive then
            if not rushing then task.wait(0.2) end
            local _, hm2, r2 = getChar()
            local walkTol = rushing and 8.5 or 5.5
            if hm2 and r2 and (r2.Position - dest).Magnitude > walkTol then
                local st = os.clock()
                while state.running and state.autoQuest and r2 and r2.Parent and (r2.Position - dest).Magnitude > walkTol and os.clock() - st < 1.2 do
                    hm2:MoveTo(dest)
                    task.wait(0.05)
                end
                if hm2 and r2 and r2.Parent then hm2:MoveTo(r2.Position) end
            end
        elseif not rushing then
            task.wait(0.25)
        end
    end
    rescueIfUnderground(dest)
    return arrived
end

local function finishDialogue(timeout)
    local pg = lp:FindFirstChild("PlayerGui")
    local dlg = pg and pg:FindFirstChild("Dialogue")
    if not dlg then return false end
    local t0 = os.clock()
    while not dlg.Enabled and os.clock() - t0 < (timeout or 1.5) do
        task.wait(0.05)
    end
    if not dlg.Enabled then return false end
    local cont = dlg:FindFirstChild("DialogueContinueHitbox", true)
    local btn1 = dlg:FindFirstChild("Dialogue Button 1", true)
    local btn1Hit = btn1 and btn1:FindFirstChild("DialogueChoiceHitbox")
    for _ = 1, 25 do
        if not dlg.Enabled or not state.running then break end
        if btn1 and btn1.Visible and btn1Hit then
            pcall(function() firesignal(btn1Hit.Activated) end)
        elseif cont then
            pcall(function() firesignal(cont.Activated) end)
        end
        task.wait(0.15)
    end
    return true
end

local function triggerPrompt(prompt, offset, fastRush)
    if not prompt or not prompt.Parent then return false end
    local pPos = prompt.Parent:IsA("BasePart") and prompt.Parent.Position
        or (prompt.Parent:IsA("Attachment") and prompt.Parent.WorldPosition)
        or (prompt.Parent:IsA("Model") and prompt.Parent:GetPivot().Position)
    if not pPos then return false end

    local prefOff = offset or Vector3.new(0, 1.5, -3.5)
    local dest = pPos + prefOff
    local actLim = math.min((tonumber(prompt.MaxActivationDistance) or 10) - 0.8, 9)
    local _, hum0, hrp = getChar()
    if not hrp then return false end
    if (hrp.Position - pPos).Magnitude <= actLim + 6 and isFlightBusyOrResidual(hum0, hrp) then
        ensureFlight(false)
        _, hum0, hrp = getChar()
        if not hrp then return false end
    end
    if (hrp.Position - pPos).Magnitude > actLim then
        local promptStop = nil
        if fastRush then
            promptStop = function()
                if not prompt or not prompt.Parent or not prompt.Enabled then return true end
                local _, _, rNow = getChar()
                return rNow ~= nil and (rNow.Position - pPos).Magnitude <= actLim
            end
        end
        if not travelTo(dest, promptStop) then
            _, _, hrp = getChar()
            if not hrp or (hrp.Position - pPos).Magnitude > math.min((tonumber(prompt.MaxActivationDistance) or 10) - 0.4, 9.6) then
                return false
            end
        end
    end

    local _, hum1, hrp1 = getChar()
    hrp = hrp1
    if not hrp then return false end
    if isFlightBusyOrResidual(hum1, hrp) then
        ensureFlight(false)
        _, hum1, hrp = getChar()
        if not hrp then return false end
    end
    local maxTriggerRange = math.min((tonumber(prompt.MaxActivationDistance) or 10) - 0.3, 9.7)
    if (hrp.Position - pPos).Magnitude > maxTriggerRange then
        if hum1 and hum1.Parent then
            local walkT = os.clock()
            while state.running and hrp and hrp.Parent and hum1 and hum1.Parent
                and (hrp.Position - pPos).Magnitude > actLim and os.clock() - walkT < 1.4 do
                hum1:MoveTo(dest)
                task.wait(0.05)
            end
            if hrp and hrp.Parent and hum1 and hum1.Parent then hum1:MoveTo(hrp.Position) end
        end
        if not hrp or (hrp.Position - pPos).Magnitude > maxTriggerRange then
            travelTo(dest, nil)
            _, hum1, hrp = getChar()
            if not hrp then return false end
            if isFlightBusyOrResidual(hum1, hrp) then ensureFlight(false) end
            _, hum1, hrp = getChar()
            if not hrp or (hrp.Position - pPos).Magnitude > maxTriggerRange then return false end
        end
    end
    if isFlyingNow() then return false end

    if not fastRush then
        local shown = false
        local c = ProximityPromptService.PromptShown:Connect(function(p)
            if p == prompt then shown = true end
        end)

        if Vector3.new(pPos.X - hrp.Position.X, 0, pPos.Z - hrp.Position.Z).Magnitude > 0.2 then
            workspace.CurrentCamera.CFrame = CFrame.lookAt(hrp.Position + Vector3.new(0, 3, -5), pPos)
        end
        local t = os.clock()
        while not (shown or prompt.Enabled == false) and os.clock() - t < 0.7 do
            task.wait(0.05)
        end
        c:Disconnect()
    end

    if not prompt.Enabled then return false end
    local prevStation = lp:GetAttribute("CurrentTrainingStation")
    local prevType = lp:GetAttribute("TrainingType")
    local prevShrineOpen = lp:GetAttribute("ShrinePanelOpen")
    local pg = lp:FindFirstChild("PlayerGui")
    local dlg = pg and pg:FindFirstChild("Dialogue")

    fireproximityprompt(prompt)
    local holdDur = tonumber(prompt.HoldDuration) or 0
    if holdDur > 0 then
        task.wait(0.15)
        local triggered = (lp:GetAttribute("CurrentTrainingStation") ~= prevStation)
            or (lp:GetAttribute("TrainingType") ~= prevType)
            or (lp:GetAttribute("ShrinePanelOpen") ~= prevShrineOpen)
            or (dlg and dlg.Enabled == true)
        if not triggered and prompt.Enabled and prompt.Parent then
            pcall(function() prompt:InputHoldBegin() end)
            task.wait(holdDur + 0.15)
            pcall(function() prompt:InputHoldEnd() end)
        end
    end
    return true
end

do
    local e = getgenv and getgenv().__TocEnv
    if not e and getgenv then
        e = {}
        getgenv().__TocEnv = e
    end
    if e then
        e.travelTo = travelTo
        e.triggerPrompt = triggerPrompt
    end
end

local function findCaveArchPrompt(wantExit)
    if not wantExit then
        local props = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Props")
        local arch = props and props:FindFirstChild("Other") and props.Other:FindFirstChild("CaveArch")
        local pr = arch and arch:FindFirstChildWhichIsA("ProximityPrompt", true)
        if pr then return pr end
    else
        local cave = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("Cave")
        local arches = cave and cave:FindFirstChild("Arches")
        local grottoArch = arches and arches:FindFirstChild("GrottoArch")
        local abyssArch = arches and arches:FindFirstChild("AbyssArch")
        local gPr = grottoArch and grottoArch:FindFirstChildWhichIsA("ProximityPrompt", true)
        local aPr = abyssArch and abyssArch:FindFirstChildWhichIsA("ProximityPrompt", true)
        if aPr and gPr then
            local _, _, hrp = getChar()
            local p = hrp and hrp.Position
            if p and isCavePos(p) and ((p.X <= -24040 and p.Z >= 35) or (p.Z >= 640 and p.X <= -23850)) then
                return aPr
            end
            return gPr
        end
        if gPr then return gPr end
        if aPr then return aPr end
        if cave then
            for _, d in ipairs(cave:GetDescendants()) do
                if d:IsA("ProximityPrompt") then
                    local act = tostring(d.ActionText):lower()
                    if act:find("exit") or act:find("leave") or d.Name == "CavePrompt" then
                        return d
                    end
                end
            end
        end
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            local act = tostring(d.ActionText):lower()
            local obj = tostring(d.ObjectText):lower()
            if wantExit then
                if (act:find("exit") or act:find("leave")) and (obj:find("grotto") or obj:find("cave") or d:GetFullName():find("Cave")) then
                    return d
                end
            elseif act:find("enter") and obj:find("grotto") then
                return d
            end
        end
    end
    return nil
end

ensureCaveState = function(wantInCave, stopCond)
    if (lp:GetAttribute("InCave") == true) == wantInCave and ProximityPromptService.Enabled then
        return true
    end
    local function caveReady(expected)
        local _, _, hrp = getChar()
        if not hrp or hrp.Anchored or not ProximityPromptService.Enabled then return false end
        local inC = lp:GetAttribute("InCave") == true
        return inC == expected
    end
    if wantInCave then
        state.statusText = "Heading to Nine Bends Grotto entrance..."
        local pr = findCaveArchPrompt(false)
        local enterPos = getPromptPos(pr) or CAVE_ENTRANCE_POS
        local _, _, hrpGate = getChar()
        if hrpGate and ((hrpGate.Position - enterPos).Magnitude > 22 or hrpGate.Position.Y > enterPos.Y + 14) then
            travelTo(enterPos + Vector3.new(0, 2, 22), stopCond, true)
            ensureFlight(false)
        end
        if not travelTo(enterPos + Vector3.new(0, 1.5, 0), stopCond, true) then
            return false
        end
        pr = findCaveArchPrompt(false)
        if pr and triggerPrompt(pr, Vector3.new(0, 1.5, 0)) then
            state.statusText = "Entering Nine Bends Grotto..."
            local t0 = os.clock()
            while state.running and state.autoQuest and os.clock() - t0 < 25 do
                if caveReady(true) then
                    task.wait(0.5)
                    return true
                end
                task.wait(0.15)
            end
        end
        return caveReady(true)
    else
        state.statusText = "Exiting Nine Bends Grotto..."
        local pr = findCaveArchPrompt(true)
        local exitPos = getPromptPos(pr) or Vector3.new(-24101, 608, -2)
        if not travelTo(exitPos, stopCond, true) then
            return false
        end
        pr = findCaveArchPrompt(true)
        if pr and triggerPrompt(pr, Vector3.new(0, 1.5, 0)) then
            state.statusText = "Leaving Nine Bends Grotto..."
            local t0 = os.clock()
            while state.running and state.autoQuest and os.clock() - t0 < 25 do
                if caveReady(false) then
                    task.wait(0.5)
                    return true
                end
                task.wait(0.15)
            end
        end
        return caveReady(false)
    end
end

local function talkToNpc(npcName)
    finishDialogue(0.1)
    state.statusText = "Talking to " .. tostring(npcName)
    local npc = workspace.World1.NPCs:FindFirstChild(npcName)
    if not npc and workspace.World1:FindFirstChild("TribulationNPCs") then
        npc = workspace.World1.TribulationNPCs:FindFirstChild(npcName)
    end
    if not npc and isInCaveNow() then
        ensureCaveState(false)
        task.wait(0.4)
        npc = workspace.World1.NPCs:FindFirstChild(npcName)
        if not npc and workspace.World1:FindFirstChild("TribulationNPCs") then
            npc = workspace.World1.TribulationNPCs:FindFirstChild(npcName)
        end
    end
    if not npc then return false end
    state.statusText = "Talking to " .. tostring(npcName)
    local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
    if not prompt then return false end
    if triggerPrompt(prompt, Vector3.new(0, 1.5, -4)) then
        finishDialogue(2.0)
        task.wait(0.35)
        return true
    end
    return false
end

-- Claim all ready Daily & Playtime rewards
local function claimAllRewards()
    if not state.autoUpgrade or isInTrialOrBreakthrough() then return end
    if os.clock() - state.lastRewardCheck < 45 then return end
    state.lastRewardCheck = os.clock()

    local ok, rs = safeInvoke(R.GetRewardsState, 5.5)
    if not ok or type(rs) ~= "table" then return end

    if rs.daily and not rs.daily.claimedToday then
        safeInvoke(R.ClaimReward, 5.5, "Daily", rs.daily.current)
        task.wait(1.1)
    end

    if rs.playtime and type(rs.playtime.claimed) == "table" then
        local secs = tonumber(rs.playtime.seconds) or 0
        local okCfg, cfg = pcall(function() return require(ReplicatedStorage.Modules.RewardsConfig) end)
        if okCfg and cfg and cfg.Playtime then
            for i, entry in ipairs(cfg.Playtime) do
                if not rs.playtime.claimed[i] and secs >= (entry.minutes or 9999) * 60 then
                    safeInvoke(R.ClaimReward, 5.5, "Playtime", i)
                    task.wait(1.15)
                end
            end
        end
    end
end

-- Smart Aptitude Auto-Roller (never downgrades Rare+)
local function autoOptimizeAptitude()
    if not state.autoUpgrade or isInTrialOrBreakthrough() then return end
    local tokens = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("AptitudeAwakeningTokens") and lp.Stats.AptitudeAwakeningTokens.Value or 0
    if tokens <= 0 then return end

    local ok, tState = safeInvoke(R.GetTalentState, 5.5)
    if not ok or type(tState) ~= "table" then return end
    local curRarity = tState.aptitude and tState.aptitude.rarity or "Common"
    local curRank = RARITY_RANK[curRarity] or 1

    local function shouldStop(rank, rem)
        if rank >= 4 then return true end -- Epic+
        if rank >= 3 and rem < 10 then return true end -- Rare when <10 tokens
        if rank >= 2 and rem <= 2 then return true end -- Uncommon on last 2 tokens
        return false
    end

    if shouldStop(curRank, tokens) then return end

    leaveStation()
    state.statusText = "Rolling Aptitude (" .. tokens .. " tokens)..."
    while state.running and state.autoUpgrade and tokens > 0 and not shouldStop(curRank, tokens) do
        touchLoopBeat()
        state.lastAptRoll = nil
        R.RequestRollAptitude:FireServer()
        local t = os.clock()
        while not state.lastAptRoll and os.clock() - t < 4.5 do
            task.wait(0.05)
        end
        local res = state.lastAptRoll
        if not res or not res.success or type(res.result) ~= "table" then
            task.wait(1.2)
            break
        end
        curRarity = res.result.rarity or curRarity
        curRank = RARITY_RANK[curRarity] or 1
        tokens = lp.Stats.AptitudeAwakeningTokens.Value
        state.statusText = string.format("Rolled %s (%s)!", tostring(res.result.displayName), curRarity)
        local readyAt = res.state and tonumber(res.state.rollReadyAt) or 0
        local waitSec = math.max(0.25, readyAt - workspace:GetServerTimeNow() + 0.3)
        task.wait(waitSec)
    end
end

-- Equip best Roots with context-aware Main Slot (100% power) + top Support Slots (25% share)
local function equipBestRoots(context)
    local ok, rState = safeInvoke(R.GetRootState, 5.5)
    if not ok or type(rState) ~= "table" then return end
    local unlockedSlots = tonumber(rState.unlockedSlots) or 1
    local ownedList = {}
    for rootId, owned in pairs(rState.ownedRoots or {}) do
        if owned then
            local info = rState.roots and rState.roots[rootId]
            local qM = info and tonumber(info.qiMultiplier) or 1
            local pM = info and tonumber(info.physiqueMultiplier) or 1
            local eM = info and tonumber(info.manualExpMultiplier) or 1
            local mainScore, supScore
            if context == "Physique" then
                mainScore = pM * 100 + qM * 15 + eM * 5
                supScore = pM * 100 + eM * 12 + qM * 5
            elseif context == "Qi" then
                mainScore = qM * 100 + pM * 15 + eM * 5
                supScore = qM * 100 + eM * 12 + pM * 5
            else
                mainScore = (pM + qM) * 60 + eM * 5
                supScore = mainScore
            end
            table.insert(ownedList, {id = rootId, mainScore = mainScore, supScore = supScore})
        end
    end
    if #ownedList == 0 then return end

    table.sort(ownedList, function(a, b) return a.mainScore > b.mainScore end)
    local mainPick = table.remove(ownedList, 1)
    table.sort(ownedList, function(a, b) return a.supScore > b.supScore end)
    table.insert(ownedList, 1, mainPick)

    local equipped = rState.equippedRoots or {}
    for slot = 1, unlockedSlots do
        local best = ownedList[slot]
        if best and equipped[tostring(slot)] ~= best.id and equipped[slot] ~= best.id then
            safeInvoke(R.EquipRoot, 5.5, best.id, slot)
            task.wait(0.15)
        end
    end
end

-- Auto Equip Best Title for current context ("Qi", "Physique", "Combat", "Stones")
local function autoEquipBestTitle(context, targetMeta)
    if not state.autoUpgrade or isInTrialOrBreakthrough() then return end
    local tKey = (type(targetMeta) == "table" and targetMeta.key) or tostring(context)
    local now = os.clock()
    if state.lastTitleContext == context and state.lastTitleTargetKey == tKey and now - (state.lastTitleCheck or 0) < 20 then return end
    state.lastTitleCheck = now
    state.lastTitleContext = context
    state.lastTitleTargetKey = tKey

    local getR = R.GetTitleState or Remotes:FindFirstChild("GetTitleState")
    local sbR = R.SetBonusTitle or Remotes:FindFirstChild("SetBonusTitle")
    local eqR = R.EquipTitle or Remotes:FindFirstChild("EquipTitle")
    local applyR = sbR or eqR
    if not getR or not applyR then return end

    local ts = state.cachedTitleState
    if type(ts) ~= "table" or type(ts.owned) ~= "table" or (now - (state.lastTitleFetchAt or 0) >= 45) then
        local ok, fresh = safeInvoke(getR, 5.5)
        if ok and type(fresh) == "table" and type(fresh.owned) == "table" then
            state.cachedTitleState = fresh
            state.lastTitleFetchAt = os.clock()
            ts = fresh
        elseif type(ts) ~= "table" or type(ts.owned) ~= "table" then
            return
        end
    end

    local okCfg, TitleConfig = pcall(function() return require(ReplicatedStorage.Modules.TitleConfig) end)
    if not okCfg or type(TitleConfig) ~= "table" or type(TitleConfig.Titles) ~= "table" then return end

    local bestId, bestScore = nil, -1
    for id, isOwned in pairs(ts.owned) do
        if isOwned then
            local info = TitleConfig.Titles[id]
            local b = info and info.bonus
            local s = 0
            if type(b) == "table" then
                local amt = tonumber(b.amount) or 0
                if b.kind == "cultivation" then
                    s = (context == "Combat" or context == "Stones") and (amt * 35) or (amt * 300)
                elseif b.kind == "qiGain" then
                    s = (context == "Qi") and (amt * 260) or (amt * 60)
                elseif b.kind == "physiqueGain" then
                    s = (context == "Physique") and (amt * 260) or (amt * 60)
                elseif b.kind == "damage" then
                    if context == "Combat" then
                        local w
                        if b.target == "All" then
                            w = 240
                        elseif type(targetMeta) == "table" then
                            if b.target == "Bosses" then w = targetMeta.isBoss and 260 or 0
                            elseif b.target == "Mobs" then w = (not targetMeta.isBoss) and 260 or 0
                            else w = targetMeta[b.target] and 290 or 0 end
                        else
                            w = (b.target == "Mobs" and 160) or (b.target == "Bosses" and 150) or 110
                        end
                        s = amt * w
                    else
                        s = amt * ((b.target == "All") and 40 or 10)
                    end
                elseif b.kind == "maxHealth" then
                    s = (context == "Combat") and (amt * 90) or (amt * 35)
                elseif b.kind == "spiritStones" then
                    s = (context == "Stones") and (amt * 350) or (amt * 50)
                end
            end
            if s > bestScore then
                bestScore = s
                bestId = id
            end
        end
    end

    local curActive = sbR and (ts.bonus or ts.equipped) or ts.equipped
    if bestId and bestId ~= curActive then
        if os.clock() - (state.lastTitleRemoteAt or 0) < 1.6 then
            state.lastTitleCheck = os.clock() - 17
            return
        end
        state.lastTitleRemoteAt = os.clock()
        local eqOk, eqRet = safeInvoke(applyR, 5.5, bestId)
        if eqOk and eqRet then
            if sbR then
                ts.bonus = bestId
            else
                ts.equipped = bestId
            end
        else
            state.lastTitleCheck = os.clock() - 16
        end
    end
end

-- Auto Awaken / Refine / Equip Best Bloodline (at Nine Bends Grotto BloodlineAltar)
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
        -- Only make a dedicated Grotto trip when awakening a new Bloodline or refining >= 5 purity on active bloodline
        if not needAwaken and not needPurify then return end
        if not ensureCaveState(true) then return end
    end

    local _, _, hrp = getChar()
    if not hrp then return end
    if (hrp.Position - altarPos).Magnitude > 14 then
        -- While already deep in Nine Bends Grotto fighting mobs, only detour to altar for awakening/switching or >= 5 purity batch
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

-- Auto Awaken Roots remotely without traveling to the altar (uses "Anywhere" when unlocked, falls back to remote invoke without walking)
local function autoOptimizeRoots(forceVisit, context)
    if not state.autoUpgrade or isInTrialOrBreakthrough() then return end
    if lp:GetAttribute("TrainingType") == "RootAwakening" then return end
    local tokens = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("RootAwakeningTokens") and lp.Stats.RootAwakeningTokens.Value or 0
    local essence = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("RootEssence") and lp.Stats.RootEssence.Value or 0
    if tokens <= 0 and essence < 10 then
        equipBestRoots(context)
        return
    end

    local useAnywhere = state.rootAnywhereUnlocked
    local infoR = R.RootAltarInfo or Remotes:FindFirstChild("RootAltarInfo")
    if useAnywhere == nil or (not useAnywhere and os.clock() - (state.rootAnywhereCheckedAt or 0) >= 60) then
        state.rootAnywhereCheckedAt = os.clock()
        if infoR then
            local okI, rInfo = safeInvoke(infoR, 5.5, "Anywhere")
            if okI and type(rInfo) == "table" and rInfo.unlocked == true then
                useAnywhere = true
                state.rootAnywhereUnlocked = true
            else
                useAnywhere = false
                state.rootAnywhereUnlocked = false
            end
        end
    end

    local altarPart = not useAnywhere and (workspace:FindFirstChild("Altar") and workspace.Altar:FindFirstChild("AltarStation") and workspace.Altar.AltarStation:FindFirstChild("Interaction")) or nil
    local targetArg = useAnywhere and "Anywhere" or altarPart
    if not targetArg then
        equipBestRoots(context)
        return
    end
    if not useAnywhere and not forceVisit and tokens < 2 and essence < 20 then
        equipBestRoots(context)
        return
    end

    local prevStatus = state.statusText
    state.statusText = useAnywhere and "Awakening Spiritual Roots (Anywhere)..." or "Awakening Spiritual Roots..."
    local fails = 0
    local batchRolls = 0
    while state.running and state.autoUpgrade and not isInTrialOrBreakthrough() and batchRolls < 45 do
        touchLoopBeat()
        local tok = lp.Stats.RootAwakeningTokens.Value
        local ess = lp.Stats.RootEssence.Value
        local mode = (tok > 0 and "Token") or (ess >= 10 and "Essence") or nil
        if not mode then break end
        local ok, succ, resTbl = safeInvoke(R.RootAltarAwaken, 5.5, targetArg, mode)
        if ok and succ then
            fails = 0
            batchRolls = batchRolls + 1
            if useAnywhere then
                local pace = type(resTbl) == "table" and tonumber(resTbl.pace) or 1.25
                task.wait(math.clamp(pace + 0.1, 0.25, 3.0))
            else
                local wtR = os.clock()
                while lp:GetAttribute("TrainingType") == "RootAwakening" and os.clock() - wtR < 4.5 do
                    touchLoopBeat()
                    task.wait(0.2)
                end
                task.wait(1.0)
            end
        else
            fails = fails + 1
            if fails >= 3 then break end
            task.wait(1.4)
        end
    end
    if not useAnywhere then
        pcall(function() R.RootAltarLeave:FireServer() end)
        local wt = os.clock()
        while lp:GetAttribute("TrainingType") == "RootAwakening" and os.clock() - wt < 4 do
            touchLoopBeat()
            task.wait(0.15)
        end
        task.wait(0.3)
    end
    state.statusText = prevStatus
    equipBestRoots(context)
end

-- Auto Test at Heaven-Measuring Stele whenever stats qualify for a higher +All Damage title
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

-- Auto Cleanse/Upgrade Meridians whenever MeridianPoints > 0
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
            -- Skip lure beats completely (pressing on lure fails/penalizes)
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
        -- Wait for in-progress trial (e.g. restored across hot-reload) before triggering another breakthrough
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
    state.stationSkipUntil = state.stationSkipUntil or {}
    local cache = state.knownStations[statType]
    local skipMap = state.stationSkipUntil
    local candidates, safeLoadedTypes, anyLoadedTypes = {}, {}, {}
    local _, _, hrpNow = getChar()
    local refPos = hrpNow and hrpNow.Position
    local dangers = getDangerMobs(nil)
    local nowClk = os.clock()

    local function isNearSuper(pos)
        if not pos then return false end
        for _, dg in ipairs(dangers) do
            if dg.rank == "SuperBoss" and (dg.pos - pos).Magnitude <= 210 then
                return true
            end
        end
        return false
    end

    local function makeSkipKey(prefix, name, pos)
        if pos then
            return string.format("%s:%s@%d,%d", prefix, tostring(name), math.floor(pos.X + 0.5), math.floor(pos.Z + 0.5))
        end
        return prefix .. ":" .. tostring(name)
    end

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
                    local nearSup = isNearSuper(pos)
                    local prev = cache[stType]
                    if not prev or mult > (prev.mult or 0) or (mult == (prev.mult or 0) and not nearSup) then
                        cache[stType] = {
                            stationType = stType, mult = mult, reqR = reqRealm, reqS = reqStage,
                            pos = pos, inCave = isCavePos(pos),
                        }
                    end
                    if (not filterSet or filterSet[stType]) and isReqUnlocked(curRealm, curStage, curVal, reqRealm, reqStage, 0) then
                        anyLoadedTypes[stType] = true
                        if not nearSup then safeLoadedTypes[stType] = true end
                        local sk = makeSkipKey("S", stType, pos)
                        local isSk = (not filterSet) and (nearSup or (skipMap[sk] or 0) > nowClk)
                        table.insert(candidates, {
                            prompt = d, stationType = stType, mult = mult, pos = pos,
                            inCave = isCavePos(pos), nearSuperBoss = nearSup, skipKey = sk, skipped = isSk,
                        })
                    end
                end
            end
        end
    end

    -- Include unstreamed rigs from TrainingStationCatalog so distant or safe instances are never skipped
    local cat = ReplicatedStorage:FindFirstChild("TrainingStationCatalog")
    if cat then
        local catBest = {}
        for _, cfg in ipairs(cat:GetChildren()) do
            local stType = cfg:GetAttribute("StationType")
            local stStat = cfg:GetAttribute("Stat") or cfg:GetAttribute("RealmType")
            if stType and stStat == statType and not safeLoadedTypes[stType] and (not filterSet or filterSet[stType]) then
                local reqR = cfg:GetAttribute("Realm") or 0
                local reqS = cfg:GetAttribute("Stage")
                local reqV = cfg:GetAttribute("RequiredStat") or 0
                local mult = cfg:GetAttribute("Multiplier") or 1
                local pos = toVec3(cfg:GetAttribute("Position"))
                if pos and isReqUnlocked(curRealm, curStage, curVal, reqR, reqS, reqV) then
                    local cave = isCavePos(pos)
                    local nearSup = isNearSuper(pos)
                    local sk = makeSkipKey("S", stType, pos)
                    local isSk = (not filterSet) and (nearSup or (skipMap[sk] or 0) > nowClk)
                    local prev = catBest[stType]
                    local dNew = refPos and (pos - refPos).Magnitude or 0
                    local dPrev = prev and refPos and (prev.pos - refPos).Magnitude or math.huge
                    local betterSafe = prev and (not isSk and prev.skipped)
                    local sameSafe = prev and (isSk == prev.skipped)
                    if not prev or mult > prev.mult or (mult == prev.mult and (betterSafe or (sameSafe and ((not cave and prev.inCave) or (cave == prev.inCave and dNew < dPrev))))) then
                        catBest[stType] = {
                            stationType = stType, mult = mult, pos = pos, inCave = cave,
                            catalog = true, nearSuperBoss = nearSup, skipKey = sk, skipped = isSk,
                        }
                    end
                end
            end
        end
        for stType, item in pairs(catBest) do
            if not (anyLoadedTypes[stType] and item.skipped) then
                anyLoadedTypes[stType] = true
                table.insert(candidates, item)
            end
        end
    end

    for stType, info in pairs(cache) do
        if not anyLoadedTypes[stType] and (not filterSet or filterSet[stType]) then
            if isReqUnlocked(curRealm, curStage, curVal, info.reqR or 0, info.reqS or 1, 0) then
                local nearSup = isNearSuper(info.pos)
                local sk = makeSkipKey("S", stType, info.pos)
                local isSk = (not filterSet) and (nearSup or (skipMap[sk] or 0) > nowClk)
                table.insert(candidates, {
                    prompt = nil, stationType = stType, mult = info.mult, pos = info.pos,
                    inCave = info.inCave, cached = true, nearSuperBoss = nearSup, skipKey = sk, skipped = isSk,
                })
            end
        end
    end

    -- Include QiAreas / Zone aura spots (e.g. Dao Stele Forest 1.5M, Kun of the Cloud Sea 10M, Coiling Dragon Peak 50M)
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
                            local nearSup = isNearSuper(pos)
                            local sk = makeSkipKey("Z", zn, nil)
                            local isSk = (not filterSet) and (nearSup or (skipMap[sk] or 0) > nowClk)
                            table.insert(candidates, {
                                isZone = true, isRing = (rc ~= nil), areaName = zn, stationType = zn,
                                toolName = toolName, mult = tonumber(pl:GetAttribute("Multiplier")) or 1,
                                pos = pos, inCave = isCavePos(pos), nearSuperBoss = nearSup, skipKey = sk, skipped = isSk,
                            })
                        end
                    end
                end
            end
        end
    end

    table.sort(candidates, function(a, b)
        if (a.skipped == true) ~= (b.skipped == true) then return not a.skipped end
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
    -- TotalQiGain/TotalPhysiqueGain already include active area multipliers when standing in a Zone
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
            -- Killed an alive boss (including cave bosses when ready) for Spirit Stones + OP Drop chance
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

    local expectedTool = (statCap == "Qi") and "Qi Gathering" or "Body Tempering"
    if readCurProgress() >= 1 and os.clock() - (state.lastCharSpawnAt or 0) < 3.5 and not hasTrainingTool(expectedTool) then
        local wtT = os.clock()
        while state.running and os.clock() - wtT < 1.2 and not hasTrainingTool(expectedTool) do
            task.wait(0.05)
        end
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
            local markerNearSup = false
            if markerCand.pos then
                for _, dg in ipairs(getDangerMobs(nil)) do
                    if dg.rank == "SuperBoss" and (dg.pos - markerCand.pos).Magnitude <= 210 then
                        markerNearSup = true
                        break
                    end
                end
            end
            local best = cands[1]
            local canUpgrade = preferBest or filterSet == nil or (filterSet and best and filterSet[best.stationType])
            if best and not best.skipped and canUpgrade and (markerNearSup or best.mult > markerCand.mult) then
                return best, false, cands
            end
            return markerCand, false, cands
        end
        if cands[1] then
            return cands[1], false, cands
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

    local chosen, sawLocked, candList = findChosenStation()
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
            chosen, sawLocked, candList = findChosenStation()
            if not chosen and sawLocked then
                state.stationLockCooldown[cdKey] = os.clock() + 20
            end
        end
    end

    local usedFallback = false
    if not chosen and (filterSet or markerPath) then
        local fb = getUnlockedStations(statCap, nil)
        chosen = fb[1]
        candList = fb
        usedFallback = true
    end
    if not chosen then
        state.rushMountUntil = nil
        state.statusText = "No unlocked " .. statCap .. " station!"
        task.wait(1)
        return false
    end

    local queue = {}
    local seenCand = {}
    local function pushCand(item)
        if not item then return end
        local k = item.skipKey or (tostring(item.stationType) .. "@" .. tostring(item.pos))
        if not seenCand[k] then
            seenCand[k] = true
            table.insert(queue, item)
        end
    end
    pushCand(chosen)
    if (not filterSet) or usedFallback then
        for _, item in ipairs(candList or {}) do
            pushCand(item)
            if #queue >= 3 then break end
        end
    end

    local mountedStation = false
    for _, cand in ipairs(queue) do
        if not state.running or not state.autoQuest or isInTrialOrBreakthrough() or stopCond() then
            state.rushMountUntil = nil
            return false
        end
        chosen = cand
        local function markSkip()
            local _, hChk = getChar()
            if not filterSet and chosen.skipKey and state.running and state.autoQuest and hChk and hChk.Health > 0
                and not isInTrialOrBreakthrough() and not (stopCond and stopCond()) then
                state.stationSkipUntil = state.stationSkipUntil or {}
                state.stationSkipUntil[chosen.skipKey] = os.clock() + 12
            end
        end
        if chosen.isZone then
            if chosen.pos and not isCavePos(chosen.pos) then
                armStationRush(chosen.pos)
            else
                state.rushMountUntil = nil
            end
            local okZone = trainWithTool(chosen.toolName, chosen.pos, stopCond, chosen, usedFallback and nil or filterSet, preferBest or usedFallback or (filterSet == nil))
            if okZone then
                return true
            end
            markSkip()
        else
            local candReady = true
            if (chosen.inCave == true) ~= isInCaveNow() then
                local gEnv = getgenv and getgenv().__TocEnv
                if gEnv and gEnv.ensureCaveState then
                    leaveStation()
                    if not gEnv.ensureCaveState(chosen.inCave == true, stopCond) then
                        candReady = false
                    end
                end
            end
            if candReady and (not chosen.prompt or not chosen.prompt.Parent) then
                if chosen.pos then
                    leaveStation()
                    state.statusText = "Heading to " .. tostring(chosen.stationType or statCap) .. "..."
                    armStationRush(chosen.pos)
                    local reached = travelTo(chosen.pos + Vector3.new(0, 2, 0), stopCond)
                    local _, _, rpNow = getChar()
                    if reached or (rpNow and (rpNow.Position - chosen.pos).Magnitude <= 55) then
                        local wt = os.clock()
                        while os.clock() - wt < 2.5 do
                            local bestMatch, bestMatchDist = nil, math.huge
                            for _, c in ipairs(getUnlockedStations(statCap, nil)) do
                                if c.stationType == chosen.stationType and c.prompt and c.prompt.Parent then
                                    local dMatch = (chosen.pos and c.pos) and (c.pos - chosen.pos).Magnitude or 0
                                    if not bestMatch or ((not c.skipped and bestMatch.skipped) or ((c.skipped == bestMatch.skipped) and dMatch < bestMatchDist)) then
                                        bestMatch = c
                                        bestMatchDist = dMatch
                                    end
                                end
                            end
                            if bestMatch then
                                chosen = bestMatch
                                break
                            end
                            task.wait(0.1)
                        end
                    end
                end
                if not chosen.prompt or not chosen.prompt.Parent then
                    candReady = false
                end
            end
            if candReady then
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
                    if mounted then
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
                    end
                    state.rushMountUntil = nil
                end
                if lp:GetAttribute("CurrentTrainingStation") ~= nil then
                    mountedStation = true
                    break
                end
                local _, hmStuck, rpStuck = getChar()
                if isFlightBusyOrResidual(hmStuck, rpStuck) then
                    ensureFlight(false)
                end
            end
            state.rushMountUntil = nil
            markSkip()
        end
    end

    if not mountedStation or lp:GetAttribute("CurrentTrainingStation") == nil then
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
            elseif not filterSet or preferBest or (filterSet and next(filterSet)) then
                local bestNow = getUnlockedStations(statCap, filterSet)[1]
                if bestNow and not bestNow.skipped and bestNow.mult > (chosen.mult or 1) then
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
        if not travelTo(landPos + Vector3.new(0, 3.5, 0), stopCond) then
            state.rushMountUntil = nil
            return false
        end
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
        state.rushMountUntil = nil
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

    local lastPillT, lastUnlockT, lastUpdT, lastDangerT, zoneInactiveSince, zoneRetryCount = os.clock(), os.clock(), os.clock(), 0, 0, 0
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
        if origPos and zoneInfo and zoneInfo.mult and zoneInfo.mult >= 100 and r2 and not isFlyingNow() and (r2.Position - landPos).Magnitude <= 35 then
            local areaAttr = (statCap == "Qi") and "CurrentQiAreaMultiplier" or "CurrentPhysiqueAreaMultiplier"
            local activeAreaMult = tonumber(lp:GetAttribute(areaAttr)) or 1
            if activeAreaMult < zoneInfo.mult and (lp:GetAttribute("TrainingState") == "Training" or lp:GetAttribute("TrainingState") == "Entering") then
                if zoneInactiveSince == 0 then
                    zoneInactiveSince = nowT
                elseif nowT - zoneInactiveSince >= 1.8 then
                    zoneInactiveSince = nowT
                    zoneRetryCount = zoneRetryCount + 1
                    if zoneRetryCount > 2 then
                        finishTool()
                        return false
                    end
                    pcall(function() h2:UnequipTools() end)
                    safeRequestStreamAround(origPos, 0.35)
                    travelTo(origPos + Vector3.new(0, 2, 0), stopCond)
                    ensureFlight(false)
                    rescueIfUnderground(origPos)
                end
            else
                zoneInactiveSince = 0
                zoneRetryCount = 0
            end
        else
            zoneInactiveSince = 0
        end
        if zoneInfo and zoneInfo.mult and (not zoneFilter or zonePreferBest) and nowT - lastUnlockT > 2.5 then
            lastUnlockT = nowT
            local bestNow = getUnlockedStations(statCap, zoneFilter)[1]
            if bestNow and not bestNow.skipped and bestNow.mult > (zoneInfo.mult or 1) then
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

local function ensureCombatBuffs(inCombat, targetHum)
    local _, hm, hrp = getChar()
    if not hrp or not hm or hm.Health <= 0 or hrp.Anchored or isFlyingNow() or isLegitAnchor() or isInTrialOrBreakthrough() then
        return
    end
    local myHp = hm.MaxHealth
    local nearSuper = false
    for _, dg in ipairs(getDangerMobs(nil)) do
        if dg.rank == "SuperBoss" and (dg.pos - hrp.Position).Magnitude <= 235 then
            nearSuper = true
            break
        end
    end
    if nearSuper then
        if lp:GetAttribute("Skill_SoulflameDomain_Active") == true then
            state.lastDomainToggleAt = math.max(state.lastDomainToggleAt or 0, os.clock() - 0.6)
            fireSkillRemote("SoulflameDomain", "Toggle")
        end
        if lp:GetAttribute("Skill_AbsoluteZeroDomain_Active") == true then
            state.lastDomainToggleAt = math.max(state.lastDomainToggleAt or 0, os.clock() - 0.6)
            fireSkillRemote("AbsoluteZeroDomain", "Toggle")
        end
    end
    if os.clock() - (state.lastCombatBuffCheck or 0) < 1.5 then
        return
    end
    state.lastCombatBuffCheck = os.clock()
    local meta = refreshSkillMeta(true)
    local owned = meta and meta.owned
    if not owned then return end
    local qiEnObj = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("CurrentQiEnergy")
    local maxQiEnObj = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("MaxQiEnergy")
    local hasQiEn = not qiEnObj or not maxQiEnObj or maxQiEnObj.Value <= 0 or qiEnObj.Value >= maxQiEnObj.Value * 0.15
    if owned.QiStrengthening and hasQiEn and lp:GetAttribute("Skill_QiStrengthening_Active") ~= true then
        fireSkillRemote("QiStrengthening", "ToggleForm")
    end
    if inCombat and owned.FloatingSword and os.clock() - (state.lastSkillUse["FloatingSword"] or 0) > 10.5 then
        castSkillFast("FloatingSword", hrp.Position)
    end
    if inCombat and owned.DharmaAvatar and lp:GetAttribute("Skill_DharmaAvatar_Active") ~= true
        and os.clock() - (state.lastSkillUse["DharmaAvatar"] or 0) > 31 then
        state.lastSkillUse["DharmaAvatar"] = os.clock()
        task.spawn(function()
            fireSkillRemote("DharmaAvatar", "Start")
            task.wait(0.55)
            fireSkillRemote("DharmaAvatar", "Stop")
        end)
    end
    local spBusy = lp:GetAttribute("Skill_SpiritualPressure_Active") == true
        or (os.clock() - (state.lastSkillUse["SpiritualPressure"] or 0) < 9.5)
    local targetRatio = (targetHum and targetHum.MaxHealth or 0) / math.max(1, myHp)
    local allowDomain = inCombat and not nearSuper and not spBusy and isCharSkillReady(hm, hrp) and (not targetHum or targetRatio >= 0.35)
    if allowDomain and owned.SoulflameDomain and lp:GetAttribute("Skill_SoulflameDomain_Active") ~= true then
        state.lastDomainToggleAt = os.clock()
        fireSkillRemote("SoulflameDomain", "Toggle")
    end
    if allowDomain and owned.AbsoluteZeroDomain and lp:GetAttribute("Skill_AbsoluteZeroDomain_Active") ~= true then
        state.lastDomainToggleAt = os.clock()
        fireSkillRemote("AbsoluteZeroDomain", "Toggle")
    end
end

local function setCombatBlock(want)
    if want then
        if state.combatBlocking then return end
        if lp:GetAttribute("GuardBroken") == true or lp:GetAttribute("ParryStaggered") == true
            or os.clock() < (state.guardBrokenUntil or 0) then return end
        local stF = lp:FindFirstChild("Stats")
        local cSt = stF and stF:FindFirstChild("CurrentStamina") and tonumber(stF.CurrentStamina.Value) or 100
        local mSt = stF and stF:FindFirstChild("MaxStamina") and math.max(1, tonumber(stF.MaxStamina.Value) or 100) or 100
        if (cSt / mSt) < 0.25 then return end
        state.combatBlocking = true
        pcall(function() R.RequestSkill:FireServer("Block", "Start") end)
    elseif state.combatBlocking or lp:GetAttribute("IsBlocking") == true then
        state.combatBlocking = false
        pcall(function() R.RequestSkill:FireServer("Block", "Stop") end)
    end
end

local function stopCombatBuffs()
    state.activeFightMob = nil
    setCombatBlock(false)
    if lp:GetAttribute("Skill_SoulflameDomain_Active") == true then
        state.lastDomainToggleAt = math.max(state.lastDomainToggleAt or 0, os.clock() - 0.6)
        pcall(function() R.RequestSkill:FireServer("SoulflameDomain", "Toggle") end)
    end
    if lp:GetAttribute("Skill_AbsoluteZeroDomain_Active") == true then
        state.lastDomainToggleAt = math.max(state.lastDomainToggleAt or 0, os.clock() - 0.6)
        pcall(function() R.RequestSkill:FireServer("AbsoluteZeroDomain", "Toggle") end)
    end
end

local SAFEZONE_SHRINE_POS = Vector3.new(1269, 96, -16)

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
