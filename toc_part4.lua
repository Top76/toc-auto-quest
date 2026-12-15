local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ProximityPromptService,RunService,VirtualInputManager=game:GetService("ProximityPromptService"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local GROTTO_NODES,MAX_SURFACE_RADIUS,R,Remotes,SEA_Y,SECT_HALL_DOOR,SECT_HALL_LAND,WORLD_CENTER,adjustTargetAvoidSectGates,buildNavExcludes=E.GROTTO_NODES,E.MAX_SURFACE_RADIUS,E.R,E.Remotes,E.SEA_Y,E.SECT_HALL_DOOR,E.SECT_HALL_LAND,E.WORLD_CENTER,E.adjustTargetAvoidSectGates,E.buildNavExcludes
local clearFlightAttrs,closeShrinePanel,computeCaveWaypoints,computeGridPath,diagLog,ensureFlight,ensureSectBaseExit,ensureWaterRunning,getChar,getDangerMobs=E.clearFlightAttrs,E.closeShrinePanel,E.computeCaveWaypoints,E.computeGridPath,E.diagLog,E.ensureFlight,E.ensureSectBaseExit,E.ensureWaterRunning,E.getChar,E.getDangerMobs
local getShrineCatalog,hasFlightClearance,invokeShrineActionAt,isCavePos,isCrawlZonePos,isFallenRiftPos,isFlightBusyOrResidual,isFlightSegmentClear,isFlyingNow,isInCaveNow=E.getShrineCatalog,E.hasFlightClearance,E.invokeShrineActionAt,E.isCavePos,E.isCrawlZonePos,E.isFallenRiftPos,E.isFlightBusyOrResidual,E.isFlightSegmentClear,E.isFlyingNow,E.isInCaveNow
local isInSectBaseNow,isInTrialOrBreakthrough,isInWaterForDash,isInsideSectHall,isNearStuckPocket,isRouteSegmentClear,isSafeToRestoreCollision,isSectBasePos,isTrappedInGeometry,isYellowSpringsPos=E.isInSectBaseNow,E.isInTrialOrBreakthrough,E.isInWaterForDash,E.isInsideSectHall,E.isNearStuckPocket,E.isRouteSegmentClear,E.isSafeToRestoreCollision,E.isSectBasePos,E.isTrappedInGeometry,E.isYellowSpringsPos
local leaveStation,lp,maybeAutoCaveFlightFloatingSword,rayCeiling,rayCollidable,rayFloor,recordStuckPocket,rescueIfUnderground,safeRequestStreamAround,scanBestDirection=E.leaveStation,E.lp,E.maybeAutoCaveFlightFloatingSword,E.rayCeiling,E.rayCollidable,E.rayFloor,E.recordStuckPocket,E.rescueIfUnderground,E.safeRequestStreamAround,E.scanBestDirection
local sphereCollidable,state,stepFlightControl,touchLoopBeat,trySmartRespawnReturn,tryVoidTearFastTravel,unstickAnchor=E.sphereCollidable,E.state,E.stepFlightControl,E.touchLoopBeat,E.trySmartRespawnReturn,E.tryVoidTearFastTravel,E.unstickAnchor
local function tryShrineFastTravel(dest,stopCond)local wantCombo=state.comboShrineTargetId
state.comboShrineTargetId=nil
if not state.autoFastTravel or not state.running or not state.autoQuest then return false end
if state.evadingDanger or state.respawnTeleporting or isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true or isInSectBaseNow()then return false end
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
end local waitSec=os.clock()-waitT0 local invokeT0=os.clock()state.statusText="Fast Travel -> "..tostring(toShrine.id)local okTravel,msg=invokeShrineActionAt(fromShrine.id,fromShrine.pos,fromShrine.prompt,"Travel",toShrine.id,stopCond)local maxRetry=(crossRealm or wantCombo==toShrine.id)and 2 or 1 local retryN=0
while(not okTravel)and retryN<maxRetry and type(msg)=="string"and msg:lower():find("fighting",1,true)do
retryN+=1 local waitSecR=(retryN==1)and 2.4 or 3.1 local rwEnd=os.clock()+waitSecR
while state.running and state.autoQuest and os.clock()<rwEnd do
if(stopCond and stopCond())or isInTrialOrBreakthrough()or lp:GetAttribute("DangerKind")~=nil or lp:GetAttribute("InCombat")==true then
closeShrinePanel()state.statusText=prevStatus
diagLog("MOVE","WARP_MISS",{warp="Shrine",fromId=tostring(fromShrine.id),toId=tostring(toShrine.id),sec=math.floor((os.clock()-warpT0)*100)/100,walkSec=math.floor(walkSec*100)/100,waitSec=math.floor(waitSec*100)/100,retries=retryN,msg=tostring(msg):sub(1,80),})return false
end
touchLoopBeat()state.statusText=string.format("Fast Travel retry %d in %.1fs -> %s",retryN,math.max(0.1,rwEnd-os.clock()),tostring(toShrine.id))task.wait(0.06)end
if(stopCond and stopCond())or not state.running or not state.autoQuest then break end
state.statusText="Fast Travel -> "..tostring(toShrine.id)okTravel,msg=invokeShrineActionAt(fromShrine.id,fromShrine.pos,fromShrine.prompt,"Travel",toShrine.id,stopCond)end local invokeSec=os.clock()-invokeT0
if okTravel then
state.lastShrineTravelAt=os.clock()task.wait(0.05)elseif type(msg)=="string"and msg:lower():find("fighting",1,true)then
state.lastHurtAt=os.clock()end
state.statusText=prevStatus
diagLog("MOVE",okTravel and "WARP_OK"or "WARP_MISS",{warp="Shrine",fromId=tostring(fromShrine.id),toId=tostring(toShrine.id),sec=math.floor((os.clock()-warpT0)*100)/100,walkSec=math.floor(walkSec*100)/100,waitSec=math.floor(waitSec*100)/100,invokeSec=math.floor(invokeSec*100)/100,retries=retryN,msg=(not okTravel and msg)and tostring(msg):sub(1,80)or nil,})return okTravel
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
local function travelTo(dest,stopCond,_skipCaveCheck,_skipFastTravel,opts)local _tStart=os.clock()local _,_,_hrp0=getChar()local _pStart=_hrp0 and _hrp0.Position or nil local _loopCount0=state._diag and state._diag.counts and(state._diag.counts.FLIGHT_LOOP or 0)or 0 local _pathAcc=0 local _lastTrackP=_pStart local _trackStop=false
task.spawn(function()while not _trackStop and state.running do
task.wait(0.25)local _,_,rTr=getChar()if rTr and _lastTrackP then local stepD=(rTr.Position-_lastTrackP).Magnitude
if stepD<250 then _pathAcc+=stepD end
_lastTrackP=rTr.Position
elseif rTr then
_lastTrackP=rTr.Position
end
end
end)local function _runTravel()local keepFlyingOpt=type(opts)=="table"and opts.keepFlying==true local forceAirMount=type(opts)=="table"and opts.forceAirMount==true
if not state.running or not state.autoQuest then return false end local wt=os.clock()while state.running and state.autoQuest and(not ProximityPromptService.Enabled)and os.clock()-wt<15 do
task.wait(0.1)end local char,hum,hrp=getChar()if not hrp then return false end
if state.combatBlocking or lp:GetAttribute("IsBlocking")==true or lp:GetAttribute("Skill_Block_Active")==true then
state.combatBlocking=false
state.combatBlockAt=0
pcall(function()R.RequestSkill:FireServer("Block","Stop")end)end
leaveStation()unstickAnchor(hum,hrp)if hrp.Anchored and not isFlyingNow()then return false end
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
if not inRiftTravel and not _skipFastTravel and not _skipCaveCheck and not state.evadingDanger then local vtFn=tryVoidTearFastTravel or(getgenv().__TocEnv and getgenv().__TocEnv.tryVoidTearFastTravel)local ftFn=tryShrineFastTravel or(getgenv().__TocEnv and getgenv().__TocEnv.tryShrineFastTravel)if vtFn and vtFn(dest,stopCond)then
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
end local allowFlightInit=state.autoFlight and(not inCaveInit or state.autoCaveFlight)and not isInTrialOrBreakthrough()local initLandDist=(landDest~=dest)and(p0-landDest).Magnitude or initFlatDist local initFlyT=false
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
done=true
cleanupTravel()return
end
if not _skipCaveCheck and isInTrialOrBreakthrough()then
done=true
cleanupTravel()return
end local c,hm,root=getChar()if not root then
done=true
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
and now>=(state._airJumpBlockedUntil or 0)and not isFlyingNow()and not isFlightBusyOrResidual(hm,root)and(activeTarget.Y>cur.Y+4 or stuckStage>=1)then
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
done=true
break
end local nowLoop=os.clock()if nowLoop-travelStart>(flyWasActive and 65 or 45)then
done=true
break
end local gEv=(not state.evadingDanger)and(getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded)if gEv and(nowLoop-(state.lastTravelDangerChk or 0)>=0.35)then
state.lastTravelDangerChk=nowLoop
if gEv(state.activeFightMob,{travelCheck=true,dest=dest,dryRun=true})then
evadeTriggered=true
done=true
break
end
end
maybeAutoCaveFlightFloatingSword()task.wait(0.05)end
steerAim=nil
if travelClosed and not done then return false end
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
if gD and not _stoppedByCaller then
if not _okT then
pcall(gD,"MOVE","TRAVEL_FAIL",{pos=_endPos or _pStart,from=_pStart,dest=dest,distLeft=_distLeft,sec=math.floor(_elT*10)/10,status=tostring(state.statusText or ""),})elseif _elT>=14.0 then
pcall(gD,"MOVE","TRAVEL_SLOW",{pos=_endPos,from=_pStart,dest=dest,distLeft=_distLeft,sec=math.floor(_elT*10)/10,status=tostring(state.statusText or ""),})end
end
return _okT
end
E.travelTo,E.tryShrineFastTravel=travelTo,tryShrineFastTravel
