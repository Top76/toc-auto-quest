local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local R,Remotes,SEA_Y,buildNavExcludes,clearFlightAttrs,ensureCaveState,firePillPause,getBreakthroughInfoCached,getChar,getDangerMobs=E.R,E.Remotes,E.SEA_Y,E.buildNavExcludes,E.clearFlightAttrs,E.ensureCaveState,E.firePillPause,E.getBreakthroughInfoCached,E.getChar,E.getDangerMobs
local getSelectedPill,invalidateBreakthroughCache,isActivelyTraining,isCavePos,isFlightBusyOrResidual,isInSectBaseNow,isInTrialOrBreakthrough,leaveStation,lp,pillMatchesStat=E.getSelectedPill,E.invalidateBreakthroughCache,E.isActivelyTraining,E.isCavePos,E.isFlightBusyOrResidual,E.isInSectBaseNow,E.isInTrialOrBreakthrough,E.leaveStation,E.lp,E.pillMatchesStat
local rayCollidable,rayFloor,safeInvoke,setFlightWKey,state,syncAutoPausePills,toVec3,touchLoopBeat,travelTo,triggerPrompt=E.rayCollidable,E.rayFloor,E.safeInvoke,E.setFlightWKey,E.state,E.syncAutoPausePills,E.toVec3,E.touchLoopBeat,E.travelTo,E.triggerPrompt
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
and os.clock()-(trial.lastQiFormTry or 0)>=2.0 then
trial.lastQiFormTry=os.clock()pcall(function()R.RequestSkill:FireServer("QiStrengthening","ToggleForm")end)end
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
order=statType=="Physique"and{"FirePill","IcePill","MysticPill","FortunePill"}or{"LightningPill","JadePill","MysticPill","FortunePill"}end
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
end local t=os.clock()local sawStarted=false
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
clearTrialFlightAttrs()task.wait(1.0)local newRealm=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(pathType.."Realm")and lp.Stats[pathType.."Realm"].Value or 0
return newRealm>prevRealm
end
local function isReqUnlocked(curR,curS,curV,reqR,reqS,reqV)reqR=tonumber(reqR)or 0
if curR>reqR then return true end
if curR<reqR then return false end
reqS=tonumber(reqS)if reqS then return curS>=reqS end
reqV=tonumber(reqV)or 0
return reqV<=0 or curV>=reqV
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
 local topY=inCavePart and(part.Position.Y+math.min(h.Y,22))or math.max(part.Position.Y+h.Y+140,520)local botY=part.Position.Y-h.Y-25 local bestPos,bestScore=nil,-math.huge local bestLoosePos,bestLooseScore=nil,-math.huge local skyOffsets={Vector3.zero,Vector3.new(7,0,0),Vector3.new(-7,0,0),Vector3.new(0,0,7),Vector3.new(0,0,-7),}local function evalLocal(lx,lz)local wp=part.CFrame:PointToWorldSpace(Vector3.new(lx,0,lz))
 local hit,hitEx=rayZoneSurface(wp.X,topY,botY,wp.Z,groundEx)if not hit or hit.Normal.Y<0.72 then return end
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
E.ensurePillBuff,E.findQiAreaPart,E.getUnlockedStations,E.hasTrainingTool,E.isCurrentlyInTargetZone,E.isOpenSkyStandable,E.pickFastestStatToFarm,E.resolveZoneStandPos=ensurePillBuff,findQiAreaPart,getUnlockedStations,hasTrainingTool,isCurrentlyInTargetZone,isOpenSkyStandable,pickFastestStatToFarm,resolveZoneStandPos
E.tryBreakthrough=tryBreakthrough
