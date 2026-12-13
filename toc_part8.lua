local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local R,Remotes,autoClaimSectFree,autoCombineMapFragments,autoEquipBestRelics,autoEquipBestTitle,autoOptimizeBloodline,autoRefineMaxedManuals,autoSaveNearestShrine,autoUpgradeMeridians=E.R,E.Remotes,E.autoClaimSectFree,E.autoCombineMapFragments,E.autoEquipBestRelics,E.autoEquipBestTitle,E.autoOptimizeBloodline,E.autoRefineMaxedManuals,E.autoSaveNearestShrine,E.autoUpgradeMeridians
local claimAllRewards,classifyChest,ensureCaveState,ensureFlight,ensurePillBuff,equipBestManual,equipBestRoots,findChestModelNear,findQiAreaPart,finishDialogue=E.claimAllRewards,E.classifyChest,E.ensureCaveState,E.ensureFlight,E.ensurePillBuff,E.equipBestManual,E.equipBestRoots,E.findChestModelNear,E.findQiAreaPart,E.finishDialogue
local getChar,getDangerMobs,getMobPos,getReadyMapChests,getUnlockedStations,hasAffordableManualUpgrade,hasReadyMapChest,hasReadyOpBossHunt,hasTrainingTool,isCavePos=E.getChar,E.getDangerMobs,E.getMobPos,E.getReadyMapChests,E.getUnlockedStations,E.hasAffordableManualUpgrade,E.hasReadyMapChest,E.hasReadyOpBossHunt,E.hasTrainingTool,E.isCavePos
local isChestAllowed,isChestUnavailable,isCurrentlyInTargetZone,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,isLegitAnchor,isOpenSkyStandable,isYellowSpringsPos=E.isChestAllowed,E.isChestUnavailable,E.isCurrentlyInTargetZone,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.isLegitAnchor,E.isOpenSkyStandable,E.isYellowSpringsPos
local leaveStation,lp,needsHeavensBlessing,rayFloor,rescueIfUnderground,resolvePath,resolveZoneStandPos,safeInvoke,safeRequestStreamAround,shouldFarmStonesForManual=E.leaveStation,E.lp,E.needsHeavensBlessing,E.rayFloor,E.rescueIfUnderground,E.resolvePath,E.resolveZoneStandPos,E.safeInvoke,E.safeRequestStreamAround,E.shouldFarmStonesForManual
local state,syncAutoPausePills,touchLoopBeat,travelTo,triggerPrompt=E.state,E.syncAutoPausePills,E.touchLoopBeat,E.travelTo,E.triggerPrompt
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
local function collectMapChests(allowDuringRecovery,allowCaveExit)state._chestReadyHint=false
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
if not item then break end
leaveStation()if curInCave and not item.inCave then
state.lastCaveChestExit=os.clock()local gEnvC=getgenv and getgenv().__TocEnv
if gEnvC and gEnvC.ensureCaveState then
if not gEnvC.ensureCaveState(false,function()return not state.running or not state.autoQuest or not state.autoChests end)then
break
end
end
end local gEnv=getgenv and getgenv().__TocEnv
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
if item then local targetModel=item.model or findChestModelNear(item.pos,item.path)local rKey,_,rLabel=classifyChest(targetModel,item.nameHint,item.path,item.isBuried)local isG=(targetModel~=nil and not item.isBuried)and((targetModel:GetAttribute("Guarded")==true and(tonumber(targetModel:GetAttribute("GuardsLeft"))or 0)>0)or targetModel:GetAttribute("Sealed")==true)if not isChestAllowed(rKey,isG)then
state.chestCooldowns[item.key]=os.clock()+30
item=nil
else
state.statusText="Collecting "..(rLabel or item.tierLabel or "[Chest]")..(item.isBuried and ""or(" "..(targetModel and targetModel.Name or "")))end
end
if item then local targetModel=item.model or findChestModelNear(item.pos,item.path)local abortedGone=false local function stopCh()if not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough()then return true end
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
end
travelTo(item.pos+Vector3.new(0,3.5,-2.5),stopCh)if abortedGone then
continue
end
if not targetModel and item.pos then
targetModel=findChestModelNear(item.pos,item.path)end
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
if gotIt then
openedAny=true
task.wait(0.20)elseif not abortedGone then
state.chestCooldowns[item.key]=os.clock()+90
end
end
end
state.lastChestCheck=os.clock()state._chestSpawnDirty=false
return openedAny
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
end local startRealm,startStage=readCurProgress()local mountedAt=os.clock()local lastCheck=os.clock()local lastUnlockCheck=os.clock()local lastUpdCheck=os.clock()local lastUrgentBossChk=mountedAt local lastUrgentChestChk=mountedAt local lastDangerT=0 local didEntryPill=false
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
if nowT-mountedAt>=0.8 then
if state.autoFallenRift and nowT-lastUrgentBossChk>=1.2 then local gEnvR=getgenv and getgenv().__TocEnv
if gEnvR and gEnvR.isFallenRiftOpenNow and gEnvR.isFallenRiftOpenNow()then
break
end
end
if state.autoBossHunt and(state._bossSpawnDirty or nowT-lastUrgentBossChk>=1.2)then
state._bossSpawnDirty=false
lastUrgentBossChk=nowT
if hasReadyOpBossHunt(true)then break end
end
if state.autoChests and(state._chestSpawnDirty or nowT-lastUrgentChestChk>=1.5)then
state._chestSpawnDirty=false
lastUrgentChestChk=nowT
if hasReadyMapChest(true,false,chosen.mult,true)then break end
end
end
if os.clock()-lastUpdCheck>18 then
lastUpdCheck=os.clock()local gEnvM=getgenv and getgenv().__TocEnv local maintFn=(gEnvM and gEnvM.periodicTrainMaint)or periodicTrainMaint
if maintFn(statCap,chosen.mult)then
break
end
end
if state.autoMendWeapon and state._wearUrgent~=nil then break end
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
ensureFlight(false)end local char,hum=getChar()if not char or not hum then return false end local tool=lp.Backpack:FindFirstChild(toolName)or char:FindFirstChild(toolName)if not tool then
 local wtTool=os.clock()while state.running and state.autoQuest and not stopCond()and os.clock()-wtTool<1.8 do
task.wait(0.1)char,hum=getChar()if not char or not hum then return false end
tool=lp.Backpack:FindFirstChild(toolName)or char:FindFirstChild(toolName)if tool then break end
end
end
if not tool then return false end
autoEquipBestTitle(statCap)autoOptimizeBloodline(statCap)equipBestRoots(statCap)equipBestManual(statCap)pcall(autoEquipBestRelics,statCap,false)do local gEnvG=getgenv and getgenv().__TocEnv
if gEnvG and gEnvG.equipBestGearSet then
task.spawn(pcall,gEnvG.equipBestGearSet,statCap=="Physique"and "Body"or "Qi",false)end
end
hum:EquipTool(tool)if zoneInfo and zoneInfo.mult then
state.statusText=string.format("Training %s @ %s (x%s)",statCap,tostring(zoneInfo.areaName or zoneInfo.stationType),tostring(zoneInfo.mult))elseif zoneInfo and zoneInfo.areaName then
state.statusText="Training "..statCap.." @ "..tostring(zoneInfo.areaName)else
state.statusText="Tool training: "..toolName
end local function finishTool()state.isToolTraining=false
state.toolTrainingStat=nil
if state.autoPausePills then
syncAutoPausePills(true)end local _,hEnd=getChar()if hEnd then pcall(function()hEnd:UnequipTools()end)end local tEx=os.clock()while lp:GetAttribute("TrainingState")=="Exiting"and os.clock()-tEx<0.8 do
task.wait(0.05)end
end local mountedAt=os.clock()local lastPillT,lastUnlockT,lastUpdT,lastDangerT,zoneInactiveSince,zoneRetryCount=os.clock(),os.clock(),os.clock(),0,0,0 local lastUrgentBossChk,lastUrgentChestChk=mountedAt,mountedAt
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
if nowT-mountedAt>=0.8 then
if state.autoFallenRift and nowT-lastUrgentBossChk>=1.2 then local gEnvR=getgenv and getgenv().__TocEnv
if gEnvR and gEnvR.isFallenRiftOpenNow and gEnvR.isFallenRiftOpenNow()then
break
end
end
if state.autoBossHunt and(state._bossSpawnDirty or nowT-lastUrgentBossChk>=1.2)then
state._bossSpawnDirty=false
lastUrgentBossChk=nowT
if hasReadyOpBossHunt(true)then break end
end
if state.autoChests and(state._chestSpawnDirty or nowT-lastUrgentChestChk>=1.5)then
state._chestSpawnDirty=false
lastUrgentChestChk=nowT
if hasReadyMapChest(true,false,zoneInfo and zoneInfo.mult or 1,true)then break end
end
end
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
local function isSkillBusyAttr()return lp:GetAttribute("HitStunned")==true
or lp:GetAttribute("IsFlightBoosting")==true
or lp:GetAttribute("IsCallingThunder")==true
or lp:GetAttribute("IsChargingQiBlast")==true
or lp:GetAttribute("IsDharmaCharging")==true
or lp:GetAttribute("IsGoldenBell")==true
or lp:GetAttribute("IsSoulReaping")==true
or lp:GetAttribute("Skill_QiankunSack_Active")==true
or os.clock()<(state._channelBusyUntil or 0)end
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
fireSkillRemote(skillId,info.category=="Form"and "ToggleForm"or "Toggle")elseif info.skillType=="Channel"or skillId=="QiankunSack"or(info.input and info.input.action=="Hold")then local dur=(skillId=="QiankunSack")and 0.65 or(isAsync and 0.35 or 0.25)state._channelBusyUntil=os.clock()+dur+0.18
fireSkillRemote(skillId,"Start",payload)if isAsync then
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
pcall(function()R.RequestSkill:FireServer("FloatingSword","Cast",{aimOrigin=posF,aimDirection=dirF,targetPosition=posF+dirF*10,targetInstance=nil,})end)state.lastSkillUse["FloatingSword"]=nowF-1.2
end
end
return true
end
return false
end
local function ensureCombatBuffs(inCombat,targetHum,force,pathFocus,bossFight,preferOrigSword)local _,hm,hrp=getChar()if not hrp or not hm or hm.Health<=0 or isInTrialOrBreakthrough()then
return
end local flying=isFlyingNow()local groundedOk=(not flying)and(not hrp.Anchored)and(not isLegitAnchor())local myHp=hm.MaxHealth local isPathGrind=(pathFocus~=nil)local swordFocus=(pathFocus=="Sword")local targetRatio=(targetHum and targetHum.MaxHealth or 0)/math.max(1,myHp)local throttleDmg=isPathGrind and(not targetHum or targetRatio<0.05)if isPathGrind and not swordFocus and lp:GetAttribute("Skill_FloatingSword_Active")==true then
 local posStop=hrp.Position local dirStop=hrp.CFrame.LookVector
pcall(function()R.RequestSkill:FireServer("FloatingSword","Cast",{aimOrigin=posStop,aimDirection=dirStop,targetPosition=posStop+dirStop*10,targetInstance=nil,})end)end
if throttleDmg then
if lp:GetAttribute("Skill_QiStrengthening_Active")==true and not isSkillBusyAttr()then
fireSkillRemote("QiStrengthening","ToggleForm")end
if lp:GetAttribute("Skill_SoulflameDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("SoulflameDomain","Toggle")end
if lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("AbsoluteZeroDomain","Toggle")end
if swordFocus and inCombat then local metaS=refreshSkillMeta(false)if metaS and metaS.owned and metaS.owned.FloatingSword and lp:GetAttribute("Skill_FloatingSword_Active")~=true
and os.clock()-(state.lastSkillUse["FloatingSword"]or 0)>1.5 then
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
 local maxQiEnObj=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("MaxQiEnergy")local hasQiEn=not qiEnObj or not maxQiEnObj or maxQiEnObj.Value<=0 or qiEnObj.Value>=maxQiEnObj.Value*0.15
if owned.QiStrengthening and hasQiEn and lp:GetAttribute("Skill_QiStrengthening_Active")~=true and not isSkillBusyAttr()then
fireSkillRemote("QiStrengthening","ToggleForm")end
if not(isPathGrind and not swordFocus)and inCombat and owned.FloatingSword then local wantOrigFS=(preferOrigSword==true)or((not bossFight)and targetRatio<0.65)ensureFloatingSwordForm(wantOrigFS)if lp:GetAttribute("Skill_FloatingSword_Active")~=true and lp:GetAttribute("SwordManifest")~=true
and os.clock()-(state.lastSkillUse["FloatingSword"]or 0)>1.5 then
castSkillFast("FloatingSword",hrp.Position)end
end
if not groundedOk then return end
if inCombat and owned.DharmaAvatar and lp:GetAttribute("Skill_DharmaAvatar_Active")~=true
and not isSkillBusyAttr()and os.clock()-(state.lastSkillUse["DharmaAvatar"]or 0)>31 then
state.lastSkillUse["DharmaAvatar"]=os.clock()task.spawn(function()fireSkillRemote("DharmaAvatar","Start")task.wait(0.55)fireSkillRemote("DharmaAvatar","Stop")end)end local spBusy=lp:GetAttribute("Skill_SpiritualPressure_Active")==true
or(os.clock()-(state.lastSkillUse["SpiritualPressure"]or 0)<9.5)local allowDomain=inCombat and not nearSuper and not spBusy and isCharSkillReady(hm,hrp)and(not targetHum or targetRatio>=0.35)if allowDomain and owned.SoulflameDomain and lp:GetAttribute("Skill_SoulflameDomain_Active")~=true then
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
or nowB<(state.guardBrokenUntil or 0)or srvNow<whiffUntil or posture>=0.88 then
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
end local swordFocus=(pathFocus=="Sword")local weaveHeavy=(pathFocus=="Fist")or(wantKind~=nil and wepReady)local swordUnarmed=swordFocus and not wepReady
fireSwordManifestVolley(now,mHrp,st)if bossBlocking and now-st.lastLauncher>=4.2 then
st.lastLauncher=now
st.lastAttack=now
state.swingId+=1
R.BasicCombatAttack:FireServer("Launcher",state.swingId)elseif weaveHeavy and not bossBlocking and now-(st.lastHeavy or 0)>=3.55 and now-st.lastAttack>=0.36 then
st.lastHeavy=now
st.lastAttack=now
state.swingId+=1
R.BasicCombatAttack:FireServer("Heavy",state.swingId)elseif weaveHeavy and not bossBlocking and not isFlyingNow()and now-(st.lastLauncher or 0)>=5.05 and now-st.lastAttack>=0.36 then
st.lastLauncher=now
st.lastAttack=now
state.swingId+=1
R.BasicCombatAttack:FireServer("Launcher",state.swingId)elseif bossFight and st.wantHeavy and not bossBlocking and now-(st.lastHeavy or 0)>=2.2 and now-st.lastAttack>=0.32 then
st.wantHeavy=false
st.lastHeavy=now
st.lastAttack=now
state.swingId+=1
R.BasicCombatAttack:FireServer("Heavy",state.swingId)elseif now-st.lastAttack>=(swordUnarmed and 1.35 or(weaveHeavy and 0.505 or 0.51))then
st.lastAttack=now
state.comboIdx=(state.comboIdx%4)+1
state.swingId+=1
R.BasicCombatAttack:FireServer(state.comboIdx,state.swingId)if bossFight and state.comboIdx==4 then
st.wantHeavy=true
end
end local skillInterval=bossStaggered and 0.22 or(swordUnarmed and 0.35 or(weaveHeavy and 1.15 or 0.48))if now-st.lastSkill>=skillInterval then
st.lastSkill=now local _,myHum,myHrp=getChar()local dist3D=(myHrp and mHrp)and(mHrp.Position-myHrp.Position).Magnitude or 10 local flying=isFlyingNow()local meta=refreshSkillMeta(false)local owned=meta and meta.owned or{}local artsSnap=state._pathSnap and state._pathSnap.arts or nil
if pathFocus~=nil then
for _,sk in ipairs(combatSkills)do local sp=SMART_SKILL_SPEC[sk.id]local isProj=sp and sp.proj or(sk.id=="QiBlast"or sk.id=="QiBallBarrage"or sk.id=="AzureSword")local maxR=sp and sp.range or 100 local awInfo=artsSnap and artsSnap[sk.id]local realCd=(sk.id=="DragonVeinRush"and awInfo and awInfo.awakened)and 2.1 or sk.cd
if owned[sk.id]and dist3D<=maxR and(not bossBlocking or not isProj)and now-(state.lastSkillUse[sk.id]or 0)>realCd then
if castSkillFast(sk.id,mHrp.Position)then break end
end
end
else local statsF=lp:FindFirstChild("Stats")local qiVal=statsF and statsF:FindFirstChild("Qi")and tonumber(statsF.Qi.Value)or 1 local phyVal=statsF and statsF:FindFirstChild("Physique")and tonumber(statsF.Physique.Value)or 1 local qiBias=math.clamp(qiVal/math.max(1,phyVal),0.4,2.5)local phyBias=math.clamp(phyVal/math.max(1,qiVal),0.4,2.5)local qiEnObj=statsF and statsF:FindFirstChild("CurrentQiEnergy")
 local maxQiEnObj=statsF and statsF:FindFirstChild("MaxQiEnergy")local qiEnFrac=(qiEnObj and maxQiEnObj and maxQiEnObj.Value>0)and(qiEnObj.Value/maxQiEnObj.Value)or 1 local hasQiBlades=math.max(tonumber(lp:GetAttribute("PathStage_Sword"))or 0,tonumber(lp:GetAttribute("PathStage_Fist"))or 0)>=4 local hpFrac=(myHum and myHum.MaxHealth>0)and(myHum.Health/myHum.MaxHealth)or 1 local nearCnt=countNearbyHostiles(mHrp.Position,36)
 local bestSk,bestScore=nil,-1
for _,sk in ipairs(combatSkills)do
if owned[sk.id]then local sp=SMART_SKILL_SPEC[sk.id]or{}local info=meta and meta.byId and meta.byId[sk.id]local awInfo=artsSnap and artsSnap[sk.id]local isAwakened=(type(awInfo)=="table"and awInfo.awakened==true)local cd=math.max(tonumber(sk.cd)or 0,(info and tonumber(info.cooldown)or 0)+0.15)local basePwr=sp.pwr or(info and tonumber(info.power)or 1.0)local effAoe=sp.aoe or 0 local effBurst=sp.burst==true local effFiller=sp.filler==true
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
cd=4.1
basePwr=2.0
effBurst=true
effFiller=false
end
end local maxR=sp.range or(info and info.targeting and tonumber(info.targeting.range)or 90)if maxR<=0 then maxR=(effAoe>0)and effAoe or 35 end local skipSoulReap=(sk.id=="SoulReap")and bossFight local skipQiBladeReserve=hasQiBlades and effFiller and qiEnFrac<0.15
if not skipSoulReap
and not skipQiBladeReserve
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
E.castSkill,E.castSkillFast,E.collectMapChests,E.ensureCombatBuffs,E.ensureFloatingSwordForm,E.fireSwordManifestVolley,E.maybeSaveTrainShrine,E.periodicTrainMaint=castSkill,castSkillFast,collectMapChests,ensureCombatBuffs,ensureFloatingSwordForm,fireSwordManifestVolley,maybeSaveTrainShrine,periodicTrainMaint
E.refreshSkillMeta,E.setCombatBlock,E.stepCombatMeleeAndSkills,E.talkToNpc,E.trainAtStation,E.trainWithTool=refreshSkillMeta,setCombatBlock,stepCombatMeleeAndSkills,talkToNpc,trainAtStation,trainWithTool
