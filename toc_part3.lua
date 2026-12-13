local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local Players,ReplicatedStorage=game:GetService("Players"),game:GetService("ReplicatedStorage")
local R,Remotes,SEA_Y,clearFlightAttrs,closeShrinePanel,ensureFlight,getChar,getDangerMobs,getShrineCatalog,getSpawnShrineInfo=E.R,E.Remotes,E.SEA_Y,E.clearFlightAttrs,E.closeShrinePanel,E.ensureFlight,E.getChar,E.getDangerMobs,E.getShrineCatalog,E.getSpawnShrineInfo
local isCavePos,isCrawlZonePos,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,isInsideSectHall,isNearStuckPocket,isSafeToRestoreCollision,isYellowSpringsPos=E.isCavePos,E.isCrawlZonePos,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.isInsideSectHall,E.isNearStuckPocket,E.isSafeToRestoreCollision,E.isYellowSpringsPos
local lp,rayCeiling,rayCollidable,rayFloor,recordStuckPocket,safeInvoke,sphereCollidable,state,syncAutoPausePills,toVec3=E.lp,E.rayCeiling,E.rayCollidable,E.rayFloor,E.recordStuckPocket,E.safeInvoke,E.sphereCollidable,E.state,E.syncAutoPausePills,E.toVec3
local touchLoopBeat=E.touchLoopBeat
local function trySmartRespawnReturn(dest,stopCond)if not state.autoRespawnReturn or not state.running or not state.autoQuest then return false end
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
state.respawnTeleporting=true
state.lastSmartRespawnAt=os.clock()state.statusText=comboTargetId
and string.format("Smart Respawn -> %s -> %s",tostring(spawnId),tostring(comboTargetId))or string.format("Smart Respawn -> %s (-%.0f studs)",tostring(spawnId),curDist-spawnDist)local newChar,newHrp,newHum=nil,nil,nil local conn=lp.CharacterAdded:Connect(function(c)newChar=c
end)pcall(function()hum.Health=0 end)local t0=os.clock()while state.running and os.clock()-t0<12 do
touchLoopBeat()if newChar and newChar.Parent then
newHrp=newChar:FindFirstChild("HumanoidRootPart")newHum=newChar:FindFirstChildOfClass("Humanoid")if newHrp and newHum and newHum.Health>0 then
break
end
end
task.wait(0.05)end
if conn then conn:Disconnect()end
if newChar and newHrp and newHum then local tCov=os.clock()while state.running and lp:GetAttribute("RespawnCovered")==true and os.clock()-tCov<6 do
touchLoopBeat()task.wait(0.05)end
end
task.wait(0.15)state.lastSmartRespawnAt=os.clock()state.respawnTeleporting=false
state.statusText=prevStatus local okRespawn=newChar~=nil and newHrp~=nil and newHum~=nil and newHum.Health>0
state.comboShrineTargetId=okRespawn and comboTargetId or nil
return okRespawn
end
local function getPromptPos(pr)if not pr or not pr.Parent then return nil end
if pr.Parent:IsA("BasePart")then return pr.Parent.Position end
if pr.Parent:IsA("Attachment")then return pr.Parent.WorldPosition end
if pr.Parent:IsA("Model")then return pr.Parent:GetPivot().Position end
return nil
end
local function invokeShrineActionAt(shrineId,shrinePos,prompt,action,arg,stopCond)local actR=R.ShrineAction or Remotes:FindFirstChild("ShrineAction")if not actR then return false,"NoShrineAction"end local _,_,hrp=getChar()if not hrp then return false,"NoChar"end local gEnv=getgenv and getgenv().__TocEnv
 local ttFn=gEnv and gEnv.travelTo local tpFn=gEnv and gEnv.triggerPrompt local usePos=prompt and getPromptPos(prompt)or shrinePos
if usePos and(hrp.Position-usePos).Magnitude>11 then
if not ttFn or not ttFn(usePos+Vector3.new(0,1.5,-3),stopCond,false,true)then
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
return false,"PromptDisabled"end
if not tpFn or not tpFn(pRef,Vector3.new(0,2,-3.5),true)then
return false,"PromptFailed"end local tw=os.clock()while state.running and lp:GetAttribute("ShrinePanelOpen")~=shrineId and os.clock()-tw<1.2 do
task.wait(0.04)end
if lp:GetAttribute("ShrinePanelOpen")~=shrineId then
closeShrinePanel()return false,"PanelNotOpen"end
end local okCall,okSrv,msg=safeInvoke(actR,5.0,action,arg)closeShrinePanel()return okCall and(okSrv==true),msg
end
local function tryVoidTearFastTravel(dest,stopCond)if not state.autoVoidTear or not state.running or not state.autoQuest then return false end
if state.evadingDanger or state.respawnTeleporting or isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true then return false end
if dest and dest.X>14000 then return false end local _,_,_rHrp=getChar()if _rHrp and _rHrp.Position.X>14000 then return false end local destInYS=isYellowSpringsPos(dest)if isInCaveNow()or(isCavePos(dest)and not destInYS)then return false end local vtRem=R.VoidTear or Remotes:FindFirstChild("VoidTear")if not vtRem then return false end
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
state.statusText="Void Tear Portal -> "..tostring(bestId)local startPos=hrp.Position local okCall,okSrv=safeInvoke(vtRem,5.0,"Open",bestId)if not okCall or not okSrv then
state.statusText=prevStatus
return false
end local t0=os.clock()local jumped=false
while state.running and state.autoQuest and os.clock()-t0<3.5 do
if stopCond and stopCond()then break end
touchLoopBeat()local _,hmN,hrpN=getChar()if not hrpN or not hmN then break end
if(hrpN.Position-startPos).Magnitude>=200 or(destInYS and isYellowSpringsPos(hrpN.Position))then
jumped=true
break
end
hmN:MoveTo(hrpN.Position+hrpN.CFrame.LookVector*12)task.wait(0.08)end
state.statusText=prevStatus
return jumped
end
local function tryShrineFastTravel(dest,stopCond)local wantCombo=state.comboShrineTargetId
state.comboShrineTargetId=nil
if not state.autoFastTravel or not state.running or not state.autoQuest then return false end
if state.evadingDanger or state.respawnTeleporting or isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true then return false end
if dest and dest.X>14000 then return false end local _,_,_sHrp=getChar()if _sHrp and _sHrp.Position.X>14000 then return false end
if lp:GetAttribute("ShrinesTaught")~=true then return false end local actR=R.ShrineAction or Remotes:FindFirstChild("ShrineAction")if not actR then return false end
if lp:GetAttribute("InCombat")==true or lp:GetAttribute("DangerKind")~=nil
or(state.dangerAlert and os.clock()<state.dangerAlert.untilAt)then
return false
end local _,_,hrp=getChar()if not hrp or isInsideSectHall(hrp.Position)then return false end local inYS=isYellowSpringsPos(hrp.Position)
 local destInYS=isYellowSpringsPos(dest)if(isInCaveNow()and not inYS)or(isCavePos(dest)and not destInYS)then return false end local crossRealm=(inYS~=destInYS)for _,dg in ipairs(getDangerMobs(nil))do
if(dg.pos-hrp.Position).Magnitude<=140 then
return false
end
end local catalog=getShrineCatalog()local fromShrine,fromDist=nil,math.huge local toShrine,toDist=nil,math.huge
for _,s in ipairs(catalog)do
if s.pos and(isYellowSpringsPos(s.pos)==inYS)then local sd=(hrp.Position-s.pos).Magnitude
if sd<fromDist then
fromDist=sd
fromShrine=s
end
end
end local maxFromDist=crossRealm and 950 or 550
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
or((toDist+180<curDist)and((wantCombo==toShrine.id)or(fromDist<=40 and(curDist-toDist)>=500)or(fromDist<=420 and curDist>=900 and(curDist-(fromDist+toDist))>=500)))if not okGain then return false end
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-fromShrine.pos).Magnitude<=180 then
return false
end
end local prevStatus=state.statusText local needWait=math.max(0,4.25-(os.clock()-(state.lastShrineTravelAt or 0)),6.35-(os.clock()-(state.lastCharSpawnAt or 0)),6.35-(os.clock()-(state.lastHurtAt or 0)))local allowWait=(wantCombo==toShrine.id)or crossRealm or(fromDist<=40 and(curDist-toDist)>=1200)if needWait>0.15 and(not allowWait or needWait>6.5)then
return false
end local gEnv=getgenv and getgenv().__TocEnv local ttFn=gEnv and gEnv.travelTo
if lp:GetAttribute("Skill_FloatingSword_Active")==true then
pcall(function()R.RequestSkill:FireServer("FloatingSword","Cast",{aimOrigin=hrp.Position,aimDirection=hrp.CFrame.LookVector,targetPosition=hrp.Position+hrp.CFrame.LookVector*10,targetInstance=nil,})end)end
if fromDist>11 then
state.statusText="Heading to Shrine ("..tostring(fromShrine.id)..")..."if not ttFn or not ttFn(fromShrine.pos+Vector3.new(0,1.5,-3),stopCond,false,true)then
state.statusText=prevStatus
return false
end
end local unlockAt=math.max((state.lastShrineTravelAt or 0)+4.25,(state.lastCharSpawnAt or 0)+6.35,(state.lastHurtAt or 0)+6.35)local tpFn=gEnv and gEnv.triggerPrompt local preOpenTried=false
while state.running and state.autoQuest and os.clock()<unlockAt do
if(stopCond and stopCond())or isInTrialOrBreakthrough()or lp:GetAttribute("DangerKind")~=nil or lp:GetAttribute("InCombat")==true then
closeShrinePanel()state.statusText=prevStatus
return false
end
touchLoopBeat()if not preOpenTried and tpFn and lp:GetAttribute("ShrinePanelOpen")~=fromShrine.id and(unlockAt-os.clock())>=0.35 then local _,hmPre,hrpPre=getChar()if hrpPre and(hrpPre.Position-fromShrine.pos).Magnitude<=11.5 then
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
tpFn(pPre,Vector3.new(0,2,-3.5),true)end
end
end
state.statusText=string.format("Fast Travel ready in %.1fs -> %s",math.max(0.1,unlockAt-os.clock()),tostring(toShrine.id))task.wait(0.08)unlockAt=math.max((state.lastShrineTravelAt or 0)+4.25,(state.lastCharSpawnAt or 0)+6.35,(state.lastHurtAt or 0)+6.35)end
if(stopCond and stopCond())or not state.running or not state.autoQuest then
closeShrinePanel()state.statusText=prevStatus
return false
end
state.statusText="Fast Travel -> "..tostring(toShrine.id)local okTravel,msg=invokeShrineActionAt(fromShrine.id,fromShrine.pos,fromShrine.prompt,"Travel",toShrine.id,stopCond)if okTravel then
state.lastShrineTravelAt=os.clock()task.wait(0.15)elseif type(msg)=="string"and msg:lower():find("fighting",1,true)then
state.lastHurtAt=os.clock()end
state.statusText=prevStatus
return okTravel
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
E.analyzePhaseStrategy,E.findEscapePoint,E.findOpenLandingNearRoof,E.getPromptPos,E.invokeShrineActionAt,E.tryShrineFastTravel,E.trySmartRespawnReturn,E.tryVoidTearFastTravel=analyzePhaseStrategy,findEscapePoint,findOpenLandingNearRoof,getPromptPos,invokeShrineActionAt,tryShrineFastTravel,trySmartRespawnReturn,tryVoidTearFastTravel
