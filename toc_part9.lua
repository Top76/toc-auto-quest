local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local R,autoUpgradeMeridians,canEntryBreakthrough,castSkill,ensureCaveState,ensureFlight,fightMobs,gatherHerbs,getBreakthroughInfoCached,getChar=E.R,E.autoUpgradeMeridians,E.canEntryBreakthrough,E.castSkill,E.ensureCaveState,E.ensureFlight,E.fightMobs,E.gatherHerbs,E.getBreakthroughInfoCached,E.getChar
local getMobPos,getQuestStateCached,getUnlockedStations,hasReadyMapChest,hasReadyOpBossHunt,isActivelyTraining,isCavePos,isFlyingNow,isInCaveNow,isInTrialOrBreakthrough=E.getMobPos,E.getQuestStateCached,E.getUnlockedStations,E.hasReadyMapChest,E.hasReadyOpBossHunt,E.isActivelyTraining,E.isCavePos,E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough
local leaveStation,lp,resolvePath,safeInvoke,safeRequestStreamAround,setCombatBlock,state,talkToNpc,toVec3,touchLoopBeat=E.leaveStation,E.lp,E.resolvePath,E.safeInvoke,E.safeRequestStreamAround,E.setCombatBlock,E.state,E.talkToNpc,E.toVec3,E.touchLoopBeat
local trainAtStation,trainWithTool,travelTo,triggerPrompt,tryBreakthrough=E.trainAtStation,E.trainWithTool,E.travelTo,E.triggerPrompt,E.tryBreakthrough
local function isObjComplete(obj)if obj.complete==true then return true end local target=tonumber(obj.target)or 1
 local cur=tonumber(obj.current)or 0
return cur>=target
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
local function ensureSmithyState(wantInside)local _,_,hrp=getChar()if not hrp then return false end local currentlyInside=isInSmithyNow()if currentlyInside==wantInside then return true end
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
end local snap={at=now,fistLv=tonumber(lp:GetAttribute("PathLevel_Fist"))or 0,lawThunderLv=tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0,lawThunderComp=tonumber(lp:GetAttribute("LawComp_Thunder"))or 0,miningLv=1,forgingLv=1,relicsOwned=0,awakenDone=0,evoDone=0,gates=state._pathSnap and state._pathSnap.depth and state._pathSnap.depth.gates or nil,arts=state._pathSnap and state._pathSnap.arts or nil,
evo=state._pathSnap and state._pathSnap.evo or nil,forge=state._forgeSnap,mining=state._miningSnap,}local rcMod=ReplicatedStorage:FindFirstChild("Modules")and ReplicatedStorage.Modules:FindFirstChild("RelicConfig")if rcMod then local okR,rc=pcall(require,rcMod)if okR and type(rc)=="table"and type(rc.ownedIds)=="function"then local okO,ids=pcall(rc.ownedIds,lp)if okO and type(ids)=="table"then snap.relicsOwned=#ids end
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
for _,pDef in ipairs(PC.Paths or{})do local pid=pDef.id local curStage=tonumber(lp:GetAttribute("PathStage_"..pid))or 0 local maxStage=tonumber(PC.MaxStage)or(PC.Stages and #PC.Stages)or 6 local insight=tonumber(lp:GetAttribute("PathInsight_"..pid))or 0 local wins=tonumber(lp:GetAttribute("PathWins_"..pid))or 0 local duels=tonumber(lp:GetAttribute("PathDuels_"..pid))or 0 local realm=tonumber(lp:GetAttribute("PathRealm"))or qR
 local nxtStg=(curStage<maxStage and PC.Stages)and PC.Stages[curStage+1]or nil
if type(nxtStg)=="table"then local needIns=(PC.stageInsight and tonumber(PC.stageInsight(curStage+1)))or tonumber(nxtStg.insight)or 99999999 local needWins=tonumber(nxtStg.victories)or 0 local needDuels=tonumber(nxtStg.duels)or 0 local needRealm=tonumber(nxtStg.realm)or 0 local needBodyR=tonumber(nxtStg.bodyRealm)or 0
if insight>=needIns and wins>=needWins and duels>=needDuels and realm>=needRealm and pR>=needBodyR then local okB=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"Breakthrough",pid))if okB then
didAct=true
state.statusText=string.format("Path Stage %d: %s",curStage+1,tostring(pDef.name or pid))task.wait(0.25)end
end
end
end
end
if type(state._pathSnap.arts)=="table"then
for sid,info in pairs(state._pathSnap.arts)do
if type(info)=="table"and info.owned then
if not info.awakened and(tonumber(info.level)or 0)>=50 and(tonumber(info.wins)or 0)>=100 then local okAw=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"Awaken",sid))if okAw then
didAct=true
state.statusText="Awakened Skill: "..tostring(sid)task.wait(0.25)end
elseif info.awakened and info.formOff==true then
safeInvoke(R.PathRequest,5.5,"SetForm",{skill=sid,on=true})end
end
end
end local eTbl=state._pathSnap.evo
if type(eTbl)=="table"and type(eTbl.lines)=="table"then local function tryEvolveLine(lineId,ln)if type(ln)=="table"and ln.owned and not ln.evolved
and(tonumber(ln.purity)or 0)>=60 and(tonumber(ln.hunts)or 0)>=150
and(tonumber(ln.essence)or 0)>=(tonumber(ln.cost)or 9999)then local okEv=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"Evolve",lineId==eTbl.active and nil or lineId))if okEv then
didAct=true
state.statusText="Evolved Bloodline: "..tostring(lineId)task.wait(0.25)return true
end
end
return false
end
if eTbl.active and eTbl.lines[eTbl.active]then
tryEvolveLine(eTbl.active,eTbl.lines[eTbl.active])end
for bId,ln in pairs(eTbl.lines)do
if bId~=eTbl.active then
tryEvolveLine(bId,ln)end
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
end local cluster=findFastPathMobCluster()if not cluster or(not cluster.mob and not cluster.mobs)then return false end local deadline=os.clock()+180
 local lastInlineUp=os.clock()local function fmtObj()local pLv=tonumber(lp:GetAttribute("PathLevel_"..targetPath))or 0 local pIn=tonumber(lp:GetAttribute("PathInsight_"..targetPath))or 0 local lLv=tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0 local mp=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("MeridianPoints")and tonumber(lp.Stats.MeridianPoints.Value)or 0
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
end,nil)autoUpgradePathsAndLaws(true)pcall(autoUpgradeMeridians)return true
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
if state.autoBuyJadePick and not owned.JadeDragon and jade>=150 then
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
 local maxTier=tonumber(wantMaxTier)local mcMod=ReplicatedStorage:FindFirstChild("Mining")and ReplicatedStorage.Mining:FindFirstChild("MiningConfig")local okMC,MC=pcall(function()return mcMod and require(mcMod)end)
 local strikeCfg=okMC and type(MC)=="table"and MC.Strike or{Close={1.15,1.05,0.96,0.88,0.8},Between=1,Lead=0.9,Count=5}if not isInCaveNow()then
if not ensureCaveState(true)then return finishMine(false)end
end local veinsFolder=workspace:FindFirstChild("StudioOnly_MiningVeins")if not veinsFolder or #veinsFolder:GetChildren()<3 then
for _,anc in ipairs(VEIN_ZONE_ANCHORS)do
safeRequestStreamAround(anc,0.35)end
task.wait(0.2)veinsFolder=workspace:FindFirstChild("StudioOnly_MiningVeins")end
if not veinsFolder then return finishMine(false)end local minedAny,countDone,capVeins=false,0,math.max(1,tonumber(maxVeins)or 3)while state.running and(allowWhenPaused or state.autoQuest)and countDone<capVeins and not isInTrialOrBreakthrough()do
touchLoopBeat()local _,_,hrp=getChar()if not hrp then break end local bestV,bestScore=nil,-math.huge
for _,v in ipairs(veinsFolder:GetChildren())do local left=tonumber(v:GetAttribute("Left"))or 5 local tier=tonumber(v:GetAttribute("Tier"))or 1 local pr=v:FindFirstChildWhichIsA("ProximityPrompt",true)if left>0 and pr and pr.Enabled and tier>=minTier and(not maxTier or tier<=maxTier)then local vp=v:IsA("BasePart")and v.Position or v:GetPivot().Position local d=(vp-hrp.Position).Magnitude local sc=tier*500-d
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
if type(it)=="table"and(it.equipped or it.slot=="Weapon")then local ed=type(it.edge)=="table"and it.edge or nil local maxD=tonumber((ed and ed.max)or it.maxDurability or it.durabilityMax)or 0 local curD=tonumber((ed and ed.left)or it.durability)or maxD local frac=(ed and tonumber(ed.ratio))or(maxD>0 and(curD/maxD))or 1 local edgeRow=ed and tostring(ed.row or "")or ""if it.broken then
table.insert(mendList,{uid=it.uid,mode="Repair",name=it.name or it.kind})elseif edgeRow=="Shattered"or curD<=0 or(it.equipped and frac<0.55)or(not it.equipped and frac<0.35)then
table.insert(mendList,{uid=it.uid,mode="Mend",name=it.name or it.kind})end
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
local function runForgeUpgradeCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoForge)or not R.ForgeRequest or isInTrialOrBreakthrough()then return false end
if allowWhenPaused then state._manualU1Task=true end local snap=refreshForgeSnap()if not snap then
if allowWhenPaused then state._manualU1Task=nil end
return false
end local mats=type(snap.materials)=="table"and snap.materials or{}local fcMod=ReplicatedStorage:FindFirstChild("Forging")and ReplicatedStorage.Forging:FindFirstChild("ForgeConfig")local okFC,FC=pcall(function()return fcMod and require(fcMod)end)if not okFC or type(FC)~="table"then
if allowWhenPaused then state._manualU1Task=nil end
return false
end local qR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0 local canSmelt=false local coal=tonumber(mats.SpiritCoal)or 0
if coal>=1 then
for _,g in ipairs(FC.Grades or{})do
if(tonumber(mats[g.ore])or 0)>=3 then canSmelt=true;break end
end
end local gradeIdxById={}for _,g in ipairs(FC.Grades or{})do gradeIdxById[g.id] =g.index end local slotKinds={"Helm","Body","Bracers","Boots","Sword"}local function computeWantedCrafts(curSnap,curMats)local eqBySlot={}for _,it in ipairs((curSnap and curSnap.items)or{})do
if type(it)=="table"and it.equipped and it.slot then
eqBySlot[it.slot]=it
end
end local list={}for _,kId in ipairs(slotKinds)do local kDef=FC.KindById and FC.KindById[kId]if kDef then local curEq=eqBySlot[kDef.slot]local curG=(curEq and(gradeIdxById[curEq.grade]or tonumber(curEq.grade)))or 0 local bestG=nil
for gi =#FC.Grades,curG+1,-1 do local g=FC.Grades[gi]if qR>=(g.realm or 1)then local okMats=true
for _,req in ipairs(kDef.recipe or{})do local mName=req[1]if mName=="ingot"then mName=g.ingot
elseif mName=="catalyst"then mName=g.catalyst end
if mName and(tonumber(curMats[mName])or 0)<(tonumber(req[2])or 1)then
okMats=false
break
end
end
if okMats then bestG=g;break end
end
end
if bestG then
table.insert(list,{kind=kDef.id,slot=kDef.slot,grade=bestG.id,gradeIdx=bestG.index})end
end
end
return list
end local didEquipAny=false
do local eqCur,bestOwned={},{}for _,it in ipairs(snap.items or{})do
if type(it)=="table"and it.slot then local gNum=gradeIdxById[it.grade]or tonumber(it.grade)or 0
if it.equipped then eqCur[it.slot]=math.max(eqCur[it.slot]or 0,gNum)end
if not bestOwned[it.slot]or gNum>bestOwned[it.slot].g then
bestOwned[it.slot]={g=gNum,uid=it.uid}end
end
end
for slotName,best in pairs(bestOwned)do
if best.uid and best.g>(eqCur[slotName]or 0)then
if unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Equip",best.uid))then
didEquipAny=true
end
end
end
if didEquipAny then snap=refreshForgeSnap()or snap end
end local wantedCrafts=computeWantedCrafts(snap,mats)if not canSmelt and #wantedCrafts==0 then
if didEquipAny then getUpdate1Snapshot(true)end
if allowWhenPaused then state._manualU1Task=nil end
return didEquipAny
end
if not ensureSmithyState(true)then
if allowWhenPaused then state._manualU1Task=nil end
return didEquipAny
end local didAny=didEquipAny
if canSmelt then
travelTo(SMITHY_FURNACE_POS+Vector3.new(0,1.5,2.5))local fChk=refreshForgeSnap()if not(fChk and fChk.atFurnace==true)then local fp=findSmithyPrompt("Furnace")if fp then triggerPrompt(fp);task.wait(0.2)end
end
for gi =#FC.Grades,1,-1 do local g=FC.Grades[gi]local oreCnt=tonumber(mats[g.ore])or 0 local coalCnt=tonumber(mats.SpiritCoal)or 0 local makeN=math.min(math.floor(oreCnt/3),coalCnt,50)if makeN>0 then
state.statusText=string.format("Smelting %dx %s...",makeN,g.ingot)local rOk,sT1,_,sT2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Smelt",g.index,makeN))if rOk then
didAny=true local fullSm=pickForgeSnap(sT1,sT2)if fullSm then
state._forgeSnap=fullSm
snap=fullSm
mats=fullSm.materials or mats
else local refS=refreshForgeSnap()if refS then snap=refS;mats=refS.materials or mats end
end
end
end
end
wantedCrafts=computeWantedCrafts(snap,mats)end
if #wantedCrafts>0 then
travelTo(SMITHY_ANVIL_POS+Vector3.new(0,1.5,2.5))local aChk=refreshForgeSnap()if not(aChk and aChk.atAnvil==true)then local ap=findSmithyPrompt("Anvil")if ap then triggerPrompt(ap);task.wait(0.25)end
end local presetMap=RUNE_BY_PRESET_SLOT[state.forgeRunePreset or "Balanced"]or RUNE_BY_PRESET_SLOT.Balanced
for _,cw in ipairs(wantedCrafts)do
if not state.running then break end local runeId=presetMap[cw.slot]or "Health"if type(FC.runesFor)=="function"then local okR,allowed=pcall(FC.runesFor,cw.kind)if okR and type(allowed)=="table"and #allowed>0 and not table.find(allowed,runeId)then
runeId=allowed[1]end
end
state.statusText=string.format("Forging %s %s (%s)...",cw.grade,cw.kind,runeId)local bOk,workRes,_,bSnap=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Begin",cw.kind,cw.gradeIdx,runeId))if bOk then
if type(workRes)=="table"and workRes.mode=="Work"then
playForgeWorkSession(workRes)else local bFull=pickForgeSnap(workRes,bSnap)if bFull then state._forgeSnap=bFull end
end
didAny=true
snap=refreshForgeSnap()or state._forgeSnap
if snap and type(snap.items)=="table"then local bestUid,bestGIdx=nil,-1
for _,it in ipairs(snap.items)do local gNum=type(it)=="table"and(gradeIdxById[it.grade]or tonumber(it.grade)or 0)or 0
if type(it)=="table"and it.slot==cw.slot and gNum>bestGIdx then
bestGIdx=gNum
bestUid=it.uid
end
end
if bestUid then
unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Equip",bestUid))for _ =1,3 do local okRf=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Refine",bestUid,false))if not okRf then break end
task.wait(0.2)end
pcall(function()R.ForgeRequest:InvokeServer("RefineEnd")end)end
end
end
end
end
ensureSmithyState(false)getUpdate1Snapshot(true)if allowWhenPaused then state._manualU1Task=nil end
return didAny
end
local function gatherSpiritWood(needCount)needCount=math.max(1,tonumber(needCount)or 1)local snap=refreshForgeSnap()local curWood=tonumber(snap and snap.materials and snap.materials.SpiritWood)or 0
if curWood>=needCount then return true end
ensureSmithyState(false)if isInCaveNow()and not ensureCaveState(false)then return false end local t0=os.clock()for _ =1,8 do
if not state.running or isInTrialOrBreakthrough()or os.clock()-t0>55 then break end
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
ensureSmithyState(false)getUpdate1Snapshot(true)return owned~=nil and lp:GetAttribute("WeaponKind")==kind
end
local function stepSoulProjection()if not state.autoSoulProj or not R.SoulRequest or lp:GetAttribute("SoulProjectionUnlocked")~=true then return false end
if lp:GetAttribute("SoulProjected")==true or lp:GetAttribute("IsFloatingMeditation")==true then return false end local training=isActivelyTraining()if not training then return false end local now=os.clock()if now-(state.lastSoulProjCheck or 0)<15 then return false end
state.lastSoulProjCheck=now local readyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0
if workspace:GetServerTimeNow()<readyAt then return false end local okP,pRes=unpackRemoteOk(safeInvoke(R.SoulRequest,5.5,"Project"))if not okP then return false end local wtP=os.clock()while os.clock()-wtP<2.0 and lp:GetAttribute("SoulProjected")~=true and state.running do
task.wait(0.05)end local _,_,sHrp=getChar()local anchorPos=sHrp and sHrp.Position local bodies=workspace:FindFirstChild("SoulBodies")if bodies then
for _,sb in ipairs(bodies:GetChildren())do
if tonumber(sb:GetAttribute("OwnerUserId"))==lp.UserId then local sp=sb:IsA("BasePart")and sb.Position or sb:GetPivot().Position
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
local function hasUrgentUpdate1Work()if state.autoMendWeapon and state._wearUrgent~=nil then return true end
if state.autoBossTickets and os.clock()-(state.lastTicketCheck or 0)>=18 then return true end
return false
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.hasUrgentUpdate1Work=hasUrgentUpdate1Work
gEnv.gatherSpiritWood=gatherSpiritWood
gEnv.ensurePathWeaponReady=ensurePathWeaponReady
end
end
E.autoUpgradePathsAndLaws,E.checkAndMendGear,E.ensurePathWeaponReady,E.gatherSpiritWood,E.getQuestById,E.getUpdate1Snapshot,E.grindPathAndLaw,E.hasUrgentUpdate1Work=autoUpgradePathsAndLaws,checkAndMendGear,ensurePathWeaponReady,gatherSpiritWood,getQuestById,getUpdate1Snapshot,grindPathAndLaw,hasUrgentUpdate1Work
E.processQuest,E.runAutoMining,E.runForgeUpgradeCycle,E.stepSoulProjection,E.tryUseBossSummonTickets=processQuest,runAutoMining,runForgeUpgradeCycle,stepSoulProjection,tryUseBossSummonTickets
