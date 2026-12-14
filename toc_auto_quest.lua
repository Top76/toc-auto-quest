local _prevSt=getgenv().__TocAutoQuestState
local _curLp=game:GetService("Players").LocalPlayer
local _curIbt=_curLp and _curLp:GetAttribute("InBreakthroughTrial")if _prevSt and _prevSt.activeTrial and _curIbt~=nil and _curIbt~=false and _curIbt~=""and _prevSt.activeTrial.trialId==tostring(_curIbt)then
getgenv().__TocSavedTrial=_prevSt.activeTrial
else
getgenv().__TocSavedTrial=nil
end
if _prevSt and _prevSt._travelCleanup then
pcall(_prevSt._travelCleanup)end
if getgenv().__TocActiveTravelCleanups then
for fn in pairs(getgenv().__TocActiveTravelCleanups)do
pcall(fn)end
end
getgenv().__TocActiveTravelCleanups={}if getgenv().__TocAutoQuestStop then
pcall(getgenv().__TocAutoQuestStop)end
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local ProximityPromptService=game:GetService("ProximityPromptService")
local VirtualInputManager=game:GetService("VirtualInputManager")
local HttpService=game:GetService("HttpService")
local CoreGui=game:GetService("CoreGui")
local lp=Players.LocalPlayer
local Remotes=ReplicatedStorage:WaitForChild("Remotes")
local R={GetQuestState=Remotes:WaitForChild("GetQuestState"),QuestDialogueClosed=Remotes:WaitForChild("QuestDialogueClosed"),QuestRewardsClaim=Remotes:WaitForChild("QuestRewardsClaim"),TrainingStationAction=Remotes:WaitForChild("TrainingStationAction"),LeaveTrainingStation=Remotes:WaitForChild("LeaveTrainingStation"),BasicCombatAttack=Remotes:WaitForChild("BasicCombatAttack"),SwordManifest=Remotes:FindFirstChild("SwordManifest"),
RequestSkill=Remotes:WaitForChild("RequestSkill"),GetSkillState=Remotes:WaitForChild("GetSkillState"),GetBreakthroughInfo=Remotes:WaitForChild("GetBreakthroughInfo"),RequestBreakthrough=Remotes:WaitForChild("RequestBreakthrough"),BreakthroughTrial=Remotes:WaitForChild("BreakthroughTrial"),ActiveTrial=Remotes:WaitForChild("ActiveTrial"),GetPillInventory=Remotes:WaitForChild("GetPillInventory"),ActivatePill=Remotes:WaitForChild("ActivatePill"),
SetPillPaused=Remotes:FindFirstChild("SetPillPaused"),GetManualState=Remotes:WaitForChild("GetManualState"),RequestEquipManual=Remotes:WaitForChild("RequestEquipManual"),MerchantRequest=Remotes:WaitForChild("MerchantRequest"),GetMeridianState=Remotes:WaitForChild("GetMeridianState"),RequestCleanseMeridian=Remotes:WaitForChild("RequestCleanseMeridian"),SevenStarsAltar=Remotes:WaitForChild("SevenStarsAltar"),
SetSprinting=Remotes:WaitForChild("SetSprinting"),GetRewardsState=Remotes:WaitForChild("GetRewardsState"),ClaimReward=Remotes:WaitForChild("ClaimReward"),GetTalentState=Remotes:WaitForChild("GetTalentState"),RequestRollAptitude=Remotes:WaitForChild("RequestRollAptitude"),TalentRollResult=Remotes:WaitForChild("TalentRollResult"),AptitudeRevealFinished=Remotes:WaitForChild("AptitudeRevealFinished"),GetRootState=Remotes:WaitForChild("GetRootState"),
EquipRoot=Remotes:WaitForChild("EquipRoot"),RootAltarInfo=Remotes:FindFirstChild("RootAltarInfo"),RootAltarAwaken=Remotes:WaitForChild("RootAltarAwaken"),RootAltarLeave=Remotes:WaitForChild("RootAltarLeave"),EquipTitle=Remotes:FindFirstChild("EquipTitle"),SetBonusTitle=Remotes:FindFirstChild("SetBonusTitle"),GetTitleState=Remotes:FindFirstChild("GetTitleState"),BloodlineRequest=Remotes:FindFirstChild("BloodlineRequest"),
MobActionFX=Remotes:FindFirstChild("MobActionFX"),BlockFX=Remotes:FindFirstChild("BlockFX"),ShowTribulationDialogue=Remotes:FindFirstChild("ShowTribulationDialogue"),FaceHeartDemon=Remotes:FindFirstChild("FaceHeartDemon"),ShrineAction=Remotes:FindFirstChild("ShrineAction"),BlessingAction=Remotes:FindFirstChild("BlessingAction"),SectRequest=Remotes:FindFirstChild("SectRequest"),MiscRequest=Remotes:FindFirstChild("MiscRequest"),
RequestRefineManual=Remotes:FindFirstChild("RequestRefineManual"),BreakthroughResult=Remotes:FindFirstChild("BreakthroughResult"),RealmStageReached=Remotes:FindFirstChild("RealmStageReached"),ManualEquipResult=Remotes:FindFirstChild("ManualEquipResult"),BossAnnouncement=Remotes:FindFirstChild("BossAnnouncement"),Evasive=Remotes:FindFirstChild("Evasive"),GetBossSummons=Remotes:FindFirstChild("GetBossSummons"),
RequestBossSummon=Remotes:FindFirstChild("RequestBossSummon"),YanluoArena=Remotes:FindFirstChild("YanluoArena"),CaveTravel=Remotes:FindFirstChild("CaveTravel"),PathRequest=ReplicatedStorage:FindFirstChild("Paths")and ReplicatedStorage.Paths:FindFirstChild("PathRequest")or nil,PathEvent=ReplicatedStorage:FindFirstChild("Paths")and ReplicatedStorage.Paths:FindFirstChild("PathEvent")or nil,
MiningRequest=ReplicatedStorage:FindFirstChild("Mining")and ReplicatedStorage.Mining:FindFirstChild("MiningRequest")or nil,MiningEvent=ReplicatedStorage:FindFirstChild("Mining")and ReplicatedStorage.Mining:FindFirstChild("MiningEvent")or nil,ForgeRequest=ReplicatedStorage:FindFirstChild("Forging")and ReplicatedStorage.Forging:FindFirstChild("ForgeRequest")or nil,
ForgeEvent=ReplicatedStorage:FindFirstChild("Forging")and ReplicatedStorage.Forging:FindFirstChild("ForgeEvent")or nil,SoulRequest=ReplicatedStorage:FindFirstChild("SoulProjection")and ReplicatedStorage.SoulProjection:FindFirstChild("Request")or nil,SoulEvent=ReplicatedStorage:FindFirstChild("SoulProjection")and ReplicatedStorage.SoulProjection:FindFirstChild("Event")or nil,GhostMarketRequest=Remotes:FindFirstChild("GhostMarketRequest"),
OpenGhostMarket=Remotes:FindFirstChild("OpenGhostMarket"),WinterRequest=ReplicatedStorage:FindFirstChild("WinterFortune")and ReplicatedStorage.WinterFortune:FindFirstChild("Request")or nil,FallenRiftRequest=ReplicatedStorage:FindFirstChild("FallenRift")and ReplicatedStorage.FallenRift:FindFirstChild("Request")or nil,FallenRiftEvent=ReplicatedStorage:FindFirstChild("FallenRift")and ReplicatedStorage.FallenRift:FindFirstChild("Event")or nil,
SoulCultRequest=ReplicatedStorage:FindFirstChild("SoulCultivation")and ReplicatedStorage.SoulCultivation:FindFirstChild("Request")or nil,SoulCultEvent=ReplicatedStorage:FindFirstChild("SoulCultivation")and ReplicatedStorage.SoulCultivation:FindFirstChild("Event")or nil,VoidTear=Remotes:FindFirstChild("VoidTear"),RelicRequest=Remotes:FindFirstChild("RelicRequest"),}
local RARITY_RANK={Common=1,Uncommon=2,Rare=3,Epic=4,Legendary=5,Mythic=6,Secret=6,Divine=7}
local PILL_DEFS={{id="JadePill",name="Jade Pill",rarity="Common",mult=1.5,stat="Qi",dur=300},{id="IcePill",name="Ice Pill",rarity="Uncommon",mult=1.5,stat="Physique",dur=300},{id="FirePill",name="Fire Pill",rarity="Rare",mult=2,stat="Physique",dur=300},{id="LightningPill",name="Lightning Pill",rarity="Epic",mult=2,stat="Qi",dur=300},{id="MysticPill",name="Mystic Pill",rarity="Legendary",mult=2.5,stat="Both",dur=600},
{id="FortunePill",name="Fortune Pill",rarity="Mythic",mult=3,stat="Both",dur=900},}
local PILL_BY_ID={}for _,pd in ipairs(PILL_DEFS)do
PILL_BY_ID[pd.id]=pd
end
local CHEST_TIER_DEFS={{key="T1",tier=1,name="Mortal",label="[T1] Mortal",jade=false,color={185,190,200}},{key="T2",tier=2,name="Spirit",label="[T2] Spirit",jade=false,color={95,205,125}},{key="T3",tier=3,name="Earth",label="[T3] Earth ★Jade",jade=true,color={80,175,255}},{key="T4",tier=4,name="Heaven",label="[T4] Heaven ★Jade",jade=true,color={190,115,255}},
{key="T5",tier=5,name="Immortal",label="[T5] Immortal ★Jade",jade=true,color={255,200,75}},{key="Buried",tier=0,name="Buried Map",label="[Map] Buried Chest",jade=false,color={75,215,210}},}
local state={running=true,autoQuest=getgenv().__TocStartPaused~=true,autoPills=true,autoPausePills=true,autoManuals=true,autoBreakthrough=true,autoUpgrade=true,autoSaveShrine=true,autoRespawnReturn=true,autoFastTravel=true,autoFlight=true,autoCaveFlight=true,autoCaveFlightSword=true,autoScanAvoid=true,autoJumpTravel=true,autoNoclip=(_prevSt and(_prevSt.noclipMode=="Always"or(_prevSt.noclipMode==nil and _prevSt.autoNoclip==true)))or false,
noclipMode=(_prevSt and(_prevSt.noclipMode=="Smart"or _prevSt.noclipMode=="Always"or _prevSt.noclipMode=="Off"))and _prevSt.noclipMode
or((_prevSt and _prevSt.autoNoclip==true)and "Always"or "Smart"),stuckPockets={},autoBossHunt=true,autoBossReplays=(_prevSt and _prevSt.autoBossReplays==true)or false,replayYanluo=not(_prevSt and _prevSt.replayYanluo==false),replayHeartDemon=not(_prevSt and _prevSt.replayHeartDemon==false),replayLimit3=not(_prevSt and _prevSt.replayLimit3==false),replayCounts=(_prevSt and type(_prevSt.replayCounts)=="table")and _prevSt.replayCounts or{},
replayDate=_prevSt and _prevSt.replayDate or nil,replayCooldowns=(_prevSt and type(_prevSt.replayCooldowns)=="table")and _prevSt.replayCooldowns or{},autoChests=true,autoBlockParry=true,autoBlessing=true,autoSectFree=true,autoCombineMaps=true,autoRefineManuals=false,skipLowChestsAtEndgame=false,autoPathLaw=true,autoPathTurbo=(_prevSt and _prevSt.autoPathTurbo==true)or false,autoMining=(_prevSt and _prevSt.autoMining==true)or false,
autoBuyJadePick=(_prevSt and _prevSt.autoBuyJadePick==true)or false,autoForge=(_prevSt and _prevSt.autoForge==true)or false,autoForgeMinigame=not(_prevSt and _prevSt.autoForgeMinigame==false),autoBiSForge=(_prevSt and _prevSt.autoBiSForge==true)or false,autoGatherForgeMats=(_prevSt and _prevSt.autoGatherForgeMats==true)or false,autoSwapGearSet=not(_prevSt and _prevSt.autoSwapGearSet==false),
autoSalvageTrash=not(_prevSt and _prevSt.autoSalvageTrash==false),combatWeaponKind=(_prevSt and(_prevSt.combatWeaponKind=="Sword"or _prevSt.combatWeaponKind=="Dagger"or _prevSt.combatWeaponKind=="Spear"or _prevSt.combatWeaponKind=="Greatsword"))and _prevSt.combatWeaponKind or "Sword",autoBuyMerchantForgeMats=not(_prevSt and _prevSt.autoBuyMerchantForgeMats==false),autoGhostMarket=not(_prevSt and _prevSt.autoGhostMarket==false),
ghostMarketAllowDemonic=not(_prevSt and _prevSt.ghostMarketAllowDemonic==false),autoWinterFortune=not(_prevSt and _prevSt.autoWinterFortune==false),autoSectShop=not(_prevSt and _prevSt.autoSectShop==false),autoFallenRift=(_prevSt==nil)and true or(_prevSt.autoFallenRift==true),fallenRiftStayAfterBoss=(_prevSt==nil)and true or(_prevSt.fallenRiftStayAfterBoss~=false),autoDiagLog=(_prevSt==nil)and true or(_prevSt.autoDiagLog~=false),
autoSoulCultivation=(_prevSt and _prevSt.autoSoulCultivation==true)or false,soulOnlyFocusMode=(_prevSt and _prevSt.soulOnlyFocusMode==true)or false,soulNoclipSnap=not(_prevSt and _prevSt.soulNoclipSnap==false),autoVoidTear=not(_prevSt and _prevSt.autoVoidTear==false),autoRelics=not(_prevSt and _prevSt.autoRelics==false),autoEvolveBloodlines=(_prevSt and _prevSt.autoEvolveBloodlines==true)or false,
autoMendWeapon=not(_prevSt and _prevSt.autoMendWeapon==false),forgeRunePreset=(_prevSt and(_prevSt.forgeRunePreset=="Balanced"or _prevSt.forgeRunePreset=="Cultivation"or _prevSt.forgeRunePreset=="Combat"))and _prevSt.forgeRunePreset or "Balanced",autoBossTickets=(_prevSt and _prevSt.autoBossTickets==true)or false,autoSoulProj=(_prevSt and _prevSt.autoSoulProj==true)or false,_wearUrgent=nil,_mineSession=nil,_forgeSnap=nil,_pathSnap=nil,
_activeGearSet=nil,_lastGearSwapAt=0,_activeRelicCtx=nil,_lastRelicSwapAt=0,_soulDiveSession=nil,_soulTrialState=nil,_soulEchoQueue={},_soulFerryQueue={},lastForgeMatGatherCheck=0,lastMerchantSuppliesAt=0,merchantSuppliesResetAt=0,_needLooseGate=false,_needUndyingGate=false,_needLawThunder=false,lastPathCheck=0,lastTicketCheck=0,lastForgeCheck=0,lastMiningCheck=0,lastSoulProjCheck=0,lastGhostMarketCheck=0,lastWinterCheck=0,lastSectShopCheck=0,
lastFallenRiftCheck=0,lastSoulCultCheck=0,chestCfgVer=(_prevSt and tonumber(_prevSt.chestCfgVer))or 2,bossHuntMode=(_prevSt and(_prevSt.bossHuntMode=="Selected"or _prevSt.bossHuntMode=="Missing"))and _prevSt.bossHuntMode or "Selected",bossIncludeCave=not(_prevSt and _prevSt.bossIncludeCave==false),bossFilter=_prevSt and type(_prevSt.bossFilter)=="table"and _prevSt.bossFilter or nil,_bossSpawnDirty=false,_chestSpawnDirty=false,
qiPillChoice=_prevSt and _prevSt.qiPillChoice or "Auto",bodyPillChoice=_prevSt and _prevSt.bodyPillChoice or "Auto",pillFallbackAuto=(_prevSt and _prevSt.pillFallbackAuto==true)or false,pillInvCache=_prevSt and _prevSt.pillInvCache or nil,pillInvCacheAt=0,pillFallbackActive={},endgameStatMode=_prevSt and _prevSt.endgameStatMode or "Auto",endgameQiStation=_prevSt and _prevSt.endgameQiStation or "Auto",
endgameBodyStation=_prevSt and _prevSt.endgameBodyStation or "Auto",endgameConfigRev=0,chestCollectAll=not(_prevSt and _prevSt.chestCollectAll==false),chestIncludeGuarded=not(_prevSt and _prevSt.chestIncludeGuarded==false),chestFilter={T1=not(_prevSt and type(_prevSt.chestFilter)=="table"and _prevSt.chestFilter.T1==false),T2=not(_prevSt and type(_prevSt.chestFilter)=="table"and _prevSt.chestFilter.T2==false),
T3=not(_prevSt and type(_prevSt.chestFilter)=="table"and _prevSt.chestFilter.T3==false),T4=not(_prevSt and type(_prevSt.chestFilter)=="table"and _prevSt.chestFilter.T4==false),T5=not(_prevSt and type(_prevSt.chestFilter)=="table"and _prevSt.chestFilter.T5==false),Buried=not(_prevSt and type(_prevSt.chestFilter)=="table"and _prevSt.chestFilter.Buried==false),},bossSafetyVersion=5,chestCooldowns={},lastChestCheck=0,
bossDeaths=_prevSt and _prevSt.bossDeaths or{},bossHuntCooldowns=_prevSt and _prevSt.bossHuntCooldowns or{},bossRecovery=(_prevSt and _prevSt.bossRecovery and not _prevSt.bossRecovery.targetQi)and _prevSt.bossRecovery or nil,combatRetryAfter=0,savedShrineId=_curLp and _curLp:GetAttribute("SpawnShrine")or nil,savedShrinePos=nil,statusText="Starting...",questText="-",objText="-",swingId=1000,comboIdx=0,lastMerchantCheck=0,lastMerchantStonesSnap=0,
lastMerchantMinMissingCost=25000,lastMerchantManualResetAt=0,lastPillCheck=0,lastPillPauseReq={},autoPausedByScript={},lastStationActionAt=0,isToolTraining=false,toolTrainingStat=nil,lastRewardCheck=0,lastAutoBtCheck=0,lastTitleCheck=0,lastTitleFetchAt=0,lastTitleRemoteAt=0,lastTitleContext=nil,lastTitleTargetKey=nil,lastDomainToggleAt=0,lastBloodlineCheck=0,lastBloodlineContext=nil,lastRecoverMaint=0,lastRecoverChest=0,
lastCharSpawnAt=os.clock(),lastHurtAt=0,lastShrineTravelAt=0,comboShrineTargetId=nil,lastSteleAttempt=0,lastBossHunt=0,flightCheckedAt=0,flightSkillId=nil,flightSkills=nil,dashSkillId="QiDash",lastSkillUse={},skippedQuests={},stationLockCooldown={},stationSkipUntil={},conns={},hurtConn=nil,lastAptRoll=nil,activeTrial=nil,circuitTrialActive=false,mobTells={},combatBlocking=false,lastParrySuccessAt=0,ownedGoldenBell=false,skillMeta=nil,
rootAnywhereUnlocked=nil,rootAnywhereCheckedAt=0,lastSmartRespawnAt=0,respawnTeleporting=false,loopGen=0,lastLoopBeat=0,btCache=nil,questStateCache=nil,questStateCacheAt=0,lastBlessingAttempt=0,lastSectCheck=0,lastMiscCheck=0,lastRefineCheck=0,lastMaintAt=0,lastAntiAfkPulseAt=0,antiAfkPulseCount=0,}
local function isInTrialOrBreakthrough()if lp:GetAttribute("IsBreakingThrough")==true then return true end local ibt=lp:GetAttribute("InBreakthroughTrial")if ibt~=nil and ibt~=false and ibt~=""then return true end
if lp:GetAttribute("InHeartDemonArena")~=nil then return true end
if lp:GetAttribute("InYanluoArena")~=nil then return true end
if state.circuitTrialActive then return true end
if state.activeTrial and state.activeTrial.active then return true end
return false
end
getgenv().__TocAutoQuestState=state
table.insert(state.conns,R.TalentRollResult.OnClientEvent:Connect(function(payload)state.lastAptRoll=payload
if type(payload)=="table"and payload.rollId then
R.AptitudeRevealFinished:FireServer(payload.rollId)end
end))
local function bindCharHurtTracker(char)if state.hurtConn then
pcall(function()state.hurtConn:Disconnect()end)state.hurtConn=nil
end
if not char then return end
task.spawn(function()local hum=char:FindFirstChildOfClass("Humanoid")or char:WaitForChild("Humanoid",6)if not hum or not state.running then return end local prevHp=hum.Health
state.hurtConn=hum.HealthChanged:Connect(function(newHp)if newHp<prevHp-0.5 and newHp>0 then
state.lastHurtAt=os.clock()end
prevHp=newHp
end)end)end
table.insert(state.conns,lp.CharacterAdded:Connect(function(char)state.lastCharSpawnAt=os.clock()bindCharHurtTracker(char)end))if lp.Character then
bindCharHurtTracker(lp.Character)end
if R.MobActionFX then
table.insert(state.conns,R.MobActionFX.OnClientEvent:Connect(function(mob,actionKind,info)if not state.running or typeof(mob)~="Instance"then return end local now=os.clock()
 local act=type(actionKind)=="string"and actionKind:lower()or ""local mHrp=mob:FindFirstChild("HumanoidRootPart")local mPos=mHrp and mHrp.Position or(type(info)=="table"and info.position)local rank=tostring(mob:GetAttribute("MobRank")or "")local mh=mob:FindFirstChildOfClass("Humanoid")local c=lp.Character local myHum=c and c:FindFirstChildOfClass("Humanoid")local myHrp=c and c:FindFirstChild("HumanoidRootPart")
if(rank=="SuperBoss"or(mh and myHum and mh.MaxHealth>myHum.MaxHealth*4.5))and mob~=state.activeFightMob and myHrp and mPos and(mPos-myHrp.Position).Magnitude<=235 then
state.dangerAlert={mob=mob,pos=mPos,at=now,untilAt=now+5.5,reason=tostring(actionKind)}end
if not state.autoBlockParry and mob==state.activeFightMob then return end local tell=type(info)=="table"and type(info.tell)=="table"and info.tell or nil
if tell then local impact=tonumber(tell.impact or tell.delay or tell.windup)or 0.6
if tell.peril or type(tell.leap)=="table"or act:find("skyfall")or act:find("maelstrom")or act:find("breath")then local rad=type(tell.leap)=="table"and(tonumber(tell.leap.radius)or 14)or(tonumber(tell.waveRadius or tell.radius)or 22)state.mobTells[mob]={perilUntil=now+impact+0.55,leapRad=rad,kind=actionKind,}else
state.mobTells[mob]={parryStart=now+math.max(0,impact-0.13),parryEnd=now+impact+0.09,kind=actionKind,}end
elseif act~=""then
if act:find("skyfall")or act:find("maelstrom")or act:find("breath")or act:find("roar")then local rad=act:find("skyfall")and 92 or(act:find("maelstrom")and 46 or 52)state.mobTells[mob]={perilUntil=now+2.6,leapRad=rad,kind=actionKind}elseif act:find("lance")or act:find("thunder")then
state.mobTells[mob]={perilUntil=now+1.35,leapRad=24,kind=actionKind}elseif act:find("attack")or act:find("swing")or act:find("punch")or act:find("slash")or act:find("combo")or act:find("heavy")or act:find("rush")or act:find("whirl")or act:find("slam")or act:find("stomp")or act:find("cleave")or act:find("shot")or act:find("blast")or act:find("strike")or act:find("tail")then
 local impact=(act:find("heavy")or act:find("slam")or act:find("cleave"))and 0.62 or 0.36
state.mobTells[mob]={parryStart=now+math.max(0,impact-0.13),parryEnd=now+impact+0.09,kind=actionKind,}end
end
if math.random()<0.08 then
for mKey,mVal in pairs(state.mobTells)do
if not mKey or not mKey.Parent or now>math.max(mVal.parryEnd or 0,mVal.perilUntil or 0)+2 then
state.mobTells[mKey]=nil
end
end
end
end))end
if R.BlockFX then
table.insert(state.conns,R.BlockFX.OnClientEvent:Connect(function(kind,payload)if not state.running then return end local isMe=type(payload)=="table"and(payload.defenderModel==lp.Character or payload.userId==lp.UserId)if isMe and(kind=="Parry"or kind=="PeakParry")then
state.lastParrySuccessAt=os.clock()state.combatBlocking=false
pcall(function()R.RequestSkill:FireServer("Block","Stop")end)elseif isMe and(kind=="GuardBreak"or kind=="PostureBreak")then
state.guardBrokenUntil=os.clock()+1.75
state.combatBlocking=false
pcall(function()R.RequestSkill:FireServer("Block","Stop")end)end
end))end
if R.MiningEvent and R.MiningEvent:IsA("RemoteEvent")then
table.insert(state.conns,R.MiningEvent.OnClientEvent:Connect(function(payload)if not state.running or type(payload)~="table"then return end
if payload.kind=="Start"then
state._mineSession={session=payload.session,tier=tonumber(payload.tier)or 1,lead=tonumber(payload.lead)or 0.9,index=tonumber(payload.index)or 1,startedAt=os.clock(),ended=false,}elseif payload.kind=="End"and state._mineSession and state._mineSession.session==payload.session then
state._mineSession.ended=true
end
end))end
if R.ForgeEvent and R.ForgeEvent:IsA("RemoteEvent")then
table.insert(state.conns,R.ForgeEvent.OnClientEvent:Connect(function(payload)if not state.running then return end local txt=type(payload)=="table"and tostring(payload.row or payload.kind or payload.state or payload.message or "")or tostring(payload or "")
 local lo=txt:lower()if lo:find("shatter",1,true)then
state._wearUrgent="Shattered"elseif lo:find("chip",1,true)and state._wearUrgent~="Shattered"then
state._wearUrgent="Chipped"elseif lo:find("dull",1,true)and not state._wearUrgent then
state._wearUrgent="Dulled"end
end))end
local skillResEv=Remotes:FindFirstChild("SkillResult")if skillResEv and skillResEv:IsA("RemoteEvent")then
table.insert(state.conns,skillResEv.OnClientEvent:Connect(function(ok,sk,msg)if not state.running or type(sk)~="string"then return end
if ok==false and type(msg)=="string"then local gDR=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagRecordSkillReject
if gDR then pcall(gDR,sk,msg)end local lm=msg:lower()if lm:find("cooldown",1,true)then local nowR=os.clock()state.lastSkillUse[sk]=math.max(state.lastSkillUse[sk]or 0,nowR)state._skillCdUntil=state._skillCdUntil or{}local extraCd=(sk=="FloatingSword"and 3.5)or(sk=="QiBlast"and 2.8)or 1.8
state._skillCdUntil[sk]=math.max(state._skillCdUntil[sk]or 0,nowR+extraCd)if sk=="Flight"or sk=="SwordFlight"then
state._flightCdUntil=math.max(state._flightCdUntil or 0,nowR+1.4)end
elseif sk=="AirJump"then
state._airJumpBlockedUntil=math.max(state._airJumpBlockedUntil or 0,os.clock()+10.0)elseif sk=="Block"and(lm:find("guard",1,true)or lm:find("tired",1,true))then
state.guardBrokenUntil=math.max(state.guardBrokenUntil or 0,os.clock()+1.2)state.combatBlocking=false
pcall(function()R.RequestSkill:FireServer("Block","Stop")end)elseif lm:find("boosting",1,true)or lm:find("calling thunder",1,true)or lm:find("busy",1,true)or lm:find("finish what",1,true)or lm:find("charging",1,true)or lm:find("stagger",1,true)then local info=state.skillMeta and state.skillMeta.byId and state.skillMeta.byId[sk]local baseCd=info and tonumber(info.cooldown)or 0
state.lastSkillUse[sk]=math.max(0,os.clock()-math.max(0,baseCd-0.9))if sk=="Flight"or sk=="SwordFlight"then
state._flightCdUntil=math.max(state._flightCdUntil or 0,os.clock()+0.85)end
end
end
end))end
local function bindInstantSpawnWatchers()local wi=workspace:FindFirstChild("WorldInheritance")if wi then
table.insert(state.conns,wi.ChildAdded:Connect(function()if not state.running then return end
state._chestSpawnDirty=true
state._chestReadyHint=true
state.lastChestCheck=0
end))table.insert(state.conns,wi.ChildRemoved:Connect(function()if not state.running then return end
state._chestSpawnDirty=true
state.lastChestCheck=0
end))end local bq=workspace:FindFirstChild("BuriedQi")if bq then
table.insert(state.conns,bq.ChildAdded:Connect(function()if not state.running then return end
state._chestSpawnDirty=true
state._chestReadyHint=true
state.lastChestCheck=0
end))end local qsF=ReplicatedStorage:FindFirstChild("QiSense")local presF=qsF and qsF:FindFirstChild("Presences")if presF then
table.insert(state.conns,presF.ChildAdded:Connect(function()if not state.running then return end
state._chestSpawnDirty=true
state._chestReadyHint=true
state.lastChestCheck=0
state._bossSpawnDirty=true
end))table.insert(state.conns,presF.ChildRemoved:Connect(function()if not state.running then return end
state._chestSpawnDirty=true
state.lastChestCheck=0
end))end local w1F=workspace:FindFirstChild("World1")local msF=w1F and w1F:FindFirstChild("MobSpawns")local amF=msF and msF:FindFirstChild("ActiveMobs")if amF then
table.insert(state.conns,amF.ChildAdded:Connect(function(m)if not state.running then return end local rk=tostring(m:GetAttribute("MobRank")or "")if rk~="Mob"then
state._bossSpawnDirty=true
end
end))end
if R.BossAnnouncement then
table.insert(state.conns,R.BossAnnouncement.OnClientEvent:Connect(function()if not state.running then return end
state._bossSpawnDirty=true
end))end
end
bindInstantSpawnWatchers()
local function sendAntiAfkPulse()state.lastAntiAfkPulseAt=os.clock()state.antiAfkPulseCount=(state.antiAfkPulseCount or 0)+1
pcall(function()VirtualInputManager:SendKeyEvent(true,Enum.KeyCode.F15,false,game)task.wait(0.03)VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.F15,false,game)end)end
table.insert(state.conns,lp.Idled:Connect(function()if not state.running then return end
task.spawn(sendAntiAfkPulse)pcall(function()local vu=game:GetService("VirtualUser")vu:CaptureController()vu:ClickButton2(Vector2.new())end)end))
local function getChar()local char=lp.Character
if not char or not char.Parent then return nil end local hum=char:FindFirstChildOfClass("Humanoid")
 local hrp=char:FindFirstChild("HumanoidRootPart")if not hum or not hrp or hum.Health<=0 then return nil end
return char,hum,hrp
end
local function resolvePath(pathStr)if type(pathStr)~="string"or pathStr==""then return nil end local cur=workspace
for seg in pathStr:gmatch("[^%.]+")do
cur=cur and cur:FindFirstChild(seg)end
return cur
end
local function toVec3(v)if typeof(v)=="Vector3"then return v end
if type(v)=="table"and v.x and v.y and v.z then
return Vector3.new(v.x,v.y,v.z)end
return nil
end
local function touchLoopBeat()state.lastLoopBeat=os.clock()end
local function safeRequestStreamAround(pos,timeout)if not pos then return false end local lim=tonumber(timeout)or 0
if lim<=0 then
task.spawn(function()pcall(function()lp:RequestStreamAroundAsync(pos)end)end)return false
end
if not state.running then return false end local co=coroutine.running()
 local done,yielded,resumed,timedOut=false,false,false,false local timeoutThread=nil local function wake()if yielded and not resumed then
resumed=true
if coroutine.status(co)=="suspended"then
task.spawn(co)end
end
end
task.spawn(function()pcall(function()lp:RequestStreamAroundAsync(pos)end)done=true
if timeoutThread and not timedOut then pcall(task.cancel,timeoutThread)end
wake()end)if not done then
timeoutThread=task.delay(lim,function()timedOut=true
wake()end)yielded=true
coroutine.yield()if timeoutThread and not timedOut then pcall(task.cancel,timeoutThread)end
end
return done
end
local function safeInvoke(remote,timeout,...)if not remote then return false,"missing"end
if not state.running then return false,"stopped"end local args=table.pack(...)
 local co=coroutine.running()local done,ok,res=false,false,nil local yielded,resumed,timedOut=false,false,false local timeoutThread=nil local function wake()if yielded and not resumed then
resumed=true
if coroutine.status(co)=="suspended"then
task.spawn(co)end
end
end
task.spawn(function()res=table.pack(pcall(function()return remote:InvokeServer(table.unpack(args,1,args.n))end))ok=res[1]done=true
if timeoutThread and not timedOut then pcall(task.cancel,timeoutThread)end
wake()end)if not done then local lim=tonumber(timeout)or 5.5
timeoutThread=task.delay(lim,function()timedOut=true
wake()end)yielded=true
coroutine.yield()if timeoutThread and not timedOut then pcall(task.cancel,timeoutThread)end
end
if not done then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD and state.running then pcall(gD,"SYS","REMOTE_TIMEOUT",{r=remote.Name,to=tonumber(timeout)or 5.5})end
return false,state.running and "timeout"or "stopped"end
if not ok then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SYS","REMOTE_ERR",{r=remote.Name,err=tostring(res[2]):sub(1,140)})end
return false,res[2]end
return true,table.unpack(res,2,res.n)end
local function invalidateBreakthroughCache()state.btCache=nil
end
local function isEntryPeak(entry)return entry==nil or(entry.cost==nil and entry.requiresTribulation~=true and entry.canBreakthrough~=true)end
local function isAtPeakRealms(bInfo)return type(bInfo)=="table"and isEntryPeak(bInfo.Qi)and isEntryPeak(bInfo.Physique)end
local function canEntryBreakthrough(entry,srvNow)if type(entry)~="table"then return false end local ready=(entry.canBreakthrough==true)or(entry.requiresTribulation==true and entry.canAttemptTribulation==true)if not ready then return false end
if entry.cooldownEndsAt and(srvNow or workspace:GetServerTimeNow())<entry.cooldownEndsAt then
return false
end
return true
end
local function getBreakthroughInfoCached(maxAge)local stats=lp:FindFirstChild("Stats")local qR=stats and stats:FindFirstChild("QiRealm")and stats.QiRealm.Value or 0 local pR=stats and stats:FindFirstChild("PhysiqueRealm")and stats.PhysiqueRealm.Value or 0 local c=state.btCache local now=os.clock()if c and type(c.data)=="table"and c.qiRealm==qR and c.physRealm==pR then
if isAtPeakRealms(c.data)and maxAge~=0 then
return true,c.data
end local effAge=tonumber(maxAge)or 3.0
if effAge>0 then local qiVal=stats and stats:FindFirstChild("Qi")and tonumber(stats.Qi.Value)or 0 local phVal=stats and stats:FindFirstChild("Physique")and tonumber(stats.Physique.Value)or 0 local qNear=c.data.Qi and c.data.Qi.cost and qiVal>=c.data.Qi.cost and not c.data.Qi.canBreakthrough and not c.data.Qi.canAttemptTribulation
 local pNear=c.data.Physique and c.data.Physique.cost and phVal>=c.data.Physique.cost and not c.data.Physique.canBreakthrough and not c.data.Physique.canAttemptTribulation
if qNear or pNear then
effAge=math.min(effAge,1.5)end
if(now-c.at)<effAge then
return true,c.data
end
end
end local ok,info=safeInvoke(R.GetBreakthroughInfo,5.5)if ok and type(info)=="table"then
state.btCache={data=info,at=os.clock(),qiRealm=qR,physRealm=pR}return true,info
end
if c and type(c.data)=="table"then
return true,c.data
end
return false,info
end
for _,attrName in ipairs({"InHeartDemonArena","IsBreakingThrough","InBreakthroughTrial","QiStage","PhysiqueStage"})do
table.insert(state.conns,lp:GetAttributeChangedSignal(attrName):Connect(invalidateBreakthroughCache))end
do local stFolder=lp:FindFirstChild("Stats")if stFolder then
for _,valName in ipairs({"QiRealm","PhysiqueRealm"})do local vObj=stFolder:FindFirstChild(valName)if vObj then
table.insert(state.conns,vObj.Changed:Connect(invalidateBreakthroughCache))end
end
end
end
if R.BreakthroughResult and R.BreakthroughResult:IsA("RemoteEvent")then
table.insert(state.conns,R.BreakthroughResult.OnClientEvent:Connect(invalidateBreakthroughCache))end
if R.RealmStageReached and R.RealmStageReached:IsA("RemoteEvent")then
table.insert(state.conns,R.RealmStageReached.OnClientEvent:Connect(invalidateBreakthroughCache))end
local questStateMod=nil
do local okQ,mod=pcall(function()local mods=ReplicatedStorage:FindFirstChild("Modules")local qsc=mods and mods:FindFirstChild("QuestStateClient")return qsc and require(qsc)or nil
end)if okQ and type(mod)=="table"and type(mod.onChanged)=="function"then
questStateMod=mod local okC,connQ=pcall(mod.onChanged,function(qs)if type(qs)=="table"then
state.questStateCache=qs
state.questStateCacheAt=os.clock()end
end)if okC and connQ then
table.insert(state.conns,connQ)end
end
end
local function getQuestStateCached(forceRefresh)if questStateMod then
if not forceRefresh and type(state.questStateCache)=="table"then
return true,state.questStateCache
end local okG,qs=pcall(questStateMod.get,forceRefresh==true)if okG and type(qs)=="table"then
state.questStateCache=qs
state.questStateCacheAt=os.clock()return true,qs
end
end
if not forceRefresh and type(state.questStateCache)=="table"and(os.clock()-(state.questStateCacheAt or 0)<1.2)then
return true,state.questStateCache
end local ok,qs=safeInvoke(R.GetQuestState,5.5)if ok and type(qs)=="table"then
state.questStateCache=qs
state.questStateCacheAt=os.clock()return true,qs
end
return false,qs
end
local syncAutoPausePills
local function leaveStation()if lp:GetAttribute("SoulProjected")==true then return end
if state.autoPausePills and syncAutoPausePills then
syncAutoPausePills(true)end
if lp:GetAttribute("CurrentTrainingStation")~=nil then
R.LeaveTrainingStation:FireServer()local t=os.clock()local lastRefire=t
while lp:GetAttribute("CurrentTrainingStation")~=nil and os.clock()-t<5.5 do local stState=lp:GetAttribute("TrainingStationState")if stState~="Entering"and stState~="Exiting"and os.clock()-lastRefire>0.8 then
lastRefire=os.clock()R.LeaveTrainingStation:FireServer()end
task.wait(0.05)end
task.wait(0.15)end local ts=lp:GetAttribute("TrainingState")if ts=="Training"or ts=="Entering"or ts=="Exiting"then local _,hTr=getChar()if hTr then pcall(function()hTr:UnequipTools()end)end local tEx=os.clock()while os.clock()-tEx<1.8 do local stNow=lp:GetAttribute("TrainingState")if stNow~="Training"and stNow~="Entering"and stNow~="Exiting"then break end
task.wait(0.04)end
end
end
local function ensureWaterRunning()if lp:GetAttribute("InFallenRift")==true then return end local _,_,wrHrp=getChar()if wrHrp and wrHrp.Position.Z<-3000 and wrHrp.Position.X>-5000 then return end
if lp:GetAttribute("Skill_WaterRunning_Active")~=true then
pcall(function()local ok,sState=safeInvoke(R.GetSkillState,5.5)if ok and sState and sState.ownedSkills and sState.ownedSkills.WaterRunning then
R.RequestSkill:FireServer("WaterRunning","Toggle")end
end)end
end
local SEA_Y=36
local WORLD_CENTER=Vector3.new(-475,0,-15)
local MAX_SURFACE_RADIUS=5950
local CAVE_ORIGIN=Vector3.new(-24000,600,0)
local CAVE_ENTRANCE_POS=Vector3.new(-329.15,38.5,-166.5)
local CAVE_GALLERY_POS=Vector3.new(-23572,594,68)
local SCAN_ANGLES={-156,-132,-108,-88,-70,-54,-38,-24,-12,0,12,24,38,54,70,88,108,132,156,180}
local function isCavePos(v)return v~=nil and v.X<-10000
end
local function isYellowSpringsPos(pos)return pos~=nil and pos.X<=-25100 and pos.Y>=450
end
local function getCaveConfig()if state._caveCfg==nil then local mods=ReplicatedStorage:FindFirstChild("Modules")local cc=mods and mods:FindFirstChild("CaveConfig")local okC,resC=pcall(function()return cc and require(cc)end)state._caveCfg=(okC and type(resC)=="table"and resC.crawlAt)and resC or false
end
return state._caveCfg~=false and state._caveCfg or nil
end
local function isCrawlZonePos(pos,destPos,destTol)if not pos or not isCavePos(pos)then return false end
if destPos and Vector2.new(pos.X-destPos.X,pos.Z-destPos.Z).Magnitude<=(destTol or 14)then
return false
end local cfg=getCaveConfig()return cfg~=nil and cfg.crawlAt(pos)~=nil
end
local SECT_HALL_LAND=Vector3.new(1000,79.5,-88)
local SECT_HALL_DOOR={Vector3.new(1000,91.5,-115),Vector3.new(1000,91.5,-135),Vector3.new(1000,91.5,-158),}
local function isInsideSectHall(v)return v~=nil and v.X>=960 and v.X<=1040 and v.Z>=-210 and v.Z<=-123 and v.Y>=84 and v.Y<=118
end
local function isInCaveNow()if lp:GetAttribute("InFallenRift")==true then return false end local _,_,hrp=getChar()if hrp and hrp.Position.X>14000 then return false end
if lp:GetAttribute("InCave")==true then return true end
return hrp~=nil and hrp.Position.X<-10000 and ProximityPromptService.Enabled and not hrp.Anchored
end
local function isFlyingNow()return lp:GetAttribute("Skill_SwordFlight_Active")==true
or lp:GetAttribute("Skill_Flight_Active")==true
or lp:GetAttribute("IsFlying")==true
end
local function pillMatchesStat(b,statType)if not statType then return true end local stLow=string.lower(tostring(b:GetAttribute("StatType")or b.Name))
 local nLow=string.lower(b.Name)return string.find(stLow,string.lower(statType),1,true)~=nil
or string.find(stLow,"both",1,true)~=nil
or string.find(nLow,"mystic",1,true)~=nil
or string.find(nLow,"fortune",1,true)~=nil
end
local function firePillPause(pillName,paused)if not R.SetPillPaused then return false end local now=os.clock()
 local prev=state.lastPillPauseReq[pillName]if prev and prev.paused==paused and now-prev.at<1.2 then
return false
end
state.lastPillPauseReq[pillName]={paused=paused,at=now}R.SetPillPaused:FireServer(pillName,paused)return true
end
local function isActivelyTraining()if lp:GetAttribute("IsBreakingThrough")==true or isInTrialOrBreakthrough()then
state.lastStationActionAt=0
return false,nil
end local curSt=lp:GetAttribute("CurrentTrainingStation")local stState=lp:GetAttribute("TrainingStationState")if curSt~=nil and stState~="Exiting"then local stStat=lp:GetAttribute("StationStatType")local statHint=(stStat=="Qi"or stStat=="Physique")and stStat or nil
if stState=="Action"then
state.lastStationActionAt=os.clock()return true,statHint
end
if stState=="Idle"and(os.clock()-(state.lastStationActionAt or 0)<2.5)then
return true,statHint
end
else
state.lastStationActionAt=0
end local trSt=lp:GetAttribute("TrainingState")if(state.isToolTraining or trSt=="Training"or trSt=="Action")and not isFlyingNow()then
return true,state.toolTrainingStat or lp:GetAttribute("TrainingType")end
return false,nil
end
local function getSelectedPill(statType)if statType~="Qi"and statType~="Physique"then
return "Auto"end local choice=(statType=="Physique")and state.bodyPillChoice or state.qiPillChoice
if choice and choice~="Auto"then local pd=PILL_BY_ID[choice]if pd and(pd.stat=="Both"or pd.stat==statType)then
return choice
end
end
return "Auto"end
syncAutoPausePills=function(forcePause)if not state.autoPausePills or not R.SetPillPaused then return end local activeBuffs=lp:FindFirstChild("ActiveBuffs")if not activeBuffs then return end local training,statCap=false,nil
if forcePause then
state.lastStationActionAt=0
else
training,statCap=isActivelyTraining()end local wanted=training and getSelectedPill(statCap)or "Auto"local useFallback=(wanted~="Auto"and state.pillFallbackAuto and state.pillFallbackActive and state.pillFallbackActive[statCap]==true)if wanted~="Auto"then local wb=activeBuffs:FindFirstChild(wanted)if wb and(tonumber(wb:GetAttribute("RemainingTime"))or 0)>0 then
useFallback=false
end
end local bestResumeName,bestResumeMult,hasRunningMatch=nil,-1,false
for _,b in ipairs(activeBuffs:GetChildren())do
if(tonumber(b:GetAttribute("RemainingTime"))or 0)>0 then local isPaused=b:GetAttribute("Paused")==true local matches
if not training then
matches=false
elseif wanted~="Auto"and not useFallback then
matches=(b.Name==wanted)else
matches=pillMatchesStat(b,statCap)end
if not matches then
if not isPaused and firePillPause(b.Name,true)then
state.autoPausedByScript[b.Name]=true
end
elseif not isPaused then
hasRunningMatch=true
state.autoPausedByScript[b.Name]=nil
elseif(wanted~="Auto"and b.Name==wanted)or state.autoPausedByScript[b.Name]or state.autoPills then local m=tonumber(b:GetAttribute("Multiplier"))or 1
if m>bestResumeMult then
bestResumeMult=m
bestResumeName=b.Name
end
end
end
end
if training and not hasRunningMatch and bestResumeName and firePillPause(bestResumeName,false)then
state.autoPausedByScript[bestResumeName]=nil
end
end
local wFlightHeld=false
local bFlightHeld=false
local function setFlightWKey(hold)if hold and bFlightHeld then
bFlightHeld=false
pcall(function()VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.S,false,game)end)end
if hold==wFlightHeld then return end
wFlightHeld=hold
pcall(function()VirtualInputManager:SendKeyEvent(hold,Enum.KeyCode.W,false,game)end)end
local function setFlightBKey(hold)if hold and wFlightHeld then
wFlightHeld=false
pcall(function()VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.W,false,game)end)end
if hold==bFlightHeld then return end
bFlightHeld=hold
pcall(function()VirtualInputManager:SendKeyEvent(hold,Enum.KeyCode.S,false,game)end)end
local function clearFlightAttrs()setFlightWKey(false)setFlightBKey(false)pcall(function()lp:SetAttribute("FlightUpHeld",nil)lp:SetAttribute("FlightDownHeld",nil)lp:SetAttribute("FlightBoostHeld",nil)end)end
local function getFlightSkillId(_forCave)local now=os.clock()if not state.flightSkills or now-(state.flightCheckedAt or 0)>=30 then
state.flightCheckedAt=now local ok,sState=safeInvoke(R.GetSkillState,5.5)if ok and type(sState)=="table"and type(sState.ownedSkills)=="table"then
state.flightSkills={Flight=sState.ownedSkills.Flight==true,SwordFlight=sState.ownedSkills.SwordFlight==true,}state.dashSkillId=sState.ownedSkills.VoidStep and "VoidStep"or "QiDash"end
end local fs=state.flightSkills
if not fs then return nil end
if fs.Flight then return "Flight"end
if fs.SwordFlight then return "SwordFlight"end
return nil
end
local function isLegitAnchor()if isInTrialOrBreakthrough()then return true end
if lp:GetAttribute("CurrentTrainingStation")~=nil then return true end
if lp:GetAttribute("TrainingType")~=nil then return true end
return false
end
local function isFlightBusyOrResidual(hum,hrp)if isFlyingNow()then return true end
if lp:GetAttribute("FlightStartPending")~=nil or lp:GetAttribute("SwordFlightBusy")==true then
return true
end
if hum and hum.Parent and not isLegitAnchor()and hum:GetState()==Enum.HumanoidStateType.Physics then
return true
end
if hrp and hrp.Parent and(hrp:FindFirstChild("SwordFlightGravityForce")or hrp:FindFirstChild("SwordFlightGravityAttachment"))then
return true
end
return false
end
local function unstickAnchor(hum,hrp,fromFlight)if not isFlyingNow()and lp:GetAttribute("FlightStartPending")==nil and not isLegitAnchor()then local fixed=false local wasPhysics=hum and hum.Parent and hum:GetState()==Enum.HumanoidStateType.Physics
if hrp and hrp.Anchored then
pcall(function()hrp.Anchored=false end)fixed=true
end
if hum and hum.Parent then
if hum.PlatformStand then
pcall(function()hum.PlatformStand=false end)fixed=true
end
if wasPhysics then
pcall(function()hum:ChangeState(Enum.HumanoidStateType.Freefall)end)fixed=true
end
if(fromFlight or wasPhysics)and hum.WalkSpeed<=0 and hum.Health>0 then
pcall(function()hum.WalkSpeed=16
if hum.JumpPower<=0 then hum.JumpPower=50 end
hum.AutoRotate=true
end)fixed=true
end
end
if lp:GetAttribute("SwordFlightBusy")~=nil then
pcall(function()lp:SetAttribute("SwordFlightBusy",nil)end)fixed=true
end
return fixed
end
return false
end
local rayCollidable
local function buildNavExcludes()local char=lp.Character local wallEx=char and{char}or{}local groundEx=char and{char}or{}local w1=workspace:FindFirstChild("World1")local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")if am then
table.insert(wallEx,am)table.insert(groundEx,am)end local npcs=w1 and w1:FindFirstChild("NPCs")if npcs then
table.insert(wallEx,npcs)table.insert(groundEx,npcs)end
for _,plr in ipairs(Players:GetPlayers())do
if plr~=lp and plr.Character then
table.insert(wallEx,plr.Character)table.insert(groundEx,plr.Character)end
end local mapTerrain=workspace:FindFirstChild("Map")and workspace.Map:FindFirstChild("Terrain")if mapTerrain and mapTerrain:FindFirstChild("Trees")then
table.insert(groundEx,mapTerrain.Trees)end local caveFolder=w1 and w1:FindFirstChild("Cave")if caveFolder and caveFolder:FindFirstChild("Foliage")then
table.insert(groundEx,caveFolder.Foliage)end
return wallEx,groundEx
end
local caveNoQCache={folder=nil,dirty=true,builtAt=0,buckets={},parts={},addConn=nil,remConn=nil}
local CAVE_NOQ_CELL=32
local function getCaveNoQGrid()local w1=workspace:FindFirstChild("World1")local cave=w1 and w1:FindFirstChild("Cave")if not cave then return nil end local now=os.clock()if cave~=caveNoQCache.folder then
if caveNoQCache.addConn then pcall(function()caveNoQCache.addConn:Disconnect()end)end
if caveNoQCache.remConn then pcall(function()caveNoQCache.remConn:Disconnect()end)end
caveNoQCache.folder=cave
caveNoQCache.dirty=true
caveNoQCache.addConn=cave.DescendantAdded:Connect(function(d)if d:IsA("BasePart")then caveNoQCache.dirty=true end
end)caveNoQCache.remConn=cave.DescendantRemoving:Connect(function(d)if d:IsA("BasePart")then caveNoQCache.dirty=true end
end)end
if not caveNoQCache.dirty and(now-caveNoQCache.builtAt)<2.5 then
return caveNoQCache.buckets
end
if caveNoQCache.dirty and(now-caveNoQCache.builtAt)<0.25 then
return caveNoQCache.buckets
end local buckets,parts={},{}local idx=0
for _,d in ipairs(cave:GetDescendants())do
if d:IsA("BasePart")and d.CanCollide and not d.CanQuery then
idx+=1 local cf,sz=d.CFrame,d.Size local pos=cf.Position local rad=sz.Magnitude*0.5 local top=d
while top.Parent and top.Parent~=cave do top=top.Parent end local entry={id=idx,part=d,cf=cf,hs=sz*0.5,pos=pos,rad=rad,isBox=d:IsA("Part")or d.Name=="CarvedPillar"or d.Name=="LanternPost"or top.Name=="CrawlMouths",isShell=top.Name=="Shell",}parts[idx]=entry local minGx=math.floor((pos.X-rad)/CAVE_NOQ_CELL)local maxGx=math.floor((pos.X+rad)/CAVE_NOQ_CELL)local minGz=math.floor((pos.Z-rad)/CAVE_NOQ_CELL)
 local maxGz=math.floor((pos.Z+rad)/CAVE_NOQ_CELL)for gx =minGx,maxGx do
for gz =minGz,maxGz do local bk=gx*65536+gz local arr=buckets[bk]if not arr then arr={};buckets[bk]=arr end
table.insert(arr,entry)end
end
end
end
caveNoQCache.buckets=buckets
caveNoQCache.parts=parts
caveNoQCache.builtAt=now
caveNoQCache.dirty=false
return buckets
end
local function isPartExcluded(part,baseExclude)if not baseExclude then return false end
for _,ex in ipairs(baseExclude)do
if part==ex or(typeof(ex)=="Instance"and part:IsDescendantOf(ex))then
return true
end
end
return false
end
local function obbHitSegment(entry,origin,vec,radius)local hs=entry.hs local r=radius or 0 local o=entry.cf:PointToObjectSpace(origin)local d=entry.cf:VectorToObjectSpace(vec)local ex,ey,ez=hs.X+r,hs.Y+r,hs.Z+r local tmin,tmax=0,1 local hitAx,hitSign=0,1
for ax =1,3 do local oa=ax==1 and o.X or(ax==2 and o.Y or o.Z)local da=ax==1 and d.X or(ax==2 and d.Y or d.Z)local h=ax==1 and ex or(ax==2 and ey or ez)if math.abs(da)<1e-6 then
if oa<-h or oa>h then return nil end
else local t1=(-h-oa)/da local t2=(h-oa)/da local s1=-1
if t1>t2 then t1,t2=t2,t1;s1=1 end
if t1>tmin then
tmin=t1
hitAx=ax
hitSign=s1
end
if t2<tmax then tmax=t2 end
if tmin>tmax then return nil end
end
end
if tmin>tmax or tmax<0 or tmin>1 then return nil end
if tmin<=0.0005 then local vLen=vec.Magnitude local step=math.min(1.0,vLen*0.5)/math.max(0.01,vLen)local o2=o+d*step local pen0=math.max(math.abs(o.X)-ex,math.abs(o.Y)-ey,math.abs(o.Z)-ez)local pen2=math.max(math.abs(o2.X)-ex,math.abs(o2.Y)-ey,math.abs(o2.Z)-ez)if pen2>pen0+0.08 or(not entry.isBox and r>0 and math.max(math.abs(o.X)-hs.X,math.abs(o.Y)-hs.Y,math.abs(o.Z)-hs.Z)>0.1)then
return nil
end local axX,axY,axZ=math.abs(o.X)-ex,math.abs(o.Y)-ey,math.abs(o.Z)-ez local locN
if axX>=axY and axX>=axZ then
locN=Vector3.new(o.X>=0 and 1 or-1,0,0)elseif axY>=axZ then
locN=Vector3.new(0,o.Y>=0 and 1 or-1,0)else
locN=Vector3.new(0,0,o.Z>=0 and 1 or-1)end
return 0,entry.cf:VectorToWorldSpace(locN),origin
end local locN=hitAx==1 and Vector3.new(hitSign,0,0)or(hitAx==2 and Vector3.new(0,hitSign,0)or Vector3.new(0,0,hitSign))return tmin,entry.cf:VectorToWorldSpace(locN),origin+vec*tmin
end
local function raycastCaveNoQ(origin,vec,baseExclude,radius)if not(isCavePos(origin)or isCavePos(origin+vec))then return nil end local buckets=getCaveNoQGrid()if not buckets then return nil end local r=radius or 0
 local minGx=math.floor((math.min(origin.X,origin.X+vec.X)-r-2)/CAVE_NOQ_CELL)local maxGx=math.floor((math.max(origin.X,origin.X+vec.X)+r+2)/CAVE_NOQ_CELL)local minGz=math.floor((math.min(origin.Z,origin.Z+vec.Z)-r-2)/CAVE_NOQ_CELL)local maxGz=math.floor((math.max(origin.Z,origin.Z+vec.Z)+r+2)/CAVE_NOQ_CELL)local bestT,bestHit=2,nil local seen={}local len=vec.Magnitude
for gx =minGx,maxGx do
for gz =minGz,maxGz do local arr=buckets[gx*65536+gz]if arr then
for _,entry in ipairs(arr)do
if not seen[entry.id]then
seen[entry.id]=true
if entry.part.Parent and entry.part.CanCollide and not isPartExcluded(entry.part,baseExclude)then local t,norm,hp=obbHitSegment(entry,origin,vec,r)if t and t<bestT then
bestT=t
bestHit={Instance=entry.part,Position=hp,Normal=norm,Distance=t*len,Material=entry.part.Material,}end
end
end
end
end
end
end
return bestHit
end
local function rayCeiling(pos,maxH,baseExclude)return rayCollidable(pos+Vector3.new(0,2.0,0),Vector3.new(0,maxH or 110,0),baseExclude)end
local function hasFlightClearance(pos,excludeList,inCave,groundEx)if not inCave then local gEx=groundEx or select(2,buildNavExcludes())return rayCeiling(pos,34,gEx)==nil
end local ex=excludeList or select(1,buildNavExcludes())return rayCeiling(pos,7.2,ex)==nil
end
local function ensureFlight(wantActive)if wantActive and(os.clock()<(state._flightCdUntil or 0)or lp:GetAttribute("HitStunned")==true or lp:GetAttribute("TrainingState")=="Exiting"or os.clock()<(state._channelBusyUntil or 0)or lp:GetAttribute("IsAbsoluteZeroDomainGrowing")==true or lp:GetAttribute("IsSoulflameDomainGrowing")==true or os.clock()-(state.lastDomainToggleAt or 0)<1.35)then
return false
end local function dismountAll()if state._dismountActive then local wt=os.clock()while state._dismountActive and os.clock()-wt<1.9 do
task.wait(0.04)end local _,humW,hrpW=getChar()if not isFlightBusyOrResidual(humW,hrpW)then
return true
end
end
state._dismountActive=true local ok=pcall(function()clearFlightAttrs()local stopTry=0 local function sendStopRemotes()stopTry=stopTry+1 local sfActive=lp:GetAttribute("Skill_SwordFlight_Active")==true or lp:GetAttribute("SwordFlightBusy")==true local flActive=lp:GetAttribute("Skill_Flight_Active")==true or lp:GetAttribute("FlightStartPending")~=nil
if flActive or lp:GetAttribute("IsFlightBoosting")==true then
pcall(function()R.RequestSkill:FireServer("Flight","BoostStop")end)end
if sfActive and flActive then
pcall(function()R.RequestSkill:FireServer(stopTry%2==1 and "Flight"or "SwordFlight","Stop")end)elseif sfActive then
pcall(function()R.RequestSkill:FireServer("SwordFlight","Stop")end)elseif flActive then
pcall(function()R.RequestSkill:FireServer("Flight","Stop")end)elseif lp:GetAttribute("IsFlying")==true then local fid=(stopTry%2==1)and "Flight"or "SwordFlight"pcall(function()R.RequestSkill:FireServer(fid,"Stop")end)end
end local _,hum,hrp=getChar()if isFlightBusyOrResidual(hum,hrp)then
sendStopRemotes()end local t=os.clock()local lastStopSent=t
while os.clock()-t<2.15 do
_,hum,hrp=getChar()local busy=isFlyingNow()or lp:GetAttribute("FlightStartPending")~=nil
or lp:GetAttribute("SwordFlightBusy")==true
or(hum and hum.Parent and not isLegitAnchor()and hum:GetState()==Enum.HumanoidStateType.Physics)if not busy then break end
if os.clock()-lastStopSent>=0.45 then
lastStopSent=os.clock()sendStopRemotes()end
task.wait(0.05)end
task.wait(0.02)_,hum,hrp=getChar()unstickAnchor(hum,hrp,true)local fallT=os.clock()local _,gEx=buildNavExcludes()while hum and hum.Parent and hrp and hrp.Parent and not isFlyingNow()and not isLegitAnchor()and os.clock()-fallT<0.24 do local stNow=hum:GetState()if hum.FloorMaterial~=Enum.Material.Air or stNow==Enum.HumanoidStateType.Running or stNow==Enum.HumanoidStateType.Landed then
break
end
if stNow~=Enum.HumanoidStateType.Freefall and stNow~=Enum.HumanoidStateType.Jumping then
break
end local fl=rayFloor(hrp.Position+Vector3.new(0,1.5,0),-10,gEx)if fl and(hrp.Position.Y-fl.Position.Y)<=6.5 then
break
end
if os.clock()-fallT>=0.10 and math.abs(hrp.AssemblyLinearVelocity.Y)<1.5 then
break
end
task.wait(0.03)end
_,hum,hrp=getChar()unstickAnchor(hum,hrp,true)end)state._dismountActive=false
if not ok then local _,hErr,rErr=getChar()unstickAnchor(hErr,rErr,true)end
return not isFlyingNow()end
if not wantActive then
return dismountAll()end local inCave=isInCaveNow()if not state.autoFlight or isInTrialOrBreakthrough()then
return false
end
if inCave and not state.autoCaveFlight then
return false
end local fid=getFlightSkillId(inCave)if not fid then
return false
end
if isFlyingNow()then local activeAttr="Skill_"..fid.."_Active"if lp:GetAttribute(activeAttr)==true then
return true
end
dismountAll()end local _,hum,hrp=getChar()if not hrp or not hum then
return false
end
if lp:GetAttribute("IsCallingThunder")==true then
pcall(function()R.RequestSkill:FireServer("HeavenlyThunder","Stop")end)local wtTh=os.clock()while lp:GetAttribute("IsCallingThunder")==true and os.clock()-wtTh<0.35 do
task.wait(0.03)end
end local wallEx,gExFly=buildNavExcludes()if not hasFlightClearance(hrp.Position,wallEx,inCave,gExFly)then
return false
end local canHopAir=hum.FloorMaterial~=Enum.Material.Air
and hum:GetStateEnabled(Enum.HumanoidStateType.Jumping)and(not inCave or rayCeiling(hrp.Position,8.8,wallEx)==nil)if canHopAir then
hum.Jump=true
task.spawn(function()VirtualInputManager:SendKeyEvent(true,Enum.KeyCode.Space,false,game)task.wait(0.05)VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)end)local jt=os.clock()while hum.FloorMaterial~=Enum.Material.Air and os.clock()-jt<0.28 do
task.wait(0.02)end
if fid=="SwordFlight"then
if hum.FloorMaterial==Enum.Material.Air then local apexWait=(not inCave or rayCeiling(hrp.Position,11,wallEx)==nil)and 0.11 or 0.05
task.wait(apexWait)end
if not hasFlightClearance(hrp.Position,wallEx,inCave,gExFly)or hum.FloorMaterial~=Enum.Material.Air then
return false
end
end
elseif fid=="SwordFlight"and hum.FloorMaterial~=Enum.Material.Air then
return false
end
pcall(function()R.RequestSkill:FireServer(fid,"Toggle")end)local t=os.clock()local lastToggleAt=t
while not isFlyingNow()and os.clock()-t<1.35 do local nowW=os.clock()if nowW<(state._flightCdUntil or 0)then break end
if fid=="SwordFlight"and hum and hum.Parent and hum.FloorMaterial~=Enum.Material.Air and hum:GetStateEnabled(Enum.HumanoidStateType.Jumping)then
hum.Jump=true
end
if fid=="Flight"and not isFlyingNow()and lp:GetAttribute("FlightStartPending")==nil and(nowW-lastToggleAt)>=0.65 then
lastToggleAt=nowW
if lp:GetAttribute("IsCallingThunder")==true then
pcall(function()R.RequestSkill:FireServer("HeavenlyThunder","Stop")end)else
pcall(function()R.RequestSkill:FireServer(fid,"Toggle")end)end
end
task.wait(0.04)end
if not isFlyingNow()then local _,h2,r2=getChar()unstickAnchor(h2,r2)end
return isFlyingNow()end
local function castCollidable(origin,vec,baseExclude,radius)local mag=vec.Magnitude
if mag<0.05 then return nil end
if radius and mag>1000 then
vec=vec.Unit*1000
end local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude
rp.IgnoreWater=true local ex=baseExclude and{table.unpack(baseExclude)}or{}local nativeHit=nil
for _ =1,6 do
rp.FilterDescendantsInstances=ex local hit=radius and workspace:Spherecast(origin,radius,vec,rp)or workspace:Raycast(origin,vec,rp)if not hit then break end local nm=hit.Instance.Name
if hit.Instance.CanCollide and nm~="LocalWaterRunningSupport"and nm~="LocalAirWalkSupport"then
nativeHit=hit
break
end
table.insert(ex,hit.Instance)end local noQHit=raycastCaveNoQ(origin,vec,baseExclude,radius)if noQHit and(not nativeHit or noQHit.Distance<nativeHit.Distance)then
return noQHit
end
return nativeHit
end
rayCollidable=function(origin,vec,baseExclude)return castCollidable(origin,vec,baseExclude,nil)end
local function sphereCollidable(origin,vec,radius,baseExclude)return castCollidable(origin,vec,baseExclude,radius or 1.35)end
local function rayFloor(origin,depth,baseExclude)local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude
rp.IgnoreWater=false local ex=baseExclude and{table.unpack(baseExclude)}or{}local nativeHit=nil
for _ =1,6 do
rp.FilterDescendantsInstances=ex local hit=workspace:Raycast(origin,Vector3.new(0,depth,0),rp)if not hit then break end local nm=hit.Instance.Name
if nm~="LocalWaterRunningSupport"and nm~="LocalAirWalkSupport"and(hit.Material==Enum.Material.Water or hit.Instance.CanCollide)then
nativeHit=hit
break
end
table.insert(ex,hit.Instance)end local noQHit=raycastCaveNoQ(origin,Vector3.new(0,depth,0),baseExclude,nil)if noQHit and(not nativeHit or noQHit.Distance<nativeHit.Distance)then
return noQHit
end
return nativeHit
end
local function pickClearApproachPos(originPos,radius,wallExclude,groundExclude,preferredDir)if not originPos then return originPos end
if not wallExclude or not groundExclude then local wEx,gEx=buildNavExcludes()wallExclude=wallExclude or wEx
groundExclude=groundExclude or gEx
end local rad=radius or 3.5 local inCave=isCavePos(originPos)local _,_,hrp=getChar()local toPlayer=hrp and Vector3.new(hrp.Position.X-originPos.X,0,hrp.Position.Z-originPos.Z)or nil local playerUnit=(toPlayer and toPlayer.Magnitude>0.5)and toPlayer.Unit or nil local prefFlat=preferredDir and Vector3.new(preferredDir.X,0,preferredDir.Z)or nil
 local prefUnit=(prefFlat and prefFlat.Magnitude>0.05)and prefFlat.Unit or(playerUnit or Vector3.new(0,0,-1))local baseAng=math.atan2(prefUnit.Z,prefUnit.X)local cardDirs={Vector3.new(3.2,0,0),Vector3.new(-3.2,0,0),Vector3.new(0,0,3.2),Vector3.new(0,0,-3.2)}local bestPos,bestScore=nil,-math.huge
for _,deg in ipairs({0,30,-30,60,-60,90,-90,120,-120,150,-150,180})do local a=baseAng+math.rad(deg)local dir=Vector3.new(math.cos(a),0,math.sin(a))local losBlocked=sphereCollidable(originPos+Vector3.new(0,2.0,0),dir*rad,0.9,wallExclude)~=nil
if not losBlocked then local cx,cz=originPos.X+dir.X*rad,originPos.Z+dir.Z*rad local ch=rayCeiling(Vector3.new(cx,originPos.Y+1.0,cz),30,groundExclude)local probeTop=ch and math.min(originPos.Y+8,ch.Position.Y-1.0)or(originPos.Y+8)local fl=rayFloor(Vector3.new(cx,probeTop,cz),-22,groundExclude)if fl and(not inCave or fl.Position.Y>=475)and(inCave or fl.Position.Y>=SEA_Y-1)and math.abs(fl.Position.Y-originPos.Y)<=7.5 then
 local cand=Vector3.new(cx,fl.Position.Y+2.8,cz)local openSides=0
for _,cd in ipairs(cardDirs)do
if not rayCollidable(cand+Vector3.new(0,0.8,0),cd,wallExclude)then
openSides+=1
end
end local backOpen=not sphereCollidable(cand+Vector3.new(0,0.6,0),dir*6.0,1.0,wallExclude)local skyBonus=(not inCave and rayCeiling(cand,45,groundExclude)==nil)and 22 or 0 local waterPen=(not inCave and fl.Material==Enum.Material.Water)and-40 or 0 local sc=openSides*16+(backOpen and 26 or 0)+skyBonus+waterPen
+dir:Dot(prefUnit)*10+(playerUnit and dir:Dot(playerUnit)*8 or 0)
-math.abs(fl.Position.Y-originPos.Y)*2.0
if sc>bestScore then
bestScore=sc
bestPos=cand
end
end
end
end
if bestPos then return bestPos end local fl0=rayFloor(originPos+Vector3.new(0,6,0),-18,groundExclude)return fl0 and Vector3.new(originPos.X,fl0.Position.Y+2.8,originPos.Z)or(originPos+Vector3.new(0,1.5,0))end
local function getMobPos(mob)if not mob or not mob.Parent then return nil end local r=mob:FindFirstChild("HumanoidRootPart")if r and r:IsA("BasePart")then return r.Position end local okP,piv=pcall(function()return mob:GetPivot().Position end)if okP and typeof(piv)=="Vector3"and piv.Magnitude>0.5 then
return piv
end
return nil
end
local function isGroundInstance(inst)if not inst then return false end local full=inst:GetFullName():lower()for _,k in ipairs({"ground","paving","terrain","floor","grass","rock","cliff","hill","path","road","island"})do
if full:find(k,1,true)then return true end
end
return false
end
local function rescueIfUnderground(refPos)local c,hum,hrp=getChar()if not c or not hum or not hrp or hum.Health<=0 then return false end
if isInCaveNow()or isInsideSectHall(hrp.Position)or isInTrialOrBreakthrough()or isFlyingNow()then
return false
end
if hrp.Anchored or lp:GetAttribute("CurrentTrainingStation")~=nil or lp:GetAttribute("TrainingType")=="RootAwakening"then
return false
end local pos=hrp.Position local _,groundEx=buildNavExcludes()local upHit=rayCollidable(pos+Vector3.new(0,1.5,0),Vector3.new(0,180,0),groundEx)if not upHit then return false end
if refPos~=nil and refPos.Y<upHit.Position.Y-2.0 then
return false
end local flHere=rayFloor(pos+Vector3.new(0,2,0),-12,groundEx)if refPos==nil and flHere and flHere.Material==Enum.Material.Water and(upHit.Position.Y-pos.Y)>=8 then
return false
end local skyHit=rayFloor(Vector3.new(pos.X,upHit.Position.Y+120,pos.Z),-145,groundEx)if not skyHit or skyHit.Position.Y<=pos.Y+2.5 then return false end
if rayCeiling(skyHit.Position+Vector3.new(0,2,0),120,groundEx)~=nil then return false end local groundTrap=isGroundInstance(upHit.Instance)or isGroundInstance(skyHit.Instance)or(refPos~=nil and refPos.Y>=skyHit.Position.Y-6 and(upHit.Position.Y-pos.Y)<=65)if not groundTrap then return false end local saved={}for _,d in ipairs(c:GetDescendants())do
if d:IsA("BasePart")then
saved[d]=d.CanCollide
d.CanCollide=false
end
end
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.CFrame=CFrame.new(pos.X,skyHit.Position.Y+3.6,pos.Z)task.wait(0.06)for part,orig in pairs(saved)do
if part and part.Parent then pcall(function()part.CanCollide=orig end)end
end
hrp.AssemblyLinearVelocity=Vector3.zero
pcall(function()hum:ChangeState(Enum.HumanoidStateType.Landed)hum:MoveTo(hrp.Position)end)return true
end
local function isInWaterForDash(hum,hrp,groundEx)if not hum or not hrp then return true end
if hum:GetState()==Enum.HumanoidStateType.Swimming or hum.FloorMaterial==Enum.Material.Water then
return true
end
if lp:GetAttribute("InWater")==true or lp:GetAttribute("IsSwimming")==true then
return true
end
if hrp.Position.Y<=SEA_Y+4.5 or hum.FloorMaterial==Enum.Material.Air then local fl=rayFloor(hrp.Position+Vector3.new(0,2,0),-12,groundEx)if fl and fl.Material==Enum.Material.Water and(hrp.Position.Y-fl.Position.Y)<=5.5 then
return true
end
end
return false
end
local function getDangerMobs(ignoredMob)if state._portalDangerBypass then return{}end local now=os.clock()
 local cached=state._dangerCache
if cached and cached.ignored==ignoredMob and now-cached.at<0.25 then
return cached.list
end local _,myHum=getChar()local myHp=myHum and myHum.MaxHealth or 100000 local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")local list={}if am then
for _,m in ipairs(am:GetChildren())do
if m~=ignoredMob and m:GetAttribute("RootedInWard")~=true and m:GetAttribute("MobInvulnerable")~=true then local mh=m:FindFirstChildOfClass("Humanoid")local mr=m:FindFirstChild("HumanoidRootPart")if mh and mh.Health>0 and mr then local rank=tostring(m:GetAttribute("MobRank")or "")local ratio=mh.MaxHealth/math.max(1,myHp)if(rank=="SuperBoss"and ratio>1.8)or ratio>3.5 then local inC=m:GetAttribute("MobInCombat")==true local isSup=rank=="SuperBoss"
 local isIdleYanluo=isSup and not inC and m:GetAttribute("MobId")=="YanluoKing"table.insert(list,{mob=m,pos=mr.Position,rank=rank,ratio=ratio,inCombat=inC,avoidRad=isIdleYanluo and 135 or(isSup and(inC and 235 or 195)or(inC and 140 or 115)),criticalRad=isIdleYanluo and 110 or(isSup and(inC and 175 or 130)or 75),})end
end
end
end
end
state._dangerCache={at=now,ignored=ignoredMob,list=list}return list
end
getgenv().__TocEnv={
CAVE_ENTRANCE_POS=CAVE_ENTRANCE_POS,CAVE_GALLERY_POS=CAVE_GALLERY_POS,CAVE_NOQ_CELL=CAVE_NOQ_CELL,CHEST_TIER_DEFS=CHEST_TIER_DEFS,MAX_SURFACE_RADIUS=MAX_SURFACE_RADIUS,PILL_BY_ID=PILL_BY_ID,PILL_DEFS=PILL_DEFS,R=R,RARITY_RANK=RARITY_RANK,Remotes=Remotes,SCAN_ANGLES=SCAN_ANGLES,SEA_Y=SEA_Y,SECT_HALL_DOOR=SECT_HALL_DOOR,SECT_HALL_LAND=SECT_HALL_LAND,WORLD_CENTER=WORLD_CENTER,buildNavExcludes=buildNavExcludes,canEntryBreakthrough=canEntryBreakthrough,clearFlightAttrs=clearFlightAttrs,ensureFlight=ensureFlight,ensureWaterRunning=ensureWaterRunning,firePillPause=firePillPause,getBreakthroughInfoCached=getBreakthroughInfoCached,getCaveNoQGrid=getCaveNoQGrid,getChar=getChar,getDangerMobs=getDangerMobs,getFlightSkillId=getFlightSkillId,getMobPos=getMobPos,getQuestStateCached=getQuestStateCached,getSelectedPill=getSelectedPill,hasFlightClearance=hasFlightClearance,invalidateBreakthroughCache=invalidateBreakthroughCache,isActivelyTraining=isActivelyTraining,isCavePos=isCavePos,isCrawlZonePos=isCrawlZonePos,isFlightBusyOrResidual=isFlightBusyOrResidual,isFlyingNow=isFlyingNow,isGroundInstance=isGroundInstance,isInCaveNow=isInCaveNow,isInTrialOrBreakthrough=isInTrialOrBreakthrough,isInWaterForDash=isInWaterForDash,isInsideSectHall=isInsideSectHall,isLegitAnchor=isLegitAnchor,isYellowSpringsPos=isYellowSpringsPos,leaveStation=leaveStation,lp=lp,pickClearApproachPos=pickClearApproachPos,pillMatchesStat=pillMatchesStat,rayCeiling=rayCeiling,rayCollidable=rayCollidable,rayFloor=rayFloor,rescueIfUnderground=rescueIfUnderground,resolvePath=resolvePath,safeInvoke=safeInvoke,safeRequestStreamAround=safeRequestStreamAround,sendAntiAfkPulse=sendAntiAfkPulse,setFlightBKey=setFlightBKey,setFlightWKey=setFlightWKey,sphereCollidable=sphereCollidable,state=state,syncAutoPausePills=syncAutoPausePills,toVec3=toVec3,touchLoopBeat=touchLoopBeat,unstickAnchor=unstickAnchor
}
