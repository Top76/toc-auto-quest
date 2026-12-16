local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local HttpService,ReplicatedStorage=game:GetService("HttpService"),game:GetService("ReplicatedStorage")
local BOSS_DROP_DEFS,CHEST_TIER_DEFS,PILL_BY_ID,R,autoUpgradeMeridians,canEntryBreakthrough,castSkill,diagLog,ensureCaveState,ensureFlight=E.BOSS_DROP_DEFS,E.CHEST_TIER_DEFS,E.PILL_BY_ID,E.R,E.autoUpgradeMeridians,E.canEntryBreakthrough,E.castSkill,E.diagLog,E.ensureCaveState,E.ensureFlight
local fightMobs,gatherHerbs,getBreakthroughInfoCached,getChar,getMobPos,getQuestStateCached,getUnlockedStations,hasReadyMapChest,hasReadyOpBossHunt,isCavePos=E.fightMobs,E.gatherHerbs,E.getBreakthroughInfoCached,E.getChar,E.getMobPos,E.getQuestStateCached,E.getUnlockedStations,E.hasReadyMapChest,E.hasReadyOpBossHunt,E.isCavePos
local isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,leaveStation,lp,resolvePath,safeInvoke,safeRequestStreamAround,setCombatBlock,state=E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.leaveStation,E.lp,E.resolvePath,E.safeInvoke,E.safeRequestStreamAround,E.setCombatBlock,E.state
local talkToNpc,toVec3,touchLoopBeat,trainAtStation,trainWithTool,travelTo,triggerPrompt,tryBreakthrough=E.talkToNpc,E.toVec3,E.touchLoopBeat,E.trainAtStation,E.trainWithTool,E.travelTo,E.triggerPrompt,E.tryBreakthrough
local function isObjComplete(obj)if obj.complete==true then return true end local target=tonumber(obj.target)or 1
 local cur=tonumber(obj.current)or 0
return cur>=target
end
local SETTINGS_BOOL_KEYS={"autoQuest","autoPills","autoPausePills","autoBreakthrough","autoManuals","autoUpgrade","autoSaveShrine","autoRespawnReturn","autoFastTravel","autoFlight","autoScanAvoid","autoJumpTravel","autoNoclip","autoBossHunt","bossIncludeCave","autoChests","autoBlockParry","autoCaveFlight","pillFallbackAuto","chestCollectAll","chestIncludeGuarded",
"autoBlessing","autoSectFree","autoCombineMaps","autoRefineManuals","skipLowChestsAtEndgame","autoPathLaw","autoPathTurbo","autoMining","autoBuyJadePick","autoForge","autoForgeMinigame","autoBiSForge","autoJadeRefine","autoGatherForgeMats","autoSwapGearSet","autoSalvageTrash","autoBuyMerchantForgeMats","autoBuySupplies","autoGhostMarket","ghostMarketAllowDemonic","autoWinterFortune","autoSectShop",
"autoFallenRift","fallenRiftStayAfterBoss","autoSoulCultivation","soulOnlyFocusMode","soulNoclipSnap","soulDualTask","soulDualTaskPath","autoVoidTear","autoRelics","autoEvolveBloodlines","autoMendWeapon","autoBossTickets","autoSoulProj","autoBossReplays","replayYanluo","replayHeartDemon","replayLimit3","autoDiagLog",}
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
forgeRunePreset=state.forgeRunePreset or "Balanced",combatWeaponKind=state.combatWeaponKind or "Sword",ghostMarketBuyMode=state.ghostMarketBuyMode or "Essentials",bisSetEnabled=state.bisSetEnabled,replayDate=state.replayDate,replayCounts=state.replayCounts,}for _,k in ipairs(SETTINGS_BOOL_KEYS)do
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
if fhd and lp:GetAttribute("InHeartDemonArena")==nil then
pcall(function()fhd:FireServer(tribId)end)end local wt=os.clock()while state.running and state.autoQuest and not pollObjDone()and(lp:GetAttribute("InHeartDemonArena")~=nil or isInTrialOrBreakthrough()or os.clock()-wt<6)do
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
if not allowWhenPaused then local qRM=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0
if qRM>=11 then
coalOnlyR11=true local fSnapM=state._forgeSnap or refreshForgeSnap()local coalM=tonumber(fSnapM and fSnapM.materials and fSnapM.materials.SpiritCoal)or 0
if coalM>=80 then
return finishMine(false)end
end
end local mcMod=ReplicatedStorage:FindFirstChild("Mining")and ReplicatedStorage.Mining:FindFirstChild("MiningConfig")local okMC,MC=pcall(function()return mcMod and require(mcMod)end)
 local strikeCfg=okMC and type(MC)=="table"and MC.Strike or{Close={1.15,1.05,0.96,0.88,0.8},Between=1,Lead=0.9,Count=5}if not isInCaveNow()then
if not ensureCaveState(true)then return finishMine(false)end
end local veinsFolder=workspace:FindFirstChild("StudioOnly_MiningVeins")if not veinsFolder or #veinsFolder:GetChildren()<3 then
for _,anc in ipairs(VEIN_ZONE_ANCHORS)do
safeRequestStreamAround(anc,0.35)end
task.wait(0.2)veinsFolder=workspace:FindFirstChild("StudioOnly_MiningVeins")end
if not veinsFolder then return finishMine(false)end local minedAny,countDone,capVeins=false,0,math.max(1,tonumber(maxVeins)or 3)while state.running and(allowWhenPaused or state.autoQuest)and countDone<capVeins and not isInTrialOrBreakthrough()do
touchLoopBeat()local _,_,hrp=getChar()if not hrp then break end local bestV,bestScore=nil,-math.huge
for _,v in ipairs(veinsFolder:GetChildren())do local left=tonumber(v:GetAttribute("Left"))or 5 local tier=tonumber(v:GetAttribute("Tier"))or 1 local pr=v:FindFirstChildWhichIsA("ProximityPrompt",true)if left>0 and pr and pr.Enabled and tier>=minTier and(not maxTier or tier<=maxTier)then local vp=v:IsA("BasePart")and v.Position or v:GetPivot().Position local d=(vp-hrp.Position).Magnitude local sc=coalOnlyR11 and(-d)or(tier*500-d)
if sc>bestScore then
bestScore=sc
bestV={model=v,prompt=pr,pos=vp,tier=tier,ore=v:GetAttribute("Ore")or v.Name}end
end
end
if not bestV then break end
state.statusText=string.format("Mining [T%d] %s...",bestV.tier,tostring(bestV.ore))if not travelTo(bestV.pos+Vector3.new(0,1.5,-2.5))then break end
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
state.lastMiningCheck=os.clock()else
break
end
end
return finishMine(minedAny)end
local function refreshForgeSnap()if not R.ForgeRequest then return nil end local okF,t1,_,t2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"GetState"))
 local fullF=pickForgeSnap(t1,t2)if okF and fullF then
state._forgeSnap=fullF
return fullF
end
return state._forgeSnap
end
local function checkAndMendGear()if not state.autoMendWeapon or not R.ForgeRequest or isInTrialOrBreakthrough()then return false end local snap=refreshForgeSnap()
 local mendList={}if snap and type(snap.items)=="table"then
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
return math.floor(statVal*1000000)+runeMatch*50000+g*5000+q*800+ref*100+wepPref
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
E.BIS_CORE_SETS,E.BIS_GEAR_SETS,E.BIS_REFINE_SLOTS_COMBAT,E.BIS_SET_ORDER,E.BIS_SLOTS,E.RUNE_BY_PRESET_SLOT,E.SMITHY_ANVIL_POS,E.SMITHY_FURNACE_POS=BIS_CORE_SETS,BIS_GEAR_SETS,BIS_REFINE_SLOTS_COMBAT,BIS_SET_ORDER,BIS_SLOTS,RUNE_BY_PRESET_SLOT,SMITHY_ANVIL_POS,SMITHY_FURNACE_POS
E.autoUpgradePathsAndLaws,E.buildProtectedGearSet,E.checkAndMendGear,E.ensureBestPickaxe,E.ensureBossFilterDefaults,E.ensureSmithyState,E.equipBestGearSet,E.findSmithyPrompt=autoUpgradePathsAndLaws,buildProtectedGearSet,checkAndMendGear,ensureBestPickaxe,ensureBossFilterDefaults,ensureSmithyState,equipBestGearSet,findSmithyPrompt
E.getBiSProgressSummary,E.getForgeGradeMap,E.getQualityRank,E.getQuestById,E.getUpdate1Snapshot,E.grindPathAndLaw,E.hasSatisfiedBiSSlot,E.isInSmithyNow=getBiSProgressSummary,getForgeGradeMap,getQualityRank,getQuestById,getUpdate1Snapshot,grindPathAndLaw,hasSatisfiedBiSSlot,isInSmithyNow
E.isItemRelevantForSet,E.isSetAlreadyAtCap,E.loadUserSettings,E.pickForgeSnap,E.playForgeWorkSession,E.processQuest,E.refineBiSItem,E.refreshForgeSnap=isItemRelevantForSet,isSetAlreadyAtCap,loadUserSettings,pickForgeSnap,playForgeWorkSession,processQuest,refineBiSItem,refreshForgeSnap
E.runAutoMining,E.salvageRedundantGear,E.saveUserSettings,E.scoreItemForSet,E.tryUseBossSummonTickets,E.unpackRemoteOk=runAutoMining,salvageRedundantGear,saveUserSettings,scoreItemForSet,tryUseBossSummonTickets,unpackRemoteOk
