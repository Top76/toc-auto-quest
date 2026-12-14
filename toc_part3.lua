local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local HttpService,Players,ReplicatedStorage,RunService=game:GetService("HttpService"),game:GetService("Players"),game:GetService("ReplicatedStorage"),game:GetService("RunService")
local R,Remotes,SEA_Y,SHRINE_FALLBACK_POS,clearFlightAttrs,closeShrinePanel,ensureFlight,getChar,getDangerMobs,isActivelyTraining=E.R,E.Remotes,E.SEA_Y,E.SHRINE_FALLBACK_POS,E.clearFlightAttrs,E.closeShrinePanel,E.ensureFlight,E.getChar,E.getDangerMobs,E.isActivelyTraining
local isCavePos,isCrawlZonePos,isFallenRiftPos,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough,isInsideSectHall,isNearStuckPocket=E.isCavePos,E.isCrawlZonePos,E.isFallenRiftPos,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough,E.isInsideSectHall,E.isNearStuckPocket
local isSafeToRestoreCollision,isSectBasePos,isYellowSpringsPos,lp,rayCeiling,rayCollidable,rayFloor,recordStuckPocket,safeInvoke,setCombatAirAim=E.isSafeToRestoreCollision,E.isSectBasePos,E.isYellowSpringsPos,E.lp,E.rayCeiling,E.rayCollidable,E.rayFloor,E.recordStuckPocket,E.safeInvoke,E.setCombatAirAim
local sphereCollidable,state,syncAutoPausePills,toVec3,touchLoopBeat=E.sphereCollidable,E.state,E.syncAutoPausePills,E.toVec3,E.touchLoopBeat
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
end local exitPos=findSectBaseExitVeilPos()local centerPos=Vector3.new(exitPos.X,exitPos.Y-2,exitPos.Z-46)local throughPos=Vector3.new(exitPos.X,exitPos.Y-2,exitPos.Z+5)local backPos=Vector3.new(exitPos.X,exitPos.Y-2,exitPos.Z-4)local prevStatus=state.statusText
state.statusText="SectBase: Walking out via Mountain Gate..."local t0=os.clock()local lastP,stillAt=nil,t0 local osc=0 local sideSign=1 local detourPt,detourUntil=nil,0 local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude
rp.IgnoreWater=true
while state.running and isInSectBaseNow()and os.clock()-t0<35 do
if stopCond and stopCond()then break end
touchLoopBeat()local ch,hum,hrp=getChar()if not ch or not hum or not hrp or hum.Health<=0 then
task.wait(0.25)continue
end local nowS=os.clock()local cur=hrp.Position
if not lastP or(cur-lastP).Magnitude>=2.2 then
lastP=cur
stillAt=nowS
end local stalled=(nowS-stillAt>=0.85)hum.WalkSpeed=math.max(hum.WalkSpeed,42)local goal=throughPos
if cur.Z<exitPos.Z-52 and math.abs(cur.X-exitPos.X)>16 then
goal=centerPos
elseif(Vector2.new(cur.X-exitPos.X,cur.Z-exitPos.Z).Magnitude)<=10 then
osc=osc+1
goal=(osc%4==0)and backPos or throughPos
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
local function diagFindBlocker(pos,lookDir)if typeof(pos)~="Vector3"then return nil end local char=lp.Character
 local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude
rp.IgnoreWater=true local ex={}if char then table.insert(ex,char)end local w1=workspace:FindFirstChild("World1")local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")if am then table.insert(ex,am)end
rp.FilterDescendantsInstances=ex local dirs={lookDir and lookDir.Magnitude>0.1 and(lookDir.Unit*9)or Vector3.new(0,0,-9),Vector3.new(8,0,0),Vector3.new(-8,0,0),Vector3.new(0,0,8),Vector3.new(0,0,-8),Vector3.new(0,8,0),}local bestName,bestDist=nil,999
for _,dv in ipairs(dirs)do local hit=workspace:Raycast(pos+Vector3.new(0,1.5,0),dv,rp)if hit and hit.Instance and hit.Instance.CanCollide and hit.Distance<bestDist then local nm=hit.Instance.Name
if nm~="LocalWaterRunningSupport"and nm~="LocalAirWalkSupport"then
bestDist=hit.Distance local okF,full=pcall(function()return hit.Instance:GetFullName()end)bestName=(okF and full or nm):gsub("^Workspace%.World1%.","W1.")end
end
end
return bestName and string.format("%s (%.1fm)",bestName,bestDist)or nil
end
local function diagEnsureState()if type(state._diag)~="table"then local pMain=diagGetPaths()local initBytes=0
if isfile and readfile then
pcall(function()if isfile(pMain)then local okR,content=pcall(readfile,pMain)if okR and type(content)=="string"then initBytes=#content end
end
end)end
state._diag={startedAt=os.clock(),buf={},lastFlush=os.clock(),fileBytes=initBytes,counts={},hotspots={},recent={},phases={},curPhase=nil,curPhaseAt=os.clock(),lastPos=nil,stillSince=os.clock(),lastIdleLog=0,lastEventText="Ready",dedupAt={},skillStats={},routeStats={},flyTrail={},flyToggles={},lastFlyState=nil,lastLoopLog=0,lastFlapLog=0,lastScorecardAt=os.clock(),}end local d=state._diag
d.skillStats=d.skillStats or{}d.routeStats=d.routeStats or{}d.flyTrail=d.flyTrail or{}d.flyToggles=d.flyToggles or{}d.lastScorecardAt=d.lastScorecardAt or os.clock()return d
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
local function diagLog(cat,kind,data)if state.autoDiagLog==false then return end local d=diagEnsureState()
 local now=os.clock()local dk=tostring(cat)..":"..tostring(kind)local minGap=(kind=="STUCK_POCKET"and 2.5)or(kind=="SOUL_STUCK"and 3.0)or(kind=="TRAVEL_FAIL"and 8.0)or(kind=="TRAVEL_SLOW"and 10.0)or(kind=="IDLE_STALL"and 8.0)or(kind=="FLIGHT_LOOP"and 8.0)or(kind=="FLIGHT_FLAP"and 8.0)or(kind=="SKILL_REJECT"and 4.0)or(kind=="REMOTE_ERR"and 4.0)or(kind=="HEAVY_HIT"and 2.0)or(kind=="LUA_ERR"and 3.0)or 0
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
d.counts._salvageTotal=(d.counts._salvageTotal or 0)+(tonumber(data.count)or 1)end local brief=string.format("[%s] %s (%s%s)",rec.ts,kind,zone,blocker and(" | "..blocker:sub(1,36))or "")d.lastEventText=brief local isRoutineOk=(kind=="ACTIVITY_PHASE"or kind=="WARP_OK"or kind=="SOUL_PROJECT"or kind=="SOUL_FERRY_START"or kind=="TRAVEL_LEG"or kind=="SKILL_SCORECARD"or kind=="SHOP_BUY"or kind=="FORGE_CRAFT"or kind=="FORGE_SALVAGE")
or(kind=="JADE_DELTA"and(tonumber(rec.delta)or 0)>=0)or(kind=="FORGE_REFINE"and(tonumber(rec.jadeUsed)or 0)<=0)if not isRoutineOk then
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
if lp:GetAttribute("InFallenRift")==true then return "FallenRift"end local st=tostring(state.statusText or ""):lower()if st:find("training")or st:find("pre-farming")or isActivelyTraining()then return "Train"end
if st:find("fighting")or st:find("boss")or st:find("hunting")or st:find("replay")or state.activeFightMob then return "Boss/Combat"end
if st:find("smithy")or st:find("forge")or st:find("smelt")or st:find("refine")or st:find("mend")then return "Smithy"end
if st:find("mining")or st:find("vein")or st:find("ore")then return "Mining"end
if st:find("chest")then return "Chests"end
if st:find("merchant")or st:find("ghost")or st:find("winter")or st:find("shop")then return "Shops"end
if st:find("soul")then return "Soul"end
if st:find("heading")or st:find("moving")or st:find("entering")or st:find("returning")or st:find("shrine")or st:find("void")then return "Travel"end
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
diagLog("MOVE","TRAVEL_LEG",{route=rKey,sec=math.floor((tonumber(sec)or 0)*10)/10,direct=math.floor(direct),path=math.floor(pLen),effPct=math.floor(eff*100),ok=okT==true,loop=hadLoop==true,})end
end
local function diagSampleWatchdog()local d=diagEnsureState()local now=os.clock()local ph=diagClassifyPhase()if d.curPhase and d.curPhase~=ph then local dt=now-(d.curPhaseAt or now)d.phases[d.curPhase]=(d.phases[d.curPhase]or 0)+dt
if dt>=4.0 and state.autoDiagLog~=false then
diagLog("SYS","ACTIVITY_PHASE",{phase=d.curPhase,next=ph,sec=math.floor(dt*10)/10})end
d.curPhase=ph
d.curPhaseAt=now
elseif not d.curPhase then
d.curPhase=ph
d.curPhaseAt=now
end local _,hum,hrp=getChar()if state.autoDiagLog~=false and state.autoQuest and hrp and hum and hum.Health>0
and not isActivelyTraining()and not isInTrialOrBreakthrough()and lp:GetAttribute("CurrentTrainingStation")==nil then local stL=tostring(state.statusText or ""):lower()local isMovingIntent=(not stL:find("fast travel ready",1,true))and(stL:find("heading")or stL:find("moving")or stL:find("entering")or stL:find("returning")or stL:find("visiting")or stL:find("shrine")or stL:find("crossing")
or stL:find("flying")or stL:find("guiding")or stL:find("banishing")or stL:find("chasing"))if isMovingIntent then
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
end local flyNow=isFlyingNow()if d.lastFlyState~=nil and d.lastFlyState~=flyNow then
table.insert(d.flyToggles,now)end
d.lastFlyState=flyNow
while #d.flyToggles>0 and now-d.flyToggles[1]>10.0 do
table.remove(d.flyToggles,1)end local inCombatNow=(state.activeFightMob~=nil)or stL:find("fighting",1,true)~=nil local deliberateToggle=stL:find("mining",1,true)~=nil or stL:find("recovering",1,true)~=nil
if not inCombatNow and not deliberateToggle and #d.flyToggles>=5 and now-(d.lastFlapLog or 0)>=10.0 then
d.lastFlapLog=now
diagLog("MOVE","FLIGHT_FLAP",{pos=hrp.Position,toggles=#d.flyToggles,status=tostring(state.statusText or ""),})state._flightLoopBreakUntil=now+4.0
end
if(isMovingIntent or flyNow)and not inCombatNow then
table.insert(d.flyTrail,{t=now,pos=hrp.Position,fly=flyNow})while #d.flyTrail>0 and now-d.flyTrail[1].t>9.5 do
table.remove(d.flyTrail,1)end
if #d.flyTrail>=6 and(d.flyTrail[#d.flyTrail].t-d.flyTrail[1].t)>=6.0 then local pathLen,revCnt=0,0 local prevDir=nil local flySamples=0
for i =2,#d.flyTrail do local seg=d.flyTrail[i].pos-d.flyTrail[i-1].pos local sl=seg.Magnitude
pathLen+=sl
if d.flyTrail[i].fly then flySamples+=1 end
if sl>=2.5 then local u=seg.Unit
if prevDir and prevDir:Dot(u)<-0.35 then
revCnt+=1
end
prevDir=u
end
end local netDisp=(d.flyTrail[#d.flyTrail].pos-d.flyTrail[1].pos).Magnitude local eff=pathLen>1 and(netDisp/pathLen)or 1
if pathLen>=48 and(eff<0.28 or revCnt>=3)and now-(d.lastLoopLog or 0)>=12.0 then
d.lastLoopLog=now local pts={}local stepI=math.max(1,math.floor(#d.flyTrail/5))for k =1,#d.flyTrail,stepI do local p=d.flyTrail[k].pos
table.insert(pts,string.format("(%d,%d,%d)",math.floor(p.X),math.floor(p.Y),math.floor(p.Z)))if #pts>=6 then break end
end
diagLog("MOVE","FLIGHT_LOOP",{pos=hrp.Position,pathLen=math.floor(pathLen),netDisp=math.floor(netDisp),effPct=math.floor(eff*100),reversals=revCnt,flySamples=flySamples,trail=table.concat(pts,"->"),status=tostring(state.statusText or ""),})state._flightLoopBreakUntil=now+4.5
d.flyTrail={}task.spawn(function()pcall(setCombatAirAim,nil)if isFlyingNow()then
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
d.flyTrail={}end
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
diagFlush(false)end
local function diagClear()local d=diagEnsureState()d.buf={}d.counts={}d.hotspots={}d.recent={}d.phases={}d.skillStats={}d.routeStats={}d.flyTrail={}d.flyToggles={}d.startedAt=os.clock()d.curPhaseAt=os.clock()d.fileBytes=0
d.lastEventText="Cleared"local pMain,pPrev=diagGetPaths()if writefile then
pcall(writefile,pMain,"")end
if delfile and isfile then
pcall(function()if isfile(pPrev)then delfile(pPrev)end end)end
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
local function diagBuildSummary()diagFlush(true)local d=diagEnsureState()local now=os.clock()local up=math.max(1,math.floor(now-(d.startedAt or now)))local pMain=diagGetPaths()local szKB=math.floor(((d.fileBytes or 0)/1024)*10)/10 local szStr=szKB>=1024 and string.format("%.2f MB",szKB/1024)or string.format("%.1f KB",szKB)local c=d.counts or{}local lines={
string.format("=== TOC Auto Quest Diagnostics Summary (Uptime: %dm%02ds | File: %s [%s]) ===",math.floor(up/60),up%60,pMain,szStr),string.format("MOVE: Stuck=%d | IdleStall=%d | FlyLoop=%d | FlyFlap=%d | TravelFail=%d | TravelSlow=%d | WarpOK=%d | WarpMiss=%d",c.STUCK_POCKET or 0,c.IDLE_STALL or 0,c.FLIGHT_LOOP or 0,c.FLIGHT_FLAP or 0,c.TRAVEL_FAIL or 0,c.TRAVEL_SLOW or 0,c.WARP_OK or 0,c.WARP_MISS or 0),
string.format("COMBAT: HeavyHit=%d | BossStall=%d | BossRetreat=%d | BossDeath=%d | KiteDrop=%d | RiftEnter=%d | ManaGuard=%d | SkReject=%d",c.HEAVY_HIT or 0,c.BOSS_STALL or 0,c.BOSS_RETREAT or 0,c.BOSS_DEATH or 0,c.AERIAL_KITE_DROP or 0,c.RIFT_ENTER or 0,c.MANA_GUARD or 0,c.SKILL_REJECT or 0),string.format("SOUL: Proj=%d | Guided=%d | Failed=%d | SoulStuck=%d | ReturnRemote=%d | EssGain=+%d",
c.SOUL_PROJECT or 0,c.SOUL_FERRY_OK or 0,c.SOUL_FERRY_FAIL or 0,c.SOUL_STUCK or 0,c.SOUL_RETURN_REMOTE or 0,c._soulEssGain or 0),string.format("ECON: Jade=%d (+%d/-%d) | ShopOK=%d | ShopFail=%d | Craft=%d | Refine=%dok/%dfail | Salvage=%d",(lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value))or 0,c._jadeGain or 0,c._jadeSpent or 0,c.SHOP_BUY or 0,c.SHOP_FAIL or 0,
c.FORGE_CRAFT or 0,c.FORGE_REFINE_OK or 0,c.FORGE_REFINE_FAIL or 0,c._salvageTotal or 0),string.format("SYS: Watchdog=%d | RemoteTimeout=%d | RemoteErr=%d | LuaErr=%d",c.WATCHDOG_RESTART or 0,c.REMOTE_TIMEOUT or 0,c.REMOTE_ERR or 0,c.LUA_ERR or 0),}local phCopy={}local totalPh=0
for k,v in pairs(d.phases or{})do phCopy[k] =v;totalPh+=v end
if d.curPhase then local dt=now-(d.curPhaseAt or now)phCopy[d.curPhase]=(phCopy[d.curPhase]or 0)+dt
totalPh+=dt
end
if totalPh>0 then local pList={}for k,v in pairs(phCopy)do table.insert(pList,{k =k,v =v})end
table.sort(pList,function(a,b)return a.v>b.v end)
 local pParts={}for _,it in ipairs(pList)do
table.insert(pParts,string.format("%s %.0fs (%.0f%%)",it.k,it.v,100*it.v/totalPh))end
table.insert(lines,"PHASES: "..table.concat(pParts," | "))end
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
do local gEnvD=getgenv and getgenv().__TocEnv
if gEnvD then
gEnvD.diagLog=diagLog
gEnvD.diagFlush=diagFlush
gEnvD.diagClear=diagClear
gEnvD.diagBuildSummary=diagBuildSummary
gEnvD.diagSampleWatchdog=diagSampleWatchdog
gEnvD.diagRecordSkillCast=diagRecordSkillCast
gEnvD.diagRecordSkillReject=diagRecordSkillReject
gEnvD.diagRecordRouteLeg=diagRecordRouteLeg
end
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
if state.evadingDanger or state.respawnTeleporting or isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true or isInSectBaseNow()then return false end
if dest and(isFallenRiftPos(dest)or isSectBasePos(dest))then return false end local _,_,_rHrp=getChar()if _rHrp and(isFallenRiftPos(_rHrp.Position)or isSectBasePos(_rHrp.Position))then return false end local destInYS=isYellowSpringsPos(dest)if isInCaveNow()or(isCavePos(dest)and not destInYS)then return false end local vtRem=R.VoidTear or Remotes:FindFirstChild("VoidTear")if not vtRem then return false end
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
state.statusText="Void Tear Portal -> "..tostring(bestId)local startPos=hrp.Position local startLook=Vector3.new(hrp.CFrame.LookVector.X,0,hrp.CFrame.LookVector.Z)if startLook.Magnitude<0.1 then startLook=Vector3.new(0,0,-1)else startLook=startLook.Unit end local portalPos,portalFwd=nil,startLook local vtFxConn=nil local vtFxEv=Remotes:FindFirstChild("VoidTearFX")if vtFxEv and vtFxEv:IsA("RemoteEvent")then
vtFxConn=vtFxEv.OnClientEvent:Connect(function(act,cf)if act=="Open"and typeof(cf)=="CFrame"then local p=cf.Position
if(p-startPos).Magnitude<45 then
portalPos=p local lv=Vector3.new(cf.LookVector.X,0,cf.LookVector.Z)if lv.Magnitude>0.1 then portalFwd=lv.Unit end
end
end
end)end local okCall,okSrv=safeInvoke(vtRem,5.0,"Open",bestId)if not okCall or not okSrv then
if vtFxConn then pcall(function()vtFxConn:Disconnect()end)end
state.statusText=prevStatus
return false
end local t0=os.clock()local jumped=false local oscStep=0
while state.running and state.autoQuest and os.clock()-t0<3.8 do
if stopCond and stopCond()then break end
touchLoopBeat()local _,hmN,hrpN=getChar()if not hrpN or not hmN then break end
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
if flatD>2.8 then
hmN:MoveTo(Vector3.new(tgtP.X,hrpN.Position.Y,tgtP.Z))else
oscStep=oscStep+1 local sign=((math.floor(oscStep/4)%2)==0)and 1 or-1 local nudge=portalFwd*(sign*2.4)hmN:MoveTo(Vector3.new(tgtP.X+nudge.X,hrpN.Position.Y,tgtP.Z+nudge.Z))end
task.wait(0.08)end
if vtFxConn then pcall(function()vtFxConn:Disconnect()end)end
state.statusText=prevStatus
diagLog("MOVE",jumped and "WARP_OK"or "WARP_MISS",{warp="VoidTear",destId=tostring(bestId),sec=math.floor((os.clock()-t0)*100)/100,})return jumped
end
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
or((toDist+180<curDist)and((wantCombo==toShrine.id)or(fromDist<=40 and(curDist-toDist)>=500)or(fromDist<=180 and curDist>=900 and(curDist-(fromDist+toDist))>=700)))if not okGain then return false end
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
diagLog("MOVE",okTravel and "WARP_OK"or "WARP_MISS",{warp="Shrine",fromId=tostring(fromShrine.id),toId=tostring(toShrine.id),msg=(not okTravel and msg)and tostring(msg):sub(1,80)or nil,})return okTravel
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
E.adjustTargetAvoidSectGates,E.analyzePhaseStrategy,E.diagBuildSummary,E.diagClear,E.diagFlush,E.diagLog,E.diagRecordRouteLeg,E.diagRecordSkillCast=adjustTargetAvoidSectGates,analyzePhaseStrategy,diagBuildSummary,diagClear,diagFlush,diagLog,diagRecordRouteLeg,diagRecordSkillCast
E.diagRecordSkillReject,E.diagSampleWatchdog,E.ensureSectBaseExit,E.findEscapePoint,E.findOpenLandingNearRoof,E.getPromptPos,E.getSectGateVeils,E.invokeShrineActionAt=diagRecordSkillReject,diagSampleWatchdog,ensureSectBaseExit,findEscapePoint,findOpenLandingNearRoof,getPromptPos,getSectGateVeils,invokeShrineActionAt
E.isInsideSectGateVeil,E.tryShrineFastTravel,E.trySmartRespawnReturn,E.tryVoidTearFastTravel=isInsideSectGateVeil,tryShrineFastTravel,trySmartRespawnReturn,tryVoidTearFastTravel
