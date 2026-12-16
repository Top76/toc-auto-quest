local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService=game:GetService("ReplicatedStorage"),game:GetService("RunService")
local FALLEN_RIFT_CENTER,FALLEN_RIFT_MOBS,MAX_SURFACE_RADIUS,R,SECT_HALL_LAND,adjustTargetAvoidSectGates,autoEquipBestRelics,buildNavExcludes,diagLog,ensureCaveState=E.FALLEN_RIFT_CENTER,E.FALLEN_RIFT_MOBS,E.MAX_SURFACE_RADIUS,E.R,E.SECT_HALL_LAND,E.adjustTargetAvoidSectGates,E.autoEquipBestRelics,E.buildNavExcludes,E.diagLog,E.ensureCaveState
local ensureFlight,ensureSmithyState,ensureYellowSpringsState,equipBestGearSet,getChar,getFallenRiftClockInfo,getSectGateVeils,getUnspentSoulTalentPoints,hasFlightClearance,hasLiveFallenRiftBoss=E.ensureFlight,E.ensureSmithyState,E.ensureYellowSpringsState,E.equipBestGearSet,E.getChar,E.getFallenRiftClockInfo,E.getSectGateVeils,E.getUnspentSoulTalentPoints,E.hasFlightClearance,E.hasLiveFallenRiftBoss
local isActivelyTraining,isCavePos,isFallenRiftAllBossesDead,isFallenRiftOpenNow,isFlyingNow,isInCaveNow,isInFallenRiftNow,isInSmithyNow,isInTrialOrBreakthrough,isInsideSectGateVeil=E.isActivelyTraining,E.isCavePos,E.isFallenRiftAllBossesDead,E.isFallenRiftOpenNow,E.isFlyingNow,E.isInCaveNow,E.isInFallenRiftNow,E.isInSmithyNow,E.isInTrialOrBreakthrough,E.isInsideSectGateVeil
local isInsideSectHall,isYellowSpringsPos,leaveStation,lp,rayFloor,runGhostMarketBuyer,runWinterFortuneCycle,safeInvoke,setCombatAirAim,sphereCollidable=E.isInsideSectHall,E.isYellowSpringsPos,E.leaveStation,E.lp,E.rayFloor,E.runGhostMarketBuyer,E.runWinterFortuneCycle,E.safeInvoke,E.setCombatAirAim,E.sphereCollidable
local state,stepCombatAirSteer,touchLoopBeat,travelTo,triggerPrompt,unpackRemoteOk=E.state,E.stepCombatAirSteer,E.touchLoopBeat,E.travelTo,E.triggerPrompt,E.unpackRemoteOk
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
if gD then pcall(gD,"COMBAT","RIFT_ENTER",{ok=true})end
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
if bossUp and fightFn then
equipBestGearSet("Combat",false)pcall(autoEquipBestRelics,"DropLuck",false)local sliceEnd=os.clock()+45
fightFn({mobs={"AscendantBoundHeart","FallenImmortalAscendant","FallenImmortalGeneral"},inCave=false,ignoreGuardDanger=true,ignoreReadiness=true,targetPosition=FALLEN_RIFT_CENTER,gearSet="Combat",text="Fallen Rift Boss: "..tostring(bossId or "Fallen Immortal"),scoreFn=function(m,d)local mid=tostring(m:GetAttribute("MobId")or m.Name)local dist=tonumber(d)or 0
if mid=="AscendantBoundHeart"then return dist-20000 end
if mid=="FallenImmortalAscendant"then return dist-10000 end
if mid=="FallenImmortalGeneral"then return dist-8000 end
return dist
end,},function()if not state.running or(not allowWhenPaused and not state.autoQuest)or not isInFallenRiftNow()or os.clock()>=sliceEnd then
return true
end local stillBoss=hasLiveFallenRiftBoss()return not stillBoss
end,nil)didWork=true
else local minedChaos=false local veinsF=workspace:FindFirstChild("StudioOnly_MiningVeins")if veinsF and R.MiningRequest then local bestV,bestD=nil,math.huge local _,_,hrp=getChar()for _,v in ipairs(veinsF:GetChildren())do local tier=tonumber(v:GetAttribute("Tier"))or 0 local left=tonumber(v:GetAttribute("Left"))or 0 local pr=v:FindFirstChildWhichIsA("ProximityPrompt",true)if tier>=6 and left>0 and pr and pr.Enabled then
 local vp=v:IsA("BasePart")and v.Position or v:GetPivot().Position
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
fightFn({mobs=FALLEN_RIFT_MOBS,inCave=false,ignoreGuardDanger=true,ignoreReadiness=true,targetPosition=FALLEN_RIFT_CENTER,gearSet="Combat",text="Fallen Rift: Hunting Fallen Court",scoreFn=function(m,d)local mid=tostring(m:GetAttribute("MobId")or m.Name)local dist=tonumber(d)or 0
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
 local exS=buildNavExcludes()local fl=rayFloor(targetPos+Vector3.new(0,10,0),-28,exS)if fl and fl.Material~=Enum.Material.Water and landY<fl.Position.Y+3.0 then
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
local function syncReplayDay()local today=os.date("!%Y-%m-%d")if state.replayDate~=today then
state.replayDate=today
state.replayCounts={}state.replayCooldowns={}end
state.replayCounts=type(state.replayCounts)=="table"and state.replayCounts or{}state.replayCooldowns=type(state.replayCooldowns)=="table"and state.replayCooldowns or{}end
local function getReplayCount(bossKey)syncReplayDay()return tonumber(state.replayCounts[bossKey])or 0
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
E.findMySoulBodyPos,E.getNextSoulUpgradeBuy,E.getReplayCount,E.hasActiveSoulGaze,E.isBossReplayReady,E.isSoulDiveSupported,E.isSoulNightNow,E.isSoulNightWorkReady=findMySoulBodyPos,getNextSoulUpgradeBuy,getReplayCount,hasActiveSoulGaze,isBossReplayReady,isSoulDiveSupported,isSoulNightNow,isSoulNightWorkReady
E.needsMoreSoulEssence,E.returnSoulToBody,E.runFallenRiftCycle,E.runSoulCultivationCycle,E.syncReplayDay,E.trySoulShortSnap=needsMoreSoulEssence,returnSoulToBody,runFallenRiftCycle,runSoulCultivationCycle,syncReplayDay,trySoulShortSnap
