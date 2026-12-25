-- TOC Full Auto (all 16 parts combined)
local __r
-- ===== part 1: toc_auto_quest.lua =====
__r = (function(...)
if getgenv then getgenv().__TocBuildVer="1754545"end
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
SoulCultRequest=ReplicatedStorage:FindFirstChild("SoulCultivation")and ReplicatedStorage.SoulCultivation:FindFirstChild("Request")or nil,SoulCultEvent=ReplicatedStorage:FindFirstChild("SoulCultivation")and ReplicatedStorage.SoulCultivation:FindFirstChild("Event")or nil,VoidTear=Remotes:FindFirstChild("VoidTear"),RelicRequest=Remotes:FindFirstChild("RelicRequest"),RedeemCode=Remotes:FindFirstChild("RedeemCode"),
ReportActivity=Remotes:FindFirstChild("ReportActivity"),AlchemyRequest=ReplicatedStorage:FindFirstChild("Alchemy")and ReplicatedStorage.Alchemy:FindFirstChild("AlchemyRequest")or nil,AlchemyEvent=ReplicatedStorage:FindFirstChild("Alchemy")and ReplicatedStorage.Alchemy:FindFirstChild("AlchemyEvent")or nil,}
local SECT_BASE_PLACE_IDS={[93071535724337]=true,[132172068877206]=true}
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
autoBuyJadePick=(_prevSt and _prevSt.autoBuyJadePick==true)or false,autoForge=(_prevSt and _prevSt.autoForge==true)or false,autoForgeMinigame=not(_prevSt and _prevSt.autoForgeMinigame==false),autoBiSForge=(_prevSt and _prevSt.autoBiSForge==true)or false,autoJadeRefine=(_prevSt and _prevSt.autoJadeRefine==true)or false,autoGatherForgeMats=(_prevSt and _prevSt.autoGatherForgeMats==true)or false,
autoSwapGearSet=not(_prevSt and _prevSt.autoSwapGearSet==false),autoSalvageTrash=not(_prevSt and _prevSt.autoSalvageTrash==false),combatWeaponKind=(_prevSt and(_prevSt.combatWeaponKind=="Sword"or _prevSt.combatWeaponKind=="Dagger"or _prevSt.combatWeaponKind=="Spear"or _prevSt.combatWeaponKind=="Greatsword"))and _prevSt.combatWeaponKind or "Sword",autoBuyMerchantForgeMats=not(_prevSt and _prevSt.autoBuyMerchantForgeMats==false),
autoBuySupplies=not(_prevSt and _prevSt.autoBuySupplies==false),autoGhostMarket=not(_prevSt and _prevSt.autoGhostMarket==false),ghostMarketAllowDemonic=not(_prevSt and _prevSt.ghostMarketAllowDemonic==false),ghostMarketBuyMode=(_prevSt and(_prevSt.ghostMarketBuyMode=="All"or _prevSt.ghostMarketBuyMode=="Essentials"or _prevSt.ghostMarketBuyMode=="Safe"))
and _prevSt.ghostMarketBuyMode or((_prevSt and _prevSt.ghostMarketAllowDemonic==false)and "Safe"or "Essentials"),autoWinterFortune=not(_prevSt and _prevSt.autoWinterFortune==false),autoSectShop=not(_prevSt and _prevSt.autoSectShop==false),autoFallenRift=(_prevSt==nil)and true or(_prevSt.autoFallenRift==true),fallenRiftStayAfterBoss=(_prevSt==nil)and true or(_prevSt.fallenRiftStayAfterBoss~=false),
autoDiagLog=(_prevSt==nil)and true or(_prevSt.autoDiagLog~=false),autoSoulCultivation=(_prevSt and _prevSt.autoSoulCultivation==true)or false,soulOnlyFocusMode=(_prevSt and _prevSt.soulOnlyFocusMode==true)or false,miningOnlyMode=(_prevSt and _prevSt.miningOnlyMode==true)or false,alchemyOnlyMode=(_prevSt and _prevSt.alchemyOnlyMode==true)or false,soulNoclipSnap=not(_prevSt and _prevSt.soulNoclipSnap==false),
soulDualTask=not(_prevSt and _prevSt.soulDualTask==false),soulDualTaskPath=not(_prevSt and _prevSt.soulDualTaskPath==false),autoVoidTear=not(_prevSt and _prevSt.autoVoidTear==false),autoRelics=not(_prevSt and _prevSt.autoRelics==false),autoEvolveBloodlines=(_prevSt and _prevSt.autoEvolveBloodlines==true)or false,autoMendWeapon=not(_prevSt and _prevSt.autoMendWeapon==false),
forgeRunePreset=(_prevSt and(_prevSt.forgeRunePreset=="Balanced"or _prevSt.forgeRunePreset=="Cultivation"or _prevSt.forgeRunePreset=="Combat"))and _prevSt.forgeRunePreset or "Balanced",autoBossTickets=(_prevSt and _prevSt.autoBossTickets==true)or false,autoSoulProj=(_prevSt and _prevSt.autoSoulProj==true)or false,autoRedeemCodes=not(_prevSt and _prevSt.autoRedeemCodes==false),autoAlchemy=not(_prevSt and _prevSt.autoAlchemy==false),
autoAlchemyGather=not(_prevSt and _prevSt.autoAlchemyGather==false),alchemyMaxRankWildMode=(_prevSt and _prevSt.alchemyMaxRankWildMode)or "FurnaceT5",autoAlchemyRefine=not(_prevSt and _prevSt.autoAlchemyRefine==false),autoAlchemyUsePills=not(_prevSt and _prevSt.autoAlchemyUsePills==false),autoAlchemyGarden=not(_prevSt and _prevSt.autoAlchemyGarden==false),autoAlchemyGardenMerit=not(_prevSt and _prevSt.autoAlchemyGardenMerit==false),
autoAlchemyGardenDew=(_prevSt and _prevSt.autoAlchemyGardenDew==true)or false,autoAlchemyBossHunt=not(_prevSt and _prevSt.autoAlchemyBossHunt==false),autoAlchemyShelf=(_prevSt and _prevSt.autoAlchemyShelf==true)or false,autoAlchemyJadeShop=(_prevSt and _prevSt.autoAlchemyJadeShop==true)or false,_alchemySnap=nil,_alchemySnapAt=0,_codesRedeemed=(_prevSt and type(_prevSt._codesRedeemed)=="table")and _prevSt._codesRedeemed or{},lastAlchemyCheck=0,
lastAlchemyGatherCheck=0,lastAlchemyGardenCheck=0,_wearUrgent=nil,_mineSession=nil,_forgeSnap=nil,_pathSnap=nil,_activeGearSet=nil,_lastGearSwapAt=0,_activeRelicCtx=nil,_lastRelicSwapAt=0,_soulDiveSession=nil,_soulTrialState=nil,_soulEchoQueue={},_soulFerryQueue={},lastForgeMatGatherCheck=0,lastMerchantSuppliesAt=0,merchantSuppliesResetAt=0,_needLooseGate=false,_needUndyingGate=false,_needLawThunder=false,lastPathCheck=0,lastTicketCheck=0,
lastForgeCheck=0,lastMiningCheck=0,lastSoulProjCheck=0,lastGhostMarketCheck=0,lastWinterCheck=0,lastSectShopCheck=0,lastFallenRiftCheck=0,lastSoulCultCheck=0,chestCfgVer=(_prevSt and tonumber(_prevSt.chestCfgVer))or 2,bossHuntMode=(_prevSt and(_prevSt.bossHuntMode=="Selected"or _prevSt.bossHuntMode=="Missing"))and _prevSt.bossHuntMode or "Selected",bossIncludeCave=not(_prevSt and _prevSt.bossIncludeCave==false),
autoFortuneBossGear=not(_prevSt and _prevSt.autoFortuneBossGear==false),bossFilter=_prevSt and type(_prevSt.bossFilter)=="table"and _prevSt.bossFilter or nil,_bossSpawnDirty=false,_chestSpawnDirty=false,qiPillChoice=_prevSt and _prevSt.qiPillChoice or "Auto",bodyPillChoice=_prevSt and _prevSt.bodyPillChoice or "Auto",pillFallbackAuto=(_prevSt and _prevSt.pillFallbackAuto==true)or false,pillInvCache=_prevSt and _prevSt.pillInvCache or nil,
pillInvCacheAt=0,pillFallbackActive={},endgameStatMode=_prevSt and _prevSt.endgameStatMode or "Auto",endgameQiStation=_prevSt and _prevSt.endgameQiStation or "Auto",endgameBodyStation=_prevSt and _prevSt.endgameBodyStation or "Auto",endgameConfigRev=0,chestCollectAll=not(_prevSt and _prevSt.chestCollectAll==false),chestIncludeGuarded=not(_prevSt and _prevSt.chestIncludeGuarded==false),chestFilter={
T1=not(_prevSt and type(_prevSt.chestFilter)=="table"and _prevSt.chestFilter.T1==false),T2=not(_prevSt and type(_prevSt.chestFilter)=="table"and _prevSt.chestFilter.T2==false),T3=not(_prevSt and type(_prevSt.chestFilter)=="table"and _prevSt.chestFilter.T3==false),T4=not(_prevSt and type(_prevSt.chestFilter)=="table"and _prevSt.chestFilter.T4==false),T5=not(_prevSt and type(_prevSt.chestFilter)=="table"and _prevSt.chestFilter.T5==false),
Buried=not(_prevSt and type(_prevSt.chestFilter)=="table"and _prevSt.chestFilter.Buried==false),},bossSafetyVersion=5,chestCooldowns={},lastChestCheck=0,bossDeaths=_prevSt and _prevSt.bossDeaths or{},bossHuntCooldowns=_prevSt and _prevSt.bossHuntCooldowns or{},bossRecovery=(_prevSt and _prevSt.bossRecovery and not _prevSt.bossRecovery.targetQi)and _prevSt.bossRecovery or nil,combatRetryAfter=0,
savedShrineId=_curLp and _curLp:GetAttribute("SpawnShrine")or nil,savedShrinePos=nil,statusText="Starting...",questText="-",objText="-",swingId=1000,comboIdx=0,lastMerchantCheck=0,lastMerchantStonesSnap=0,lastMerchantMinMissingCost=25000,lastMerchantManualResetAt=0,lastPillCheck=0,lastPillPauseReq={},autoPausedByScript={},lastStationActionAt=0,isToolTraining=false,toolTrainingStat=nil,lastRewardCheck=0,lastAutoBtCheck=0,lastTitleCheck=0,
lastTitleFetchAt=0,lastTitleRemoteAt=0,lastTitleContext=nil,lastTitleTargetKey=nil,lastDomainToggleAt=0,lastBloodlineCheck=0,lastBloodlineContext=nil,lastRecoverMaint=0,lastRecoverChest=0,lastCharSpawnAt=os.clock(),lastHurtAt=0,lastShrineTravelAt=0,comboShrineTargetId=nil,lastSteleAttempt=0,lastBossHunt=0,flightCheckedAt=0,flightSkillId=nil,flightSkills=nil,dashSkillId="QiDash",lastSkillUse={},skippedQuests={},stationLockCooldown={},
stationSkipUntil={},conns={},hurtConn=nil,lastAptRoll=nil,activeTrial=nil,circuitTrialActive=false,mobTells={},combatBlocking=false,lastParrySuccessAt=0,ownedGoldenBell=false,skillMeta=nil,rootAnywhereUnlocked=nil,rootAnywhereCheckedAt=0,lastSmartRespawnAt=0,respawnTeleporting=false,loopGen=0,lastLoopBeat=0,btCache=nil,questStateCache=nil,questStateCacheAt=0,lastBlessingAttempt=0,lastSectCheck=0,lastMiscCheck=0,lastRefineCheck=0,lastMaintAt=0,
lastAntiAfkPulseAt=0,antiAfkPulseCount=0,}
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
end))do local bchR=ReplicatedStorage:FindFirstChild("Remotes")and ReplicatedStorage.Remotes:FindFirstChild("BasicCombatHit")if bchR and bchR:IsA("RemoteEvent")then
table.insert(state.conns,bchR.OnClientEvent:Connect(function(uid)if tonumber(uid)==lp.UserId then
state._meleeHitCount=(state._meleeHitCount or 0)+1
end
end))end
end
local function bindCharHurtTracker(char)if state.hurtConn then
pcall(function()state.hurtConn:Disconnect()end)state.hurtConn=nil
end
if not char then return end
task.spawn(function()local hum=char:FindFirstChildOfClass("Humanoid")or char:WaitForChild("Humanoid",6)if not hum or not state.running then return end local prevHp=hum.Health
 local prevMaxHp=hum.MaxHealth
state.hurtConn=hum.HealthChanged:Connect(function(newHp)local curMaxHp=hum.MaxHealth local maxDropped=curMaxHp<prevMaxHp-0.5
if newHp<prevHp-0.5 and newHp>0 and(not maxDropped or newHp<curMaxHp*0.995)then
state.lastHurtAt=os.clock()end
prevHp=newHp
prevMaxHp=curMaxHp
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
local skillCdEv=Remotes:FindFirstChild("SkillCooldown")if skillCdEv and skillCdEv:IsA("RemoteEvent")then
table.insert(state.conns,skillCdEv.OnClientEvent:Connect(function(sk,dur)if not state.running or type(sk)~="string"then return end local d=tonumber(dur)if not d or d<=0 or d>=3600 then return end local untilT=os.clock()+d+0.12
state._skillCdUntil=state._skillCdUntil or{}state._skillCdUntil[sk]=math.max(state._skillCdUntil[sk]or 0,untilT)if sk=="Flight"or sk=="SwordFlight"then
state._flightCdUntil=math.max(state._flightCdUntil or 0,untilT)end
end))end
local skillResEv=Remotes:FindFirstChild("SkillResult")if skillResEv and skillResEv:IsA("RemoteEvent")then
table.insert(state.conns,skillResEv.OnClientEvent:Connect(function(ok,sk,msg,extra)if not state.running or type(sk)~="string"then return end
if sk=="QiBlast"then
if ok==true and type(extra)=="table"and extra.prepared==true then local pend=state._qiBlastPending
if pend and(os.clock()-(pend.at or 0))<=1.5 then
state._qiBlastPending=nil local nowQB=os.clock()state.lastSkillUse["QiBlast"]=nowQB
state._actionBusyUntil=math.max(state._actionBusyUntil or 0,nowQB+0.55)local cNow=lp.Character local rNow=cNow and cNow:FindFirstChild("HumanoidRootPart")local pNow=pend.payload
if rNow and pend.tPos then local dv=pend.tPos-rNow.Position
pNow={aimOrigin=rNow.Position,aimDirection=dv.Magnitude>0.1 and dv.Unit or pend.dir,targetPosition=pend.tPos,targetInstance=pend.targetInst}end
pcall(function()R.RequestSkill:FireServer("QiBlast","QuickRelease",pNow)end)end
return
elseif ok==false then
state._qiBlastPending=nil
end
end
if ok==false and type(msg)=="string"then local gDR=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagRecordSkillReject
if gDR then pcall(gDR,sk,msg)end local lm=msg:lower()if lm:find("cooldown",1,true)then local nowR=os.clock()state.lastSkillUse[sk]=math.max(state.lastSkillUse[sk]or 0,nowR)state._skillCdUntil=state._skillCdUntil or{}local extraCd=(sk=="FloatingSword"and 10.2)or(sk=="QiBlast"and 15.0)or 1.8
state._skillCdUntil[sk]=math.max(state._skillCdUntil[sk]or 0,nowR+extraCd)if sk=="Flight"or sk=="SwordFlight"then
state._flightCdUntil=math.max(state._flightCdUntil or 0,nowR+3.5)end
elseif sk=="AirJump"then
state._airJumpBlockedUntil=math.max(state._airJumpBlockedUntil or 0,os.clock()+10.0)elseif sk=="Block"and(lm:find("guard",1,true)or lm:find("tired",1,true))then
state.guardBrokenUntil=math.max(state.guardBrokenUntil or 0,os.clock()+1.2)state.combatBlocking=false
pcall(function()R.RequestSkill:FireServer("Block","Stop")end)elseif lm:find("sealed",1,true)then local nowR=os.clock()state._skillCdUntil=state._skillCdUntil or{}state._skillCdUntil[sk]=math.max(state._skillCdUntil[sk]or 0,nowR+3.0)if sk=="Flight"or sk=="SwordFlight"then
state._flightCdUntil=math.max(state._flightCdUntil or 0,nowR+3.0)end
elseif lm:find("boosting",1,true)or lm:find("calling thunder",1,true)or lm:find("busy",1,true)or lm:find("finish what",1,true)or lm:find("charging",1,true)or lm:find("stagger",1,true)then local nowB=os.clock()local info=state.skillMeta and state.skillMeta.byId and state.skillMeta.byId[sk]local baseCd=info and tonumber(info.cooldown)or 0
state.lastSkillUse[sk]=math.max(0,nowB-math.max(0,baseCd-0.9))state._actionBusyUntil=math.max(state._actionBusyUntil or 0,nowB+0.55)if sk=="Flight"or sk=="SwordFlight"then
state._flightCdUntil=math.max(state._flightCdUntil or 0,nowB+0.85)end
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
local function sendAntiAfkPulse()local nowP=os.clock()state.lastAntiAfkPulseAt=nowP
state.antiAfkPulseCount=(state.antiAfkPulseCount or 0)+1
if R.ReportActivity then
state.lastActivityReportAt=nowP
pcall(function()R.ReportActivity:FireServer(true)end)end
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
local function touchLoopBeat()local nowB=os.clock()state.lastLoopBeat=nowB
if state.running and nowB-(state.lastActivityReportAt or 0)>=25 then
state.lastActivityReportAt=nowB
if R.ReportActivity then
pcall(function()R.ReportActivity:FireServer(true)end)end
if nowB-(state.lastAntiAfkPulseAt or 0)>=75 then
state.lastAntiAfkPulseAt=nowB
task.spawn(sendAntiAfkPulse)end
end
end
local function safeRequestStreamAround(pos,timeout)return false
end
local function safeInvoke(remote,timeout,...)if not remote then return false,"missing"end
if not state.running then return false,"stopped"end local args=table.pack(...)
 local tInv0=os.clock()local co=coroutine.running()local done,ok,res=false,false,nil local yielded,resumed,timedOut=false,false,false local timeoutThread=nil local function wake()if yielded and not resumed then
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
if not done then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog local nowT=os.clock()state._rToLog=state._rToLog or{}if gD and state.running and nowT-(state._rToLog[remote.Name]or 0)>=2.0 then
state._rToLog[remote.Name]=nowT
pcall(gD,"SYS","REMOTE_TIMEOUT",{r=remote.Name,to=tonumber(timeout)or 5.5})end
return false,state.running and "timeout"or "stopped"end
if not ok then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SYS","REMOTE_ERR",{r=remote.Name,err=tostring(res[2]):sub(1,140)})end
return false,res[2]end local invSec=os.clock()-tInv0
if invSec>=1.8 then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog local nowS=os.clock()state._rSlowLog=state._rSlowLog or{}if gD and nowS-(state._rSlowLog[remote.Name]or 0)>=2.0 then
state._rSlowLog[remote.Name]=nowS
pcall(gD,"PERF","REMOTE_SLOW",{r=remote.Name,remote=remote.Name,sec=math.floor(invSec*100)/100,status=string.format("%s took %.2fs",remote.Name,invSec)})end
end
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
task.wait(0.15)end local ts=lp:GetAttribute("TrainingState")if ts=="Training"or ts=="Action"or ts=="Entering"or ts=="Exiting"then local _,hTr=getChar()if hTr then pcall(function()hTr:UnequipTools()end)end local tEx=os.clock()while os.clock()-tEx<1.8 do local stNow=lp:GetAttribute("TrainingState")if stNow~="Training"and stNow~="Action"and stNow~="Entering"and stNow~="Exiting"then break end
task.wait(0.04)end
end
end
local function ensureWaterRunning()if lp:GetAttribute("InFallenRift")==true or(lp:GetAttribute("InSectBase")~=nil and lp:GetAttribute("InSectBase")~=false and lp:GetAttribute("InSectBase")~="")then return end local _,_,wrHrp=getChar()if wrHrp and wrHrp.Position.X>22000 and wrHrp.Position.Z>22000 then return end
if wrHrp and wrHrp.Position.Z<-3000 and wrHrp.Position.X>-5000 then return end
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
local function isYellowSpringsPos(pos)return pos~=nil and pos.X<=-25100
end
local function isSectBaseServer()return SECT_BASE_PLACE_IDS[game.PlaceId]==true
end
local function isSectBasePos(v)return v~=nil and v.X>22000 and v.Z>22000
end
local function isInSectBaseNow()if isSectBaseServer()then return true end local sbAttr=lp:GetAttribute("InSectBase")if sbAttr~=nil and sbAttr~=false and sbAttr~=""then return true end local _,_,hrp=getChar()return hrp~=nil and isSectBasePos(hrp.Position)end
local function isFallenRiftPos(v)return v~=nil and v.X>14000 and not isSectBasePos(v)end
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
local function isInCaveNow()if lp:GetAttribute("InFallenRift")==true or isInSectBaseNow()then return false end local _,_,hrp=getChar()if hrp then
if isFallenRiftPos(hrp.Position)or isSectBasePos(hrp.Position)then return false end
if hrp.Position.X>=-10000 then return false end
return true
end
return lp:GetAttribute("InCave")==true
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
if lp:GetAttribute("SoulProjected")==true and type(state._dayProjSpot)=="table"and state._dayProjSpot.statCap then
return true,state._dayProjSpot.statCap
end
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
local function isTravelScreenLoading()if lp:GetAttribute("CaveTrip")==true then return true end local ts=lp:FindFirstChild("PlayerGui")and lp.PlayerGui:FindFirstChild("TravelScreen")
 local rt=ts and ts.Enabled and ts:FindFirstChild("Root")return rt~=nil and rt.Visible==true
end
local function isLegitAnchor()if isTravelScreenLoading()or isInTrialOrBreakthrough()then return true end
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
local function ensureFlight(wantActive)local isProjSoul=(lp:GetAttribute("SoulProjected")==true)
if wantActive and(isInSectBaseNow()or os.clock()<(state._flightCdUntil or 0)or os.clock()<((state._skillCdUntil and state._skillCdUntil["Flight"])or 0)or os.clock()<(state._actionBusyUntil or 0)or lp:GetAttribute("HitStunned")==true or lp:GetAttribute("IsCallingThunder")==true or lp:GetAttribute("IsChargingQiBlast")==true or lp:GetAttribute("IsDharmaCharging")==true or lp:GetAttribute("IsGoldenBell")==true or lp:GetAttribute("IsSoulReaping")==true or lp:GetAttribute("Skill_QiankunSack_Active")==true or(not isProjSoul and(lp:GetAttribute("CurrentTrainingStation")~=nil or lp:GetAttribute("TrainingState")=="Entering"or lp:GetAttribute("TrainingState")=="Exiting"or isActivelyTraining()))or os.clock()<(state._channelBusyUntil or 0)or lp:GetAttribute("IsAbsoluteZeroDomainGrowing")==true or lp:GetAttribute("IsSoulflameDomainGrowing")==true or os.clock()-(state.lastDomainToggleAt or 0)<1.35)then
return false
end local function dismountAll()if state._dismountActive then local wt=os.clock()while state._dismountActive and os.clock()-wt<1.9 do
task.wait(0.04)end local _,humW,hrpW=getChar()if not isFlightBusyOrResidual(humW,hrpW)then
return true
end
end
state._dismountActive=true local wasFlyingBefore=isFlyingNow()local ok=pcall(function()clearFlightAttrs()local stopTry=0 local function sendStopRemotes()stopTry=stopTry+1 local sfActive=lp:GetAttribute("Skill_SwordFlight_Active")==true or lp:GetAttribute("SwordFlightBusy")==true local flActive=lp:GetAttribute("Skill_Flight_Active")==true or lp:GetAttribute("FlightStartPending")~=nil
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
if wasFlyingBefore and not isFlyingNow()then
state._flightCdUntil=math.max(state._flightCdUntil or 0,os.clock()+3.0)end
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
if fid=="SwordFlight"then
task.spawn(function()if isFlyingNow()or hum.FloorMaterial==Enum.Material.Air then return end
VirtualInputManager:SendKeyEvent(true,Enum.KeyCode.Space,false,game)task.wait(0.05)VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)end)end local jt=os.clock()while hum.FloorMaterial~=Enum.Material.Air and os.clock()-jt<0.28 do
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
getgenv().__TocEnv={
CAVE_ENTRANCE_POS=CAVE_ENTRANCE_POS,CAVE_GALLERY_POS=CAVE_GALLERY_POS,CAVE_NOQ_CELL=CAVE_NOQ_CELL,CHEST_TIER_DEFS=CHEST_TIER_DEFS,MAX_SURFACE_RADIUS=MAX_SURFACE_RADIUS,PILL_BY_ID=PILL_BY_ID,PILL_DEFS=PILL_DEFS,R=R,RARITY_RANK=RARITY_RANK,Remotes=Remotes,SCAN_ANGLES=SCAN_ANGLES,SEA_Y=SEA_Y,SECT_HALL_DOOR=SECT_HALL_DOOR,SECT_HALL_LAND=SECT_HALL_LAND,WORLD_CENTER=WORLD_CENTER,buildNavExcludes=buildNavExcludes,canEntryBreakthrough=canEntryBreakthrough,clearFlightAttrs=clearFlightAttrs,ensureFlight=ensureFlight,ensureWaterRunning=ensureWaterRunning,firePillPause=firePillPause,getBreakthroughInfoCached=getBreakthroughInfoCached,getCaveNoQGrid=getCaveNoQGrid,getChar=getChar,getFlightSkillId=getFlightSkillId,getQuestStateCached=getQuestStateCached,getSelectedPill=getSelectedPill,hasFlightClearance=hasFlightClearance,invalidateBreakthroughCache=invalidateBreakthroughCache,isActivelyTraining=isActivelyTraining,isAtPeakRealms=isAtPeakRealms,isCavePos=isCavePos,isCrawlZonePos=isCrawlZonePos,isFallenRiftPos=isFallenRiftPos,isFlightBusyOrResidual=isFlightBusyOrResidual,isFlyingNow=isFlyingNow,isInCaveNow=isInCaveNow,isInSectBaseNow=isInSectBaseNow,isInTrialOrBreakthrough=isInTrialOrBreakthrough,isInsideSectHall=isInsideSectHall,isLegitAnchor=isLegitAnchor,isSectBasePos=isSectBasePos,isSectBaseServer=isSectBaseServer,isTravelScreenLoading=isTravelScreenLoading,isYellowSpringsPos=isYellowSpringsPos,leaveStation=leaveStation,lp=lp,pillMatchesStat=pillMatchesStat,rayCeiling=rayCeiling,rayCollidable=rayCollidable,rayFloor=rayFloor,resolvePath=resolvePath,safeInvoke=safeInvoke,safeRequestStreamAround=safeRequestStreamAround,sendAntiAfkPulse=sendAntiAfkPulse,setFlightBKey=setFlightBKey,setFlightWKey=setFlightWKey,sphereCollidable=sphereCollidable,state=state,syncAutoPausePills=syncAutoPausePills,toVec3=toVec3,touchLoopBeat=touchLoopBeat,unstickAnchor=unstickAnchor
}

end)()
-- ===== part 2: toc_part2.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local RunService=game:GetService("RunService")
local CAVE_NOQ_CELL,SCAN_ANGLES,SEA_Y,buildNavExcludes,clearFlightAttrs,ensureFlight,getCaveNoQGrid,getChar,getFlightSkillId,isCavePos=E.CAVE_NOQ_CELL,E.SCAN_ANGLES,E.SEA_Y,E.buildNavExcludes,E.clearFlightAttrs,E.ensureFlight,E.getCaveNoQGrid,E.getChar,E.getFlightSkillId,E.isCavePos
local isCrawlZonePos,isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,isInsideSectHall,isYellowSpringsPos,lp,rayCeiling,rayCollidable,rayFloor=E.isCrawlZonePos,E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.isInsideSectHall,E.isYellowSpringsPos,E.lp,E.rayCeiling,E.rayCollidable,E.rayFloor
local setFlightBKey,setFlightWKey,sphereCollidable,state=E.setFlightBKey,E.setFlightWKey,E.sphereCollidable,E.state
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
local function baseCombatHealth(hum)local multiplier=math.max(1,tonumber(lp:GetAttribute("ActiveSkillHealthMultiplier"))or 1)return hum.MaxHealth/multiplier,multiplier
end
local function combatResourcesReady(minFrac)local frac=minFrac or 0.25 local stats=lp:FindFirstChild("Stats")for _,pair in ipairs({{"CurrentStamina","MaxStamina"},{"CurrentQiEnergy","MaxQiEnergy"}})do local cur=stats and stats:FindFirstChild(pair[1])local max=stats and stats:FindFirstChild(pair[2])if cur and max and max.Value>0 and cur.Value<max.Value*frac then return false end
end
return true
end
local function getCombatGroundExclude(char,mob)local ex={char,mob}local mapTerrain=workspace:FindFirstChild("Map")and workspace.Map:FindFirstChild("Terrain")if mapTerrain and mapTerrain:FindFirstChild("Trees")then
table.insert(ex,mapTerrain.Trees)end local caveFolder=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("Cave")if caveFolder and caveFolder:FindFirstChild("Foliage")then
table.insert(ex,caveFolder.Foliage)end
return ex
end
local function safeCombatGroundPos(fromPos,wantedXZ,groundEx,wallEx)local floor=rayFloor(wantedXZ+Vector3.new(0,14,0),-42,groundEx)if not floor then return nil end
if isInCaveNow()and floor.Position.Y<480 then return nil end local dest=Vector3.new(wantedXZ.X,floor.Position.Y+3,wantedXZ.Z)
 local origin=Vector3.new(fromPos.X,math.max(fromPos.Y,dest.Y)+1.5,fromPos.Z)local delta=Vector3.new(dest.X-origin.X,0,dest.Z-origin.Z)if delta.Magnitude>1 and rayCollidable(origin,delta,wallEx)then
return nil
end
return dest
end
local function classifyTitleTarget(mob,isBoss)local id=tostring(mob:GetAttribute("MobId")or mob.Name)local style=tostring(mob:GetAttribute("MobCombatStyle")or "")local full=mob:GetFullName()local isSS=full:find("SwordSect",1,true)~=nil
or id=="SwordMasterBao"or id=="GiftedSwordDisciple"or id=="SwordPatriarch"or id:find("SwordDisciple",1,true)~=nil local isBD=id:find("Bandit",1,true)~=nil local isBS=(style=="Beast")return{isBoss=isBoss==true,SwordSect=isSS,Bandit=isBD,Beast=isBS,key=(isBoss and "B:"or "M:")..(isSS and "SS"or isBD and "BD"or isBS and "BS"or "G"),}end
local _combatAirAim=nil
local _combatAirSteerBound=false
local function setCombatAirAim(aimUnit)_combatAirAim=aimUnit
if aimUnit and not _combatAirSteerBound then
_combatAirSteerBound=true
pcall(function()RunService:UnbindFromRenderStep("TocCombatFlightSteer")end)RunService:BindToRenderStep("TocCombatFlightSteer",Enum.RenderPriority.Camera.Value+8,function()if _combatAirAim and state.running and(state.autoQuest or state._manualU1Task or lp:GetAttribute("SoulProjected")==true)and isFlyingNow()then local cam=workspace.CurrentCamera
if cam then local flatAim=Vector3.new(_combatAirAim.X,0,_combatAirAim.Z)local clampedAim=_combatAirAim
if flatAim.Magnitude>0.05 then
clampedAim=Vector3.new(_combatAirAim.X,math.clamp(_combatAirAim.Y,-0.80,0.80),_combatAirAim.Z).Unit
end local cp=cam.CFrame.Position local look=cam.CFrame.LookVector:Lerp(clampedAim,0.65)cam.CFrame=CFrame.lookAt(cp,cp+(look.Magnitude>0.01 and look.Unit or clampedAim))end
end
end)elseif not aimUnit and _combatAirSteerBound then
_combatAirSteerBound=false
pcall(function()RunService:UnbindFromRenderStep("TocCombatFlightSteer")end)pcall(function()setFlightWKey(false)end)end
end
local function isNearStuckPocket(pos)if not pos or not state.stuckPockets then return false end local now=os.clock()for i =#state.stuckPockets,1,-1 do
 local pk=state.stuckPockets[i]if now>=pk.untilAt then
table.remove(state.stuckPockets,i)elseif(pos-pk.pos).Magnitude<=14 then
return true
end
end
return false
end
local function recordStuckPocket(pos)if not pos then return end
state.stuckPockets=state.stuckPockets or{}local now=os.clock()for _,pk in ipairs(state.stuckPockets)do
if(pos-pk.pos).Magnitude<=10 then
pk.untilAt=now+25
return
end
end
table.insert(state.stuckPockets,{pos=pos,untilAt=now+25})if #state.stuckPockets>16 then
table.remove(state.stuckPockets,1)end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"MOVE","STUCK_POCKET",{pos=pos,status=tostring(state.statusText or "")})end
end
local function hasGeometryOverlap(pos,_wallExclude,char,partRad,caveMarginBump,tightTerrain)local c=char or lp.Character
if not pos or not c then return false end local ov=OverlapParams.new()ov.FilterType=Enum.RaycastFilterType.Exclude
 local ex={c}local ms=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")if ms then table.insert(ex,ms)end
ov.FilterDescendantsInstances=ex local probePos=pos+Vector3.new(0,0.6,0)local upperCheckDone,upperCheckHit=false,nil
for _,p in ipairs(workspace:GetPartBoundsInRadius(probePos,partRad or 0.95,ov))do
if p.CanCollide and p.Name~="Terrain"and p.Name~="LocalWaterRunningSupport"and p.Name~="LocalAirWalkSupport"then local topY=p.Position.Y+p.Size.Y*0.5 local isGnd=isGroundInstance(p)if not isGnd and topY>pos.Y-1.15 then
return true
elseif isGnd and topY>pos.Y+0.5 then
if math.max(p.Size.X,p.Size.Y,p.Size.Z)<=20
or rayCollidable(pos+Vector3.new(0,1.5,0),Vector3.new(0,3.5,0),ex)~=nil then
return true
end
if not upperCheckDone then
upperCheckDone=true
upperCheckHit=rayCollidable(pos+Vector3.new(0,140,0),Vector3.new(0,-137.5,0),ex)end
if upperCheckHit and upperCheckHit.Instance==p then
return true
end
end
end
end
do local tPos=pos+Vector3.new(0,1.8,0)local gx,gy,gz=math.floor(tPos.X/4)*4,math.floor(tPos.Y/4)*4,math.floor(tPos.Z/4)*4 local okVox,mats,occ=pcall(function()return workspace.Terrain:ReadVoxels(Region3.new(Vector3.new(gx,gy,gz),Vector3.new(gx+4,gy+4,gz+4)),4)end)if okVox and mats and occ then
 local mat=mats[1]and mats[1][1]and mats[1][1][1]local oVal=occ[1]and occ[1][1]and occ[1][1][1]if mat and mat~=Enum.Material.Air and mat~=Enum.Material.Water and(oVal or 0)>=0.45 then
return true
end
end
end
if isCavePos(pos)then local buckets=getCaveNoQGrid()local arr=buckets and buckets[math.floor(pos.X/CAVE_NOQ_CELL)*65536+math.floor(pos.Z/CAVE_NOQ_CELL)]if arr then
for _,entry in ipairs(arr)do local p=entry.part
if p.Parent and p.CanCollide and(p.Position.Y+entry.hs.Y)>pos.Y-1.15 then local loc=entry.cf:PointToObjectSpace(probePos)local margin=(entry.isShell and-0.8 or 0.85)+(caveMarginBump or 0)if math.abs(loc.X)<=entry.hs.X+margin and math.abs(loc.Y)<=entry.hs.Y+margin and math.abs(loc.Z)<=entry.hs.Z+margin then
return true
end
end
end
end
end local horizReach=tightTerrain and 1.85 or 2.1 local horizHits,terrainHorizHits=0,0
for _,hVec in ipairs({Vector3.new(horizReach,0,0),Vector3.new(-horizReach,0,0),Vector3.new(0,0,horizReach),Vector3.new(0,0,-horizReach)})do local hh=rayCollidable(pos+Vector3.new(0,0.8,0),hVec,ex)if hh then
horizHits+=1
if hh.Instance and hh.Instance:IsA("Terrain")then terrainHorizHits+=1 end
end
end local ceilHit=rayCollidable(pos+Vector3.new(0,0.5,0),Vector3.new(0,2.4,0),ex)if horizHits>=4 or(ceilHit~=nil and horizHits>=3)then
return true
end local topTerrainHit=rayCollidable(pos+Vector3.new(0,4.5,0),Vector3.new(0,-3.5,0),ex)if topTerrainHit and topTerrainHit.Instance and topTerrainHit.Instance:IsA("Terrain")and topTerrainHit.Position.Y>pos.Y+1.1 and terrainHorizHits>=2 then
return true
end
return false
end
local function isTrappedInGeometry(pos,_wallExclude,char)return hasGeometryOverlap(pos,_wallExclude,char,0.95,0,true)end
local function isSafeToRestoreCollision(pos,_wallExclude,char)return not hasGeometryOverlap(pos,_wallExclude,char,1.08,0.2,false)end
local GROTTO_NODES={arch=Vector3.new(-24090,606,-2),altar=Vector3.new(-23992,602,12),entE=Vector3.new(-23964,601,12),galW=Vector3.new(-23824,601,12),galM=Vector3.new(-23796,600,40),galE=Vector3.new(-23698,599,54),galEnd=Vector3.new(-23572,594,68),den=Vector3.new(-23460,594,124),denExit=Vector3.new(-23404,590,180),ramp1=Vector3.new(-23390,576,250),ramp2=Vector3.new(-23376,558,320),coilsN=Vector3.new(-23362,552,376),
coilsM=Vector3.new(-23348,552,432),coilsS=Vector3.new(-23446,552,530),lakeGate=Vector3.new(-23544,542,586),lakeEntry=Vector3.new(-23600,537,628),lakeE=Vector3.new(-23628,536,642),lakeCenter=Vector3.new(-23754,536,648),lakeW=Vector3.new(-23880,528,656),lakeSW=Vector3.new(-23908,528,684),hallApp=Vector3.new(-23936,537,698),hallEntry=Vector3.new(-24062,527,712),stillBreath=Vector3.new(-24104,524,698),hallCenter=Vector3.new(-24146,524,656),
hallWest=Vector3.new(-24230,524,684),hallNW=Vector3.new(-24230,524,656),abyssRamp=Vector3.new(-24300,522,586),abyssTurn=Vector3.new(-24370,516,474),abyssSlope=Vector3.new(-24384,514,432),abyssMid=Vector3.new(-24398,514,320),abyss=Vector3.new(-24398,508,194),abyssSouth=Vector3.new(-24440,514,110),abyssYanluo=Vector3.new(-24468,514,54),springsGate=Vector3.new(-24496.9,518.0,393.2),springsIn=Vector3.new(-25500.0,525.8,420.4),
naiheBridge=Vector3.new(-25600,524,600),hallTenCourts=Vector3.new(-25380,524,703),veiledE=Vector3.new(-23646,541,563),veiled1=Vector3.new(-23716,542,523),veiled2=Vector3.new(-23796,541,523),veiled=Vector3.new(-23866,539,513),veiled4=Vector3.new(-23926,537,563),veiledW=Vector3.new(-23976,532,623),veiledExit=Vector3.new(-24006,529,673),hollowEntry=Vector3.new(-24356,522,726),hollowMid=Vector3.new(-24440,520,824),hollow=Vector3.new(-24524,517,894),
hollowW=Vector3.new(-24622,517,964),coffin=Vector3.new(-24720,512,1062),coffinS=Vector3.new(-24776,511,1132),puppetEntry=Vector3.new(-24776,506,1258),puppet=Vector3.new(-24790,506,1272),}
local function scanBestDirection(cur,dest,wallExclude,groundExclude,prefSide,inCave,prevDir,isFly,skipIdleDanger)local flatGoal=Vector3.new(dest.X-cur.X,0,dest.Z-cur.Z)local flatDist=flatGoal.Magnitude
if flatDist<0.05 then
return Vector3.new(0,0,-1),0,true,false,16,16,false
end local goalDir=flatGoal.Unit local scanDist=inCave
and(isFly and math.min(34,math.max(12,flatDist))or math.min(22,math.max(8,flatDist)))or math.min(isFly and 48 or 24,math.max(8,flatDist))local probeRadius=isFly and 1.4 or 1.15 local waterReady=lp:GetAttribute("Skill_WaterRunning_Active")==true local ceilHere=rayCeiling(cur,18,wallExclude)local ceilRoom=ceilHere and(ceilHere.Position.Y-cur.Y)or 99 local surfCeil=(not inCave)and rayCeiling(cur+Vector3.new(0,1.0,0),32,wallExclude)or nil
 local effCeilRoom=surfCeil and(surfCeil.Position.Y-cur.Y)or ceilRoom local floorProbeTop=math.min(inCave and 5.0 or 12.0,math.max(1.5,effCeilRoom-1.2))local scanDangers=getDangerMobs(nil)local ignoreIdleDanger=skipIdleDanger or isInsideSectHall(cur)or isInsideSectHall(dest)local flatGoalVec=Vector3.new(dest.X-cur.X,0,dest.Z-cur.Z)local scanGoalDir=flatGoalVec.Magnitude>0.5 and flatGoalVec.Unit or Vector3.new(1,0,0)local nRays=#SCAN_ANGLES
 local rays=table.create(nRays)local directClear=true local directLowCurb=false local fwdClr0=scanDist local canFlyOver=false local slideDir=nil
for i,ang in ipairs(SCAN_ANGLES)do local rad=math.rad(ang)local c,s=math.cos(rad),math.sin(rad)local candDir=Vector3.new(goalDir.X*c-goalDir.Z*s,0,goalDir.X*s+goalDir.Z*c)local bodyHit=sphereCollidable(cur+Vector3.new(0,isFly and 2.5 or 2.9,0),candDir*scanDist,probeRadius,wallExclude)local clr=bodyHit and bodyHit.Distance or scanDist local overOpen=false
if not isFly then local kneeHit=rayCollidable(cur+Vector3.new(0,1.35,0),candDir*scanDist,wallExclude)if ang==0 then
directLowCurb=(kneeHit~=nil and(not bodyHit or kneeHit.Distance+2.0<bodyHit.Distance))end
if kneeHit and kneeHit.Distance<clr then local stepRoom=bodyHit and(bodyHit.Distance-kneeHit.Distance)or(scanDist-kneeHit.Distance)if stepRoom<3.5 then
clr=kneeHit.Distance
end
end
end
if clr<scanDist-0.5 and ceilRoom>=(isFly and 9.5 or 7.2)then local overDist=math.min(scanDist,clr+14)local overHit=sphereCollidable(cur+Vector3.new(0,isFly and 6.5 or 5.2,0),candDir*overDist,1.05,wallExclude)if not overHit then
overOpen=true
end
end
if ang==0 then
fwdClr0=clr
directClear=(clr>=scanDist-0.5)canFlyOver=(clr<scanDist-0.5)and overOpen
if bodyHit then local nFlat=Vector3.new(bodyHit.Normal.X,0,bodyHit.Normal.Z)if nFlat.Magnitude>0.1 then local nu=nFlat.Unit local tang=goalDir-nu*goalDir:Dot(nu)if tang.Magnitude>0.12 then
slideDir=tang.Unit
end
end
end
end local probeDist=math.min(10,math.max(3.5,clr-1))local aheadFloor=rayFloor(cur+candDir*probeDist+Vector3.new(0,floorProbeTop,0),inCave and-80 or-90,groundExclude)local floorPenalty=0
if inCave then
if not aheadFloor or aheadFloor.Position.Y<475 then
floorPenalty=-280
elseif not isFly and(isCrawlZonePos(cur+candDir*5,dest)or isCrawlZonePos(Vector3.new(cur.X+candDir.X*probeDist,aheadFloor.Position.Y+3,cur.Z+candDir.Z*probeDist),dest))then
floorPenalty=-280
end
elseif aheadFloor and aheadFloor.Material==Enum.Material.Water and not waterReady and not isFly and cur.Y>SEA_Y+4 then
floorPenalty=-25
end
rays[i]={ang=ang,dir=candDir,clr=clr,eff=overOpen and math.max(clr,math.min(scanDist,clr+10))or clr,floorPenalty=floorPenalty,}end local bestScore=-math.huge local bestDir=goalDir local bestAngle=0 local bestClearance=0 local maxFwdClr=0
for i =1,nRays do local r=rays[i]if math.abs(r.ang)<=88 and r.floorPenalty>=0 and r.eff>maxFwdClr then
maxFwdClr=r.eff
end
end local blockReverse=maxFwdClr>=(isFly and 7.0 or 5.5)for i =1,nRays do local r=rays[i]local left=(i>1 and rays[i-1].floorPenalty>=0)and rays[i-1].eff or r.eff*0.45 local right=(i<nRays and rays[i+1].floorPenalty>=0)and rays[i+1].eff or r.eff*0.45 local smoothClr=0.52*r.eff+0.24*left+0.24*right local alignScore=r.dir:Dot(goalDir)*28 local gDot=r.dir:Dot(scanGoalDir)local backPen=0
if gDot<0 then
if blockReverse then
backPen=(gDot<-0.35)and-90 or-45
elseif gDot<-0.92 then
backPen=-12
end
end local dangerPen=0
if scanDangers and #scanDangers>0 then local candPos=cur+r.dir*20
for _,dg in ipairs(scanDangers)do
if(dest-dg.pos).Magnitude>55 and not(ignoreIdleDanger and not dg.inCombat)then local dNow=Vector2.new(cur.X-dg.pos.X,cur.Z-dg.pos.Z).Magnitude local dNext=Vector2.new(candPos.X-dg.pos.X,candPos.Z-dg.pos.Z).Magnitude
if dNext<dg.avoidRad then
dangerPen+=math.max(0,(dg.avoidRad-dNext)*0.45)+(dNext<dNow and 14 or-6)end
end
end
end local slideBonus=(slideDir and r.dir:Dot(slideDir)>0)and(r.dir:Dot(slideDir)*14)or 0 local momBonus=prevDir and(r.dir:Dot(prevDir)*((blockReverse and gDot<0)and 3 or 12))or 0 local hugBonus=(prefSide~=0 and(r.ang*prefSide>0))and 10 or 0 local straightBonus=(r.ang==0 and r.clr>=scanDist-0.5 and smoothClr>=scanDist*0.72)and 10 or 0 local clrTerm=(r.eff/scanDist)*44+(smoothClr/scanDist)*40 local nearWallPen=(r.clr<4.5)and(-75+r.clr*8)or 0
 local pocketPen=isNearStuckPocket(cur+r.dir*math.min(14,scanDist*0.6))and-85 or 0 local score=clrTerm+nearWallPen+pocketPen+alignScore+slideBonus+momBonus+hugBonus+straightBonus+r.floorPenalty+backPen-dangerPen
if score>bestScore then
bestScore=score
bestDir=r.dir
bestAngle=r.ang
bestClearance=r.clr
end
end
return bestDir,bestAngle,directClear,directLowCurb,bestClearance,fwdClr0,canFlyOver
end
local GRID_DIRS={{1,0},{-1,0},{0,1},{0,-1},{1,1},{1,-1},{-1,1},{-1,-1}}
local function computeGridPath(startPos,destPos,wallExclude,groundExclude,inCave,allowFlyHop)wallExclude=wallExclude or{}groundExclude=groundExclude or{}local flat=Vector3.new(destPos.X-startPos.X,0,destPos.Z-startPos.Z)local totalDist=flat.Magnitude
if totalDist<6 then return nil end local gridFlatDist=Vector2.new(destPos.X-startPos.X,destPos.Z-startPos.Z).Magnitude
 local nearRoof=(not inCave)and gridFlatDist<=90 and(rayCeiling(startPos+Vector3.new(0,1.5,0),110,groundExclude)~=nil
or rayCeiling(destPos+Vector3.new(0,1.5,0),110,groundExclude)~=nil
or(gridFlatDist<=75 and sphereCollidable(startPos+Vector3.new(0,2.8,0),Vector3.new(destPos.X-startPos.X,0,destPos.Z-startPos.Z),1.05,wallExclude)~=nil))local STEP=inCave and 8 or(nearRoof and 4 or(gridFlatDist<=240 and 8 or 16))local gridRad=(STEP==4)and 0.85 or 1.05 local gridDangers=getDangerMobs(nil)local maxSpan=inCave and 360 or 340 local localGoal=totalDist>maxSpan and(startPos+flat.Unit*(maxSpan-30))or destPos
 local gxTarget=math.floor((localGoal.X-startPos.X)/STEP+0.5)local gzTarget=math.floor((localGoal.Z-startPos.Z)/STEP+0.5)local function key(gx,gz)return gx*2001+gz end local function hCost(gx,gz)
 local dx,dz=(gx-gxTarget)*STEP,(gz-gzTarget)*STEP
return math.sqrt(dx*dx+dz*dz)end local startFl=rayFloor(startPos+Vector3.new(0,2.5,0),-14,groundExclude)
 local startY=(startFl and math.abs(startPos.Y-startFl.Position.Y)<=6)and startFl.Position.Y or(startPos.Y-3.0)local goalFl=rayFloor(Vector3.new(localGoal.X,localGoal.Y+2.5,localGoal.Z),-10,groundExclude)local goalTorsoY=(goalFl and math.abs(localGoal.Y-goalFl.Position.Y)<=6.0)and(goalFl.Position.Y+3.0)or localGoal.Y local open={{gx=0,gz=0,x=startPos.X,y=startY,z=startPos.Z,h=99,g=0,f=hCost(0,0)*1.18}}local gScore={[key(0,0)]=0}local cameFrom={}
 local posMap={[key(0,0)]=startPos}local cellCache={}local closed={}local expanded=0 local maxExpand=inCave and 540 or(STEP==4 and 720 or 480)local bestGoalKey=nil local closestKey,closestDist=key(0,0),totalDist
while #open>0 and expanded<maxExpand do local bestIdx=1
for i =2,#open do
if open[i].f<open[bestIdx].f then bestIdx=i end
end local cur=table.remove(open,bestIdx)local ck=key(cur.gx,cur.gz)if not closed[ck]then
closed[ck]=true
expanded=expanded+1 local dToGoal=Vector2.new(cur.x-localGoal.X,cur.z-localGoal.Z).Magnitude
if dToGoal<closestDist then
closestDist=dToGoal
closestKey=ck
end
if dToGoal<=STEP*1.45 then local endFrom=Vector3.new(cur.x,cur.y+3.0,cur.z)local endTo=Vector3.new(localGoal.X,goalTorsoY,localGoal.Z)if(endTo-endFrom).Magnitude<=1.0 or not sphereCollidable(endFrom,endTo-endFrom,gridRad,wallExclude)then
bestGoalKey=ck
break
end
end
for _,d in ipairs(GRID_DIRS)do local ngx,ngz=cur.gx+d[1],cur.gz+d[2]local nk=key(ngx,ngz)if not closed[nk]then local nx=startPos.X+ngx*STEP local nz=startPos.Z+ngz*STEP local cell=cellCache[nk]if cell==nil then local gEx=groundExclude or wallExclude local pTop local ch=rayCeiling(Vector3.new(nx,cur.y+1.0,nz),inCave and 38 or 110,inCave and wallExclude or gEx)if inCave then
pTop=ch and math.min(cur.y+18,ch.Position.Y-1.2)or(cur.y+18)elseif ch then
pTop=math.min(cur.y+10,ch.Position.Y-1.2)else
pTop=math.abs(cur.y-destPos.Y)<=12 and(math.max(cur.y,destPos.Y)+8)or math.max(cur.y+34,destPos.Y+28)end local fl=rayFloor(Vector3.new(nx,pTop,nz),inCave and-85 or-180,groundExclude)if inCave then
if fl and fl.Position.Y>=475 then local inCrawl=isCrawlZonePos(Vector3.new(nx,fl.Position.Y+3,nz),destPos,18)if inCrawl then
cell=false
else local ceilAt=rayCeiling(Vector3.new(nx,fl.Position.Y+1.5,nz),28,wallExclude)local hh=ceilAt and(ceilAt.Position.Y-fl.Position.Y)or 99
cell=(hh>=5.0)and{y=fl.Position.Y,h=hh}or false
end
else
cell=false
end
else local blockedByDanger=false
if gridDangers and #gridDangers>0 and Vector2.new(nx-destPos.X,nz-destPos.Z).Magnitude>42 then
for _,dg in ipairs(gridDangers)do
if dg.rank=="SuperBoss"and Vector2.new(nx-dg.pos.X,nz-dg.pos.Z).Magnitude<math.min(105,dg.criticalRad*0.78)then
blockedByDanger=true
break
end
end
end
if blockedByDanger then
cell=false
else local nY=fl and(fl.Material==Enum.Material.Water and(SEA_Y+3)or fl.Position.Y)or SEA_Y local ceilAt=rayCeiling(Vector3.new(nx,nY+1.5,nz),110,gEx)local hh=ceilAt and(ceilAt.Position.Y-nY)or 99
cell=(hh>=4.8)and{y=nY,h=hh}or false
end
end
cellCache[nk]=cell
end
if cell then local rise=cell.y-cur.y local maxRise=allowFlyHop and 30 or 24
if rise<=maxRise then local fromP=Vector3.new(cur.x,cur.y+3.0,cur.z)local toP=Vector3.new(nx,cell.y+3.2,nz)local blocked=sphereCollidable(fromP,toP-fromP,gridRad,wallExclude)local wpPos=Vector3.new(nx,cell.y+3.5,nz)local flyOverPen=0
if blocked and allowFlyHop and cell.h>=12 and(cur.h or 99)>=12 then local hopY=math.max(cur.y,cell.y)+7.2
if not sphereCollidable(Vector3.new(cur.x,hopY,cur.z),Vector3.new(nx-cur.x,0,nz-cur.z),gridRad,wallExclude)then
blocked=nil
wpPos=Vector3.new(nx,hopY,nz)flyOverPen=5
end
end
if not blocked then local stepLen=(d[1]~=0 and d[2]~=0)and(STEP*1.414)or STEP local slopePen=rise>14 and(rise*2.2)or math.max(0,rise)*0.35 local tightPen=(inCave and cell.h<10)and 6 or 0 local ng=cur.g+stepLen+slopePen+tightPen+flyOverPen
if not gScore[nk]or ng<gScore[nk]then
gScore[nk]=ng
cameFrom[nk]=ck
posMap[nk]=wpPos
table.insert(open,{gx=ngx,gz=ngz,x=nx,y=cell.y,z=nz,h=cell.h,g=ng,f=ng+hCost(ngx,ngz)*1.18})end
end
end
end
end
end
end
end local endKey=bestGoalKey or((closestDist<totalDist*0.72)and closestKey or nil)if not endKey then return nil end local rev={}
 local k=endKey
while k and cameFrom[k]do
table.insert(rev,posMap[k])k=cameFrom[k]end
if #rev==0 then return nil end local rawWps={}for i =#rev,1,-1 do
table.insert(rawWps,rev[i])end
if bestGoalKey then
table.insert(rawWps,localGoal)end
if #rawWps<=2 then return rawWps end local smoothed={rawWps[1]}
 local idx=1
while idx<#rawWps do local a=rawWps[idx]local picked=idx+1
for probe =#rawWps,idx+2,-1 do local b=rawWps[probe]local span=(b-a).Magnitude
if span<=(inCave and 96 or 160)and(not inCave or math.abs(b.Y-a.Y)<=14)then
if not sphereCollidable(a,b-a,gridRad,wallExclude)then
if not inCave then
picked=probe
break
end local mid=(a+b)*0.5 local mfl=rayFloor(mid+Vector3.new(0,6,0),-80,groundExclude)if mfl and mfl.Position.Y>=475 then
picked=probe
break
end
end
end
end
table.insert(smoothed,rawWps[picked])idx=picked
end
return smoothed
end
local GROTTO_EDGES={}do local function addChain(list,closed)for i =1,#list-1 do local a,b=list[i],list[i+1]GROTTO_EDGES[a]=GROTTO_EDGES[a]or{}GROTTO_EDGES[b]=GROTTO_EDGES[b]or{}table.insert(GROTTO_EDGES[a],b)table.insert(GROTTO_EDGES[b],a)end
if closed and #list>=2 then local a,b=list[1],list[2]end
end
addChain({"arch","altar","entE","galW","galM","galE","galEnd","den","denExit","ramp1","ramp2","coilsN","coilsM","coilsS","lakeGate","lakeEntry","lakeE","lakeCenter","lakeW","lakeSW","hallApp","hallEntry","stillBreath","hallCenter","hallNW","abyssRamp","abyssTurn","abyssSlope","abyssMid","abyss","abyssSouth","abyssYanluo"})addChain({"abyssSlope","springsGate","abyssMid"})addChain({"springsIn","naiheBridge","hallTenCourts"})
addChain({"stillBreath","hallWest","hallNW"})addChain({"hallWest","hollowEntry","hollowMid","hollow","hollowW","coffin","coffinS","puppetEntry","puppet"})addChain({"lakeGate","veiledE","veiled1","veiled2","veiled","veiled4","veiledW","veiledExit","hallEntry"})addChain({"veiledExit","hallApp"})end
local function isCaveLegClear(a,b,wallExclude,groundExclude,isFly)local ab=b-a local len=ab.Magnitude
if len<=0.5 then return true end
if len>(isFly and 170 or 140)or math.abs(b.Y-a.Y)>(isFly and 26 or 14)then
return false
end local probeY=isFly and 4.5 or 2.8
if sphereCollidable(a+Vector3.new(0,probeY,0),ab,isFly and 1.35 or 1.05,wallExclude)then
return false
end local gEx=groundExclude or wallExclude local steps=math.clamp(math.ceil(len/(isFly and 24 or 10)),2,isFly and 8 or 16)for i =1,steps-1 do local p=a+ab*(i/steps)local preCl=rayCeiling(p,24,wallExclude)local topY=preCl and math.min(p.Y+12,preCl.Position.Y-1.2)or(p.Y+12)if topY<p.Y-2.0 then return false end local fl=rayFloor(Vector3.new(p.X,topY,p.Z),-46,gEx)if not fl or fl.Position.Y<480 or fl.Position.Y>topY-1.5 then return false end
if not isFly and isCrawlZonePos(Vector3.new(p.X,fl.Position.Y+3,p.Z),b)then return false end
if isFly then local cl=rayCeiling(Vector3.new(p.X,fl.Position.Y+2.0,p.Z),60,wallExclude)if cl and(cl.Position.Y-fl.Position.Y)<6.8 then return false end
end
end
return true
end
local function nearestGrottoNode(pos,wallExclude)local bestId,bestCost=nil,math.huge local wantYS=isYellowSpringsPos(pos)for id,np in pairs(GROTTO_NODES)do
if isYellowSpringsPos(np)==wantYS then local dy=math.abs(np.Y-pos.Y)local d=(np-pos).Magnitude+(dy>20 and dy*12 or 0)if wallExclude and d<=220 then local off=Vector3.new(0,3.5,0)if rayCollidable(pos+off,(np+off)-(pos+off),wallExclude)then
d=d+160
end
end
if d<bestCost then
bestCost=d
bestId=id
end
end
end
return bestId
end
local function computeCaveWaypoints(startPos,destPos,wallExclude,groundExclude,isFly)if not wallExclude or not groundExclude then
wallExclude,groundExclude=buildNavExcludes()end local flat=destPos-startPos
if flat.Magnitude<=170 and isCaveLegClear(startPos,destPos,wallExclude,groundExclude,isFly~=false)then
return{destPos}end
if isYellowSpringsPos(startPos)and isYellowSpringsPos(destPos)then
if isFly~=false then local cruiseY=math.max(startPos.Y,destPos.Y)+12
if flat.Magnitude<=45 then return{destPos}end local midP=Vector3.new((startPos.X+destPos.X)*0.5,cruiseY,(startPos.Z+destPos.Z)*0.5)return{midP,destPos}elseif flat.Magnitude<=140 then
return computeGridPath(startPos,destPos,wallExclude,groundExclude,true,false)or{destPos}end
end
if flat.Magnitude<55 and math.abs(destPos.Y-startPos.Y)<=14 then
return computeGridPath(startPos,destPos,wallExclude,groundExclude,true,isFly~=false)end local sId=nearestGrottoNode(startPos,wallExclude)
 local gId=nearestGrottoNode(destPos,wallExclude)if not sId or not gId or sId==gId then
return computeGridPath(startPos,destPos,wallExclude,groundExclude,true,isFly~=false)end local dist={[sId]=0}
 local prev={}local unvisited={}for id in pairs(GROTTO_NODES)do unvisited[id] =true end
while next(unvisited)do local u,uDist=nil,math.huge
for id in pairs(unvisited)do local d=dist[id]or math.huge
if d<uDist then
uDist=d
u=id
end
end
if not u or u==gId or uDist>=math.huge then break end
unvisited[u]=nil
for _,v in ipairs(GROTTO_EDGES[u]or{})do
if unvisited[v]then local alt=uDist+(GROTTO_NODES[u]-GROTTO_NODES[v]).Magnitude
if alt<(dist[v]or math.huge)then
dist[v]=alt
prev[v]=u
end
end
end
end
if not prev[gId]then return nil end local rev={}
 local curId=gId
while curId do
table.insert(rev,GROTTO_NODES[curId])curId=prev[curId]end local wps={}for i =#rev,1,-1 do
table.insert(wps,rev[i])end local entrySkip=1
for probe =math.min(#wps,4),2,-1 do
if isCaveLegClear(startPos,wps[probe],wallExclude,groundExclude,isFly~=false)then
entrySkip=probe
break
end
end
for _ =1,entrySkip-1 do
table.remove(wps,1)end
if #wps>=1 and(wps[#wps]-destPos).Magnitude<18 then
table.remove(wps,#wps)end
table.insert(wps,destPos)if #wps<=2 then return wps end local pulled={wps[1]}
 local idx=1
while idx<#wps do local pick=idx+1
for probe =math.min(#wps,idx+5),idx+2,-1 do
if isCaveLegClear(wps[idx],wps[probe],wallExclude,groundExclude,isFly~=false)then
pick=probe
break
end
end
table.insert(pulled,wps[pick])idx=pick
end
return pulled
end
local function isRouteSegmentClear(a,b,wallExclude,groundExclude,inCave)local ab=b-a local len=ab.Magnitude
if len<=0.5 then return true end local maxLen=inCave and 240 or 260
if len>maxLen then return false end local maxDy=inCave and 14 or 16
if math.abs(b.Y-a.Y)>maxDy then return false end
if rayCollidable(a+Vector3.new(0,2.0,0),ab,wallExclude)or rayCollidable(a+Vector3.new(0,4.2,0),ab,wallExclude)then
return false
end local gEx=groundExclude or wallExclude local samples=math.clamp(math.ceil(len/(inCave and 9 or 14)),2,inCave and 28 or 12)local prevY=a.Y-3
for i =1,samples-1 do local t=i/samples local p=a+ab*t local rayTop=p.Y+(inCave and 4.5 or 6.5)local rayDepth=inCave and-24 or-26 local fl=rayFloor(Vector3.new(p.X,rayTop,p.Z),rayDepth,gEx)if not fl then
return false
end
if inCave and(fl.Position.Y<480 or isCrawlZonePos(Vector3.new(p.X,fl.Position.Y+3,p.Z),b))then
return false
end
if not inCave and fl.Position.Y<=SEA_Y+0.5 and a.Y>SEA_Y+3 and b.Y>SEA_Y+3 then
return false
end
if math.abs(fl.Position.Y-prevY)>(inCave and 9 or 11)then
return false
end
prevY=fl.Position.Y
end
return true
end
local function isFlightSegmentClear(a,b,wallExclude,groundExclude,inCave)local ab=b-a local len=ab.Magnitude
if len<=0.5 then return true end local maxLen=inCave and 180 or 320
if len>maxLen then return false end
if inCave and math.abs(b.Y-a.Y)>32 then return false end local gEx=groundExclude or wallExclude
if not inCave then
return rayCollidable(a+Vector3.new(0,5,0),ab,wallExclude)==nil
end local samples=math.clamp(math.ceil(len/30),2,7)local minClearHeight=999
for i =0,samples do local p=a+ab*(i/samples)local preCeil=rayCeiling(p,24,wallExclude)local topY=preCeil and math.min(p.Y+14,preCeil.Position.Y-1.2)or(p.Y+14)if topY<p.Y-2.0 then
return false
end local fl=rayFloor(Vector3.new(p.X,topY,p.Z),-90,gEx)if not fl or fl.Position.Y<475 or fl.Position.Y>topY-1.5 then
return false
end local fy=fl.Position.Y local cl=rayCeiling(Vector3.new(p.X,fy+2.0,p.Z),95,wallExclude)if cl then local h=cl.Position.Y-fy
if h<6.8 then return false end
if h<minClearHeight then minClearHeight=h end
end
end local offY=math.min(5.0,math.max(2.6,minClearHeight*0.45))if sphereCollidable(a+Vector3.new(0,offY,0),ab,1.1,wallExclude)then
if minClearHeight<12 or sphereCollidable(a+Vector3.new(0,math.min(8.5,minClearHeight-3.2),0),ab,1.1,wallExclude)then
return false
end
end
return true
end
local function handleFlightLandOrDismount(cur,root,hm,landDest,isFinalLeg,inCave,wallExclude,groundExclude,flyCtx,now,finalFlatDist,horizSpd,toFinal)local wantFid=getFlightSkillId(inCave)local dismountOnly=(inCave and not state.autoCaveFlight)or(not inCave and not state.autoFlight)or(wantFid~=nil and lp:GetAttribute("Skill_"..wantFid.."_Active")~=true)or isInTrialOrBreakthrough()if dismountOnly then
clearFlightAttrs()flyCtx.landingMode=false
hm:MoveTo(cur)if not flyCtx.dismountPending and now-flyCtx.lastFlightToggle>0.85 then
flyCtx.lastFlightToggle=now
flyCtx.dismountPending=true
task.spawn(function()pcall(function()ensureFlight(false)end)flyCtx.dismountPending=false
end)end
return true,nil
end
if flyCtx.keepFlying and wantFid=="Flight"and not dismountOnly then
if finalFlatDist<=(inCave and 14 or 22)then
lp:SetAttribute("FlightBoostHeld",nil)setFlightBKey(false)local toDir=finalFlatDist>0.2 and toFinal.Unit or Vector3.zero
if finalFlatDist>8 then
setFlightWKey(true)hm:MoveTo(Vector3.new(landDest.X,cur.Y,landDest.Z))else
setFlightWKey(false)hm:MoveTo(cur)end
if cur.Y<landDest.Y-2.5 then
lp:SetAttribute("FlightUpHeld",true)lp:SetAttribute("FlightDownHeld",nil)elseif cur.Y>landDest.Y+4.0 then
lp:SetAttribute("FlightUpHeld",nil)lp:SetAttribute("FlightDownHeld",true)else
lp:SetAttribute("FlightUpHeld",nil)lp:SetAttribute("FlightDownHeld",nil)end
return true,(finalFlatDist>4 and toDir or nil)end
return false,nil
end local rushing=state.rushMountUntil and now<state.rushMountUntil local enterRadius=inCave and 16 or math.clamp(horizSpd*0.16+18,rushing and 24 or 28,46)local exitRadius=inCave and 42 or 115 local canStartLand=(isFinalLeg or not inCave)and finalFlatDist<=enterRadius
if canStartLand and not inCave and cur.Y<landDest.Y-10 then local roofBlock=rayCeiling(cur,math.min(90,(landDest.Y-cur.Y)+4),groundExclude)if roofBlock then
canStartLand=false
end
end
if flyCtx.landingMode then
if finalFlatDist>exitRadius then
flyCtx.landingMode=false
flyCtx.landingEnteredAt=0
flyCtx.hoverDescendSince=0
flyCtx.landingStallSince=0
flyCtx.landingMinY=nil
if finalFlatDist>165 then
flyCtx.landingCommitted=false
end
elseif not inCave and cur.Y<landDest.Y-12 then local roofBlock=rayCeiling(cur,math.min(90,(landDest.Y-cur.Y)+4),groundExclude)if roofBlock then
flyCtx.landingMode=false
flyCtx.landingEnteredAt=0
flyCtx.landingCommitted=false
flyCtx.hoverDescendSince=0
flyCtx.landingStallSince=0
flyCtx.landingMinY=nil
end
end
elseif canStartLand then
flyCtx.landingMode=true
flyCtx.landingEnteredAt=now
flyCtx.landingCommitted=true
flyCtx.vertCmd=0
end
if not flyCtx.landingMode then
return false,nil
end
lp:SetAttribute("FlightBoostHeld",nil)local vAll=root.AssemblyLinearVelocity local vFlat=Vector3.new(vAll.X,0,vAll.Z)local toDir=finalFlatDist>0.2 and toFinal.Unit or Vector3.zero local cam=workspace.CurrentCamera local camFlat=cam and Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z)or Vector3.zero local camDir=camFlat.Magnitude>0.05 and camFlat.Unit or(toDir.Magnitude>0.05 and toDir or Vector3.new(0,0,-1))
 local desiredClosing=(finalFlatDist<=5.0)and 0 or math.clamp((finalFlatDist-3.5)*3.2,12,inCave and 65 or 115)local wantVel=toDir*desiredClosing local dv=wantVel-vFlat local alongCam=dv:Dot(camDir)if alongCam<-14 or(finalFlatDist<=6.5 and horizSpd>14 and vFlat:Dot(camDir)>8)then
setFlightBKey(true)hm:MoveTo(cur)elseif finalFlatDist>5.5 and alongCam>10 and camDir:Dot(toDir)>0.45 then
setFlightBKey(false)setFlightWKey(true)hm:MoveTo(Vector3.new(landDest.X,cur.Y,landDest.Z))else
setFlightBKey(false)setFlightWKey(false)hm:MoveTo(finalFlatDist>4.5 and Vector3.new(landDest.X,cur.Y,landDest.Z)or cur)end local usingFlight=(lp:GetAttribute("Skill_Flight_Active")==true)local rawCollideEx=wallExclude or groundExclude local below=rayFloor(cur+Vector3.new(0,2,0),-26,inCave and groundExclude or rawCollideEx)local floorUnder=below and below.Position.Y or nil
 local onHighSurface=(not inCave)and floorUnder~=nil and(floorUnder>landDest.Y+5.0)local predDriftT=math.clamp(math.max(0,cur.Y-landDest.Y)/38,0.12,0.50)local predDropPos=cur+Vector3.new(vAll.X,0,vAll.Z)*predDriftT local predBelow=(not inCave)and(horizSpd>10 or flyCtx.roofedDest)and rayFloor(predDropPos+Vector3.new(0,2,0),-math.max(28,cur.Y-landDest.Y+12),rawCollideEx)or nil
 local predHighSurface=(not inCave)and predBelow~=nil and(predBelow.Position.Y>landDest.Y+5.0)local dropSpan=cur.Y-(landDest.Y+2.2)local directDropBlocked=(dropSpan>4.0)and(rayCollidable(cur,Vector3.new(0,-dropSpan,0),inCave and groundExclude or rawCollideEx)~=nil)local dropClear=(not onHighSurface)and(not predHighSurface)and(not directDropBlocked)local needDismount=false
if not inCave then
if flyCtx.roofedDest then
needDismount=dropClear and(cur.Y>=landDest.Y-3.5)and((finalFlatDist<=13.5 and cur.Y<=landDest.Y+13.5 and(horizSpd<=38 or finalFlatDist<=6.5))or(finalFlatDist<=14.5 and cur.Y<=landDest.Y+9.5 and horizSpd<=48))elseif usingFlight then
needDismount=dropClear and(cur.Y>=landDest.Y-3.5)and((finalFlatDist<=14.5 and cur.Y<=landDest.Y+28 and(horizSpd<=65 or finalFlatDist<=8.0))or(finalFlatDist<=20 and cur.Y<=landDest.Y+11.5 and horizSpd<=78))else
needDismount=dropClear and(cur.Y>=landDest.Y-3.5)and(finalFlatDist<=14 and cur.Y<=landDest.Y+14 and horizSpd<=58)end
else
needDismount=(finalFlatDist<=13 and cur.Y<=landDest.Y+9.5 and horizSpd<=55)or(floorUnder~=nil and finalFlatDist<=16 and cur.Y<=floorUnder+6.5 and math.abs(floorUnder-landDest.Y)<=10)end local slideDir=nil
if not inCave and(onHighSurface or directDropBlocked)and not needDismount then
if finalFlatDist>4.5 then
slideDir=toDir
else
for _,sr in ipairs({14,26,40})do
for deg =0,315,45 do local rad=math.rad(deg)local sd=Vector3.new(math.cos(rad),0,math.sin(rad))local cand=cur+sd*sr local cFl=rayFloor(cand+Vector3.new(0,4,0),-60,rawCollideEx)if cFl and cFl.Position.Y<=landDest.Y+5.0 and rayCollidable(cand,Vector3.new(0,-math.max(8,cur.Y-cFl.Position.Y-2.5),0),rawCollideEx)==nil then
slideDir=sd
break
end
end
if slideDir then break end
end
slideDir=slideDir or toDir
end
setFlightBKey(false)setFlightWKey(true)hm:MoveTo(cur+slideDir*16)elseif not inCave and predHighSurface and not needDismount then
setFlightWKey(false)setFlightBKey(true)hm:MoveTo(cur)end local holdTol=inCave and 5.0 or(usingFlight and 8.5 or 7.0)local predLandY=cur.Y+vAll.Y*0.12
if not needDismount and onHighSurface and floorUnder and cur.Y<floorUnder+9.0 then
lp:SetAttribute("FlightUpHeld",true)lp:SetAttribute("FlightDownHeld",nil)elseif not needDismount and cur.Y<landDest.Y-4.5 and predLandY<landDest.Y+1.0 then
lp:SetAttribute("FlightUpHeld",true)lp:SetAttribute("FlightDownHeld",nil)elseif not needDismount and cur.Y>landDest.Y+holdTol then
lp:SetAttribute("FlightUpHeld",nil)if flyCtx.hoverDescendSince==0 then flyCtx.hoverDescendSince=now end local safeDownNow=not onHighSurface
lp:SetAttribute("FlightDownHeld",safeDownNow and true or nil)if not flyCtx.landingMinY or cur.Y<=flyCtx.landingMinY-1.8 then
flyCtx.landingMinY=cur.Y
flyCtx.landingStallSince=now
end local closeToGround=(not inCave)and(not onHighSurface)and dropClear and floorUnder~=nil and(cur.Y<=floorUnder+9.0 and cur.Y<=landDest.Y+(flyCtx.roofedDest and 14 or 22))local nearHeightStalled=(not onHighSurface)and dropClear and(cur.Y<=landDest.Y+(flyCtx.roofedDest and 15 or 28))and(now-flyCtx.hoverDescendSince>1.1)
 local vertStalled=(not onHighSurface)and dropClear and flyCtx.landingStallSince>0 and(now-flyCtx.landingStallSince>(horizSpd>75 and 0.85 or(inCave and 0.55 or 0.62)))local hardTimeout=(not onHighSurface)and((now-flyCtx.hoverDescendSince)>((not dropClear)and 4.5 or(inCave and 1.8 or 2.6)))if onHighSurface and(now-flyCtx.hoverDescendSince)>3.5 then
flyCtx.landingMode=false
flyCtx.landingCommitted=false
flyCtx.hoverDescendSince=0
flyCtx.landingStallSince=0
flyCtx.landingMinY=nil
elseif closeToGround or nearHeightStalled or vertStalled or hardTimeout then
needDismount=true
end
else
flyCtx.landingStallSince=0
flyCtx.landingMinY=nil
lp:SetAttribute("FlightUpHeld",nil)lp:SetAttribute("FlightDownHeld",nil)if not onHighSurface and dropClear and finalFlatDist<=38 and(flyCtx.landingEnteredAt or 0)>0 and(now-flyCtx.landingEnteredAt)>=2.2 then
needDismount=true
end
end
if needDismount and not flyCtx.dismountPending and now-flyCtx.lastFlightToggle>0.55 then
clearFlightAttrs()flyCtx.landedOnce=true
flyCtx.landedAt=now
flyCtx.lastFlightToggle=now
flyCtx.dismountPending=true
task.spawn(function()pcall(function()ensureFlight(false)end)flyCtx.dismountPending=false
end)end
return true,slideDir or(finalFlatDist>4.0 and toDir or nil)end
local function evalFlightVertical(cur,rawDir,probeAhead,activeTarget,landDest,finalFlatDist,inCave,wallHit,wallExclude,groundExclude,flyCtx,now)local floorHere,floorAhead,floorMid,safeFloor,cruiseY=SEA_Y,SEA_Y,SEA_Y,SEA_Y,cur.Y local headroom,maxSafeY=999,9999
if inCave then local slopeY=math.clamp(activeTarget.Y-cur.Y,-24,24)local midXZ=cur+rawDir*(probeAhead*0.48)local aheadXZ=cur+rawDir*probeAhead local chHit=rayCeiling(cur,110,wallExclude)local chY=chHit and chHit.Position.Y or nil local topHere=chY and math.min(cur.Y+5,chY-1.2)or(cur.Y+5)local gHere=rayFloor(Vector3.new(cur.X,topHere,cur.Z),-160,groundExclude)floorHere=(gHere and gHere.Position.Y>=475)and gHere.Position.Y or activeTarget.Y
 local yMidEst=cur.Y+slopeY*0.45 local cmHit=rayCeiling(Vector3.new(midXZ.X,yMidEst,midXZ.Z),110,wallExclude)or rayCeiling(Vector3.new(midXZ.X,cur.Y,midXZ.Z),110,wallExclude)local cmY=cmHit and cmHit.Position.Y or nil local topMid=cmY and math.min(yMidEst+8,cmY-1.2)or(yMidEst+8)local gMid=rayFloor(Vector3.new(midXZ.X,topMid,midXZ.Z),-160,groundExclude)if(not gMid or gMid.Position.Y<475)and math.abs(topMid-(cur.Y+6))>2 then
 local altTopM=cmY and math.min(cur.Y+6,cmY-1.2)or(cur.Y+6)gMid=rayFloor(Vector3.new(midXZ.X,altTopM,midXZ.Z),-160,groundExclude)end
floorMid=(gMid and gMid.Position.Y>=475)and gMid.Position.Y or floorHere
if not cmY or cmY<floorMid+2.5 then local cm2=rayCeiling(Vector3.new(midXZ.X,floorMid+2.0,midXZ.Z),110,wallExclude)if cm2 then cmY=cm2.Position.Y end
end local yAheadEst=cur.Y+slopeY*0.85 local caHit=rayCeiling(Vector3.new(aheadXZ.X,yAheadEst,aheadXZ.Z),110,wallExclude)or rayCeiling(Vector3.new(aheadXZ.X,cur.Y,aheadXZ.Z),110,wallExclude)local caY=caHit and caHit.Position.Y or nil local topAhead=caY and math.min(yAheadEst+10,caY-1.2)or(yAheadEst+10)local gAhead=rayFloor(Vector3.new(aheadXZ.X,topAhead,aheadXZ.Z),-160,groundExclude)
if(not gAhead or gAhead.Position.Y<475)and math.abs(topAhead-(floorMid+10))>2 then local altTopA=caY and math.min(floorMid+10,caY-1.2)or(floorMid+10)gAhead=rayFloor(Vector3.new(aheadXZ.X,altTopA,aheadXZ.Z),-160,groundExclude)end
floorAhead=(gAhead and gAhead.Position.Y>=475)and gAhead.Position.Y or floorMid
if not caY or caY<floorAhead+2.5 then local ca2=rayCeiling(Vector3.new(aheadXZ.X,floorAhead+2.0,aheadXZ.Z),110,wallExclude)if ca2 then caY=ca2.Position.Y end
end
safeFloor=math.max(floorHere,floorMid,floorAhead)local hHere=(chY or 999)-floorHere local hMid=(cmY or 999)-floorMid local hAhead=(caY or 999)-floorAhead
headroom=math.min(hHere,hMid,hAhead)if hHere<5.8 then
if flyCtx.lowHeadroomSince==0 then flyCtx.lowHeadroomSince=now end
if now-flyCtx.lowHeadroomSince>0.65 and not flyCtx.dismountPending and now-flyCtx.lastFlightToggle>0.85 then
clearFlightAttrs()flyCtx.lastFlightToggle=now
flyCtx.dismountPending=true
task.spawn(function()pcall(function()ensureFlight(false)end)flyCtx.dismountPending=false
end)return floorHere,safeFloor,floorMid,floorAhead,headroom,maxSafeY,cur.Y,true
end
else
flyCtx.lowHeadroomSince=0
end local hereMin=floorHere+(hHere>=14 and 4.8 or 3.6)local hereCeilCap=chY and(chY-3.6)or(floorHere+18)local midCeilCap=cmY and(cmY-3.6)or(floorMid+18)local aheadCeilCap=caY and(caY-3.8)or(floorAhead+18)local midDesired=(hMid<14)and(floorMid+math.max(3.8,hMid*0.44))or math.clamp(math.max(floorMid+6.0,activeTarget.Y+3.5),floorMid+4.8,math.max(floorMid+4.8,math.min(midCeilCap,floorMid+11.5)))local aheadDesired=(hAhead<14)
and(floorAhead+math.max(3.8,hAhead*0.44))or math.clamp(math.max(floorAhead+6.0,activeTarget.Y+3.5),floorAhead+4.8,math.max(floorAhead+4.8,math.min(aheadCeilCap,floorAhead+11.5)))local desiredY
if floorAhead<floorHere-1.5 then
hereMin=floorHere+3.6
maxSafeY=math.max(hereMin,math.min(hereCeilCap,midCeilCap,floorHere+14))desiredY=math.min(midDesired,aheadDesired+3.0)elseif floorAhead>floorHere+1.5 then
maxSafeY=math.max(hereMin,math.min(hereCeilCap,math.max(floorHere,floorMid)+14))desiredY=math.max(midDesired,aheadDesired)else local levelMin=safeFloor+(headroom>=14 and 4.8 or 3.6)hereMin=math.max(hereMin,levelMin)local ceilMin=math.min(hereCeilCap,midCeilCap,aheadCeilCap)maxSafeY=math.max(hereMin,math.min(ceilMin,safeFloor+14))desiredY=(headroom<14)and(safeFloor+math.max(3.8,headroom*0.44))
or math.clamp(math.max(safeFloor+6.2,activeTarget.Y+3.5),hereMin,math.max(hereMin,math.min(ceilMin,safeFloor+11.5)))end
if wallHit and((chY or 999)-cur.Y)>8.5 and(wallHit.Distance or 99)<22 then
desiredY=math.max(desiredY,cur.Y+4.0)end
cruiseY=math.clamp(desiredY,hereMin,math.max(hereMin,maxSafeY))else
flyCtx.lowHeadroomSince=0 local surfCeilHere=rayCeiling(cur+Vector3.new(0,1.0,0),110,groundExclude)local surfCeilMid=rayCeiling(cur+Vector3.new(rawDir.X*(probeAhead*0.5),1.0,rawDir.Z*(probeAhead*0.5)),110,groundExclude)local surfCeilAhead=rayCeiling(cur+Vector3.new(rawDir.X*math.min(probeAhead,18),1.0,rawDir.Z*math.min(probeAhead,18)),110,groundExclude)local surfCeilMin=9999
if surfCeilHere then
surfCeilMin=surfCeilHere.Position.Y
for _,ch in ipairs({surfCeilMid,surfCeilAhead})do
if ch and ch.Position.Y<surfCeilMin then
surfCeilMin=ch.Position.Y
end
end
elseif surfCeilMid and surfCeilAhead then local midTopClear=rayCeiling(surfCeilMid.Position+Vector3.new(0,14,0),90,groundExclude)==nil local aheadTopClear=rayCeiling(surfCeilAhead.Position+Vector3.new(0,14,0),90,groundExclude)==nil
if not(midTopClear and aheadTopClear)then
surfCeilMin=math.min(surfCeilMid.Position.Y,surfCeilAhead.Position.Y)end
end local underCeiling=(surfCeilHere~=nil)or(surfCeilMin<9999 and(surfCeilMin-cur.Y)<32)local topProbeY=underCeiling and math.min(cur.Y+24,surfCeilMin-1.2)or math.max(cur.Y+260,landDest.Y+220)local probeSpan=underCeiling and-140 or-520 local gAhead=rayFloor(Vector3.new(cur.X+rawDir.X*probeAhead,topProbeY,cur.Z+rawDir.Z*probeAhead),probeSpan,groundExclude)
 local gMid=rayFloor(Vector3.new(cur.X+rawDir.X*(probeAhead*0.5),topProbeY,cur.Z+rawDir.Z*(probeAhead*0.5)),probeSpan,groundExclude)local gHere=rayFloor(Vector3.new(cur.X,topProbeY,cur.Z),probeSpan,groundExclude)floorAhead=gAhead and gAhead.Position.Y or SEA_Y
floorMid=gMid and gMid.Position.Y or SEA_Y
floorHere=gHere and gHere.Position.Y or SEA_Y
safeFloor=math.max(floorAhead,floorMid,floorHere,SEA_Y)if underCeiling and surfCeilMin<9999 then
headroom=surfCeilMin-cur.Y
maxSafeY=surfCeilMin-4.0 local minHover=(surfCeilMin-floorHere>=11.5)and(floorHere+7.2)or(floorHere+5.6)local capMax=math.max(minHover,maxSafeY)local desiredSurfY=(finalFlatDist>95)and math.min(maxSafeY,math.max(cur.Y,floorHere+14))or math.min(landDest.Y+8,maxSafeY)cruiseY=math.clamp(math.max(minHover,desiredSurfY),minHover,capMax)else
if surfCeilMin<9999 then
headroom=math.min(headroom,surfCeilMin-cur.Y)maxSafeY=math.min(maxSafeY,surfCeilMin-4.0)end
if flyCtx.keepFlying then
cruiseY=math.clamp(math.max(landDest.Y+2,safeFloor+8,SEA_Y+8.5),safeFloor+6,math.min(maxSafeY,math.max(landDest.Y+30,safeFloor+65)))elseif flyCtx.landingCommitted and finalFlatDist<=125 then local lowTarget=math.max(landDest.Y+8.0,floorHere+7.5,SEA_Y+8.5)cruiseY=surfCeilMin<9999 and math.min(lowTarget,maxSafeY)or lowTarget
else local farProbe=math.min(165,math.max(probeAhead+16,finalFlatDist*0.55))local gFar=(finalFlatDist>65)and rayFloor(Vector3.new(cur.X+rawDir.X*farProbe,topProbeY,cur.Z+rawDir.Z*farProbe),probeSpan,groundExclude)or nil local peakFloor=math.max(safeFloor,gFar and gFar.Position.Y or SEA_Y)local clearBuf=math.clamp(finalFlatDist*0.14,24,68)local highCruise=math.max(peakFloor+clearBuf,landDest.Y+math.min(48,clearBuf),SEA_Y+22)
for _,dg in ipairs(getDangerMobs(state.activeFightMob))do
if dg.rank=="SuperBoss"then local dCur=Vector2.new(cur.X-dg.pos.X,cur.Z-dg.pos.Z).Magnitude local midX,midZ=(cur.X+landDest.X)*0.5,(cur.Z+landDest.Z)*0.5 local dMid=Vector2.new(midX-dg.pos.X,midZ-dg.pos.Z).Magnitude
if dCur<dg.avoidRad or dMid<dg.avoidRad then
highCruise=math.max(highCruise,dg.pos.Y+195)end
end
end
if surfCeilMin<9999 then
highCruise=math.min(highCruise,maxSafeY)end local lowTarget=math.max(landDest.Y+12.0,floorHere+7.5,SEA_Y+8.5)local refHigh=math.max(highCruise,cur.Y)local dropNeeded=math.max(0,refHigh-lowTarget)local diveBand=math.clamp(dropNeeded*1.45+34,95,950)if finalFlatDist>diveBand then
cruiseY=highCruise
else local lowStart=18 local t=math.clamp((finalFlatDist-lowStart)/math.max(1,diveBand-lowStart),0,1)local glideY=lowTarget+math.max(0,refHigh-lowTarget)*(t ^ 1.08)local minTerrainClear=(finalFlatDist>36)and(safeFloor+14)or math.max(floorHere+7.5,SEA_Y+8.5)cruiseY=math.max(glideY,minTerrainClear)if surfCeilMin<9999 then
cruiseY=math.min(cruiseY,maxSafeY)end
end
end
end
end
flyCtx.lastHeadroom=headroom
return floorHere,safeFloor,floorMid,floorAhead,headroom,maxSafeY,cruiseY,false
end
local function stepFlightControl(cur,root,hm,activeTarget,landDest,isFinalLeg,inCave,wallExclude,groundExclude,flyCtx)local now=os.clock()local toFinal=Vector3.new(landDest.X-cur.X,0,landDest.Z-cur.Z)local finalFlatDist=toFinal.Magnitude local horizSpd=Vector3.new(root.AssemblyLinearVelocity.X,0,root.AssemblyLinearVelocity.Z).Magnitude
 local handled,earlyAim=handleFlightLandOrDismount(cur,root,hm,landDest,isFinalLeg,inCave,wallExclude,groundExclude,flyCtx,now,finalFlatDist,horizSpd,toFinal)if handled then return earlyAim end
flyCtx.hoverDescendSince=0 local toActive=Vector3.new(activeTarget.X-cur.X,0,activeTarget.Z-cur.Z)local activeFlatDist=toActive.Magnitude local rawDir=activeFlatDist>0.05 and toActive.Unit or Vector3.new(0,0,-1)local probeAhead=inCave and math.min(34,math.max(10,activeFlatDist*0.85))or math.min(48,math.max(12,activeFlatDist*0.65))
 local wallHit=sphereCollidable(cur+Vector3.new(0,inCave and 2.5 or 3.5,0),rawDir*probeAhead,inCave and 1.35 or 1.55,wallExclude)local floorHere,safeFloor,floorMid,floorAhead,headroom,maxSafeY,cruiseY,ceilAborted=evalFlightVertical(cur,rawDir,probeAhead,activeTarget,landDest,finalFlatDist,inCave,wallHit,wallExclude,groundExclude,flyCtx,now)if ceilAborted then return nil end local flyDir=rawDir
 local pauseForward=false local canFlyOver=false local escActive=flyCtx.escapeTarget~=nil and now<(flyCtx.escapeUntil or 0)if escActive then local toEsc=flyCtx.escapeTarget-cur local escFlat=Vector3.new(toEsc.X,0,toEsc.Z)if toEsc.Magnitude<=3.0 then
flyCtx.escapeTarget=nil
flyCtx.escapeUntil=0
escActive=false
else
if escFlat.Magnitude>0.5 then flyDir=escFlat.Unit end local minEscY=floorHere+3.8
cruiseY=inCave and math.clamp(flyCtx.escapeTarget.Y,minEscY,math.max(minEscY,maxSafeY))or flyCtx.escapeTarget.Y
flyCtx.prevDir=flyDir
end
end
if not escActive and(wallHit or(activeFlatDist>(inCave and 12 or 10)and(now-(flyCtx.lastScanT or 0)>=0.10))or headroom<24)then
if inCave and(wallHit or now-(flyCtx.lastScanT or 0)>=0.10)then
flyCtx.lastScanT=now local scanDir,scanAng,_,_,scanClr,fwdClr,overOk=scanBestDirection(cur,activeTarget,wallExclude,groundExclude,flyCtx.prefSide,true,flyCtx.prevDir,true)flyCtx.lastScanDir=scanDir
flyCtx.lastScanAng=scanAng
flyCtx.lastScanClr=scanClr
flyCtx.lastFwdClr=fwdClr
flyCtx.lastOverOk=overOk
elseif not inCave then
flyCtx.lastScanT=now local scanDir,scanAng,_,_,scanClr,fwdClr,overOk=scanBestDirection(cur,activeTarget,wallExclude,groundExclude,flyCtx.prefSide,false,flyCtx.prevDir,true)flyCtx.lastScanDir=scanDir
flyCtx.lastScanAng=scanAng
flyCtx.lastScanClr=scanClr
flyCtx.lastFwdClr=fwdClr
flyCtx.lastOverOk=overOk
end local scanDir=flyCtx.lastScanDir or rawDir local scanAng=flyCtx.lastScanAng or 0 local scanClr=flyCtx.lastScanClr or probeAhead local fwdClr=flyCtx.lastFwdClr or probeAhead
canFlyOver=flyCtx.lastOverOk==true
if inCave then
if canFlyOver and headroom>=11 then
cruiseY=math.min(maxSafeY,math.max(cruiseY,cur.Y+6.0))flyDir=scanDir
elseif scanClr>=12 then
flyDir=scanDir
if flyCtx.prefSide==0 and math.abs(scanAng)>=12 then
flyCtx.prefSide=(scanAng>0)and 1 or-1
end
elseif fwdClr<9 and scanClr<9 and(maxSafeY-cur.Y)>=4.0 then
pauseForward=true
else
flyDir=scanDir
end
else local underRoof=headroom<26 or maxSafeY<cur.Y+12
if wallHit and(wallHit.Distance or 99)<26 then
if scanClr>=(underRoof and 12 or 22)and math.abs(scanAng)<=(underRoof and 140 or 92)then
flyDir=scanDir
elseif underRoof then
flyDir=scanDir
else
pauseForward=true
end
else
flyDir=scanDir
end
end
if not wallHit then
flyCtx.clearSteps=(flyCtx.clearSteps or 0)+1
if flyCtx.clearSteps>8 then flyCtx.prefSide=0 end
else
flyCtx.clearSteps=0
end
elseif inCave and flyCtx.lastScanDir and(now-(flyCtx.lastScanT or 0)<0.14)and activeFlatDist>12 then
flyDir=flyCtx.lastScanDir
canFlyOver=flyCtx.lastOverOk==true
elseif inCave then
flyCtx.clearSteps=(flyCtx.clearSteps or 0)+1
if flyCtx.clearSteps>8 then flyCtx.prefSide=0 end
end
flyCtx.prevDir=flyDir local velY=root.AssemblyLinearVelocity.Y local usingFlight=(lp:GetAttribute("Skill_Flight_Active")==true)local alreadyBoosting=(lp:GetAttribute("IsFlightBoosting")==true)local leadT=usingFlight and(alreadyBoosting and(inCave and 0.18 or 0.22)or 0.14)or 0.11 local predY=cur.Y+velY*leadT local errY=cruiseY-cur.Y local predErrY=cruiseY-predY local descPredY=cur.Y+math.min(0,velY)*0.20 local canSafeDescend
if not usingFlight then
canSafeDescend=true
elseif inCave then
canSafeDescend=(descPredY-floorHere)>=7.5 and(cur.Y-floorHere)>=6.8
else local rawBelow=rayFloor(cur+Vector3.new(0,1.5,0),-22,wallExclude)local rawFloorY=math.max(floorHere,rawBelow and rawBelow.Position.Y or SEA_Y,SEA_Y)canSafeDescend=(descPredY-rawFloorY)>=7.5 and(cur.Y-rawFloorY)>=7.2
end local canRiseSurf=headroom>=9.5 and cur.Y<maxSafeY-3.5 local nearLanding=(not inCave)and isFinalLeg and(finalFlatDist<=55 or flyCtx.landingCommitted==true)local climbingOver=(not inCave)and canRiseSurf and not flyCtx.landingCommitted and((now<flyCtx.forceClimbUntil)or(wallHit~=nil and pauseForward)or((not nearLanding)and finalFlatDist>60 and cur.Y<math.min(cruiseY-10,safeFloor+26)and math.max(floorAhead,floorMid)>cur.Y-4))
 local blockUpNearLand=(nearLanding and wallHit==nil and cur.Y>math.max(floorHere+5.0,landDest.Y+5.0))or(flyCtx.landingCommitted==true and cur.Y>=landDest.Y-3.5)local surfBoostCruise=(not inCave)and alreadyBoosting and usingFlight local upOn=inCave and(alreadyBoosting and 5.0 or 3.2)or(surfBoostCruise and 24.0 or 5.5)local upOff=inCave and(alreadyBoosting and 1.8 or 1.2)or(surfBoostCruise and 8.0 or 2.0)local prevVert=flyCtx.vertCmd or 0
 local wantUp=(prevVert==1)and(predErrY>upOff)or(predErrY>upOn)local wantDn=(prevVert==-1)and(predErrY<-upOff)or(predErrY<-upOn)if inCave and cur.Y>maxSafeY-0.5 then
flyCtx.vertCmd=canSafeDescend and-1 or 0
elseif(not blockUpNearLand)and(climbingOver or(inCave and(pauseForward or canFlyOver))or wantUp)and(not inCave or cur.Y<maxSafeY-1.1)then
flyCtx.vertCmd=1
elseif wantDn and canSafeDescend then
flyCtx.vertCmd=-1
else
flyCtx.vertCmd=0
end
lp:SetAttribute("FlightUpHeld",flyCtx.vertCmd==1 and true or nil)lp:SetAttribute("FlightDownHeld",flyCtx.vertCmd==-1 and true or nil)if pauseForward then
lp:SetAttribute("FlightBoostHeld",nil)if horizSpd>22 then
setFlightBKey(true)else
setFlightBKey(false)end
setFlightWKey(false)hm:MoveTo(cur)return nil
end local alignDot=flyDir:Dot(rawDir)local boostBlocked=wallHit~=nil
if not inCave and wallHit~=nil and alignDot<0.999 then
boostBlocked=sphereCollidable(cur+Vector3.new(0,3.5,0),flyDir*probeAhead,1.55,wallExclude)~=nil
end local wantBoost=false
if not escActive and lp:GetAttribute("DangerNoBoost")~=true and not state.evadingDanger and not flyCtx.landingMode then
if inCave then local hasMoreWps=not isFinalLeg local caveMinDist=alreadyBoosting and 24 or 30 local caveActiveMin=(alreadyBoosting and hasMoreWps)and 12 or(hasMoreWps and 16 or 22)local caveMaxAng=alreadyBoosting and 32 or 24 local caveMinAlign=alreadyBoosting and 0.82 or 0.86 local caveMinClr=alreadyBoosting and 18 or 22
wantBoost=(not wallHit)and(alignDot>=caveMinAlign)and(activeFlatDist>caveActiveMin)and(finalFlatDist>caveMinDist)and(headroom>=9.0)and((flyCtx.lastFwdClr or 34)>=caveMinClr)and(math.abs(flyCtx.lastScanAng or 0)<=caveMaxAng)else local surfAlignMin=alreadyBoosting and 0.78 or 0.86
if not boostBlocked and alignDot>=surfAlignMin then local surfStartDist=(errY<-35)and 88 or 110 local surfHoldDist=(horizSpd>235)and 58 or 48 local distOk=alreadyBoosting and(finalFlatDist>surfHoldDist)or(finalFlatDist>surfStartDist)local altOk=(cur.Y>=safeFloor+11)or(errY>8 and headroom>=20)wantBoost=distOk and altOk
end
end
end
lp:SetAttribute("FlightBoostHeld",wantBoost and true or nil)if wantBoost and alreadyBoosting and usingFlight then
setFlightBKey(false)setFlightWKey(false)elseif nearLanding and not wantBoost and horizSpd>math.clamp(finalFlatDist*2.5,36,125)then
if horizSpd>math.clamp(finalFlatDist*3.2,55,165)then
setFlightBKey(true)else
setFlightBKey(false)setFlightWKey(false)end
else
setFlightBKey(false)setFlightWKey(true)end local steerLen=math.min(35,math.max(10,activeFlatDist))hm:MoveTo(Vector3.new(cur.X+flyDir.X*steerLen,cur.Y,cur.Z+flyDir.Z*steerLen))local pitchY
if(wantBoost or alreadyBoosting)and usingFlight then local dampErrY=cruiseY-(cur.Y+velY*(inCave and 0.12 or 0.18))local rawSlope=dampErrY/math.max(activeFlatDist,24)if math.abs(dampErrY)>(inCave and 4.5 or 8.0)and math.abs(rawSlope)>0.06 then local mag=math.clamp(0.36+math.abs(rawSlope)*0.48,0.36,0.82)pitchY=(rawSlope>=0 and 1 or-1)*mag
else
pitchY=0
end
else
pitchY=math.clamp(errY/math.max(activeFlatDist,12),-0.62,0.62)end
return Vector3.new(flyDir.X,pitchY,flyDir.Z).Unit
end
local function syncReplayDay()local today=os.date("!%Y-%m-%d")if state.replayDate~=today then
state.replayDate=today
state.replayCounts={}state.replayCooldowns={}end
state.replayCounts=type(state.replayCounts)=="table"and state.replayCounts or{}state.replayCooldowns=type(state.replayCooldowns)=="table"and state.replayCooldowns or{}end
local function getReplayCount(bossKey)syncReplayDay()return tonumber(state.replayCounts[bossKey])or 0
end
local function getPromptPos(pr)if not pr or not pr.Parent then return nil end
if pr.Parent:IsA("BasePart")then return pr.Parent.Position end
if pr.Parent:IsA("Attachment")then return pr.Parent.WorldPosition end
if pr.Parent:IsA("Model")then return pr.Parent:GetPivot().Position end
return nil
end
E.GROTTO_NODES,E.baseCombatHealth,E.classifyTitleTarget,E.combatResourcesReady,E.computeCaveWaypoints,E.computeGridPath,E.getCombatGroundExclude,E.getDangerMobs=GROTTO_NODES,baseCombatHealth,classifyTitleTarget,combatResourcesReady,computeCaveWaypoints,computeGridPath,getCombatGroundExclude,getDangerMobs
E.getMobPos,E.getPromptPos,E.getReplayCount,E.isFlightSegmentClear,E.isInWaterForDash,E.isNearStuckPocket,E.isRouteSegmentClear,E.isSafeToRestoreCollision=getMobPos,getPromptPos,getReplayCount,isFlightSegmentClear,isInWaterForDash,isNearStuckPocket,isRouteSegmentClear,isSafeToRestoreCollision
E.isTrappedInGeometry,E.pickClearApproachPos,E.recordStuckPocket,E.rescueIfUnderground,E.safeCombatGroundPos,E.scanBestDirection,E.setCombatAirAim,E.stepFlightControl=isTrappedInGeometry,pickClearApproachPos,recordStuckPocket,rescueIfUnderground,safeCombatGroundPos,scanBestDirection,setCombatAirAim,stepFlightControl
E.syncReplayDay=syncReplayDay

end)()
-- ===== part 3: toc_part3.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local HttpService,Players,ProximityPromptService,ReplicatedStorage,RunService=game:GetService("HttpService"),game:GetService("Players"),game:GetService("ProximityPromptService"),game:GetService("ReplicatedStorage"),game:GetService("RunService")
local R,Remotes,buildNavExcludes,clearFlightAttrs,ensureFlight,getChar,getDangerMobs,getPromptPos,getReplayCount,isActivelyTraining=E.R,E.Remotes,E.buildNavExcludes,E.clearFlightAttrs,E.ensureFlight,E.getChar,E.getDangerMobs,E.getPromptPos,E.getReplayCount,E.isActivelyTraining
local isCavePos,isFallenRiftPos,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough,isInsideSectHall,isNearStuckPocket,isSafeToRestoreCollision=E.isCavePos,E.isFallenRiftPos,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough,E.isInsideSectHall,E.isNearStuckPocket,E.isSafeToRestoreCollision
local isSectBasePos,isYellowSpringsPos,lp,rayCeiling,rayCollidable,rayFloor,safeInvoke,setCombatAirAim,state,syncAutoPausePills=E.isSectBasePos,E.isYellowSpringsPos,E.lp,E.rayCeiling,E.rayCollidable,E.rayFloor,E.safeInvoke,E.setCombatAirAim,E.state,E.syncAutoPausePills
local syncReplayDay,toVec3,touchLoopBeat,unstickAnchor=E.syncReplayDay,E.toVec3,E.touchLoopBeat,E.unstickAnchor
local function maybeAutoCaveFlightFloatingSword()if not state.running or not state.autoQuest or not state.autoCaveFlight or state.autoCaveFlightSword==false then return end
if state.evadingDanger or state.bossRecovery or isInTrialOrBreakthrough()then return end local now=os.clock()if state.rushMountUntil~=nil then return end
if lp:GetAttribute("CurrentTrainingStation")~=nil then return end
if not(isInCaveNow()and isFlyingNow())then return end
if lp:GetAttribute("IsAbsoluteZeroDomainGrowing")==true or lp:GetAttribute("IsSoulflameDomainGrowing")==true then return end
if lp:GetAttribute("Skill_FloatingSword_Active")==true or lp:GetAttribute("SwordManifest")==true then return end
if now-(state.lastCaveSwordCheck or 0)<0.35 then return end
state.lastCaveSwordCheck=now
if now<(state._actionBusyUntil or 0)or(state._skillCdUntil and now<(state._skillCdUntil["FloatingSword"]or 0))then return end
if now-(state._fsEndedAt or 0)<11.5 or now-(state.lastSkillUse["FloatingSword"]or 0)<11.5 then return end local _,myHum,hrp=getChar()if not hrp or not myHum or myHum.Health<=0 then return end local curPos=hrp.Position
 local myHp=myHum.MaxHealth local meta=state.skillMeta
if not meta or not meta.owned then
if now-(state.lastSkillMetaFetchAt or 0)>=15 then
state.lastSkillMetaFetchAt=now local okS,sState=safeInvoke(R.GetSkillState,5.5)if okS and type(sState)=="table"then local byId={}for _,s in ipairs(sState.skills or{})do byId[s.id] =s end
state.skillMeta={at=now,raw=sState,byId=byId,owned=sState.ownedSkills or{}}meta=state.skillMeta
end
end
end
if not(meta and meta.owned and meta.owned.FloatingSword)then return end
for _,dg in ipairs(getDangerMobs(nil))do
if isCavePos(dg.pos)or(dg.pos-curPos).Magnitude<=math.max((dg.avoidRad or 195)+90,280)then
return
end
end local w1=workspace:FindFirstChild("World1")local shrines=w1 and w1:FindFirstChild("SpawnShrines")if shrines then
for _,s in ipairs(shrines:GetChildren())do local sp=s:IsA("BasePart")and s.Position or s:GetPivot().Position
if sp and(sp-curPos).Magnitude<=140 then
return
end
end
end local shops=w1 and w1:FindFirstChild("Shops")local pv=shops and shops:FindFirstChild("PillPavilion")local mp=pv and pv:FindFirstChild("Counter")and pv.Counter:FindFirstChild("MerchantPrompt")local mpPos=(mp and mp.Parent and mp.Parent:IsA("BasePart")and mp.Parent.Position)or Vector3.new(-1110,158,672)if(mpPos-curPos).Magnitude<=140 then return end local ms=w1 and w1:FindFirstChild("MobSpawns")
 local am=ms and ms:FindFirstChild("ActiveMobs")if not am then return end local aimPos,bestDist=nil,130
for _,m in ipairs(am:GetChildren())do local mh=m:FindFirstChildOfClass("Humanoid")local mr=m:FindFirstChild("HumanoidRootPart")if mh and mh.Health>0 and mr then local d=(mr.Position-curPos).Magnitude
if d<=bestDist and mh.MaxHealth<=myHp*0.45 then
bestDist=d
aimPos=mr.Position
end
end
end
if not aimPos then return end local gCf=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.castSkillFast
if gCf then
pcall(gCf,"FloatingSword",aimPos)return
end
state.lastSkillUse["FloatingSword"]=os.clock()local dir=aimPos-curPos
dir=dir.Magnitude>0.1 and dir.Unit or hrp.CFrame.LookVector
pcall(function()R.RequestSkill:FireServer("FloatingSword","Cast",{aimOrigin=curPos,aimDirection=dir,targetPosition=aimPos,targetInstance=nil,})end)end
local SHRINE_FALLBACK_POS={MortalOrigin=Vector3.new(-162,115,131),SpiritRoot=Vector3.new(-1135,152,632),SectIsle=Vector3.new(1269,78,-12),YellowSprings=Vector3.new(-25480,527,436),}
local function closeShrinePanel()local pg=lp:FindFirstChild("PlayerGui")local sp=pg and pg:FindFirstChild("ShrinePanel")if sp and sp.Enabled then local ex=sp:FindFirstChild("ExitButton",true)if ex and firesignal then
pcall(function()firesignal(ex.Activated)end)task.wait(0.03)end
if lp:GetAttribute("ShrinePanelOpen")~=nil then local uiEv=ReplicatedStorage:FindFirstChild("UIEvents")local closeAll=uiEv and uiEv:FindFirstChild("CloseAllMenus")if closeAll and closeAll:IsA("BindableEvent")then
pcall(function()closeAll:Fire("__CloseShrine__")end)end
end local tw=os.clock()while sp.Parent and sp.Enabled and os.clock()-tw<0.15 do
task.wait(0.03)end
if sp.Parent and sp.Enabled then
sp.Enabled=false local mainF=sp:FindFirstChild("Main")if mainF and mainF:IsA("GuiObject")then mainF.Visible=false end
end local mb=game:GetService("Lighting"):FindFirstChild("MenuBlur")if mb and mb:GetAttribute("MenuOwner")=="ShrinePanel"then
pcall(function()mb:SetAttribute("MenuOwner",nil)mb.Size=0
mb.Enabled=false
end)end
end
if lp:GetAttribute("ShrinePanelOpen")~=nil then local actR=R.ShrineAction or(ReplicatedStorage:FindFirstChild("Remotes")and ReplicatedStorage.Remotes:FindFirstChild("ShrineAction"))if actR then
pcall(function()actR:InvokeServer("Close")end)end
pcall(function()lp:SetAttribute("ShrinePanelOpen",nil)end)end
end
local function getShrineCatalog()local okSc,sc=pcall(function()return require(ReplicatedStorage.Modules.ShrineConfig)end)
 local unlocked=okSc and type(sc)=="table"and type(sc.unlockedSet)=="function"and sc.unlockedSet(lp)or nil
if not unlocked then
unlocked={MortalOrigin=true}local attr=lp:GetAttribute("ShrinesUnlocked")if type(attr)=="string"then
for id in string.gmatch(attr,"[^,]+")do
unlocked[id]=true
end
end
end local byId={}if okSc and type(sc)=="table"and type(sc.byId)=="table"then
for id,info in pairs(sc.byId)do
if typeof(info.position)=="Vector3"then
byId[id]={id=id,pos=info.position,arrivalPos=info.position,unlocked=unlocked[id]==true}end
end
end
for id,fbPos in pairs(SHRINE_FALLBACK_POS)do
if not byId[id]then
byId[id]={id=id,pos=fbPos,arrivalPos=fbPos,unlocked=unlocked[id]==true}end
end local w1=workspace:FindFirstChild("World1")local folder=w1 and w1:FindFirstChild("SpawnShrines")if folder then
for _,s in ipairs(folder:GetChildren())do local id=s:GetAttribute("ShrineId")or s.Name local pr=s:FindFirstChild("SetSpawnPrompt",true)or s:FindFirstChildWhichIsA("ProximityPrompt",true)local pPos=(pr and pr.Parent and(pr.Parent:IsA("Attachment")and pr.Parent.WorldPosition or(pr.Parent:IsA("BasePart")and pr.Parent.Position or pr.Parent:GetPivot().Position)))or(s:IsA("BasePart")and s.Position or s:GetPivot().Position)
 local arr=s:FindFirstChild("Arrival")local arrPos=(arr and arr:IsA("BasePart")and arr.Position)or pPos local item=byId[id]or{id=id,unlocked=unlocked[id]==true}if pPos then item.pos=pPos end
if arrPos then item.arrivalPos=arrPos end
item.shrine=s
item.prompt=pr
byId[id]=item
end
end local list={}for _,item in pairs(byId)do
table.insert(list,item)end
return list
end
local function getSpawnShrineInfo()local spawnId=lp:GetAttribute("SpawnShrine")or "MortalOrigin"for _,item in ipairs(getShrineCatalog())do
if item.id==spawnId then
return spawnId,item.arrivalPos or item.pos
end
end
return spawnId,SHRINE_FALLBACK_POS[spawnId]end
local function trySmartRespawnReturn(dest,stopCond)if not state.autoRespawnReturn or not state.running or not state.autoQuest then return false end
if lp:GetAttribute("SoulProjected")==true then return false end
if state.evadingDanger or state.respawnTeleporting or isInTrialOrBreakthrough()then return false end
if not Players.CharacterAutoLoads then return false end
if os.clock()-(state.lastSmartRespawnAt or 0)<12 then return false end
if lp:GetAttribute("IsBreakingThrough")==true
or lp:GetAttribute("IsAwakeningRoot")==true
or lp:GetAttribute("IsRollingAptitude")==true
or lp:GetAttribute("TrainingType")=="RootAwakening"then
return false
end
if lp:GetAttribute("InCombat")==true
or lp:GetAttribute("DangerKind")~=nil
or(state.dangerAlert and os.clock()<state.dangerAlert.untilAt)then
return false
end local char,hum,hrp=getChar()if not char or not hum or not hrp or hum.Health<=0 or(hrp.Anchored and not isFlyingNow())then
return false
end
if hum:GetStateEnabled(Enum.HumanoidStateType.Dead)==false then return false end
if isInsideSectHall(hrp.Position)then return false end
for _,dg in ipairs(getDangerMobs(nil))do
if(dg.pos-hrp.Position).Magnitude<=140 then
return false
end
end local spawnId,spawnPos=getSpawnShrineInfo()if not spawnPos then return false end local curInCave=isInCaveNow()
 local curInYS=isYellowSpringsPos(hrp.Position)local destInCave=isCavePos(dest)local destInYS=isYellowSpringsPos(dest)local spawnInYS=isYellowSpringsPos(spawnPos)local crossExitToSurface=curInCave and not destInCave and not spawnInYS local crossEnterToYS=not curInYS and destInYS
if destInCave and not destInYS then return false end local curDist=(hrp.Position-dest).Magnitude
 local spawnDist=(spawnPos-dest).Magnitude local directOk=(crossExitToSurface and(not curInYS or spawnDist<=1400))or(crossEnterToYS and spawnInYS)or(not curInCave and not destInCave and curDist>=2200 and spawnDist<=1500 and(curDist-spawnDist)>=1500)local comboTargetId=nil
if not directOk and state.autoFastTravel
and lp:GetAttribute("ShrinesTaught")==true
and(R.ShrineAction or(ReplicatedStorage:FindFirstChild("Remotes")and ReplicatedStorage.Remotes:FindFirstChild("ShrineAction")))and(os.clock()-(state.lastHurtAt or 0)>=4.0)then local spawnSafe=true
for _,dg in ipairs(getDangerMobs(nil))do
if(dg.pos-spawnPos).Magnitude<=140 then
spawnSafe=false
break
end
end
if spawnSafe then local bestDestDist=math.huge
for _,item in ipairs(getShrineCatalog())do
if item.unlocked and item.id~=spawnId and item.arrivalPos and(isYellowSpringsPos(item.arrivalPos)==destInYS)then local d=(item.arrivalPos-dest).Magnitude
if d<bestDestDist then
bestDestDist=d
comboTargetId=item.id
end
end
end local wantComboCross=(crossEnterToYS and not spawnInYS and comboTargetId=="YellowSprings")or(crossExitToSurface and comboTargetId~=nil and bestDestDist+500<spawnDist)if wantComboCross then
if not curInCave then local nearShDist=math.huge
for _,item in ipairs(getShrineCatalog())do
if item.pos and not isYellowSpringsPos(item.pos)then
nearShDist=math.min(nearShDist,(item.pos-hrp.Position).Magnitude)end
end
if nearShDist<=650 then comboTargetId=nil end
end
elseif not comboTargetId or curInCave or destInCave or curDist<2600 or bestDestDist>1200 or(curDist-bestDestDist)<1800 then
comboTargetId=nil
end
end
end
if not directOk and not comboTargetId then
return false
end
if stopCond and stopCond()then return false end
clearFlightAttrs()if isFlyingNow()then
ensureFlight(false)char,hum,hrp=getChar()if not char or not hum or not hrp or hum.Health<=0 then return false end
end
pcall(function()hum:UnequipTools()end)state.isToolTraining=false
state.toolTrainingStat=nil
if state.autoPausePills then
pcall(syncAutoPausePills,true)end
if stopCond and stopCond()then return false end local prevStatus=state.statusText
 local fromZone=(curInYS and "YellowSprings")or(curInCave and "NineBendsGrotto")or "Surface"local savedStuds=math.floor(curDist-spawnDist)state.respawnTeleporting=true
state.lastSmartRespawnAt=os.clock()state.statusText=comboTargetId
and string.format("Smart Respawn -> %s -> %s",tostring(spawnId),tostring(comboTargetId))or string.format("Smart Respawn -> %s (-%.0f studs)",tostring(spawnId),curDist-spawnDist)local newChar,newHrp,newHum=nil,nil,nil local conn=lp.CharacterAdded:Connect(function(c)newChar=c
end)state.lastHurtAt=os.clock()pcall(function()hum.Health=0 end)local t0=os.clock()while state.running and os.clock()-t0<12 do
touchLoopBeat()if newChar and newChar.Parent then
newHrp=newChar:FindFirstChild("HumanoidRootPart")newHum=newChar:FindFirstChildOfClass("Humanoid")if newHrp and newHum and newHum.Health>0 then
break
end
end
task.wait(0.05)end
if conn then conn:Disconnect()end local covSec=0
if newChar and newHrp and newHum then local tCov=os.clock()while state.running and lp:GetAttribute("RespawnCovered")==true and os.clock()-tCov<6 do
touchLoopBeat()task.wait(0.05)end
covSec=os.clock()-tCov
end
task.wait(0.15)state.lastSmartRespawnAt=os.clock()state.respawnTeleporting=false
state.statusText=prevStatus local okRespawn=newChar~=nil and newHrp~=nil and newHum~=nil and newHum.Health>0
state.comboShrineTargetId=okRespawn and comboTargetId or nil
do local gDR=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDR then
pcall(gDR,"MOVE","RESPAWN_WARP",{fromZone=fromZone,spawnId=tostring(spawnId or ""),comboId=tostring(comboTargetId or ""),savedStuds=savedStuds,sec=math.floor((os.clock()-t0)*100)/100,covSec=math.floor(covSec*100)/100,ok=okRespawn,reason=okRespawn and "ok"or "timeout",})end
end
return okRespawn
end
local function getSectGateVeils()local now=os.clock()if state._sectGateCache and(now-(state._sectGateCacheAt or 0))<2.0 then
return state._sectGateCache
end local veils={}local sw=workspace:FindFirstChild("SectWorld")if sw then
for _,ch in ipairs(sw:GetChildren())do
if ch.Name:sub(1,9)~="SectBase_"then local v=ch:FindFirstChild("Veil",true)local pos=nil
if v and v:IsA("BasePart")then
pos=v.Position
elseif ch.Name:sub(1,13)=="MountainGate_"and ch:IsA("Model")then local okP,pv=pcall(function()return ch:GetPivot().Position end)if okP and typeof(pv)=="Vector3"then pos=pv+Vector3.new(0,6,0)end
end
if typeof(pos)=="Vector3"and not isSectBasePos(pos)then
table.insert(veils,pos)end
end
end
end
state._sectGateCache=veils
state._sectGateCacheAt=now
return veils
end
local function isInsideSectGateVeil(pos)if typeof(pos)~="Vector3"then return false end
for _,vPos in ipairs(getSectGateVeils())do local hD=Vector2.new(pos.X-vPos.X,pos.Z-vPos.Z).Magnitude
if hD<16 and pos.Y>=vPos.Y-14 and pos.Y<vPos.Y+20 then
return true
end
end
return false
end
do local lockedConns={}local function isSectToolObj(t)return t and t:IsA("Tool")and(t:GetAttribute("SectTool")==true or t.Name=="Sect Token"or t.Name=="Gate Seal")end local function syncSectToolsLock(shouldLock)
 local ch=lp.Character local bp=lp:FindFirstChildOfClass("Backpack")local hum=ch and ch:FindFirstChildOfClass("Humanoid")for _,box in ipairs({ch,bp})do
if box then
for _,t in ipairs(box:GetChildren())do
if isSectToolObj(t)then
if shouldLock then
if t.Enabled~=false then pcall(function()t.Enabled=false end)end
if t.ManualActivationOnly~=true then pcall(function()t.ManualActivationOnly=true end)end
if type(getconnections)=="function"then
pcall(function()for _,cn in ipairs(getconnections(t.Activated))do
if cn.Enabled then
cn:Disable()lockedConns[cn]=true
end
end
end)end
if box==ch and hum then
pcall(function()hum:UnequipTools()end)local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SYS","SECT_TOKEN_BLOCKED",{status="Unequipped "..tostring(t.Name).." while autoQuest active"})end
end
else
if t.Enabled~=true then pcall(function()t.Enabled=true end)end
if t.ManualActivationOnly~=false then pcall(function()t.ManualActivationOnly=false end)end
end
end
end
end
end
if not shouldLock then
for cn in pairs(lockedConns)do
pcall(function()cn:Enable()end)lockedConns[cn]=nil
end
end
end local lastLockState=nil local lastLockScan=0
table.insert(state.conns,RunService.Heartbeat:Connect(function()local wantLock=(state.running==true and state.autoQuest==true)local nowL=os.clock()local ch=lp.Character local holdingSect=false
if wantLock and ch then
for _,t in ipairs(ch:GetChildren())do
if isSectToolObj(t)then holdingSect=true;break end
end
end
if wantLock~=lastLockState or holdingSect or(wantLock and nowL-lastLockScan>=2.0)then
lastLockState=wantLock
lastLockScan=nowL
syncSectToolsLock(wantLock)end
end))end
local function adjustTargetAvoidSectGates(curPos,goalPos,isFlying)if typeof(curPos)~="Vector3"or typeof(goalPos)~="Vector3"then return goalPos,false end
if isSectBasePos(curPos)or isFallenRiftPos(curPos)or isCavePos(curPos)then return goalPos,false end local veils=getSectGateVeils()if #veils==0 then return goalPos,false end local segXZ=Vector2.new(goalPos.X-curPos.X,goalPos.Z-curPos.Z)
 local segLen2=segXZ.X*segXZ.X+segXZ.Y*segXZ.Y
for _,vPos in ipairs(veils)do local hCur=Vector2.new(curPos.X-vPos.X,curPos.Z-vPos.Z).Magnitude local hGoal=Vector2.new(goalPos.X-vPos.X,goalPos.Z-vPos.Z).Magnitude local tSeg=0
if segLen2>1e-4 then
tSeg=math.clamp(((vPos.X-curPos.X)*segXZ.X+(vPos.Z-curPos.Z)*segXZ.Y)/segLen2,0,1)end local cx=curPos.X+segXZ.X*tSeg local cz=curPos.Z+segXZ.Y*tSeg local hSeg=Vector2.new(cx-vPos.X,cz-vPos.Z).Magnitude local safeRoofY=vPos.Y+30
if isFlying then
if hSeg<28 and curPos.Y<safeRoofY-3 and math.min(curPos.Y,goalPos.Y)<vPos.Y+25 then
if hCur<36 then local outXZ=Vector3.new(curPos.X-vPos.X,0,curPos.Z-vPos.Z)local outDir=outXZ.Magnitude>0.2 and outXZ.Unit or Vector3.new(0,0,1)return Vector3.new(curPos.X+outDir.X*14,safeRoofY+6,curPos.Z+outDir.Z*14),true
elseif hCur<72 then local toG=Vector3.new(goalPos.X-curPos.X,0,goalPos.Z-curPos.Z)local stepDir=toG.Magnitude>0.2 and toG.Unit or Vector3.new(1,0,0)return Vector3.new(curPos.X+stepDir.X*10,safeRoofY+6,curPos.Z+stepDir.Z*10),true
else
return Vector3.new(goalPos.X,math.max(goalPos.Y,safeRoofY+4),goalPos.Z),true
end
elseif hGoal<24 and goalPos.Y>=vPos.Y-14 and goalPos.Y<vPos.Y+25 then
return Vector3.new(goalPos.X,safeRoofY,goalPos.Z),true
end
else
if hSeg<24 and math.abs(curPos.Y-vPos.Y)<22 then local away=Vector3.new(curPos.X-vPos.X,0,curPos.Z-vPos.Z)if away.Magnitude<0.2 then away=Vector3.new(1,0,0)else away=away.Unit end local tang1=Vector3.new(-away.Z,0,away.X)local p1=Vector3.new(vPos.X+tang1.X*30,goalPos.Y,vPos.Z+tang1.Z*30)local p2=Vector3.new(vPos.X-tang1.X*30,goalPos.Y,vPos.Z-tang1.Z*30)if hCur<22 then
return Vector3.new(vPos.X+away.X*30,curPos.Y,vPos.Z+away.Z*30),true
end
return((p1-goalPos).Magnitude<=(p2-goalPos).Magnitude)and p1 or p2,true
end
end
end
return goalPos,false
end
local function findSectBaseExitVeilPos()local sw=workspace:FindFirstChild("SectWorld")local sbId=tostring(lp:GetAttribute("InSectBase")or "")local bestPos=nil
if sw then local sb=(sbId~=""and sw:FindFirstChild("SectBase_"..sbId))or nil
if sb then local ev=sb:FindFirstChild("ExitVeil",true)if ev and ev:IsA("BasePart")then bestPos=ev.Position end
end
if not bestPos then local _,_,hrp=getChar()local refP=hrp and hrp.Position or Vector3.new(26000,1600,26000)local bestD=math.huge
for _,ch in ipairs(sw:GetChildren())do
if ch.Name:sub(1,9)=="SectBase_"then local ev=ch:FindFirstChild("ExitVeil",true)if ev and ev:IsA("BasePart")then local d=(ev.Position-refP).Magnitude
if d<bestD then bestD=d;bestPos=ev.Position end
end
end
end
end
end
return bestPos or Vector3.new(26000,1603,26096)end
local function ensureSectBaseExit(stopCond)if not isInSectBaseNow()then return true end
if state._exitingSectBase then return false end
state._exitingSectBase=true local okExit=false
pcall(function()if lp:GetAttribute("SoulProjected")==true and R.SoulRequest then
pcall(safeInvoke,R.SoulRequest,4.5,"Return")local wtR=os.clock()while state.running and lp:GetAttribute("SoulProjected")==true and os.clock()-wtR<2.2 do
task.wait(0.1)end
end local gBr=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.walkSectBaseBridgeRoute
if gBr then
pcall(gBr,false,stopCond)end local exitPos=findSectBaseExitVeilPos()local centerPos=Vector3.new(exitPos.X,exitPos.Y-2,exitPos.Z-46)local throughPos=Vector3.new(exitPos.X,exitPos.Y-2,exitPos.Z+5)local backPos=Vector3.new(exitPos.X,exitPos.Y-2,exitPos.Z-4)local prevStatus=state.statusText
state.statusText="SectBase: Walking out via Mountain Gate..."local t0=os.clock()local lastP,stillAt=nil,t0 local osc=0 local sideSign=1 local detourPt,detourUntil=nil,0 local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude
rp.IgnoreWater=true
while state.running and isInSectBaseNow()and os.clock()-t0<35 do
if stopCond and stopCond()then break end
touchLoopBeat()local ch,hum,hrp=getChar()if not ch or not hum or not hrp or hum.Health<=0 then
task.wait(0.25)continue
end
if hrp.Anchored then pcall(unstickAnchor,hum,hrp)end local nowS=os.clock()local cur=hrp.Position
if not lastP or(cur-lastP).Magnitude>=2.2 then
lastP=cur
stillAt=nowS
end local stalled=(nowS-stillAt>=0.85)hum.WalkSpeed=math.max(hum.WalkSpeed,42)local goal=throughPos
if cur.Z<exitPos.Z-52 and math.abs(cur.X-exitPos.X)>16 then
goal=centerPos
elseif(Vector2.new(cur.X-exitPos.X,cur.Z-exitPos.Z).Magnitude)<=10 then
osc=osc+1
goal=(math.floor(osc/5)%2==1)and backPos or throughPos
end local toG=Vector3.new(goal.X-cur.X,0,goal.Z-cur.Z)local fwd=toG.Magnitude>0.2 and toG.Unit or Vector3.new(0,0,1)rp.FilterDescendantsInstances={ch}local hitFwd=workspace:Raycast(cur+Vector3.new(0,1.5,0),fwd*7.5,rp)local blockedFwd=hitFwd~=nil and hitFwd.Instance and hitFwd.Instance.CanCollide
if detourPt and(nowS>=detourUntil or(Vector2.new(cur.X-detourPt.X,cur.Z-detourPt.Z).Magnitude)<3.5)then
detourPt=nil
end
if not detourPt and(blockedFwd or stalled)then local rt=Vector3.new(-fwd.Z,0,fwd.X)local hR=workspace:Raycast(cur+Vector3.new(0,1.5,0),rt*14,rp)local hL=workspace:Raycast(cur+Vector3.new(0,1.5,0),-rt*14,rp)local dR=(hR and hR.Instance and hR.Instance.CanCollide)and hR.Distance or 14 local dL=(hL and hL.Instance and hL.Instance.CanCollide)and hL.Distance or 14
if stalled then sideSign=-sideSign end local pickDir=(dR>dL+2)and rt or((dL>dR+2)and-rt or(rt*sideSign))local backOff=(blockedFwd and hitFwd.Distance<2.5)and(-fwd*6)or Vector3.zero
detourPt=Vector3.new(cur.X+pickDir.X*16+backOff.X,cur.Y,cur.Z+pickDir.Z*16+backOff.Z)detourUntil=nowS+0.9
if stalled then
hum.Jump=true
stillAt=nowS
end
end
hum:MoveTo(detourPt or goal)task.wait(0.15)end
okExit=not isInSectBaseNow()if okExit then
task.wait(0.25)local _,humOut,hrpOut=getChar()if humOut and hrpOut then local veils=getSectGateVeils()for _,vPos in ipairs(veils)do local flatV=Vector3.new(hrpOut.Position.X-vPos.X,0,hrpOut.Position.Z-vPos.Z)if flatV.Magnitude<28 then local awayDir=flatV.Magnitude>0.2 and flatV.Unit or Vector3.new(0,0,-1)local clearPt=Vector3.new(vPos.X+awayDir.X*32,hrpOut.Position.Y,vPos.Z+awayDir.Z*32)humOut.WalkSpeed=math.max(humOut.WalkSpeed,42)
 local tC=os.clock()while state.running and os.clock()-tC<1.1 and hrpOut.Parent do
humOut:MoveTo(clearPt)if Vector2.new(hrpOut.Position.X-vPos.X,hrpOut.Position.Z-vPos.Z).Magnitude>=28 then break end
task.wait(0.1)end
break
end
end
end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"MOVE","SECT_BASE_EXIT",{sec=math.floor((os.clock()-t0)*10)/10,status="Exited SectBase cleanly via ExitVeil",})end
end
state.statusText=prevStatus
end)state._exitingSectBase=false
return okExit
end
local DIAG_MAX_BYTES=100*1024*1024
local function diagGetPaths()if isfolder and pcall(function()return isfolder("dex-explorer/bridge-files")end)and isfolder("dex-explorer/bridge-files")then
return "dex-explorer/bridge-files/toc_diag.jsonl","dex-explorer/bridge-files/toc_diag.prev.jsonl"end
if isfile and pcall(function()return isfile("dex-explorer/bridge-files/toc_auto_quest.lua")end)and isfile("dex-explorer/bridge-files/toc_auto_quest.lua")then
return "dex-explorer/bridge-files/toc_diag.jsonl","dex-explorer/bridge-files/toc_diag.prev.jsonl"end
return "toc_diag.jsonl","toc_diag.prev.jsonl"end
local function diagFmtPos(v)if typeof(v)=="Vector3"then
return{math.floor(v.X+0.5),math.floor(v.Y+0.5),math.floor(v.Z+0.5)}end
return nil
end
local function diagDetectZone(pos)if isSectBasePos(pos)or(isInSectBaseNow()and(not pos or pos.X>14000))then return "SectBase"end
if lp:GetAttribute("InFallenRift")==true or isFallenRiftPos(pos)then return "FallenRift"end
if pos and isYellowSpringsPos(pos)then return "YellowSprings"end
if pos and isCavePos(pos)then return "NineBendsGrotto"end
if pos and isInsideSectHall(pos)then return "SectHall"end
if lp:GetAttribute("InSmithy")==true then return "Smithy"end
return "Surface"end
local DIAG_BLK_RP=RaycastParams.new()DIAG_BLK_RP.FilterType=Enum.RaycastFilterType.Exclude
DIAG_BLK_RP.IgnoreWater=true
local DIAG_BLK_EX={}
local DIAG_BLK_OFF=Vector3.new(0,1.5,0)
local DIAG_BLK_DEF_FWD=Vector3.new(0,0,-9)
local DIAG_BLK_DIRS={DIAG_BLK_DEF_FWD,Vector3.new(8,0,0),Vector3.new(-8,0,0),Vector3.new(0,0,8),Vector3.new(0,0,-8),Vector3.new(0,8,0),}
local function diagSafeStr(v,maxLen)local lim=maxLen or 64
if v==nil then return ""end local s
if type(v)=="table"then local cand=v.message or v.msg or v.reason or v.error or v.err or v.status or v.outcome or v.result
s=(cand~=nil and type(cand)~="table")and tostring(cand)or "table"else
s=tostring(v)end
if #s>lim then return s:sub(1,lim)end
return s
end
local function diagFindBlocker(pos,lookDir)if typeof(pos)~="Vector3"then return nil end local char=lp.Character
 local exN=0
if char then exN+=1;DIAG_BLK_EX[exN]=char end local w1=workspace:FindFirstChild("World1")local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")if am then exN+=1;DIAG_BLK_EX[exN]=am end
DIAG_BLK_EX[exN+1]=nil
DIAG_BLK_EX[exN+2]=nil
DIAG_BLK_RP.FilterDescendantsInstances=DIAG_BLK_EX
DIAG_BLK_DIRS[1]=(lookDir and lookDir.Magnitude>0.1)and(lookDir.Unit*9)or DIAG_BLK_DEF_FWD local origin=pos+DIAG_BLK_OFF local bestName,bestDist=nil,999
for i =1,6 do local hit=workspace:Raycast(origin,DIAG_BLK_DIRS[i],DIAG_BLK_RP)if hit and hit.Instance and hit.Instance.CanCollide and hit.Distance<bestDist then local nm=hit.Instance.Name
if nm~="LocalWaterRunningSupport"and nm~="LocalAirWalkSupport"then
bestDist=hit.Distance local okF,full=pcall(function()return hit.Instance:GetFullName()end)bestName=(okF and full or nm):gsub("^Workspace%.World1%.","W1.")end
end
end
return bestName and string.format("%s (%.1fm)",bestName,bestDist)or nil
end
local function diagInitRingBuffers(d)if type(d.flyTrailBuf)~="table"or #d.flyTrailBuf<10 then
d.flyTrailBuf={}for i =1,10 do
d.flyTrailBuf[i]={t=0,x=0,y=0,z=0,fly=false}end
end
d.flyTrailHead=d.flyTrailHead or 0
d.flyTrailCount=d.flyTrailCount or 0
if type(d.flyToggleBuf)~="table"then d.flyToggleBuf={}end
d.flyToggleHead=d.flyToggleHead or 0
d.flyToggleCount=d.flyToggleCount or 0
end
local diagLog
local function diagEnsureState()if type(state._diag)~="table"then local pMain=diagGetPaths()local initBytes=0
if isfile and readfile then
pcall(function()if isfile(pMain)then local okR,content=pcall(readfile,pMain)if okR and type(content)=="string"then initBytes=#content end
end
end)end
state._diag={startedAt=os.clock(),buf={},lastFlush=os.clock(),fileBytes=initBytes,counts={},hotspots={},recent={},phases={},curPhase=nil,curPhaseAt=os.clock(),lastPos=nil,stillSince=os.clock(),lastIdleLog=0,lastEventText="Ready",dedupAt={},skillStats={},routeStats={},flyTrail={},flyToggles={},lastFlyState=nil,lastLoopLog=0,lastFlapLog=0,lastScorecardAt=os.clock(),lastKpiSnapAt=os.clock(),sessionLogged=false,
startEss=tonumber(lp:GetAttribute("SoulEssence"))or 0,loopRing={},loopRingIdx=0,loopRingN=0,}end local d=state._diag
d.skillStats=d.skillStats or{}d.routeStats=d.routeStats or{}d.flyTrail=d.flyTrail or{}d.flyToggles=d.flyToggles or{}d.loopRing=d.loopRing or{}d.lastScorecardAt=d.lastScorecardAt or os.clock()d.lastKpiSnapAt=d.lastKpiSnapAt or os.clock()diagInitRingBuffers(d)if not d.sessionLogged and not d._emittingSession and diagLog and state.autoDiagLog~=false then
d.sessionLogged=true
d._emittingSession=true local bVer=tostring((getgenv and getgenv().__TocBuildVer)or "dev")local jS0=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")diagLog("SYS","SESSION_START",{ver=bVer,soulStage=tonumber(lp:GetAttribute("SoulStage"))or 0,soulEss=tonumber(lp:GetAttribute("SoulEssence"))or 0,jade=jS0 and tonumber(jS0.Value)or 0,autoJadeRefine=state.autoJadeRefine==true,autoBuySupplies=state.autoBuySupplies==true,
ghostMode=tostring(state.ghostMarketBuyMode or ""),autoBiSForge=state.autoBiSForge==true,dualTask=state.soulDualTask==true,dualPath=state.soulDualTaskPath==true,soulNoclip=state.soulNoclipSnap==true,autoPills=state.autoPills==true,autoPause=state.autoPausePills==true,miningOnly=state.miningOnlyMode==true,statMode=tostring(state.endgameStatMode or "Auto"),})d._emittingSession=false
end
return d
end
local function diagRecordMainLoopMs(ms)if type(ms)~="number"or ms<0 then return end local d=diagEnsureState()
 local idx=(d.loopRingIdx or 0)%60+1
d.loopRingIdx=idx
d.loopRing[idx]=math.floor(ms*100)/100
if(d.loopRingN or 0)<60 then d.loopRingN=(d.loopRingN or 0)+1 end
end
local function diagFlush(force)local d=diagEnsureState()if #d.buf==0 then return end local now=os.clock()if not force and #d.buf<20 and now-(d.lastFlush or 0)<3.0 then return end
d.lastFlush=now local chunk=table.concat(d.buf,"\n").."\n"d.buf={}if not writefile then return end local pMain,pPrev=diagGetPaths()pcall(function()if(d.fileBytes or 0)+#chunk>=DIAG_MAX_BYTES then
if isfile and isfile(pMain)and readfile then
pcall(function()if delfile and isfile(pPrev)then delfile(pPrev)end
end)if d.fileBytes<=25*1024*1024 then
pcall(function()writefile(pPrev,readfile(pMain))end)end
end
writefile(pMain,chunk)d.fileBytes=#chunk
elseif appendfile and isfile and isfile(pMain)then
appendfile(pMain,chunk)d.fileBytes=(d.fileBytes or 0)+#chunk
else local prev=(isfile and readfile and isfile(pMain))and(select(2,pcall(readfile,pMain))or "")or ""if type(prev)~="string"then prev=""end
writefile(pMain,prev..chunk)d.fileBytes=#prev+#chunk
end
end)end
diagLog=function(cat,kind,data)if state.autoDiagLog==false then return end local d=diagEnsureState()
 local now=os.clock()local dk=tostring(cat)..":"..tostring(kind)
 local minGap=(kind=="STUCK_POCKET"and 2.5)or(kind=="SOUL_STUCK"and 3.0)or(kind=="SOUL_RESCUE"and 4.0)or(kind=="PILL_WASTE"and 30.0)or(kind=="TRAVEL_FAIL"and 8.0)or(kind=="TRAVEL_SLOW"and 10.0)or(kind=="IDLE_STALL"and 8.0)or(kind=="FLIGHT_LOOP"and 8.0)or(kind=="FLIGHT_FLAP"and 8.0)or(kind=="SKILL_REJECT"and 4.0)or(kind=="PROMPT_FAIL"and 4.0)or(kind=="MAINT_SLOW"and 10.0)or(kind=="SHOP_STATE"and 30.0)or(kind=="REMOTE_ERR"and 4.0)or(kind=="HEAVY_HIT"and 2.0)or(kind=="LUA_ERR"and 3.0)or 0
if minGap>0 and now-(d.dedupAt[dk]or 0)<minGap then return end
d.dedupAt[dk]=now local _,_,hrp=getChar()local curPos=(type(data)=="table"and typeof(data.pos)=="Vector3")and data.pos or(hrp and hrp.Position or nil)local zone=diagDetectZone(curPos)local blocker=nil
if kind=="STUCK_POCKET"or kind=="IDLE_STALL"or kind=="TRAVEL_FAIL"or kind=="SOUL_STUCK"or kind=="FLIGHT_LOOP"or kind=="FLIGHT_FLAP"then
blocker=diagFindBlocker(curPos,hrp and hrp.CFrame.LookVector or nil)end local rec={ts=os.date("!%H:%M:%S"),up=math.floor((now-d.startedAt)*10)/10,cat=cat,kind=kind,zone=zone,pos=diagFmtPos(curPos),fly=isFlyingNow(),blk=blocker,}if type(data)=="table"then
for k,v in pairs(data)do
if k~="pos"then
if typeof(v)=="Vector3"then
rec[k]=diagFmtPos(v)elseif type(v)=="number"or type(v)=="string"or type(v)=="boolean"then
rec[k]=v
end
end
end
end
d.counts[kind]=(d.counts[kind]or 0)+1
d.counts["_cat_"..tostring(cat)]=(d.counts["_cat_"..tostring(cat)]or 0)+1
if kind=="SOUL_FERRY_END"and type(data)=="table"then local gAmt=tonumber(data.gain)or 0
if gAmt>0 then
d.counts.SOUL_FERRY_OK=(d.counts.SOUL_FERRY_OK or 0)+1
d.counts._soulEssGain=(d.counts._soulEssGain or 0)+gAmt
else
d.counts.SOUL_FERRY_FAIL=(d.counts.SOUL_FERRY_FAIL or 0)+1
end
elseif kind=="SOUL_RETURN"and type(data)=="table"and data.method=="remote_fallback"then
d.counts.SOUL_RETURN_REMOTE=(d.counts.SOUL_RETURN_REMOTE or 0)+1
elseif kind=="JADE_DELTA"and type(data)=="table"then local jd=tonumber(data.delta)or 0
if jd>0 then d.counts._jadeGain=(d.counts._jadeGain or 0)+jd
elseif jd<0 then d.counts._jadeSpent=(d.counts._jadeSpent or 0)+(-jd)end
elseif kind=="FORGE_REFINE"and type(data)=="table"then
if data.ok==true then d.counts.FORGE_REFINE_OK=(d.counts.FORGE_REFINE_OK or 0)+1
else d.counts.FORGE_REFINE_FAIL=(d.counts.FORGE_REFINE_FAIL or 0)+1 end local ju=tonumber(data.jadeUsed)or 0
if ju>0 then d.counts._refineJadeSpent=(d.counts._refineJadeSpent or 0)+ju end
elseif kind=="FORGE_SALVAGE"and type(data)=="table"then
d.counts._salvageTotal=(d.counts._salvageTotal or 0)+(tonumber(data.count)or 1)elseif kind=="MANA_GUARD"and type(data)=="table"and data.on==false then
d.counts._manaGuardSec=(d.counts._manaGuardSec or 0)+(tonumber(data.sec)or 0)elseif kind=="WASTED_TRIP"and type(data)=="table"then
d.counts._wastedTripSec=(d.counts._wastedTripSec or 0)+(tonumber(data.sec)or 0)elseif kind=="COMBAT_KILL"and type(data)=="table"and data.mob then
d.killStats=d.killStats or{}local ke=d.killStats[data.mob]if not ke then ke={kills=0,secSum=0};d.killStats[data.mob]=ke end
ke.kills+=1
ke.secSum+=(tonumber(data.sec)or 0)end local brief=string.format("[%s] %s (%s%s)",rec.ts,kind,zone,blocker and(" | "..blocker:sub(1,36))or "")d.lastEventText=brief
 local isRoutineOk=(kind=="SESSION_START"or kind=="KPI_SNAPSHOT"or kind=="ACTIVITY_PHASE"or kind=="WARP_OK"or kind=="SOUL_PROJECT"or kind=="SOUL_FERRY_START"or kind=="SOUL_DAY_PROJ_START"or kind=="SOUL_DAY_PROJ_END"or kind=="TRAVEL_LEG"or kind=="SKILL_SCORECARD"or kind=="SHOP_BUY"or kind=="FORGE_CRAFT"or kind=="FORGE_SALVAGE"or kind=="COMBAT_KILL"or kind=="TRAIN_END"or kind=="PATH_UPGRADE"or kind=="PATH_GRIND_END"or kind=="SOUL_DIVE_END"or kind=="SOUL_GAZE_END"or kind=="RIFT_EXIT"or kind=="TRIP_END")
or((kind=="PORTAL_TRANSIT"or kind=="RESPAWN_WARP"or kind=="CHEST_RESULT"or kind=="BREAKTHROUGH"or kind=="SOUL_ECHO"or kind=="SOUL_TRIAL_END"or kind=="BOSS_REPLAY_END")and rec.ok==true)or(kind=="JADE_DELTA"and(tonumber(rec.delta)or 0)>=0)or(kind=="FORGE_REFINE"and(tonumber(rec.jadeUsed)or 0)<=0)if not isRoutineOk then
table.insert(d.recent,brief..(rec.status and(" — "..tostring(rec.status):sub(1,56))or(rec.err and(" — "..tostring(rec.err):sub(1,56))or "")))if #d.recent>30 then table.remove(d.recent,1)end
end
if curPos and(kind=="STUCK_POCKET"or kind=="IDLE_STALL"or kind=="TRAVEL_FAIL"or kind=="SOUL_STUCK"or kind=="FLIGHT_LOOP"or kind=="FLIGHT_FLAP")then local matched=nil
for _,hs in ipairs(d.hotspots)do
if hs.zone==zone and(hs.v3-curPos).Magnitude<=20 then
matched=hs
break
end
end
if matched then
matched.count=matched.count+1
if blocker and not matched.blk then matched.blk=blocker end
matched.lastStatus=tostring(rec.status or state.statusText or "")matched.lastKind=kind
elseif #d.hotspots<40 then
table.insert(d.hotspots,{v3=curPos,zone=zone,count=1,blk=blocker,lastKind=kind,lastStatus=tostring(rec.status or state.statusText or ""),})end
end local okJ,line=pcall(function()return HttpService:JSONEncode(rec)end)if okJ and type(line)=="string"then
table.insert(d.buf,line)if #d.buf>=20 or kind=="WATCHDOG_RESTART"or kind=="LUA_ERR"then
diagFlush(true)end
end
end
local function diagClassifyPhase()if not state.autoQuest then return "Paused"end
if isInTrialOrBreakthrough()then return "Breakthrough"end
if lp:GetAttribute("InFallenRift")==true then return "FallenRift"end local st=tostring(state.statusText or ""):lower()if st:find("training")or st:find("pre-farming")or st:find("meditating")or st:find("recovering")or st:find("settling")or isActivelyTraining()then return "Train"end
if st:find("fighting")or st:find("boss")or st:find("hunting")or st:find("replay")or st:find("grind:")or state.activeFightMob then return "Boss/Combat"end
if st:find("alchemy")or st:find("cauldron")then return "Alchemy"end
if st:find("smithy")or st:find("forge")or st:find("smelt")or st:find("refine")or st:find("mend")then return "Smithy"end
if st:find("mining")or st:find("vein")or st:find("ore")then return "Mining"end
if st:find("chest")then return "Chests"end
if st:find("merchant")or st:find("ghost")or st:find("winter")or st:find("shop")or st:find("supplies")or st:find("talking")then return "Shops"end
if st:find("gather")or st:find("wood")or st:find("herb")then return "Gather"end
if st:find("soul")then return "Soul"end
if st:find("breakthrough")or st:find("tribulation")or st:find("yanluo")or st:find("path")or st:find("law")or st:find("meridian")or st:find("stele")or st:find("bloodline")or st:find("aptitude")or st:find("root")or st:find("title")or st:find("sect")or st:find("relic")or st:find("awakened")or st:find("evolved")then return "Progression"end
if st:find("heading")or st:find("moving")or st:find("entering")or st:find("returning")or st:find("descending")or st:find("leaving")or st:find("exiting")or st:find("respawn")or st:find("cave")or st:find("yellow springs")or st:find("grotto")or st:find("portal")or st:find("arch")or st:find("shrine")or st:find("void")or st:find("warp")or st:find("crossing")or st:find("waiting")then return "Travel"end
return "Other"end
local function diagEnsureSkillEntry(sk)local d=diagEnsureState()local e=d.skillStats[sk]if not e then
e={casts=0,rejects=0,manaWastes=0,qiUsed=0,dmgSum=0,dmgSamples=0,reasons={}}d.skillStats[sk]=e
end
return e
end
local function diagRecordSkillCast(sk,targetMob,inManaGuard)if state.autoDiagLog==false or type(sk)~="string"then return end local e=diagEnsureSkillEntry(sk)e.casts+=1
 local statsF=lp:FindFirstChild("Stats")local qiObj=statsF and statsF:FindFirstChild("CurrentQiEnergy")local maxQiObj=statsF and statsF:FindFirstChild("MaxQiEnergy")local qi0=qiObj and tonumber(qiObj.Value)or nil local maxQi=maxQiObj and tonumber(maxQiObj.Value)or 0 local lowMana=(inManaGuard==true)or(qi0~=nil and maxQi>0 and(qi0/maxQi)<0.20)if lowMana then e.manaWastes+=1 end
 local mHum=targetMob and targetMob.Parent and targetMob:FindFirstChildOfClass("Humanoid")or nil local hp0=mHum and mHum.Health or nil
if qi0~=nil or hp0~=nil then
task.delay(0.65,function()if not state.running then return end
if qi0~=nil and qiObj and qiObj.Parent then local qDrop=qi0-(tonumber(qiObj.Value)or qi0)if qDrop>0 then e.qiUsed+=qDrop end
end
if hp0~=nil and mHum and mHum.Parent then local dHp=hp0-math.max(0,mHum.Health)if dHp>0 then
e.dmgSum+=dHp
e.dmgSamples+=1
end
end
end)end
end
local function diagRecordSkillReject(sk,msg)if state.autoDiagLog==false or type(sk)~="string"then return end local e=diagEnsureSkillEntry(sk)e.rejects+=1
 local lm=tostring(msg or ""):lower()local rKey=(lm:find("cooldown",1,true)and "cd")or((lm:find("finish",1,true)or lm:find("busy",1,true)or lm:find("boosting",1,true)or lm:find("stagger",1,true))and "busy")or(lm:find("sealed",1,true)and "sealed")or((lm:find("qi",1,true)or lm:find("energy",1,true)or lm:find("mana",1,true))and "low_qi")or "other"e.reasons[rKey]=(e.reasons[rKey]or 0)+1 local d=diagEnsureState()local dk="SKREJ:"..sk..":"..rKey
 local now=os.clock()if now-(d.dedupAt[dk]or 0)>=6.0 then
d.dedupAt[dk]=now
diagLog("SKILL","SKILL_REJECT",{skill=sk,reason=rKey,msg=tostring(msg or ""):sub(1,56),status=sk..": "..rKey,})end
end
local function diagRecordRouteLeg(fromPos,toPos,sec,pathLen,okT,hadLoop)if state.autoDiagLog==false then return end local d=diagEnsureState()
 local zA=diagDetectZone(fromPos)local zB=diagDetectZone(toPos)local rKey=zA.."->"..zB local rs=d.routeStats[rKey]if not rs then
rs={legs=0,secSum=0,effSum=0,directSum=0,pathSum=0,loops=0,fails=0}d.routeStats[rKey]=rs
end local direct=(fromPos and toPos)and(toPos-fromPos).Magnitude or 0 local pLen=math.max(direct,tonumber(pathLen)or direct)local eff=pLen>1 and math.clamp(direct/pLen,0,1)or 1
rs.legs+=1
rs.secSum+=(tonumber(sec)or 0)rs.effSum+=eff
rs.directSum+=direct
rs.pathSum+=pLen
if hadLoop then rs.loops+=1 end
if not okT then rs.fails+=1 end
if(tonumber(sec)or 0)>=6.0 or eff<0.55 then
diagLog("MOVE","TRAVEL_LEG",{route=rKey,soul=lp:GetAttribute("SoulProjected")==true,sec=math.floor((tonumber(sec)or 0)*10)/10,direct=math.floor(direct),path=math.floor(pLen),effPct=math.floor(eff*100),ok=okT==true,loop=hadLoop==true,})end
end
local function diagLoopPercentiles(d)local n=d and d.loopRingN or 0
if n<=0 then return 0,0 end local tmp={}for i =1,n do tmp[i] =d.loopRing[i]or 0 end
table.sort(tmp)local p50=tmp[math.max(1,math.floor(n*0.50))]or 0 local p95=tmp[math.max(1,math.ceil(n*0.95))]or 0
return math.floor(p50*100)/100,math.floor(p95*100)/100
end
local function diagSampleWatchdog(tickMs)local d=diagEnsureState()local now=os.clock()if type(tickMs)=="number"and tickMs>=0 and(d.loopRingN or 0)==0 then
diagRecordMainLoopMs(tickMs)end local ph=diagClassifyPhase()if state.autoQuest then local stDt=(d.lastSampleAt and(now-d.lastSampleAt)>0 and(now-d.lastSampleAt)<15)and(now-d.lastSampleAt)or 0
if stDt>0 then
d.statusSecs=d.statusSecs or{}local rawSt=tostring(state.statusText or "Idle")local normSt=rawSt:gsub("%(%d+[^%)]*%)","(#%)"):gsub("%d+%.?%d*s","#s"):gsub("%d+m%d+s","#m#s"):sub(1,46)d.statusSecs[normSt]=(d.statusSecs[normSt]or 0)+stDt
end
end
d.lastSampleAt=now
if d.curPhase and d.curPhase~=ph then local dt=now-(d.curPhaseAt or now)d.phases[d.curPhase]=(d.phases[d.curPhase]or 0)+dt
if dt>=4.0 and state.autoDiagLog~=false then
diagLog("SYS","ACTIVITY_PHASE",{phase=d.curPhase,next=ph,sec=math.floor(dt*10)/10})end
d.curPhase=ph
d.curPhaseAt=now
elseif not d.curPhase then
d.curPhase=ph
d.curPhaseAt=now
end local _,hum,hrp=getChar()if state.autoDiagLog~=false and state.autoQuest and hrp and hum and hum.Health>0
and not isActivelyTraining()and not isInTrialOrBreakthrough()and lp:GetAttribute("CurrentTrainingStation")==nil then local stL=tostring(state.statusText or ""):lower()local pgW=lp:FindFirstChild("PlayerGui")local dlgOpen=pgW and pgW:FindFirstChild("Dialogue")and pgW.Dialogue.Enabled==true local busyFadeOrHold=hrp.Anchored or lp:GetAttribute("RespawnCovered")==true
or ProximityPromptService.Enabled==false or dlgOpen or state._inPromptHold==true local isMovingIntent=(not busyFadeOrHold)and(not stL:find("fast travel ready",1,true))and(stL:find("heading")or stL:find("moving")or stL:find("entering")or stL:find("returning")or stL:find("visiting")or stL:find("shrine")or stL:find("crossing")or stL:find("flying")or stL:find("guiding")or stL:find("banishing")or stL:find("chasing"))if isMovingIntent then
if not d.wasMovingIntent or not d.lastPos or(hrp.Position-d.lastPos).Magnitude>=2.5 then
d.lastPos=hrp.Position
d.stillSince=now
elseif now-(d.stillSince or now)>=6.0 and now-(d.lastIdleLog or 0)>=8.0 then
d.lastIdleLog=now
diagLog("MOVE","IDLE_STALL",{pos=hrp.Position,stillSec=math.floor((now-d.stillSince)*10)/10,status=tostring(state.statusText or ""),})end
d.wasMovingIntent=true
else
d.wasMovingIntent=false
d.lastPos=hrp.Position
d.stillSince=now
end local flyNow=isFlyingNow()if d.lastFlyState~=nil and d.lastFlyState~=flyNow then local th=(d.flyToggleHead or 0)%12+1
d.flyToggleHead=th
d.flyToggleBuf[th]=now
if(d.flyToggleCount or 0)<12 then d.flyToggleCount=(d.flyToggleCount or 0)+1 end
end
d.lastFlyState=flyNow local recentToggles=0 local tCnt=d.flyToggleCount or 0
for i =1,tCnt do local tt=d.flyToggleBuf[i]if tt and(now-tt)<=10.0 then recentToggles+=1 end
end local inCombatNow=(state.activeFightMob~=nil)or stL:find("fighting",1,true)~=nil local deliberateToggle=stL:find("mining",1,true)~=nil or stL:find("recovering",1,true)~=nil
if not inCombatNow and not deliberateToggle and recentToggles>=5 and now-(d.lastFlapLog or 0)>=10.0 then
d.lastFlapLog=now
diagLog("MOVE","FLIGHT_FLAP",{pos=hrp.Position,toggles=recentToggles,status=tostring(state.statusText or ""),})state._flightLoopBreakUntil=now+4.0
end
if(isMovingIntent or flyNow)and not inCombatNow then local fHead=(d.flyTrailHead or 0)%10+1
d.flyTrailHead=fHead local slot=d.flyTrailBuf[fHead]local curP=hrp.Position
slot.t=now
slot.x=curP.X
slot.y=curP.Y
slot.z=curP.Z
slot.fly=flyNow
if(d.flyTrailCount or 0)<10 then d.flyTrailCount=(d.flyTrailCount or 0)+1 end local fCnt=d.flyTrailCount or 0 local validN=0 local oldestIdx=nil local startOff=fHead-fCnt+1
for k =0,fCnt-1 do local idx=((startOff+k-1)%10)+1
if now-d.flyTrailBuf[idx].t<=9.5 then
if not oldestIdx then oldestIdx=idx end
validN+=1
end
end
if validN>=6 and oldestIdx and(slot.t-d.flyTrailBuf[oldestIdx].t)>=6.0 then local pathLen,revCnt=0,0 local prevUx,prevUy,prevUz=nil,nil,nil local flySamples=0 local prevS=d.flyTrailBuf[oldestIdx]local curIdx=oldestIdx
for _ =2,validN do
curIdx=(curIdx%10)+1 local curS=d.flyTrailBuf[curIdx]local dx,dy,dz=curS.x-prevS.x,curS.y-prevS.y,curS.z-prevS.z local sl=math.sqrt(dx*dx+dy*dy+dz*dz)pathLen+=sl
if curS.fly then flySamples+=1 end
if sl>=2.5 then local ux,uy,uz=dx/sl,dy/sl,dz/sl
if prevUx and(prevUx*ux+prevUy*uy+prevUz*uz)<-0.35 then
revCnt+=1
end
prevUx,prevUy,prevUz=ux,uy,uz
end
prevS=curS
end local firstS=d.flyTrailBuf[oldestIdx]local ndx,ndy,ndz=slot.x-firstS.x,slot.y-firstS.y,slot.z-firstS.z local netDisp=math.sqrt(ndx*ndx+ndy*ndy+ndz*ndz)local eff=pathLen>1 and(netDisp/pathLen)or 1
if pathLen>=48 and(eff<0.28 or revCnt>=3)and now-(d.lastLoopLog or 0)>=12.0 then
d.lastLoopLog=now local pts={}local stepI=math.max(1,math.floor(validN/5))local pIdx=oldestIdx
for k =1,validN do
if(k-1)%stepI==0 then local ps=d.flyTrailBuf[pIdx]table.insert(pts,string.format("(%d,%d,%d)",math.floor(ps.x),math.floor(ps.y),math.floor(ps.z)))if #pts>=6 then break end
end
pIdx=(pIdx%10)+1
end
diagLog("MOVE","FLIGHT_LOOP",{pos=curP,pathLen=math.floor(pathLen),netDisp=math.floor(netDisp),effPct=math.floor(eff*100),reversals=revCnt,flySamples=flySamples,trail=table.concat(pts,"->"),status=tostring(state.statusText or ""),})state._flightLoopBreakUntil=now+4.5
d.flyTrailCount=0
task.spawn(function()pcall(setCombatAirAim,nil)if isFlyingNow()then
if isInCaveNow()then
pcall(ensureFlight,false)else local _,hmB,rB=getChar()if hmB and rB then local upTarget=rB.Position+Vector3.new(0,26,0)local tB=os.clock()while state.running and isFlyingNow()and os.clock()-tB<1.1 do
pcall(setCombatAirAim,Vector3.new(0,1,0))if rB.Position.Y>=upTarget.Y then break end
task.wait(0.08)end
pcall(setCombatAirAim,nil)end
end
end
end)end
end
else
d.flyTrailCount=0
end
end
if state.autoDiagLog~=false and now-(d.lastScorecardAt or now)>=300 then
d.lastScorecardAt=now local topParts={}local skList={}for sk,stS in pairs(d.skillStats or{})do
if stS.casts>0 or stS.rejects>0 then table.insert(skList,{sk=sk,st=stS})end
end
table.sort(skList,function(a,b)return(a.st.casts+a.st.rejects)>(b.st.casts+b.st.rejects)end)for i =1,math.min(8,#skList)do
 local it=skList[i]local rejPct=math.floor((it.st.rejects/math.max(1,it.st.casts+it.st.rejects))*100)local avgQi=math.floor(it.st.qiUsed/math.max(1,it.st.casts))table.insert(topParts,string.format("%s:%dc/%dr(%d%%)/%dq/%dw",it.sk,it.st.casts,it.st.rejects,rejPct,avgQi,it.st.manaWastes))end
if #topParts>0 then
diagLog("SKILL","SKILL_SCORECARD",{summary=table.concat(topParts," | ")})end
end local jStat=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")if jStat then local curJ=tonumber(jStat.Value)or 0
if d.lastJade==nil then
d.lastJade=curJ
elseif curJ~=d.lastJade then local prevJ=d.lastJade
d.lastJade=curJ local dj=curJ-prevJ
diagLog("ECON","JADE_DELTA",{before=prevJ,after=curJ,delta=dj,status=string.format("%s%d Jade (%d->%d) | %s",dj>=0 and "+"or "",dj,prevJ,curJ,tostring(state.statusText or ""):sub(1,32)),})end
end
do local abP=lp:FindFirstChild("ActiveBuffs")local runPillName=nil
if abP then
for _,b in ipairs(abP:GetChildren())do
if(tonumber(b:GetAttribute("RemainingTime"))or 0)>0 and b:GetAttribute("Paused")~=true then
runPillName=b.Name
break
end
end
end local trNowP=isActivelyTraining()if trNowP then
d.pillWasteStreak=0
if runPillName then d.pillTrainSec=(d.pillTrainSec or 0)+1
else d.pillNoPillSec=(d.pillNoPillSec or 0)+1 end
elseif runPillName then
d.pillWasteSec=(d.pillWasteSec or 0)+1
d.pillWasteStreak=(d.pillWasteStreak or 0)+1
if d.pillWasteStreak==15 then
diagLog("ECON","PILL_WASTE",{pill=runPillName,sec=d.pillWasteStreak,status=runPillName.." running unpaused while not training ("..tostring(state.statusText or ""):sub(1,32)..")",})end
else
d.pillWasteStreak=0
end
end
if state.autoDiagLog~=false and now-(d.lastKpiSnapAt or 0)>=300 then
d.lastKpiSnapAt=now local upK=math.max(1,now-(d.startedAt or now))local hrsK=upK/3600 local curEssK=tonumber(lp:GetAttribute("SoulEssence"))or 0 local essDeltaK=math.max(0,(d.counts and d.counts._soulEssGain)or(curEssK-(d.startEss or curEssK)))local lp50,lp95=diagLoopPercentiles(d)local cK=d.counts or{}local pTr=d.pillTrainSec or 0 local pTotTr=pTr+(d.pillNoPillSec or 0)local pEff=pTotTr>0 and math.floor((100*pTr)/pTotTr)or 100
diagLog("PERF","KPI_SNAPSHOT",{ver=tostring((getgenv and getgenv().__TocBuildVer)or "dev"),ess=curEssK,essPerHr=math.floor(essDeltaK/math.max(0.01,hrsK)),jade=d.lastJade or 0,jadePerHr=math.floor(((cK._jadeGain or 0)/math.max(0.01,hrsK))*10)/10,killsPerHr=math.floor(((cK.COMBAT_KILL or 0)/math.max(0.01,hrsK))*10)/10,loopP50=lp50,loopP95=lp95,memKB=math.floor(collectgarbage("count")),manaGuardPct=math.floor((100*(cK._manaGuardSec or 0))/upK),
pillEffPct=pEff,pillWasteSec=d.pillWasteSec or 0,})end
diagFlush(false)end
local function diagClear()local d=diagEnsureState()d.buf={}d.counts={}d.hotspots={}d.recent={}d.phases={}d.statusSecs={}d.killStats={}d.skillStats={}d.routeStats={}d.flyTrail={}d.flyToggles={}d.flyTrailCount=0
d.flyToggleCount=0
d.loopRingIdx=0
d.loopRingN=0
d.sessionLogged=false
d.startedAt=os.clock()d.curPhaseAt=os.clock()d.fileBytes=0
d.lastEventText="Cleared"local pMain,pPrev=diagGetPaths()if writefile then
pcall(writefile,pMain,"")end
if delfile and isfile then
pcall(function()if isfile(pPrev)then delfile(pPrev)end end)end
end
do local gEnvD=getgenv and getgenv().__TocEnv
if gEnvD then
gEnvD.diagLog=diagLog
gEnvD.diagFlush=diagFlush
gEnvD.diagClear=diagClear
gEnvD.diagSampleWatchdog=diagSampleWatchdog
gEnvD.diagRecordSkillCast=diagRecordSkillCast
gEnvD.diagRecordSkillReject=diagRecordSkillReject
gEnvD.diagRecordRouteLeg=diagRecordRouteLeg
end
end
local function isBossReplayReady(bossKey,ignoreMaster)if not ignoreMaster and not state.autoBossReplays then return false end
if state.bossRecovery or isInTrialOrBreakthrough()then return false end
syncReplayDay()if state.replayLimit3~=false and getReplayCount(bossKey)>=3 then
return false
end
if(state.replayCooldowns[bossKey]or 0)>os.clock()then
return false
end
if bossKey=="Yanluo"then
if state.replayYanluo==false then return false end
return lp:GetAttribute("YanluoJudgmentReady")==true and lp:GetAttribute("InYanluoArena")==nil
elseif bossKey=="HeartDemon"then
if state.replayHeartDemon==false then return false end
if lp:GetAttribute("InHeartDemonArena")~=nil then return false end local w1=workspace:FindFirstChild("World1")
 local tNpcs=w1 and w1:FindFirstChild("TribulationNPCs")local qR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and lp.Stats.QiRealm.Value or 0 local pR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("PhysiqueRealm")and lp.Stats.PhysiqueRealm.Value or 0
return tNpcs~=nil and math.max(qR,pR)>=10
end
return false
end
local function invokeShrineActionAt(shrineId,shrinePos,prompt,action,arg,stopCond)local actR=R.ShrineAction or Remotes:FindFirstChild("ShrineAction")if not actR then return false,"NoShrineAction"end local _,_,hrp=getChar()if not hrp then return false,"NoChar"end local gEnv=getgenv and getgenv().__TocEnv
 local ttFn=gEnv and gEnv.travelTo local tpFn=gEnv and gEnv.triggerPrompt local usePos=prompt and getPromptPos(prompt)or shrinePos
if usePos and(hrp.Position-usePos).Magnitude>11.2 then
state._shrineNoDash=true local okSt=ttFn and ttFn(usePos+Vector3.new(0,1.5,-3),stopCond,false,true)state._shrineNoDash=nil
if not okSt then
_,_,hrp=getChar()if not hrp or(hrp.Position-usePos).Magnitude>11.5 then
return false,"TooFar"end
end
end local _,hmNow,hrpNow=getChar()if isFlightBusyOrResidual(hmNow,hrpNow)then
ensureFlight(false)end local pRef=prompt
if not pRef or not pRef.Parent then local folder=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("SpawnShrines")if folder then
for _,s in ipairs(folder:GetChildren())do
if(s:GetAttribute("ShrineId")or s.Name)==shrineId then
pRef=s:FindFirstChild("SetSpawnPrompt",true)or s:FindFirstChildWhichIsA("ProximityPrompt",true)break
end
end
end
end
if lp:GetAttribute("ShrinePanelOpen")~=shrineId then
if not pRef or not pRef.Enabled then
return false,"PromptDisabled"end local _,_,hrpF=getChar()
 local pPosF=getPromptPos(pRef)or usePos local fastOpened=false
if fireproximityprompt and hrpF and pPosF and(hrpF.Position-pPosF).Magnitude<=11.4 and not isFlyingNow()then
pcall(fireproximityprompt,pRef)local tf=os.clock()while state.running and lp:GetAttribute("ShrinePanelOpen")~=shrineId and os.clock()-tf<0.55 do
task.wait(0.03)end
fastOpened=(lp:GetAttribute("ShrinePanelOpen")==shrineId)end
if not fastOpened then
if not tpFn or not tpFn(pRef,Vector3.new(0,2,-3.5),true)then
return false,"PromptFailed"end local tw=os.clock()while state.running and lp:GetAttribute("ShrinePanelOpen")~=shrineId and os.clock()-tw<0.9 do
task.wait(0.03)end
end
if lp:GetAttribute("ShrinePanelOpen")~=shrineId then
closeShrinePanel()return false,"PanelNotOpen"end
end local okCall,okSrv,msg=safeInvoke(actR,5.0,action,arg)if okCall and okSrv==true and action=="Travel"then
task.spawn(closeShrinePanel)else
closeShrinePanel()end
return okCall and(okSrv==true),msg
end
local function tryVoidTearFastTravel(dest,stopCond)if not state.autoVoidTear or not state.running or not state.autoQuest then return false end
if stopCond and stopCond()then return false end
if lp:GetAttribute("SoulProjected")==true or state.evadingDanger or state.respawnTeleporting or isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true or isInSectBaseNow()then return false end
if dest and(isFallenRiftPos(dest)or isSectBasePos(dest))then return false end local _,_,_rHrp=getChar()if _rHrp and(isFallenRiftPos(_rHrp.Position)or isSectBasePos(_rHrp.Position))then return false end local vtFs=state._vtFailSpot
if vtFs and os.clock()<(vtFs.untilAt or 0)and _rHrp and(_rHrp.Position-vtFs.pos).Magnitude<=35 then
return false
end local destInYS=isYellowSpringsPos(dest)if isInCaveNow()or(isCavePos(dest)and not destInYS)then return false end local vtRem=R.VoidTear or Remotes:FindFirstChild("VoidTear")if not vtRem then return false end
if lp:GetAttribute("InCombat")==true or lp:GetAttribute("DangerKind")~=nil
or(state.dangerAlert and os.clock()<state.dangerAlert.untilAt)then
return false
end local readyAt=tonumber(lp:GetAttribute("VoidTearReadyAt"))or 0
if readyAt>workspace:GetServerTimeNow()then return false end local char,hum,hrp=getChar()if not char or not hum or not hrp or isInsideSectHall(hrp.Position)then return false end
if not state._voidTearMap then local wmMod=ReplicatedStorage:FindFirstChild("Modules")and ReplicatedStorage.Modules:FindFirstChild("WorldMapConfig")local okW,wm=pcall(function()return wmMod and require(wmMod)end)
 local byId={}if okW and type(wm)=="table"and type(wm.byId)=="table"then
for id,info in pairs(wm.byId)do
if type(info)=="table"then local vp=toVec3(info.pos)or(tonumber(info.x)and tonumber(info.z)and Vector3.new(tonumber(info.x),tonumber(info.y)or 100,tonumber(info.z)))if vp then byId[id]=vp end
end
end
end
if not byId.YellowSprings then byId.YellowSprings=Vector3.new(-25480,527,436)end
if not byId.SectIsle then byId.SectIsle=Vector3.new(1269,78,-12)end
if not byId.SpiritRoot then byId.SpiritRoot=Vector3.new(-1135,152,632)end
if not byId.MortalOrigin then byId.MortalOrigin=Vector3.new(-162,115,131)end
if not byId.SwordSect then byId.SwordSect=Vector3.new(1003,76,30)end
if not byId.CaveMouth then byId.CaveMouth=Vector3.new(-312,40,-150)end
if not byId.RogueCamp then byId.RogueCamp=Vector3.new(-190,107,-314)end
if not byId.Bandits then byId.Bandits=Vector3.new(40,114,-163)end
state._voidTearMap=byId
end local curDist=(hrp.Position-dest).Magnitude
if not destInYS and curDist<750 then return false end local bestId,bestDist=nil,math.huge
for id,vp in pairs(state._voidTearMap)do
if isYellowSpringsPos(vp)==destInYS then local d=(vp-dest).Magnitude
if d<bestDist then
bestDist=d
bestId=id
end
end
end
if not bestId or(not destInYS and bestDist+450>=curDist)then return false end
for _,dg in ipairs(getDangerMobs(nil))do
if(dg.pos-hrp.Position).Magnitude<=140 then return false end
end local prevStatus=state.statusText
if isFlyingNow()then ensureFlight(false)end
state.statusText="Void Tear Portal -> "..tostring(bestId)local startPos=hrp.Position local startLook=Vector3.new(hrp.CFrame.LookVector.X,0,hrp.CFrame.LookVector.Z)if startLook.Magnitude<0.1 then startLook=Vector3.new(0,0,-1)else startLook=startLook.Unit end local wallExV,groundExV=buildNavExcludes()local function isVoidDirClear(dVec)if rayCollidable(startPos+Vector3.new(0,2.0,0),dVec*14,wallExV)~=nil then return false end
 local flV=rayFloor(startPos+dVec*8.5+Vector3.new(0,5.0,0),-16,groundExV)return flV~=nil and math.abs(flV.Position.Y-startPos.Y)<=7.5
end
if not isVoidDirClear(startLook)then local foundOpen=false
for deg =45,315,45 do local rad=math.rad(deg)local cand=Vector3.new(startLook.X*math.cos(rad)-startLook.Z*math.sin(rad),0,startLook.X*math.sin(rad)+startLook.Z*math.cos(rad)).Unit
if isVoidDirClear(cand)then
startLook=cand
pcall(function()hrp.CFrame=CFrame.lookAt(startPos,startPos+cand*10)end)task.wait(0.06)foundOpen=true
break
end
end
if not foundOpen then
state.statusText=prevStatus
return false
end
end local portalPos,portalFwd=nil,startLook local vtFxConn=nil local vtFxEv=Remotes:FindFirstChild("VoidTearFX")if vtFxEv and vtFxEv:IsA("RemoteEvent")then
vtFxConn=vtFxEv.OnClientEvent:Connect(function(act,cf)if act=="Open"and typeof(cf)=="CFrame"then local p=cf.Position
if(p-startPos).Magnitude<45 then
portalPos=p local lv=Vector3.new(cf.LookVector.X,0,cf.LookVector.Z)if lv.Magnitude>0.1 then portalFwd=lv.Unit end
end
end
end)end
if stopCond and stopCond()then
if vtFxConn then pcall(function()vtFxConn:Disconnect()end)end
state.statusText=prevStatus
return false
end local okCall,okSrv=safeInvoke(vtRem,5.0,"Open",bestId)if not okCall or not okSrv then
if vtFxConn then pcall(function()vtFxConn:Disconnect()end)end
state.statusText=prevStatus
return false
end local t0=os.clock()local jumped=false local oscStep=0 local lastFlatD=999
while state.running and state.autoQuest do local elV=os.clock()-t0 local maxV=((portalPos~=nil and lastFlatD<=6.5)or not ProximityPromptService.Enabled)and 5.4 or 3.8
if elV>=maxV then break end
touchLoopBeat()local _,hmN,hrpN=getChar()if not hrpN or not hmN then
if not ProximityPromptService.Enabled and elV<5.4 then
task.wait(0.08)continue
end
break
end
if(hrpN.Position-startPos).Magnitude>=200 or(destInYS and isYellowSpringsPos(hrpN.Position))then
jumped=true
break
end
if not portalPos then local rf=workspace:FindFirstChild("RiftPortals")if rf then local bestD=45
for _,ch in ipairs(rf:GetChildren())do local okP,p=pcall(function()return ch:IsA("BasePart")and ch.Position or ch:GetPivot().Position end)if okP and typeof(p)=="Vector3"then
 local d=(p-startPos).Magnitude
if d<bestD then bestD=d;portalPos=p end
end
end
end
end local tgtP=portalPos or(startPos+startLook*8)local flatD=Vector2.new(hrpN.Position.X-tgtP.X,hrpN.Position.Z-tgtP.Z).Magnitude
lastFlatD=flatD
if tgtP.Y>hrpN.Position.Y+2.5 and flatD<=6.5 then
pcall(function()hmN.Jump=true end)end
if flatD>2.8 then
hmN:MoveTo(Vector3.new(tgtP.X,tgtP.Y,tgtP.Z))else
oscStep=oscStep+1 local sign=((math.floor(oscStep/4)%2)==0)and 1 or-1 local nudge=portalFwd*(sign*2.4)hmN:MoveTo(Vector3.new(tgtP.X+nudge.X,tgtP.Y,tgtP.Z+nudge.Z))end
task.wait(0.08)end
if vtFxConn then pcall(function()vtFxConn:Disconnect()end)end
state.statusText=prevStatus
if jumped then
state._vtFailSpot=nil
else local prevF=state._vtFailSpot local cntF=(prevF and(startPos-prevF.pos).Magnitude<=35 and(os.clock()-(prevF.at or 0))<=45)and((prevF.cnt or 0)+1)or 1
state._vtFailSpot={pos=startPos,cnt=cntF,at=os.clock(),untilAt=(cntF>=2)and(os.clock()+60)or 0}end
diagLog("MOVE",jumped and "WARP_OK"or "WARP_MISS",{warp="VoidTear",destId=tostring(bestId),sec=math.floor((os.clock()-t0)*100)/100,portalFound=portalPos~=nil,flatD=math.floor(lastFlatD*10)/10,reason=jumped and "ok"or(portalPos and "not_triggered"or "no_portal"),})return jumped
end
local function findEscapePoint(pos,goalPos,wallExclude,groundExclude,inCave,wantAir,char)local bestPt,bestScore=nil,-math.huge local goalFlat=goalPos and Vector3.new(goalPos.X-pos.X,0,goalPos.Z-pos.Z)local goalDir=(goalFlat and goalFlat.Magnitude>0.5)and goalFlat.Unit or Vector3.new(1,0,0)local yOffs=wantAir and{0,12,24,-8}or(inCave and{0,6,-4}or{0,8,-4})
 local cardDirs={Vector3.new(5.5,0,0),Vector3.new(-5.5,0,0),Vector3.new(0,0,5.5),Vector3.new(0,0,-5.5)}for _,rad in ipairs({10,18,30})do
for deg =0,315,45 do local r=math.rad(deg)local dir=Vector3.new(math.cos(r),0,math.sin(r))for _,dy in ipairs(yOffs)do local cand=pos+dir*rad+Vector3.new(0,dy,0)local testPt=cand local valid=true
if not wantAir then local fl=rayFloor(cand+Vector3.new(0,6,0),-24,groundExclude)if not fl or(inCave and fl.Position.Y<475)then
valid=false
else
testPt=Vector3.new(cand.X,fl.Position.Y+3,cand.Z)end
elseif inCave then local ceilChk=rayCeiling(testPt,8,wallExclude)if ceilChk and(ceilChk.Position.Y-testPt.Y)<5.5 then
valid=false
end
end
if valid and isSafeToRestoreCollision(testPt,wallExclude,char)then local openSides=0
for _,cd in ipairs(cardDirs)do
if not rayCollidable(testPt+Vector3.new(0,0.6,0),cd,wallExclude)then
openSides+=1
end
end
if openSides>=2 then local losClear=not rayCollidable(testPt+Vector3.new(0,0.6,0),dir*4,wallExclude)local pocketPen=isNearStuckPocket(testPt)and-120 or 0 local sc=openSides*15+(openSides>=3 and 10 or 0)+(losClear and 18 or 0)+dir:Dot(goalDir)*14-rad*0.45-math.abs(dy)*0.35+pocketPen
if sc>bestScore then
bestScore=sc
bestPt=testPt
end
end
end
end
end
if bestPt and bestScore>=40 then break end
end
if not bestPt and not inCave then local upHit=rayCollidable(pos+Vector3.new(0,1.5,0),Vector3.new(0,180,0),wallExclude)local skyHit=upHit and rayFloor(Vector3.new(pos.X,upHit.Position.Y+120,pos.Z),-145,groundExclude)or nil
if skyHit and skyHit.Position.Y>pos.Y+2 then
bestPt=Vector3.new(pos.X,skyHit.Position.Y+3.6,pos.Z)else
bestPt=pos+Vector3.new(0,16,0)end
end
return bestPt
end
E.SHRINE_FALLBACK_POS,E.adjustTargetAvoidSectGates,E.closeShrinePanel,E.diagClear,E.diagEnsureState,E.diagFlush,E.diagGetPaths,E.diagLog=SHRINE_FALLBACK_POS,adjustTargetAvoidSectGates,closeShrinePanel,diagClear,diagEnsureState,diagFlush,diagGetPaths,diagLog
E.diagLoopPercentiles,E.diagRecordMainLoopMs,E.diagRecordRouteLeg,E.diagRecordSkillCast,E.diagRecordSkillReject,E.diagSafeStr,E.diagSampleWatchdog,E.ensureSectBaseExit=diagLoopPercentiles,diagRecordMainLoopMs,diagRecordRouteLeg,diagRecordSkillCast,diagRecordSkillReject,diagSafeStr,diagSampleWatchdog,ensureSectBaseExit
E.findEscapePoint,E.findSectBaseExitVeilPos,E.getSectGateVeils,E.getShrineCatalog,E.invokeShrineActionAt,E.isBossReplayReady,E.isInsideSectGateVeil,E.maybeAutoCaveFlightFloatingSword=findEscapePoint,findSectBaseExitVeilPos,getSectGateVeils,getShrineCatalog,invokeShrineActionAt,isBossReplayReady,isInsideSectGateVeil,maybeAutoCaveFlightFloatingSword
E.trySmartRespawnReturn,E.tryVoidTearFastTravel=trySmartRespawnReturn,tryVoidTearFastTravel

end)()
-- ===== part 4: toc_part4.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ProximityPromptService,RunService,VirtualInputManager=game:GetService("ProximityPromptService"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local GROTTO_NODES,MAX_SURFACE_RADIUS,R,Remotes,SEA_Y,SECT_HALL_DOOR,SECT_HALL_LAND,WORLD_CENTER,adjustTargetAvoidSectGates,buildNavExcludes=E.GROTTO_NODES,E.MAX_SURFACE_RADIUS,E.R,E.Remotes,E.SEA_Y,E.SECT_HALL_DOOR,E.SECT_HALL_LAND,E.WORLD_CENTER,E.adjustTargetAvoidSectGates,E.buildNavExcludes
local clearFlightAttrs,closeShrinePanel,computeCaveWaypoints,computeGridPath,diagLog,ensureFlight,ensureSectBaseExit,ensureWaterRunning,findEscapePoint,getChar=E.clearFlightAttrs,E.closeShrinePanel,E.computeCaveWaypoints,E.computeGridPath,E.diagLog,E.ensureFlight,E.ensureSectBaseExit,E.ensureWaterRunning,E.findEscapePoint,E.getChar
local getDangerMobs,getShrineCatalog,hasFlightClearance,invokeShrineActionAt,isCavePos,isCrawlZonePos,isFallenRiftPos,isFlightBusyOrResidual,isFlightSegmentClear,isFlyingNow=E.getDangerMobs,E.getShrineCatalog,E.hasFlightClearance,E.invokeShrineActionAt,E.isCavePos,E.isCrawlZonePos,E.isFallenRiftPos,E.isFlightBusyOrResidual,E.isFlightSegmentClear,E.isFlyingNow
local isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough,isInWaterForDash,isInsideSectHall,isNearStuckPocket,isRouteSegmentClear,isSafeToRestoreCollision,isSectBasePos,isTrappedInGeometry=E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough,E.isInWaterForDash,E.isInsideSectHall,E.isNearStuckPocket,E.isRouteSegmentClear,E.isSafeToRestoreCollision,E.isSectBasePos,E.isTrappedInGeometry
local isYellowSpringsPos,leaveStation,lp,maybeAutoCaveFlightFloatingSword,rayCeiling,rayCollidable,rayFloor,recordStuckPocket,rescueIfUnderground,safeRequestStreamAround=E.isYellowSpringsPos,E.leaveStation,E.lp,E.maybeAutoCaveFlightFloatingSword,E.rayCeiling,E.rayCollidable,E.rayFloor,E.recordStuckPocket,E.rescueIfUnderground,E.safeRequestStreamAround
local scanBestDirection,sphereCollidable,state,stepFlightControl,touchLoopBeat,trySmartRespawnReturn,tryVoidTearFastTravel,unstickAnchor=E.scanBestDirection,E.sphereCollidable,E.state,E.stepFlightControl,E.touchLoopBeat,E.trySmartRespawnReturn,E.tryVoidTearFastTravel,E.unstickAnchor
local function tryShrineFastTravel(dest,stopCond)local wantCombo=state.comboShrineTargetId
state.comboShrineTargetId=nil
if not state.autoFastTravel or not state.running or not state.autoQuest then return false end
if lp:GetAttribute("SoulProjected")==true or state.evadingDanger or state.respawnTeleporting or isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true or isInSectBaseNow()then return false end
if dest and(isFallenRiftPos(dest)or isSectBasePos(dest))then return false end local _,_,_sHrp=getChar()if _sHrp and(isFallenRiftPos(_sHrp.Position)or isSectBasePos(_sHrp.Position))then return false end
if lp:GetAttribute("ShrinesTaught")~=true then return false end local actR=R.ShrineAction or Remotes:FindFirstChild("ShrineAction")if not actR then return false end
if lp:GetAttribute("InCombat")==true or lp:GetAttribute("DangerKind")~=nil
or(state.dangerAlert and os.clock()<state.dangerAlert.untilAt)then
return false
end local _,_,hrp=getChar()if not hrp or isInsideSectHall(hrp.Position)then return false end local inYS=isYellowSpringsPos(hrp.Position)
 local curInCave=isCavePos(hrp.Position)local destInYS=isYellowSpringsPos(dest)if(curInCave and not inYS)or(isCavePos(dest)and not destInYS)then return false end local crossRealm=(inYS~=destInYS)for _,dg in ipairs(getDangerMobs(nil))do
if(dg.pos-hrp.Position).Magnitude<=140 then
return false
end
end local catalog=getShrineCatalog()local fromShrine,fromDist=nil,math.huge local toShrine,toDist=nil,math.huge
for _,s in ipairs(catalog)do
if s.pos and(isCavePos(s.pos)==curInCave)and(isYellowSpringsPos(s.pos)==inYS)then local sd=(hrp.Position-s.pos).Magnitude
if sd<fromDist then
fromDist=sd
fromShrine=s
end
end
end local maxFromDist=crossRealm and 1650 or 550
if not fromShrine or not fromShrine.pos or fromDist>maxFromDist then return false end
for _,s in ipairs(catalog)do
if s.unlocked and s.id~=fromShrine.id and s.arrivalPos and(isYellowSpringsPos(s.arrivalPos)==destInYS)then local dd=(s.arrivalPos-dest).Magnitude
if dd<toDist then
toDist=dd
toShrine=s
end
end
end
if not toShrine then return false end local curDist=(hrp.Position-dest).Magnitude
 local okGain=crossRealm
or((toDist+180<curDist)and((wantCombo==toShrine.id)or(fromDist<=40 and(curDist-toDist)>=500)or(fromDist<=180 and curDist>=900 and(curDist-(fromDist+toDist))>=700)))if not okGain then return false end
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-fromShrine.pos).Magnitude<=180 then
return false
end
end local prevStatus=state.statusText local warpT0=os.clock()local needWait=math.max(0,4.08-(os.clock()-(state.lastShrineTravelAt or 0)),1.10-(os.clock()-(state.lastCharSpawnAt or 0)),6.10-(os.clock()-(state.lastHurtAt or 0)))local allowWait=(wantCombo==toShrine.id)or crossRealm or(fromDist<=40 and(curDist-toDist)>=1200)if needWait>0.15 and(not allowWait or needWait>6.5)then
return false
end local gEnv=getgenv and getgenv().__TocEnv local ttFn=gEnv and gEnv.travelTo
if lp:GetAttribute("Skill_FloatingSword_Active")==true then
state._fsWasActive=false
state._fsEndedAt=os.clock()state.lastSkillUse["FloatingSword"]=os.clock()pcall(function()R.RequestSkill:FireServer("FloatingSword","Cast",{aimOrigin=hrp.Position,aimDirection=hrp.CFrame.LookVector,targetPosition=hrp.Position+hrp.CFrame.LookVector*10,targetInstance=nil,})end)end local walkT0=os.clock()if fromDist>11.2 then
state.statusText="Heading to Shrine ("..tostring(fromShrine.id)..")..."state._shrineNoDash=true local okWalkSh=ttFn and ttFn(fromShrine.pos+Vector3.new(0,1.5,-3),stopCond,false,true)state._shrineNoDash=nil
if not okWalkSh then
state.statusText=prevStatus
return false
end
end local walkSec=os.clock()-walkT0 local waitT0=os.clock()local unlockAt=math.max((state.lastShrineTravelAt or 0)+4.08,(state.lastCharSpawnAt or 0)+1.10,(state.lastHurtAt or 0)+6.10)local tpFn=gEnv and gEnv.triggerPrompt local preOpenTried=false
while state.running and state.autoQuest and os.clock()<unlockAt do
if(stopCond and stopCond())or isInTrialOrBreakthrough()or lp:GetAttribute("DangerKind")~=nil or lp:GetAttribute("InCombat")==true then
closeShrinePanel()state.statusText=prevStatus
return false
end
touchLoopBeat()if not preOpenTried and lp:GetAttribute("ShrinePanelOpen")~=fromShrine.id and(unlockAt-os.clock())>=0.20 then local _,hmPre,hrpPre=getChar()if hrpPre and(hrpPre.Position-fromShrine.pos).Magnitude<=11.5 then
if isFlightBusyOrResidual(hmPre,hrpPre)then
ensureFlight(false)end local pPre=fromShrine.prompt
if(not pPre or not pPre.Parent)then local folder=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("SpawnShrines")if folder then
for _,s in ipairs(folder:GetChildren())do
if(s:GetAttribute("ShrineId")or s.Name)==fromShrine.id then
pPre=s:FindFirstChild("SetSpawnPrompt",true)or s:FindFirstChildWhichIsA("ProximityPrompt",true)break
end
end
end
end
if pPre and pPre.Parent and pPre.Enabled then
preOpenTried=true
if fireproximityprompt and not isFlyingNow()then
pcall(fireproximityprompt,pPre)elseif tpFn then
tpFn(pPre,Vector3.new(0,2,-3.5),true)end
end
end
end
state.statusText=string.format("Fast Travel ready in %.1fs -> %s",math.max(0.1,unlockAt-os.clock()),tostring(toShrine.id))task.wait(0.05)unlockAt=math.max((state.lastShrineTravelAt or 0)+4.08,(state.lastCharSpawnAt or 0)+1.10,(state.lastHurtAt or 0)+6.10)end
if(stopCond and stopCond())or not state.running or not state.autoQuest then
closeShrinePanel()state.statusText=prevStatus
return false
end local waitSec=os.clock()-waitT0 local invokeT0=os.clock()state.statusText="Fast Travel -> "..tostring(toShrine.id)local okTravel,msg=invokeShrineActionAt(fromShrine.id,fromShrine.pos,fromShrine.prompt,"Travel",toShrine.id,stopCond)local retryN=0
while(not okTravel)and retryN<2 and type(msg)=="string"and msg:lower():find("fighting",1,true)do
retryN+=1 local rwStart=os.clock()local minWaitW=(retryN==1)and 3.2 or 3.1 local rwEnd=rwStart+((retryN==1)and 4.2 or 3.8)local abortedFight=false
while state.running and state.autoQuest and os.clock()<rwEnd do
if(stopCond and stopCond())or isInTrialOrBreakthrough()then abortedFight=true;break end local _,hmW,hrpW=getChar()if not hmW or not hrpW or hmW.Health<hmW.MaxHealth*0.85 then abortedFight=true;break end local nearSup=false
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-hrpW.Position).Magnitude<=80 then nearSup=true;break end
end
if nearSup then abortedFight=true;break end local elW=os.clock()-rwStart
if elW>=minWaitW and lp:GetAttribute("InCombat")~=true and lp:GetAttribute("DangerKind")==nil then
break
end
touchLoopBeat()state.statusText=string.format("Fast Travel retry %d in %.1fs -> %s",retryN,math.max(0.1,rwEnd-os.clock()),tostring(toShrine.id))task.wait(0.10)end
if abortedFight or(stopCond and stopCond())or not state.running or not state.autoQuest then break end
state.statusText="Fast Travel -> "..tostring(toShrine.id)okTravel,msg=invokeShrineActionAt(fromShrine.id,fromShrine.pos,fromShrine.prompt,"Travel",toShrine.id,stopCond)end local invokeSec=os.clock()-invokeT0
if okTravel then
state.lastShrineTravelAt=os.clock()task.wait(0.05)elseif type(msg)=="string"and msg:lower():find("fighting",1,true)then
state.lastHurtAt=os.clock()end
state.statusText=prevStatus
diagLog("MOVE",okTravel and "WARP_OK"or "WARP_MISS",{warp="Shrine",fromId=tostring(fromShrine.id),toId=tostring(toShrine.id),sec=math.floor((os.clock()-warpT0)*100)/100,walkSec=math.floor(walkSec*100)/100,waitSec=math.floor(waitSec*100)/100,invokeSec=math.floor(invokeSec*100)/100,retries=retryN,msg=(not okTravel and msg)and tostring(msg):sub(1,80)or nil,})return okTravel
end
local function analyzePhaseStrategy(cur,activeTarget,dest,wallExclude,groundExclude,inCave,flying,roofedDest,char,prefSide)local targetPt=activeTarget or dest local flatVec=Vector3.new(targetPt.X-cur.X,0,targetPt.Z-cur.Z)local flatDist=flatVec.Magnitude local goalDir=flatDist>0.1 and flatVec.Unit or Vector3.new(1,0,0)local cardDirs={Vector3.new(4.5,0,0),Vector3.new(-4.5,0,0),Vector3.new(0,0,4.5),Vector3.new(0,0,-4.5)}
 local function validateExit(pt,dirVec)local cand=pt
if not flying then local probeTop=inCave and math.min(cur.Y+12,pt.Y+12)or(math.max(cur.Y,pt.Y)+14)local fl=rayFloor(Vector3.new(pt.X,probeTop,pt.Z),inCave and-40 or-38,groundExclude)if not fl or(fl.Normal and fl.Normal.Y<0.52)then return nil end
if inCave and(fl.Position.Y<475 or isCrawlZonePos(pt,dest))then return nil end
if(not inCave)and fl.Position.Y<SEA_Y-2 then return nil end
if math.abs(fl.Position.Y-cur.Y)>18 then return nil end
cand=Vector3.new(pt.X,fl.Position.Y+3.0,pt.Z)elseif inCave then local ch=rayCeiling(cand,7,wallExclude)if ch and(ch.Position.Y-cand.Y)<5.0 then return nil end
end
if not isSafeToRestoreCollision(cand,wallExclude,char)then return nil end
if isNearStuckPocket(cand)then return nil end local openCard=0
for _,cd in ipairs(cardDirs)do
if not rayCollidable(cand+Vector3.new(0,0.8,0),cd,wallExclude)then
openCard+=1
end
end
if openCard<2 then return nil end
if dirVec and rayCollidable(cand+Vector3.new(0,1.5,0),dirVec*4.5,wallExclude)then
return nil
end
return cand
end local maxThinProbe=math.min(22,math.max(8,flatDist+4))for _,d in ipairs({6.5,10,14,18,22})do
if d<=maxThinProbe+2 then local frac=flatDist>1 and math.clamp(d/flatDist,0,1)or 0 local probePt=cur+goalDir*d
if flying then
probePt=Vector3.new(probePt.X,cur.Y+(targetPt.Y-cur.Y)*frac,probePt.Z)end local exitPt=validateExit(probePt,goalDir)if exitPt then
return{strategy="THIN_WALL",goal=exitPt,maxDur=math.clamp(d/24+0.55,0.75,1.85),allowVertical=flying,}end
end
end
if not inCave and not roofedDest then local curCeil=rayCeiling(cur+Vector3.new(0,1.5,0),140,groundExclude)local skyTop=rayFloor(Vector3.new(cur.X,math.max(cur.Y+180,520),cur.Z),-480,groundExclude)if skyTop and skyTop.Position.Y>cur.Y+2 and(skyTop.Position.Y-cur.Y)<=42
and rayCeiling(skyTop.Position+Vector3.new(0,2,0),120,groundExclude)==nil then local liftPt=Vector3.new(cur.X,skyTop.Position.Y+3.5,cur.Z)return{strategy="SKY_LIFT",goal=liftPt,maxDur=math.clamp((liftPt.Y-cur.Y)/22+0.65,0.9,2.4),allowVertical=true,mountFlight=state.autoFlight,}end
if curCeil==nil and state.autoFlight then
return{strategy="SKY_LIFT",goal=cur+Vector3.new(0,18,0),maxDur=1.2,allowVertical=true,mountFlight=true,}end local backStep=cur-goalDir*14
 local backFl=rayFloor(Vector3.new(backStep.X,math.max(cur.Y+40,240),backStep.Z),-220,groundExclude)if backFl and rayCeiling(backFl.Position+Vector3.new(0,2,0),120,groundExclude)==nil
and math.abs(backFl.Position.Y-cur.Y)<=28 then local backPt=Vector3.new(backStep.X,backFl.Position.Y+3.5,backStep.Z)if isSafeToRestoreCollision(backPt,wallExclude,char)then
return{strategy="SKY_LIFT",goal=backPt,maxDur=1.5,allowVertical=true,mountFlight=state.autoFlight,}end
end
end local sideSign=(prefSide and prefSide~=0)and prefSide or 1 local cornerAngles={30*sideSign,-30*sideSign,60*sideSign,-60*sideSign,90*sideSign,-90*sideSign}local bestCorner,bestScore=nil,-math.huge
for _,ang in ipairs(cornerAngles)do local rad=math.rad(ang)local c,s=math.cos(rad),math.sin(rad)local dir=Vector3.new(goalDir.X*c-goalDir.Z*s,0,goalDir.X*s+goalDir.Z*c)for _,d in ipairs({7,11,15,18})do local exitPt=validateExit(cur+dir*d,dir)if exitPt then local sc=40-d-math.abs(ang)*0.2
if sc>bestScore then
bestScore=sc
bestCorner=exitPt
end
break
end
end
end
if bestCorner then
return{strategy="CORNER_SKIRT",goal=bestCorner,maxDur=math.clamp((bestCorner-cur).Magnitude/22+0.65,0.85,1.75),allowVertical=flying,}end local esc=findEscapePoint(cur,dest,wallExclude,groundExclude,inCave,flying,char)recordStuckPocket(cur)return{strategy="ESCAPE_BACKOUT",goal=esc or(cur-goalDir*8),maxDur=2.0,allowVertical=flying or(esc~=nil and math.abs(esc.Y-cur.Y)>4),
mountFlight=(not inCave)and(not roofedDest)and state.autoFlight and(esc==nil or rayCeiling(esc+Vector3.new(0,2,0),120,groundExclude)==nil),}end
local function findOpenLandingNearRoof(dest,fromPos,wallExclude,groundExclude,keepFlyingOpt)local roofHit=rayCeiling(dest+Vector3.new(0,1.5,0),120,groundExclude)or rayFloor(dest+Vector3.new(0,120,0),-110,groundExclude)if not(roofHit and roofHit.Position.Y>dest.Y+6.5 and(not keepFlyingOpt or roofHit.Position.Y<=dest.Y+18))then
return false,nil
end local approachFrom=fromPos and Vector3.new(fromPos.X-dest.X,0,fromPos.Z-dest.Z)or Vector3.new(0,0,1)local baseAng=approachFrom.Magnitude>1 and math.atan2(approachFrom.Z,approachFrom.X)or 0 local bestLand,bestScore=nil,-math.huge
for stepDeg =0,337.5,22.5 do local rad=baseAng+math.rad(stepDeg)local dir=Vector3.new(math.cos(rad),0,math.sin(rad))for _,radDist in ipairs({26,36,48,64,82})do local candXZ=Vector3.new(dest.X+dir.X*radDist,dest.Y+2,dest.Z+dir.Z*radDist)if rayCeiling(candXZ+Vector3.new(0,1.5,0),120,wallExclude)==nil then local fl=rayFloor(candXZ+Vector3.new(0,14,0),-36,groundExclude)if fl and fl.Position.Y>=SEA_Y-1 then
 local candPt=Vector3.new(candXZ.X,fl.Position.Y+2.8,candXZ.Z)local openSkyPad=rayCeiling(candPt,120,wallExclude)==nil
and rayCeiling(candPt+Vector3.new(5,0,0),120,wallExclude)==nil
and rayCeiling(candPt+Vector3.new(-5,0,0),120,wallExclude)==nil
and rayCeiling(candPt+Vector3.new(0,0,5),120,wallExclude)==nil
and rayCeiling(candPt+Vector3.new(0,0,-5),120,wallExclude)==nil
if openSkyPad then local probeY=math.max(candPt.Y,dest.Y)+1.5 local pA=Vector3.new(candPt.X,probeY,candPt.Z)local pB=Vector3.new(dest.X,probeY,dest.Z)local segVec=pB-pA local pathClear=not sphereCollidable(pA,segVec,1.3,wallExclude)and not sphereCollidable(pB,-segVec,1.3,wallExclude)local waterPen=(fl.Material==Enum.Material.Water)and-80 or 0 local highPen=(fl.Position.Y>dest.Y+6)and-120 or 0 local angDiff=math.min(stepDeg,360-stepDeg)
 local sc=(pathClear and 150 or 0)+waterPen+highPen
-math.abs(fl.Position.Y-dest.Y)*2.0-radDist*0.35-angDiff*0.05
if sc>bestScore then
bestScore=sc
bestLand=Vector3.new(candXZ.X,fl.Position.Y+2.0,candXZ.Z)end
end
end
end
end
end
return true,bestLand
end
local function travelTo(dest,stopCond,_skipCaveCheck,_skipFastTravel,opts)local _tStart=os.clock()local _,_,_hrp0=getChar()local _pStart=_hrp0 and _hrp0.Position or nil local _loopCount0=state._diag and state._diag.counts and(state._diag.counts.FLIGHT_LOOP or 0)or 0 local _pathAcc=0 local _lastTrackP=_pStart local _trackStop=false
task.spawn(function()while not _trackStop and state.running do
task.wait(0.25)local _,_,rTr=getChar()if rTr and _lastTrackP then local stepD=(rTr.Position-_lastTrackP).Magnitude
if stepD<250 then _pathAcc+=stepD end
_lastTrackP=rTr.Position
elseif rTr then
_lastTrackP=rTr.Position
end
end
end)local _failReason="unknown"local function _runTravel()local keepFlyingOpt=type(opts)=="table"and opts.keepFlying==true local forceAirMount=type(opts)=="table"and opts.forceAirMount==true local noFlightOpt=type(opts)=="table"and opts.noFlight==true
if not state.running or not state.autoQuest then _failReason="stopped";return false end local wt=os.clock()while state.running and state.autoQuest and(not ProximityPromptService.Enabled)and os.clock()-wt<15 do
task.wait(0.1)end local char,hum,hrp=getChar()if not hrp then _failReason="no_hrp";return false end
if state.combatBlocking or lp:GetAttribute("IsBlocking")==true or lp:GetAttribute("Skill_Block_Active")==true then
state.combatBlocking=false
state.combatBlockAt=0
pcall(function()R.RequestSkill:FireServer("Block","Stop")end)end
leaveStation()unstickAnchor(hum,hrp)if hrp.Anchored and not isFlyingNow()then _failReason="anchored";return false end
if isInSectBaseNow()and not isSectBasePos(dest)then
if not ensureSectBaseExit(stopCond)then
state.statusText="SectBase: Unable to reach ExitVeil"return false
end
char,hum,hrp=getChar()if not hrp then return false end
end
if not _skipCaveCheck then local wantCave=isCavePos(dest)if wantCave~=isInCaveNow()then local ecs=getgenv().__TocEnv and getgenv().__TocEnv.ensureCaveState
if not ecs or not ecs(wantCave,stopCond)then
return false
end
char,hum,hrp=getChar()if not hrp then return false end
end
if wantCave then local eys=getgenv().__TocEnv and getgenv().__TocEnv.ensureYellowSpringsState
if eys and not eys(dest.X<=-25100 and dest.Y>=450,stopCond)then
return false
end
char,hum,hrp=getChar()if not hrp then return false end
end
end local startInSectBase=isInSectBaseNow()local destInSectBase=isSectBasePos(dest)local startInRift=(not startInSectBase)and((lp:GetAttribute("InFallenRift")==true)or isFallenRiftPos(hrp.Position))local destInRift=isFallenRiftPos(dest)if startInRift~=destInRift then
state.statusText="Blocked cross-rift travel"return false
end local inRiftTravel=startInRift and destInRift
if not isInCaveNow()and not inRiftTravel and not(startInSectBase and destInSectBase)then local flatR=Vector2.new(dest.X-WORLD_CENTER.X,dest.Z-WORLD_CENTER.Z).Magnitude local statsF=lp:FindFirstChild("Stats")local qR=statsF and statsF:FindFirstChild("QiRealm")and statsF.QiRealm.Value or 0
if flatR>(qR>=9 and 7050 or MAX_SURFACE_RADIUS)then
state.statusText="Blocked unsafe out-of-bounds target"return false
end
end local p0=hrp.Position
if(p0-dest).Magnitude<=5 then
if isFlightBusyOrResidual(hum,hrp)then ensureFlight(false)end
return true
end
if stopCond and stopCond()then return false end
if not inRiftTravel and not _skipFastTravel and not _skipCaveCheck and not state.evadingDanger and lp:GetAttribute("SoulProjected")~=true then local vtFn=tryVoidTearFastTravel or(getgenv().__TocEnv and getgenv().__TocEnv.tryVoidTearFastTravel)local ftFn=tryShrineFastTravel or(getgenv().__TocEnv and getgenv().__TocEnv.tryShrineFastTravel)if vtFn and vtFn(dest,stopCond)then
char,hum,hrp=getChar()if not hrp then return false end
p0=hrp.Position
if(p0-dest).Magnitude<=5 then
if isFlightBusyOrResidual(hum,hrp)then ensureFlight(false)end
return true
end
elseif ftFn and ftFn(dest,stopCond)then
char,hum,hrp=getChar()if not hrp then return false end
p0=hrp.Position
if(p0-dest).Magnitude<=5 then
if isFlightBusyOrResidual(hum,hrp)then ensureFlight(false)end
return true
end
elseif trySmartRespawnReturn(dest,stopCond)then
char,hum,hrp=getChar()if not hrp then return false end
p0=hrp.Position
if(p0-dest).Magnitude<=5 then
if isFlightBusyOrResidual(hum,hrp)then ensureFlight(false)end
return true
end
if ftFn and ftFn(dest,stopCond)then
char,hum,hrp=getChar()if not hrp then return false end
p0=hrp.Position
if(p0-dest).Magnitude<=5 then
if isFlightBusyOrResidual(hum,hrp)then ensureFlight(false)end
return true
end
end
end
end
ensureWaterRunning()local prevWalkSpeed=(hum.WalkSpeed>0 and not isFlyingNow()and lp:GetAttribute("FlightStartPending")==nil)and hum.WalkSpeed or 16 local wallExclude,groundExclude=buildNavExcludes()local initDist3D=(p0-dest).Magnitude local initFlatDist=Vector2.new(dest.X-p0.X,dest.Z-p0.Z).Magnitude local inCaveInit=isInCaveNow()local inSectInit=(not inCaveInit)and isInsideSectHall(p0)local destInSect=(not inCaveInit)and isInsideSectHall(dest)
 local roofedDest=destInSect local landDest=dest
if not inCaveInit then
if destInSect and not inSectInit then
landDest=SECT_HALL_LAND
elseif not destInSect then local isRoofedInit,openLandInit=findOpenLandingNearRoof(dest,p0,wallExclude,groundExclude,keepFlyingOpt)if isRoofedInit then
roofedDest=true
if openLandInit then
landDest=openLandInit
end
end
end
end local allowFlightInit=(not noFlightOpt)and state.autoFlight and(not inCaveInit or state.autoCaveFlight)and not isInTrialOrBreakthrough()local initLandDist=(landDest~=dest)and(p0-landDest).Magnitude or initFlatDist local initFlyT=false
if allowFlightInit then local rushingInit=state.rushMountUntil and os.clock()<state.rushMountUntil local airClimbInit=forceAirMount or(dest.Y-p0.Y>12)local elevDrop=math.abs(dest.Y-p0.Y)>25 and initFlatDist>26 local mountDist=inCaveInit and 28 or(airClimbInit and 22 or(rushingInit and 42 or(elevDrop and 46 or 58)))local dismountDist=inCaveInit and 14 or(airClimbInit and 10 or(rushingInit and 12 or 18))
if not(inSectInit and not destInSect)and(initDist3D>mountDist or initLandDist>mountDist or airClimbInit)and(initLandDist>dismountDist or airClimbInit)and hasFlightClearance(p0,wallExclude,inCaveInit,groundExclude)then
initFlyT=true
ensureFlight(true)char,hum,hrp=getChar()if not hrp then return false end
p0=hrp.Position
elseif initFlatDist<=dismountDist and isFlightBusyOrResidual(hum,hrp)then
initFlyT=true
ensureFlight(false)char,hum,hrp=getChar()if not hrp then return false end
p0=hrp.Position
end
elseif isFlightBusyOrResidual(hum,hrp)then
initFlyT=true
ensureFlight(false)char,hum,hrp=getChar()if not hrp then return false end
p0=hrp.Position
end
safeRequestStreamAround(dest,0)local function getNoclipModeNow()if state.noclipMode=="Always"or state.noclipMode=="Smart"or state.noclipMode=="Off"then
return state.noclipMode
end
return state.autoNoclip and "Always"or "Smart"end local function isNoclipSafetyLocked(c,r)if isInTrialOrBreakthrough()then return true end
if lp:GetAttribute("CurrentTrainingStation")~=nil or lp:GetAttribute("TrainingType")=="RootAwakening"then
return true
end
if r and r.Anchored and not isFlyingNow()then return true end
return false
end local savedCollide={}local noclipActive=false local noclipState="IDLE"local phasePlan=nil local phaseStartedAt,phaseUntil=0,0 local clearStartedAt,noclipCooldownUntil=0,0 local phaseTriggerCount=0 local savedStatusBeforePhase=nil local escapeTarget,escapeUntil=nil,0 local function setCharNoclip(on)local c=lp.Character
if not c then return end
if on and not noclipActive then
noclipActive=true
for _,d in ipairs(c:GetDescendants())do
if d:IsA("BasePart")then
if savedCollide[d]==nil then savedCollide[d]=d.CanCollide end
d.CanCollide=false
end
end
elseif not on and noclipActive then
noclipActive=false
for part,origCollide in pairs(savedCollide)do
if part and part.Parent then
pcall(function()part.CanCollide=origCollide end)end
end
savedCollide={}local r=c:FindFirstChild("HumanoidRootPart")if r then local v=r.AssemblyLinearVelocity
if v.Y<0 then r.AssemblyLinearVelocity=Vector3.new(v.X,0,v.Z)end
end
end
end local reg=getgenv().__TocActiveTravelCleanups
if not reg then
reg={}getgenv().__TocActiveTravelCleanups=reg
end
for prevCleanup in pairs(reg)do
pcall(prevCleanup)end
if state._travelCleanup then state._travelCleanup()end local myLoopGen=state.loopGen local conn,noclipConn local travelClosed=false local cleanupTravel
cleanupTravel=function()if travelClosed then return end
travelClosed=true
reg[cleanupTravel]=nil
if conn then conn:Disconnect()end
if noclipConn then noclipConn:Disconnect()end
setCharNoclip(false)if savedStatusBeforePhase and state.statusText:sub(1,14)=="[Smart Noclip]"then
state.statusText=savedStatusBeforePhase
end
savedStatusBeforePhase=nil
if state._travelCleanup==cleanupTravel then
state._travelCleanup=nil
end
pcall(function()RunService:UnbindFromRenderStep("TocFlightSteer")end)clearFlightAttrs()end
state._travelCleanup=cleanupTravel
reg[cleanupTravel]=true
noclipConn=RunService.Stepped:Connect(function()if travelClosed or not state.running or not state.autoQuest or state.loopGen~=myLoopGen then
cleanupTravel()return
end local modeNow=getNoclipModeNow()local c=lp.Character local r=c and c:FindFirstChild("HumanoidRootPart")local wantNoclip=false
if not isNoclipSafetyLocked(c,r)then
if modeNow=="Always"then
wantNoclip=true
elseif modeNow=="Smart"then
wantNoclip=(noclipState=="PHASING"or noclipState=="CLEARING")end
else
noclipState="IDLE"phasePlan=nil
end
if wantNoclip then
if not noclipActive then setCharNoclip(true)end
if c then
for _,d in ipairs(c:GetDescendants())do
if d:IsA("BasePart")and d.CanCollide then
if savedCollide[d]==nil then savedCollide[d]=true end
d.CanCollide=false
end
end
if r and not isFlyingNow()and not(phasePlan and phasePlan.allowVertical)then local inCaveNow=isInCaveNow()local surfHit=rayFloor(Vector3.new(r.Position.X,r.Position.Y+2.4,r.Position.Z),-14,groundExclude)local validFloor=surfHit and surfHit.Normal and surfHit.Normal.Y>=0.50
and(not inCaveNow or surfHit.Position.Y>=475)if validFloor and surfHit.Position.Y<=dest.Y+6 and r.Position.Y<surfHit.Position.Y+2.8 then local v=r.AssemblyLinearVelocity
r.AssemblyLinearVelocity=Vector3.new(v.X,math.max(0,v.Y),v.Z)r.CFrame=CFrame.new(r.Position.X,surfHit.Position.Y+3.0,r.Position.Z)elseif inCaveNow and r.Position.Y<478 then local upHit=rayFloor(Vector3.new(r.Position.X,r.Position.Y+45,r.Position.Z),-80,groundExclude)local safeCaveY=(upHit and upHit.Position.Y>=475)and(upHit.Position.Y+3.2)or math.max(dest.Y,505)r.AssemblyLinearVelocity=Vector3.zero
r.CFrame=CFrame.new(r.Position.X,safeCaveY,r.Position.Z)elseif not inCaveNow and r.Position.Y<SEA_Y-12 then local upHit=rayFloor(Vector3.new(r.Position.X,SEA_Y+90,r.Position.Z),-120,groundExclude)local safeSurfY=upHit and(upHit.Position.Y+3.2)or(SEA_Y+3.2)r.AssemblyLinearVelocity=Vector3.zero
r.CFrame=CFrame.new(r.Position.X,safeSurfY,r.Position.Z)end
end
end
elseif noclipActive then
setCharNoclip(false)end
end)if lp:GetAttribute("IsSprinting")~=true then
pcall(function()R.SetSprinting:FireServer(true)end)end local flyWasActive=isFlyingNow()local prevFlyingFrame=flyWasActive local travelStart=os.clock()local speed=38 local useCFrame=false local arrived=false local done=false local lastStream=0 local lastScan=0 local lastJump=0 local lastAirJump=0 local airJumps=0 local lastDash=0 local lastLookahead=0 local lastSmartDetour=0 local mountPending=false local steerAim=nil
 local lastProgressT=os.clock()local lastProgressPos=hrp.Position local anchorT=os.clock()local anchorPos=hrp.Position local wallHitDist=nil local clearSince=0 local stuckStage=0 local posRing={}local lastRingSampleAt=0 local bestFullDist=initDist3D local bestFullDistAt=os.clock()local lastTrapCheckAt=0 local flyCtx={prefSide=0,hoverDescendSince=0,landingMode=false,landingCommitted=false,landedOnce=false,landedAt=0,vertCmd=0,landingStallSince=0,
forceClimbUntil=0,lastFlightToggle=initFlyT and os.clock()or 0,dismountPending=false,lowHeadroomSince=0,walkGridDone=false,keepFlying=keepFlyingOpt,}local function nearestGrottoNode(pos)local bestPos,bestD=nil,math.huge
for _,np in pairs(GROTTO_NODES)do local d=(np-pos).Magnitude
if d<bestD then
bestD=d
bestPos=np
end
end
return bestPos,bestD
end local function exitSmartPhase(now)noclipState="IDLE"phasePlan=nil
escapeTarget=nil
escapeUntil=0
flyCtx.escapeTarget=nil
flyCtx.escapeUntil=0
setCharNoclip(false)useCFrame=false
stuckStage=0
posRing={}noclipCooldownUntil=now+0.6
if savedStatusBeforePhase and type(state.statusText)=="string"and state.statusText:sub(1,14)=="[Smart Noclip]"then
state.statusText=savedStatusBeforePhase
end
savedStatusBeforePhase=nil
end local function enterSmartPhase(cur,tgt,inCave,flying,c,root,now,_reason)if getNoclipModeNow()~="Smart"or isNoclipSafetyLocked(c,root)or noclipState~="IDLE"or now<noclipCooldownUntil then
return false
end
phaseTriggerCount+=1 local plan=analyzePhaseStrategy(cur,tgt,dest,wallExclude,groundExclude,inCave,flying,roofedDest,c,flyCtx.prefSide)if phaseTriggerCount>=3 then
if not inCave and not roofedDest and state.autoFlight and plan.strategy~="SKY_LIFT"then
if rayCeiling(cur+Vector3.new(0,1.5,0),120,groundExclude)==nil then
plan={strategy="SKY_LIFT",goal=cur+Vector3.new(0,18,0),maxDur=1.2,allowVertical=true,mountFlight=true}else local skyTop=rayFloor(Vector3.new(cur.X,math.max(cur.Y+180,520),cur.Z),-480,groundExclude)if skyTop and skyTop.Position.Y>cur.Y+2 and(skyTop.Position.Y-cur.Y)<=45 and rayCeiling(skyTop.Position+Vector3.new(0,2,0),120,groundExclude)==nil then
plan={strategy="SKY_LIFT",goal=Vector3.new(cur.X,skyTop.Position.Y+3.5,cur.Z),maxDur=2.0,allowVertical=true,mountFlight=true}end
end
elseif inCave then local gn,gd=nearestGrottoNode(cur)if gn and gd<=120 then
plan={strategy="ESCAPE_BACKOUT",goal=gn,maxDur=2.0,allowVertical=true}end
end
end
noclipState="PHASING"phasePlan=plan
phaseStartedAt=now
phaseUntil=now+(plan.maxDur or 1.6)savedStatusBeforePhase=state.statusText
state.statusText="[Smart Noclip] "..tostring(plan.strategy)useCFrame=not flying
if flying then
flyCtx.escapeTarget=plan.goal
flyCtx.escapeUntil=phaseUntil
end
setCharNoclip(true)return true
end local waypoints=nil local wpIdx=1 local hasCaveRoute=false local function spliceSmartDetour(cur,inCave,allowHop)local hopTarget=(waypoints and wpIdx<=#waypoints)and waypoints[wpIdx]or dest local replaceIdx=false
if waypoints and wpIdx<#waypoints then local wpFlat=Vector2.new(hopTarget.X-cur.X,hopTarget.Z-cur.Z).Magnitude
if wpFlat<40 then
hopTarget=waypoints[wpIdx+1]replaceIdx=true
end
end local hop=computeGridPath(cur,hopTarget,wallExclude,groundExclude,inCave,allowHop)if not hop then return false end
if waypoints and wpIdx<=#waypoints then
if replaceIdx then table.remove(waypoints,wpIdx)end
for ri =#hop,1,-1 do
table.insert(waypoints,wpIdx,hop[ri])end
else
waypoints=hop
wpIdx=1
end
return true
end local landedForRoof=false local hasRoofWaypoints=false local function buildDoorInWaypoints(curPos)if destInSect and not isInsideSectHall(curPos)then local wps={}if curPos.Z<-134 or math.abs(curPos.X-1000)>55 then local pre=computeGridPath(curPos,SECT_HALL_DOOR[1],wallExclude,groundExclude,false,false)if pre then
for _,pt in ipairs(pre)do table.insert(wps,pt)end
else
table.insert(wps,landDest)end
end
if curPos.Z>-112 or curPos.Z<-134 or math.abs(curPos.X-1000)>55 then
table.insert(wps,SECT_HALL_DOOR[1])end
if dest.Z<-133 and(curPos.Z>-131 or curPos.Z<-134 or math.abs(curPos.X-1000)>55)then
table.insert(wps,SECT_HALL_DOOR[2])end
if dest.Z<-145 then
table.insert(wps,SECT_HALL_DOOR[3])end
table.insert(wps,dest)return wps
elseif roofedDest then
return computeGridPath(curPos,dest,wallExclude,groundExclude,false,false)end
return nil
end local function buildSectExitWaypoints(curPos)if curPos.Z<-140 then
return{SECT_HALL_DOOR[3],SECT_HALL_DOOR[2],SECT_HALL_DOOR[1],dest}elseif curPos.Z<-133 then
return{SECT_HALL_DOOR[2],SECT_HALL_DOOR[1],dest}end
return{SECT_HALL_DOOR[1],dest}end
if inSectInit and not destInSect then
waypoints=buildSectExitWaypoints(p0)hasRoofWaypoints=true
elseif not flyWasActive and(destInSect or roofedDest)and not inSectInit and initFlatDist<=90 then
waypoints=buildDoorInWaypoints(p0)hasRoofWaypoints=waypoints~=nil
end
if not waypoints and inCaveInit then
waypoints=computeCaveWaypoints(p0,dest,wallExclude,groundExclude,flyWasActive)if waypoints then
hasCaveRoute=true
end
end
if not waypoints and not(destInSect and not inSectInit)and state.autoScanAvoid and getNoclipModeNow()~="Always"then local initFlat=Vector2.new(dest.X-p0.X,dest.Z-p0.Z).Magnitude local surfCheck=(not inCaveInit)and(not flyWasActive or initFlat<=150)local surfRoofed=surfCheck and(rayCeiling(p0+Vector3.new(0,1.0,0),110,groundExclude)~=nil or rayCeiling(dest+Vector3.new(0,1.0,0),110,groundExclude)~=nil)
 local flatVec=Vector3.new(dest.X-p0.X,0,dest.Z-p0.Z)local surfBlocked=surfCheck and initFlat<=260 and flatVec.Magnitude>6
and rayCollidable(p0+Vector3.new(0,2.0,0),flatVec.Unit*math.min(55,initFlat),wallExclude)~=nil local surfNearDanger=false
if surfCheck then
for _,dg in ipairs(getDangerMobs(state.activeFightMob))do
if dg.rank=="SuperBoss"and(Vector2.new(p0.X-dg.pos.X,p0.Z-dg.pos.Z).Magnitude<dg.avoidRad+40
or Vector2.new((p0.X+dest.X)*0.5-dg.pos.X,(p0.Z+dest.Z)*0.5-dg.pos.Z).Magnitude<dg.avoidRad)then
surfNearDanger=true
break
end
end
end
if inCaveInit or surfRoofed or surfBlocked or surfNearDanger or(not flyWasActive and initFlat<=260)or(not flyWasActive and dest.Y-p0.Y>18 and initFlat<=380)then
waypoints=computeGridPath(p0,dest,wallExclude,groundExclude,inCaveInit,flyWasActive)end
end local cachedDir=Vector3.new(dest.X-p0.X,0,dest.Z-p0.Z)cachedDir=cachedDir.Magnitude>0.05 and cachedDir.Unit or Vector3.new(0,0,-1)local cachedDirectClear=true local cachedLowCurb=false local cachedClearance=16 local cachedRoofWalk=false local lastRoofWalkChk=0 local lastDynRoofAt=0
pcall(function()RunService:UnbindFromRenderStep("TocFlightSteer")end)RunService:BindToRenderStep("TocFlightSteer",Enum.RenderPriority.Camera.Value+8,function()if steerAim and state.running and state.autoQuest and isFlyingNow()then local cam=workspace.CurrentCamera
if cam then local cp=cam.CFrame.Position local curLook=cam.CFrame.LookVector local smoothAlpha=isInCaveNow()and 0.80 or((lp:GetAttribute("IsFlightBoosting")==true or flyCtx.landingMode)and 0.85 or 0.68)local smoothLook=curLook:Lerp(steerAim,smoothAlpha)if smoothLook.Magnitude>0.01 then
cam.CFrame=CFrame.lookAt(cp,cp+smoothLook.Unit)else
cam.CFrame=CFrame.lookAt(cp,cp+steerAim)end
end
end
end)conn=RunService.Heartbeat:Connect(function(dt)if travelClosed or done or not state.running or not state.autoQuest or state.loopGen~=myLoopGen then
if not done then _failReason=travelClosed and "closed"or(state.loopGen~=myLoopGen and "loopgen"or "stopped")end
done=true
cleanupTravel()return
end
if not _skipCaveCheck and isInTrialOrBreakthrough()then
_failReason="trial"done=true
cleanupTravel()return
end local c,hm,root=getChar()if not root then
_failReason="no_root"done=true
cleanupTravel()return
end
hm.Sit=false
hm.PlatformStand=false local cur=root.Position local flat=Vector3.new(dest.X-cur.X,0,dest.Z-cur.Z)local flatDist=flat.Magnitude local fullDist=(dest-cur).Magnitude local flying=isFlyingNow()if flying then
flyWasActive=true
end
if not flying and(fullDist<=5 or(flatDist<=5 and math.abs(cur.Y-dest.Y)<=7.5))then local curV=root.AssemblyLinearVelocity
root.AssemblyLinearVelocity=Vector3.new(0,math.min(0,curV.Y),0)hm:MoveTo(cur)arrived=true
done=true
cleanupTravel()return
elseif keepFlyingOpt and flying and fullDist<=14 then
arrived=true
done=true
cleanupTravel()return
end local inCave=isInCaveNow()local now=os.clock()local modeNow=getNoclipModeNow()if not inCave and not destInSect and not roofedDest and flatDist<=280 and(now-lastDynRoofAt)>=0.22 then
lastDynRoofAt=now local dynRoof,dynLand=findOpenLandingNearRoof(dest,cur,wallExclude,groundExclude,keepFlyingOpt)if dynRoof then
roofedDest=true
if dynLand then
landDest=dynLand
if flying and(cur-landDest).Magnitude>30 then
flyCtx.landingMode=false
flyCtx.landingCommitted=false
flyCtx.hoverDescendSince=0
flyCtx.landingStallSince=0
flyCtx.landingMinY=nil
end
end
if not flying and flatDist<=90 then
waypoints=buildDoorInWaypoints(cur)hasRoofWaypoints=waypoints~=nil
wpIdx=1
flyCtx.walkGridDone=true
end
end
end
if fullDist<bestFullDist-2.0 then
bestFullDist=fullDist
bestFullDistAt=now
end
if modeNow=="Smart"and noclipState=="IDLE"and now>=noclipCooldownUntil and now-lastTrapCheckAt>=0.15 then
lastTrapCheckAt=now
if not isNoclipSafetyLocked(c,root)and isTrappedInGeometry(cur,wallExclude,c)then local trapTgt=(waypoints and wpIdx<=#waypoints)and waypoints[wpIdx]or dest
enterSmartPhase(cur,trapTgt,inCave,flying,c,root,now,"TRAPPED_SOLID")end
end
if now-lastRingSampleAt>=0.5 then
lastRingSampleAt=now
table.insert(posRing,cur)if #posRing>9 then table.remove(posRing,1)end
if #posRing>=8 and fullDist>14 and noclipState=="IDLE"and(now-bestFullDistAt)>=3.5 then local pathLen=0
for ri =2,#posRing do
pathLen+=(posRing[ri]-posRing[ri-1]).Magnitude
end local netDisp=(posRing[#posRing]-posRing[1]).Magnitude
if pathLen>=18 and(netDisp<9 or(pathLen/math.max(0.5,netDisp))>=2.6)then
posRing={}stuckStage=math.max(stuckStage+1,2)flyCtx.prefSide=(flyCtx.prefSide~=0)and-flyCtx.prefSide or 1
wallHitDist=flatDist
if modeNow=="Smart"then local oscTgt=(waypoints and wpIdx<=#waypoints)and waypoints[wpIdx]or dest
enterSmartPhase(cur,oscTgt,inCave,flying,c,root,now,"OSCILLATION")end
end
end
end
if noclipState~="IDLE"then
if modeNow~="Smart"or isNoclipSafetyLocked(c,root)then
exitSmartPhase(now)elseif noclipState=="PHASING"then local pGoal=phasePlan and phasePlan.goal local pDist=pGoal and(pGoal-cur).Magnitude or 999 local earlyThinExit=false
if phasePlan and phasePlan.strategy=="THIN_WALL"and(now-phaseStartedAt)>=0.35 then local nxtTgt=(waypoints and wpIdx<=#waypoints)and waypoints[wpIdx]or dest local nxtFlat=Vector3.new(nxtTgt.X-cur.X,0,nxtTgt.Z-cur.Z)local nxtDir=nxtFlat.Magnitude>0.5 and nxtFlat.Unit or Vector3.new(1,0,0)if isSafeToRestoreCollision(cur,wallExclude,c)and not rayCollidable(cur+Vector3.new(0,1.5,0),nxtDir*5,wallExclude)then
earlyThinExit=true
end
end
if pDist<=4.5 or now>=phaseUntil or earlyThinExit then
noclipState="CLEARING"clearStartedAt=now
flyCtx.escapeTarget=nil
flyCtx.escapeUntil=0
if phasePlan and phasePlan.strategy=="SKY_LIFT"and phasePlan.mountFlight and not flying
and state.autoFlight and(not inCave or state.autoCaveFlight)and not mountPending and hasFlightClearance(cur,wallExclude,inCave,groundExclude)then
flyCtx.lastFlightToggle=now
mountPending=true
task.spawn(function()pcall(function()ensureFlight(true)end)mountPending=false
end)end
end
elseif noclipState=="CLEARING"then
if isSafeToRestoreCollision(cur,wallExclude,c)then
exitSmartPhase(now)bestFullDist=fullDist
bestFullDistAt=now
else
state.statusText="[Smart Noclip] Clearing obstacle..."if not escapeTarget or now>=escapeUntil then
escapeTarget=findEscapePoint(cur,dest,wallExclude,groundExclude,inCave,flying,c)escapeUntil=now+0.85
end
if flying and escapeTarget then
flyCtx.escapeTarget=escapeTarget
flyCtx.escapeUntil=escapeUntil
elseif not flying then
useCFrame=true
end
if now-clearStartedAt>=2.0 then
if not inCave then local skyEsc=rayFloor(Vector3.new(cur.X,math.max(cur.Y+180,520),cur.Z),-480,groundExclude)if skyEsc and rayCeiling(skyEsc.Position+Vector3.new(0,2,0),120,groundExclude)==nil then
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=CFrame.new(cur.X,skyEsc.Position.Y+3.5,cur.Z)end
else local gn,gd=nearestGrottoNode(cur)if gn and gd<=85 and not rayCollidable(cur+Vector3.new(0,1.5,0),gn-cur,wallExclude)then
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=CFrame.new(gn)end
end
if now-clearStartedAt>=3.2 then
recordStuckPocket(cur)exitSmartPhase(now)end
end
end
end
end
if prevFlyingFrame and not flying then
if flyCtx.dismountPending or flyCtx.landingMode then
flyCtx.landedOnce=true
flyCtx.landedAt=now
elseif inCave then
flyCtx.caveFlapUntil=now+8.0
end
if not inCave and not hasCaveRoute then
if(destInSect or roofedDest)and(flyCtx.landedOnce or(cur-landDest).Magnitude<=90)then
landedForRoof=true
waypoints=buildDoorInWaypoints(cur)hasRoofWaypoints=waypoints~=nil
wpIdx=1
flyCtx.walkGridDone=true
else
waypoints=nil
wpIdx=1
flyCtx.walkGridDone=false
end
end
end
prevFlyingFrame=flying
if waypoints and wpIdx<=#waypoints then local wpTolXZ=flying and((inCave and waypoints and wpIdx<#waypoints)and 22 or 15)or((hasRoofWaypoints and waypoints and wpIdx<#waypoints)and 5.0 or((inCave and waypoints and wpIdx<#waypoints)and 18 or 11))local wpUpY=(flying and not inCave)and 600 or(flying and 26 or 18)local wpDnY=(inCave or flying)and 24 or 999
while wpIdx<=#waypoints do local wp=waypoints[wpIdx]if Vector2.new(wp.X-cur.X,wp.Z-cur.Z).Magnitude<=wpTolXZ
and cur.Y<=wp.Y+wpUpY and cur.Y>=wp.Y-wpDnY then
wpIdx=wpIdx+1
else
break
end
end
if not(hasRoofWaypoints and waypoints and wpIdx<#waypoints)then
if not flying then local curToDest=Vector2.new(dest.X-cur.X,dest.Z-cur.Z)while wpIdx<#waypoints do local wp=waypoints[wpIdx]local nextWp=waypoints[wpIdx+1]local curToWp=Vector2.new(wp.X-cur.X,wp.Z-cur.Z)local wpToDest=Vector2.new(dest.X-wp.X,dest.Z-wp.Z)if curToDest.Magnitude>1 and curToDest.Magnitude<wpToDest.Magnitude+4 and curToWp:Dot(curToDest)<-20 then
if isRouteSegmentClear(cur,nextWp,wallExclude,groundExclude,inCave)then
wpIdx=wpIdx+1
else
break
end
else
break
end
end
end local lookaheadInt=flying and 0.16 or 0.25
if wpIdx<#waypoints and stuckStage==0 and now-lastLookahead>=lookaheadInt then
lastLookahead=now local clearFn=flying and isFlightSegmentClear or isRouteSegmentClear
for probe =math.min(#waypoints,wpIdx+6),wpIdx+1,-1 do
if clearFn(cur,waypoints[probe],wallExclude,groundExclude,inCave)then
wpIdx=probe
break
end
end
end
end
end local activeTarget=(waypoints and wpIdx<=#waypoints)and waypoints[wpIdx]or dest
if noclipState=="PHASING"and phasePlan and phasePlan.goal then
activeTarget=phasePlan.goal
elseif noclipState=="CLEARING"and escapeTarget then
activeTarget=escapeTarget
end local isFinalLeg=(not waypoints)or(wpIdx>=#waypoints)if flying then
flyCtx.roofedDest=roofedDest or destInSect local flyTarget=(noclipState~="IDLE")and activeTarget or(isFinalLeg and landDest or activeTarget)flyTarget=adjustTargetAvoidSectGates(cur,flyTarget,true)steerAim=stepFlightControl(cur,root,hm,flyTarget,landDest,isFinalLeg,inCave,wallExclude,groundExclude,flyCtx)local flyFlat=Vector2.new(flyTarget.X-cur.X,flyTarget.Z-cur.Z).Magnitude
if state.autoScanAvoid and modeNow=="Smart"and noclipState=="IDLE"and now>=noclipCooldownUntil
and flyFlat>(inCave and 20 or 16)and now-lastSmartDetour>=1.5
and(flyCtx.lastFwdClr or 99)<(inCave and 16 or 20)and(not flyCtx.lastOverOk or(flyCtx.lastHeadroom or 99)<18)and((flyCtx.lastScanClr or 99)<17 or math.abs(flyCtx.lastScanAng or 0)>65)then
lastSmartDetour=now
if not spliceSmartDetour(cur,inCave,true)and(flyCtx.lastScanClr or 99)<7 then
enterSmartPhase(cur,flyTarget,inCave,true,c,root,now,"FLY_TRAP")end
end
else
steerAim=nil
flyCtx.hoverDescendSince=0
flyCtx.landingMode=false
flyCtx.vertCmd=0
flyCtx.landingStallSince=0
flyCtx.landingMinY=nil
flyCtx.lowHeadroomSince=0
flyCtx.prevDir=nil
flyCtx.lastFwdClr=nil
flyCtx.lastScanClr=nil
flyCtx.lastScanAng=nil
flyCtx.lastOverOk=nil
clearFlightAttrs()local trappedOnRoof=false
if not inCave and cur.Y>dest.Y+9 and flatDist<=95 then local underFeet=rayFloor(cur+Vector3.new(0,2,0),-12,groundExclude)if underFeet and underFeet.Position.Y>dest.Y+6 then local roofBetween=rayCeiling(dest+Vector3.new(0,1.5,0),math.min(90,cur.Y-dest.Y+8),groundExclude)or rayCollidable(cur-Vector3.new(0,1.5,0),Vector3.new(0,-(cur.Y-dest.Y-2),0),groundExclude)if roofBetween~=nil then
trappedOnRoof=true
if landDest==dest then
if destInSect then
roofedDest=true
landDest=SECT_HALL_LAND
else local isRf,openL=findOpenLandingNearRoof(dest,cur,wallExclude,groundExclude,false)if isRf and openL then
roofedDest=true
landDest=openL
end
end
end
end
end
end local blockRoofFly=(not trappedOnRoof)and(landedForRoof or(hasRoofWaypoints and waypoints and wpIdx<#waypoints)or((destInSect and not inSectInit)and cur.Y<=landDest.Y+26 and(cur-landDest).Magnitude<=140))local postLandLock=(not trappedOnRoof)and flyCtx.landedOnce and not forceAirMount and((flatDist<=(inCave and 45 or 85)and(dest.Y-cur.Y)<=18)or(now-(flyCtx.landedAt or 0)<3.5 and flatDist<=110))local caveLowPocket=inCave and(
(now<(flyCtx.caveFlapUntil or 0))or(cur.X<-24640 and cur.Z>1080)or(rayCeiling(cur+Vector3.new(0,2,0),16,groundExclude)~=nil))local allowFlightNow=state.autoFlight and(not inCave or(state.autoCaveFlight and not caveLowPocket))and not useCFrame and not isInTrialOrBreakthrough()and not blockRoofFly and not postLandLock local airClimbHb=forceAirMount or(dest.Y-cur.Y>12)
 local mountDist=inCave and 62 or(airClimbHb and 22 or(flyWasActive and 115 or 58))local flatMountDist=inCave and 56 or(airClimbHb and 18 or(flyWasActive and 110 or 54))local verticalDropOnly=(not trappedOnRoof)and(not inCave)and(not airClimbHb)and flatDist<=65 and cur.Y>=landDest.Y-12
if allowFlightNow
and(not verticalDropOnly)and(fullDist>mountDist or flatDist>flatMountDist or airClimbHb or trappedOnRoof)and not mountPending and now-flyCtx.lastFlightToggle>1.4 and now>=(state._flightCdUntil or 0)and hasFlightClearance(cur,wallExclude,inCave,groundExclude)then
flyCtx.lastFlightToggle=now
mountPending=true
task.spawn(function()pcall(function()ensureFlight(true)end)mountPending=false
end)end
if not waypoints and state.autoScanAvoid and modeNow~="Always"and not useCFrame and noclipState=="IDLE"then
if inCave then
waypoints=computeCaveWaypoints(cur,dest,wallExclude,groundExclude,false)if waypoints then
hasCaveRoute=true
else
waypoints=computeGridPath(cur,dest,wallExclude,groundExclude,inCave,false)end
wpIdx=1
elseif not flyCtx.walkGridDone then local flatWalkVec=Vector3.new(dest.X-cur.X,0,dest.Z-cur.Z)local needWalkGrid=(dest.Y-cur.Y>18 and flatDist<=380)or(flatDist<=140 and(rayCeiling(dest+Vector3.new(0,1.0,0),110,groundExclude)~=nil
or(flatWalkVec.Magnitude>6 and rayCollidable(cur+Vector3.new(0,2.5,0),flatWalkVec.Unit*math.min(48,flatDist),wallExclude)~=nil)))if needWalkGrid then
flyCtx.walkGridDone=true
waypoints=computeGridPath(cur,dest,wallExclude,groundExclude,false,false)wpIdx=1
end
end
end
activeTarget=(noclipState=="PHASING"and phasePlan and phasePlan.goal)or((noclipState=="CLEARING"and escapeTarget)and escapeTarget)or((waypoints and wpIdx<=#waypoints)and waypoints[wpIdx]or dest)activeTarget=adjustTargetAvoidSectGates(cur,activeTarget,false)local activeFlat=Vector3.new(activeTarget.X-cur.X,0,activeTarget.Z-cur.Z)local activeFlatDist=activeFlat.Magnitude local useScan=state.autoScanAvoid and modeNow~="Always"and noclipState=="IDLE"
 local scanInterval=0.08
if useScan then
if activeFlatDist<7 then
cachedDir=activeFlatDist>0.05 and activeFlat.Unit or flat.Unit
cachedDirectClear=true
cachedLowCurb=false
cachedClearance=activeFlatDist
elseif now-lastScan>=scanInterval then
lastScan=now local bestDir,bestAng,dirClr,lowCurb,clr,fwdClr,overOk=scanBestDirection(cur,activeTarget,wallExclude,groundExclude,flyCtx.prefSide,inCave,cachedDir,false,hasRoofWaypoints and waypoints~=nil and wpIdx<#waypoints)cachedDir=bestDir
cachedDirectClear=dirClr
cachedLowCurb=lowCurb
cachedClearance=clr
if dirClr then
if clearSince==0 then clearSince=now end
if(not wallHitDist or flatDist<wallHitDist-10)and now-clearSince>0.45 then
flyCtx.prefSide=0
wallHitDist=nil
end
else
clearSince=0
if not wallHitDist then wallHitDist=flatDist end
if flyCtx.prefSide==0 and bestAng~=0 then
flyCtx.prefSide=(bestAng>0)and 1 or-1
end
if not(hasRoofWaypoints and waypoints and wpIdx<#waypoints)and not lowCurb and not overOk and activeFlatDist>16 and now-lastSmartDetour>=1.5
and(fwdClr or clr)<13 and(clr<12 or math.abs(bestAng)>65)then
lastSmartDetour=now local okDet=spliceSmartDetour(cur,inCave,false)if not okDet and clr<6.5 and modeNow=="Smart"then
enterSmartPhase(cur,activeTarget,inCave,false,c,root,now,"WALK_POCKET")end
if okDet then
activeTarget=(waypoints and wpIdx<=#waypoints)and waypoints[wpIdx]or dest
activeFlat=Vector3.new(activeTarget.X-cur.X,0,activeTarget.Z-cur.Z)activeFlatDist=activeFlat.Magnitude
end
end
end
end
else
cachedDir=activeFlatDist>0.05 and activeFlat.Unit or flat.Unit
cachedDirectClear=true
cachedLowCurb=false
cachedClearance=16
end
if now-lastRoofWalkChk>=0.08 then
lastRoofWalkChk=now
cachedRoofWalk=(not inCave)and(rayCeiling(cur,18,groundExclude)~=nil
or(roofedDest and flatDist<=28)or(activeFlatDist<=16 and rayCeiling(activeTarget,18,groundExclude)~=nil))end local useNoclipSteer=useCFrame and(noclipActive or noclipState=="PHASING"or noclipState=="CLEARING"or modeNow=="Always")if useCFrame and not useNoclipSteer then
useCFrame=false
end
if not useNoclipSteer then local targetSpd=inCave and 40 or speed
if not isFlightBusyOrResidual(hm,root)and math.abs(hm.WalkSpeed-targetSpd)>0.1 then
hm.WalkSpeed=targetSpd
end local steerDist=math.min(activeFlatDist,20)local targetY=cur.Y<(SEA_Y+1)and math.max(activeTarget.Y,SEA_Y+4)or activeTarget.Y
hm:MoveTo(Vector3.new(cur.X+cachedDir.X*steerDist,targetY,cur.Z+cachedDir.Z*steerDist))if hm.FloorMaterial~=Enum.Material.Air then
airJumps=0
end local onWater=(cur.Y<SEA_Y+1.5 and lp:GetAttribute("Skill_WaterRunning_Active")==true)local roofWalk=(hasRoofWaypoints and waypoints~=nil and wpIdx<=#waypoints)or isInsideSectHall(cur)or cachedRoofWalk local needHop=onWater or(cachedLowCurb and not roofWalk)if not inCave and state.autoJumpTravel and not roofWalk then
if activeTarget.Y>cur.Y+3.5 then
needHop=true
end
if hm.FloorMaterial==Enum.Material.Air and airJumps<2 and now-lastAirJump>=0.55
and now>=(state._airJumpBlockedUntil or 0)and now>=(state._actionBusyUntil or 0)and not isFlyingNow()and not isFlightBusyOrResidual(hm,root)and(activeTarget.Y>cur.Y+4 or stuckStage>=1)then
lastAirJump=now
airJumps=airJumps+1
task.spawn(function()VirtualInputManager:SendKeyEvent(true,Enum.KeyCode.Space,false,game)task.wait(0.05)VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)end)end
end local lv0=root.CFrame.LookVector local lvFlat=Vector3.new(lv0.X,0,lv0.Z)local faceDot=lvFlat.Magnitude>0.05 and cachedDir:Dot(lvFlat.Unit)or 0
if cachedDirectClear and activeFlatDist>=42 and flatDist>=42
and faceDot>=0.92
and(inCave or(state.autoJumpTravel and cachedClearance>=34))and(not inCave or cachedClearance>=28)and not roofWalk and not cachedLowCurb
and math.abs(activeTarget.Y-cur.Y)<=(inCave and 18 or 8)and hm.FloorMaterial~=Enum.Material.Air
and now-lastDash>=1.7
and lp:GetAttribute("IsFlightBoosting")~=true
and lp:GetAttribute("FlightBoostHeld")~=true
and lp:GetAttribute("IsAbsoluteZeroDomainGrowing")~=true
and lp:GetAttribute("IsSoulflameDomainGrowing")~=true then local dashProbeLen=inCave and 42 or 40 local dashOk=not sphereCollidable(cur+Vector3.new(0,2.2,0),cachedDir*dashProbeLen,1.0,wallExclude)if dashOk and inCave then local midFl=rayFloor(cur+cachedDir*20+Vector3.new(0,12,0),-36,groundExclude)if not midFl or midFl.Position.Y<480 then
dashOk=false
end
end local dashId=state.dashSkillId or "QiDash"if dashOk and not state._shrineNoDash and not state.combatBlocking and lp:GetAttribute("IsBlocking")~=true
and(dashId~="QiDash"or not isInWaterForDash(hm,root,groundExclude))then
lastDash=now
state.lastSkillUse[dashId]=now local lv,rv=root.CFrame.LookVector,root.CFrame.RightVector local f=cachedDir:Dot(Vector3.new(lv.X,0,lv.Z))local rt=cachedDir:Dot(Vector3.new(rv.X,0,rv.Z))local dStr=math.abs(f)>=math.abs(rt)and(f>=0 and "Forward"or "Backward")or(rt>=0 and "Right"or "Left")pcall(function()R.RequestSkill:FireServer(dashId,"Cast",{direction=dStr,lockTarget=nil,})end)end
end
if needHop then
lastJump=now
hm.Jump=true
end
else local stepSpeed=(noclipState~="IDLE")and math.min(speed,32)or math.min(speed,28)local maxStep=stepSpeed*math.min(dt,0.05)local noclipNow=noclipActive local stepDir=cachedDir
if noclipState~="IDLE"then local fVec=Vector3.new(activeTarget.X-cur.X,0,activeTarget.Z-cur.Z)if fVec.Magnitude>0.1 then stepDir=fVec.Unit end
end local fwdHit=(not noclipNow)and rayCollidable(cur+Vector3.new(0,1.5,0),stepDir*4.5,wallExclude)or nil local moveVec
if fwdHit then local topClimb=(not inCave)and rayFloor(cur+stepDir*4+Vector3.new(0,35,0),-50,groundExclude)or nil
if topClimb and topClimb.Position.Y>cur.Y+2 and topClimb.Position.Y<=cur.Y+26 and activeTarget.Y>cur.Y+6 then
moveVec=(stepDir*0.45+Vector3.new(0,0.9,0)).Unit*maxStep
else local rVec=Vector3.new(-stepDir.Z,0,stepDir.X)local side=(flyCtx.prefSide~=0)and(rVec*flyCtx.prefSide)or rVec
if rayCollidable(cur+Vector3.new(0,1.5,0),side*5,wallExclude)then
side=-side
end
moveVec=(side*0.85+Vector3.new(0,0.45,0)).Unit*maxStep
end
elseif noclipNow and((phasePlan and phasePlan.allowVertical)or(math.abs(cur.Y-activeTarget.Y)>6 and activeFlatDist<=28))then local toDest=activeTarget-cur
moveVec=toDest.Magnitude>maxStep and(toDest.Unit*maxStep)or toDest
else local step=stepDir*maxStep local nx=cur.X+step.X local nz=cur.Z+step.Z local rayStartY=inCave and(cur.Y+12)or(math.abs(cur.Y-activeTarget.Y)<=12 and(math.max(cur.Y,activeTarget.Y)+7)or math.max(cur.Y+45,activeTarget.Y+15))local rayDepth=inCave and-95 or-350 local gRay=rayFloor(Vector3.new(nx,rayStartY,nz),rayDepth,groundExclude)local groundY=gRay and gRay.Position.Y or(inCave and cur.Y or SEA_Y)
 local safeY=inCave and math.max(groundY+3.2,495)or math.max(groundY+3.2,SEA_Y+2.95)local dy=safeY-cur.Y
if activeFlatDist<20 then local alpha=math.clamp(1-(activeFlatDist/20),0,1)dy=(safeY+(activeTarget.Y-safeY)*alpha)-cur.Y
end
moveVec=Vector3.new(step.X,math.clamp(dy,-maxStep,maxStep),step.Z)if moveVec.Magnitude>maxStep then
moveVec=moveVec.Unit*maxStep
end
end
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=CFrame.new(cur+moveVec)end
end
if now-lastStream>2.5 then
lastStream=now
safeRequestStreamAround(root.Position,0)end local progressInterval=inCave and 0.9 or 0.8
if now-lastProgressT>progressInterval then local moved=(root.Position-lastProgressPos).Magnitude local minMoved=inCave and 2.5 or 3.5
if not flying then
if moved<minMoved and flatDist>10 then
if not cachedRoofWalk or rayCeiling(cur,8.5,groundExclude)==nil then
hm.Jump=true
end
elseif useCFrame and noclipState=="IDLE"and not noclipActive and modeNow~="Always"then
useCFrame=false
end
end
lastProgressT=now
lastProgressPos=root.Position
end
if flying and root.Anchored and(now-flyCtx.lastFlightToggle)<5.5 then
anchorT=now
anchorPos=root.Position
end local stallWindow=flying and 2.0 or 1.8
if now-anchorT>=stallWindow then local anchorDist=(root.Position-anchorPos).Magnitude
if anchorDist<6 and fullDist>6 then
stuckStage=stuckStage+1
if flying then
if stuckStage==1 then
if inCave then
if not spliceSmartDetour(cur,true,true)then local cw=computeCaveWaypoints(cur,dest,wallExclude,groundExclude,flying)if cw then hasCaveRoute=true end
waypoints=cw or computeGridPath(cur,dest,wallExclude,groundExclude,true,true)wpIdx=1
end
else
flyCtx.forceClimbUntil=now+1.4
end
elseif stuckStage>=2 and not flyCtx.dismountPending and now-flyCtx.lastFlightToggle>0.85 then
clearFlightAttrs()flyCtx.lastFlightToggle=now
flyCtx.dismountPending=true
task.spawn(function()pcall(function()ensureFlight(false)end)flyCtx.dismountPending=false
end)local cw=inCave and computeCaveWaypoints(cur,dest,wallExclude,groundExclude,flying)or nil
if cw then hasCaveRoute=true end
waypoints=inCave and(cw or computeGridPath(cur,dest,wallExclude,groundExclude,true,false))or nil
wpIdx=1
end
elseif stuckStage==1 then
if hasRoofWaypoints and waypoints and wpIdx<=#waypoints and destInSect and not isInsideSectHall(cur)then
waypoints=buildDoorInWaypoints(cur)wpIdx=1
elseif hasRoofWaypoints and waypoints and wpIdx<=#waypoints and not destInSect and isInsideSectHall(cur)then
waypoints=buildSectExitWaypoints(cur)wpIdx=1
elseif flatDist<=22 and cur.Y>dest.Y+8 and not inCave then local offPt=nil
for a =0,315,45 do local r=math.rad(a)local cand=Vector3.new(cur.X+math.cos(r)*40,dest.Y+2,cur.Z+math.sin(r)*40)local cRoof=rayCeiling(cand+Vector3.new(0,1.5,0),120,groundExclude)or rayFloor(cand+Vector3.new(0,120,0),-110,groundExclude)local fl=rayFloor(cand+Vector3.new(0,14,0),-36,groundExclude)if(not cRoof or cRoof.Position.Y<=dest.Y+8)and fl and fl.Position.Y<=dest.Y+8
and not rayCollidable(cur+Vector3.new(0,2,0),Vector3.new(math.cos(r)*40,0,math.sin(r)*40),wallExclude)then
offPt=Vector3.new(cand.X,fl.Position.Y+2,cand.Z)break
end
end
waypoints=offPt and{offPt,dest}or(landDest~=dest and{landDest,dest}or nil)wpIdx=1
flyCtx.prefSide=(flyCtx.prefSide~=0)and-flyCtx.prefSide or 1
else
if inCave and hasCaveRoute and waypoints and wpIdx<#waypoints then local nextChamber=waypoints[wpIdx]local hopWps=computeGridPath(cur,nextChamber,wallExclude,groundExclude,inCave)if hopWps then
for ri =#hopWps,1,-1 do
table.insert(waypoints,wpIdx,hopWps[ri])end
else
flyCtx.prefSide=(flyCtx.prefSide~=0)and-flyCtx.prefSide or 1
end
else local newWps=computeGridPath(cur,dest,wallExclude,groundExclude,inCave)if newWps then
waypoints=newWps
wpIdx=1
else
if not inCave then waypoints=nil end
flyCtx.prefSide=(flyCtx.prefSide~=0)and-flyCtx.prefSide or 1
wallHitDist=nil
end
end
end
lastScan=0
elseif stuckStage==2 then
if not inCave then local fineWps=computeGridPath(cur,dest,wallExclude,groundExclude,false,false)waypoints=fineWps
wpIdx=1
elseif not(waypoints and wpIdx<=#waypoints)then
waypoints=computeCaveWaypoints(cur,dest,wallExclude,groundExclude,flying)if waypoints then hasCaveRoute=true end
wpIdx=1
end
if flatDist<=24 and cur.Y>dest.Y+8 and not inCave and modeNow=="Smart"then
enterSmartPhase(cur,activeTarget,inCave,flying,c,root,now,"STAGE2_DROP")elseif modeNow=="Always"then
useCFrame=true
else
flyCtx.prefSide=(flyCtx.prefSide~=0)and-flyCtx.prefSide or 1
wallHitDist=flatDist
end
lastScan=0
elseif stuckStage>=3 then
if modeNow=="Smart"then
enterSmartPhase(cur,activeTarget,inCave,flying,c,root,now,"STAGE3_STUCK")elseif modeNow=="Always"then
useCFrame=true
else local escPt=findEscapePoint(cur,dest,wallExclude,groundExclude,inCave,false,c)if escPt then
waypoints={escPt,dest}wpIdx=1
end
end
flyCtx.prefSide=(flyCtx.prefSide~=0)and-flyCtx.prefSide or 1
lastScan=0
end
elseif anchorDist>=9 then
stuckStage=0
end
anchorT=now
anchorPos=root.Position
end
end)local evadeTriggered=false
while not done and not travelClosed do
touchLoopBeat()if stopCond and stopCond()then
_failReason="stop_cond"done=true
break
end local nowLoop=os.clock()if nowLoop-travelStart>(flyWasActive and 65 or 45)then
_failReason="timeout"done=true
break
end local gEv=(not state.evadingDanger)and(getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded)if gEv and(nowLoop-(state.lastTravelDangerChk or 0)>=0.35)then
state.lastTravelDangerChk=nowLoop
if gEv(state.activeFightMob,{travelCheck=true,dest=dest,dryRun=true})then
evadeTriggered=true
_failReason="evade"done=true
break
end
end
maybeAutoCaveFlightFloatingSword()task.wait(0.05)end
steerAim=nil
if travelClosed and not done then _failReason="closed_ext";return false end
cleanupTravel()if evadeTriggered then local gEv=getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded
if gEv then
gEv(state.activeFightMob,{travelCheck=true,dest=dest})end
if isFlyingNow()then ensureFlight(false)end
pcall(function()if not isInTrialOrBreakthrough()and not isFlightBusyOrResidual(hum,hrp)then
if math.abs(hum.WalkSpeed-prevWalkSpeed)>0.1 then hum.WalkSpeed=prevWalkSpeed end
if hrp and hrp.Parent then hum:MoveTo(hrp.Position)end
end
end)return false
end local dt0=os.clock()while flyCtx.dismountPending and os.clock()-dt0<1.9 do
task.wait(0.03)end local _,humLand,hrpLand=getChar()if not(keepFlyingOpt and isFlyingNow())and isFlightBusyOrResidual(humLand,hrpLand)then
ensureFlight(false)end
pcall(function()local _,hNow,rNow=getChar()if hNow then hum=hNow end
if rNow then hrp=rNow end
if not isInTrialOrBreakthrough()and not(keepFlyingOpt and isFlyingNow())and not isFlightBusyOrResidual(hum,hrp)then
if math.abs(hum.WalkSpeed-prevWalkSpeed)>0.1 then hum.WalkSpeed=prevWalkSpeed end
if hrp and hrp.Parent then
if flyWasActive then hrp.AssemblyLinearVelocity=Vector3.zero end
hum:MoveTo(hrp.Position)end
end
end)if arrived then local rushing=state.rushMountUntil and os.clock()<state.rushMountUntil local _,hm2,r2=getChar()if hm2 and r2 and not keepFlyingOpt then local landWait=os.clock()while state.running and state.autoQuest and hm2.Parent and hm2.FloorMaterial==Enum.Material.Air and os.clock()-landWait<(rushing and 0.16 or 0.32)do
task.wait(0.03)end
if flyWasActive then local walkTol=rushing and 8.5 or 5.5
if r2.Parent and(r2.Position-dest).Magnitude>walkTol then local st=os.clock()local walkSpd=isInCaveNow()and 40 or 38
if not isFlightBusyOrResidual(hm2,r2)and math.abs(hm2.WalkSpeed-walkSpd)>0.1 then
hm2.WalkSpeed=walkSpd
end
while state.running and state.autoQuest and r2 and r2.Parent and(r2.Position-dest).Magnitude>walkTol and os.clock()-st<0.9 do
hm2:MoveTo(dest)task.wait(0.04)end
if hm2 and r2 and r2.Parent then hm2:MoveTo(r2.Position)end
end
elseif not rushing then
task.wait(0.04)end
end
end
rescueIfUnderground(dest)return arrived
end local _okT=_runTravel()_trackStop=true local _elT=os.clock()-_tStart local _,_,_hrpEnd=getChar()local _endPos=_hrpEnd and _hrpEnd.Position or nil local _distLeft=(_endPos and typeof(dest)=="Vector3")and math.floor((_endPos-dest).Magnitude)or-1 local _stoppedByCaller=(stopCond and stopCond()==true)or not state.running or not state.autoQuest local _loopCount1=state._diag and state._diag.counts and(state._diag.counts.FLIGHT_LOOP or 0)or 0
 local gEnvTr=getgenv and getgenv().__TocEnv local gD=gEnvTr and gEnvTr.diagLog
if not _stoppedByCaller and _pStart and typeof(dest)=="Vector3"and _elT>=3.0 and(_pStart-dest).Magnitude>=25 then local gRL=gEnvTr and gEnvTr.diagRecordRouteLeg
if gRL then pcall(gRL,_pStart,dest,_elT,_pathAcc,_okT,_loopCount1>_loopCount0)end
end
if gD and not _stoppedByCaller and _failReason~="stop_cond"then
if not _okT then
pcall(gD,"MOVE","TRAVEL_FAIL",{pos=_endPos or _pStart,from=_pStart,dest=dest,distLeft=_distLeft,sec=math.floor(_elT*10)/10,reason=_failReason,status=tostring(state.statusText or ""),})elseif _elT>=14.0 then
pcall(gD,"MOVE","TRAVEL_SLOW",{pos=_endPos,from=_pStart,dest=dest,distLeft=_distLeft,sec=math.floor(_elT*10)/10,status=tostring(state.statusText or ""),})end
end
return _okT
end
local function finishDialogue(timeout)local pg=lp:FindFirstChild("PlayerGui")local dlg=pg and pg:FindFirstChild("Dialogue")if not dlg then return false end local t0=os.clock()while not dlg.Enabled and os.clock()-t0<(timeout or 1.5)do
task.wait(0.05)end
if not dlg.Enabled then return false end local cont=dlg:FindFirstChild("DialogueContinueHitbox",true)
 local btn1=dlg:FindFirstChild("Dialogue Button 1",true)local btn1Hit=btn1 and btn1:FindFirstChild("DialogueChoiceHitbox")for _ =1,25 do
if not dlg.Enabled or not state.running then break end
if btn1 and btn1.Visible and btn1Hit then
pcall(function()firesignal(btn1Hit.Activated)end)elseif cont then
pcall(function()firesignal(cont.Activated)end)end
task.wait(0.05)end
return true
end
E.finishDialogue,E.travelTo,E.tryShrineFastTravel=finishDialogue,travelTo,tryShrineFastTravel

end)()
-- ===== part 5: toc_part5.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ProximityPromptService,ReplicatedStorage=game:GetService("ProximityPromptService"),game:GetService("ReplicatedStorage")
local CAVE_ENTRANCE_POS,R,RARITY_RANK,Remotes,SHRINE_FALLBACK_POS,buildNavExcludes,diagLog,ensureFlight,getChar,getDangerMobs=E.CAVE_ENTRANCE_POS,E.R,E.RARITY_RANK,E.Remotes,E.SHRINE_FALLBACK_POS,E.buildNavExcludes,E.diagLog,E.ensureFlight,E.getChar,E.getDangerMobs
local getPromptPos,invokeShrineActionAt,isCavePos,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough,isTravelScreenLoading,isYellowSpringsPos=E.getPromptPos,E.invokeShrineActionAt,E.isCavePos,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough,E.isTravelScreenLoading,E.isYellowSpringsPos
local leaveStation,lp,pickClearApproachPos,safeInvoke,safeRequestStreamAround,sphereCollidable,state,touchLoopBeat,travelTo,tryShrineFastTravel=E.leaveStation,E.lp,E.pickClearApproachPos,E.safeInvoke,E.safeRequestStreamAround,E.sphereCollidable,E.state,E.touchLoopBeat,E.travelTo,E.tryShrineFastTravel
local trySmartRespawnReturn,tryVoidTearFastTravel=E.trySmartRespawnReturn,E.tryVoidTearFastTravel
local function triggerPrompt(prompt,offset,fastRush,verifyFn)if not prompt or not prompt.Parent then return false end local pPos=prompt.Parent:IsA("BasePart")and prompt.Parent.Position
or(prompt.Parent:IsA("Attachment")and prompt.Parent.WorldPosition)or(prompt.Parent:IsA("Model")and prompt.Parent:GetPivot().Position)if not pPos then return false end local function logPF(reason,distV)diagLog("MOVE","PROMPT_FAIL",{action=tostring(prompt.ActionText or prompt.Name or ""):sub(1,28),obj=tostring(prompt.Parent and prompt.Parent.Name or ""):sub(1,28),dist=math.floor((distV or 999)*10)/10,hold=tonumber(prompt.HoldDuration)or 0,ok=false,
reason=reason,})end local wallExP,groundExP=buildNavExcludes()local prefDir=nil
if prompt.Parent:IsA("BasePart")then
prefDir=prompt.Parent.CFrame.LookVector
elseif prompt.Parent.Parent then local parRoot=prompt.Parent.Parent:FindFirstChild("HumanoidRootPart")if parRoot and parRoot:IsA("BasePart")then
prefDir=parRoot.CFrame.LookVector
end
end local dest
if offset==nil then
dest=pickClearApproachPos(pPos,3.5,wallExP,groundExP,prefDir)else local offFlat=Vector3.new(offset.X,0,offset.Z)if offFlat.Magnitude>0.5 and sphereCollidable(pPos+Vector3.new(0,1.8,0),offFlat,0.9,wallExP)then
dest=pickClearApproachPos(pPos,math.max(2.8,offFlat.Magnitude),wallExP,groundExP,prefDir)else
dest=pPos+offset
end
end local actLim=math.min((tonumber(prompt.MaxActivationDistance)or 10)-0.6,11.2)local _,hum0,hrp=getChar()if not hrp then return false end
if(hrp.Position-pPos).Magnitude<=actLim+6 and isFlightBusyOrResidual(hum0,hrp)then
ensureFlight(false)_,hum0,hrp=getChar()if not hrp then return false end
end
if(hrp.Position-pPos).Magnitude>actLim then local promptStop=nil
if fastRush then
promptStop=function()if not prompt or not prompt.Parent or not prompt.Enabled then return true end local _,_,rNow=getChar()return rNow~=nil and(rNow.Position-pPos).Magnitude<=actLim
end
end
if not travelTo(dest,promptStop)then
_,_,hrp=getChar()local dFail=hrp and(hrp.Position-pPos).Magnitude or 999
if not hrp or dFail>math.min((tonumber(prompt.MaxActivationDistance)or 10)-0.3,11.5)then
logPF("travel_fail",dFail)return false
end
end
end local _,hum1,hrp1=getChar()hrp=hrp1
if not hrp then return false end
if isFlightBusyOrResidual(hum1,hrp)then
ensureFlight(false)_,hum1,hrp=getChar()if not hrp then return false end
end local maxTriggerRange=math.min((tonumber(prompt.MaxActivationDistance)or 10)-0.3,11.5)if(hrp.Position-pPos).Magnitude>maxTriggerRange then
if hum1 and hum1.Parent then local walkT=os.clock()while state.running and hrp and hrp.Parent and hum1 and hum1.Parent
and(hrp.Position-pPos).Magnitude>actLim and os.clock()-walkT<1.4 do
hum1:MoveTo(dest)task.wait(0.05)end
if hrp and hrp.Parent and hum1 and hum1.Parent then hum1:MoveTo(hrp.Position)end
end
if not hrp or(hrp.Position-pPos).Magnitude>maxTriggerRange then
travelTo(dest,nil)_,hum1,hrp=getChar()if not hrp then return false end
if isFlightBusyOrResidual(hum1,hrp)then ensureFlight(false)end
_,hum1,hrp=getChar()if not hrp or(hrp.Position-pPos).Magnitude>maxTriggerRange then
logPF("out_of_range",hrp and(hrp.Position-pPos).Magnitude or 999)return false
end
end
end
if isFlyingNow()then
logPF("still_flying",hrp and(hrp.Position-pPos).Magnitude or 999)return false
end
if fastRush and hum1 and hum1.Parent and hrp and hrp.Parent then local landT=os.clock()while state.running and hum1.Parent and hum1.FloorMaterial==Enum.Material.Air and os.clock()-landT<0.25 do
task.wait(0.03)end local closeDist=(prompt.RequiresLineOfSight==false)and math.min(actLim,10.5)or math.min(actLim,6.2)if(hrp.Position-pPos).Magnitude>closeDist then local stepT=os.clock()while state.running and hrp.Parent and hum1.Parent and(hrp.Position-pPos).Magnitude>closeDist and os.clock()-stepT<0.45 do
hum1:MoveTo(pPos)task.wait(0.04)end
if hrp.Parent and hum1.Parent then hum1:MoveTo(hrp.Position)end
end
end local shown=false local c=ProximityPromptService.PromptShown:Connect(function(p)if p==prompt then shown=true end
end)if not fastRush then
if Vector3.new(pPos.X-hrp.Position.X,0,pPos.Z-hrp.Position.Z).Magnitude>0.2 then
workspace.CurrentCamera.CFrame=CFrame.lookAt(hrp.Position+Vector3.new(0,3,-5),pPos)end local t=os.clock()while not(shown or prompt.Enabled==false)and os.clock()-t<0.7 do
task.wait(0.05)end
end
if not prompt.Enabled then
c:Disconnect()logPF("disabled",hrp and(hrp.Position-pPos).Magnitude or 999)return false
end local prevStation=lp:GetAttribute("CurrentTrainingStation")local prevType=lp:GetAttribute("TrainingType")local prevShrineOpen=lp:GetAttribute("ShrinePanelOpen")local pg=lp:FindFirstChild("PlayerGui")local dlg=pg and pg:FindFirstChild("Dialogue")local holdDur=tonumber(prompt.HoldDuration)or 0 local isDigPrompt=(prompt.Name=="Dig"or tostring(prompt.ActionText):lower()=="dig")local function isNowTriggered()
if verifyFn and verifyFn()then return true end
return(lp:GetAttribute("CurrentTrainingStation")~=prevStation)or(lp:GetAttribute("TrainingType")~=prevType)or(lp:GetAttribute("ShrinePanelOpen")~=prevShrineOpen)or(dlg and dlg.Enabled==true)end
if isDigPrompt and holdDur>0 then local _,hmPre,hrpPre=getChar()if hmPre and hrpPre and(hrpPre.Position-pPos).Magnitude>4.5 then local tWalkD=os.clock()while state.running and hmPre.Parent and hrpPre.Parent and(hrpPre.Position-pPos).Magnitude>4.3 and os.clock()-tWalkD<1.2 do
hmPre:MoveTo(pPos)task.wait(0.05)end
if hmPre.Parent and hrpPre.Parent then hmPre:MoveTo(hrpPre.Position)end
end
if lp:GetAttribute("Skill_QiSense_Active")~=true then
pcall(function()R.RequestSkill:FireServer("QiSense","Toggle")end)task.wait(0.25)end
if fastRush and Vector3.new(pPos.X-hrp.Position.X,0,pPos.Z-hrp.Position.Z).Magnitude>0.2 then
workspace.CurrentCamera.CFrame=CFrame.lookAt(hrp.Position+Vector3.new(0,3,-5),pPos)end local twS=os.clock()while not shown and os.clock()-twS<0.55 and prompt.Enabled and prompt.Parent do
task.wait(0.04)end
if prompt.Enabled and prompt.Parent then local _,hmD,hrpD=getChar()if hmD and hrpD then pcall(function()hmD:MoveTo(hrpD.Position)end)end
state._inPromptHold=true
pcall(function()prompt:InputHoldBegin()end)local hEnd=os.clock()+holdDur+0.55
while os.clock()<hEnd and prompt.Enabled and prompt.Parent and state.running do task.wait(0.06)end
pcall(function()prompt:InputHoldEnd()end)state._inPromptHold=false
end
else
fireproximityprompt(prompt)if holdDur>0 then local tw=os.clock()while not isNowTriggered()and os.clock()-tw<0.45 do
task.wait(0.03)end
if not isNowTriggered()and prompt.Enabled and prompt.Parent then local twS=os.clock()while not shown and os.clock()-twS<0.30 do
task.wait(0.03)end
state._inPromptHold=true
pcall(function()prompt:InputHoldBegin()end)task.wait(holdDur+0.14)pcall(function()prompt:InputHoldEnd()end)state._inPromptHold=false
end
end
end
c:Disconnect()if verifyFn then local vt=os.clock()while not verifyFn()and os.clock()-vt<0.65 do
task.wait(0.04)end local vOk=verifyFn()==true
if not vOk then logPF("verify_fail",hrp and(hrp.Position-pPos).Magnitude or 999)end
return vOk
end
return true
end
do local e=getgenv and getgenv().__TocEnv
if not e and getgenv then
e={}getgenv().__TocEnv=e
end
if e then
e.travelTo=travelTo
e.triggerPrompt=triggerPrompt
end
end
local CAVE_GROTTO_EXIT_POS=Vector3.new(-24088.5,607.8,-1.6)
local CAVE_ABYSS_EXIT_POS=Vector3.new(-24455.3,518.1,51.5)
local function isDeepAbyssCavePos(p)return p~=nil and isCavePos(p)and((p.X<=-24040 and p.Z>=35)or(p.Z>=640 and p.X<=-23850))end
local function findCaveArchPrompt(wantExit)if not wantExit then local props=workspace:FindFirstChild("Map")and workspace.Map:FindFirstChild("Props")local arch=props and props:FindFirstChild("Other")and props.Other:FindFirstChild("CaveArch")local pr=arch and arch:FindFirstChildWhichIsA("ProximityPrompt",true)if pr then return pr end
else local _,_,hrp=getChar()local p=hrp and hrp.Position local preferAbyss=isDeepAbyssCavePos(p)local cave=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("Cave")local arches=cave and cave:FindFirstChild("Arches")local grottoArch=arches and arches:FindFirstChild("GrottoArch")local abyssArch=arches and arches:FindFirstChild("AbyssArch")local gPr=grottoArch and grottoArch:FindFirstChildWhichIsA("ProximityPrompt",true)
 local aPr=abyssArch and abyssArch:FindFirstChildWhichIsA("ProximityPrompt",true)if preferAbyss then
if aPr then return aPr end
if cave and p and(p-CAVE_ABYSS_EXIT_POS).Magnitude<=120 then local bestAbyssPr,bestAbyssD=nil,120
for _,d in ipairs(cave:GetDescendants())do
if d:IsA("ProximityPrompt")then local dp=getPromptPos(d)local dd=dp and(dp-CAVE_ABYSS_EXIT_POS).Magnitude or math.huge
if dd<bestAbyssD then local act=tostring(d.ActionText):lower()if act:find("exit")or act:find("leave")or d.Name=="CavePrompt"then
bestAbyssD=dd
bestAbyssPr=d
end
end
end
end
if bestAbyssPr then return bestAbyssPr end
end
return nil
end
if gPr then return gPr end
if aPr and p and getPromptPos(aPr)and(getPromptPos(aPr)-p).Magnitude<=120 then return aPr end
if cave then
for _,d in ipairs(cave:GetDescendants())do
if d:IsA("ProximityPrompt")then local act=tostring(d.ActionText):lower()if act:find("exit")or act:find("leave")or d.Name=="CavePrompt"then
return d
end
end
end
end
end
for _,d in ipairs(workspace:GetDescendants())do
if d:IsA("ProximityPrompt")then local act=tostring(d.ActionText):lower()local obj=tostring(d.ObjectText):lower()if wantExit then
if(act:find("exit")or act:find("leave"))and(obj:find("grotto")or obj:find("cave")or d:GetFullName():find("Cave"))then
return d
end
elseif act:find("enter")and obj:find("grotto")then
return d
end
end
end
return nil
end
local ensureCaveState
local function logPortalTransit(portal,dir,method,ok,t0,retries,reason)diagLog("MOVE","PORTAL_TRANSIT",{portal=portal,dir=dir,method=method,ok=ok==true,sec=math.floor((os.clock()-t0)*100)/100,retries=retries or 0,reason=reason or(ok and "ok"or "timeout"),})end
local function ensureYellowSpringsState(wantInYS,stopCond)if lp:GetAttribute("InFallenRift")==true then return false end local _,_,hrp0=getChar()if not hrp0 then return false end local curYS=isYellowSpringsPos(hrp0.Position)if curYS==wantInYS then
 local tW=os.clock()while state.running and os.clock()-tW<15 and(not ProximityPromptService.Enabled or isTravelScreenLoading())do
touchLoopBeat();task.wait(0.12)end local _,_,hW=getChar()if hW and isYellowSpringsPos(hW.Position)==wantInYS then return true end
end local pT0=os.clock()local w1=workspace:FindFirstChild("World1")if wantInYS then local ysTarget=SHRINE_FALLBACK_POS.YellowSprings
if not isInCaveNow()then
if lp:GetAttribute("InCombat")==true or lp:GetAttribute("DangerKind")~=nil then local cWaitEnd=os.clock()+4.5
while state.running and os.clock()<cWaitEnd
and(lp:GetAttribute("InCombat")==true or lp:GetAttribute("DangerKind")~=nil)do
if stopCond and stopCond()then break end local nearSupW=false local _,_,hChkW=getChar()if hChkW then
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-hChkW.Position).Magnitude<=120 then nearSupW=true;break end
end
end
if nearSupW then break end
task.wait(0.2)end
end
if tryVoidTearFastTravel(ysTarget,stopCond)then local _,_,hW=getChar()if hW and isYellowSpringsPos(hW.Position)then logPortalTransit("YellowSprings","enter","VoidTear",true,pT0,0,"ok");return true end
elseif tryShrineFastTravel(ysTarget,stopCond)then local _,_,hW=getChar()if hW and isYellowSpringsPos(hW.Position)then logPortalTransit("YellowSprings","enter","Shrine",true,pT0,0,"ok");return true end
elseif trySmartRespawnReturn(ysTarget,stopCond)then
tryShrineFastTravel(ysTarget,stopCond)local _,_,hW=getChar()if hW and isYellowSpringsPos(hW.Position)then logPortalTransit("YellowSprings","enter","RespawnShrine",true,pT0,0,"ok");return true end
end
if not isInCaveNow()and ensureCaveState then
if not ensureCaveState(true,stopCond)then logPortalTransit("YellowSprings","enter","CavePrereq",false,pT0,0,"cave_enter_fail");return false end
end
end local _,_,hChkYS=getChar()if hChkYS and isYellowSpringsPos(hChkYS.Position)then return true end local sa=w1 and w1:FindFirstChild("Cave")and w1.Cave:FindFirstChild("Arches")and w1.Cave.Arches:FindFirstChild("SpringsArch")
 local pr=sa and sa:FindFirstChildWhichIsA("ProximityPrompt",true)local pPos=getPromptPos(pr)or Vector3.new(-24496.3,518.0,387.0)state.statusText="Heading to Yellow Springs Arch..."state._portalDangerBypass=true local function nearSpringsArch()local _,_,hA=getChar()if not hA then return false end local saL=w1 and w1:FindFirstChild("Cave")and w1.Cave:FindFirstChild("Arches")and w1.Cave.Arches:FindFirstChild("SpringsArch")
 local prL=saL and saL:FindFirstChildWhichIsA("ProximityPrompt",true)local lpPos=getPromptPos(prL)or pPos
return(hA.Position-lpPos).Magnitude<=9.5
end local function saStop()return(stopCond and stopCond())or nearSpringsArch()end local okArch=nearSpringsArch()or travelTo(pPos+Vector3.new(0,1.5,0),saStop,true)if not okArch and not(stopCond and stopCond())and nearSpringsArch()then okArch=true end local saTries=0
if okArch then local function inYSNow()local _,_,rChk=getChar()return rChk~=nil and isYellowSpringsPos(rChk.Position)end local function inYSOrCrossing()return inYSNow()or isTravelScreenLoading()or not ProximityPromptService.Enabled
end
for _tryA =1,3 do
if inYSNow()or not state.running or not state.autoQuest then break end
sa=w1 and w1:FindFirstChild("Cave")and w1.Cave:FindFirstChild("Arches")and w1.Cave.Arches:FindFirstChild("SpringsArch")pr=sa and sa:FindFirstChildWhichIsA("ProximityPrompt",true)if not pr then break end
saTries=_tryA
if triggerPrompt(pr,Vector3.new(0,1.5,0),true,inYSOrCrossing)then
state._portalDangerBypass=nil
state.statusText="Descending to Yellow Springs..."local t0=os.clock()while state.running and state.autoQuest and os.clock()-t0<(isTravelScreenLoading()and 25 or 6.5)do
touchLoopBeat()local _,_,hrpN=getChar()if hrpN and not hrpN.Anchored and ProximityPromptService.Enabled and not isTravelScreenLoading()and isYellowSpringsPos(hrpN.Position)then
task.wait(0.08)logPortalTransit("YellowSprings","enter","SpringsArch",true,pT0,saTries-1,"ok")return true
end
task.wait(0.12)end
else
task.wait(0.25)end
end
end
state._portalDangerBypass=nil local _,_,hrpF=getChar()local okF=hrpF~=nil and isYellowSpringsPos(hrpF.Position)logPortalTransit("YellowSprings","enter","SpringsArch",okF,pT0,math.max(0,saTries-1),okF and "ok"or(not okArch and "travel_fail"or(pr and "fade_timeout"or "no_prompt")))return okF
else local sg=w1 and w1:FindFirstChild("YellowSprings")and w1.YellowSprings:FindFirstChild("SpringsGate")local pr=sg and sg:FindFirstChildWhichIsA("ProximityPrompt",true)local pPos=getPromptPos(pr)or Vector3.new(-25500.0,525.8,420.4)state.statusText="Heading to Yellow Springs Exit..."state._portalDangerBypass=true local function nearSpringsGate()local _,_,hG=getChar()if not hG then return false end
 local sgL=w1 and w1:FindFirstChild("YellowSprings")and w1.YellowSprings:FindFirstChild("SpringsGate")local prL=sgL and sgL:FindFirstChildWhichIsA("ProximityPrompt",true)local lpPos=getPromptPos(prL)or pPos
return(hG.Position-lpPos).Magnitude<=9.5
end local function sgStop()return(stopCond and stopCond())or nearSpringsGate()end local okGate=nearSpringsGate()or travelTo(pPos+Vector3.new(0,1.5,6.5),sgStop,true,true)if not okGate and not(stopCond and stopCond())and nearSpringsGate()then okGate=true end local tries=0
if okGate then local function leftYSNow()local _,_,rChk=getChar()return rChk~=nil and not isYellowSpringsPos(rChk.Position)end local function leftYSOrCrossing()return leftYSNow()or isTravelScreenLoading()or not ProximityPromptService.Enabled
end
for _tryG =1,3 do
if leftYSNow()or not state.running or not state.autoQuest then break end
sg=w1 and w1:FindFirstChild("YellowSprings")and w1.YellowSprings:FindFirstChild("SpringsGate")pr=sg and sg:FindFirstChildWhichIsA("ProximityPrompt",true)if not pr then break end
tries=_tryG
if triggerPrompt(pr,Vector3.new(0,1.5,4.5),true,leftYSOrCrossing)then
state._portalDangerBypass=nil
state.statusText="Returning to Nine Bends Grotto..."local t0=os.clock()while state.running and state.autoQuest and os.clock()-t0<(isTravelScreenLoading()and 25 or 6.5)do
touchLoopBeat()local _,_,hrpN=getChar()if hrpN and not hrpN.Anchored and ProximityPromptService.Enabled and not isTravelScreenLoading()and not isYellowSpringsPos(hrpN.Position)then
task.wait(0.08)logPortalTransit("YellowSprings","exit","SpringsGate",true,pT0,tries-1,"ok")return true
end
task.wait(0.12)end
else
task.wait(0.25)end
end
end
state._portalDangerBypass=nil local _,_,hrpF=getChar()local okF=hrpF~=nil and not isYellowSpringsPos(hrpF.Position)logPortalTransit("YellowSprings","exit","SpringsGate",okF,pT0,math.max(0,tries-1),okF and "ok"or(okGate and "gate_fail"or "travel_fail"))return okF
end
end
ensureCaveState=function(wantInCave,stopCond)if lp:GetAttribute("InFallenRift")==true then return false end local _,_,hrpChk=getChar()
 local startedInYS=(hrpChk~=nil and isYellowSpringsPos(hrpChk.Position))if not startedInYS and isInCaveNow()==wantInCave then local tW=os.clock()while state.running and os.clock()-tW<15 and(not ProximityPromptService.Enabled or isTravelScreenLoading())do
touchLoopBeat();task.wait(0.12)end
if isInCaveNow()==wantInCave then return true end
end local cT0=os.clock()if not wantInCave and startedInYS then local surfGoal=SHRINE_FALLBACK_POS.SectIsle
if tryShrineFastTravel(surfGoal,stopCond)or trySmartRespawnReturn(surfGoal,stopCond)then local _,_,hOut=getChar()if hOut and not isCavePos(hOut.Position)and not isYellowSpringsPos(hOut.Position)then
logPortalTransit("NineBendsGrotto","exit","YSShrineWarp",true,cT0,0,"ok")return true
end
end
state._ysExitShortcutFailAt=os.clock()if not ensureYellowSpringsState(false,stopCond)then return false end
_,_,hrpChk=getChar()end
if not wantInCave and isInCaveNow()and trySmartRespawnReturn(SHRINE_FALLBACK_POS.SectIsle,stopCond)then local _,_,hOut=getChar()if hOut and not isCavePos(hOut.Position)then
logPortalTransit("NineBendsGrotto","exit","Respawn",true,cT0,0,"ok")return true
end
end
if not wantInCave and not startedInYS and state.autoFastTravel and os.clock()-(state._ysExitShortcutFailAt or 0)>45
and hrpChk and isCavePos(hrpChk.Position)and not isYellowSpringsPos(hrpChk.Position)and hrpChk.Position.X<-24420 then
if ensureYellowSpringsState(true,stopCond)then local surfGoal2=SHRINE_FALLBACK_POS.SectIsle
if tryShrineFastTravel(surfGoal2,stopCond)then local _,_,hOut2=getChar()if hOut2 and not isCavePos(hOut2.Position)and not isYellowSpringsPos(hOut2.Position)then
logPortalTransit("NineBendsGrotto","exit","YSShortcut",true,cT0,0,"ok")return true
end
end
state._ysExitShortcutFailAt=os.clock()if not ensureYellowSpringsState(false,stopCond)then return false end
end
end
if isInCaveNow()==wantInCave and ProximityPromptService.Enabled then
return true
end local function caveReady(expected)if isTravelScreenLoading()then return false end local _,_,hrp=getChar()if not hrp or hrp.Anchored or not ProximityPromptService.Enabled then return false end
return isCavePos(hrp.Position)==expected
end
if wantInCave then
state.statusText="Heading to Nine Bends Grotto entrance..."local pr=findCaveArchPrompt(false)local enterPos=getPromptPos(pr)or CAVE_ENTRANCE_POS local _,_,hrpGate=getChar()if hrpGate and((hrpGate.Position-enterPos).Magnitude>22 or hrpGate.Position.Y>enterPos.Y+14)then
travelTo(enterPos+Vector3.new(0,2,22),stopCond,true)ensureFlight(false)end local function nearEnterArch()local _,_,hEn=getChar()if not hEn then return false end local prEn=findCaveArchPrompt(false)
 local ep=getPromptPos(prEn)or enterPos
return(hEn.Position-ep).Magnitude<=9.5
end local function enterStopCond()return(stopCond and stopCond())or nearEnterArch()end local okEn=nearEnterArch()or travelTo(enterPos+Vector3.new(0,1.5,0),enterStopCond,true)if not okEn and not(stopCond and stopCond())and nearEnterArch()then okEn=true end
if not okEn then
logPortalTransit("NineBendsGrotto","enter","CaveArch",false,cT0,0,"travel_fail")return false
end
pr=findCaveArchPrompt(false)if pr and triggerPrompt(pr,Vector3.new(0,1.5,0))then
state.statusText="Entering Nine Bends Grotto..."local t0=os.clock()while state.running and state.autoQuest and os.clock()-t0<25 do
if caveReady(true)then
task.wait(0.08)logPortalTransit("NineBendsGrotto","enter","CaveArch",true,cT0,0,"ok")return true
end
task.wait(0.10)end
end local okC=caveReady(true)logPortalTransit("NineBendsGrotto","enter","CaveArch",okC,cT0,0,okC and "ok"or(pr and "fade_timeout"or "no_prompt"))return okC
else
state.statusText="Exiting Nine Bends Grotto..."local _,_,hrpEx=getChar()local preferAbyss=isDeepAbyssCavePos(hrpEx and hrpEx.Position)local pr=findCaveArchPrompt(true)local exitPos=getPromptPos(pr)or(preferAbyss and CAVE_ABYSS_EXIT_POS or CAVE_GROTTO_EXIT_POS)state._portalDangerBypass=true local function nearExitArch()local _,_,hE=getChar()if not hE then return false end local prLive=findCaveArchPrompt(true)
 local livePos=getPromptPos(prLive)if livePos and(hE.Position-livePos).Magnitude<=9.5 then return true end
return(hE.Position-exitPos).Magnitude<=9.5
end local function exitStopCond()if stopCond and stopCond()then return true end
return nearExitArch()end local okEx=nearExitArch()or travelTo(exitPos,exitStopCond,true)if not okEx and not(stopCond and stopCond())and nearExitArch()then okEx=true end local exTries=0
if okEx then
safeRequestStreamAround(exitPos,0.35)local function leftCaveNow()local _,_,rChk=getChar()return rChk~=nil and not isCavePos(rChk.Position)end local function leftCaveOrCrossing()return leftCaveNow()or isTravelScreenLoading()or not ProximityPromptService.Enabled
end
for _tryC =1,2 do
if leftCaveNow()or not state.running or not state.autoQuest then break end
pr=findCaveArchPrompt(true)if not pr then break end
exTries=_tryC
if triggerPrompt(pr,Vector3.new(0,1.5,0),true,leftCaveOrCrossing)then
state._portalDangerBypass=nil
state.statusText="Leaving Nine Bends Grotto..."local t0=os.clock()while state.running and state.autoQuest and os.clock()-t0<(isTravelScreenLoading()and 25 or 8.0)do
if caveReady(false)then
task.wait(0.08)state.statusText="Returned to Surface"logPortalTransit("NineBendsGrotto","exit","CaveArch",true,cT0,exTries-1,"ok")return true
end
task.wait(0.10)end
else
task.wait(0.25)end
end
end
state._portalDangerBypass=nil local okC=caveReady(false)if okC then state.statusText="Returned to Surface"end
logPortalTransit("NineBendsGrotto","exit","CaveArch",okC,cT0,math.max(0,exTries-1),okC and "ok"or(not okEx and "travel_fail"or(pr and "fade_timeout"or "no_prompt")))return okC
end
end
local function autoSaveNearestShrine(refPos,maxDist)if not state.autoSaveShrine or not state.running or not state.autoQuest then return false end
if lp:GetAttribute("SoulProjected")==true or isInCaveNow()or isCavePos(refPos)or isInTrialOrBreakthrough()then return false end
if lp:GetAttribute("ShrinesTaught")~=true or lp:GetAttribute("TrainingType")=="RootAwakening"then return false end local folder=workspace.World1:FindFirstChild("SpawnShrines")if not folder then return false end local _,_,hrp=getChar()if not hrp then return false end local anchor=refPos or hrp.Position
 local bestShrine,bestPrompt,bestPos,bestId,bestDist=nil,nil,nil,nil,maxDist or math.huge
for _,s in ipairs(folder:GetChildren())do local pr=s:FindFirstChild("SetSpawnPrompt",true)or s:FindFirstChildWhichIsA("ProximityPrompt",true)if pr and pr.Enabled and pr.Parent then local pPos=getPromptPos(pr)if pPos then local d=(pPos-anchor).Magnitude
if d<bestDist then
bestDist=d
bestShrine=s
bestPrompt=pr
bestPos=pPos
bestId=s:GetAttribute("ShrineId")or s.Name
end
end
end
end local curSpawn=lp:GetAttribute("SpawnShrine")if not bestShrine or not bestId or curSpawn==bestId or state.savedShrineId==bestId then
return false
end
if bestPos then
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-bestPos).Magnitude<=300 then
return false
end
end
end local prevStatus=state.statusText
state.statusText="Saving spawn @ "..tostring(bestShrine:GetAttribute("ShrineName")or bestShrine.Name)local okSrv=invokeShrineActionAt(bestId,bestPos,bestPrompt,"SetSpawn",nil)local okSave=okSrv or(lp:GetAttribute("SpawnShrine")==bestId)if okSave then
state.savedShrineId=bestId
state.savedShrinePos=bestPos
task.wait(0.2)end
state.statusText=prevStatus
return okSave
end
table.insert(state.conns,lp.CharacterAdded:Connect(function(char)task.spawn(function()local hrp=char:WaitForChild("HumanoidRootPart",8)task.wait(0.4)local srvSpawn=lp:GetAttribute("SpawnShrine")if srvSpawn then
state.savedShrineId=srvSpawn
elseif hrp and state.savedShrinePos and(hrp.Position-state.savedShrinePos).Magnitude>140 then
state.savedShrineId=nil
end
end)end))
local function claimAllRewards()if not state.autoUpgrade or isInTrialOrBreakthrough()then return end
if os.clock()-state.lastRewardCheck<45 then return end
state.lastRewardCheck=os.clock()local ok,rs=safeInvoke(R.GetRewardsState,5.5)if not ok or type(rs)~="table"then return end
if rs.daily and not rs.daily.claimedToday then
safeInvoke(R.ClaimReward,5.5,"Daily",rs.daily.current)task.wait(1.1)end
if rs.playtime and type(rs.playtime.claimed)=="table"then local secs=tonumber(rs.playtime.seconds)or 0 local okCfg,cfg=pcall(function()return require(ReplicatedStorage.Modules.RewardsConfig)end)if okCfg and cfg and cfg.Playtime then
for i,entry in ipairs(cfg.Playtime)do
if not rs.playtime.claimed[i]and secs>=(entry.minutes or 9999)*60 then
safeInvoke(R.ClaimReward,5.5,"Playtime",i)task.wait(1.15)end
end
end
end
end
local function autoOptimizeAptitude()if not state.autoUpgrade or isInTrialOrBreakthrough()then return end local tokens=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("AptitudeAwakeningTokens")and lp.Stats.AptitudeAwakeningTokens.Value or 0
if tokens<=0 then return end local ok,tState=safeInvoke(R.GetTalentState,5.5)if not ok or type(tState)~="table"then return end local curRarity=tState.aptitude and tState.aptitude.rarity or "Common"
 local curRank=RARITY_RANK[curRarity]or 99 local okTim,rollTiming=pcall(function()return require(ReplicatedStorage.Modules.AptitudeRollTiming)end)
 local minRevealTbl=(okTim and type(rollTiming)=="table"and type(rollTiming.MinimumReveal)=="table")and rollTiming.MinimumReveal or nil local function shouldStop(rank,rem)if rank>=4 then return true end
if rank>=3 and rem<10 then return true end
if rank>=2 and rem<=2 then return true end
return false
end
if shouldStop(curRank,tokens)then return end
leaveStation()state.statusText="Rolling Aptitude ("..tokens.." tokens)..."while state.running and state.autoUpgrade and tokens>0 and not shouldStop(curRank,tokens)do
touchLoopBeat()state.lastAptRoll=nil
R.RequestRollAptitude:FireServer()local t=os.clock()while not state.lastAptRoll and os.clock()-t<4.5 do
task.wait(0.05)end local res=state.lastAptRoll
if not res or not res.success or type(res.result)~="table"then
task.wait(1.2)break
end
curRarity=res.result.rarity or curRarity
curRank=RARITY_RANK[curRarity]or 99
tokens=lp.Stats.AptitudeAwakeningTokens.Value
state.statusText=string.format("Rolled %s (%s)!",tostring(res.result.displayName),curRarity)local minRev=minRevealTbl and tonumber(minRevealTbl[curRarity])or nil local waitSec=minRev and(minRev+0.1)or 1.05
task.wait(waitSec)end
end
local function equipBestRoots(context,force)if not state.autoUpgrade then return end local now=os.clock()if not force and state._lastRootsCtx==context and now-(state._lastRootsAt or 0)<45 then
return
end local ok,rState=safeInvoke(R.GetRootState,5.5)if not ok or type(rState)~="table"then return end
state._lastRootsCtx=context
state._lastRootsAt=os.clock()local unlockedSlots=tonumber(rState.unlockedSlots)or 1 local ownedList={}for rootId,owned in pairs(rState.ownedRoots or{})do
if owned then local info=rState.roots and rState.roots[rootId]local qM=info and tonumber(info.qiMultiplier)or 1 local pM=info and tonumber(info.physiqueMultiplier)or 1 local eM=info and tonumber(info.manualExpMultiplier)or 1 local mainScore,supScore
if context=="Physique"then
mainScore=pM*100+qM*15+eM*5
supScore=pM*100+eM*12+qM*5
elseif context=="Qi"then
mainScore=qM*100+pM*15+eM*5
supScore=qM*100+eM*12+pM*5
else
mainScore=(pM+qM)*60+eM*5
supScore=mainScore
end
table.insert(ownedList,{id=rootId,mainScore=mainScore,supScore=supScore})end
end
if #ownedList==0 then return end
table.sort(ownedList,function(a,b)return a.mainScore>b.mainScore end)
 local mainPick=table.remove(ownedList,1)table.sort(ownedList,function(a,b)return a.supScore>b.supScore end)table.insert(ownedList,1,mainPick)
 local equipped=rState.equippedRoots or{}for slot =1,unlockedSlots do local best=ownedList[slot]if best and equipped[tostring(slot)]~=best.id and equipped[slot]~=best.id then
safeInvoke(R.EquipRoot,5.5,best.id,slot)task.wait(0.15)end
end
end
local function autoEquipBestTitle(context,targetMeta)if not state.autoUpgrade or isInTrialOrBreakthrough()then return end local tKey=(type(targetMeta)=="table"and targetMeta.key)or tostring(context)
 local now=os.clock()if state.lastTitleContext==context and state.lastTitleTargetKey==tKey and now-(state.lastTitleCheck or 0)<20 then return end
state.lastTitleCheck=now
state.lastTitleContext=context
state.lastTitleTargetKey=tKey local getR=R.GetTitleState or Remotes:FindFirstChild("GetTitleState")local sbR=R.SetBonusTitle or Remotes:FindFirstChild("SetBonusTitle")local eqR=R.EquipTitle or Remotes:FindFirstChild("EquipTitle")local applyR=sbR or eqR
if not getR or not applyR then return end local ts=state.cachedTitleState
if type(ts)~="table"or type(ts.owned)~="table"or(now-(state.lastTitleFetchAt or 0)>=45)then local ok,fresh=safeInvoke(getR,5.5)if ok and type(fresh)=="table"and type(fresh.owned)=="table"then
state.cachedTitleState=fresh
state.lastTitleFetchAt=os.clock()ts=fresh
elseif type(ts)~="table"or type(ts.owned)~="table"then
return
end
end local okCfg,TitleConfig=pcall(function()return require(ReplicatedStorage.Modules.TitleConfig)end)if not okCfg or type(TitleConfig)~="table"or type(TitleConfig.Titles)~="table"then return end local bestId,bestScore=nil,-1
for id,isOwned in pairs(ts.owned)do
if isOwned then local info=TitleConfig.Titles[id]local b=info and info.bonus local s=0
if type(b)=="table"then local amt=tonumber(b.amount)or 0
if b.kind=="cultivation"then
s=(context=="Combat"or context=="Stones")and(amt*35)or(amt*300)elseif b.kind=="qiGain"then
s=(context=="Qi")and(amt*260)or(amt*60)elseif b.kind=="physiqueGain"then
s=(context=="Physique")and(amt*260)or(amt*60)elseif b.kind=="damage"then
if context=="Combat"then local w
if b.target=="All"then
w=240
elseif type(targetMeta)=="table"then
if b.target=="Bosses"then w=targetMeta.isBoss and 260 or 0
elseif b.target=="Mobs"then w=(not targetMeta.isBoss)and 260 or 0
else w=targetMeta[b.target]and 290 or 0 end
else
w=(b.target=="Mobs"and 160)or(b.target=="Bosses"and 150)or 110
end
s=amt*w
else
s=amt*((b.target=="All")and 40 or 10)end
elseif b.kind=="maxHealth"then
s=(context=="Combat")and(amt*90)or(amt*35)elseif b.kind=="spiritStones"then
s=(context=="Stones")and(amt*350)or(amt*50)end
end
if s>bestScore then
bestScore=s
bestId=id
end
end
end local curActive=sbR and(ts.bonus or ts.equipped)or ts.equipped
if bestId and bestId~=curActive then
if os.clock()-(state.lastTitleRemoteAt or 0)<1.6 then
state.lastTitleCheck=os.clock()-17
return
end
state.lastTitleRemoteAt=os.clock()local eqOk,eqRet=safeInvoke(applyR,5.5,bestId)if eqOk and eqRet then
if sbR then
ts.bonus=bestId
else
ts.equipped=bestId
end
else
state.lastTitleCheck=os.clock()-16
end
end
end
local function autoEquipBestRelics(ctx,force)if(not force and not state.autoRelics)or isInTrialOrBreakthrough()then return false end local rRem=R.RelicRequest or Remotes:FindFirstChild("RelicRequest")if not rRem then return false end
ctx=ctx or "Qi"local now=os.clock()if not force and state._activeRelicCtx==ctx and(now-(state._lastRelicSwapAt or 0))<15 then
return false
end local ownStr=lp:GetAttribute("RelicsOwned")if type(ownStr)~="string"or #ownStr==0 then return false end local rcMod=ReplicatedStorage:FindFirstChild("Modules")and ReplicatedStorage.Modules:FindFirstChild("RelicConfig")
 local okRC,RC=pcall(function()return rcMod and require(rcMod)end)if not okRC or type(RC)~="table"or type(RC.Relics)~="table"then return false end local ownedList={}for id in string.gmatch(ownStr,"[^,%s]+")do
if RC.Relics[id]then table.insert(ownedList,id)end
end
if #ownedList==0 then return false end local function scoreRelic(id)
 local b=RC.Relics[id]and RC.Relics[id].buffs or{}local q=(tonumber(b.qiGain)or 1)-1 local p=(tonumber(b.physiqueGain)or 1)-1 local ins=(tonumber(b.insight)or 1)-1 local dl=(tonumber(b.dropLuck)or 1)-1 local ss=(tonumber(b.spiritStones)or 1)-1
if ctx=="Qi"then return q*200+ins*40+dl*10
elseif ctx=="Physique"or ctx=="Body"then return p*200+ins*40+dl*10
elseif ctx=="Insight"then return ins*600+q*20+p*20+dl*15
elseif ctx=="DropLuck"or ctx=="Combat"then return dl*600+q*20+p*20+ss*15
elseif ctx=="Stones"then return ss*500+dl*100
end
return(q+p)*100+dl*80
end
table.sort(ownedList,function(a,b)return scoreRelic(a)>scoreRelic(b)end)
 local wantSet={}local wantOrder={}for i =1,math.min(2,#ownedList)do
wantSet[ownedList[i]]=true
table.insert(wantOrder,ownedList[i])end local eqStr=tostring(lp:GetAttribute("RelicsEquipped")or "")local curEq={}for id in string.gmatch(eqStr,"[^,%s]+")do
if #id>0 then curEq[id]=true end
end local changed=false
for id in pairs(curEq)do
if not wantSet[id]then local okU,srvU=safeInvoke(rRem,4.5,"Unequip",id)if okU and srvU then changed=true end
task.wait(0.08)end
end
for _,id in ipairs(wantOrder)do
if not curEq[id]then local okE,srvE=safeInvoke(rRem,4.5,"Equip",id)if okE and srvE then changed=true end
task.wait(0.08)end
end
state._activeRelicCtx=ctx
state._lastRelicSwapAt=os.clock()return changed
end
local function autoOptimizeBloodline(context)if not state.autoUpgrade or isInTrialOrBreakthrough()then return end
if os.clock()-(state.lastBloodlineCheck or 0)<22 and context==state.lastBloodlineContext then return end
state.lastBloodlineCheck=os.clock()state.lastBloodlineContext=context local br=R.BloodlineRequest or Remotes:FindFirstChild("BloodlineRequest")if not br then return end local okCfg,BC=pcall(function()return require(ReplicatedStorage.Modules.BloodlineConfig)end)if not okCfg or type(BC)~="table"or type(BC.Bloodlines)~="table"then return end local okP,r1,r2,r3=safeInvoke(br,5.5,"state")if not okP or not r1 then return end
 local bs=(type(r3)=="table"and r3)or(type(r2)=="table"and r2)if type(bs)~="table"or not bs.ready then return end local function scoreBloodline(id,purity)
 local cfg=BC.Bloodlines[id]if not cfg or cfg.adminOnly then return-1 end local frac=math.clamp((tonumber(purity)or 0)/100,0,1)
 local b=cfg.bonuses or{}local qB=((tonumber(b.qi)or 1)-1)*frac local pB=((tonumber(b.physique)or 1)-1)*frac local dB=(tonumber(b.damage)or 0)*frac local rB=(tonumber(b.regen)or 0)*frac local w=context=="Qi"and{120,30,80,40}or(context=="Combat"and{40,70,260,60}or{30,120,90,40})return qB*w[1]+pB*w[2]+dB*w[3]+rB*w[4]end local ess=type(bs.essence)=="table"and bs.essence or{}
 local owned=type(bs.owned)=="table"and bs.owned or{}local cap=math.floor(tonumber(bs.cap)or 30)local candidates={}for id,cfg in pairs(BC.Bloodlines)do
if type(cfg)=="table"and not cfg.adminOnly then local have=owned[id]local curP=have and(tonumber(type(have)=="table"and have.purity or 0)or 0)or 100
table.insert(candidates,{id=id,cfg=cfg,sc=scoreBloodline(id,curP),pot=scoreBloodline(id,100)})end
end
table.sort(candidates,function(a,b)return a.pot>b.pot end)
 local needAwaken,needSwitch,needPurify,needExtraPurify=false,false,false,false local bestOwnedId,bestOwnedScore=nil,-1
for _,item in ipairs(candidates)do local id,cfg=item.id,item.cfg local have=owned[id]local eAmt=math.floor(tonumber(ess[id])or 0)if not have and cfg.awakenCost and eAmt>=cfg.awakenCost then
needAwaken=true
end
if have then
if item.sc>bestOwnedScore then
bestOwnedScore=item.sc
bestOwnedId=id
end local curP=math.floor(tonumber(type(have)=="table"and have.purity or 0)or 0)local pCost=tonumber(cfg.essencePerPurity)or 1
if curP<cap and curP<100 and eAmt>=pCost*12 then
needExtraPurify=true
end
end
end local actInfo=bs.active and owned[bs.active]local actScore=actInfo and scoreBloodline(bs.active,tonumber(type(actInfo)=="table"and actInfo.purity or 0)or 0)or-1
if state.autoEvolveBloodlines and context=="Combat"and(tonumber(bs.switchCooldown)or 0)<=0
and state._pathSnap and type(state._pathSnap.evo)=="table"and type(state._pathSnap.evo.lines)=="table"then
for eid,ln in pairs(state._pathSnap.evo.lines)do
if type(ln)=="table"and ln.owned and not ln.evolved
and(tonumber(ln.purity)or 0)>=60 and(tonumber(ln.essence)or 0)>=(tonumber(ln.cost)or 9999)and(tonumber(ln.hunts)or 0)<150 and owned[eid]then
bestOwnedId=eid
bestOwnedScore=math.max(bestOwnedScore,actScore*1.1)break
end
end
end
if bestOwnedId and bs.active~=bestOwnedId and bestOwnedScore>actScore*1.01 and(tonumber(bs.switchCooldown)or 0)<=0 then
needSwitch=true
end local purifyTarget=bestOwnedId or bs.active
if purifyTarget and owned[purifyTarget]then local cfg=BC.Bloodlines[purifyTarget]local info=owned[purifyTarget]local curPur=math.floor(tonumber(type(info)=="table"and info.purity or 0)or 0)local perP=cfg and tonumber(cfg.essencePerPurity)or 1 local eAmt=math.floor(tonumber(ess[purifyTarget])or 0)local _,_,cHrp=getChar()local bloodAltar=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("BloodlineAltar")
 local nearAltar=cHrp and bloodAltar and(cHrp.Position-bloodAltar:GetPivot().Position).Magnitude<=140
if curPur<cap and curPur<100 and eAmt>=perP*((isInCaveNow()and nearAltar)and 6 or 10)then
needPurify=true
end
end
if not needAwaken and not needSwitch and not needPurify and not(isInCaveNow()and needExtraPurify)then return end local altar=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("BloodlineAltar")if not altar then return end local altarPos=altar:GetPivot().Position
if not isInCaveNow()then
if not needAwaken and not needPurify then return end
if not ensureCaveState(true)then return end
end local _,_,hrp=getChar()if not hrp then return end
if(hrp.Position-altarPos).Magnitude>14 then
if isInCaveNow()and(hrp.Position-altarPos).Magnitude>140 and not needAwaken and not needSwitch and not needPurify and not needExtraPurify then
return
end
state.statusText="Visiting Bloodline Altar..."if not travelTo(altarPos+Vector3.new(0,1.5,-4))then return end
end
for _,item in ipairs(candidates)do local id,cfg=item.id,item.cfg local have=owned[id]local eAmt=math.floor(tonumber(ess[id])or 0)if not have and cfg.awakenCost and eAmt>=cfg.awakenCost then local aOk,aRes=safeInvoke(br,5.5,"awaken",id)if aOk and aRes then
state.statusText="Awakened Bloodline: "..tostring(cfg.displayName or id)task.wait(0.3)local p2,s2,t2,u2=safeInvoke(br,5.5,"state")local ns=p2 and s2 and((type(u2)=="table"and u2)or(type(t2)=="table"and t2))if type(ns)=="table"then
bs=ns
owned=type(bs.owned)=="table"and bs.owned or{}ess=type(bs.essence)=="table"and bs.essence or{}end
end
end
end
bestOwnedId,bestOwnedScore=nil,-1
for _,item in ipairs(candidates)do local have=owned[item.id]if have then local scNow=scoreBloodline(item.id,tonumber(type(have)=="table"and have.purity or 0)or 0)if scNow>bestOwnedScore then
bestOwnedScore=scNow
bestOwnedId=item.id
end
end
end
if bestOwnedId and bs.active~=bestOwnedId and(tonumber(bs.switchCooldown)or 0)<=0 then
safeInvoke(br,5.5,"setActive",bestOwnedId)task.wait(0.25)end local function absorbForId(targetId,maxLoops)local cfg,info=BC.Bloodlines[targetId],owned[targetId]if not cfg or not info then return end local curPur=math.floor(tonumber(type(info)=="table"and info.purity or 0)or 0)
 local perP=tonumber(cfg.essencePerPurity)or 1 local eAmt=math.floor(tonumber(ess[targetId])or 0)local loops=0
while curPur<cap and curPur<100 and eAmt>=perP and loops<(maxLoops or 20)do
loops+=1 local rOk,rRet=safeInvoke(br,5.5,"absorb",targetId)if not rOk or not rRet then break end
eAmt-=perP
curPur+=1
task.wait(0.12)end
end local refineTarget=bestOwnedId or bs.active
if refineTarget and owned[refineTarget]then
absorbForId(refineTarget,25)end
for _,item in ipairs(candidates)do
if item.id~=refineTarget and owned[item.id]then
absorbForId(item.id,15)end
end
end
local function autoOptimizeRoots(forceVisit,context)if not state.autoUpgrade or isInTrialOrBreakthrough()then return end
if lp:GetAttribute("TrainingType")=="RootAwakening"then return end local tokens=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("RootAwakeningTokens")and lp.Stats.RootAwakeningTokens.Value or 0
 local essence=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("RootEssence")and lp.Stats.RootEssence.Value or 0
if tokens<=0 and essence<10 then
equipBestRoots(context)return
end local useAnywhere=state.rootAnywhereUnlocked local infoR=R.RootAltarInfo or Remotes:FindFirstChild("RootAltarInfo")if useAnywhere==nil or(not useAnywhere and os.clock()-(state.rootAnywhereCheckedAt or 0)>=60)then
state.rootAnywhereCheckedAt=os.clock()if infoR then local okI,rInfo=safeInvoke(infoR,5.5,"Anywhere")if okI and type(rInfo)=="table"and rInfo.unlocked==true then
useAnywhere=true
state.rootAnywhereUnlocked=true
else
useAnywhere=false
state.rootAnywhereUnlocked=false
end
end
end local altarPart=not useAnywhere and(workspace:FindFirstChild("Altar")and workspace.Altar:FindFirstChild("AltarStation")and workspace.Altar.AltarStation:FindFirstChild("Interaction"))or nil local targetArg=useAnywhere and "Anywhere"or altarPart
if not targetArg then
equipBestRoots(context)return
end
if not useAnywhere and not forceVisit and tokens<2 and essence<20 then
equipBestRoots(context)return
end local prevStatus=state.statusText
state.statusText=useAnywhere and "Awakening Spiritual Roots (Anywhere)..."or "Awakening Spiritual Roots..."local fails=0 local batchRolls=0
while state.running and state.autoUpgrade and not isInTrialOrBreakthrough()and batchRolls<45 do
touchLoopBeat()local tok=lp.Stats.RootAwakeningTokens.Value local ess=lp.Stats.RootEssence.Value local mode=(tok>0 and "Token")or(ess>=10 and "Essence")or nil
if not mode then break end local ok,succ,resTbl=safeInvoke(R.RootAltarAwaken,5.5,targetArg,mode)if ok and succ then
fails=0
batchRolls=batchRolls+1
if useAnywhere then local pace=type(resTbl)=="table"and tonumber(resTbl.pace)or 1.25
task.wait(math.clamp(pace+0.1,0.25,3.0))else local wtR=os.clock()while lp:GetAttribute("TrainingType")=="RootAwakening"and os.clock()-wtR<4.5 do
touchLoopBeat()task.wait(0.2)end
task.wait(1.0)end
else
fails=fails+1
if fails>=3 then break end
task.wait(1.4)end
end
if not useAnywhere then
pcall(function()R.RootAltarLeave:FireServer()end)local wt=os.clock()while lp:GetAttribute("TrainingType")=="RootAwakening"and os.clock()-wt<4 do
touchLoopBeat()task.wait(0.15)end
task.wait(0.3)end
state.statusText=prevStatus
equipBestRoots(context,batchRolls>0)end
local function maybeMeasureStele()if not state.autoUpgrade or isInCaveNow()or isInTrialOrBreakthrough()then return end
if os.clock()-(state.lastSteleAttempt or 0)<90 then return end local okCfg,SC=pcall(function()return require(ReplicatedStorage.Modules.SteleConfig)end)
 local stats=lp:FindFirstChild("Stats")local qVal=stats and stats:FindFirstChild("Qi")and tonumber(stats.Qi.Value)or 0 local pVal=stats and stats:FindFirstChild("Physique")and tonumber(stats.Physique.Value)or 0 local bestStat=math.max(qVal,pVal)local qualTier,ownedTier=0,0
if okCfg and type(SC)=="table"and type(SC.Tiers)=="table"then
for _,tier in pairs(SC.Tiers)do local idx=tonumber(tier.index)or 0
if bestStat>=(tonumber(tier.min)or math.huge)and idx>qualTier then
qualTier=idx
end
end local getR=R.GetTitleState or Remotes:FindFirstChild("GetTitleState")if getR then local okT,ts=safeInvoke(getR,5.5)if okT and type(ts)=="table"and type(ts.owned)=="table"then
for _,tier in pairs(SC.Tiers)do local idx=tonumber(tier.index)or 0
if tier.id and ts.owned[tier.id]and idx>ownedTier then
ownedTier=idx
end
end
if ts.owned.SteleBreaker then
state.lastSteleAttempt=os.clock()+3600
return
end
end
end
end
if qualTier<2 or qualTier<=ownedTier then
state.lastSteleAttempt=os.clock()return
end
state.lastSteleAttempt=os.clock()state.statusText="Testing Heaven-Measuring Stele..."leaveStation()local gEnv=getgenv and getgenv().__TocEnv local function stopFly()if gEnv and gEnv.isFlyingNow and gEnv.isFlyingNow()and gEnv.ensureFlight then gEnv.ensureFlight(false)end end local function getPr()return workspace:FindFirstChild("TitleTest")and workspace.TitleTest:FindFirstChild("StelePrompt",true)end
stopFly()local stPr=getPr()local stelePos=(stPr and stPr.Parent and(stPr.Parent:IsA("BasePart")and stPr.Parent.Position or stPr.Parent:GetPivot().Position))or Vector3.new(1003.4,79.5,70.6)if gEnv and gEnv.evadeLethalBossIfNeeded and gEnv.evadeLethalBossIfNeeded(nil,{dest=stelePos})then
state.lastSteleAttempt=os.clock()-75
return
end
if not stPr then travelTo(stelePos+Vector3.new(0,2,5));stPr=getPr()end
if stPr and stPr.Enabled and stPr.Parent then local steleEv,armed,gotResult=R.SteleEvent or Remotes:FindFirstChild("SteleEvent"),false,false local scConn=steleEv and steleEv.OnClientEvent:Connect(function(kind,a1,a2)if kind=="Armed"and(a2==lp or a1==lp or tostring(a1)=="TitleTest")then armed=true
elseif kind=="Result"or kind=="Cancelled"or kind=="Denied"then gotResult=true end
end)if triggerPrompt(stPr,Vector3.new(0,1.5,5))then
autoEquipBestTitle("Combat")if gEnv and gEnv.equipBestManual then pcall(gEnv.equipBestManual,"Combat")end local w=os.clock()while not armed and not gotResult and os.clock()-w<2.2 and state.running do task.wait(0.08)end
if armed or lp:GetAttribute("SteleVerdictActive")==true then
stopFly()local _,_,hrp=getChar()if hrp then
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.CFrame=CFrame.lookAt(Vector3.new(stelePos.X,stelePos.Y,stelePos.Z+4.5),stelePos)end
if not isInSectBaseNow()and lp:GetAttribute("Skill_QiStrengthening_Active")~=true and os.clock()>=(state._actionBusyUntil or 0)and os.clock()>=((state._skillCdUntil and state._skillCdUntil["QiStrengthening"])or 0)then
state._actionBusyUntil=math.max(state._actionBusyUntil or 0,os.clock()+0.35)pcall(function()R.RequestSkill:FireServer("QiStrengthening","ToggleForm")end)end
if gEnv and gEnv.castSkillFast then
for _,sid in ipairs({"BonePatriarchPalm","RiftSlash","AzureSword","HeavenlyThunder","PineFellingFist","DragonVeinRush"})do
if not gotResult and state.running and gEnv.castSkillFast(sid,stelePos)then task.wait(0.12)end
end
end local h0=os.clock()while not gotResult and os.clock()-h0<5.0 and state.running do
touchLoopBeat()state.comboIdx,state.swingId=(state.comboIdx%4)+1,(state.swingId or 0)+1
pcall(function()R.BasicCombatAttack:FireServer(state.comboIdx,state.swingId)end)task.wait(0.2)end
end local t=os.clock()while not gotResult and(lp:GetAttribute("SteleVerdictActive")==true or os.clock()-t<2.5)and os.clock()-t<6 and state.running do task.wait(0.2)end
autoEquipBestTitle("Combat")end
if scConn then scConn:Disconnect()end
end
end
local function autoUpgradeMeridians()if(not state.autoUpgrade and not state.autoPathLaw and not state._needUndyingGate)or isInTrialOrBreakthrough()then return end local ptsObj=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("MeridianPoints")
 local pts=ptsObj and tonumber(ptsObj.Value)or 0
if pts<=0 then return end local cleansedCnt=0
for _pass =1,24 do
pts=ptsObj and tonumber(ptsObj.Value)or 0
if pts<=0 or not state.running or isInTrialOrBreakthrough()then break end local ok,ms=safeInvoke(R.GetMeridianState,5.5)if not ok or type(ms)~="table"then break end local maxTier=tonumber(ms.meridianTierUnlocked)or 1 local cleansed=ms.cleansedMeridians or{}local awakenedCount=0
for id,info in pairs(ms.meridians or{})do
if not info.vessel and(tonumber(cleansed[id])or 0)>=3 then
awakenedCount=awakenedCount+1
end
end local vesselsUnlocked=(awakenedCount>=12)local best=nil
for id,info in pairs(ms.meridians or{})do
if(not info.vessel)or vesselsUnlocked then local tierCnt=type(info.tierCosts)=="table"and #info.tierCosts or 0 local capTier=info.vessel and tierCnt or math.min(maxTier,tierCnt)local curT=tonumber(cleansed[id])or 0
if curT<capTier then local cost=info.tierCosts and info.tierCosts[curT+1]or 999
if cost<=pts then local bonus=info.tierBonuses and info.tierBonuses[curT+1]local gain=bonus and((bonus.qi or 0)+(bonus.physique or 0))or 0 local prio
if info.vessel then
prio=10000-cost
elseif state._needUndyingGate or maxTier>=3 then
prio=5000-cost*10+(gain/math.max(cost,1))else
prio=gain/math.max(cost,1)end
if not best or prio>best.prio then
best={id=id,cost=cost,prio=prio,name=info.displayName or id}end
end
end
end
end
if not best then break end
R.RequestCleanseMeridian:FireServer(best.id)cleansedCnt+=1
state.statusText="Meridian: "..tostring(best.name)task.wait(0.35)end
if cleansedCnt>0 then
diagLog("PROG","PATH_UPGRADE",{target="Meridian",count=cleansedCnt,ok=true})end
end
local function getManualGradeShare(mState,id)if id and type(mState)=="table"and type(mState.refine)=="table"and type(mState.grades)=="table"then local rInfo=mState.refine[id]if type(rInfo)=="table"and rInfo.grade and type(mState.grades[rInfo.grade])=="table"then
return tonumber(mState.grades[rInfo.grade].share)or 1
end
end
return 1
end
local function scaledManualMult(base,rarity,level,mState,id,info)local b=tonumber(base)or 1
if b<=1 then return 1 end
if type(info)=="table"and info.sectOnly==true and(lp:GetAttribute("SectId")or "")==""then
return 1
end local scales=type(mState.rarityScales)=="table"and mState.rarityScales or{}local rScale=(type(info)=="table"and tonumber(info.levelScale))or tonumber(scales[rarity])or 1.5 local maxLv=tonumber(mState.maxLevel)or 10 local frac=maxLv>1 and math.clamp((level-1)/(maxLv-1),0,1)or 0 local gradeShare=getManualGradeShare(mState,id)return 1+(b-1)*(1+(rScale-1)*frac)*gradeShare
end
local function equipBestManual(statType,force)if not state.autoManuals then return end local now=os.clock()if not force and state._lastManualCtx==statType and now-(state._lastManualAt or 0)<45 then
return
end local ok,mState=safeInvoke(R.GetManualState,5.5)if not ok or type(mState)~="table"or type(mState.ownedManuals)~="table"then return end
state._lastManualCtx=statType
state._lastManualAt=os.clock()local mastery=type(mState.manualMastery)=="table"and mState.manualMastery or{}local maxLv=tonumber(mState.maxLevel)or 10 local inSect=(lp:GetAttribute("SectId")or "")~=""local bestId,bestScore=mState.equippedManual,-1
for id,owned in pairs(mState.ownedManuals)do
if owned then local info=mState.manuals and mState.manuals[id]if info then local mLv=mastery[id]and tonumber(mastery[id].level)or 1 local rar=info.rarity or "Common"local sectInactive=(info.sectOnly==true)and not inSect local pMult=sectInactive and 1 or scaledManualMult(info.basePhysiqueMultiplier or info.physiqueMultiplier,rar,mLv,mState,id,info)
 local qMult=sectInactive and 1 or scaledManualMult(info.baseQiMultiplier or info.qiMultiplier,rar,mLv,mState,id,info)local eMult=sectInactive and 1 or scaledManualMult(info.baseExpMultiplier or info.expMultiplier,rar,mLv,mState,id,info)local gradeShare=getManualGradeShare(mState,id)local dmgBonus=sectInactive and 0 or(math.max(0,(tonumber(info.damageMultiplier)or 1)-1)*gradeShare)if info.meritLevels then
dmgBonus=dmgBonus*(math.clamp(mLv,1,maxLv)/math.max(1,maxLv))end local dmgM=1+dmgBonus local score=1
if statType=="Physique"then
score=pMult*1000+eMult*15+dmgM*5+qMult*2
elseif statType=="Qi"then
score=qMult*1000+eMult*15+dmgM*5+pMult*2
else
score=dmgM*1000+(pMult+qMult)*5+mLv
end
if score>bestScore then
bestScore=score
bestId=id
end
end
end
end
if bestId and bestId~=mState.equippedManual then
R.RequestEquipManual:FireServer(bestId)end
end
local function autoClaimSectFree()if not state.autoSectFree or isInTrialOrBreakthrough()then return end local sid=lp:GetAttribute("SectId")if sid==nil or sid==""or sid==0 then return end local now=os.clock()if now-(state.lastSectCheck or 0)<120 then return end
state.lastSectCheck=now local sectR=R.SectRequest or Remotes:FindFirstChild("SectRequest")if not sectR then return end local ok,res=safeInvoke(sectR,5.5,"view")if not ok or type(res)~="table"or type(res.view)~="table"or res.view.inSect~=true then return end local acts=res.view.activities
if type(acts)~="table"then return end local mList=type(acts.missions)=="table"and type(acts.missions.list)=="table"and acts.missions.list or nil
if mList then
for _,m in ipairs(mList)do
if type(m)=="table"and m.ready==true and m.claimed~=true and m.index then
safeInvoke(sectR,5.5,"claimMission",m.index)task.wait(0.2)end
end
end
if type(acts.manual)=="table"and acts.manual.owned==false then
safeInvoke(sectR,5.5,"studyManual")task.wait(0.2)end
if state.autoSectShop and type(acts.shop)=="table"then local merit=tonumber(res.view.merit or res.view.contribution or acts.shop.merit or acts.shop.contribution)or 0 local buyPriority={PillarOfTheSect=100,FortunePill=90,MysticPill=80,RootTokens=70,AptitudeTokens=65,}local pool={}local needPillarTitle=false
for _,listKey in ipairs({"fixed","items","offers","stock","list"})do
if type(acts.shop[listKey])=="table"then
for _,it in ipairs(acts.shop[listKey])do
if type(it)=="table"and it.id then
if it.id=="PillarOfTheSect"and it.owned~=true and it.soldOut~=true then
needPillarTitle=true
end
if buyPriority[it.id]then
table.insert(pool,it)end
end
end
end
end
table.sort(pool,function(a,b)return(buyPriority[a.id]or 0)>(buyPriority[b.id]or 0)end)
 local gardenReserve=0
if state.autoAlchemyGardenMerit==true then local gSt=state._alchemySnap and state._alchemySnap.garden local gLv=tonumber(gSt and gSt.level)or 0
if gLv<5 then local gMeritNeeds={100,150,300,600,1000}gardenReserve=gMeritNeeds[gLv+1]or 1000
end
end
for _,it in ipairs(pool)do local left=(it.left~=nil)and tonumber(it.left)or((it.stock~=nil)and tonumber(it.stock)or 1)local price=tonumber(it.price)or math.huge local owned=it.owned==true or it.soldOut==true
if needPillarTitle and it.id~="PillarOfTheSect"and(merit-price)<2000 then
elseif gardenReserve>0 and it.id~="PillarOfTheSect"and(merit-price)<gardenReserve then
elseif not owned and left>0 and price<=merit then local bOk,bRes=safeInvoke(sectR,5.5,"shopBuy",it.id)local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if bOk and type(bRes)=="table"and bRes.ok~=false then
merit=math.max(0,merit-price)if it.id=="PillarOfTheSect"then needPillarTitle=false end
state.statusText="Bought Sect Shop: "..tostring(it.name or it.id)if gD then pcall(gD,"ECON","SHOP_BUY",{shop="SectShop",id=tostring(it.id),qty=1,price=price,cur="Merit",status="SectShop: "..tostring(it.name or it.id)})end
task.wait(0.25)elseif gD then
pcall(gD,"ECON","SHOP_FAIL",{shop="SectShop",id=tostring(it.id),qty=1,msg=tostring(type(bRes)=="table"and(bRes.message or bRes.error)or bRes),status="SectShop FAIL: "..tostring(it.id)})end
end
end
end
end
local function autoCombineMapFragments()if not state.autoCombineMaps or isInTrialOrBreakthrough()then return end local now=os.clock()if now-(state.lastMiscCheck or 0)<60 then return end
state.lastMiscCheck=now local miscR=R.MiscRequest or Remotes:FindFirstChild("MiscRequest")if not miscR then return end local ok,res=safeInvoke(miscR,5.5,"state")if not ok or type(res)~="table"or type(res.state)~="table"then return end local ms=res.state
 local need=tonumber(ms.fragmentsPerMap)or 5 local frags=tonumber(ms.fragments)or 0 local loops=0
while frags>=need and loops<5 and state.running do
loops+=1 local okC,cRes=safeInvoke(miscR,5.5,"combine")if okC and type(cRes)=="table"and cRes.ok then
ms=type(cRes.state)=="table"and cRes.state or ms
frags=tonumber(ms.fragments)or(frags-need)else
break
end
task.wait(0.15)end
if type(ms.scriptures)=="table"then
for _,sc in ipairs(ms.scriptures)do
if type(sc)=="table"and sc.id and sc.maxed~=true then local scNeed=tonumber(sc.need)or 999 local scCnt=tonumber(sc.count)or 0
if scCnt>=scNeed then local okSc,scRes=safeInvoke(miscR,5.5,"craft",sc.id)if okSc and type(scRes)=="table"and scRes.ok then
state.statusText="Crafted Mythic Scripture: "..tostring(sc.manualName or sc.id)local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"PROG","SCRIPTURE_CRAFT",{id=tostring(sc.id),ok=true})end
end
task.wait(0.2)end
end
end
end local gEnv=getgenv and getgenv().__TocEnv local allowBuried=(not gEnv or not gEnv.isChestAllowed or gEnv.isChestAllowed("Buried",false))if state.autoChests and allowBuried and not isInCaveNow()and(tonumber(ms.maps)or 0)>0 and ms.hunting~=true then
safeInvoke(miscR,5.5,"useMap")state.lastChestCheck=0
end
end
local function autoRefineMaxedManuals()if not state.autoRefineManuals or isInTrialOrBreakthrough()then return end local now=os.clock()if now-(state.lastRefineCheck or 0)<60 then return end
state.lastRefineCheck=now local refR=R.RequestRefineManual or Remotes:FindFirstChild("RequestRefineManual")if not refR then return end local ok,mState=safeInvoke(R.GetManualState,5.5)if not ok or type(mState)~="table"or type(mState.refine)~="table"or type(mState.ownedManuals)~="table"then return end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and tonumber(lp.Stats.SpiritStones.Value)or 0
 local cands={}for id,rInfo in pairs(mState.refine)do
if mState.ownedManuals[id]and type(rInfo)=="table"and rInfo.ready==true then local cost=tonumber(rInfo.cost)or math.huge
if stones>=cost then local info=mState.manuals and mState.manuals[id]local rarRank=(info and RARITY_RANK[info.rarity])or 0 local maxBase=info and math.max(tonumber(info.baseQiMultiplier)or 1,tonumber(info.basePhysiqueMultiplier)or 1)or 1
table.insert(cands,{id=id,cost=cost,equipped=(id==mState.equippedManual)and 1 or 0,rarRank=rarRank,maxBase=maxBase,})end
end
end
if #cands==0 then return end
table.sort(cands,function(a,b)if a.equipped~=b.equipped then return a.equipped>b.equipped end
if a.rarRank~=b.rarRank then return a.rarRank>b.rarRank end
if a.maxBase~=b.maxBase then return a.maxBase>b.maxBase end
return a.cost<b.cost
end)pcall(function()refR:FireServer(cands[1].id)end)state._lastManualAt=0
task.wait(0.3)end
local BLESSING_SHRINE_FALLBACK=Vector3.new(-1451.04,169.65,476.73)
local function needsHeavensBlessing(statCap)if not state.autoBlessing or not state.running or not state.autoQuest then return false end
if lp:GetAttribute("BlessingMahayana")~=true then return false end
if isInCaveNow()or isInTrialOrBreakthrough()or state.bossRecovery then return false end
if os.clock()-(state.lastBlessingAttempt or 0)<45 then return false end local normStat=(tostring(statCap):lower()=="qi")and "Qi"or "Physique"
 local srvNow=workspace:GetServerTimeNow()local boostAttr=(normStat=="Qi")and "ServerBoost_BlessingQi"or "ServerBoost_BlessingPhysique"if(tonumber(workspace:GetAttribute(boostAttr))or 0)>srvNow+30 then
return false
end
if(tonumber(workspace:GetAttribute("BlessingLockUntil"))or 0)>srvNow+2 then
return false
end
if(tonumber(lp:GetAttribute("BlessingReadyAt"))or 0)>srvNow+2 then
return false
end
return true
end
local function tryClaimHeavensBlessing(statCap)local normStat=(tostring(statCap):lower()=="qi")and "Qi"or "Physique"if not needsHeavensBlessing(normStat)then return false end local actR=R.BlessingAction or Remotes:FindFirstChild("BlessingAction")if not actR then return false end
state.lastBlessingAttempt=os.clock()local prevStatus=state.statusText
state.statusText="Claiming Heaven's Blessing ("..normStat..")..."leaveStation()local function findBlessShrine()local w1=workspace:FindFirstChild("World1")local bs=w1 and w1:FindFirstChild("BlessingShrines")if bs then
for _,ch in ipairs(bs:GetChildren())do local pr=ch:FindFirstChild("BlessPrompt",true)or ch:FindFirstChildWhichIsA("ProximityPrompt",true)local pos=(pr and getPromptPos(pr))or(ch:IsA("Model")and ch:GetPivot().Position)or(ch:IsA("BasePart")and ch.Position)or nil
if pos then return pos,pr end
end
end
return BLESSING_SHRINE_FALLBACK,nil
end local sPos,sPrompt=findBlessShrine()local okTravel=travelTo(sPos+Vector3.new(0,2,-4),function()return not state.running or not state.autoQuest or not state.autoBlessing or isInTrialOrBreakthrough()end)if not okTravel then
 local _,_,hrpChk=getChar()if not hrpChk or(hrpChk.Position-sPos).Magnitude>14 then
state.statusText=prevStatus
return false
end
end local _,hmB,hrpB=getChar()if isFlightBusyOrResidual(hmB,hrpB)then
ensureFlight(false)end
sPos,sPrompt=findBlessShrine()if sPrompt and sPrompt.Parent and sPrompt.Enabled then
triggerPrompt(sPrompt,Vector3.new(0,1.5,-3.5),true)task.wait(0.15)end local okCall,okSrv=safeInvoke(actR,5.5,"Bless",normStat)pcall(function()local uiEv=ReplicatedStorage:FindFirstChild("UIEvents")local camEv=uiEv and uiEv:FindFirstChild("CloseAllMenus")if camEv and camEv:IsA("BindableEvent")then camEv:Fire()end local pg=lp:FindFirstChild("PlayerGui")local bp=pg and pg:FindFirstChild("BlessingPanel")
 local eb=bp and bp:FindFirstChild("ExitButton",true)if bp and bp.Enabled and eb and firesignal then firesignal(eb.Activated)end
end)if okCall and okSrv then
state.statusText="Meditating for Heaven's Blessing ("..normStat..")..."local t0=os.clock()local sawChannel=false
while state.running and state.autoQuest and os.clock()-t0<6.5 do
touchLoopBeat()local ch=lp:GetAttribute("BlessingChannel")if ch~=nil and ch~=false and ch~=""then
sawChannel=true
elseif sawChannel or os.clock()-t0>=1.2 then
break
end
task.wait(0.12)end
task.wait(0.15)end
state.statusText=prevStatus local boostAttr=(normStat=="Qi")and "ServerBoost_BlessingQi"or "ServerBoost_BlessingPhysique"return(tonumber(workspace:GetAttribute(boostAttr))or 0)>workspace:GetServerTimeNow()end
local MANUAL_BUY_PRIORITY={"bloodSeaScripture","primordialOrigin","nineHeavens","frostPlumHeartSutra","dragonBone","starforgeBreathing","celestialRiver","titanMarrow","thunderPulse","vajraBody","flowingCloud","ironBody",}
E.MANUAL_BUY_PRIORITY,E.autoClaimSectFree,E.autoCombineMapFragments,E.autoEquipBestRelics,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots=MANUAL_BUY_PRIORITY,autoClaimSectFree,autoCombineMapFragments,autoEquipBestRelics,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots
E.autoRefineMaxedManuals,E.autoSaveNearestShrine,E.autoUpgradeMeridians,E.claimAllRewards,E.ensureCaveState,E.ensureYellowSpringsState,E.equipBestManual,E.equipBestRoots=autoRefineMaxedManuals,autoSaveNearestShrine,autoUpgradeMeridians,claimAllRewards,ensureCaveState,ensureYellowSpringsState,equipBestManual,equipBestRoots
E.maybeMeasureStele,E.needsHeavensBlessing,E.triggerPrompt,E.tryClaimHeavensBlessing=maybeMeasureStele,needsHeavensBlessing,triggerPrompt,tryClaimHeavensBlessing

end)()
-- ===== part 6: toc_part6.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local MANUAL_BUY_PRIORITY,PILL_BY_ID,R,Remotes,buildNavExcludes,clearFlightAttrs,diagLog,ensureCaveState,ensureFlight,equipBestManual=E.MANUAL_BUY_PRIORITY,E.PILL_BY_ID,E.R,E.Remotes,E.buildNavExcludes,E.clearFlightAttrs,E.diagLog,E.ensureCaveState,E.ensureFlight,E.equipBestManual
local firePillPause,getBreakthroughInfoCached,getChar,getSelectedPill,invalidateBreakthroughCache,isActivelyTraining,isFlightBusyOrResidual,isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough=E.firePillPause,E.getBreakthroughInfoCached,E.getChar,E.getSelectedPill,E.invalidateBreakthroughCache,E.isActivelyTraining,E.isFlightBusyOrResidual,E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough
local leaveStation,lp,pickClearApproachPos,pillMatchesStat,safeInvoke,setFlightWKey,state,syncAutoPausePills,toVec3,touchLoopBeat=E.leaveStation,E.lp,E.pickClearApproachPos,E.pillMatchesStat,E.safeInvoke,E.setFlightWKey,E.state,E.syncAutoPausePills,E.toVec3,E.touchLoopBeat
local travelTo,triggerPrompt=E.travelTo,E.triggerPrompt
local function needsManualUpgrade(mid,mState)local owned=mState and mState.ownedManuals local manuals=mState and mState.manuals
if not owned or owned[mid]or not manuals then return false end local cand=manuals[mid]if not cand or cand.merchantDisabled then return false end local cQi=tonumber(cand.baseQiMultiplier or cand.qiMultiplier)or 1
 local cPhys=tonumber(cand.basePhysiqueMultiplier or cand.physiqueMultiplier)or 1 local maxQi,maxPhys,maxHyb=1,1,1
for oid,have in pairs(owned)do local oi=have and manuals[oid]if oi then local oq=tonumber(oi.baseQiMultiplier or oi.qiMultiplier)or 1 local op=tonumber(oi.basePhysiqueMultiplier or oi.physiqueMultiplier)or 1
if oq>maxQi then maxQi=oq end
if op>maxPhys then maxPhys=op end
if oi.statType=="Hybrid"then
maxHyb=math.max(maxHyb,math.min(oq,op))end
end
end
if cand.statType=="Qi"then return cQi>math.max(maxQi,maxHyb)end
if cand.statType=="Physique"then return cPhys>math.max(maxPhys,maxHyb)end
return math.max(cQi,cPhys)>maxHyb
end
local function hasAffordableManualUpgrade()if isInTrialOrBreakthrough()then return false end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and lp.Stats.SpiritStones.Value or 0
 local nowClk=os.clock()if(state.autoBuySupplies or state.autoBuyMerchantForgeMats or state.autoGatherForgeMats)and stones>=100000 then local lastSup=state.lastMerchantSuppliesAt or 0 local resetAt=state.merchantSuppliesResetAt or 0
if(lastSup==0)or(resetAt>0 and nowClk>=resetAt and(nowClk-lastSup)>=35)or(resetAt==0 and(nowClk-lastSup)>=600)then
return true
end
end
if not state.autoManuals then return false end
if stones<25000 then return false end
if state.lastMerchantCheck==0 then return not isInCaveNow()end local needTop=state._manualNeedTopCache
if needTop==nil or nowClk-(state._manualNeedTopAt or 0)>=45 then local okM,ms=safeInvoke(R.GetManualState,5.5)if okM and type(ms)=="table"and type(ms.ownedManuals)=="table"then
needTop=false
for _,mid in ipairs(MANUAL_BUY_PRIORITY)do
if needsManualUpgrade(mid,ms)then
needTop=true
break
end
end
state._manualNeedTopCache=needTop
state._manualNeedTopAt=os.clock()elseif needTop==nil then
needTop=false
end
end
if state.autoPills and not isInCaveNow()and stones>=250000 and(nowClk-state.lastMerchantCheck>=240)and(state.lastMerchantSawTopPill~=false or nowClk>=(state.lastMerchantPillResetAt or 0))then local okI,inv=safeInvoke(R.GetPillInventory,5.5)local ownP=okI and type(inv)=="table"and inv.owned or nil
if ownP and((tonumber(ownP.FortunePill)or 0)+(tonumber(ownP.MysticPill)or 0))<2 then
return true
end
end
if not needTop then return false end
if(state.lastMerchantManualResetAt or 0)>0 and nowClk>=state.lastMerchantManualResetAt and(nowClk-state.lastMerchantCheck>=45)then
return not isInCaveNow()or stones>=1500000
end local offer=state.merchantTargetOffer
if not offer or not offer.price then return false end
if isInCaveNow()and stones<math.max(offer.price,1500000)then
return false
end
if stones>=offer.price and(nowClk-state.lastMerchantCheck>=45)then
return true
end
return false
end
local function checkMerchantForManuals(forceVisit)if lp:GetAttribute("InFallenRift")==true then return false end
if(not state.autoManuals and not state.autoBuySupplies and not state.autoBuyMerchantForgeMats and not state.autoGatherForgeMats)or isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true then return end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and lp.Stats.SpiritStones.Value or 0
if stones<20000 then return end local function getMp()
 local sh=workspace.World1:FindFirstChild("Shops")local pv=sh and sh:FindFirstChild("PillPavilion")return pv and pv.Counter:FindFirstChild("MerchantPrompt")end local mp=getMp()
 local _,_,hrp=getChar()if not hrp then return end local mpPos=(mp and mp.Parent and mp.Parent.Position)or Vector3.new(-1110,158,672)
 local near=(hrp.Position-mpPos).Magnitude<=7.5 and math.abs(hrp.Position.Y-mpPos.Y)<=5 local nowM=os.clock()local wantForgeVisit=(state.autoBuySupplies or state.autoBuyMerchantForgeMats or state.autoGatherForgeMats)and stones>=50000
and nowM>=(state.merchantSuppliesResetAt or 0)and(nowM-(state.lastMerchantSuppliesAt or 0)>=90)local wantPillVisit=state.autoPills
and stones>=500000
and nowM>=(state.lastMerchantPillResetAt or 0)and(nowM-(state.lastMerchantCheck or 0)>=180)if not near and not forceVisit and not hasAffordableManualUpgrade()and not wantForgeVisit and not wantPillVisit then
return
end local visitedMerchant=not near local merchantTripT0=os.clock()if not near then local prevMerchantStatus=state.statusText
state.statusText="Visiting Merchant for OP Manuals/Pills..."local wallEx,groundEx=buildNavExcludes()local function computeStandPos()local prefDir=(mp and mp.Parent and mp.Parent:IsA("BasePart"))and mp.Parent.CFrame.LookVector or Vector3.new(0,0,-1)return pickClearApproachPos(mpPos,4.5,wallEx,groundEx,prefDir)end local standPos=computeStandPos()if not travelTo(standPos)then
state.statusText=prevMerchantStatus
return
end
mp=getMp()if mp and mp.Parent then
mpPos=mp.Parent.Position
standPos=computeStandPos()end local _,hmM,hrpM=getChar()if isFlightBusyOrResidual(hmM,hrpM)then
ensureFlight(false)_,hmM,hrpM=getChar()end
if hrpM and((hrpM.Position-mpPos).Magnitude>8 or math.abs(hrpM.Position.Y-standPos.Y)>5)then
if(hrpM.Position-standPos).Magnitude>14 then
travelTo(standPos)_,hmM,hrpM=getChar()elseif hmM then local stW=os.clock()while state.running and hrpM and hrpM.Parent and hmM and hmM.Parent
and(hrpM.Position-mpPos).Magnitude>7.5 and os.clock()-stW<1.8 do
hmM:MoveTo(standPos)task.wait(0.05)end
if hrpM and hrpM.Parent and hmM and hmM.Parent then hmM:MoveTo(hrpM.Position)end
end
end
end
if not mp or not mp.Parent then return end local merchantWorkT0=os.clock()
 local merchantTravelSec=visitedMerchant and(merchantWorkT0-merchantTripT0)or 0
state.lastMerchantCheck=os.clock()state.lastMerchantStonesSnap=stones local ok,okSrv,rMsg,rData=safeInvoke(R.MerchantRequest,5.5,"GetState",nil,nil)local data=(type(rData)=="table"and rData)or(type(rMsg)=="table"and rMsg)if not ok or not okSrv or type(data)~="table"then
state.lastMerchantCheck=os.clock()-165
return
end local minMissing=math.huge local boughtAny=false local boughtSuppliesOrPills=false local bestMissingOffer=nil
state.lastBuyManualDebug=nil local okMS,msSnap=safeInvoke(R.GetManualState,5.5)local validMs=okMS and type(msSnap)=="table"and type(msSnap.ownedManuals)=="table"if type(data.manuals)=="table"then local byId={}local prioritySet={}for _,mid in ipairs(MANUAL_BUY_PRIORITY)do prioritySet[mid] =true end
for _,offer in ipairs(data.manuals.offers or{})do
byId[offer.id]=offer local wantThis=(validMs and needsManualUpgrade(offer.id,msSnap))or(not validMs and not offer.owned and(prioritySet[offer.id]or(tonumber(offer.physiqueMultiplier)or 1)>=1.8 or(tonumber(offer.qiMultiplier)or 1)>=1.8))if wantThis then local p=tonumber(offer.price)or math.huge
if p<minMissing and p>stones then
minMissing=p
bestMissingOffer={id=offer.id,name=tostring(offer.displayName or offer.id),price=p}end
end
end
for _,mid in ipairs(MANUAL_BUY_PRIORITY)do local offer=byId[mid]local wantBuy=offer and not offer.owned and(not validMs or needsManualUpgrade(mid,msSnap))if wantBuy then local price=tonumber(offer.price)or math.huge
if price<=stones then
task.wait(0.7)local bOk,sOk,bMsg
for tryBuy =1,3 do
bOk,sOk,bMsg=safeInvoke(R.MerchantRequest,5.5,"BuyManual",offer.id,1)if bOk and sOk then break end
if not tostring(bMsg):lower():find("slow")then break end
task.wait(0.9)end
if bOk and sOk then
stones-=price
boughtAny=true
offer.owned=true
if validMs then msSnap.ownedManuals[mid]=true end
state.statusText="Bought OP Manual: "..tostring(offer.displayName or offer.id)task.wait(0.7)else
state.lastBuyManualDebug={id=offer.id,ok=bOk,srv=sOk,msg=tostring(bMsg)}end
elseif price<minMissing then
minMissing=price
bestMissingOffer={id=offer.id,name=tostring(offer.displayName or offer.id),price=price}end
end
end
end local manualEndsIn=(type(data.manuals)=="table"and tonumber(data.manuals.endsIn))or 900
state.lastMerchantManualResetAt=os.clock()+math.max(15,manualEndsIn)+3
state.lastMerchantMinMissingCost=minMissing
state.merchantTargetOffer=bestMissingOffer
state.lastMerchantSnapshot=data.manuals and data.manuals.offers local pillOffersRaw=type(data.pills)=="table"and data.pills.offers or{}local pillEndsIn=(type(data.pills)=="table"and tonumber(data.pills.endsIn))or 300
state.lastMerchantPillResetAt=os.clock()+math.max(30,pillEndsIn)+3 local sawTopPill=false
for _,offer in ipairs(pillOffersRaw)do local oid=tostring(offer.id or "")if(oid=="FortunePill"or oid=="MysticPill")and(tonumber(offer.left)or 0)>0 then
sawTopPill=true
break
end
end
state.lastMerchantSawTopPill=sawTopPill
if state.autoPills and type(data.pills)=="table"and stones>40000 then local pillOffers={}for _,offer in ipairs(pillOffersRaw)do
table.insert(pillOffers,offer)end
table.sort(pillOffers,function(a,b)return(tonumber(a.multiplier)or 1)>(tonumber(b.multiplier)or 1)end)
 local missingTargetManual=false
if validMs then
for _,mid in ipairs(MANUAL_BUY_PRIORITY)do
if mid~="ironBody"and needsManualUpgrade(mid,msSnap)then
missingTargetManual=true
break
end
end
end local saveGoal=(minMissing<math.huge)and minMissing or 0 local savingForManual=(minMissing<1e9)or(missingTargetManual and stones<50000000)for _,offer in ipairs(pillOffers)do local mult=tonumber(offer.multiplier)or 1 local owned=tonumber(offer.owned)or 0 local left=tonumber(offer.left)or 0 local price=tonumber(offer.price)or math.huge local isWeakPill=mult<=1.5 local maxWant=(stones>=5000000 and mult>=2.0)and 8 or(savingForManual and 2 or 4)
if owned<maxWant and left>0 and not(isWeakPill and(price>20000 or savingForManual or stones>=300000))then local allowBuy=false
if not savingForManual then
allowBuy=(price*2<=stones)elseif stones>=saveGoal+price then
allowBuy=true
elseif mult>=2.0 and owned<2 and price<=stones*0.08 and stones>=150000 then
allowBuy=true
end
if allowBuy then local qty=math.min(maxWant-owned,left,math.floor(stones/math.max(price,1)))if qty>0 and not(savingForManual and saveGoal>0 and(stones-price*qty)<saveGoal and price*qty>stones*0.12)then
task.wait(0.75)local pOkB,pSrvB=safeInvoke(R.MerchantRequest,5.5,"BuyPill",offer.id,qty)if pOkB and pSrvB then
stones-=price*qty
boughtSuppliesOrPills=true
end
task.wait(0.3)end
end
end
end
end
if type(data.supplies)=="table"then
state.lastMerchantSuppliesAt=os.clock()local rst=tonumber(data.supplies.endsIn or data.supplies.resetIn or data.supplies.restockIn or data.supplies.nextResetIn)if rst and rst>10 then
state.merchantSuppliesResetAt=os.clock()+rst+3
end
end
if(state.autoBuySupplies or state.autoBuyMerchantForgeMats or state.autoGatherForgeMats)and type(data.supplies)=="table"and stones>=50000 then local buyAllSupplies=(state.autoBuySupplies==true)local wantForgeMats={SpiritSilk={prio=100,cap=9999},RefinedTemperingStone={prio=98,cap=9999},TemperingStone={prio=95,cap=9999},ImmortalMarrow={prio=92,cap=9999},PrimordialChaosOre={prio=90,cap=9999},DragonScale={prio=85,cap=9999},
SpiritWood={prio=80,cap=150},SpiritCoal={prio=75,cap=300},BeastHide={prio=65,cap=200},}local function getMatKey(offer)local rawId=tostring(offer.id or "")local stripped=rawId:gsub("^mat:","")if type(offer.material)=="string"and offer.material~=""then return offer.material end
return stripped
end local supOffers={}for _,offer in ipairs(data.supplies.offers or{})do
if type(offer)=="table"and offer.id then local cfg=wantForgeMats[getMatKey(offer)]if buyAllSupplies then
table.insert(supOffers,{offer=offer,cfg={prio=cfg and cfg.prio or 60,cap=9999999}})elseif cfg then
table.insert(supOffers,{offer=offer,cfg=cfg})end
end
end
table.sort(supOffers,function(a,b)return a.cfg.prio>b.cfg.prio end)for _,entry in ipairs(supOffers)do
 local offer,cfg=entry.offer,entry.cfg local left=tonumber(offer.left)or 0 local ownedM=tonumber(offer.owned)or 0 local price=tonumber(offer.price)or math.huge local curOk=(offer.currency==nil)or(type(offer.currency)=="string"and(offer.currency==""or offer.currency=="SpiritStones"or offer.currency=="Stones"))local needQty=buyAllSupplies and left or math.max(0,cfg.cap-ownedM)if left>0 and needQty>0 and curOk and price>0 and price<=stones then
 local maxBudget=buyAllSupplies and(stones*0.85)or(stones*0.35)local qty=math.min(left,needQty,math.floor(maxBudget/math.max(price,1)))if qty>0 then
task.wait(0.6)local bOk,sOk,bMsg
for _ =1,3 do
bOk,sOk,bMsg=safeInvoke(R.MerchantRequest,5.5,"BuyToken",offer.id,qty)if bOk and sOk then break end
if not tostring(bMsg or ""):lower():find("slow")then break end
task.wait(0.85)end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if bOk and sOk then
stones-=price*qty
boughtSuppliesOrPills=true
state.statusText=string.format("Supplies Bought %dx %s",qty,tostring(offer.displayName or offer.name or offer.id))if gD then pcall(gD,"ECON","SHOP_BUY",{shop="Supplies",id=tostring(offer.id),qty=qty,price=price*qty,cur="SpiritStones",status=state.statusText})end
task.wait(0.3)elseif gD then
pcall(gD,"ECON","SHOP_FAIL",{shop="Supplies",id=tostring(offer.id),qty=qty,msg=tostring(bMsg),status="Supplies FAIL "..tostring(offer.id)..": "..tostring(bMsg):sub(1,30)})end
end
end
end
end
if visitedMerchant then local didAnyMerchant=(boughtAny or boughtSuppliesOrPills)==true
if not didAnyMerchant then local mBackoff=os.clock()+300
state.merchantSuppliesResetAt=math.max(state.merchantSuppliesResetAt or 0,mBackoff)state.lastMerchantPillResetAt=math.max(state.lastMerchantPillResetAt or 0,mBackoff)end local gDT=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDT then local mNow=os.clock()local mTot=math.floor((mNow-merchantTripT0)*10)/10 local mTrv=math.floor(merchantTravelSec*10)/10 local mWrk=math.floor(math.max(0,mNow-merchantWorkT0)*10)/10
pcall(gDT,"PERF","TRIP_END",{where="Merchant",travelSec=mTrv,workSec=mWrk,sec=mTot,didWork=didAnyMerchant})end
end
if boughtAny then
state._manualNeedTopAt=0
equipBestManual((state.endgameStatMode=="Physique")and "Physique"or "Qi",true)else
state.statusText="Merchant checked"if visitedMerchant and not boughtSuppliesOrPills then
state.lastMerchantPillResetAt=math.max(state.lastMerchantPillResetAt or 0,os.clock()+720)local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then local elM=math.floor((os.clock()-merchantTripT0)*10)/10
pcall(gD,"PERF","WASTED_TRIP",{where="Merchant",sec=elM,status=string.format("Merchant trip (%.1fs): 0 bought",elM)})end
end
end
end
local TrialRunService=game:GetService("RunService")table.insert(state.conns,R.BreakthroughTrial.OnClientEvent:Connect(function(kind,data)if kind=="Result"or kind=="End"or kind=="Cancel"then
state.circuitTrialActive=false
state.circuitToken=nil
pcall(function()VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)end)return
end
if not state.running or not state.autoBreakthrough then return end
if kind~="Start"or type(data)~="table"or type(data.schedule)~="table"then return end
state.statusText="Solving Breakthrough Trial!"local tok={}state.circuitToken=tok
state.circuitTrialActive=true local sched=data.schedule local lead=tonumber(data.lead)or 2.6 local startAt=os.clock()+lead+0.015
task.spawn(function()local holding=false
for _,p in ipairs(sched.prompts or{})do
touchLoopBeat()if not state.running or not state.autoBreakthrough or state.circuitToken~=tok then break end
if p.kind=="tap"or p.kind=="hold"then local hitAt=startAt+p.t
while os.clock()<hitAt-0.05 and state.running and state.circuitToken==tok do
task.wait(0.02)end
while os.clock()<hitAt and state.running and state.circuitToken==tok do
TrialRunService.Heartbeat:Wait()end
if not state.running or state.circuitToken~=tok then break end
holding=true
VirtualInputManager:SendKeyEvent(true,Enum.KeyCode.Space,false,game)local relAfter=p.kind=="hold"and(tonumber(p.len)or 1.4)or 0.045 local relAt=os.clock()+relAfter
while os.clock()<relAt-0.04 and state.running and state.circuitToken==tok do
task.wait(0.02)end
while os.clock()<relAt and state.running and state.circuitToken==tok do
TrialRunService.Heartbeat:Wait()end
VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)holding=false
end
end
if holding then
VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)end
if state.circuitToken==tok then
state.circuitTrialActive=false
end
end)end))
local function setTrialBlock(trial,wantBlock)if not trial then return end
if wantBlock and not trial.blocking then
trial.blocking=true
pcall(function()R.RequestSkill:FireServer("Block","Start")end)elseif not wantBlock and trial.blocking then
trial.blocking=false
pcall(function()R.RequestSkill:FireServer("Block","Stop")end)end
end
local function clearTrialFlightAttrs()pcall(function()RunService:UnbindFromRenderStep("TocTrialFlightSteer")end)if state.activeTrial then
state.activeTrial.steerBound=nil
state.activeTrial.steerAim=nil
end
clearFlightAttrs()end
local function getTrialAttackTarget(trial)local _,_,myRoot=getChar()for _,nm in ipairs({"HeartDemon","StoneSage"})do local m=workspace:FindFirstChild(nm)if m and m:IsA("Model")then local ssi=m:FindFirstChild("ServerStandIn")local standIn=ssi and ssi:IsA("ObjectValue")and ssi.Value or nil local sHum=standIn and standIn:FindFirstChildOfClass("Humanoid")local owner=standIn and standIn:GetAttribute("SparStandInFor")if standIn then
if(owner==nil or owner==lp.UserId)and(not sHum or sHum.Health>0)then local r=m:FindFirstChild("HumanoidRootPart")or standIn:FindFirstChild("HumanoidRootPart")if r then return r end
end
elseif m:GetAttribute("LockOnTarget")==true then local r=m:FindFirstChild("HumanoidRootPart")local mHum=m:FindFirstChildOfClass("Humanoid")if r and(not mHum or mHum.Health>0)and(not myRoot or(r.Position-myRoot.Position).Magnitude<250)then
return r
end
end
end
end local sparF=workspace:FindFirstChild("SparStandIns")if sparF then
for _,d in ipairs(sparF:GetChildren())do local owner=d:GetAttribute("SparStandInFor")local hum=d:FindFirstChildOfClass("Humanoid")local r=d:FindFirstChild("HumanoidRootPart")if(owner==nil or owner==lp.UserId)and hum and hum.Health>0 and r then
return r
end
end
end local folders={workspace:FindFirstChild("ActiveTrial")}if trial and(trial.engine=="Duel"or trial.trialId=="HeartDemon")then local ms=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")if ms and ms:FindFirstChild("ActiveMobs")then table.insert(folders,ms.ActiveMobs)end
end local activeTrialF=workspace:FindFirstChild("ActiveTrial")for _,f in ipairs(folders)do
if f then
for _,d in ipairs(f:GetChildren())do local hum=d:FindFirstChildOfClass("Humanoid")local r=d:FindFirstChild("HumanoidRootPart")if hum and hum.Health>0 and r and d~=lp.Character and(not myRoot or(r.Position-myRoot.Position).Magnitude<250)then
if not trial or trial.trialId~="HeartDemon"or d.Name:find("Demon")or d:GetAttribute("IsHeartDemon")or f==activeTrialF then
return r
end
end
end
end
end
return nil
end
local function findTraverseTarget(trialId)local atFolder=workspace:FindFirstChild("ActiveTrial")if not atFolder then return nil end local _,_,hrp=getChar()if not hrp then return nil end local bestMote,bestDist=nil,math.huge
 local corePos,bflyPos,ringPos=nil,nil,nil
for _,d in ipairs(atFolder:GetDescendants())do
if d:IsA("BasePart")and(d.Transparency<1 or d.Name=="Core"or d.Name=="Butterfly"or d.Name=="Mote")then local nm=d.Name
if nm=="Mote"then local dist=(d.Position-hrp.Position).Magnitude
if dist<bestDist then
bestDist=dist
bestMote=d.Position
end
elseif nm=="Butterfly"then
bflyPos=d.Position
elseif nm=="Core"then
corePos=d.Position
elseif trialId=="GravityFormation"and(nm=="GoldRing"or nm=="JadeRing"or(d.Parent and(d.Parent.Name=="JadeRing"or d.Parent.Name=="GoldRing")))then local col=d.Color
if nm=="GoldRing"or(col and col.G>col.R)then local dist=(d.Position-hrp.Position).Magnitude
if dist<bestDist then
bestDist=dist
ringPos=d.Position
end
end
end
elseif d:IsA("Model")and trialId=="GravityFormation"and(d.Name=="JadeRing"or d.Name=="GoldRing")then local p=d:GetPivot().Position local dist=(p-hrp.Position).Magnitude
if dist>4 and dist<bestDist then
bestDist=dist
ringPos=p
end
end
end
if trialId=="GravityFormation"then return ringPos end
if trialId=="ButterflyDream"then return bflyPos or corePos end
return bestMote or corePos
end
local function evalTrialHazards(trial,hum,hrp,nowSrv)local needBlock,lookTarget,holdStill,absorbTarget,soonestAbsorb=false,nil,false,nil,math.huge local dodgeVec=Vector3.zero
for hid,h in pairs(trial.hazards)do local hAt=h.at or nowSrv local expAt=h.kind=="wave"and(hAt+(h.maxRadius or 30)/math.max(1,h.speed or 14)+0.4)or(hAt+0.58)if nowSrv>expAt then
trial.hazards[hid]=nil
elseif h.kind=="press"then
if hAt-nowSrv<=0.65 and nowSrv<=hAt+0.28 then
holdStill=true
end
elseif h.kind=="wave"then local wPos=toVec3(h.pos)if wPos and nowSrv>=hAt-0.15 then local curR=math.max(0,(nowSrv-hAt)*(h.speed or 14))local dist=Vector2.new(hrp.Position.X-wPos.X,hrp.Position.Z-wPos.Z).Magnitude
if curR<=(h.maxRadius or 30)+1 and math.abs(dist-curR)<=5.5 and hum then
hum.Jump=true
end
end
elseif h.kind=="band"then local bPos,bDir=toVec3(h.pos),toVec3(h.dir)if bPos and bDir then local fdir=Vector3.new(bDir.X,0,bDir.Z)fdir=fdir.Magnitude>0.05 and fdir.Unit or Vector3.new(0,0,-1)local rel=Vector3.new(hrp.Position.X-bPos.X,0,hrp.Position.Z-bPos.Z)local proj=rel:Dot(fdir)local perp=rel-fdir*proj local halfW=(h.width or 4)*0.5+2.5
if proj>=-2 and proj<=(h.length or 40)+2 and perp.Magnitude<halfW then local inGap=h.gap and h.gapAt and math.abs(proj-h.gapAt)<math.max(1.5,h.gap*0.45)if not inGap then
dodgeVec=dodgeVec+(perp.Magnitude>0.2 and perp.Unit or Vector3.new(-fdir.Z,0,fdir.X))end
end
end
elseif h.kind=="absorb"then local aPos=toVec3(h.pos)if aPos then
if hAt<soonestAbsorb then
soonestAbsorb=hAt
absorbTarget=aPos
end
if hAt-nowSrv<=0.65 and(hrp.Position-aPos).Magnitude<=(h.radius or 7)+2.5 then
needBlock=true
lookTarget=aPos
end
end
elseif h.kind=="shot"or h.kind=="seeker"or h.kind=="great"or h.kind=="strike"then
if hAt-nowSrv<=0.48 and nowSrv<=hAt+0.16 then
needBlock=true
lookTarget=toVec3(h.from or h.pos)end
elseif h.pos then local hPos=toVec3(h.pos)if hPos then local rad=(h.radius or 7)+3.5 local diff=Vector3.new(hrp.Position.X-hPos.X,0,hrp.Position.Z-hPos.Z)if diff.Magnitude<rad then
dodgeVec=dodgeVec+(diff.Magnitude>0.2 and diff.Unit or Vector3.new(1,0,0))end
end
end
end
return needBlock,lookTarget,holdStill,absorbTarget,dodgeVec
end
local function getPadLivePos(trial,idx)local plats=trial.layout and trial.layout.platforms local pl=plats and plats[idx]if not pl or pl.rotten then return nil,tonumber(pl and pl.r)or 3,true end local base=toVec3(pl.p)if not base then return nil,3,false end local ps=trial.padState and trial.padState[idx]if ps and ps.fallen then return nil,tonumber(pl.r)or 3,true end local nowSrv=workspace:GetServerTimeNow()
 local yOff=0
if pl.bob and pl.bob.period and pl.bob.amp then
yOff=yOff+pl.bob.amp*math.sin(nowSrv*2*math.pi/pl.bob.period+(pl.bob.phase or 0))end local sunk=false
if ps and ps.sinkAt and nowSrv>=ps.sinkAt then local sk=trial.layout.sink or{down=1,hold=3.5,up=1.2}local depth=trial.layout.sinkDepth or 9 local el=nowSrv-ps.sinkAt
if el<sk.down then
yOff=yOff-depth*(el/math.max(0.1,sk.down))sunk=true
elseif el<sk.down+sk.hold then
yOff=yOff-depth
sunk=true
elseif el<sk.down+sk.hold+sk.up then
yOff=yOff-depth*(1-(el-sk.down-sk.hold)/math.max(0.1,sk.up))if el<sk.down+sk.hold+sk.up*0.75 then sunk=true end
else
ps.sinkAt=nil
end
end
if ps and ps.crumbleAt and nowSrv>=ps.crumbleAt then
ps.fallen=true
return nil,tonumber(pl.r)or 3,true
end
return Vector3.new(base.X,base.Y+yOff,base.Z),tonumber(pl.r)or 3,sunk
end
local function stepTraversePlatforms(trial,hum,hrp)if lp:GetAttribute("IsSprinting")==true then
pcall(function()R.SetSprinting:FireServer(false)end)end
if not trial.go then
hum.WalkSpeed=16
hum:MoveTo(hrp.Position)return
end local plats=trial.layout and trial.layout.platforms
if type(plats)~="table"or #plats==0 then local dp=findTraverseTarget(trial.trialId)if dp then
hum.WalkSpeed=20
hum:MoveTo(dp)if dp.Y>hrp.Position.Y+3.5 then hum.Jump=true end
end
return
end
hum.WalkSpeed=22 local curIdx=math.clamp(trial.padIdx or 1,1,#plats)if curIdx>=#plats then local gp=getPadLivePos(trial,#plats)if gp then hum:MoveTo(gp)end
return
end local nextIdx=curIdx+1
while nextIdx<#plats do local pl=plats[nextIdx]local ps=trial.padState and trial.padState[nextIdx]if(pl and pl.rotten)or(ps and ps.fallen)then
nextIdx=nextIdx+1
else
break
end
end local curPos,curR=getPadLivePos(trial,curIdx)local nextPos,nextR,nextBad=getPadLivePos(trial,nextIdx)if not nextPos then return end local hrpPos=hrp.Position
 local flatToNext=Vector2.new(nextPos.X-hrpPos.X,nextPos.Z-hrpPos.Z).Magnitude local grounded=(hum.FloorMaterial~=Enum.Material.Air)if grounded then
trial.airJumpsOnPad=0
end local needMote=trial.moteSet and trial.moteSet[nextIdx]and not(trial.takenMotes and trial.takenMotes[nextIdx])local reachTol=needMote and math.min(1.5,math.max(1.0,nextR*0.50))or math.max(1.5,nextR*0.72)if flatToNext<=reachTol and math.abs(hrpPos.Y-nextPos.Y)<=6.5 and grounded then
trial.padIdx=nextIdx
trial.landedAt=os.clock()trial.airJumpsOnPad=0
hum:MoveTo(nextPos)return
end
if curPos and trial.moteSet and trial.moteSet[curIdx]and not(trial.takenMotes and trial.takenMotes[curIdx])and os.clock()-(trial.landedAt or 0)<0.75 then
hum:MoveTo(curPos)return
end local isHeavy=trial.gravityEpoch~=nil and workspace:GetServerTimeNow()>=trial.gravityEpoch and hum.JumpHeight<5.5 local flatToCur=curPos and Vector2.new(curPos.X-hrpPos.X,curPos.Z-hrpPos.Z).Magnitude or 99
if grounded and curPos and flatToCur<=curR+0.9 then
if os.clock()-(trial.landedAt or 0)<0.10 then
hum:MoveTo(curPos)return
end local curCrumbleSoon=trial.padState and trial.padState[curIdx]and trial.padState[curIdx].crumbleAt
and(trial.padState[curIdx].crumbleAt-workspace:GetServerTimeNow()<0.7)if not curCrumbleSoon and(nextBad or isHeavy)then
hum:MoveTo(curPos)return
end
hum:MoveTo(nextPos)local edgeTrigger=math.max(0.25,math.min(curR*0.55,curR-1.55))if flatToCur>=edgeTrigger and(flatToNext>4.0 or nextPos.Y>hrpPos.Y+0.5)then
hum.Jump=true
end
return
end
if not grounded then
if flatToNext<=1.35 then
hum:MoveTo(Vector3.new(hrpPos.X,nextPos.Y,hrpPos.Z))else
hum:MoveTo(nextPos)end local vy=hrp.AssemblyLinearVelocity.Y
if vy<6 and hrpPos.Y<=nextPos.Y+6.5 and flatToNext>nextR*0.72
and os.clock()-(trial.lastAirJumpAt or 0)>=0.36
and(trial.airJumpsOnPad or 0)<4 then
trial.lastAirJumpAt=os.clock()trial.airJumpsOnPad=(trial.airJumpsOnPad or 0)+1
task.spawn(function()VirtualInputManager:SendKeyEvent(true,Enum.KeyCode.Space,false,game)task.wait(0.05)VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)end)end
else
if flatToCur>curR+1.5 and flatToNext>nextR+1.5 then
for pi =1,#plats do local pp=getPadLivePos(trial,pi)local pr=tonumber(plats[pi].r)or 3
if pp and Vector2.new(pp.X-hrpPos.X,pp.Z-hrpPos.Z).Magnitude<=pr+0.8 and math.abs(hrpPos.Y-pp.Y)<=5.5 then
trial.padIdx=pi
trial.landedAt=os.clock()trial.airJumpsOnPad=0
hum:MoveTo(pp)return
end
end
end
hum:MoveTo(nextPos)if flatToNext>4.5 or nextPos.Y>hrpPos.Y+1.0 then
hum.Jump=true
end
end
end
local function getRingLivePos(ring,nowSrv)local p=toVec3(ring.p)if not p or not ring.drift then return p end local n=toVec3(ring.n)or Vector3.new(0,0,-1)
 local v1=Vector3.new(0,1,0):Cross(n)v1=v1.Magnitude>0.05 and v1.Unit or Vector3.new(1,0,0)local v2=n:Cross(v1).Unit local ang=nowSrv*ring.drift.w+ring.drift.ph
return p+(v1*math.cos(ang)+v2*math.sin(ang))*ring.drift.a
end
local function nearestOnPolyline(pts,pos)local best,bestD=nil,math.huge
for i =1,#pts-1 do local a,b=toVec3(pts[i]),toVec3(pts[i+1])if a and b then local ab=b-a local ab2=ab:Dot(ab)local u=ab2>0.01 and math.clamp((pos-a):Dot(ab)/ab2,0,1)or 0 local cp=a+ab*u local d=(pos-cp).Magnitude
if d<bestD then
bestD=d
best=cp
end
end
end
return best
end
local function computeFlightDodge(trial,pos,ourVel,fwd,distToTarget,isDirectRing,ringRadius,nowSrv)local dodgeVec=Vector3.zero
for sid,s in pairs(trial.shots)do local sFrom,sTo=toVec3(s.from),toVec3(s.to)local sAt=tonumber(s.at)or nowSrv local spd=tonumber(s.speed)or 86 local segVec=(sFrom and sTo)and(sTo-sFrom)or nil local segLen=segVec and segVec.Magnitude or 0 local expAt=s.homing and(sAt+(tonumber(s.life)or 2.6)+0.5)or(segVec and(sAt+segLen/math.max(spd,1)+0.6)or(sAt+4.5))if nowSrv>expAt then
trial.shots[sid]=nil
else local sp,sv=toVec3(s.p),toVec3(s.v)local tMin,tMax=0,0.85
if(not sp or not sv)and sFrom and segVec and segLen>0.1 then
sv=(segVec/segLen)*spd
tMin=math.max(0,sAt-nowSrv)tMax=math.min(0.95,sAt+segLen/math.max(spd,1)-nowSrv)sp=sFrom+sv*(nowSrv-sAt)end
if sp and sv and tMax>=tMin then local dv=ourVel-sv local dp=pos-sp local dv2=dv:Dot(dv)local tau=dv2>1 and math.clamp(-dp:Dot(dv)/dv2,tMin,tMax)or tMin local rel=(pos+ourVel*tau)-(sp+sv*tau)local safeR=(tonumber(s.r)or 5)+6.5
if rel.Magnitude<safeR then local away=rel-fwd*rel:Dot(fwd)if away.Magnitude<0.25 then
away=fwd:Cross(Vector3.yAxis)if away.Magnitude<0.25 then away=Vector3.xAxis end
end
dodgeVec=dodgeVec+away.Unit*math.clamp((safeR+3.5-rel.Magnitude)*2.0,8,20)end
end
end
end
if dodgeVec.Magnitude<=0.1 then return dodgeVec end
if isDirectRing and distToTarget<24 then local maxRingShift=math.max(2.0,math.min(ringRadius*0.55,4.8))if dodgeVec.Magnitude>maxRingShift then
dodgeVec=dodgeVec.Unit*maxRingShift
end
elseif dodgeVec.Magnitude>22 then
dodgeVec=dodgeVec.Unit*22
end local line=trial.layout and trial.layout.line
if type(line)=="table"and #line>=2 then local nearPt=nearestOnPolyline(line,pos+dodgeVec)local corridor=tonumber(trial.layout.corridor)or 50
if nearPt and(pos+dodgeVec-nearPt).Magnitude>corridor-14 then local inDir=nearPt-pos
inDir=inDir-fwd*inDir:Dot(fwd)if inDir.Magnitude>0.25 then
dodgeVec=inDir.Unit*math.min(dodgeVec.Magnitude,14)end
end
end
return dodgeVec
end
local function stepFlightTrial(trial,hum,hrp,nowSrv)local hasFlightSpeed=lp:GetAttribute("TrialFlightSpeed")~=nil local courseGo=trial.courseEpoch~=nil and nowSrv>=trial.courseEpoch
if not hasFlightSpeed and not courseGo then
clearTrialFlightAttrs()if hum then hum:Move(Vector3.zero,false)end
return
end
if not trial.steerBound then
trial.steerBound=true
pcall(function()RunService:UnbindFromRenderStep("TocFlightSteer")end)pcall(function()RunService:UnbindFromRenderStep("TocTrialFlightSteer")end)RunService:BindToRenderStep("TocTrialFlightSteer",Enum.RenderPriority.Camera.Value+8,function()if not trial.steerAim or not state.running or not state.autoBreakthrough
or state.activeTrial~=trial or not trial.active then
return
end
if lp:GetAttribute("Skill_Flight_Active")~=true then return end local cam=workspace.CurrentCamera
if not cam or cam.CameraType==Enum.CameraType.Scriptable then return end local cp=cam.CFrame.Position
 local sm=cam.CFrame.LookVector:Lerp(trial.steerAim,0.72)local dir=sm.Magnitude>0.01 and sm.Unit or trial.steerAim
cam.CFrame=CFrame.lookAt(cp,cp+dir)end)end local targetPos=nil local ringRadius=9.0 local isDirectRing=true local rings=trial.layout and trial.layout.rings
if type(rings)=="table"and #rings>0 then local idx=math.clamp(trial.ringIdx or 1,1,#rings)local directPos=getRingLivePos(rings[idx],nowSrv)ringRadius=tonumber(rings[idx].r)or 8.5
if directPos and(directPos-hrp.Position).Magnitude>145 and #rings>=3 then local nearIdx,nearDist=idx,math.huge
for i =1,#rings do local rp=getRingLivePos(rings[i],nowSrv)if rp then local d=(rp-hrp.Position).Magnitude
if d<nearDist then
nearDist=d
nearIdx=i
end
end
end
if math.abs(nearIdx-idx)>=2 then
isDirectRing=false
if nearDist>26 then
targetPos=getRingLivePos(rings[nearIdx],nowSrv)else local stepIdx=nearIdx>idx and(nearIdx-1)or(nearIdx+1)targetPos=getRingLivePos(rings[stepIdx],nowSrv)end
end
end
if not targetPos then targetPos=directPos end
end
if not targetPos then
targetPos=findTraverseTarget("GravityFormation")end
if not targetPos or not hum then return end local toTarget=targetPos-hrp.Position
 local distToTarget=toTarget.Magnitude local fwd=distToTarget>0.1 and toTarget.Unit or Vector3.new(0,0,-1)local ourVel=hrp.AssemblyLinearVelocity local dodgeVec=computeFlightDodge(trial,hrp.Position,ourVel,fwd,distToTarget,isDirectRing,ringRadius,nowSrv)local carrotDist=math.clamp(distToTarget,6,30)local aim=((isDirectRing and distToTarget<24)or distToTarget<=carrotDist)and(targetPos+dodgeVec)or(hrp.Position+fwd*carrotDist+dodgeVec)
 local diff=aim-hrp.Position
trial.steerAim=diff.Magnitude>0.1 and diff.Unit or fwd local flat=Vector3.new(diff.X,0,diff.Z)local flatMag=flat.Magnitude
hum:Move(flatMag>0.2 and flat.Unit or Vector3.zero,false)setFlightWKey(lp:GetAttribute("Skill_Flight_Active")==true and flatMag>0.2)local slope=diff.Y/math.max(flatMag,1)local wantUp=diff.Y>1.0 and(slope>0.12 or flatMag<14)local wantDown=(not wantUp)and diff.Y<-1.0 and(slope<-0.12 or flatMag<14)lp:SetAttribute("FlightUpHeld",wantUp and true or nil)lp:SetAttribute("FlightDownHeld",wantDown and true or nil)local cam=workspace.CurrentCamera
 local camAligned=(not cam)or cam.CFrame.LookVector:Dot(trial.steerAim)>0.65 local wantBoost=(flatMag>=8 or math.abs(diff.Y)<7)and camAligned
lp:SetAttribute("FlightBoostHeld",wantBoost and true or nil)if not hasFlightSpeed and lp:GetAttribute("Skill_Flight_Active")~=true then
hum.WalkSpeed=24
hum:MoveTo(aim)if diff.Y>3.5 then hum.Jump=true end
end
end
local DUEL_SKILL_ORDER={"PineFellingFist","BonePatriarchPalm","RiftSlash","AzureSword","DragonVeinRush","QiBallBarrage"}
local function stepDuelTrial(trial,hum,hrp,nowSrv,lastAtk)local needBlock,lookTarget,holdStill,_,dodgeVec=evalTrialHazards(trial,hum,hrp,nowSrv)local da=trial.duelAction
if da then local expAt=(da.parryCueAt or da.at or nowSrv)+0.25
if nowSrv>expAt then
trial.duelAction=nil
elseif da.parryCueAt and nowSrv>=da.parryCueAt-0.16 and nowSrv<=da.parryCueAt+0.18 then
needBlock=true
elseif da.at and not da.parryCueAt and nowSrv>=da.at-0.24 and nowSrv<=da.at+0.12 then
needBlock=true
end
end local enemy=getTrialAttackTarget(trial)local enemyPos=enemy and enemy.Position or(trial.duel and toVec3(trial.duel.position))if holdStill then
if hum then hum:MoveTo(hrp.Position)end
setTrialBlock(trial,needBlock)return lastAtk
end
if needBlock then local lt=lookTarget or enemyPos
if lt and Vector3.new(lt.X-hrp.Position.X,0,lt.Z-hrp.Position.Z).Magnitude>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(lt.X,hrp.Position.Y,lt.Z))end
if hum then hum:MoveTo(hrp.Position)end
setTrialBlock(trial,true)return lastAtk
end
setTrialBlock(trial,false)if dodgeVec.Magnitude>0.1 and hum then
hum:MoveTo(hrp.Position+dodgeVec.Unit*10)return lastAtk
end
if not enemyPos then return lastAtk end local flat=Vector3.new(enemyPos.X-hrp.Position.X,0,enemyPos.Z-hrp.Position.Z)if flat.Magnitude>5.5 and hum then
hum:MoveTo(enemyPos)elseif hum then
hum:MoveTo(hrp.Position)if flat.Magnitude>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(enemyPos.X,hrp.Position.Y,enemyPos.Z))end
end local meta=state.skillMeta
if(not meta or os.clock()-(meta.at or 0)>=30)and not trial.skillFetchPending then
trial.skillFetchPending=true
task.spawn(function()local okS,sState=safeInvoke(R.GetSkillState,5.5)if okS and type(sState)=="table"then local byId={}for _,s in ipairs(sState.skills or{})do byId[s.id] =s end
state.skillMeta={at=os.clock(),raw=sState,byId=byId,owned=sState.ownedSkills or{}}state.ownedGoldenBell=state.skillMeta.owned.GoldenBell==true
state.dashSkillId=state.skillMeta.owned.VoidStep and "VoidStep"or "QiDash"end
trial.skillFetchPending=false
end)end
if not isInSectBaseNow()and meta and meta.owned and meta.owned.QiStrengthening and lp:GetAttribute("Skill_QiStrengthening_Active")~=true
and os.clock()>=(state._actionBusyUntil or 0)and os.clock()>=((state._skillCdUntil and state._skillCdUntil["QiStrengthening"])or 0)and os.clock()-(trial.lastQiFormTry or 0)>=2.0 then
trial.lastQiFormTry=os.clock()state._actionBusyUntil=math.max(state._actionBusyUntil or 0,os.clock()+0.35)pcall(function()R.RequestSkill:FireServer("QiStrengthening","ToggleForm")end)end
if flat.Magnitude<=12 and not(trial.duel and trial.duel.blocking)and os.clock()-(trial.lastDuelSkill or 0)>=0.75 then local castFn=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.castSkill local byId=meta and meta.byId
if castFn and type(byId)=="table"then
for _,sid in ipairs(DUEL_SKILL_ORDER)do local sk=byId[sid]if sk and sk.owned and not sk.replaced then local cd=tonumber(sk.cooldown)or 0 local lastUse=state.lastSkillUse[sid]if(cd<=0 or not lastUse or(os.clock()-lastUse)>=cd)and castFn(sid,enemyPos)then
trial.lastDuelSkill=os.clock()break
end
end
end
end
end
if flat.Magnitude<=9.5 and os.clock()-lastAtk>=0.2 then
lastAtk=os.clock()state.comboIdx=(state.comboIdx%4)+1
state.swingId=state.swingId+1
R.BasicCombatAttack:FireServer(state.comboIdx,state.swingId)end
return lastAtk
end
local function seekAndAttemptTribulation(tribId)local rb=Remotes:FindFirstChild("BeginSeekingTribulation")if type(lp:GetAttribute("SeekingTribulation"))~="string"and rb and tribId then
pcall(function()rb:FireServer(tribId)end)task.wait(0.8)end local routePos=lp:GetAttribute("TribulationRoutePosition")if typeof(routePos)~="Vector3"then local tg=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("TribulationGrounds")routePos=tg and tg:GetAttribute("Ground1At")end
if typeof(routePos)=="Vector3"then
state.statusText="Heading to Tribulation Ground..."travelTo(routePos+Vector3.new(0,2,0))task.wait(0.35)local tg=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("TribulationGrounds")local pr=tg and tg:FindFirstChild("LocalTribulationPrompt",true)local inter=tg and tg:FindFirstChild("Interaction",true)if pr then
triggerPrompt(pr,Vector3.new(0,1.5,0))elseif inter and Remotes:FindFirstChild("AttemptTribulationAtGround")then
pcall(function()Remotes.AttemptTribulationAtGround:FireServer(inter)end)end
task.wait(1.2)end
end
local function stepMountainTrial(trial,hum,hrp,nowSrv,lastAtk)if trial.duel~=nil or trial.engine=="Duel"or getTrialAttackTarget(trial)~=nil then
return stepDuelTrial(trial,hum,hrp,nowSrv,lastAtk)end local atFolder=workspace:FindFirstChild("ActiveTrial")if not atFolder or not hum then return lastAtk end local mossList,wayList,peakPos={},{},nil
for _,d in ipairs(atFolder:GetDescendants())do
if d:IsA("BasePart")then local nm=d.Name
if nm:match("^Moss%d+$")then
table.insert(mossList,d)elseif nm:match("^Step%d+$")or nm:match("^Ledge%d+$")or nm:match("^Ridge%d+$")then
table.insert(wayList,{pos=Vector3.new(d.Position.X,d.Position.Y+d.Size.Y*0.5,d.Position.Z),part=d})elseif nm=="Peak"then
peakPos=Vector3.new(d.Position.X,d.Position.Y+d.Size.Y*0.5+1,d.Position.Z)elseif nm=="PeakGlow"and not peakPos then
peakPos=d.Position
end
end
end
table.sort(wayList,function(a,b)return a.pos.Y<b.pos.Y end)if peakPos then table.insert(wayList,{pos=peakPos})end local activeMoss=nil
for _,m in ipairs(mossList)do local v4=hrp.Position.Z-(m.Position.Z-0.12)local v5=math.abs(hrp.Position.X-m.Position.X)local dy=hrp.Position.Y-m.Position.Y
if v4>-0.6 and v4<3.4 and v5<=m.Size.X*0.5+0.8 and dy>=-m.Size.Y*0.5-3.4 and dy<=m.Size.Y*0.5+3.6 then
activeMoss=m
break
end
end local boulderDodgeX=0
for bid,b in pairs(trial.boulders)do
if nowSrv>(b.at or nowSrv)+8 then
trial.boulders[bid]=nil
else local bFrom,bTo=toVec3(b.from),toVec3(b.to)if bFrom and bTo then local bDir=bTo-bFrom local bLen=bDir.Magnitude
if bLen>0.1 then local unit=bDir/bLen local tHit=math.clamp((hrp.Position-bFrom):Dot(unit),0,bLen)local closest=bFrom+unit*tHit
if(hrp.Position-closest).Magnitude<(b.r or 3)+4.2 and math.abs(hrp.Position.X-closest.X)<(b.r or 3)+3.2 then
boulderDodgeX=boulderDodgeX+(hrp.Position.X>=closest.X and 1 or-1)end
end
end
end
end local inQuake=trial.quakeStart and nowSrv>=trial.quakeStart-0.35 and nowSrv<(trial.quakeEnd or 0)if inQuake then
if activeMoss and not hum.PlatformStand then
hum:Move(Vector3.new(0,0,-1),false)else
hum:Move(Vector3.zero,false)end
return lastAtk
end
if activeMoss and hum.PlatformStand then
if boulderDodgeX~=0 then
hum:Move(Vector3.new(math.sign(boulderDodgeX),0,-0.25).Unit,false)else
hum:Move(Vector3.new(0,0,-1),false)end
return lastAtk
end
if boulderDodgeX~=0 then
hum:Move(Vector3.new(math.sign(boulderDodgeX),0,0),false)return lastAtk
end local targetWp=peakPos
for _,wp in ipairs(wayList)do
if wp.pos.Y>hrp.Position.Y-1.5 and(wp.pos-hrp.Position).Magnitude>3.5 then
targetWp=wp.pos
break
end
end
if not targetWp then return lastAtk end
if targetWp.Y-hrp.Position.Y>6 then local bestMoss,bestMD=nil,math.huge
for _,m in ipairs(mossList)do local topY=m.Position.Y+m.Size.Y*0.5 local botY=m.Position.Y-m.Size.Y*0.5
if topY>=hrp.Position.Y+2 and botY<=hrp.Position.Y+8 then local d=(m.Position-hrp.Position).Magnitude
if d<bestMD then bestMD=d;bestMoss=m end
end
end
if bestMoss then local facePt=Vector3.new(bestMoss.Position.X,hrp.Position.Y,bestMoss.Position.Z+1.4)if(hrp.Position-facePt).Magnitude<=3.5 then
hum:Move(Vector3.new(0,0,-1),false)if hrp.Position.Y<bestMoss.Position.Y-bestMoss.Size.Y*0.5+3 and hum.FloorMaterial~=Enum.Material.Air then
hum.Jump=true
end
else
hum:MoveTo(facePt)if bestMoss.Position.Y-bestMoss.Size.Y*0.5>hrp.Position.Y+1.5 then hum.Jump=true end
end
return lastAtk
end
end
hum:MoveTo(targetWp)if targetWp.Y>hrp.Position.Y+1.8 then hum.Jump=true end
return lastAtk
end
local function startActiveTrialLoop(trial)task.spawn(function()local lastAttack=0
while state.running and state.autoBreakthrough and state.activeTrial==trial and trial.active do
touchLoopBeat()local now=workspace:GetServerTimeNow()local _,hum,hrp=getChar()if hrp then
if trial.trialId=="WoodenMen"then local urgentHazard=nil local soonestStrike=math.huge
for hid,h in pairs(trial.hazards)do
if now>h.at+0.15 then
trial.hazards[hid]=nil
elseif h.kind=="strike"and h.at-now<soonestStrike then
soonestStrike=h.at-now
urgentHazard=h
end
end
if urgentHazard and urgentHazard.at-now<=0.42 and now<=urgentHazard.at+0.14 then local dPos=urgentHazard.dummy and trial.dummies[urgentHazard.dummy]and trial.dummies[urgentHazard.dummy].pos
if dPos then
if hum then hum:MoveTo(hrp.Position)end local lv=Vector3.new(dPos.X-hrp.Position.X,0,dPos.Z-hrp.Position.Z)if lv.Magnitude>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(dPos.X,hrp.Position.Y,dPos.Z))end
end
setTrialBlock(trial,true)else
setTrialBlock(trial,false)local openDummy=nil
for _,d in pairs(trial.dummies)do
if not d.broken and(d.openUntil or 0)>now+0.05 then
openDummy=d
break
end
end
if openDummy and openDummy.pos then local dPos=openDummy.pos local flatDir=Vector3.new(hrp.Position.X-dPos.X,0,hrp.Position.Z-dPos.Z)local dist=flatDir.Magnitude
if dist>5.2 then local standPos=dPos+(dist>0.1 and flatDir.Unit or Vector3.new(0,0,1))*4.0
if hum then hum:MoveTo(Vector3.new(standPos.X,hrp.Position.Y,standPos.Z))end
else
if hum then hum:MoveTo(hrp.Position)end
if dist>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(dPos.X,hrp.Position.Y,dPos.Z))end
end
if dist<=7.5 and os.clock()-lastAttack>=0.16 then
lastAttack=os.clock()state.comboIdx=(state.comboIdx%4)+1
state.swingId=state.swingId+1
R.BasicCombatAttack:FireServer(state.comboIdx,state.swingId)end
elseif urgentHazard and urgentHazard.dummy and trial.dummies[urgentHazard.dummy]then local dPos=trial.dummies[urgentHazard.dummy].pos local flatDir=Vector3.new(hrp.Position.X-dPos.X,0,hrp.Position.Z-dPos.Z)local dist=flatDir.Magnitude
if dist>6.5 and hum then local standPos=dPos+(dist>0.1 and flatDir.Unit or Vector3.new(0,0,1))*4.8
hum:MoveTo(Vector3.new(standPos.X,hrp.Position.Y,standPos.Z))else
if hum then hum:MoveTo(hrp.Position)end
if dist>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(dPos.X,hrp.Position.Y,dPos.Z))end
end
end
end
elseif trial.engine=="Duel"or trial.trialId=="HeartDemon"or lp:GetAttribute("InHeartDemonArena")~=nil or trial.duel~=nil then
lastAttack=stepDuelTrial(trial,hum,hrp,now,lastAttack)elseif trial.engine=="Traverse"or trial.trialId=="SoulBirth"or trial.trialId=="ButterflyDream"or trial.trialId=="PlumPoles"then
setTrialBlock(trial,false)if hum then
stepTraversePlatforms(trial,hum,hrp)end
elseif trial.engine=="Flight"or trial.trialId=="GravityFormation"then
setTrialBlock(trial,false)stepFlightTrial(trial,hum,hrp,now)elseif trial.engine=="Mountain"or trial.trialId=="StoneSage"then
setTrialBlock(trial,false)lastAttack=stepMountainTrial(trial,hum,hrp,now,lastAttack)elseif trial.engine=="Rebirth"or trial.trialId=="HundredDeaths"then
setTrialBlock(trial,false)if hum and not isFlightBusyOrResidual(hum,hrp)and math.abs(hum.WalkSpeed-38)>0.1 then
hum.WalkSpeed=38
end local bloodTarget,bloodDist=nil,math.huge
if type(trial.bloodMotes)=="table"then
for _,bm in ipairs(trial.bloodMotes)do
if not bm.taken and typeof(bm.pos)=="Vector3"then local dist=Vector2.new(bm.pos.X-hrp.Position.X,bm.pos.Z-hrp.Position.Z).Magnitude
if dist<bloodDist then
bloodDist=dist
bloodTarget=bm.pos
end
end
end
end
if not bloodTarget then local atF=workspace:FindFirstChild("ActiveTrial")if atF then
for _,d in ipairs(atF:GetDescendants())do
if d:IsA("BasePart")and d.Parent then local nl=d.Name:lower()local isBloodMote=d.Name=="BloodMote"local pe=isBloodMote and d:FindFirstChildOfClass("ParticleEmitter")or nil local moteAlive=isBloodMote and(not pe or pe.Enabled)local isDrop=moteAlive or(d.Transparency<0.95 and(nl:find("drop",1,true)or nl:find("blood",1,true)or(d.Shape==Enum.PartType.Ball and d.Color.R>0.65 and d.Color.G<0.4)))
if isDrop and math.abs(d.Position.Y-hrp.Position.Y)<=18 then local dist=Vector2.new(d.Position.X-hrp.Position.X,d.Position.Z-hrp.Position.Z).Magnitude
if dist<bloodDist then
bloodDist=dist
bloodTarget=d.Position
end
end
end
end
end
end
if bloodTarget and hum then
hum:MoveTo(Vector3.new(bloodTarget.X,hrp.Position.Y,bloodTarget.Z))else local needBlock,lookTarget,holdStill,absorbTarget,dodgeVec=evalTrialHazards(trial,hum,hrp,now)if holdStill then
if hum then hum:MoveTo(hrp.Position)end
setTrialBlock(trial,needBlock)elseif dodgeVec.Magnitude>0.1 and hum then
hum:MoveTo(hrp.Position+dodgeVec.Unit*11)elseif absorbTarget and hum then
hum:MoveTo(absorbTarget)elseif needBlock and lookTarget then
if Vector3.new(lookTarget.X-hrp.Position.X,0,lookTarget.Z-hrp.Position.Z).Magnitude>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(lookTarget.X,hrp.Position.Y,lookTarget.Z))end
setTrialBlock(trial,true)end
end
elseif(trial.engine=="Insight"or trial.trialId=="InkWash")and not(trial.go and hum)then
setTrialBlock(trial,false)else local isIns=trial.engine=="Insight"or trial.trialId=="InkWash"local needBlock,lookTarget,holdStill,absorbTarget,dodgeVec=evalTrialHazards(trial,hum,hrp,now)if holdStill then
if hum then hum:MoveTo(hrp.Position)end
setTrialBlock(trial,needBlock)elseif needBlock then
if lookTarget and Vector3.new(lookTarget.X-hrp.Position.X,0,lookTarget.Z-hrp.Position.Z).Magnitude>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(lookTarget.X,hrp.Position.Y,lookTarget.Z))end
setTrialBlock(trial,true)else
setTrialBlock(trial,false)if dodgeVec.Magnitude>0.1 and hum then
hum:MoveTo(hrp.Position+dodgeVec.Unit*(isIns and 10 or 11))elseif absorbTarget and hum then
hum:MoveTo(absorbTarget)elseif isIns and trial.inkTargetPhase and trial.layout and type(trial.layout.circles)=="table"then
for _,c in ipairs(trial.layout.circles)do
if c.phase==trial.inkTargetPhase and c.pos then
hum:MoveTo(toVec3(c.pos)or c.pos)break
end
end
end
end
end
end
if trial.engine=="Traverse"or trial.trialId=="SoulBirth"or trial.trialId=="ButterflyDream"or trial.trialId=="PlumPoles"or trial.engine=="Flight"or trial.trialId=="GravityFormation"or trial.engine=="Mountain"or trial.trialId=="StoneSage"then
task.wait()else
task.wait(0.05)end
end
setTrialBlock(trial,false)clearTrialFlightAttrs()end)end
table.insert(state.conns,R.ActiveTrial.OnClientEvent:Connect(function(kind,a2,a3)if kind=="Begin"and type(a3)=="table"then local moteSet={}if a3.layout and type(a3.layout.motes)=="table"then
for _,idx in ipairs(a3.layout.motes)do
moteSet[idx]=true
end
end local btModOk,btMod=pcall(function()return require(ReplicatedStorage.Modules.BreakthroughTrials)end)
 local btDef=btModOk and btMod and btMod.List and btMod.List[a3.trialId]local trial={id=a2,trialId=a3.trialId,engine=a3.engine or(btDef and btDef.engine),arena=a3.arena,layout=a3.layout or{},dummies={},hazards={},shots={},boulders={},padState={},moteSet=moteSet,takenMotes={},padIdx=1,ringIdx=1,landedAt=0,go=false,active=true,blocking=false,}if type(trial.layout.dummies)=="table"then
for i,pos in ipairs(trial.layout.dummies)do
trial.dummies[i]={index=i,pos=pos,openUntil=0,broken=false}end
end
state.activeTrial=trial
if state.running and state.autoBreakthrough then
state.statusText="Active Trial: "..tostring(a3.trialId)startActiveTrialLoop(trial)end
return
end local trial=state.activeTrial
if not trial and kind~="Ending"and kind~="Result"then local ibt=lp:GetAttribute("InBreakthroughTrial")if ibt~=nil and ibt~=false and ibt~=""then local btModOk,btMod=pcall(function()return require(ReplicatedStorage.Modules.BreakthroughTrials)end)
 local btDef=btModOk and btMod and btMod.List and btMod.List[tostring(ibt)]trial={id=a2,trialId=tostring(ibt),engine=btDef and btDef.engine,dummies={},hazards={},shots={},boulders={},padState={},moteSet={},takenMotes={},padIdx=1,ringIdx=1,landedAt=0,go=true,active=true,blocking=false,}local atFolder=workspace:FindFirstChild("ActiveTrial")if atFolder then local idx=0
for _,d in ipairs(atFolder:GetDescendants())do
if d:IsA("BasePart")and d.Name=="WingChunDummy"then
idx=idx+1
trial.dummies[idx]={index=idx,pos=d.Position,openUntil=0,broken=false}end
end
end
state.activeTrial=trial
if state.running and state.autoBreakthrough then
state.statusText="Active Trial: "..tostring(ibt)startActiveTrialLoop(trial)end
end
end
if not trial or trial.id~=a2 then return end
if kind=="Go"then
trial.go=true
trial.landedAt=os.clock()return
elseif kind=="Missed"then
return
elseif kind=="Summit"then
trial.summitReached=true
return
elseif kind=="Returned"then
trial.quakeEnd=0
return
end
if type(a3)~="table"then return end
if kind=="Hazard"then local hid=a3.id or a3.hid or tostring(os.clock())trial.hazards[hid]=a3
elseif kind=="Resolve"then
if a3.hid then trial.hazards[a3.hid]=nil end
elseif kind=="Mote"then
if a3.index then
trial.takenMotes[a3.index]=true local padForMote=trial.layout and type(trial.layout.motes)=="table"and trial.layout.motes[a3.index]if padForMote then
trial.takenMotes[padForMote]=true
end
end
elseif kind=="Sink"and a3.index then
trial.padState[a3.index]=trial.padState[a3.index]or{}trial.padState[a3.index].sinkAt=a3.at or workspace:GetServerTimeNow()elseif kind=="Crumble"and a3.index then
trial.padState[a3.index]=trial.padState[a3.index]or{}trial.padState[a3.index].crumbleAt=a3.at or workspace:GetServerTimeNow()elseif kind=="Restore"and a3.index then
trial.padState[a3.index]=nil
elseif kind=="Reached"and(a3.furthest or a3.index)then local rIdx=tonumber(a3.furthest or a3.index)or 1
if rIdx>(trial.padIdx or 1)and not(trial.moteSet and trial.moteSet[trial.padIdx]and not trial.takenMotes[trial.padIdx])then
trial.padIdx=rIdx
end
elseif kind=="Gravity"then
trial.gravityEpoch=a3.epoch or workspace:GetServerTimeNow()elseif kind=="Course"then
trial.courseEpoch=a3.epoch or workspace:GetServerTimeNow()trial.ringIdx=1
elseif kind=="Ring"then local rIdx=tonumber(a3.index)or(trial.ringIdx or 1)trial.ringIdx=rIdx+1
elseif kind=="Shot"then local sid=a3.id or tostring(os.clock())trial.shots[sid]=a3
elseif kind=="Steer"then local s=a3.id and trial.shots[a3.id]if s then
if a3.p then s.p=a3.p end
if a3.v then s.v=a3.v end
if a3.at then s.at=a3.at end
end
elseif kind=="Struck"then
if a3.id then trial.shots[a3.id]=nil end
elseif kind=="Boulder"then
trial.boulderSeq=(trial.boulderSeq or 0)+1
trial.boulders[tostring(a3.at or os.clock()).."_"..tostring(trial.boulderSeq)]=a3
elseif kind=="Quake"then local at=tonumber(a3.at)or workspace:GetServerTimeNow()trial.quakeStart=at
trial.quakeEnd=at+(tonumber(a3.dur)or 1.5)elseif kind=="Duel"then
trial.engine="Duel"trial.duel=a3
elseif kind=="DuelAction"then
trial.engine="Duel"trial.duelAction=a3
elseif kind=="DuelPhase"then
trial.duelPhase=a3.phase
elseif kind=="DuelParried"then
trial.duelAction=nil
elseif kind=="Ask"and a3.from and a3.rel then local okBT,btMod=pcall(function()return require(ReplicatedStorage.Modules.BreakthroughTrials)end)if okBT and btMod then
 local want=nil
if a3.rel=="gen"and btMod.generates then
want=btMod.generates(a3.from)elseif a3.rel=="over"and btMod.overcomes then
want=btMod.overcomes(a3.from)elseif(a3.rel=="genBy"or a3.rel=="overBy")and trial.layout and type(trial.layout.circles)=="table"then local fn=(a3.rel=="genBy")and btMod.generates or btMod.overcomes
for _,c in ipairs(trial.layout.circles)do
if fn and fn(c.phase)==a3.from then
want=c.phase
break
end
end
end
trial.inkTargetPhase=want
end
elseif kind=="Answer"then
trial.inkTargetPhase=nil
elseif kind=="Dummy"then local d=trial.dummies[a3.index]if d then
if a3.openUntil and not a3.struck then
d.openUntil=a3.openUntil
elseif a3.struck then
d.openUntil=a3.openUntil or 0
end
if a3.broken then d.broken=true end
end
elseif kind=="Shatter"and type(a3.motes)=="table"then
trial.bloodMotes={}for mi,mp in ipairs(a3.motes)do
trial.bloodMotes[mi]={pos=toVec3(mp)or mp,taken=false}end
elseif kind=="Gathered"and a3.index and trial.bloodMotes and trial.bloodMotes[a3.index]then
trial.bloodMotes[a3.index].taken=true
elseif kind=="Reform"or kind=="Dawn"then
trial.bloodMotes=nil
elseif kind=="Ending"or kind=="Result"then
trial.active=false
setTrialBlock(trial,false)clearTrialFlightAttrs()end
end))do local savedT=getgenv().__TocSavedTrial local curIbt=lp:GetAttribute("InBreakthroughTrial")if savedT and curIbt~=nil and curIbt~=false and curIbt~=""and tostring(curIbt)==tostring(savedT.trialId)then
getgenv().__TocSavedTrial=nil
savedT.active=true
savedT.blocking=false
savedT.shots=savedT.shots or{}savedT.boulders=savedT.boulders or{}if type(savedT.layout)=="table"and type(savedT.layout.motes)=="table"then
savedT.moteSet=savedT.moteSet or{}savedT.takenMotes=savedT.takenMotes or{}for mi,pi in ipairs(savedT.layout.motes)do
savedT.moteSet[pi]=true
if savedT.takenMotes[mi]then savedT.takenMotes[pi]=true end
end
end
state.activeTrial=savedT
if state.running and state.autoBreakthrough then
state.statusText="Active Trial: "..tostring(savedT.trialId)startActiveTrialLoop(savedT)end
end
end
local function ensurePillBuff(statType,force)if not state.autoPills then return end
if not force and state.autoPausePills and not isActivelyTraining()then return end
if not force and os.clock()-state.lastPillCheck<5 then return end
state.lastPillCheck=os.clock()local wanted=getSelectedPill(statType)local activeBuffs=lp:FindFirstChild("ActiveBuffs")if wanted~="Auto"then
state.pillFallbackActive=state.pillFallbackActive or{}if activeBuffs then local wb=activeBuffs:FindFirstChild(wanted)if wb and(tonumber(wb:GetAttribute("RemainingTime"))or 0)>0 then
state.pillFallbackActive[statType]=nil
if state.autoPausePills then
syncAutoPausePills()end
if wb:GetAttribute("Paused")==true and R.SetPillPaused then
if firePillPause(wanted,false)then
state.autoPausedByScript[wanted]=nil
task.wait(0.15)end
end
return
end
end local okW,invW=safeInvoke(R.GetPillInventory,5.5)if okW and type(invW)=="table"and type(invW.owned)=="table"then
state.pillInvCache=invW
state.pillInvCacheAt=os.clock()if(tonumber(invW.owned[wanted])or 0)>0 then
state.pillFallbackActive[statType]=nil
if state.autoPausePills and activeBuffs then
for _,b in ipairs(activeBuffs:GetChildren())do
if b.Name~=wanted and(tonumber(b:GetAttribute("RemainingTime"))or 0)>0 and b:GetAttribute("Paused")~=true then
if firePillPause(b.Name,true)then
state.autoPausedByScript[b.Name]=true
end
end
end
end
R.ActivatePill:FireServer(wanted)task.wait(0.2)return
end
end
if not state.pillFallbackAuto then
return
end
state.pillFallbackActive[statType]=true
elseif state.pillFallbackActive and statType then
state.pillFallbackActive[statType]=nil
end local bestPausedName,bestPausedMult=nil,-1
if activeBuffs then
for _,b in ipairs(activeBuffs:GetChildren())do local rem=tonumber(b:GetAttribute("RemainingTime"))or 1
if rem>0 and pillMatchesStat(b,statType)then
if b:GetAttribute("Paused")~=true then
return
end local m=tonumber(b:GetAttribute("Multiplier"))or 1
if m>bestPausedMult then
bestPausedMult=m
bestPausedName=b.Name
end
end
end
end
if bestPausedName and R.SetPillPaused then
if state.autoAlchemyUsePills and R.AlchemyRequest then local gA0=getgenv and getgenv().__TocEnv local pickFn0=gA0 and gA0.pickBestAlchemyPillForStat local invFn0=gA0 and gA0.invokeAlchemy
if pickFn0 and invFn0 then local okAP0,bestAP0=pcall(pickFn0,statType,bestPausedMult)if okAP0 and type(bestAP0)=="table"and bestAP0.key then local okU0=pcall(invFn0,"Use",bestAP0.key)if okU0 then
state._alchemySnapAt=0
task.wait(0.2)return
end
end
end
end
if firePillPause(bestPausedName,false)then
state.autoPausedByScript[bestPausedName]=nil
task.wait(0.15)end
return
end local ok,inv=safeInvoke(R.GetPillInventory,5.5)if not ok or type(inv)~="table"or type(inv.owned)~="table"then return end
state.pillInvCache=inv
state.pillInvCacheAt=os.clock()local qR=lp.Stats and lp.Stats:FindFirstChild("QiRealm")and lp.Stats.QiRealm.Value or 0 local pR=lp.Stats and lp.Stats:FindFirstChild("PhysiqueRealm")and lp.Stats.PhysiqueRealm.Value or 0 local useTopFirst=(math.max(qR,pR)>=3)local fortuneCount=tonumber(inv.owned.FortunePill)or 0 local saveFortune=fortuneCount<=5 and not(state.bossRecovery~=nil and math.max(qR,pR)>=8)local order
if useTopFirst then
if saveFortune then
order=statType=="Physique"and{"MysticPill","FirePill","IcePill","FortunePill"}or{"MysticPill","LightningPill","JadePill","FortunePill"}else
order=statType=="Physique"and{"FortunePill","MysticPill","FirePill","IcePill"}or{"FortunePill","MysticPill","LightningPill","JadePill"}end
else
order=statType=="Physique"and{"FirePill","IcePill","MysticPill","FortunePill"}or{"LightningPill","JadePill","MysticPill","FortunePill"}end local bestBaseMult=0
for _,pillId in ipairs(order)do
if(tonumber(inv.owned[pillId])or 0)>0 then local pd=PILL_BY_ID[pillId]local bm=pd and tonumber(pd.mult)or 1.5
if bm>bestBaseMult then bestBaseMult=bm end
end
end
if state.autoAlchemyUsePills and R.AlchemyRequest then local gA=getgenv and getgenv().__TocEnv local pickFn=gA and gA.pickBestAlchemyPillForStat local invFn=gA and gA.invokeAlchemy
if pickFn and invFn then local okAP,bestAP=pcall(pickFn,statType,math.max(1.5,bestBaseMult))if okAP and type(bestAP)=="table"and bestAP.key then local okU=pcall(invFn,"Use",bestAP.key)if okU then
state._alchemySnapAt=0
task.wait(0.2)return
end
end
end
end
for _,pillId in ipairs(order)do
if(tonumber(inv.owned[pillId])or 0)>0 then
R.ActivatePill:FireServer(pillId)task.wait(0.2)return
end
end
end
local function tryBreakthrough(pathType)if not state.autoBreakthrough then return false end local wt=os.clock()while lp:GetAttribute("TrainingType")=="RootAwakening"and os.clock()-wt<5 do
task.wait(0.2)end local ok,info=getBreakthroughInfoCached(4.0)if not ok or type(info)~="table"then return false end local entry=info[pathType]if not entry then return false end local srvNow=workspace:GetServerTimeNow()
 local prevRealm=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(pathType.."Realm")and lp.Stats[pathType.."Realm"].Value or 0
if isInTrialOrBreakthrough()then
elseif pathType=="Qi"and entry.canBreakthrough~=true and lp:GetAttribute("YanluoJudgmentReady")==true and lp:GetAttribute("YanluoJudgmentReplay")~=true and lp:GetAttribute("InYanluoArena")==nil then local w1=workspace:FindFirstChild("World1")local yanNpc=w1 and w1:FindFirstChild("NPCs")and w1.NPCs:FindFirstChild("Abyssal Bone Patriarch, Yanluo")local yPrompt=yanNpc and yanNpc:FindFirstChild("YanluoJudgmentPrompt",true)
if yPrompt or(tonumber(entry.percent)or 0)>=1 then
leaveStation()state.statusText="Facing Yanluo's Judgment..."if ensureCaveState(true)then
if travelTo(Vector3.new(-24465,517,56))then
w1=workspace:FindFirstChild("World1")yanNpc=w1 and w1:FindFirstChild("NPCs")and w1.NPCs:FindFirstChild("Abyssal Bone Patriarch, Yanluo")yPrompt=yanNpc and yanNpc:FindFirstChild("YanluoJudgmentPrompt",true)if yPrompt and yPrompt.Enabled then
triggerPrompt(yPrompt)end
end
end
end
elseif type(lp:GetAttribute("SeekingTribulation"))=="string"then
leaveStation()seekAndAttemptTribulation(lp:GetAttribute("SeekingTribulation"))elseif entry.requiresTribulation==true and entry.canAttemptTribulation==true then
if entry.cooldownEndsAt and srvNow<entry.cooldownEndsAt then return false end
leaveStation()invalidateBreakthroughCache()seekAndAttemptTribulation(entry.tribulationId or "Mahayana")elseif entry.canBreakthrough==true then
if entry.cooldownEndsAt and srvNow<entry.cooldownEndsAt then
return false
end
leaveStation()invalidateBreakthroughCache()state.statusText="Breaking through ("..pathType..")!"R.RequestBreakthrough:FireServer(pathType)else
if pathType=="Qi"and(entry.percent or 0)>=1 then
if tostring(entry.nextRealm or "")=="Loose Immortal"then local msg=tostring(entry.reason or "").." "..tostring(entry.blockedMessage or "")if msg:lower():find("law",1,true)or msg:lower():find("path",1,true)or msg:lower():find("yanluo",1,true)then
state._needLooseGate=true
end
else
state._needLooseGate=false
end
elseif pathType=="Physique"and(entry.percent or 0)>=1 and tostring(entry.nextRealm or "")=="Undying Body"then
state._needUndyingGate=true
end
return false
end local btT0=os.clock()local t=os.clock()local sawStarted=false
while os.clock()-t<240 and state.running do
touchLoopBeat()local active=isInTrialOrBreakthrough()if active then sawStarted=true end local curRealm=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(pathType.."Realm")and lp.Stats[pathType.."Realm"].Value or 0
if curRealm>prevRealm and not active then
break
end
if not active and(sawStarted or os.clock()-t>8.0)then
break
end
task.wait(0.25)end
if state.activeTrial then
state.activeTrial.active=false
setTrialBlock(state.activeTrial,false)end
clearTrialFlightAttrs()task.wait(1.0)local newRealm=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(pathType.."Realm")and lp.Stats[pathType.."Realm"].Value or 0 local btOk=newRealm>prevRealm
diagLog("PROG","BREAKTHROUGH",{target=tostring(pathType),fromLv=prevRealm,toLv=newRealm,ok=btOk,sec=math.floor((os.clock()-btT0)*10)/10,reason=btOk and "ok"or(sawStarted and "trial_failed"or "no_start"),})return btOk
end
E.checkMerchantForManuals,E.ensurePillBuff,E.hasAffordableManualUpgrade,E.tryBreakthrough=checkMerchantForManuals,ensurePillBuff,hasAffordableManualUpgrade,tryBreakthrough

end)()
-- ===== part 7: toc_part7.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local HttpService,ReplicatedStorage=game:GetService("HttpService"),game:GetService("ReplicatedStorage")
local CHEST_TIER_DEFS,MAX_SURFACE_RADIUS,R,Remotes,SEA_Y,WORLD_CENTER,autoEquipBestTitle,buildNavExcludes,diagEnsureState,diagFlush=E.CHEST_TIER_DEFS,E.MAX_SURFACE_RADIUS,E.R,E.Remotes,E.SEA_Y,E.WORLD_CENTER,E.autoEquipBestTitle,E.buildNavExcludes,E.diagEnsureState,E.diagFlush
local diagGetPaths,diagLog,diagLoopPercentiles,ensureCaveState,ensureFlight,finishDialogue,getChar,getDangerMobs,getMobPos,isCavePos=E.diagGetPaths,E.diagLog,E.diagLoopPercentiles,E.ensureCaveState,E.ensureFlight,E.finishDialogue,E.getChar,E.getDangerMobs,E.getMobPos,E.isCavePos
local isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,leaveStation,lp,pickClearApproachPos,rayCollidable,rayFloor,resolvePath,safeInvoke=E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.leaveStation,E.lp,E.pickClearApproachPos,E.rayCollidable,E.rayFloor,E.resolvePath,E.safeInvoke
local state,toVec3,touchLoopBeat,travelTo,triggerPrompt=E.state,E.toVec3,E.touchLoopBeat,E.travelTo,E.triggerPrompt
local function isReqUnlocked(curR,curS,curV,reqR,reqS,reqV)reqR=tonumber(reqR)or 0
if curR>reqR then return true end
if curR<reqR then return false end
reqS=tonumber(reqS)if reqS then return curS>=reqS end
reqV=tonumber(reqV)or 0
return reqV<=0 or curV>=reqV
end
local function diagFmtNum(n)n=tonumber(n)or 0
if n<0 then n=0 end
if n>=1e33 then return string.format("%.1fDc",n/1e33)end
if n>=1e30 then return string.format("%.1fNo",n/1e30)end
if n>=1e27 then return string.format("%.1fOc",n/1e27)end
if n>=1e24 then return string.format("%.1fSp",n/1e24)end
if n>=1e21 then return string.format("%.1fSx",n/1e21)end
if n>=1e18 then return string.format("%.1fQi",n/1e18)end
if n>=1e15 then return string.format("%.1fQa",n/1e15)end
if n>=1e12 then return string.format("%.1fT",n/1e12)end
if n>=1e9 then return string.format("%.1fB",n/1e9)end
if n>=1e6 then return string.format("%.1fM",n/1e6)end
if n>=1e3 then return string.format("%.1fK",n/1e3)end
return tostring(math.floor(n))end
local function diagBuildSummary()diagFlush(true)local d=diagEnsureState()local now=os.clock()local up=math.max(1,math.floor(now-(d.startedAt or now)))local pMain=diagGetPaths()local szKB=math.floor(((d.fileBytes or 0)/1024)*10)/10 local szStr=szKB>=1024 and string.format("%.2f MB",szKB/1024)or string.format("%.1f KB",szKB)local c=d.counts or{}local bVerS=tostring((getgenv and getgenv().__TocBuildVer)or "dev")local hrsS=math.max(0.01,up/3600)
 local lp50S,lp95S=diagLoopPercentiles(d)local pTrS=d.pillTrainSec or 0 local pTotS=pTrS+(d.pillNoPillSec or 0)local pEffS=pTotS>0 and math.floor((100*pTrS)/pTotS)or 100 local lines={string.format("=== TOC Auto Quest Diagnostics Summary (Ver: %s | Uptime: %dm%02ds | File: %s [%s]) ===",bVerS,math.floor(up/60),up%60,pMain,szStr),
string.format("KPI: Ess/hr=%.0f | Jade/hr=%.1f | Kills/hr=%.1f | PillEff=%d%% (waste=%ds) | LoopP50=%.1fms P95=%.1fms | Mem=%dKB",(c._soulEssGain or 0)/hrsS,(c._jadeGain or 0)/hrsS,(c.COMBAT_KILL or 0)/hrsS,pEffS,d.pillWasteSec or 0,lp50S,lp95S,math.floor(collectgarbage("count"))),string.format("MOVE: Stuck=%d | IdleStall=%d | FlyLoop=%d | FlyFlap=%d | TravelFail=%d | TravelSlow=%d | WarpOK=%d | WarpMiss=%d",
c.STUCK_POCKET or 0,c.IDLE_STALL or 0,c.FLIGHT_LOOP or 0,c.FLIGHT_FLAP or 0,c.TRAVEL_FAIL or 0,c.TRAVEL_SLOW or 0,c.WARP_OK or 0,c.WARP_MISS or 0),string.format("COMBAT: HeavyHit=%d | BossStall=%d | BossRetreat=%d | BossDeath=%d | KiteDrop=%d | RiftEnter=%d | ManaGuard=%d | SkReject=%d",c.HEAVY_HIT or 0,c.BOSS_STALL or 0,c.BOSS_RETREAT or 0,c.BOSS_DEATH or 0,c.AERIAL_KITE_DROP or 0,c.RIFT_ENTER or 0,c.MANA_GUARD or 0,c.SKILL_REJECT or 0),
string.format("SOUL: Proj=%d | Guided=%d | Failed=%d | SoulStuck=%d | Rescue=%d | ReturnRemote=%d | EssGain=+%d",c.SOUL_PROJECT or 0,c.SOUL_FERRY_OK or 0,c.SOUL_FERRY_FAIL or 0,c.SOUL_STUCK or 0,c.SOUL_RESCUE or 0,c.SOUL_RETURN_REMOTE or 0,c._soulEssGain or 0),string.format("ECON: Jade=%d (+%d/-%d) | ShopOK=%d | ShopFail=%d | Craft=%d | Refine=%dok/%dfail | Salvage=%d",
(lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value))or 0,c._jadeGain or 0,c._jadeSpent or 0,c.SHOP_BUY or 0,c.SHOP_FAIL or 0,c.FORGE_CRAFT or 0,c.FORGE_REFINE_OK or 0,c.FORGE_REFINE_FAIL or 0,c._salvageTotal or 0),string.format("PERF: WastedTrips=%d (%.0fs) | ManaGuard=%.0fs | RemoteSlow=%d | Kills=%d",c.WASTED_TRIP or 0,c._wastedTripSec or 0,c._manaGuardSec or 0,c.REMOTE_SLOW or 0,c.COMBAT_KILL or 0),
string.format("SYS: Watchdog=%d | RemoteTimeout=%d | RemoteErr=%d | LuaErr=%d",c.WATCHDOG_RESTART or 0,c.REMOTE_TIMEOUT or 0,c.REMOTE_ERR or 0,c.LUA_ERR or 0),}local phCopy={}local totalPh=0
for k,v in pairs(d.phases or{})do phCopy[k] =v;totalPh+=v end
if d.curPhase then local dt=now-(d.curPhaseAt or now)phCopy[d.curPhase]=(phCopy[d.curPhase]or 0)+dt
totalPh+=dt
end
if totalPh>0 then local pList={}for k,v in pairs(phCopy)do table.insert(pList,{k =k,v =v})end
table.sort(pList,function(a,b)return a.v>b.v end)
 local pParts={}for _,it in ipairs(pList)do
table.insert(pParts,string.format("%s %.0fs (%.0f%%)",it.k,it.v,100*it.v/totalPh))end
table.insert(lines,"PHASES: "..table.concat(pParts," | "))end local sinkRows,sinkTotal={},0
for sk,sv in pairs(d.statusSecs or{})do
if sv>=2 then table.insert(sinkRows,{k=sk,v=sv});sinkTotal+=sv end
end
if #sinkRows>0 and sinkTotal>0 then
table.sort(sinkRows,function(a,b)return a.v>b.v end)table.insert(lines,"[TOP TIME SINKS (status | sec | %)]")for i =1,math.min(#sinkRows,8)do
table.insert(lines,string.format("  #%-2d %-46s %4.0fs (%2.0f%%)",i,sinkRows[i].k,sinkRows[i].v,100*sinkRows[i].v/sinkTotal))end
end local kRows={}for mk,ks in pairs(d.killStats or{})do
if ks.kills>0 then table.insert(kRows,{mk=mk,ks=ks})end
end
if #kRows>0 then
table.sort(kRows,function(a,b)return a.ks.secSum>b.ks.secSum end)table.insert(lines,"[COMBAT TTK (mob | kills | avgSec | totalSec)]")for i =1,math.min(#kRows,6)do
 local ks=kRows[i].ks
table.insert(lines,string.format("  %-24s x%-3d avg=%4.1fs total=%.0fs",kRows[i].mk,ks.kills,ks.secSum/math.max(1,ks.kills),ks.secSum))end
end
if #(d.hotspots or{})>0 then local hsList={table.unpack(d.hotspots)}table.sort(hsList,function(a,b)return a.count>b.count end)table.insert(lines,"[TOP STUCK / FAIL HOTSPOTS]")for i =1,math.min(#hsList,10)do
 local hsItem=hsList[i]table.insert(lines,string.format("  #%d x%d [%s] (%d,%d,%d) %s | blk=%s | %s",i,hsItem.count,hsItem.zone,math.floor(hsItem.v3.X),math.floor(hsItem.v3.Y),math.floor(hsItem.v3.Z),tostring(hsItem.lastKind),tostring(hsItem.blk or "none"),tostring(hsItem.lastStatus):sub(1,50)))end
end local skRows={}for sk,stS in pairs(d.skillStats or{})do
if stS.casts>0 or stS.rejects>0 then
table.insert(skRows,{sk=sk,st=stS})end
end
if #skRows>0 then
table.sort(skRows,function(a,b)return(a.st.casts+a.st.rejects)>(b.st.casts+b.st.rejects)end)table.insert(lines,"[SKILL SCORECARD (casts | rej% | avgQi | lowManaWaste | topRej)]")for i =1,math.min(#skRows,10)do
 local it=skRows[i]local s=it.st local rejPct=math.floor((s.rejects/math.max(1,s.casts+s.rejects))*100)local avgQi=s.qiUsed/math.max(1,s.casts)local avgDmg=s.dmgSamples>0 and(s.dmgSum/s.dmgSamples)or 0 local topR,topRC="-",0
for rk,rc in pairs(s.reasons or{})do if rc>topRC then topRC =rc;topR =rk end end
table.insert(lines,string.format("  %-18s c=%d rej=%d(%d%%) qi=%s dmg=%s lowM=%d [%s]",it.sk,s.casts,s.rejects,rejPct,diagFmtNum(avgQi),diagFmtNum(avgDmg),s.manaWastes,topR))end
end local rRows={}for rk,rs in pairs(d.routeStats or{})do
if rs.legs>0 then table.insert(rRows,{rk=rk,rs=rs})end
end
if #rRows>0 then
table.sort(rRows,function(a,b)return(a.rs.secSum/math.max(1,a.rs.legs))>(b.rs.secSum/math.max(1,b.rs.legs))end)table.insert(lines,"[MOVEMENT ROUTES (legs | avgSec | avgEff% | loops | fails)]")for i =1,math.min(#rRows,8)do
 local it=rRows[i]local rs=it.rs
table.insert(lines,string.format("  %-26s x%d avg=%.1fs eff=%d%% loops=%d fails=%d",it.rk,rs.legs,rs.secSum/rs.legs,math.floor((rs.effSum/rs.legs)*100),rs.loops,rs.fails))end
end
if #(d.recent or{})>0 then
table.insert(lines,"[RECENT ANOMALIES]")local sIdx=math.max(1,#d.recent-11)for i =sIdx,#d.recent do
table.insert(lines,"  "..d.recent[i])end
end
return table.concat(lines,"\n")end
do local gEnvD2=getgenv and getgenv().__TocEnv
if gEnvD2 then
gEnvD2.diagBuildSummary=diagBuildSummary
end
end
local function hasTrainingTool(toolName)local c=lp.Character
return(lp.Backpack and lp.Backpack:FindFirstChild(toolName)~=nil)or(c and c:FindFirstChild(toolName)~=nil)end
local function buildZoneRayExcludes()local _,groundEx=buildNavExcludes()local mapTerrain=workspace:FindFirstChild("Map")and workspace.Map:FindFirstChild("Terrain")if mapTerrain and mapTerrain:FindFirstChild("Foliages")then
table.insert(groundEx,mapTerrain.Foliages)end
return groundEx
end
local function findQiAreaPart(areaName)if not areaName then return nil end local w1=workspace:FindFirstChild("World1")if not w1 then return nil end
for _,folderName in ipairs({"QiAreas","PhysiqueAreas"})do local qa=w1:FindFirstChild(folderName)if qa then local exact=qa:FindFirstChild(areaName)if exact and exact:IsA("BasePart")then return exact end
for _,ch in ipairs(qa:GetChildren())do
if ch:IsA("BasePart")and(ch.Name==areaName or ch:GetAttribute("FollowsPlaced")==areaName)then
return ch
end
end
end
end
return nil
end
local function rayZoneSurface(wx,topY,botY,wz,baseEx)local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude
rp.IgnoreWater=false local ex=baseEx and{table.unpack(baseEx)}or buildZoneRayExcludes()local dir=Vector3.new(0,botY-topY,0)local origin=Vector3.new(wx,topY,wz)for _ =1,10 do
rp.FilterDescendantsInstances=ex local hit=workspace:Raycast(origin,dir,rp)if not hit then break end local inst=hit.Instance local nm=inst.Name local lowFull=inst:GetFullName():lower()local isClutter=nm=="LocalWaterRunningSupport"or nm=="LocalAirWalkSupport"or lowFull:find("lily",1,true)~=nil or lowFull:find("flower",1,true)~=nil
or lowFull:find("foliage",1,true)~=nil or lowFull:find("spruce",1,true)~=nil
if not isClutter and(hit.Material==Enum.Material.Water or inst.CanCollide)then
return hit,ex
end
table.insert(ex,inst)end
return nil,ex
end
local function isOpenSkyStandable(worldPos)if not worldPos then return false end local groundEx=buildZoneRayExcludes()
 local inCave=isCavePos(worldPos)if inCave then
if rayCollidable(worldPos+Vector3.new(0,1.8,0),Vector3.new(0,6.2,0),groundEx)~=nil then
return false
end local fl=rayFloor(worldPos+Vector3.new(0,4,0),-18,groundEx)return fl~=nil and fl.Position.Y>=475
end
if rayCollidable(worldPos+Vector3.new(0,2.2,0),Vector3.new(0,260,0),groundEx)~=nil then
return false
end local fl=rayFloor(worldPos+Vector3.new(0,4,0),-18,groundEx)if fl then return true end
return math.abs(worldPos.Y-SEA_Y)<=6
end
local function isPointInsideZone(worldPos,zoneInfo,margin)if not worldPos or not zoneInfo then return false end
margin=margin or 0
if zoneInfo.isRing and zoneInfo.ringCenter then local rc=zoneInfo.ringCenter local d=Vector2.new(worldPos.X-rc.X,worldPos.Z-rc.Z).Magnitude local rIn=(zoneInfo.ringInner or 6000)+margin local rOut=math.min((zoneInfo.ringOuter or 7000)-margin,6940)return d>=rIn and d<=rOut and math.abs(worldPos.Y-SEA_Y)<=45
end local part=findQiAreaPart(zoneInfo.areaName or zoneInfo.stationType)if part then local rel=part.CFrame:PointToObjectSpace(worldPos)local h=part.Size*0.5
return math.abs(rel.X)<=math.max(1,h.X-margin)and math.abs(rel.Y)<=math.max(1,h.Y-margin)and math.abs(rel.Z)<=math.max(1,h.Z-margin)end
if zoneInfo.centerPos and zoneInfo.zoneSize then local c,h=zoneInfo.centerPos,zoneInfo.zoneSize*0.5
return math.abs(worldPos.X-c.X)<=math.max(1,h.X-margin)and math.abs(worldPos.Y-c.Y)<=math.max(1,h.Y-margin)and math.abs(worldPos.Z-c.Z)<=math.max(1,h.Z-margin)end
return false
end
local function isCurrentlyInTargetZone(pos,zoneInfo,statCap)if not pos or not zoneInfo then return false end
if not isOpenSkyStandable(pos)then return false end local isPhy=(statCap=="Physique")
 local multAttr=isPhy and "CurrentPhysiqueAreaMultiplier"or "CurrentQiAreaMultiplier"local nameAttr=isPhy and "CurrentPhysiqueAreaName"or "CurrentQiAreaName"local activeMult=tonumber(lp:GetAttribute(multAttr))or 1 local activeName=lp:GetAttribute(nameAttr)local targetName=zoneInfo.areaName or zoneInfo.stationType
if zoneInfo.mult and zoneInfo.mult>1 and activeMult>=zoneInfo.mult
and(not targetName or not activeName or activeName==targetName)then
return true
end
return isPointInsideZone(pos,zoneInfo,4)end
local function resolveZoneStandPos(zoneInfo,refPos,avoidPosList)if not zoneInfo then return refPos end local function notAvoided(p)if not avoidPosList or #avoidPosList==0 then return true end
for _,ap in ipairs(avoidPosList)do
if Vector2.new(p.X-ap.X,p.Z-ap.Z).Magnitude<26 then
return false
end
end
return true
end
if zoneInfo.isRing and zoneInfo.ringCenter then local rc=zoneInfo.ringCenter local rIn=tonumber(zoneInfo.ringInner)or 6000 local rOut=math.min(tonumber(zoneInfo.ringOuter)or 7000,6940)local flat=refPos and Vector3.new(refPos.X-rc.X,0,refPos.Z-rc.Z)or Vector3.new(1,0,0)local d=flat.Magnitude local dir=d>1 and flat.Unit or Vector3.new(1,0,0)if refPos and d>=rIn+40 and d<=rOut-40 and isOpenSkyStandable(refPos)and notAvoided(refPos)then
return Vector3.new(refPos.X,SEA_Y+2,refPos.Z)end local rTarget
if d<rIn+40 then
rTarget=math.min(rOut-120,rIn+220)else
rTarget=math.max(rIn+120,rOut-220)end
if avoidPosList and #avoidPosList>0 then local aAng=(#avoidPosList*0.55)local cs,sn=math.cos(aAng),math.sin(aAng)dir=Vector3.new(dir.X*cs-dir.Z*sn,0,dir.X*sn+dir.Z*cs).Unit
end
return Vector3.new(rc.X,SEA_Y+2,rc.Z)+dir*rTarget
end
if refPos and isPointInsideZone(refPos,zoneInfo,6)and isOpenSkyStandable(refPos)and notAvoided(refPos)then
return refPos
end local part=findQiAreaPart(zoneInfo.areaName or zoneInfo.stationType)if part then local h=part.Size*0.5 local groundEx=buildZoneRayExcludes()local dangers=getDangerMobs(nil)local inCavePart=isCavePos(part.Position)local ceilLim=inCavePart and 6.5 or 240 local margin=math.min(10,h.X*0.22,h.Z*0.22)local spanX,spanZ=math.max(4,h.X-margin),math.max(4,h.Z-margin)local stepX,stepZ=math.max(10,spanX/4),math.max(10,spanZ/4)
 local topY=inCavePart and(part.Position.Y+math.min(h.Y,22))or math.max(part.Position.Y+h.Y+140,520)if(zoneInfo.areaName or zoneInfo.stationType)=="Hall of the Ten Courts"then
topY=math.min(topY,536)end local botY=part.Position.Y-h.Y-25 local bestPos,bestScore=nil,-math.huge local bestLoosePos,bestLooseScore=nil,-math.huge local skyOffsets={Vector3.zero,Vector3.new(7,0,0),Vector3.new(-7,0,0),Vector3.new(0,0,7),Vector3.new(0,0,-7),}local function evalLocal(lx,lz)local wp=part.CFrame:PointToWorldSpace(Vector3.new(lx,0,lz))local hit,hitEx=rayZoneSurface(wp.X,topY,botY,wp.Z,groundEx)
if not hit or hit.Normal.Y<0.72 then return end
if inCavePart and hit.Position.Y<475 then return end local sp=hit.Position+Vector3.new(0,3.2,0)if not isPointInsideZone(sp,zoneInfo,6)or not notAvoided(sp)then return end
for _,dg in ipairs(dangers)do
if dg.rank=="SuperBoss"and(dg.pos-sp).Magnitude<=245 then return end
end local isSolid=(hit.Material~=Enum.Material.Water)local distRef=refPos and Vector2.new(sp.X-refPos.X,sp.Z-refPos.Z).Magnitude or 0 local score=(isSolid and 160 or 0)+hit.Normal.Y*60+(hit.Normal.Y>=0.92 and 25 or 0)
-(sp.Y-(part.Position.Y-h.Y))*0.40-distRef*0.25
if rayCollidable(sp+Vector3.new(0,2.2,0),Vector3.new(0,ceilLim,0),hitEx)~=nil then return end
if score>bestLooseScore then
bestLooseScore=score
bestLoosePos=sp
end
if hit.Normal.Y<0.84 then return end
for i =2,#skyOffsets do
if rayCollidable(sp+skyOffsets[i]+Vector3.new(0,2.4,0),Vector3.new(0,ceilLim,0),hitEx)~=nil then
return
end
end
if score>bestScore then
bestScore=score
bestPos=sp
end
end
evalLocal(0,0)for lx =-spanX,spanX,stepX do
for lz =-spanZ,spanZ,stepZ do
evalLocal(lx,lz)end
end
if bestPos or bestLoosePos then return bestPos or bestLoosePos end
end local cPos=zoneInfo.centerPos or zoneInfo.pos local sz=zoneInfo.zoneSize
if cPos and sz then local halfMin=math.min(sz.X,sz.Z)*0.5
if halfMin>=50 and refPos then local flat=Vector3.new(refPos.X-cPos.X,0,refPos.Z-cPos.Z)if flat.Magnitude>5 then local approach=cPos+flat.Unit*math.clamp(halfMin*0.45,25,130)return Vector3.new(approach.X,math.max(SEA_Y+6,cPos.Y),approach.Z)end
end
end
return cPos
end
local function getUnlockedStations(statType,filterSet,allowZones,superRad)if allowZones==nil then allowZones=(filterSet==nil)end local superLim=superRad or 210 local statsF=lp:FindFirstChild("Stats")local curRealm=statsF and statsF:FindFirstChild(statType.."Realm")and statsF[statType.."Realm"].Value or 0 local curStage=lp:GetAttribute(statType.."Stage")or 1
 local curVal=statsF and statsF:FindFirstChild(statType)and tonumber(statsF[statType].Value)or 0
state.knownStations=state.knownStations or{}state.knownStations[statType]=state.knownStations[statType]or{}state.stationSkipUntil=state.stationSkipUntil or{}local cache=state.knownStations[statType]local skipMap=state.stationSkipUntil local candidates,safeLoadedTypes,anyLoadedTypes={},{},{}local _,_,hrpNow=getChar()local refPos=hrpNow and hrpNow.Position local dangers=getDangerMobs(nil)local nowClk=os.clock()local function isNearSuper(pos)
if not pos then return false end
for _,dg in ipairs(dangers)do
if dg.rank=="SuperBoss"and(dg.pos-pos).Magnitude<=superLim then
return true
end
end
return false
end local function makeSkipKey(prefix,name,pos)if pos then
return string.format("%s:%s@%d,%d",prefix,tostring(name),math.floor(pos.X+0.5),math.floor(pos.Z+0.5))end
return prefix..":"..tostring(name)end local world=workspace:FindFirstChild("World1")
 local stations=world and world:FindFirstChild("TrainingStations")if stations then
for _,d in ipairs(stations:GetDescendants())do
if d:IsA("ProximityPrompt")and d.Parent then local p=d.Parent local stType=p:GetAttribute("StationType")local stStat=p:GetAttribute("StationStat")if stType and stStat==statType then local reqRealm=p:GetAttribute("StationRealm")or 0 local reqStage=p:GetAttribute("RequiredStage")or 1 local mult=p:GetAttribute("StationMultiplier")or 1 local pos=p:IsA("BasePart")and p.Position or p:GetPivot().Position local nearSup=isNearSuper(pos)
 local prev=cache[stType]if not prev or mult>(prev.mult or 0)or(mult==(prev.mult or 0)and not nearSup)then
cache[stType]={stationType=stType,mult=mult,reqR=reqRealm,reqS=reqStage,pos=pos,inCave=isCavePos(pos),}end
if(not filterSet or filterSet[stType])and isReqUnlocked(curRealm,curStage,curVal,reqRealm,reqStage,0)then
anyLoadedTypes[stType]=true
if not nearSup then safeLoadedTypes[stType]=true end local sk=makeSkipKey("S",stType,pos)local isSk=(not filterSet)and(nearSup or(skipMap[sk]or 0)>nowClk)table.insert(candidates,{prompt=d,stationType=stType,mult=mult,pos=pos,inCave=isCavePos(pos),nearSuperBoss=nearSup,skipKey=sk,skipped=isSk,})end
end
end
end
end local cat=ReplicatedStorage:FindFirstChild("TrainingStationCatalog")if cat then local catBest={}for _,cfg in ipairs(cat:GetChildren())do local stType=cfg:GetAttribute("StationType")local stStat=cfg:GetAttribute("Stat")or cfg:GetAttribute("RealmType")if stType and stStat==statType and not safeLoadedTypes[stType]and(not filterSet or filterSet[stType])then local reqR=cfg:GetAttribute("Realm")or 0 local reqS=cfg:GetAttribute("Stage")
 local reqV=cfg:GetAttribute("RequiredStat")or 0 local mult=cfg:GetAttribute("Multiplier")or 1 local pos=toVec3(cfg:GetAttribute("Position"))if pos and isReqUnlocked(curRealm,curStage,curVal,reqR,reqS,reqV)then local cave=isCavePos(pos)local nearSup=isNearSuper(pos)local sk=makeSkipKey("S",stType,pos)local isSk=(not filterSet)and(nearSup or(skipMap[sk]or 0)>nowClk)local prev=catBest[stType]local dNew=refPos and(pos-refPos).Magnitude or 0
 local dPrev=prev and refPos and(prev.pos-refPos).Magnitude or math.huge local betterSafe=prev and(not isSk and prev.skipped)local sameSafe=prev and(isSk==prev.skipped)if not prev or mult>prev.mult or(mult==prev.mult and(betterSafe or(sameSafe and((not cave and prev.inCave)or(cave==prev.inCave and dNew<dPrev)))))then
catBest[stType]={stationType=stType,mult=mult,pos=pos,inCave=cave,catalog=true,nearSuperBoss=nearSup,skipKey=sk,skipped=isSk,}end
end
end
end
for stType,item in pairs(catBest)do
if not(anyLoadedTypes[stType]and item.skipped)then
anyLoadedTypes[stType]=true
table.insert(candidates,item)end
end
end
for stType,info in pairs(cache)do
if not anyLoadedTypes[stType]and(not filterSet or filterSet[stType])then
if isReqUnlocked(curRealm,curStage,curVal,info.reqR or 0,info.reqS or 1,0)then local nearSup=isNearSuper(info.pos)local sk=makeSkipKey("S",stType,info.pos)local isSk=(not filterSet)and(nearSup or(skipMap[sk]or 0)>nowClk)table.insert(candidates,{prompt=nil,stationType=stType,mult=info.mult,pos=info.pos,inCave=info.inCave,cached=true,nearSuperBoss=nearSup,skipKey=sk,skipped=isSk,})end
end
end
if allowZones or filterSet then local toolName=statType=="Qi"and "Qi Gathering"or "Body Tempering"local qiSense=ReplicatedStorage:FindFirstChild("QiSense")local places=qiSense and qiSense:FindFirstChild("Places")if places and(statType~="Qi"or curRealm>=1)and(hasTrainingTool(toolName)or curRealm>=1)then
for _,pl in ipairs(places:GetChildren())do
if pl:GetAttribute("Kind")=="Zone"and pl:GetAttribute("Stat")==statType then local zn=pl:GetAttribute("Name")or pl.Name
if(allowZones or(filterSet and filterSet[zn]))and isReqUnlocked(curRealm,curStage,curVal,pl:GetAttribute("Realm")or 0,pl:GetAttribute("Stage"),pl:GetAttribute("RequiredStat")or 0)then local cPos=toVec3(pl:GetAttribute("Position"))local zSize=toVec3(pl:GetAttribute("Size"))local rc=toVec3(pl:GetAttribute("RingCenter"))local rIn=tonumber(pl:GetAttribute("RingInner"))or 6000 local rOut=tonumber(pl:GetAttribute("RingOuter"))or 7000 local zMeta={
isZone=true,isRing=(rc~=nil),areaName=zn,stationType=zn,toolName=toolName,mult=tonumber(pl:GetAttribute("Multiplier"))or 1,centerPos=cPos,zoneSize=zSize,ringCenter=rc,ringInner=rIn,ringOuter=rOut,}local pos=resolveZoneStandPos(zMeta,refPos,nil)if pos then local nearSup=isNearSuper(pos)local canPreClearBoss=false
if zn=="Hall of the Ten Courts"and nearSup then local _,myHum=getChar()local crFn=getgenv and getgenv().__TocCombatReadiness
if myHum and crFn then
for _,dg in ipairs(dangers)do
if dg.mob and(dg.mob:GetAttribute("MobId")=="YanluoKing"or dg.mob.Name:find("Yanluo"))then
if crFn(dg.mob,myHum)then canPreClearBoss=true end
end
end
else
canPreClearBoss=true
end
end local sk=makeSkipKey("Z",zn,nil)local isSk=(not filterSet)and((nearSup and not canPreClearBoss)or(skipMap[sk]or 0)>nowClk)zMeta.pos=pos
zMeta.inCave=isCavePos(pos)zMeta.nearSuperBoss=nearSup
zMeta.skipKey=sk
zMeta.skipped=isSk
table.insert(candidates,zMeta)end
end
end
end
end
end
table.sort(candidates,function(a,b)if(a.skipped==true)~=(b.skipped==true)then return not a.skipped end
if a.mult~=b.mult then return a.mult>b.mult end
if(a.inCave==true)~=(b.inCave==true)then return not a.inCave end
if(a.prompt~=nil)~=(b.prompt~=nil)then return a.prompt~=nil end
if refPos and a.pos and b.pos then
return(a.pos-refPos).Magnitude<(b.pos-refPos).Magnitude
end
return false
end)return candidates
end
local function pickFastestStatToFarm(bInfo)if type(bInfo)~="table"then return "physique"end local q,p=bInfo.Qi,bInfo.Physique
 local qRealm=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and lp.Stats.QiRealm.Value or 0 local pRealm=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("PhysiqueRealm")and lp.Stats.PhysiqueRealm.Value or 0 local qReadyAmount=q and q.cost and(q.currentAmount or 0)>=q.cost local pReadyAmount=p and p.cost and(p.currentAmount or 0)>=p.cost
if qReadyAmount and not pReadyAmount then
return "physique"end
if pReadyAmount and not qReadyAmount then
return "qi"end
if q and q.requiredPhysiqueRealm and pRealm<q.requiredPhysiqueRealm and(q.percent or 0)>=0.99 then
return "physique"end
if p and p.requiredQiRealm and qRealm<p.requiredQiRealm and(p.percent or 0)>=0.99 then
return "qi"end
if q and not q.cost and p and not p.cost then local qCur=tonumber(q.currentAmount)or 0 local pCur=tonumber(p.currentAmount)or 0
return(qCur<=pCur)and "qi"or "physique"end
if q and not q.cost then return "physique"end
if p and not p.cost then return "qi"end local qSt=getUnlockedStations("Qi")[1]
 local pSt=getUnlockedStations("Physique")[1]local statsF=lp:FindFirstChild("Stats")local qAreaMult=math.max(1,tonumber(lp:GetAttribute("CurrentQiAreaMultiplier"))or 1)local pAreaMult=math.max(1,tonumber(lp:GetAttribute("CurrentPhysiqueAreaMultiplier"))or 1)local qGain=(statsF and statsF:FindFirstChild("TotalQiGain")and tonumber(statsF.TotalQiGain.Value)or 1)/qAreaMult
 local pGain=(statsF and statsF:FindFirstChild("TotalPhysiqueGain")and tonumber(statsF.TotalPhysiqueGain.Value)or 1)/pAreaMult local qRem=q and math.max(0,(q.cost or 1)-(q.currentAmount or 0))or math.huge local pRem=p and math.max(0,(p.cost or 1)-(p.currentAmount or 0))or math.huge local qEta=qRem/math.max(1,qGain*(qSt and qSt.mult or 1))local pEta=pRem/math.max(1,pGain*(pSt and pSt.mult or 1))return(qEta<=pEta)and "qi"or "physique"end
local BOSS_DROP_DEFS={{mob="HeartDemon",name="Heart Demon",tier="SuperBoss",cave=false,defaultOn=true,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(-1712,152,-386),titles={"UnshakenDaoHeart"},skills={"RiftSlash","DharmaAvatar","RiftTear"},blood={"HeartDemon","WhiteTiger","AzureDragon"},relics={"HeartDemonMirror","DaoHeartLotus"}},
{mob="AzureDragon",name="Qinglong, Azure Dragon",tier="SuperBoss",cave=false,defaultOn=true,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(1002,94,-60),titles={"AzureDragonSlayer"},skills={"HeavenlyThunder","AzureSword"},blood={"AzureDragon","VermillionBird"},relics={"AzureDragonPearl","ReverseDragonScale"}},
{mob="YanluoKing",name="Yanluo, King of Ten Courts",tier="SuperBoss",cave=true,defaultOn=true,minHpRatio=0.22,cd=8,fallbackPos=Vector3.new(-25420,524,480),summonKey="NineBendsGrotto/YanluoKingSpawn",skills={"BonePatriarchPalm","SoulReap"},relics={"JudgesBrush","LifeDeathLedger"}},
{mob="SwordPatriarch",name="Zhenyu, Sword Patriarch",tier="Boss",cave=false,defaultOn=true,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(1000,93,-124),skills={"FloatingSword"},blood={"Celestial","AzureDragon","WhiteTiger","VermillionBird"}},{mob="PuppetMaster",name="Puppet Master",tier="Boss",cave=true,wardBoss=true,defaultOn=false,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(-24790,509,1270),titles={"PuppetBreaker"}},
{mob="Xuemang",name="Canglan, Sea Serpent",variants={"SeaSerpent","XuemangGrotto"},tier="SuperBoss",cave=true,defaultOn=true,minHpRatio=0.22,cd=8,fallbackPos=Vector3.new(-24470,518,250),titles={"BloodMistSlayer"},blood={"BloodMistPython","VermillionBird","TideStalker"}},
{mob="SwordMasterBao",name="Swordmaster, Bao",tier="Boss",cave=false,defaultOn=true,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(1236,232,-232),titles={"SwordHeart"},blood={"WhiteTiger","Celestial","NineTailedFox"}},{mob="WhiteImpermanence",name="White Impermanence, Xie Bi'an",tier="MiniBoss",cave=true,defaultOn=false,minHpRatio=0.25,cd=30,fallbackPos=Vector3.new(-25385,526,650),titles={"Impermanence"}},
{mob="BlackImpermanence",name="Black Impermanence, Fan Wujiu",tier="MiniBoss",cave=true,defaultOn=false,minHpRatio=0.25,cd=30,fallbackPos=Vector3.new(-25375,526,650),titles={"Impermanence"}},{mob="TideStalker",name="Tide Stalker",tier="MiniBoss",cave=true,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(-23770,532,700),titles={"TideWalker"},blood={"TideStalker"}},
{mob="GiftedSwordDisciple",name="Gifted Sword Disciple",tier="MiniBoss",cave=false,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(1001,108,108),titles={"SwordHeart"},blood={"Celestial"}},{mob="BloodMistPython",name="Blood Mist Python",tier="MiniBoss",cave=true,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(-23355,556,490),blood={"BloodMistPython"}},
{mob="SpiritWolf",name="Corrupted Sword Wolf",tier="MiniBoss",cave=false,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(-1006,66,275),titles={"LoneWolf"},blood={"SpiritWolf","NineTailedFox"}},{mob="RogueSectLeader",name="Rogue Sect Leader",tier="MiniBoss",cave=false,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(-214,103,-334),onlyMissing=true,blood={"HeartDemon"}},
{mob="BanditBossZheng",name="Bandit Boss, Zheng",tier="MiniBoss",cave=false,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(14,115,-203),onlyMissing=true,titles={"BanditKing"},blood={"SpiritWolf"}},}
local ALCHEMY_GREAT_BOSS_SET={AzureDragon=true,YanluoKing=true,Xuemang=true,SwordPatriarch=true,SwordMasterBao=true,}
local function isAlchemyAutoBossHuntActive()if state.miningOnlyMode or state.soulOnlyFocusMode then return false end
return state.autoAlchemy==true and state.autoAlchemyBossHunt==true
end
local function isBossSelected(def)if(isAlchemyAutoBossHuntActive()or state._alchemyBossForce)and ALCHEMY_GREAT_BOSS_SET[def.mob]then
return true
end local bf=state.bossFilter
if type(bf)=="table"then
for _,d in ipairs(BOSS_DROP_DEFS)do
if bf[d.mob]==true then return bf[def.mob]==true end
end
return false
end
return def.defaultOn==true
end
local function getDropNeedSnapshot()local now,prev=os.clock(),state.dropNeedSnap
if prev and(now-prev.at<12)then return prev end local ts0=state.cachedTitleState
 local snap={at=now,titles=(ts0 and ts0.owned)or(prev and prev.titles)or{},skills=prev and prev.skills or{},bloodOwned=prev and prev.bloodOwned or{},bloodEss=prev and prev.bloodEss or{},activeBlood=prev and prev.activeBlood,cap=prev and prev.cap or 30,}local getT=R.GetTitleState or Remotes:FindFirstChild("GetTitleState")if getT then local okT,ts=safeInvoke(getT,5.5)if okT and type(ts)=="table"and type(ts.owned)=="table"then
snap.titles=ts.owned
state.cachedTitleState=ts
end
end local okS,ss=safeInvoke(R.GetSkillState,5.5)if okS and type(ss)=="table"and type(ss.ownedSkills)=="table"then snap.skills=ss.ownedSkills end local br=R.BloodlineRequest or Remotes:FindFirstChild("BloodlineRequest")if br then local okB,r1,r2,r3=safeInvoke(br,5.5,"state")local bs=okB and r1 and((type(r3)=="table"and r3)or(type(r2)=="table"and r2))if type(bs)=="table"then
if type(bs.owned)=="table"then snap.bloodOwned=bs.owned end
if type(bs.essence)=="table"then snap.bloodEss=bs.essence end
snap.activeBlood=bs.active
snap.cap=math.floor(tonumber(bs.cap)or 30)end
end local relicsOwned={}local ownedStr=lp:GetAttribute("RelicsOwned")if type(ownedStr)=="string"and ownedStr~=""then local rcMod=ReplicatedStorage:FindFirstChild("Modules")and ReplicatedStorage.Modules:FindFirstChild("RelicConfig")if rcMod then local okR,rc=pcall(require,rcMod)if okR and type(rc)=="table"and type(rc.ownedIds)=="function"then local okO,ids=pcall(rc.ownedIds,ownedStr)if okO and type(ids)=="table"then
for _,rid in ipairs(ids)do relicsOwned[tostring(rid)] =true end
end
end
end
for tok in ownedStr:gmatch("[^,%s]+")do
if tok~=""then relicsOwned[tok]=true end
end
end
snap.relics=relicsOwned local bpRaw=lp:GetAttribute("BossPity")if type(bpRaw)=="string"and bpRaw~=""then local okP,bp=pcall(function()return HttpService:JSONDecode(bpRaw)end)if okP and type(bp)=="table"then
snap.pityOwned=type(bp.o)=="table"and bp.o or{}snap.pityCounts=type(bp.b)=="table"and bp.b or{}end
end
state.dropNeedSnap=snap
return snap
end
local function collectReadyBosses(allowCave)local _,myHum,myHrp=getChar()if not myHum or myHum.Health<=0 then return{}end local myHp=myHum.MaxHealth
 local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")local pres=ReplicatedStorage:FindFirstChild("QiSense")and ReplicatedStorage.QiSense:FindFirstChild("Presences")if not am and not pres then return{}end local now=os.clock()
 local inCave=isInCaveNow()local mode=state._alchemyBossForce and "Selected"or(state.bossHuntMode or "Selected")local snap=getDropNeedSnapshot()local dangers=getDangerMobs(nil)local okTC,TC=pcall(function()return require(ReplicatedStorage.Modules.TitleConfig)end)
 local titleMap=okTC and type(TC)=="table"and TC.Titles or nil local qR=lp.Stats and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0 local pR=lp.Stats and lp.Stats:FindFirstChild("PhysiqueRealm")and tonumber(lp.Stats.PhysiqueRealm.Value)or 0 local myRealm=math.max(qR,pR)local out={}for _,def in ipairs(BOSS_DROP_DEFS)do local isMajorBoss=(def.tier=="SuperBoss"or def.tier=="Boss")
 local caveAllowed=not def.cave or(allowCave~=false and state.bossIncludeCave~=false
and(allowCave==true or inCave or isMajorBoss or(now-(state.lastCaveBossHunt or 0))>=90))if caveAllowed and isBossSelected(def)then local needScore,majorNeed,hardNeed=0,false,false
for _,tid in ipairs(def.titles or{})do
if not snap.titles[tid]then local b=titleMap and titleMap[tid]and titleMap[tid].bonus
if b and b.kind=="maxHealth"then
needScore+=6
else
needScore+=40
majorNeed=true
end
end
end
for _,sid in ipairs(def.skills or{})do
if not snap.skills[sid]then needScore+=45;majorNeed=true;hardNeed=true end
end
for _,bid in ipairs(def.blood or{})do local bo=snap.bloodOwned[bid]if not bo then
needScore+=((tonumber(snap.bloodEss[bid])or 0)>=30 and 50 or 35)majorNeed=true
hardNeed=true
else local pur=tonumber(type(bo)=="table"and bo.purity or 0)or 0
if pur<snap.cap then
if snap.activeBlood==bid then
needScore+=22
majorNeed=true
else
needScore+=8
end
end
end
end
for _,rid in ipairs(def.relics or{})do
if not(snap.relics and snap.relics[rid])then
needScore+=55
majorNeed=true
hardNeed=true
end
end
if def.mob=="YanluoKing"and(state._needLooseGate or(lp:GetAttribute("YanluoJudgmentReady")==true and lp:GetAttribute("YanluoJudgmentReplay")~=true))then
needScore+=50;majorNeed=true
end
if def.mob=="AzureDragon"and state._needLawThunder then
needScore+=45;majorNeed=true
end
if isAlchemyAutoBossHuntActive()and ALCHEMY_GREAT_BOSS_SET[def.mob]then
needScore+=35;majorNeed=true
end local modeOk=(mode=="Selected")or((not inCave or def.cave or majorNeed)and(not def.onlyMissing or needScore>=25)and needScore>0)if modeOk and(state.bossHuntCooldowns[def.mob]or 0)<=now then local mSet={[def.mob]=true}for _,v in ipairs(def.variants or{})do mSet[v] =true end local bestMob,bestHp,bestPos=nil,-1,nil
if am then
for _,m in ipairs(am:GetChildren())do
if mSet[m:GetAttribute("MobId")]then local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if mh and mh.Health>0 and mp and mh.MaxHealth>bestHp then local nearDanger=false
for _,dg in ipairs(dangers)do local skipWard=def.wardBoss and(tostring(dg.mob:GetAttribute("MobSpawnName")or ""):sub(1,11)=="AltarPuppet")if dg.mob~=m and not skipWard and((dg.rank=="SuperBoss"and(mp-dg.pos).Magnitude<280)or(dg.ratio>=5 and(mp-dg.pos).Magnitude<115))then
nearDanger=true
break
end
end
if not nearDanger then
bestMob=m
bestHp=mh.MaxHealth
bestPos=mp
end
end
end
end
end local presCand,presPos=nil,nil
if not bestMob and pres then
for _,cfg in ipairs(pres:GetChildren())do
if cfg:GetAttribute("Kind")=="Boss"and mSet[cfg:GetAttribute("MobId")]then local pRealm=tonumber(cfg:GetAttribute("Realm"))or 0 local ppPos=toVec3(cfg:GetAttribute("Position"))or def.fallbackPos
if ppPos and myRealm+1>=pRealm then
presCand=cfg
presPos=ppPos
bestHp=myHp
break
end
end
end
end
if bestMob or presCand then local cid=bestMob and tostring(bestMob:GetAttribute("MobId")or def.mob)or def.mob local targetPos=bestPos or presPos or def.fallbackPos local cdUntil=math.max(state.bossHuntCooldowns[cid]or 0,state.bossHuntCooldowns[def.mob]or 0)if(not bestMob or myHp>=bestHp*def.minHpRatio)and cdUntil<=now then local tierScore=(def.tier=="SuperBoss"and 120)or(def.tier=="Boss"and 90)or 30
 local speedBonus=(bestHp<=myHp*0.05 and 25)or(bestHp<=myHp*0.40 and 12 or 0)local caveBonus=(def.cave==inCave)and 20 or 0 local distPen=(myHrp and targetPos)and math.min(25,(targetPos-myHrp.Position).Magnitude*0.004)or 0
table.insert(out,{def=def,mob=bestMob,presence=presCand,pos=targetPos,cid=cid,hp=bestHp,fast=(bestHp<=myHp*0.45),majorNeed=majorNeed,hardNeed=hardNeed,score=tierScore+needScore+speedBonus+caveBonus-distPen,})end
end
end
end
end
table.sort(out,function(a,b)return a.score>b.score end)return out
end
local function isBossMob(mob,mHum,myHum)if not mob then return false end local rank=tostring(mob:GetAttribute("MobRank")or "")if rank=="Boss"or rank=="SuperBoss"or rank=="MiniBoss"then
return true
end
if mHum and myHum and mHum.MaxHealth>=myHum.MaxHealth*2.5 then
return true
end
return false
end
local function hasReadyOpBossHunt(forTrainInterrupt,highTierOnly)if not state.autoBossHunt or state.bossRecovery or isInTrialOrBreakthrough()then return false end local list=collectReadyBosses(nil)if highTierOnly then
 local hi={}for _,item in ipairs(list)do local m=item.def and item.def.mob
if m=="HeartDemon"or m=="AzureDragon"or m=="YanluoKing"or m=="SwordPatriarch"or m=="Xuemang"or m=="SwordMasterBao"then
hi[#hi+1]=item
end
end
list=hi
end
if #list==0 then return false end
if(state.bossHuntMode or "Selected")=="Selected"then
return true
end
if forTrainInterrupt then local elapsed=os.clock()-(state.lastBossHunt or 0)local caveElapsed=os.clock()-(state.lastCaveBossHunt or 0)for _,item in ipairs(list)do
if item.hardNeed and elapsed>=60 then return true end
if item.majorNeed and elapsed>=120 and(not item.def.cave or caveElapsed>=150)then
return true
end
end
return false
end
return true
end
local function shouldFarmStonesForManual()if not state.autoManuals or state.bossRecovery or isInTrialOrBreakthrough()then return false end local offer=state.merchantTargetOffer
if not offer or not offer.price then return false end local resetAt=state.lastMerchantManualResetAt or 0
 local now=os.clock()if resetAt<=0 or(resetAt-now)<150 then return false end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and lp.Stats.SpiritStones.Value or 0
if stones>=offer.price then return false end
return stones>=offer.price*0.45 or(offer.price-stones)<=15000000
end
local function farmStonesForManual()local offer=state.merchantTargetOffer
if not offer then return false end
autoEquipBestTitle("Stones")local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs local huntFn=gEnv and gEnv.huntOpBossDrops local deadline=math.min(os.clock()+180,(state.lastMerchantManualResetAt or(os.clock()+180))-75)while state.running and state.autoQuest and shouldFarmStonesForManual()and os.clock()<deadline do local stones=lp.Stats.SpiritStones.Value
state.questText="Smart Farm: "..tostring(offer.name)state.objText=string.format("Spirit Stones %.3g / %.3g",stones,offer.price)if huntFn and huntFn(nil)then
elseif fightFn then local _,myHum=getChar()local myHp=myHum and myHum.MaxHealth or 1000 local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")local bestId,bestHp=nil,-1
if am then local dangers=getDangerMobs(nil)for _,m in ipairs(am:GetChildren())do local mId=tostring(m:GetAttribute("MobId")or m.Name)local mh=m:FindFirstChildOfClass("Humanoid")local mr=m:FindFirstChild("HumanoidRootPart")if mh and mh.Health>0 then local nearDanger=false
if mr then
for _,dg in ipairs(dangers)do
if dg.mob~=m and((dg.rank=="SuperBoss"and(mr.Position-dg.pos).Magnitude<320)or(dg.ratio>=5 and(mr.Position-dg.pos).Magnitude<125))then
nearDanger=true
break
end
end
end local bossM=isBossMob(m,mh,myHum)local maxRatio=bossM and 2.5 or 1.25
if not nearDanger and mh.MaxHealth<=myHp*maxRatio and mh.MaxHealth>bestHp then
bestHp=mh.MaxHealth
bestId=mId
end
end
end
end
if not bestId then
task.wait(1)break
end
fightFn({mob=bestId,text="Farming Spirit Stones: "..bestId},function()local curS=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and lp.Stats.SpiritStones.Value or 0
return not state.running or not state.autoQuest or curS>=offer.price or os.clock()>=deadline
or isInTrialOrBreakthrough()or hasReadyOpBossHunt()end,nil)else
break
end
end
return true
end
local function isChestClaimMine(model)local claimSide=model:GetAttribute("ClaimSide")if claimSide~=nil then local sid=lp:GetAttribute("SectId")local mySide=(sid~=nil and sid~=""and sid~=0)and("sect:"..tostring(sid))or("solo:"..tostring(lp.UserId))if claimSide~=mySide then return false end
end local cu=model:GetAttribute("ClaimUsers")return type(cu)~="string"or cu:find(","..tostring(lp.UserId)..",",1,true)~=nil
end
local function isChestUnavailable(ch,srvNow)if not ch or not ch.Parent or ch:GetAttribute("OpenedAt")~=nil or ch:GetAttribute("VanishAt")~=nil then
return true
end
return(tonumber(ch:GetAttribute("ClaimUntil"))or 0)>(srvNow or workspace:GetServerTimeNow())and not isChestClaimMine(ch)end
local function classifyChest(ch,nameHint,pathHint,isBuried)if isBuried then
return "Buried",0,"[Map] Buried Chest",false,{75,215,210}end local tier=ch and tonumber(ch:GetAttribute("Tier"))or nil
 local rawName=tostring((ch and ch.Name)or nameHint or pathHint or "")local low=string.lower(rawName)if not tier or tier<1 or tier>5 then
if low:find("immortal",1,true)then
tier=5
elseif low:find("heaven",1,true)then
tier=4
elseif low:find("earth",1,true)then
tier=3
elseif low:find("spirit",1,true)then
tier=2
elseif low:find("mortal",1,true)then
tier=1
end
end local jade=(ch and ch:GetAttribute("GivesJade")==true)or(tier~=nil and tier>=3)local def=tier and CHEST_TIER_DEFS[tier]if def then local lbl=jade and string.format("[T%d %s ★Jade]",tier,def.name)or string.format("[T%d %s]",tier,def.name)return def.key,tier,lbl,jade,def.color
end
return "T1",1,"[T1? Unknown]",jade,{185,190,200}end
local function isChestAllowed(tierKey,isGuarded)if isGuarded and state.chestIncludeGuarded==false then
return false
end
if state.chestCollectAll~=false then
return true
end local cf=state.chestFilter
if type(cf)~="table"then
return true
end
return cf[tierKey or "T1"]==true
end
local function findChestModelNear(pos,pathHint)local wi=workspace:FindFirstChild("WorldInheritance")if pos and wi then local bestM,bestD=nil,32
for _,ch in ipairs(wi:GetChildren())do
if ch:IsA("Model")then local body=ch:FindFirstChild("Body")local cp=(body and body:IsA("BasePart")and body.Position)or ch:GetPivot().Position
if cp then local d=(cp-pos).Magnitude
if d<=bestD then
bestD=d
bestM=ch
end
end
end
end
return bestM
end
return pathHint and resolvePath(pathHint)or nil
end
local function isEndgameChestSkipped(tierNum,isBuried,trainMult)if isBuried or state.skipLowChestsAtEndgame~=true or not tierNum or tierNum<1 or tierNum>3 then
return false
end local jadeCur=tonumber(lp:GetAttribute("InheritanceJade"))or 0 local jadeCap=tonumber(lp:GetAttribute("InheritanceJadeCap"))or 5
if jadeCap<=0 or jadeCur<jadeCap then return false end local effMult=math.max(tonumber(trainMult)or 0,tonumber(state.activeTrainMult)or 0,tonumber(state.peakTrainMult)or 0)if effMult<1000000 and os.clock()-(state.peakTrainMultAt or 0)>=60 then
state.peakTrainMultAt=os.clock()local bestQ=getUnlockedStations("Qi",nil,true)[1]local bestP=getUnlockedStations("Physique",nil,true)[1]state.peakTrainMult=math.max(state.peakTrainMult or 0,bestQ and tonumber(bestQ.mult)or 0,bestP and tonumber(bestP.mult)or 0)effMult=math.max(effMult,state.peakTrainMult)end
return effMult>=1000000
end
local function scanLiveMapChests()local _,_,myHrp=getChar()local now,srvNow=os.clock(),workspace:GetServerTimeNow()local out,seenPos={},{}local function calcDist(pos)return(myHrp and pos)and math.floor((pos-myHrp.Position).Magnitude+0.5)or-1
end local wi=workspace:FindFirstChild("WorldInheritance")if wi then
for _,ch in ipairs(wi:GetChildren())do
if ch:IsA("Model")and ch:GetAttribute("Live")~=false and not isChestUnavailable(ch,srvNow)then local body=ch:FindFirstChild("Body")local pp=ch:FindFirstChild("OpenPrompt",true)local pos=(body and body:IsA("BasePart")and body.Position)or ch:GetPivot().Position
if pos then
table.insert(seenPos,pos)end local isGuarded=(ch:GetAttribute("Guarded")==true and(tonumber(ch:GetAttribute("GuardsLeft"))or 0)>0)or ch:GetAttribute("Sealed")==true local isSealedEv=ch:GetAttribute("Event")~=nil and(isGuarded or not(pp and pp.Enabled))local tKey,tierNum,tLabel,jade,tColor=classifyChest(ch,ch.Name,nil,false)
 local key=pos and string.format("WI:%s:%s:%d:%d",ch.Name,tostring(ch:GetAttribute("SpawnedAt")or 0),math.floor(pos.X+0.5),math.floor(pos.Z+0.5))or ch.Name local stText
if isSealedEv then
stText="Sealed Event"elseif not isChestAllowed(tKey,isGuarded)then
stText="Filtered Out"elseif isEndgameChestSkipped(tierNum,false,nil)then
stText="Skipped (Jade Cap)"elseif(state.chestCooldowns[key]or 0)>now then
stText="Cooldown"elseif isGuarded then local gl=tonumber(ch:GetAttribute("GuardsLeft"))or 0
stText=gl>0 and("Guarded ("..tostring(gl)..")")or "Guarded"else
stText="Ready"end
table.insert(out,{name=ch.Name,tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,color=tColor,dist=calcDist(pos),status=stText,guarded=isGuarded,sealedEvent=isSealedEv,})end
end
end local pres=ReplicatedStorage:FindFirstChild("QiSense")and ReplicatedStorage.QiSense:FindFirstChild("Presences")if pres then
for _,cfg in ipairs(pres:GetChildren())do
if cfg:GetAttribute("Kind")=="Chest"then local pathTarget=cfg:GetAttribute("Path")local pos=toVec3(cfg:GetAttribute("Position"))local m=findChestModelNear(pos,pathTarget)if not pos and m then local body=m:FindFirstChild("Body")pos=(body and body:IsA("BasePart")and body.Position)or(m:IsA("Model")and m:GetPivot().Position)or(m:IsA("BasePart")and m.Position)or nil
end local dup=false
if pos then
for _,sp in ipairs(seenPos)do
if(sp-pos).Magnitude<=28 then
dup=true
break
end
end
end
if not dup and(not m or(m:IsA("Model")and not isChestUnavailable(m,srvNow)))then local nmHint=cfg:GetAttribute("Name")or cfg.Name local tKey,tierNum,tLabel,jade,tColor=classifyChest(m,nmHint,pathTarget,false)local isEv=(cfg.Name=="SealEvent")or(pathTarget~=nil and pathTarget:find("SealEvent",1,true)~=nil)local key=pos and string.format("QP:%s:%d:%d",cfg.Name,math.floor(pos.X+0.5),math.floor(pos.Z+0.5))or nil local stText=isEv and "Sealed Event"
or(not isChestAllowed(tKey,false)and "Filtered Out")or(isEndgameChestSkipped(tierNum,false,nil)and "Skipped (Jade Cap)")or(key and(state.chestCooldowns[key]or 0)>now and "Cooldown")or "Ready (Far)"table.insert(out,{name=tostring(nmHint),tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,color=tColor,dist=calcDist(pos),status=stText,sealedEvent=isEv,})end
end
end
end local bq=workspace:FindFirstChild("BuriedQi")if bq then
for _,part in ipairs(bq:GetChildren())do
if part.Name=="MapChest"and part:IsA("BasePart")then local pos=part.Position local key=string.format("MC:%d:%d",math.floor(pos.X+0.5),math.floor(pos.Z+0.5))local tKey,tierNum,tLabel,jade,tColor=classifyChest(part,part.Name,nil,true)local stText=(not isChestAllowed(tKey,false)and "Filtered Out")or((state.chestCooldowns[key]or 0)>now and "Cooldown"or "Ready")table.insert(out,{
name="Buried Map Chest",tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,color=tColor,dist=calcDist(pos),status=stText,})end
end
end
table.sort(out,function(a,b)if a.tier~=b.tier then return a.tier>b.tier end
return a.dist<b.dist
end)return out
end
local function getReadyMapChests(trainMult)if not state.autoChests or state.bossRecovery or isInTrialOrBreakthrough()then return{}end local _,myHum,myHrp=getChar()if not myHum or myHum.Health<=0 or not myHrp then return{}end local myHp,now,srvNow=myHum.MaxHealth,os.clock(),workspace:GetServerTimeNow()
 local curQiR=lp.Stats and lp.Stats:FindFirstChild("QiRealm")and lp.Stats.QiRealm.Value or 0 local maxSurfRad=(curQiR>=9)and 7050 or MAX_SURFACE_RADIUS local jadeCur=tonumber(lp:GetAttribute("InheritanceJade"))or 0 local jadeCap=tonumber(lp:GetAttribute("InheritanceJadeCap"))or 5 local jadeCapped=(jadeCap>0)and(jadeCur>=jadeCap)local dangers=getDangerMobs(nil)
 local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")local list,seenPos={},{}local inCaveNow=isInCaveNow()local function canVisitPos(pos,ignoreGuards)if not pos then
return false
end
if isCavePos(pos)then
if pos.X<-28000 or pos.X>-20000 or pos.Y<450 then
return false
end
elseif Vector2.new(pos.X-WORLD_CENTER.X,pos.Z-WORLD_CENTER.Z).Magnitude>maxSurfRad then
return false
end
for _,dg in ipairs(dangers)do
if not(ignoreGuards and dg.mob:GetAttribute("WorldInheritanceGuard")~=nil)then local d=(dg.pos-pos).Magnitude
if(dg.rank=="SuperBoss"and d<280)or(dg.ratio>=5 and d<110)then
return false
end
end
end
return true
end local wi=workspace:FindFirstChild("WorldInheritance")if wi then
for _,ch in ipairs(wi:GetChildren())do
if ch:IsA("Model")and ch:GetAttribute("Live")~=false and not isChestUnavailable(ch,srvNow)then local body=ch:FindFirstChild("Body")local pp=ch:FindFirstChild("OpenPrompt",true)local pos=(body and body:IsA("BasePart")and body.Position)or ch:GetPivot().Position local isGuarded=(ch:GetAttribute("Guarded")==true and(tonumber(ch:GetAttribute("GuardsLeft"))or 0)>0)or ch:GetAttribute("Sealed")==true
 local isSealedEvent=ch:GetAttribute("Event")~=nil and(isGuarded or not(pp and pp.Enabled))if pos then table.insert(seenPos,pos)end
if pos and not isSealedEvent and(not pp or pp.Enabled or isGuarded)and canVisitPos(pos,isGuarded)then local key=string.format("WI:%s:%s:%d:%d",ch.Name,tostring(ch:GetAttribute("SpawnedAt")or 0),math.floor(pos.X+0.5),math.floor(pos.Z+0.5))if(state.chestCooldowns[key]or 0)<=now then local safeGuards=true
if isGuarded and am then
for _,m in ipairs(am:GetChildren())do
if m:GetAttribute("WorldInheritanceGuard")~=nil then local mh=m:FindFirstChildOfClass("Humanoid")local mr=m:FindFirstChild("HumanoidRootPart")if mh and mh.Health>0 and mr and(mr.Position-pos).Magnitude<=125 and mh.MaxHealth>myHp*2.8 then
safeGuards=false;break
end
end
end
end
if safeGuards then local tKey,tier,tLabel,jade=classifyChest(ch,ch.Name,nil,false)if isChestAllowed(tKey,isGuarded)and not isEndgameChestSkipped(tier,false,trainMult)then local dist=(pos-myHrp.Position).Magnitude local jadeBonus=(jade and not jadeCapped)and 180 or 0 local posCave=isCavePos(pos)local sameSideBonus=(posCave==inCaveNow)and 120 or 0
table.insert(list,{key=key,model=ch,prompt=pp,pos=pos,inCave=posCave,guarded=isGuarded,dist=dist,tierKey=tKey,tier=tier,tierLabel=tLabel,jade=jade,score=jadeBonus+sameSideBonus+tier*35+(isGuarded and-80 or 200)-dist*0.03,})end
else
state.chestCooldowns[key]=now+90
end
end
end
end
end
end local pres=ReplicatedStorage:FindFirstChild("QiSense")and ReplicatedStorage.QiSense:FindFirstChild("Presences")if pres then
for _,cfg in ipairs(pres:GetChildren())do
if cfg:GetAttribute("Kind")=="Chest"and cfg.Name~="SealEvent"then local pathTarget=cfg:GetAttribute("Path")local pos=toVec3(cfg:GetAttribute("Position"))local m=findChestModelNear(pos,pathTarget)if not pos and m then local body=m:FindFirstChild("Body")pos=(body and body:IsA("BasePart")and body.Position)or(m:IsA("Model")and m:GetPivot().Position)or(m:IsA("BasePart")and m.Position)or nil
end local key=pos and string.format("QP:%s:%d:%d",cfg.Name,math.floor(pos.X+0.5),math.floor(pos.Z+0.5))if key and(not pathTarget or not pathTarget:find("SealEvent",1,true))and(state.chestCooldowns[key]or 0)<=now and canVisitPos(pos,false)then local dup=false
for _,sp in ipairs(seenPos)do
if(sp-pos).Magnitude<=28 then dup=true;break end
end
if not dup and(not m or(m:IsA("Model")and not isChestUnavailable(m,srvNow)))then local tKey,tierNum,tLabel,jade=classifyChest(m,cfg:GetAttribute("Name")or cfg.Name,pathTarget,false)local isG=(m~=nil)and((m:GetAttribute("Guarded")==true and(tonumber(m:GetAttribute("GuardsLeft"))or 0)>0)or m:GetAttribute("Sealed")==true)if isChestAllowed(tKey,isG)and not isEndgameChestSkipped(tierNum,false,trainMult)then local dist=(pos-myHrp.Position).Magnitude
 local jadeBonus=(jade and not jadeCapped)and 180 or 0 local posCave=isCavePos(pos)local sameSideBonus=(posCave==inCaveNow)and 120 or 0
table.insert(list,{key=key,model=m,presence=cfg,path=pathTarget,pos=pos,inCave=posCave,guarded=isG,dist=dist,nameHint=cfg:GetAttribute("Name")or cfg.Name,tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,score=jadeBonus+sameSideBonus+tierNum*35+120-dist*0.03,})end
end
end
end
end
end local bq=workspace:FindFirstChild("BuriedQi")if bq then
for _,part in ipairs(bq:GetChildren())do
if part.Name=="MapChest"and part:IsA("BasePart")then local pos=part.Position local key=string.format("MC:%d:%d",math.floor(pos.X+0.5),math.floor(pos.Z+0.5))if(state.chestCooldowns[key]or 0)<=now and canVisitPos(pos,false)then local tKey,tierNum,tLabel,jade=classifyChest(part,part.Name,nil,true)if isChestAllowed(tKey,false)then local dist=(pos-myHrp.Position).Magnitude local posCave=isCavePos(pos)
 local sameSideBonus=(posCave==inCaveNow)and 120 or 0
table.insert(list,{key=key,model=part,prompt=part:FindFirstChildWhichIsA("ProximityPrompt"),pos=pos,inCave=posCave,isBuried=true,dist=dist,tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,score=260+sameSideBonus-dist*0.03,})end
end
end
end
end
table.sort(list,function(a,b)return a.score>b.score end)return list
end
local function hasReadyMapChest(force,allowDuringRecovery,trainMult,inCaveAllowed)if not state.autoChests or(state.bossRecovery and not allowDuringRecovery)or isInTrialOrBreakthrough()then
state._chestReadyHint=false
return false
end local inCave=isInCaveNow()local now=os.clock()if not force and not state._chestReadyHint and now-(state.lastChestCheck or 0)<2.0 then
return false
end
state.lastChestCheck=now local list=getReadyMapChests(trainMult)local ready=false
if inCave then
for _,item in ipairs(list)do
if item.inCave or(inCaveAllowed and(item.jade or item.isBuried or(item.tier or 0)>=3 or(now-(state.lastCaveChestExit or 0)>=90)))then
ready=true
break
end
end
else
ready=#list>0
end
state._chestReadyHint=ready
return ready
end
local function talkToNpc(npcName)finishDialogue(0.1)state.statusText="Talking to "..tostring(npcName)local npc=workspace.World1.NPCs:FindFirstChild(npcName)if not npc and workspace.World1:FindFirstChild("TribulationNPCs")then
npc=workspace.World1.TribulationNPCs:FindFirstChild(npcName)end
if not npc and isInCaveNow()then
ensureCaveState(false)task.wait(0.4)npc=workspace.World1.NPCs:FindFirstChild(npcName)if not npc and workspace.World1:FindFirstChild("TribulationNPCs")then
npc=workspace.World1.TribulationNPCs:FindFirstChild(npcName)end
end
if not npc then return false end
state.statusText="Talking to "..tostring(npcName)local prompt=npc:FindFirstChildWhichIsA("ProximityPrompt",true)if not prompt then return false end
if triggerPrompt(prompt,nil)then
finishDialogue(2.0)task.wait(0.35)return true
end
return false
end
local function collectMapChests(allowDuringRecovery,allowCaveExit)if lp:GetAttribute("InFallenRift")==true then return false end
state._chestReadyHint=false
if not state.autoChests or(state.bossRecovery and not allowDuringRecovery)or isInTrialOrBreakthrough()then
return false
end local openedAny=false
for _ =1,8 do
touchLoopBeat()if not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough()then break end local list=getReadyMapChests()local item=nil local curInCave=isInCaveNow()for _,cand in ipairs(list)do
if not curInCave or allowCaveExit or cand.inCave then
item=cand
break
end
end
if not item then break end local chT0=os.clock()local chTier=tostring(item.tierLabel or "Chest")local chGuarded=item.guarded==true local chBuried=item.isBuried==true local jCh0=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value)or 0 local function logChest(okC,reasonC)local jCh1=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value)or jCh0
diagLog("CHEST","CHEST_RESULT",{tier=chTier,guarded=chGuarded,buried=chBuried,ok=okC==true,sec=math.floor((os.clock()-chT0)*10)/10,jade=math.max(0,jCh1-jCh0),reason=reasonC or(okC and "ok"or "failed"),})end
leaveStation()if curInCave and not item.inCave then
state.lastCaveChestExit=os.clock()local gEnvC=getgenv and getgenv().__TocEnv
if gEnvC and gEnvC.ensureCaveState then
if not gEnvC.ensureCaveState(false,function()return not state.running or not state.autoQuest or not state.autoChests end)then
logChest(false,"cave_exit_fail")break
end
end
end local gEnv=getgenv and getgenv().__TocEnv
if item.guarded then local fightFn=gEnv and gEnv.fightMobs local ch,cPos,guardEnd=item.model,item.pos,os.clock()+55 local guardArrivedAt,lastGuardSeenAt=nil,nil local noGuardBail=false
if not fightFn or not ch or not ch.Parent then
state.chestCooldowns[item.key]=os.clock()+90
logChest(false,"guard_gone")item=nil
else
fightFn({targetPosition=cPos,inCave=item.inCave==true,ignoreGuardDanger=true,text="Chest Guards: "..(item.tierLabel or ch.Name),matchFn=function(m)local mr=m:FindFirstChild("HumanoidRootPart")local hit=m:GetAttribute("WorldInheritanceGuard")~=nil and m:GetAttribute("MobInvulnerable")~=true
and mr~=nil and(mr.Position-cPos).Magnitude<=145
if hit then lastGuardSeenAt=os.clock()end
return hit
end,},function()local nowG=os.clock()local _,_,rG=getChar()if rG and(rG.Position-cPos).Magnitude<=150 then
if not guardArrivedAt then guardArrivedAt=nowG end
if not lastGuardSeenAt and nowG-guardArrivedAt>=8.5 then
noGuardBail=true
return true
end
end
return not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough()or nowG>=guardEnd or isChestUnavailable(ch)or((tonumber(ch:GetAttribute("GuardsLeft"))or 0)<=0 and ch:GetAttribute("Sealed")~=true)end,nil)if isChestUnavailable(ch)or(tonumber(ch:GetAttribute("GuardsLeft"))or 0)>0 or ch:GetAttribute("Sealed")==true then
state.chestCooldowns[item.key]=os.clock()+90
logChest(false,noGuardBail and "no_guards_near"or "guards_timeout")item=nil
end
end
end
if item then local targetModel=item.model or findChestModelNear(item.pos,item.path)local rKey,_,rLabel=classifyChest(targetModel,item.nameHint,item.path,item.isBuried)chTier=tostring(rLabel or chTier)local isG=(targetModel~=nil and not item.isBuried)and((targetModel:GetAttribute("Guarded")==true and(tonumber(targetModel:GetAttribute("GuardsLeft"))or 0)>0)or targetModel:GetAttribute("Sealed")==true)if not isChestAllowed(rKey,isG)then
state.chestCooldowns[item.key]=os.clock()+30
item=nil
else
state.statusText="Collecting "..(rLabel or item.tierLabel or "[Chest]")..(item.isBuried and ""or(" "..(targetModel and targetModel.Name or "")))end
end
if item then local targetModel=item.model or findChestModelNear(item.pos,item.path)local abortedGone=false local chTravelDead=os.clock()+28 local function stopCh()if os.clock()>=chTravelDead then return true end
if not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough()then return true end
if item.isBuried then
if targetModel~=nil and not targetModel.Parent then abortedGone=true;return true end
return false
end
if(not targetModel or not targetModel.Parent)and item.pos then
targetModel=findChestModelNear(item.pos,item.path)end
if targetModel~=nil and isChestUnavailable(targetModel)then
abortedGone=true
return true
end
if item.presence and not item.presence.Parent and(not targetModel or not targetModel.Parent)then
abortedGone=true
return true
end
return false
end local chGoal=pickClearApproachPos(item.pos,3.2)or pickClearApproachPos(item.pos,6.2)or(item.pos+Vector3.new(0,2.0,0))local trOk=travelTo(chGoal,stopCh)if not trOk and not abortedGone then local _,_,chHrpTry=getChar()if chHrpTry and(chHrpTry.Position-item.pos).Magnitude>10 then local wideGoal=pickClearApproachPos(item.pos,6.5)if wideGoal and(wideGoal-chGoal).Magnitude>2 then
chTravelDead=os.clock()+12
trOk=travelTo(wideGoal,stopCh)end
end
end
if abortedGone then
logChest(false,"gone")continue
end local _,_,curChHrp=getChar()if not trOk and(not curChHrp or(curChHrp.Position-item.pos).Magnitude>13)then
state.chestCooldowns[item.key]=os.clock()+180
logChest(false,"travel_fail")continue
end
if not targetModel and item.pos then
targetModel=findChestModelNear(item.pos,item.path)end
if targetModel then local rKey2,_,rLabel2=classifyChest(targetModel,item.nameHint,item.path,item.isBuried)chTier=tostring(rLabel2 or chTier)local isG2=(not item.isBuried)and((targetModel:GetAttribute("Guarded")==true and(tonumber(targetModel:GetAttribute("GuardsLeft"))or 0)>0)or targetModel:GetAttribute("Sealed")==true)if not isChestAllowed(rKey2,isG2)then
state.chestCooldowns[item.key]=os.clock()+30
targetModel=nil
item=nil
else
state.statusText="Collecting "..(rLabel2 or item.tierLabel or "[Chest]")..(item.isBuried and ""or(" "..targetModel.Name))end
end
if item and item.isBuried then
if isFlyingNow()then pcall(ensureFlight,false)end local _,hmB,hrpB=getChar()if hmB and hrpB and item.pos and(hrpB.Position-item.pos).Magnitude>4.5 then local tStepB=os.clock()while state.running and hmB.Parent and hrpB.Parent and(hrpB.Position-item.pos).Magnitude>4.2 and os.clock()-tStepB<1.8 and not stopCh()do
hmB:MoveTo(item.pos)task.wait(0.06)end
if hmB.Parent and hrpB.Parent then hmB:MoveTo(hrpB.Position)end
end
for _qs =1,2 do
if lp:GetAttribute("Skill_QiSense_Active")==true then break end
pcall(function()R.RequestSkill:FireServer("QiSense","Toggle")end)task.wait(0.35)end
end local pp,wtP=item and item.prompt,os.clock()while item and(not pp or not pp.Parent or(item.isBuried and not pp.Enabled))and os.clock()-wtP<2.0 and not stopCh()do
if targetModel then pp=targetModel:FindFirstChildWhichIsA("ProximityPrompt",true)end
task.wait(0.1)end local gotIt=false
if item and pp and pp.Parent and pp.Enabled and not stopCh()then
for _ =1,2 do
if not pp.Parent or not pp.Enabled then gotIt=true;break end
triggerPrompt(pp,item.isBuried and Vector3.new(0,1.0,0)or Vector3.new(0,2.5,-2.8),true)local wDone=os.clock()+(item.isBuried and 1.6 or 0.4)while os.clock()<wDone do
if not targetModel or not targetModel.Parent or not pp.Parent
or(not item.isBuried and(not pp.Enabled or targetModel:GetAttribute("OpenedAt")~=nil))then
gotIt=true;break
end
task.wait(0.08)end
if gotIt then break end
end
end
if gotIt then
openedAny=true
logChest(true,"ok")task.wait(0.20)elseif not abortedGone and item then
state.chestCooldowns[item.key]=os.clock()+(item.isBuried and 600 or 90)logChest(false,(pp and pp.Parent)and "prompt_fail"or "no_prompt")end
end
end
state.lastChestCheck=os.clock()state._chestSpawnDirty=false
return openedAny
end
E.ALCHEMY_GREAT_BOSS_SET,E.BOSS_DROP_DEFS,E.collectMapChests,E.collectReadyBosses,E.diagBuildSummary,E.farmStonesForManual,E.findQiAreaPart,E.getDropNeedSnapshot=ALCHEMY_GREAT_BOSS_SET,BOSS_DROP_DEFS,collectMapChests,collectReadyBosses,diagBuildSummary,farmStonesForManual,findQiAreaPart,getDropNeedSnapshot
E.getUnlockedStations,E.hasReadyMapChest,E.hasReadyOpBossHunt,E.hasTrainingTool,E.isAlchemyAutoBossHuntActive,E.isBossMob,E.isBossSelected,E.isChestAllowed=getUnlockedStations,hasReadyMapChest,hasReadyOpBossHunt,hasTrainingTool,isAlchemyAutoBossHuntActive,isBossMob,isBossSelected,isChestAllowed
E.isCurrentlyInTargetZone,E.isOpenSkyStandable,E.pickFastestStatToFarm,E.resolveZoneStandPos,E.scanLiveMapChests,E.shouldFarmStonesForManual,E.talkToNpc=isCurrentlyInTargetZone,isOpenSkyStandable,pickFastestStatToFarm,resolveZoneStandPos,scanLiveMapChests,shouldFarmStonesForManual,talkToNpc

end)()
-- ===== part 8: toc_part8.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local CAVE_GALLERY_POS,R,Remotes,autoClaimSectFree,autoCombineMapFragments,autoEquipBestRelics,autoEquipBestTitle,autoOptimizeBloodline,autoRefineMaxedManuals,autoSaveNearestShrine=E.CAVE_GALLERY_POS,E.R,E.Remotes,E.autoClaimSectFree,E.autoCombineMapFragments,E.autoEquipBestRelics,E.autoEquipBestTitle,E.autoOptimizeBloodline,E.autoRefineMaxedManuals,E.autoSaveNearestShrine
local autoUpgradeMeridians,claimAllRewards,diagLog,ensureCaveState,ensureFlight,ensurePillBuff,equipBestManual,equipBestRoots,findQiAreaPart,getChar=E.autoUpgradeMeridians,E.claimAllRewards,E.diagLog,E.ensureCaveState,E.ensureFlight,E.ensurePillBuff,E.equipBestManual,E.equipBestRoots,E.findQiAreaPart,E.getChar
local getDangerMobs,getMobPos,getUnlockedStations,hasAffordableManualUpgrade,hasReadyMapChest,hasReadyOpBossHunt,hasTrainingTool,isActivelyTraining,isCavePos,isCurrentlyInTargetZone=E.getDangerMobs,E.getMobPos,E.getUnlockedStations,E.hasAffordableManualUpgrade,E.hasReadyMapChest,E.hasReadyOpBossHunt,E.hasTrainingTool,E.isActivelyTraining,E.isCavePos,E.isCurrentlyInTargetZone
local isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough,isLegitAnchor,isOpenSkyStandable,isYellowSpringsPos,leaveStation,lp=E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough,E.isLegitAnchor,E.isOpenSkyStandable,E.isYellowSpringsPos,E.leaveStation,E.lp
local needsHeavensBlessing,rayFloor,rescueIfUnderground,resolvePath,resolveZoneStandPos,safeInvoke,safeRequestStreamAround,shouldFarmStonesForManual,state,syncAutoPausePills=E.needsHeavensBlessing,E.rayFloor,E.rescueIfUnderground,E.resolvePath,E.resolveZoneStandPos,E.safeInvoke,E.safeRequestStreamAround,E.shouldFarmStonesForManual,E.state,E.syncAutoPausePills
local toVec3,touchLoopBeat,travelTo,triggerPrompt=E.toVec3,E.touchLoopBeat,E.travelTo,E.triggerPrompt
local function isWardBreakerFor(wardedMob,wardPos,cand)if not cand or cand==wardedMob then return false end
if cand:GetAttribute("MobInvulnerable")==true or cand:GetAttribute("RootedInWard")==true then return false end local spName=tostring(cand:GetAttribute("MobSpawnName")or "")
 local mId=tostring(cand:GetAttribute("MobId")or "")local cp=getMobPos(cand)if tostring(wardedMob:GetAttribute("MobId")or "")=="FallenImmortalAscendant"then
return mId=="AscendantBoundHeart"end
if wardedMob:GetAttribute("WorldInheritanceGuard")~=nil or cand:GetAttribute("WorldInheritanceGuard")~=nil then
return cand:GetAttribute("WorldInheritanceGuard")~=nil and cp~=nil and wardPos~=nil and(cp-wardPos).Magnitude<=135
end
return spName:sub(1,11)=="AltarPuppet"or((mId=="CorpsePuppet"or mId=="IronCorpse")and cp~=nil and wardPos~=nil and(cp-wardPos).Magnitude<=65)end
local function resolveMobFallback(obj,wantCave)local pos=toVec3(obj.targetPosition)if not pos and obj.markerTargetPath then local inst=resolvePath(obj.markerTargetPath)if inst then
pos=inst:IsA("BasePart")and inst.Position or inst:GetPivot().Position
end
end
if not pos then local qbt=workspace:FindFirstChild("QuestBeamTarget")if qbt then local qPos=qbt:IsA("BasePart")and qbt.Position or qbt:GetPivot().Position
if wantCave==nil or isCavePos(qPos)==wantCave then
pos=qPos
end
end
end
if not pos and wantCave then
pos=CAVE_GALLERY_POS
end
return pos
end
local trainWithTool,maybeSaveTrainShrine,periodicTrainMaint
local function trainAtStation(statType,filterSet,markerPath,stopCond,targetPos,preferBest)local statCap=statType=="qi"and "Qi"or "Physique"autoOptimizeBloodline(statCap)task.spawn(function()pcall(autoEquipBestTitle,statCap)pcall(equipBestRoots,statCap)pcall(equipBestManual,statCap)pcall(autoEquipBestRelics,statCap,false)local gEnvG=getgenv and getgenv().__TocEnv
if gEnvG and gEnvG.equipBestGearSet then
pcall(gEnvG.equipBestGearSet,statCap=="Physique"and "Body"or "Qi",false)end
end)local function readCurProgress()local curRealm=lp.Stats and lp.Stats:FindFirstChild(statCap.."Realm")and lp.Stats[statCap.."Realm"].Value or 0 local curStage=lp:GetAttribute(statCap.."Stage")or 1
return curRealm,curStage
end local expectedTool=(statCap=="Qi")and "Qi Gathering"or "Body Tempering"if readCurProgress()>=1 and os.clock()-(state.lastCharSpawnAt or 0)<3.5 and not hasTrainingTool(expectedTool)then local wtT=os.clock()while state.running and os.clock()-wtT<1.2 and not hasTrainingTool(expectedTool)do
task.wait(0.05)end
end local grottoHint=type(markerPath)=="string"and markerPath:find("NineBendsGrotto",1,true)~=nil
if isInCaveNow()and not grottoHint then local curR=readCurProgress()local bestPre=getUnlockedStations(statCap,filterSet)[1]local bestInCave=bestPre and bestPre.inCave==true local wantExit=(targetPos~=nil and not isCavePos(targetPos))or(not bestInCave and statCap=="Physique"and(not filterSet or filterSet.GrottoPillar~=true)and curR>=4)if wantExit then
leaveStation()ensureCaveState(false,stopCond)task.wait(0.35)end
end local function findChosenStation()local curRealm,curStage=readCurProgress()local sawLockedTarget=false local markerCand=nil
if markerPath then local targetInst=resolvePath(markerPath)if targetInst then local pr=targetInst:FindFirstChildWhichIsA("ProximityPrompt",true)if pr and pr.Parent then local reqRealm=pr.Parent:GetAttribute("StationRealm")or 0 local reqStage=pr.Parent:GetAttribute("RequiredStage")or 1
if(curRealm>reqRealm)or(curRealm==reqRealm and curStage>=reqStage)then
markerCand={prompt=pr,stationType=pr.Parent:GetAttribute("StationType")or pr.Parent.Parent.Name,mult=pr.Parent:GetAttribute("StationMultiplier")or 1,pos=pr.Parent:IsA("BasePart")and pr.Parent.Position or pr.Parent:GetPivot().Position,}markerCand.inCave=isCavePos(markerCand.pos)else
sawLockedTarget=true
end
end
end
end local cands=getUnlockedStations(statCap,filterSet)if markerCand then local markerNearSup=false
if markerCand.pos then
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-markerCand.pos).Magnitude<=210 then
markerNearSup=true
break
end
end
end local best=cands[1]local canUpgrade=preferBest or filterSet==nil or(filterSet and best and filterSet[best.stationType])if best and not best.skipped and canUpgrade and(markerNearSup or best.mult>markerCand.mult)then
return best,false,cands
end
return markerCand,false,cands
end
if cands[1]then
return cands[1],false,cands
end
if targetPos then local world=workspace:FindFirstChild("World1")local stations=world and world:FindFirstChild("TrainingStations")if stations then local bestNear,bestDist=nil,55
for _,d in ipairs(stations:GetDescendants())do
if d:IsA("ProximityPrompt")and d.Parent then local p=d.Parent local stType=p:GetAttribute("StationType")local stStat=p:GetAttribute("StationStat")if stType and stStat==statCap and(not filterSet or filterSet[stType])then local pos=p:IsA("BasePart")and p.Position or p:GetPivot().Position local dist=(pos-targetPos).Magnitude
if dist<bestDist then local reqR=p:GetAttribute("StationRealm")or 0 local reqS=p:GetAttribute("RequiredStage")or 1
if(curRealm>reqR)or(curRealm==reqR and curStage>=reqS)then
bestDist=dist
bestNear={prompt=d,stationType=stType,mult=p:GetAttribute("StationMultiplier")or 1,pos=pos,inCave=isCavePos(pos)}else
sawLockedTarget=true
end
end
end
end
end
if bestNear then return bestNear,false end
end
end
return nil,sawLockedTarget
end local function armStationRush(goalPos)local _,_,r0=getChar()local d=(r0 and goalPos)and(r0.Position-goalPos).Magnitude or 1600 local cap=(goalPos and not isCavePos(goalPos))and 38 or 24
state.rushMountUntil=math.max(state.rushMountUntil or 0,os.clock()+math.clamp(d/85+16,18,cap))end local chosen,sawLocked,candList=findChosenStation()if not chosen and not sawLocked and(targetPos~=nil or grottoHint)then local cdKey=tostring(markerPath or targetPos)if(state.stationLockCooldown[cdKey]or 0)<os.clock()then
leaveStation()state.statusText="Heading to quest station..."if targetPos then
armStationRush(targetPos)travelTo(targetPos+Vector3.new(0,2,0),stopCond)else local gEnv=getgenv and getgenv().__TocEnv
if gEnv and gEnv.ensureCaveState then gEnv.ensureCaveState(true,stopCond)end
end local wt=os.clock()while os.clock()-wt<2.5 and not(markerPath and resolvePath(markerPath))do
task.wait(0.1)end
chosen,sawLocked,candList=findChosenStation()if not chosen and sawLocked then
state.stationLockCooldown[cdKey]=os.clock()+20
end
end
end local usedFallback=false
if not chosen and(filterSet or markerPath)then local fb=getUnlockedStations(statCap,nil)chosen=fb[1]candList=fb
usedFallback=true
end
if not chosen then
state.rushMountUntil=nil
state.statusText="No unlocked "..statCap.." station!"task.wait(1)return false
end local queue={}local seenCand={}local function pushCand(item)if not item then return end local k=item.skipKey or(tostring(item.stationType).."@"..tostring(item.pos))if not seenCand[k]then
seenCand[k]=true
table.insert(queue,item)end
end
pushCand(chosen)if(not filterSet)or usedFallback then
for _,item in ipairs(candList or{})do
pushCand(item)if #queue>=3 then break end
end
end local mountedStation=false
for _,cand in ipairs(queue)do
if not state.running or not state.autoQuest or isInTrialOrBreakthrough()or stopCond()then
state.rushMountUntil=nil
return false
end
chosen=cand local function markSkip()local _,hChk=getChar()if not filterSet and chosen.skipKey and state.running and state.autoQuest and hChk and hChk.Health>0
and not isInTrialOrBreakthrough()and not(stopCond and stopCond())then
state.stationSkipUntil=state.stationSkipUntil or{}state.stationSkipUntil[chosen.skipKey]=os.clock()+45
end
end
if chosen.isZone then local zoneReady=true local gEnvZ=getgenv and getgenv().__TocEnv local destInYS=chosen.pos and isYellowSpringsPos(chosen.pos)local _,_,hrpZ=getChar()local curInYS=hrpZ and isYellowSpringsPos(hrpZ.Position)if destInYS and not curInYS then
if gEnvZ and gEnvZ.ensureYellowSpringsState then
leaveStation()zoneReady=gEnvZ.ensureYellowSpringsState(true,stopCond)==true
end
elseif(chosen.inCave==true)~=isInCaveNow()then
if gEnvZ and gEnvZ.ensureCaveState then
leaveStation()zoneReady=gEnvZ.ensureCaveState(chosen.inCave==true,stopCond)==true
end
end
if zoneReady and chosen.areaName=="Hall of the Ten Courts"and gEnvZ and gEnvZ.fightMobs then
safeRequestStreamAround(chosen.pos,0.5)local function findLiveYanluo()local w1=workspace:FindFirstChild("World1")local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")local mobsF=am or(w1 and w1:FindFirstChild("Mobs"))if not mobsF then return nil end
for _,m in ipairs(mobsF:GetChildren())do local mid=tostring(m:GetAttribute("MobId")or m.Name)if mid=="YanluoKing"or mid:find("YanluoKing",1,true)then local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if mh and mh.Health>0 and mp and(mp-chosen.pos).Magnitude<=230 then
return m
end
end
end
return nil
end local yanMob=findLiveYanluo()if yanMob then local _,myHum=getChar()local crFn=getgenv and getgenv().__TocCombatReadiness
if myHum and(not crFn or crFn(yanMob,myHum))then
state.statusText="Clearing Yanluo King -> Hall of Ten Courts (x250M)"pcall(gEnvZ.fightMobs,{mob="YanluoKing",inCave=true,targetPosition=chosen.pos,text="Clearing Yanluo King for Hall of Ten Courts (x250M)",},stopCond)if findLiveYanluo()then
zoneReady=false
end
else
zoneReady=false
end
end
end
if zoneReady then
if chosen.pos and not isCavePos(chosen.pos)then
armStationRush(chosen.pos)else
state.rushMountUntil=nil
end local trainToolFn=(gEnvZ and gEnvZ.trainWithTool)or trainWithTool local okZone=trainToolFn(chosen.toolName,chosen.pos,stopCond,chosen,usedFallback and nil or filterSet,preferBest or usedFallback or(filterSet==nil))if okZone then
return true
end
end
markSkip()else local candReady=true
if(chosen.inCave==true)~=isInCaveNow()then local gEnv=getgenv and getgenv().__TocEnv
if gEnv and gEnv.ensureCaveState then
leaveStation()if not gEnv.ensureCaveState(chosen.inCave==true,stopCond)then
candReady=false
end
end
end
if candReady and(not chosen.prompt or not chosen.prompt.Parent)then
if chosen.pos then
leaveStation()state.statusText="Heading to "..tostring(chosen.stationType or statCap).."..."armStationRush(chosen.pos)local reached=travelTo(chosen.pos+Vector3.new(0,2,0),stopCond)local _,_,rpNow=getChar()if reached or(rpNow and(rpNow.Position-chosen.pos).Magnitude<=55)then
safeRequestStreamAround(chosen.pos,0.8)local wt=os.clock()while os.clock()-wt<4.5 do local bestMatch,bestMatchDist=nil,math.huge
for _,c in ipairs(getUnlockedStations(statCap,nil))do
if c.stationType==chosen.stationType and c.prompt and c.prompt.Parent then local dMatch=(chosen.pos and c.pos)and(c.pos-chosen.pos).Magnitude or 0
if not bestMatch or((not c.skipped and bestMatch.skipped)or((c.skipped==bestMatch.skipped)and dMatch<bestMatchDist))then
bestMatch=c
bestMatchDist=dMatch
end
end
end
if bestMatch then
chosen=bestMatch
break
end
task.wait(0.12)end
end
end
if not chosen.prompt or not chosen.prompt.Parent then
candReady=false
end
end
if candReady then
state.statusText=string.format(usedFallback and "Pre-farming %s @ %s (x%s)"or "Training %s @ %s (x%s)",statCap,tostring(chosen.stationType),tostring(chosen.mult))if lp:GetAttribute("CurrentTrainingStation")~=chosen.stationType then
leaveStation()local _,hmPre,rpPre=getChar()if isFlightBusyOrResidual(hmPre,rpPre)and(not chosen.pos or not rpPre or(rpPre.Position-chosen.pos).Magnitude<=28)then
ensureFlight(false)end local gEnvS=getgenv and getgenv().__TocEnv local saveShrineFn=(gEnvS and gEnvS.maybeSaveTrainShrine)or maybeSaveTrainShrine
saveShrineFn(chosen.pos)local function isMountedNow()return lp:GetAttribute("CurrentTrainingStation")~=nil
end local _,_,rpArr=getChar()if not rpArr or not chosen.pos or(rpArr.Position-chosen.pos).Magnitude>28 then
armStationRush(chosen.pos)else
state.rushMountUntil=nil
end local mounted=triggerPrompt(chosen.prompt,Vector3.new(0,1.5,0),true,isMountedNow)or triggerPrompt(chosen.prompt,Vector3.new(0,1.5,-3.5),true,isMountedNow)if not mounted and not isMountedNow()then
state.rushMountUntil=nil local _,hmRetry,rpRetry=getChar()if isFlightBusyOrResidual(hmRetry,rpRetry)then
ensureFlight(false)end
task.wait(0.15)if chosen.prompt and chosen.prompt.Parent then
mounted=triggerPrompt(chosen.prompt,Vector3.new(0,1.5,-2.8),false,isMountedNow)end
end
if mounted and not isMountedNow()then local t=os.clock()while lp:GetAttribute("CurrentTrainingStation")==nil and os.clock()-t<1.8 do
task.wait(0.03)end
end
state.rushMountUntil=nil
end
if lp:GetAttribute("CurrentTrainingStation")~=nil then
mountedStation=true
break
end local _,hmStuck,rpStuck=getChar()if isFlightBusyOrResidual(hmStuck,rpStuck)then
ensureFlight(false)end
end
state.rushMountUntil=nil
markSkip()end
end
if not mountedStation or lp:GetAttribute("CurrentTrainingStation")==nil then
state.rushMountUntil=nil
return false
end local startRealm,startStage=readCurProgress()local statVal0=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(statCap)and tonumber(lp.Stats[statCap].Value)or 0 local mountedAt=os.clock()local trainExit="stop"local function emitTrainEnd(reason)local dt=os.clock()-mountedAt
if dt<1.0 and reason=="stop"then return end local sv1=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(statCap)and tonumber(lp.Stats[statCap].Value)or statVal0
diagLog("TRAIN","TRAIN_END",{stat=statCap,station=tostring(chosen.stationType or ""),mult=tonumber(chosen.mult)or 1,isZone=false,sec=math.floor(dt*10)/10,gain=math.max(0,sv1-statVal0),skips=0,zRetries=0,pill=didEntryPill==true,exit=reason or trainExit,})end local lastCheck=os.clock()local lastUnlockCheck=os.clock()local lastUpdCheck=os.clock()local lastUrgentBossChk=mountedAt local lastUrgentChestChk=mountedAt local lastDangerT=0
 local didEntryPill=false
state.activeTrainMult=chosen.mult or 1 local lastStationFire=0 local function fireStationIfIdle()if not state.running or not state.autoQuest then return end
if lp:GetAttribute("CurrentTrainingStation")==nil then return end
if lp:GetAttribute("TrainingStationState")=="Idle"and lp:GetAttribute("IsBreakingThrough")~=true then local nowF=os.clock()if nowF-lastStationFire>=0.16 then
lastStationFire=nowF
state.lastStationActionAt=nowF
R.TrainingStationAction:FireServer()end
end
end
if state._stationStateConn then
pcall(function()state._stationStateConn:Disconnect()end)state._stationStateConn=nil
end local stStateConn=lp:GetAttributeChangedSignal("TrainingStationState"):Connect(fireStationIfIdle)state._stationStateConn=stStateConn local function cleanupStationLoop()if stStateConn then
pcall(function()stStateConn:Disconnect()end)if state._stationStateConn==stStateConn then
state._stationStateConn=nil
end
stStateConn=nil
end
state.activeTrainMult=nil
end
fireStationIfIdle()while state.running and state.autoQuest and not isInTrialOrBreakthrough()and not stopCond()do
touchLoopBeat()if lp:GetAttribute("CurrentTrainingStation")==nil then
trainExit="dismounted"break
end local nowT=os.clock()if nowT-lastDangerT>=0.45 or lp:GetAttribute("DangerKind")=="Mob"or(state.dangerAlert and nowT<state.dangerAlert.untilAt)then
lastDangerT=nowT local gEv=getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded
if gEv and gEv(nil,{training=true})then
cleanupStationLoop()emitTrainEnd("evade")return false
end
end
if isFlyingNow()then
ensureFlight(false)end
fireStationIfIdle()if not didEntryPill and lp:GetAttribute("TrainingStationState")=="Action"and lp:GetAttribute("IsBreakingThrough")~=true then
didEntryPill=true
state.lastPillCheck=0
ensurePillBuff(statCap)end
if os.clock()-lastUnlockCheck>2.5 then
lastUnlockCheck=os.clock()local nowUnlocked=false local curR,curS=readCurProgress()if usedFallback then
if curR>startRealm or curS>startStage then
nowUnlocked=true
elseif markerPath then local tInst=resolvePath(markerPath)local pr=tInst and tInst:FindFirstChildWhichIsA("ProximityPrompt",true)if pr and pr.Parent then local reqR=pr.Parent:GetAttribute("StationRealm")or 0 local reqS=pr.Parent:GetAttribute("RequiredStage")or 1
nowUnlocked=(curR>reqR)or(curR==reqR and curS>=reqS)end
elseif filterSet then
nowUnlocked=#getUnlockedStations(statCap,filterSet)>0
end
elseif(not filterSet or preferBest or(filterSet and next(filterSet)))and os.clock()-mountedAt>=5.0 then local bestNow=getUnlockedStations(statCap,filterSet,nil,245)[1]if bestNow and not bestNow.skipped and bestNow.mult>(chosen.mult or 1)then
nowUnlocked=true
end
end
if nowUnlocked then trainExit="upgraded";break end
end
if os.clock()-lastCheck>4 then
lastCheck=os.clock()ensurePillBuff(statCap)end
if not state.soulOnlyFocusMode and nowT-mountedAt>=0.8 then
if state.autoFallenRift and nowT-lastUrgentBossChk>=1.2 then local gEnvR=getgenv and getgenv().__TocEnv
if gEnvR and gEnvR.isFallenRiftOpenNow and gEnvR.isFallenRiftOpenNow()then
trainExit="rift"break
end
end
if state.autoBossHunt and(state._bossSpawnDirty or nowT-lastUrgentBossChk>=1.2)then
state._bossSpawnDirty=false
lastUrgentBossChk=nowT
if hasReadyOpBossHunt(true)then trainExit="boss";break end
end
if state.autoChests and(state._chestSpawnDirty or nowT-lastUrgentChestChk>=1.5)then
state._chestSpawnDirty=false
lastUrgentChestChk=nowT
if hasReadyMapChest(true,false,chosen.mult,true)then trainExit="chest";break end
end
end
if not state.soulOnlyFocusMode and os.clock()-lastUpdCheck>18 then
lastUpdCheck=os.clock()local gEnvM=getgenv and getgenv().__TocEnv local maintFn=(gEnvM and gEnvM.periodicTrainMaint)or periodicTrainMaint
if maintFn(statCap,chosen.mult)then
trainExit="maint"break
end
end
if not state.soulOnlyFocusMode and state.autoMendWeapon and state._wearUrgent~=nil then trainExit="wear";break end
task.wait(0.04)end
cleanupStationLoop()emitTrainEnd(trainExit)leaveStation()return true
end
maybeSaveTrainShrine=function(pos)if not pos then return end local _,_,hrp=getChar()if not hrp then return end
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-pos).Magnitude<=420 then
return
end
end
if(hrp.Position-pos).Magnitude<=65 then
autoSaveNearestShrine(pos,45)end
end
periodicTrainMaint=function(statCap,mult)claimAllRewards()autoUpgradeMeridians()autoEquipBestTitle(statCap)autoOptimizeBloodline(statCap)equipBestRoots(statCap)equipBestManual(statCap)pcall(autoClaimSectFree)pcall(autoCombineMapFragments)pcall(autoRefineMaxedManuals)local gEnvU=getgenv and getgenv().__TocEnv
if gEnvU and gEnvU.stepSoulProjection and state.autoSoulProj then
pcall(gEnvU.stepSoulProjection)end
if gEnvU and gEnvU.hasUrgentUpdate1Work and gEnvU.hasUrgentUpdate1Work()then
return true
end
if needsHeavensBlessing(statCap)then
return true
end
return state._wearUrgent~=nil or hasAffordableManualUpgrade()or hasReadyOpBossHunt(true)or shouldFarmStonesForManual()or hasReadyMapChest(true,false,mult,true)end
trainWithTool=function(toolName,targetPos,stopCond,zoneInfo,zoneFilter,zonePreferBest)leaveStation()local statCap=toolName=="Qi Gathering"and "Qi"or "Physique"local areaLabel=tostring((zoneInfo and(zoneInfo.areaName or zoneInfo.stationType))or toolName)local isZoneTarget=zoneInfo~=nil and(zoneInfo.isZone==true or findQiAreaPart(zoneInfo.areaName or zoneInfo.stationType)~=nil)if isZoneTarget and not zoneInfo.isZone then
zoneInfo.isZone=true
end local failedZoneSpots={}local origPos=targetPos local landPos=targetPos local _,_,hrpInit=getChar()local alreadyInZone=isZoneTarget and hrpInit and isCurrentlyInTargetZone(hrpInit.Position,zoneInfo,statCap)if alreadyInZone then
landPos=hrpInit.Position
state.rushMountUntil=nil
elseif origPos then
state.statusText="Heading to "..areaLabel.."..."if isZoneTarget then
landPos=resolveZoneStandPos(zoneInfo,hrpInit and hrpInit.Position,failedZoneSpots)or origPos
else local fl0=rayFloor(origPos+Vector3.new(0,40,0),-180)if fl0 and fl0.Position.Y>=origPos.Y-28 then
landPos=fl0.Position
end
end local reachedTargetZoneEarly=false local zoneTravelStop=function()if stopCond and stopCond()then return true end
if isZoneTarget then local _,_,hChk=getChar()if hChk and not isFlyingNow()and isCurrentlyInTargetZone(hChk.Position,zoneInfo,statCap)then
reachedTargetZoneEarly=true
return true
end
end
return false
end
if not travelTo(landPos+Vector3.new(0,3.5,0),zoneTravelStop)and not reachedTargetZoneEarly then
state.rushMountUntil=nil
return false
end
safeRequestStreamAround(landPos,0.45)local _,_,hrpLand=getChar()if isZoneTarget then
if hrpLand and isCurrentlyInTargetZone(hrpLand.Position,zoneInfo,statCap)then
landPos=hrpLand.Position
else local refined=resolveZoneStandPos(zoneInfo,(hrpLand and hrpLand.Position)or landPos,failedZoneSpots)if refined then
landPos=refined local flatDiff=hrpLand and Vector2.new(hrpLand.Position.X-landPos.X,hrpLand.Position.Z-landPos.Z).Magnitude or 999 local yDiff=hrpLand and math.abs(hrpLand.Position.Y-landPos.Y)or 999
if flatDiff>18 or yDiff>14 then
travelTo(landPos+Vector3.new(0,3.5,0),stopCond)end
end
end
else local probeY=math.max(origPos.Y+80,(hrpLand and hrpLand.Position.Y or origPos.Y)+120)local fl1=rayFloor(Vector3.new(origPos.X,probeY,origPos.Z),-300)local wtS=os.clock()while(not fl1 or fl1.Position.Y<origPos.Y-28)and os.clock()-wtS<0.6 do
task.wait(0.1)fl1=rayFloor(Vector3.new(origPos.X,probeY,origPos.Z),-300)end
if fl1 and(fl1.Position.Y>=origPos.Y-28 or not rayFloor(origPos+Vector3.new(0,40,0),-180))then
landPos=fl1.Position
end
if rescueIfUnderground(landPos)then
_,_,hrpLand=getChar()end
if hrpLand then local flatDiff=Vector2.new(hrpLand.Position.X-landPos.X,hrpLand.Position.Z-landPos.Z).Magnitude local yDiff=math.abs(hrpLand.Position.Y-landPos.Y)if flatDiff>16 or yDiff>14 then
travelTo(landPos+Vector3.new(0,3.5,0),stopCond)rescueIfUnderground(landPos)end
end
end
maybeSaveTrainShrine(landPos)state.rushMountUntil=nil
end local _,hmPre,rpPre=getChar()if isFlightBusyOrResidual(hmPre,rpPre)then
ensureFlight(false)end local char,hum=getChar()if not char or not hum then return false end local tool=lp.Backpack:FindFirstChild(toolName)or char:FindFirstChild(toolName)if not tool then
 local wtTool=os.clock()while state.running and state.autoQuest and not stopCond()and os.clock()-wtTool<1.8 do
task.wait(0.1)char,hum=getChar()if not char or not hum then return false end
tool=lp.Backpack:FindFirstChild(toolName)or char:FindFirstChild(toolName)if tool then break end
end
end
if not tool then return false end
autoEquipBestTitle(statCap)autoOptimizeBloodline(statCap)equipBestRoots(statCap)equipBestManual(statCap)pcall(autoEquipBestRelics,statCap,false)do local gEnvG=getgenv and getgenv().__TocEnv
if gEnvG and gEnvG.equipBestGearSet then
pcall(gEnvG.equipBestGearSet,statCap=="Physique"and "Body"or "Qi",false)end
end
char,hum=getChar()if not char or not hum then return false end
tool=lp.Backpack:FindFirstChild(toolName)or char:FindFirstChild(toolName)if not tool then return false end
hum:EquipTool(tool)if zoneInfo and zoneInfo.mult then
state.statusText=string.format("Training %s @ %s (x%s)",statCap,tostring(zoneInfo.areaName or zoneInfo.stationType),tostring(zoneInfo.mult))elseif zoneInfo and zoneInfo.areaName then
state.statusText="Training "..statCap.." @ "..tostring(zoneInfo.areaName)else
state.statusText="Tool training: "..toolName
end local function finishTool()state.isToolTraining=false
state.toolTrainingStat=nil
if state.autoPausePills then
syncAutoPausePills(true)end local _,hEnd=getChar()if hEnd then pcall(function()hEnd:UnequipTools()end)end local tEx=os.clock()while lp:GetAttribute("TrainingState")=="Exiting"and os.clock()-tEx<0.8 do
task.wait(0.05)end
end local mountedAt=os.clock()local statValT0=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(statCap)and tonumber(lp.Stats[statCap].Value)or 0 local totalZoneRetries=0 local toolExit="stop"local function emitToolTrainEnd(reason)local dt=os.clock()-mountedAt
if dt<1.0 and reason=="stop"then return end local sv1=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(statCap)and tonumber(lp.Stats[statCap].Value)or statValT0
diagLog("TRAIN","TRAIN_END",{stat=statCap,station=areaLabel,mult=tonumber(zoneInfo and zoneInfo.mult)or 1,isZone=isZoneTarget==true,sec=math.floor(dt*10)/10,gain=math.max(0,sv1-statValT0),skips=0,zRetries=totalZoneRetries,pill=true,exit=reason or toolExit,})end local lastPillT,lastUnlockT,lastUpdT,lastDangerT,zoneInactiveSince,zoneRetryCount=os.clock(),os.clock(),os.clock(),0,0,0 local lastGainVal,lastGainAt,zeroGainRec=statValT0,mountedAt,0
 local lastUrgentBossChk,lastUrgentChestChk=mountedAt,mountedAt
if state.running and state.autoQuest and not isInTrialOrBreakthrough()and not stopCond()then
state.isToolTraining=true
state.toolTrainingStat=statCap
state.lastPillCheck=0
ensurePillBuff(statCap)end
while state.running and state.autoQuest and not isInTrialOrBreakthrough()and not stopCond()do
touchLoopBeat()local c2,h2,r2=getChar()if not c2 or not h2 or h2.Health<=0 then break end local nowT=os.clock()if nowT-lastDangerT>=0.45 or lp:GetAttribute("DangerKind")=="Mob"or(state.dangerAlert and nowT<state.dangerAlert.untilAt)then
lastDangerT=nowT local gEv=getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded local clearedYan=false
if zoneInfo and zoneInfo.areaName=="Hall of the Ten Courts"and r2 then local w1=workspace:FindFirstChild("World1")local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")local mobsF=am or(w1 and w1:FindFirstChild("Mobs"))local yanMob=nil
if mobsF then
for _,m in ipairs(mobsF:GetChildren())do local mid=tostring(m:GetAttribute("MobId")or m.Name)if mid=="YanluoKing"or mid:find("YanluoKing",1,true)then local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if mh and mh.Health>0 and mp and(mp-r2.Position).Magnitude<=190 then
yanMob=m;break
end
end
end
end local crFn=getgenv and getgenv().__TocCombatReadiness local fFn=getgenv().__TocEnv and getgenv().__TocEnv.fightMobs
if yanMob and fFn and(not crFn or crFn(yanMob,h2))then
finishTool()pcall(fFn,{mob="YanluoKing",inCave=true,targetPosition=landPos or r2.Position,text="Clearing respawned Yanluo King (Hall of Ten Courts)",},stopCond)local _,hRes,rRes=getChar()if hRes and hRes.Health>0 and rRes then local t2=lp.Backpack:FindFirstChild(toolName)or hRes.Parent:FindFirstChild(toolName)if t2 then pcall(function()hRes:EquipTool(t2)end)end
state.isToolTraining=true
state.toolTrainingStat=statCap
clearedYan=true
else
return false
end
end
end
if not clearedYan and gEv and gEv(nil,{training=true})then
finishTool()return false
end
end
if isFlyingNow()then
ensureFlight(false)end
if landPos and r2 and r2.Position.Y<landPos.Y-2.5 and not(isZoneTarget and isOpenSkyStandable(r2.Position))then
rescueIfUnderground(landPos)_,_,r2=getChar()end local outOfBounds=false
if landPos and r2 and not isFlyingNow()then
if isZoneTarget then
outOfBounds=not isCurrentlyInTargetZone(r2.Position,zoneInfo,statCap)else
outOfBounds=(r2.Position-landPos).Magnitude>28
end
end
if outOfBounds then
pcall(function()h2:UnequipTools()end)state.statusText="Returning to "..areaLabel.."..."if isZoneTarget then
landPos=resolveZoneStandPos(zoneInfo,r2.Position,failedZoneSpots)or landPos
end
travelTo(landPos+Vector3.new(0,3.5,0),stopCond)ensureFlight(false)if not isZoneTarget or not isOpenSkyStandable(r2.Position)then
rescueIfUnderground(landPos)end
end
if not tool or not tool.Parent then
tool=lp.Backpack:FindFirstChild(toolName)or c2:FindFirstChild(toolName)if not tool then break end
end
if tool.Parent~=c2 then
pcall(function()h2:EquipTool(tool)end)end
if toolName~="Qi Gathering"or(lp:GetAttribute("TrainingState")~="Training"and lp:GetAttribute("TrainingState")~="Entering")then
pcall(function()tool:Activate()end)end
do local curSV=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(statCap)and tonumber(lp.Stats[statCap].Value)or lastGainVal
if curSV>lastGainVal then
lastGainVal=curSV
lastGainAt=nowT
zeroGainRec=0
elseif nowT-lastGainAt>=8.0 and not outOfBounds and not isFlyingNow()then
lastGainAt=nowT
zeroGainRec+=1
pcall(function()h2:UnequipTools()end)task.wait(0.25)if zeroGainRec>=2 and r2 and landPos then local nDir=Vector3.new(landPos.X-r2.Position.X,0,landPos.Z-r2.Position.Z)nDir=nDir.Magnitude>0.5 and nDir.Unit or Vector3.new(1,0,0)h2:MoveTo(r2.Position+nDir*4)task.wait(0.3)end
tool=lp.Backpack:FindFirstChild(toolName)or c2:FindFirstChild(toolName)if tool and h2.Parent then
pcall(function()h2:EquipTool(tool)end)task.wait(0.1)pcall(function()tool:Activate()end)end
end
end
if isZoneTarget and zoneInfo.mult and zoneInfo.mult>=100 and r2 and not isFlyingNow()and not outOfBounds then local areaAttr=(statCap=="Qi")and "CurrentQiAreaMultiplier"or "CurrentPhysiqueAreaMultiplier"local activeAreaMult=tonumber(lp:GetAttribute(areaAttr))or 1
if activeAreaMult<zoneInfo.mult and(lp:GetAttribute("TrainingState")=="Training"or lp:GetAttribute("TrainingState")=="Entering")then
if zoneInactiveSince==0 then
zoneInactiveSince=nowT
elseif nowT-zoneInactiveSince>=2.2 then
zoneInactiveSince=nowT
zoneRetryCount=zoneRetryCount+1
totalZoneRetries=totalZoneRetries+1
if zoneRetryCount>3 then
emitToolTrainEnd("zone_retry_fail")finishTool()return false
end
table.insert(failedZoneSpots,r2.Position)pcall(function()h2:UnequipTools()end)local retryPos=resolveZoneStandPos(zoneInfo,r2.Position,failedZoneSpots)or origPos
landPos=retryPos or landPos
safeRequestStreamAround(landPos,0.5)travelTo(landPos+Vector3.new(0,3.5,0),stopCond)ensureFlight(false)if not isOpenSkyStandable(landPos)then
rescueIfUnderground(landPos)end
end
else
zoneInactiveSince=0
zoneRetryCount=0
end
else
zoneInactiveSince=0
end
if zoneInfo and zoneInfo.mult and(not zoneFilter or zonePreferBest)and nowT-lastUnlockT>2.5 and nowT-mountedAt>=5.0 then
lastUnlockT=nowT local bestNow=getUnlockedStations(statCap,zoneFilter,nil,245)[1]if bestNow and not bestNow.skipped and bestNow.mult>(zoneInfo.mult or 1)then
toolExit="upgraded"break
end
end
if nowT-lastPillT>4 then
lastPillT=nowT
ensurePillBuff(statCap)end
if not state.soulOnlyFocusMode and nowT-mountedAt>=0.8 then
if state.autoFallenRift and nowT-lastUrgentBossChk>=1.2 then local gEnvR=getgenv and getgenv().__TocEnv
if gEnvR and gEnvR.isFallenRiftOpenNow and gEnvR.isFallenRiftOpenNow()then
toolExit="rift"break
end
end
if state.autoBossHunt and(state._bossSpawnDirty or nowT-lastUrgentBossChk>=1.2)then
state._bossSpawnDirty=false
lastUrgentBossChk=nowT
if hasReadyOpBossHunt(true)then toolExit="boss";break end
end
if state.autoChests and(state._chestSpawnDirty or nowT-lastUrgentChestChk>=1.5)then
state._chestSpawnDirty=false
lastUrgentChestChk=nowT
if hasReadyMapChest(true,false,zoneInfo and zoneInfo.mult or 1,true)then toolExit="chest";break end
end
end
if not state.soulOnlyFocusMode and nowT-lastUpdT>18 then
lastUpdT=nowT
if periodicTrainMaint(statCap,zoneInfo and zoneInfo.mult or 1)then
toolExit="maint"break
end
end
task.wait(0.12)end
emitToolTrainEnd(toolExit)finishTool()return true
end
local function refreshSkillMeta(force)local now=os.clock()if not force and state.skillMeta and(now-(state.skillMeta.at or 0)<30)then
return state.skillMeta
end local ok,sState=safeInvoke(R.GetSkillState,5.5)if ok and type(sState)=="table"then local byId={}for _,s in ipairs(sState.skills or{})do
byId[s.id]=s
end
state.skillMeta={at=now,raw=sState,byId=byId,owned=sState.ownedSkills or{}}state.ownedGoldenBell=state.skillMeta.owned.GoldenBell==true
state.dashSkillId=state.skillMeta.owned.VoidStep and "VoidStep"or "QiDash"end
return state.skillMeta
end
local function isSkillBusyAttr()local isProjSoul=(lp:GetAttribute("SoulProjected")==true)return lp:GetAttribute("HitStunned")==true
or lp:GetAttribute("IsFlightBoosting")==true
or lp:GetAttribute("IsCallingThunder")==true
or lp:GetAttribute("IsChargingQiBlast")==true
or lp:GetAttribute("IsDharmaCharging")==true
or lp:GetAttribute("IsGoldenBell")==true
or lp:GetAttribute("IsSoulReaping")==true
or lp:GetAttribute("Skill_QiankunSack_Active")==true
or(not isProjSoul and(lp:GetAttribute("CurrentTrainingStation")~=nil
or lp:GetAttribute("TrainingState")=="Entering"or lp:GetAttribute("TrainingState")=="Exiting"or lp:GetAttribute("TrainingType")=="RootAwakening"or isActivelyTraining()))or os.clock()<(state._channelBusyUntil or 0)end
local function fireSkillRemote(...)if isInSectBaseNow()then return false end local args=table.pack(...)return pcall(function()R.RequestSkill:FireServer(table.unpack(args,1,args.n))end)end
local function isCharSkillReady(hm,hrp)return hm and hrp and hrp.Parent and hm.Health>0
and hm:GetState()~=Enum.HumanoidStateType.Dead
and lp:GetAttribute("RespawnCovered")~=true
and(os.clock()-(state.lastCharSpawnAt or 0)>=0.75)end
local function castSkillImpl(skillId,aimPos,isAsync,targetInst)if isSkillBusyAttr()or os.clock()<(state._actionBusyUntil or 0)then
return false
end
if isAsync and(lp:GetAttribute("IsAbsoluteZeroDomainGrowing")==true or lp:GetAttribute("IsSoulflameDomainGrowing")==true
or state.combatBlocking or lp:GetAttribute("IsBlocking")==true)then
return false
end local meta=isAsync and refreshSkillMeta(false)or refreshSkillMeta(state.skillMeta==nil)local info=meta and meta.byId and meta.byId[skillId]if not info or not info.owned or info.replaced==true then return false end local baseCd=tonumber(info.cooldown)or 0
if skillId=="QiBlast"then
baseCd=math.max(baseCd+0.85,lp:GetAttribute("Awakened_QiBlast")==true and 25.5 or 5.65)elseif skillId=="FloatingSword"then
baseCd=math.max(baseCd+0.9,11.9)elseif baseCd>0 then
baseCd=baseCd+0.3
end local nowSk=os.clock()if state._skillCdUntil and nowSk<(state._skillCdUntil[skillId]or 0)then
return false
end local lastUse=state.lastSkillUse[skillId]if baseCd>0 and lastUse and(nowSk-lastUse)<baseCd then
return false
end
if not isAsync and(state.combatBlocking or lp:GetAttribute("IsBlocking")==true)then
state.combatBlocking=false
fireSkillRemote("Block","Stop")end local _,hm,hrp=getChar()if not hrp then return false end
if(skillId=="SoulflameDomain"or skillId=="AbsoluteZeroDomain")and not isCharSkillReady(hm,hrp)then
return false
end local tPos=aimPos or(hrp.Position+hrp.CFrame.LookVector*20)local dir=(tPos-hrp.Position)dir=dir.Magnitude>0.1 and dir.Unit or hrp.CFrame.LookVector local payload
if skillId=="QiDash"or skillId=="VoidStep"then local lv,rv=hrp.CFrame.LookVector,hrp.CFrame.RightVector local f,rt=dir:Dot(Vector3.new(lv.X,0,lv.Z)),dir:Dot(Vector3.new(rv.X,0,rv.Z))local dStr=math.abs(f)>=math.abs(rt)and(f>=0 and "Forward"or "Backward")or(rt>=0 and "Right"or "Left")payload={direction=dStr,lockTarget=nil}else
payload={aimOrigin=hrp.Position,aimDirection=dir,targetPosition=tPos,targetInstance=targetInst}end
if skillId=="QiBlast"then local prepAt=os.clock()state.lastSkillUse["QiBlast"]=prepAt
state._actionBusyUntil=math.max(state._actionBusyUntil or 0,prepAt+0.42)state._qiBlastPending={at=prepAt,tPos=tPos,targetInst=targetInst,dir=dir,payload=payload}fireSkillRemote("QiBlast","PrepareCast",payload)if not isAsync then task.wait(0.14)end
elseif skillId=="HeavenlyThunder"then
state._actionBusyUntil=math.max(state._actionBusyUntil or 0,os.clock()+0.95)fireSkillRemote("HeavenlyThunder","Cast",payload)elseif info.skillType=="Toggle"then
fireSkillRemote(skillId,info.category=="Form"and "ToggleForm"or "Toggle")elseif info.skillType=="Channel"or skillId=="QiankunSack"or(info.input and info.input.action=="Hold")then local dur=(skillId=="QiankunSack")and 0.65 or(isAsync and 0.35 or 0.25)state._channelBusyUntil=os.clock()+dur+0.18
state._actionBusyUntil=math.max(state._actionBusyUntil or 0,state._channelBusyUntil)fireSkillRemote(skillId,"Start",payload)if isAsync then
task.delay(dur,function()fireSkillRemote(skillId,"Stop")end)else
task.wait(dur)fireSkillRemote(skillId,"Stop")end
else local busyDur=(skillId=="RiftSlash"and 1.15)or(skillId=="FloatingSword"and 0.75)or 0.46
state._actionBusyUntil=math.max(state._actionBusyUntil or 0,os.clock()+busyDur)fireSkillRemote(skillId,"Cast",payload)end
state.lastSkillUse[skillId]=os.clock()local gDC=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagRecordSkillCast
if gDC then pcall(gDC,skillId,state.activeFightMob,state._manaGuardActive==true)end
return true
end
local function castSkillFast(skillId,aimPos,targetInst)return castSkillImpl(skillId,aimPos,true,targetInst)end
local function castSkill(skillId,aimPos,targetInst)return castSkillImpl(skillId,aimPos,false,targetInst)end
if getgenv and getgenv().__TocEnv then
getgenv().__TocEnv.castSkill=castSkill
end
local PATH_TO_WEP_KIND={Dagger="Dagger",Spear="Spear",Saber="Greatsword",Sword="Sword"}
local function ensureWeaponDrawnState(wantKind)local char,hum=getChar()if not char or not hum or hum.Health<=0 then return false end
if wantKind==nil then
if lp:GetAttribute("WeaponDrawn")==true then
pcall(function()hum:UnequipTools()end)end
return true
end
if lp:GetAttribute("WeaponKind")~=wantKind then return false end
if lp:GetAttribute("WeaponDrawn")==true then return true end local tool=nil
for _,c in ipairs(char:GetChildren())do
if c:IsA("Tool")and c:GetAttribute("CombatWeapon")==true then tool=c;break end
end
if not tool then local bp=lp:FindFirstChildOfClass("Backpack")if bp then
for _,c in ipairs(bp:GetChildren())do
if c:IsA("Tool")and c:GetAttribute("CombatWeapon")==true then tool=c;break end
end
end
end
if tool then
if tool.Parent~=char then
pcall(function()hum:EquipTool(tool)end)end
return true
elseif R.ForgeRequest and os.clock()-(state._lastWepResync or 0)>=6 then
state._lastWepResync=os.clock()task.spawn(function()pcall(function()R.ForgeRequest:InvokeServer("ResyncWeapon")end)end)end
return false
end
local function ensureFloatingSwordForm(wantOriginal)if lp:GetAttribute("Awakened_FloatingSword")~=true or not R.PathRequest then return false end
wantOriginal=(wantOriginal==true)local nowF=os.clock()if state._fsFormOrig==wantOriginal and nowF-(state._fsFormAt or 0)<45 then
return true
end
if nowF-(state._fsFormAt or 0)<0.9 then return false end
state._fsFormAt=nowF local okF,r1=pcall(function()return R.PathRequest:InvokeServer("SetForm",{skill="FloatingSword",on=not wantOriginal})end)if okF and r1~=false then
state._fsFormOrig=wantOriginal local wrongActive=(wantOriginal and lp:GetAttribute("SwordManifest")==true)or((not wantOriginal)and lp:GetAttribute("Skill_FloatingSword_Active")==true and lp:GetAttribute("SwordManifest")~=true)if wrongActive then local _,_,hrpF=getChar()if hrpF then local posF,dirF=hrpF.Position,hrpF.CFrame.LookVector
pcall(function()R.RequestSkill:FireServer("FloatingSword","Cast",{aimOrigin=posF,aimDirection=dirF,targetPosition=posF+dirF*10,targetInstance=nil,})end)state._fsEndedAt=nowF
state.lastSkillUse["FloatingSword"]=nowF
end
end
return true
end
return false
end
local function ensureCombatBuffs(inCombat,targetHum,force,pathFocus,bossFight,preferOrigSword,isAerialKite)local _,hm,hrp=getChar()local isProjSoul=(lp:GetAttribute("SoulProjected")==true)if not hrp or not hm or hm.Health<=0 or isInTrialOrBreakthrough()or(not isProjSoul and(isActivelyTraining()or lp:GetAttribute("CurrentTrainingStation")~=nil
or lp:GetAttribute("TrainingState")=="Entering"or lp:GetAttribute("TrainingState")=="Exiting"))then
return
end local flying=isFlyingNow()local groundedOk=(not flying)and(not hrp.Anchored)and(not isLegitAnchor())local myHp=hm.MaxHealth local isPathGrind=(pathFocus~=nil)local swordFocus=(pathFocus=="Sword")local targetRatio=(targetHum and targetHum.MaxHealth or 0)/math.max(1,myHp)local throttleDmg=isPathGrind and(not targetHum or targetRatio<0.05)if isPathGrind and not swordFocus and lp:GetAttribute("Skill_FloatingSword_Active")==true then
 local posStop=hrp.Position local dirStop=hrp.CFrame.LookVector
state._fsWasActive=false
state._fsEndedAt=os.clock()state.lastSkillUse["FloatingSword"]=os.clock()pcall(function()R.RequestSkill:FireServer("FloatingSword","Cast",{aimOrigin=posStop,aimDirection=dirStop,targetPosition=posStop+dirStop*10,targetInstance=nil,})end)end
if throttleDmg then
if lp:GetAttribute("Skill_QiStrengthening_Active")==true and not isSkillBusyAttr()then
fireSkillRemote("QiStrengthening","ToggleForm")end
if lp:GetAttribute("Skill_SoulflameDomain_Active")==true and not isSkillBusyAttr()then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("SoulflameDomain","Toggle")end
if lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true and not isSkillBusyAttr()then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("AbsoluteZeroDomain","Toggle")end
if swordFocus and inCombat and not state._manaGuardActive then local metaS=refreshSkillMeta(false)local nowS=os.clock()local fsActS=(lp:GetAttribute("Skill_FloatingSword_Active")==true or lp:GetAttribute("SwordManifest")==true)if fsActS then state._fsWasActive=true
elseif state._fsWasActive then state._fsWasActive=false;state._fsEndedAt=nowS end local fsCdS=state._skillCdUntil and state._skillCdUntil["FloatingSword"]or 0
if metaS and metaS.owned and metaS.owned.FloatingSword and not fsActS
and nowS>=fsCdS and nowS-(state._fsEndedAt or 0)>=11.5
and nowS-(state.lastSkillUse["FloatingSword"]or 0)>11.5 then
castSkillFast("FloatingSword",hrp.Position)end
end
return
end local activeMob=state.activeFightMob local nearSuper=false
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and dg.mob~=activeMob and(dg.pos-hrp.Position).Magnitude<=235 then
nearSuper=true
break
end
end
if nearSuper then
if lp:GetAttribute("Skill_SoulflameDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("SoulflameDomain","Toggle")end
if lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("AbsoluteZeroDomain","Toggle")end
end
if not force and os.clock()-(state.lastCombatBuffCheck or 0)<1.5 then
return
end
state.lastCombatBuffCheck=os.clock()local meta=refreshSkillMeta(false)local owned=meta and meta.owned
if not owned then return end local qiEnObj=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("CurrentQiEnergy")
 local maxQiEnObj=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("MaxQiEnergy")local qiFracNow=(qiEnObj and maxQiEnObj and maxQiEnObj.Value>0)and(qiEnObj.Value/maxQiEnObj.Value)or 1.0
if not state._manaGuardActive and qiFracNow<0.20 then
state._manaGuardActive=true
state._manaGuardAt=os.clock()local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SKILL","MANA_GUARD",{on=true,qiPct=math.floor(qiFracNow*100),status="Mana Guard ON (<20%)"})end
elseif state._manaGuardActive and qiFracNow>=0.45 then local durM=math.floor((os.clock()-(state._manaGuardAt or os.clock()))*10)/10
state._manaGuardActive=false local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SKILL","MANA_GUARD",{on=false,qiPct=math.floor(qiFracNow*100),sec=durM,status="Mana Guard OFF (>=45%)"})end
end
if state._manaGuardActive then
if lp:GetAttribute("Skill_QiStrengthening_Active")==true and not isSkillBusyAttr()then
fireSkillRemote("QiStrengthening","ToggleForm")end
if lp:GetAttribute("Skill_SoulflameDomain_Active")==true and not isSkillBusyAttr()then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("SoulflameDomain","Toggle")end
if lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true and not isSkillBusyAttr()then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("AbsoluteZeroDomain","Toggle")end
end local weakMobSaveQi=(not bossFight)and inCombat and targetHum~=nil and targetRatio<0.05 local hasQiEn=(not state._manaGuardActive)and(qiFracNow>=0.20)if weakMobSaveQi and qiFracNow<0.70 and os.clock()>=(state._actionBusyUntil or 0)then
if lp:GetAttribute("Skill_QiStrengthening_Active")==true and not isSkillBusyAttr()and os.clock()>=((state._skillCdUntil and state._skillCdUntil["QiStrengthening"])or 0)then
state._actionBusyUntil=math.max(state._actionBusyUntil or 0,os.clock()+0.32)fireSkillRemote("QiStrengthening","ToggleForm")end
if lp:GetAttribute("Skill_SoulflameDomain_Active")==true and not isSkillBusyAttr()then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("SoulflameDomain","Toggle")end
if lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true and not isSkillBusyAttr()then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("AbsoluteZeroDomain","Toggle")end
end
if not weakMobSaveQi and owned.QiStrengthening and hasQiEn and lp:GetAttribute("Skill_QiStrengthening_Active")~=true and not isSkillBusyAttr()and os.clock()>=(state._actionBusyUntil or 0)and os.clock()>=((state._skillCdUntil and state._skillCdUntil["QiStrengthening"])or 0)then
state._actionBusyUntil=math.max(state._actionBusyUntil or 0,os.clock()+0.32)fireSkillRemote("QiStrengthening","ToggleForm")end
if not isAerialKite and not(isPathGrind and not swordFocus)and inCombat and owned.FloatingSword and not state._manaGuardActive and(not weakMobSaveQi or qiFracNow>=0.45)then local wantOrigFS=(preferOrigSword==true)or((not bossFight)and targetRatio<0.65)ensureFloatingSwordForm(wantOrigFS)local nowF=os.clock()local fsActB=(lp:GetAttribute("Skill_FloatingSword_Active")==true or lp:GetAttribute("SwordManifest")==true)if fsActB then
state._fsWasActive=true
elseif state._fsWasActive then
state._fsWasActive=false
state._fsEndedAt=nowF
end local fsInfo=meta.byId and meta.byId.FloatingSword local fsCd=math.max(11.9,(fsInfo and tonumber(fsInfo.cooldown)or 0)+0.9)local fsCdUntil=state._skillCdUntil and state._skillCdUntil["FloatingSword"]or 0
if not fsActB and nowF>=fsCdUntil and nowF-(state._fsEndedAt or 0)>=fsCd
and nowF-(state.lastSkillUse["FloatingSword"]or 0)>fsCd then
castSkillFast("FloatingSword",hrp.Position)end
end
if isAerialKite or not groundedOk or weakMobSaveQi then return end
if inCombat and owned.DharmaAvatar and lp:GetAttribute("Skill_DharmaAvatar_Active")~=true
and not isSkillBusyAttr()and os.clock()-(state.lastSkillUse["DharmaAvatar"]or 0)>31 then
state.lastSkillUse["DharmaAvatar"]=os.clock()task.spawn(function()fireSkillRemote("DharmaAvatar","Start")task.wait(0.55)fireSkillRemote("DharmaAvatar","Stop")end)end local spBusy=lp:GetAttribute("Skill_SpiritualPressure_Active")==true
or(os.clock()-(state.lastSkillUse["SpiritualPressure"]or 0)<9.5)local allowDomain=inCombat and not nearSuper and not spBusy and not state._manaGuardActive and not isSkillBusyAttr()and not isFlyingNow()and isCharSkillReady(hm,hrp)and(not targetHum or targetRatio>=0.35)if allowDomain and owned.SoulflameDomain and lp:GetAttribute("Skill_SoulflameDomain_Active")~=true then
state.lastDomainToggleAt=os.clock()fireSkillRemote("SoulflameDomain","Toggle")end
if allowDomain and owned.AbsoluteZeroDomain and lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")~=true then
state.lastDomainToggleAt=os.clock()fireSkillRemote("AbsoluteZeroDomain","Toggle")end
end
local function setCombatBlock(want)if want then local nowB=os.clock()if state.combatBlocking then
if nowB-(state.combatBlockAt or 0)>0.55 then
state.combatBlocking=false
state.combatBlockAt=0
pcall(function()R.RequestSkill:FireServer("Block","Stop")end)end
return
end local srvNow=workspace:GetServerTimeNow()local whiffUntil=tonumber(lp:GetAttribute("ParryWhiffUntil"))or 0 local posture=tonumber(lp:GetAttribute("Posture"))or 0
if lp:GetAttribute("GuardBroken")==true or lp:GetAttribute("ParryStaggered")==true
or isFlyingNow()or nowB<(state._actionBusyUntil or 0)or nowB<(state.guardBrokenUntil or 0)or srvNow<whiffUntil or posture>=0.88 then
return
end local stF=lp:FindFirstChild("Stats")local cSt=stF and stF:FindFirstChild("CurrentStamina")and tonumber(stF.CurrentStamina.Value)or 100 local mSt=stF and stF:FindFirstChild("MaxStamina")and math.max(1,tonumber(stF.MaxStamina.Value)or 100)or 100
if(cSt/mSt)<0.25 then return end local _,hm,hrp=getChar()if hm and hrp then
hm:MoveTo(hrp.Position)end
state.combatBlocking=true
state.combatBlockAt=nowB
pcall(function()R.RequestSkill:FireServer("Block","Start")end)elseif state.combatBlocking or lp:GetAttribute("IsBlocking")==true or lp:GetAttribute("Skill_Block_Active")==true then
state.combatBlocking=false
state.combatBlockAt=0
pcall(function()R.RequestSkill:FireServer("Block","Stop")end)end
end
local SMART_SKILL_SPEC={RiftSlash={range=260,pwr=3.0,dType="Hybrid",proj=false,aoe=16,burst=true},BonePatriarchPalm={range=88,pwr=2.8,dType="Qi",proj=false,aoe=12,burst=true},AzureSword={range=70,pwr=2.2,dType="Qi",proj=true,aoe=9,burst=true},QiankunSack={range=16,pwr=1.7,dType="Qi",proj=false,aoe=24,burst=true,groundOnly=true},HeartDemonHarvest={range=38,pwr=1.6,dType="Qi",proj=false,aoe=40,heal=true,burst=true},
PineFellingFist={range=15,pwr=1.6,dType="Physique",proj=false,aoe=4},RedPlumSnow={range=70,pwr=1.5,dType="Qi",proj=true,aoe=10,burst=true},WhiteDeerTreadsSnow={range=56,pwr=1.3,dType="Qi",proj=false,aoe=8,gap=true},DragonVeinRush={range=22,pwr=1.0,dType="Physique",proj=false,aoe=4},HeavenlyThunder={range=108,pwr=2.4,dType="Qi",proj=false,aoe=16,burst=true},QiBlast={range=98,pwr=1.0,dType="Qi",proj=true,aoe=5,filler=true},
QiBallBarrage={range=58,pwr=0.9,dType="Physique",proj=true,aoe=4,filler=true},SoulReap={range=120,pwr=1.2,dType="Direct",proj=false,aoe=0},}
local function countNearbyHostiles(centerPos,rad)local w1=workspace:FindFirstChild("World1")local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")local f=am or(w1 and w1:FindFirstChild("Mobs"))if not f or not centerPos then return 1 end local cnt=0
for _,m in ipairs(f:GetChildren())do local mh=m:FindFirstChildOfClass("Humanoid")local mr=m:FindFirstChild("HumanoidRootPart")if mh and mh.Health>0 and mr and(mr.Position-centerPos).Magnitude<=rad then
cnt+=1
end
end
return math.max(1,cnt)end
local WEAPON_KIND_TO_PATH={Sword="Sword",Dagger="Dagger",Spear="Spear",Greatsword="Saber"}
local function fireSwordManifestVolley(now,mHrp,st)if not mHrp or not mHrp.Parent then return false end
if lp:GetAttribute("SwordManifest")~=true then return false end local sm=R.SwordManifest or Remotes:FindFirstChild("SwordManifest")if sm then
if now-(st.lastSwordAim or 0)>=0.24 then
st.lastSwordAim=now
pcall(function()sm:FireServer("Aim",mHrp.Position,mHrp)end)end
if now-(st.lastVolley or 0)>=0.39 then
st.lastVolley=now
pcall(function()sm:FireServer("Volley",mHrp.Position,mHrp)end)return true
end
return false
end
if now-(st.lastVolley or 0)>=0.39 then
st.lastVolley=now
lp:SetAttribute("SwordVolleyRequest",(tonumber(lp:GetAttribute("SwordVolleyRequest"))or 0)+1)return true
end
return false
end
local function stepCombatMeleeAndSkills(now,mHrp,bossBlocking,bossStaggered,combatSkills,st,bossFight,pathFocus)local wantKind=pathFocus and PATH_TO_WEP_KIND[pathFocus]or nil local wepReady=false
if pathFocus~=nil then
wepReady=ensureWeaponDrawnState(wantKind)else local eqKind=lp:GetAttribute("WeaponKind")local eqPath=eqKind and WEAPON_KIND_TO_PATH[eqKind]or nil local fistStg=tonumber(lp:GetAttribute("PathStage_Fist"))or 0 local eqStg=eqPath and(tonumber(lp:GetAttribute("PathStage_"..eqPath))or 0)or-1
if eqPath and eqStg>=fistStg then
wepReady=ensureWeaponDrawnState(eqKind)else
ensureWeaponDrawnState(nil)end
end local swordFocus=(pathFocus=="Sword")local mobFightAge=(st and st.mobT0)and(now-st.mobT0)or 2.0 local weaveHeavy=(bossFight or mobFightAge>=1.35)and((pathFocus=="Fist")or(wantKind~=nil and wepReady))local swordUnarmed=swordFocus and not wepReady local wepKey=tostring(lp:GetAttribute("WeaponKind")or "Fist")..":"..tostring(lp:GetAttribute("WeaponStyle")or "")..":"..(lp:GetAttribute("WeaponDrawn")==true and "1"or "0")
 local mCfg=state._meleeCfgCache
if not mCfg or mCfg.key~=wepKey then local m1Cd,hRec,lRec=0.52,0.80,0.60
pcall(function()local cfgFolder=ReplicatedStorage:FindFirstChild("Configs")local cacMod=cfgFolder and cfgFolder:FindFirstChild("CombatAnimationConfig")if cacMod then local CAC=require(cacMod)if type(CAC)=="table"and type(CAC.forPlayer)=="function"then local cM1,cHvy=CAC.forPlayer(lp)if type(cM1)=="table"and tonumber(cM1.Cooldown)then
m1Cd=tonumber(cM1.Cooldown)+0.03
end
if type(cHvy)=="table"and tonumber(cHvy.Recovery)then
hRec=tonumber(cHvy.Recovery)+0.05
end
if type(CAC.Launcher)=="table"and tonumber(CAC.Launcher.Recovery)then
lRec=tonumber(CAC.Launcher.Recovery)+0.05
end
end
end
end)mCfg={key=wepKey,m1Cd=m1Cd,hRec=hRec,lRec=lRec}state._meleeCfgCache=mCfg
end local lastAtk=math.max(st.lastAttack or 0,state._meleeLastAttack or 0)local lastHvy=math.max(st.lastHeavy or 0,state._meleeLastHeavy or 0)local lastLch=math.max(st.lastLauncher or 0,state._meleeLastLauncher or 0)local lockUntil=state._meleeLockUntil or 0
fireSwordManifestVolley(now,mHrp,st)local tgtModel=(mHrp and mHrp.Parent and mHrp.Parent:IsA("Model"))and mHrp.Parent or nil
if now>=lockUntil then
if bossBlocking and now-lastLch>=5.10 then
st.lastLauncher=now;state._meleeLastLauncher=now
st.lastAttack=now;state._meleeLastAttack=now
state._meleeLockUntil=now+mCfg.lRec
state._actionBusyUntil=math.max(state._actionBusyUntil or 0,now+mCfg.lRec)state.swingId+=1
R.BasicCombatAttack:FireServer("Launcher",state.swingId)elseif weaveHeavy and not bossBlocking and now-lastHvy>=3.60 and now-lastAtk>=mCfg.m1Cd then
st.lastHeavy=now;state._meleeLastHeavy=now
st.lastAttack=now;state._meleeLastAttack=now
state._meleeLockUntil=now+mCfg.hRec
state._actionBusyUntil=math.max(state._actionBusyUntil or 0,now+mCfg.hRec)state.swingId+=1
R.BasicCombatAttack:FireServer("Heavy",state.swingId,nil,tgtModel)elseif bossFight and st.wantHeavy and not bossBlocking and now-lastHvy>=3.60 and now-lastAtk>=mCfg.m1Cd then
st.wantHeavy=false
st.lastHeavy=now;state._meleeLastHeavy=now
st.lastAttack=now;state._meleeLastAttack=now
state._meleeLockUntil=now+mCfg.hRec
state._actionBusyUntil=math.max(state._actionBusyUntil or 0,now+mCfg.hRec)state.swingId+=1
R.BasicCombatAttack:FireServer("Heavy",state.swingId,nil,tgtModel)elseif now-lastAtk>=(swordUnarmed and 1.35 or mCfg.m1Cd)then
st.lastAttack=now;state._meleeLastAttack=now
state.comboIdx=(state.comboIdx%4)+1
state.swingId+=1 local finPose=(state.comboIdx==4)and "Down"or nil
R.BasicCombatAttack:FireServer(state.comboIdx,state.swingId,finPose,tgtModel)if bossFight and state.comboIdx==4 then
st.wantHeavy=true
end
end
end local skillInterval=bossStaggered and 0.22 or(swordUnarmed and 0.35 or(weaveHeavy and 1.15 or 0.48))if now-st.lastSkill>=skillInterval then
st.lastSkill=now local _,myHum,myHrp=getChar()local dist3D=(myHrp and mHrp)and(mHrp.Position-myHrp.Position).Magnitude or 10 local flying=isFlyingNow()local meta=refreshSkillMeta(false)local owned=meta and meta.owned or{}local artsSnap=state._pathSnap and state._pathSnap.arts or nil
if pathFocus~=nil then
if state._manaGuardActive==true or isSkillBusyAttr()or now<(state._actionBusyUntil or 0)then return end local statsFP=lp:FindFirstChild("Stats")
 local qCurP=statsFP and statsFP:FindFirstChild("CurrentQiEnergy")local qMaxP=statsFP and statsFP:FindFirstChild("MaxQiEnergy")local qiFracP=(qCurP and qMaxP and qMaxP.Value>0)and(qCurP.Value/qMaxP.Value)or 1 local mobHumP=mHrp and mHrp.Parent and mHrp.Parent:FindFirstChildOfClass("Humanoid")local weakMobP=(not bossFight)and mobHumP and myHum and(mobHumP.MaxHealth/math.max(1,myHum.MaxHealth))<0.05
if weakMobP and qiFracP<0.35 then return end
for _,sk in ipairs(combatSkills)do local sp=SMART_SKILL_SPEC[sk.id]local isProj=sp and sp.proj or(sk.id=="QiBlast"or sk.id=="QiBallBarrage"or sk.id=="AzureSword")local maxR=sp and sp.range or 100 local awInfo=artsSnap and artsSnap[sk.id]local realCd=(sk.id=="DragonVeinRush"and awInfo and awInfo.awakened)and 2.1 or sk.cd
if owned[sk.id]and dist3D<=maxR and(not bossBlocking or not isProj)and now-(state.lastSkillUse[sk.id]or 0)>realCd then
if castSkillFast(sk.id,mHrp.Position)then break end
end
end
else local statsF=lp:FindFirstChild("Stats")local qiVal=statsF and statsF:FindFirstChild("Qi")and tonumber(statsF.Qi.Value)or 1 local phyVal=statsF and statsF:FindFirstChild("Physique")and tonumber(statsF.Physique.Value)or 1 local qiBias=math.clamp(qiVal/math.max(1,phyVal),0.4,2.5)local phyBias=math.clamp(phyVal/math.max(1,qiVal),0.4,2.5)local qiEnObj=statsF and statsF:FindFirstChild("CurrentQiEnergy")
 local maxQiEnObj=statsF and statsF:FindFirstChild("MaxQiEnergy")local qiEnFrac=(qiEnObj and maxQiEnObj and maxQiEnObj.Value>0)and(qiEnObj.Value/maxQiEnObj.Value)or 1 local hasQiBlades=math.max(tonumber(lp:GetAttribute("PathStage_Sword"))or 0,tonumber(lp:GetAttribute("PathStage_Fist"))or 0)>=4 local hpFrac=(myHum and myHum.MaxHealth>0)and(myHum.Health/myHum.MaxHealth)or 1 local nearCnt=countNearbyHostiles(mHrp.Position,36)
 local bestSk,bestScore=nil,-1
for _,sk in ipairs(combatSkills)do
if owned[sk.id]then local sp=SMART_SKILL_SPEC[sk.id]or{}local info=meta and meta.byId and meta.byId[sk.id]local awInfo=artsSnap and artsSnap[sk.id]local isAwakened=(type(awInfo)=="table"and awInfo.awakened==true)or(lp:GetAttribute("Awakened_"..sk.id)==true)local cd=math.max(tonumber(sk.cd)or 0,(info and tonumber(info.cooldown)or 0)+0.15)local basePwr=sp.pwr or(info and tonumber(info.power)or 1.0)local effAoe=sp.aoe or 0
 local effBurst=sp.burst==true local effFiller=sp.filler==true
if isAwakened then
if sk.id=="DragonVeinRush"then
cd=2.1
basePwr=1.95
effAoe=22
effBurst=true
elseif sk.id=="RiftSlash"then
basePwr=4.2
effAoe=24
effBurst=true
elseif sk.id=="QiBlast"then
cd=math.max(cd,12.0)basePwr=2.0
effBurst=true
effFiller=false
end
end local maxR=sp.range or(info and info.targeting and tonumber(info.targeting.range)or 90)if maxR<=0 then maxR=(effAoe>0)and effAoe or 35 end local skipSoulReap=(sk.id=="SoulReap")and bossFight local skipQiBladeReserve=hasQiBlades and effFiller and qiEnFrac<0.15 local mobHum=mHrp and mHrp.Parent and mHrp.Parent:FindFirstChildOfClass("Humanoid")
 local weakMobLowHp=(not bossFight)and mobHum and myHum and(mobHum.MaxHealth/math.max(1,myHum.MaxHealth))<0.05 local skipWeakMobSave=weakMobLowHp and(nearCnt<3 or qiEnFrac<0.45 or sk.id~="RiftSlash")local skipManaGuard=(state._manaGuardActive==true)and not(sp.heal and hpFrac<0.65)and not(bossStaggered and(sk.id=="RiftSlash"or sk.id=="HeavenlyThunder"))if not skipSoulReap
and not skipQiBladeReserve
and not skipWeakMobSave
and not skipManaGuard
and not(sp.groundOnly and flying)and dist3D<=maxR
and(not bossBlocking or not sp.proj)and now-(state.lastSkillUse[sk.id]or 0)>cd then local statMult=(sp.dType=="Qi"and qiBias)or(sp.dType=="Physique"and phyBias)or(sp.dType=="Hybrid"and math.max(qiBias,phyBias))or 1.0 local sc=basePwr*statMult*100
if effAoe>=8 and nearCnt>=2 then
sc=sc*(1+0.35*math.min(4,nearCnt-1))end
if bossStaggered then
sc=sc*(effBurst and 1.85 or(effFiller and 0.30 or 1.0))elseif effFiller then
sc=sc*0.72
end
if not bossStaggered and type(awInfo)=="table"and not isAwakened
and(tonumber(awInfo.wins)or 0)>=100 and(tonumber(awInfo.level)or 0)<50 then
sc=sc+90
end
if sp.heal and hpFrac<0.85 then
sc=sc+450
end
if state._needLawThunder and sk.id=="HeavenlyThunder"then
sc=sc+350
end
if sc>bestScore then
bestScore=sc
bestSk=sk
end
end
end
end
if bestSk then local tInst=nil
if bestSk.id=="SoulReap"then local standIn=mHrp.Parent and mHrp.Parent:FindFirstChild("ServerStandIn")tInst=(standIn and standIn:IsA("ObjectValue")and standIn.Value and standIn.Value.Parent and standIn.Value)or mHrp
end
castSkillFast(bestSk.id,mHrp.Position,tInst)end
end
end
end
local function gatherHerbs(stopCond)leaveStation()local folder=workspace.World1:FindFirstChild("SpiritHerbs")if not folder then return false end
while state.running and state.autoQuest and not(stopCond and stopCond())do
touchLoopBeat()local _,_,hrp=getChar()if not hrp then break end local bestHerb,bestPrompt,bestPos,bestDist=nil,nil,nil,math.huge
for _,herb in ipairs(folder:GetChildren())do
if herb:GetAttribute("PickedLocally")==nil then local prompt=herb:FindFirstChildWhichIsA("ProximityPrompt",true)if prompt and prompt.Enabled then local pos=prompt.Parent:IsA("BasePart")and prompt.Parent.Position or herb:GetPivot().Position local d=(pos-hrp.Position).Magnitude
if d<bestDist then
bestDist=d
bestHerb=herb
bestPrompt=prompt
bestPos=pos
end
end
end
end
if not bestHerb then break end
state.statusText="Gathering "..bestHerb.Name
if travelTo(bestPos+Vector3.new(0,1.5,-2.5),stopCond)then
task.wait(0.2)local _,_,curHrp=getChar()if curHrp and bestPrompt.Enabled then
workspace.CurrentCamera.CFrame=CFrame.lookAt(curHrp.Position+Vector3.new(0,3,-4),bestPos)task.wait(0.25)fireproximityprompt(bestPrompt)task.wait(0.5)if bestHerb:GetAttribute("PickedLocally")==nil and bestPrompt.Enabled then local dur=bestPrompt.HoldDuration or 2.9
pcall(function()bestPrompt:InputHoldBegin()end)task.wait(dur+0.15)pcall(function()bestPrompt:InputHoldEnd()end)task.wait(0.4)end
end
end
end
end
E.castSkill,E.castSkillFast,E.ensureCombatBuffs,E.ensureFloatingSwordForm,E.fireSwordManifestVolley,E.gatherHerbs,E.isSkillBusyAttr,E.isWardBreakerFor=castSkill,castSkillFast,ensureCombatBuffs,ensureFloatingSwordForm,fireSwordManifestVolley,gatherHerbs,isSkillBusyAttr,isWardBreakerFor
E.maybeSaveTrainShrine,E.periodicTrainMaint,E.refreshSkillMeta,E.resolveMobFallback,E.setCombatBlock,E.stepCombatMeleeAndSkills,E.trainAtStation,E.trainWithTool=maybeSaveTrainShrine,periodicTrainMaint,refreshSkillMeta,resolveMobFallback,setCombatBlock,stepCombatMeleeAndSkills,trainAtStation,trainWithTool

end)()
-- ===== part 9: toc_part9.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local CAVE_ENTRANCE_POS,R,SHRINE_FALLBACK_POS,adjustTargetAvoidSectGates,autoEquipBestRelics,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots,autoSaveNearestShrine=E.CAVE_ENTRANCE_POS,E.R,E.SHRINE_FALLBACK_POS,E.adjustTargetAvoidSectGates,E.autoEquipBestRelics,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots,E.autoSaveNearestShrine
local autoUpgradeMeridians,baseCombatHealth,buildNavExcludes,canEntryBreakthrough,castSkillFast,checkMerchantForManuals,claimAllRewards,classifyTitleTarget,clearFlightAttrs,collectMapChests=E.autoUpgradeMeridians,E.baseCombatHealth,E.buildNavExcludes,E.canEntryBreakthrough,E.castSkillFast,E.checkMerchantForManuals,E.claimAllRewards,E.classifyTitleTarget,E.clearFlightAttrs,E.collectMapChests
local collectReadyBosses,combatResourcesReady,ensureCaveState,ensureCombatBuffs,ensureFlight,ensureFloatingSwordForm,equipBestManual,equipBestRoots,fireSwordManifestVolley,getBreakthroughInfoCached=E.collectReadyBosses,E.combatResourcesReady,E.ensureCaveState,E.ensureCombatBuffs,E.ensureFlight,E.ensureFloatingSwordForm,E.equipBestManual,E.equipBestRoots,E.fireSwordManifestVolley,E.getBreakthroughInfoCached
local getChar,getCombatGroundExclude,getDangerMobs,getFlightSkillId,getMobPos,getSectGateVeils,hasReadyMapChest,isBossMob,isBossSelected,isCavePos=E.getChar,E.getCombatGroundExclude,E.getDangerMobs,E.getFlightSkillId,E.getMobPos,E.getSectGateVeils,E.hasReadyMapChest,E.isBossMob,E.isBossSelected,E.isCavePos
local isFallenRiftPos,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough,isInWaterForDash,isSectBasePos,isSkillBusyAttr,isWardBreakerFor=E.isFallenRiftPos,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough,E.isInWaterForDash,E.isSectBasePos,E.isSkillBusyAttr,E.isWardBreakerFor
local isYellowSpringsPos,leaveStation,lp,pickClearApproachPos,pickFastestStatToFarm,rayFloor,refreshSkillMeta,resolveMobFallback,safeCombatGroundPos,safeRequestStreamAround=E.isYellowSpringsPos,E.leaveStation,E.lp,E.pickClearApproachPos,E.pickFastestStatToFarm,E.rayFloor,E.refreshSkillMeta,E.resolveMobFallback,E.safeCombatGroundPos,E.safeRequestStreamAround
local setCombatAirAim,setCombatBlock,setFlightWKey,sphereCollidable,state,stepCombatMeleeAndSkills,toVec3,touchLoopBeat,trainAtStation,travelTo=E.setCombatAirAim,E.setCombatBlock,E.setFlightWKey,E.sphereCollidable,E.state,E.stepCombatMeleeAndSkills,E.toVec3,E.touchLoopBeat,E.trainAtStation,E.travelTo
local tryBreakthrough,tryShrineFastTravel,trySmartRespawnReturn=E.tryBreakthrough,E.tryShrineFastTravel,E.trySmartRespawnReturn
local function stopCombatBuffs()state.activeFightMob=nil
setCombatAirAim(nil)clearFlightAttrs()setCombatBlock(false)if state._manaGuardActive then local durM=math.floor((os.clock()-(state._manaGuardAt or os.clock()))*10)/10
state._manaGuardActive=false local qiEnS=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("CurrentQiEnergy")local maxQiS=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("MaxQiEnergy")local qiPctS=(qiEnS and maxQiS and maxQiS.Value>0)and math.floor(100*qiEnS.Value/maxQiS.Value)or 100 local gDM=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDM then pcall(gDM,"SKILL","MANA_GUARD",{on=false,qiPct=qiPctS,sec=durM,reason="combat_end",status="Mana Guard OFF (combat ended)"})end
end
if lp:GetAttribute("Skill_SoulflameDomain_Active")==true and not isSkillBusyAttr()then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)pcall(function()R.RequestSkill:FireServer("SoulflameDomain","Toggle")end)end
if lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true and not isSkillBusyAttr()then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)pcall(function()R.RequestSkill:FireServer("AbsoluteZeroDomain","Toggle")end)end
if lp:GetAttribute("Skill_FloatingSword_Active")==true or lp:GetAttribute("SwordManifest")==true then local _,_,hrpStop=getChar()local posStop=hrpStop and hrpStop.Position or Vector3.zero local dirStop=hrpStop and hrpStop.CFrame.LookVector or Vector3.new(0,0,-1)state._fsWasActive=false
state._fsEndedAt=os.clock()state.lastSkillUse["FloatingSword"]=os.clock()pcall(function()R.RequestSkill:FireServer("FloatingSword","Cast",{aimOrigin=posStop,aimDirection=dirStop,targetPosition=posStop+dirStop*10,targetInstance=nil,})end)end
end
local SAFEZONE_SHRINE_POS=Vector3.new(1269,96,-16)
local function evadeLethalBossIfNeeded(curMob,opts)if not state.running or state.evadingDanger or isInTrialOrBreakthrough()then return false end
if lp:GetAttribute("InFallenRift")==true or isInSectBaseNow()then return false end local _,hm,hrp=getChar()if not hrp or not hm or hm.Health<=0 then return false end
if isFallenRiftPos(hrp.Position)or isSectBasePos(hrp.Position)then return false end local now=os.clock()
 local travelChk=opts and opts.travelCheck local trainingChk=opts and opts.training local checkPos=(opts and opts.dest)or hrp.Position local gEnv=getgenv and getgenv().__TocEnv local p=hrp.Position local inSect=gEnv and gEnv.isInsideSectHall and gEnv.isInsideSectHall(p)local inSectZone=inSect or(p.X>=960 and p.X<=1040 and p.Z>=-142 and p.Z<=-60 and p.Y>=72 and p.Y<=120)local dangers=getDangerMobs(curMob or state.activeFightMob)
 local dangerNow=lp:GetAttribute("DangerKind")=="Mob"local hpDrop=hm.Health<hm.MaxHealth*0.90
if trainingChk and lp:GetAttribute("CurrentTrainingStation")~=nil and not(hm.Health<hm.MaxHealth*0.95)then
return false
end
if travelChk and state.rushMountUntil and now<state.rushMountUntil and not hpDrop then
return false
end local threat,threatDist=nil,math.huge
for _,dg in ipairs(dangers)do local dHere=(dg.pos-p).Magnitude local dRef=(dg.pos-checkPos).Magnitude local alerted=state.dangerAlert and now<state.dangerAlert.untilAt
and(state.dangerAlert.mob==dg.mob or state.dangerAlert.mob==nil)local isSup=dg.rank=="SuperBoss"and dg.ratio>=5.0 local hot=alerted or dg.inCombat
or(not isSup and dangerNow and dHere<=145)or(isSup and hpDrop and dHere<=185)or(isSup and dangerNow and dHere<=135)local maxTrig=hot and(isSup and 220 or 135)or((trainingChk or travelChk)and(isSup and 92 or 65)or(isSup and 125 or 85))if not((inSectZone or(travelChk and isFlyingNow()))and not hot)and(dHere<=maxTrig or(not travelChk and dRef<=maxTrig*0.9))and dHere<threatDist then
if not travelChk or hot or dg.pos.Y>p.Y-95 then
threat=dg
threatDist=dHere
end
end
end
if not threat then return false end
if opts and opts.dryRun then return true end
state.evadingDanger=true
state.lastDangerEvade=now local dName=threat.mob and(threat.mob:GetAttribute("MobDisplayName")or threat.mob.Name)or "Boss"state.statusText="Evading "..tostring(dName).."!"local okRun=pcall(function()stopCombatBuffs()leaveStation()local surf=not isInCaveNow()local toShrine=Vector3.new(SAFEZONE_SHRINE_POS.X-hrp.Position.X,0,SAFEZONE_SHRINE_POS.Z-hrp.Position.Z)local toThreat=Vector3.new(threat.pos.X-hrp.Position.X,0,threat.pos.Z-hrp.Position.Z)
 local shrinePathClear=true
if toShrine.Magnitude>30 and toThreat.Magnitude>5 and toThreat.Magnitude<toShrine.Magnitude+40 then local sDir=toShrine.Unit local proj=math.clamp(toThreat:Dot(sDir),0,toShrine.Magnitude)local closestPt=Vector3.new(hrp.Position.X,0,hrp.Position.Z)+sDir*proj
if(closestPt-Vector3.new(threat.pos.X,0,threat.pos.Z)).Magnitude<135 then
shrinePathClear=false
end
end local useShrine=surf and shrinePathClear
and((hrp.Position-SAFEZONE_SHRINE_POS).Magnitude<=550)and((threat.pos-SAFEZONE_SHRINE_POS).Magnitude>=245)local fleeDest
if useShrine then
fleeDest=SAFEZONE_SHRINE_POS
else local away=Vector3.new(hrp.Position.X-threat.pos.X,0,hrp.Position.Z-threat.pos.Z)local dir=away.Magnitude>1 and away.Unit or Vector3.new(1,0,0)local rawFlee=threat.pos+dir*390 local wCenter=gEnv and gEnv.WORLD_CENTER or Vector3.new(0,0,0)local maxRad=(gEnv and gEnv.MAX_SURFACE_RADIUS or 2200)-40
if surf and Vector2.new(rawFlee.X-wCenter.X,rawFlee.Z-wCenter.Z).Magnitude>maxRad then local toCtr=Vector3.new(wCenter.X-threat.pos.X,0,wCenter.Z-threat.pos.Z)dir=toCtr.Magnitude>1 and toCtr.Unit or Vector3.new(0,0,1)rawFlee=threat.pos+dir*390
end
fleeDest=Vector3.new(rawFlee.X,math.max(hrp.Position.Y+45,threat.pos.Y+95,surf and 240 or 505),rawFlee.Z)end local evadeDashId=state.dashSkillId or "QiDash"if not inSect and not isFlyingNow()and lp:GetAttribute("IsFlightBoosting")~=true and lp:GetAttribute("FlightBoostHeld")~=true
and(evadeDashId~="QiDash"or not isInWaterForDash(hm,hrp,nil))then
pcall(function()castSkillFast(evadeDashId,fleeDest)end)end local tStart=os.clock()local lastSafeOut=false
while state.running and os.clock()-tStart<8.5 do
touchLoopBeat()local _,chm,chr=getChar()if not chr or not chm or chm.Health<=0 then break end local mRoot=threat.mob and threat.mob.Parent and threat.mob:FindFirstChild("HumanoidRootPart")local dPosNow=mRoot and mRoot.Position or threat.pos local distNow=(chr.Position-dPosNow).Magnitude local atSafeShrine=useShrine and((chr.Position-SAFEZONE_SHRINE_POS).Magnitude<=35)lastSafeOut=atSafeShrine or distNow>=255
 local stillHot=(threat.mob and threat.mob:GetAttribute("MobInCombat")==true)or(lp:GetAttribute("DangerKind")=="Mob")or(state.dangerAlert and os.clock()<state.dangerAlert.untilAt)if(atSafeShrine or distNow>=350)and not stillHot then
if isFlyingNow()and gEnv and gEnv.ensureFlight then gEnv.ensureFlight(false)end
chr.AssemblyLinearVelocity=Vector3.zero
break
end
if atSafeShrine or distNow>=350 then
if isFlyingNow()and gEnv and gEnv.ensureFlight then gEnv.ensureFlight(false)end
task.wait(0.35)else
if state.autoFlight and surf and not isFlyingNow()and gEnv and gEnv.buildNavExcludes and gEnv.hasFlightClearance and gEnv.ensureFlight then local wallEx=gEnv.buildNavExcludes()if gEnv.hasFlightClearance(chr.Position,wallEx,false)then
gEnv.ensureFlight(true)end
end
if isFlyingNow()then
travelTo(fleeDest,function()local _,_,r2=getChar()if not state.running or not r2 then return true end
return os.clock()-tStart>=7.5 or(r2.Position-dPosNow).Magnitude>=360
or(useShrine and(r2.Position-SAFEZONE_SHRINE_POS).Magnitude<=32)end,true)else local sd=(gEnv and gEnv.isInsideSectHall and gEnv.isInsideSectHall(chr.Position))and gEnv.SECT_HALL_DOOR and gEnv.SECT_HALL_DOOR[2]or fleeDest
if not isFlightBusyOrResidual(chm,chr)and math.abs(chm.WalkSpeed-40)>0.1 then
chm.WalkSpeed=40
end
if sd.Y>chr.Position.Y+3.5 then chm.Jump=true end
chm:MoveTo(sd)task.wait(0.18)end
end
end
if lastSafeOut and isFlyingNow()and gEnv and gEnv.ensureFlight then gEnv.ensureFlight(false)end
end)state.evadingDanger=false
state.lastCombatBuffCheck=0
state.dangerAlert=nil
state.statusText="Safe from "..tostring(dName)if not okRun then task.wait(0.5)end
return true
end
if getgenv and getgenv().__TocEnv then
getgenv().__TocEnv.evadeLethalBossIfNeeded=evadeLethalBossIfNeeded
end
local function findMatchingMob(mobSet,wantCave,matchFn,ignoreGuardDanger,scoreFn)local char,myHum,hrp=getChar()if not hrp then return nil end local am=workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")if not am then return nil end local dangers=getDangerMobs(nil)
 local myMaxHp=myHum and myHum.MaxHealth or 100000 local wardedTarget,wardedPos=nil,nil
if not matchFn then
for _,m in ipairs(am:GetChildren())do local mobId=m:GetAttribute("MobId")if mobSet[mobId]and(m:GetAttribute("RootedInWard")==true or m:GetAttribute("MobInvulnerable")==true)then local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if mh and mh.Health>0 and mp and(wantCave==nil or isCavePos(mp)==wantCave)then
wardedTarget=m
wardedPos=mp
break
end
end
end
end local best,bestScore=nil,math.huge
for _,m in ipairs(am:GetChildren())do local mobId=m:GetAttribute("MobId")local invul=(m:GetAttribute("MobInvulnerable")==true or m:GetAttribute("RootedInWard")==true)local isMatch
if matchFn then
isMatch=(matchFn(m)==true)elseif wardedTarget then
isMatch=isWardBreakerFor(wardedTarget,wardedPos,m)else
isMatch=(mobSet[mobId]==true)end
if isMatch and not invul then local hum=m:FindFirstChildOfClass("Humanoid")local mPos=getMobPos(m)if hum and hum.Health>0 and mPos and(wantCave==nil or isCavePos(mPos)==wantCave)then local d=(mPos-hrp.Position).Magnitude local ratio=hum.MaxHealth/math.max(1,myMaxHp)local rank=tostring(m:GetAttribute("MobRank")or "")local dangerPenalty=0
if ratio>2 then
dangerPenalty=100000+math.min(ratio,1000)*1000
end
if rank=="SuperBoss"then
dangerPenalty=dangerPenalty+500000
elseif rank=="Boss"then
dangerPenalty=dangerPenalty+150000
end
if dangerPenalty==0 then
for _,dg in ipairs(dangers)do
if dg.mob~=m and not(ignoreGuardDanger and(dg.mob:GetAttribute("WorldInheritanceGuard")~=nil or mobSet[dg.mob:GetAttribute("MobId")]))then local md=(mPos-dg.pos).Magnitude
if md<dg.avoidRad then
dangerPenalty=dg.rank=="SuperBoss"and 250000 or 40000
break
end
end
end
end local score=scoreFn and scoreFn(m,d,ratio,rank,dangerPenalty)or(d+dangerPenalty)if score<bestScore then
bestScore=score
best=m
end
end
end
end
return best
end
local function huntOpBossDrops(allowCave,highTierOnly)if lp:GetAttribute("InFallenRift")==true then return false end
state._bossSpawnDirty=false local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs
if not fightFn then return false end local am=workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")if not am then return false end local readyList=collectReadyBosses(allowCave)if highTierOnly then
 local hi={}for _,item in ipairs(readyList)do local m=item.def and item.def.mob
if m=="HeartDemon"or m=="AzureDragon"or m=="YanluoKing"or m=="SwordPatriarch"or m=="Xuemang"or m=="SwordMasterBao"then
hi[#hi+1]=item
end
end
readyList=hi
end
if #readyList==0 then return false end local anyKilled=false
 local lockCave=nil local kills=0
for _,item in ipairs(readyList)do
touchLoopBeat()local def=item.def
if(lockCave==nil or lockCave==def.cave)and kills<3 and isBossSelected(def)then local mSet={[def.mob]=true}for _,v in ipairs(def.variants or{})do mSet[v] =true end local tracked={}for _,m in ipairs(am:GetChildren())do
if mSet[m:GetAttribute("MobId")]then local mh=m:FindFirstChildOfClass("Humanoid")if mh and mh.Health>0 then tracked[m]=mh end
end
end
if next(tracked)or(item.presence and item.presence.Parent)then
if def.cave then state.lastCaveBossHunt=os.clock()end
lockCave=def.cave local candPos=(item.mob and getMobPos(item.mob))or item.pos local targetPos=candPos or def.fallbackPos local killed=false local wardMatchFn
if def.wardBoss then
wardMatchFn=function(m)if m:GetAttribute("MobInvulnerable")==true or m:GetAttribute("RootedInWard")==true then
return false
end local liveBoss=nil
for tm,tmh in pairs(tracked)do
if tm.Parent and tmh.Health>0 then liveBoss=tm;break end
end
if not liveBoss then
for _,cand in ipairs(am:GetChildren())do
if mSet[cand:GetAttribute("MobId")]then local ch=cand:FindFirstChildOfClass("Humanoid")if ch and ch.Health>0 then liveBoss=cand;break end
end
end
end
if liveBoss and(liveBoss:GetAttribute("MobInvulnerable")==true or liveBoss:GetAttribute("RootedInWard")==true)then local bmPos=getMobPos(liveBoss)or targetPos local wardAlive=false
for _,m2 in ipairs(am:GetChildren())do local h2=m2:FindFirstChildOfClass("Humanoid")if h2 and h2.Health>0 and isWardBreakerFor(liveBoss,bmPos,m2)then
wardAlive=true
break
end
end
if wardAlive then
return isWardBreakerFor(liveBoss,bmPos,m)end
return false
end
return mSet[m:GetAttribute("MobId")]==true
end
end local bossMaxHp=0
for _,tmh in pairs(tracked)do
if tmh and tmh.MaxHealth>bossMaxHp then bossMaxHp=tmh.MaxHealth end
end local bossGear=(gEnv and gEnv.pickSafeBossGearSet)and gEnv.pickSafeBossGearSet(bossMaxHp,2.5)or "Combat"fightFn({mob=def.mob,variants=def.variants,inCave=def.cave,targetPosition=targetPos,ignoreGuardDanger=(def.wardBoss==true),matchFn=wardMatchFn,gearSet=bossGear,text="Boss Hunt: "..(def.name or def.mob),},function()if not state.running or not state.autoQuest or not state.autoBossHunt or not isBossSelected(def)then return true end
for tm,tmh in pairs(tracked)do
if not tm.Parent or tmh.Health<=0 then
killed=true
return true
end
end
if not next(tracked)then
for _,m in ipairs(am:GetChildren())do
if mSet[m:GetAttribute("MobId")]then local mh=m:FindFirstChildOfClass("Humanoid")if mh and mh.Health>0 then tracked[m]=mh end
end
end
if item.presence and not item.presence.Parent and not next(tracked)then
killed=true
return true
end
end
return false
end,nil)local cdDur=killed and(def.cd or 8)or(isBossSelected(def)and math.max(60,def.cd or 60)or 0)if cdDur>0 then local untilT=os.clock()+cdDur
state.bossHuntCooldowns[item.cid]=untilT
state.bossHuntCooldowns[def.mob]=untilT
end
if killed then
anyKilled=true
kills+=1
state.dropNeedSnap=nil
state.skillMeta=nil
if not item.fast then break end
end
end
end
end
state.lastBossHunt=os.clock()return anyKilled
end
local BOSS_MAX_HP_RATIO=4.5
local function bossRecoveryPlan(reason,deaths,baseHp,bossHp,healthMultiplier,now)local targetHp=0
if reason=="tooStrong"or reason=="noDamage"or deaths>=2 or bossHp>baseHp*healthMultiplier*BOSS_MAX_HP_RATIO then local growth=reason=="death"and 1.35 or(reason=="tooStrong"or reason=="retreat")and 1.15 or 1.2
targetHp=math.max(baseHp*growth,bossHp/(BOSS_MAX_HP_RATIO*healthMultiplier))end
return targetHp,now
end
local function queueBossRecovery(mob,targetHum,hum,questId,reason,attemptBaseHp,attemptMultiplier)local id=tostring(mob:GetAttribute("MobId")or mob.Name)if reason=="death"and state.bossForceAttempt then
state.bossForceAttempt[id]=nil
end local deaths=state.bossDeaths[id]or 0
if reason~="tooStrong"then
deaths=deaths+1
state.bossDeaths[id]=deaths
end
if not questId then
state.bossHuntCooldowns[id]=os.clock()+180
return false
end local baseHp,multiplier=baseCombatHealth(hum)if reason=="death"and attemptBaseHp then
baseHp,multiplier=attemptBaseHp,attemptMultiplier
end local ratio=targetHum.MaxHealth/math.max(1,baseHp*multiplier)if deaths<2 and reason~="noDamage"and reason~="tooStrong"and ratio<=BOSS_MAX_HP_RATIO then
return false
end local targetHp,retryAt=bossRecoveryPlan(reason,deaths,baseHp,targetHum.MaxHealth,multiplier,os.clock())local stats=lp:FindFirstChild("Stats")local qR=stats and stats:FindFirstChild("QiRealm")and stats.QiRealm.Value or 0 local pR=stats and stats:FindFirstChild("PhysiqueRealm")and stats.PhysiqueRealm.Value or 0 local qVal=stats and stats:FindFirstChild("Qi")and stats.Qi.Value or 0
 local pVal=stats and stats:FindFirstChild("Physique")and stats.Physique.Value or 0 local now=os.clock()local dur=(reason=="noDamage")and 60 or(ratio>BOSS_MAX_HP_RATIO*2 and 240 or 120)state.bossRecovery={name=mob:GetAttribute("MobDisplayName")or mob.Name,mobId=id,questId=questId,bossHp=targetHum.MaxHealth,healthMultiplier=multiplier,startHp=baseHp*multiplier,startStatsSum=qVal+pVal,targetHp=targetHp,needBreakthrough=(reason=="noDamage"),
startQiRealm=qR,startPhysRealm=pR,lastQiRealm=qR,lastPhysRealm=pR,retryAt=retryAt,untilAt=now+dur,extensions=0,}state.statusText=string.format("Training before %s (%.1fx HP)",state.bossRecovery.name,ratio)return true
end
local function recoverForBoss(plan)touchLoopBeat()local _,hum=getChar()local name=plan.name
if not hum or hum.Health<=0 or os.clock()<plan.retryAt or isInTrialOrBreakthrough()then
state.statusText="Recovering before retrying "..name
task.wait(0.6)return
end
if os.clock()-(state.lastRecoverMaint or 0)>=20 then
state.lastRecoverMaint=os.clock()pcall(claimAllRewards)pcall(autoUpgradeMeridians)pcall(autoOptimizeAptitude)pcall(autoOptimizeRoots,false,"Qi")pcall(checkMerchantForManuals,false)end
if state.autoChests and not isInCaveNow()and os.clock()-(state.lastRecoverChest or 0)>=180 and hasReadyMapChest(true,true)then
state.lastRecoverChest=os.clock()pcall(collectMapChests,true)end local stats=lp:FindFirstChild("Stats")local qR=stats and stats:FindFirstChild("QiRealm")and stats.QiRealm.Value or 0 local pR=stats and stats:FindFirstChild("PhysiqueRealm")and stats.PhysiqueRealm.Value or 0 local qVal=stats and stats:FindFirstChild("Qi")and stats.Qi.Value or 0 local pVal=stats and stats:FindFirstChild("Physique")and stats.Physique.Value or 0
 local curBaseHp,curMult=baseCombatHealth(hum)local curEffHp=math.max(hum.MaxHealth,curBaseHp*(plan.healthMultiplier or curMult or 1))local curRatio=plan.bossHp and(plan.bossHp/math.max(1,curEffHp))or 0 local realmGained=qR>(plan.startQiRealm or qR)or pR>(plan.startPhysRealm or pR)local realmStep=qR>(plan.lastQiRealm or plan.startQiRealm or qR)or pR>(plan.lastPhysRealm or plan.startPhysRealm or pR)local hpReady=curBaseHp>=(plan.targetHp or 0)
 local safeEnough=(not plan.bossHp)or(curRatio<=5.2)local timedOut=os.clock()>=(plan.untilAt or math.huge)if realmStep and not hpReady and not safeEnough then
plan.lastQiRealm=qR
plan.lastPhysRealm=pR
plan.extensions=0
plan.untilAt=os.clock()+180
plan.startHp=math.max(plan.startHp or 0,curEffHp)plan.startStatsSum=math.max(plan.startStatsSum or 0,qVal+pVal)timedOut=false
elseif timedOut and not hpReady and not safeEnough then local madeProgress=realmGained
or(curEffHp>(plan.startHp or 0)*1.04)or((qVal+pVal)>(plan.startStatsSum or 0)*1.05)local maxExt=(curRatio>12 or plan.needBreakthrough)and 8 or 2
if madeProgress and(plan.extensions or 0)<maxExt then
plan.extensions=(plan.extensions or 0)+1
plan.untilAt=os.clock()+180
plan.startHp=math.max(plan.startHp or 0,curEffHp)plan.startStatsSum=math.max(plan.startStatsSum or 0,qVal+pVal)timedOut=false
end
end
if(hpReady and not plan.needBreakthrough)or(realmGained and safeEnough and not plan.needBreakthrough)or(realmGained and not plan.bossHp)or timedOut then
if timedOut and not hpReady and not safeEnough and curRatio>15 then
plan.untilAt=os.clock()+120
return
end
if hum.Health<hum.MaxHealth*0.90 or not combatResourcesReady(0.25)then
state.statusText="Recovering HP & energy before retrying "..name
task.wait(0.6)return
end
if timedOut and not safeEnough and plan.mobId then
state.bossForceAttempt=state.bossForceAttempt or{}state.bossForceAttempt[plan.mobId]=os.clock()+210
end
if plan.mobId then
state.bossDeaths[plan.mobId]=(realmGained or hpReady)and nil or math.min(state.bossDeaths[plan.mobId]or 0,1)end
state.bossRecovery=nil
state.bossRetryQuest=plan.questId
return
end
state.questText="Powering up for "..name local okB,bInfo=getBreakthroughInfoCached(3.0)local stat="Physique"if okB and type(bInfo)=="table"then local pInfo=bInfo.Physique
if plan.needBreakthrough or(pInfo and pInfo.requiredQiRealm and qR<pInfo.requiredQiRealm and(pInfo.percent or 0)>=0.98)then
stat=pickFastestStatToFarm(bInfo)if stat~="qi"and plan.needBreakthrough and bInfo.Qi and bInfo.Qi.cost then
stat="qi"end
stat=(stat=="qi")and "Qi"or "Physique"elseif pInfo and pInfo.canBreakthrough~=true and not pInfo.cost then
stat="Qi"end
end
state.objText=string.format("Train %s (HP %.3g / %.3g)",stat,curBaseHp,plan.targetHp or 0)if os.clock()-(state.lastAutoBtCheck or 0)>=8 then
state.lastAutoBtCheck=os.clock()if tryBreakthrough("Physique")or tryBreakthrough("Qi")then
return
end
end
if stat=="Physique"and isInCaveNow()then local gEnv=getgenv and getgenv().__TocEnv
if gEnv and gEnv.ensureCaveState then
gEnv.ensureCaveState(false,function()return not state.running or not state.autoQuest end)end
end local deadline=math.min(os.clock()+30,plan.untilAt or(os.clock()+30))local trained=trainAtStation(stat:lower(),nil,nil,function()local _,currentHum=getChar()if not state.running or not state.autoQuest or isInTrialOrBreakthrough()then return true end
if not currentHum or currentHum.Health<=0 or os.clock()>=deadline then return true end
if not plan.needBreakthrough and baseCombatHealth(currentHum)>=(plan.targetHp or 0)then return true end local okC,bi=getBreakthroughInfoCached(5.0)if okC and bi then
 local sNow=workspace:GetServerTimeNow()if canEntryBreakthrough(bi.Physique,sNow)or canEntryBreakthrough(bi.Qi,sNow)then
return true
end
end
return false
end)if not trained then task.wait(2)end
end
local function isMobAirborne(mHrp,gEx,mob)if mob and(mob:GetAttribute("MobCombatStyle")=="Dragon"or mob:GetAttribute("MobId")=="AzureDragon")then
return true,nil
end
if not mHrp or not mHrp.Parent then return false,nil end local fl=rayFloor(mHrp.Position+Vector3.new(0,6,0),-52,gEx)
 local flY=fl and fl.Position.Y or nil
return(flY==nil)or(mHrp.Position.Y-flY>10.5),flY
end
local function stepCombatAirSteer(hrp,hm,pos,meleeDist,gEx,boostThresh)if not hrp or not hm or not isFlyingNow()then return false end local delta=pos-hrp.Position
 local dist3D=delta.Magnitude local flatDist=Vector2.new(delta.X,delta.Z).Magnitude local predDy=pos.Y-(hrp.Position.Y+hrp.AssemblyLinearVelocity.Y*0.12)local isBoosting=lp:GetAttribute("IsFlightBoosting")==true local bOn=boostThresh or 36 local bOff=math.max(20,bOn-12)local wantBoost=lp:GetAttribute("DangerNoBoost")~=true and(dist3D>bOn or(isBoosting and dist3D>bOff))lp:SetAttribute("FlightBoostHeld",wantBoost and true or nil)if predDy>3.4 then
lp:SetAttribute("FlightUpHeld",true)lp:SetAttribute("FlightDownHeld",nil)elseif predDy<-3.4 then local flBelow=gEx and rayFloor(hrp.Position+Vector3.new(0,1.5,0),-18,gEx)or nil local descLeadY=hrp.Position.Y+math.min(0,hrp.AssemblyLinearVelocity.Y)*0.20
if not flBelow or(descLeadY>flBelow.Position.Y+7.5 and hrp.Position.Y>flBelow.Position.Y+7.0)then
lp:SetAttribute("FlightUpHeld",nil)lp:SetAttribute("FlightDownHeld",true)else
lp:SetAttribute("FlightUpHeld",nil)lp:SetAttribute("FlightDownHeld",nil)end
else
lp:SetAttribute("FlightUpHeld",nil)lp:SetAttribute("FlightDownHeld",nil)end
if dist3D>math.max(5.5,meleeDist*0.55)then
setFlightWKey(true)if flatDist>2.0 then
hm:MoveTo(Vector3.new(pos.X,hrp.Position.Y,pos.Z))else
hm:MoveTo(hrp.Position)end
else
setFlightWKey(false)hm:MoveTo(hrp.Position)end
return true
end
local function combatReadiness(mob,hum,questId)local mh=mob and mob:FindFirstChildOfClass("Humanoid")if not hum or hum.Health<=0 or not mh or mh.Health<=0 then return false,"No living character/target"end local baseHp,multiplier=baseCombatHealth(hum)
 local effectiveHp=math.max(hum.MaxHealth,baseHp*multiplier)local ratio=mh.MaxHealth/math.max(1,effectiveHp)if isBossMob(mob,mh,hum)then local id=tostring(mob:GetAttribute("MobId")or mob.Name)local huntCap=state.autoBlockParry and 4.6 or 3.2
if not questId and ratio>huntCap then
return false,string.format("Boss too strong (%.1fx HP): skipping",ratio),"tooStrong"end local forceUntil=state.bossForceAttempt and state.bossForceAttempt[id]or 0
if questId and os.clock()<forceUntil then
return true
end local rank=tostring(mob:GetAttribute("MobRank")or "")local deaths=state.bossDeaths[id]or 0 local tooStrongThresh=(rank=="SuperBoss")and 5.5 or 6.5
if questId and(ratio>tooStrongThresh or(deaths>=1 and ratio>BOSS_MAX_HP_RATIO))then
return false,string.format("Boss too strong (%.1fx HP): train first",ratio),"tooStrong"end
end
return true
end
getgenv().__TocCombatReadiness=combatReadiness
local function fightMobs(obj,stopCond,questId)local pathFocus=obj.pathFocus local isSoulProjCombat=(lp:GetAttribute("SoulProjected")==true)leaveStation()if not isSoulProjCombat then
autoOptimizeBloodline("Combat")task.spawn(function()pcall(equipBestRoots,"Combat")pcall(equipBestManual,"Combat")pcall(autoEquipBestRelics,pathFocus and "Insight"or "DropLuck",false)local gEnvG=getgenv and getgenv().__TocEnv
if gEnvG and gEnvG.equipBestGearSet and not pathFocus then
pcall(gEnvG.equipBestGearSet,obj.gearSet or "Combat",false)end
pcall(ensureCombatBuffs,false,nil,pathFocus=="Fist",pathFocus)end)else
task.spawn(function()pcall(ensureCombatBuffs,false,nil,pathFocus=="Fist",pathFocus)end)end local mobSet={}if obj.mob then mobSet[obj.mob]=true end
for _,id in ipairs(obj.mobs or{})do mobSet[id] =true end
for _,id in ipairs(obj.variants or{})do mobSet[id] =true end local wantCave=false
if obj.inCave~=nil then
wantCave=obj.inCave==true
elseif obj.markerTargetPath and tostring(obj.markerTargetPath):find("NineBendsGrotto")then
wantCave=true
elseif obj.text and tostring(obj.text):lower():find("nine bends grotto")then
wantCave=true
elseif isCavePos(toVec3(obj.targetPosition))then
wantCave=true
end
if isSoulProjCombat then
elseif wantCave and not isInCaveNow()then local targetV=toVec3(obj.targetPosition)local deepShortcutOk=false
if targetV and targetV.X<-24250 and not isYellowSpringsPos(targetV)and state.autoFastTravel then local gEnvS=getgenv and getgenv().__TocEnv local ysDest=SHRINE_FALLBACK_POS.YellowSprings local warpedYS=false
if gEnvS and gEnvS.tryVoidTearFastTravel and gEnvS.tryVoidTearFastTravel(ysDest,stopCond)then local _,_,hW=getChar()warpedYS=hW~=nil and isYellowSpringsPos(hW.Position)elseif tryShrineFastTravel(ysDest,stopCond)then local _,_,hW=getChar()warpedYS=hW~=nil and isYellowSpringsPos(hW.Position)elseif trySmartRespawnReturn(ysDest,stopCond)then
tryShrineFastTravel(ysDest,stopCond)local _,_,hW=getChar()warpedYS=hW~=nil and isYellowSpringsPos(hW.Position)end
if warpedYS and gEnvS and gEnvS.ensureYellowSpringsState and gEnvS.ensureYellowSpringsState(false,stopCond)then local _,_,hrpS=getChar()if hrpS and isCavePos(hrpS.Position)and not isYellowSpringsPos(hrpS.Position)then
deepShortcutOk=true
end
end
end
if not deepShortcutOk then
autoSaveNearestShrine(CAVE_ENTRANCE_POS,850)if not ensureCaveState(true,stopCond)then
stopCombatBuffs()task.wait(0.8)return
end
end
elseif not wantCave and isInCaveNow()then
if not ensureCaveState(false,stopCond)then
stopCombatBuffs()task.wait(0.8)return
end
end local fallbackPos=resolveMobFallback(obj,wantCave)if not wantCave and lp:GetAttribute("InFallenRift")~=true then
autoSaveNearestShrine(fallbackPos,850)end local COMBAT_SKILLS={{id="RiftSlash",cd=10.2},{id="BonePatriarchPalm",cd=16.2},{id="AzureSword",cd=9.2},{id="QiankunSack",cd=18.2},{id="HeartDemonHarvest",cd=16.2},{id="RedPlumSnow",cd=9.2},{id="WhiteDeerTreadsSnow",cd=12.2},{id="HeavenlyThunder",cd=5.0},{id="PineFellingFist",cd=6.2},{id="DragonVeinRush",cd=5.2},{id="QiBallBarrage",cd=8.2},
{id="QiBlast",cd=lp:GetAttribute("Awakened_QiBlast")==true and 25.5 or 8.2},}if pathFocus=="Fist"then
COMBAT_SKILLS={{id="DragonVeinRush",cd=5.2},{id="PineFellingFist",cd=6.2},{id="QiBallBarrage",cd=8.2},}if state._needLawThunder then
table.insert(COMBAT_SKILLS,1,{id="HeavenlyThunder",cd=8.2})end
elseif pathFocus=="Sword"then
COMBAT_SKILLS={{id="HeavenlyThunder",cd=8.2},{id="AzureSword",cd=9.2},{id="RiftSlash",cd=10.2},}elseif pathFocus=="Dagger"or pathFocus=="Spear"or pathFocus=="Saber"then local lawNow=tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0
COMBAT_SKILLS=(lawNow<9)and{{id="HeavenlyThunder",cd=8.2}}or{}elseif state._needLawThunder or state.autoPathTurbo then
COMBAT_SKILLS={{id="HeavenlyThunder",cd=5.0},{id="DragonVeinRush",cd=5.2},{id="PineFellingFist",cd=6.2},{id="QiBallBarrage",cd=8.2},{id="AzureSword",cd=9.2},{id="RiftSlash",cd=10.2},{id="BonePatriarchPalm",cd=16.2},{id="QiBlast",cd=lp:GetAttribute("Awakened_QiBlast")==true and 25.5 or 8.2},}end
while state.running and state.autoQuest and not stopCond()do
touchLoopBeat()if not getChar()then break end local mob=findMatchingMob(mobSet,wantCave,obj.matchFn,obj.ignoreGuardDanger,obj.scoreFn)if not mob then
fallbackPos=resolveMobFallback(obj,wantCave)or fallbackPos
state.statusText=wantCave and "Moving inside Nine Bends Grotto..."or "Waiting for mob spawn..."if fallbackPos then
travelTo(fallbackPos+Vector3.new(0,3,0),stopCond)end
task.wait(0.5)else local mHrp=mob:FindFirstChild("HumanoidRootPart")local mHum=mob:FindFirstChildOfClass("Humanoid")local _,readyHum=getChar()local bossFight=isBossMob(mob,mHum,readyHum)local ready,reason,reasonCode
if obj.ignoreReadiness==true then
ready=true
else
ready,reason,reasonCode=combatReadiness(mob,readyHum,questId)end
if not ready then
stopCombatBuffs()state.statusText=reason
if bossFight and readyHum and mHum then
if not questId then
state.bossHuntCooldowns[tostring(mob:GetAttribute("MobId")or mob.Name)]=os.clock()+180
return false
end
if queueBossRecovery(mob,mHum,readyHum,questId,reasonCode or "recover")then
return false
end
end
task.wait(0.8)return false
end local regenStart=os.clock()local regenLanded=false
while state.running and state.autoQuest and readyHum and readyHum.Health>0
and(readyHum.Health<readyHum.MaxHealth*0.85 or(not combatResourcesReady(0.25)and mHum and mHum.MaxHealth*8>readyHum.MaxHealth))and os.clock()-regenStart<6 and not stopCond()do
touchLoopBeat()if not regenLanded and isFlyingNow()then
regenLanded=true
ensureFlight(false)end
state.statusText=readyHum.Health<readyHum.MaxHealth*0.85 and "Recovering HP before fight..."or "Recovering energy before fight..."task.wait(0.3)_,readyHum=getChar()end
if not readyHum or readyHum.Health<=0 then
stopCombatBuffs()return false
end
state.statusText="Fighting "..(mob:GetAttribute("MobDisplayName")or mob.Name)autoEquipBestTitle("Combat",classifyTitleTarget(mob,bossFight))local mPosInit=getMobPos(mob)if mPosInit and mHum then
state.activeFightMob=mob local extOk,extSize=pcall(function()return mob:GetExtentsSize()end)
 local hrpMaxXZ=(mHrp and mHrp.Parent)and math.max(mHrp.Size.X,mHrp.Size.Z)or 0 local mobRad
if hrpMaxXZ>0 and hrpMaxXZ<=3.5 then
mobRad=math.clamp(hrpMaxXZ*0.85,1.6,2.4)else
mobRad=extOk and extSize and math.clamp(math.max(extSize.X,extSize.Z)*0.42,2.5,8.5)or 3.5
end local wepKindNow=tostring(lp:GetAttribute("WeaponKind")or "")local isShortWep=(pathFocus=="Dagger"or pathFocus=="Fist"or wepKindNow=="Dagger"or wepKindNow=="")local wepGap=isShortWep and 1.9
or((wepKindNow=="Spear"or pathFocus=="Spear")and(bossFight and 3.4 or 2.6)or(bossFight and 2.8 or 2.3))local meleeDist=mobRad+wepGap local canHoverFlight=state.autoFlight and not wantCave and(getFlightSkillId(false)=="Flight")local mobIdStr=tostring(mob:GetAttribute("MobId")or "")local hasSwordManifestKit=(lp:GetAttribute("Awakened_FloatingSword")==true)or(lp:GetAttribute("SwordManifest")==true)
or(state.skillMeta and state.skillMeta.owned and state.skillMeta.owned.FloatingSword==true)local isAerialKiteTarget=(obj.aerialKite==true)or(mobIdStr=="FallenImmortalAscendant"or mobIdStr=="AscendantBoundHeart"or mobIdStr=="FallenImmortalGeneral"or mobIdStr=="HeartDemon")local aerialKite=canHoverFlight and(pathFocus==nil)and hasSwordManifestKit and isAerialKiteTarget local attemptBaseHp,attemptMultiplier=baseCombatHealth(readyHum)
 local initEx=getCombatGroundExclude(getChar(),mob)local mobIsDragon=mob:GetAttribute("MobCombatStyle")=="Dragon"or mobIdStr=="AzureDragon"local initAir=mobIsDragon or aerialKite or(mHrp~=nil and isMobAirborne(mHrp,initEx,mob))local keepFlyInit=initAir and canHoverFlight local approachPos
if mobIsDragon then
approachPos=mPosInit
elseif aerialKite then local _,_,curR=getChar()local awayF=curR and Vector3.new(curR.Position.X-mPosInit.X,0,curR.Position.Z-mPosInit.Z)or Vector3.new(1,0,0)local awayU=awayF.Magnitude>1 and awayF.Unit or Vector3.new(1,0,0)approachPos=mPosInit+awayU*44+Vector3.new(0,28,0)elseif mHrp then local navWallEx,navGroundEx=buildNavExcludes()approachPos=pickClearApproachPos(mHrp.Position,meleeDist,navWallEx,navGroundEx,-mHrp.CFrame.LookVector)else
approachPos=mPosInit+Vector3.new(0,1.5,0)end local travelFails=0 local airHandover=false local preRespawnAt=state.lastSmartRespawnAt local _,_,initHrpChk=getChar()local initSnapDone=false
if lp:GetAttribute("SoulProjected")==true and state.soulNoclipSnap==true and initHrpChk and not initAir then local gSn=getgenv and getgenv().__TocEnv local dSn=(approachPos-initHrpChk.Position).Magnitude
if gSn and gSn.trySoulShortSnap and dSn>10 and dSn<=58 then local bpSn=gSn.findMySoulBodyPos and gSn.findMySoulBodyPos()or nil
initSnapDone=gSn.trySoulShortSnap(approachPos,bpSn,false,58)==true
end
end local initFlatApp=initHrpChk and Vector2.new(approachPos.X-initHrpChk.Position.X,approachPos.Z-initHrpChk.Position.Z).Magnitude or 999 local clearMobLOS=initHrpChk~=nil and not sphereCollidable(initHrpChk.Position+Vector3.new(0,2.5,0),approachPos-initHrpChk.Position,1.0,initEx)local shortFlatMobApproach=(not bossFight)and(not initAir)and initHrpChk~=nil
and initFlatApp<=82
and math.abs(approachPos.Y-initHrpChk.Position.Y)<=10
and clearMobLOS local caveBlockedFly=(not initAir)and(not clearMobLOS)and initHrpChk~=nil and isCavePos(initHrpChk.Position)and initFlatApp>22 and state.autoFlight and state.autoCaveFlight local initTravelOpts=initAir and{keepFlying=canHoverFlight,forceAirMount=true}or(caveBlockedFly and{forceAirMount=true}or(shortFlatMobApproach and{noFlight=true}or nil))local initTravelOk=initSnapDone or travelTo(approachPos,function()
if(not state.respawnTeleporting and preRespawnAt==state.lastSmartRespawnAt and readyHum.Health<=0)or stopCond()or not mob.Parent or mHum.Health<=0 then
return true
end
if not mHrp or not mHrp.Parent then local liveR=mob:FindFirstChild("HumanoidRootPart")if liveR then mHrp=liveR end
end local _,_,rNow=getChar()if mHrp and mHrp.Parent and rNow then local dLive=(mHrp.Position-rNow.Position).Magnitude
if dLive<=meleeDist+6 or(dLive<=48 and(mHrp.Position-approachPos).Magnitude>16)then
return true
end
end
if keepFlyInit and isFlyingNow()and not isInCaveNow()then local curMobP=(mHrp and mHrp.Parent)and mHrp.Position or mPosInit
if rNow and(curMobP-rNow.Position).Magnitude<=300 then
airHandover=true
return true
end
end
return false
end,false,false,initTravelOpts)if preRespawnAt~=state.lastSmartRespawnAt then local _,freshHum=getChar()if freshHum then
readyHum=freshHum
attemptBaseHp,attemptMultiplier=baseCombatHealth(readyHum)end
end
if not initTravelOk and not airHandover and mob.Parent and mHum.Health>0 and readyHum.Health>0 and not stopCond()then
travelFails=1
end
if readyHum.Health<=0 then
state.activeFightMob=nil
if bossFight then
if queueBossRecovery(mob,mHum,readyHum,questId,"death",attemptBaseHp,attemptMultiplier)then
stopCombatBuffs()return false
end
end
stopCombatBuffs()task.wait(1.0)return false
end
if not mHrp or not mHrp.Parent then
safeRequestStreamAround(mPosInit,0.35)local twM=os.clock()while(not mHrp or not mHrp.Parent)and mob.Parent and mHum.Health>0 and os.clock()-twM<1.2 do
mHrp=mob:FindFirstChild("HumanoidRootPart")if mHrp then break end
task.wait(0.05)end
end
if not mHrp or not mHrp.Parent then
state.activeFightMob=nil
task.wait(0.25)continue
end
if evadeLethalBossIfNeeded(mob)then
state.activeFightMob=nil
stopCombatBuffs()return false
end local postChar,_,postHrp=getChar()local postAir=mobIsDragon or aerialKite or isMobAirborne(mHrp,getCombatGroundExclude(postChar,mob),mob)if not(postAir and canHoverFlight)and isFlyingNow()then
ensureFlight(false)elseif postAir and canHoverFlight and not isFlyingNow()and postHrp then
ensureFlight(true)end
ensureCombatBuffs(true,mHum,true,pathFocus,bossFight or aerialKite,obj.preferOrigSword==true,aerialKite)local airLocked=mobIsDragon or aerialKite or postAir or initAir local lastAirSeenAt=os.clock()local lastLoopAirHover=false local mobFightT0=os.clock()local mobSw0=state.swingId or 0 local mobHit0=state._meleeHitCount or 0
 local atkSt={lastAttack=state._meleeLastAttack or 0,lastLauncher=state._meleeLastLauncher or 0,lastHeavy=state._meleeLastHeavy or 0,lastSkill=0,mobT0=mobFightT0,lastHitCnt=mobHit0,lastHitSw=mobSw0}local lastBuffCheck=os.clock()local previousHealth,previousMaxHealth=readyHum.Health,readyHum.MaxHealth local lowestBossHp,lastBossDamageAt,engaged=mHum.Health,os.clock(),false local RANGED_SKILLS=(pathFocus=="Fist")
and(state._needLawThunder and{{id="HeavenlyThunder",cd=8.2},{id="QiBallBarrage",cd=8.2,range=55}}or{{id="QiBallBarrage",cd=8.2,range=55}})or((pathFocus=="Sword")and{{id="RiftSlash",cd=10.2,range=260},{id="AzureSword",cd=9.2,range=70},{id="HeavenlyThunder",cd=8.2,range=108}}or((pathFocus=="Dagger"or pathFocus=="Spear"or pathFocus=="Saber")and((tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0)<9 and{{id="HeavenlyThunder",cd=8.2,range=108}}or{})or{
{id="RiftSlash",cd=10.2,range=260},{id="HeavenlyThunder",cd=5.0,range=108},{id="QiBlast",cd=lp:GetAttribute("Awakened_QiBlast")==true and 25.5 or 8.2,range=98},{id="BonePatriarchPalm",cd=16.2,range=88},{id="AzureSword",cd=9.2,range=70},{id="RedPlumSnow",cd=9.2,range=70},{id="QiBallBarrage",cd=8.2,range=58},{id="WhiteDeerTreadsSnow",cd=12.2,range=56},}))local function tryGoldenBell(humNow,frac,nowT,forcePosture)
if isFlyingNow()or isSkillBusyAttr()or nowT<(state._actionBusyUntil or 0)then return end local posture=tonumber(lp:GetAttribute("Posture"))or 0
 local wantBell=humNow.Health<humNow.MaxHealth*frac or(forcePosture and posture>=forcePosture)if state.autoBlockParry and state.ownedGoldenBell and wantBell
and nowT-(state.lastSkillUse["GoldenBell"]or 0)>12.4 then
setCombatBlock(false)state.lastSkillUse["GoldenBell"]=nowT
task.spawn(function()pcall(function()R.RequestSkill:FireServer("GoldenBell","Start")end)task.wait(0.65)pcall(function()R.RequestSkill:FireServer("GoldenBell","Stop")end)end)end
end local function tryRangedPoke(hrpNow,mRootNow,nowT,minCd,includeThunder,allowSoulReap)if nowT-atkSt.lastSkill<minCd then return false end
if isSkillBusyAttr()or nowT<(state._actionBusyUntil or 0)then return false end local dist=(hrpNow.Position-mRootNow.Position).Magnitude
 local weakTrash=(not bossFight)and mHum and readyHum and(mHum.MaxHealth/math.max(1,readyHum.MaxHealth))<0.05
if weakTrash then
if dist<34 then return false end local stF=lp:FindFirstChild("Stats")
 local qC=stF and stF:FindFirstChild("CurrentQiEnergy")local qM=stF and stF:FindFirstChild("MaxQiEnergy")if qC and qM and qM.Value>0 and(qC.Value/qM.Value)<0.45 then return false end
end local metaR=refreshSkillMeta(false)local ownedR=metaR and metaR.owned or{}local manaGuarding=(state._manaGuardActive==true)local kiteCoreOnly=aerialKite and(ownedR.RiftSlash==true or ownedR.HeavenlyThunder==true)for _,sk in ipairs(RANGED_SKILLS)do local isKiteCore=(sk.id=="RiftSlash"or sk.id=="HeavenlyThunder")local infoR=metaR and metaR.byId and metaR.byId[sk.id]
 local effCd=math.max(tonumber(sk.cd)or 0,(infoR and tonumber(infoR.cooldown)or 0)+0.15)local allowedInGuard=(not manaGuarding)or(aerialKite and isKiteCore)if ownedR[sk.id]and(not kiteCoreOnly or isKiteCore)and allowedInGuard
and(includeThunder or sk.id~="HeavenlyThunder")and(not sk.trashOnly or allowSoulReap==true)and dist<=(sk.range or 92)and nowT>=((state._skillCdUntil and state._skillCdUntil[sk.id])or 0)and nowT-(state.lastSkillUse[sk.id]or 0)>effCd then local tInst=nil
if sk.id=="SoulReap"then local standIn=mRootNow.Parent and mRootNow.Parent:FindFirstChild("ServerStandIn")tInst=(standIn and standIn:IsA("ObjectValue")and standIn.Value and standIn.Value.Parent and standIn.Value)or mRootNow
end
atkSt.lastSkill=nowT
if castSkillFast(sk.id,mRootNow.Position,tInst)then return true end
end
end
return false
end
while state.running and state.autoQuest and readyHum.Health>0
and not stopCond()and mob.Parent and mHum.Health>0
and mob:GetAttribute("RootedInWard")~=true
and mob:GetAttribute("MobInvulnerable")~=true do
touchLoopBeat()local char,hum,hrp=getChar()if not hrp or not hum or hum~=readyHum then
break
end
if evadeLethalBossIfNeeded(mob)then
state.activeFightMob=nil
stopCombatBuffs()return false
end
if os.clock()-lastBuffCheck>=3 then
lastBuffCheck=os.clock()ensureCombatBuffs(true,mHum,false,pathFocus,bossFight or aerialKite,obj.preferOrigSword==true,aerialKite)end local burst=previousMaxHealth==hum.MaxHealth and previousHealth-hum.Health or 0
previousHealth,previousMaxHealth=hum.Health,hum.MaxHealth
if burst>=hum.MaxHealth*0.18 then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"COMBAT","HEAVY_HIT",{mob=tostring(mob:GetAttribute("MobId")or mob.Name),dmgPct=math.floor((burst/math.max(1,hum.MaxHealth))*1000)/10,hpPct=math.floor((hum.Health/math.max(1,hum.MaxHealth))*1000)/10,dist=mHrp and math.floor((hrp.Position-mHrp.Position).Magnitude)or-1,blk=lp:GetAttribute("IsBlocking")==true,kite=aerialKite==true,})end
end local evMeter=tonumber(lp:GetAttribute("EvasiveMeter"))or 0
if R.Evasive and evMeter>=1 and(lp:GetAttribute("ParryStaggered")==true
or lp:GetAttribute("GuardBroken")==true or burst>=hum.MaxHealth*0.22)then
pcall(function()R.Evasive:FireServer("Use")end)end
if bossFight and mHum.Health<lowestBossHp then
lowestBossHp=mHum.Health
lastBossDamageAt=os.clock()end local stallLim=(mobIdStr=="FallenImmortalAscendant"or mobIdStr=="AscendantBoundHeart")and 45 or 25 local stalled=bossFight and engaged and(os.clock()-lastBossDamageAt>=stallLim)local lowHpThresh=bossFight and(aerialKite and 0.28 or 0.42)or 0.30 local burstThresh=bossFight and 0.38 or 0.50
if hum.Health<hum.MaxHealth*lowHpThresh
or(not aerialKite and burst>=hum.MaxHealth*burstThresh and hum.Health<hum.MaxHealth*0.68)or stalled then
setCombatAirAim(nil)if not aerialKite and isFlyingNow()then ensureFlight(false)end
setCombatBlock(false)if not stalled then tryGoldenBell(hum,1.0,os.clock())end
state.statusText=stalled and "Boss took no damage (25s) - resetting"or "Low HP - kiting & poking..."local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"COMBAT",stalled and "BOSS_STALL"or "BOSS_RETREAT",{mob=tostring(mob:GetAttribute("MobId")or mob.Name),hpPct=math.floor((hum.Health/math.max(1,hum.MaxHealth))*1000)/10,bossPct=math.floor((mHum.Health/math.max(1,mHum.MaxHealth))*1000)/10,kite=aerialKite==true,})end local gEx=getCombatGroundExclude(char,mob)if stalled then local awayDir=(hrp.Position-mHrp.Position)local flatAway=Vector3.new(awayDir.X,0,awayDir.Z)
 local dirUnit=flatAway.Magnitude>0.1 and flatAway.Unit or Vector3.new(1,0,0)local retreatPos=hrp.Position+dirUnit*44 local safePt=safeCombatGroundPos(hrp.Position,retreatPos,gEx,{char,mob})if safePt then
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.CFrame=CFrame.lookAt(safePt,Vector3.new(mHrp.Position.X,safePt.Y,mHrp.Position.Z))else
travelTo(retreatPos,stopCond)end
if queueBossRecovery(mob,mHum,readyHum,questId,"noDamage",attemptBaseHp,attemptMultiplier)then
stopCombatBuffs()return false
end
stopCombatBuffs()return false
end
if bossFight and not questId then
state.bossHuntCooldowns[tostring(mob:GetAttribute("MobId")or mob.Name)]=os.clock()+180
stopCombatBuffs()return false
end local rt=os.clock()local kiteDur=bossFight and 8.5 or 5.5
while state.running and state.autoQuest and not stopCond()and mob.Parent and mHum.Health>0
and hum.Parent and hum.Health>0 and hum.Health<hum.MaxHealth*0.78 and os.clock()-rt<kiteDur do
touchLoopBeat()local nowK=os.clock()local kTell=state.mobTells[mob]local kParry=state.autoBlockParry and kTell and kTell.parryStart and not kTell.perilUntil
and nowK>=kTell.parryStart and nowK<=kTell.parryEnd
and(hrp.Position-mHrp.Position).Magnitude<=(mobRad+12)if kParry then
hum:MoveTo(hrp.Position)hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(mHrp.Position.X,hrp.Position.Y,mHrp.Position.Z))setCombatBlock(true)else
setCombatBlock(false)local away=Vector3.new(hrp.Position.X-mHrp.Position.X,0,hrp.Position.Z-mHrp.Position.Z)local radDir=away.Magnitude>0.5 and away.Unit or Vector3.new(1,0,0)local strafeDir=Vector3.new(-radDir.Z,0,radDir.X)local kGoal=mHrp.Position+radDir*44+strafeDir*(math.sin(nowK*1.8)*18)local safeK=safeCombatGroundPos(hrp.Position,kGoal,gEx,{char,mob})if safeK then
if not isFlightBusyOrResidual(hum,hrp)and math.abs(hum.WalkSpeed-36)>0.1 then hum.WalkSpeed=36 end
hum:MoveTo(safeK)else
hum:MoveTo(hrp.Position+radDir*24)end
tryRangedPoke(hrp,mHrp,nowK,0.9,true)end
task.wait(0.08)end
setCombatBlock(false)local bossFrac=mHum.Health/math.max(1,mHum.MaxHealth)if bossFight and(hum.Health<=0 or(hum.Health<hum.MaxHealth*0.45 and not(bossFrac<=0.15 and hum.Health>hum.MaxHealth*0.12)))then
if queueBossRecovery(mob,mHum,readyHum,questId,hum.Health<=0 and "death"or "retreat",attemptBaseHp,attemptMultiplier)then
stopCombatBuffs()return false
end
end
end local now=os.clock()local gEx=getCombatGroundExclude(char,mob)local action=bossFight and tostring(mob:GetAttribute("MobAction")or ""):lower()or ""local tell=state.mobTells[mob]if tell and now>math.max(tell.parryEnd or 0,tell.perilUntil or 0)+0.5 then
state.mobTells[mob]=nil
tell=nil
end local perilActive=tell and tell.perilUntil and now<tell.perilUntil local parryActive=state.autoBlockParry and not perilActive and tell and tell.parryStart
and now>=tell.parryStart and now<=tell.parryEnd
and(now-(state.lastParrySuccessAt or 0)>0.12)and(hrp.Position-mHrp.Position).Magnitude<=(mobRad+12)local dangerous=perilActive or(bossFight and not tell and(action:find("swing",1,true)or action:find("slash",1,true)or action:find("rush",1,true)or action:find("whirl",1,true)or action:find("slam",1,true)or action:find("stomp",1,true)or action:find("cleave",1,true)))
 local bossStaggered=mob:GetAttribute("ParryStaggered")==true or mob:GetAttribute("GuardBroken")==true local bossBlocking=mob:GetAttribute("IsBlocking")==true local mobAirNow=isMobAirborne(mHrp,gEx,mob)if mobAirNow then
airLocked=true
lastAirSeenAt=now
elseif not mobIsDragon and now-lastAirSeenAt>2.5 then
airLocked=false
end local nearGateVeil=nil
for _,vPos in ipairs(getSectGateVeils())do local hMobG=Vector2.new(mHrp.Position.X-vPos.X,mHrp.Position.Z-vPos.Z).Magnitude
if hMobG<28 and math.abs(mHrp.Position.Y-vPos.Y)<24 then
nearGateVeil=vPos
break
end
end local gateAirKite=(nearGateVeil~=nil and canHoverFlight)local effAerialKite=aerialKite or gateAirKite local airHover=(mobIsDragon or effAerialKite or airLocked or mobAirNow)and canHoverFlight
lastLoopAirHover=airHover
if dangerous and not parryActive and not airHover then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
setCombatBlock(false)tryGoldenBell(hum,0.80,now,0.70)local delta=hrp.Position-mHrp.Position local flat=Vector3.new(delta.X,0,delta.Z)if flat.Magnitude<1 then flat=-mHrp.CFrame.LookVector end local side=Vector3.new(-flat.Z,0,flat.X).Unit local dodgeDist=(tell and tell.leapRad and(tell.leapRad+8))or 26 local dodgeDir=(flat.Unit*dodgeDist+side*math.sin(now*2.2)*10).Unit local evadeTarget=mHrp.Position+dodgeDir*dodgeDist
if state.dashSkillId=="VoidStep"and now-(state.lastSkillUse["VoidStep"]or 0)>1.7 then
castSkillFast("VoidStep",evadeTarget)end local safePt=safeCombatGroundPos(hrp.Position,evadeTarget,gEx,{char,mob})if safePt then safePt=adjustTargetAvoidSectGates(hrp.Position,safePt,false)end
if safePt and not hrp.Anchored then
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.CFrame=CFrame.lookAt(safePt,Vector3.new(mHrp.Position.X,safePt.Y,mHrp.Position.Z))end
if not bossBlocking then tryRangedPoke(hrp,mHrp,now,0.45,state._needLawThunder==true or state.autoPathTurbo==true)end
elseif parryActive and not airHover then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
hum:MoveTo(hrp.Position)hrp.AssemblyLinearVelocity=Vector3.zero local lookVec=Vector3.new(mHrp.Position.X-hrp.Position.X,0,mHrp.Position.Z-hrp.Position.Z)if lookVec.Magnitude>0.15 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(mHrp.Position.X,hrp.Position.Y,mHrp.Position.Z))end
setCombatBlock(true)tryGoldenBell(hum,0.55,now,0.75)else
setCombatBlock(false)if bossFight and not isFlyingNow()and lp:GetAttribute("IsFlightBoosting")~=true
and now-(state.lastSkillUse["SpiritualPressure"]or 0)>40.5 then local ownedSk=state.skillMeta and state.skillMeta.owned local hasDomSkill=ownedSk and(ownedSk.SoulflameDomain or ownedSk.AbsoluteZeroDomain)local domOpen=lp:GetAttribute("Skill_SoulflameDomain_Active")==true or lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true local myQiR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0
 local mobQiR=tonumber(mob:GetAttribute("QiRealm")or mob:GetAttribute("MobQiRealm"))local spEffective=(mobQiR==nil)or(myQiR-mobQiR>=1)if spEffective and(domOpen or not hasDomSkill)then
castSkillFast("SpiritualPressure",hrp.Position)end
end local desired
if effAerialKite then local orbitAng=now*0.65 local hoverRad=gateAirKite and 30 or((mobIdStr=="AscendantBoundHeart")and 34 or 46)local hoverY=nearGateVeil and math.max(mHrp.Position.Y+26,nearGateVeil.Y+24)or(mHrp.Position.Y+28)desired=Vector3.new(mHrp.Position.X+math.cos(orbitAng)*hoverRad,hoverY,mHrp.Position.Z+math.sin(orbitAng)*hoverRad)elseif nearGateVeil then
 local outV=Vector3.new(hrp.Position.X-nearGateVeil.X,0,hrp.Position.Z-nearGateVeil.Z)if outV.Magnitude<0.2 then outV=Vector3.new(0,0,1)else outV=outV.Unit end
desired=Vector3.new(nearGateVeil.X+outV.X*30,mHrp.Position.Y,nearGateVeil.Z+outV.Z*30)elseif mobIsDragon then
desired=mHrp.Position
else
desired=(mHrp.CFrame*CFrame.new(0,0,meleeDist)).Position
end
if not airHover and not mobIsDragon and not nearGateVeil and sphereCollidable(mHrp.Position+Vector3.new(0,1.5,0),desired-mHrp.Position,0.85,gEx)then
desired=pickClearApproachPos(mHrp.Position,meleeDist,nil,nil,-mHrp.CFrame.LookVector)end local fl=(not airHover)and rayFloor(Vector3.new(desired.X,math.max(mHrp.Position.Y,hrp.Position.Y)+8,desired.Z),-28,gEx)or nil local targetY=effAerialKite and desired.Y or(airHover and mHrp.Position.Y or(fl and math.max(mHrp.Position.Y,fl.Position.Y+3)or mHrp.Position.Y))
 local pos=adjustTargetAvoidSectGates(hrp.Position,Vector3.new(desired.X,targetY,desired.Z),airHover)local distToBoss=Vector2.new(mHrp.Position.X-hrp.Position.X,mHrp.Position.Z-hrp.Position.Z).Magnitude local distToPos=(hrp.Position-pos).Magnitude local aimV=mHrp.Position-hrp.Position local distToMob3D=aimV.Magnitude local vertGap=math.abs(pos.Y-hrp.Position.Y)if airHover then
if dangerous and not isFlyingNow()then tryGoldenBell(hum,0.65,now)end
if not isFlyingNow()then
if aerialKite and engaged and now-(state._lastKiteDropLog or 0)>=2.5 then
state._lastKiteDropLog=now local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"COMBAT","AERIAL_KITE_DROP",{mob=mobIdStr,dist=math.floor(distToMob3D)})end
end
ensureFlight(true)end
if distToMob3D>450 then
setCombatAirAim(nil)local chaseHandover=false local chaseOk=travelTo(pos,function()if readyHum.Health<=0 or stopCond()or not mob.Parent or mHum.Health<=0 then return true end local _,_,rNow=getChar()if rNow~=nil and isFlyingNow()and(mHrp.Position-rNow.Position).Magnitude<=300 then
chaseHandover=true
return true
end
return false
end,false,false,{keepFlying=true,forceAirMount=true})travelFails=(chaseOk or chaseHandover)and 0 or(travelFails+1)if travelFails>=2 then
if bossFight and not questId then
state.bossHuntCooldowns[tostring(mob:GetAttribute("MobId")or mob.Name)]=os.clock()+180
end
stopCombatBuffs()return false
end
elseif isFlyingNow()then local toPosV=pos-hrp.Position local steerAim=(effAerialKite and toPosV.Magnitude>9.0)and toPosV.Unit or(distToMob3D>0.5 and aimV.Unit or nil)setCombatAirAim(steerAim)stepCombatAirSteer(hrp,hum,pos,effAerialKite and 14 or meleeDist,gEx,effAerialKite and 60 or nil)if effAerialKite then
if distToMob3D<=105 then
engaged=true
ensureFloatingSwordForm(false)local fsActiveNow=(lp:GetAttribute("SwordManifest")==true or lp:GetAttribute("Skill_FloatingSword_Active")==true)if fsActiveNow then
state._fsWasActive=true
elseif state._fsWasActive then
state._fsWasActive=false
state._fsEndedAt=now
end local fsInfoK=state.skillMeta and state.skillMeta.byId and state.skillMeta.byId.FloatingSword local fsCdK=math.max(10.5,(fsInfoK and tonumber(fsInfoK.cooldown)or 0)+0.5)local fsCdUntil=state._skillCdUntil and state._skillCdUntil["FloatingSword"]or 0
if not fsActiveNow
and now>=fsCdUntil
and now-(state._fsEndedAt or 0)>=fsCdK
and now-(state.lastSkillUse["FloatingSword"]or 0)>fsCdK then
castSkillFast("FloatingSword",mHrp.Position,mHrp)end
fireSwordManifestVolley(now,mHrp,atkSt)if not bossBlocking and lp:GetAttribute("IsFlightBoosting")~=true then
tryRangedPoke(hrp,mHrp,now,0.70,true,not bossFight)end
end
elseif lp:GetAttribute("IsFlightBoosting")~=true then
if distToMob3D<=meleeDist+14 and vertGap<=16 then
engaged=true
stepCombatMeleeAndSkills(now,mHrp,bossBlocking,bossStaggered,COMBAT_SKILLS,atkSt,bossFight,pathFocus)local curHitsM=state._meleeHitCount or 0 local curSwM=state.swingId or 0
if curHitsM>(atkSt.lastHitCnt or 0)then
atkSt.lastHitCnt=curHitsM
atkSt.lastHitSw=curSwM
elseif curSwM-(atkSt.lastHitSw or 0)>=3 and meleeDist>mobRad+1.0 then
meleeDist=math.max(mobRad+1.0,meleeDist-0.8)atkSt.lastHitSw=curSwM
end
elseif distToMob3D<=95 and not bossBlocking then
fireSwordManifestVolley(now,mHrp,atkSt)tryRangedPoke(hrp,mHrp,now,0.45,true,not bossFight)end
end
end
elseif distToPos>52 then
setCombatAirAim(nil)if not bossBlocking and distToMob3D<=255 then local lvFar=Vector3.new(mHrp.Position.X-hrp.Position.X,0,mHrp.Position.Z-hrp.Position.Z)if lvFar.Magnitude>0.2 then
hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position+lvFar.Unit)end
if distToMob3D<=105 then fireSwordManifestVolley(now,mHrp,atkSt)end
tryRangedPoke(hrp,mHrp,now,0.30,true,not bossFight)end
if not bossFight and distToMob3D<=108 and vertGap<=18
and not sphereCollidable(hrp.Position+Vector3.new(0,2,0),mHrp.Position-hrp.Position,1.0,gEx)then
if isFlyingNow()then ensureFlight(false)end
if not isFlightBusyOrResidual(hum,hrp)and math.abs(hum.WalkSpeed-38)>0.1 then hum.WalkSpeed=38 end
hum:MoveTo(pos)else local chaseOk=travelTo(pos,function()if readyHum.Health<=0 or stopCond()or not mob.Parent or mHum.Health<=0 then return true end
if not bossBlocking then local _,_,curH=getChar()if curH and(mHrp.Position-curH.Position).Magnitude<=108 then
tryRangedPoke(curH,mHrp,os.clock(),0.45,true,not bossFight)end
end
return false
end,false,false,airHover and{forceAirMount=true}or nil)if chaseOk then
travelFails=0
else
travelFails=travelFails+1
if travelFails>=2 then
if bossFight and not questId then
state.bossHuntCooldowns[tostring(mob:GetAttribute("MobId")or mob.Name)]=os.clock()+180
end
state.activeFightMob=nil
stopCombatBuffs()return false
end
end
end
elseif nearGateVeil then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
if distToPos>4 then
if not isFlightBusyOrResidual(hum,hrp)and math.abs(hum.WalkSpeed-38)>0.1 then hum.WalkSpeed=38 end
hum:MoveTo(pos)end
if not bossBlocking and distToMob3D<=108 then
engaged=true
fireSwordManifestVolley(now,mHrp,atkSt)tryRangedPoke(hrp,mHrp,now,0.35,true,not bossFight)end
elseif distToBoss>meleeDist+(pathFocus~=nil and 3.5 or 6.0)or vertGap>10 or distToBoss<mobRad*0.85 then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
if distToPos>14 and now-(state.lastSkillUse["CombatGap"]or 0)>=1.7
and not state.combatBlocking and lp:GetAttribute("IsBlocking")~=true then local ow=state.skillMeta and state.skillMeta.owned or{}local qiSt=lp:FindFirstChild("Stats")local qCur=qiSt and qiSt:FindFirstChild("CurrentQiEnergy")local qMax=qiSt and qiSt:FindFirstChild("MaxQiEnergy")local hasTearQi=(not state._manaGuardActive)and((not qCur or not qMax or qMax.Value<=0)or(qCur.Value/qMax.Value>=0.08))
 local gapId=(ow.RiftTear and hasTearQi and not isFlyingNow()and distToPos>=32 and(now-(state.lastSkillUse["RiftTear"]or 0)>6.2))and "RiftTear"or(not pathFocus and ow.WhiteDeerTreadsSnow and distToPos>=16 and distToPos<=54 and(now-(state.lastSkillUse["WhiteDeerTreadsSnow"]or 0)>12.2))and "WhiteDeerTreadsSnow"or(state.dashSkillId or "QiDash")if gapId~="QiDash"or not isInWaterForDash(hum,hrp,gEx)then
state.lastSkillUse["CombatGap"]=now
castSkillFast(gapId,gapId=="WhiteDeerTreadsSnow"and mHrp.Position or pos)end
end
if not isFlightBusyOrResidual(hum,hrp)and math.abs(hum.WalkSpeed-38)>0.1 then hum.WalkSpeed=38 end
hum:MoveTo(pos)if not bossBlocking then
fireSwordManifestVolley(now,mHrp,atkSt)tryRangedPoke(hrp,mHrp,now,0.35,true,not bossFight)end
else
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
engaged=true
hrp.AssemblyLinearVelocity=Vector3.zero local snapPos=distToPos>1.8 and pos or hrp.Position local lookVec=Vector3.new(mHrp.Position.X-snapPos.X,0,mHrp.Position.Z-snapPos.Z)if lookVec.Magnitude>0.15 then
hrp.CFrame=CFrame.lookAt(snapPos,Vector3.new(mHrp.Position.X,snapPos.Y,mHrp.Position.Z))else
hrp.CFrame=CFrame.new(snapPos)end
stepCombatMeleeAndSkills(now,mHrp,bossBlocking,bossStaggered,COMBAT_SKILLS,atkSt,bossFight,pathFocus)local curHitsM=state._meleeHitCount or 0 local curSwM=state.swingId or 0
if curHitsM>(atkSt.lastHitCnt or 0)then
atkSt.lastHitCnt=curHitsM
atkSt.lastHitSw=curSwM
elseif curSwM-(atkSt.lastHitSw or 0)>=3 and meleeDist>mobRad+1.0 then
meleeDist=math.max(mobRad+1.0,meleeDist-0.8)atkSt.lastHitSw=curSwM
end
end
end
task.wait(lastLoopAirHover and 0.03 or 0.05)end
setCombatBlock(false)state.activeFightMob=nil
if mHum.Health<=0 then local gDK=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDK then
pcall(gDK,"COMBAT","COMBAT_KILL",{mob=tostring(mob:GetAttribute("MobId")or mob.Name),sec=math.floor((os.clock()-mobFightT0)*10)/10,swings=math.max(0,(state.swingId or 0)-mobSw0),hits=math.max(0,(state._meleeHitCount or 0)-mobHit0),wep=tostring(lp:GetAttribute("WeaponKind")or ""),path=pathFocus or "",})end
end
if bossFight then local mobId=tostring(mob:GetAttribute("MobId")or mob.Name)if mHum.Health<=0 then
state.bossDeaths[mobId]=nil
state.bossHuntCooldowns[mobId]=nil
elseif readyHum.Health<=0 then
if queueBossRecovery(mob,mHum,readyHum,questId,"death",attemptBaseHp,attemptMultiplier)then
stopCombatBuffs()return false
end
task.wait(1.0)end
end
end
end
end
if not(obj.keepBuffs==true and findMatchingMob(mobSet,wantCave,obj.matchFn,obj.ignoreGuardDanger,obj.scoreFn)~=nil)then
stopCombatBuffs()if not state.evadingDanger and isFlyingNow()then ensureFlight(false)end
end
end
E.evadeLethalBossIfNeeded,E.fightMobs,E.huntOpBossDrops,E.recoverForBoss,E.stepCombatAirSteer=evadeLethalBossIfNeeded,fightMobs,huntOpBossDrops,recoverForBoss,stepCombatAirSteer

end)()
-- ===== part 10: toc_part10.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local HttpService,ReplicatedStorage=game:GetService("HttpService"),game:GetService("ReplicatedStorage")
local BOSS_DROP_DEFS,CHEST_TIER_DEFS,PILL_BY_ID,R,autoEquipBestRelics,autoUpgradeMeridians,buildNavExcludes,canEntryBreakthrough,castSkill,diagLog=E.BOSS_DROP_DEFS,E.CHEST_TIER_DEFS,E.PILL_BY_ID,E.R,E.autoEquipBestRelics,E.autoUpgradeMeridians,E.buildNavExcludes,E.canEntryBreakthrough,E.castSkill,E.diagLog
local ensureCaveState,ensureFlight,ensureYellowSpringsState,fightMobs,gatherHerbs,getBreakthroughInfoCached,getChar,getMobPos,getQuestStateCached,getUnlockedStations=E.ensureCaveState,E.ensureFlight,E.ensureYellowSpringsState,E.fightMobs,E.gatherHerbs,E.getBreakthroughInfoCached,E.getChar,E.getMobPos,E.getQuestStateCached,E.getUnlockedStations
local hasReadyMapChest,hasReadyOpBossHunt,isCavePos,isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,isYellowSpringsPos,leaveStation,lp,resolvePath=E.hasReadyMapChest,E.hasReadyOpBossHunt,E.isCavePos,E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.isYellowSpringsPos,E.leaveStation,E.lp,E.resolvePath
local safeInvoke,safeRequestStreamAround,setCombatAirAim,setCombatBlock,sphereCollidable,state,stepCombatAirSteer,talkToNpc,toVec3,touchLoopBeat=E.safeInvoke,E.safeRequestStreamAround,E.setCombatAirAim,E.setCombatBlock,E.sphereCollidable,E.state,E.stepCombatAirSteer,E.talkToNpc,E.toVec3,E.touchLoopBeat
local trainAtStation,trainWithTool,travelTo,triggerPrompt,tryBreakthrough=E.trainAtStation,E.trainWithTool,E.travelTo,E.triggerPrompt,E.tryBreakthrough
local function runBeastAwakeningTrial()local gEB=getgenv and getgenv().__TocEnv local findMySoulBodyPos=(gEB and gEB.findMySoulBodyPos)or function()return nil end local trySoulShortSnap=(gEB and gEB.trySoulShortSnap)or function()return false end
state.statusText="Soul Breakthrough: Taming Bloodline Beast (Stage 5->6)..."state._lastBeastStats={touches=0,hits=0}local bEnd=os.clock()+126 local navExB=buildNavExcludes()local dodgeSide=1 local lastWindAt=0 local tExitBody=os.clock()while state.running and(tostring(lp:GetAttribute("SoulTrial")or "")=="BeastAwakening"or(state._activeSoulTrial and state._activeSoulTrial.id=="BeastAwakening"))and os.clock()-tExitBody<1.35 do
touchLoopBeat()local _,hm0,hrp0=getChar()local bp0=findMySoulBodyPos()if hm0 and hrp0 and bp0 then local away=Vector3.new(hrp0.Position.X-bp0.X,0,hrp0.Position.Z-bp0.Z)if away.Magnitude<28 then local dirA=away.Magnitude>0.2 and away.Unit or Vector3.new(1,0,0)hm0.WalkSpeed=math.max(hm0.WalkSpeed,48)hm0:MoveTo(Vector3.new(bp0.X+dirA.X*36,bp0.Y,bp0.Z+dirA.Z*36))else
break
end
end
task.wait(0.05)end
while state.running and(tostring(lp:GetAttribute("SoulTrial")or "")=="BeastAwakening"or(state._activeSoulTrial and state._activeSoulTrial.id=="BeastAwakening"))and os.clock()<bEnd do
touchLoopBeat()local _,hum,hrp=getChar()if not hum or not hrp then task.wait(0.1)continue end local b=state._activeSoulBeast
if b then
state._lastBeastStats={touches=tonumber(b.touches)or 0,hits=tonumber(b.hits)or 0}end local bPos=(b and typeof(b.pos)=="Vector3")and b.pos or nil
if not bPos then local locF=workspace:FindFirstChild("SoulTrialsLocal")local bs=locF and locF:FindFirstChild("BeastSpirit")if bs and bs:IsA("BasePart")then bPos=bs.Position end
end local bodyP=findMySoulBodyPos()if bodyP and(hrp.Position-bodyP).Magnitude<20 then local away=Vector3.new(hrp.Position.X-bodyP.X,0,hrp.Position.Z-bodyP.Z)local dirA=away.Magnitude>0.2 and away.Unit or Vector3.new(1,0,0)hum.WalkSpeed=math.max(hum.WalkSpeed,48)hum:MoveTo(Vector3.new(bodyP.X+dirA.X*34,hrp.Position.Y,bodyP.Z+dirA.Z*34))task.wait(0.05)continue
end
if bPos then local nowB=os.clock()local dodging=(b and nowB<(b.chargeUntil or 0))local toB=bPos-hrp.Position local distB=toB.Magnitude local flatB=Vector3.new(toB.X,0,toB.Z)local dirB=flatB.Magnitude>0.2 and flatB.Unit or Vector3.new(1,0,0)local goalP=bPos
if dodging then
if nowB-lastWindAt>1.2 then dodgeSide=-dodgeSide;lastWindAt=nowB end local perp=Vector3.new(-dirB.Z*dodgeSide,0,dirB.X*dodgeSide)goalP=hrp.Position+perp*26+Vector3.new(0,distB<24 and 18 or 2,0)state.statusText=string.format("Beast Awakening: Dodging Charge (%d/5 touched)...",b and b.touches or 0)else
state.statusText=string.format("Beast Awakening: Chasing Spirit (%d/5 touched)...",b and b.touches or 0)end
if bodyP then
if(goalP-bodyP).Magnitude<22 then local outB=Vector3.new(goalP.X-bodyP.X,0,goalP.Z-bodyP.Z)outB=outB.Magnitude>0.2 and outB.Unit or Vector3.new(1,0,0)goalP=Vector3.new(bodyP.X+outB.X*26,goalP.Y,bodyP.Z+outB.Z*26)else local seg=Vector3.new(goalP.X-hrp.Position.X,0,goalP.Z-hrp.Position.Z)local segLen=seg.Magnitude
if segLen>2 then local uSeg=seg/segLen local rel=Vector3.new(bodyP.X-hrp.Position.X,0,bodyP.Z-hrp.Position.Z)local proj=math.clamp(rel:Dot(uSeg),0,segLen)local closest=Vector3.new(hrp.Position.X,0,hrp.Position.Z)+uSeg*proj local bodyFlat=Vector3.new(bodyP.X,0,bodyP.Z)if(closest-bodyFlat).Magnitude<14 then local side=Vector3.new(-uSeg.Z,0,uSeg.X)if side:Dot(closest-bodyFlat)<0 then side=-side end
goalP=Vector3.new(bodyP.X+side.X*22,goalP.Y,bodyP.Z+side.Z*22)end
end
end
end
if not dodging and(not bodyP or((hrp.Position-bodyP).Magnitude>=20 and(goalP-bodyP).Magnitude>=22))and trySoulShortSnap(goalP,bodyP,false,60)then
task.wait(0.08)continue
end local dv=goalP-hrp.Position local needFlyB=state.autoFlight and(dodging and distB<24 or dv.Magnitude>34 or math.abs(dv.Y)>8 or sphereCollidable(hrp.Position+Vector3.new(0,2,0),dv.Unit*math.min(dv.Magnitude,24),1.2,navExB)~=nil)if needFlyB then
if not isFlyingNow()then pcall(ensureFlight,true)end
if isFlyingNow()then
setCombatAirAim(dv.Magnitude>0.3 and dv.Unit or nil)stepCombatAirSteer(hrp,hum,goalP,3.5,navExB,46)else
hum.WalkSpeed=math.max(hum.WalkSpeed,48)hum:MoveTo(goalP)end
else
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
hum.WalkSpeed=math.max(hum.WalkSpeed,48)hum:MoveTo(goalP)end
end
task.wait(0.05)end
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
end
local function isObjComplete(obj)if obj.complete==true then return true end local target=tonumber(obj.target)or 1
 local cur=tonumber(obj.current)or 0
return cur>=target
end
local SETTINGS_BOOL_KEYS={"autoQuest","autoPills","autoPausePills","autoBreakthrough","autoManuals","autoUpgrade","autoSaveShrine","autoRespawnReturn","autoFastTravel","autoFlight","autoScanAvoid","autoJumpTravel","autoNoclip","autoBossHunt","bossIncludeCave","autoFortuneBossGear","autoChests","autoBlockParry","autoCaveFlight","pillFallbackAuto","chestCollectAll","chestIncludeGuarded",
"autoBlessing","autoSectFree","autoCombineMaps","autoRefineManuals","skipLowChestsAtEndgame","autoPathLaw","autoPathTurbo","autoMining","autoBuyJadePick","autoForge","autoForgeMinigame","autoBiSForge","autoJadeRefine","autoGatherForgeMats","autoSwapGearSet","autoSalvageTrash","autoBuyMerchantForgeMats","autoBuySupplies","autoGhostMarket","ghostMarketAllowDemonic","autoWinterFortune","autoSectShop",
"autoFallenRift","fallenRiftStayAfterBoss","autoSoulCultivation","soulOnlyFocusMode","miningOnlyMode","alchemyOnlyMode","soulNoclipSnap","soulDualTask","soulDualTaskPath","autoVoidTear","autoRelics","autoEvolveBloodlines","autoMendWeapon","autoBossTickets","autoSoulProj","autoBossReplays","replayYanluo","replayHeartDemon","replayLimit3","autoDiagLog","autoRedeemCodes","autoAlchemy","autoAlchemyGather","autoAlchemyRefine","autoAlchemyUsePills",
"autoAlchemyGarden","autoAlchemyGardenMerit","autoAlchemyGardenDew","autoAlchemyBossHunt","autoAlchemyShelf","autoAlchemyJadeShop",}
local function ensureBossFilterDefaults()state.bossFilter=type(state.bossFilter)=="table"and state.bossFilter or{}for _,def in ipairs(BOSS_DROP_DEFS)do
if state.bossFilter[def.mob]==nil then
state.bossFilter[def.mob]=(def.defaultOn==true)end
end
state.bisSetEnabled=type(state.bisSetEnabled)=="table"and state.bisSetEnabled or{}for _,sk in ipairs({"Combat","Fortune","Soul","Qi","Body"})do
if state.bisSetEnabled[sk]==nil then
state.bisSetEnabled[sk]=true
end
end
end
local function getSettingsFilePath()if isfolder and pcall(function()return isfolder("dex-explorer/bridge-files")end)and isfolder("dex-explorer/bridge-files")then
return "dex-explorer/bridge-files/toc_settings.json"end
if isfile and pcall(function()return isfile("dex-explorer/bridge-files/toc_auto_quest.lua")end)and isfile("dex-explorer/bridge-files/toc_auto_quest.lua")then
return "dex-explorer/bridge-files/toc_settings.json"end
return "toc_settings.json"end
local function saveUserSettings()if not writefile then return end
ensureBossFilterDefaults()state.autoNoclip=(state.noclipMode=="Always")local payload={noclipMode=state.noclipMode,qiPillChoice=state.qiPillChoice,bodyPillChoice=state.bodyPillChoice,endgameStatMode=state.endgameStatMode,endgameQiStation=state.endgameQiStation,endgameBodyStation=state.endgameBodyStation,chestFilter=state.chestFilter,chestCfgVer=state.chestCfgVer or 2,bossHuntMode=state.bossHuntMode or "Selected",bossFilter=state.bossFilter,
forgeRunePreset=state.forgeRunePreset or "Balanced",alchemyMaxRankWildMode=state.alchemyMaxRankWildMode or "FurnaceT5",combatWeaponKind=state.combatWeaponKind or "Sword",ghostMarketBuyMode=state.ghostMarketBuyMode or "Essentials",bisSetEnabled=state.bisSetEnabled,replayDate=state.replayDate,replayCounts=state.replayCounts,}for _,k in ipairs(SETTINGS_BOOL_KEYS)do
payload[k]=state[k]==true
end local okE,encoded=pcall(function()return HttpService:JSONEncode(payload)end)if okE and encoded then
pcall(writefile,getSettingsFilePath(),encoded)end
end
local function loadUserSettings()ensureBossFilterDefaults()if not(isfile and readfile)then return end local path=getSettingsFilePath()if not pcall(isfile,path)or not isfile(path)then return end local okR,raw=pcall(readfile,path)if not okR or type(raw)~="string"or #raw<2 then return end local okD,dec=pcall(function()return HttpService:JSONDecode(raw)end)if not okD or type(dec)~="table"then return end
for _,k in ipairs(SETTINGS_BOOL_KEYS)do
if type(dec[k])=="boolean"then
if k~="autoQuest"or getgenv().__TocStartPaused~=true then
state[k]=dec[k]end
end
end local loadedChestVer=tonumber(dec.chestCfgVer)or 0
if loadedChestVer<2 then
state.skipLowChestsAtEndgame=false
state.chestCfgVer=2
else
state.chestCfgVer=loadedChestVer
end
if dec.bossHuntMode=="Selected"or dec.bossHuntMode=="Missing"then
state.bossHuntMode=dec.bossHuntMode
end
if dec.ghostMarketBuyMode=="All"or dec.ghostMarketBuyMode=="Essentials"or dec.ghostMarketBuyMode=="Safe"then
state.ghostMarketBuyMode=dec.ghostMarketBuyMode
else
state.ghostMarketBuyMode=(state.ghostMarketAllowDemonic==false)and "Safe"or "Essentials"end
if type(dec.bossFilter)=="table"then
for _,def in ipairs(BOSS_DROP_DEFS)do
if type(dec.bossFilter[def.mob])=="boolean"then
state.bossFilter[def.mob]=dec.bossFilter[def.mob]end
end
end
if type(dec.bisSetEnabled)=="table"then
for _,sk in ipairs({"Combat","Fortune","Soul","Qi","Body"})do
if type(dec.bisSetEnabled[sk])=="boolean"then
state.bisSetEnabled[sk]=dec.bisSetEnabled[sk]end
end
end
if dec.noclipMode=="Smart"or dec.noclipMode=="Always"or dec.noclipMode=="Off"then
state.noclipMode=dec.noclipMode
elseif type(dec.autoNoclip)=="boolean"then
state.noclipMode=dec.autoNoclip and "Always"or "Smart"end
state.autoNoclip=(state.noclipMode=="Always")if type(dec.qiPillChoice)=="string"then local qPd=PILL_BY_ID[dec.qiPillChoice]state.qiPillChoice=(dec.qiPillChoice=="Auto"or(qPd and(qPd.stat=="Qi"or qPd.stat=="Both")))and dec.qiPillChoice or "Auto"end
if type(dec.bodyPillChoice)=="string"then local bPd=PILL_BY_ID[dec.bodyPillChoice]state.bodyPillChoice=(dec.bodyPillChoice=="Auto"or(bPd and(bPd.stat=="Physique"or bPd.stat=="Both")))and dec.bodyPillChoice or "Auto"end
if dec.endgameStatMode=="Auto"or dec.endgameStatMode=="Qi"or dec.endgameStatMode=="Physique"then
state.endgameStatMode=dec.endgameStatMode
end
if type(dec.endgameQiStation)=="string"and dec.endgameQiStation~=""then
state.endgameQiStation=dec.endgameQiStation
end
if type(dec.endgameBodyStation)=="string"and dec.endgameBodyStation~=""then
state.endgameBodyStation=dec.endgameBodyStation
end
if type(dec.chestFilter)=="table"then
state.chestFilter=state.chestFilter or{}for _,def in ipairs(CHEST_TIER_DEFS)do
if type(dec.chestFilter[def.key])=="boolean"then
state.chestFilter[def.key]=dec.chestFilter[def.key]end
end
end
if dec.forgeRunePreset=="Balanced"or dec.forgeRunePreset=="Cultivation"or dec.forgeRunePreset=="Combat"then
state.forgeRunePreset=dec.forgeRunePreset
end
if dec.alchemyMaxRankWildMode=="Off"or dec.alchemyMaxRankWildMode=="FurnaceT5"or dec.alchemyMaxRankWildMode=="Always"then
state.alchemyMaxRankWildMode=dec.alchemyMaxRankWildMode
end
if dec.combatWeaponKind=="Sword"or dec.combatWeaponKind=="Dagger"or dec.combatWeaponKind=="Spear"or dec.combatWeaponKind=="Greatsword"then
state.combatWeaponKind=dec.combatWeaponKind
end
if type(dec.replayDate)=="string"then state.replayDate=dec.replayDate end
if type(dec.replayCounts)=="table"then state.replayCounts=dec.replayCounts end local todayStr=os.date("!%Y-%m-%d")if state.replayDate~=todayStr then
state.replayDate=todayStr
state.replayCounts={}state.replayCooldowns={}end
if loadedChestVer<2 then
saveUserSettings()end
end
local function getQuestById(qs,qid)for _,q in ipairs(qs.quests or{})do
if q.id==qid then return q end
end
return nil
end
local function processQuest(quest)local qid=quest.id
state.questText=tostring(quest.displayName or qid)if quest.status=="Available"then
if quest.npcName then
talkToNpc(quest.npcName)task.wait(0.3)local okQ,qsNow=getQuestStateCached(true)if okQ and qsNow then local qNow=getQuestById(qsNow,qid)if qNow and qNow.status=="Available"then
state.skippedQuests[qid]=os.clock()+300
end
end
end
return
end
if quest.status=="Ready"then
state.objText="Return to "..tostring(quest.npcName or "NPC")if quest.npcName then
talkToNpc(quest.npcName)else
R.QuestRewardsClaim:FireServer(qid)end
return
end local targetObj,targetIdx=nil,nil
for idx,obj in ipairs(quest.objectiveStates or{})do
if not isObjComplete(obj)then
targetObj=obj
targetIdx=idx
break
end
end
if not targetObj then
if quest.npcName then talkToNpc(quest.npcName)end
return
end
state.objText=targetObj.target~=nil
and string.format("%s (%s/%s)",tostring(targetObj.text or targetObj.objectiveType),tostring(math.floor(targetObj.current or 0)),tostring(targetObj.target))or tostring(targetObj.text or targetObj.objectiveType)local oType=targetObj.objectiveType or targetObj.type local function objDone()if not state.running or not state.autoQuest then return true end
if oType=="StatAtLeast"then local sName=targetObj.stat=="qi"and "Qi"or "Physique"local val=lp.Stats and lp.Stats:FindFirstChild(sName)and lp.Stats[sName].Value or 0
if val>=(tonumber(targetObj.target)or 0)then return true end
elseif oType=="RealmAtLeast"then local rName=(targetObj.realmType or "Physique").."Realm"local val=lp.Stats and lp.Stats:FindFirstChild(rName)and lp.Stats[rName].Value or 0
if val>=(tonumber(targetObj.target)or 0)then return true end
end
return false
end local lastPoll=0 local cachedDone=false local function pollObjDone()if objDone()then return true end
if os.clock()-lastPoll<0.45 then return cachedDone end
lastPoll=os.clock()local ok,qs=getQuestStateCached(false)if ok and qs then local q=getQuestById(qs,qid)if not q or q.status=="Completed"or q.status=="Ready"then
cachedDone=true
return true
end local o=q.objectiveStates and q.objectiveStates[targetIdx]if not o or isObjComplete(o)then
cachedDone=true
return true
end
state.objText=string.format("%s (%s/%s)",tostring(o.text),tostring(math.floor(o.current or 0)),tostring(o.target))end
return false
end
if oType=="SkillUsed"then
leaveStation()if isFlyingNow()then ensureFlight(false)end
setCombatBlock(false)state.statusText="Casting "..tostring(targetObj.skill)if not castSkill(targetObj.skill)then
task.wait(0.6)end
task.wait(0.8)elseif oType=="MeridianCleansed"then
autoUpgradeMeridians()local ok,ms=safeInvoke(R.GetMeridianState,5.5)if ok and type(ms)=="table"and(ms.meridianPoints or 0)>0 then
for mId,_ in pairs(ms.meridians or{})do
if not(ms.cleansedMeridians and ms.cleansedMeridians[mId])then
R.RequestCleanseMeridian:FireServer(mId)task.wait(0.4)break
end
end
else local altar=resolvePath(targetObj.markerTargetPath)local pr=altar and altar:FindFirstChildWhichIsA("ProximityPrompt",true)if pr then triggerPrompt(pr)end
task.wait(1)end
elseif oType=="StatAtLeast"then
trainAtStation(targetObj.stat,nil,targetObj.markerTargetPath,pollObjDone,toVec3(targetObj.targetPosition),true)elseif oType=="Trained"then
if targetObj.tool then local mi=targetObj.markerTargetPath and resolvePath(targetObj.markerTargetPath)or nil local tPos=toVec3(targetObj.targetPosition)or(mi and(mi:IsA("BasePart")and mi.Position or mi:GetPivot().Position))or nil local toolStat=(targetObj.tool=="Qi Gathering")and "Qi"or "Physique"if not targetObj.trainArea and getUnlockedStations then local bestZ=nil
for _,item in ipairs(getUnlockedStations(toolStat,nil,true))do
if item.isZone and not item.skipped then
bestZ=item
break
end
end
if bestZ and bestZ.pos then
trainWithTool(targetObj.tool,bestZ.pos,pollObjDone,bestZ,nil,true)else
trainWithTool(targetObj.tool,tPos,pollObjDone,{areaName=mi and mi.Name,mult=1},nil,true)end
else
trainWithTool(targetObj.tool,tPos,pollObjDone,(targetObj.trainArea or(mi and mi.Name))and{areaName=targetObj.trainArea or mi.Name}or nil)end
else local filter={}if targetObj.stations then
for _,s in ipairs(targetObj.stations)do filter[s] =true end
elseif targetObj.station then
filter[targetObj.station]=true
end local multi=type(targetObj.stations)=="table"and #targetObj.stations>1 local filterOrNil=next(filter)and filter or nil
trainAtStation(targetObj.stat,filterOrNil,targetObj.markerTargetPath,pollObjDone,toVec3(targetObj.targetPosition),(not filterOrNil)or multi)end
elseif oType=="MobDefeated"then
fightMobs(targetObj,pollObjDone,qid)elseif oType=="RealmAtLeast"then local rType=targetObj.realmType or "Physique"if not tryBreakthrough(rType)and not isInTrialOrBreakthrough()then local okPre,bPre=getBreakthroughInfoCached(2.0)local preEntry=okPre and bPre and bPre[rType]if preEntry and canEntryBreakthrough(preEntry)then
tryBreakthrough(rType)return
end local gEnv=getgenv and getgenv().__TocEnv
if gEnv and gEnv.autoUpgradePathsAndLaws then
pcall(gEnv.autoUpgradePathsAndLaws,false)end local statFull=preEntry and(tonumber(preEntry.percent)or 0)>=1 local gateBlocked=(rType=="Qi"and state._needLooseGate)or(rType=="Physique"and state._needUndyingGate)if statFull and gateBlocked then
pcall(autoUpgradeMeridians)local didGate=false
if gEnv and gEnv.grindPathAndLaw then local okG,resG=pcall(gEnv.grindPathAndLaw)didGate=okG and resG==true
end
if not didGate then
if state.autoMining and gEnv and gEnv.runAutoMining and os.clock()-(state.lastMiningCheck or 0)>=300 then
state.lastMiningCheck=os.clock()pcall(gEnv.runAutoMining,3,1)elseif state.autoForge and gEnv and gEnv.runForgeUpgradeCycle and(state._wearUrgent~=nil or os.clock()-(state.lastForgeCheck or 0)>=300)then
state.lastForgeCheck=os.clock()pcall(gEnv.runForgeUpgradeCycle)else
task.wait(0.8)end
end
return
end local lastBtCheck=0 local hintPos=toVec3(targetObj.trainAtPosition or((targetObj.trainAt or targetObj.trainArea)and targetObj.targetPosition))trainAtStation(string.lower(rType),nil,nil,function()if isInTrialOrBreakthrough()or pollObjDone()then return true end
if os.clock()-lastBtCheck<1.5 then return false end
lastBtCheck=os.clock()local ok,bInfo=getBreakthroughInfoCached(3.0)local entry=ok and bInfo and bInfo[rType]return canEntryBreakthrough(entry)end,hintPos,true)tryBreakthrough(rType)end
elseif oType=="NpcSpoken"then
talkToNpc(targetObj.npcName)elseif oType=="Deed"then
if targetObj.id=="GatherHerb"then
gatherHerbs(pollObjDone)else local inst=resolvePath(targetObj.markerTargetPath)local pos=toVec3(targetObj.targetPosition)if not pos and inst then
pos=inst:IsA("BasePart")and inst.Position or inst:GetPivot().Position
end
if pos then
state.statusText="Visiting "..tostring(targetObj.text)travelTo(pos+Vector3.new(0,2,0),pollObjDone)local pr=inst and inst:FindFirstChildWhichIsA("ProximityPrompt",true)if pr then triggerPrompt(pr)end
task.wait(1.2)else
state.statusText="Missing Deed target: "..tostring(targetObj.id)task.wait(1.2)end
end
elseif oType=="ConstellationChosen"then local ok,ss=safeInvoke(R.SevenStarsAltar,5.5,"state")local sData=ok and type(ss)=="table"and(ss.state or ss)if not(sData and(sData.canChoose or sData.chosen~=nil))then local lastCheck=0
trainAtStation("qi",nil,nil,function()if pollObjDone()then return true end
if os.clock()-lastCheck<2.5 then return false end
lastCheck=os.clock()local o2,s2=safeInvoke(R.SevenStarsAltar,5.5,"state")local d2=o2 and type(s2)=="table"and(s2.state or s2)return d2 and(d2.canChoose or d2.chosen~=nil)end)ok,ss=safeInvoke(R.SevenStarsAltar,5.5,"state")sData=ok and type(ss)=="table"and(ss.state or ss)end
if sData and sData.canChoose and sData.chosen==nil then local altar=resolvePath(targetObj.markerTargetPath)local pr=altar and altar:FindFirstChildWhichIsA("ProximityPrompt",true)if pr then triggerPrompt(pr)end local okCfg,sc=pcall(function()return require(ReplicatedStorage.Modules.StarConfig)end)
 local c1=okCfg and sc and sc.Constellations and sc.Constellations[1]local cid=(type(c1)=="table"and c1.id)or c1 or "AzureDragon"safeInvoke(R.SevenStarsAltar,5.5,"choose",cid)end
task.wait(1)elseif oType=="HeartDemonDefeated"then
if lp:GetAttribute("InHeartDemonArena")==nil and not isInTrialOrBreakthrough()then local okB,bInfo=getBreakthroughInfoCached(2.0)local qiEntry=okB and type(bInfo)=="table"and bInfo.Qi or nil local qiTarget=qiEntry and tonumber(qiEntry.cost)local qiCur=(qiEntry and tonumber(qiEntry.currentAmount))or(lp.Stats and lp.Stats:FindFirstChild("Qi")and tonumber(lp.Stats.Qi.Value)or 0)
 local isQiPlace=type(targetObj.markerTargetPath)=="string"and targetObj.markerTargetPath:find("QiAreas",1,true)~=nil local needQi=(qiTarget~=nil and qiCur<qiTarget)or(qiTarget==nil and(isQiPlace or tostring(targetObj.text or ""):lower():find("hold",1,true)~=nil))if needQi then local lastQiCheck,qiDone=os.clock(),false
trainAtStation("qi",nil,nil,function()if pollObjDone()or lp:GetAttribute("InHeartDemonArena")~=nil or isInTrialOrBreakthrough()then
return true
end
if os.clock()-lastQiCheck<1.5 then return qiDone end
lastQiCheck=os.clock()if qiTarget then local qNow=lp.Stats and lp.Stats:FindFirstChild("Qi")and tonumber(lp.Stats.Qi.Value)or 0
if qNow>=qiTarget then qiDone=true;return true end
end local ok2,bi2=getBreakthroughInfoCached(3.0)local qe2=ok2 and type(bi2)=="table"and bi2.Qi or nil
if qe2 and((qe2.cost and(qe2.currentAmount or 0)>=qe2.cost)or qe2.canAttemptTribulation==true)then
qiDone=true
return true
end
return false
end,toVec3(targetObj.targetPosition),true)if pollObjDone()or lp:GetAttribute("InHeartDemonArena")~=nil or isInTrialOrBreakthrough()then return end local okPost,bPost=getBreakthroughInfoCached(0)
 local qPost=okPost and type(bPost)=="table"and bPost.Qi or nil local curAfter=(qPost and tonumber(qPost.currentAmount))or(lp.Stats and lp.Stats:FindFirstChild("Qi")and tonumber(lp.Stats.Qi.Value)or 0)local costAfter=(qPost and tonumber(qPost.cost))or qiTarget
if not costAfter or curAfter<costAfter then
return
end local okQs,qsFresh=getQuestStateCached(true)local qFresh=okQs and qsFresh and getQuestById(qsFresh,qid)local oFresh=qFresh and qFresh.objectiveStates and qFresh.objectiveStates[targetIdx]if oFresh then targetObj=oFresh end
end
end
state.statusText="Facing Heart Demon..."local markerPath=(type(targetObj.markerTargetPath)=="string"and not targetObj.markerTargetPath:find("QiAreas",1,true))and targetObj.markerTargetPath or "World1.TribulationNPCs.MahayanaElder.Interaction"local inst=resolvePath(markerPath)or resolvePath("World1.TribulationNPCs.MahayanaElder.Interaction")local pos=(markerPath==targetObj.markerTargetPath and toVec3(targetObj.targetPosition))
or(inst and(inst:IsA("BasePart")and inst.Position or inst:GetPivot().Position))local tribId=(inst and inst:GetAttribute("TribulationId"))or "Mahayana"local dlgEv=R.ShowTribulationDialogue local dlgConn=dlgEv and dlgEv.OnClientEvent:Connect(function(payload)if type(payload)=="table"and type(payload.tribulationId)=="string"then
tribId=payload.tribulationId
end
end)if pos then
travelTo(pos+Vector3.new(0,2,0),pollObjDone)end local pr=inst and inst:FindFirstChildWhichIsA("ProximityPrompt",true)if pr then
triggerPrompt(pr)task.wait(0.35)end
if dlgConn then dlgConn:Disconnect()end local fhd=R.FaceHeartDemon
if fhd and lp:GetAttribute("InHeartDemonArena")==nil then local gEnvF=getgenv and getgenv().__TocEnv
if gEnvF and gEnvF.equipBestGearSet and gEnvF.pickSafeBossGearSet then
pcall(gEnvF.equipBestGearSet,gEnvF.pickSafeBossGearSet(0,2.5),false)end
pcall(autoEquipBestRelics,"DropLuck",false)pcall(function()fhd:FireServer(tribId)end)end local wt=os.clock()while state.running and state.autoQuest and not pollObjDone()and(lp:GetAttribute("InHeartDemonArena")~=nil or isInTrialOrBreakthrough()or os.clock()-wt<6)do
touchLoopBeat()task.wait(0.35)end
else
state.statusText="Unhandled objective: "..tostring(oType)task.wait(1.5)end
end
local SMITHY_DOOR_POS=Vector3.new(-1724.1,92.0,-577.2)
local SMITHY_EXIT_POS=Vector3.new(-1726.0,-158.0,-3987.6)
local SMITHY_PICK_POS=Vector3.new(-1740.6,-155.6,-4028.6)
local SMITHY_FURNACE_POS=Vector3.new(-1760.2,-159.9,-4013.4)
local SMITHY_ANVIL_POS=Vector3.new(-1753.4,-159.3,-4007.7)
local VEIN_ZONE_ANCHORS={Vector3.new(-24471,512,82),Vector3.new(-24541,518,971),Vector3.new(-24733,512,1114),Vector3.new(-23342,551,345),Vector3.new(-23841,600,3),Vector3.new(-25380,524,703),}
local function isInSmithyNow()local _,_,hrp=getChar()return hrp~=nil and hrp.Position.Z<-3000 and hrp.Position.X>-5000
end
local function findSmithyPrompt(kind)local buildings=workspace:FindFirstChild("Map")and workspace.Map:FindFirstChild("Buildings")if kind=="Enter"then
if buildings then
for _,d in ipairs(buildings:GetDescendants())do
if d.Name=="SmithyDoorPrompt"and d:IsA("ProximityPrompt")then
return d
end
end
end
return nil
end local sm=workspace:FindFirstChild("StudioOnly_Smithy")if not sm then return nil end
if kind=="Leave"then
for _,d in ipairs(sm:GetDescendants())do
if d.Name=="SmithyDoorPrompt"and d:IsA("ProximityPrompt")then return d end
end
elseif kind=="Pick"then
for _,d in ipairs(sm:GetDescendants())do
if d:IsA("ProximityPrompt")and d.Name=="BuyPick"then return d end
end
elseif kind=="Furnace"then local h=sm:FindFirstChild("Hearth")return h and h:FindFirstChild("ForgePrompt",true)elseif kind=="Anvil"then
 local st=sm:FindFirstChild("Station")return st and st:FindFirstChild("ForgePrompt",true)end
return nil
end
local function ensureSmithyState(wantInside)if lp:GetAttribute("InFallenRift")==true then return false end local _,_,hrp=getChar()if not hrp then return false end local currentlyInside=isInSmithyNow()if currentlyInside==wantInside then return true end
leaveStation()if wantInside then
if isInCaveNow()then
if not ensureCaveState(false)then return false end
end
state.statusText="Heading to Blacksmith Gan's Smithy..."if not travelTo(SMITHY_DOOR_POS+Vector3.new(0,1.5,4))then return false end local pr=findSmithyPrompt("Enter")if pr then
triggerPrompt(pr)end local wt=os.clock()while os.clock()-wt<5 and state.running and not isInSmithyNow()do
task.wait(0.1)end
return isInSmithyNow()else
state.statusText="Leaving Blacksmith Gan's Smithy..."travelTo(SMITHY_EXIT_POS+Vector3.new(0,1.5,0))local pr=findSmithyPrompt("Leave")if pr then
triggerPrompt(pr)end local wt=os.clock()while os.clock()-wt<5 and state.running and isInSmithyNow()do
task.wait(0.1)end
return not isInSmithyNow()end
end
local function unpackRemoteOk(invokeOk,...)if not invokeOk then return false,nil,nil,nil end local argc=select("#",...)
 local r1=select(1,...)local tbl1,tbl2,msg=nil,nil,nil
for i =1,argc do local v=select(i,...)if type(v)=="table"then
if tbl1==nil then tbl1=v elseif tbl2==nil then tbl2=v end
elseif type(v)=="string"and #v>0 and msg==nil then
msg=v
end
end local success=(r1==true)or(type(r1)=="table")return success,tbl1,msg,tbl2
end
local function isFullForgeSnap(t)return type(t)=="table"and(type(t.materials)=="table"or type(t.items)=="table"or type(t.masteries)=="table")end
local function pickForgeSnap(t1,t2)if isFullForgeSnap(t2)then return t2 end
if isFullForgeSnap(t1)then return t1 end
return nil
end
local function getUpdate1Snapshot(forceFetch)local now=os.clock()if not forceFetch and state._u1Snap and(now-state._u1Snap.at<8)then
return state._u1Snap
end
if(forceFetch or not isFullForgeSnap(state._forgeSnap))and R.ForgeRequest then local okF,t1,_,t2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"GetState"))local fullF=pickForgeSnap(t1,t2)if okF and fullF then state._forgeSnap=fullF end
end
if(forceFetch or not state._pathSnap)and R.PathRequest then local okA,artsT=unpackRemoteOk(safeInvoke(R.PathRequest,4.5,"GetArts"))local okE,evoT=unpackRemoteOk(safeInvoke(R.PathRequest,4.5,"GetEvolution"))state._pathSnap=state._pathSnap or{at=now}if okA and type(artsT)=="table"then state._pathSnap.arts=artsT end
if okE and type(evoT)=="table"then state._pathSnap.evo=evoT end
end local snap={at=now,fistLv=tonumber(lp:GetAttribute("PathLevel_Fist"))or 0,lawThunderLv=tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0,lawThunderComp=tonumber(lp:GetAttribute("LawComp_Thunder"))or 0,miningLv=1,forgingLv=1,relicsOwned=0,awakenDone=0,evoDone=0,soulStage=tonumber(lp:GetAttribute("SoulStage"))or 1,winterPetals=tonumber(lp:GetAttribute("WinterPetals"))or 0,
jade=(lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value))or tonumber(lp:GetAttribute("Jade"))or 0,gates=state._pathSnap and state._pathSnap.depth and state._pathSnap.depth.gates or nil,arts=state._pathSnap and state._pathSnap.arts or nil,evo=state._pathSnap and state._pathSnap.evo or nil,forge=state._forgeSnap,mining=state._miningSnap,}local relAttr=lp:GetAttribute("RelicsOwned")
if type(relAttr)=="string"and #relAttr>0 then local rCnt=0
for id in string.gmatch(relAttr,"[^,%s]+")do
if #id>0 then rCnt+=1 end
end
snap.relicsOwned=rCnt
else local rcMod=ReplicatedStorage:FindFirstChild("Modules")and ReplicatedStorage.Modules:FindFirstChild("RelicConfig")if rcMod then local okR,rc=pcall(require,rcMod)if okR and type(rc)=="table"and type(rc.ownedIds)=="function"then local okO,ids=pcall(rc.ownedIds,lp)if okO and type(ids)=="table"then snap.relicsOwned=#ids end
end
end
end
if type(snap.arts)=="table"then
for _,v in pairs(snap.arts)do
if type(v)=="table"and v.awakened then snap.awakenDone+=1 end
end
end
if type(snap.evo)=="table"and type(snap.evo.lines)=="table"then
for _,v in pairs(snap.evo.lines)do
if type(v)=="table"and v.evolved then snap.evoDone+=1 end
end
end
if type(snap.forge)=="table"and type(snap.forge.masteries)=="table"then
for _,m in ipairs(snap.forge.masteries)do
if m.id=="Forging"then snap.forgingLv=tonumber(m.level)or 1
elseif m.id=="Mining"then snap.miningLv=tonumber(m.level)or 1 end
end
end
state._u1Snap=snap
return snap
end
local function isGateCleared(gatesTbl,gateKey)if type(gatesTbl)~="table"or type(gatesTbl[gateKey])~="table"then return false end
for _,req in ipairs(gatesTbl[gateKey])do
if req.ok~=true then return false end
end
return true
end
local function autoUpgradePathsAndLaws(force)if not state.autoPathLaw or isInTrialOrBreakthrough()then return false end local now=os.clock()if not force and now-(state.lastPathCheck or 0)<12 then return false end
state.lastPathCheck=now
if not R.PathRequest then return false end local okD,depthTbl=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"GetDepth"))
 local okA,artsTbl=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"GetArts"))local okE,evoTbl=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"GetEvolution"))state._pathSnap={at=now,depth=(okD and type(depthTbl)=="table")and depthTbl or(state._pathSnap and state._pathSnap.depth),arts=(okA and type(artsTbl)=="table")and artsTbl or(state._pathSnap and state._pathSnap.arts),
evo=(okE and type(evoTbl)=="table")and evoTbl or(state._pathSnap and state._pathSnap.evo),}local dTbl=state._pathSnap.depth local qR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0 local pR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("PhysiqueRealm")and tonumber(lp.Stats.PhysiqueRealm.Value)or 0 local gates=dTbl and dTbl.gates
state._needLooseGate=(qR==10)and not isGateCleared(gates,"LooseImmortal")state._needUndyingGate=(pR==10)and not isGateCleared(gates,"UndyingBody")state._needLawThunder=(tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0)<3 and(qR>=10 or state.autoPathTurbo)local didAct=false local pMod=ReplicatedStorage:FindFirstChild("Paths")local pcReq=pMod and pMod:FindFirstChild("PathConfig")local okPC,PC=pcall(function()return pcReq and require(pcReq)end)
if okPC and type(PC)=="table"then
for _,pDef in ipairs(PC.Paths or{})do local pid=pDef.id local maxStage=tonumber(PC.MaxStage)or(PC.Stages and #PC.Stages)or 6
for _stepP =1,6 do local curStage=tonumber(lp:GetAttribute("PathStage_"..pid))or 0
if curStage>=maxStage then break end local insight=tonumber(lp:GetAttribute("PathInsight_"..pid))or 0 local wins=tonumber(lp:GetAttribute("PathWins_"..pid))or 0 local duels=tonumber(lp:GetAttribute("PathDuels_"..pid))or 0 local realm=tonumber(lp:GetAttribute("PathRealm"))or qR local nxtStg=PC.Stages and PC.Stages[curStage+1]or nil
if type(nxtStg)~="table"then break end local needIns=(PC.stageInsight and tonumber(PC.stageInsight(curStage+1)))or tonumber(nxtStg.insight)or 99999999 local needWins=tonumber(nxtStg.victories)or 0 local needDuels=tonumber(nxtStg.duels)or 0 local needRealm=tonumber(nxtStg.realm)or 0 local needBodyR=tonumber(nxtStg.bodyRealm)or 0
if insight>=needIns and wins>=needWins and duels>=needDuels and realm>=needRealm and pR>=needBodyR then local okB=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"Breakthrough",pid))if okB then
didAct=true
state.statusText=string.format("Path Stage %d: %s",curStage+1,tostring(pDef.name or pid))diagLog("PROG","PATH_UPGRADE",{target="Path:"..tostring(pid),fromLv=curStage,toLv=curStage+1,ok=true})task.wait(0.25)else
break
end
else
break
end
end
end
end
if type(state._pathSnap.arts)=="table"then
for sid,info in pairs(state._pathSnap.arts)do
if type(info)=="table"and info.owned then
if not info.awakened and(tonumber(info.level)or 0)>=50 and(tonumber(info.wins)or 0)>=100 then local okAw=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"Awaken",sid))if okAw then
didAct=true
state.statusText="Awakened Skill: "..tostring(sid)diagLog("PROG","PATH_UPGRADE",{target="Awaken:"..tostring(sid),ok=true})task.wait(0.25)end
elseif info.awakened and info.formOff==true then
safeInvoke(R.PathRequest,5.5,"SetForm",{skill=sid,on=true})end
end
end
end local eTbl=state._pathSnap.evo
if type(eTbl)=="table"and eTbl.active and type(eTbl.lines)=="table"then local ln=eTbl.lines[eTbl.active]if type(ln)=="table"and ln.owned and not ln.evolved
and(tonumber(ln.purity)or 0)>=60 and(tonumber(ln.hunts)or 0)>=150
and(tonumber(ln.essence)or 0)>=(tonumber(ln.cost)or 9999)then local okEv=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"Evolve",nil))if okEv then
didAct=true
state.statusText="Evolved Bloodline: "..tostring(eTbl.active)diagLog("PROG","PATH_UPGRADE",{target="Bloodline:"..tostring(eTbl.active),ok=true})task.wait(0.25)end
end
end
if didAct then
task.spawn(autoUpgradeMeridians)getUpdate1Snapshot(true)end
return didAct
end
local function findFastPathMobCluster()local _,myHum,myHrp=getChar()if not myHum or myHum.Health<=0 then return nil end local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")if not am then return nil end local statsF=lp:FindFirstChild("Stats")
 local qR=statsF and statsF:FindFirstChild("QiRealm")and tonumber(statsF.QiRealm.Value)or 0 local pR=statsF and statsF:FindFirstChild("PhysiqueRealm")and tonumber(statsF.PhysiqueRealm.Value)or 0 local myMaxR=math.max(qR,pR)if myMaxR>=10 then local ysPrio={WhiteImpermanence=-650,BlackImpermanence=-650,HorseFaceGaoler=-320,DrownedShade=-200,OxHeadGaoler=0,}return{
mobs={"WhiteImpermanence","BlackImpermanence","HorseFaceGaoler","DrownedShade","OxHeadGaoler"},inCave=true,pos=Vector3.new(-25480,526,680),name="Yellow Springs Realm-10 Pack",scoreFn=function(m,d,_ratio,_rank,dangerPenalty)local id=tostring(m:GetAttribute("MobId")or "")return d+dangerPenalty+(ysPrio[id]or 200)end,}end local myHp=myHum.MaxHealth
 local inCave=isInCaveNow()local bestScore,bestMob=-math.huge,nil
for _,m in ipairs(am:GetChildren())do
if m:GetAttribute("RootedInWard")~=true and m:GetAttribute("MobInvulnerable")~=true and m:GetAttribute("IsTrainingDummy")~=true then local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)local rk=tostring(m:GetAttribute("MobRank")or "Mob")local mobR=tonumber(m:GetAttribute("MobRealm")or m:GetAttribute("MobQiRealm")or m:GetAttribute("QiRealm")or m:GetAttribute("Realm"))or 0
if mh and mh.Health>0 and mp and rk~="SuperBoss"and mh.MaxHealth<=myHp*0.35 then local mc=isCavePos(mp)local d=myHrp and(mp-myHrp.Position).Magnitude or 9999 local gap=myMaxR-mobR local realmSc=(gap<=0 and 3000)or(gap==1 and 2200)or(gap==2 and 1200)or-3000 local rankSc=(rk=="Boss"and 180)or(rk=="MiniBoss"and 120)or(rk=="Elite"and 60)or 20 local sc=realmSc+rankSc+(mc==inCave and 200 or 0)-math.min(250,d*0.01)if sc>bestScore then
bestScore=sc
bestMob={mob=m:GetAttribute("MobId"),inCave=mc,pos=mp,name=m:GetAttribute("MobDisplayName")or m.Name}end
end
end
end
if bestMob then return bestMob end
return{mob=myMaxR>=9 and "DrownedShade"or "CorpsePuppet",inCave=true,pos=myMaxR>=9 and Vector3.new(-25380,524,703)or Vector3.new(-24560,520,915),name=myMaxR>=9 and "Drowned Shade"or "Corpse Puppet"}end
local function grindPathAndLaw()if isInTrialOrBreakthrough()then return false end
autoUpgradePathsAndLaws(state._needUndyingGate==nil)pcall(autoUpgradeMeridians)local qR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0 local pR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("PhysiqueRealm")and tonumber(lp.Stats.PhysiqueRealm.Value)or 0 local fistLv=tonumber(lp:GetAttribute("PathLevel_Fist"))or 0 local swordLv=tonumber(lp:GetAttribute("PathLevel_Sword"))or 0
 local daggerLv=tonumber(lp:GetAttribute("PathLevel_Dagger"))or 0 local spearLv=tonumber(lp:GetAttribute("PathLevel_Spear"))or 0 local saberLv=tonumber(lp:GetAttribute("PathLevel_Saber"))or 0 local lawLv=tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0 local wantGate=(state.autoPathLaw and((qR==10 and(lawLv<3 or fistLv<16 or state._needLooseGate))or(pR==10 and(fistLv<13 or state._needUndyingGate))))
 local wantTurbo=state.autoPathTurbo==true and(fistLv<20 or lawLv<9)if not(wantGate or wantTurbo)then return false end local needFistFirst=(qR==10 and(fistLv<16 or state._needLooseGate))or fistLv<13
 local targetPath,targetCap="Fist",16
if not needFistFirst and state._needUndyingGate then
state._wepCraftCd=state._wepCraftCd or{}local nowC=os.clock()local cands={}if swordLv<9 and lp:GetAttribute("WeaponKind")=="Sword"then cands[#cands+1]={p="Sword",cap=9}end
if daggerLv<8 then cands[#cands+1]={p="Dagger",cap=8}end
if spearLv<8 then cands[#cands+1]={p="Spear",cap=8}end
if saberLv<8 then cands[#cands+1]={p="Saber",cap=8}end
if swordLv<12 then cands[#cands+1]={p="Sword",cap=12}end
if swordLv<16 then cands[#cands+1]={p="Sword",cap=16}end
cands[#cands+1]={p="Fist",cap=20}local gEnv=getgenv and getgenv().__TocEnv local prepWep=gEnv and gEnv.ensurePathWeaponReady
for _,c in ipairs(cands)do
if c.p=="Fist"then
targetPath,targetCap=c.p,c.cap
break
elseif(state._wepCraftCd[c.p]or 0)<=nowC then local okW,resW=pcall(function()return prepWep and prepWep(c.p)end)if okW and resW==true then
targetPath,targetCap=c.p,c.cap
break
else
state._wepCraftCd[c.p]=os.clock()+75
if c.p=="Sword"then
targetPath,targetCap="Sword",c.cap
break
end
end
elseif c.p=="Sword"then
targetPath,targetCap="Sword",c.cap
break
end
end
end local cluster=findFastPathMobCluster()if not cluster or(not cluster.mob and not cluster.mobs)then return false end local gT0=os.clock()
 local lvG0=tonumber(lp:GetAttribute("PathLevel_"..targetPath))or 0 local lawG0=tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0 local deadline=os.clock()+180 local lastInlineUp=os.clock()local function fmtObj()local pLv=tonumber(lp:GetAttribute("PathLevel_"..targetPath))or 0 local pIn=tonumber(lp:GetAttribute("PathInsight_"..targetPath))or 0 local lLv=tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0
 local mp=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("MeridianPoints")and tonumber(lp.Stats.MeridianPoints.Value)or 0
return string.format("%s Lv.%d/%d (%d) | Law Lv.%d | MPts:%d",targetPath,pLv,targetCap,pIn,lLv,mp)end
state.questText=state._needUndyingGate and("Meridian Grind ("..targetPath.."+Law)")or "Path & Law Turbo Grind"state.objText=fmtObj()fightMobs({mob=cluster.mob,mobs=cluster.mobs,inCave=cluster.inCave,targetPosition=cluster.pos,scoreFn=cluster.scoreFn,pathFocus=targetPath,text="Grind: "..tostring(cluster.name),},function()local nowT=os.clock()if not state.running or not state.autoQuest or isInTrialOrBreakthrough()or nowT>=deadline then
return true
end local wantWepKind=(targetPath=="Saber"and "Greatsword")or(targetPath~="Fist"and targetPath)or nil
if wantWepKind~=nil and lp:GetAttribute("WeaponKind")~=wantWepKind then
if state._wearAlertSetAt==nil or os.clock()-state._wearAlertSetAt>5 then
state._wearAlertSetAt=os.clock()local fs=state._forgeSnap
if fs and type(fs.items)=="table"then
for _,it in ipairs(fs.items)do local ed=type(it)=="table"and it.edge
if type(it)=="table"and it.equipped and it.slot=="Weapon"and(it.broken or(type(ed)=="table"and(ed.row=="Shattered"or(tonumber(ed.left)or 1)<=0)))then
state._wearUrgent="Shattered"break
end
end
end
end
end
if state.autoMendWeapon and state._wearUrgent~=nil then return true end
if nowT-lastInlineUp>=15 then
lastInlineUp=nowT
pcall(autoUpgradePathsAndLaws,false)pcall(autoUpgradeMeridians)state.objText=fmtObj()if wantGate and not state._needLooseGate and not state._needUndyingGate then
return true
end local curLv=tonumber(lp:GetAttribute("PathLevel_"..targetPath))or 0
if targetPath~="Fist"and curLv>=targetCap then
return true
end
end
if state.autoBossHunt and hasReadyOpBossHunt(true,wantGate)then return true end
if state.autoChests and not wantGate and hasReadyMapChest(true,false,nil,true)then return true end
return false
end,nil)autoUpgradePathsAndLaws(true)pcall(autoUpgradeMeridians)diagLog("PROG","PATH_GRIND_END",{target=tostring(targetPath),fromLv=lvG0,toLv=tonumber(lp:GetAttribute("PathLevel_"..targetPath))or lvG0,lawFrom=lawG0,lawTo=tonumber(lp:GetAttribute("LawLevel_Thunder"))or lawG0,sec=math.floor((os.clock()-gT0)*10)/10,})return true
end
local function tryUseBossSummonTickets()if not state.autoBossTickets or not R.GetBossSummons or not R.RequestBossSummon or isInTrialOrBreakthrough()then
return false
end local now=os.clock()if now-(state.lastTicketCheck or 0)<18 then return false end
state.lastTicketCheck=now
if now<(state._ticketNoOwnedUntil or 0)then return false end local okS,res=safeInvoke(R.GetBossSummons,5.5)
 local list=(okS and type(res)=="table")and(res.summons or res)or nil
if type(list)~="table"then return false end
for _,entry in ipairs(list)do
if type(entry)=="table"and entry.down==true and entry.mobId and entry.key then local selected=state.bossFilter and state.bossFilter[entry.mobId]==true
if selected and(state.bossHuntCooldowns[entry.mobId]or 0)<=now then local okU,rU=safeInvoke(R.RequestBossSummon,5.5,"useTicket",entry.key)if okU and type(rU)=="table"and rU.ok then
state._bossSpawnDirty=true
state.statusText="Summoned Boss via Ticket: "..tostring(entry.name or entry.mobId)return true
elseif okU and type(rU)=="table"and not rU.ok then local msg=tostring(rU.message or ""):lower()if msg:find("ticket",1,true)or msg:find("none",1,true)then
state._ticketNoOwnedUntil=now+90
return false
end
end
end
end
end
return false
end
local function ensureBestPickaxe()if not R.MiningRequest then return nil end local okS,ms=unpackRemoteOk(safeInvoke(R.MiningRequest,5.5,"State"))if not okS or type(ms)~="table"then return nil end
state._miningSnap=ms local owned=type(ms.owned)=="table"and ms.owned or{}local stones=tonumber(ms.stones)or 0 local jade=tonumber(ms.jade)or 0 local wantId=nil
if(state.autoBuyJadePick or state.autoBiSForge)and not owned.JadeDragon and jade>=150 then
wantId="JadeDragon"elseif not owned.ColdIron and stones>=25000 then
wantId="ColdIron"elseif not owned.ColdIron and not owned.Miner and stones>=2500 then
wantId="Miner"end
if wantId then local bOk,bState=unpackRemoteOk(safeInvoke(R.MiningRequest,5.5,"Buy",wantId))if bOk then
if type(bState)=="table"then
state._miningSnap=bState
else local okS2,ms2=unpackRemoteOk(safeInvoke(R.MiningRequest,5.5,"State"))if okS2 and type(ms2)=="table"then state._miningSnap=ms2 end
end
state.statusText="Bought Pickaxe: "..wantId
else
if ensureSmithyState(true)then
travelTo(SMITHY_PICK_POS+Vector3.new(0,1.5,3))local bOk2,bState2=unpackRemoteOk(safeInvoke(R.MiningRequest,5.5,"Buy",wantId))if bOk2 then
if type(bState2)=="table"then
state._miningSnap=bState2
else local okS2,ms2=unpackRemoteOk(safeInvoke(R.MiningRequest,5.5,"State"))if okS2 and type(ms2)=="table"then state._miningSnap=ms2 end
end
state.statusText="Bought Pickaxe: "..wantId
end
ensureSmithyState(false)end
end
end
return state._miningSnap
end
local function runAutoMining(maxVeins,wantMinTier,allowWhenPaused,wantMaxTier)if isInTrialOrBreakthrough()or not R.MiningRequest then return false end
if allowWhenPaused then state._manualU1Task=true end local function finishMine(res)if allowWhenPaused then state._manualU1Task=nil end
return res
end local mSt=ensureBestPickaxe()if not mSt or(not mSt.pick and not(mSt.owned and(mSt.owned.Miner or mSt.owned.ColdIron or mSt.owned.JadeDragon)))then
return finishMine(false)end local minTier=tonumber(wantMinTier)or 1
 local maxTier=tonumber(wantMaxTier)local coalOnlyR11=false
if not allowWhenPaused and not state.miningOnlyMode then local qRM=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0
if qRM>=11 then
coalOnlyR11=true local fSnapM=state._forgeSnap or refreshForgeSnap()local coalM=tonumber(fSnapM and fSnapM.materials and fSnapM.materials.SpiritCoal)or 0
if coalM>=80 then
return finishMine(false)end
end
end local mcMod=ReplicatedStorage:FindFirstChild("Mining")and ReplicatedStorage.Mining:FindFirstChild("MiningConfig")local okMC,MC=pcall(function()return mcMod and require(mcMod)end)
 local strikeCfg=okMC and type(MC)=="table"and MC.Strike or{Close={1.15,1.05,0.96,0.88,0.8},Between=1,Lead=0.9,Count=5}if not isInCaveNow()then
if not ensureCaveState(true)then return finishMine(false)end
end local veinsFolder=workspace:FindFirstChild("StudioOnly_MiningVeins")if not veinsFolder or #veinsFolder:GetChildren()<(state.miningOnlyMode and 8 or 3)then
for _,anc in ipairs(VEIN_ZONE_ANCHORS)do
safeRequestStreamAround(anc,0.35)end
task.wait(0.2)veinsFolder=workspace:FindFirstChild("StudioOnly_MiningVeins")end
if not veinsFolder then return finishMine(false)end local minedAny,countDone,capVeins=false,0,math.max(1,tonumber(maxVeins)or 3)while state.running and(allowWhenPaused or state.autoQuest)and countDone<capVeins and not isInTrialOrBreakthrough()do
if state.miningOnlyMode and state.autoGhostMarket and workspace:GetAttribute("GhostMarketOpen")==true and not state._gmNightCleared then
break
end
touchLoopBeat()local _,_,hrp=getChar()if not hrp then break end local bestV,bestScore=nil,-math.huge
for _,v in ipairs(veinsFolder:GetChildren())do local left=tonumber(v:GetAttribute("Left"))or 5 local tier=tonumber(v:GetAttribute("Tier"))or 1 local pr=v:FindFirstChildWhichIsA("ProximityPrompt",true)if left>0 and pr and pr.Enabled and tier>=minTier and(not maxTier or tier<=maxTier)then local vp=v:IsA("BasePart")and v.Position or v:GetPivot().Position
if isCavePos(vp)then local d=(vp-hrp.Position).Magnitude local sc=coalOnlyR11 and(-d)or(tier*500-d)if sc>bestScore then
bestScore=sc
bestV={model=v,prompt=pr,pos=vp,tier=tier,ore=v:GetAttribute("Ore")or v.Name}end
end
end
end
if not bestV then break end
if isYellowSpringsPos(bestV.pos)~=isYellowSpringsPos(hrp.Position)then
if not ensureYellowSpringsState(isYellowSpringsPos(bestV.pos),function()return not state.running or(not allowWhenPaused and not state.autoQuest)end)then
break
end
end
state.statusText=string.format("Mining [T%d] %s...",bestV.tier,tostring(bestV.ore))if not travelTo(bestV.pos+Vector3.new(0,1.5,-2.5),function()return state.miningOnlyMode and state.autoGhostMarket and workspace:GetAttribute("GhostMarketOpen")==true and not state._gmNightCleared
end)then break end
state._mineSession=nil
triggerPrompt(bestV.prompt)local wtS=os.clock()while os.clock()-wtS<3.5 and not state._mineSession and state.running do
task.wait(0.05)end local ms=state._mineSession
if ms and ms.session then local tIdx=ms.tier or bestV.tier local closeDt=(strikeCfg.Close and strikeCfg.Close[tIdx])or 0.96 local swingTotal=tonumber(strikeCfg.Count)or 5
for sIdx =(ms.index or 1),swingTotal do
if not state.running or ms.ended then break end
touchLoopBeat()local waitBase=(sIdx==(ms.index or 1))and(ms.lead or strikeCfg.Lead or 0.9)or(strikeCfg.Between or 1.0)local targetTime=waitBase+closeDt local tWait=os.clock()while os.clock()-tWait<targetTime and not ms.ended and state.running do
task.wait(0.02)end
if ms.ended then break end local okSt=pcall(function()return R.MiningRequest:InvokeServer("Strike",ms.session,sIdx,closeDt)end)if not okSt then break end
end
countDone+=1
minedAny=true
state.lastMiningCheck=os.clock()state._actionBusyUntil=math.max(state._actionBusyUntil or 0,os.clock()+0.75)else
break
end
end
return finishMine(minedAny)end
local function refreshForgeSnap()if not R.ForgeRequest then return nil end local nowF=os.clock()if(state._forgeBackoffUntil or 0)>nowF then return state._forgeSnap end local okCall,r1,r2,r3,r4=safeInvoke(R.ForgeRequest,5.5,"GetState")if not okCall then
state._forgeBackoffUntil=os.clock()+15
return state._forgeSnap
end local okF,t1,_,t2=unpackRemoteOk(okCall,r1,r2,r3,r4)local fullF=pickForgeSnap(t1,t2)if okF and fullF then
state._forgeSnap=fullF
return fullF
end
return state._forgeSnap
end
local function checkAndMendGear()if not state.autoMendWeapon or not R.ForgeRequest or isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true then return false end local nowM=os.clock()if not state._wearUrgent and nowM-(state._lastMendCheckAt or 0)<35 then return false end
state._lastMendCheckAt=nowM local snap=refreshForgeSnap()local mendList={}if snap and type(snap.items)=="table"then
for _,it in ipairs(snap.items)do
if type(it)=="table"and(it.equipped or it.slot=="Weapon")then local ed=type(it.edge)=="table"and it.edge or nil
if it.broken then
table.insert(mendList,{uid=it.uid,mode="Repair",name=it.name or it.kind})elseif ed~=nil then local maxD=tonumber(ed.max)or 0 local curD=tonumber(ed.left)or maxD local frac=tonumber(ed.ratio)or(maxD>0 and(curD/maxD))or 1 local edgeRow=tostring(ed.row or "")if edgeRow=="Shattered"or(maxD>0 and curD<=0)or(it.equipped and frac<0.55)or(not it.equipped and frac<0.35)then
table.insert(mendList,{uid=it.uid,mode="Mend",name=it.name or it.kind})end
end
end
end
end
if #mendList==0 and not state._wearUrgent then return false end
if #mendList==0 then
state._wearUrgent=nil
return false
end
if not ensureSmithyState(true)then return false end
travelTo(SMITHY_ANVIL_POS+Vector3.new(0,1.5,2.5))for _anv =1,2 do local aChk=refreshForgeSnap()if aChk and aChk.atAnvil==true then break end local ap=findSmithyPrompt("Anvil")if ap then triggerPrompt(ap);task.wait(0.35)end
end
for _,req in ipairs(mendList)do
state.statusText=string.format("%sing %s...",req.mode,tostring(req.name))local okM=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,req.mode,req.uid))if not okM and req.mode=="Mend"then
safeInvoke(R.ForgeRequest,5.5,"Repair",req.uid)end
task.wait(0.25)end
state._wearUrgent=nil
refreshForgeSnap()ensureSmithyState(false)return #mendList>0
end
local RUNE_BY_PRESET_SLOT={Balanced={Weapon="QiGain",Helm="Damage",Body="PhysiqueGain",Bracers="ManualExp",Boots="Health"},Cultivation={Weapon="QiGain",Helm="PhysiqueGain",Body="ManualExp",Bracers="QiGain",Boots="PhysiqueGain"},Combat={Weapon="Health",Helm="Damage",Body="Guard",Bracers="Guard",Boots="Damage"},}
local function playForgeWorkSession(workTbl)if type(workTbl)~="table"or not workTbl.session or not R.ForgeRequest then return false end local fcMod=ReplicatedStorage:FindFirstChild("Forging")and ReplicatedStorage.Forging:FindFirstChild("ForgeConfig")
 local okFC,FC=pcall(function()return fcMod and require(fcMod)end)
 local W=okFC and type(FC)=="table"and FC.Work or nil local sid=workTbl.session local band=workTbl.band or{0.62,0.84}local midBand=0.5*(band[1]+band[2])local burn=tonumber(workTbl.burn)or(W and W.Heat and W.Heat.Burn)or 0.93 local needHeat=tonumber(workTbl.need)or(W and W.Heat and W.Heat.Need)or 1.4 local rise=(W and W.Heat and W.Heat.Rise)or 0.42 local fall=(W and W.Heat and W.Heat.Fall)or 0.2
 local heat=tonumber(workTbl.start)or(W and W.Heat and W.Heat.Start)or 0.12 local inBand,pumpOn,t0,lastT=0,true,os.clock(),os.clock()local trace={heatTries=0,hits=0}local function sendPump(onOff)task.spawn(function()local okP,_,pData=pcall(function()return R.ForgeRequest:InvokeServer("Pump",sid,onOff)end)if okP and type(pData)=="table"and tonumber(pData.heat)then
heat=heat+(pData.heat-heat)*0.6
end
end)end
sendPump(true)local okH,hData=false,nil
for hTry =1,5 do
trace.heatTries=hTry
while state.running and inBand<needHeat+0.08 and(os.clock()-t0)<14 do
task.wait(0.03)local nowT=os.clock()local dt=math.clamp(nowT-lastT,0.005,0.25)lastT=nowT
if okFC and FC and type(FC.heatStep)=="function"then local nH,dB=FC.heatStep(heat,pumpOn,dt,band[1],band[2],burn)heat=nH
inBand=math.max(0,inBand+dB)else
heat=math.clamp(heat+(pumpOn and rise or-fall)*dt,0,1)if heat>=band[1]and heat<=band[2]then inBand+=dt end
end local wantPump=heat<midBand
if wantPump~=pumpOn then
pumpOn=wantPump
sendPump(pumpOn)end
end
if pumpOn then pumpOn=false;sendPump(false)end
okH,hData=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Heated",sid))if okH then break end
if type(hData)=="table"and tonumber(hData.inBand)then
inBand=math.min(inBand,tonumber(hData.inBand))else
inBand=math.max(0,inBand-0.35)end
if type(hData)=="table"and tonumber(hData.heat)then
heat=tonumber(hData.heat)end
pumpOn=heat<midBand
sendPump(pumpOn)lastT=os.clock()end
trace.okH=okH
if not okH then
pcall(function()R.ForgeRequest:InvokeServer("WorkAbandon")end)getgenv().__LastForgeTrace=trace
return false
end
task.wait((W and W.Shape and W.Shape.Beat)or 0.65)local steps=(type(hData)=="table"and hData.steps)or workTbl.steps or{}local finalHitData=hData
for i,stp in ipairs(steps)do
if not state.running then break end
touchLoopBeat()local lead=(i==1)and((W and W.Shape and W.Shape.Lead)or 1.5)or((W and W.Shape and W.Shape.Between)or 0.4)local closeDt=tonumber(stp.close)or 0.96
task.wait(lead+closeDt)local okHit,hitTbl=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Hit",sid,i,closeDt))if okHit then trace.hits+=1 end
if okHit and type(hitTbl)=="table"then finalHitData=hitTbl end
end local honeSpec=(type(finalHitData)=="table"and finalHitData.hone)or workTbl.hone
if type(honeSpec)=="table"then local leadH=tonumber(honeSpec.lead)or(W and W.Hone and W.Hone.Lead)or 1.8 local durH=tonumber(honeSpec.duration)or(W and W.Hone and W.Hone.Duration)or 6 local hRise=(W and W.Hone and W.Hone.Rise)or 0.7 local hFall=(W and W.Hone and W.Hone.Fall)or 0.55 local needle=tonumber(honeSpec.start)or(W and W.Hone and W.Hone.Start)or 0.15 local hOn=true
task.wait(leadH)local hs=os.clock()task.spawn(function()pcall(function()R.ForgeRequest:InvokeServer("Hone",sid,true)end)end)while state.running and os.clock()-hs<durH do local el=os.clock()-hs local ctr=(okFC and FC and type(FC.honeCenter)=="function")and FC.honeCenter(honeSpec.spec,math.clamp(el,0,durH))or 0.5 local wantH=needle<ctr
if wantH~=hOn then
hOn=wantH local curH=hOn
task.spawn(function()pcall(function()R.ForgeRequest:InvokeServer("Hone",sid,curH)end)end)end
needle=math.clamp(needle+(hOn and hRise or-hFall)*0.05,0,1)task.wait(0.05)end local okHd,hDone=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"HoneDone",sid))trace.okHd=okHd
if type(hDone)=="table"then finalHitData=hDone end
end local qSpec=(type(finalHitData)=="table"and finalHitData.quench)or workTbl.quench
if type(qSpec)=="table"and type(qSpec.band)=="table"then local qMid=0.5*(qSpec.band[1]+qSpec.band[2])local qDt=((tonumber(qSpec.start)or 0.82)-qMid)/math.max(0.05,tonumber(qSpec.rate)or 0.16)local qLead=tonumber(qSpec.lead)or(W and W.Quench and W.Quench.Lead)or 0.9
task.wait(qLead+math.max(0.1,qDt))local qOk,qT1,_,qT2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Quench",sid,qDt))trace.qOk=qOk
getgenv().__LastForgeTrace=trace local qFull=pickForgeSnap(qT1,qT2)if qOk and qFull then state._forgeSnap=qFull end
return qOk
end
getgenv().__LastForgeTrace=trace
return okH
end
local BIS_SET_ORDER={"Fortune","Combat","Soul","Qi","Body"}
local BIS_CORE_SETS={Fortune=true,Combat=true,Soul=true}
local BIS_SLOTS={"Helm","Body","Bracers","Boots","Weapon"}
local BIS_REFINE_SLOTS_COMBAT={"Weapon","Helm","Body","Boots","Bracers"}
local QUALITY_RANK={Crude=1,Common=2,Fine=3,Superior=4,Flawless=5}
local function getQualityRank(q)return tonumber(q)or QUALITY_RANK[tostring(q or "")]or 1
end
local BIS_GEAR_SETS={Combat={Helm="Damage",Body="Guard",Bracers="Guard",Boots="Damage",Weapon="Health",minGrade=1},Fortune={Helm="Fortune",Body="Fortune",Bracers="Fortune",Boots="Fortune",Weapon="Fortune",minGrade=1},Soul={Helm="SoulEssence",Body="SoulEssence",Bracers="SoulEssence",Boots="SoulEssence",Weapon="SoulEssence",minGrade=6},Qi={Helm="ManualExp",Body="QiGain",Bracers="QiGain",Boots="QiGain",Weapon="QiGain",minGrade=1},
Body={Helm="PhysiqueGain",Body="Health",Bracers="PhysiqueGain",Boots="PhysiqueGain",Weapon="PhysiqueGain",minGrade=1},}
local BIS_SUBSTAT_EQUIV_MIN={Fortune=0.215,QiGain=0.089,PhysiqueGain=0.089,ManualExp=0.125,Health=0.105,Guard=0.085,Damage=0.095,}
local function hasSatisfiedBiSSlot(items,setKey,slotName,targetGradeIdx,gradeMap,minQual)local setDef=BIS_GEAR_SETS[setKey]if not setDef or type(items)~="table"then return false,nil,nil end local wantRune=setDef[slotName]if not wantRune then return false,nil,nil end
minQual=tonumber(minQual)or 5 local wantWepKind=(setKey=="Combat"and slotName=="Weapon")and(state.combatWeaponKind or "Sword")or nil local subMin=(wantRune~="SoulEssence")and BIS_SUBSTAT_EQUIV_MIN[wantRune]or nil
if wantRune=="Health"and slotName=="Body"then subMin=0.24 end local exactBest,subBest,subBestVal=nil,nil,-1
for _,it in ipairs(items)do
if type(it)=="table"and not it.broken and it.slot==slotName then local gNum=gradeMap[it.grade]or tonumber(it.grade)or 0 local qNum=getQualityRank(it.quality)if gNum>=targetGradeIdx and qNum>=minQual and(not wantWepKind or it.kind==wantWepKind)then
if it.rune==wantRune then
if not exactBest or(tonumber(it.refine)or 0)>(tonumber(exactBest.refine)or 0)then
exactBest=it
end
elseif subMin and type(it.stats)=="table"then local sv=tonumber(it.stats[wantRune])or 0
if sv>=subMin and sv>subBestVal then
subBestVal=sv
subBest=it
end
end
end
end
end
if exactBest then return true,exactBest,"exact"end
if subBest then return true,subBest,"substat"end
return false,nil,nil
end
local function getForgeGradeMap(FC)local map={}if type(FC)=="table"and type(FC.Grades)=="table"then
for _,g in ipairs(FC.Grades)do map[g.id] =g.index end
else
map={Mortal=1,Spirit=2,Earth=3,Heaven=4,Immortal=5,Chaos=6}end
return map
end
local function scoreItemForSet(it,setKey,gradeMap)if type(it)~="table"or not it.slot then return-1 end local setDef=BIS_GEAR_SETS[setKey]if not setDef then return-1 end local wantRune=setDef[it.slot]if not wantRune then return-1 end local g=gradeMap[it.grade]or tonumber(it.grade)or 0
 local q=getQualityRank(it.quality)local runeMatch=(it.rune==wantRune)and 1 or 0 local ref=tonumber(it.refine)or 0 local statVal=(type(it.stats)=="table"and tonumber(it.stats[wantRune]))or 0 local wepPref=0
if it.slot=="Weapon"then local wantKind=(setKey=="Combat")and(state.combatWeaponKind or "Sword")or "Dagger"if it.kind==wantKind then wepPref=40 end
end
if setKey=="Fortune"or setKey=="Qi"or setKey=="Body"or setKey=="Soul"then
return math.floor(statVal*1000000)+runeMatch*5000+g*5000+q*800+ref*100+wepPref
end
return g*100000+runeMatch*25000+q*4000+ref*300+statVal*100+wepPref
end
local function getBiSProgressSummary(snap)local s=snap or state._forgeSnap local gradeMap=getForgeGradeMap(nil)local items=(s and s.items)or{}local out={}for _,setKey in ipairs(BIS_SET_ORDER)do local done,flawless6=0,0
for _,slotName in ipairs(BIS_SLOTS)do
if hasSatisfiedBiSSlot(items,setKey,slotName,6,gradeMap,1)then
done+=1
end
if hasSatisfiedBiSSlot(items,setKey,slotName,6,gradeMap,5)then
flawless6+=1
end
end
out[setKey]={chaos=done,flawless=flawless6}end
return out
end
local function pickSafeBossGearSet(bossMaxHp,minSafeRatio)if state.autoFortuneBossGear==false or state.autoSwapGearSet==false then return "Combat"end local _,myHum=getChar()
 local myHp=myHum and myHum.MaxHealth or 0 local bHp=tonumber(bossMaxHp)or 0 local ratio=tonumber(minSafeRatio)or 2.5
if bHp>0 and myHp>0 and myHp<bHp*ratio then return "Combat"end local snap=state._forgeSnap or refreshForgeSnap()if type(snap)=="table"and type(snap.items)=="table"then
for _,it in ipairs(snap.items)do
if type(it)=="table"and not it.broken then local fv=(type(it.stats)=="table"and tonumber(it.stats.Fortune))or 0
if it.rune=="Fortune"or fv>0.05 then return "Fortune"end
end
end
end
return "Combat"end
E.BIS_CORE_SETS,E.BIS_GEAR_SETS,E.BIS_REFINE_SLOTS_COMBAT,E.BIS_SET_ORDER,E.BIS_SLOTS,E.RUNE_BY_PRESET_SLOT,E.SMITHY_ANVIL_POS,E.SMITHY_FURNACE_POS=BIS_CORE_SETS,BIS_GEAR_SETS,BIS_REFINE_SLOTS_COMBAT,BIS_SET_ORDER,BIS_SLOTS,RUNE_BY_PRESET_SLOT,SMITHY_ANVIL_POS,SMITHY_FURNACE_POS
E.autoUpgradePathsAndLaws,E.checkAndMendGear,E.ensureBestPickaxe,E.ensureBossFilterDefaults,E.ensureSmithyState,E.findSmithyPrompt,E.getBiSProgressSummary,E.getForgeGradeMap=autoUpgradePathsAndLaws,checkAndMendGear,ensureBestPickaxe,ensureBossFilterDefaults,ensureSmithyState,findSmithyPrompt,getBiSProgressSummary,getForgeGradeMap
E.getQualityRank,E.getQuestById,E.getUpdate1Snapshot,E.grindPathAndLaw,E.hasSatisfiedBiSSlot,E.isInSmithyNow,E.loadUserSettings,E.pickForgeSnap=getQualityRank,getQuestById,getUpdate1Snapshot,grindPathAndLaw,hasSatisfiedBiSSlot,isInSmithyNow,loadUserSettings,pickForgeSnap
E.pickSafeBossGearSet,E.playForgeWorkSession,E.processQuest,E.refreshForgeSnap,E.runAutoMining,E.runBeastAwakeningTrial,E.saveUserSettings,E.scoreItemForSet=pickSafeBossGearSet,playForgeWorkSession,processQuest,refreshForgeSnap,runAutoMining,runBeastAwakeningTrial,saveUserSettings,scoreItemForSet
E.tryUseBossSummonTickets,E.unpackRemoteOk=tryUseBossSummonTickets,unpackRemoteOk

end)()
-- ===== part 11: toc_part11.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local BIS_CORE_SETS,BIS_GEAR_SETS,BIS_REFINE_SLOTS_COMBAT,BIS_SET_ORDER,BIS_SLOTS,R,RUNE_BY_PRESET_SLOT,SMITHY_ANVIL_POS,SMITHY_FURNACE_POS,checkAndMendGear=E.BIS_CORE_SETS,E.BIS_GEAR_SETS,E.BIS_REFINE_SLOTS_COMBAT,E.BIS_SET_ORDER,E.BIS_SLOTS,E.R,E.RUNE_BY_PRESET_SLOT,E.SMITHY_ANVIL_POS,E.SMITHY_FURNACE_POS,E.checkAndMendGear
local ensureBestPickaxe,ensureCaveState,ensureSmithyState,fightMobs,findSmithyPrompt,getChar,getForgeGradeMap,getMobPos,getQualityRank,getUpdate1Snapshot=E.ensureBestPickaxe,E.ensureCaveState,E.ensureSmithyState,E.fightMobs,E.findSmithyPrompt,E.getChar,E.getForgeGradeMap,E.getMobPos,E.getQualityRank,E.getUpdate1Snapshot
local hasSatisfiedBiSSlot,isActivelyTraining,isCavePos,isInCaveNow,isInTrialOrBreakthrough,lp,pickForgeSnap,playForgeWorkSession,refreshForgeSnap,runAutoMining=E.hasSatisfiedBiSSlot,E.isActivelyTraining,E.isCavePos,E.isInCaveNow,E.isInTrialOrBreakthrough,E.lp,E.pickForgeSnap,E.playForgeWorkSession,E.refreshForgeSnap,E.runAutoMining
local safeInvoke,safeRequestStreamAround,scoreItemForSet,state,touchLoopBeat,travelTo,triggerPrompt,unpackRemoteOk=E.safeInvoke,E.safeRequestStreamAround,E.scoreItemForSet,E.state,E.touchLoopBeat,E.travelTo,E.triggerPrompt,E.unpackRemoteOk
local function equipBestGearSet(setKey,force)if lp:GetAttribute("SoulProjected")==true then return false end
if(not force and not state.autoSwapGearSet)or not R.ForgeRequest or isInTrialOrBreakthrough()then return false end local setDef=BIS_GEAR_SETS[setKey]if not setDef then return false end local now=os.clock()if not force and state._activeGearSet==setKey and(now-(state._lastGearSwapAt or 0))<12 then
return false
end local snap=state._forgeSnap
if not snap or(now-(state._forgeSnapAt or 0))>25 then
snap=refreshForgeSnap()state._forgeSnapAt=now
end
if not snap or type(snap.items)~="table"or #snap.items==0 then return false end local gradeMap=getForgeGradeMap(nil)
 local changed=false
for _,slotName in ipairs(BIS_SLOTS)do
if slotName=="Weapon"and state._pathWeaponLock then
else local bestIt,bestSc=nil,-1
for _,it in ipairs(snap.items)do
if type(it)=="table"and it.slot==slotName and not it.broken then local sc=scoreItemForSet(it,setKey,gradeMap)if sc>bestSc then bestSc=sc;bestIt=it end
end
end
if bestIt and bestIt.uid and not bestIt.equipped then
if unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Equip",bestIt.uid))then
changed=true
end
end
end
end
state._activeGearSet=setKey
state._lastGearSwapAt=os.clock()if changed then
refreshForgeSnap()state._forgeSnapAt=os.clock()end
return changed
end
local function buildProtectedGearSet(items,gradeMap)local protected={}local bestByKind={}for _,it in ipairs(items or{})do
if type(it)=="table"and it.uid then local g=gradeMap[it.grade]or tonumber(it.grade)or 0 local q=getQualityRank(it.quality)if it.equipped then protected[it.uid]=true end
if g>=6 and(tonumber(it.refine)or 0)>=4 then protected[it.uid]=true end
if it.slot=="Weapon"and it.kind then local sc=g*1000+q*100+(tonumber(it.refine)or 0)*10
if not bestByKind[it.kind]or sc>bestByKind[it.kind].sc then
bestByKind[it.kind]={uid=it.uid,sc=sc}end
end
end
end
for _,info in pairs(bestByKind)do protected[info.uid] =true end
for _,setKey in ipairs(BIS_SET_ORDER)do
for _,slotName in ipairs(BIS_SLOTS)do local bestUid,bestSc=nil,-1
for _,it in ipairs(items or{})do
if type(it)=="table"and it.uid and it.slot==slotName then local sc=scoreItemForSet(it,setKey,gradeMap)if sc>bestSc then bestSc=sc;bestUid=it.uid end
end
end
if bestUid then protected[bestUid]=true end local satOk,satIt=hasSatisfiedBiSSlot(items,setKey,slotName,6,gradeMap,5)if satOk and satIt and satIt.uid then protected[satIt.uid]=true end
end
end
return protected
end
local function salvageRedundantGear(snap,gradeMap)if not state.autoSalvageTrash or not snap or snap.atAnvil~=true or type(snap.items)~="table"then return 0 end local protected=buildProtectedGearSet(snap.items,gradeMap)
 local salvaged=0 local bagCount=#snap.items
for _,it in ipairs(snap.items)do
if not state.running then break end
if type(it)=="table"and it.uid and not protected[it.uid]then local g=gradeMap[it.grade]or tonumber(it.grade)or 0 local q=getQualityRank(it.quality)if q<5 or bagCount>=32 or g<6 then local okS=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Salvage",it.uid))if okS then
salvaged+=1
bagCount-=1
task.wait(0.18)end
end
end
end
return salvaged
end
local function isSetAlreadyAtCap(setKey,slotName,bestMap)local tot={}for _,it in pairs(bestMap)do
if type(it)=="table"and type(it.stats)=="table"then
for k,v in pairs(it.stats)do tot[k] =(tot[k]or 0)+(tonumber(v)or 0)end
end
end
if setKey=="Fortune"then return(tot.Fortune or 0)>=2.60 end
if setKey=="Soul"then return(tot.SoulEssence or 0)>=1.00 end
if setKey=="Qi"then
if slotName=="Helm"then return(tot.QiGain or 0)>=1.00 and(tot.ManualExp or 0)>=0.50 end
return(tot.QiGain or 0)>=1.00
end
if setKey=="Body"then return(tot.PhysiqueGain or 0)>=1.00 end
if setKey=="Combat"then
return(tot.Damage or 0)>=1.20 and(tot.Health or 0)>=1.20 and(tot.Guard or 0)>=0.35
end
return false
end
local function isItemRelevantForSet(it,setKey)if type(it)~="table"then return false end local setDef=BIS_GEAR_SETS[setKey]
 local wantR=setDef and setDef[it.slot]if not wantR then return false end
if setKey=="Combat"then return true end
if it.rune==wantR then return true end
if wantR=="SoulEssence"then return false end
return type(it.stats)=="table"and(tonumber(it.stats[wantR])or 0)>0
end
local function refineBiSItem(it,hasJadePick,gradeMap,mats,targetCap,minJadeForBless)if type(it)~="table"or not it.uid or not R.ForgeRequest then return false end local g=gradeMap[it.grade]or tonumber(it.grade)or 0
 local q=getQualityRank(it.quality)local curRef=tonumber(it.refine)or 0 local isChaosFlawless=(g>=6 and q>=5)local targetRef=tonumber(targetCap)or(isChaosFlawless and 10 or((tonumber(mats.TemperingStone)or 0)>=20 and 6 or 3))if state.autoJadeRefine~=true then targetRef=math.min(targetRef,6)end local jadeFloor=tonumber(minJadeForBless)or 12
if curRef>=targetRef then return false end local didRefine=false
 local fcModR=ReplicatedStorage:FindFirstChild("Forging")and ReplicatedStorage.Forging:FindFirstChild("ForgeConfig")local okFCR,FCR=pcall(function()return fcModR and require(fcModR)end)
 local gradeDefR=(okFCR and type(FCR)=="table"and FCR.Grades)and FCR.Grades[g]or nil
for _ =1,10 do
if not state.running or curRef>=targetRef then break end local jade=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value)or 0 local refStones=tonumber(mats.RefinedTemperingStone)or 0 local tempStones=tonumber(mats.TemperingStone)or 0 local needIng,needSt=1,(curRef>=6 and 3 or(curRef>=3 and 2 or 1))if okFCR and type(FCR)=="table"and type(FCR.refineCost)=="function"then
 local okC,cIng,cSt=pcall(FCR.refineCost,curRef,g)if okC and tonumber(cSt)then needIng=tonumber(cIng)or needIng;needSt=tonumber(cSt)end
end
if tempStones<needSt then break end
if gradeDefR and gradeDefR.ingot and(tonumber(mats[gradeDefR.ingot])or 0)<needIng then break end local blessOn=false local stoneArg=nil
if curRef>=3 and curRef<7 and refStones>0 then
stoneArg="Refined"end
if curRef>=6 then
if state.autoJadeRefine~=true or not isChaosFlawless or not hasJadePick or jade<jadeFloor then
break
end
blessOn=true
end local refBefore=curRef local jadeBefore=jade local okR,r1,_,r2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Refine",it.uid,blessOn,stoneArg))local gDF=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if not okR then local gSafe=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSafeStr local errReason=gSafe and gSafe(r1,48)or((type(r1)=="table"and(r1.message or r1.reason or r1.error or r1.outcome or r1.result))or(type(r1)=="string"and r1)or "failed")if type(errReason)~="string"then errReason="failed"end
if gDF then pcall(gDF,"FORGE","FORGE_REFINE",{item=tostring(it.name or it.kind or it.uid),before=refBefore,after=curRef,bless=blessOn,jadeUsed=0,ok=false,status=string.format("%s +%d (%s)",tostring(it.kind or it.slot),refBefore,errReason:sub(1,28))})end
task.wait(0.35)break
end
didRefine=true local newSnap=pickForgeSnap(r1,r2)or refreshForgeSnap()if newSnap then
mats=newSnap.materials or mats local foundNew=nil
for _,cand in ipairs(newSnap.items or{})do
if type(cand)=="table"and cand.uid==it.uid then foundNew=cand;break end
end local nextRef=(foundNew and tonumber(foundNew.refine))or curRef local jadeAfter=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value)or jadeBefore local jUsed=math.max(0,jadeBefore-jadeAfter)if gDF then
pcall(gDF,"FORGE","FORGE_REFINE",{item=tostring(it.name or it.kind or it.uid):sub(1,42),before=refBefore,after=nextRef,bless=blessOn,jadeUsed=jUsed,ok=nextRef>refBefore,status=string.format("%s +%d->+%d%s",tostring(it.kind or it.slot),refBefore,nextRef,jUsed>0 and(" (-"..jUsed.." Jade)")or ""),})end
if not foundNew or foundNew.broken then break end
curRef=nextRef
else
break
end
task.wait(0.35)end
if didRefine then
pcall(function()R.ForgeRequest:InvokeServer("RefineEnd")end)end
return didRefine
end
local function runForgeUpgradeCycle(allowWhenPaused)if lp:GetAttribute("InFallenRift")==true then return false end
if(not allowWhenPaused and not state.autoForge and not state.autoBiSForge)or not R.ForgeRequest or isInTrialOrBreakthrough()then return false end
if allowWhenPaused then state._manualU1Task=true end local snap=refreshForgeSnap()if not snap then
if allowWhenPaused then state._manualU1Task=nil end
return false
end
state._forgeSnapAt=os.clock()local mats=type(snap.materials)=="table"and snap.materials or{}local fcMod=ReplicatedStorage:FindFirstChild("Forging")and ReplicatedStorage.Forging:FindFirstChild("ForgeConfig")local okFC,FC=pcall(function()return fcMod and require(fcMod)end)if not okFC or type(FC)~="table"then
if allowWhenPaused then state._manualU1Task=nil end
return false
end local qR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0 local gradeIdxById=getForgeGradeMap(FC)local hasJadePick=(state._miningSnap and type(state._miningSnap.owned)=="table"and state._miningSnap.owned.JadeDragon==true)or(tonumber(lp:GetAttribute("MinerPickTier"))or 0)>=3
if not hasJadePick and(state.autoBuyJadePick or state.autoBiSForge)then local ms=ensureBestPickaxe()hasJadePick=(ms and type(ms.owned)=="table"and ms.owned.JadeDragon==true)or(tonumber(lp:GetAttribute("MinerPickTier"))or 0)>=3
end local minSmeltGrade=(qR>=11)and 6 or math.max(1,math.min(5,math.floor((qR+1)/2)))local canSmelt=false local coal=tonumber(mats.SpiritCoal)or 0
if coal>=1 then
for _,g in ipairs(FC.Grades or{})do
if(g.index or 0)>=minSmeltGrade and(tonumber(mats[g.ore])or 0)>=3 then
canSmelt=true
break
end
end
end local function hasMatsForRecipe(kDef,g,curMats)for _,req in ipairs(kDef.recipe or{})do local mName=req[1]if mName=="ingot"then mName=g.ingot
elseif mName=="catalyst"then mName=g.catalyst end
if mName and(tonumber(curMats[mName])or 0)<(tonumber(req[2])or 1)then
return false
end
end
for _,ex in ipairs(g.extra or{})do
if(tonumber(curMats[ex[1]])or 0)<(tonumber(ex[2])or 1)then
return false
end
end
return true
end local function computeWantedCrafts(curSnap,curMats)local list={}local items=(curSnap and curSnap.items)or{}if state.autoBiSForge then local targetGradeIdx=(qR>=11)and 6 or math.min(#(FC.Grades or{}),math.max(1,math.floor((qR+1)/2)))local targetG=FC.Grades and FC.Grades[targetGradeIdx]if not targetG then return list end local soulOn=ReplicatedStorage:GetAttribute("SoulCultivationOn")==true
 local planned={}local setCfg=type(state.bisSetEnabled)=="table"and state.bisSetEnabled or{}for _,setKey in ipairs(BIS_SET_ORDER)do local setDef=BIS_GEAR_SETS[setKey]local enabledSet=(setCfg[setKey]~=false)local soulAllowed=(setKey~="Soul")or(soulOn and targetGradeIdx>=6)if enabledSet and soulAllowed and targetGradeIdx>=(setDef.minGrade or 1)then
for _,slotName in ipairs(BIS_SLOTS)do local wantRune=setDef[slotName]local kindId=(slotName=="Weapon")and((setKey=="Combat")and(state.combatWeaponKind or "Sword")or "Dagger")or slotName local kDef=FC.KindById and FC.KindById[kindId]local pKey=slotName..":"..kindId..":"..tostring(wantRune)if kDef and not planned[pKey]then local satisfied=hasSatisfiedBiSSlot(items,setKey,slotName,targetGradeIdx,gradeIdxById,5)local runeAllowed=true
if type(FC.runesFor)=="function"then local okR,allowed=pcall(FC.runesFor,kDef.id,targetGradeIdx)if okR and type(allowed)=="table"and #allowed>0 and not table.find(allowed,wantRune)then
runeAllowed=false
end
end
if not satisfied and runeAllowed and hasMatsForRecipe(kDef,targetG,curMats)then
planned[pKey]=true
table.insert(list,{kind=kDef.id,slot=kDef.slot,grade=targetG.id,gradeIdx=targetG.index,rune=wantRune,setKey=setKey})if #list>=3 then return list end
end
end
end
end
end
return list
end local slotKinds={"Helm","Body","Bracers","Boots",state.combatWeaponKind or "Sword"}local bestOwnedBySlot={}for _,it in ipairs(items)do
if type(it)=="table"and not it.broken and it.slot then local gNum=gradeIdxById[it.grade]or tonumber(it.grade)or 0
if it.slot~="Weapon"or it.kind==(state.combatWeaponKind or "Sword")then
bestOwnedBySlot[it.slot]=math.max(bestOwnedBySlot[it.slot]or 0,gNum)end
end
end
for _,kId in ipairs(slotKinds)do local kDef=FC.KindById and FC.KindById[kId]if kDef then local curG=bestOwnedBySlot[kDef.slot]or 0 local bestG=nil
for gi =#FC.Grades,curG+1,-1 do local g=FC.Grades[gi]if qR>=(g.realm or 1)and hasMatsForRecipe(kDef,g,curMats)then
bestG=g;break
end
end
if bestG then
table.insert(list,{kind=kDef.id,slot=kDef.slot,grade=bestG.id,gradeIdx=bestG.index})end
end
end
return list
end local didEquipAny=false
if state.autoBiSForge then
didEquipAny=equipBestGearSet(state._activeGearSet or "Combat",true)snap=state._forgeSnap or snap
else local eqCur,bestOwned={},{}for _,it in ipairs(snap.items or{})do
if type(it)=="table"and it.slot then local gNum=gradeIdxById[it.grade]or tonumber(it.grade)or 0
if it.equipped then eqCur[it.slot]=math.max(eqCur[it.slot]or 0,gNum)end
if not bestOwned[it.slot]or gNum>bestOwned[it.slot].g then
bestOwned[it.slot]={g=gNum,uid=it.uid}end
end
end
for slotName,best in pairs(bestOwned)do
if best.uid and best.g>(eqCur[slotName]or 0)then
if unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Equip",best.uid))then didEquipAny=true end
end
end
if didEquipAny then snap=refreshForgeSnap()or snap end
end local wantedCrafts=computeWantedCrafts(snap,mats)local hasObsoleteSalvage=false
if state.autoSalvageTrash and type(snap.items)=="table"then local protChk=buildProtectedGearSet(snap.items,gradeIdxById)for _,it in ipairs(snap.items)do
if type(it)=="table"and it.uid and not protChk[it.uid]then local gN=gradeIdxById[it.grade]or tonumber(it.grade)or 0 local qN=getQualityRank(it.quality)if gN<6 or qN<5 or #snap.items>=32 then
hasObsoleteSalvage=true
break
end
end
end
end local needsSalvage=hasObsoleteSalvage local function buildSmartRefinePlan(curSnap,curMats)local plan={}if not state.autoBiSForge or(tonumber(curMats.TemperingStone)or 0)<=0 or type(curSnap and curSnap.items)~="table"then
return plan
end local items=curSnap.items local curJade=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value)or 0 local tempSt=tonumber(curMats.TemperingStone)or 0 local setCfg=type(state.bisSetEnabled)=="table"and state.bisSetEnabled or{}local bestBySet={}local coreAllAt6,coreAllAt10=true,true
for _,setKey in ipairs(BIS_SET_ORDER)do
if setCfg[setKey]~=false then local bMap={}for _,slotName in ipairs(BIS_SLOTS)do local bestIt,bestSc=nil,-1
for _,it in ipairs(items)do
if type(it)=="table"and it.slot==slotName and not it.broken then local sc=scoreItemForSet(it,setKey,gradeIdxById)if sc>bestSc then bestSc=sc;bestIt=it end
end
end
if bestIt then bMap[slotName]=bestIt end
end
bestBySet[setKey]=bMap
if BIS_CORE_SETS[setKey]then
for _,slotName in ipairs(BIS_SLOTS)do local bi=bMap[slotName]if bi and isItemRelevantForSet(bi,setKey)and not isSetAlreadyAtCap(setKey,slotName,bMap)then local gN=gradeIdxById[bi.grade]or tonumber(bi.grade)or 0 local qN=getQualityRank(bi.quality)local rN=tonumber(bi.refine)or 0
if gN>=6 and qN>=5 then
if rN<6 then coreAllAt6=false end
if rN<10 then coreAllAt10=false end
end
end
end
end
end
end local seenUid={}for _,setKey in ipairs(BIS_SET_ORDER)do local bMap=bestBySet[setKey]if bMap then local isCore=BIS_CORE_SETS[setKey]==true
if isCore or coreAllAt6 then local slotSeq=(setKey=="Combat")and BIS_REFINE_SLOTS_COMBAT or BIS_SLOTS
for _,slotName in ipairs(slotSeq)do local bestIt=bMap[slotName]if bestIt and bestIt.uid and not seenUid[bestIt.uid]and isItemRelevantForSet(bestIt,setKey)and not isSetAlreadyAtCap(setKey,slotName,bMap)then local gN=gradeIdxById[bestIt.grade]or tonumber(bestIt.grade)or 0 local qN=getQualityRank(bestIt.quality)local curRef=tonumber(bestIt.refine)or 0 local isCF=(gN>=6 and qN>=5)if(qR<11)or isCF then
 local maxTarget=isCF and(isCore and 10 or(coreAllAt10 and 10 or 6))or(tempSt>=20 and 6 or 3)if state.autoJadeRefine~=true then maxTarget=math.min(maxTarget,6)end local minJade=isCore and 12 or 120 local needIng,needSt=1,(curRef>=6 and 3 or(curRef>=3 and 2 or 1))if type(FC.refineCost)=="function"then local okC,cIng,cSt=pcall(FC.refineCost,curRef,gN)if okC and tonumber(cSt)then needIng=tonumber(cIng)or needIng;needSt=tonumber(cSt)end
end local gDefP=FC.Grades and FC.Grades[gN]local haveIng=(not gDefP or not gDefP.ingot)and 999 or(tonumber(curMats[gDefP.ingot])or 0)if curRef<maxTarget and tempSt>=needSt and haveIng>=needIng
and(curRef<6 or(state.autoJadeRefine==true and isCF and hasJadePick and curJade>=minJade))then
seenUid[bestIt.uid]=true
table.insert(plan,{item=bestIt,setKey=setKey,targetCap=maxTarget,minJade=minJade,needSt=needSt})end
end
end
end
end
end
end
return plan
end local refPlanPre=buildSmartRefinePlan(snap,mats)local hasOtherSmithyWork=canSmelt or(#wantedCrafts>0)or needsSalvage local tempStonePre=tonumber(mats.TemperingStone)or 0 local hasRefineCand=(#refPlanPre>0)and(allowWhenPaused or hasOtherSmithyWork or tempStonePre>=20)if not hasOtherSmithyWork and not hasRefineCand then
if didEquipAny then getUpdate1Snapshot(true)end
if allowWhenPaused then state._manualU1Task=nil end
return didEquipAny
end local smithyTripT0=os.clock()if not ensureSmithyState(true)then
if allowWhenPaused then state._manualU1Task=nil end
return didEquipAny
end local smithyWorkT0=os.clock()local smithyTravelSec=smithyWorkT0-smithyTripT0 local didAny=didEquipAny
if canSmelt then
travelTo(SMITHY_FURNACE_POS+Vector3.new(0,1.5,2.5))local fChk=refreshForgeSnap()if not(fChk and fChk.atFurnace==true)then local fp=findSmithyPrompt("Furnace")if fp then triggerPrompt(fp);task.wait(0.2)end
end
for gi =#FC.Grades,minSmeltGrade,-1 do local g=FC.Grades[gi]local oreCnt=tonumber(mats[g.ore])or 0 local coalCnt=tonumber(mats.SpiritCoal)or 0 local makeN=math.min(math.floor(oreCnt/3),coalCnt,50)if makeN>0 then
state.statusText=string.format("Smelting %dx %s...",makeN,g.ingot)local rOk,sT1,_,sT2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Smelt",g.index,makeN))if rOk then
didAny=true local fullSm=pickForgeSnap(sT1,sT2)if fullSm then
state._forgeSnap=fullSm;snap=fullSm;mats=fullSm.materials or mats
else local refS=refreshForgeSnap()if refS then snap=refS;mats=refS.materials or mats end
end
end
end
end
wantedCrafts=computeWantedCrafts(snap,mats)end
if #wantedCrafts>0 or needsSalvage or hasRefineCand then
travelTo(SMITHY_ANVIL_POS+Vector3.new(0,1.5,2.5))local aChk=refreshForgeSnap()if not(aChk and aChk.atAnvil==true)then local ap=findSmithyPrompt("Anvil")if ap then triggerPrompt(ap);task.wait(0.25)end
aChk=refreshForgeSnap()end
snap=aChk or snap
mats=(snap and snap.materials)or mats
if state.autoSalvageTrash and snap and snap.atAnvil==true and hasObsoleteSalvage then local scnt=salvageRedundantGear(snap,gradeIdxById)if scnt>0 then
didAny=true local gDF=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDF then pcall(gDF,"FORGE","FORGE_SALVAGE",{count=scnt,status="Salvaged "..scnt.." gear"})end
snap=refreshForgeSnap()or snap
mats=(snap and snap.materials)or mats
wantedCrafts=computeWantedCrafts(snap,mats)end
end local presetMap=RUNE_BY_PRESET_SLOT[state.forgeRunePreset or "Balanced"]or RUNE_BY_PRESET_SLOT.Balanced
for _,cw in ipairs(wantedCrafts)do
if not state.running then break end
if cw.setKey and hasSatisfiedBiSSlot(snap and snap.items or{},cw.setKey,cw.slot,cw.gradeIdx,gradeIdxById,5)then
continue
end local kDefCur=FC.KindById and FC.KindById[cw.kind]local gCur=FC.Grades and FC.Grades[cw.gradeIdx]if kDefCur and gCur and not hasMatsForRecipe(kDefCur,gCur,mats)then
continue
end
if #(snap and snap.items or{})>=39 and state.autoSalvageTrash then
salvageRedundantGear(snap,gradeIdxById)snap=refreshForgeSnap()or snap
end
if #(snap and snap.items or{})>=40 then break end local runeId=cw.rune or presetMap[cw.slot]or "Health"if type(FC.runesFor)=="function"then local okR,allowed=pcall(FC.runesFor,cw.kind,cw.gradeIdx)if okR and type(allowed)=="table"and #allowed>0 and not table.find(allowed,runeId)then
if cw.setKey then
continue
end
runeId=allowed[1]end
end
state.statusText=string.format("Forging %s %s (%s)...",cw.grade,cw.kind,runeId)local bOk,workRes,_,bSnap=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Begin",cw.kind,cw.gradeIdx,runeId))if bOk then
if type(workRes)=="table"and workRes.mode=="Work"then
playForgeWorkSession(workRes)else local bFull=pickForgeSnap(workRes,bSnap)if bFull then state._forgeSnap=bFull end
end
didAny=true local gDF=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDF then pcall(gDF,"FORGE","FORGE_CRAFT",{grade=tostring(cw.grade),kind=tostring(cw.kind),rune=tostring(runeId),set=tostring(cw.setKey or ""),status=string.format("Crafted %s %s (%s)",tostring(cw.grade),tostring(cw.kind),tostring(runeId))})end
snap=refreshForgeSnap()or state._forgeSnap
mats=(snap and snap.materials)or mats
end
end
if snap and snap.atAnvil==true and type(snap.items)=="table"and(tonumber(mats.TemperingStone)or 0)>0 then local refPlan=buildSmartRefinePlan(snap,mats)for _,rp in ipairs(refPlan)do local curSt=tonumber(mats.TemperingStone)or 0
if not state.running or curSt<(rp.needSt or 1)then break end local okRef=refineBiSItem(rp.item,hasJadePick,gradeIdxById,mats,rp.targetCap,rp.minJade)snap=refreshForgeSnap()or snap
mats=(snap and snap.materials)or mats
if okRef then
didAny=true
elseif not(snap and snap.atAnvil==true)or(tonumber(mats.TemperingStone)or 0)<(rp.needSt or 1)then
break
end
end
end
if state.autoSalvageTrash and snap and snap.atAnvil==true then local scnt2=salvageRedundantGear(snap,gradeIdxById)if scnt2>0 then
didAny=true local gDF=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDF then pcall(gDF,"FORGE","FORGE_SALVAGE",{count=scnt2,status="Salvaged "..scnt2 .." gear"})end
end
end
end
if state.autoBiSForge then
equipBestGearSet(state._activeGearSet or "Combat",true)end local gDTs=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDTs then local sNow=os.clock()local sTot=math.floor((sNow-smithyTripT0)*10)/10 local sTrv=math.floor(smithyTravelSec*10)/10 local sWrk=math.floor(math.max(0,sNow-smithyWorkT0)*10)/10
pcall(gDTs,"PERF","TRIP_END",{where="Smithy",travelSec=sTrv,workSec=sWrk,sec=sTot,didWork=didAny==true})end
if not didAny then local gDW=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDW then local elS=math.floor((os.clock()-smithyTripT0)*10)/10
pcall(gDW,"PERF","WASTED_TRIP",{where="Smithy",sec=elS,status=string.format("Smithy trip (%.1fs): 0 work",elS)})end
end
ensureSmithyState(false)state.lastForgeCheck=os.clock()getUpdate1Snapshot(true)if allowWhenPaused then state._manualU1Task=nil end
return didAny
end
local function gatherSpiritWood(needCount,maxDurationSec)needCount=math.max(1,tonumber(needCount)or 1)maxDurationSec=tonumber(maxDurationSec)or 90 local snap=refreshForgeSnap()local curWood=tonumber(snap and snap.materials and snap.materials.SpiritWood)or 0
if curWood>=needCount then return true end
ensureSmithyState(false)if isInCaveNow()and not ensureCaveState(false)then return false end local t0=os.clock()
 local gEnvU=getgenv and getgenv().__TocEnv
for _ =1,18 do
if not state.running or isInTrialOrBreakthrough()or os.clock()-t0>maxDurationSec then break end
if gEnvU and gEnvU.hasUrgentUpdate1Work and gEnvU.hasUrgentUpdate1Work()then break end
touchLoopBeat()local _,_,hrp=getChar()if not hrp then break end local trees=workspace:FindFirstChild("StudioOnly_SpiritTrees")if not trees then
safeRequestStreamAround(Vector3.new(-1210,190,-180),0.5)task.wait(0.25)trees=workspace:FindFirstChild("StudioOnly_SpiritTrees")end
if not trees then break end local bestT,bestP,bestPos,bestD=nil,nil,nil,math.huge
for _,tr in ipairs(trees:GetChildren())do local pr=tr:FindFirstChild("GatherWood",true)if pr and pr:IsA("ProximityPrompt")and pr.Enabled then local tp=tr:GetPivot().Position local d=(tp-hrp.Position).Magnitude
if d<bestD then
bestD=d
bestT=tr
bestP=pr
bestPos=tp
end
end
end
if not bestT or not bestP or not bestPos then break end
state.statusText=string.format("Gathering Spirit Wood (%d/%d)...",curWood,needCount)if travelTo(bestPos+Vector3.new(0,2,-4))then
task.wait(0.15)if bestP.Enabled then local dur=tonumber(bestP.HoldDuration)or 2.9
pcall(function()fireproximityprompt(bestP)end)task.wait(0.25)if bestP.Enabled then
pcall(function()bestP:InputHoldBegin()end)task.wait(dur+0.2)pcall(function()bestP:InputHoldEnd()end)task.wait(0.35)end
end
end
snap=refreshForgeSnap()curWood=tonumber(snap and snap.materials and snap.materials.SpiritWood)or curWood
if curWood>=needCount then return true end
end
return curWood>=needCount
end
do local afgPadHeld=false local afgStruck=false local afgFoldedAt=0 local afgQuenched=false local afgSceneHooked=false local function afgSetPad(pad,want)if want==afgPadHeld then return end
afgPadHeld=want
if type(firesignal)=="function"and pad then
pcall(firesignal,want and pad.MouseButton1Down or pad.MouseButton1Up)else
pcall(function()VirtualInputManager:SendKeyEvent(want,Enum.KeyCode.Space,false,game)end)end
end local function afgReadDialVal(dial)local np=dial and dial:FindFirstChild("NeedlePivot")if not np then return nil end
return math.clamp((np.Rotation+90)/180,0,1)end local function afgReadDialBand(dial,fallbackBand)if type(fallbackBand)=="table"and tonumber(fallbackBand[1])and tonumber(fallbackBand[2])then
 local lo,hi=tonumber(fallbackBand[1]),tonumber(fallbackBand[2])return 0.5*(lo+hi),lo,hi
end
if not dial then return nil,nil,nil end local lo,hi=nil,nil
for i =1,30 do local seg=dial:FindFirstChild("Seg"..i)if seg and seg.BackgroundTransparency<0.35 then local v=(i-0.5)/30
if not lo then lo=v end
hi=v
end
end
if lo and hi then return 0.5*(lo+hi),lo,hi end
return nil,nil,nil
end local function afgReadHoneCenter(dial)local arc=dial and dial:FindFirstChild("HoneArc")if not arc or not arc.Visible then return nil end local okP,pts=pcall(function()return arc:GetControlPoints()end)if not okP or type(pts)~="table"or #pts<2 then return nil end local function ptToVal(cp)
 local px,py=cp.Position.X.Scale,cp.Position.Y.Scale local cosA=math.clamp((px-0.5)/0.335,-1,1)local sinA=math.clamp((0.8406-py)/(0.335*1.6),-1,1)local ang=math.atan2(sinA,cosA)if ang<0 then ang=0 end
return math.clamp(1-(ang/math.pi),0,1)end local v1,v2=ptToVal(pts[1]),ptToVal(pts[#pts])return 0.5*(v1+v2)end local function tryHookForgeSceneStart()if afgSceneHooked then return end local pg=lp:FindFirstChild("PlayerGui")
 local fg=pg and pg:FindFirstChild("Forge")local ss=fg and fg:FindFirstChild("SceneStart")if ss and ss:IsA("BindableEvent")then
afgSceneHooked=true
table.insert(state.conns,ss.Event:Connect(function(workTbl)if type(workTbl)=="table"then
state._manualForgeWork=workTbl
afgStruck=false
afgQuenched=false
afgFoldedAt=0
end
end))end
end
tryHookForgeSceneStart()table.insert(state.conns,RunService.RenderStepped:Connect(function()if not state.running then
if afgPadHeld then afgSetPad(nil,false)end
return
end
if not afgSceneHooked then tryHookForgeSceneStart()end local pg=lp:FindFirstChild("PlayerGui")local hud=pg and pg:FindFirstChild("AnvilSceneHud")local pad=hud and hud:FindFirstChild("Pad")if not state.autoForgeMinigame or not hud or not hud.Enabled then
if afgPadHeld then afgSetPad(pad,false)end
afgStruck=false
afgQuenched=false
return
end local work=state._manualForgeWork local foldBtn=hud:FindFirstChild("Fold")local target=hud:FindFirstChild("Target")local dial=hud:FindFirstChild("Dial")local heatHeld=hud:FindFirstChild("HeatHeld")local honeTime=hud:FindFirstChild("HoneTime")if foldBtn and foldBtn.Visible then
afgSetPad(pad,false)if os.clock()-afgFoldedAt>=0.8 then
afgFoldedAt=os.clock()if type(firesignal)=="function"then
pcall(firesignal,foldBtn.Activated)else
pcall(function()VirtualInputManager:SendKeyEvent(true,Enum.KeyCode.F,false,game)end)task.delay(0.05,function()pcall(function()VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.F,false,game)end)end)end
end
return
end
if target and target.Visible then
afgSetPad(pad,false)local closer=target:FindFirstChild("Closer")local aim=target:FindFirstChild("Aim")local sc=closer and closer.Size.X.Scale or 9
if sc>1.35 then
afgStruck=false
elseif not afgStruck and sc<=1.035 and sc>=0.45 and aim then
afgStruck=true
if type(firesignal)=="function"then
pcall(firesignal,aim.MouseButton1Down)task.delay(0.03,function()pcall(firesignal,aim.MouseButton1Up)end)else local cPos=aim.AbsolutePosition+aim.AbsoluteSize*0.5
pcall(function()VirtualInputManager:SendMouseButtonEvent(cPos.X,cPos.Y,0,true,game,1)task.delay(0.03,function()VirtualInputManager:SendMouseButtonEvent(cPos.X,cPos.Y,0,false,game,1)end)end)end
end
return
end
if dial and dial.Visible and heatHeld and heatHeld.Visible then
afgQuenched=false
afgStruck=false local val=afgReadDialVal(dial)local mid=afgReadDialBand(dial,work and work.band)or 0.73
if val then
if val<mid-0.015 then
afgSetPad(pad,true)elseif val>mid+0.015 then
afgSetPad(pad,false)end
end
return
end
if dial and dial.Visible and honeTime and honeTime.Visible then
afgQuenched=false local val=afgReadDialVal(dial)local ctr=afgReadHoneCenter(dial)or 0.5
if val then
if val<ctr-0.012 then
afgSetPad(pad,true)elseif val>ctr+0.012 then
afgSetPad(pad,false)end
end
return
end local capLbl=dial and dial:FindFirstChild("Caption")if dial and dial.Visible and capLbl and capLbl.Text=="Color"then local val=afgReadDialVal(dial)local qMid,qLo=afgReadDialBand(dial,work and work.quench and work.quench.band)if not afgQuenched and val and qMid and val<=qMid+0.015 and val>=(qLo or 0.08)-0.08 then
afgQuenched=true
if type(firesignal)=="function"and pad then
pcall(firesignal,pad.MouseButton1Down)task.delay(0.05,function()pcall(firesignal,pad.MouseButton1Up)end)else
pcall(function()VirtualInputManager:SendKeyEvent(true,Enum.KeyCode.Space,false,game)end)task.delay(0.05,function()pcall(function()VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)end)end)end
else
afgSetPad(pad,false)end
return
end
afgSetPad(pad,false)end))end
local function ensurePathWeaponReady(pathId)local kindMap={Dagger="Dagger",Spear="Spear",Saber="Greatsword",Sword="Sword"}local kind=kindMap[pathId]if not kind then return true end
if not R.ForgeRequest or isInTrialOrBreakthrough()then return false end local snap=refreshForgeSnap()if not snap then return false end local function isWepDamaged(it)if type(it)~="table"then return true end local ed=type(it.edge)=="table"and it.edge or nil
return it.broken==true or(ed~=nil and(ed.row=="Shattered"or(tonumber(ed.left)or 1)<=0))end local function findOwned()
 local bestIt=nil
for _,it in ipairs((snap and snap.items)or{})do
if type(it)=="table"and it.kind==kind then
if not bestIt or(not isWepDamaged(it)and isWepDamaged(bestIt))or((tonumber(it.grade)or 1)>(tonumber(bestIt.grade)or 1))then
bestIt=it
end
end
end
return bestIt
end local owned=findOwned()if owned then
if isWepDamaged(owned)then
state._wearUrgent="Shattered"checkAndMendGear()snap=refreshForgeSnap()or snap
owned=findOwned()end
if owned and not isWepDamaged(owned)then
if not owned.equipped or lp:GetAttribute("WeaponKind")~=kind then
unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Equip",owned.uid))task.wait(0.2)if lp:GetAttribute("WeaponKind")~=kind then
pcall(function()R.ForgeRequest:InvokeServer("ResyncWeapon")end)task.wait(0.2)end
end
return lp:GetAttribute("WeaponKind")==kind
end
end local fcMod=ReplicatedStorage:FindFirstChild("Forging")and ReplicatedStorage.Forging:FindFirstChild("ForgeConfig")local okFC,FC=pcall(function()return fcMod and require(fcMod)end)
 local kDef=okFC and type(FC)=="table"and FC.KindById and FC.KindById[kind]if not kDef then return false end local needIngot,needWood,needHide=4,2,1
for _,req in ipairs(kDef.recipe or{})do
if req[1]=="ingot"then needIngot=tonumber(req[2])or needIngot
elseif req[1]=="SpiritWood"then needWood=tonumber(req[2])or needWood
elseif req[1]=="BeastHide"then needHide=tonumber(req[2])or needHide end
end local mats=snap.materials or{}if(tonumber(mats.BeastHide)or 0)<needHide then return false end local curIngot=tonumber(mats.BlackIronIngot)or 0
 local curOre=tonumber(mats.BlackIronOre)or 0 local curCoal=tonumber(mats.SpiritCoal)or 0 local needSmelt=math.max(0,needIngot-curIngot)if curOre<needSmelt*3 or curCoal<needSmelt then
state.statusText=string.format("Mining Black Iron for %s...",kind)runAutoMining(3,1,false,1)snap=refreshForgeSnap()or snap
mats=snap.materials or{}curIngot=tonumber(mats.BlackIronIngot)or 0
curOre=tonumber(mats.BlackIronOre)or 0
curCoal=tonumber(mats.SpiritCoal)or 0
needSmelt=math.max(0,needIngot-curIngot)if curOre<needSmelt*3 or curCoal<needSmelt then return false end
end
if(tonumber(mats.SpiritWood)or 0)<needWood then
if not gatherSpiritWood(needWood)then return false end
snap=refreshForgeSnap()or snap
mats=snap.materials or{}end
if not ensureSmithyState(true)then return false end
if needSmelt>0 then
travelTo(SMITHY_FURNACE_POS+Vector3.new(0,1.5,2.5))local fChk=refreshForgeSnap()if not(fChk and fChk.atFurnace==true)then local fp=findSmithyPrompt("Furnace")if fp then triggerPrompt(fp);task.wait(0.2)end
end
state.statusText=string.format("Smelting %dx BlackIronIngot for %s...",needSmelt,kind)local rOk,sT1,_,sT2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Smelt",1,needSmelt))if rOk then local fullSm=pickForgeSnap(sT1,sT2)if fullSm then state._forgeSnap=fullSm;snap=fullSm else snap=refreshForgeSnap()or snap end
end
end
travelTo(SMITHY_ANVIL_POS+Vector3.new(0,1.5,2.5))for _anv =1,2 do local aChk=refreshForgeSnap()if aChk and aChk.atAnvil==true then break end local ap=findSmithyPrompt("Anvil")if ap then triggerPrompt(ap);task.wait(0.35)end
end local runeId="Damage"if type(FC.runesFor)=="function"then local okR,allowed=pcall(FC.runesFor,kind)if okR and type(allowed)=="table"and #allowed>0 and not table.find(allowed,runeId)then
runeId=allowed[1]end
end
state.statusText=string.format("Forging Mortal %s for Meridian Points...",kind)local bOk,workRes,_,bSnap=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Begin",kind,1,runeId))if bOk then
if type(workRes)=="table"and workRes.mode=="Work"then
playForgeWorkSession(workRes)else local bFull=pickForgeSnap(workRes,bSnap)if bFull then state._forgeSnap=bFull end
end
snap=refreshForgeSnap()or state._forgeSnap
owned=findOwned()if owned then
unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Equip",owned.uid))task.wait(0.2)pcall(function()R.ForgeRequest:InvokeServer("ResyncWeapon")end)end
end
ensureSmithyState(false)state.lastForgeCheck=os.clock()getUpdate1Snapshot(true)return owned~=nil and lp:GetAttribute("WeaponKind")==kind
end
local function stepSoulProjection()if not state.autoSoulProj or not R.SoulRequest or lp:GetAttribute("SoulProjectionUnlocked")~=true then return false end
if lp:GetAttribute("SoulProjected")==true or lp:GetAttribute("IsFloatingMeditation")==true then return false end local training=isActivelyTraining()if not training then return false end local now=os.clock()if now-(state.lastSoulProjCheck or 0)<15 then return false end
state.lastSoulProjCheck=now local readyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0
if workspace:GetServerTimeNow()<readyAt then return false end local okP,pRes=unpackRemoteOk(safeInvoke(R.SoulRequest,5.5,"Project"))if not okP then return false end local wtP=os.clock()while os.clock()-wtP<2.0 and lp:GetAttribute("SoulProjected")~=true and state.running do
task.wait(0.05)end local _,_,sHrp=getChar()local anchorPos=sHrp and sHrp.Position local bodies=workspace:FindFirstChild("SoulBodies")if bodies then
for _,sb in ipairs(bodies:GetChildren())do local ow=tonumber(sb:GetAttribute("SoulOwner")or sb:GetAttribute("OwnerUserId"))if ow==lp.UserId or sb.Name==(lp.Name.."'s body")then local sp=sb:IsA("BasePart")and sb.Position or sb:GetPivot().Position
if sp then anchorPos=sp;break end
end
end
end
if anchorPos then local targetMobId=nil local bestD=220 local _,myH=getChar()local myHp=myH and myH.MaxHealth or 1e12 local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")if am then
for _,m in ipairs(am:GetChildren())do
if m:GetAttribute("RootedInWard")~=true and m:GetAttribute("MobInvulnerable")~=true then local rk=tostring(m:GetAttribute("MobRank")or "")local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if rk~="SuperBoss"and mh and mh.Health>0 and mh.MaxHealth<=myHp*0.35 and mp then local d=(mp-anchorPos).Magnitude
if d<bestD then
bestD=d
targetMobId=m:GetAttribute("MobId")end
end
end
end
end
if targetMobId then
state.statusText="Soul Projection: Harvesting near body..."local deadline=os.clock()+16
fightMobs({mob=targetMobId,inCave=isCavePos(anchorPos),targetPosition=anchorPos,text="Soul Hunting..."},function()local _,_,curH=getChar()if os.clock()>=deadline or not state.running or not state.autoSoulProj or lp:GetAttribute("SoulProjected")~=true then return true end
return curH~=nil and(curH.Position-anchorPos).Magnitude>210
end,nil)else
task.wait(1.0)end
travelTo(anchorPos,function()return lp:GetAttribute("SoulProjected")~=true or not state.running
end)local _,rHum=getChar()if rHum and lp:GetAttribute("SoulProjected")==true then local rt0=os.clock()while os.clock()-rt0<1.5 and lp:GetAttribute("SoulProjected")==true and state.running do
rHum:MoveTo(anchorPos)task.wait(0.1)end
end
if lp:GetAttribute("SoulProjected")==true and R.SoulRequest then
unpackRemoteOk(safeInvoke(R.SoulRequest,5.5,"Return"))task.wait(0.25)end
end
return true
end
E.ensurePathWeaponReady,E.equipBestGearSet,E.gatherSpiritWood,E.runForgeUpgradeCycle,E.stepSoulProjection=ensurePathWeaponReady,equipBestGearSet,gatherSpiritWood,runForgeUpgradeCycle,stepSoulProjection

end)()
-- ===== part 12: toc_part12.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local R,buildNavExcludes,ensureCaveState,ensureFlight,ensureSmithyState,findSectBaseExitVeilPos,getChar,isActivelyTraining,isAlchemyAutoBossHuntActive,isFlyingNow=E.R,E.buildNavExcludes,E.ensureCaveState,E.ensureFlight,E.ensureSmithyState,E.findSectBaseExitVeilPos,E.getChar,E.isActivelyTraining,E.isAlchemyAutoBossHuntActive,E.isFlyingNow
local isInCaveNow,isInSectBaseNow,isInSmithyNow,isInTrialOrBreakthrough,isSectBaseServer,leaveStation,lp,pickClearApproachPos,rescueIfUnderground,safeInvoke=E.isInCaveNow,E.isInSectBaseNow,E.isInSmithyNow,E.isInTrialOrBreakthrough,E.isSectBaseServer,E.leaveStation,E.lp,E.pickClearApproachPos,E.rescueIfUnderground,E.safeInvoke
local state,touchLoopBeat,travelTo,unstickAnchor=E.state,E.touchLoopBeat,E.travelTo,E.unstickAnchor
local function redeemKnownCodes(force)local UPDATE2_CODES={"5kLikes","SorryForDelay","Update2"}if not R.RedeemCode then return 0 end
if not force and not state.autoRedeemCodes then return 0 end
state._codesRedeemed=type(state._codesRedeemed)=="table"and state._codesRedeemed or{}local redeemed=0
for _,code in ipairs(UPDATE2_CODES)do
if force or not state._codesRedeemed[code]then local okCall,okSrv,msg=safeInvoke(R.RedeemCode,5.5,code)state._codesRedeemed[code]=true local isOk=okCall and(okSrv==true)if isOk then redeemed+=1 end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SYS","CODE_REDEEM",{code=code,ok=isOk,msg=tostring(msg or okSrv or ""):sub(1,80),})end
task.wait(0.35)end
end
return redeemed
end
local function getAlchemyConfig()if state._alchemyCfg==nil then local alchF=ReplicatedStorage:FindFirstChild("Alchemy")local mod=alchF and alchF:FindFirstChild("AlchemyConfig")local okC,cfg=pcall(function()return mod and require(mod)end)state._alchemyCfg=(okC and type(cfg)=="table"and type(cfg.Recipes)=="table")and cfg or false
end
return state._alchemyCfg~=false and state._alchemyCfg or nil
end
local function invokeAlchemy(action,...)if not R.AlchemyRequest then return false,"No AlchemyRequest",nil end local okCall,r1,r2,r3=safeInvoke(R.AlchemyRequest,6.0,action,...)if not okCall then
return false,tostring(r1 or "InvokeFailed"),nil
end
return r1==true,r2,r3
end
local function getAlchemyStateCached(forceFetch,ttl)local now=os.clock()if not forceFetch and type(state._alchemySnap)=="table"and(now-(state._alchemySnapAt or 0)<(ttl or 20))then
return state._alchemySnap
end local ok,_,data=invokeAlchemy("State")if ok and type(data)=="table"then
state._alchemySnap=data
state._alchemySnapAt=now
return data
end
return state._alchemySnap
end
local function findNearestAlchemyHerb(maxDist)local alchLoc=workspace:FindFirstChild("AlchemyLocal")if not alchLoc then return nil end local _,_,hrp=getChar()if not hrp then return nil end local curPos=hrp.Position
 local best,bestD=nil,maxDist or 220
for _,mdl in ipairs(alchLoc:GetChildren())do local id=string.match(mdl.Name,"^Herb_(.+)$")if id then local pp=mdl:FindFirstChild("GatherPrompt",true)if pp and pp:IsA("ProximityPrompt")and pp.Enabled~=false then local pPos
if pp.Parent and pp.Parent:IsA("BasePart")then
pPos=pp.Parent.Position
elseif mdl:IsA("Model")then local okP,cf=pcall(function()return mdl:GetPivot()end)if okP and typeof(cf)=="CFrame"then pPos=cf.Position end
end
if pPos then local d=(pPos-curPos).Magnitude
if d<=bestD then
bestD=d
best={id=id,model=mdl,prompt=pp,pos=pPos,hold=tonumber(pp.HoldDuration)or 2.5,dist=d,name=tostring(pp.ObjectText or "Wild Herb"),}end
end
end
end
end
return best
end
local function isWildHerbGatherEnabledNow(st)if not state.autoAlchemy or not state.autoAlchemyGather then return false end
st=st or getAlchemyStateCached(false,45)local lv=tonumber(st and st.alchemy and st.alchemy.level)or tonumber(lp:GetAttribute("AlchemyLevel"))or 1
if lv>=14 then local mode=state.alchemyMaxRankWildMode or "FurnaceT5"if mode=="Off"then return false end
if mode=="FurnaceT5"then local ac=getAlchemyConfig()local maxTier=tonumber(ac and ac.Tuning and ac.Tuning.Furnace and ac.Tuning.Furnace.MaxTier)or 5 local curTier=tonumber(st and st.furnace)or 1
if curTier>=maxTier and type(st and st.furnaceNext)~="table"then
return false
end
end
end
return true
end
local function gatherNearbyAlchemyHerbs(inSectBase,forceGather)if not R.AlchemyRequest then return false end
if not isWildHerbGatherEnabledNow(nil)then return false end
if not inSectBase and(isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true)then return false end local now=os.clock()if not forceGather and not inSectBase and now-(state.lastAlchemyGatherCheck or 0)<12 then
return false
end local maxRadius=inSectBase and 2500 or(forceGather and 360 or 200)local firstNode=findNearestAlchemyHerb(maxRadius)if not firstNode then
state.lastAlchemyGatherCheck=now
return false
end local st=getAlchemyStateCached(false,30)local ac=getAlchemyConfig()local dailyG=tonumber(st and st.daily and st.daily.gathers)or 0 local softCap=tonumber(ac and ac.Tuning and ac.Tuning.Gather and ac.Tuning.Gather.SoftCap)or 150 local hardCap=tonumber(ac and ac.Tuning and ac.Tuning.Gather and ac.Tuning.Gather.HardCap)or 300 local capLimit=(inSectBase or forceGather)and hardCap or softCap
if dailyG>=capLimit then
state.lastAlchemyGatherCheck=now
return false
end local gathered=0 local maxPerPass=inSectBase and 6 or 3
for _ =1,maxPerPass do
if not state.running or not state.autoQuest then break end
if not inSectBase and lp:GetAttribute("InFallenRift")==true then break end local node=findNearestAlchemyHerb(maxRadius)if not node then break end local prevStatus=state.statusText
state.statusText=string.format("Alchemy: Gathering %s (%.0fm)...",node.name,node.dist)local gT0=os.clock()local arrived=travelTo(node.pos,function()return not state.running or not state.autoQuest
or not node.model or not node.model.Parent
or(not inSectBase and lp:GetAttribute("InFallenRift")==true)end)if arrived and node.model and node.model.Parent then
if isFlyingNow()then pcall(ensureFlight,false)end local _,_,hrpG=getChar()if hrpG and(hrpG.Position-node.pos).Magnitude<=14.5 then local holdSec=math.clamp(node.hold,0.5,4.0)local tStartG=os.clock()invokeAlchemy("GatherStart",node.id)local w0=os.clock()while state.running and state.autoQuest and os.clock()-w0<holdSec+0.28 do
touchLoopBeat()task.wait(0.08)end local okG,gMsg,gRes=invokeAlchemy("Gather",node.id)if okG then
gathered+=1
state._alchemySnapAt=0
end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT","ALCHEMY_GATHER",{herb=node.name,ok=okG,sec=math.floor((os.clock()-gT0)*100)/100,seed=type(gRes)=="table"and gRes.seed==true or false,msg=(not okG)and tostring(gMsg or ""):sub(1,60)or nil,})end
end
end
state.statusText=prevStatus
task.wait(0.15)end
state.lastAlchemyGatherCheck=os.clock()return gathered>0
end
local function solveAlchemyFirePresses(ac,seed,grade,widen,seconds)local Fire=ac and ac.Tuning and ac.Tuning.Fire
if not ac or not Fire or type(ac.fireNew)~="function"or type(ac.fireStep)~="function"then
return{},0
end local stepDt=tonumber(Fire.Step)or(1/60)local totalSteps=math.floor((tonumber(seconds)or tonumber(Fire.Seconds)or 6)/stepDt+0.5)local sim=ac.fireNew(seed,grade,widen)local presses={}local held=false local lastToggle=-10 local half=tonumber(sim.half)or 0.11 local eps=math.min(0.012,half*0.14)for i =1,totalSteps do local tAhead=math.min(totalSteps,i+2)*stepDt local target=ac.fireBand(seed,tAhead)
 local curErr=math.abs((sim.heat or 0.3)-ac.fireBand(seed,i*stepDt))local canToggle=(i-lastToggle>=3)or(curErr>half*0.45)if canToggle then
if not held and sim.heat<target-eps then
held=true
lastToggle=i
table.insert(presses,i)elseif held and sim.heat>target+eps then
held=false
lastToggle=i
table.insert(presses,i)end
end
ac.fireStep(sim,held)end local score=type(ac.fireScore)=="function"and ac.fireScore(sim)or 0
return presses,score
end
local function playAlchemyRefineSession(ac,sess,stopCond,beginAt,beginRttSec)if type(sess)~="table"or not sess.session then
return false,nil,"No session"end local rec=ac.RecipeById and ac.RecipeById[sess.recipe]
 local rawGrade=(rec and rec.grade)or 1 local effGrade=(rec and rec.trial)and math.min(rawGrade+1,#(ac.Grades or{}))or rawGrade local winClose,winPerf=ac.window(effGrade)local closeTime=tonumber(sess.close)or tonumber(winClose)or 0.95 local perfHalf=tonumber(sess.perfect)or tonumber(winPerf)or 0.05 local baseBetween=tonumber(sess.between)or(ac.Tuning and ac.Tuning.Refine and ac.Tuning.Refine.Between)or 0.55
 local nextDelay=tonumber(sess.ringIn)or tonumber(sess.lead)or(ac.Tuning and ac.Tuning.Refine and ac.Tuning.Refine.Lead)or 1.2 local sessionId=sess.session local curIndex=tonumber(sess.index)or 1 local pendingFire=type(sess.fire)=="table"and sess.fire or nil local widen=tonumber(sess.widen)or 1 local ewmaRtt=math.clamp(tonumber(beginRttSec)or 0.08,0.02,0.22)local lastCallAt=(tonumber(beginAt)or os.clock())-math.min(ewmaRtt*0.5,0.075)
 local function highPrecWaitUntil(targetClock)while os.clock()<targetClock do
if not state.running or(stopCond and stopCond())then return false end local rem=targetClock-os.clock()if rem>0.05 then
touchLoopBeat()task.wait(math.min(rem-0.025,0.2))else
task.wait()end
end
return true
end local perfCnt,goodCnt,missCnt,fireSc,maxRttMs=0,0,0,nil,0 local missLog={}local result=nil local okSession=false local errMsg=nil local tStart=os.clock()for _ =1,32 do
if not state.running or(stopCond and stopCond())or(os.clock()-tStart>55)then
errMsg="Aborted"break
end
if pendingFire then local fSec=tonumber(pendingFire.seconds)or(ac.Tuning and ac.Tuning.Fire and ac.Tuning.Fire.Seconds)or 6 local presses,simScore=solveAlchemyFirePresses(ac,pendingFire.seed or 0,effGrade,widen,fSec)state.statusText=string.format("Alchemy: Controlling Fire (%s | %.0f%%)...",tostring(sess.recipe),simScore*100)local fireStartAt=os.clock()if not highPrecWaitUntil(fireStartAt+fSec+0.30)then
errMsg="FireAborted"break
end local tFCall=os.clock()local okF,fMsg,fData=invokeAlchemy("Fire",sessionId,presses)local tFAfter=os.clock()local fRtt=math.max(0,tFAfter-tFCall)maxRttMs=math.max(maxRttMs,math.floor(fRtt*1000))ewmaRtt=ewmaRtt*0.65+math.clamp(fRtt,0.02,0.25)*0.35
lastCallAt=tFAfter-math.min(fRtt*0.5,0.075)if not okF or type(fData)~="table"then
errMsg=tostring(fMsg or "FireFail")break
end
if tonumber(fData.score)then
fireSc=math.floor(tonumber(fData.score)*1000)/1000
end
pendingFire=nil
if fData.index then curIndex=tonumber(fData.index)or curIndex end
nextDelay=tonumber(fData.between)or 1.6
if fData.done then
result=fData.result or fData
okSession=true
break
end
else local sendTime=math.max(0.05,closeTime)state.statusText=string.format("Alchemy: Refining %s (Pulse %d)...",tostring(sess.recipe),curIndex)local leadComp=math.max(0,math.min(ewmaRtt*0.5,0.075)-0.018)local targetAt=math.max(os.clock()+0.04,lastCallAt+nextDelay+sendTime-leadComp)if not highPrecWaitUntil(targetAt)then
errMsg="PulseAborted"break
end local tPCall=os.clock()local okP,pMsg,pData=invokeAlchemy("Pulse",sessionId,curIndex,sendTime)local tPAfter=os.clock()local pRtt=math.max(0,tPAfter-tPCall)maxRttMs=math.max(maxRttMs,math.floor(pRtt*1000))ewmaRtt=ewmaRtt*0.65+math.clamp(pRtt,0.02,0.25)*0.35
lastCallAt=tPAfter-math.min(pRtt*0.5,0.075)if not okP or type(pData)~="table"then
errMsg=tostring(pMsg or "PulseFail")break
end local vd=tostring(pData.verdict or "")if vd=="Perfect"then
perfCnt+=1
elseif vd=="Good"then
goodCnt+=1
table.insert(missLog,string.format("G#%d(%dms)",curIndex,math.floor(pRtt*1000)))elseif vd=="Miss"then
missCnt+=1
table.insert(missLog,string.format("M#%d(%dms)",curIndex,math.floor(pRtt*1000)))end
if pData.index then curIndex=tonumber(pData.index)or(curIndex+1)end
nextDelay=tonumber(pData.between)or baseBetween
if pData.done then
result=pData.result or pData
okSession=true
break
end
if type(pData.fire)=="table"then
pendingFire=pData.fire
end
end
end
if not okSession then
pcall(invokeAlchemy,"Abandon")end
state._alchemySnapAt=0
return okSession,result,errMsg,{perf=perfCnt,good=goodCnt,miss=missCnt,fireSc=fireSc,maxRttMs=maxRttMs,missInfo=(#missLog>0)and table.concat(missLog,",")or nil,}end
local function canAffordAlchemyRecipe(st,rec)if type(st)~="table"or type(rec)~="table"or rec.shelf then return false end local herbs=type(st.herbs)=="table"and st.herbs or{}if type(rec.cost)=="table"then
for hId,need in pairs(rec.cost)do
if(tonumber(herbs[hId])or 0)<(tonumber(need)or 0)then
return false
end
end
end
if not rec.trial then local fuel=tonumber(st.fuel and st.fuel[rec.grade])or 0
if(tonumber(st.stones)or 0)<fuel then
return false
end
end
if type(rec.infuse)=="table"and rec.infuse.pill then local owned=type(st.owned)=="table"and st.owned or{}if(tonumber(owned[rec.infuse.pill])or 0)<1 then
return false
end
end
return true
end
local function countCraftableRecipes(st,rec)if not canAffordAlchemyRecipe(st,rec)then return 0 end local herbs=type(st.herbs)=="table"and st.herbs or{}
 local maxN=99
if type(rec.cost)=="table"then
for hId,need in pairs(rec.cost)do local n=tonumber(need)or 0
if n>0 then
maxN=math.min(maxN,math.floor((tonumber(herbs[hId])or 0)/n))end
end
end
if not rec.trial then local fuel=tonumber(st.fuel and st.fuel[rec.grade])or 0
if fuel>0 then
maxN=math.min(maxN,math.floor((tonumber(st.stones)or 0)/fuel))end
end
return math.max(0,maxN)end
local function respectsBreakthroughReserve(st,rec,bRec)if type(bRec)~="table"or type(bRec.cost)~="table"or type(rec)~="table"or type(rec.cost)~="table"then
return true
end local herbs=type(st.herbs)=="table"and st.herbs or{}for hId,bNeed in pairs(bRec.cost)do local rNeed=tonumber(rec.cost[hId])or 0
if rNeed>0 then local have=tonumber(herbs[hId])or 0
if(have-rNeed)<(tonumber(bNeed)or 0)then
return false
end
end
end
return true
end
local function pickAlchemyRecipe(ac,st)if not ac or type(st)~="table"or type(st.alchemy)~="table"then return nil,false,0 end local lv=math.max(1,tonumber(st.alchemy.level)or 1)if st.alchemy.ready==true then
 local bRec=ac.RecipeById and ac.RecipeById["B"..lv]if bRec and canAffordAlchemyRecipe(st,bRec)then
return bRec.id,true,1
end
return nil,false,0
end local needXp=tonumber(st.alchemy.need)or 0 local intoXp=tonumber(st.alchemy.into)or 0 local reservePct=(lv>=10)and 0.45 or 0.72 local bReserve=(lv<14 and needXp>0 and intoXp>=needXp*reservePct)and(ac.RecipeById and ac.RecipeById["B"..lv])or nil local infuseByGrade={[1]={"IJade","IIce"},[2]={"ILightning","IFire"},[4]={"IMystic"},[6]={"IFortune"},}local prefPhys=(state.endgameStatMode=="Physique")
 local laneOrder=prefPhys and{"P","Q","D"}or{"Q","P","D"}if lv>=10 then local dlCnt=tonumber(st.herbs and st.herbs.DragonLingzhi)or 0 local slCnt=tonumber(st.herbs and st.herbs.SnowLotus)or 0
if slCnt>dlCnt then
laneOrder={"P","Q","D"}elseif dlCnt>slCnt then
laneOrder={"Q","P","D"}end
end local minGrade=math.max(1,lv-2)for g =lv,minGrade,-1 do
if lv>=11 and g>=10 and g<lv then continue end
if st.open and st.open[g]==true then local infList=infuseByGrade[g]if infList then
for _,infId in ipairs(infList)do local iRec=ac.RecipeById and ac.RecipeById[infId]if iRec and canAffordAlchemyRecipe(st,iRec)and(not bReserve or respectsBreakthroughReserve(st,iRec,bReserve))then
return iRec.id,false,countCraftableRecipes(st,iRec)end
end
end
for _,pfx in ipairs(laneOrder)do local rec=ac.RecipeById and ac.RecipeById[pfx..g]if rec and canAffordAlchemyRecipe(st,rec)and(not bReserve or respectsBreakthroughReserve(st,rec,bReserve))then
return rec.id,false,countCraftableRecipes(st,rec)end
end
end
end
return nil,false,0
end
local function collectAlchemyPillEntries(pillsTbl)local out={}if type(pillsTbl)~="table"then return out end
for k,v in pairs(pillsTbl)do
if type(k)=="string"and(tonumber(v)or 0)>0 then
table.insert(out,{key=k,count=tonumber(v)or 1})elseif type(v)=="table"and type(v.key)=="string"then local c=tonumber(v.count)or tonumber(v.n)or 1
if c>0 then
table.insert(out,{key=v.key,count=c,recipe=v.recipe,quality=v.quality,traits=v.traits})end
end
end
return out
end
local function ensureAlchemyPouchRoom(ac,st,minFree,dryRun)if not ac or type(st)~="table"or type(st.pills)~="table"then return 0,nil end local entries=collectAlchemyPillEntries(st.pills)
 local totalKinds=#entries local maxStacks=tonumber(ac.Tuning and ac.Tuning.MaxStacks)or 80 local triggerAt=maxStacks-(minFree or 4)if totalKinds<triggerAt then return 0,nil end local cands={}for _,p in ipairs(entries)do
if type(p)=="table"and type(p.key)=="string"then local rId,qual,traits=p.recipe,tonumber(p.quality),p.traits
if(not rId or not qual)and type(ac.parseKey)=="function"then local okK,pr,pq,pt=pcall(ac.parseKey,p.key)if okK and pr then
rId=rId or pr
qual=qual or tonumber(pq)traits=traits or pt
end
end local rec=rId and ac.RecipeById and ac.RecipeById[rId]local isLost=(rec==nil)local isProtected=(not isLost)and(rec.shelf==true
or(type(rId)=="string"and rId:sub(1,1)=="S")or((tonumber(rec.grade)or 0)>=14 and(qual or 1)>=9))local eff=(rId and type(ac.effect)=="function")and select(2,pcall(ac.effect,rId,qual or 1,traits or ""))or nil local mult=(type(eff)=="table"and tonumber(eff.mult))or 1 local gr=(rec and tonumber(rec.grade))or 1
table.insert(cands,{key=p.key,recipe=tostring(rId or "?"),count=math.max(1,tonumber(p.count)or 1),isLost=isLost,mult=mult,grade=gr,qual=qual or 1,protected=isProtected==true,})end
end
table.sort(cands,function(a,b)if a.protected~=b.protected then return not a.protected end
if a.isLost~=b.isLost then return a.isLost end local aG14,bG14=(a.grade>=14),(b.grade>=14)if aG14~=bG14 then return not aG14 end local aOne,bOne=(a.count==1),(b.count==1)if aOne~=bOne then return aOne end
if a.grade~=b.grade then return a.grade<b.grade end
if a.count~=b.count then return a.count<b.count end
if a.mult~=b.mult then return a.mult<b.mult end
return a.qual<b.qual
end)local targetFree=maxStacks-(minFree or 4)-2 local needDrop=math.max(0,totalKinds-targetFree)if dryRun then
return needDrop,cands[1]end local dropped=0
for i =1,#cands do
if dropped>=needDrop then break end local c=cands[i]if c.protected then break end local cleared,usedN,method=false,0,"use"if c.isLost then
method="discard"cleared=invokeAlchemy("Discard",c.key)==true
elseif c.count<=5 then
for _u =1,c.count do local okU=invokeAlchemy("Use",c.key)if okU then
usedN+=1
task.wait(0.18)else
break
end
end
cleared=(usedN>=c.count)end
if cleared then
dropped+=1 local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT","ALCHEMY_DISCARD",{method=method,recipe=c.recipe,grade=c.grade,mult=c.mult,count=c.count,left=totalKinds-dropped,})end
task.wait(0.15)end
end
if dropped>0 then
state._alchemySnapAt=0
state._alchemyPouchBlockedUntil=0
end
return dropped,cands[1]end
local function findAlchemyCauldronPos()local okCS,cs=pcall(function()return game:GetService("CollectionService")end)
 local _,_,hrp=getChar()local curPos=hrp and hrp.Position or nil
if okCS and cs then local bestPos,bestD=nil,math.huge
for _,inst in ipairs(cs:GetTagged("AlchemyStation"))do
if inst:IsDescendantOf(workspace)then local p=inst:IsA("BasePart")and inst.Position
or(inst:IsA("Model")and inst:GetPivot().Position)if p then local d=curPos and(p-curPos).Magnitude or 0
if d<bestD then bestD=d;bestPos=p end
end
end
end
if bestPos then return bestPos end
end local cst=workspace:FindFirstChild("CauldronStation")if cst then local root=cst:FindFirstChild("Root")if root and root:IsA("BasePart")then return root.Position end local okP,cf=pcall(function()return cst:GetPivot()end)if okP and typeof(cf)=="CFrame"then return cf.Position end
end
if not isSectBaseServer()then
return Vector3.new(-1100,143.1,610)end
return nil
end
local function hasReadyAlchemyCauldronWork(forceCheck)if not R.AlchemyRequest or not state.autoAlchemy or not state.autoAlchemyRefine then return false end local st=getAlchemyStateCached(forceCheck==true,25)
 local ac=getAlchemyConfig()if not st or not ac then return false end local fn=st.furnaceNext
if type(fn)=="table"and(tonumber(st.stones)or 0)>=(tonumber(fn.stones)or math.huge)and(tonumber(st.herbs and st.herbs.LotusSeed)or 0)>=(tonumber(fn.seeds)or math.huge)then
return true
end local recId,isTrial,cnt=pickAlchemyRecipe(ac,st)if not recId then return false end
if not isTrial and os.clock()<(state._alchemyPouchBlockedUntil or 0)then return false end
if isTrial or forceCheck or state.alchemyOnlyMode then return true end local _,_,hrp=getChar()
 local cPos=findAlchemyCauldronPos()if hrp and cPos and(hrp.Position-cPos).Magnitude<=220 then
return cnt>=1
end
return cnt>=2
end
local function runAlchemyCauldronCycle(forceVisit)if not R.AlchemyRequest then return false end
if not forceVisit and(not state.autoAlchemy or not state.autoAlchemyRefine)then return false end
if not isSectBaseServer()and(isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true)then return false end
if not forceVisit and os.clock()-(state.lastAlchemyCheck or 0)<35 then return false end local ac=getAlchemyConfig()
 local st=getAlchemyStateCached(true,0)if not ac or type(st)~="table"then
state.lastAlchemyCheck=os.clock()return false
end local fn=st.furnaceNext local canUpgradeFurnace=type(fn)=="table"and(tonumber(st.stones)or 0)>=(tonumber(fn.stones)or math.huge)and(tonumber(st.herbs and st.herbs.LotusSeed)or 0)>=(tonumber(fn.seeds)or math.huge)local firstRec,isFirstTrial,firstCnt=pickAlchemyRecipe(ac,st)local wantShelf=(state.autoAlchemyShelf==true)and((tonumber(st.alchemy and st.alchemy.level)or 1)>=10)local wantJadeShop=(state.autoAlchemyJadeShop==true)
if not forceVisit and not canUpgradeFurnace and not firstRec and not wantShelf and not wantJadeShop then
state.lastAlchemyCheck=os.clock()return false
end
if not forceVisit and not canUpgradeFurnace and not isFirstTrial and not state.alchemyOnlyMode and firstCnt<2 then local _,_,hrp0=getChar()local cPos0=findAlchemyCauldronPos()if not(hrp0 and cPos0 and(hrp0.Position-cPos0).Magnitude<=220)then
state.lastAlchemyCheck=os.clock()return false
end
end local cPos=findAlchemyCauldronPos()if not cPos then
state.lastAlchemyCheck=os.clock()return false
end local prevStatus=state.statusText local _,_,hrp=getChar()if not hrp or(hrp.Position-cPos).Magnitude>16 then
state.statusText="Alchemy: Traveling to Cauldron..."if isInSectBaseNow()then local gBr=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.walkSectBaseBridgeRoute
if gBr then
pcall(gBr,true,function()return not state.running or not state.autoQuest end)end local _,humC,hrpC=getChar()if humC and hrpC and(hrpC.Position-cPos).Magnitude>12 then
 local tWalk=os.clock()while state.running and state.autoQuest and isInSectBaseNow()and os.clock()-tWalk<6 do local _,h2,r2=getChar()if not h2 or not r2 or(r2.Position-cPos).Magnitude<=10 then break end
h2:MoveTo(cPos)task.wait(0.1)end
end
else
if isInSmithyNow()then pcall(ensureSmithyState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end local wallEx,groundEx=buildNavExcludes()local standPos=pickClearApproachPos(cPos,5.5,wallEx,groundEx,Vector3.new(0,0,1))if not travelTo(standPos,function()return not state.running or not state.autoQuest
or lp:GetAttribute("InFallenRift")==true
end)then
state.statusText=prevStatus
state.lastAlchemyCheck=os.clock()return false
end
if isFlyingNow()then pcall(ensureFlight,false)end
end
end
st=getAlchemyStateCached(true,0)if not st then
state.statusText=prevStatus
state.lastAlchemyCheck=os.clock()return false
end
if type(st.refining)=="table"and st.refining.session then
playAlchemyRefineSession(ac,st.refining,function()return not state.autoQuest end)st=getAlchemyStateCached(true,0)or st
end local didWork=false
if type(st.furnaceNext)=="table"and(tonumber(st.stones)or 0)>=(tonumber(st.furnaceNext.stones)or math.huge)and(tonumber(st.herbs and st.herbs.LotusSeed)or 0)>=(tonumber(st.furnaceNext.seeds)or math.huge)then local okU,uMsg=invokeAlchemy("Upgrade")if okU then
didWork=true
st=getAlchemyStateCached(true,0)or st
end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT","ALCHEMY_FURNACE",{ok=okU,tier=st.furnace,msg=(not okU)and tostring(uMsg or ""):sub(1,50)or nil})end
end
if ensureAlchemyPouchRoom(ac,st,4,false)>0 then
st=getAlchemyStateCached(true,0)or st
end local maxCrafts=(isSectBaseServer()or forceVisit)and 10 or 5
for _ =1,maxCrafts do
if not state.running or not state.autoQuest then break end
if not isSectBaseServer()and lp:GetAttribute("InFallenRift")==true then break end
if ensureAlchemyPouchRoom(ac,st,2,false)>0 then
st=getAlchemyStateCached(true,0)or st
end local recId,isTrial=pickAlchemyRecipe(ac,st)if not recId then break end local rT0=os.clock()local okB,bMsg,sess=invokeAlchemy("Begin",recId)local beginAnchor=os.clock()local beginRttMs=math.floor((beginAnchor-rT0)*1000)if not okB or type(sess)~="table"then local msgLow=tostring(bMsg or ""):lower()if msgLow:find("satchel",1,true)or msgLow:find("full",1,true)or msgLow:find("80",1,true)then
state._alchemyPouchBlockedUntil=os.clock()+180
end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT","ALCHEMY_REFINE",{recipe=recId,trial=isTrial,ok=false,msg=tostring(bMsg or ""):sub(1,60)})end
break
end local okPlay,res,pErr,pStats=playAlchemyRefineSession(ac,sess,function()return not state.autoQuest or(not isSectBaseServer()and lp:GetAttribute("InFallenRift")==true)end,beginAnchor,beginAnchor-rT0)if okPlay then didWork=true end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT",isTrial and "ALCHEMY_TRIAL"or "ALCHEMY_REFINE",{recipe=recId,ok=okPlay,purity=type(res)=="table"and res.purity or nil,quality=type(res)=="table"and res.quality or nil,won=type(res)=="table"and type(res.trial)=="table"and res.trial.won or nil,perf=pStats and pStats.perf or nil,good=pStats and pStats.good or nil,miss=pStats and pStats.miss or nil,missInfo=pStats and pStats.missInfo or nil,fireSc=pStats and pStats.fireSc or nil,
maxRttMs=math.max(beginRttMs,(pStats and pStats.maxRttMs)or 0),sec=math.floor((os.clock()-rT0)*100)/100,err=pErr,})end
task.wait(0.25)st=getAlchemyStateCached(true,0)if not st then break end
end
if state.autoAlchemyJadeShop==true and st.starter~=true then local starterJade=tonumber(ac.Shop and ac.Shop.Starter and ac.Shop.Starter.jade)or 75
if(tonumber(st.jade)or 0)>=starterJade then local okSt=invokeAlchemy("BuyStarter")if okSt then
didWork=true
st=getAlchemyStateCached(true,0)or st
end
end
end
if state.autoAlchemyShelf==true then local lv=tonumber(st.alchemy and st.alchemy.level)or 1
if lv>=10 and type(ac.Shelf)=="table"then local topG=math.min(14,lv)local sh=ac.Shelf[topG]if sh and(tonumber(st.jade)or 0)>=(tonumber(sh.jade)or math.huge)then local hasShelf=false
for _,p in ipairs(collectAlchemyPillEntries(st.pills))do
if p.recipe==("S"..topG)or tostring(p.key or ""):find("S"..topG,1,true)then
hasShelf=true;break
end
end
if not hasShelf then local okSh=invokeAlchemy("BuyPill",topG)if okSh then
didWork=true
st=getAlchemyStateCached(true,0)or st
end
end
end
end
end
state.statusText=prevStatus
state.lastAlchemyCheck=os.clock()return didWork
end
local function pickBestPlantableSeed(ac,st,minGrade,growingCounts)if not ac or type(st)~="table"or type(st.seeds)~="table"then return nil end local floorG=tonumber(minGrade)or 1
 local lv=math.max(1,tonumber(st.alchemy and st.alchemy.level)or 1)local herbs=type(st.herbs)=="table"and st.herbs or{}local growing=growingCounts
if type(growing)~="table"then
growing={}local g=type(st.garden)=="table"and st.garden or nil local plots=type(g and g.plots)=="table"and g.plots or{}local unlocked=tonumber(g and g.unlocked)or 0 local nowSrv=workspace:GetServerTimeNow()for idx =1,unlocked do local p=plots[idx]or plots[tostring(idx)]if type(p)=="table"and p.open~=false then local hId=p.herb or p.seed or p.crop or p.id
if hId then local rem=tonumber(p.left)or tonumber(p.remaining)local isReady=(p.ready==true)or(rem~=nil and rem<=0)or(tonumber(p.readyAt)~=nil and tonumber(p.readyAt)<=nowSrv)if not isReady then
growing[hId]=(growing[hId]or 0)+1
end
end
end
end
end local neededSet={}local trialNeed={}local recById=ac.RecipeById
if type(recById)=="table"then
for _,pfx in ipairs({"B","Q","P","D"})do local rec=recById[pfx..lv]if type(rec)=="table"and type(rec.cost)=="table"then
for hId,amt in pairs(rec.cost)do local n=tonumber(amt)or 0
if n>0 and ac.HerbById and ac.HerbById[hId]and(type(ac.plantable)~="function"or ac.plantable(hId))then
neededSet[hId]=true
if pfx=="B"and st.alchemy and st.alchemy.ready==true then
trialNeed[hId]=n
end
end
end
end
end
end local bestId,bestUrgent,bestNeeded,bestGrade,bestEff,bestCnt=nil,false,false,-1,math.huge,-1
for seedId,cnt in pairs(st.seeds)do local sCnt=tonumber(cnt)or 0
if sCnt>0 and(type(ac.plantable)~="function"or ac.plantable(seedId))then local h=ac.HerbById and ac.HerbById[seedId]local g=(h and tonumber(h.grade))or 1
if g>=floorG then local isNeeded=(neededSet[seedId]==true)local eff=(tonumber(herbs[seedId])or 0)+(tonumber(growing[seedId])or 0)*8 local isUrgent=(trialNeed[seedId]~=nil)and(eff<trialNeed[seedId])local better=false
if not bestId then
better=true
elseif isUrgent~=bestUrgent then
better=isUrgent
elseif isNeeded~=bestNeeded then
better=isNeeded
elseif isNeeded then
if eff~=bestEff then
better=eff<bestEff
elseif g~=bestGrade then
better=g>bestGrade
elseif sCnt~=bestCnt then
better=sCnt>bestCnt
else
better=tostring(seedId)<tostring(bestId)end
else
if g~=bestGrade then
better=g>bestGrade
elseif eff~=bestEff then
better=eff<bestEff
elseif sCnt~=bestCnt then
better=sCnt>bestCnt
else
better=tostring(seedId)<tostring(bestId)end
end
if better then
bestId,bestUrgent,bestNeeded,bestGrade,bestEff,bestCnt=seedId,isUrgent,isNeeded,g,eff,sCnt
end
end
end
end
return bestId
end
local function hasPendingGardenWork(st,forceCheck)if not R.AlchemyRequest or not state.autoAlchemy or not state.autoAlchemyGarden then return false end local ac=getAlchemyConfig()st=st or getAlchemyStateCached(forceCheck==true,25)
 local g=type(st)=="table"and st.garden or nil
if not ac or type(g)~="table"or g.member~=true then return false end local gCfg=ac.Tuning and ac.Tuning.Garden or{}if state.autoAlchemyGardenMerit==true then
 local curLv=tonumber(g.level)or 0 local nextLv=(gCfg.Levels or{})[curLv+1]if nextLv and(tonumber(g.merit)or 0)>=(tonumber(nextLv.merit)or math.huge)then return true end local extras=gCfg.Extras or{}for _,exId in ipairs({"Scarecrow","Well"})do
 local ex=extras[exId]if ex and not(type(g.extras)=="table"and g.extras[exId]==true)and curLv>=(tonumber(ex.level)or 1)and(tonumber(g.merit)or 0)>=(tonumber(ex.merit)or math.huge)then
return true
end
end
end local lv=math.max(1,tonumber(st.alchemy and st.alchemy.level)or 1)local unlocked=tonumber(g.unlocked)or 0 local reserveSlots=(lv>=10)and unlocked or((lv>=4 and unlocked>=4)and((unlocked>=6)and 2 or 1)or 0)local usefulMinGrade=(lv>=10)and 10 or math.max(1,lv-2)local plots=type(g.plots)=="table"and g.plots or{}local hasWell=type(g.extras)=="table"and g.extras.Well==true local nowSrv=workspace:GetServerTimeNow()
 local hasHighSeed=pickBestPlantableSeed(ac,st,usefulMinGrade)~=nil local hasAnySeed=hasHighSeed or(pickBestPlantableSeed(ac,st,1)~=nil)local growingCnt,emptyCnt=0,0
for idx =1,unlocked do local p=plots[idx]or plots[tostring(idx)]if type(p)~="table"or p.open~=false then local hasCrop=type(p)=="table"and(p.herb~=nil or p.seed~=nil or p.crop~=nil or p.id~=nil)if not hasCrop then
emptyCnt+=1
else local rem=tonumber(p.left)or tonumber(p.remaining)local isReady=(p.ready==true)or(rem~=nil and rem<=0)or(tonumber(p.readyAt)~=nil and tonumber(p.readyAt)<=nowSrv)if isReady then return true end
if not hasWell and p.watered~=true then return true end
growingCnt+=1
end
end
end
if emptyCnt>0 and(hasHighSeed or(hasAnySeed and emptyCnt>reserveSlots))then
return true
end
if state.autoAlchemyGardenDew==true and growingCnt>0 and(tonumber(g.dewLeft)or 0)>0 then
return true
end
return false
end
local function getSectBaseRootPos()local sw=workspace:FindFirstChild("SectWorld")local sbId=tostring(lp:GetAttribute("InSectBase")or lp:GetAttribute("SectId")or "")if sw and sbId~=""then local sb=sw:FindFirstChild("SectBase_"..sbId)local rt=sb and sb:FindFirstChild("Root")if rt and rt:IsA("BasePart")then return rt.Position end
end local ev=findSectBaseExitVeilPos()return Vector3.new(ev.X,ev.Y-6.6,ev.Z-96)end
local function walkSectBaseBridgeRoute(toHerbIsle,stopCond)if not isInSectBaseNow()then return false end local r=getSectBaseRootPos()
 local _,_,hrp0=getChar()if not hrp0 then return false end
if not toHerbIsle and not(hrp0.Position.X<r.X-50 and hrp0.Position.Z<r.Z-50)then
return true
end
if toHerbIsle and(hrp0.Position.X<r.X-150 and hrp0.Position.Z<r.Z-150)then
return true
end local pts=toHerbIsle and{r+Vector3.new(0,3,66),r+Vector3.new(4,3,30),r+Vector3.new(-16,3,12),r+Vector3.new(-32,3,-32),r+Vector3.new(-56.6,3,-56.6),r+Vector3.new(-103.3,3,-103.3),r+Vector3.new(-135.1,3,-135.1),r+Vector3.new(-164.8,3,-164.8),r+Vector3.new(-178,3,-178),}or{r+Vector3.new(-164.8,3,-164.8),r+Vector3.new(-135.1,3,-135.1),r+Vector3.new(-103.3,3,-103.3),r+Vector3.new(-56.6,3,-56.6),r+Vector3.new(-32,3,-32),r+Vector3.new(-16,3,12),
r+Vector3.new(4,3,30),r+Vector3.new(0,3,66),}state.statusText=toHerbIsle and "SectBase: Crossing Bridge to HerbIsle..."or "SectBase: Crossing HerbIsle Bridge to Gate..."if isFlyingNow()then pcall(ensureFlight,false)end local startIdx,bestD=1,math.huge
for i,p in ipairs(pts)do local d=Vector2.new(hrp0.Position.X-p.X,hrp0.Position.Z-p.Z).Magnitude
if d<bestD then bestD=d;startIdx=i end
end local sideSign=1
for i =startIdx,#pts do local wp=pts[i]local tWp=os.clock()local lastP,stillAt=nil,tWp local sidestepPt,sidestepUntil=nil,0
while state.running and isInSectBaseNow()and os.clock()-tWp<12 do
if stopCond and stopCond()then return false end
touchLoopBeat()local _,hum,hrp=getChar()if not hum or not hrp or hum.Health<=0 then task.wait(0.2);continue end local nowS=os.clock()local d=Vector2.new(hrp.Position.X-wp.X,hrp.Position.Z-wp.Z).Magnitude
if d<=7.5 then break end
if not lastP or(hrp.Position-lastP).Magnitude>=1.8 then
lastP=hrp.Position;stillAt=nowS
elseif nowS-stillAt>=0.9 then
sideSign=-sideSign local fwd=Vector3.new(wp.X-hrp.Position.X,0,wp.Z-hrp.Position.Z)fwd=fwd.Magnitude>0.1 and fwd.Unit or Vector3.new(1,0,0)local rt=Vector3.new(-fwd.Z,0,fwd.X)*sideSign
sidestepPt=hrp.Position+rt*10-fwd*4
sidestepUntil=nowS+0.65
hum.Jump=true
stillAt=nowS
end
hum.WalkSpeed=math.max(hum.WalkSpeed,42)if sidestepPt and nowS<sidestepUntil then
hum:MoveTo(sidestepPt)else
sidestepPt=nil
hum:MoveTo(wp)end
task.wait(0.1)end
end
return true
end
local function enterInServerSectBase(stopCond)if isInSectBaseNow()then return true end
if isSectBaseServer()or not R.SectRequest then return false end local sectId=lp:GetAttribute("SectId")if not sectId or sectId==""then return false end local sw=workspace:FindFirstChild("SectWorld")if not sw then return false end
if lp:GetAttribute("InFallenRift")==true then return false end
if isInSmithyNow()then pcall(ensureSmithyState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end
if isFlyingNow()then pcall(ensureFlight,false)end
pcall(leaveStation)do local _,humPre,hrpPre=getChar()if humPre then pcall(function()humPre:UnequipTools()end)end
if hrpPre and hrpPre.Anchored then pcall(unstickAnchor,humPre,hrpPre)end
end local function findGateVeil()local tg=sw:FindFirstChild("TokenGate_"..tostring(lp.UserId))local tv=tg and tg:FindFirstChild("Veil")if tv and tv:IsA("BasePart")then return tv,true end local mg=sw:FindFirstChild("MountainGate_"..tostring(sectId))
 local mv=mg and mg:FindFirstChild("Veil")if mv and mv:IsA("BasePart")then return mv,false end
return nil,false
end local veil,isToken=findGateVeil()local nowSrv=workspace:GetServerTimeNow()local tokReady=tonumber(lp:GetAttribute("SectTokenReady"))or 0
if not isToken and nowSrv>=tokReady then local _,_,hrp0=getChar()if hrp0 then local okT,resT=safeInvoke(R.SectRequest,5.5,"token")if okT and type(resT)=="table"and resT.ok then local w0=os.clock()while os.clock()-w0<2.5 do
veil,isToken=findGateVeil()if isToken and veil then break end
task.wait(0.1)end
end
end
end
if not veil then return false end local prevStatus=state.statusText
state.statusText=isToken and "Sect Base: Stepping into Sect Token Gate..."or "Sect Base: Flying to Sect Mountain Gate..."local vPos=veil.Position local _,_,hrpCur=getChar()if hrpCur and(hrpCur.Position-vPos).Magnitude>22 then local appDir=(hrpCur.Position-vPos)appDir=Vector3.new(appDir.X,0,appDir.Z)appDir=appDir.Magnitude>0.1 and appDir.Unit or veil.CFrame.LookVector local appPos=vPos+appDir*16 local arrived=travelTo(appPos,function()
return not state.running or not state.autoQuest or isInSectBaseNow()or(stopCond and stopCond())or not veil.Parent
end)if isInSectBaseNow()then
state.statusText=prevStatus
return true
end
if not arrived or not veil.Parent then
state.statusText=prevStatus
return false
end
end
if isFlyingNow()then pcall(ensureFlight,false)end local tEnter=os.clock()local lastGoAt=0
while state.running and not isInSectBaseNow()and os.clock()-tEnter<10.0 do
if stopCond and stopCond()then break end
if not veil or not veil.Parent then break end
touchLoopBeat()local _,hum,hrp=getChar()if hum and hrp then local toVeil=veil.Position-hrp.Position local flatDist=Vector2.new(toVeil.X,toVeil.Z).Magnitude
if flatDist>2.5 then
hum:MoveTo(veil.Position)else local dir=veil.CFrame.LookVector local off=((math.floor((os.clock()-tEnter)*2)%2)==0)and(dir*4.5)or(-dir*4.5)hum:MoveTo(veil.Position+off)end
end local sgc=lp:FindFirstChild("PlayerGui")and lp.PlayerGui:FindFirstChild("SectGateChoice")local choiceOpen=sgc and sgc.Enabled==true
if(choiceOpen or(os.clock()-tEnter>=0.7))and(os.clock()-lastGoAt>=0.8)then
lastGoAt=os.clock()local okG,resG=safeInvoke(R.SectRequest,5.5,"gateGo","server")if sgc and sgc.Enabled then pcall(function()sgc.Enabled=false end)end
if okG and type(resG)=="table"and resG.ok then local wIn=os.clock()while not isInSectBaseNow()and os.clock()-wIn<3.5 do
task.wait(0.1)end
if isInSectBaseNow()then break end
end
end
task.wait(0.12)end
state.statusText=prevStatus
return isInSectBaseNow()end
local function runAlchemyGardenCycle(forceRun)if not R.AlchemyRequest then return false end
if not forceRun and(not state.autoAlchemy or not state.autoAlchemyGarden)then return false end
if not forceRun and os.clock()-(state.lastAlchemyGardenCheck or 0)<25 then return false end local ac=getAlchemyConfig()
 local st=getAlchemyStateCached(true,0)local g=type(st)=="table"and st.garden or nil
if not ac or type(g)~="table"or g.atBase~=true then
state.lastAlchemyGardenCheck=os.clock()return false
end local gCfg=ac.Tuning and ac.Tuning.Garden or{}local raised,harvested,planted,watered,dewed=0,0,0,0,0
if state.autoAlchemyGardenMerit==true then local levels=gCfg.Levels or{}for _ =1,5 do local curLv=tonumber(g.level)or 0 local nextLv=levels[curLv+1]if not nextLv or(tonumber(g.merit)or 0)<(tonumber(nextLv.merit)or math.huge)then break end local okR=invokeAlchemy("Raise",curLv+1)if not okR then break end
raised+=1
task.wait(0.25)st=getAlchemyStateCached(true,0)g=st and st.garden or g
end local extras=gCfg.Extras or{}for _,exId in ipairs({"Scarecrow","Well"})do local ex=extras[exId]local ownedEx=type(g.extras)=="table"and g.extras[exId]==true
if ex and not ownedEx and(tonumber(g.level)or 0)>=(tonumber(ex.level)or 1)and(tonumber(g.merit)or 0)>=(tonumber(ex.merit)or math.huge)then local okE=invokeAlchemy("BuyExtra",exId)if okE then
raised+=1
task.wait(0.25)st=getAlchemyStateCached(true,0)g=st and st.garden or g
end
end
end
end local plantedMix={}for _pass =1,10 do
if not state.running then break end local passAct=0 local unlocked=tonumber(g.unlocked)or 0 local plots=type(g.plots)=="table"and g.plots or{}local hasWell=type(g.extras)=="table"and g.extras.Well==true local nowSrv=workspace:GetServerTimeNow()local growingList={}local growingCounts={}local lvG=math.max(1,tonumber(st.alchemy and st.alchemy.level)or 1)
 local reserveSlots=(lvG>=10)and unlocked or((lvG>=4 and unlocked>=4)and((unlocked>=6)and 2 or 1)or 0)local usefulMinGrade=(lvG>=10)and 10 or math.max(1,lvG-2)local emptyRemaining=0
for idx0 =1,unlocked do local p0=plots[idx0]or plots[tostring(idx0)]if type(p0)~="table"or p0.open~=false then local h0=type(p0)=="table"and(p0.herb or p0.seed or p0.crop or p0.id)or nil
if not h0 then
emptyRemaining+=1
else local r0=tonumber(p0.left)or tonumber(p0.remaining)if(p0.ready==true)or(r0~=nil and r0<=0)or(tonumber(p0.readyAt)~=nil and tonumber(p0.readyAt)<=nowSrv)then
emptyRemaining+=1
else
growingCounts[h0]=(growingCounts[h0]or 0)+1
end
end
end
end
for idx =1,unlocked do local p=plots[idx]or plots[tostring(idx)]if type(p)=="table"and p.open==false then continue end local hasCrop=type(p)=="table"and(p.herb~=nil or p.seed~=nil or p.crop~=nil or p.id~=nil)if hasCrop then local rem=tonumber(p.left)or tonumber(p.remaining)local isReady=(p.ready==true)or(rem~=nil and rem<=0)or(tonumber(p.readyAt)~=nil and tonumber(p.readyAt)<=nowSrv)if isReady then local okH=invokeAlchemy("Harvest",idx)
if okH then
harvested+=1
passAct+=1
hasCrop=false
task.wait(0.2)st=getAlchemyStateCached(true,0)or st
g=st.garden or g
plots=type(g.plots)=="table"and g.plots or plots
end
end
end
if not hasCrop then local seedId=pickBestPlantableSeed(ac,st,usefulMinGrade,growingCounts)if not seedId and emptyRemaining>reserveSlots then
seedId=pickBestPlantableSeed(ac,st,1,growingCounts)end
if seedId then local okPl=invokeAlchemy("Plant",idx,seedId)if okPl then
planted+=1
passAct+=1
emptyRemaining=math.max(0,emptyRemaining-1)hasCrop=true
growingCounts[seedId]=(growingCounts[seedId]or 0)+1
plantedMix[seedId]=(plantedMix[seedId]or 0)+1
if type(st.seeds)=="table"then
st.seeds[seedId]=math.max(0,(tonumber(st.seeds[seedId])or 1)-1)end
task.wait(0.2)if not hasWell then local okW=invokeAlchemy("Water",idx)if okW then watered+=1;passAct+=1;task.wait(0.15)end
end local h=ac.HerbById and ac.HerbById[seedId]table.insert(growingList,{idx=idx,grade=(h and h.grade)or 1})end
end
else
if not hasWell and p.watered~=true then local okW=invokeAlchemy("Water",idx)if okW then watered+=1;passAct+=1;task.wait(0.15)end
end local hId=p.herb or p.seed or p.crop or p.id local h=hId and ac.HerbById and ac.HerbById[hId]table.insert(growingList,{idx=idx,grade=(h and h.grade)or 1})end
end local dewLeft=(state.autoAlchemyGardenDew==true)and(tonumber(g.dewLeft)or 0)or 0
if dewLeft>0 and #growingList>0 then
table.sort(growingList,function(a,b)return a.grade>b.grade end)for _,gPlot in ipairs(growingList)do
if dewLeft<=0 then break end local okDew=invokeAlchemy("Dew",gPlot.idx)if okDew then
dewed+=1
passAct+=1
dewLeft-=1
task.wait(0.22)end
end
end
if passAct==0 then break end
st=getAlchemyStateCached(true,0)g=type(st)=="table"and st.garden or nil
if not g or g.atBase~=true then break end
end
state._alchemySnapAt=0
state.lastAlchemyGardenCheck=os.clock()if raised+harvested+planted+watered+dewed>0 then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then local seedParts={}for kS,nS in pairs(plantedMix)do
table.insert(seedParts,tostring(kS).."x"..tostring(nS))end
table.sort(seedParts)pcall(gD,"ACT","ALCHEMY_GARDEN",{raised=raised,harvested=harvested,planted=planted,watered=watered,dewed=dewed,seeds=(#seedParts>0)and table.concat(seedParts,",")or nil,})end
return true
end
return false
end
local function visitSectBaseForGardenAndCauldron(forceVisit)if isSectBaseServer()then local didG=runAlchemyGardenCycle(forceVisit==true)local didC=runAlchemyCauldronCycle(forceVisit==true)return didG or didC
end
if not forceVisit and not hasPendingGardenWork(nil,false)then return false end
if not forceVisit and os.clock()-(state.lastAlchemyGardenCheck or 0)<30 then return false end
if not isInSectBaseNow()then
if not enterInServerSectBase(function()return not state.autoQuest end)then
state.lastAlchemyGardenCheck=os.clock()return false
end
end local didG=runAlchemyGardenCycle(true)local gEx=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.ensureSectBaseExit
if gEx and isInSectBaseNow()then
pcall(gEx,function()return not state.running or not state.autoQuest end)end
return didG
end
local function pickBestAlchemyPillForStat(statType,minMult)if not R.AlchemyRequest or not state.autoAlchemyUsePills then return nil end local ac=getAlchemyConfig()
 local st=getAlchemyStateCached(false,25)if not ac or type(st)~="table"or type(st.pills)~="table"then return nil end local best,bestMult=nil,tonumber(minMult)or 0
for _,p in ipairs(collectAlchemyPillEntries(st.pills))do
if type(p)=="table"and type(p.key)=="string"then local cnt=tonumber(p.count)or tonumber(p.n)or 1
if cnt>0 then local rId,qual,traits=p.recipe,tonumber(p.quality),p.traits
if(not rId or not qual)and type(ac.parseKey)=="function"then local okK,pr,pq,pt=pcall(ac.parseKey,p.key)if okK and pr then
rId=rId or pr
qual=qual or tonumber(pq)traits=traits or pt
end
end
if rId and type(ac.effect)=="function"then local okE,eff=pcall(ac.effect,rId,qual or 4,traits or "")if okE and type(eff)=="table"then local lane=tostring(eff.lane or "")local matches=(statType==nil)or(lane=="Both")or(lane==statType)local m=tonumber(eff.mult)or 0
if matches and m>bestMult then
bestMult=m
best={key=p.key,recipe=rId,mult=m,seconds=tonumber(eff.seconds)or 600,lane=lane}end
end
end
end
end
end
return best
end
local function runSectBaseSoloStep()state.questText="Sect Base Solo Mode (Update 2)"state.objText="Spirit Field + Herb Isle + Sect Cauldron"pcall(redeemKnownCodes,false)pcall(runAlchemyGardenCycle,false)if gatherNearbyAlchemyHerbs(true,false)then
task.wait(0.25)return
end
if runAlchemyCauldronCycle(false)then
task.wait(0.25)return
end local st=getAlchemyStateCached(false,25)local lv=tonumber(st and st.alchemy and st.alchemy.level)or 1 local gPlots=tonumber(st and st.garden and st.garden.unlocked)or 0 local gLv=tonumber(st and st.garden and st.garden.level)or 0
state.statusText=string.format("Sect Base Solo: Alch Lv.%d/14 | Garden Lv.%d (%d plots) | Waiting Herb Isle...",lv,gLv,gPlots)task.wait(1.5)end
local function needsAlchemyBossHunt(st,ac)if not isAlchemyAutoBossHuntActive()then return false,false,nil end
return true,true,"5 Great Alchemy Bosses (Essence/G10-14 Seeds)"end
local function runAlchemyFocusStep()state.questText="Alchemy Focus Mode (Rank 1->14)"state.objText="Wild Herbs + Garden + Boss Supplies -> Perfect Refine"pcall(rescueIfUnderground,nil)local gE=getgenv and getgenv().__TocEnv
if lp:GetAttribute("SoulProjected")==true and gE and gE.returnSoulToBody then
pcall(gE.returnSoulToBody,nil)end
if lp:GetAttribute("InFallenRift")==true and gE and gE.leaveFallenRiftNow then
pcall(gE.leaveFallenRiftNow,false)task.wait(0.4)return
end
if isInSmithyNow()then pcall(ensureSmithyState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end
if state.autoAlchemyGarden and hasPendingGardenWork(nil,false)then
if visitSectBaseForGardenAndCauldron(false)then
task.wait(0.2)return
end
end local st0=getAlchemyStateCached(false,20)local ac=getAlchemyConfig()local dailyG=tonumber(st0 and st0.daily and st0.daily.gathers)or 0 local hardCap=tonumber(ac and ac.Tuning and ac.Tuning.Gather and ac.Tuning.Gather.HardCap)or 300 local wildOn=isWildHerbGatherEnabledNow(st0)if wildOn and dailyG<hardCap and findNearestAlchemyHerb(420)~=nil then
if gatherNearbyAlchemyHerbs(false,true)then
task.wait(0.15)return
end
end
if hasReadyAlchemyCauldronWork(true)then
if runAlchemyCauldronCycle(true)then
task.wait(0.2)return
end
end local wantBoss,hiOnly,bossReason=needsAlchemyBossHunt(st0,ac)if wantBoss and gE and gE.huntOpBossDrops and os.clock()-(state.lastAlchemyBossCheck or 0)>=25 then
state.lastAlchemyBossCheck=os.clock()state.statusText="Alchemy Focus: Hunting "..tostring(bossReason or "Bosses").."..."state._alchemyBossForce="Great"local okH,killed=pcall(gE.huntOpBossDrops,true,false)state._alchemyBossForce=nil
if okH and killed==true then
state._alchemySnapAt=0
task.wait(0.25)return
end
end local _,hmA,hrpA=getChar()local curPos=hrpA and hrpA.Position or nil local inVilSafe=curPos~=nil and curPos.X>=-1218 and curPos.X<=-1052 and curPos.Z>=510 and curPos.Z<=685 local tooFarFromCauldron=curPos~=nil and(curPos-Vector3.new(-1100,143.1,610)).Magnitude>375
if curPos and(inVilSafe or tooFarFromCauldron)then
state.statusText="Alchemy Focus: Moving to Wild Meadow (Outside Safezone)..."pcall(travelTo,Vector3.new(-1100,134,780),function()if not state.running or not state.autoQuest or not state.alchemyOnlyMode then return true end
if not wildOn or dailyG>=hardCap then return false end local _,_,rCur=getChar()if rCur and(rCur.Position-Vector3.new(-1100,143.1,610)).Magnitude<=460 then
return findNearestAlchemyHerb(380)~=nil
end
return false
end)return
end
if isFlyingNow()then pcall(ensureFlight,false)end
if not isActivelyTraining()and hmA then local cA=lp.Character local toolA=cA and(cA:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering"))if toolA then
if toolA.Parent~=cA then pcall(function()hmA:EquipTool(toolA)end)end
pcall(function()toolA:Activate()end)end
end local st=getAlchemyStateCached(false,25)local aLv=tonumber(st and st.alchemy and st.alchemy.level)or 1 local aInto=tonumber(st and st.alchemy and st.alchemy.into)or 0 local aNeed=tonumber(st and st.alchemy and st.alchemy.need)or 0 local hLv=tonumber(st and st.herbalism and st.herbalism.level)or 1 local dG=tonumber(st and st.daily and st.daily.gathers)or dailyG
state.statusText=string.format("Alchemy Focus: Rank %d/14 (%d/%d) | Herb Lv.%d | Today %d/%d | Waiting Wild Herb...",aLv,aInto,aNeed,hLv,dG,hardCap)task.wait(0.6)end
local function isAlchemyDailyCappedIdle()local stA=getAlchemyStateCached(false,25)local ac=getAlchemyConfig()local dailyG=tonumber(stA and stA.daily and stA.daily.gathers)or 0 local hardCap=tonumber(ac and ac.Tuning and ac.Tuning.Gather and ac.Tuning.Gather.HardCap)or 300
if isWildHerbGatherEnabledNow(stA)and dailyG<hardCap then return false end
if state.autoAlchemyGarden and hasPendingGardenWork(nil,false)then return false end
if hasReadyAlchemyCauldronWork(true)then return false end
return true
end
local function patchWorldReadyClient()local rs=game:GetService("ReplicatedStorage")local mods=rs:FindFirstChild("Modules")local wrMs=mods and mods:FindFirstChild("WorldReady")if not wrMs then return false end local okR,wr=pcall(require,wrMs)if not okR or type(wr)~="table"or type(wr.wait)~="function"then return false end
if wr._tocPatchVer==2 then return true end
wr._origWait=wr._origWait or wr.wait local dirs={Vector3.new(1,0,0),Vector3.new(-1,0,0),Vector3.new(0,0,1),Vector3.new(0,0,-1)}local function supported(pos,rp,depth,spread,allowWater)local function floor(pt)local hit=workspace:Raycast(pt+Vector3.new(0,2,0),Vector3.new(0,-1,0)*(depth+2),rp)if hit and hit.Normal.Y>=0.35 then
if hit.Material==Enum.Material.Water then return allowWater end local inst=hit.Instance
if hit.Position.Y<pt.Y then
return inst==workspace.Terrain or inst.Anchored
end
end
return false
end
if not floor(pos)then return false end local cnt=0
for _,d in ipairs(dirs)do
if floor(pos+d*spread)then
cnt=cnt+1
if cnt>=2 then return true end
end
end
return false
end
wr.wait=function(a1)local opts=(type(a1)=="table")and a1 or{}local t0=os.clock()local char=lp.Character local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude
rp.RespectCanCollide=true
rp.IgnoreWater=(opts.dry==true)local travel=opts.travel local ownScr=nil local shown=false local okOut=false local lastTarget=nil local targetStart=t0 local groundSince=nil local lim=opts.limit or wr.CAP or 60 local gFor=wr.GROUND_FOR or 0.4 local sAfter=wr.SCREEN_AFTER or 0.8
while true do local now=os.clock()local el=now-t0
if el>=lim or lp.Character~=char then break end
if opts.cancelled and opts.cancelled()then break end local hrp=char and char:FindFirstChild("HumanoidRootPart")if not hrp then break end local target=opts.target or hrp.Position
if not lastTarget or(target-lastTarget).Magnitude>16 then
lastTarget=target
targetStart=now
groundSince=nil
end local near=(not opts.target)or(hrp.Position-target).Magnitude<=8
if not near and not opts.strict and not travel and el>=1.5 then
okOut=true
break
end
rp.FilterDescendantsInstances={char}rp.CollisionGroup=hrp.CollisionGroup local age=now-targetStart local spread=(age<1.5)and 5 or 0.8 local okG=near and supported(target,rp,opts.depth or 14,spread,not opts.dry)if near and not okG and not opts.strict and age>=5 then
okG=supported(target,rp,512,1,true)end
if okG then
groundSince=groundSince or now
if now-groundSince>=gFor then
okOut=true
break
end
else
groundSince=nil
end
if not travel and not shown and opts.screen~=false and el>=sAfter then
shown=true local tsM=mods:FindFirstChild("TravelScreen")local okT,tsT=pcall(function()return tsM and require(tsM)end)if okT and type(tsT)=="table"and type(tsT.show)=="function"then
 local okS,scr=pcall(tsT.show,{status=opts.status or "Returning"})ownScr=okS and scr or nil
end
end local scr=travel or ownScr
if scr and type(scr.setProgress)=="function"then
pcall(scr.setProgress,scr,okG and 0.9 or 0.65)end
task.wait(0.08)end
if ownScr then
pcall(ownScr.setProgress,ownScr,1)task.spawn(function()pcall(ownScr.finish,ownScr)end)end
return okOut
end
wr._tocPatchVer=2
return true
end
pcall(patchWorldReadyClient)
E.ensureAlchemyPouchRoom,E.enterInServerSectBase,E.findNearestAlchemyHerb,E.gatherNearbyAlchemyHerbs,E.getAlchemyConfig,E.getAlchemyStateCached,E.hasPendingGardenWork,E.hasReadyAlchemyCauldronWork=ensureAlchemyPouchRoom,enterInServerSectBase,findNearestAlchemyHerb,gatherNearbyAlchemyHerbs,getAlchemyConfig,getAlchemyStateCached,hasPendingGardenWork,hasReadyAlchemyCauldronWork
E.invokeAlchemy,E.isAlchemyDailyCappedIdle,E.isWildHerbGatherEnabledNow,E.needsAlchemyBossHunt,E.pickAlchemyRecipe,E.pickBestAlchemyPillForStat,E.pickBestPlantableSeed,E.playAlchemyRefineSession=invokeAlchemy,isAlchemyDailyCappedIdle,isWildHerbGatherEnabledNow,needsAlchemyBossHunt,pickAlchemyRecipe,pickBestAlchemyPillForStat,pickBestPlantableSeed,playAlchemyRefineSession
E.redeemKnownCodes,E.runAlchemyCauldronCycle,E.runAlchemyFocusStep,E.runAlchemyGardenCycle,E.runSectBaseSoloStep,E.solveAlchemyFirePresses,E.visitSectBaseForGardenAndCauldron,E.walkSectBaseBridgeRoute=redeemKnownCodes,runAlchemyCauldronCycle,runAlchemyFocusStep,runAlchemyGardenCycle,runSectBaseSoloStep,solveAlchemyFirePresses,visitSectBaseForGardenAndCauldron,walkSectBaseBridgeRoute

end)()
-- ===== part 13: toc_part13.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService=game:GetService("ReplicatedStorage"),game:GetService("RunService")
local BIS_SET_ORDER,BIS_SLOTS,R,SECT_HALL_LAND,SMITHY_FURNACE_POS,autoEquipBestRelics,buildNavExcludes,checkMerchantForManuals,collectReadyBosses,ensureCaveState=E.BIS_SET_ORDER,E.BIS_SLOTS,E.R,E.SECT_HALL_LAND,E.SMITHY_FURNACE_POS,E.autoEquipBestRelics,E.buildNavExcludes,E.checkMerchantForManuals,E.collectReadyBosses,E.ensureCaveState
local ensureFlight,ensurePathWeaponReady,ensureSmithyState,ensureYellowSpringsState,equipBestGearSet,findNearestAlchemyHerb,findSmithyPrompt,gatherSpiritWood,getAlchemyStateCached,getBiSProgressSummary=E.ensureFlight,E.ensurePathWeaponReady,E.ensureSmithyState,E.ensureYellowSpringsState,E.equipBestGearSet,E.findNearestAlchemyHerb,E.findSmithyPrompt,E.gatherSpiritWood,E.getAlchemyStateCached,E.getBiSProgressSummary
local getChar,getForgeGradeMap,getMobPos,getSectGateVeils,hasPendingGardenWork,hasReadyAlchemyCauldronWork,hasReadyOpBossHunt,hasSatisfiedBiSSlot,isAlchemyAutoBossHuntActive,isAlchemyDailyCappedIdle=E.getChar,E.getForgeGradeMap,E.getMobPos,E.getSectGateVeils,E.hasPendingGardenWork,E.hasReadyAlchemyCauldronWork,E.hasReadyOpBossHunt,E.hasSatisfiedBiSSlot,E.isAlchemyAutoBossHuntActive,E.isAlchemyDailyCappedIdle
local isAtPeakRealms,isBossSelected,isCavePos,isFallenRiftPos,isFlyingNow,isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough,isInsideSectGateVeil,isTravelScreenLoading=E.isAtPeakRealms,E.isBossSelected,E.isCavePos,E.isFallenRiftPos,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough,E.isInsideSectGateVeil,E.isTravelScreenLoading
local isWildHerbGatherEnabledNow,isYellowSpringsPos,leaveStation,lp,pickAlchemyRecipe,pickBestPlantableSeed,pickSafeBossGearSet,rayFloor,refreshForgeSnap,runAutoMining=E.isWildHerbGatherEnabledNow,E.isYellowSpringsPos,E.leaveStation,E.lp,E.pickAlchemyRecipe,E.pickBestPlantableSeed,E.pickSafeBossGearSet,E.rayFloor,E.refreshForgeSnap,E.runAutoMining
local runForgeUpgradeCycle,safeInvoke,state,touchLoopBeat,travelTo,triggerPrompt,unpackRemoteOk=E.runForgeUpgradeCycle,E.safeInvoke,E.state,E.touchLoopBeat,E.travelTo,E.triggerPrompt,E.unpackRemoteOk
local isFallenRiftOpenNow
local function hasUrgentUpdate1Work()if state.autoMendWeapon and state._wearUrgent~=nil then return true end
if state.autoBossTickets and os.clock()-(state.lastTicketCheck or 0)>=18 then return true end
if state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then return true end
if workspace:GetAttribute("GhostMarketOpen")~=true then
state._gmNightCleared=false
elseif state.autoGhostMarket and not state._gmNightCleared and os.clock()-(state.lastGhostMarketCheck or 0)>=90 then
return true
end
if state.autoWinterFortune and(tonumber(lp:GetAttribute("AuspiciousSnowEndsAt"))or 0)>workspace:GetServerTimeNow()then return true end local snwFn=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.isSoulNightWorkReady
if state.autoSoulCultivation and snwFn and snwFn()then return true end
if state.alchemyOnlyMode and lp:GetAttribute("InFallenRift")~=true and not isAlchemyDailyCappedIdle()then
return true
end
if state.autoAlchemy and not state.miningOnlyMode and lp:GetAttribute("InFallenRift")~=true then
if isWildHerbGatherEnabledNow(nil)and findNearestAlchemyHerb(185)~=nil then local stA=getAlchemyStateCached(false,45)local dG=tonumber(stA and stA.daily and stA.daily.gathers)or 0
if dG<150 then return true end
end
if state.autoAlchemyGarden and os.clock()-(state.lastAlchemyGardenCheck or 0)>=35 and hasPendingGardenWork(nil,false)then
return true
end
if state.autoAlchemyRefine and os.clock()-(state.lastAlchemyCheck or 0)>=35 and hasReadyAlchemyCauldronWork(false)then
return true
end
end
return false
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.hasUrgentUpdate1Work=hasUrgentUpdate1Work
gEnv.isWildHerbGatherEnabledNow=isWildHerbGatherEnabledNow
gEnv.isAlchemyDailyCappedIdle=isAlchemyDailyCappedIdle
gEnv.isBossSelected=isBossSelected
gEnv.isAlchemyAutoBossHuntActive=isAlchemyAutoBossHuntActive
gEnv.collectReadyBosses=collectReadyBosses
gEnv.pickBestPlantableSeed=pickBestPlantableSeed
gEnv.pickAlchemyRecipe=pickAlchemyRecipe
gEnv.gatherSpiritWood=gatherSpiritWood
gEnv.ensurePathWeaponReady=ensurePathWeaponReady
gEnv.equipBestGearSet=equipBestGearSet
gEnv.pickSafeBossGearSet=pickSafeBossGearSet
gEnv.getBiSProgressSummary=getBiSProgressSummary
end
end
local FORGE_STOCKPILE_TARGETS={SpiritSilk=50,SpiritWood=30,BeastHide=60,SpiritCoal=150,ChaosIronIngot=40,}
local PUPPET_HOLLOW_POS=Vector3.new(-24790,510,1265)
local BEAST_HIDE_FARM_POS=Vector3.new(-1000,62,274)
local function getForgeMatDeficits(snap)local s=snap or state._forgeSnap or refreshForgeSnap()local mats=(type(s)=="table"and type(s.materials)=="table")and s.materials or{}local qR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0 local silk=tonumber(mats.SpiritSilk)or 0 local wood=tonumber(mats.SpiritWood)or 0 local hide=tonumber(mats.BeastHide)or 0 local coal=tonumber(mats.SpiritCoal)or 0
 local chaosOre=tonumber(mats.PrimordialChaosOre)or 0 local chaosIngot=tonumber(mats.ChaosIronIngot)or 0 local deficits={}local canSmeltChaos=(chaosOre>=3 and coal>=1)if state.autoBiSForge and qR>=11 and type(s)=="table"and type(s.items)=="table"then local fcModD=ReplicatedStorage:FindFirstChild("Forging")and ReplicatedStorage.Forging:FindFirstChild("ForgeConfig")local okFCD,FCD=pcall(function()return fcModD and require(fcModD)end)
 local gMapD=(okFCD and type(FCD)=="table")and getForgeGradeMap(FCD)or{}local soulOnD=ReplicatedStorage:GetAttribute("SoulCultivationOn")==true local setCfgD=type(state.bisSetEnabled)=="table"and state.bisSetEnabled or{}local missingBiSSlot=false
for _,setKey in ipairs(BIS_SET_ORDER)do
if setCfgD[setKey]~=false and(setKey~="Soul"or soulOnD)then
for _,slotName in ipairs(BIS_SLOTS)do
if not hasSatisfiedBiSSlot(s.items,setKey,slotName,6,gMapD,5)then
missingBiSSlot=true
break
end
end
if missingBiSSlot then break end
end
end
if not missingBiSSlot then
return deficits,mats,canSmeltChaos
end
end local function push(id,have,target,prio,source)if have<target then
table.insert(deficits,{id=id,have=have,target=target,need=target-have,prio=prio,source=source})end
end
if silk<12 then
push("SpiritSilk",silk,FORGE_STOCKPILE_TARGETS.SpiritSilk,200,"PuppetHollow")else
push("SpiritSilk",silk,FORGE_STOCKPILE_TARGETS.SpiritSilk,130,"PuppetHollow")end
if wood<4 then
push("SpiritWood",wood,FORGE_STOCKPILE_TARGETS.SpiritWood,170,"SpiritTrees")else
push("SpiritWood",wood,FORGE_STOCKPILE_TARGETS.SpiritWood,100,"SpiritTrees")end
if hide<6 then
push("BeastHide",hide,FORGE_STOCKPILE_TARGETS.BeastHide,160,"SpiritWolf")else
push("BeastHide",hide,FORGE_STOCKPILE_TARGETS.BeastHide,80,"SpiritWolf")end
push("SpiritCoal",coal,FORGE_STOCKPILE_TARGETS.SpiritCoal,coal<15 and 180 or 70,"Mining")if qR<11 then local oreByTier={"BlackIronOre","ColdIronOre","FlameCopperOre","StarIronOre","ProfoundGoldOre"}local ingByTier={"BlackIronIngot","ColdIronIngot","FlameCopperIngot","StarIronIngot","ProfoundGoldIngot"}local tIdx=math.clamp(math.floor((qR+1)/2),1,5)
 local curIng=(tonumber(mats[ingByTier[tIdx]])or 0)+math.floor((tonumber(mats[oreByTier[tIdx]])or 0)/3)push(oreByTier[tIdx],curIng,25,110,"MiningTier"..tIdx)end
table.sort(deficits,function(a,b)return a.prio>b.prio end)return deficits,mats,canSmeltChaos
end
local function enterPuppetHollowFast(stopCond)local _,_,hrp=getChar()if hrp and isCavePos(hrp.Position)and not isYellowSpringsPos(hrp.Position)then
return true
end
if hrp and not isCavePos(hrp.Position)then
if ensureYellowSpringsState(true,stopCond)then
if ensureYellowSpringsState(false,stopCond)then local _,_,hrp2=getChar()if hrp2 and isCavePos(hrp2.Position)and not isYellowSpringsPos(hrp2.Position)then
return true
end
end
end
elseif hrp and isYellowSpringsPos(hrp.Position)then
if ensureYellowSpringsState(false,stopCond)then local _,_,hrp2=getChar()if hrp2 and isCavePos(hrp2.Position)and not isYellowSpringsPos(hrp2.Position)then
return true
end
end
end
return ensureCaveState(true,stopCond)end
local function farmSpiritSilk(targetCount,maxDurationSec,allowWhenPaused)targetCount=tonumber(targetCount)or FORGE_STOCKPILE_TARGETS.SpiritSilk
maxDurationSec=tonumber(maxDurationSec)or 105 local snap0=refreshForgeSnap()local startSilk=tonumber(snap0 and snap0.materials and snap0.materials.SpiritSilk)or 0
if startSilk>=targetCount then return false end
ensureSmithyState(false)local deadline=os.clock()+maxDurationSec local stopFn=function()if not state.running or(not allowWhenPaused and not state.autoQuest)or isInTrialOrBreakthrough()or os.clock()>=deadline then
return true
end
if not allowWhenPaused and(hasUrgentUpdate1Work()or(state.autoBossHunt and hasReadyOpBossHunt(true)))then
return true
end
return false
end
if not enterPuppetHollowFast(stopFn)then return false end
equipBestGearSet("Fortune",false)pcall(autoEquipBestRelics,"DropLuck",false)local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs
if not fightFn then return false end local curSilk=startSilk
 local lastCheck=os.clock()local didAny=false
while not stopFn()and curSilk<targetCount do
touchLoopBeat()local sliceEnd=math.min(deadline,os.clock()+18)fightFn({mobs={"PuppetMaster","CorpsePuppet"},inCave=true,gearSet="Fortune",preferOrigSword=true,targetPosition=PUPPET_HOLLOW_POS,scoreFn=function(m,d)local dist=tonumber(d)or 0 local mid=tostring(m:GetAttribute("MobId")or m.Name)if mid=="PuppetMaster"then return dist-500 end local mp=getMobPos(m)if mp and(mp-PUPPET_HOLLOW_POS).Magnitude<=150 then return dist-100 end
return dist+200
end,text=string.format("Farming SpiritSilk (%d/%d) [Fortune Set]",curSilk,targetCount),},function()return stopFn()or os.clock()>=sliceEnd
end,nil)didAny=true
if os.clock()-lastCheck>=10 or os.clock()>=sliceEnd then
lastCheck=os.clock()local sn=refreshForgeSnap()curSilk=tonumber(sn and sn.materials and sn.materials.SpiritSilk)or curSilk
if(state.autoBiSForge or state.autoForge)and(curSilk-startSilk)>=6 and curSilk>=6 then
break
end
end
end
return didAny
end
local function farmBeastHide(targetCount,maxDurationSec,allowWhenPaused)targetCount=tonumber(targetCount)or FORGE_STOCKPILE_TARGETS.BeastHide
maxDurationSec=tonumber(maxDurationSec)or 90 local snap0=refreshForgeSnap()local startHide=tonumber(snap0 and snap0.materials and snap0.materials.BeastHide)or 0
if startHide>=targetCount then return false end
ensureSmithyState(false)local deadline=os.clock()+maxDurationSec local stopFn=function()if not state.running or(not allowWhenPaused and not state.autoQuest)or isInTrialOrBreakthrough()or os.clock()>=deadline then
return true
end
if not allowWhenPaused and(hasUrgentUpdate1Work()or(state.autoBossHunt and hasReadyOpBossHunt(true)))then
return true
end
return false
end
if isInCaveNow()and not ensureCaveState(false,stopFn)then return false end
equipBestGearSet("Fortune",false)pcall(autoEquipBestRelics,"DropLuck",false)local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs
if not fightFn then return false end local curHide=startHide
 local didAny=false
while not stopFn()and curHide<targetCount do
touchLoopBeat()local sliceEnd=math.min(deadline,os.clock()+18)fightFn({mobs={"SpiritWolf"},inCave=false,gearSet="Fortune",preferOrigSword=true,targetPosition=BEAST_HIDE_FARM_POS,text=string.format("Farming BeastHide (%d/%d) [Fortune Set]",curHide,targetCount),},function()return stopFn()or os.clock()>=sliceEnd
end,nil)didAny=true local sn=refreshForgeSnap()curHide=tonumber(sn and sn.materials and sn.materials.BeastHide)or curHide
end
return didAny
end
local function runForgeMatGatherCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoGatherForgeMats)or not R.ForgeRequest or isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true then
return false
end
if not allowWhenPaused and hasUrgentUpdate1Work()then return false end local didAny=false
 local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and tonumber(lp.Stats.SpiritStones.Value)or 0 local nowC=os.clock()local supDue=(state.lastMerchantSuppliesAt or 0)==0
or((state.merchantSuppliesResetAt or 0)>0 and nowC>=state.merchantSuppliesResetAt and(nowC-(state.lastMerchantSuppliesAt or 0))>=35)or((nowC-(state.lastMerchantSuppliesAt or 0))>=480)if stones>=100000 and(supDue or(allowWhenPaused and(nowC-(state.lastMerchantSuppliesAt or 0))>=60))then
pcall(checkMerchantForManuals,true)end local deficits,mats,canSmeltChaos=getForgeMatDeficits(nil)if canSmeltChaos and(tonumber(mats.PrimordialChaosOre)or 0)>=3 and(tonumber(mats.SpiritCoal)or 0)>=1 then
if ensureSmithyState(true)then
travelTo(SMITHY_FURNACE_POS+Vector3.new(0,1.5,2.5))local fChk=refreshForgeSnap()if not(fChk and fChk.atFurnace==true)then local fp=findSmithyPrompt("Furnace")if fp then triggerPrompt(fp);task.wait(0.2)end
end local makeN=math.min(math.floor((tonumber(mats.PrimordialChaosOre)or 0)/3),tonumber(mats.SpiritCoal)or 0,50)if makeN>0 then
state.statusText=string.format("Pre-smelting %dx ChaosIronIngot...",makeN)if unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Smelt",6,makeN))then
didAny=true
refreshForgeSnap()end
end
ensureSmithyState(false)end
end
deficits,mats=getForgeMatDeficits(nil)local top=deficits[1]if top then
if top.id=="SpiritSilk"then
if farmSpiritSilk(top.target,105,allowWhenPaused)then didAny=true end
elseif top.id=="SpiritWood"then
if gatherSpiritWood(top.target,90)then didAny=true end
elseif top.id=="BeastHide"then
if farmBeastHide(top.target,90,allowWhenPaused)then didAny=true end
elseif top.id=="SpiritCoal"or tostring(top.source):find("Mining",1,true)then local minTier=tonumber(tostring(top.source):match("MiningTier(%d+)"))or 1
if runAutoMining(5,minTier,allowWhenPaused)then didAny=true end
end
end
if(state.autoBiSForge or state.autoForge)and(didAny or(tonumber(mats.SpiritSilk)or 0)>=2)then local okF,fRes=pcall(runForgeUpgradeCycle,allowWhenPaused)if okF and fRes==true then didAny=true end
end
return didAny
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.getForgeMatDeficits=getForgeMatDeficits
gEnv.runForgeMatGatherCycle=runForgeMatGatherCycle
end
end
local GHOST_MARKET_SAFE_ESSENTIALS={SummoningTalisman=105,SecretFragment=100,SealedMap=92,}
local GHOST_MARKET_DEMONIC_ESSENTIALS={BloodMoonIncense=115,GraveRobbersCoin=110,KarmicDebtTalisman=102,BloodSeaScripture=98,HeavenSeveringIncense=88,HeavenDefyingPill=84,FateStealingDice=82,HeavenDeceivingCharm=80,StolenRootEssence=78,}
local GHOST_MARKET_HARD_BLOCKED={BloodBurningPill=true,SoulDevouringPill=true,BloodTemperingStone=true,ReplicaOfTheNight=true,InkReplicaOfTheNight=true,GhostMask=true,PorcelainGhostMask=true,BloodyLedger=true,WashYourName=true,}
local function runSoulEchoBossHunt()local w1E=workspace:FindFirstChild("World1")local amE=w1E and w1E:FindFirstChild("MobSpawns")and w1E.MobSpawns:FindFirstChild("ActiveMobs")local gF=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.fightMobs
if not(amE and gF)then return false end local readyIn=math.max(0,(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)-workspace:GetServerTimeNow())
 local miniOk=os.clock()>=(state._soulMiniBossEchoAt or 0)local targets,hasMajor={},false local FALLBACK_ECHO_POS={AzureDragon=Vector3.new(1002,94,-60),SwordPatriarch=Vector3.new(1000,93,-124),SwordMasterBao=Vector3.new(1236,232,-232),GiftedSwordDisciple=Vector3.new(1001,79,107),YanluoKing=Vector3.new(-25420,526,480),WhiteImpermanence=Vector3.new(-25385,526,650),BlackImpermanence=Vector3.new(-25375,526,650),
BanditBossZheng=Vector3.new(14,115,-203),RogueSectLeader=Vector3.new(-214,103,-334),SpiritWolf=Vector3.new(-1006,66,275),}local YS_ECHO_ANCHOR=Vector3.new(-25351,532,672)local _,_,curEchoHrp=getChar()local curInYS=curEchoHrp~=nil and isYellowSpringsPos(curEchoHrp.Position)local function collectTargets(priMap,allowYS)for _,m in ipairs(amE:GetChildren())do local mid=tostring(m:GetAttribute("MobId")or "")local pri=priMap[mid]or 0
if pri>0 then local mh=m:FindFirstChildOfClass("Humanoid")local mp=(m:FindFirstChild("HumanoidRootPart")and m.HumanoidRootPart.Position)or FALLBACK_ECHO_POS[mid]local inYS=mp~=nil and isYellowSpringsPos(mp)local zoneOk=allowYS and inYS or(not allowYS and mp~=nil and mp.X<14000 and not isCavePos(mp))if mh and mh.Health>0 and mp and zoneOk and m:GetAttribute("RootedInWard")~=true then
table.insert(targets,{mob=m,hum=mh,id=mid,pos=mp,pri=pri,inYS=inYS})if pri>=2 then hasMajor=true end
end
end
end
end local clkH=(getgenv and getgenv().__TocEnv and getgenv().__TocEnv.getSoulClockHour and getgenv().__TocEnv.getSoulClockHour())or 12 local hasQR=tostring(lp:GetAttribute("SoulTalents")or ""):find("QuickReturn",1,true)~=nil local miniWindowOk=(clkH<(hasQR and 16.0 or 13.8))if curInYS then
collectTargets({YanluoKing=4},true)if miniOk and(hasMajor or(hasQR and miniWindowOk))then
collectTargets({WhiteImpermanence=1,BlackImpermanence=1},true)end
end
if #targets==0 then
collectTargets({AzureDragon=4,SwordPatriarch=3,SwordMasterBao=2},false)if miniOk and(hasMajor or(hasQR and miniWindowOk))then
collectTargets({GiftedSwordDisciple=1},false)end
end
if #targets==0 and not curInYS then
collectTargets({YanluoKing=4},true)if miniOk and(hasMajor or(hasQR and miniWindowOk))then
collectTargets({WhiteImpermanence=1,BlackImpermanence=1},true)end
end
if #targets==0 and hasQR and miniOk and miniWindowOk and readyIn<=40 then
collectTargets({BanditBossZheng=1,RogueSectLeader=1,SpiritWolf=1},false)end
if #targets==0 then return false end
table.sort(targets,function(a,b)return a.pri>b.pri end)
 local killed,miniDone,sweepEnd=0,false,os.clock()+105
state._pendingBossEchoQueue=state._pendingBossEchoQueue or{}local lastKillPos,swordKills,ysKills=nil,0,0
for _,t in ipairs(targets)do
if not state.running or not state.autoQuest or not state.soulOnlyFocusMode or os.clock()>=sweepEnd then break end
if t.pri==1 and miniDone then continue end
if t.mob.Parent and t.hum.Health>0 then
state.statusText="Soul-Only Echo Sweep: "..t.id.."..."local bEnd=math.min(sweepEnd,os.clock()+36)pcall(gF,{mobs={t.id},inCave=t.inYS==true,targetPosition=t.pos,gearSet="Combat",text="Soul Echo Boss: "..t.id,},function()return not state.running or not state.autoQuest or not state.soulOnlyFocusMode
or not t.mob.Parent or t.hum.Health<=0 or os.clock()>=bEnd
end,nil)if not t.mob.Parent or t.hum.Health<=0 then
killed+=1 local lpK=(t.mob.Parent and t.mob:FindFirstChild("HumanoidRootPart")and t.mob.HumanoidRootPart.Position)or t.pos
lastKillPos=lpK
if t.inYS then ysKills+=1
elseif t.pri>=2 or t.id=="GiftedSwordDisciple"then swordKills+=1 end
if t.pri==1 then
miniDone=true
state._soulMiniBossEchoAt=os.clock()+185
end
table.insert(state._pendingBossEchoQueue,{pos=lpK,id=t.id,exp=os.clock()+540,major=(t.pri>=2)})end
end
end
if killed>0 and lastKillPos then local anchorP=(ysKills>=1 and YS_ECHO_ANCHOR)or(swordKills>=1 and SECT_HALL_LAND)or lastKillPos
state._pendingBossEchoPos={pos=anchorP,exp=os.clock()+540,major=hasMajor}state.lastSoulCultCheck=0
return true
end
return false
end
local function getUnspentSoulTalentPoints()local total=tonumber(lp:GetAttribute("SoulTalentPoints"))or 0
if total<=0 then return 0 end local ownStr=tostring(lp:GetAttribute("SoulTalents")or "")
 local spent=0
for tok in ownStr:gmatch("[^,%s]+")do
if tok~=""then spent+=1 end
end
return math.max(0,total-spent)end
local function runGhostMarketBuyer(allowWhenPaused)if workspace:GetAttribute("GhostMarketOpen")~=true then
state._gmNightCleared=false
if not allowWhenPaused then return false end
end
if(not allowWhenPaused and not state.autoGhostMarket)or not R.GhostMarketRequest or isInTrialOrBreakthrough()then return false end
if lp:GetAttribute("SoulProjected")==true or lp:GetAttribute("InFallenRift")==true then return false end
if not allowWhenPaused and state._gmNightCleared then return false end
if not allowWhenPaused and os.clock()-(state.lastGhostMarketCheck or 0)<90 then return false end
state.lastGhostMarketCheck=os.clock()local function travelToGhostStall()local w1=workspace:FindFirstChild("World1")local gmPr=nil local gmF=w1 and w1:FindFirstChild("GhostMarket")if gmF then
gmPr=gmF:FindFirstChild("GhostMarketPrompt",true)or gmF:FindFirstChildWhichIsA("ProximityPrompt",true)end
if not gmPr and w1 then
for _,d in ipairs(w1:GetDescendants())do
if d:IsA("ProximityPrompt")and d.Enabled then local fn=d:GetFullName():lower()if fn:find("ghost",1,true)or fn:find("masked",1,true)then gmPr=d;break end
end
end
end
if gmPr and gmPr.Parent then
leaveStation()if isInCaveNow()then ensureCaveState(false)end local pos=gmPr.Parent:IsA("BasePart")and gmPr.Parent.Position or gmPr.Parent:GetPivot().Position
if travelTo(pos+Vector3.new(0,1.5,-3))then
task.wait(0.45)return true
end
end
return false
end local walkedInit=false local ok,sOk,rMsg,rData=safeInvoke(R.GhostMarketRequest,5.5,"GetState",nil,nil)local data=(type(rData)=="table"and rData)or(type(rMsg)=="table"and rMsg)if not(ok and sOk and type(data)=="table")then local msgStr=tostring(rMsg or ""):lower()if msgStr:find("far",1,true)or msgStr:find("stall",1,true)or msgStr:find("closer",1,true)or msgStr:find("near",1,true)or msgStr:find("slow",1,true)then
if travelToGhostStall()then
walkedInit=true
ok,sOk,rMsg,rData=safeInvoke(R.GhostMarketRequest,5.5,"GetState",nil,nil)data=(type(rData)=="table"and rData)or(type(rMsg)=="table"and rMsg)end
end
end
if not(ok and sOk and type(data)=="table")then local gDG0=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog local gSafe0=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSafeStr local rStr0=gSafe0 and gSafe0(rMsg,48)or "get_state_fail"if rStr0:lower():find("gone",1,true)or rStr0:lower():find("closed",1,true)or rStr0:lower():find("night",1,true)then
state._gmNightCleared=true
end
if gDG0 then pcall(gDG0,"ECON","SHOP_STATE",{shop="GhostMarket",walked=walkedInit,bought=0,offers=0,ok=false,reason=rStr0})end
return false
end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and tonumber(lp.Stats.SpiritStones.Value)or 0 local gmMode=state.ghostMarketBuyMode or((state.ghostMarketAllowDemonic==false)and "Safe"or "Essentials")local boughtAny=false local boughtCnt=0 local walkedToStall=walkedInit local offers={}local offerBuckets={type(data.forbidden)=="table"and data.forbidden.offers or nil,
type(data.curios)=="table"and data.curios.offers or nil,data.offers,}for _,bucket in ipairs(offerBuckets)do
if type(bucket)=="table"then
for _,o in ipairs(bucket)do
if type(o)=="table"and o.id and o.sell~=true and tostring(o.action or "Buy")=="Buy"and not GHOST_MARKET_HARD_BLOCKED[o.id]then local cur=tostring(o.currency or "")local curLo=cur:lower()local isSpiritStones=(cur=="SpiritStones"or cur=="Stones"or curLo:find("stone",1,true)~=nil)and(curLo:find("jade",1,true)==nil)local prio=nil
if gmMode=="All"then
prio=GHOST_MARKET_SAFE_ESSENTIALS[o.id]or GHOST_MARKET_DEMONIC_ESSENTIALS[o.id]or 50
elseif gmMode=="Essentials"then
prio=GHOST_MARKET_SAFE_ESSENTIALS[o.id]or GHOST_MARKET_DEMONIC_ESSENTIALS[o.id]or nil
else
prio=GHOST_MARKET_SAFE_ESSENTIALS[o.id]or nil
end
if(o.id=="HeavenDefyingPill"or o.id=="HeavenDeceivingCharm")and isAtPeakRealms and isAtPeakRealms()then
prio=nil
end
if isSpiritStones and prio then
table.insert(offers,{o=o,prio=prio})end
end
end
end
end
table.sort(offers,function(a,b)return a.prio>b.prio end)
 local hadFailedOffer=false local function invokeGhostBuy(actName,offerId,qty)local bOk,bSrv,bMsg
for attempt =1,3 do
task.wait(attempt==1 and 0.65 or 0.95)bOk,bSrv,bMsg=safeInvoke(R.GhostMarketRequest,5.5,actName,offerId,qty)if bOk and bSrv then return true,true,bMsg end local bm=tostring(bMsg or ""):lower()if not walkedToStall and(bm:find("far",1,true)or bm:find("stall",1,true)or bm:find("closer",1,true)or bm:find("near",1,true))then
walkedToStall=travelToGhostStall()if not walkedToStall then break end
elseif not(bm:find("slow",1,true)or bm:find("wait",1,true)or bm:find("fast",1,true)or bm:find("moment",1,true))then
break
end
end
return bOk,bSrv,bMsg
end
for _,entry in ipairs(offers)do local o=entry.o local left=tonumber(o.left)or 0 local price=tonumber(o.price)or math.huge
if left>0 and not o.blocked and price>0 and price<=stones then local buyQty=math.min(left,math.floor(stones/price))if buyQty>0 then local actName=o.action or "Buy"local bOk,bSrv,bMsg=invokeGhostBuy(actName,o.id,buyQty)local gDG=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if bOk and bSrv then
stones-=price*buyQty
boughtAny=true
boughtCnt+=buyQty
state.statusText=string.format("Ghost Market: Bought %dx %s",buyQty,tostring(o.displayName or o.name or o.id))if gDG then pcall(gDG,"ECON","SHOP_BUY",{shop="GhostMarket",id=tostring(o.id),qty=buyQty,price=price*buyQty,cur="SpiritStones",status=state.statusText})end
elseif buyQty>1 then local gotAny1=false local lastFailMsg=bMsg
for _ =1,buyQty do
if stones<price then break end local b1Ok,b1Srv,b1Msg=invokeGhostBuy(actName,o.id,1)if b1Ok and b1Srv then
stones-=price
boughtAny=true
boughtCnt+=1
gotAny1=true
state.statusText="Ghost Market: Bought "..tostring(o.displayName or o.name or o.id)if gDG then pcall(gDG,"ECON","SHOP_BUY",{shop="GhostMarket",id=tostring(o.id),qty=1,price=price,cur="SpiritStones",status=state.statusText})end
else
lastFailMsg=b1Msg
hadFailedOffer=true
break
end
end
if not gotAny1 then
hadFailedOffer=true local gSafeG=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSafeStr local fmStr=gSafeG and gSafeG(lastFailMsg,48)or "failed"if gDG then pcall(gDG,"ECON","SHOP_FAIL",{shop="GhostMarket",id=tostring(o.id),qty=buyQty,msg=fmStr,status="GhostMarket FAIL "..tostring(o.id)..": "..fmStr:sub(1,32)})end
end
else
hadFailedOffer=true local gSafeG2=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSafeStr local bmStr=gSafeG2 and gSafeG2(bMsg,48)or "failed"if gDG then pcall(gDG,"ECON","SHOP_FAIL",{shop="GhostMarket",id=tostring(o.id),qty=buyQty,msg=bmStr,status="GhostMarket FAIL "..tostring(o.id)..": "..bmStr:sub(1,32)})end
end
end
end
end
if walkedToStall or hadFailedOffer then local gDG2=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDG2 then pcall(gDG2,"ECON","SHOP_STATE",{shop="GhostMarket",walked=walkedToStall,bought=boughtCnt,offers=#offers,ok=not hadFailedOffer,reason=hadFailedOffer and "partial_fail"or "ok"})end
end
if hadFailedOffer then
state.lastGhostMarketCheck=os.clock()-65
else
state._gmNightCleared=true
end
return boughtAny
end
local function runWinterFortuneCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoWinterFortune)or not R.WinterRequest or isInTrialOrBreakthrough()then return false end local snowActiveNow=(tonumber(lp:GetAttribute("AuspiciousSnowEndsAt"))or 0)>workspace:GetServerTimeNow()
 local wCooldown=snowActiveNow and 4 or 45
if not allowWhenPaused and os.clock()-(state.lastWinterCheck or 0)<wCooldown then return false end
state.lastWinterCheck=os.clock()local okS,s1,s2,s3=safeInvoke(R.WinterRequest,5.5,"State")local snap=(type(s3)=="table"and s3)or(type(s2)=="table"and s2)or(type(s1)=="table"and s1)if not okS or type(snap)~="table"or snap.open==false then return false end local didAny=false
 local needClaim=(snap.bonusClaimed==false)and(allowWhenPaused or os.clock()-(state._lastWinterBonusTry or 0)>=600)if not needClaim and type(snap.dailies)=="table"then
for _,d in ipairs(snap.dailies)do
if type(d)=="table"and not d.claimed and(tonumber(d.progress)or 0)>=(tonumber(d.goal)or 1)then
needClaim=true;break
end
end
end
if not needClaim and type(snap.claimed)=="table"and(tonumber(snap.reached)or 0)>0 then
for ti =1,tonumber(snap.reached)do
if not snap.claimed["t"..ti]then needClaim=true;break end
end
end
if needClaim then
state._lastWinterBonusTry=os.clock()local cOk=safeInvoke(R.WinterRequest,5.5,"ClaimAll")if cOk then
didAny=true
state.statusText="Winter Fortune: Claimed Rewards"task.wait(0.25)local okS2,a1,a2,a3=safeInvoke(R.WinterRequest,5.5,"State")local snap2=(type(a3)=="table"and a3)or(type(a2)=="table"and a2)or(type(a1)=="table"and a1)if okS2 and type(snap2)=="table"then snap=snap2 end
end
end local snowEnds=tonumber(lp:GetAttribute("AuspiciousSnowEndsAt"))or 0 local rainActive=(type(snap.rain)=="table"and snap.rain.active==true)or snowEnds>workspace:GetServerTimeNow()if rainActive then local snowF=workspace:FindFirstChild("WinterSnowLocal")if snowF then
for _ =1,10 do
if not state.running then break end local bestPos,bestPr,bestD=nil,nil,math.huge local _,_,hrp=getChar()if not hrp then break end
for _,item in ipairs(snowF:GetChildren())do local pos=nil
pcall(function()pos=item:IsA("BasePart")and item.Position or item:GetPivot().Position end)if pos then local d=(pos-hrp.Position).Magnitude
if d<bestD then
bestD=d;bestPos=pos
bestPr=item:FindFirstChildWhichIsA("ProximityPrompt",true)end
end
end
if not bestPos then break end
leaveStation()state.statusText="Winter Fortune: Gathering Snow Lotus..."if travelTo(bestPos+Vector3.new(0,1.5,0))then
if bestPr and bestPr.Enabled then triggerPrompt(bestPr)else task.wait(0.25)end
didAny=true
else
break
end
end
end
end local petals=tonumber(snap.petals)or tonumber(lp:GetAttribute("WinterPetals"))or 0 local skillsOwned=type(snap.skillsOwned)=="table"and snap.skillsOwned or{}local bought=type(snap.bought)=="table"and snap.bought or{}local boughtToday=type(snap.boughtToday)=="table"and snap.boughtToday or{}local function tryBuyWinter(id,price)if petals<price then return false end local bOk,r1,r2=safeInvoke(R.WinterRequest,5.5,"Buy",{id=id})
 local gDW=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if bOk and(r1==true or(type(r1)=="table"and r1.ok~=false)or r2==true)then
petals-=price
didAny=true
state.statusText="Winter Shop: Bought "..id
if gDW then pcall(gDW,"ECON","SHOP_BUY",{shop="WinterShop",id=tostring(id),qty=1,price=price,cur="Petals",status=state.statusText})end
task.wait(0.3)return true
elseif gDW then local gSafeW=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSafeStr local wErr=gSafeW and gSafeW(type(r1)=="table"and r1 or(r2~=nil and r2 or r1),64)or "failed"pcall(gDW,"ECON","SHOP_FAIL",{shop="WinterShop",id=tostring(id),qty=1,msg=wErr,status="WinterShop FAIL: "..tostring(id)})end
return false
end
if not skillsOwned.WhiteDeerTreadsSnow then
if petals>=3000 then tryBuyWinter("WhiteDeerTreadsSnow",3000)end
return didAny
end
if not skillsOwned.RedPlumSnow and petals>=300 then tryBuyWinter("RedPlumSnow",300)end
if not skillsOwned.QiankunSack and petals>=7500 then tryBuyWinter("QiankunSack",7500)end
if(tonumber(boughtToday.RootToken)or 0)<1 and petals>=900 then tryBuyWinter("RootToken",900)end
if(tonumber(boughtToday.AptitudeToken)or 0)<1 and petals>=600 then tryBuyWinter("AptitudeToken",600)end
if(tonumber(boughtToday.FortunePill)or 0)<1 and petals>=250 then tryBuyWinter("FortunePill",250)end
for _ =(tonumber(boughtToday.MysticPill)or 0)+1,3 do
if petals<250 or not tryBuyWinter("MysticPill",250)then break end
end
for _ =(tonumber(boughtToday.LightningPill)or 0)+1,3 do
if petals<200 or not tryBuyWinter("LightningPill",200)then break end
end
return didAny
end
local FALLEN_RIFT_CENTER=Vector3.new(18000,1200,-4000)
local FALLEN_RIFT_MOBS={"AscendantBoundHeart","FallenImmortalAscendant","FallenImmortalGeneral","FallenImmortalCommander","FallenImmortalWarden","FallenImmortalGuard",}
local function isInFallenRiftNow()if isInSectBaseNow()then return false end
if lp:GetAttribute("InFallenRift")==true then return true end local _,_,hrp=getChar()return hrp~=nil and isFallenRiftPos(hrp.Position)end
local function getFallenRiftClockInfo()local srvNow=workspace:GetServerTimeNow()local phase=tostring(workspace:GetAttribute("FallenRiftPhase")or "")local opensAt=tonumber(workspace:GetAttribute("FallenRiftOpensAt"))or 0 local closesAt=tonumber(workspace:GetAttribute("FallenRiftClosesAt"))or 0
if phase==""then local frMod=ReplicatedStorage:FindFirstChild("FallenRift")and ReplicatedStorage.FallenRift:FindFirstChild("FallenRiftConfig")if frMod then local okC,cfg=pcall(require,frMod)if okC and type(cfg)=="table"and type(cfg.clock)=="function"then local okT,p,t1,t2=pcall(cfg.clock,srvNow)if okT and type(p)=="string"then
phase=p
if p=="Open"then
closesAt=tonumber(t1)or closesAt
else
opensAt=tonumber(t1)or opensAt
closesAt=tonumber(t2)or closesAt
end
end
end
end
end local isOpen=(phase=="Open")return{phase=phase~=""and phase or "Closed",open=isOpen,opensIn=(not isOpen and opensAt>srvNow)and math.max(0,math.floor(opensAt-srvNow))or 0,closesIn=(isOpen and closesAt>srvNow)and math.max(0,math.floor(closesAt-srvNow))or 0,}end
local function hasLiveFallenRiftBoss()local w1=workspace:FindFirstChild("World1")local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")if not am then return false,nil end local bestPri,bestId=0,nil
for _,m in ipairs(am:GetChildren())do local mid=tostring(m:GetAttribute("MobId")or "")local pri=(mid=="AscendantBoundHeart"and 3)or(mid=="FallenImmortalAscendant"and 2)or(mid=="FallenImmortalGeneral"and 1)or 0
if pri>bestPri then local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if mh and mh.Health>0 and mp and isFallenRiftPos(mp)then
bestPri=pri
bestId=mid
end
end
end
return bestPri>0,bestId
end
local function isFallenRiftAllBossesDead()if hasLiveFallenRiftBoss()then return false end
return tostring(workspace:GetAttribute("FallenRiftAscendant")or "")=="Fallen"end
isFallenRiftOpenNow=function()if lp:GetAttribute("FallenRiftEligible")~=true then return false end
if isInFallenRiftNow()then return true end
if getFallenRiftClockInfo().open~=true then return false end
if not state.fallenRiftStayAfterBoss then
if isFallenRiftAllBossesDead()then return false end local curOpens=tonumber(workspace:GetAttribute("FallenRiftOpensAt"))or 0
if curOpens>0 and state._fallenRiftClearedOpensAt==curOpens then return false end
end
return true
end
local function leaveFallenRiftNow(allowWhenPaused)if not isInFallenRiftNow()then return true end
leaveStation()if(os.clock()-(state.lastHurtAt or 0)<4.5)or lp:GetAttribute("DangerKind")=="Mob"then
state.statusText="Fallen Rift: Clearing hurt-lock to leave..."local hlW=os.clock()while state.running and(allowWhenPaused or state.autoQuest)and isInFallenRiftNow()and os.clock()-hlW<4.8
and((os.clock()-(state.lastHurtAt or 0)<4.3)or lp:GetAttribute("DangerKind")=="Mob")do
touchLoopBeat()task.wait(0.2)end
end local req=R.FallenRiftRequest or(ReplicatedStorage:FindFirstChild("FallenRift")and ReplicatedStorage.FallenRift:FindFirstChild("Request"))if req then
pcall(safeInvoke,req,4.0,"Leave")local wtR=os.clock()while os.clock()-wtR<1.2 and isInFallenRiftNow()and state.running do
touchLoopBeat()task.wait(0.1)end
if not isInFallenRiftNow()then return true end
end local exitCf=workspace:GetAttribute("FallenRiftExitCFrame")local w1=workspace:FindFirstChild("World1")local wFr=w1 and w1:FindFirstChild("FallenRift")local exitPr=wFr and wFr:FindFirstChild("LeaveRift",true)if not(exitPr and exitPr:IsA("ProximityPrompt"))and wFr then local markers=wFr:FindFirstChild("Markers")local exObj=markers and markers:FindFirstChild("Exit")exitPr=exObj and exObj:FindFirstChildWhichIsA("ProximityPrompt",true)end
 local exitPos=nil
if exitPr and exitPr.Parent then local par=exitPr.Parent
exitPos=par:IsA("Attachment")and par.WorldPosition or(par:IsA("BasePart")and par.Position or(par:IsA("Model")and par:GetPivot().Position or nil))end
if not exitPos and typeof(exitCf)=="CFrame"then
exitPos=exitCf.Position
end
if exitPos then
state.statusText="Fallen Rift: Bosses dead, leaving Rift..."for attempt =1,3 do
if not state.running or not isInFallenRiftNow()then break end
travelTo(exitPos+Vector3.new(0,1.5,0),function()return not state.running or not isInFallenRiftNow()end,true,true)if not isInFallenRiftNow()then break end
if not(exitPr and exitPr.Parent)and wFr then
exitPr=wFr:FindFirstChild("LeaveRift",true)end
if exitPr and exitPr:IsA("ProximityPrompt")then
triggerPrompt(exitPr,function()return not isInFallenRiftNow()end)end local wtL=os.clock()while os.clock()-wtL<3.0 and isInFallenRiftNow()and state.running do
touchLoopBeat()task.wait(0.15)end
if not isInFallenRiftNow()then break end
if(os.clock()-(state.lastHurtAt or 0)<4.5)then task.wait(2.2)end
end
end
return not isInFallenRiftNow()end
local function runFallenRiftCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoFallenRift)or isInTrialOrBreakthrough()then return false end
if not isFallenRiftOpenNow()then return false end
leaveStation()if isFlyingNow()then pcall(ensureFlight,false)end
equipBestGearSet("Combat",false)pcall(autoEquipBestRelics,"DropLuck",false)if not isInFallenRiftNow()then local req=R.FallenRiftRequest or(ReplicatedStorage:FindFirstChild("FallenRift")and ReplicatedStorage.FallenRift:FindFirstChild("Request"))if not req then return false end
state.statusText="Fallen Rift: Crossing into Rift..."if(os.clock()-(state.lastHurtAt or 0)<4.5)or lp:GetAttribute("DangerKind")=="Mob"then
state.statusText="Fallen Rift: Clearing hurt-lock..."local hlWait=os.clock()while state.running and(allowWhenPaused or state.autoQuest)and os.clock()-hlWait<4.6
and((os.clock()-(state.lastHurtAt or 0)<4.3)or lp:GetAttribute("DangerKind")=="Mob")do
touchLoopBeat()task.wait(0.2)end
end
for attempt =1,5 do
if not state.running or(not allowWhenPaused and not state.autoQuest)then return false end
if isInFallenRiftNow()then break end local okE,r1,r2=safeInvoke(req,6.0,"Enter")local wt=os.clock()while os.clock()-wt<3.0 and not isInFallenRiftNow()and state.running do
touchLoopBeat()task.wait(0.15)end
if isInFallenRiftNow()then break end local msg=tostring(r2 or r1 or ""):lower()if msg:find("closed")or msg:find("eligible")then break end
if attempt<5 then
state.statusText="Fallen Rift: Waiting hurt-lock to enter..."task.wait(1.8)end
end
if not isInFallenRiftNow()then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"COMBAT","RIFT_ENTER_FAIL",{status=tostring(state.statusText or "")})end
return false
end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"COMBAT","RIFT_ENTER",{ok=true})end local wAnc=os.clock()while state.running and os.clock()-wAnc<6.0 do local _,_,hR=getChar()if hR and not hR.Anchored and not isTravelScreenLoading()then break end
touchLoopBeat();task.wait(0.12)end
end local didWork=false local riftT0=os.clock()local riftOres=0 local riftExitReason="server_closed"local riftDeadline=os.clock()+1200 local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs local ascSeenAliveAt=0
while state.running and(allowWhenPaused or state.autoQuest)and isInFallenRiftNow()and os.clock()<riftDeadline do
touchLoopBeat()local bossUp,bossId=hasLiveFallenRiftBoss()if bossUp and(bossId=="FallenImmortalAscendant"or bossId=="AscendantBoundHeart")then
ascSeenAliveAt=os.clock()end
if not state.fallenRiftStayAfterBoss and isFallenRiftAllBossesDead()then
if ascSeenAliveAt>0 and(os.clock()-ascSeenAliveAt)<9.0 then
state.statusText="Fallen Rift: Waiting Ascendant harvest drop..."local hEnd=ascSeenAliveAt+9.0
while state.running and(allowWhenPaused or state.autoQuest)and isInFallenRiftNow()and os.clock()<hEnd do
touchLoopBeat()task.wait(0.25)end
end local curOpens=tonumber(workspace:GetAttribute("FallenRiftOpensAt"))or 0
if curOpens>0 then state._fallenRiftClearedOpensAt=curOpens end
if leaveFallenRiftNow(allowWhenPaused)then
didWork=true
riftExitReason="cleared_bosses"break
end
end
if bossUp and fightFn then local riftBossHp=0 local amB=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")if amB then
for _,mb in ipairs(amB:GetChildren())do local mid=tostring(mb:GetAttribute("MobId")or "")if mid=="FallenImmortalAscendant"or mid=="FallenImmortalGeneral"then local mh=mb:FindFirstChildOfClass("Humanoid")if mh and mh.Health>0 and mh.MaxHealth>riftBossHp then riftBossHp=mh.MaxHealth end
end
end
end local riftBossGear=pickSafeBossGearSet(riftBossHp,3.0)equipBestGearSet(riftBossGear,false)pcall(autoEquipBestRelics,"DropLuck",false)local sliceEnd=os.clock()+120
fightFn({mobs={"AscendantBoundHeart","FallenImmortalAscendant","FallenImmortalGeneral"},inCave=false,ignoreGuardDanger=true,ignoreReadiness=true,keepBuffs=true,targetPosition=FALLEN_RIFT_CENTER,gearSet=riftBossGear,text="Fallen Rift Boss: "..tostring(bossId or "Fallen Immortal"),scoreFn=function(m,d)local mid=tostring(m:GetAttribute("MobId")or m.Name)local dist=tonumber(d)or 0
if mid=="AscendantBoundHeart"then return dist-20000 end
if mid=="FallenImmortalAscendant"then return dist-10000 end
if mid=="FallenImmortalGeneral"then return dist-8000 end
return dist
end,},function()if not state.running or(not allowWhenPaused and not state.autoQuest)or not isInFallenRiftNow()or os.clock()>=sliceEnd then
return true
end local stillBoss=hasLiveFallenRiftBoss()return not stillBoss
end,nil)didWork=true
else
if isFlyingNow()then pcall(ensureFlight,false)end local minedChaos=false local veinsF=workspace:FindFirstChild("StudioOnly_MiningVeins")if veinsF and R.MiningRequest then local bestV,bestD=nil,math.huge local _,_,hrp=getChar()for _,v in ipairs(veinsF:GetChildren())do local tier=tonumber(v:GetAttribute("Tier"))or 0 local left=tonumber(v:GetAttribute("Left"))or 0 local pr=v:FindFirstChildWhichIsA("ProximityPrompt",true)
if tier>=6 and left>0 and pr and pr.Enabled then local vp=v:IsA("BasePart")and v.Position or v:GetPivot().Position
if vp.X>14000 and hrp then local d=(vp-hrp.Position).Magnitude
if d<bestD then bestD=d;bestV={prompt=pr,pos=vp}end
end
end
end
if bestV then
state.statusText="Fallen Rift: Mining Primordial Chaos Ore..."if travelTo(bestV.pos+Vector3.new(0,1.5,-2.5),function()return not isInFallenRiftNow()or hasLiveFallenRiftBoss()or(not state.fallenRiftStayAfterBoss and isFallenRiftAllBossesDead())end,true,true)and not hasLiveFallenRiftBoss()and(state.fallenRiftStayAfterBoss or not isFallenRiftAllBossesDead())then
state._mineSession=nil
triggerPrompt(bestV.prompt)local wtM=os.clock()while os.clock()-wtM<3.0 and not state._mineSession and state.running and not hasLiveFallenRiftBoss()do task.wait(0.05)end local ms=state._mineSession
if ms and ms.session then
for sIdx =(ms.index or 1),5 do
if not state.running or ms.ended or hasLiveFallenRiftBoss()then break end
touchLoopBeat()local wt=((sIdx==(ms.index or 1))and(ms.lead or 0.9)or 1.0)+0.8
task.wait(wt)if ms.ended or hasLiveFallenRiftBoss()then break end
pcall(function()R.MiningRequest:InvokeServer("Strike",ms.session,sIdx,0.8)end)end
minedChaos=true
riftOres+=1
didWork=true
end
end
end
end
if not minedChaos and not hasLiveFallenRiftBoss()then
if fightFn then local fightEnd=os.clock()+18
fightFn({mobs=FALLEN_RIFT_MOBS,inCave=false,ignoreGuardDanger=true,ignoreReadiness=true,targetPosition=FALLEN_RIFT_CENTER,gearSet=pickSafeBossGearSet(0,3.0),text="Fallen Rift: Hunting Fallen Court",scoreFn=function(m,d)local mid=tostring(m:GetAttribute("MobId")or m.Name)local dist=tonumber(d)or 0
if mid=="AscendantBoundHeart"then return dist-20000 end
if mid=="FallenImmortalAscendant"then return dist-10000 end
if mid=="FallenImmortalGeneral"then return dist-8000 end
if mid=="FallenImmortalCommander"then return dist-5000 end
if mid=="FallenImmortalWarden"then return dist-3000 end
return dist-1000
end,},function()return not state.running or(not allowWhenPaused and not state.autoQuest)or not isInFallenRiftNow()or os.clock()>=fightEnd or hasLiveFallenRiftBoss()or(not state.fallenRiftStayAfterBoss and isFallenRiftAllBossesDead())end,nil)didWork=true
else
task.wait(0.5)end
end
end
end
if riftExitReason=="server_closed"then
if not state.running or(not allowWhenPaused and not state.autoQuest)then riftExitReason="paused"elseif os.clock()>=riftDeadline then riftExitReason="timeout"end
end
do local gDRx=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDRx then
pcall(gDRx,"COMBAT","RIFT_EXIT",{sec=math.floor((os.clock()-riftT0)*10)/10,ore=riftOres,stay=state.fallenRiftStayAfterBoss==true,reason=riftExitReason,})end
end
state.lastFallenRiftCheck=os.clock()return didWork
end
state._activeFerry=nil
state._soulEchoMap=state._soulEchoMap or{}state._activeSoulTrial=nil
if R.SoulCultEvent and R.SoulCultEvent:IsA("RemoteEvent")then
table.insert(state.conns,R.SoulCultEvent.OnClientEvent:Connect(function(kind,payload)if not state.running then return end
if kind=="ferry"and type(payload)=="table"and payload.id~=nil then local prev=state._activeFerry local wMap={}if type(payload.wraiths)=="table"then
for k,wr in pairs(payload.wraiths)do
if type(wr)=="table"and typeof(wr.pos)=="Vector3"then local wid=wr.id~=nil and wr.id or k
wMap[wid]=wr.pos
elseif typeof(wr)=="Vector3"then
wMap[k]=wr
end
end
end local isNewFerry=(not prev)or(prev.id~=payload.id)state._activeFerry={id=payload.id,pos=payload.pos,phase=payload.phase,gate=typeof(payload.gate)=="Vector3"and payload.gate or(prev and prev.id==payload.id and prev.gate or nil),wraiths=wMap,endsAt=tonumber(payload.endsAt)or(workspace:GetServerTimeNow()+120),startedAt=(not isNewFerry and prev.startedAt)or os.clock(),updatedAt=os.clock(),}if isNewFerry then local _,_,sHrp=getChar()
 local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SOUL","SOUL_FERRY_START",{id=tostring(payload.id),dist=(sHrp and typeof(payload.pos)=="Vector3")and math.floor((payload.pos-sHrp.Position).Magnitude)or-1,target=payload.pos,})end
end
elseif kind=="ferryEnd"and type(payload)=="table"then local prevF=state._activeFerry local durSec=(prevF and prevF.id==payload.id and prevF.startedAt)and(math.floor((os.clock()-prevF.startedAt)*10)/10)or-1
if prevF and prevF.id==payload.id then
state._activeFerry=nil
end local gainNum=tonumber(payload.gain)or 0 local outStr=tostring(payload.outcome or "unknown")local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SOUL","SOUL_FERRY_END",{id=tostring(payload.id or ""),outcome=outStr,gain=gainNum,sec=durSec,status=string.format("%s (+%d in %.1fs)",outStr,gainNum,durSec>=0 and durSec or 0),})end
if gainNum>0 then
state.statusText=string.format("Soul Ferried (%s): +%d Essence",outStr,gainNum)end
elseif kind=="wraith"and type(payload)=="table"and payload.id~=nil then
if state._activeFerry and type(state._activeFerry.wraiths)=="table"then
state._activeFerry.wraiths[payload.id]=nil
end
elseif kind=="echoes"and type(payload)=="table"then
state._soulEchoMap=state._soulEchoMap or{}state._soulEchoIgnore=state._soulEchoIgnore or{}local nowIgn=os.clock()for _,rid in ipairs(payload.remove or{})do
state._soulEchoMap[rid]=nil
end
for _,ec in ipairs(payload.add or{})do
if type(ec)=="table"and ec.id~=nil and typeof(ec.pos)=="Vector3"and(state._soulEchoIgnore[ec.id]or 0)<=nowIgn then
state._soulEchoMap[ec.id]={id=ec.id,pos=ec.pos,kind=ec.kind,exp=nowIgn+580}end
end
elseif kind=="echoHeard"and type(payload)=="table"then
if state._soulEchoMap and payload.id~=nil then
state._soulEchoMap[payload.id]=nil
end
if payload.id~=nil then
state._soulEchoIgnore=state._soulEchoIgnore or{}state._soulEchoIgnore[payload.id]=os.clock()+600
end
elseif kind=="trial"and type(payload)=="table"then
state._furnaceHolding=nil
state._activeSoulBeast=nil
state._activeSoulTrial={id=payload.id,body=typeof(payload.body)=="Vector3"and payload.body or nil,startedAt=os.clock(),}elseif kind=="trialEnd"then
state._activeSoulTrial=nil
state._activeSoulBeast=nil
if state._furnaceHolding~=nil then
state._furnaceHolding=nil
if R.SoulCultRequest then
task.spawn(function()pcall(function()R.SoulCultRequest:InvokeServer("FurnaceHold",false)end)end)end
end
elseif kind=="dive"or kind=="DiveStart"or(type(payload)=="table"and type(payload.thoughts)=="table")then
state._soulDiveSession=payload
if state.autoSoulCultivation and R.SoulCultRequest and type(payload)=="table"and type(payload.thoughts)=="table"then local startedAt=tonumber(payload.startedAt)or workspace:GetServerTimeNow()for _,th in ipairs(payload.thoughts)do
if type(th)=="table"and th.id~=nil and not th.dark then local tid=th.id local spawnWait=math.max(0.10,(startedAt+(tonumber(th.t0)or tonumber(th.at)or 0))-workspace:GetServerTimeNow()+0.22)task.delay(spawnWait,function()if state.running and state._soulDiveSession~=nil then
pcall(function()R.SoulCultRequest:InvokeServer("DiveCatch",tid)end)end
end)end
end
end
elseif kind=="diveEnd"or kind=="DiveEnd"then
state._soulDiveSession=nil
elseif kind=="gaze"and type(payload)=="table"and typeof(payload.pos)=="Vector3"then
state._activeSoulGaze={pos=payload.pos,radius=tonumber(payload.radius)or 40,endsAt=tonumber(ReplicatedStorage:GetAttribute("SoulGazeEndsAt"))or(workspace:GetServerTimeNow()+120),}elseif kind=="gazeEnd"then
state._activeSoulGaze=nil
elseif kind=="Thought"and type(payload)=="table"and payload.id~=nil and not payload.dark then
if state.autoSoulCultivation and R.SoulCultRequest then
task.delay(0.08,function()if state.running then pcall(function()R.SoulCultRequest:InvokeServer("DiveCatch",payload.id)end)end
end)end
elseif kind=="court"or kind=="CourtCue"or kind=="Court"then
if state.autoSoulCultivation and R.SoulCultRequest then
if type(payload)=="table"and tonumber(payload.t0)and tonumber(payload.speed)then local cNum=payload.court
state._courtToken=(state._courtToken or 0)+1 local myTok=state._courtToken local t0=tonumber(payload.t0)local spd=tonumber(payload.speed)or 0.6 local ph=tonumber(payload.phase)or 0 local lurch=tonumber(payload.lurch)or 0 local zone=tonumber(payload.zone)or 0.16 local dl=tonumber(payload.deadline)or(t0+7)task.spawn(function()while state.running and state._courtToken==myTok do local nowS=workspace:GetServerTimeNow()if nowS>=dl-0.12 then
pcall(function()R.SoulCultRequest:InvokeServer("CourtPress")end)break
end
if nowS>=t0+0.04 then local dt=nowS-t0 local ang=6.283185307179586*spd*dt+ph
if lurch>0 then ang=ang+lurch*2*math.sin(2.324778563656447*dt)end
if math.abs(math.sin(ang))<=zone*0.45 then
pcall(function()R.SoulCultRequest:InvokeServer("CourtPress")end)break
end
end
RunService.Heartbeat:Wait()end
end)else
task.delay(0.05,function()if state.running then pcall(function()R.SoulCultRequest:InvokeServer("CourtPress")end)end
end)end
end
elseif kind=="courtMark"then
state._courtToken=(state._courtToken or 0)+1
elseif kind=="beast"and type(payload)=="table"and typeof(payload.pos)=="Vector3"then local prevB=state._activeSoulBeast
state._activeSoulBeast={pos=payload.pos,touches=tonumber(payload.touches)or 0,hits=tonumber(payload.hits)or 0,endsAt=tonumber(payload.endsAt)or(workspace:GetServerTimeNow()+120),chargeUntil=(prevB and prevB.chargeUntil)or 0,chargeFrom=(prevB and prevB.chargeFrom)or payload.pos,}elseif kind=="beastWind"then
if state._activeSoulBeast then
state._activeSoulBeast.chargeUntil=os.clock()+1.85
state._activeSoulBeast.chargeFrom=state._activeSoulBeast.pos
else
state._activeSoulBeast={pos=nil,touches=0,hits=0,endsAt=workspace:GetServerTimeNow()+120,chargeUntil=os.clock()+1.85}end
elseif kind=="beastTouch"then
if state._activeSoulBeast then
state._activeSoulBeast.touches=tonumber(type(payload)=="table"and payload.touches)or((state._activeSoulBeast.touches or 0)+1)state._activeSoulBeast.chargeUntil=0
end
elseif(kind=="furnace"or kind=="Furnace")and type(payload)=="table"then
if state.autoSoulCultivation and R.SoulCultRequest then local heatV=tonumber(payload.heat or payload.pos or payload.value or 0.5)or 0.5 local lowV=tonumber(payload.low)local highV=tonumber(payload.high)local midV=(lowV and highV)and((lowV+highV)*0.5)or(tonumber(payload.center or payload.target or 0.5)or 0.5)local wantHold=state._furnaceHolding
if wantHold==nil then
wantHold=(heatV<midV)elseif heatV<midV-0.025 then
wantHold=true
elseif heatV>midV+0.025 then
wantHold=false
end
if wantHold~=state._furnaceHolding then
state._furnaceHolding=wantHold
task.spawn(function()pcall(function()R.SoulCultRequest:InvokeServer("FurnaceHold",wantHold)end)end)end
end
end
end))end
local SOUL_TALENT_PRIORITY={"Ferryman","KeenEars","QuickReturn","EyeSeeker","SteadyHeart","LongCord","StillSea"}
local SOUL_OPEN_PLAIN=Vector3.new(-1290,101,20)
local SOUL_UPGRADE_COSTS={500,750,1700,2500,7000,11000,17000,24000,120000,240000}
local SOUL_UPGRADE_TRACKS={"QiFlow","PhysiqueFlow","RootedBody"}
local function areAllSoulUpgradesMaxed()for _,tr in ipairs(SOUL_UPGRADE_TRACKS)do
if(tonumber(lp:GetAttribute("SoulUpgrade"..tr))or 0)<10 then return false end
end
return true
end
local function getNextSoulUpgradeBuy(essNow)local bestTr,bestCost=nil,math.huge
for _,tr in ipairs(SOUL_UPGRADE_TRACKS)do local lv=tonumber(lp:GetAttribute("SoulUpgrade"..tr))or 0
if lv<10 then local cost=SOUL_UPGRADE_COSTS[lv+1]or math.huge
if essNow>=cost and cost<bestCost then
bestCost=cost
bestTr=tr
end
end
end
return bestTr,bestCost
end
local function needsMoreSoulEssence(soulStage,ess,cap)if soulStage<6 then return cap<=0 or ess<cap end
return not areAllSoulUpgradesMaxed()end
local function isSoulDiveSupported()if state._soulDiveUnsupported then return false end local scMod=ReplicatedStorage:FindFirstChild("SoulCultivation")and ReplicatedStorage.SoulCultivation:FindFirstChild("Config")if scMod then
 local okC,cfg=pcall(require,scMod)if okC and type(cfg)=="table"and type(cfg.Trainings)=="table"then
for _,tr in pairs(cfg.Trainings)do
if type(tr)=="table"and tr.id=="Dive"then return true end
end
state._soulDiveUnsupported=true
return false
end
end
return false
end
local function getSafeDayEchoEnd(isMajor)if tostring(lp:GetAttribute("SoulTalents")or ""):find("QuickReturn",1,true)then return 16.3 end
return isMajor and 15.6 or 13.8
end
local function getSoulClockHour()local scMod=ReplicatedStorage:FindFirstChild("SoulCultivation")and ReplicatedStorage.SoulCultivation:FindFirstChild("Config")if scMod then local okC,cfg=pcall(require,scMod)if okC and type(cfg)=="table"and type(cfg.clock)=="function"then local okH,hr=pcall(cfg.clock,workspace:GetServerTimeNow())if okH and type(hr)=="number"then return hr end
end
end
return game:GetService("Lighting").ClockTime
end
local function isSoulNightNow()local hr=getSoulClockHour()return hr>=19.0 or hr<5.0
end
local function findMySoulBodyPos()local bodies=workspace:FindFirstChild("SoulBodies")if bodies then
for _,sb in ipairs(bodies:GetChildren())do local ow=tonumber(sb:GetAttribute("SoulOwner")or sb:GetAttribute("OwnerUserId"))if ow==lp.UserId or sb.Name==(lp.Name.."'s body")then local hrpB=sb:FindFirstChild("HumanoidRootPart")if hrpB and hrpB:IsA("BasePart")then return hrpB.Position end local okP,p=pcall(function()return sb:IsA("BasePart")and sb.Position or sb:GetPivot().Position end)if okP and typeof(p)=="Vector3"then return p end
end
end
end
return nil
end
do local soulNcSaved={}local soulNcOn=false
table.insert(state.conns,RunService.Stepped:Connect(function()local isProj=state.running and lp:GetAttribute("SoulProjected")==true local c=lp.Character
if not(isProj and c)then
if soulNcOn then
soulNcOn=false
for p,orig in pairs(soulNcSaved)do
if p and p.Parent then pcall(function()p.CanCollide=orig end)end
end
soulNcSaved={}end
return
end local nowStepped=os.clock()local wantNc=(state.soulNoclipSnap==true)and((isFlyingNow()and nowStepped<(state._soulSmartPhaseUntil or 0))or nowStepped<(state._soulSnapPhaseUntil or 0))if wantNc then
soulNcOn=true
for _,p in ipairs(c:GetDescendants())do
if p:IsA("BasePart")then
if soulNcSaved[p]==nil then soulNcSaved[p]=p.CanCollide end
if p.CanCollide then p.CanCollide=false end
end
end
elseif soulNcOn then
soulNcOn=false
for p,orig in pairs(soulNcSaved)do
if p and p.Parent then pcall(function()p.CanCollide=orig end)end
end
soulNcSaved={}local rStop=c:FindFirstChild("HumanoidRootPart")if rStop then local vStop=rStop.AssemblyLinearVelocity
if vStop.Y<0 then rStop.AssemblyLinearVelocity=Vector3.new(vStop.X,0,vStop.Z)end
end
end local hrpN=c:FindFirstChild("HumanoidRootPart")if hrpN then local pN=hrpN.Position local safeY=nil
if isYellowSpringsPos(pN)then
if pN.Y<508 then safeY=532 end
elseif isCavePos(pN)then
if pN.Y<475 then safeY=515 end
elseif pN.Y<12 then
safeY=42
end
if safeY then local vel=hrpN.AssemblyLinearVelocity local rotN=hrpN.CFrame-hrpN.CFrame.Position
hrpN.CFrame=CFrame.new(pN.X,safeY,pN.Z)*rotN
hrpN.AssemblyLinearVelocity=Vector3.new(vel.X,math.max(0,vel.Y),vel.Z)local gDR=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDR then pcall(gDR,"SOUL","SOUL_RESCUE",{mode="floor_rescue",fromY=math.floor(pN.Y),toY=safeY})end
end
end
end))end
local function trySoulShortSnap(targetPos,bodyPos,allowNearBody,snapMaxDist)if state.soulNoclipSnap~=true or lp:GetAttribute("SoulProjected")~=true or typeof(targetPos)~="Vector3"then return false end local nowS=os.clock()if nowS<(state._soulSnapBackoffUntil or 0)or nowS<(state._soulSnapNextAt or 0)then return false end local _,_,hrp=getChar()if not hrp then return false end local prevSnap=state._soulLastSnap
if prevSnap and(nowS-prevSnap.at)<=0.85 and(nowS-prevSnap.at)>=0.08 then
if(hrp.Position-prevSnap.to).Magnitude>18 and(hrp.Position-prevSnap.from).Magnitude<(prevSnap.to-prevSnap.from).Magnitude*0.5 then
state._soulSnapRbCount=((nowS-(state._soulSnapRbAt or 0))<=6 and(state._soulSnapRbCount or 0)or 0)+1
state._soulSnapRbAt=nowS
state._soulLastSnap=nil
if state._soulSnapRbCount>=2 then
state._soulSnapBackoffUntil=nowS+30
state._soulSnapRbCount=0
return false
end
end
end local maxD=snapMaxDist or 60 local dist=(targetPos-hrp.Position).Magnitude
if dist>maxD or dist<2.0 then return false end
if not allowNearBody and bodyPos and(targetPos-bodyPos).Magnitude<20 then return false end local landY=targetPos.Y
 local exS=buildNavExcludes()local fl=allowNearBody
and rayFloor(targetPos+Vector3.new(0,3.5,0),-10,exS)or rayFloor(targetPos+Vector3.new(0,10,0),-28,exS)if fl and fl.Material~=Enum.Material.Water and landY<fl.Position.Y+3.0 then
landY=fl.Position.Y+3.0
end local destP=Vector3.new(targetPos.X,landY,targetPos.Z)local fromP=hrp.Position
for _,vPos in ipairs(getSectGateVeils())do local hD=Vector2.new(destP.X-vPos.X,destP.Z-vPos.Z).Magnitude
if hD<24 and destP.Y>=vPos.Y-14 and destP.Y<vPos.Y+26 then
destP=Vector3.new(destP.X,vPos.Y+29,destP.Z)else local seg=Vector2.new(destP.X-fromP.X,destP.Z-fromP.Z)local l2=seg.X*seg.X+seg.Y*seg.Y
if l2>1e-4 then local ts=math.clamp(((vPos.X-fromP.X)*seg.X+(vPos.Z-fromP.Z)*seg.Y)/l2,0,1)local hMid=Vector2.new(fromP.X+seg.X*ts-vPos.X,fromP.Z+seg.Y*ts-vPos.Z).Magnitude local yMid=fromP.Y+(destP.Y-fromP.Y)*ts
if hMid<20 and yMid>=vPos.Y-14 and yMid<vPos.Y+24 then
return false
end
end
end
end
state._soulSnapPhaseUntil=nowS+0.10 local rot=hrp.CFrame-hrp.CFrame.Position
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.CFrame=CFrame.new(destP)*rot
state._soulSnapNextAt=nowS+0.16
state._soulLastSnap={from=fromP,to=destP,at=nowS}return true
end
local function returnSoulToBody(bodyPos)local fn=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.returnSoulToBody
if fn then return fn(bodyPos)end
return lp:GetAttribute("SoulProjected")~=true
end
local function findNearestLiveSoulEcho()if type(state._soulEchoMap)~="table"then return nil end local nowE=os.clock()
 local _,_,hrpE=getChar()local projNowE=(lp:GetAttribute("SoulProjected")==true)local curCaveE=hrpE~=nil and isCavePos(hrpE.Position)local curYSE=hrpE~=nil and isYellowSpringsPos(hrpE.Position)local bestEc,bestD=nil,math.huge
for eid,ec in pairs(state._soulEchoMap)do
if not ec or(ec.exp and ec.exp<=nowE)or typeof(ec.pos)~="Vector3"then
state._soulEchoMap[eid]=nil
elseif ec.pos.X<14000 and(not isCavePos(ec.pos)or isYellowSpringsPos(ec.pos))and not isInsideSectGateVeil(ec.pos)and((not projNowE)or(isCavePos(ec.pos)==curCaveE and isYellowSpringsPos(ec.pos)==curYSE))then local d=hrpE and(hrpE.Position-ec.pos).Magnitude or 0
if d<bestD then bestD=d;bestEc=ec end
end
end
return bestEc
end
local function hasActiveSoulGaze()local gz=state._activeSoulGaze
if type(gz)~="table"or typeof(gz.pos)~="Vector3"then return false end local srvEnd=tonumber(ReplicatedStorage:GetAttribute("SoulGazeEndsAt"))or gz.endsAt or 0
if srvEnd<=workspace:GetServerTimeNow()then
state._activeSoulGaze=nil
return false
end
return true
end
local function isSoulNightWorkReady()if not state.autoSoulCultivation or lp:GetAttribute("SoulCultivationUnlocked")~=true then return false end
if lp:GetAttribute("InFallenRift")==true then return false end local curTrial=tostring(lp:GetAttribute("SoulTrial")or "")if curTrial=="SeveredCord"or curTrial=="SoulFurnace"or curTrial=="TenCourts"or curTrial=="BeastAwakening"then return true end
if getUnspentSoulTalentPoints()>0 then return true end local soulStage=tonumber(lp:GetAttribute("SoulStage"))or 1
 local ess=tonumber(lp:GetAttribute("SoulEssence"))or 0 local cap=tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500 local nowSrv=workspace:GetServerTimeNow()local readyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0 local projReady=(lp:GetAttribute("SoulProjected")==true)or(nowSrv>=readyAt and os.clock()>=(state._soulNightCooldownUntil or 0))if soulStage>=6 and getNextSoulUpgradeBuy(ess)~=nil then return true end
if cap>0 and ess>=cap and(soulStage==1 or soulStage==3 or soulStage==4 or soulStage==5)then return projReady end local needEss=needsMoreSoulEssence(soulStage,ess,cap)if soulStage>=5 and needEss and hasActiveSoulGaze()then return true end
if soulStage>=3 and needEss and lp:GetAttribute("SoulProjected")~=true and isSoulDiveSupported()then local diveReadyAt=tonumber(lp:GetAttribute("SoulDiveReadyAt"))or 0
if nowSrv>=diveReadyAt and os.clock()>=(state._nextSoulDiveAt or 0)then return true end
end local clkH=getSoulClockHour()local pendE=state._pendingBossEchoPos local hasPendEcho=(pendE~=nil and os.clock()<(pendE.exp or 0)and not isInsideSectGateVeil(pendE.pos))local safeDayEchoWindow=(clkH>=5.0 and clkH<getSafeDayEchoEnd(hasPendEcho and pendE.major))if not((state.soulOnlyFocusMode or state.soulDualTask)and soulStage>=5 and clkH>=5.0 and clkH<18.2)then
if soulStage>=2 and needEss and projReady and safeDayEchoWindow and(findNearestLiveSoulEcho()~=nil or hasPendEcho)then
return true
end
end
if not isSoulNightNow()then return false end
if not needEss then return false end
return projReady
end
E.SOUL_OPEN_PLAIN,E.SOUL_TALENT_PRIORITY,E.areAllSoulUpgradesMaxed,E.findMySoulBodyPos,E.findNearestLiveSoulEcho,E.getFallenRiftClockInfo,E.getForgeMatDeficits,E.getNextSoulUpgradeBuy=SOUL_OPEN_PLAIN,SOUL_TALENT_PRIORITY,areAllSoulUpgradesMaxed,findMySoulBodyPos,findNearestLiveSoulEcho,getFallenRiftClockInfo,getForgeMatDeficits,getNextSoulUpgradeBuy
E.getSafeDayEchoEnd,E.getSoulClockHour,E.getUnspentSoulTalentPoints,E.hasActiveSoulGaze,E.hasUrgentUpdate1Work,E.isFallenRiftOpenNow,E.isSoulDiveSupported,E.isSoulNightNow=getSafeDayEchoEnd,getSoulClockHour,getUnspentSoulTalentPoints,hasActiveSoulGaze,hasUrgentUpdate1Work,isFallenRiftOpenNow,isSoulDiveSupported,isSoulNightNow
E.isSoulNightWorkReady,E.leaveFallenRiftNow,E.needsMoreSoulEssence,E.returnSoulToBody,E.runFallenRiftCycle,E.runForgeMatGatherCycle,E.runGhostMarketBuyer,E.runSoulEchoBossHunt=isSoulNightWorkReady,leaveFallenRiftNow,needsMoreSoulEssence,returnSoulToBody,runFallenRiftCycle,runForgeMatGatherCycle,runGhostMarketBuyer,runSoulEchoBossHunt
E.runWinterFortuneCycle,E.trySoulShortSnap=runWinterFortuneCycle,trySoulShortSnap

end)()
-- ===== part 14: toc_part14.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local MAX_SURFACE_RADIUS,R,SECT_HALL_LAND,SOUL_OPEN_PLAIN,SOUL_TALENT_PRIORITY,adjustTargetAvoidSectGates,areAllSoulUpgradesMaxed,autoEquipBestRelics,buildNavExcludes,diagLog=E.MAX_SURFACE_RADIUS,E.R,E.SECT_HALL_LAND,E.SOUL_OPEN_PLAIN,E.SOUL_TALENT_PRIORITY,E.adjustTargetAvoidSectGates,E.areAllSoulUpgradesMaxed,E.autoEquipBestRelics,E.buildNavExcludes,E.diagLog
local ensureCaveState,ensureFlight,ensureSmithyState,ensureYellowSpringsState,equipBestGearSet,findMySoulBodyPos,findNearestLiveSoulEcho,getChar,getFallenRiftClockInfo,getNextSoulUpgradeBuy=E.ensureCaveState,E.ensureFlight,E.ensureSmithyState,E.ensureYellowSpringsState,E.equipBestGearSet,E.findMySoulBodyPos,E.findNearestLiveSoulEcho,E.getChar,E.getFallenRiftClockInfo,E.getNextSoulUpgradeBuy
local getReplayCount,getSafeDayEchoEnd,getSoulClockHour,getUnspentSoulTalentPoints,hasActiveSoulGaze,hasFlightClearance,isActivelyTraining,isBossReplayReady,isCavePos,isFallenRiftOpenNow=E.getReplayCount,E.getSafeDayEchoEnd,E.getSoulClockHour,E.getUnspentSoulTalentPoints,E.hasActiveSoulGaze,E.hasFlightClearance,E.isActivelyTraining,E.isBossReplayReady,E.isCavePos,E.isFallenRiftOpenNow
local isFlyingNow,isInCaveNow,isInSmithyNow,isInTrialOrBreakthrough,isInsideSectGateVeil,isInsideSectHall,isSoulDiveSupported,isSoulNightNow,isSoulNightWorkReady,isYellowSpringsPos=E.isFlyingNow,E.isInCaveNow,E.isInSmithyNow,E.isInTrialOrBreakthrough,E.isInsideSectGateVeil,E.isInsideSectHall,E.isSoulDiveSupported,E.isSoulNightNow,E.isSoulNightWorkReady,E.isYellowSpringsPos
local leaveStation,lp,needsMoreSoulEssence,rayFloor,returnSoulToBody,runFallenRiftCycle,runGhostMarketBuyer,runWinterFortuneCycle,safeInvoke,setCombatAirAim=E.leaveStation,E.lp,E.needsMoreSoulEssence,E.rayFloor,E.returnSoulToBody,E.runFallenRiftCycle,E.runGhostMarketBuyer,E.runWinterFortuneCycle,E.safeInvoke,E.setCombatAirAim
local sphereCollidable,state,stepCombatAirSteer,syncReplayDay,touchLoopBeat,travelTo,triggerPrompt,trySoulShortSnap,unpackRemoteOk=E.sphereCollidable,E.state,E.stepCombatAirSteer,E.syncReplayDay,E.touchLoopBeat,E.travelTo,E.triggerPrompt,E.trySoulShortSnap,E.unpackRemoteOk
local function runSoulCultivationCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoSoulCultivation)or not R.SoulCultRequest or isInTrialOrBreakthrough()then return false end
if lp:GetAttribute("SoulCultivationUnlocked")~=true or lp:GetAttribute("InFallenRift")==true then return false end local activeTrialAttr=tostring(lp:GetAttribute("SoulTrial")or "")if activeTrialAttr=="SeveredCord"then
state.statusText="Soul Breakthrough: Walking Severed Cord back to body..."local scEnd=os.clock()+88
while state.running and tostring(lp:GetAttribute("SoulTrial")or "")=="SeveredCord"and os.clock()<scEnd do
touchLoopBeat()local bP=(state._activeSoulTrial and typeof(state._activeSoulTrial.body)=="Vector3"and state._activeSoulTrial.body)or findMySoulBodyPos()if bP then
travelTo(bP,function()return not state.running or tostring(lp:GetAttribute("SoulTrial")or "")~="SeveredCord"or os.clock()>=scEnd
end,true,true)end
task.wait(0.15)end
return true
elseif activeTrialAttr=="SoulFurnace"or activeTrialAttr=="TenCourts"then
state.statusText=(activeTrialAttr=="TenCourts")and "Soul Breakthrough: Facing the Ten Courts..."or "Soul Breakthrough: Tempering in Soul Furnace..."local sfEnd=os.clock()+((activeTrialAttr=="TenCourts")and 115 or 65)while state.running and tostring(lp:GetAttribute("SoulTrial")or "")==activeTrialAttr and os.clock()<sfEnd do
touchLoopBeat()task.wait(0.2)end
return true
elseif activeTrialAttr=="BeastAwakening"then local gBat=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.runBeastAwakeningTrial
if gBat then gBat()end
return true
elseif activeTrialAttr~=""then
return false
end local nightNow=isSoulNightNow()local soulStage=tonumber(lp:GetAttribute("SoulStage"))or 1 local pendNow=state._pendingBossEchoPos local hasPendNow=(pendNow~=nil and os.clock()<(pendNow.exp or 0))local hasDayWork=(soulStage>=2 and(findNearestLiveSoulEcho()~=nil or hasPendNow))or(soulStage>=3 and isSoulDiveSupported()and workspace:GetServerTimeNow()>=(tonumber(lp:GetAttribute("SoulDiveReadyAt"))or 0)and os.clock()>=(state._nextSoulDiveAt or 0))
or(soulStage>=5 and hasActiveSoulGaze())local minGap=(nightNow or lp:GetAttribute("SoulProjected")==true or hasDayWork)and 2 or 35
if not allowWhenPaused and os.clock()-(state.lastSoulCultCheck or 0)<minGap then return false end
state.lastSoulCultCheck=os.clock()local repAttr=tonumber(lp:GetAttribute("Reputation"))or 0 local snap={path=(repAttr<0 and "Demonic")or(repAttr>0 and "Righteous")or "Neutral"}local didAny=false local tPts=getUnspentSoulTalentPoints()if tPts>0 then local ownT=tostring(lp:GetAttribute("SoulTalents")or "")for _,tid in ipairs(SOUL_TALENT_PRIORITY)do
if tPts<=0 then break end
if not ownT:find(tid,1,true)then local tOk,tRes=safeInvoke(R.SoulCultRequest,4.5,"PickTalent",tid)if tOk and(tRes==true or(type(tRes)=="table"and tRes.ok~=false))then
tPts-=1
didAny=true
state.statusText="Soul Talent: "..tid
task.wait(1.1)end
end
end
end local cap=tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500 local ess=tonumber(lp:GetAttribute("SoulEssence"))or tonumber(snap.essence)or 0 local needMoreEss=needsMoreSoulEssence(soulStage,ess,cap)if soulStage>=5 and needMoreEss and hasActiveSoulGaze()and(allowWhenPaused or state.soulOnlyFocusMode or not(state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()))then local gz=state._activeSoulGaze
if gz and typeof(gz.pos)=="Vector3"then
equipBestGearSet("Soul",false)if isInSmithyNow()then ensureSmithyState(false)end
if isInCaveNow()then ensureCaveState(false)end local bodyAnchorG=gz.pos+Vector3.new(28,1.5,0)local projGazeOk=(lp:GetAttribute("SoulProjected")==true)if not projGazeOk then
state.statusText="Soul Cultivation: Moving to Xuanmu's Gaze..."if travelTo(bodyAnchorG,function()return not state.running or(not allowWhenPaused and not state.autoQuest)or not hasActiveSoulGaze()end)then
if R.SoulRequest and workspace:GetServerTimeNow()>=(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)then local cG,hG=getChar()if cG and hG and not isActivelyTraining()then
if isFlyingNow()then pcall(ensureFlight,false)end local tG=cG:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering")if tG then
if tG.Parent~=cG then pcall(function()hG:EquipTool(tG)end)end
pcall(function()tG:Activate()end)local wtG=os.clock()while os.clock()-wtG<2.2 and not isActivelyTraining()and state.running do task.wait(0.1)end
end
end
if isActivelyTraining()then
unpackRemoteOk(safeInvoke(R.SoulRequest,5.5,"Project"))local wtP=os.clock()while os.clock()-wtP<2.5 and lp:GetAttribute("SoulProjected")~=true and state.running do task.wait(0.08)end
if lp:GetAttribute("SoulProjected")==true then task.wait(1.45);projGazeOk=true end
end
end
end
end local gzT0=os.clock()local gzEss0=tonumber(lp:GetAttribute("SoulEssence"))or 0 local gzDead=os.clock()+125
while state.running and(allowWhenPaused or state.autoQuest)and hasActiveSoulGaze()and os.clock()<gzDead do
touchLoopBeat()if not allowWhenPaused and not state.soulOnlyFocusMode and state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then break end local _,gHum,gHrp=getChar()local gBody=findMySoulBodyPos()if gHrp and gHum then local flatG=Vector3.new(gHrp.Position.X-gz.pos.X,0,gHrp.Position.Z-gz.pos.Z).Magnitude
if flatG>math.max(10,(gz.radius or 40)-10)then
state.statusText="Soul Cultivation: Entering Xuanmu's Gaze..."local tgtG=gz.pos+Vector3.new(0,1.5,0)if gBody and(tgtG-gBody).Magnitude<18 then tgtG=gz.pos+Vector3.new(-14,1.5,0)end
if lp:GetAttribute("SoulProjected")==true and state.soulNoclipSnap==true then
if not trySoulShortSnap(tgtG,gBody,false,60)then local dvG=tgtG-gHrp.Position
if state.autoFlight and(dvG.Magnitude>16 or math.abs(dvG.Y)>4)then
if not isFlyingNow()then pcall(ensureFlight,true)end
if isFlyingNow()then local steerG=adjustTargetAvoidSectGates(gHrp.Position,tgtG,true)local toG=steerG-gHrp.Position
setCombatAirAim(toG.Magnitude>0.3 and toG.Unit or nil)stepCombatAirSteer(gHrp,gHum,steerG,3.5,nil,42)else
gHum.WalkSpeed=math.max(gHum.WalkSpeed,46)gHum:MoveTo(tgtG)end
else
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
gHum.WalkSpeed=math.max(gHum.WalkSpeed,46)gHum:MoveTo(tgtG)end
end
else
travelTo(tgtG,function()return not state.running or not hasActiveSoulGaze()end)end
else
if isFlyingNow()then pcall(ensureFlight,false)end
state.statusText=string.format("Soul Cultivation: In Xuanmu's Gaze (%d Ess)...",tonumber(lp:GetAttribute("SoulEssence"))or 0)end
end
task.wait(0.35)end
if lp:GetAttribute("SoulProjected")==true and not isSoulNightNow()then
returnSoulToBody(nil)end
diagLog("SOUL","SOUL_GAZE_END",{ok=projGazeOk==true,sec=math.floor((os.clock()-gzT0)*10)/10,essDelta=math.max(0,(tonumber(lp:GetAttribute("SoulEssence"))or gzEss0)-gzEss0),})didAny=true
end
end
ess=tonumber(lp:GetAttribute("SoulEssence"))or ess
needMoreEss=needsMoreSoulEssence(soulStage,ess,cap)local clkNowS=getSoulClockHour()local safeDayEchoWin=(clkNowS>=5.0 and clkNowS<getSafeDayEchoEnd(hasPendNow and pendNow.major))local liveEcho=(soulStage>=2 and needMoreEss and safeDayEchoWin)and(findNearestLiveSoulEcho()or(hasPendNow and pendNow or nil))or nil local wantNightFerry=nightNow and needMoreEss and R.SoulRequest~=nil
 local wantDayEcho=(not nightNow)and needMoreEss and safeDayEchoWin and(liveEcho~=nil)and R.SoulRequest~=nil
if(wantNightFerry or wantDayEcho or lp:GetAttribute("SoulProjected")==true)and lp:GetAttribute("SoulTrial")==nil
and(allowWhenPaused or state.soulOnlyFocusMode or not(state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()))then local readyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0 local preProjPos=nil
if lp:GetAttribute("SoulProjected")~=true and workspace:GetServerTimeNow()>=readyAt then local echoInYS=wantDayEcho and liveEcho and typeof(liveEcho.pos)=="Vector3"and isYellowSpringsPos(liveEcho.pos)equipBestGearSet("Soul",false)if isInSmithyNow()then
ensureSmithyState(false)end
if echoInYS then local _,_,ysHrp=getChar()if not ysHrp or not isYellowSpringsPos(ysHrp.Position)then
ensureYellowSpringsState(true)end
else local _,_,ysHrp=getChar()if isInCaveNow()or(ysHrp and isYellowSpringsPos(ysHrp.Position))then
ensureCaveState(false)end
end local _,_,openHrp=getChar()if openHrp then local navExChk=buildNavExcludes()if not echoInYS and isInsideSectHall(openHrp.Position)then
state.statusText="Soul Cultivation: Leaving Sect Hall..."travelTo(SECT_HALL_LAND,function()return not state.running or(not allowWhenPaused and not state.autoQuest)or isInTrialOrBreakthrough()end)_,_,openHrp=getChar()end
if openHrp then
if echoInYS then local ysAnchor=Vector3.new(-25351,532,672)if(openHrp.Position-ysAnchor).Magnitude>45 then
state.statusText="Soul Echo: Moving to Yellow Springs safe anchor..."travelTo(ysAnchor,function()return not state.running or(not allowWhenPaused and not state.autoQuest)or isInTrialOrBreakthrough()end)end
elseif wantDayEcho and liveEcho then local nearAnchor=((liveEcho.pos-SECT_HALL_LAND).Magnitude<12)local maxEchoD=nearAnchor and 40 or math.max(120,(tonumber(lp:GetAttribute("SoulStageTether"))or 600)-80)if(openHrp.Position-liveEcho.pos).Magnitude>maxEchoD or not hasFlightClearance(openHrp.Position,navExChk)then
state.statusText="Soul Echo: Moving to open Echo anchor..."local tgtEchoA=nearAnchor and SECT_HALL_LAND or(liveEcho.pos+Vector3.new(12,2,12))travelTo(tgtEchoA,function()return not state.running or(not allowWhenPaused and not state.autoQuest)or isInTrialOrBreakthrough()end)end
else local farFromPlain=(openHrp.Position-SOUL_OPEN_PLAIN).Magnitude>110 local tightWalls=0
for _,dir4 in ipairs({Vector3.new(9,0,0),Vector3.new(-9,0,0),Vector3.new(0,0,9),Vector3.new(0,0,-9)})do
if sphereCollidable(openHrp.Position+Vector3.new(0,2.2,0),dir4,1.1,navExChk)then
tightWalls+=1
end
end
if farFromPlain or tightWalls>=1 or not hasFlightClearance(openHrp.Position,navExChk)then
state.statusText="Soul Cultivation: Moving to flat open plain..."travelTo(SOUL_OPEN_PLAIN,function()return not state.running or(not allowWhenPaused and not state.autoQuest)or isInTrialOrBreakthrough()end)end
end
end
end
if not isActivelyTraining()then local char,hum,hrp=getChar()if char and hum and hrp then
if isFlyingNow()then ensureFlight(false)end local tool=char:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering")if tool then
if tool.Parent~=char then pcall(function()hum:EquipTool(tool)end)end
pcall(function()tool:Activate()end)local wtT=os.clock()while os.clock()-wtT<2.2 and not isActivelyTraining()and state.running do
task.wait(0.1)end
end
end
end
preProjPos=select(3,getChar())and select(3,getChar()).Position or nil
if isActivelyTraining()then
state.statusText="Soul Cultivation: Projecting Soul (Night Ferry)..."local pOk,pRes=unpackRemoteOk(safeInvoke(R.SoulRequest,5.5,"Project"))local wtP=os.clock()while os.clock()-wtP<2.5 and lp:GetAttribute("SoulProjected")~=true and state.running do
task.wait(0.08)end
if lp:GetAttribute("SoulProjected")~=true then
state._soulNightCooldownUntil=os.clock()+30
else
task.wait(1.45)end
else
state._soulNightCooldownUntil=os.clock()+20
end
end
if lp:GetAttribute("SoulProjected")==true then local bodyPos=findMySoulBodyPos()or preProjPos
do local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SOUL","SOUL_PROJECT",{stage=soulStage,ess=tonumber(lp:GetAttribute("SoulEssence"))or ess,body=bodyPos,})end
end local tether=math.max(120,(tonumber(lp:GetAttribute("SoulStageTether"))or 250)-22)local projStartedAt=os.clock()local ferryEnd=projStartedAt+(allowWhenPaused and 90 or(wantDayEcho and 95 or 620))local function sameSoulRealm(pt)if typeof(pt)~="Vector3"then return false end local refP=bodyPos or(select(3,getChar())and select(3,getChar()).Position)if not refP then return true end
if isCavePos(pt)~=isCavePos(refP)or isYellowSpringsPos(pt)~=isYellowSpringsPos(refP)then
return false
end
if not isCavePos(refP)then local surfLim=(MAX_SURFACE_RADIUS or 6200)if math.abs(pt.X)>surfLim or math.abs(pt.Z)>surfLim then return false end
end
return true
end local function nextQueuedEchoSpot()local q=state._pendingBossEchoQueue
if type(q)~="table"then return nil end local nowQ=os.clock()for i =#q,1,-1 do
 local it=q[i]if not it or(it.exp and it.exp<=nowQ)or it.visited or typeof(it.pos)~="Vector3"or(bodyPos and((it.pos-bodyPos).Magnitude>tether or not sameSoulRealm(it.pos)))then
table.remove(q,i)end
end
return q[1]end local function shouldStopFerry()if not state.running or(not allowWhenPaused and not state.autoQuest)then return true end
if lp:GetAttribute("SoulProjected")~=true or os.clock()>=ferryEnd then return true end
if not allowWhenPaused and not state.soulOnlyFocusMode then
if state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then return true end
end local eNow=tonumber(lp:GetAttribute("SoulEssence"))or 0
if cap>0 and eNow>=cap and soulStage<6 then return true end
if not isSoulNightNow()then local af=state._activeFerry
if af and(tonumber(af.endsAt)or 0)<=workspace:GetServerTimeNow()then
state._activeFerry=nil
af=nil
end
if not af then
if wantDayEcho and(os.clock()-projStartedAt)<5.5 then return false end
if soulStage<2 or(findNearestLiveSoulEcho()==nil and nextQueuedEchoSpot()==nil)then
state._pendingBossEchoPos=nil
state._pendingBossEchoQueue=nil
return true
end
end
end
return false
end local function clampToTether(pt)if not bodyPos or not pt then return pt end local dv=pt-bodyPos
if dv.Magnitude>tether then
return bodyPos+dv.Unit*tether
end
return pt
end local soulNavEx=buildNavExcludes()local soulLastPos=select(3,getChar())and select(3,getChar()).Position or Vector3.zero local soulStillAt=os.clock()local soulEscUntil=0 local soulEscPt=nil local soulEscCycle=0 local lastStuckLogAt=0 local function avoidBodyTouch(curPos,destPos)if not bodyPos or not curPos or not destPos then return destPos end local curFlat=Vector3.new(curPos.X-bodyPos.X,0,curPos.Z-bodyPos.Z)
 local dCur=curFlat.Magnitude local dToDest=(destPos-bodyPos).Magnitude
if dCur<14 and dCur>=4.2 then local outC=dCur>0.2 and curFlat.Unit or Vector3.new(1,0,0)local toDest=Vector3.new(destPos.X-curPos.X,0,destPos.Z-curPos.Z)if toDest.Magnitude<0.2 or toDest.Unit:Dot(outC)<0.35 then
return Vector3.new(bodyPos.X+outC.X*28,destPos.Y,bodyPos.Z+outC.Z*28)end
end
if dToDest<20 then local outV=Vector3.new(destPos.X-bodyPos.X,0,destPos.Z-bodyPos.Z)if outV.Magnitude<0.2 then outV=curFlat end
if outV.Magnitude<0.2 then outV=Vector3.new(1,0,0)end
return Vector3.new(bodyPos.X+outV.Unit.X*26,destPos.Y,bodyPos.Z+outV.Unit.Z*26)end
if(curPos-bodyPos).Magnitude<5.5 then return destPos end local seg=destPos-curPos
 local segLen=seg.Magnitude
if segLen>2 then local t=math.clamp((bodyPos-curPos):Dot(seg)/(segLen*segLen),0,1)local closest=curPos+seg*t
if(closest-bodyPos).Magnitude<18 then local flatSeg=Vector3.new(seg.X,0,seg.Z)local side=flatSeg.Magnitude>0.1 and Vector3.new(-flatSeg.Z,0,flatSeg.X).Unit or Vector3.new(1,0,0)if(curPos-bodyPos):Dot(side)<0 then side=-side end
return Vector3.new(bodyPos.X+side.X*26,destPos.Y,bodyPos.Z+side.Z*26)end
end
return destPos
end local function moveSoulToward(goalPos,allowBoost,phaseTag,anchorPos)local _,hum,hrp=getChar()if not hum or not hrp or not goalPos then return 999 end local trueDist=(goalPos-hrp.Position).Magnitude
 local navGoal=goalPos local pH=hrp.Position local ncDirect=(state.soulNoclipSnap==true and lp:GetAttribute("SoulProjected")==true)local inTrueHall=(not ncDirect)and(pH.X>=965 and pH.X<=1035 and pH.Z>=-200 and pH.Z<=-136 and pH.Y>=84 and pH.Y<=122)local goalInTrueHall=(not ncDirect)and(goalPos.X>=965 and goalPos.X<=1035 and goalPos.Z>=-200 and goalPos.Z<=-136 and goalPos.Y>=84 and goalPos.Y<=122)if inTrueHall and not goalInTrueHall then
navGoal=(math.abs(pH.X-1000)>10)and Vector3.new(1000,91.5,math.min(pH.Z,-148))or Vector3.new(1000,91.5,-118)elseif not inTrueHall and goalInTrueHall and(pH.Z<-128 or math.abs(pH.X-1000)>18)then
navGoal=Vector3.new(1000,91.5,-118)elseif(not ncDirect)and phaseTag=="echo"and not inTrueHall and not goalInTrueHall and(goalPos-pH).Magnitude>45 and(goalPos.Y>pH.Y+22 or(pH.Z>-135 and goalPos.Z<-145 and pH.X>=930 and pH.X<=1060))and pH.Y<182 then
navGoal=Vector3.new(pH.X+(goalPos.X-pH.X)*0.25,math.max(goalPos.Y,190),pH.Z+(goalPos.Z-pH.Z)*0.25)end local safeGoal=avoidBodyTouch(hrp.Position,clampToTether(navGoal))local dv=safeGoal-hrp.Position local dist3D=dv.Magnitude local flatDv=Vector3.new(dv.X,0,dv.Z)local distFlat=flatDv.Magnitude local vGap=math.abs(dv.Y)local nowS=os.clock()local isGuiding=(phaseTag=="guide")local isDevouring=(phaseTag=="devour")
 local isWaiting=(phaseTag=="waiting")local isEchoNav=(phaseTag=="echo")local preferGround=(not isEchoNav)and(isGuiding or isDevouring or isWaiting or phaseTag=="wraith"or phaseTag=="regroup")or inTrueHall
if(hrp.Position-soulLastPos).Magnitude>=2.2 or(isGuiding and anchorPos and(hrp.Position-anchorPos).Magnitude<=22)then
soulLastPos=hrp.Position
soulStillAt=nowS
end local stuckSec=(dist3D>6 and not(isGuiding and anchorPos and(hrp.Position-anchorPos).Magnitude<=22))and(nowS-soulStillAt)or 0 local stuck=stuckSec>=0.85 local blocked=dist3D>5.5 and sphereCollidable(hrp.Position+Vector3.new(0,2.0,0),dv.Unit*math.min(dist3D,30),1.3,soulNavEx)if ncDirect and isFlyingNow()and(blocked or stuck)then
state._soulSmartPhaseUntil=nowS+1.1
end
if stuck and(nowS-lastStuckLogAt>=2.5)then
lastStuckLogAt=nowS local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SOUL","SOUL_STUCK",{phase=tostring(phaseTag or "move"),dist=math.floor(dist3D),target=safeGoal,blocked=blocked,status=tostring(state.statusText or "Soul stuck"),})end
end
if stuckSec>=2.4 then
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false);state._soulDismountAt=nowS end
soulEscCycle+=1 local angE=(soulEscCycle*1.15)local backD=(blocked and typeof(blocked.Normal)=="Vector3"and Vector3.new(blocked.Normal.X,0,blocked.Normal.Z).Magnitude>0.2)and Vector3.new(blocked.Normal.X,0,blocked.Normal.Z).Unit
or Vector3.new(math.cos(angE),0,math.sin(angE))local outPt=avoidBodyTouch(hrp.Position,clampToTether(hrp.Position+backD*22))if ncDirect and(not bodyPos or(outPt-bodyPos).Magnitude>=24)and not isInsideSectGateVeil(outPt)then local flPop=rayFloor(outPt+Vector3.new(0,28,0),-54,soulNavEx)local popY=flPop and(flPop.Position.Y+3.6)or(hrp.Position.Y+12)if isYellowSpringsPos(outPt)and popY<525 then popY=528 end
 local popPos=Vector3.new(outPt.X,popY,outPt.Z)state._soulSnapPhaseUntil=nowS+0.35
hrp.AssemblyLinearVelocity=Vector3.zero local rotP=hrp.CFrame-hrp.CFrame.Position
hrp.CFrame=CFrame.new(popPos)*rotP
soulLastPos=popPos
soulStillAt=nowS local gDR2=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDR2 then pcall(gDR2,"SOUL","SOUL_RESCUE",{mode="rock_hop",fromY=math.floor(hrp.Position.Y),toY=math.floor(popY)})end
return trueDist
end
hum.WalkSpeed=math.max(hum.WalkSpeed,46)hum:MoveTo(outPt)hum.Jump=true
if stuckSec>=4.0 then soulStillAt=nowS end
return trueDist
end local needFly=false
if state.autoFlight then local dismountCd=(nowS-(state._soulDismountAt or 0))<3.5
if preferGround then local hopT=(isWaiting or isDevouring)and 1.15 or 1.6 local wantMount=(not dismountCd)and(dist3D>68 or vGap>14 or(blocked~=nil and stuckSec>=hopT)or stuckSec>=1.8)if isFlyingNow()then
if distFlat<=16 and vGap<=10 and not blocked then
setCombatAirAim(nil)ensureFlight(false)state._soulDismountAt=nowS
needFly=false
else
needFly=true
end
else
needFly=wantMount
end
else
needFly=isFlyingNow()or((not dismountCd)and(dist3D>34 or vGap>10 or(blocked~=nil)or stuck))end
end
if needFly or(isFlyingNow()and not preferGround)then
if not isFlyingNow()then
ensureFlight(true)end
if isFlyingNow()then
if nowS<(state._flightLoopBreakUntil or 0)then local climbP=hrp.Position+Vector3.new(0,22,0)setCombatAirAim(Vector3.new(0,1,0))stepCombatAirSteer(hrp,hum,climbP,3.5,nil,999)return trueDist
end local steerPt=safeGoal+Vector3.new(0,(isDevouring and distFlat>62)and 16 or(isDevouring and 0 or(dist3D<=12 and 0.4 or 1.4)),0)if(not ncDirect)or stuck then local ceilHit=(blocked or stuck)and sphereCollidable(hrp.Position+Vector3.new(0,1.6,0),Vector3.new(0,18,0),1.15,soulNavEx)or nil
if soulEscPt and nowS<soulEscUntil then local holdDone=nowS>=(soulEscUntil-0.65)if(hrp.Position-soulEscPt).Magnitude<=5.0 or(holdDone and not ceilHit and not blocked)then
soulEscPt=nil
soulEscUntil=0
else
steerPt=soulEscPt
end
end
if(not soulEscPt or nowS>=soulEscUntil)and(blocked or stuck)then local fwd=flatDv.Magnitude>0.05 and flatDv.Unit or Vector3.new(1,0,0)local rt=Vector3.new(-fwd.Z,0,fwd.X)if ceilHit or stuckSec>=1.25 then
soulEscCycle+=1 local cands={(-fwd+rt).Unit,(-fwd-rt).Unit,rt,-rt,-fwd,(fwd+rt).Unit,(fwd-rt).Unit,}local bestDir,bestScore,bestDist=-fwd,-1e9,14 local probeY=ceilHit and-0.8 or 1.4
for idx =0,#cands-1 do local ci=((idx+soulEscCycle)%#cands)+1 local cDir=cands[ci]local h=sphereCollidable(hrp.Position+Vector3.new(0,probeY,0),cDir*20,1.1,soulNavEx)local clrD=h and math.max(0,h.Distance-2.0)or 20 local endP=hrp.Position+cDir*math.max(8,math.min(18,clrD))local skyOpen=not sphereCollidable(endP+Vector3.new(0,1.6,0),Vector3.new(0,22,0),1.1,soulNavEx)local sc=clrD+(skyOpen and 24 or 0)+(idx==0 and 1.5 or 0)if sc>bestScore then
bestScore=sc
bestDir=cDir
bestDist=math.max(10,math.min(20,clrD))end
end local escY=ceilHit and(hrp.Position.Y-2.2)or math.max(hrp.Position.Y+18,safeGoal.Y+14)local flEsc=rayFloor(hrp.Position+bestDir*bestDist+Vector3.new(0,12,0),-30,soulNavEx)if flEsc and escY<flEsc.Position.Y+4.0 then escY=flEsc.Position.Y+4.0 end
soulEscPt=clampToTether(Vector3.new(hrp.Position.X+bestDir.X*bestDist,escY,hrp.Position.Z+bestDir.Z*bestDist))soulEscUntil=nowS+(ceilHit and 1.15 or 1.25)steerPt=soulEscPt
else local climbY=math.min(math.max(hrp.Position.Y,safeGoal.Y)+(stuck and 16 or 12),safeGoal.Y+22)local stepF=(blocked and blocked.Distance<=8)and-5 or 6
steerPt=Vector3.new(hrp.Position.X+fwd.X*stepF,climbY,hrp.Position.Z+fwd.Z*stepF)end
elseif(not soulEscPt or nowS>=soulEscUntil)and dist3D>14 then local flHere=rayFloor(hrp.Position+Vector3.new(0,6,0),-24,soulNavEx)local aheadPt=hrp.Position+dv.Unit*math.min(dist3D,12)local flAhead=rayFloor(aheadPt+Vector3.new(0,8,0),-26,soulNavEx)local maxFloor=math.max(flHere and flHere.Position.Y or-1e9,flAhead and flAhead.Position.Y or-1e9)if maxFloor>-1e8 and steerPt.Y<maxFloor+4.5 then
steerPt=Vector3.new(steerPt.X,maxFloor+4.5,steerPt.Z)end
end
end
steerPt=adjustTargetAvoidSectGates(hrp.Position,steerPt,true)local toS=steerPt-hrp.Position
setCombatAirAim(toS.Magnitude>0.3 and toS.Unit or nil)stepCombatAirSteer(hrp,hum,steerPt,3.5,ncDirect and nil or soulNavEx,(allowBoost and not soulEscPt)and 95 or 999)return trueDist
end
end
setCombatAirAim(nil)hum.WalkSpeed=math.max(hum.WalkSpeed,isGuiding and 34 or(isDevouring and 46 or 44))hum:MoveTo(safeGoal)if blocked or stuck then hum.Jump=true end
return trueDist
end local function holdSafeRing(hrpNow,humNow)soulStillAt=os.clock()soulLastPos=hrpNow and hrpNow.Position or soulLastPos local highTether=(soulStage>=5 and tether>=5000)local minRing=highTether and 36 or 42 local tgtRad=highTether and 46 or 60 local maxRing=highTether and math.min(tether*0.85,1800)or math.min(tether*0.55,88)local bDist=bodyPos and(hrpNow.Position-bodyPos).Magnitude or tgtRad
if bodyPos and bDist>(highTether and(maxRing+60)or 125)then local outV=Vector3.new(hrpNow.Position.X-bodyPos.X,0,hrpNow.Position.Z-bodyPos.Z)if outV.Magnitude<0.4 then outV=Vector3.new(1,0,0)end local pullR=highTether and math.min(maxRing-80,1500)or 96
moveSoulToward(Vector3.new(bodyPos.X+outV.Unit.X*pullR,bodyPos.Y+4,bodyPos.Z+outV.Unit.Z*pullR),true,"echo")return true
end
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
if bodyPos and(bDist>maxRing or bDist<minRing)and humNow then local outV=Vector3.new(hrpNow.Position.X-bodyPos.X,0,hrpNow.Position.Z-bodyPos.Z)if outV.Magnitude<0.4 then outV=Vector3.new(1,0,0)end
humNow.WalkSpeed=math.max(humNow.WalkSpeed,42)humNow:MoveTo(Vector3.new(bodyPos.X+outV.Unit.X*tgtRad,bodyPos.Y,bodyPos.Z+outV.Unit.Z*tgtRad))return true
end
if humNow and hrpNow then
humNow:MoveTo(hrpNow.Position)end
return false
end
if bodyPos and not wantDayEcho then local _,hum0,hrp0=getChar()local stepDist0=56
if hum0 and hrp0 and(hrp0.Position-bodyPos).Magnitude<stepDist0-10 then local out0=Vector3.new(hrp0.Position.X-bodyPos.X,0,hrp0.Position.Z-bodyPos.Z)if out0.Magnitude<0.4 then out0=Vector3.new(0,0,1)else out0=out0.Unit end local rt0=Vector3.new(-out0.Z,0,out0.X)local bestOut,bestCost=out0,1e9
for _,cd in ipairs({out0,(out0+rt0).Unit,(out0-rt0).Unit,rt0,-rt0})do local fl30=rayFloor(bodyPos+cd*34+Vector3.new(0,40,0),-100,soulNavEx)local fl60=rayFloor(bodyPos+cd*stepDist0+Vector3.new(0,40,0),-100,soulNavEx)local wHit=sphereCollidable(bodyPos+Vector3.new(0,3,0),cd*stepDist0,1.2,soulNavEx)if fl30 and fl60 and fl30.Material~=Enum.Material.Water and fl60.Material~=Enum.Material.Water then
 local dyMax=math.max(math.abs(fl30.Position.Y-bodyPos.Y),math.abs(fl60.Position.Y-bodyPos.Y))local cost=dyMax+(wHit and 80 or 0)if cost<bestCost then bestCost=cost;bestOut=cd end
end
end local standSpot=clampToTether(Vector3.new(bodyPos.X+bestOut.X*stepDist0,bodyPos.Y,bodyPos.Z+bestOut.Z*stepDist0))local stEnd=os.clock()+3.2
while state.running and lp:GetAttribute("SoulProjected")==true and os.clock()<stEnd do local _,hmI,rI=getChar()if not hmI or not rI or(rI.Position-bodyPos).Magnitude>=stepDist0-6 then break end
hmI.WalkSpeed=math.max(hmI.WalkSpeed,44)hmI:MoveTo(standSpot)task.wait(0.08)end
end
end
state.statusText="Soul Ferrying: Waiting for Lost Soul (Night)..."local lastFerryInvoke=0 local lastEchoInvoke=0
while not shouldStopFerry()do
touchLoopBeat()bodyPos=findMySoulBodyPos()or bodyPos local _,hum,hrp=getChar()if not hum or not hrp then break end local ferry=state._activeFerry local activeStep=false local ferryInBounds=ferry and(tonumber(ferry.endsAt)or 0)>workspace:GetServerTimeNow()and typeof(ferry.pos)=="Vector3"and sameSoulRealm(ferry.pos)and(not bodyPos or(ferry.pos-bodyPos).Magnitude<=1400)if ferryInBounds then
didAny=true
activeStep=true
if ferry.phase=="waiting"then
state.statusText="Soul Ferrying: Approaching Lost Soul..."local snapW=trySoulShortSnap(ferry.pos,bodyPos,false,60)local distS=snapW and(select(3,getChar())and(ferry.pos-select(3,getChar()).Position).Magnitude or 0)or moveSoulToward(ferry.pos,true,"waiting")if distS<=12.5 and os.clock()-lastFerryInvoke>=1.1 then
lastFerryInvoke=os.clock()local repNow=tonumber(lp:GetAttribute("Reputation"))or 0 local ferryAct=(repNow<=0 or(snap and snap.path=="Demonic"))and "devour"or "guide"pcall(safeInvoke,R.SoulCultRequest,4.0,"Ferry",ferry.id,ferryAct)end
elseif ferry.phase=="guide"and typeof(ferry.gate)=="Vector3"then local nearWraithPos,nearWDist=nil,36
for _,wr in pairs(ferry.wraiths or{})do local wp=type(wr)=="table"and wr.pos or wr
if typeof(wp)=="Vector3"then local wd=(wp-ferry.pos).Magnitude
if wd<nearWDist then
nearWDist=wd
nearWraithPos=wp
end
end
end
if nearWraithPos then
state.statusText="Soul Ferrying: Banishing Wraith..."if not trySoulShortSnap(nearWraithPos,bodyPos,false,60)then
moveSoulToward(nearWraithPos,true,"wraith",ferry.pos)end
elseif(hrp.Position-ferry.pos).Magnitude>22 then
state.statusText="Soul Ferrying: Regrouping to Lost Soul..."moveSoulToward(ferry.pos,true,"regroup",ferry.pos)else
state.statusText="Soul Ferrying: Guiding Lost Soul to Gate (+120)..."local toGate=ferry.gate-ferry.pos local leadPt=toGate.Magnitude>11 and(ferry.pos+toGate.Unit*12)or ferry.gate
moveSoulToward(leadPt,false,"guide",ferry.pos)end
elseif ferry.phase=="devour"then
state.statusText="Soul Ferrying: Chasing Lost Soul..."if not trySoulShortSnap(ferry.pos,bodyPos,false,60)then
moveSoulToward(ferry.pos,true,"devour")end
end
elseif soulStage>=2 and state._soulEchoMap then local maxEchoLim=math.min(tether,4500)local bestEc,bestED=nil,maxEchoLim local nowE=os.clock()for eid,ec in pairs(state._soulEchoMap)do
if ec.exp and ec.exp<=nowE then
state._soulEchoMap[eid]=nil
elseif bodyPos and sameSoulRealm(ec.pos)and(ec.pos-bodyPos).Magnitude<=maxEchoLim and not isInsideSectGateVeil(ec.pos)then local dE=(hrp.Position-ec.pos).Magnitude
if dE<bestED then bestED=dE;bestEc=ec end
end
end
if bestEc then
activeStep=true
state.statusText="Soul Echo: Moving to Boss Echo..."local snapE=trySoulShortSnap(bestEc.pos,bodyPos,false,60)local distEc=snapE and(select(3,getChar())and(bestEc.pos-select(3,getChar()).Position).Magnitude or 0)or moveSoulToward(bestEc.pos,true,"echo")if distEc<=10 and os.clock()-lastEchoInvoke>=1.12 then
lastEchoInvoke=os.clock()local essEc0=tonumber(lp:GetAttribute("SoulEssence"))or 0 local eOk,eRes=safeInvoke(R.SoulCultRequest,4.0,"Echo",bestEc.id)bestEc._tries=(bestEc._tries or 0)+1 local claimOk=eOk and(eRes==true or(type(eRes)=="table"and eRes.ok~=false))if claimOk or bestEc._tries>=3 then
state._soulEchoMap[bestEc.id]=nil
state._soulEchoIgnore=state._soulEchoIgnore or{}state._soulEchoIgnore[bestEc.id]=os.clock()+(claimOk and 600 or 240)if claimOk then didAny=true end
diagLog("SOUL","SOUL_ECHO",{id=tostring(bestEc.id),ok=claimOk==true,tries=bestEc._tries,essDelta=math.max(0,(tonumber(lp:GetAttribute("SoulEssence"))or essEc0)-essEc0),})end
end
else local qSpot=(not isSoulNightNow())and nextQueuedEchoSpot()or nil
if qSpot then
activeStep=true
state.statusText="Soul Echo: Scanning "..tostring(qSpot.id or "Boss").." Echo..."local dQ=(hrp.Position-qSpot.pos).Magnitude
if dQ<=140 then
soulStillAt=os.clock()soulLastPos=hrp.Position
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false);state._soulDismountAt=os.clock()end
qSpot._nearAt=qSpot._nearAt or os.clock()if os.clock()-qSpot._nearAt>=2.8 then qSpot.visited=true end
else
dQ=moveSoulToward(qSpot.pos,true,"echo")if dQ<=180 then
qSpot._nearAt=qSpot._nearAt or os.clock()if os.clock()-qSpot._nearAt>=2.8 then qSpot.visited=true end
end
end
elseif soulStage>=5 and hasActiveSoulGaze()then local gzN=state._activeSoulGaze
if gzN and typeof(gzN.pos)=="Vector3"and sameSoulRealm(gzN.pos)and(not bodyPos or(gzN.pos-bodyPos).Magnitude<=tether)then local gzTarget=gzN.pos
if bodyPos and(gzTarget-bodyPos).Magnitude<26 then local outG=Vector3.new(gzTarget.X-bodyPos.X,0,gzTarget.Z-bodyPos.Z)if outG.Magnitude<0.2 then outG=Vector3.new(-1,0,0)end
gzTarget=Vector3.new(bodyPos.X+outG.Unit.X*28,gzTarget.Y,bodyPos.Z+outG.Unit.Z*28)end local dGz=Vector3.new(hrp.Position.X-gzN.pos.X,0,hrp.Position.Z-gzN.pos.Z).Magnitude local gazeStopR=math.max(10,(gzN.radius or 40)-6)if dGz>gazeStopR then
activeStep=true
state.statusText="Soul Cultivation: Flying to Xuanmu's Gaze..."if(hrp.Position-gzTarget).Magnitude<=60 and trySoulShortSnap(gzTarget+Vector3.new(0,2.0,0),bodyPos,false,60)then
soulStillAt=os.clock()soulLastPos=hrp.Position
if isFlyingNow()then pcall(ensureFlight,false);state._gazeDismountAt=os.clock();state._soulDismountAt=os.clock()end
else local wantFlyGz=(dGz>72)and(os.clock()-(state._gazeDismountAt or 0)>=4.0)local aimYOff=wantFlyGz and 14 or 3.5
moveSoulToward(gzTarget+Vector3.new(0,aimYOff,0),wantFlyGz,wantFlyGz and "echo"or "devour")end
else
soulStillAt=os.clock()soulLastPos=hrp.Position
if isFlyingNow()then pcall(ensureFlight,false);state._gazeDismountAt=os.clock();state._soulDismountAt=os.clock()end
state.statusText=string.format("Soul Cultivation: In Xuanmu's Gaze (%d Ess)...",tonumber(lp:GetAttribute("SoulEssence"))or 0)end
else
activeStep=holdSafeRing(hrp,hum)end
else
activeStep=holdSafeRing(hrp,hum)end
end
else
state.statusText=string.format("Soul Ferrying: Watching Night (%d/%d Ess)...",tonumber(lp:GetAttribute("SoulEssence"))or 0,cap)activeStep=holdSafeRing(hrp,hum)end
task.wait(activeStep and 0.05 or 0.12)end
setCombatAirAim(nil)state.statusText="Soul Cultivation: Returning Soul to Body..."returnSoulToBody(bodyPos)state._soulNightCooldownUntil=os.clock()+3
end
end local gSbt=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.runSoulBreakthroughStep
if gSbt and gSbt(soulStage,cap,allowWhenPaused)then
didAny=true
end
return didAny
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.isFallenRiftOpenNow=isFallenRiftOpenNow
gEnv.getFallenRiftClockInfo=getFallenRiftClockInfo
gEnv.isSoulNightNow=isSoulNightNow
gEnv.getSoulClockHour=getSoulClockHour
gEnv.SOUL_OPEN_PLAIN=SOUL_OPEN_PLAIN
gEnv.needsMoreSoulEssence=needsMoreSoulEssence
gEnv.areAllSoulUpgradesMaxed=areAllSoulUpgradesMaxed
gEnv.getNextSoulUpgradeBuy=getNextSoulUpgradeBuy
gEnv.isSoulNightWorkReady=isSoulNightWorkReady
gEnv.runGhostMarketBuyer=runGhostMarketBuyer
gEnv.runWinterFortuneCycle=runWinterFortuneCycle
gEnv.runFallenRiftCycle=runFallenRiftCycle
gEnv.runSoulCultivationCycle=runSoulCultivationCycle
end
end
local function fmtMult(m)m=tonumber(m)or 1
if m>=1000000 then
return(string.format("%.1fM",m/1000000):gsub("%.0M$","M"))elseif m>=1000 then
return(string.format("%.1fK",m/1000):gsub("%.0K$","K"))end
return tostring(m)end
local function runSingleBossReplay(bossKey,ignoreMaster)if not isBossReplayReady(bossKey,ignoreMaster)then return false end local gEnv=getgenv and getgenv().__TocEnv
 local fightFn=gEnv and gEnv.fightMobs
if not fightFn then return false end
syncReplayDay()local rpT0=os.clock()local function logReplay(okR,reasonR)diagLog("COMBAT","BOSS_REPLAY_END",{boss=tostring(bossKey),ok=okR==true,sec=math.floor((os.clock()-rpT0)*10)/10,count=getReplayCount(bossKey),reason=reasonR or(okR and "ok"or "failed"),})end
if bossKey=="Yanluo"then
leaveStation()state.statusText=string.format("Boss Replay: Yanluo (%d/3)",getReplayCount("Yanluo")+1)if not ensureCaveState(true)then
state.replayCooldowns.Yanluo=os.clock()+30
logReplay(false,"cave_fail")return false
end
if not travelTo(Vector3.new(-24465,517,56))then
state.replayCooldowns.Yanluo=os.clock()+30
logReplay(false,"travel_fail")return false
end local w1=workspace:FindFirstChild("World1")local yanNpc=w1 and w1:FindFirstChild("NPCs")and w1.NPCs:FindFirstChild("Abyssal Bone Patriarch, Yanluo")local yPrompt=yanNpc and yanNpc:FindFirstChild("YanluoJudgmentPrompt",true)if not yPrompt or not yPrompt.Enabled then
state.replayCooldowns.Yanluo=os.clock()+45
logReplay(false,"no_prompt")return false
end
triggerPrompt(yPrompt)local wtEnter=os.clock()while state.running and os.clock()-wtEnter<12 do
touchLoopBeat()if lp:GetAttribute("InYanluoArena")~=nil then break end
task.wait(0.2)end
if lp:GetAttribute("InYanluoArena")==nil then
state.replayCooldowns.Yanluo=os.clock()+45
logReplay(false,"enter_timeout")return false
end local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")local wtMob=os.clock()local bossMob=nil
while state.running and lp:GetAttribute("InYanluoArena")~=nil and os.clock()-wtMob<20 do
touchLoopBeat()if am then
for _,m in ipairs(am:GetChildren())do
if m:GetAttribute("MobId")=="YanluoJudgment"and(m:GetAttribute("ArenaOwner")==nil or m:GetAttribute("ArenaOwner")==lp.UserId)then local mh=m:FindFirstChildOfClass("Humanoid")if mh and mh.Health>0 then
bossMob=m
break
end
end
end
end
if bossMob then break end
task.wait(0.25)end local killed=false local fightEnd=os.clock()+140
if bossMob then local bHumY=bossMob:FindFirstChildOfClass("Humanoid")local yanGear=(gEnv and gEnv.pickSafeBossGearSet)and gEnv.pickSafeBossGearSet(bHumY and bHumY.MaxHealth or 0,2.5)or "Combat"pcall(autoEquipBestRelics,"DropLuck",false)fightFn({mob="YanluoJudgment",inCave=true,ignoreGuardDanger=true,gearSet=yanGear,matchFn=function(m)return m:GetAttribute("MobId")=="YanluoJudgment"
and(m:GetAttribute("ArenaOwner")==nil or m:GetAttribute("ArenaOwner")==lp.UserId)end,text="Boss Replay: Yanluo Judgment",},function()if not state.running or lp:GetAttribute("InYanluoArena")==nil or os.clock()>=fightEnd then
return true
end
if not bossMob.Parent then
killed=true
return true
end local mh=bossMob:FindFirstChildOfClass("Humanoid")if mh and mh.Health<=0 then
killed=true
return true
end
return false
end,nil)end local wtExit=os.clock()while state.running and lp:GetAttribute("InYanluoArena")~=nil and os.clock()-wtExit<14 do
touchLoopBeat()task.wait(0.25)end
if killed or lp:GetAttribute("InYanluoArena")==nil then
state.replayCounts.Yanluo=getReplayCount("Yanluo")+1
state.replayCooldowns.Yanluo=os.clock()+6
logReplay(true,"ok")return true
end
state.replayCooldowns.Yanluo=os.clock()+30
logReplay(false,"fight_timeout")return false
elseif bossKey=="HeartDemon"then
leaveStation()state.statusText=string.format("Boss Replay: Tribulation Demon (%d/3)",getReplayCount("HeartDemon")+1)if isInCaveNow()and not ensureCaveState(false)then
state.replayCooldowns.HeartDemon=os.clock()+30
logReplay(false,"cave_exit_fail")return false
end local w1=workspace:FindFirstChild("World1")local tNpcs=w1 and w1:FindFirstChild("TribulationNPCs")local npc=tNpcs and(tNpcs:FindFirstChild("MahayanaElder")or tNpcs:GetChildren()[1])local nPos=npc and(npc:IsA("Model")and npc:GetPivot().Position or(npc:IsA("BasePart")and npc.Position))if not npc or not nPos then
state.replayCooldowns.HeartDemon=os.clock()+60
logReplay(false,"no_npc")return false
end
if not travelTo(nPos+Vector3.new(0,2,0))then
state.replayCooldowns.HeartDemon=os.clock()+30
logReplay(false,"travel_fail")return false
end local tribId=npc:GetAttribute("TribulationId")or "Mahayana"local gotDlg,canDemon=false,true local dlgEv=R.ShowTribulationDialogue local dlgConn=dlgEv and dlgEv.OnClientEvent:Connect(function(payload)if type(payload)=="table"then
gotDlg=true
if type(payload.tribulationId)=="string"then tribId=payload.tribulationId end
if payload.canFaceDemon~=nil then canDemon=(payload.canFaceDemon==true)end
end
end)local pr=npc:FindFirstChildWhichIsA("ProximityPrompt",true)if pr then
triggerPrompt(pr)local wtD=os.clock()while not gotDlg and os.clock()-wtD<1.5 do task.wait(0.05)end
end
if dlgConn then dlgConn:Disconnect()end
if gotDlg and not canDemon then
state.replayCooldowns.HeartDemon=os.clock()+90
logReplay(false,"cannot_face")return false
end local fhd=R.FaceHeartDemon
if fhd and lp:GetAttribute("InHeartDemonArena")==nil then
if gEnv and gEnv.equipBestGearSet and gEnv.pickSafeBossGearSet then
pcall(gEnv.equipBestGearSet,gEnv.pickSafeBossGearSet(0,2.5),false)end
pcall(autoEquipBestRelics,"DropLuck",false)pcall(function()fhd:FireServer(tribId)end)end local wtEnter=os.clock()while state.running and os.clock()-wtEnter<12 do
touchLoopBeat()if lp:GetAttribute("InHeartDemonArena")~=nil or isInTrialOrBreakthrough()then break end
task.wait(0.2)end
if lp:GetAttribute("InHeartDemonArena")==nil and not isInTrialOrBreakthrough()then
state.replayCooldowns.HeartDemon=os.clock()+45
logReplay(false,"enter_timeout")return false
end local wtDone=os.clock()while state.running and(lp:GetAttribute("InHeartDemonArena")~=nil or isInTrialOrBreakthrough())and os.clock()-wtDone<150 do
touchLoopBeat()task.wait(0.3)end
state.replayCounts.HeartDemon=getReplayCount("HeartDemon")+1
state.replayCooldowns.HeartDemon=os.clock()+6
logReplay(true,"ok")return true
end
return false
end
local function returnSoulToBodyImpl(bodyPos)setCombatAirAim(nil)if lp:GetAttribute("SoulTrial")~=nil then return false end
if lp:GetAttribute("SoulProjected")~=true then return true end local retStart=os.clock()
 local bPos=findMySoulBodyPos()or bodyPos local gDiag=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog local retStartDist,retHops=-1,0
if bPos then local _,hum,hrp=getChar()if hum and hrp then
if isYellowSpringsPos(bPos)~=isYellowSpringsPos(hrp.Position)and ensureYellowSpringsState then
pcall(ensureYellowSpringsState,isYellowSpringsPos(bPos))_,hum,hrp=getChar()end
end
if hum and hrp then local gEx=buildNavExcludes()local initD3=(bPos-hrp.Position).Magnitude
retStartDist=math.floor(initD3)local retTimeout=math.max(24,math.min(48,math.floor(initD3/24)+16))local onNaiheDeck=(math.abs(bPos.X+25600)<35 and math.abs(bPos.Z-600)<55)if initD3<6.0 then
hum.WalkSpeed=math.max(hum.WalkSpeed,40)hum:MoveTo(onNaiheDeck and(bPos+Vector3.new(0,0,-9.5))or(bPos+Vector3.new(9,0,0)))task.wait(0.45)end local t0=os.clock()local lastP,stillAt,lastRetStuckAt,nearBodySince,underDeckSince=hrp.Position,t0,0,nil,nil local bestDistRet,progressAt=initD3,t0
while state.running and lp:GetAttribute("SoulProjected")==true and os.clock()-t0<retTimeout do
touchLoopBeat()_,hum,hrp=getChar()if not hum or not hrp then break end
bPos=findMySoulBodyPos()or bPos local dv=bPos-hrp.Position local d3=dv.Magnitude local flatRetD=Vector2.new(dv.X,dv.Z).Magnitude local yDiffBody=bPos.Y-hrp.Position.Y local isVerticalMismatch=(flatRetD<16 and math.abs(yDiffBody)>=5.5)if isVerticalMismatch then
underDeckSince=underDeckSince or os.clock()else
underDeckSince=nil
end
if isVerticalMismatch and state.soulNoclipSnap==true and(os.clock()-underDeckSince)>=1.1 then local fromYVal=math.floor(hrp.Position.Y)local hopPos=Vector3.new(bPos.X,(yDiffBody>0)and(bPos.Y+3.0)or(bPos.Y+1.5),bPos.Z)state._soulSnapPhaseUntil=os.clock()+0.45
hrp.AssemblyLinearVelocity=Vector3.zero local rotH=hrp.CFrame-hrp.CFrame.Position
hrp.CFrame=CFrame.new(hopPos)*rotH
lastP=hopPos
stillAt=os.clock()underDeckSince=nil
retHops+=1
if gDiag then
pcall(gDiag,"SOUL","SOUL_RESCUE",{mode=(yDiffBody<0)and "over_body_drop"or "under_deck_hop",fromY=fromYVal,toY=math.floor(hopPos.Y),})end
task.wait(0.12)continue
end
if not isVerticalMismatch and d3>10 and d3<=60 then local approachP=bPos-dv.Unit*5.5
if trySoulShortSnap(approachP,bPos,true,60)then
task.wait(0.12)continue
end
end
if d3<=6.5 then
nearBodySince=nearBodySince or os.clock()if os.clock()-nearBodySince>=2.2 then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end local stepGoal
if onNaiheDeck then
stepGoal=Vector3.new(bPos.X,bPos.Y,bPos.Z-9.5)else local outR=Vector3.new(hrp.Position.X-bPos.X,0,hrp.Position.Z-bPos.Z)outR=outR.Magnitude>0.2 and outR.Unit or Vector3.new(1,0,0)stepGoal=Vector3.new(bPos.X+outR.X*9.5,bPos.Y,bPos.Z+outR.Z*9.5)end
hum.WalkSpeed=math.max(hum.WalkSpeed,42)hum:MoveTo(stepGoal)task.wait(0.55)nearBodySince=os.clock()continue
end
else
nearBodySince=nil
end local vGap=math.abs(dv.Y)if(hrp.Position-lastP).Magnitude>=2.2 then
lastP=hrp.Position
stillAt=os.clock()end
if d3<=bestDistRet-3.5 then
bestDistRet=d3
progressAt=os.clock()end local stuckSecRet=(d3>6)and math.max(os.clock()-stillAt,os.clock()-progressAt)or 0 local stuck=stuckSecRet>=0.7 local ncRet=(state.soulNoclipSnap==true)local blocked=d3>5 and sphereCollidable(hrp.Position+Vector3.new(0,2,0),dv.Unit*math.min(d3,36),1.35,gEx)if ncRet and isFlyingNow()and(blocked or stuck)then
state._soulSmartPhaseUntil=os.clock()+1.1
end
if d3<=12 and stuckSecRet>=1.3 and ncRet then local mergePos=Vector3.new(bPos.X,bPos.Y+1.0,bPos.Z)state._soulSnapPhaseUntil=os.clock()+0.45
hrp.AssemblyLinearVelocity=Vector3.zero local rotM=hrp.CFrame-hrp.CFrame.Position
hrp.CFrame=CFrame.new(mergePos)*rotM
lastP=mergePos;stillAt=os.clock();bestDistRet=1;progressAt=os.clock()retHops+=1
task.wait(0.12)continue
end
if stuckSecRet>=2.4 and ncRet then local hopDir=dv.Magnitude>0.5 and Vector3.new(dv.X,0,dv.Z)or Vector3.new(1,0,0)hopDir=hopDir.Magnitude>0.2 and hopDir.Unit or Vector3.new(1,0,0)local hopDist=math.min(26,math.max(12,d3-6))local hopXY=hrp.Position+hopDir*hopDist local flH=rayFloor(Vector3.new(hopXY.X,math.max(hrp.Position.Y,bPos.Y)+28,hopXY.Z),-60,gEx)local hopY=flH and(flH.Position.Y+4.0)or(math.max(hrp.Position.Y,bPos.Y)+12)
if isYellowSpringsPos(hopXY)and hopY<526 and bPos.Y>=524 then hopY=530 end local hopPos=Vector3.new(hopXY.X,hopY,hopXY.Z)local fromYVal=math.floor(hrp.Position.Y)state._soulSnapPhaseUntil=os.clock()+0.35
hrp.AssemblyLinearVelocity=Vector3.zero local rotH=hrp.CFrame-hrp.CFrame.Position
hrp.CFrame=CFrame.new(hopPos)*rotH
lastP=hopPos
stillAt=os.clock()bestDistRet=(bPos-hopPos).Magnitude
progressAt=os.clock()retHops+=1
if gDiag then pcall(gDiag,"SOUL","SOUL_RESCUE",{mode="return_hop",fromY=fromYVal,toY=math.floor(hopPos.Y)})end
task.wait(0.1)continue
end
if stuck and os.clock()-lastRetStuckAt>=2.5 then
lastRetStuckAt=os.clock()if gDiag then
pcall(gDiag,"SOUL","SOUL_STUCK",{phase="return",dist=math.floor(d3),target=bPos,status="Soul Return stuck",})end
end
if d3<=10.5 and not blocked and vGap<=4.5 then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
hum.WalkSpeed=math.max(hum.WalkSpeed,40)hum:MoveTo(bPos)task.wait(0.1)elseif state.autoFlight and(d3>12 or vGap>4.0 or blocked or stuck or isFlyingNow())then
if not isFlyingNow()then ensureFlight(true)end
if isFlyingNow()then
if os.clock()<(state._flightLoopBreakUntil or 0)then local climbP=hrp.Position+Vector3.new(0,22,0)setCombatAirAim(Vector3.new(0,1,0))stepCombatAirSteer(hrp,hum,climbP,4,nil,999)else local steerPt=bPos+Vector3.new(0,2.2,0)if not ncRet then
if(bPos-SECT_HALL_LAND).Magnitude<35 and hrp.Position.Z<-130 and hrp.Position.Y<185 then
steerPt=Vector3.new(hrp.Position.X+dv.Unit.X*10,192,hrp.Position.Z+dv.Unit.Z*10)elseif bPos.Y-hrp.Position.Y>6 then
steerPt=Vector3.new(hrp.Position.X-dv.Unit.X*4,bPos.Y+12,hrp.Position.Z-dv.Unit.Z*4)elseif blocked or stuck then local climbY=math.max(hrp.Position.Y,bPos.Y)+(stuck and 22 or 12)steerPt=Vector3.new(hrp.Position.X+dv.Unit.X*8,climbY,hrp.Position.Z+dv.Unit.Z*8)end
end
steerPt=adjustTargetAvoidSectGates(hrp.Position,steerPt,true)local toS=steerPt-hrp.Position
setCombatAirAim(toS.Magnitude>0.3 and toS.Unit or nil)stepCombatAirSteer(hrp,hum,steerPt,4,ncRet and nil or gEx,95)end
else
hum.WalkSpeed=math.max(hum.WalkSpeed,40)hum:MoveTo(bPos)if blocked or stuck then hum.Jump=true end
end
task.wait(0.05)else
hum.WalkSpeed=math.max(hum.WalkSpeed,40)hum:MoveTo(bPos)if blocked or stuck then hum.Jump=true end
task.wait(0.1)end
end
end
end
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end local usedRemote=false local _,remHum,remHrp=getChar()local remDist=(remHrp and bPos)and math.floor((remHrp.Position-bPos).Magnitude)or-1
if lp:GetAttribute("SoulProjected")==true and remHrp and bPos and remDist<=18 and state.soulNoclipSnap==true then local mergeFinal=Vector3.new(bPos.X,bPos.Y+1.0,bPos.Z)state._soulSnapPhaseUntil=os.clock()+0.5
remHrp.AssemblyLinearVelocity=Vector3.zero
remHrp.CFrame=CFrame.new(mergeFinal)*(remHrp.CFrame-remHrp.CFrame.Position)local tGrace=os.clock()while state.running and lp:GetAttribute("SoulProjected")==true and os.clock()-tGrace<2.2 do
if remHum and remHum.Parent then remHum:MoveTo(bPos)end
task.wait(0.1)end
_,_,remHrp=getChar()remDist=(remHrp and bPos)and math.floor((remHrp.Position-bPos).Magnitude)or-1
end
if lp:GetAttribute("SoulProjected")==true and R.SoulRequest then
usedRemote=true
pcall(safeInvoke,R.SoulRequest,4.5,"Return")task.wait(0.25)end
if gDiag then
pcall(gDiag,"SOUL","SOUL_RETURN",{method=usedRemote and "remote_fallback"or "body_merge",sec=math.floor((os.clock()-retStart)*10)/10,startDist=retStartDist,distLeft=remDist,hops=retHops,status=usedRemote and("Remote Return (dist="..tostring(remDist)..")")or "Body Merge OK",})end
return lp:GetAttribute("SoulProjected")~=true
end
if getgenv and getgenv().__TocEnv then
getgenv().__TocEnv.returnSoulToBody=returnSoulToBodyImpl
end
local function runBossReplays(ignoreMaster)if not ignoreMaster and not state.autoBossReplays then return false end
if isBossReplayReady("Yanluo",ignoreMaster)then
return runSingleBossReplay("Yanluo",ignoreMaster)elseif isBossReplayReady("HeartDemon",ignoreMaster)then
return runSingleBossReplay("HeartDemon",ignoreMaster)end
return false
end
do local gE=getgenv and getgenv().__TocEnv;if gE then gE.runBossReplays=runBossReplays end end
E.fmtMult,E.runBossReplays,E.runSoulCultivationCycle=fmtMult,runBossReplays,runSoulCultivationCycle

end)()
-- ===== part 15: toc_part15.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local CoreGui,HttpService,ReplicatedStorage,RunService=game:GetService("CoreGui"),game:GetService("HttpService"),game:GetService("ReplicatedStorage"),game:GetService("RunService")
local ALCHEMY_GREAT_BOSS_SET,BOSS_DROP_DEFS,CHEST_TIER_DEFS,PILL_DEFS,R,autoClaimSectFree,checkAndMendGear,checkMerchantForManuals,clearFlightAttrs,diagLog=E.ALCHEMY_GREAT_BOSS_SET,E.BOSS_DROP_DEFS,E.CHEST_TIER_DEFS,E.PILL_DEFS,E.R,E.autoClaimSectFree,E.checkAndMendGear,E.checkMerchantForManuals,E.clearFlightAttrs,E.diagLog
local diagSafeStr,ensureBossFilterDefaults,ensureCaveState,ensureFlight,ensurePillBuff,ensureSmithyState,equipBestGearSet,findMySoulBodyPos,fmtMult,gatherNearbyAlchemyHerbs=E.diagSafeStr,E.ensureBossFilterDefaults,E.ensureCaveState,E.ensureFlight,E.ensurePillBuff,E.ensureSmithyState,E.equipBestGearSet,E.findMySoulBodyPos,E.fmtMult,E.gatherNearbyAlchemyHerbs
local getAlchemyStateCached,getBiSProgressSummary,getChar,getMobPos,getNextSoulUpgradeBuy,getReplayCount,getUnlockedStations,getUpdate1Snapshot,isActivelyTraining,isAlchemyAutoBossHuntActive=E.getAlchemyStateCached,E.getBiSProgressSummary,E.getChar,E.getMobPos,E.getNextSoulUpgradeBuy,E.getReplayCount,E.getUnlockedStations,E.getUpdate1Snapshot,E.isActivelyTraining,E.isAlchemyAutoBossHuntActive
local isFallenRiftOpenNow,isFlyingNow,isInCaveNow,isInSmithyNow,isSectBaseServer,isSoulDiveSupported,leaveStation,loadUserSettings,lp,needsMoreSoulEssence=E.isFallenRiftOpenNow,E.isFlyingNow,E.isInCaveNow,E.isInSmithyNow,E.isSectBaseServer,E.isSoulDiveSupported,E.leaveStation,E.loadUserSettings,E.lp,E.needsMoreSoulEssence
local redeemKnownCodes,returnSoulToBody,runAlchemyCauldronCycle,runAlchemyGardenCycle,runAutoMining,runBeastAwakeningTrial,runForgeMatGatherCycle,runForgeUpgradeCycle,runGhostMarketBuyer,runSoulCultivationCycle=E.redeemKnownCodes,E.returnSoulToBody,E.runAlchemyCauldronCycle,E.runAlchemyGardenCycle,E.runAutoMining,E.runBeastAwakeningTrial,E.runForgeMatGatherCycle,E.runForgeUpgradeCycle,E.runGhostMarketBuyer,E.runSoulCultivationCycle
local runWinterFortuneCycle,safeInvoke,saveUserSettings,scanLiveMapChests,state,syncAutoPausePills,toVec3,touchLoopBeat,travelTo=E.runWinterFortuneCycle,E.safeInvoke,E.saveUserSettings,E.scanLiveMapChests,E.state,E.syncAutoPausePills,E.toVec3,E.touchLoopBeat,E.travelTo
local function createGui()local parentGui=(gethui and gethui())or CoreGui local existing=parentGui:FindFirstChild("TocAutoQuestGui")if existing then existing:Destroy()end local sg=Instance.new("ScreenGui")sg.Name="TocAutoQuestGui"sg.ResetOnSpawn=false
sg.ZIndexBehavior=Enum.ZIndexBehavior.Sibling local okP=pcall(function()sg.Parent=parentGui end)if not okP or not sg.Parent then
parentGui=lp:WaitForChild("PlayerGui")local ex2=parentGui:FindFirstChild("TocAutoQuestGui")if ex2 then ex2:Destroy()end
sg.Parent=parentGui
end local fullW,fullH,miniH=320,520,34 local frame=Instance.new("Frame")frame.Size=UDim2.fromOffset(fullW,fullH)frame.Position=UDim2.new(0,16,0.5,-260)frame.BackgroundColor3=Color3.fromRGB(22,20,26)frame.BorderSizePixel=0
frame.Active=true
frame.Draggable=true
frame.Parent=sg
Instance.new("UICorner",frame).CornerRadius=UDim.new(0,10)local stroke=Instance.new("UIStroke",frame)stroke.Color=Color3.fromRGB(212,168,86)stroke.Thickness=1.5 local title=Instance.new("TextLabel")title.Size=UDim2.new(1,-68,0,28)title.Position=UDim2.fromOffset(10,3)title.BackgroundTransparency=1
title.Font=Enum.Font.GothamBold
title.TextSize=13
title.TextColor3=Color3.fromRGB(245,214,145)title.TextXAlignment=Enum.TextXAlignment.Left
title.Text="TOC FULL AUTO"title.Parent=frame local minBtn=Instance.new("TextButton")minBtn.Size=UDim2.fromOffset(24,24)minBtn.Position=UDim2.new(1,-56,0,5)minBtn.BackgroundColor3=Color3.fromRGB(62,60,74)minBtn.Text="-"minBtn.Font=Enum.Font.GothamBold
minBtn.TextSize=14
minBtn.TextColor3=Color3.new(1,1,1)minBtn.Parent=frame
Instance.new("UICorner",minBtn).CornerRadius=UDim.new(0,6)local closeBtn=Instance.new("TextButton")closeBtn.Size=UDim2.fromOffset(24,24)closeBtn.Position=UDim2.new(1,-28,0,5)closeBtn.BackgroundColor3=Color3.fromRGB(160,50,50)closeBtn.Text="X"closeBtn.Font=Enum.Font.GothamBold
closeBtn.TextSize=12
closeBtn.TextColor3=Color3.new(1,1,1)closeBtn.Parent=frame
Instance.new("UICorner",closeBtn).CornerRadius=UDim.new(0,6)local infoLbl=Instance.new("TextLabel")infoLbl.Size=UDim2.new(1,-16,0,62)infoLbl.Position=UDim2.fromOffset(8,34)infoLbl.BackgroundColor3=Color3.fromRGB(32,30,38)infoLbl.Font=Enum.Font.Gotham
infoLbl.TextSize=11
infoLbl.TextColor3=Color3.fromRGB(230,230,235)infoLbl.TextXAlignment=Enum.TextXAlignment.Left
infoLbl.TextYAlignment=Enum.TextYAlignment.Top
infoLbl.TextWrapped=true
infoLbl.Text="Loading..."infoLbl.Parent=frame
Instance.new("UICorner",infoLbl).CornerRadius=UDim.new(0,6)local pad=Instance.new("UIPadding",infoLbl)pad.PaddingLeft=UDim.new(0,7)pad.PaddingTop=UDim.new(0,5)pad.PaddingRight=UDim.new(0,7)local tabBar=Instance.new("Frame")tabBar.Size=UDim2.new(1,-16,0,26)tabBar.Position=UDim2.fromOffset(8,100)tabBar.BackgroundTransparency=1
tabBar.Parent=frame local tabLay=Instance.new("UIListLayout",tabBar)tabLay.FillDirection=Enum.FillDirection.Horizontal
tabLay.Padding=UDim.new(0,4)local bodyWrap=Instance.new("Frame")bodyWrap.Size=UDim2.new(1,-16,1,-138)bodyWrap.Position=UDim2.fromOffset(8,130)bodyWrap.BackgroundTransparency=1
bodyWrap.Parent=frame local tabNames={"Main","Pills","Train","Bosses","Chests","Update1"}local tabButtons,tabPages={},{}local activeTab="Main"for _,tName in ipairs(tabNames)do local tb=Instance.new("TextButton")tb.Size=UDim2.new(1/#tabNames,-3,1,0)tb.Font=Enum.Font.GothamBold
tb.TextSize=10
tb.Text=(tName=="Update1")and "Updates"or tName
tb.Parent=tabBar
Instance.new("UICorner",tb).CornerRadius=UDim.new(0,6)tabButtons[tName]=tb local sf=Instance.new("ScrollingFrame")sf.Size=UDim2.fromScale(1,1)sf.BackgroundTransparency=1
sf.BorderSizePixel=0
sf.ScrollBarThickness=4
sf.ScrollBarImageColor3=Color3.fromRGB(212,168,86)sf.CanvasSize=UDim2.new(0,0,0,0)sf.AutomaticCanvasSize=Enum.AutomaticSize.Y
sf.Visible=(tName=="Main")sf.Parent=bodyWrap local lay=Instance.new("UIListLayout",sf)lay.Padding=UDim.new(0,4)lay.SortOrder=Enum.SortOrder.LayoutOrder local sp=Instance.new("UIPadding",sf)sp.PaddingRight=UDim.new(0,6)tabPages[tName]=sf
end local function clearPage(sf)for _,ch in ipairs(sf:GetChildren())do
if ch:IsA("GuiObject")then ch:Destroy()end
end
end local function mkBtn(parent,order,text,h,bg,fg,sz)local b=Instance.new("TextButton")b.LayoutOrder=order
b.Size=UDim2.new(1,0,0,h or 24)b.BackgroundColor3=bg or Color3.fromRGB(52,52,64)b.TextColor3=fg or Color3.new(1,1,1)b.Font=Enum.Font.GothamSemibold
b.TextSize=sz or 11
b.Text=text
b.Parent=parent
Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)return b
end local function mkLbl(parent,order,text,h,bg,fg,alignLeft)local l=Instance.new("TextLabel")l.LayoutOrder=order
l.Size=UDim2.new(1,0,0,h or 20)l.BackgroundColor3=bg or Color3.fromRGB(32,30,38)l.BackgroundTransparency=bg and 0 or 1
l.TextColor3=fg or Color3.fromRGB(245,214,145)l.Font=Enum.Font.GothamBold
l.TextSize=11
l.TextWrapped=true
l.TextXAlignment=alignLeft and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
l.Text=text
l.Parent=parent
if bg then Instance.new("UICorner",l).CornerRadius=UDim.new(0,6)end
return l
end local function mkRow(parent,order,h)local r=Instance.new("Frame")r.LayoutOrder=order
r.Size=UDim2.new(1,0,0,h or 24)r.BackgroundTransparency=1
r.Parent=parent local rl=Instance.new("UIListLayout",r)rl.FillDirection=Enum.FillDirection.Horizontal
rl.Padding=UDim.new(0,4)return r
end local mainRefreshers={}local function refreshMainToggles()for _,fn in ipairs(mainRefreshers)do fn()end
end local mainPage=tabPages.Main local mainOrd=0 local NOCLIP_MODES={"Smart","Always","Off"}local NOCLIP_STYLE={Smart={text="Noclip: SMART",bg=Color3.fromRGB(42,132,148)},Always={text="Noclip: ALWAYS",bg=Color3.fromRGB(184,118,38)},Off={text="Noclip: OFF",bg=Color3.fromRGB(70,70,82)},}for _,t in ipairs({{"Auto Quest","autoQuest"},{"Auto Pills","autoPills"},{"Auto Pause Pills","autoPausePills"},
{"Auto Breakthrough","autoBreakthrough"},{"Auto Buy Manuals/Pills","autoManuals"},{"Auto Apt/Roots/Gear","autoUpgrade"},{"Auto Save Spawn","autoSaveShrine"},{"Smart Respawn Return","autoRespawnReturn"},{"Fast Travel Shrines","autoFastTravel"},{"Auto Flight (High)","autoFlight"},{"Scan & Avoid","autoScanAvoid"},{"Jump & Dash Boost","autoJumpTravel"},{"Noclip Mode","noclipMode"},
{"Hunt OP Boss Drops","autoBossHunt"},{"Boss Fight Replays","autoBossReplays"},{"Auto Collect Chests","autoChests"},{"Auto Block & Parry","autoBlockParry"},{"Cave Flight","autoCaveFlight"},{"Auto Heaven's Blessing","autoBlessing"},{"Auto Sect Daily (Free)","autoSectFree"},{"Auto Combine Maps","autoCombineMaps"},{"Auto Refine Manuals","autoRefineManuals"},})do
mainOrd+=1 local label,key=t[1],t[2]local btn=mkBtn(mainPage,mainOrd,"",24)local function ref()if key=="noclipMode"then local stDef=NOCLIP_STYLE[state.noclipMode]or NOCLIP_STYLE.Smart
btn.BackgroundColor3=stDef.bg
btn.Text=stDef.text
else
btn.BackgroundColor3=state[key]and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82)btn.Text=label..": "..(state[key]and "ON"or "OFF")end
end
btn.Activated:Connect(function()if key=="noclipMode"then local idx=table.find(NOCLIP_MODES,state.noclipMode)or 1
state.noclipMode=NOCLIP_MODES[(idx%#NOCLIP_MODES)+1]state.autoNoclip=(state.noclipMode=="Always")else
state[key]=not state[key]if key=="autoQuest"and not state[key]then
leaveStation()elseif key=="autoPausePills"and state[key]then
pcall(syncAutoPausePills)elseif key=="autoChests"and state[key]then
state.lastChestCheck=0
state._chestSpawnDirty=true
elseif key=="autoBossHunt"and state[key]then
state._bossSpawnDirty=true
elseif key=="autoBlessing"and state[key]then
state.lastBlessingAttempt=0
elseif key=="autoSectFree"and state[key]then
state.lastSectCheck=0
elseif key=="autoCombineMaps"and state[key]then
state.lastMiscCheck=0
elseif key=="autoRefineManuals"and state[key]then
state.lastRefineCheck=0
end
end
saveUserSettings()ref()end)ref()table.insert(mainRefreshers,ref)end local function buildPillsTab(forceFetch)local pg=tabPages.Pills
clearPage(pg)if forceFetch or not state.pillInvCache or os.clock()-(state.pillInvCacheAt or 0)>=6 then local okI,invI=safeInvoke(R.GetPillInventory,4.0)if okI and type(invI)=="table"then
state.pillInvCache=invI
state.pillInvCacheAt=os.clock()end
end local owned=(state.pillInvCache and type(state.pillInvCache.owned)=="table")and state.pillInvCache.owned or{}local ab=lp:FindFirstChild("ActiveBuffs")local ord=0 local function nxt()ord+=1;return ord end local r1=mkRow(pg,nxt(),24)
 local bAP=mkBtn(r1,1,"Auto Pills: "..(state.autoPills and "ON"or "OFF"),24,state.autoPills and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bAP.Size=UDim2.new(0.5,-2,1,0)bAP.Activated:Connect(function()state.autoPills=not state.autoPills
saveUserSettings();refreshMainToggles();buildPillsTab(false)end)local bPP=mkBtn(r1,2,"Auto Pause: "..(state.autoPausePills and "ON"or "OFF"),24,state.autoPausePills and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bPP.Size=UDim2.new(0.5,-2,1,0)bPP.Activated:Connect(function()state.autoPausePills=not state.autoPausePills
if state.autoPausePills then pcall(syncAutoPausePills)end
saveUserSettings();refreshMainToggles();buildPillsTab(false)end)local bFb=mkBtn(pg,nxt(),"Fallback Auto if 0 Owned: "..(state.pillFallbackAuto and "ON"or "OFF"),24,state.pillFallbackAuto and Color3.fromRGB(165,118,42)or Color3.fromRGB(64,64,76))bFb.Activated:Connect(function()state.pillFallbackAuto=not state.pillFallbackAuto
state.lastPillCheck=0
saveUserSettings();buildPillsTab(false)end)local r2=mkRow(pg,nxt(),22)local bAllA=mkBtn(r2,1,"Reset Both: Auto",22,Color3.fromRGB(58,78,112))bAllA.Size=UDim2.new(0.5,-2,1,0)bAllA.Activated:Connect(function()state.qiPillChoice="Auto";state.bodyPillChoice="Auto";state.lastPillCheck=0
saveUserSettings()task.spawn(function()pcall(syncAutoPausePills)end)buildPillsTab(false)end)local bRef=mkBtn(r2,2,"Refresh Bag",22,Color3.fromRGB(62,60,74))bRef.Size=UDim2.new(0.5,-2,1,0)bRef.Activated:Connect(function()buildPillsTab(true)end)local function buffBadge(pid)local ch=ab and ab:FindFirstChild(pid)if not ch then return ""end local rem=tonumber(ch:GetAttribute("RemainingTime"))or 0
if rem<=0 then return ""end
return ch:GetAttribute("Paused")==true and " [PAUSED]"or " [ACTIVE]"end local function addPillSection(statCap,headerTxt,curChoice,isQi)mkLbl(pg,nxt(),headerTxt.." (Selected: "..tostring(curChoice)..")",20,nil,Color3.fromRGB(245,214,145),true)
 local aSel=(curChoice=="Auto")local bAuto=mkBtn(pg,nxt(),(aSel and "▶ "or "  ").."Auto (Smart by Realm)",24,aSel and Color3.fromRGB(52,130,82)or Color3.fromRGB(45,44,54))bAuto.TextXAlignment=Enum.TextXAlignment.Left
bAuto.Activated:Connect(function()if isQi then state.qiPillChoice="Auto"else state.bodyPillChoice="Auto"end
state.lastPillCheck=0
saveUserSettings()task.spawn(function()pcall(syncAutoPausePills)local tr,stC=isActivelyTraining()if tr and stC==statCap then pcall(ensurePillBuff,statCap,true)end
if activeTab=="Pills"and sg.Parent then buildPillsTab(false)end
end)buildPillsTab(false)end)for _,pd in ipairs(PILL_DEFS)do
if pd.stat==statCap or pd.stat=="Both"then local sel=(curChoice==pd.id)local cnt=tonumber(owned[pd.id])or 0 local bdg=buffBadge(pd.id)local txt=string.format("%s%s [%s x%s] (%d)%s",sel and "▶ "or "  ",pd.name,pd.rarity,tostring(pd.mult),cnt,bdg)local col=sel and Color3.fromRGB(52,130,82)or(bdg==" [ACTIVE]"and Color3.fromRGB(52,85,118)or Color3.fromRGB(45,44,54))
 local bp=mkBtn(pg,nxt(),txt,24,col,cnt>0 and Color3.new(1,1,1)or Color3.fromRGB(165,165,175),11)bp.TextXAlignment=Enum.TextXAlignment.Left
bp.Activated:Connect(function()if isQi then state.qiPillChoice=pd.id else state.bodyPillChoice=pd.id end
state.lastPillCheck=0
saveUserSettings()task.spawn(function()pcall(syncAutoPausePills)local tr,stC=isActivelyTraining()if tr and stC==statCap then pcall(ensurePillBuff,statCap,true)end
if activeTab=="Pills"and sg.Parent then buildPillsTab(false)end
end)buildPillsTab(false)end)end
end
end
addPillSection("Qi","Qi Training Pill:",state.qiPillChoice,true)addPillSection("Physique","Body Training Pill:",state.bodyPillChoice,false)end local function buildTrainTab()local pg=tabPages.Train
clearPage(pg)local ord=0 local function nxt()ord+=1;return ord end
mkLbl(pg,nxt(),"Endgame Training (After All Quests Done)",20,nil,Color3.fromRGB(245,214,145),true)local rMode=mkRow(pg,nxt(),26)for idxM,mInfo in ipairs({{"Auto","Auto"},{"Qi","Qi"},{"Body","Physique"}})do local lbl,modeVal=mInfo[1],mInfo[2]local sel=(state.endgameStatMode==modeVal)local mb=mkBtn(rMode,idxM,(sel and "▶ "or "")..lbl,26,sel and Color3.fromRGB(52,140,82)or Color3.fromRGB(56,55,68),nil,11)mb.Size=UDim2.new(0.333,-3,1,0)
mb.Activated:Connect(function()state.endgameStatMode=modeVal
state.endgameConfigRev=(state.endgameConfigRev or 0)+1
saveUserSettings()buildTrainTab()end)end local curSummary=string.format("Mode: %s | Qi: %s | Body: %s",tostring(state.endgameStatMode),tostring(state.endgameQiStation),tostring(state.endgameBodyStation))mkLbl(pg,nxt(),curSummary,28,Color3.fromRGB(34,33,42),Color3.fromRGB(220,220,230),false)local rAct=mkRow(pg,nxt(),22)local bRef=mkBtn(rAct,1,"Refresh Spots",22,Color3.fromRGB(62,60,74))bRef.Size=UDim2.new(0.5,-2,1,0)
bRef.Activated:Connect(function()buildTrainTab()end)local bClr=mkBtn(rAct,2,"Reset Spots: Auto Best",22,Color3.fromRGB(58,78,112))bClr.Size=UDim2.new(0.5,-2,1,0)bClr.Activated:Connect(function()state.endgameQiStation="Auto";state.endgameBodyStation="Auto"state.endgameConfigRev=(state.endgameConfigRev or 0)+1
saveUserSettings()buildTrainTab()end)local function addSpotList(statCap,titleTxt,curVal,isQi)mkLbl(pg,nxt(),titleTxt,20,nil,Color3.fromRGB(245,214,145),true)local aSel=(curVal=="Auto")local ba=mkBtn(pg,nxt(),(aSel and "▶ "or "  ").."Auto Best (Highest Unlocked)",24,aSel and Color3.fromRGB(52,130,82)or Color3.fromRGB(45,44,54))ba.TextXAlignment=Enum.TextXAlignment.Left
ba.Activated:Connect(function()if isQi then state.endgameQiStation="Auto"else state.endgameBodyStation="Auto"end
state.endgameConfigRev=(state.endgameConfigRev or 0)+1
saveUserSettings()buildTrainTab()end)local okS,list=pcall(getUnlockedStations,statCap,nil,true)if okS and type(list)=="table"then local dedup,ordered={},{}for _,st in ipairs(list)do local nm=st.areaName or st.stationType
if nm and not dedup[nm]then
dedup[nm]=st
table.insert(ordered,st)elseif nm and dedup[nm]and st.mult>(dedup[nm].mult or 0)then
dedup[nm].mult=st.mult
end
end
table.sort(ordered,function(a,b)return(a.mult or 0)>(b.mult or 0)end)for _,st in ipairs(ordered)do
 local nm=st.areaName or st.stationType local sel=(curVal==nm)local tag=st.isZone and " [Zone]"or(st.inCave and " [Cave]"or "")local txt=string.format("%s%s%s (x%s)",sel and "▶ "or "  ",tostring(nm),tag,fmtMult(st.mult))local bs=mkBtn(pg,nxt(),txt,23,sel and Color3.fromRGB(52,130,82)or Color3.fromRGB(44,43,52),nil,11)bs.TextXAlignment=Enum.TextXAlignment.Left
bs.Activated:Connect(function()if isQi then state.endgameQiStation=nm else state.endgameBodyStation=nm end
state.endgameConfigRev=(state.endgameConfigRev or 0)+1
saveUserSettings()buildTrainTab()end)end
end
end
if state.endgameStatMode~="Physique"then
addSpotList("Qi","Qi Spots (Unlocked):",state.endgameQiStation,true)end
if state.endgameStatMode~="Qi"then
addSpotList("Physique","Body Spots (Unlocked):",state.endgameBodyStation,false)end
end local function scanLiveBosses()local _,myHum,myHrp=getChar()local myHp=myHum and myHum.MaxHealth or 0 local now,srvNow=os.clock(),workspace:GetServerTimeNow()local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")local pres=ReplicatedStorage:FindFirstChild("QiSense")and ReplicatedStorage.QiSense:FindFirstChild("Presences")
 local ms=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")local aliveById,nextSpawnById={},{}if am then
for _,m in ipairs(am:GetChildren())do local mid=m:GetAttribute("MobId")local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if mid and mh and mh.Health>0 then local d=(myHrp and mp)and math.floor((mp-myHrp.Position).Magnitude+0.5)or-1 local prev=aliveById[mid]if not prev or(d>=0 and(prev.dist<0 or d<prev.dist))then
aliveById[mid]={dist=d,hp=mh.MaxHealth}end
end
end
end
if pres then
for _,cfg in ipairs(pres:GetChildren())do
if cfg:GetAttribute("Kind")=="Boss"then local mid=cfg:GetAttribute("MobId")if mid and not aliveById[mid]then local pp=toVec3(cfg:GetAttribute("Position"))local d=(myHrp and pp)and math.floor((pp-myHrp.Position).Magnitude+0.5)or-1
aliveById[mid]={dist=d,hp=0}end
end
end
end
if ms then
for _,sp in ipairs(ms:GetDescendants())do
if sp~=am and not sp:IsDescendantOf(am)then local mid=sp:GetAttribute("MobId")local nextAt=tonumber(sp:GetAttribute("NextSpawnAt"))if mid and nextAt and nextAt>srvNow then local rem=math.floor(nextAt-srvNow)if not nextSpawnById[mid]or rem<nextSpawnById[mid]then
nextSpawnById[mid]=rem
end
end
end
end
end local res={}for _,def in ipairs(BOSS_DROP_DEFS)do local al=aliveById[def.mob]if not al and def.variants then
for _,v in ipairs(def.variants)do
if aliveById[v]then al=aliveById[v];break end
end
end local cdRem=math.max(0,math.floor((state.bossHuntCooldowns[def.mob]or 0)-now))local tooStrong=(al~=nil and al.hp>0 and myHp>0 and myHp<al.hp*def.minHpRatio)res[def.mob]={alive=(al~=nil),dist=al and al.dist or-1,tooStrong=tooStrong,nextIn=nextSpawnById[def.mob],cdRem=cdRem,}end
return res
end local function buildBossesTab()local pg=tabPages.Bosses local prevPos=pg.CanvasPosition
clearPage(pg)ensureBossFilterDefaults()local ord=0 local function nxt()ord+=1;return ord end local bAB=mkBtn(pg,nxt(),"Auto Hunt Bosses: "..(state.autoBossHunt and "ON"or "OFF"),24,state.autoBossHunt and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bAB.Activated:Connect(function()state.autoBossHunt=not state.autoBossHunt
if state.autoBossHunt then state._bossSpawnDirty=true end
saveUserSettings();refreshMainToggles();buildBossesTab()end)local bFG=mkBtn(pg,nxt(),"Auto Fortune Gear (Safe Bosses): "..(state.autoFortuneBossGear~=false and "ON"or "OFF"),24,state.autoFortuneBossGear~=false and Color3.fromRGB(165,130,42)or Color3.fromRGB(70,70,82))bFG.Activated:Connect(function()state.autoFortuneBossGear=not(state.autoFortuneBossGear~=false)saveUserSettings();buildBossesTab()end)
 local isSelMode=((state.bossHuntMode or "Selected")=="Selected")local bHMode=mkBtn(pg,nxt(),"Hunt Mode: "..(isSelMode and "SELECTED (ALL SPAWNS)"or "MISSING DROPS ONLY"),24,isSelMode and Color3.fromRGB(52,120,150)or Color3.fromRGB(160,110,42))bHMode.Activated:Connect(function()state.bossHuntMode=isSelMode and "Missing"or "Selected"state._bossSpawnDirty=true
saveUserSettings();buildBossesTab()end)local bCave=mkBtn(pg,nxt(),"Include Cave Bosses: "..(state.bossIncludeCave~=false and "ON"or "OFF"),24,state.bossIncludeCave~=false and Color3.fromRGB(52,140,82)or Color3.fromRGB(125,65,65))bCave.Activated:Connect(function()state.bossIncludeCave=(state.bossIncludeCave==false)state._bossSpawnDirty=true
saveUserSettings();buildBossesTab()end)mkLbl(pg,nxt(),"Boss Fight Replays (First 3 Fights Give Drops):",20,nil,Color3.fromRGB(245,214,145),true)local bRep=mkBtn(pg,nxt(),"Boss Fight Replays: "..(state.autoBossReplays and "ON"or "OFF"),24,state.autoBossReplays and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bRep.Activated:Connect(function()state.autoBossReplays=not state.autoBossReplays
saveUserSettings();refreshMainToggles();buildBossesTab()end)local rRep=mkRow(pg,nxt(),22)local yCnt=getReplayCount("Yanluo")local bRepY=mkBtn(rRep,1,string.format("Yanluo (%d/3): %s",yCnt,state.replayYanluo~=false and "ON"or "OFF"),22,state.replayYanluo~=false and Color3.fromRGB(52,120,150)or Color3.fromRGB(70,70,82))bRepY.Size=UDim2.new(0.35,-2,1,0)bRepY.Activated:Connect(function()state.replayYanluo=(state.replayYanluo==false)
saveUserSettings();buildBossesTab()end)local dCnt=getReplayCount("HeartDemon")local bRepD=mkBtn(rRep,2,string.format("Demon (%d/3): %s",dCnt,state.replayHeartDemon~=false and "ON"or "OFF"),22,state.replayHeartDemon~=false and Color3.fromRGB(52,120,150)or Color3.fromRGB(70,70,82))bRepD.Size=UDim2.new(0.35,-2,1,0)bRepD.Activated:Connect(function()state.replayHeartDemon=(state.replayHeartDemon==false)saveUserSettings();buildBossesTab()end)
 local bRepLim=mkBtn(rRep,3,state.replayLimit3~=false and "Stop @ 3"or "Unlimited",22,state.replayLimit3~=false and Color3.fromRGB(160,110,42)or Color3.fromRGB(92,68,138))bRepLim.Size=UDim2.new(0.30,-2,1,0)bRepLim.Activated:Connect(function()state.replayLimit3=(state.replayLimit3==false)saveUserSettings();buildBossesTab()end)local rRepAct=mkRow(pg,nxt(),22)local bRepRst=mkBtn(rRepAct,1,"Reset 3/3 Count",22,Color3.fromRGB(62,60,74))
bRepRst.Size=UDim2.new(0.45,-2,1,0)bRepRst.Activated:Connect(function()state.replayCounts={}state.replayCooldowns={}saveUserSettings();buildBossesTab()end)local bRepNow=mkBtn(rRepAct,2,"Run Replay Now",22,Color3.fromRGB(52,140,82))bRepNow.Size=UDim2.new(0.55,-2,1,0)bRepNow.Activated:Connect(function()if state._manualU1Task then return end
state._manualU1Task=true
task.spawn(function()local gRB=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.runBossReplays;if gRB then pcall(gRB,true)end
state._manualU1Task=nil
saveUserSettings()pcall(buildBossesTab)end)end)local gEnvR=getgenv and getgenv().__TocEnv local riftInfo=(gEnvR and gEnvR.getFallenRiftClockInfo and gEnvR.getFallenRiftClockInfo())or{open=false,opensIn=0,closesIn=0}local riftTimeStr
if riftInfo.open then
riftTimeStr=riftInfo.closesIn>0
and string.format("OPEN (%dm%02ds left)",math.floor(riftInfo.closesIn/60),riftInfo.closesIn%60)or "OPEN"elseif riftInfo.opensIn>0 then
riftTimeStr=string.format("Opens in %dm%02ds",math.floor(riftInfo.opensIn/60),riftInfo.opensIn%60)else
riftTimeStr="Closed"end
mkLbl(pg,nxt(),"Fallen Rift Bosses (Loose Immortal) — "..riftTimeStr,20,nil,riftInfo.open and Color3.fromRGB(160,255,190)or Color3.fromRGB(245,214,145),true)local rRift=mkRow(pg,nxt(),22)local bRiftAuto=mkBtn(rRift,1,"Auto Fallen Rift: "..(state.autoFallenRift and "ON"or "OFF"),22,state.autoFallenRift and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bRiftAuto.Size=UDim2.new(0.58,-2,1,0)bRiftAuto.Activated:Connect(function()
state.autoFallenRift=not(state.autoFallenRift==true)state.lastFallenRiftCheck=0
saveUserSettings();buildBossesTab()end)local bRiftGo=mkBtn(rRift,2,riftInfo.open and "Enter Rift Now"or "Wait Rift",22,riftInfo.open and Color3.fromRGB(130,75,185)or Color3.fromRGB(58,56,68))bRiftGo.Size=UDim2.new(0.42,-2,1,0)bRiftGo.Activated:Connect(function()if state._manualU1Task or not(gEnvR and gEnvR.isFallenRiftOpenNow and gEnvR.isFallenRiftOpenNow())then return end
state._manualU1Task=true
task.spawn(function()pcall(gEnvR.runFallenRiftCycle,true)state._manualU1Task=nil
pcall(buildBossesTab)end)end)do local stayOn=state.fallenRiftStayAfterBoss~=false local bRiftStay=mkBtn(pg,nxt(),stayOn and "After Rift Bosses: Stay & Farm (Ore/Mobs)"or "After Rift Bosses: Leave & Farm Outside",22,stayOn and Color3.fromRGB(48,126,108)or Color3.fromRGB(148,102,46),nil,10)bRiftStay.Activated:Connect(function()state.fallenRiftStayAfterBoss=not stayOn
if state.fallenRiftStayAfterBoss then state._fallenRiftClearedOpensAt=nil end
state.lastFallenRiftCheck=0
saveUserSettings();buildBossesTab()end)end local pityMap,pityOwnedMap={},{}local bpRawUI=lp:GetAttribute("BossPity")if type(bpRawUI)=="string"and bpRawUI~=""then local okP,bpD=pcall(function()return HttpService:JSONDecode(bpRawUI)end)if okP and type(bpD)=="table"then
pityMap=type(bpD.b)=="table"and bpD.b or{}pityOwnedMap=type(bpD.o)=="table"and bpD.o or{}end
end local ownedRelicStr=tostring(lp:GetAttribute("RelicsOwned")or "")local genPity=pityMap.FallenImmortalGeneral and tonumber(pityMap.FallenImmortalGeneral.FallenImmortalSeal)or 0 local genHasSeal=ownedRelicStr:find("FallenImmortalSeal",1,true)~=nil local ascHasHeart=ownedRelicStr:find("FallenSovereignHeart",1,true)~=nil local ascHasSkill=pityOwnedMap.FallenImmortalAscendant and pityOwnedMap.FallenImmortalAscendant.HeartDemonHarvest==true
 local ascPity=pityMap.FallenImmortalAscendant and tonumber(pityMap.FallenImmortalAscendant.FallenSovereignHeart)or 0
mkLbl(pg,nxt(),string.format("  • Fallen Immortal General [B] | Jade Seal: %s",genHasSeal and "OWNED"or("Pity "..tostring(genPity))),20,Color3.fromRGB(36,34,46),Color3.fromRGB(220,215,240),true)mkLbl(pg,nxt(),string.format("  • Heart-Demon Ascendant [SB] | Heart: %s | Harvest: %s",ascHasHeart and "OWNED"or("Pity "..tostring(ascPity).."/150"),ascHasSkill and "OWNED"or "Need"),20,Color3.fromRGB(40,32,48),Color3.fromRGB(245,195,225),true)
 local rPre=mkRow(pg,nxt(),22)local bMaj=mkBtn(rPre,1,"Major (6)",22,Color3.fromRGB(58,78,112))bMaj.Size=UDim2.new(0.26,-2,1,0)bMaj.Activated:Connect(function()for _,def in ipairs(BOSS_DROP_DEFS)do state.bossFilter[def.mob] =(def.defaultOn ==true)end
state.bossHuntCooldowns={};state._bossSpawnDirty=true
saveUserSettings();buildBossesTab()end)local bAll=mkBtn(rPre,2,"All ("..#BOSS_DROP_DEFS..")",22,Color3.fromRGB(64,110,86))bAll.Size=UDim2.new(0.24,-2,1,0)bAll.Activated:Connect(function()for _,def in ipairs(BOSS_DROP_DEFS)do state.bossFilter[def.mob] =true end
state.bossHuntCooldowns={};state._bossSpawnDirty=true
saveUserSettings();buildBossesTab()end)local bNon=mkBtn(rPre,3,"None",22,Color3.fromRGB(98,62,68))bNon.Size=UDim2.new(0.22,-2,1,0)bNon.Activated:Connect(function()for _,def in ipairs(BOSS_DROP_DEFS)do state.bossFilter[def.mob] =false end
saveUserSettings();buildBossesTab()end)local bClr=mkBtn(rPre,4,"Clear CD",22,Color3.fromRGB(62,60,74))bClr.Size=UDim2.new(0.28,-2,1,0)bClr.Activated:Connect(function()state.bossHuntCooldowns={};state.lastBossHunt=0;state.lastCaveBossHunt=0
state._bossSpawnDirty=true
buildBossesTab()end)mkLbl(pg,nxt(),"Select Bosses (Click to Toggle):",20,nil,Color3.fromRGB(245,214,145),true)local alchBossOn=isAlchemyAutoBossHuntActive()if alchBossOn or state._alchemyBossForce then
mkLbl(pg,nxt(),"Note: Alchemy Auto-Boss Hunt ON — 5 Great Bosses ([Alch]) included automatically (checkboxes saved).",18,nil,Color3.fromRGB(145,225,200),false)end local function isUserBossChecked(def)if type(state.bossFilter)~="table"then return def.defaultOn==true end local v=state.bossFilter[def.mob]if v==nil then return def.defaultOn==true end
return v==true
end local okRadar,radar=pcall(scanLiveBosses)radar=(okRadar and type(radar)=="table")and radar or{}for _,def in ipairs(BOSS_DROP_DEFS)do local on=isUserBossChecked(def)local viaAlch=alchBossOn and ALCHEMY_GREAT_BOSS_SET[def.mob]==true local effOn=on or viaAlch local info=radar[def.mob]or{}local tag=(def.tier=="SuperBoss"and "[SB]"or(def.tier=="MiniBoss"and "[Mini]"or "[B]"))
..(def.cave and "[Cave]"or "")
..(viaAlch and "[Alch]"or "")local stBadge
if info.tooStrong then
stBadge="TooStrong"elseif info.alive then
stBadge=info.dist>=0 and("ALIVE "..tostring(info.dist).."m")or "ALIVE"elseif(info.cdRem or 0)>0 then
stBadge="CD "..tostring(info.cdRem).."s"elseif info.nextIn and info.nextIn>0 then
stBadge=info.nextIn>=60
and string.format("in %dm%02ds",math.floor(info.nextIn/60),info.nextIn%60)or string.format("in %ds",info.nextIn)else
stBadge="Wait"end local bg=on
and(info.alive and Color3.fromRGB(48,128,76)or Color3.fromRGB(50,88,66))or(viaAlch and(info.alive and Color3.fromRGB(42,114,102)or Color3.fromRGB(44,78,76))or(info.alive and Color3.fromRGB(68,62,46)or Color3.fromRGB(44,43,52)))local fg=(info.alive and not info.tooStrong)and(effOn and Color3.fromRGB(220,255,220)or Color3.fromRGB(245,214,145))or(effOn and Color3.new(1,1,1)or Color3.fromRGB(165,165,175))local pitySuffix=""
 local bpBoss=pityMap[def.mob]if type(bpBoss)=="table"then local maxP=0
for _,pv in pairs(bpBoss)do local n=tonumber(pv)or 0
if n>maxP then maxP=n end
end
if maxP>0 then
pitySuffix=" | P:"..tostring(maxP)end
end local txt=string.format("%s%s %s | %s%s",on and "▶ "or "  ",def.name or def.mob,tag,stBadge,pitySuffix)local bb=mkBtn(pg,nxt(),txt,24,bg,fg,10)bb.TextXAlignment=Enum.TextXAlignment.Left
bb.Activated:Connect(function()local nxtOn=not isUserBossChecked(def)state.bossFilter[def.mob]=nxtOn
state.bossHuntCooldowns[def.mob]=nil
for _,v in ipairs(def.variants or{})do state.bossHuntCooldowns[v] =nil end
if nxtOn then state._bossSpawnDirty=true end
saveUserSettings();buildBossesTab()end)end
task.defer(function()if pg.Parent then pg.CanvasPosition=prevPos end
end)end local function buildChestsTab()local pg=tabPages.Chests local prevPos=pg.CanvasPosition
clearPage(pg)local ord=0 local function nxt()ord+=1;return ord end local bAC=mkBtn(pg,nxt(),"Auto Collect Chests: "..(state.autoChests and "ON"or "OFF"),24,state.autoChests and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bAC.Activated:Connect(function()state.autoChests=not state.autoChests
if state.autoChests then state.lastChestCheck=0;state._chestSpawnDirty=true end
saveUserSettings();refreshMainToggles();buildChestsTab()end)local isAll=(state.chestCollectAll~=false)local bMode=mkBtn(pg,nxt(),"Collection Mode: "..(isAll and "ALL CHESTS"or "CUSTOM FILTER"),24,isAll and Color3.fromRGB(52,120,150)or Color3.fromRGB(160,110,42))bMode.Activated:Connect(function()state.chestCollectAll=not isAll
state.lastChestCheck=0;state._chestSpawnDirty=true
saveUserSettings();buildChestsTab()end)local bGrd=mkBtn(pg,nxt(),"Include Guarded Chests (Rep): "..(state.chestIncludeGuarded~=false and "ON"or "OFF"),24,state.chestIncludeGuarded~=false and Color3.fromRGB(52,140,82)or Color3.fromRGB(125,65,65))bGrd.Activated:Connect(function()state.chestIncludeGuarded=(state.chestIncludeGuarded==false)state.lastChestCheck=0;state._chestSpawnDirty=true
saveUserSettings();buildChestsTab()end)local bSkipLow=mkBtn(pg,nxt(),"Skip T1-3 @ >=1Mx (Jade Cap): "..(state.skipLowChestsAtEndgame==true and "ON"or "OFF"),24,state.skipLowChestsAtEndgame==true and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bSkipLow.Activated:Connect(function()state.skipLowChestsAtEndgame=not(state.skipLowChestsAtEndgame==true)state.chestCfgVer=2
state.lastChestCheck=0;state._chestSpawnDirty=true
saveUserSettings();buildChestsTab()end)local rPre=mkRow(pg,nxt(),22)local bAllOn=mkBtn(rPre,1,"All Tiers ON",22,Color3.fromRGB(58,78,112))bAllOn.Size=UDim2.new(0.34,-2,1,0)bAllOn.Activated:Connect(function()state.chestCollectAll=true
for _,def in ipairs(CHEST_TIER_DEFS)do state.chestFilter[def.key] =true end
state.lastChestCheck=0;saveUserSettings();buildChestsTab()end)local bJade=mkBtn(rPre,2,"Jade Only (T3-5)",22,Color3.fromRGB(80,105,155))bJade.Size=UDim2.new(0.36,-2,1,0)bJade.Activated:Connect(function()state.chestCollectAll=false
state.chestFilter={T1=false,T2=false,T3=true,T4=true,T5=true,Buried=false}state.lastChestCheck=0;saveUserSettings();buildChestsTab()end)local bRef=mkBtn(rPre,3,"Scan Map",22,Color3.fromRGB(62,60,74))bRef.Size=UDim2.new(0.30,-2,1,0)bRef.Activated:Connect(function()buildChestsTab()end)mkLbl(pg,nxt(),"Chest Tiers & Rarity Filter:",20,nil,Color3.fromRGB(245,214,145),true)for _,def in ipairs(CHEST_TIER_DEFS)do
 local on=isAll or(state.chestFilter and state.chestFilter[def.key]==true)local tag=isAll and "ON (All)"or(on and "ON"or "OFF")local c=def.color local fg=on and Color3.fromRGB(c[1],c[2],c[3])or Color3.fromRGB(145,145,155)local bg=on and Color3.fromRGB(40,48,52)or Color3.fromRGB(42,38,44)local bt=mkBtn(pg,nxt(),string.format("  %s  —  %s",def.label,tag),23,bg,fg,11)bt.TextXAlignment=Enum.TextXAlignment.Left
bt.Activated:Connect(function()if state.chestCollectAll~=false then
state.chestCollectAll=false
for _,d2 in ipairs(CHEST_TIER_DEFS)do
state.chestFilter[d2.key]=(d2.key~=def.key)end
else
state.chestFilter[def.key]=not(state.chestFilter[def.key]==true)end
state.lastChestCheck=0
saveUserSettings();buildChestsTab()end)end local okSc,live=pcall(scanLiveMapChests)live=(okSc and type(live)=="table")and live or{}mkLbl(pg,nxt(),string.format("Live Chests on Map (%d):",#live),20,nil,Color3.fromRGB(245,214,145),true)if #live==0 then
mkLbl(pg,nxt(),"  No active chests detected right now",22,Color3.fromRGB(32,30,38),Color3.fromRGB(170,170,180),true)else
for i =1,math.min(#live,14)do local item=live[i]local c=item.color or{200,200,200}local dimmed=(item.status=="Filtered Out"or item.status=="Skipped (Jade Cap)"or item.sealedEvent)local fg=dimmed and Color3.fromRGB(155,155,165)or Color3.fromRGB(c[1],c[2],c[3])local dStr=item.dist>=0 and(tostring(item.dist).."m")or "?m"local txt=string.format(" %s | %s (%s)",item.tierLabel,item.status,dStr)mkLbl(pg,nxt(),txt,22,Color3.fromRGB(34,33,42),fg,true)end
end
task.defer(function()if pg.Parent then pg.CanvasPosition=prevPos end
end)end local function buildUpdate1Tab(forceFetch)local pg=tabPages.Update1 local prevPos=pg.CanvasPosition
clearPage(pg)local ord=0 local function nxt()ord+=1;return ord end local snap=getUpdate1Snapshot(forceFetch==true)mkLbl(pg,nxt(),"Fast-Max Progress (Update 1):",20,nil,Color3.fromRGB(245,214,145),true)
 local gateText=string.format("Path Fist Lv.%d/16 | Law Thunder Lv.%d/3 (%d comp)",snap.fistLv or 0,snap.lawThunderLv or 0,snap.lawThunderComp or 0)mkLbl(pg,nxt(),gateText,24,Color3.fromRGB(34,33,42),Color3.fromRGB(215,245,220),true)local sumText=string.format("Awaken: %d/5 | BloodEvo: %d/9 | Relics: %d/10 | Mine Lv.%d | Forge Lv.%d",snap.awakenDone or 0,snap.evoDone or 0,snap.relicsOwned or 0,snap.miningLv or 1,snap.forgingLv or 1)
mkLbl(pg,nxt(),sumText,28,Color3.fromRGB(34,33,42),Color3.fromRGB(245,214,145),true)local bis=getBiSProgressSummary and getBiSProgressSummary(snap.forge)or nil local bisText=bis and string.format("BiS Chaos Flawless: Cbt %d/5 | Frt %d/5 | Qi %d/5 | Bdy %d/5 | Sol %d/5 (Set: %s)",bis.Combat and bis.Combat.flawless or 0,bis.Fortune and bis.Fortune.flawless or 0,bis.Qi and bis.Qi.flawless or 0,bis.Body and bis.Body.flawless or 0,
bis.Soul and bis.Soul.flawless or 0,tostring(state._activeGearSet or "None"))or "BiS Chaos Flawless: Scanning..."mkLbl(pg,nxt(),bisText,28,Color3.fromRGB(30,36,44),Color3.fromRGB(168,224,255),true)local gEnvU1=getgenv and getgenv().__TocEnv local rInfoU1=(gEnvU1 and gEnvU1.getFallenRiftClockInfo and gEnvU1.getFallenRiftClockInfo())or{open=false,opensIn=0,closesIn=0}local rStrU1=rInfoU1.open
and(rInfoU1.closesIn>0 and string.format("OPEN %dm%02ds",math.floor(rInfoU1.closesIn/60),rInfoU1.closesIn%60)or "OPEN")or(rInfoU1.opensIn>0 and string.format("in %dm%02ds",math.floor(rInfoU1.opensIn/60),rInfoU1.opensIn%60)or "Closed")local egText=string.format("Soul Stage %d/6 | Jade: %d | Petals: %d | Rift: %s | Ghost: %s",snap.soulStage or 1,snap.jade or 0,snap.winterPetals or 0,rStrU1,
workspace:GetAttribute("GhostMarketOpen")==true and "OPEN"or "Closed")mkLbl(pg,nxt(),egText,24,Color3.fromRGB(34,33,42),Color3.fromRGB(228,200,255),true)local fMats=snap.forge and snap.forge.materials or{}local matText=string.format("Mats: Silk %d/50 | Wood %d/30 | Hide %d/60 | Coal %d/150 | Chaos %d (Ore %d)",tonumber(fMats.SpiritSilk)or 0,tonumber(fMats.SpiritWood)or 0,tonumber(fMats.BeastHide)or 0,tonumber(fMats.SpiritCoal)or 0,
tonumber(fMats.ChaosIronIngot)or 0,tonumber(fMats.PrimordialChaosOre)or 0)mkLbl(pg,nxt(),matText,26,Color3.fromRGB(32,38,36),Color3.fromRGB(190,245,200),true)if state._wearUrgent then
mkLbl(pg,nxt(),"Weapon Wear Alert: "..tostring(state._wearUrgent).." (Needs Mend)",22,Color3.fromRGB(120,48,48),Color3.new(1,1,1),true)end local function addU1Toggle(lbl,key,cb)local on=state[key]==true local b=mkBtn(pg,nxt(),lbl..": "..(on and "ON"or "OFF"),24,on and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82),nil,11)b.Activated:Connect(function()state[key]=not(state[key]==true)if cb then cb()end
saveUserSettings()buildUpdate1Tab(false)end)end
addU1Toggle("Auto Path/Law + Breakthrough","autoPathLaw")addU1Toggle("Turbo Grind Fist Lv20 & Law Lv9","autoPathTurbo")addU1Toggle("Auto Mine Cave Ore (Perfect)","autoMining",function()state.lastMiningCheck=0 end)addU1Toggle("Buy Jade Dragon Pick (150 Jade)","autoBuyJadePick")addU1Toggle("Auto Smelt, Forge & Equip Gear","autoForge",function()state.lastForgeCheck=0 end)addU1Toggle("Auto Forge Minigame (3D Perfect)","autoForgeMinigame")
addU1Toggle("Auto Mend Worn Weapon","autoMendWeapon")addU1Toggle("Auto Use Boss Summon Tickets","autoBossTickets",function()state.lastTicketCheck=0 end)addU1Toggle("Auto Soul Projection (Near Body)","autoSoulProj")mkLbl(pg,nxt(),"BiS 5-Set Forge & Dynamic Gear Swap:",20,nil,Color3.fromRGB(168,224,255),true)addU1Toggle("Auto BiS 5-Set Chaos Forge (+10)","autoBiSForge",function()state.lastForgeCheck=0 end)
addU1Toggle("Use Jade for +7..+10 Refine","autoJadeRefine",function()state.lastForgeCheck=0 end)local rBiSSets=mkRow(pg,nxt(),22)for idxBS,bsName in ipairs({"Fortune","Combat","Soul","Qi","Body"})do
state.bisSetEnabled=type(state.bisSetEnabled)=="table"and state.bisSetEnabled or{}local onSet=state.bisSetEnabled[bsName]~=false local bsb=mkBtn(rBiSSets,idxBS,(onSet and "✓"or "✕")..bsName,22,onSet and Color3.fromRGB(48,128,86)or Color3.fromRGB(72,54,58),nil,9)bsb.Size=UDim2.new(0.2,-3,1,0)bsb.Activated:Connect(function()state.bisSetEnabled[bsName]=not onSet
state.lastForgeCheck=0
saveUserSettings();buildUpdate1Tab(false)end)end
addU1Toggle("Auto Gather Forge Mats (Heavy Stockpile)","autoGatherForgeMats",function()state.lastForgeMatGatherCheck=0 end)addU1Toggle("Auto Swap Gear Sets (5 Builds)","autoSwapGearSet")addU1Toggle("Auto Salvage Non-Flawless (Safe)","autoSalvageTrash")local rWep=mkRow(pg,nxt(),22)for idxW,wKind in ipairs({"Sword","Dagger","Spear","Greatsword"})do local sel=(state.combatWeaponKind or "Sword")==wKind
 local wb=mkBtn(rWep,idxW,(sel and "▶ "or "")..wKind,22,sel and Color3.fromRGB(168,112,48)or Color3.fromRGB(52,52,64),nil,9)wb.Size=UDim2.new(0.25,-3,1,0)wb.Activated:Connect(function()state.combatWeaponKind=wKind
saveUserSettings();buildUpdate1Tab(false)end)end local rSwap=mkRow(pg,nxt(),22)for idxS,sName in ipairs({"Fortune","Combat","Soul","Qi","Body"})do local sel=state._activeGearSet==sName local sb=mkBtn(rSwap,idxS,sName,22,sel and Color3.fromRGB(52,138,120)or Color3.fromRGB(48,52,66),nil,9)sb.Size=UDim2.new(0.2,-3,1,0)sb.Activated:Connect(function()task.spawn(function()if equipBestGearSet then equipBestGearSet(sName,true)end
buildUpdate1Tab(true)end)end)end
mkLbl(pg,nxt(),"Smart Shops & Endgame Events:",20,nil,Color3.fromRGB(228,200,255),true)addU1Toggle("Auto Buy Supplies (All SpiritStones, No Jade)","autoBuySupplies",function()state.lastMerchantCheck=0;state.lastMerchantSuppliesAt=0;state.merchantSuppliesResetAt=0 end)addU1Toggle("Merchant Forge Mats (Capped Fallback)","autoBuyMerchantForgeMats",function()state.lastMerchantCheck=0 end)
addU1Toggle("Auto Ghost Market (No Jade)","autoGhostMarket",function()state.lastGhostMarketCheck=0 end)do local gmMode=state.ghostMarketBuyMode or((state.ghostMarketAllowDemonic==false)and "Safe"or "Essentials")local gmLbl=(gmMode=="All")and "Ghost Market: Buy ALL SpiritStones (No Jade/Trap)"or((gmMode=="Essentials")and "Ghost Market: Essentials + Demonic (No Jade)"or "Ghost Market: Safe Essentials Only (Rep 0)")
 local gmCol=(gmMode=="All")and Color3.fromRGB(56,134,92)or((gmMode=="Essentials")and Color3.fromRGB(142,74,52)or Color3.fromRGB(54,96,126))local bGm=mkBtn(pg,nxt(),gmLbl,22,gmCol,nil,10)bGm.Activated:Connect(function()local nextM=(gmMode=="Essentials")and "All"or((gmMode=="All")and "Safe"or "Essentials")state.ghostMarketBuyMode=nextM
state.ghostMarketAllowDemonic=(nextM~="Safe")state.lastGhostMarketCheck=0
saveUserSettings();buildUpdate1Tab(false)end)end
addU1Toggle("Auto Winter Fortune 2026","autoWinterFortune",function()state.lastWinterCheck=0 end)addU1Toggle("Auto Sect Shop (Pillars/Pills)","autoSectShop",function()state.lastSectShopCheck=0 end)addU1Toggle("Auto Fallen Rift (Tier 6 Ore + Boss)","autoFallenRift",function()state.lastFallenRiftCheck=0 end)do local stayOn=state.fallenRiftStayAfterBoss~=false
 local bRiftStayU1=mkBtn(pg,nxt(),stayOn and "Fallen Rift After Boss: Stay & Farm (Ore/Mobs)"or "Fallen Rift After Boss: Leave & Farm Outside",22,stayOn and Color3.fromRGB(48,126,108)or Color3.fromRGB(148,102,46),nil,10)bRiftStayU1.Activated:Connect(function()state.fallenRiftStayAfterBoss=not stayOn
if state.fallenRiftStayAfterBoss then state._fallenRiftClearedOpensAt=nil end
state.lastFallenRiftCheck=0
saveUserSettings();buildUpdate1Tab(false)end)end
addU1Toggle("Auto Soul Cultivation (Stage 1->6)","autoSoulCultivation",function()state.lastSoulCultCheck=0 end)do local soOn=state.soulOnlyFocusMode==true local bSoulOnly=mkBtn(pg,nxt(),soOn and "Soul-Only Focus Mode: ON (Pure Soul Farm)"or "Soul-Only Focus Mode: OFF (Normal All-In-One)",22,soOn and Color3.fromRGB(130,68,172)or Color3.fromRGB(58,56,70),nil,10)bSoulOnly.Activated:Connect(function()state.soulOnlyFocusMode=not soOn
if state.soulOnlyFocusMode then
state.autoSoulCultivation=true
state.miningOnlyMode=false
state.alchemyOnlyMode=false
end
state.lastSoulCultCheck=0
saveUserSettings();buildUpdate1Tab(false)end)local moOn=state.miningOnlyMode==true local bMineOnly=mkBtn(pg,nxt(),moOn and "Mining + Shop Mode: ON (Ore & Shops Only)"or "Mining + Shop Mode: OFF (Normal All-In-One)",22,moOn and Color3.fromRGB(178,122,42)or Color3.fromRGB(58,56,70),nil,10)bMineOnly.Activated:Connect(function()state.miningOnlyMode=not moOn
if state.miningOnlyMode then
state.soulOnlyFocusMode=false
state.alchemyOnlyMode=false
state.autoMining=true
end
state.lastMiningCheck=0
saveUserSettings();buildUpdate1Tab(false)end)local aoOn=state.alchemyOnlyMode==true local bAlchOnly=mkBtn(pg,nxt(),aoOn and "Alchemy Focus Mode: ON (Grind Max Lv.14)"or "Alchemy Focus Mode: OFF (Normal All-In-One)",22,aoOn and Color3.fromRGB(46,152,118)or Color3.fromRGB(58,56,70),nil,10)bAlchOnly.Activated:Connect(function()state.alchemyOnlyMode=not aoOn
if state.alchemyOnlyMode then
state.soulOnlyFocusMode=false
state.miningOnlyMode=false
state.autoAlchemy=true local alchLvCur=tonumber(state._alchemySnap and state._alchemySnap.alchemy and state._alchemySnap.alchemy.level)or tonumber(lp:GetAttribute("AlchemyLevel"))or 1
if alchLvCur<14 then
state.autoAlchemyGather=true
end
state.autoAlchemyRefine=true
end
state.lastAlchemyCheck=0
state.lastAlchemyGatherCheck=0
saveUserSettings();buildUpdate1Tab(false)end)end
addU1Toggle("Soul Noclip + Short Snap (<=60m)","soulNoclipSnap")addU1Toggle("All-In-One Soul Dual-Task (Train + Farm)","soulDualTask")addU1Toggle("Dual-Task Farm Lowest Path","soulDualTaskPath")addU1Toggle("Auto VoidTear Portal Travel (24 Spots)","autoVoidTear")addU1Toggle("Auto Equip Best Relics (Qi/Phys/Luck)","autoRelics",function()state._lastRelicSwapAt=0 end)addU1Toggle("Auto Evolve Bloodlines (4/9 -> 9/9)","autoEvolveBloodlines")
 local rPre=mkRow(pg,nxt(),24)for idxP,pName in ipairs({"Balanced","Cultivation","Combat"})do local sel=(state.forgeRunePreset or "Balanced")==pName local pb=mkBtn(rPre,idxP,(sel and "▶ "or "")..pName,24,sel and Color3.fromRGB(52,120,150)or Color3.fromRGB(52,52,64),nil,10)pb.Size=UDim2.new(0.333,-3,1,0)pb.Activated:Connect(function()state.forgeRunePreset=pName
saveUserSettings();buildUpdate1Tab(false)end)end local function runManualU1(fn)if state._manualU1Task then return end
task.spawn(function()state._manualU1Task=true local prevAQ=state.autoQuest
state.autoQuest=true
pcall(fn)state.autoQuest=prevAQ
state._manualU1Task=nil
pcall(buildUpdate1Tab,true)end)end local rAct=mkRow(pg,nxt(),24)local bMine=mkBtn(rAct,1,"Mine Cave Now",24,Color3.fromRGB(64,110,86),nil,10)bMine.Size=UDim2.new(0.333,-3,1,0)bMine.Activated:Connect(function()runManualU1(function()runAutoMining(3,1,true)end)end)local bFrg=mkBtn(rAct,2,"Smelt & Forge",24,Color3.fromRGB(160,110,42),nil,10)bFrg.Size=UDim2.new(0.333,-3,1,0)
bFrg.Activated:Connect(function()runManualU1(function()runForgeUpgradeCycle(true)end)end)local bMend=mkBtn(rAct,3,"Mend Gear",24,Color3.fromRGB(58,78,112),nil,10)bMend.Size=UDim2.new(0.333,-3,1,0)bMend.Activated:Connect(function()runManualU1(function()state._wearUrgent="Manual";checkAndMendGear()end)end)local rAct2=mkRow(pg,nxt(),24)local bBis=mkBtn(rAct2,1,"Build BiS Now",24,Color3.fromRGB(142,92,168),nil,10)bBis.Size=UDim2.new(0.333,-3,1,0)
bBis.Activated:Connect(function()runManualU1(function()local prevB=state.autoBiSForge
state.autoBiSForge=true
runForgeUpgradeCycle(true)state.autoBiSForge=prevB
end)end)local bShop=mkBtn(rAct2,2,"Smart Shops",24,Color3.fromRGB(54,122,134),nil,10)bShop.Size=UDim2.new(0.333,-3,1,0)bShop.Activated:Connect(function()runManualU1(function()pcall(checkMerchantForManuals,true)pcall(autoClaimSectFree)pcall(runGhostMarketBuyer,true)pcall(runWinterFortuneCycle,true)end)end)local bSoul=mkBtn(rAct2,3,"Soul Cult",24,Color3.fromRGB(92,74,152),nil,10)bSoul.Size=UDim2.new(0.333,-3,1,0)
bSoul.Activated:Connect(function()runManualU1(function()runSoulCultivationCycle(true)end)end)local rAct3=mkRow(pg,nxt(),24)local bGather=mkBtn(rAct3,1,"Gather Forge Mats Now (Silk/Wood/Hide/Smelt)",24,Color3.fromRGB(48,126,94),nil,10)bGather.Size=UDim2.new(1,0,1,0)bGather.Activated:Connect(function()runManualU1(function()runForgeMatGatherCycle(true)end)end)
mkLbl(pg,nxt(),"Update 2 — Alchemy & Codes (Solo Only):",20,nil,Color3.fromRGB(150,238,198),true)do local alchSt=getAlchemyStateCached and getAlchemyStateCached(forceFetch==true,20)or nil local aLv=tonumber(alchSt and alchSt.alchemy and alchSt.alchemy.level)or tonumber(lp:GetAttribute("AlchemyLevel"))or 1 local aInto=tonumber(alchSt and alchSt.alchemy and alchSt.alchemy.into)or 0
 local aNeed=tonumber(alchSt and alchSt.alchemy and alchSt.alchemy.need)or 0 local hLv=tonumber(alchSt and alchSt.herbalism and alchSt.herbalism.level)or 1 local fTier=tonumber(alchSt and alchSt.furnace)or 1 local gInfo=type(alchSt)=="table"and alchSt.garden or nil local gStr=(type(gInfo)=="table"and gInfo.atBase==true)
and string.format("Base Lv.%d (%d plots, Dew %d)",tonumber(gInfo.level)or 0,tonumber(gInfo.unlocked)or 0,tonumber(gInfo.dewLeft)or 0)or string.format("MainWorld (Merit %d)",tonumber(gInfo and gInfo.merit)or tonumber(lp:GetAttribute("SectMerit"))or 0)local pCnt=0
if type(alchSt and alchSt.pills)=="table"then
for _,pv in pairs(alchSt.pills)do
if(type(pv)=="number"and pv>0)or type(pv)=="table"then pCnt+=1 end
end
end local alchTxt=string.format("Rank %d/14 (%d/%d%s) | Herb Lv.%d | Furnace T%d | Pouch %d\nField: %s",aLv,aInto,aNeed,(alchSt and alchSt.alchemy and alchSt.alchemy.ready)and " READY!"or "",hLv,fTier,pCnt,gStr)mkLbl(pg,nxt(),alchTxt,30,Color3.fromRGB(28,38,38),Color3.fromRGB(165,244,212),true)end
addU1Toggle("Auto Redeem Update 2 Codes","autoRedeemCodes")addU1Toggle("Auto Alchemy (Master — Solo)","autoAlchemy",function()state.lastAlchemyCheck=0;state.lastAlchemyGatherCheck=0 end)addU1Toggle("Auto Gather Wild Herbs / Herb Isle","autoAlchemyGather",function()state.lastAlchemyGatherCheck=0 end)do local wMode=state.alchemyMaxRankWildMode or "FurnaceT5"local wLbl=(wMode=="FurnaceT5")and "Wild Gather at Rank 14: Furnace T5 (Auto-Stop)"
or((wMode=="Always")and "Wild Gather at Rank 14: Always 300"or "Wild Gather at Rank 14: OFF")local wCol=(wMode=="FurnaceT5")and Color3.fromRGB(46,138,128)or((wMode=="Always")and Color3.fromRGB(52,134,82)or Color3.fromRGB(62,60,74))local bW14=mkBtn(pg,nxt(),wLbl,22,wCol,nil,10)bW14.Activated:Connect(function()state.alchemyMaxRankWildMode=(wMode=="FurnaceT5")and "Always"or((wMode=="Always")and "Off"or "FurnaceT5")state.lastAlchemyGatherCheck=0
saveUserSettings();buildUpdate1Tab(false)end)end
addU1Toggle("Auto Cauldron Refine & Trials (100% Perfect)","autoAlchemyRefine",function()state.lastAlchemyCheck=0 end)addU1Toggle("Auto Use Best Alchemy Pills (Training)","autoAlchemyUsePills")addU1Toggle("Sect Base Garden (Harvest/Plant/Water)","autoAlchemyGarden",function()state.lastAlchemyGardenCheck=0 end)addU1Toggle("Sect Base Garden Merit Upgrades","autoAlchemyGardenMerit",function()state.lastAlchemyGardenCheck=0 end)
addU1Toggle("Alchemy Auto-Boss Hunt (All 5 Great Drop Bosses)","autoAlchemyBossHunt",function()state.lastAlchemyBossCheck=0;state._bossSpawnDirty=true;pcall(buildBossesTab)end)do local dwOn=state.autoAlchemyGardenDew==true local bDew=mkBtn(pg,nxt(),"Garden Growth Dew Finish (SPENDS JADE): "..(dwOn and "ON"or "OFF"),22,dwOn and Color3.fromRGB(168,104,38)or Color3.fromRGB(64,62,74),nil,10)bDew.Activated:Connect(function()
state.autoAlchemyGardenDew=not dwOn
state.lastAlchemyGardenCheck=0
saveUserSettings();buildUpdate1Tab(false)end)local shOn=state.autoAlchemyShelf==true local bShelf=mkBtn(pg,nxt(),"Alchemist's Shelf G10-14 (SPENDS JADE): "..(shOn and "ON"or "OFF"),22,shOn and Color3.fromRGB(168,104,38)or Color3.fromRGB(64,62,74),nil,10)bShelf.Activated:Connect(function()state.autoAlchemyShelf=not shOn
state.lastAlchemyCheck=0
saveUserSettings();buildUpdate1Tab(false)end)local jsOn=state.autoAlchemyJadeShop==true local bJShop=mkBtn(pg,nxt(),"Alchemy Starter Pack (75 JADE): "..(jsOn and "ON"or "OFF"),22,jsOn and Color3.fromRGB(168,104,38)or Color3.fromRGB(64,62,74),nil,10)bJShop.Activated:Connect(function()state.autoAlchemyJadeShop=not jsOn
state.lastAlchemyCheck=0
saveUserSettings();buildUpdate1Tab(false)end)end local rU2Act=mkRow(pg,nxt(),24)local bRedeem=mkBtn(rU2Act,1,"Redeem U2 Codes",24,Color3.fromRGB(58,128,92),nil,10)bRedeem.Size=UDim2.new(0.333,-3,1,0)bRedeem.Activated:Connect(function()runManualU1(function()local n=redeemKnownCodes and redeemKnownCodes(true)or 0
state.statusText="Codes checked ("..tostring(n).." newly redeemed)"end)end)local bAlchNow=mkBtn(rU2Act,2,"Alchemy Now",24,Color3.fromRGB(48,122,138),nil,10)bAlchNow.Size=UDim2.new(0.333,-3,1,0)bAlchNow.Activated:Connect(function()runManualU1(function()pcall(runAlchemyGardenCycle,true)pcall(gatherNearbyAlchemyHerbs,isSectBaseServer(),true)pcall(runAlchemyCauldronCycle,true)end)end)
 local bHerbNow=mkBtn(rU2Act,3,"Gather Herbs",24,Color3.fromRGB(66,134,78),nil,10)bHerbNow.Size=UDim2.new(0.333,-3,1,0)bHerbNow.Activated:Connect(function()runManualU1(function()pcall(gatherNearbyAlchemyHerbs,isSectBaseServer(),true)end)end)local dSt=state._diag local dc=(dSt and dSt.counts)or{}local szKB=math.floor((((dSt and dSt.fileBytes)or 0)/1024)*10)/10
 local szStr=szKB>=1024 and string.format("%.2fMB",szKB/1024)or string.format("%.1fKB",szKB)mkLbl(pg,nxt(),"Movement & Diagnostics Log (JSONL 100MB Auto-Rotate):",20,nil,Color3.fromRGB(245,214,145),true)local diagSummaryTxt=string.format("Stuck: %d | Stall: %d | Fail: %d | Err: %d | File: %s\nLast: %s",dc.STUCK_POCKET or 0,dc.IDLE_STALL or 0,dc.TRAVEL_FAIL or 0,(dc.LUA_ERR or 0)+(dc.REMOTE_ERR or 0)+(dc.REMOTE_TIMEOUT or 0),szStr,
tostring((dSt and dSt.lastEventText)or "Ready"):sub(1,60))mkLbl(pg,nxt(),diagSummaryTxt,32,Color3.fromRGB(30,32,42),Color3.fromRGB(195,225,255),true)local rDiag=mkRow(pg,nxt(),24)local logOn=state.autoDiagLog~=false local bLogTog=mkBtn(rDiag,1,"Log: "..(logOn and "ON"or "OFF"),24,logOn and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82),nil,10)bLogTog.Size=UDim2.new(0.30,-2,1,0)bLogTog.Activated:Connect(function()
state.autoDiagLog=not(state.autoDiagLog~=false)saveUserSettings();buildUpdate1Tab(false)end)local bLogCopy=mkBtn(rDiag,2,"Copy Summary",24,Color3.fromRGB(58,96,142),nil,10)bLogCopy.Size=UDim2.new(0.42,-2,1,0)bLogCopy.Activated:Connect(function()local gD=getgenv and getgenv().__TocEnv local txt=(gD and gD.diagBuildSummary and gD.diagBuildSummary())or "No log data yet"if setclipboard then
pcall(setclipboard,txt)bLogCopy.Text="Copied!"task.delay(1.2,function()if bLogCopy and bLogCopy.Parent then bLogCopy.Text="Copy Summary"end end)end
end)local bLogClr=mkBtn(rDiag,3,"Clear Log",24,Color3.fromRGB(125,58,62),nil,10)bLogClr.Size=UDim2.new(0.28,-2,1,0)bLogClr.Activated:Connect(function()local gD=getgenv and getgenv().__TocEnv
if gD and gD.diagClear then pcall(gD.diagClear)end
buildUpdate1Tab(false)end)task.defer(function()if pg.Parent then pg.CanvasPosition=prevPos end
end)end local function selectTab(name)activeTab=name
for _,tn in ipairs(tabNames)do
tabPages[tn].Visible=(tn==name)tabButtons[tn].BackgroundColor3=(tn==name)and Color3.fromRGB(212,168,86)or Color3.fromRGB(45,43,54)tabButtons[tn].TextColor3=(tn==name)and Color3.fromRGB(24,22,28)or Color3.fromRGB(230,230,235)end
if name=="Pills"then
task.spawn(buildPillsTab,false)elseif name=="Train"then
task.spawn(buildTrainTab)elseif name=="Bosses"then
task.spawn(buildBossesTab)elseif name=="Chests"then
task.spawn(buildChestsTab)elseif name=="Update1"then
task.spawn(buildUpdate1Tab,true)end
end
for _,tn in ipairs(tabNames)do
tabButtons[tn].Activated:Connect(function()selectTab(tn)end)end
selectTab("Main")local minimized=false
minBtn.Activated:Connect(function()minimized=not minimized
infoLbl.Visible=not minimized
tabBar.Visible=not minimized
bodyWrap.Visible=not minimized
frame.Size=UDim2.fromOffset(fullW,minimized and miniH or fullH)minBtn.Text=minimized and "+"or "-"end)closeBtn.Activated:Connect(function()if getgenv().__TocAutoQuestStop then getgenv().__TocAutoQuestStop()end
end)task.spawn(function()local lastTabRef=0
while state.running and sg.Parent do
infoLbl.Text=string.format("Quest: %s\nTask: %s\nStatus: %s",state.questText,state.objText,state.statusText)local now=os.clock()if not minimized and now-lastTabRef>=2.2 then
lastTabRef=now
if activeTab=="Chests"then
pcall(buildChestsTab)elseif activeTab=="Bosses"then
pcall(buildBossesTab)elseif activeTab=="Pills"then
pcall(buildPillsTab,false)elseif activeTab=="Update1"then
pcall(buildUpdate1Tab,false)end
end
task.wait(0.25)end
end)return sg
end
loadUserSettings()
local function runSoulBreakthroughStep(soulStage,cap,allowWhenPaused)local didStep=false local ess=tonumber(lp:GetAttribute("SoulEssence"))or 0
if soulStage>=6 then
for _ =1,8 do
ess=tonumber(lp:GetAttribute("SoulEssence"))or ess local trId=getNextSoulUpgradeBuy(ess)if not trId then break end local uOk,uRes=safeInvoke(R.SoulCultRequest,4.5,"BuyUpgrade",trId)if uOk and(uRes==true or(type(uRes)=="table"and uRes.ok~=false))then
didStep=true local newLv=(tonumber(lp:GetAttribute("SoulUpgrade"..trId))or 0)state.statusText=string.format("Soul Upgrade: %s (Lv %d/10)",trId,newLv)task.wait(1.15)else
break
end
end
end
ess=tonumber(lp:GetAttribute("SoulEssence"))or ess local diveCd=tostring(lp:GetAttribute("SoulTalents")or ""):find("StillSea",1,true)and 47 or 92 local diveSrvReady=workspace:GetServerTimeNow()>=(tonumber(lp:GetAttribute("SoulDiveReadyAt"))or 0)if soulStage>=3 and isSoulDiveSupported()and(needsMoreSoulEssence(soulStage,ess,cap)or allowWhenPaused)and diveSrvReady and(allowWhenPaused or os.clock()>=(state._nextSoulDiveAt or 0))then
if lp:GetAttribute("SoulProjected")==true then returnSoulToBody(nil)end
equipBestGearSet("Soul",false)leaveStation()if isFlyingNow()then pcall(ensureFlight,false)end
state._soulDiveSession=nil local dvT0=os.clock()local dvEss0=tonumber(lp:GetAttribute("SoulEssence"))or 0 local dOk,dRes,dMsg=safeInvoke(R.SoulCultRequest,5.5,"Dive")if dOk and(dRes==true or(type(dRes)=="table"and dRes.ok~=false))then
didStep=true
state._nextSoulDiveAt=os.clock()+diveCd
state.statusText="Soul Cultivation: Diving for Bright Thoughts (40s)..."local wt=os.clock()while os.clock()-wt<44 and(state._soulDiveSession~=nil or os.clock()-wt<3.0)and state.running do
touchLoopBeat()if not allowWhenPaused and not state.soulOnlyFocusMode and state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then break end
task.wait(0.25)end
diagLog("SOUL","SOUL_DIVE_END",{ok=true,sec=math.floor((os.clock()-dvT0)*10)/10,essDelta=math.max(0,(tonumber(lp:GetAttribute("SoulEssence"))or dvEss0)-dvEss0),reason="ok",})else local dvErr=diagSafeStr(dMsg~=nil and dMsg or dRes,48)if dvErr:find("Unknown",1,true)then state._soulDiveUnsupported=true end
state._nextSoulDiveAt=os.clock()+18
diagLog("SOUL","SOUL_DIVE_END",{ok=false,sec=math.floor((os.clock()-dvT0)*10)/10,essDelta=0,reason=dvErr~=""and dvErr or "invoke_fail",})end
end
ess=tonumber(lp:GetAttribute("SoulEssence"))or 0
if not(cap>0 and ess>=cap and soulStage<6)then return didStep end
if soulStage==1 or soulStage==3 or soulStage==4 or soulStage==5 then local btReadyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0
if lp:GetAttribute("SoulProjected")~=true and workspace:GetServerTimeNow()<btReadyAt then
state.statusText=string.format("Soul Breakthrough: Settling (%ds)...",math.ceil(btReadyAt-workspace:GetServerTimeNow()))return false
end
if lp:GetAttribute("SoulProjected")==true then returnSoulToBody(nil)end
if soulStage==5 then
if isInSmithyNow()then pcall(ensureSmithyState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end local _,_,btHrp=getChar()local plainP=(getgenv and getgenv().__TocEnv and getgenv().__TocEnv.SOUL_OPEN_PLAIN)or Vector3.new(-1290,101,20)if btHrp and(btHrp.Position-plainP).Magnitude>60 then
state.statusText="Soul Breakthrough: Moving to open plain for Beast Awakening..."travelTo(plainP,function()return not state.running or not state.autoQuest end)end
end
if not isActivelyTraining()then local cB,hB,rB=getChar()if cB and hB and rB then
if isFlyingNow()then pcall(ensureFlight,false)end local toolB=cB:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering")if toolB then
if toolB.Parent~=cB then pcall(function()hB:EquipTool(toolB)end)end
pcall(function()toolB:Activate()end)local wtM=os.clock()while os.clock()-wtM<2.2 and not isActivelyTraining()and state.running do task.wait(0.1)end
end
end
end
state._activeSoulTrial=nil local trT0=os.clock()local bOk,bRes,bMsg=safeInvoke(R.SoulCultRequest,5.5,"Breakthrough")if bOk and(bRes==true or(type(bRes)=="table"and bRes.ok~=false))then
state.statusText="Soul Breakthrough: Trial Started!"local wtB=os.clock()while os.clock()-wtB<5 and lp:GetAttribute("SoulTrial")==nil and not state._activeSoulTrial and state.running do
task.wait(0.15)end local tName=tostring(lp:GetAttribute("SoulTrial")or(state._activeSoulTrial and state._activeSoulTrial.id)or "")if tName=="SeveredCord"then
state.statusText="Soul Breakthrough: Walking Severed Cord back to body..."local scEnd=os.clock()+88
while state.running and(tostring(lp:GetAttribute("SoulTrial")or "")=="SeveredCord"or(state._activeSoulTrial and state._activeSoulTrial.id=="SeveredCord"))and os.clock()<scEnd do
touchLoopBeat()local bP=(state._activeSoulTrial and typeof(state._activeSoulTrial.body)=="Vector3"and state._activeSoulTrial.body)or findMySoulBodyPos()if bP then
travelTo(bP,function()return not state.running or(tostring(lp:GetAttribute("SoulTrial")or "")~="SeveredCord"and not state._activeSoulTrial)or os.clock()>=scEnd
end,true,true)end
task.wait(0.15)end
elseif tName=="SoulFurnace"or tName=="TenCourts"then
state.statusText=(tName=="TenCourts")and "Soul Breakthrough: Facing the Ten Courts..."or "Soul Breakthrough: Tempering in Soul Furnace..."local sfEnd=os.clock()+((tName=="TenCourts")and 115 or 65)while state.running and(tostring(lp:GetAttribute("SoulTrial")or "")==tName or(state._activeSoulTrial and state._activeSoulTrial.id==tName))and os.clock()<sfEnd do
touchLoopBeat()task.wait(0.2)end
elseif tName=="BeastAwakening"then
runBeastAwakeningTrial()end local stAfter=tonumber(lp:GetAttribute("SoulStage"))or soulStage local bSt=state._lastBeastStats
diagLog("SOUL","SOUL_TRIAL_END",{trial=tName,fromStage=soulStage,toStage=stAfter,ok=stAfter>soulStage,touches=(tName=="BeastAwakening"and bSt)and bSt.touches or nil,hits=(tName=="BeastAwakening"and bSt)and bSt.hits or nil,sec=math.floor((os.clock()-trT0)*10)/10,reason=stAfter>soulStage and "ok"or "not_advanced",})return true
elseif bOk and bRes==false and bMsg then local bMsgS=diagSafeStr(bMsg,48)state.statusText="Soul Breakthrough: "..bMsgS
diagLog("SOUL","SOUL_TRIAL_END",{trial="invoke",fromStage=soulStage,toStage=soulStage,ok=false,sec=math.floor((os.clock()-trT0)*10)/10,reason=bMsgS})end
else
state.statusText=string.format("Soul Breakthrough Ready (Stage %d->%d): Waiting manual trial!",soulStage,soulStage+1)end
return didStep
end
do local gEnvS14=getgenv and getgenv().__TocEnv
if gEnvS14 then
gEnvS14.runBeastAwakeningTrial=runBeastAwakeningTrial
gEnvS14.runSoulBreakthroughStep=runSoulBreakthroughStep
end
end
local gui=createGui()getgenv().__TocAutoQuestStop=function()state.running=false
state.autoQuest=false
state.loopGen=(state.loopGen or 0)+1
if state._travelCleanup then pcall(state._travelCleanup)end
if state._stationStateConn then
pcall(function()state._stationStateConn:Disconnect()end)state._stationStateConn=nil
end
if getgenv().__TocActiveTravelCleanups then
for fn in pairs(getgenv().__TocActiveTravelCleanups)do
pcall(fn)end
end
if state._watchdogThread and state._watchdogThread~=coroutine.running()then
pcall(task.cancel,state._watchdogThread)end
state._watchdogThread=nil
if state._mainThread and state._mainThread~=coroutine.running()then
pcall(task.cancel,state._mainThread)end
state._mainThread=nil
state.isToolTraining=false
state.toolTrainingStat=nil
state.respawnTeleporting=false
state.comboShrineTargetId=nil
state.evadingDanger=false
if state.hurtConn then
pcall(function()state.hurtConn:Disconnect()end)state.hurtConn=nil
end
for _,c in ipairs(state.conns)do
pcall(function()c:Disconnect()end)end
pcall(function()RunService:UnbindFromRenderStep("TocFlightSteer")end)pcall(function()RunService:UnbindFromRenderStep("TocTrialFlightSteer")end)pcall(function()RunService:UnbindFromRenderStep("TocCombatFlightSteer")end)pcall(clearFlightAttrs)pcall(function()ensureFlight(false)end)pcall(leaveStation)if gui and gui.Parent then gui:Destroy()end
end
E.runSoulBreakthroughStep=runSoulBreakthroughStep

end)()
-- ===== part 16: toc_part16.lua =====
__r = (function(...)
local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService=game:GetService("ReplicatedStorage"),game:GetService("RunService")
local R,autoClaimSectFree,autoCombineMapFragments,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots,autoRefineMaxedManuals,autoSaveNearestShrine,autoUpgradeMeridians=E.R,E.autoClaimSectFree,E.autoCombineMapFragments,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots,E.autoRefineMaxedManuals,E.autoSaveNearestShrine,E.autoUpgradeMeridians
local autoUpgradePathsAndLaws,canEntryBreakthrough,checkAndMendGear,checkMerchantForManuals,claimAllRewards,clearFlightAttrs,collectMapChests,ensureCaveState,ensureFlight,ensurePillBuff=E.autoUpgradePathsAndLaws,E.canEntryBreakthrough,E.checkAndMendGear,E.checkMerchantForManuals,E.claimAllRewards,E.clearFlightAttrs,E.collectMapChests,E.ensureCaveState,E.ensureFlight,E.ensurePillBuff
local ensureSectBaseExit,ensureSmithyState,ensureYellowSpringsState,equipBestGearSet,farmStonesForManual,fightMobs,findMySoulBodyPos,gatherNearbyAlchemyHerbs,getBreakthroughInfoCached,getChar=E.ensureSectBaseExit,E.ensureSmithyState,E.ensureYellowSpringsState,E.equipBestGearSet,E.farmStonesForManual,E.fightMobs,E.findMySoulBodyPos,E.gatherNearbyAlchemyHerbs,E.getBreakthroughInfoCached,E.getChar
local getQuestById,getQuestStateCached,getUnlockedStations,grindPathAndLaw,hasActiveSoulGaze,hasAffordableManualUpgrade,hasPendingGardenWork,hasReadyAlchemyCauldronWork,hasReadyMapChest,hasReadyOpBossHunt=E.getQuestById,E.getQuestStateCached,E.getUnlockedStations,E.grindPathAndLaw,E.hasActiveSoulGaze,E.hasAffordableManualUpgrade,E.hasPendingGardenWork,E.hasReadyAlchemyCauldronWork,E.hasReadyMapChest,E.hasReadyOpBossHunt
local huntOpBossDrops,isActivelyTraining,isAlchemyDailyCappedIdle,isCavePos,isFallenRiftOpenNow,isFlyingNow,isInCaveNow,isInSectBaseNow,isInSmithyNow,isInTrialOrBreakthrough=E.huntOpBossDrops,E.isActivelyTraining,E.isAlchemyDailyCappedIdle,E.isCavePos,E.isFallenRiftOpenNow,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInSmithyNow,E.isInTrialOrBreakthrough
local isSectBaseServer,isSoulNightNow,isSoulNightWorkReady,isTravelScreenLoading,isYellowSpringsPos,leaveFallenRiftNow,leaveStation,lp,maybeMeasureStele,needsHeavensBlessing=E.isSectBaseServer,E.isSoulNightNow,E.isSoulNightWorkReady,E.isTravelScreenLoading,E.isYellowSpringsPos,E.leaveFallenRiftNow,E.leaveStation,E.lp,E.maybeMeasureStele,E.needsHeavensBlessing
local pickFastestStatToFarm,pillMatchesStat,processQuest,recoverForBoss,redeemKnownCodes,refreshForgeSnap,rescueIfUnderground,returnSoulToBody,runAlchemyCauldronCycle,runAlchemyFocusStep=E.pickFastestStatToFarm,E.pillMatchesStat,E.processQuest,E.recoverForBoss,E.redeemKnownCodes,E.refreshForgeSnap,E.rescueIfUnderground,E.returnSoulToBody,E.runAlchemyCauldronCycle,E.runAlchemyFocusStep
local runAlchemyGardenCycle,runAutoMining,runBossReplays,runFallenRiftCycle,runForgeMatGatherCycle,runForgeUpgradeCycle,runGhostMarketBuyer,runSectBaseSoloStep,runSoulCultivationCycle,runSoulEchoBossHunt=E.runAlchemyGardenCycle,E.runAutoMining,E.runBossReplays,E.runFallenRiftCycle,E.runForgeMatGatherCycle,E.runForgeUpgradeCycle,E.runGhostMarketBuyer,E.runSectBaseSoloStep,E.runSoulCultivationCycle,E.runSoulEchoBossHunt
local runWinterFortuneCycle,safeInvoke,saveUserSettings,sendAntiAfkPulse,setCombatAirAim,shouldFarmStonesForManual,state,stepCombatAirSteer,syncAutoPausePills,touchLoopBeat=E.runWinterFortuneCycle,E.safeInvoke,E.saveUserSettings,E.sendAntiAfkPulse,E.setCombatAirAim,E.shouldFarmStonesForManual,E.state,E.stepCombatAirSteer,E.syncAutoPausePills,E.touchLoopBeat
local trainAtStation,travelTo,triggerPrompt,tryBreakthrough,tryClaimHeavensBlessing,trySoulShortSnap,tryUseBossSummonTickets,unpackRemoteOk,visitSectBaseForGardenAndCauldron=E.trainAtStation,E.travelTo,E.triggerPrompt,E.tryBreakthrough,E.tryClaimHeavensBlessing,E.trySoulShortSnap,E.tryUseBossSummonTickets,E.unpackRemoteOk,E.visitSectBaseForGardenAndCauldron
local function runDaytimeSoulProjBossCycle(isAllInOne)local gEnv=getgenv and getgenv().__TocEnv or{}local soulStage=tonumber(lp:GetAttribute("SoulStage"))or 1
if soulStage<5 or not R.SoulRequest or not R.SoulCultRequest then return false end
if lp:GetAttribute("InFallenRift")==true or isInTrialOrBreakthrough()then return false end local getClk=gEnv.getSoulClockHour
 local clk0=getClk and getClk()or 12 local allInOne=(isAllInOne==true)if not allInOne and(clk0<5.0 or clk0>=18.2)then return false end local FALLBACK_POS={YanluoKing=Vector3.new(-25420,524,480),WhiteImpermanence=Vector3.new(-25385,525,650),BlackImpermanence=Vector3.new(-25375,525,650),Xuemang=Vector3.new(-24459,513,302),}
 local YS_MOB_IDS={"OxHeadGaoler","HorseFaceGaoler","WanderingShade","DrownedShade"}local function logEv(kind,fields)local gD=gEnv.diagLog
if gD then pcall(gD,"SOUL",kind,fields)end
end local function hasGameAutoTrain()if lp:GetAttribute("AutoTrain")==true or lp:GetAttribute("AutoTrainEnabled")==true or lp:GetAttribute("HasAutoTrain")==true then
return true
end
if state._gameAutoTrain~=nil then return state._gameAutoTrain==true end local getSetR=ReplicatedStorage:FindFirstChild("Remotes")and ReplicatedStorage.Remotes:FindFirstChild("GetSettings")if getSetR then
 local okS,sTbl=safeInvoke(getSetR,3.5)if okS and type(sTbl)=="table"then
state._gameAutoTrain=(sTbl.autoTrain==true or sTbl.autoTrain=="true")return state._gameAutoTrain==true
end
end
return false
end local function needsSoulEssNow()local stC=tonumber(lp:GetAttribute("SoulStage"))or soulStage local eC=tonumber(lp:GetAttribute("SoulEssence"))or 0 local cC=tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500
if gEnv.needsMoreSoulEssence then
return gEnv.needsMoreSoulEssence(stC,eC,cC)end
return stC<6 or eC<cC
end local function pickProjGearSet()if not allInOne then return "Soul"end local stC=tonumber(lp:GetAttribute("SoulStage"))or soulStage
if stC>=6 and gEnv.areAllSoulUpgradesMaxed and gEnv.areAllSoulUpgradesMaxed()then
return "Fortune"end
return needsSoulEssNow()and "Soul"or "Fortune"end local function isModeActiveNow()if not state.running or not state.autoQuest then return false end
if allInOne then return state.soulDualTask==true and not state.soulOnlyFocusMode end
return state.soulOnlyFocusMode==true
end local function resolveDayTrainSpot(forceStatCap)local statCap=forceStatCap
if not statCap then local okB,bInfo=getBreakthroughInfoCached(6.0)local statMode=state.endgameStatMode or "Auto"local statLower=(statMode=="Qi"and "qi")or(statMode=="Physique"and "physique")or pickFastestStatToFarm(okB and bInfo or nil)if statLower=="physique"and(os.clock()<(state._soulPhysProjBlockedUntil or 0)or not hasGameAutoTrain())then
statLower="qi"end
statCap=(statLower=="physique")and "Physique"or "Qi"end local isPhy=(statCap=="Physique")local YS_PLAZA_IDLE=Vector3.new(-25480,526,540)local spot={statCap=statCap,toolName=isPhy and "Body Tempering"or "Qi Gathering",areaName=isPhy and "Hall of the Ten Courts"or "Naihe Bridge",pos=isPhy and Vector3.new(-25360,530,675)or Vector3.new(-25605,537,598),idleRing=YS_PLAZA_IDLE,expectedMult=250000000,
multAttr=isPhy and "CurrentPhysiqueAreaMultiplier"or "CurrentQiAreaMultiplier",nameAttr=isPhy and "CurrentPhysiqueAreaName"or "CurrentQiAreaName",}local cands=getUnlockedStations(statCap)if type(cands)=="table"then
for _,stC in ipairs(cands)do
if stC and stC.pos and isYellowSpringsPos(stC.pos)and(stC.mult or 1)>=1000000 then
spot.pos=stC.pos
spot.areaName=tostring(stC.areaName or stC.stationType or spot.areaName)if spot.areaName=="Hall of the Ten Courts"and(spot.pos.Y>534 or spot.pos.Y<=525)then
spot.pos=Vector3.new(-25360,530,675)elseif spot.areaName=="Naihe Bridge"then
spot.pos=Vector3.new(-25600,531,600)end
spot.toolName=tostring(stC.toolName or spot.toolName)spot.expectedMult=tonumber(stC.mult)or spot.expectedMult
spot.idleRing=YS_PLAZA_IDLE
break
end
end
end
return spot
end local activeSpot=resolveDayTrainSpot(nil)local chosenGear=pickProjGearSet()local tagLabel=allInOne and "Dual-Task"or "Soul-Proj Day"local activePathFocus=nil local activePathStartLv=nil local function pickAndEquipLowestPathWeapon()if not(allInOne and state.soulDualTaskPath==true)then return nil end local paths={{p="Saber",kind="Greatsword"},{p="Spear",kind="Spear"},{p="Dagger",kind="Dagger"},{p="Fist",kind=nil},{p="Sword",kind="Sword"},}
for _,e in ipairs(paths)do
e.lv=tonumber(lp:GetAttribute("PathLevel_"..e.p))or 0
e.ins=tonumber(lp:GetAttribute("PathInsight_"..e.p))or 0
end
table.sort(paths,function(a,b)if a.lv~=b.lv then return a.lv<b.lv end
return a.ins<b.ins
end)local snap=R.ForgeRequest and refreshForgeSnap()or nil local function isWepBad(it)if type(it)~="table"or it.broken==true then return true end local ed=type(it.edge)=="table"and it.edge or nil
return ed~=nil and(ed.row=="Shattered"or(tonumber(ed.left)or 1)<=0)end
for _,e in ipairs(paths)do
if e.kind==nil then
return "Fist"elseif snap and type(snap.items)=="table"then
 local bestIt,bestSc=nil,-1
for _,it in ipairs(snap.items)do
if type(it)=="table"and it.kind==e.kind and not isWepBad(it)then local sc=(tonumber(it.grade)or 1)*100+(tonumber(it.refine)or 0)if sc>bestSc then bestSc=sc;bestIt=it end
end
end
if bestIt then
if not bestIt.equipped or lp:GetAttribute("WeaponKind")~=e.kind then
unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Equip",bestIt.uid))task.wait(0.2)if lp:GetAttribute("WeaponKind")~=e.kind then
pcall(function()R.ForgeRequest:InvokeServer("ResyncWeapon")end)task.wait(0.2)end
end
if lp:GetAttribute("WeaponKind")==e.kind then
return e.p
end
end
end
end
return "Fist"end
if lp:GetAttribute("SoulProjected")~=true then local readyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0
if workspace:GetServerTimeNow()<readyAt then return false end
if isInSmithyNow()then pcall(ensureSmithyState,false)end local _,_,h0=getChar()if not h0 or not isYellowSpringsPos(h0.Position)then
state.statusText=tagLabel..": Entering Yellow Springs (x250M)..."if not ensureYellowSpringsState(true,function()return not isModeActiveNow()end)then
return false
end
end local function tryProjectAtSpot(spot)local _,_,hS=getChar()local curM0=tonumber(lp:GetAttribute(spot.multAttr))or 1 local lowEdge=(spot.areaName=="Hall of the Ten Courts"and hS and hS.Position.Y<=525.2)or(spot.areaName=="Naihe Bridge"and hS and hS.Position.X>-25595.5)if(curM0<(spot.expectedMult or 1)or lowEdge)and hS and(hS.Position-spot.pos).Magnitude>6 then
state.statusText=string.format("%s: Moving to %s (%s x%dM)...",tagLabel,spot.areaName,spot.statCap,math.floor((spot.expectedMult or 1)/1000000))travelTo(spot.pos,function()local cN=getClk and getClk()or 12 local _,_,hChk=getChar()local ySafe=(spot.areaName~="Hall of the Ten Courts")or(hChk and hChk.Position.Y>=526)local xSafe=(spot.areaName~="Naihe Bridge")or(hChk and hChk.Position.X<=-25596)
if ySafe and xSafe and(tonumber(lp:GetAttribute(spot.multAttr))or 1)>=(spot.expectedMult or 1)and not isFlyingNow()then return true end
return(not isModeActiveNow())or((not allInOne)and(cN>=18.2 or cN<5.0))end)end local multNow=tonumber(lp:GetAttribute(spot.multAttr))or 1
if multNow<(spot.expectedMult or 1)then local _,hmN,rN=getChar()if hmN and rN then
if isFlyingNow()then pcall(ensureFlight,false)end local nEnd=os.clock()+2.5
while os.clock()<nEnd and(tonumber(lp:GetAttribute(spot.multAttr))or 1)<(spot.expectedMult or 1)and state.running do
hmN:MoveTo(spot.pos)task.wait(0.12)end
end
end
pcall(equipBestGearSet,chosenGear,true)if allInOne and state.soulDualTaskPath==true then local okPF,resPF=pcall(pickAndEquipLowestPathWeapon)if okPF and resPF then activePathFocus=resPF end
end
if isFlyingNow()then pcall(ensureFlight,false)end local cP,hmP,rP=getChar()if not(cP and hmP and rP)then return false,"no_char"end local tTool=cP:FindFirstChild(spot.toolName)or lp.Backpack:FindFirstChild(spot.toolName)if not tTool then return false,"no_tool"end local function isToolReadyState()
 local trSt=lp:GetAttribute("TrainingState")return(trSt=="Training"or trSt=="Action")and lp:GetAttribute("TrainingType")==spot.statCap
end
if not isToolReadyState()then
if tTool.Parent~=cP then pcall(function()hmP:EquipTool(tTool)end)end
pcall(function()tTool:Activate()end)local wtT=os.clock()while os.clock()-wtT<3.5 and not isToolReadyState()and state.running do
if spot.statCap=="Physique"then pcall(function()tTool:Activate()end)end
task.wait(0.1)end
end
if not isToolReadyState()and not isActivelyTraining()then
return false,"not_training"end
state._dayProjSpot=spot
pcall(ensurePillBuff,spot.statCap,true)pcall(syncAutoPausePills,false)local statObj=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(spot.statCap)local valBefore=statObj and tonumber(statObj.Value)or 0
state.statusText=string.format("%s: Projecting %s @ %s (%s gear)...",tagLabel,spot.statCap,spot.areaName,chosenGear)unpackRemoteOk(safeInvoke(R.SoulRequest,5.5,"Project"))local wtP=os.clock()while os.clock()-wtP<2.5 and lp:GetAttribute("SoulProjected")~=true and state.running do
task.wait(0.08)end
if lp:GetAttribute("SoulProjected")~=true then
return false,"project_rejected"end
task.wait(1.35)local bInit=findMySoulBodyPos()or rP.Position local _,hmOut,rOut=getChar()if hmOut and rOut and bInit and(rOut.Position-bInit).Magnitude<28 then local clearGoal=Vector3.new(spot.idleRing.X,math.max(bInit.Y+12,spot.idleRing.Y+10),spot.idleRing.Z)local walkClearGoal=(spot.areaName=="Naihe Bridge")and Vector3.new(bInit.X,bInit.Y,bInit.Z-36)or spot.idleRing
pcall(function()hmOut.Jump=true end)local didFlyOut=false
if state.autoFlight and not isFlyingNow()then
pcall(ensureFlight,true)didFlyOut=isFlyingNow()end local stepEnd=os.clock()+2.2
while state.running and lp:GetAttribute("SoulProjected")==true and os.clock()<stepEnd do
_,hmOut,rOut=getChar()if not hmOut or not rOut then break end local dOut=(rOut.Position-bInit).Magnitude
if dOut>=30 then break end
if isFlyingNow()then local dirOut=clearGoal-rOut.Position
setCombatAirAim(dirOut.Magnitude>0.3 and dirOut.Unit or nil)stepCombatAirSteer(rOut,hmOut,clearGoal,4,nil,95)else
if dOut<14 then pcall(function()hmOut.Jump=true end)end
hmOut.WalkSpeed=math.max(hmOut.WalkSpeed,46)hmOut:MoveTo(walkClearGoal)end
task.wait(0.08)end
setCombatAirAim(nil)if didFlyOut and isFlyingNow()then pcall(ensureFlight,false)end
end
if lp:GetAttribute("SoulProjected")~=true then
return false,"unprojected_early",bInit
end
if spot.statCap=="Physique"and statObj then local chkEnd=os.clock()+3.2 local gained=false
while state.running and lp:GetAttribute("SoulProjected")==true and os.clock()<chkEnd do
if(tonumber(statObj.Value)or valBefore)>valBefore then
gained=true
break
end
task.wait(0.2)end
if lp:GetAttribute("SoulProjected")~=true then
return false,"unprojected_early",bInit
end
if not gained then
return false,"no_physique_gain",bInit
end
state._soulPhysNoGainStreak=0
state._soulPhysProjBlockedUntil=0
end
return true,"ok",bInit
end local okSpot,failReason,bInit=tryProjectAtSpot(activeSpot)if not okSpot and activeSpot.statCap=="Physique"then
if failReason=="no_physique_gain"then
state._soulPhysNoGainStreak=(state._soulPhysNoGainStreak or 0)+1
if state._soulPhysNoGainStreak>=2 then
state._soulPhysProjBlockedUntil=os.clock()+300
end
logEv("SOUL_DAY_PROJ_STAT_FALLBACK",{fromStat="Physique",toStat="Qi",reason=tostring(failReason),streak=state._soulPhysNoGainStreak,status=string.format("Physique projection no gain (streak=%d); falling back to Qi @ Naihe Bridge (x250M)",state._soulPhysNoGainStreak),})end
if lp:GetAttribute("SoulProjected")==true then
pcall(returnSoulToBody,bInit)state._dayProjSpot=nil
state._dayProjPathFocus=nil
if state.autoPausePills then pcall(syncAutoPausePills,true)end
return false
end
if failReason=="no_physique_gain"then
activeSpot=resolveDayTrainSpot("Qi")okSpot,failReason,bInit=tryProjectAtSpot(activeSpot)end
end
if not okSpot or lp:GetAttribute("SoulProjected")~=true then
state._dayProjSpot=nil
state._dayProjPathFocus=nil
if state.autoPausePills then pcall(syncAutoPausePills,true)end
state._soulNightCooldownUntil=os.clock()+15
return false
end
state._dayProjSpot=activeSpot
state._dayProjPathFocus=activePathFocus
activePathStartLv=activePathFocus and(tonumber(lp:GetAttribute("PathLevel_"..activePathFocus))or 0)or nil local realMult=tonumber(lp:GetAttribute(activeSpot.multAttr))or 1 local realArea=tostring(lp:GetAttribute(activeSpot.nameAttr)or activeSpot.areaName)logEv("SOUL_DAY_PROJ_START",{stage=soulStage,ess=tonumber(lp:GetAttribute("SoulEssence"))or 0,pos=bInit,gear=chosenGear,path=activePathFocus or "none",
wep=tostring(lp:GetAttribute("WeaponKind")or ""),mode=allInOne and "all_in_one"or "soul_only",stat=activeSpot.statCap,tool=activeSpot.toolName,area=realArea,mult=realMult,status=string.format("Projected %s @ %s (x%dM | %s | %s)",activeSpot.statCap,realArea,math.floor(realMult/1000000),chosenGear,activePathFocus or "Free"),})else
if type(state._dayProjSpot)=="table"then
activeSpot=state._dayProjSpot
else
state._dayProjSpot=activeSpot
end
if allInOne and state.soulDualTaskPath==true then
activePathFocus=state._dayProjPathFocus
if not activePathFocus then local wk=tostring(lp:GetAttribute("WeaponKind")or "")local wkMap={Greatsword="Saber",Spear="Spear",Dagger="Dagger",Sword="Sword"}activePathFocus=wkMap[wk]or "Fist"state._dayProjPathFocus=activePathFocus
end
activePathStartLv=tonumber(lp:GetAttribute("PathLevel_"..activePathFocus))or 0
end
end
if lp:GetAttribute("SoulProjected")==true and type(activeSpot)=="table"then
state._dayProjSpot=activeSpot
pcall(ensurePillBuff,activeSpot.statCap,true)pcall(syncAutoPausePills,false)end local cycT0=os.clock()local essStart=tonumber(lp:GetAttribute("SoulEssence"))or 0 local statObjDT=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(activeSpot.statCap)local statStartDT=statObjDT and tonumber(statObjDT.Value)or 0 local pathWins0=activePathFocus and(tonumber(lp:GetAttribute("PathWins_"..activePathFocus))or 0)or 0
 local pathIns0=activePathFocus and(tonumber(lp:GetAttribute("PathInsight_"..activePathFocus))or 0)or 0 local pillRunTicks,pillTotTicks=0,0 local kills,echoes,mobBursts=0,0,0 local exitReason="done"local bodyPos=findMySoulBodyPos()or activeSpot.pos local idleRingPos=Vector3.new(-25480,526,540)local lastEchoInvoke=0 local lastBatchPreemptChk=0 local lastBtPreemptChk=0 local lastPillMaint=os.clock()local startRevDT=state.endgameConfigRev or 0
 local function avoidBodyDetour(curP,goalP)if not bodyPos or not curP or not goalP then return goalP end local dGoalB=(goalP-bodyPos).Magnitude
if dGoalB<22 then local outV=Vector3.new(goalP.X-bodyPos.X,0,goalP.Z-bodyPos.Z)if outV.Magnitude<0.2 then outV=Vector3.new(1,0,0)end
return Vector3.new(bodyPos.X+outV.Unit.X*26,goalP.Y,bodyPos.Z+outV.Unit.Z*26)end local seg=goalP-curP
 local sLen=seg.Magnitude
if sLen>4 then local t=math.clamp((bodyPos-curP):Dot(seg)/(sLen*sLen),0,1)local closest=curP+seg*t
if(closest-bodyPos).Magnitude<20 then local fSeg=Vector3.new(seg.X,0,seg.Z)local side=fSeg.Magnitude>0.2 and Vector3.new(-fSeg.Z,0,fSeg.X).Unit or Vector3.new(1,0,0)if(curP-bodyPos):Dot(side)<0 then side=-side end
return Vector3.new(bodyPos.X+side.X*28,math.max(curP.Y,bodyPos.Y)+6,bodyPos.Z+side.Z*28)end
end
return goalP
end local function soulHpRatio()local _,hmS=getChar()if hmS and hmS.MaxHealth and hmS.MaxHealth>0 then
return hmS.Health/hmS.MaxHealth
end
return 1.0
end local function shouldExitDayCycle()if not isModeActiveNow()then
return true,"paused_or_off"end
if lp:GetAttribute("SoulProjected")~=true then
return true,"unprojected"end
if lp:GetAttribute("SoulTrial")~=nil or isInTrialOrBreakthrough()then
return true,"trial"end
if soulHpRatio()<0.35 then
return true,"hp_retreat"end local cH=getClk and getClk()or 12
 local needS=needsSoulEssNow()if allInOne then
if(state.endgameConfigRev or 0)~=startRevDT then return true,"config_changed"end
if state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then
return true,"fallen_rift"end
if state.autoGhostMarket and workspace:GetAttribute("GhostMarketOpen")==true and not state._gmNightCleared then
return true,"ghost_market"end
if state.autoMendWeapon and state._wearUrgent~=nil then
return true,"wear_urgent"end
if state.autoSoulCultivation and needS and(cH>=18.2 or cH<5.0)then
return true,"night_prep"end
if state.autoSoulCultivation and needS and hasActiveSoulGaze and hasActiveSoulGaze()then
return true,"gaze_spawned"end local nowChk=os.clock()if nowChk-lastBtPreemptChk>=8.0 then
lastBtPreemptChk=nowChk local okC,bi=getBreakthroughInfoCached(8.0)if okC and bi then local sNow=workspace:GetServerTimeNow()if canEntryBreakthrough(bi.Physique,sNow)or canEntryBreakthrough(bi.Qi,sNow)then
return true,"breakthrough"end
end
end
if(nowChk-cycT0)>=90 and(nowChk-lastBatchPreemptChk)>=4.0 then
lastBatchPreemptChk=nowChk
if state.autoBossHunt and hasReadyOpBossHunt and hasReadyOpBossHunt(true)then
return true,"surface_boss"end
if state.autoChests and hasReadyMapChest and hasReadyMapChest(true,false,250000000,false)then
return true,"surface_chest"end
if state.autoManuals and hasAffordableManualUpgrade and hasAffordableManualUpgrade()then
return true,"merchant"end
if(state.autoForge or state.autoBiSForge)and(nowChk-(state.lastForgeCheck or 0))>=300 then local fSnap=state._forgeSnap local fMats=type(fSnap)=="table"and fSnap.materials or nil local fTemp=fMats and(tonumber(fMats.TemperingStone)or 0)or 0 local fItems=type(fSnap)=="table"and type(fSnap.items)=="table"and #fSnap.items or 0
if fTemp>=20 or fItems>=35 or(nowChk-(state.lastForgeCheck or 0))>=900 then
return true,"smithy"end
end
if state.soulDualTaskPath==true and activePathFocus and workspace:GetServerTimeNow()>=(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)then local curPLv=tonumber(lp:GetAttribute("PathLevel_"..activePathFocus))or 0
if curPLv>(activePathStartLv or curPLv)then
for _,op in ipairs({"Saber","Spear","Dagger","Fist","Sword"})do
if op~=activePathFocus and(tonumber(lp:GetAttribute("PathLevel_"..op))or 0)<curPLv then
return true,"path_rotate"end
end
end
end
end
else
if cH>=18.2 or cH<5.0 then
return true,"night_prep"end local stNow=tonumber(lp:GetAttribute("SoulStage"))or soulStage
if stNow>=6 and gEnv.areAllSoulUpgradesMaxed and gEnv.areAllSoulUpgradesMaxed()then
return true,"stage6_maxed"end
if hasActiveSoulGaze and hasActiveSoulGaze()then
return true,"gaze_spawned"end
if not needS then
return true,"ess_capped"end
end
return false,nil
end local function echoMiniSpotKey(pos)return math.floor(pos.X/12)..":"..math.floor(pos.Z/12)end local function findNearestReachableEcho(curPos)if not needsSoulEssNow()or type(state._soulEchoMap)~="table"or not curPos then return nil end local nowE=os.clock()
 local curInYS=isYellowSpringsPos(curPos)local miniCdMap=state._soulMiniEchoSpotCd local bestEc,bestD=nil,math.huge
for eid,ec in pairs(state._soulEchoMap)do
if not ec or(ec.exp and ec.exp<=nowE)or typeof(ec.pos)~="Vector3"then
state._soulEchoMap[eid]=nil
elseif isYellowSpringsPos(ec.pos)==curInYS and isCavePos(ec.pos)==isCavePos(curPos)then local spotKey=(ec.kind=="MiniBoss")and echoMiniSpotKey(ec.pos)or nil local onSpotCd=spotKey and miniCdMap and(miniCdMap[spotKey]or 0)>nowE
if not onSpotCd then local dE=(curPos-ec.pos).Magnitude
if dE<bestD then bestD=dE;bestEc=ec end
end
end
end
return bestEc,bestD
end local function claimLiveEchoesNow(maxSec)if not needsSoulEssNow()then return false,false end local deadline=os.clock()+(maxSec or 14)
 local claimedAny=false
while os.clock()<deadline do
touchLoopBeat()local ex,exR=shouldExitDayCycle()if ex then exitReason=exR;return claimedAny,true end local _,hm,hrp=getChar()if not hm or not hrp then break end
bodyPos=findMySoulBodyPos()or bodyPos local ec,dE=findNearestReachableEcho(hrp.Position)if not ec then break end
state.statusText=string.format("Soul-Proj Day: Claiming Boss Echo (%dm)...",math.floor(dE or 0))local snapped=trySoulShortSnap(ec.pos,bodyPos,false,60)_,hm,hrp=getChar()if not hrp then break end local dNow=(hrp.Position-ec.pos).Magnitude local needClose=(ec._tries or 0)>=1 and(dNow>7.5 or math.abs(hrp.Position.Y-ec.pos.Y)>4.5)if(not snapped and dNow>9.0)or needClose then local tgtP=avoidBodyDetour(hrp.Position,ec.pos)
if state.autoFlight and(dNow>16 or math.abs(tgtP.Y-hrp.Position.Y)>4)then
if not isFlyingNow()then pcall(ensureFlight,true)end
if isFlyingNow()then local yOff=needClose and 0.5 or 2 local toE=(tgtP+Vector3.new(0,yOff,0))-hrp.Position
setCombatAirAim(toE.Magnitude>0.3 and toE.Unit or nil)stepCombatAirSteer(hrp,hm,tgtP+Vector3.new(0,yOff,0),3.0,nil,95)else
hm.WalkSpeed=math.max(hm.WalkSpeed,46)hm:MoveTo(tgtP)end
else
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
hm.WalkSpeed=math.max(hm.WalkSpeed,46)hm:MoveTo(tgtP)end
elseif dNow<=9.2 and os.clock()-lastEchoInvoke>=1.12 then
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
lastEchoInvoke=os.clock()local e0=tonumber(lp:GetAttribute("SoulEssence"))or 0 local eOk,eRes,eMsg=safeInvoke(R.SoulCultRequest,4.0,"Echo",ec.id)ec._tries=(ec._tries or 0)+1 local okClaim=eOk and(eRes==true or(type(eRes)=="table"and eRes.ok~=false))local rejMsg=(not okClaim)and((type(eRes)=="table"and tostring(eRes.message or eRes.reason or ""))or tostring(eMsg or ""))or ""local rejLo=rejMsg:lower()
 local isCdRej=(not okClaim)and(rejLo:find("cool",1,true)or rejLo:find("wait",1,true)or rejLo:find("soon",1,true)or(ec.kind=="MiniBoss"and dNow<=8.5 and ec._tries>=1))if okClaim or isCdRej or ec._tries>=3 then local nowCl=os.clock()if okClaim and ec.kind=="MiniBoss"then
state._soulMiniEchoSpotCd=state._soulMiniEchoSpotCd or{}state._soulMiniEchoSpotCd[echoMiniSpotKey(ec.pos)]=nowCl+182
elseif isCdRej and ec.kind=="MiniBoss"then
state._soulMiniEchoSpotCd=state._soulMiniEchoSpotCd or{}state._soulMiniEchoSpotCd[echoMiniSpotKey(ec.pos)]=math.max(state._soulMiniEchoSpotCd[echoMiniSpotKey(ec.pos)]or 0,nowCl+45)ec._tries=0
end
if okClaim or not isCdRej then
state._soulEchoMap[ec.id]=nil
state._soulEchoIgnore=state._soulEchoIgnore or{}state._soulEchoIgnore[ec.id]=nowCl+(okClaim and 600 or 180)local eDelta=math.max(0,(tonumber(lp:GetAttribute("SoulEssence"))or e0)-e0)if okClaim then
echoes+=1
claimedAny=true
end
logEv("SOUL_ECHO",{id=tostring(ec.id),ok=okClaim==true,tries=ec._tries,essDelta=eDelta,msg=(not okClaim and #rejMsg>0)and rejMsg:sub(1,48)or nil,mode="day_proj",})end
end
end
task.wait(0.08)end
setCombatAirAim(nil)return claimedAny,false
end local function findNextDayBossTarget(allowGrotto)local w1B=workspace:FindFirstChild("World1")local amB=w1B and w1B:FindFirstChild("MobSpawns")and w1B.MobSpawns:FindFirstChild("ActiveMobs")if not amB then return nil end local miniOk=os.clock()>=(state._soulMiniBossEchoAt or 0)
 local bestT=nil
for _,m in ipairs(amB:GetChildren())do local mid=tostring(m:GetAttribute("MobId")or "")local pri,inYS=0,true
if mid=="YanluoKing"then
pri,inYS=4,true
elseif miniOk and(mid=="WhiteImpermanence"or mid=="BlackImpermanence")then
pri,inYS=1,true
elseif allowGrotto and mid=="Xuemang"then
pri,inYS=3,false
end
if pri>0 and m:GetAttribute("RootedInWard")~=true and m:GetAttribute("MobInvulnerable")~=true then local mh=m:FindFirstChildOfClass("Humanoid")local mp=(m:FindFirstChild("HumanoidRootPart")and m.HumanoidRootPart.Position)or FALLBACK_POS[mid]if mh and mh.Health>0 and mp then local zoneMatch=inYS and isYellowSpringsPos(mp)or(not inYS and isCavePos(mp)and not isYellowSpringsPos(mp))if zoneMatch and(not bestT or pri>bestT.pri)then
bestT={mob=m,hum=mh,id=mid,pos=mp,pri=pri,inYS=inYS}end
end
end
end
return bestT
end
while state.running do
touchLoopBeat()local ex,exR=shouldExitDayCycle()if ex then exitReason=exR;break end
bodyPos=findMySoulBodyPos()or bodyPos
if os.clock()-lastPillMaint>=30 then
lastPillMaint=os.clock()pcall(ensurePillBuff,activeSpot.statCap,false)pcall(syncAutoPausePills,false)pillTotTicks+=1 local abDT=lp:FindFirstChild("ActiveBuffs")if abDT then
for _,b in ipairs(abDT:GetChildren())do
if(tonumber(b:GetAttribute("RemainingTime"))or 0)>0 and b:GetAttribute("Paused")~=true and pillMatchesStat(b,activeSpot.statCap)then
pillRunTicks+=1;break
end
end
end
if allInOne and state.autoPathLaw then
pcall(autoUpgradePathsAndLaws,false)end
end local _,stoppedInEcho=claimLiveEchoesNow(16)if stoppedInEcho then break end local stNow=tonumber(lp:GetAttribute("SoulStage"))or soulStage local essNow=tonumber(lp:GetAttribute("SoulEssence"))or 0
if stNow>=6 and gEnv.getNextSoulUpgradeBuy then local nxtU=gEnv.getNextSoulUpgradeBuy(essNow)if nxtU and R.SoulCultRequest then local uOk,uRes=safeInvoke(R.SoulCultRequest,4.5,"BuyUpgrade",nxtU)if uOk and(uRes==true or(type(uRes)=="table"and uRes.ok~=false))then
logEv("SOUL_UPGRADE",{track=tostring(nxtU),ess=tonumber(lp:GetAttribute("SoulEssence"))or essNow,mode="day_proj"})end
end
end local cH=getClk and getClk()or 12 local allowGrotto=(state._soulArchBlocked~=true)and(allInOne or cH<17.6)local tgt=findNextDayBossTarget(allowGrotto)if tgt then local _,_,curH=getChar()local curInYS=curH~=nil and isYellowSpringsPos(curH.Position)local canFight=true
if tgt.inYS~=curInYS then
state.statusText=tgt.inYS and(tagLabel..": Returning through SpringsArch...")or(tagLabel..": Probing SpringsGate -> Xuemang...")local okX=ensureYellowSpringsState(tgt.inYS,function()local eX=shouldExitDayCycle()return eX
end)if not okX then
canFight=false
if not tgt.inYS then
state._soulArchBlocked=true
logEv("SOUL_ARCH_BLOCKED",{target=tgt.id,status="SpringsGate sealed/unavailable for Soul; staying in Yellow Springs"})end
end
end
if canFight then
state.statusText=string.format("%s: Slaying %s (Body %s x250M)...",tagLabel,tgt.id,activeSpot.statCap)local bEnd=os.clock()+42
pcall(fightMobs,{mobs={tgt.id},inCave=true,targetPosition=tgt.pos,gearSet=chosenGear,text=tagLabel.." Boss: "..tgt.id,},function()local eF=shouldExitDayCycle()if eF or not tgt.mob.Parent or tgt.hum.Health<=0 or os.clock()>=bEnd then return true end
return false
end,nil)if not tgt.mob.Parent or tgt.hum.Health<=0 then
kills+=1
if tgt.pri==1 then
state._soulMiniBossEchoAt=os.clock()+185
end local wEc0=os.clock()while os.clock()-wEc0<3.0 do local _,_,hK=getChar()if hK and findNearestReachableEcho(hK.Position)~=nil then break end local eW,eWR=shouldExitDayCycle()if eW then exitReason=eWR;break end
task.wait(0.15)end local _,stp2=claimLiveEchoesNow(14)if stp2 then break end
end
if not tgt.inYS then local _,_,hAfter=getChar()if hAfter and not isYellowSpringsPos(hAfter.Position)then
pcall(ensureYellowSpringsState,true,function()return not state.running end)end
end
end
elseif allInOne then local didPromptTask=false local _,_,curH3=getChar()if curH3 and not isYellowSpringsPos(curH3.Position)then
pcall(ensureYellowSpringsState,true,function()return not state.running end)_,_,curH3=getChar()end
if curH3 and isYellowSpringsPos(curH3.Position)and(not state._soulChestSealed or not state._soulMineSealed)then local w1P=workspace:FindFirstChild("World1")local bestPr,bestKind,bestPPos,bestPD=nil,nil,nil,380
if w1P then
for _,d in ipairs(w1P:GetDescendants())do
if d:IsA("ProximityPrompt")and d.Enabled and d.Parent then local p=d.Parent:IsA("BasePart")and d.Parent.Position or(d.Parent:IsA("Model")and d.Parent:GetPivot().Position)if p and isYellowSpringsPos(p)and(not bodyPos or(p-bodyPos).Magnitude>=20)then local actL=tostring(d.ActionText or ""):lower()local objL=(tostring(d.ObjectText or "")..tostring(d.Parent.Name or "")):lower()local kP=nil
if(not state._soulChestSealed)and state.autoChests and(actL:find("open")or actL:find("dig")or objL:find("chest"))then
kP="chest"elseif(not state._soulMineSealed)and state.autoMining and(actL:find("mine")or objL:find("ore"))then
kP="mine"end
if kP then local dp=(p-curH3.Position).Magnitude
if dp<bestPD then bestPD=dp;bestPr=d;bestKind=kP;bestPPos=p end
end
end
end
end
end
if bestPr and bestPPos then
didPromptTask=true
state.statusText=string.format("%s: Interacting YS %s...",tagLabel,bestKind)local okTr=travelTo(avoidBodyDetour(curH3.Position,bestPPos),function()local eP=shouldExitDayCycle()return eP or not bestPr.Parent or not bestPr.Enabled
end)if okTr and bestPr.Parent and bestPr.Enabled then
triggerPrompt(bestPr,Vector3.new(0,2.0,-2.5),true)task.wait(0.45)if bestPr.Parent and bestPr.Enabled then local fKey=(bestKind=="chest")and "_soulChestSealFails"or "_soulMineSealFails"state[fKey]=(state[fKey]or 0)+1
if state[fKey]>=2 then
if bestKind=="chest"then state._soulChestSealed=true else state._soulMineSealed=true end
logEv("SOUL_TASK_SEALED",{task=bestKind,status="YS "..bestKind.." prompt sealed for Soul; delegating to Main Body"})end
end
end
end
end
if not didPromptTask then local mobT0=os.clock()local mobEnd=mobT0+18
mobBursts+=1 local mobPathF=(state.soulDualTaskPath==true)and activePathFocus or nil
state.statusText=mobPathF
and string.format("%s: Farming YS Mobs [%s] (Body %s x250M)...",tagLabel,mobPathF,activeSpot.statCap)or string.format("%s: Farming YS Mobs (Body %s x250M)...",tagLabel,activeSpot.statCap)pcall(fightMobs,{mobs=YS_MOB_IDS,inCave=true,targetPosition=idleRingPos,gearSet=chosenGear,pathFocus=mobPathF,text=tagLabel..(mobPathF and(": YS Mobs ["..mobPathF.."]")or ": YS Mobs"),},function()local eM=shouldExitDayCycle()
if eM or os.clock()>=mobEnd then return true end local _,_,hM=getChar()if hM and findNearestReachableEcho(hM.Position)~=nil then return true end
if(os.clock()-mobT0)>=4.0 and findNextDayBossTarget(false)~=nil then return true end
return false
end,nil)task.wait(0.25)end
else local _,hmI,hrpI=getChar()if hrpI and not isYellowSpringsPos(hrpI.Position)then
pcall(ensureYellowSpringsState,true,function()return not state.running end)_,hmI,hrpI=getChar()end
if hmI and hrpI then local distBody=bodyPos and(hrpI.Position-bodyPos).Magnitude or 40 local distRing=(hrpI.Position-idleRingPos).Magnitude local dyRing=math.abs(idleRingPos.Y-hrpI.Position.Y)if distBody<24 or distRing>45 then local dGoal=avoidBodyDetour(hrpI.Position,idleRingPos)local dGoalDist=(hrpI.Position-dGoal).Magnitude local wantFlyR=state.autoFlight and(isFlyingNow()and(dGoalDist>16 or dyRing>5)or(dGoalDist>48 or dyRing>10))
if wantFlyR then
if not isFlyingNow()then pcall(ensureFlight,true)end
if isFlyingNow()then local toR=(dGoal+Vector3.new(0,2,0))-hrpI.Position
setCombatAirAim(toR.Magnitude>0.3 and toR.Unit or nil)stepCombatAirSteer(hrpI,hmI,dGoal+Vector3.new(0,2,0),4,nil,95)else
hmI.WalkSpeed=math.max(hmI.WalkSpeed,42)hmI:MoveTo(dGoal)end
else
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
hmI.WalkSpeed=math.max(hmI.WalkSpeed,42)hmI:MoveTo(dGoal)end
else
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
end
end local gainedSoFar=math.max(0,(tonumber(lp:GetAttribute("SoulEssence"))or essStart)-essStart)state.statusText=string.format("Soul-Proj Day: %s @ %s | %d Kills, %d Echoes (+%d Ess | Night @ 18:20)",activeSpot.statCap,activeSpot.areaName,kills,echoes,gainedSoFar)task.wait(0.8)end
end
setCombatAirAim(nil)if exitReason=="hp_retreat"then
logEv("SOUL_HP_RETREAT",{hpPct=math.floor(soulHpRatio()*100),kills=kills,echoes=echoes})end local _,_,hEnd=getChar()if lp:GetAttribute("SoulProjected")==true and hEnd and bodyPos and isYellowSpringsPos(bodyPos)and not isYellowSpringsPos(hEnd.Position)then
pcall(ensureYellowSpringsState,true,function()return not state.running end)end
if lp:GetAttribute("SoulProjected")==true then
state.statusText="Soul-Proj Day: Merging back to body (Banking Soul Pouch)..."pcall(returnSoulToBody,bodyPos)end
state._dayProjSpot=nil
state._dayProjPathFocus=nil
if state.autoPausePills then
pcall(syncAutoPausePills,true)end
if allInOne and state.soulDualTaskPath and lp:GetAttribute("SoulProjected")~=true then
pcall(autoUpgradePathsAndLaws,false)end local essEnd=tonumber(lp:GetAttribute("SoulEssence"))or essStart local cycSec=math.floor((os.clock()-cycT0)*10)/10 local statEndDT=statObjDT and tonumber(statObjDT.Value)or statStartDT local statDeltaDT=math.max(0,statEndDT-statStartDT)if activeSpot and activeSpot.statCap=="Physique"and statDeltaDT>0 then
state._soulPhysNoGainStreak=0
state._soulPhysProjBlockedUntil=0
end local pWinsDelta=activePathFocus and math.max(0,(tonumber(lp:GetAttribute("PathWins_"..activePathFocus))or pathWins0)-pathWins0)or 0 local pInsDelta=activePathFocus and math.max(0,(tonumber(lp:GetAttribute("PathInsight_"..activePathFocus))or pathIns0)-pathIns0)or 0 local pillOkDT=(pillTotTicks==0)or(pillRunTicks>0)logEv("SOUL_DAY_PROJ_END",{sec=cycSec,kills=kills,echoes=echoes,mobBursts=mobBursts,essDelta=math.max(0,essEnd-essStart),
stat=activeSpot and activeSpot.statCap or "",statDelta=statDeltaDT,path=activePathFocus or "",pathWins=pWinsDelta,pathIns=pInsDelta,pillOk=pillOkDT,reason=tostring(exitReason),status=string.format("Ended (%s): %d kills, %d echoes, +%d Ess | %s +%dW/+%dI",tostring(exitReason),kills,echoes,math.max(0,essEnd-essStart),activePathFocus or "Free",pWinsDelta,pInsDelta),})return true
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.fightMobs=fightMobs
gEnv.huntOpBossDrops=huntOpBossDrops
gEnv.runDaytimeSoulProjBossCycle=runDaytimeSoulProjBossCycle
end
end
for _,attrName in ipairs({"CurrentTrainingStation","TrainingStationState","IsBreakingThrough","InBreakthroughTrial","SoulProjected"})do
table.insert(state.conns,lp:GetAttributeChangedSignal(attrName):Connect(function()pcall(syncAutoPausePills)end))end
local function startMainLoop()state.loopGen=(state.loopGen or 0)+1 local myGen=state.loopGen
if state._travelCleanup then pcall(state._travelCleanup)end
if state._stationStateConn then
pcall(function()state._stationStateConn:Disconnect()end)state._stationStateConn=nil
end
if getgenv().__TocActiveTravelCleanups then
for fn in pairs(getgenv().__TocActiveTravelCleanups)do
pcall(fn)end
end
if state._mainThread and state._mainThread~=coroutine.running()then
pcall(task.cancel,state._mainThread)end
state.lastLoopBeat=os.clock()pcall(function()local gS0=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSampleWatchdog
if gS0 then gS0(nil)end
end)state._mainThread=task.spawn(function()local function runLoopMaintenance(withStele)local mT0=os.clock()local slowName,slowSec=nil,0 local function runStep(nm,fn,a1,a2)local sT=os.clock()pcall(fn,a1,a2)local dt=os.clock()-sT
if dt>slowSec then slowSec=dt;slowName=nm end
end local maintCtx=(state.endgameStatMode=="Physique")and "Physique"or(state.endgameStatMode=="Qi"and "Qi")or(state._lastRootsCtx=="Physique"and "Physique")or "Qi"runStep("claimAllRewards",claimAllRewards)runStep("autoUpgradeMeridians",autoUpgradeMeridians)if withStele then runStep("maybeMeasureStele",maybeMeasureStele)end
runStep("autoEquipBestTitle",autoEquipBestTitle,maintCtx)runStep("autoOptimizeBloodline",autoOptimizeBloodline,maintCtx)runStep("autoOptimizeAptitude",autoOptimizeAptitude)runStep("autoOptimizeRoots",autoOptimizeRoots,false,maintCtx)runStep("autoClaimSectFree",autoClaimSectFree)runStep("runWinterFortuneCycle",runWinterFortuneCycle,false)runStep("autoCombineMapFragments",autoCombineMapFragments)
runStep("autoRefineMaxedManuals",autoRefineMaxedManuals)runStep("autoUpgradePathsAndLaws",autoUpgradePathsAndLaws,false)local mTot=os.clock()-mT0
if mTot>1.5 then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SYS","MAINT_SLOW",{sec=math.floor(mTot*100)/100,task=tostring(slowName or "unknown"),taskSec=math.floor(slowSec*100)/100,})end
end
end
if state.autoRedeemCodes and R.RedeemCode then
pcall(redeemKnownCodes,false)end
if state.autoQuest and not isSectBaseServer()and not state.soulOnlyFocusMode and lp:GetAttribute("InFallenRift")~=true and not(state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow())then
runLoopMaintenance(false)end
while state.running and state.loopGen==myGen do local loopTick0=os.clock()touchLoopBeat()if state._manualU1Task then
task.wait(0.3)elseif isTravelScreenLoading()then
state.statusText="Waiting for TravelScreen..."task.wait(0.2)elseif not state.autoQuest then
state._alchemyBossForce=nil
state.statusText="Paused"task.wait(0.4)elseif isSectBaseServer()then local okSb,errSb=pcall(runSectBaseSoloStep)if not okSb then
state.statusText="SectBase Solo Err: "..tostring(errSb):sub(1,55)task.wait(1.0)end
elseif isInSectBaseNow()then
if state.autoAlchemy and state.autoAlchemyGarden and hasPendingGardenWork(nil,true)then
pcall(runAlchemyGardenCycle,true)end
if state.autoAlchemy and state.autoAlchemyRefine and hasReadyAlchemyCauldronWork(true)then
pcall(runAlchemyCauldronCycle,true)end
pcall(ensureSectBaseExit,function()return not state.running or not state.autoQuest end)task.wait(0.3)elseif state.alchemyOnlyMode and not isAlchemyDailyCappedIdle()then
 local okAf,errAf=pcall(runAlchemyFocusStep)if not okAf then
state.statusText="Alchemy Focus Err: "..tostring(errAf):sub(1,55)task.wait(1.0)end
elseif state.miningOnlyMode then
pcall(rescueIfUnderground,nil)if lp:GetAttribute("SoulProjected")==true then
pcall(returnSoulToBody,nil)end
pcall(checkAndMendGear)if workspace:GetAttribute("GhostMarketOpen")~=true then
state._gmNightCleared=false
elseif state.autoGhostMarket and not state._gmNightCleared and not isInTrialOrBreakthrough()and os.clock()-(state.lastGhostMarketCheck or 0)>=90 then
pcall(runGhostMarketBuyer,false)end
if state.autoWinterFortune and not isInTrialOrBreakthrough()and(tonumber(lp:GetAttribute("AuspiciousSnowEndsAt"))or 0)>workspace:GetServerTimeNow()then
pcall(runWinterFortuneCycle,false)end
if os.clock()-(state.lastMaintAt or 0)>=45 then
state.lastMaintAt=os.clock()pcall(runLoopMaintenance,true)end
if not isInTrialOrBreakthrough()then
pcall(checkMerchantForManuals,false)end
if lp:GetAttribute("InFallenRift")==true then
pcall(leaveFallenRiftNow,false)task.wait(0.5)else
state.objText="Mining + Shop Mode (Ore T5->T1 & Smart Shops)"local okM,minedAny=pcall(runAutoMining,6,1,false)if not(okM and minedAny)then local anchors={Vector3.new(-24541,518,971),Vector3.new(-24733,512,1114),Vector3.new(-24471,512,82),Vector3.new(-23342,551,345),Vector3.new(-23841,600,3),}state._minePatrolIdx=((state._minePatrolIdx or 0)%#anchors)+1 local pTgt=anchors[state._minePatrolIdx]if not isInCaveNow()then pcall(ensureCaveState,true)end
 local _,_,hrpM=getChar()if hrpM and isYellowSpringsPos(hrpM.Position)then
pcall(ensureYellowSpringsState,false,function()return not state.running or not state.autoQuest or not state.miningOnlyMode end)end
state.statusText="Mining + Shop: Scanning next ore zone..."pcall(travelTo,pTgt,function()return not state.running or not state.autoQuest or not state.miningOnlyMode
or(state.autoGhostMarket and workspace:GetAttribute("GhostMarketOpen")==true and not state._gmNightCleared)end)task.wait(1.5)end
end
elseif state.soulOnlyFocusMode then
pcall(rescueIfUnderground,nil)state.autoSoulCultivation=true local gS=getgenv and getgenv().__TocEnv local sStage=tonumber(lp:GetAttribute("SoulStage"))or 1 local sEss=tonumber(lp:GetAttribute("SoulEssence"))or 0 local sCap=tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500
if lp:GetAttribute("InFallenRift")==true then
state.statusText="Soul-Only: Waiting to exit Fallen Rift..."task.wait(1.0)elseif isSoulNightWorkReady and isSoulNightWorkReady()then local okSc,errSc=pcall(runSoulCultivationCycle,false)if not okSc then
state.statusText="Soul Cycle Error: "..tostring(errSc):sub(1,60)local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SYS","LUA_ERR",{msg=tostring(errSc),status="runSoulCultivationCycle"})end
end
task.wait(0.25)elseif sCap>0 and sEss>=sCap and sStage==2 then
state.statusText="Soul Breakthrough Ready (Stage 2->3): Waiting manual Mirror trial!"task.wait(1.5)elseif sStage>=6 and gS and gS.areAllSoulUpgradesMaxed and gS.areAllSoulUpgradesMaxed()then
state.soulOnlyFocusMode=false
pcall(saveUserSettings)state.statusText=string.format("Soul Stage 6 10/10/10 MAXED! Switching back to All-In-One (%d Ess)",sEss)local gDMx=gS and gS.diagLog
if gDMx then pcall(gDMx,"SOUL","SOUL_STAGE6_MAXED",{ess=sEss,status=state.statusText})end
task.wait(1.0)else local clkNow=(gS and gS.getSoulClockHour and gS.getSoulClockHour())or 12 local didEchoBoss=false local readyInS=math.max(0,(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)-workspace:GetServerTimeNow())local hasQR=tostring(lp:GetAttribute("SoulTalents")or ""):find("QuickReturn",1,true)~=nil local echoCut=hasQR and 16.3 or 15.6 local pendE=state._pendingBossEchoPos local hasPendE=(pendE~=nil and os.clock()<(pendE.exp or 0))
 local needMoreS=(gS and gS.needsMoreSoulEssence)and gS.needsMoreSoulEssence(sStage,sEss,sCap)or(sStage<6 or sEss<sCap)if sStage>=5 and clkNow>=5.0 and clkNow<18.2 and needMoreS and not isInTrialOrBreakthrough()and(lp:GetAttribute("SoulProjected")==true or readyInS<=0)then local okDp,resDp=pcall(runDaytimeSoulProjBossCycle)if not okDp then
state.statusText="Soul-Proj Day Err: "..tostring(resDp):sub(1,56)local gD=gS and gS.diagLog
if gD then pcall(gD,"SYS","LUA_ERR",{msg=tostring(resDp),status="runDaytimeSoulProjBossCycle"})end
end
didEchoBoss=(okDp and resDp==true)elseif sStage>=2 and sStage<5 and clkNow>=5.0 and clkNow<echoCut and readyInS<=65 and not hasPendE and needMoreS and not isInTrialOrBreakthrough()then local okE,resE=pcall(runSoulEchoBossHunt)didEchoBoss=(okE and resE==true)end
if not didEchoBoss then local waitAtEcho=(sStage<5)and hasPendE and clkNow>=5.0 and clkNow<echoCut and readyInS<=75 local dayTrainWin=(clkNow>=5.0 and clkNow<18.2)and(not waitAtEcho)if dayTrainWin then local okB,bInfo=getBreakthroughInfoCached(6.0)local statMode=state.endgameStatMode or "Auto"local statToFarm=(statMode=="Qi"and "qi")or(statMode=="Physique"and "physique")or pickFastestStatToFarm(okB and bInfo or nil)
 local statCap=statToFarm=="qi"and "Qi"or "Physique"local wantedSpot=(statToFarm=="qi")and state.endgameQiStation or state.endgameBodyStation local filterSet=nil
if wantedSpot and wantedSpot~="Auto"then local chk=getUnlockedStations(statCap,{[wantedSpot]=true})if #chk>0 then filterSet={[wantedSpot]=true}end
end local trainT0=os.clock()state.objText=string.format("Soul-Only Day Train: %s (Night @ 18:20)",statCap)trainAtStation(statToFarm,filterSet,nil,function()if not state.running or not state.autoQuest or not state.soulOnlyFocusMode then return true end
if isSoulNightWorkReady and isSoulNightWorkReady()then return true end local cH=(gS and gS.getSoulClockHour and gS.getSoulClockHour())or 12
if cH>=18.2 or cH<5.0 then return true end local rIn=math.max(0,(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)-workspace:GetServerTimeNow())if sStage>=5 and rIn<=0 and os.clock()-trainT0>=4 then return true end
if sStage>=2 and sStage<5 and cH<echoCut and rIn<=55 and os.clock()-trainT0>=45 then return true end
return false
end)else local pendInYS=waitAtEcho and typeof(pendE.pos)=="Vector3"and isYellowSpringsPos(pendE.pos)if isInSmithyNow()then pcall(ensureSmithyState,false)end
if not pendInYS then local _,_,yHrp=getChar()if isInCaveNow()or(yHrp and isYellowSpringsPos(yHrp.Position))then pcall(ensureCaveState,false)end
end local plainPos=(waitAtEcho and typeof(pendE.pos)=="Vector3")and pendE.pos or((gS and gS.SOUL_OPEN_PLAIN)or Vector3.new(-1290,101,20))local _,hmS,hrpS=getChar()if hrpS and(hrpS.Position-plainPos).Magnitude>(waitAtEcho and 65 or 35)then
state.statusText=waitAtEcho and "Soul-Only: Holding near Boss Echoes..."or "Soul-Only: Moving to flat open plain for Night..."pcall(travelTo,plainPos,function()return not state.running or not state.autoQuest or not state.soulOnlyFocusMode or(isSoulNightWorkReady and isSoulNightWorkReady())end)else
if isFlyingNow()then pcall(ensureFlight,false)end
pcall(equipBestGearSet,"Soul",false)if not isActivelyTraining()and hmS then local cS=lp.Character local toolS=cS and(cS:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering"))if toolS then
if toolS.Parent~=cS then pcall(function()hmS:EquipTool(toolS)end)end
pcall(function()toolS:Activate()end)end
end local hrsToNight=(clkNow>=19 or clkNow<5)and 0 or math.max(0,19.0-clkNow)state.statusText=waitAtEcho
and string.format("Soul-Only: Waiting %ds at Echo Cluster (%d/%d Ess)",math.ceil(readyInS),sEss,sCap)or string.format("Soul-Only: Meditating on Plain (%d/%d Ess | Night in %dm%02ds)",sEss,sCap,math.floor(hrsToNight),math.floor((hrsToNight%1)*60))task.wait(1.0)end
end
end
end
elseif state.bossRecovery then local ok,err=pcall(recoverForBoss,state.bossRecovery)if not ok then
state.statusText="Boss training error: "..tostring(err)task.wait(5)end
else
pcall(rescueIfUnderground,nil)local gateGrindActive=state.autoPathLaw and(state._needLooseGate or state._needUndyingGate)local urgentBoss=state.autoBossHunt and not isInTrialOrBreakthrough()and hasReadyOpBossHunt(true,gateGrindActive)local urgentChest=state.autoChests and not gateGrindActive and not isInTrialOrBreakthrough()and hasReadyMapChest(true,false,nil,true)pcall(checkAndMendGear)pcall(tryUseBossSummonTickets)do
 local gLm=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagRecordMainLoopMs
if gLm then pcall(gLm,(os.clock()-loopTick0)*1000)end
end
if state.autoFallenRift and not state.bossRecovery and not isInTrialOrBreakthrough()and isFallenRiftOpenNow()then
pcall(runFallenRiftCycle,false)end
if workspace:GetAttribute("GhostMarketOpen")~=true then
state._gmNightCleared=false
elseif state.autoGhostMarket and not state._gmNightCleared and not state.bossRecovery and not isInTrialOrBreakthrough()and os.clock()-(state.lastGhostMarketCheck or 0)>=90 then
pcall(runGhostMarketBuyer,false)end
if state.autoWinterFortune and not state.bossRecovery and not isInTrialOrBreakthrough()and(tonumber(lp:GetAttribute("AuspiciousSnowEndsAt"))or 0)>workspace:GetServerTimeNow()then
pcall(runWinterFortuneCycle,false)end local urgentSuperBoss=state.autoBossHunt and not isInTrialOrBreakthrough()and hasReadyOpBossHunt(true,true)if urgentSuperBoss then
pcall(huntOpBossDrops,nil,true)end
if state.autoSoulCultivation and not state.bossRecovery and not isInTrialOrBreakthrough()and isSoulNightWorkReady and isSoulNightWorkReady()then
pcall(runSoulCultivationCycle,false)end
if urgentBoss then
pcall(huntOpBossDrops,nil,gateGrindActive)end
if state.autoBossReplays and not gateGrindActive and not state.bossRecovery and not isInTrialOrBreakthrough()then
pcall(runBossReplays,false)end
if state.autoChests and not gateGrindActive and not state.bossRecovery and not isInTrialOrBreakthrough()and(urgentChest or hasReadyMapChest(true,false,nil,true))then
pcall(collectMapChests,false,true)end
if os.clock()-(state.lastMaintAt or 0)>=10 then
state.lastMaintAt=os.clock()runLoopMaintenance(true)end
if not state.bossRecovery and not isInTrialOrBreakthrough()then
pcall(checkMerchantForManuals,false)if state.autoAlchemy and not urgentBoss and not urgentSuperBoss then
if state.autoAlchemyGarden and hasPendingGardenWork(nil,false)then
pcall(visitSectBaseForGardenAndCauldron,false)end
if state.autoAlchemyGather then
pcall(gatherNearbyAlchemyHerbs,false,false)end
if state.autoAlchemyRefine and hasReadyAlchemyCauldronWork(false)then
pcall(runAlchemyCauldronCycle,false)end
end
end
if not state.savedShrineId then
pcall(autoSaveNearestShrine,nil,650)end
if state.autoBreakthrough and os.clock()-(state.lastAutoBtCheck or 0)>10 then
state.lastAutoBtCheck=os.clock()if not tryBreakthrough("Physique")then
tryBreakthrough("Qi")end
end local ok,qs=getQuestStateCached(false)if not ok or type(qs)~="table"then
state.statusText="Waiting for QuestState..."task.wait(1)else local nextQuest=state.bossRetryQuest and getQuestById(qs,state.bossRetryQuest)state.bossRetryQuest=nil
if nextQuest and nextQuest.status~="Active"and nextQuest.status~="Ready"then nextQuest=nil end local nowT=os.clock()local sideOrder={"SideSpiritHerbs","SideMingLetter","SideQiPilgrimage","SideDragonPeak"}local function pickMain(st,chkSkip)for _,q in ipairs(qs.quests or{})do
if q.questType=="Main"and q.status==st and(not chkSkip or(state.skippedQuests[q.id]or 0)<nowT)then
return q
end
end
end local function pickSide(sts,chkSkip)for _,sid in ipairs(sideOrder)do local sq=getQuestById(qs,sid)if sq and sts[sq.status]and(not chkSkip or(state.skippedQuests[sid]or 0)<nowT)then
return sq
end
end
end
nextQuest=nextQuest or pickMain("Ready")or pickSide({Ready=true,Active=true})or pickSide({Available=true},true)or pickMain("Active")or pickMain("Available",true)if state.autoBossHunt and not state.bossRecovery and hasReadyOpBossHunt(false,gateGrindActive)then
pcall(huntOpBossDrops,nil,gateGrindActive)end
if state.autoChests and not gateGrindActive and not state.bossRecovery and hasReadyMapChest(true,false,nil,true)then
pcall(collectMapChests,false,true)end
if shouldFarmStonesForManual()then
pcall(farmStonesForManual)pcall(checkMerchantForManuals,false)elseif nextQuest then local okRun,err=pcall(processQuest,nextQuest)if not okRun then
state.statusText="Err: "..tostring(err)task.wait(1)end
else
state.questText="Max Farm / Endgame"state.objText="Fastest Realm & Gear Grind"maybeMeasureStele()local didBreak=tryBreakthrough("Physique")or tryBreakthrough("Qi")if not didBreak then
pcall(autoUpgradePathsAndLaws,false)local didPathGrind=false
if not state.bossRecovery then local okPG,pgRes=pcall(grindPathAndLaw)didPathGrind=okPG and pgRes==true
end local didMineOrForge=false
if not didPathGrind and state.autoMining and os.clock()-(state.lastMiningCheck or 0)>=60 then
state.lastMiningCheck=os.clock()local okM,mRes=pcall(runAutoMining,3,1)didMineOrForge=okM and mRes==true
end
if not didPathGrind and(state.autoForge or state.autoBiSForge)and os.clock()-(state.lastForgeCheck or 0)>=45 then
state.lastForgeCheck=os.clock()local okF,fRes=pcall(runForgeUpgradeCycle)didMineOrForge=didMineOrForge or(okF and fRes==true)end
if not didPathGrind and not didMineOrForge and not state.bossRecovery and state.autoGatherForgeMats and os.clock()-(state.lastForgeMatGatherCheck or 0)>=20 then
state.lastForgeMatGatherCheck=os.clock()local okG,gRes=pcall(runForgeMatGatherCycle,false)didMineOrForge=didMineOrForge or(okG and gRes==true)end local didSoulCult=false
if not didPathGrind and not didMineOrForge and not state.bossRecovery and state.autoSoulCultivation
and(lp:GetAttribute("SoulProjected")~=true or(isSoulNightNow and isSoulNightNow()))and os.clock()-(state.lastSoulCultCheck or 0)>=30 then local okS,sRes=pcall(runSoulCultivationCycle,false)didSoulCult=okS and sRes==true
end local huntedBoss=false
if not didPathGrind and not didSoulCult and state.autoBossHunt and hasReadyOpBossHunt(false)then local huntOk,huntResult=pcall(huntOpBossDrops)huntedBoss=huntOk and huntResult==true
end
if state.autoChests and not state.bossRecovery and hasReadyMapChest(true,false,nil,true)then
pcall(collectMapChests,false,true)end
if not didPathGrind and not didMineOrForge and not didSoulCult and not huntedBoss and not state.bossRecovery then local gEnvDT=getgenv and getgenv().__TocEnv or{}local sStageDT=tonumber(lp:GetAttribute("SoulStage"))or 1 local readyInDT=math.max(0,(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)-workspace:GetServerTimeNow())local clkDT=gEnvDT.getSoulClockHour and gEnvDT.getSoulClockHour()or 12
 local needEssDT=(not gEnvDT.needsMoreSoulEssence)or gEnvDT.needsMoreSoulEssence(sStageDT,tonumber(lp:GetAttribute("SoulEssence"))or 0,tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500)local nightHoldDT=state.autoSoulCultivation and needEssDT and(clkDT>=18.2 or clkDT<5.0)local didDualTask=false
if state.soulDualTask and sStageDT>=5 and not nightHoldDT
and not(state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow())and(lp:GetAttribute("SoulProjected")==true or readyInDT<=0)then local okDT,resDT=pcall(runDaytimeSoulProjBossCycle,true)if not okDT then local gDE=gEnvDT.diagLog
if gDE then pcall(gDE,"SYS","LUA_ERR",{msg=tostring(resDT),status="runDaytimeSoulProjBossCycle(allInOne)"})end
end
didDualTask=(okDT and resDT==true)end
if not didDualTask then local okB,bInfo=getBreakthroughInfoCached(6.0)local statMode=state.endgameStatMode or "Auto"local statToFarm
if statMode=="Qi"then
statToFarm="qi"elseif statMode=="Physique"then
statToFarm="physique"else
statToFarm=pickFastestStatToFarm(okB and bInfo or nil)end local statCap=statToFarm=="qi"and "Qi"or "Physique"if needsHeavensBlessing(statCap)then
pcall(tryClaimHeavensBlessing,statCap)end local wantedSpot=(statToFarm=="qi")and state.endgameQiStation or state.endgameBodyStation local filterSet=nil
if wantedSpot and wantedSpot~="Auto"then local chk=getUnlockedStations(statCap,{[wantedSpot]=true})if #chk>0 then
filterSet={[wantedSpot]=true}end
end local startRev=state.endgameConfigRev or 0 local trainDT0=os.clock()state.objText=string.format("Endgame [%s]: %s (%s)",statMode,statCap,filterSet and wantedSpot or "Auto Best")trainAtStation(statToFarm,filterSet,nil,function()if not state.autoQuest then return true end
if(state.endgameConfigRev or 0)~=startRev then return true end
if state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then
return true
end
if state.soulDualTask and sStageDT>=5 and os.clock()-trainDT0>=5.0 then local rInNow=math.max(0,(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)-workspace:GetServerTimeNow())local cNowDT=gEnvDT.getSoulClockHour and gEnvDT.getSoulClockHour()or 12 local nHold=state.autoSoulCultivation and needEssDT and(cNowDT>=18.2 or cNowDT<5.0)if rInNow<=0 and not nHold then return true end
end local okC,bi=getBreakthroughInfoCached(8.0)if okC and bi then local sNow=workspace:GetServerTimeNow()if canEntryBreakthrough(bi.Physique,sNow)or canEntryBreakthrough(bi.Qi,sNow)then
return true
end
end
return false
end)end
end
end
end
end
end
touchLoopBeat()task.wait(0.25)end
end)end
pcall(function()local LogService=game:GetService("LogService")table.insert(state.conns,LogService.MessageOut:Connect(function(msg,mType)if not state.running or mType~=Enum.MessageType.MessageError then return end local sMsg=tostring(msg or "")if sMsg:find("toc_",1,true)or sMsg:find("TocAutoQuest",1,true)then
 local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SYS","LUA_ERR",{err=sMsg:sub(1,220)})end
end
end))end)state._watchdogThread=task.spawn(function()local lastAntiAfk=os.clock()local lastDiagSample=0
while state.running do
pcall(syncAutoPausePills)if os.clock()-lastDiagSample>=1.0 then
lastDiagSample=os.clock()local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSampleWatchdog
if gD then
pcall(gD,nil)end
end
if state.autoQuest and os.clock()-lastAntiAfk>=75 then
lastAntiAfk=os.clock()task.spawn(sendAntiAfkPulse)end
if state.autoQuest and state.lastLoopBeat and state.lastLoopBeat>0
and not isInTrialOrBreakthrough()and lp:GetAttribute("TrainingType")~="RootAwakening"and os.clock()-state.lastLoopBeat>=35 then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SYS","WATCHDOG_RESTART",{status=tostring(state.statusText or ""),obj=tostring(state.objText or "")})end
state.lastLoopBeat=os.clock()state.isToolTraining=false
state.toolTrainingStat=nil
state.combatBlocking=false
state._dismountActive=false
state.evadingDanger=false
state.respawnTeleporting=false
state.comboShrineTargetId=nil
if state._travelCleanup then state._travelCleanup()end
pcall(function()RunService:UnbindFromRenderStep("TocFlightSteer")end)pcall(function()RunService:UnbindFromRenderStep("TocCombatFlightSteer")end)pcall(clearFlightAttrs)pcall(function()ensureFlight(false)end)pcall(leaveStation)state.statusText="Watchdog: restarted stalled loop"startMainLoop()end
task.wait(0.45)end
end)startMainLoop()return "FullAutoStarted"

end)()
return __r
