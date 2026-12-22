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
