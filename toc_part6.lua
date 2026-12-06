local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local HttpService=game:GetService("HttpService")
local CAVE_GALLERY_POS,CHEST_TIER_DEFS,PILL_BY_ID,R,autoClaimSectFree,autoCombineMapFragments,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots=E.CAVE_GALLERY_POS,E.CHEST_TIER_DEFS,E.PILL_BY_ID,E.R,E.autoClaimSectFree,E.autoCombineMapFragments,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots
local autoRefineMaxedManuals,autoSaveNearestShrine,autoUpgradeMeridians,baseCombatHealth,canEntryBreakthrough,checkMerchantForManuals,claimAllRewards,classifyChest,clearFlightAttrs,collectReadyBosses=E.autoRefineMaxedManuals,E.autoSaveNearestShrine,E.autoUpgradeMeridians,E.baseCombatHealth,E.canEntryBreakthrough,E.checkMerchantForManuals,E.claimAllRewards,E.classifyChest,E.clearFlightAttrs,E.collectReadyBosses
local combatResourcesReady,ensureCaveState,ensureFlight,ensurePillBuff,equipBestManual,equipBestRoots,findQiAreaPart,finishDialogue,getBreakthroughInfoCached,getChar=E.combatResourcesReady,E.ensureCaveState,E.ensureFlight,E.ensurePillBuff,E.equipBestManual,E.equipBestRoots,E.findQiAreaPart,E.finishDialogue,E.getBreakthroughInfoCached,E.getChar
local getDangerMobs,getMobPos,getReadyMapChests,getUnlockedStations,hasAffordableManualUpgrade,hasReadyMapChest,hasReadyOpBossHunt,hasTrainingTool,isCavePos,isChestAllowed=E.getDangerMobs,E.getMobPos,E.getReadyMapChests,E.getUnlockedStations,E.hasAffordableManualUpgrade,E.hasReadyMapChest,E.hasReadyOpBossHunt,E.hasTrainingTool,E.isCavePos,E.isChestAllowed
local isChestUnavailable,isCurrentlyInTargetZone,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,isInWaterForDash,isLegitAnchor,isOpenSkyStandable,leaveStation=E.isChestUnavailable,E.isCurrentlyInTargetZone,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.isInWaterForDash,E.isLegitAnchor,E.isOpenSkyStandable,E.leaveStation
local lp,needsHeavensBlessing,pickFastestStatToFarm,rayFloor,rescueIfUnderground,resolvePath,resolveZoneStandPos,safeInvoke,safeRequestStreamAround,setCombatAirAim=E.lp,E.needsHeavensBlessing,E.pickFastestStatToFarm,E.rayFloor,E.rescueIfUnderground,E.resolvePath,E.resolveZoneStandPos,E.safeInvoke,E.safeRequestStreamAround,E.setCombatAirAim
local setFlightWKey,shouldFarmStonesForManual,state,syncAutoPausePills,toVec3,touchLoopBeat,travelTo,triggerPrompt,tryBreakthrough=E.setFlightWKey,E.shouldFarmStonesForManual,E.state,E.syncAutoPausePills,E.toVec3,E.touchLoopBeat,E.travelTo,E.triggerPrompt,E.tryBreakthrough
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
local function collectMapChests(allowDuringRecovery)state._chestReadyHint=false
if not state.autoChests or(state.bossRecovery and not allowDuringRecovery)or isInTrialOrBreakthrough()or isInCaveNow()then
return false
end local openedAny=false
for _ =1,4 do
touchLoopBeat()if not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough()then break end local item=getReadyMapChests()[1]if not item then break end
leaveStation()local gEnv=getgenv and getgenv().__TocEnv
if item.guarded then local fightFn=gEnv and gEnv.fightMobs local ch,cPos,guardEnd=item.model,item.pos,os.clock()+65
if not fightFn or not ch or not ch.Parent then
state.chestCooldowns[item.key]=os.clock()+90
item=nil
else
fightFn({targetPosition=cPos,ignoreGuardDanger=true,text="Chest Guards: "..(item.tierLabel or ch.Name),matchFn=function(m)local mr=m:FindFirstChild("HumanoidRootPart")return m:GetAttribute("WorldInheritanceGuard")~=nil and m:GetAttribute("MobInvulnerable")~=true
and mr~=nil and(mr.Position-cPos).Magnitude<=135
end,},function()return not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough()or os.clock()>=guardEnd or isChestUnavailable(ch)or((tonumber(ch:GetAttribute("GuardsLeft"))or 0)<=0 and ch:GetAttribute("Sealed")~=true)end,nil)if isChestUnavailable(ch)or(tonumber(ch:GetAttribute("GuardsLeft"))or 0)>0 or ch:GetAttribute("Sealed")==true then
state.chestCooldowns[item.key]=os.clock()+90
item=nil
end
end
end
if item then local targetModel=item.model or(item.path and resolvePath(item.path))local rKey,_,rLabel=classifyChest(targetModel,item.nameHint,item.path,item.isBuried)local isG=(targetModel~=nil and not item.isBuried)and((targetModel:GetAttribute("Guarded")==true and(tonumber(targetModel:GetAttribute("GuardsLeft"))or 0)>0)or targetModel:GetAttribute("Sealed")==true)if not isChestAllowed(rKey,isG)then
state.chestCooldowns[item.key]=os.clock()+30
item=nil
else
state.statusText="Collecting "..(rLabel or item.tierLabel or "[Chest]")..(item.isBuried and ""or(" "..(targetModel and targetModel.Name or "")))end
end
if item then local targetModel=item.model or(item.path and resolvePath(item.path))local function stopCh()if not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough()then return true end
if item.isBuried then return targetModel~=nil and not targetModel.Parent end
return targetModel~=nil and isChestUnavailable(targetModel)end
travelTo(item.pos+Vector3.new(0,3.5,-2.5),stopCh)if not targetModel and item.path then
targetModel=resolvePath(item.path)end
if targetModel then local rKey2,_,rLabel2=classifyChest(targetModel,item.nameHint,item.path,item.isBuried)local isG2=(not item.isBuried)and((targetModel:GetAttribute("Guarded")==true and(tonumber(targetModel:GetAttribute("GuardsLeft"))or 0)>0)or targetModel:GetAttribute("Sealed")==true)if not isChestAllowed(rKey2,isG2)then
state.chestCooldowns[item.key]=os.clock()+30
targetModel=nil
item=nil
else
state.statusText="Collecting "..(rLabel2 or item.tierLabel or "[Chest]")..(item.isBuried and ""or(" "..targetModel.Name))end
end
if item and item.isBuried and lp:GetAttribute("Skill_QiSense_Active")~=true then
pcall(function()R.RequestSkill:FireServer("QiSense","Toggle")end)task.wait(0.12)end local pp,wtP=item and item.prompt,os.clock()while item and(not pp or not pp.Parent or(item.isBuried and not pp.Enabled))and os.clock()-wtP<2.0 and not stopCh()do
if targetModel then pp=targetModel:FindFirstChildWhichIsA("ProximityPrompt",true)end
task.wait(0.1)end local gotIt=false
if item and pp and pp.Parent and pp.Enabled and not stopCh()then
for _ =1,2 do
triggerPrompt(pp,Vector3.new(0,2.5,-2.8),true)task.wait(0.35)if item.isBuried then
if not targetModel or not targetModel.Parent then gotIt=true;break end
elseif not targetModel or not targetModel.Parent or targetModel:GetAttribute("OpenedAt")~=nil or not pp.Parent or not pp.Enabled then
gotIt=true;break
end
end
end
if gotIt then openedAny=true;task.wait(0.25)else state.chestCooldowns[item.key]=os.clock()+120 end
end
end
state.lastChestCheck=os.clock()return openedAny
end
local trainWithTool,maybeSaveTrainShrine,periodicTrainMaint
local function trainAtStation(statType,filterSet,markerPath,stopCond,targetPos,preferBest)local statCap=statType=="qi"and "Qi"or "Physique"autoOptimizeBloodline(statCap)task.spawn(function()pcall(autoEquipBestTitle,statCap)pcall(equipBestRoots,statCap)pcall(equipBestManual,statCap)end)local function readCurProgress()local curRealm=lp.Stats and lp.Stats:FindFirstChild(statCap.."Realm")and lp.Stats[statCap.."Realm"].Value or 0
 local curStage=lp:GetAttribute(statCap.."Stage")or 1
return curRealm,curStage
end local expectedTool=(statCap=="Qi")and "Qi Gathering"or "Body Tempering"if readCurProgress()>=1 and os.clock()-(state.lastCharSpawnAt or 0)<3.5 and not hasTrainingTool(expectedTool)then local wtT=os.clock()while state.running and os.clock()-wtT<1.2 and not hasTrainingTool(expectedTool)do
task.wait(0.05)end
end local grottoHint=type(markerPath)=="string"and markerPath:find("NineBendsGrotto",1,true)~=nil
if isInCaveNow()and not grottoHint then local curR=readCurProgress()local wantExit=(targetPos~=nil and not isCavePos(targetPos))or(statCap=="Physique"and(not filterSet or filterSet.GrottoPillar~=true)and curR>=4)if wantExit then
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
if chosen.isZone then
if chosen.pos and not isCavePos(chosen.pos)then
armStationRush(chosen.pos)else
state.rushMountUntil=nil
end local gEnvZ=getgenv and getgenv().__TocEnv local trainToolFn=(gEnvZ and gEnvZ.trainWithTool)or trainWithTool local okZone=trainToolFn(chosen.toolName,chosen.pos,stopCond,chosen,usedFallback and nil or filterSet,preferBest or usedFallback or(filterSet==nil))if okZone then
return true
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
end local startRealm,startStage=readCurProgress()local mountedAt=os.clock()local lastCheck=os.clock()local lastUnlockCheck=os.clock()local lastUpdCheck=os.clock()local lastDangerT=0 local didEntryPill=false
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
break
end local nowT=os.clock()if nowT-lastDangerT>=0.45 or lp:GetAttribute("DangerKind")=="Mob"or(state.dangerAlert and nowT<state.dangerAlert.untilAt)then
lastDangerT=nowT local gEv=getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded
if gEv and gEv(nil,{training=true})then
cleanupStationLoop()return false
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
if nowUnlocked then break end
end
if os.clock()-lastCheck>4 then
lastCheck=os.clock()ensurePillBuff(statCap)end
if os.clock()-lastUpdCheck>18 then
lastUpdCheck=os.clock()local gEnvM=getgenv and getgenv().__TocEnv local maintFn=(gEnvM and gEnvM.periodicTrainMaint)or periodicTrainMaint
if maintFn(statCap,chosen.mult)then
break
end
end
task.wait(0.04)end
cleanupStationLoop()leaveStation()return true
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
periodicTrainMaint=function(statCap,mult)claimAllRewards()autoUpgradeMeridians()autoEquipBestTitle(statCap)autoOptimizeBloodline(statCap)equipBestRoots(statCap)equipBestManual(statCap)pcall(autoClaimSectFree)pcall(autoCombineMapFragments)pcall(autoRefineMaxedManuals)if needsHeavensBlessing(statCap)then
return true
end
return hasAffordableManualUpgrade()or hasReadyOpBossHunt((mult or 1)>=1000)or shouldFarmStonesForManual()or hasReadyMapChest(false,false,mult)end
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
end
if not travelTo(landPos+Vector3.new(0,3.5,0),stopCond)then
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
ensureFlight(false)end local char,hum=getChar()if not char or not hum then return false end local tool=lp.Backpack:FindFirstChild(toolName)or char:FindFirstChild(toolName)if not tool then return false end
autoEquipBestTitle(statCap)autoOptimizeBloodline(statCap)equipBestRoots(statCap)equipBestManual(statCap)hum:EquipTool(tool)if zoneInfo and zoneInfo.mult then
state.statusText=string.format("Training %s @ %s (x%s)",statCap,tostring(zoneInfo.areaName or zoneInfo.stationType),tostring(zoneInfo.mult))elseif zoneInfo and zoneInfo.areaName then
state.statusText="Training "..statCap.." @ "..tostring(zoneInfo.areaName)else
state.statusText="Tool training: "..toolName
end local function finishTool()state.isToolTraining=false
state.toolTrainingStat=nil
if state.autoPausePills then
syncAutoPausePills(true)end local _,hEnd=getChar()if hEnd then pcall(function()hEnd:UnequipTools()end)end local tEx=os.clock()while lp:GetAttribute("TrainingState")=="Exiting"and os.clock()-tEx<0.8 do
task.wait(0.05)end
end local mountedAt=os.clock()local lastPillT,lastUnlockT,lastUpdT,lastDangerT,zoneInactiveSince,zoneRetryCount=os.clock(),os.clock(),os.clock(),0,0,0
if state.running and state.autoQuest and not isInTrialOrBreakthrough()and not stopCond()then
state.isToolTraining=true
state.toolTrainingStat=statCap
state.lastPillCheck=0
ensurePillBuff(statCap)end
while state.running and state.autoQuest and not isInTrialOrBreakthrough()and not stopCond()do
touchLoopBeat()local c2,h2,r2=getChar()if not c2 or not h2 or h2.Health<=0 then break end local nowT=os.clock()if nowT-lastDangerT>=0.45 or lp:GetAttribute("DangerKind")=="Mob"or(state.dangerAlert and nowT<state.dangerAlert.untilAt)then
lastDangerT=nowT local gEv=getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded
if gEv and gEv(nil,{training=true})then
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
if isZoneTarget and zoneInfo.mult and zoneInfo.mult>=100 and r2 and not isFlyingNow()and not outOfBounds then local areaAttr=(statCap=="Qi")and "CurrentQiAreaMultiplier"or "CurrentPhysiqueAreaMultiplier"local activeAreaMult=tonumber(lp:GetAttribute(areaAttr))or 1
if activeAreaMult<zoneInfo.mult and(lp:GetAttribute("TrainingState")=="Training"or lp:GetAttribute("TrainingState")=="Entering")then
if zoneInactiveSince==0 then
zoneInactiveSince=nowT
elseif nowT-zoneInactiveSince>=2.2 then
zoneInactiveSince=nowT
zoneRetryCount=zoneRetryCount+1
if zoneRetryCount>3 then
finishTool()return false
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
break
end
end
if nowT-lastPillT>4 then
lastPillT=nowT
ensurePillBuff(statCap)end
if nowT-lastUpdT>18 then
lastUpdT=nowT
if periodicTrainMaint(statCap,zoneInfo and zoneInfo.mult or 1)then
break
end
end
task.wait(0.12)end
finishTool()return true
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
local function isSkillBusyAttr()return lp:GetAttribute("IsFlightBoosting")==true
or lp:GetAttribute("IsCallingThunder")==true
or lp:GetAttribute("IsChargingQiBlast")==true
or lp:GetAttribute("IsDharmaCharging")==true
or lp:GetAttribute("IsGoldenBell")==true
or lp:GetAttribute("IsSoulReaping")==true
end
local function fireSkillRemote(...)local args=table.pack(...)return pcall(function()R.RequestSkill:FireServer(table.unpack(args,1,args.n))end)end
local function isCharSkillReady(hm,hrp)return hm and hrp and hrp.Parent and hm.Health>0
and hm:GetState()~=Enum.HumanoidStateType.Dead
and lp:GetAttribute("RespawnCovered")~=true
and(os.clock()-(state.lastCharSpawnAt or 0)>=0.75)end
local function castSkillImpl(skillId,aimPos,isAsync,targetInst)if isSkillBusyAttr()then
return false
end
if isAsync and(lp:GetAttribute("IsAbsoluteZeroDomainGrowing")==true or lp:GetAttribute("IsSoulflameDomainGrowing")==true
or state.combatBlocking or lp:GetAttribute("IsBlocking")==true)then
return false
end local meta=isAsync and refreshSkillMeta(false)or refreshSkillMeta(state.skillMeta==nil)local info=meta and meta.byId and meta.byId[skillId]if not info or not info.owned or info.replaced==true then return false end local baseCd=tonumber(info.cooldown)or 0
 local lastUse=state.lastSkillUse[skillId]if baseCd>0 and lastUse and(os.clock()-lastUse)<baseCd then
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
if skillId=="QiBlast"then
fireSkillRemote("QiBlast","PrepareCast",payload)local function releaseBlast()if isAsync and not state.running then return end
state.lastSkillUse["QiBlast"]=os.clock()local _,_,rNow=getChar()local pNow=(isAsync and rNow)and{aimOrigin=rNow.Position,aimDirection=(tPos-rNow.Position).Magnitude>0.1 and(tPos-rNow.Position).Unit or dir,targetPosition=tPos,targetInstance=targetInst}or payload
fireSkillRemote("QiBlast","QuickRelease",pNow)end
if isAsync then task.delay(0.08,releaseBlast)else task.wait(0.08);releaseBlast()end
elseif skillId=="HeavenlyThunder"then
fireSkillRemote("HeavenlyThunder","Cast",payload)elseif info.skillType=="Toggle"then
fireSkillRemote(skillId,info.category=="Form"and "ToggleForm"or "Toggle")elseif info.skillType=="Channel"then
fireSkillRemote(skillId,"Start")local dur=isAsync and 0.35 or 0.25
if isAsync then
task.delay(dur,function()fireSkillRemote(skillId,"Stop")end)else
task.wait(dur)fireSkillRemote(skillId,"Stop")end
else
fireSkillRemote(skillId,"Cast",payload)end
state.lastSkillUse[skillId]=os.clock()return true
end
local function castSkillFast(skillId,aimPos,targetInst)return castSkillImpl(skillId,aimPos,true,targetInst)end
local function castSkill(skillId,aimPos,targetInst)return castSkillImpl(skillId,aimPos,false,targetInst)end
if getgenv and getgenv().__TocEnv then
getgenv().__TocEnv.castSkill=castSkill
end
local function ensureCombatBuffs(inCombat,targetHum,force)local _,hm,hrp=getChar()if not hrp or not hm or hm.Health<=0 or isInTrialOrBreakthrough()then
return
end local flying=isFlyingNow()local groundedOk=(not flying)and(not hrp.Anchored)and(not isLegitAnchor())local myHp=hm.MaxHealth local nearSuper=false
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-hrp.Position).Magnitude<=235 then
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
 local maxQiEnObj=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("MaxQiEnergy")local hasQiEn=not qiEnObj or not maxQiEnObj or maxQiEnObj.Value<=0 or qiEnObj.Value>=maxQiEnObj.Value*0.15
if owned.QiStrengthening and hasQiEn and lp:GetAttribute("Skill_QiStrengthening_Active")~=true and not isSkillBusyAttr()then
fireSkillRemote("QiStrengthening","ToggleForm")end
if inCombat and owned.FloatingSword and lp:GetAttribute("Skill_FloatingSword_Active")~=true
and os.clock()-(state.lastSkillUse["FloatingSword"]or 0)>1.5 then
castSkillFast("FloatingSword",hrp.Position)end
if not groundedOk then return end
if inCombat and owned.DharmaAvatar and lp:GetAttribute("Skill_DharmaAvatar_Active")~=true
and not isSkillBusyAttr()and os.clock()-(state.lastSkillUse["DharmaAvatar"]or 0)>31 then
state.lastSkillUse["DharmaAvatar"]=os.clock()task.spawn(function()fireSkillRemote("DharmaAvatar","Start")task.wait(0.55)fireSkillRemote("DharmaAvatar","Stop")end)end local spBusy=lp:GetAttribute("Skill_SpiritualPressure_Active")==true
or(os.clock()-(state.lastSkillUse["SpiritualPressure"]or 0)<9.5)local targetRatio=(targetHum and targetHum.MaxHealth or 0)/math.max(1,myHp)local allowDomain=inCombat and not nearSuper and not spBusy and isCharSkillReady(hm,hrp)and(not targetHum or targetRatio>=0.35)if allowDomain and owned.SoulflameDomain and lp:GetAttribute("Skill_SoulflameDomain_Active")~=true then
state.lastDomainToggleAt=os.clock()fireSkillRemote("SoulflameDomain","Toggle")end
if allowDomain and owned.AbsoluteZeroDomain and lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")~=true then
state.lastDomainToggleAt=os.clock()fireSkillRemote("AbsoluteZeroDomain","Toggle")end
end
local function setCombatBlock(want)if want then
if state.combatBlocking then return end
if lp:GetAttribute("GuardBroken")==true or lp:GetAttribute("ParryStaggered")==true
or os.clock()<(state.guardBrokenUntil or 0)then return end local stF=lp:FindFirstChild("Stats")
 local cSt=stF and stF:FindFirstChild("CurrentStamina")and tonumber(stF.CurrentStamina.Value)or 100 local mSt=stF and stF:FindFirstChild("MaxStamina")and math.max(1,tonumber(stF.MaxStamina.Value)or 100)or 100
if(cSt/mSt)<0.25 then return end
state.combatBlocking=true
pcall(function()R.RequestSkill:FireServer("Block","Start")end)elseif state.combatBlocking or lp:GetAttribute("IsBlocking")==true then
state.combatBlocking=false
pcall(function()R.RequestSkill:FireServer("Block","Stop")end)end
end
local function stepCombatMeleeAndSkills(now,mHrp,bossBlocking,bossStaggered,combatSkills,st,bossFight)if bossBlocking and now-st.lastLauncher>=4.2 then
st.lastLauncher=now
state.swingId+=1
R.BasicCombatAttack:FireServer("Launcher",state.swingId)elseif bossFight and st.wantHeavy and not bossBlocking and now-(st.lastHeavy or 0)>=2.2 and now-st.lastAttack>=0.32 then
st.wantHeavy=false
st.lastHeavy=now
st.lastAttack=now
state.swingId+=1
R.BasicCombatAttack:FireServer("Heavy",state.swingId)elseif now-st.lastAttack>=0.51 then
st.lastAttack=now
state.comboIdx=(state.comboIdx%4)+1
state.swingId+=1
R.BasicCombatAttack:FireServer(state.comboIdx,state.swingId)if bossFight and state.comboIdx==4 then
st.wantHeavy=true
end
end local skillInterval=bossStaggered and 0.25 or 0.55
if now-st.lastSkill>=skillInterval then
st.lastSkill=now
for _,sk in ipairs(combatSkills)do local isProj=(sk.id=="QiBlast"or sk.id=="QiBallBarrage"or sk.id=="AzureSword")local skipSoulReap=(sk.id=="SoulReap")and bossFight
if not skipSoulReap and(not bossBlocking or not isProj)and now-(state.lastSkillUse[sk.id]or 0)>sk.cd then local tInst=nil
if sk.id=="SoulReap"then local standIn=mHrp.Parent and mHrp.Parent:FindFirstChild("ServerStandIn")tInst=(standIn and standIn:IsA("ObjectValue")and standIn.Value and standIn.Value.Parent and standIn.Value)or mHrp
end
if castSkillFast(sk.id,mHrp.Position,tInst)then break end
end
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
local function stopCombatBuffs()state.activeFightMob=nil
setCombatAirAim(nil)clearFlightAttrs()setCombatBlock(false)if lp:GetAttribute("Skill_SoulflameDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)pcall(function()R.RequestSkill:FireServer("SoulflameDomain","Toggle")end)end
if lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)pcall(function()R.RequestSkill:FireServer("AbsoluteZeroDomain","Toggle")end)end
if lp:GetAttribute("Skill_FloatingSword_Active")==true then local _,_,hrpStop=getChar()local posStop=hrpStop and hrpStop.Position or Vector3.zero local dirStop=hrpStop and hrpStop.CFrame.LookVector or Vector3.new(0,0,-1)pcall(function()R.RequestSkill:FireServer("FloatingSword","Cast",{aimOrigin=posStop,aimDirection=dirStop,targetPosition=posStop+dirStop*10,targetInstance=nil,})end)end
end
local SAFEZONE_SHRINE_POS=Vector3.new(1269,96,-16)
local function evadeLethalBossIfNeeded(curMob,opts)if not state.running or state.evadingDanger or isInTrialOrBreakthrough()then return false end local _,hm,hrp=getChar()if not hrp or not hm or hm.Health<=0 then return false end local now=os.clock()
 local travelChk=opts and opts.travelCheck local trainingChk=opts and opts.training local checkPos=(opts and opts.dest)or hrp.Position local gEnv=getgenv and getgenv().__TocEnv local p=hrp.Position local inSect=gEnv and gEnv.isInsideSectHall and gEnv.isInsideSectHall(p)local inSectZone=inSect or(p.X>=960 and p.X<=1040 and p.Z>=-142 and p.Z<=-60 and p.Y>=72 and p.Y<=120)local dangers=getDangerMobs(curMob)
 local dangerNow=lp:GetAttribute("DangerKind")=="Mob"local hpDrop=hm.Health<hm.MaxHealth*0.90
if trainingChk and lp:GetAttribute("CurrentTrainingStation")~=nil and not(hm.Health<hm.MaxHealth*0.95)then
return false
end
if travelChk and state.rushMountUntil and now<state.rushMountUntil and not hpDrop then
return false
end local threat,threatDist=nil,math.huge
for _,dg in ipairs(dangers)do local dHere=(dg.pos-p).Magnitude local dRef=(dg.pos-checkPos).Magnitude local alerted=state.dangerAlert and now<state.dangerAlert.untilAt
and(state.dangerAlert.mob==dg.mob or state.dangerAlert.mob==nil)local isSup=dg.rank=="SuperBoss"and dg.ratio>=5.0 local hot=alerted or dg.inCombat or(dangerNow and(isSup or dHere<=145))or(hpDrop and isSup and dHere<=215)local maxTrig=hot and(isSup and 220 or 135)or((trainingChk or travelChk)and(isSup and 92 or 65)or(isSup and 125 or 85))
if not((inSectZone or(travelChk and isFlyingNow()))and not hot)and(dHere<=maxTrig or(not travelChk and dRef<=maxTrig*0.9))and dHere<threatDist then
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
local function findMatchingMob(mobSet,wantCave,matchFn,ignoreGuardDanger)local char,myHum,hrp=getChar()if not hrp then return nil end local am=workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")if not am then return nil end local dangers=getDangerMobs(nil)
 local myMaxHp=myHum and myHum.MaxHealth or 100000 local best,bestScore=nil,math.huge
for _,m in ipairs(am:GetChildren())do local mobId=m:GetAttribute("MobId")if(matchFn and matchFn(m)or mobSet[mobId])then local hum=m:FindFirstChildOfClass("Humanoid")local mPos=getMobPos(m)if hum and hum.Health>0 and mPos and(wantCave==nil or isCavePos(mPos)==wantCave)then local d=(mPos-hrp.Position).Magnitude local ratio=hum.MaxHealth/math.max(1,myMaxHp)local rank=tostring(m:GetAttribute("MobRank")or "")local dangerPenalty=0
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
if dg.mob~=m and not(ignoreGuardDanger and dg.mob:GetAttribute("WorldInheritanceGuard")~=nil)then local md=(mPos-dg.pos).Magnitude
if md<dg.avoidRad then
dangerPenalty=dg.rank=="SuperBoss"and 250000 or 40000
break
end
end
end
end local score=d+dangerPenalty
if score<bestScore then
bestScore=score
best=m
end
end
end
end
return best
end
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
local function huntOpBossDrops(allowCave)local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs
if not fightFn then return false end local am=workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")if not am then return false end local readyList=collectReadyBosses(allowCave)if #readyList==0 then return false end local anyKilled=false
 local lockCave=nil local kills=0
for _,item in ipairs(readyList)do
touchLoopBeat()local def=item.def
if(lockCave==nil or lockCave==def.cave)and kills<3 then local mSet={[def.mob]=true}for _,v in ipairs(def.variants or{})do mSet[v] =true end local tracked={}for _,m in ipairs(am:GetChildren())do
if mSet[m:GetAttribute("MobId")]then local mh=m:FindFirstChildOfClass("Humanoid")if mh and mh.Health>0 then tracked[m]=mh end
end
end
if next(tracked)then
if def.cave then state.lastCaveBossHunt=os.clock()end
lockCave=def.cave local candPos=getMobPos(item.mob)local targetPos=candPos or(def.cave and def.fallbackPos or nil)local killed=false
fightFn({mob=def.mob,variants=def.variants,targetPosition=targetPos,text="Boss Drop Hunt: "..def.mob,},function()if not state.running or not state.autoQuest or not state.autoBossHunt then return true end
for tm,tmh in pairs(tracked)do
if not tm.Parent or tmh.Health<=0 then
killed=true
return true
end
end
return false
end,nil)state.bossHuntCooldowns[item.cid]=os.clock()+(def.cd or 90)if killed then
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
local SETTINGS_BOOL_KEYS={"autoQuest","autoPills","autoPausePills","autoBreakthrough","autoManuals","autoUpgrade","autoSaveShrine","autoRespawnReturn","autoFastTravel","autoFlight","autoScanAvoid","autoJumpTravel","autoNoclip","autoBossHunt","autoChests","autoBlockParry","autoCaveFlight","pillFallbackAuto","chestCollectAll","chestIncludeGuarded","autoBlessing","autoSectFree","autoCombineMaps","autoRefineManuals","skipLowChestsAtEndgame",}
local function getSettingsFilePath()if isfolder and pcall(function()return isfolder("dex-explorer/bridge-files")end)and isfolder("dex-explorer/bridge-files")then
return "dex-explorer/bridge-files/toc_settings.json"end
if isfile and pcall(function()return isfile("dex-explorer/bridge-files/toc_auto_quest.lua")end)and isfile("dex-explorer/bridge-files/toc_auto_quest.lua")then
return "dex-explorer/bridge-files/toc_settings.json"end
return "toc_settings.json"end
local function saveUserSettings()if not writefile then return end
state.autoNoclip=(state.noclipMode=="Always")local payload={noclipMode=state.noclipMode,qiPillChoice=state.qiPillChoice,bodyPillChoice=state.bodyPillChoice,endgameStatMode=state.endgameStatMode,endgameQiStation=state.endgameQiStation,endgameBodyStation=state.endgameBodyStation,chestFilter=state.chestFilter,}for _,k in ipairs(SETTINGS_BOOL_KEYS)do
payload[k]=state[k]==true
end local okE,encoded=pcall(function()return HttpService:JSONEncode(payload)end)if okE and encoded then
pcall(writefile,getSettingsFilePath(),encoded)end
end
local function loadUserSettings()if not(isfile and readfile)then return end local path=getSettingsFilePath()if not pcall(isfile,path)or not isfile(path)then return end local okR,raw=pcall(readfile,path)if not okR or type(raw)~="string"or #raw<2 then return end local okD,dec=pcall(function()return HttpService:JSONDecode(raw)end)if not okD or type(dec)~="table"then return end
for _,k in ipairs(SETTINGS_BOOL_KEYS)do
if type(dec[k])=="boolean"then
if k~="autoQuest"or getgenv().__TocStartPaused~=true then
state[k]=dec[k]end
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
end
local function isMobAirborne(mHrp,gEx,mob)if mob and(mob:GetAttribute("MobCombatStyle")=="Dragon"or mob:GetAttribute("MobId")=="AzureDragon")then
return true,nil
end
if not mHrp or not mHrp.Parent then return false,nil end local fl=rayFloor(mHrp.Position+Vector3.new(0,6,0),-52,gEx)
 local flY=fl and fl.Position.Y or nil
return(flY==nil)or(mHrp.Position.Y-flY>10.5),flY
end
local function stepCombatAirSteer(hrp,hm,pos,meleeDist,gEx)if not hrp or not hm or not isFlyingNow()then return false end local delta=pos-hrp.Position
 local dist3D=delta.Magnitude local flatDist=Vector2.new(delta.X,delta.Z).Magnitude local predDy=pos.Y-(hrp.Position.Y+hrp.AssemblyLinearVelocity.Y*0.12)local isBoosting=lp:GetAttribute("IsFlightBoosting")==true local wantBoost=lp:GetAttribute("DangerNoBoost")~=true and(dist3D>36 or(isBoosting and dist3D>24))lp:SetAttribute("FlightBoostHeld",wantBoost and true or nil)if predDy>3.4 then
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
E.BOSS_MAX_HP_RATIO,E.castSkill,E.castSkillFast,E.collectMapChests,E.ensureCombatBuffs,E.evadeLethalBossIfNeeded,E.findMatchingMob,E.gatherHerbs=BOSS_MAX_HP_RATIO,castSkill,castSkillFast,collectMapChests,ensureCombatBuffs,evadeLethalBossIfNeeded,findMatchingMob,gatherHerbs
E.huntOpBossDrops,E.isMobAirborne,E.loadUserSettings,E.maybeSaveTrainShrine,E.periodicTrainMaint,E.queueBossRecovery,E.recoverForBoss,E.resolveMobFallback=huntOpBossDrops,isMobAirborne,loadUserSettings,maybeSaveTrainShrine,periodicTrainMaint,queueBossRecovery,recoverForBoss,resolveMobFallback
E.saveUserSettings,E.setCombatBlock,E.stepCombatAirSteer,E.stepCombatMeleeAndSkills,E.stopCombatBuffs,E.talkToNpc,E.trainAtStation,E.trainWithTool=saveUserSettings,setCombatBlock,stepCombatAirSteer,stepCombatMeleeAndSkills,stopCombatBuffs,talkToNpc,trainAtStation,trainWithTool
