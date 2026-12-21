local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local HttpService,Players,ProximityPromptService,ReplicatedStorage,RunService=game:GetService("HttpService"),game:GetService("Players"),game:GetService("ProximityPromptService"),game:GetService("ReplicatedStorage"),game:GetService("RunService")
local R,Remotes,buildNavExcludes,clearFlightAttrs,ensureFlight,getChar,getDangerMobs,isActivelyTraining,isCavePos,isFallenRiftPos=E.R,E.Remotes,E.buildNavExcludes,E.clearFlightAttrs,E.ensureFlight,E.getChar,E.getDangerMobs,E.isActivelyTraining,E.isCavePos,E.isFallenRiftPos
local isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough,isInsideSectHall,isNearStuckPocket,isSafeToRestoreCollision,isSectBasePos,isYellowSpringsPos=E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough,E.isInsideSectHall,E.isNearStuckPocket,E.isSafeToRestoreCollision,E.isSectBasePos,E.isYellowSpringsPos
local lp,rayCeiling,rayCollidable,rayFloor,safeInvoke,setCombatAirAim,state,syncAutoPausePills,toVec3,touchLoopBeat=E.lp,E.rayCeiling,E.rayCollidable,E.rayFloor,E.safeInvoke,E.setCombatAirAim,E.state,E.syncAutoPausePills,E.toVec3,E.touchLoopBeat
local unstickAnchor=E.unstickAnchor
local function maybeAutoCaveFlightFloatingSword()if not state.running or not state.autoQuest or not state.autoCaveFlight or state.autoCaveFlightSword==false then return end
if state.evadingDanger or state.bossRecovery or isInTrialOrBreakthrough()then return end local now=os.clock()if state.rushMountUntil~=nil then return end
if lp:GetAttribute("CurrentTrainingStation")~=nil then return end
if not(isInCaveNow()and isFlyingNow())then return end
if lp:GetAttribute("IsAbsoluteZeroDomainGrowing")==true or lp:GetAttribute("IsSoulflameDomainGrowing")==true then return end
if lp:GetAttribute("Skill_FloatingSword_Active")==true or lp:GetAttribute("SwordManifest")==true then return end
if now-(state.lastCaveSwordCheck or 0)<0.35 then return end
state.lastCaveSwordCheck=now
if now<(state._actionBusyUntil or 0)or(state._skillCdUntil and now<(state._skillCdUntil["FloatingSword"]or 0))then return end
if now-(state._fsEndedAt or 0)<11.5 or now-(state.lastSkillUse["FloatingSword"]or 0)<11.5 then return end local _,myHum,hrp=getChar()if not hrp or not myHum or myHum.Health<=0 then return end local curPos=hrp.Position
 local myHp=myHum.MaxHealth local meta=state.skillMeta
if not meta or not meta.owned then
if now-(state.lastSkillMetaFetchAt or 0)>=15 then
state.lastSkillMetaFetchAt=now local okS,sState=safeInvoke(R.GetSkillState,5.5)if okS and type(sState)=="table"then local byId={}for _,s in ipairs(sState.skills or{})do byId[s.id] =s end
state.skillMeta={at=now,raw=sState,byId=byId,owned=sState.ownedSkills or{}}meta=state.skillMeta
end
end
end
if not(meta and meta.owned and meta.owned.FloatingSword)then return end
for _,dg in ipairs(getDangerMobs(nil))do
if isCavePos(dg.pos)or(dg.pos-curPos).Magnitude<=math.max((dg.avoidRad or 195)+90,280)then
return
end
end local w1=workspace:FindFirstChild("World1")local shrines=w1 and w1:FindFirstChild("SpawnShrines")if shrines then
for _,s in ipairs(shrines:GetChildren())do local sp=s:IsA("BasePart")and s.Position or s:GetPivot().Position
if sp and(sp-curPos).Magnitude<=140 then
return
end
end
end local shops=w1 and w1:FindFirstChild("Shops")local pv=shops and shops:FindFirstChild("PillPavilion")local mp=pv and pv:FindFirstChild("Counter")and pv.Counter:FindFirstChild("MerchantPrompt")local mpPos=(mp and mp.Parent and mp.Parent:IsA("BasePart")and mp.Parent.Position)or Vector3.new(-1110,158,672)if(mpPos-curPos).Magnitude<=140 then return end local ms=w1 and w1:FindFirstChild("MobSpawns")
 local am=ms and ms:FindFirstChild("ActiveMobs")if not am then return end local aimPos,bestDist=nil,130
for _,m in ipairs(am:GetChildren())do local mh=m:FindFirstChildOfClass("Humanoid")local mr=m:FindFirstChild("HumanoidRootPart")if mh and mh.Health>0 and mr then local d=(mr.Position-curPos).Magnitude
if d<=bestDist and mh.MaxHealth<=myHp*0.45 then
bestDist=d
aimPos=mr.Position
end
end
end
if not aimPos then return end local gCf=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.castSkillFast
if gCf then
pcall(gCf,"FloatingSword",aimPos)return
end
state.lastSkillUse["FloatingSword"]=os.clock()local dir=aimPos-curPos
dir=dir.Magnitude>0.1 and dir.Unit or hrp.CFrame.LookVector
pcall(function()R.RequestSkill:FireServer("FloatingSword","Cast",{aimOrigin=curPos,aimDirection=dir,targetPosition=aimPos,targetInstance=nil,})end)end
local SHRINE_FALLBACK_POS={MortalOrigin=Vector3.new(-162,115,131),SpiritRoot=Vector3.new(-1135,152,632),SectIsle=Vector3.new(1269,78,-12),YellowSprings=Vector3.new(-25480,527,436),}
local function closeShrinePanel()local pg=lp:FindFirstChild("PlayerGui")local sp=pg and pg:FindFirstChild("ShrinePanel")if sp and sp.Enabled then local ex=sp:FindFirstChild("ExitButton",true)if ex and firesignal then
pcall(function()firesignal(ex.Activated)end)task.wait(0.03)end
if lp:GetAttribute("ShrinePanelOpen")~=nil then local uiEv=ReplicatedStorage:FindFirstChild("UIEvents")local closeAll=uiEv and uiEv:FindFirstChild("CloseAllMenus")if closeAll and closeAll:IsA("BindableEvent")then
pcall(function()closeAll:Fire("__CloseShrine__")end)end
end local tw=os.clock()while sp.Parent and sp.Enabled and os.clock()-tw<0.15 do
task.wait(0.03)end
if sp.Parent and sp.Enabled then
sp.Enabled=false local mainF=sp:FindFirstChild("Main")if mainF and mainF:IsA("GuiObject")then mainF.Visible=false end
end local mb=game:GetService("Lighting"):FindFirstChild("MenuBlur")if mb and mb:GetAttribute("MenuOwner")=="ShrinePanel"then
pcall(function()mb:SetAttribute("MenuOwner",nil)mb.Size=0
mb.Enabled=false
end)end
end
if lp:GetAttribute("ShrinePanelOpen")~=nil then local actR=R.ShrineAction or(ReplicatedStorage:FindFirstChild("Remotes")and ReplicatedStorage.Remotes:FindFirstChild("ShrineAction"))if actR then
pcall(function()actR:InvokeServer("Close")end)end
pcall(function()lp:SetAttribute("ShrinePanelOpen",nil)end)end
end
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
if lp:GetAttribute("SoulProjected")==true then return false end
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
 local fromZone=(curInYS and "YellowSprings")or(curInCave and "NineBendsGrotto")or "Surface"local savedStuds=math.floor(curDist-spawnDist)state.respawnTeleporting=true
state.lastSmartRespawnAt=os.clock()state.statusText=comboTargetId
and string.format("Smart Respawn -> %s -> %s",tostring(spawnId),tostring(comboTargetId))or string.format("Smart Respawn -> %s (-%.0f studs)",tostring(spawnId),curDist-spawnDist)local newChar,newHrp,newHum=nil,nil,nil local conn=lp.CharacterAdded:Connect(function(c)newChar=c
end)state.lastHurtAt=os.clock()pcall(function()hum.Health=0 end)local t0=os.clock()while state.running and os.clock()-t0<12 do
touchLoopBeat()if newChar and newChar.Parent then
newHrp=newChar:FindFirstChild("HumanoidRootPart")newHum=newChar:FindFirstChildOfClass("Humanoid")if newHrp and newHum and newHum.Health>0 then
break
end
end
task.wait(0.05)end
if conn then conn:Disconnect()end local covSec=0
if newChar and newHrp and newHum then local tCov=os.clock()while state.running and lp:GetAttribute("RespawnCovered")==true and os.clock()-tCov<6 do
touchLoopBeat()task.wait(0.05)end
covSec=os.clock()-tCov
end
task.wait(0.15)state.lastSmartRespawnAt=os.clock()state.respawnTeleporting=false
state.statusText=prevStatus local okRespawn=newChar~=nil and newHrp~=nil and newHum~=nil and newHum.Health>0
state.comboShrineTargetId=okRespawn and comboTargetId or nil
do local gDR=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDR then
pcall(gDR,"MOVE","RESPAWN_WARP",{fromZone=fromZone,spawnId=tostring(spawnId or ""),comboId=tostring(comboTargetId or ""),savedStuds=savedStuds,sec=math.floor((os.clock()-t0)*100)/100,covSec=math.floor(covSec*100)/100,ok=okRespawn,reason=okRespawn and "ok"or "timeout",})end
end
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
end local gBr=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.walkSectBaseBridgeRoute
if gBr then
pcall(gBr,false,stopCond)end local exitPos=findSectBaseExitVeilPos()local centerPos=Vector3.new(exitPos.X,exitPos.Y-2,exitPos.Z-46)local throughPos=Vector3.new(exitPos.X,exitPos.Y-2,exitPos.Z+5)local backPos=Vector3.new(exitPos.X,exitPos.Y-2,exitPos.Z-4)local prevStatus=state.statusText
state.statusText="SectBase: Walking out via Mountain Gate..."local t0=os.clock()local lastP,stillAt=nil,t0 local osc=0 local sideSign=1 local detourPt,detourUntil=nil,0 local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude
rp.IgnoreWater=true
while state.running and isInSectBaseNow()and os.clock()-t0<35 do
if stopCond and stopCond()then break end
touchLoopBeat()local ch,hum,hrp=getChar()if not ch or not hum or not hrp or hum.Health<=0 then
task.wait(0.25)continue
end
if hrp.Anchored then pcall(unstickAnchor,hum,hrp)end local nowS=os.clock()local cur=hrp.Position
if not lastP or(cur-lastP).Magnitude>=2.2 then
lastP=cur
stillAt=nowS
end local stalled=(nowS-stillAt>=0.85)hum.WalkSpeed=math.max(hum.WalkSpeed,42)local goal=throughPos
if cur.Z<exitPos.Z-52 and math.abs(cur.X-exitPos.X)>16 then
goal=centerPos
elseif(Vector2.new(cur.X-exitPos.X,cur.Z-exitPos.Z).Magnitude)<=10 then
osc=osc+1
goal=(math.floor(osc/5)%2==1)and backPos or throughPos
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
local DIAG_BLK_RP=RaycastParams.new()DIAG_BLK_RP.FilterType=Enum.RaycastFilterType.Exclude
DIAG_BLK_RP.IgnoreWater=true
local DIAG_BLK_EX={}
local DIAG_BLK_OFF=Vector3.new(0,1.5,0)
local DIAG_BLK_DEF_FWD=Vector3.new(0,0,-9)
local DIAG_BLK_DIRS={DIAG_BLK_DEF_FWD,Vector3.new(8,0,0),Vector3.new(-8,0,0),Vector3.new(0,0,8),Vector3.new(0,0,-8),Vector3.new(0,8,0),}
local function diagSafeStr(v,maxLen)local lim=maxLen or 64
if v==nil then return ""end local s
if type(v)=="table"then local cand=v.message or v.msg or v.reason or v.error or v.err or v.status or v.outcome or v.result
s=(cand~=nil and type(cand)~="table")and tostring(cand)or "table"else
s=tostring(v)end
if #s>lim then return s:sub(1,lim)end
return s
end
local function diagFindBlocker(pos,lookDir)if typeof(pos)~="Vector3"then return nil end local char=lp.Character
 local exN=0
if char then exN+=1;DIAG_BLK_EX[exN]=char end local w1=workspace:FindFirstChild("World1")local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")if am then exN+=1;DIAG_BLK_EX[exN]=am end
DIAG_BLK_EX[exN+1]=nil
DIAG_BLK_EX[exN+2]=nil
DIAG_BLK_RP.FilterDescendantsInstances=DIAG_BLK_EX
DIAG_BLK_DIRS[1]=(lookDir and lookDir.Magnitude>0.1)and(lookDir.Unit*9)or DIAG_BLK_DEF_FWD local origin=pos+DIAG_BLK_OFF local bestName,bestDist=nil,999
for i =1,6 do local hit=workspace:Raycast(origin,DIAG_BLK_DIRS[i],DIAG_BLK_RP)if hit and hit.Instance and hit.Instance.CanCollide and hit.Distance<bestDist then local nm=hit.Instance.Name
if nm~="LocalWaterRunningSupport"and nm~="LocalAirWalkSupport"then
bestDist=hit.Distance local okF,full=pcall(function()return hit.Instance:GetFullName()end)bestName=(okF and full or nm):gsub("^Workspace%.World1%.","W1.")end
end
end
return bestName and string.format("%s (%.1fm)",bestName,bestDist)or nil
end
local function diagInitRingBuffers(d)if type(d.flyTrailBuf)~="table"or #d.flyTrailBuf<10 then
d.flyTrailBuf={}for i =1,10 do
d.flyTrailBuf[i]={t=0,x=0,y=0,z=0,fly=false}end
end
d.flyTrailHead=d.flyTrailHead or 0
d.flyTrailCount=d.flyTrailCount or 0
if type(d.flyToggleBuf)~="table"then d.flyToggleBuf={}end
d.flyToggleHead=d.flyToggleHead or 0
d.flyToggleCount=d.flyToggleCount or 0
end
local diagLog
local function diagEnsureState()if type(state._diag)~="table"then local pMain=diagGetPaths()local initBytes=0
if isfile and readfile then
pcall(function()if isfile(pMain)then local okR,content=pcall(readfile,pMain)if okR and type(content)=="string"then initBytes=#content end
end
end)end
state._diag={startedAt=os.clock(),buf={},lastFlush=os.clock(),fileBytes=initBytes,counts={},hotspots={},recent={},phases={},curPhase=nil,curPhaseAt=os.clock(),lastPos=nil,stillSince=os.clock(),lastIdleLog=0,lastEventText="Ready",dedupAt={},skillStats={},routeStats={},flyTrail={},flyToggles={},lastFlyState=nil,lastLoopLog=0,lastFlapLog=0,lastScorecardAt=os.clock(),lastKpiSnapAt=os.clock(),sessionLogged=false,
startEss=tonumber(lp:GetAttribute("SoulEssence"))or 0,loopRing={},loopRingIdx=0,loopRingN=0,}end local d=state._diag
d.skillStats=d.skillStats or{}d.routeStats=d.routeStats or{}d.flyTrail=d.flyTrail or{}d.flyToggles=d.flyToggles or{}d.loopRing=d.loopRing or{}d.lastScorecardAt=d.lastScorecardAt or os.clock()d.lastKpiSnapAt=d.lastKpiSnapAt or os.clock()diagInitRingBuffers(d)if not d.sessionLogged and not d._emittingSession and diagLog and state.autoDiagLog~=false then
d.sessionLogged=true
d._emittingSession=true local bVer=tostring((getgenv and getgenv().__TocBuildVer)or "dev")local jS0=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")diagLog("SYS","SESSION_START",{ver=bVer,soulStage=tonumber(lp:GetAttribute("SoulStage"))or 0,soulEss=tonumber(lp:GetAttribute("SoulEssence"))or 0,jade=jS0 and tonumber(jS0.Value)or 0,autoJadeRefine=state.autoJadeRefine==true,autoBuySupplies=state.autoBuySupplies==true,
ghostMode=tostring(state.ghostMarketBuyMode or ""),autoBiSForge=state.autoBiSForge==true,dualTask=state.soulDualTask==true,dualPath=state.soulDualTaskPath==true,soulNoclip=state.soulNoclipSnap==true,autoPills=state.autoPills==true,autoPause=state.autoPausePills==true,miningOnly=state.miningOnlyMode==true,statMode=tostring(state.endgameStatMode or "Auto"),})d._emittingSession=false
end
return d
end
local function diagRecordMainLoopMs(ms)if type(ms)~="number"or ms<0 then return end local d=diagEnsureState()
 local idx=(d.loopRingIdx or 0)%60+1
d.loopRingIdx=idx
d.loopRing[idx]=math.floor(ms*100)/100
if(d.loopRingN or 0)<60 then d.loopRingN=(d.loopRingN or 0)+1 end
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
diagLog=function(cat,kind,data)if state.autoDiagLog==false then return end local d=diagEnsureState()
 local now=os.clock()local dk=tostring(cat)..":"..tostring(kind)
 local minGap=(kind=="STUCK_POCKET"and 2.5)or(kind=="SOUL_STUCK"and 3.0)or(kind=="SOUL_RESCUE"and 4.0)or(kind=="PILL_WASTE"and 30.0)or(kind=="TRAVEL_FAIL"and 8.0)or(kind=="TRAVEL_SLOW"and 10.0)or(kind=="IDLE_STALL"and 8.0)or(kind=="FLIGHT_LOOP"and 8.0)or(kind=="FLIGHT_FLAP"and 8.0)or(kind=="SKILL_REJECT"and 4.0)or(kind=="PROMPT_FAIL"and 4.0)or(kind=="MAINT_SLOW"and 10.0)or(kind=="SHOP_STATE"and 30.0)or(kind=="REMOTE_ERR"and 4.0)or(kind=="HEAVY_HIT"and 2.0)or(kind=="LUA_ERR"and 3.0)or 0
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
d.counts._salvageTotal=(d.counts._salvageTotal or 0)+(tonumber(data.count)or 1)elseif kind=="MANA_GUARD"and type(data)=="table"and data.on==false then
d.counts._manaGuardSec=(d.counts._manaGuardSec or 0)+(tonumber(data.sec)or 0)elseif kind=="WASTED_TRIP"and type(data)=="table"then
d.counts._wastedTripSec=(d.counts._wastedTripSec or 0)+(tonumber(data.sec)or 0)elseif kind=="COMBAT_KILL"and type(data)=="table"and data.mob then
d.killStats=d.killStats or{}local ke=d.killStats[data.mob]if not ke then ke={kills=0,secSum=0};d.killStats[data.mob]=ke end
ke.kills+=1
ke.secSum+=(tonumber(data.sec)or 0)end local brief=string.format("[%s] %s (%s%s)",rec.ts,kind,zone,blocker and(" | "..blocker:sub(1,36))or "")d.lastEventText=brief
 local isRoutineOk=(kind=="SESSION_START"or kind=="KPI_SNAPSHOT"or kind=="ACTIVITY_PHASE"or kind=="WARP_OK"or kind=="SOUL_PROJECT"or kind=="SOUL_FERRY_START"or kind=="SOUL_DAY_PROJ_START"or kind=="SOUL_DAY_PROJ_END"or kind=="TRAVEL_LEG"or kind=="SKILL_SCORECARD"or kind=="SHOP_BUY"or kind=="FORGE_CRAFT"or kind=="FORGE_SALVAGE"or kind=="COMBAT_KILL"or kind=="TRAIN_END"or kind=="PATH_UPGRADE"or kind=="PATH_GRIND_END"or kind=="SOUL_DIVE_END"or kind=="SOUL_GAZE_END"or kind=="RIFT_EXIT"or kind=="TRIP_END")
or((kind=="PORTAL_TRANSIT"or kind=="RESPAWN_WARP"or kind=="CHEST_RESULT"or kind=="BREAKTHROUGH"or kind=="SOUL_ECHO"or kind=="SOUL_TRIAL_END"or kind=="BOSS_REPLAY_END")and rec.ok==true)or(kind=="JADE_DELTA"and(tonumber(rec.delta)or 0)>=0)or(kind=="FORGE_REFINE"and(tonumber(rec.jadeUsed)or 0)<=0)if not isRoutineOk then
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
if lp:GetAttribute("InFallenRift")==true then return "FallenRift"end local st=tostring(state.statusText or ""):lower()if st:find("training")or st:find("pre-farming")or st:find("meditating")or st:find("recovering")or st:find("settling")or isActivelyTraining()then return "Train"end
if st:find("fighting")or st:find("boss")or st:find("hunting")or st:find("replay")or st:find("grind:")or state.activeFightMob then return "Boss/Combat"end
if st:find("alchemy")or st:find("cauldron")then return "Alchemy"end
if st:find("smithy")or st:find("forge")or st:find("smelt")or st:find("refine")or st:find("mend")then return "Smithy"end
if st:find("mining")or st:find("vein")or st:find("ore")then return "Mining"end
if st:find("chest")then return "Chests"end
if st:find("merchant")or st:find("ghost")or st:find("winter")or st:find("shop")or st:find("supplies")or st:find("talking")then return "Shops"end
if st:find("gather")or st:find("wood")or st:find("herb")then return "Gather"end
if st:find("soul")then return "Soul"end
if st:find("breakthrough")or st:find("tribulation")or st:find("yanluo")or st:find("path")or st:find("law")or st:find("meridian")or st:find("stele")or st:find("bloodline")or st:find("aptitude")or st:find("root")or st:find("title")or st:find("sect")or st:find("relic")or st:find("awakened")or st:find("evolved")then return "Progression"end
if st:find("heading")or st:find("moving")or st:find("entering")or st:find("returning")or st:find("descending")or st:find("leaving")or st:find("exiting")or st:find("respawn")or st:find("cave")or st:find("yellow springs")or st:find("grotto")or st:find("portal")or st:find("arch")or st:find("shrine")or st:find("void")or st:find("warp")or st:find("crossing")or st:find("waiting")then return "Travel"end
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
diagLog("MOVE","TRAVEL_LEG",{route=rKey,soul=lp:GetAttribute("SoulProjected")==true,sec=math.floor((tonumber(sec)or 0)*10)/10,direct=math.floor(direct),path=math.floor(pLen),effPct=math.floor(eff*100),ok=okT==true,loop=hadLoop==true,})end
end
local function diagLoopPercentiles(d)local n=d and d.loopRingN or 0
if n<=0 then return 0,0 end local tmp={}for i =1,n do tmp[i] =d.loopRing[i]or 0 end
table.sort(tmp)local p50=tmp[math.max(1,math.floor(n*0.50))]or 0 local p95=tmp[math.max(1,math.ceil(n*0.95))]or 0
return math.floor(p50*100)/100,math.floor(p95*100)/100
end
local function diagSampleWatchdog(tickMs)local d=diagEnsureState()local now=os.clock()if type(tickMs)=="number"and tickMs>=0 and(d.loopRingN or 0)==0 then
diagRecordMainLoopMs(tickMs)end local ph=diagClassifyPhase()if state.autoQuest then local stDt=(d.lastSampleAt and(now-d.lastSampleAt)>0 and(now-d.lastSampleAt)<15)and(now-d.lastSampleAt)or 0
if stDt>0 then
d.statusSecs=d.statusSecs or{}local rawSt=tostring(state.statusText or "Idle")local normSt=rawSt:gsub("%(%d+[^%)]*%)","(#%)"):gsub("%d+%.?%d*s","#s"):gsub("%d+m%d+s","#m#s"):sub(1,46)d.statusSecs[normSt]=(d.statusSecs[normSt]or 0)+stDt
end
end
d.lastSampleAt=now
if d.curPhase and d.curPhase~=ph then local dt=now-(d.curPhaseAt or now)d.phases[d.curPhase]=(d.phases[d.curPhase]or 0)+dt
if dt>=4.0 and state.autoDiagLog~=false then
diagLog("SYS","ACTIVITY_PHASE",{phase=d.curPhase,next=ph,sec=math.floor(dt*10)/10})end
d.curPhase=ph
d.curPhaseAt=now
elseif not d.curPhase then
d.curPhase=ph
d.curPhaseAt=now
end local _,hum,hrp=getChar()if state.autoDiagLog~=false and state.autoQuest and hrp and hum and hum.Health>0
and not isActivelyTraining()and not isInTrialOrBreakthrough()and lp:GetAttribute("CurrentTrainingStation")==nil then local stL=tostring(state.statusText or ""):lower()local pgW=lp:FindFirstChild("PlayerGui")local dlgOpen=pgW and pgW:FindFirstChild("Dialogue")and pgW.Dialogue.Enabled==true local busyFadeOrHold=hrp.Anchored or lp:GetAttribute("RespawnCovered")==true
or ProximityPromptService.Enabled==false or dlgOpen or state._inPromptHold==true local isMovingIntent=(not busyFadeOrHold)and(not stL:find("fast travel ready",1,true))and(stL:find("heading")or stL:find("moving")or stL:find("entering")or stL:find("returning")or stL:find("visiting")or stL:find("shrine")or stL:find("crossing")or stL:find("flying")or stL:find("guiding")or stL:find("banishing")or stL:find("chasing"))if isMovingIntent then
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
end local flyNow=isFlyingNow()if d.lastFlyState~=nil and d.lastFlyState~=flyNow then local th=(d.flyToggleHead or 0)%12+1
d.flyToggleHead=th
d.flyToggleBuf[th]=now
if(d.flyToggleCount or 0)<12 then d.flyToggleCount=(d.flyToggleCount or 0)+1 end
end
d.lastFlyState=flyNow local recentToggles=0 local tCnt=d.flyToggleCount or 0
for i =1,tCnt do local tt=d.flyToggleBuf[i]if tt and(now-tt)<=10.0 then recentToggles+=1 end
end local inCombatNow=(state.activeFightMob~=nil)or stL:find("fighting",1,true)~=nil local deliberateToggle=stL:find("mining",1,true)~=nil or stL:find("recovering",1,true)~=nil
if not inCombatNow and not deliberateToggle and recentToggles>=5 and now-(d.lastFlapLog or 0)>=10.0 then
d.lastFlapLog=now
diagLog("MOVE","FLIGHT_FLAP",{pos=hrp.Position,toggles=recentToggles,status=tostring(state.statusText or ""),})state._flightLoopBreakUntil=now+4.0
end
if(isMovingIntent or flyNow)and not inCombatNow then local fHead=(d.flyTrailHead or 0)%10+1
d.flyTrailHead=fHead local slot=d.flyTrailBuf[fHead]local curP=hrp.Position
slot.t=now
slot.x=curP.X
slot.y=curP.Y
slot.z=curP.Z
slot.fly=flyNow
if(d.flyTrailCount or 0)<10 then d.flyTrailCount=(d.flyTrailCount or 0)+1 end local fCnt=d.flyTrailCount or 0 local validN=0 local oldestIdx=nil local startOff=fHead-fCnt+1
for k =0,fCnt-1 do local idx=((startOff+k-1)%10)+1
if now-d.flyTrailBuf[idx].t<=9.5 then
if not oldestIdx then oldestIdx=idx end
validN+=1
end
end
if validN>=6 and oldestIdx and(slot.t-d.flyTrailBuf[oldestIdx].t)>=6.0 then local pathLen,revCnt=0,0 local prevUx,prevUy,prevUz=nil,nil,nil local flySamples=0 local prevS=d.flyTrailBuf[oldestIdx]local curIdx=oldestIdx
for _ =2,validN do
curIdx=(curIdx%10)+1 local curS=d.flyTrailBuf[curIdx]local dx,dy,dz=curS.x-prevS.x,curS.y-prevS.y,curS.z-prevS.z local sl=math.sqrt(dx*dx+dy*dy+dz*dz)pathLen+=sl
if curS.fly then flySamples+=1 end
if sl>=2.5 then local ux,uy,uz=dx/sl,dy/sl,dz/sl
if prevUx and(prevUx*ux+prevUy*uy+prevUz*uz)<-0.35 then
revCnt+=1
end
prevUx,prevUy,prevUz=ux,uy,uz
end
prevS=curS
end local firstS=d.flyTrailBuf[oldestIdx]local ndx,ndy,ndz=slot.x-firstS.x,slot.y-firstS.y,slot.z-firstS.z local netDisp=math.sqrt(ndx*ndx+ndy*ndy+ndz*ndz)local eff=pathLen>1 and(netDisp/pathLen)or 1
if pathLen>=48 and(eff<0.28 or revCnt>=3)and now-(d.lastLoopLog or 0)>=12.0 then
d.lastLoopLog=now local pts={}local stepI=math.max(1,math.floor(validN/5))local pIdx=oldestIdx
for k =1,validN do
if(k-1)%stepI==0 then local ps=d.flyTrailBuf[pIdx]table.insert(pts,string.format("(%d,%d,%d)",math.floor(ps.x),math.floor(ps.y),math.floor(ps.z)))if #pts>=6 then break end
end
pIdx=(pIdx%10)+1
end
diagLog("MOVE","FLIGHT_LOOP",{pos=curP,pathLen=math.floor(pathLen),netDisp=math.floor(netDisp),effPct=math.floor(eff*100),reversals=revCnt,flySamples=flySamples,trail=table.concat(pts,"->"),status=tostring(state.statusText or ""),})state._flightLoopBreakUntil=now+4.5
d.flyTrailCount=0
task.spawn(function()pcall(setCombatAirAim,nil)if isFlyingNow()then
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
d.flyTrailCount=0
end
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
do local abP=lp:FindFirstChild("ActiveBuffs")local runPillName=nil
if abP then
for _,b in ipairs(abP:GetChildren())do
if(tonumber(b:GetAttribute("RemainingTime"))or 0)>0 and b:GetAttribute("Paused")~=true then
runPillName=b.Name
break
end
end
end local trNowP=isActivelyTraining()if trNowP then
d.pillWasteStreak=0
if runPillName then d.pillTrainSec=(d.pillTrainSec or 0)+1
else d.pillNoPillSec=(d.pillNoPillSec or 0)+1 end
elseif runPillName then
d.pillWasteSec=(d.pillWasteSec or 0)+1
d.pillWasteStreak=(d.pillWasteStreak or 0)+1
if d.pillWasteStreak==15 then
diagLog("ECON","PILL_WASTE",{pill=runPillName,sec=d.pillWasteStreak,status=runPillName.." running unpaused while not training ("..tostring(state.statusText or ""):sub(1,32)..")",})end
else
d.pillWasteStreak=0
end
end
if state.autoDiagLog~=false and now-(d.lastKpiSnapAt or 0)>=300 then
d.lastKpiSnapAt=now local upK=math.max(1,now-(d.startedAt or now))local hrsK=upK/3600 local curEssK=tonumber(lp:GetAttribute("SoulEssence"))or 0 local essDeltaK=math.max(0,(d.counts and d.counts._soulEssGain)or(curEssK-(d.startEss or curEssK)))local lp50,lp95=diagLoopPercentiles(d)local cK=d.counts or{}local pTr=d.pillTrainSec or 0 local pTotTr=pTr+(d.pillNoPillSec or 0)local pEff=pTotTr>0 and math.floor((100*pTr)/pTotTr)or 100
diagLog("PERF","KPI_SNAPSHOT",{ver=tostring((getgenv and getgenv().__TocBuildVer)or "dev"),ess=curEssK,essPerHr=math.floor(essDeltaK/math.max(0.01,hrsK)),jade=d.lastJade or 0,jadePerHr=math.floor(((cK._jadeGain or 0)/math.max(0.01,hrsK))*10)/10,killsPerHr=math.floor(((cK.COMBAT_KILL or 0)/math.max(0.01,hrsK))*10)/10,loopP50=lp50,loopP95=lp95,memKB=math.floor(collectgarbage("count")),manaGuardPct=math.floor((100*(cK._manaGuardSec or 0))/upK),
pillEffPct=pEff,pillWasteSec=d.pillWasteSec or 0,})end
diagFlush(false)end
local function diagClear()local d=diagEnsureState()d.buf={}d.counts={}d.hotspots={}d.recent={}d.phases={}d.statusSecs={}d.killStats={}d.skillStats={}d.routeStats={}d.flyTrail={}d.flyToggles={}d.flyTrailCount=0
d.flyToggleCount=0
d.loopRingIdx=0
d.loopRingN=0
d.sessionLogged=false
d.startedAt=os.clock()d.curPhaseAt=os.clock()d.fileBytes=0
d.lastEventText="Cleared"local pMain,pPrev=diagGetPaths()if writefile then
pcall(writefile,pMain,"")end
if delfile and isfile then
pcall(function()if isfile(pPrev)then delfile(pPrev)end end)end
end
do local gEnvD=getgenv and getgenv().__TocEnv
if gEnvD then
gEnvD.diagLog=diagLog
gEnvD.diagFlush=diagFlush
gEnvD.diagClear=diagClear
gEnvD.diagSampleWatchdog=diagSampleWatchdog
gEnvD.diagRecordSkillCast=diagRecordSkillCast
gEnvD.diagRecordSkillReject=diagRecordSkillReject
gEnvD.diagRecordRouteLeg=diagRecordRouteLeg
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
local function getPromptPos(pr)if not pr or not pr.Parent then return nil end
if pr.Parent:IsA("BasePart")then return pr.Parent.Position end
if pr.Parent:IsA("Attachment")then return pr.Parent.WorldPosition end
if pr.Parent:IsA("Model")then return pr.Parent:GetPivot().Position end
return nil
end
local function invokeShrineActionAt(shrineId,shrinePos,prompt,action,arg,stopCond)local actR=R.ShrineAction or Remotes:FindFirstChild("ShrineAction")if not actR then return false,"NoShrineAction"end local _,_,hrp=getChar()if not hrp then return false,"NoChar"end local gEnv=getgenv and getgenv().__TocEnv
 local ttFn=gEnv and gEnv.travelTo local tpFn=gEnv and gEnv.triggerPrompt local usePos=prompt and getPromptPos(prompt)or shrinePos
if usePos and(hrp.Position-usePos).Magnitude>11.2 then
state._shrineNoDash=true local okSt=ttFn and ttFn(usePos+Vector3.new(0,1.5,-3),stopCond,false,true)state._shrineNoDash=nil
if not okSt then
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
return false,"PromptDisabled"end local _,_,hrpF=getChar()
 local pPosF=getPromptPos(pRef)or usePos local fastOpened=false
if fireproximityprompt and hrpF and pPosF and(hrpF.Position-pPosF).Magnitude<=11.4 and not isFlyingNow()then
pcall(fireproximityprompt,pRef)local tf=os.clock()while state.running and lp:GetAttribute("ShrinePanelOpen")~=shrineId and os.clock()-tf<0.55 do
task.wait(0.03)end
fastOpened=(lp:GetAttribute("ShrinePanelOpen")==shrineId)end
if not fastOpened then
if not tpFn or not tpFn(pRef,Vector3.new(0,2,-3.5),true)then
return false,"PromptFailed"end local tw=os.clock()while state.running and lp:GetAttribute("ShrinePanelOpen")~=shrineId and os.clock()-tw<0.9 do
task.wait(0.03)end
end
if lp:GetAttribute("ShrinePanelOpen")~=shrineId then
closeShrinePanel()return false,"PanelNotOpen"end
end local okCall,okSrv,msg=safeInvoke(actR,5.0,action,arg)if okCall and okSrv==true and action=="Travel"then
task.spawn(closeShrinePanel)else
closeShrinePanel()end
return okCall and(okSrv==true),msg
end
local function tryVoidTearFastTravel(dest,stopCond)if not state.autoVoidTear or not state.running or not state.autoQuest then return false end
if lp:GetAttribute("SoulProjected")==true or state.evadingDanger or state.respawnTeleporting or isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true or isInSectBaseNow()then return false end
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
state.statusText="Void Tear Portal -> "..tostring(bestId)local startPos=hrp.Position local startLook=Vector3.new(hrp.CFrame.LookVector.X,0,hrp.CFrame.LookVector.Z)if startLook.Magnitude<0.1 then startLook=Vector3.new(0,0,-1)else startLook=startLook.Unit end local wallExV,groundExV=buildNavExcludes()local function isVoidDirClear(dVec)if rayCollidable(startPos+Vector3.new(0,2.0,0),dVec*14,wallExV)~=nil then return false end
 local flV=rayFloor(startPos+dVec*8.5+Vector3.new(0,5.0,0),-16,groundExV)return flV~=nil and math.abs(flV.Position.Y-startPos.Y)<=7.5
end
if not isVoidDirClear(startLook)then local foundOpen=false
for deg =45,315,45 do local rad=math.rad(deg)local cand=Vector3.new(startLook.X*math.cos(rad)-startLook.Z*math.sin(rad),0,startLook.X*math.sin(rad)+startLook.Z*math.cos(rad)).Unit
if isVoidDirClear(cand)then
startLook=cand
pcall(function()hrp.CFrame=CFrame.lookAt(startPos,startPos+cand*10)end)task.wait(0.06)foundOpen=true
break
end
end
if not foundOpen then
state.statusText=prevStatus
return false
end
end local portalPos,portalFwd=nil,startLook local vtFxConn=nil local vtFxEv=Remotes:FindFirstChild("VoidTearFX")if vtFxEv and vtFxEv:IsA("RemoteEvent")then
vtFxConn=vtFxEv.OnClientEvent:Connect(function(act,cf)if act=="Open"and typeof(cf)=="CFrame"then local p=cf.Position
if(p-startPos).Magnitude<45 then
portalPos=p local lv=Vector3.new(cf.LookVector.X,0,cf.LookVector.Z)if lv.Magnitude>0.1 then portalFwd=lv.Unit end
end
end
end)end local okCall,okSrv=safeInvoke(vtRem,5.0,"Open",bestId)if not okCall or not okSrv then
if vtFxConn then pcall(function()vtFxConn:Disconnect()end)end
state.statusText=prevStatus
return false
end local t0=os.clock()local jumped=false local oscStep=0 local lastFlatD=999
while state.running and state.autoQuest do local elV=os.clock()-t0 local maxV=((portalPos~=nil and lastFlatD<=6.5)or not ProximityPromptService.Enabled)and 5.4 or 3.8
if elV>=maxV then break end
if stopCond and stopCond()then break end
touchLoopBeat()local _,hmN,hrpN=getChar()if not hrpN or not hmN then
if not ProximityPromptService.Enabled and elV<5.4 then
task.wait(0.08)continue
end
break
end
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
lastFlatD=flatD
if tgtP.Y>hrpN.Position.Y+2.5 and flatD<=6.5 then
pcall(function()hmN.Jump=true end)end
if flatD>2.8 then
hmN:MoveTo(Vector3.new(tgtP.X,tgtP.Y,tgtP.Z))else
oscStep=oscStep+1 local sign=((math.floor(oscStep/4)%2)==0)and 1 or-1 local nudge=portalFwd*(sign*2.4)hmN:MoveTo(Vector3.new(tgtP.X+nudge.X,tgtP.Y,tgtP.Z+nudge.Z))end
task.wait(0.08)end
if vtFxConn then pcall(function()vtFxConn:Disconnect()end)end
state.statusText=prevStatus
diagLog("MOVE",jumped and "WARP_OK"or "WARP_MISS",{warp="VoidTear",destId=tostring(bestId),sec=math.floor((os.clock()-t0)*100)/100,portalFound=portalPos~=nil,flatD=math.floor(lastFlatD*10)/10,reason=jumped and "ok"or(portalPos and "not_triggered"or "no_portal"),})return jumped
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
E.SHRINE_FALLBACK_POS,E.adjustTargetAvoidSectGates,E.closeShrinePanel,E.diagClear,E.diagEnsureState,E.diagFlush,E.diagGetPaths,E.diagLog=SHRINE_FALLBACK_POS,adjustTargetAvoidSectGates,closeShrinePanel,diagClear,diagEnsureState,diagFlush,diagGetPaths,diagLog
E.diagLoopPercentiles,E.diagRecordMainLoopMs,E.diagRecordRouteLeg,E.diagRecordSkillCast,E.diagRecordSkillReject,E.diagSafeStr,E.diagSampleWatchdog,E.ensureSectBaseExit=diagLoopPercentiles,diagRecordMainLoopMs,diagRecordRouteLeg,diagRecordSkillCast,diagRecordSkillReject,diagSafeStr,diagSampleWatchdog,ensureSectBaseExit
E.findEscapePoint,E.findSectBaseExitVeilPos,E.getPromptPos,E.getReplayCount,E.getSectGateVeils,E.getShrineCatalog,E.invokeShrineActionAt,E.isBossReplayReady=findEscapePoint,findSectBaseExitVeilPos,getPromptPos,getReplayCount,getSectGateVeils,getShrineCatalog,invokeShrineActionAt,isBossReplayReady
E.isInsideSectGateVeil,E.maybeAutoCaveFlightFloatingSword,E.syncReplayDay,E.trySmartRespawnReturn,E.tryVoidTearFastTravel=isInsideSectGateVeil,maybeAutoCaveFlightFloatingSword,syncReplayDay,trySmartRespawnReturn,tryVoidTearFastTravel
