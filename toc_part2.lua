local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local RunService=game:GetService("RunService")
local CAVE_NOQ_CELL,SCAN_ANGLES,SEA_Y,buildNavExcludes,clearFlightAttrs,ensureFlight,getCaveNoQGrid,getChar,getFlightSkillId,isCavePos=E.CAVE_NOQ_CELL,E.SCAN_ANGLES,E.SEA_Y,E.buildNavExcludes,E.clearFlightAttrs,E.ensureFlight,E.getCaveNoQGrid,E.getChar,E.getFlightSkillId,E.isCavePos
local isCrawlZonePos,isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,isInsideSectHall,isYellowSpringsPos,lp,rayCeiling,rayCollidable,rayFloor=E.isCrawlZonePos,E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.isInsideSectHall,E.isYellowSpringsPos,E.lp,E.rayCeiling,E.rayCollidable,E.rayFloor
local setFlightBKey,setFlightWKey,sphereCollidable,state=E.setFlightBKey,E.setFlightWKey,E.sphereCollidable,E.state
local function pickClearApproachPos(originPos,radius,wallExclude,groundExclude,preferredDir)if not originPos then return originPos end
if not wallExclude or not groundExclude then local wEx,gEx=buildNavExcludes()wallExclude=wallExclude or wEx
groundExclude=groundExclude or gEx
end local rad=radius or 3.5 local inCave=isCavePos(originPos)local _,_,hrp=getChar()local toPlayer=hrp and Vector3.new(hrp.Position.X-originPos.X,0,hrp.Position.Z-originPos.Z)or nil local playerUnit=(toPlayer and toPlayer.Magnitude>0.5)and toPlayer.Unit or nil local prefFlat=preferredDir and Vector3.new(preferredDir.X,0,preferredDir.Z)or nil
 local prefUnit=(prefFlat and prefFlat.Magnitude>0.05)and prefFlat.Unit or(playerUnit or Vector3.new(0,0,-1))local baseAng=math.atan2(prefUnit.Z,prefUnit.X)local cardDirs={Vector3.new(3.2,0,0),Vector3.new(-3.2,0,0),Vector3.new(0,0,3.2),Vector3.new(0,0,-3.2)}local bestPos,bestScore=nil,-math.huge
for _,deg in ipairs({0,30,-30,60,-60,90,-90,120,-120,150,-150,180})do local a=baseAng+math.rad(deg)local dir=Vector3.new(math.cos(a),0,math.sin(a))local losBlocked=sphereCollidable(originPos+Vector3.new(0,2.0,0),dir*rad,0.9,wallExclude)~=nil
if not losBlocked then local cx,cz=originPos.X+dir.X*rad,originPos.Z+dir.Z*rad local ch=rayCeiling(Vector3.new(cx,originPos.Y+1.0,cz),30,groundExclude)local probeTop=ch and math.min(originPos.Y+8,ch.Position.Y-1.0)or(originPos.Y+8)local fl=rayFloor(Vector3.new(cx,probeTop,cz),-22,groundExclude)if fl and(not inCave or fl.Position.Y>=475)and(inCave or fl.Position.Y>=SEA_Y-1)and math.abs(fl.Position.Y-originPos.Y)<=7.5 then
 local cand=Vector3.new(cx,fl.Position.Y+2.8,cz)local openSides=0
for _,cd in ipairs(cardDirs)do
if not rayCollidable(cand+Vector3.new(0,0.8,0),cd,wallExclude)then
openSides+=1
end
end local backOpen=not sphereCollidable(cand+Vector3.new(0,0.6,0),dir*6.0,1.0,wallExclude)local skyBonus=(not inCave and rayCeiling(cand,45,groundExclude)==nil)and 22 or 0 local waterPen=(not inCave and fl.Material==Enum.Material.Water)and-40 or 0 local sc=openSides*16+(backOpen and 26 or 0)+skyBonus+waterPen
+dir:Dot(prefUnit)*10+(playerUnit and dir:Dot(playerUnit)*8 or 0)
-math.abs(fl.Position.Y-originPos.Y)*2.0
if sc>bestScore then
bestScore=sc
bestPos=cand
end
end
end
end
if bestPos then return bestPos end local fl0=rayFloor(originPos+Vector3.new(0,6,0),-18,groundExclude)return fl0 and Vector3.new(originPos.X,fl0.Position.Y+2.8,originPos.Z)or(originPos+Vector3.new(0,1.5,0))end
local function getMobPos(mob)if not mob or not mob.Parent then return nil end local r=mob:FindFirstChild("HumanoidRootPart")if r and r:IsA("BasePart")then return r.Position end local okP,piv=pcall(function()return mob:GetPivot().Position end)if okP and typeof(piv)=="Vector3"and piv.Magnitude>0.5 then
return piv
end
return nil
end
local function isGroundInstance(inst)if not inst then return false end local full=inst:GetFullName():lower()for _,k in ipairs({"ground","paving","terrain","floor","grass","rock","cliff","hill","path","road","island"})do
if full:find(k,1,true)then return true end
end
return false
end
local function rescueIfUnderground(refPos)local c,hum,hrp=getChar()if not c or not hum or not hrp or hum.Health<=0 then return false end
if isInCaveNow()or isInsideSectHall(hrp.Position)or isInTrialOrBreakthrough()or isFlyingNow()then
return false
end
if hrp.Anchored or lp:GetAttribute("CurrentTrainingStation")~=nil or lp:GetAttribute("TrainingType")=="RootAwakening"then
return false
end local pos=hrp.Position local _,groundEx=buildNavExcludes()local upHit=rayCollidable(pos+Vector3.new(0,1.5,0),Vector3.new(0,180,0),groundEx)if not upHit then return false end
if refPos~=nil and refPos.Y<upHit.Position.Y-2.0 then
return false
end local flHere=rayFloor(pos+Vector3.new(0,2,0),-12,groundEx)if refPos==nil and flHere and flHere.Material==Enum.Material.Water and(upHit.Position.Y-pos.Y)>=8 then
return false
end local skyHit=rayFloor(Vector3.new(pos.X,upHit.Position.Y+120,pos.Z),-145,groundEx)if not skyHit or skyHit.Position.Y<=pos.Y+2.5 then return false end
if rayCeiling(skyHit.Position+Vector3.new(0,2,0),120,groundEx)~=nil then return false end local groundTrap=isGroundInstance(upHit.Instance)or isGroundInstance(skyHit.Instance)or(refPos~=nil and refPos.Y>=skyHit.Position.Y-6 and(upHit.Position.Y-pos.Y)<=65)if not groundTrap then return false end local saved={}for _,d in ipairs(c:GetDescendants())do
if d:IsA("BasePart")then
saved[d]=d.CanCollide
d.CanCollide=false
end
end
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.CFrame=CFrame.new(pos.X,skyHit.Position.Y+3.6,pos.Z)task.wait(0.06)for part,orig in pairs(saved)do
if part and part.Parent then pcall(function()part.CanCollide=orig end)end
end
hrp.AssemblyLinearVelocity=Vector3.zero
pcall(function()hum:ChangeState(Enum.HumanoidStateType.Landed)hum:MoveTo(hrp.Position)end)return true
end
local function isInWaterForDash(hum,hrp,groundEx)if not hum or not hrp then return true end
if hum:GetState()==Enum.HumanoidStateType.Swimming or hum.FloorMaterial==Enum.Material.Water then
return true
end
if lp:GetAttribute("InWater")==true or lp:GetAttribute("IsSwimming")==true then
return true
end
if hrp.Position.Y<=SEA_Y+4.5 or hum.FloorMaterial==Enum.Material.Air then local fl=rayFloor(hrp.Position+Vector3.new(0,2,0),-12,groundEx)if fl and fl.Material==Enum.Material.Water and(hrp.Position.Y-fl.Position.Y)<=5.5 then
return true
end
end
return false
end
local function getDangerMobs(ignoredMob)if state._portalDangerBypass then return{}end local now=os.clock()
 local cached=state._dangerCache
if cached and cached.ignored==ignoredMob and now-cached.at<0.25 then
return cached.list
end local _,myHum=getChar()local myHp=myHum and myHum.MaxHealth or 100000 local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")local list={}if am then
for _,m in ipairs(am:GetChildren())do
if m~=ignoredMob and m:GetAttribute("RootedInWard")~=true and m:GetAttribute("MobInvulnerable")~=true then local mh=m:FindFirstChildOfClass("Humanoid")local mr=m:FindFirstChild("HumanoidRootPart")if mh and mh.Health>0 and mr then local rank=tostring(m:GetAttribute("MobRank")or "")local ratio=mh.MaxHealth/math.max(1,myHp)if(rank=="SuperBoss"and ratio>1.8)or ratio>3.5 then local inC=m:GetAttribute("MobInCombat")==true local isSup=rank=="SuperBoss"
 local isIdleYanluo=isSup and not inC and m:GetAttribute("MobId")=="YanluoKing"table.insert(list,{mob=m,pos=mr.Position,rank=rank,ratio=ratio,inCombat=inC,avoidRad=isIdleYanluo and 135 or(isSup and(inC and 235 or 195)or(inC and 140 or 115)),criticalRad=isIdleYanluo and 110 or(isSup and(inC and 175 or 130)or 75),})end
end
end
end
end
state._dangerCache={at=now,ignored=ignoredMob,list=list}return list
end
local function baseCombatHealth(hum)local multiplier=math.max(1,tonumber(lp:GetAttribute("ActiveSkillHealthMultiplier"))or 1)return hum.MaxHealth/multiplier,multiplier
end
local function combatResourcesReady(minFrac)local frac=minFrac or 0.25 local stats=lp:FindFirstChild("Stats")for _,pair in ipairs({{"CurrentStamina","MaxStamina"},{"CurrentQiEnergy","MaxQiEnergy"}})do local cur=stats and stats:FindFirstChild(pair[1])local max=stats and stats:FindFirstChild(pair[2])if cur and max and max.Value>0 and cur.Value<max.Value*frac then return false end
end
return true
end
local function getCombatGroundExclude(char,mob)local ex={char,mob}local mapTerrain=workspace:FindFirstChild("Map")and workspace.Map:FindFirstChild("Terrain")if mapTerrain and mapTerrain:FindFirstChild("Trees")then
table.insert(ex,mapTerrain.Trees)end local caveFolder=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("Cave")if caveFolder and caveFolder:FindFirstChild("Foliage")then
table.insert(ex,caveFolder.Foliage)end
return ex
end
local function safeCombatGroundPos(fromPos,wantedXZ,groundEx,wallEx)local floor=rayFloor(wantedXZ+Vector3.new(0,14,0),-42,groundEx)if not floor then return nil end
if isInCaveNow()and floor.Position.Y<480 then return nil end local dest=Vector3.new(wantedXZ.X,floor.Position.Y+3,wantedXZ.Z)
 local origin=Vector3.new(fromPos.X,math.max(fromPos.Y,dest.Y)+1.5,fromPos.Z)local delta=Vector3.new(dest.X-origin.X,0,dest.Z-origin.Z)if delta.Magnitude>1 and rayCollidable(origin,delta,wallEx)then
return nil
end
return dest
end
local function classifyTitleTarget(mob,isBoss)local id=tostring(mob:GetAttribute("MobId")or mob.Name)local style=tostring(mob:GetAttribute("MobCombatStyle")or "")local full=mob:GetFullName()local isSS=full:find("SwordSect",1,true)~=nil
or id=="SwordMasterBao"or id=="GiftedSwordDisciple"or id=="SwordPatriarch"or id:find("SwordDisciple",1,true)~=nil local isBD=id:find("Bandit",1,true)~=nil local isBS=(style=="Beast")return{isBoss=isBoss==true,SwordSect=isSS,Bandit=isBD,Beast=isBS,key=(isBoss and "B:"or "M:")..(isSS and "SS"or isBD and "BD"or isBS and "BS"or "G"),}end
local _combatAirAim=nil
local _combatAirSteerBound=false
local function setCombatAirAim(aimUnit)_combatAirAim=aimUnit
if aimUnit and not _combatAirSteerBound then
_combatAirSteerBound=true
pcall(function()RunService:UnbindFromRenderStep("TocCombatFlightSteer")end)RunService:BindToRenderStep("TocCombatFlightSteer",Enum.RenderPriority.Camera.Value+8,function()if _combatAirAim and state.running and(state.autoQuest or state._manualU1Task or lp:GetAttribute("SoulProjected")==true)and isFlyingNow()then local cam=workspace.CurrentCamera
if cam then local flatAim=Vector3.new(_combatAirAim.X,0,_combatAirAim.Z)local clampedAim=_combatAirAim
if flatAim.Magnitude>0.05 then
clampedAim=Vector3.new(_combatAirAim.X,math.clamp(_combatAirAim.Y,-0.80,0.80),_combatAirAim.Z).Unit
end local cp=cam.CFrame.Position local look=cam.CFrame.LookVector:Lerp(clampedAim,0.65)cam.CFrame=CFrame.lookAt(cp,cp+(look.Magnitude>0.01 and look.Unit or clampedAim))end
end
end)elseif not aimUnit and _combatAirSteerBound then
_combatAirSteerBound=false
pcall(function()RunService:UnbindFromRenderStep("TocCombatFlightSteer")end)pcall(function()setFlightWKey(false)end)end
end
local function isNearStuckPocket(pos)if not pos or not state.stuckPockets then return false end local now=os.clock()for i =#state.stuckPockets,1,-1 do
 local pk=state.stuckPockets[i]if now>=pk.untilAt then
table.remove(state.stuckPockets,i)elseif(pos-pk.pos).Magnitude<=14 then
return true
end
end
return false
end
local function recordStuckPocket(pos)if not pos then return end
state.stuckPockets=state.stuckPockets or{}local now=os.clock()for _,pk in ipairs(state.stuckPockets)do
if(pos-pk.pos).Magnitude<=10 then
pk.untilAt=now+25
return
end
end
table.insert(state.stuckPockets,{pos=pos,untilAt=now+25})if #state.stuckPockets>16 then
table.remove(state.stuckPockets,1)end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"MOVE","STUCK_POCKET",{pos=pos,status=tostring(state.statusText or "")})end
end
local function hasGeometryOverlap(pos,_wallExclude,char,partRad,caveMarginBump,tightTerrain)local c=char or lp.Character
if not pos or not c then return false end local ov=OverlapParams.new()ov.FilterType=Enum.RaycastFilterType.Exclude
 local ex={c}local ms=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")if ms then table.insert(ex,ms)end
ov.FilterDescendantsInstances=ex local probePos=pos+Vector3.new(0,0.6,0)local upperCheckDone,upperCheckHit=false,nil
for _,p in ipairs(workspace:GetPartBoundsInRadius(probePos,partRad or 0.95,ov))do
if p.CanCollide and p.Name~="Terrain"and p.Name~="LocalWaterRunningSupport"and p.Name~="LocalAirWalkSupport"then local topY=p.Position.Y+p.Size.Y*0.5 local isGnd=isGroundInstance(p)if not isGnd and topY>pos.Y-1.15 then
return true
elseif isGnd and topY>pos.Y+0.5 then
if math.max(p.Size.X,p.Size.Y,p.Size.Z)<=20
or rayCollidable(pos+Vector3.new(0,1.5,0),Vector3.new(0,3.5,0),ex)~=nil then
return true
end
if not upperCheckDone then
upperCheckDone=true
upperCheckHit=rayCollidable(pos+Vector3.new(0,140,0),Vector3.new(0,-137.5,0),ex)end
if upperCheckHit and upperCheckHit.Instance==p then
return true
end
end
end
end
do local tPos=pos+Vector3.new(0,1.8,0)local gx,gy,gz=math.floor(tPos.X/4)*4,math.floor(tPos.Y/4)*4,math.floor(tPos.Z/4)*4 local okVox,mats,occ=pcall(function()return workspace.Terrain:ReadVoxels(Region3.new(Vector3.new(gx,gy,gz),Vector3.new(gx+4,gy+4,gz+4)),4)end)if okVox and mats and occ then
 local mat=mats[1]and mats[1][1]and mats[1][1][1]local oVal=occ[1]and occ[1][1]and occ[1][1][1]if mat and mat~=Enum.Material.Air and mat~=Enum.Material.Water and(oVal or 0)>=0.45 then
return true
end
end
end
if isCavePos(pos)then local buckets=getCaveNoQGrid()local arr=buckets and buckets[math.floor(pos.X/CAVE_NOQ_CELL)*65536+math.floor(pos.Z/CAVE_NOQ_CELL)]if arr then
for _,entry in ipairs(arr)do local p=entry.part
if p.Parent and p.CanCollide and(p.Position.Y+entry.hs.Y)>pos.Y-1.15 then local loc=entry.cf:PointToObjectSpace(probePos)local margin=(entry.isShell and-0.8 or 0.85)+(caveMarginBump or 0)if math.abs(loc.X)<=entry.hs.X+margin and math.abs(loc.Y)<=entry.hs.Y+margin and math.abs(loc.Z)<=entry.hs.Z+margin then
return true
end
end
end
end
end local horizReach=tightTerrain and 1.85 or 2.1 local horizHits,terrainHorizHits=0,0
for _,hVec in ipairs({Vector3.new(horizReach,0,0),Vector3.new(-horizReach,0,0),Vector3.new(0,0,horizReach),Vector3.new(0,0,-horizReach)})do local hh=rayCollidable(pos+Vector3.new(0,0.8,0),hVec,ex)if hh then
horizHits+=1
if hh.Instance and hh.Instance:IsA("Terrain")then terrainHorizHits+=1 end
end
end local ceilHit=rayCollidable(pos+Vector3.new(0,0.5,0),Vector3.new(0,2.4,0),ex)if horizHits>=4 or(ceilHit~=nil and horizHits>=3)then
return true
end local topTerrainHit=rayCollidable(pos+Vector3.new(0,4.5,0),Vector3.new(0,-3.5,0),ex)if topTerrainHit and topTerrainHit.Instance and topTerrainHit.Instance:IsA("Terrain")and topTerrainHit.Position.Y>pos.Y+1.1 and terrainHorizHits>=2 then
return true
end
return false
end
local function isTrappedInGeometry(pos,_wallExclude,char)return hasGeometryOverlap(pos,_wallExclude,char,0.95,0,true)end
local function isSafeToRestoreCollision(pos,_wallExclude,char)return not hasGeometryOverlap(pos,_wallExclude,char,1.08,0.2,false)end
local GROTTO_NODES={arch=Vector3.new(-24090,606,-2),altar=Vector3.new(-23992,602,12),entE=Vector3.new(-23964,601,12),galW=Vector3.new(-23824,601,12),galM=Vector3.new(-23796,600,40),galE=Vector3.new(-23698,599,54),galEnd=Vector3.new(-23572,594,68),den=Vector3.new(-23460,594,124),denExit=Vector3.new(-23404,590,180),ramp1=Vector3.new(-23390,576,250),ramp2=Vector3.new(-23376,558,320),coilsN=Vector3.new(-23362,552,376),
coilsM=Vector3.new(-23348,552,432),coilsS=Vector3.new(-23446,552,530),lakeGate=Vector3.new(-23544,542,586),lakeEntry=Vector3.new(-23600,537,628),lakeE=Vector3.new(-23628,536,642),lakeCenter=Vector3.new(-23754,536,648),lakeW=Vector3.new(-23880,528,656),lakeSW=Vector3.new(-23908,528,684),hallApp=Vector3.new(-23936,537,698),hallEntry=Vector3.new(-24062,527,712),stillBreath=Vector3.new(-24104,524,698),hallCenter=Vector3.new(-24146,524,656),
hallWest=Vector3.new(-24230,524,684),hallNW=Vector3.new(-24230,524,656),abyssRamp=Vector3.new(-24300,522,586),abyssTurn=Vector3.new(-24370,516,474),abyssSlope=Vector3.new(-24384,514,432),abyssMid=Vector3.new(-24398,514,320),abyss=Vector3.new(-24398,508,194),abyssSouth=Vector3.new(-24440,514,110),abyssYanluo=Vector3.new(-24468,514,54),springsGate=Vector3.new(-24496.9,518.0,393.2),springsIn=Vector3.new(-25500.0,525.8,420.4),
naiheBridge=Vector3.new(-25600,524,600),hallTenCourts=Vector3.new(-25380,524,703),veiledE=Vector3.new(-23646,541,563),veiled1=Vector3.new(-23716,542,523),veiled2=Vector3.new(-23796,541,523),veiled=Vector3.new(-23866,539,513),veiled4=Vector3.new(-23926,537,563),veiledW=Vector3.new(-23976,532,623),veiledExit=Vector3.new(-24006,529,673),hollowEntry=Vector3.new(-24356,522,726),hollowMid=Vector3.new(-24440,520,824),hollow=Vector3.new(-24524,517,894),
hollowW=Vector3.new(-24622,517,964),coffin=Vector3.new(-24720,512,1062),coffinS=Vector3.new(-24776,511,1132),puppetEntry=Vector3.new(-24776,506,1258),puppet=Vector3.new(-24790,506,1272),}
local function scanBestDirection(cur,dest,wallExclude,groundExclude,prefSide,inCave,prevDir,isFly,skipIdleDanger)local flatGoal=Vector3.new(dest.X-cur.X,0,dest.Z-cur.Z)local flatDist=flatGoal.Magnitude
if flatDist<0.05 then
return Vector3.new(0,0,-1),0,true,false,16,16,false
end local goalDir=flatGoal.Unit local scanDist=inCave
and(isFly and math.min(34,math.max(12,flatDist))or math.min(22,math.max(8,flatDist)))or math.min(isFly and 48 or 24,math.max(8,flatDist))local probeRadius=isFly and 1.4 or 1.15 local waterReady=lp:GetAttribute("Skill_WaterRunning_Active")==true local ceilHere=rayCeiling(cur,18,wallExclude)local ceilRoom=ceilHere and(ceilHere.Position.Y-cur.Y)or 99 local surfCeil=(not inCave)and rayCeiling(cur+Vector3.new(0,1.0,0),32,wallExclude)or nil
 local effCeilRoom=surfCeil and(surfCeil.Position.Y-cur.Y)or ceilRoom local floorProbeTop=math.min(inCave and 5.0 or 12.0,math.max(1.5,effCeilRoom-1.2))local scanDangers=getDangerMobs(nil)local ignoreIdleDanger=skipIdleDanger or isInsideSectHall(cur)or isInsideSectHall(dest)local flatGoalVec=Vector3.new(dest.X-cur.X,0,dest.Z-cur.Z)local scanGoalDir=flatGoalVec.Magnitude>0.5 and flatGoalVec.Unit or Vector3.new(1,0,0)local nRays=#SCAN_ANGLES
 local rays=table.create(nRays)local directClear=true local directLowCurb=false local fwdClr0=scanDist local canFlyOver=false local slideDir=nil
for i,ang in ipairs(SCAN_ANGLES)do local rad=math.rad(ang)local c,s=math.cos(rad),math.sin(rad)local candDir=Vector3.new(goalDir.X*c-goalDir.Z*s,0,goalDir.X*s+goalDir.Z*c)local bodyHit=sphereCollidable(cur+Vector3.new(0,isFly and 2.5 or 2.9,0),candDir*scanDist,probeRadius,wallExclude)local clr=bodyHit and bodyHit.Distance or scanDist local overOpen=false
if not isFly then local kneeHit=rayCollidable(cur+Vector3.new(0,1.35,0),candDir*scanDist,wallExclude)if ang==0 then
directLowCurb=(kneeHit~=nil and(not bodyHit or kneeHit.Distance+2.0<bodyHit.Distance))end
if kneeHit and kneeHit.Distance<clr then local stepRoom=bodyHit and(bodyHit.Distance-kneeHit.Distance)or(scanDist-kneeHit.Distance)if stepRoom<3.5 then
clr=kneeHit.Distance
end
end
end
if clr<scanDist-0.5 and ceilRoom>=(isFly and 9.5 or 7.2)then local overDist=math.min(scanDist,clr+14)local overHit=sphereCollidable(cur+Vector3.new(0,isFly and 6.5 or 5.2,0),candDir*overDist,1.05,wallExclude)if not overHit then
overOpen=true
end
end
if ang==0 then
fwdClr0=clr
directClear=(clr>=scanDist-0.5)canFlyOver=(clr<scanDist-0.5)and overOpen
if bodyHit then local nFlat=Vector3.new(bodyHit.Normal.X,0,bodyHit.Normal.Z)if nFlat.Magnitude>0.1 then local nu=nFlat.Unit local tang=goalDir-nu*goalDir:Dot(nu)if tang.Magnitude>0.12 then
slideDir=tang.Unit
end
end
end
end local probeDist=math.min(10,math.max(3.5,clr-1))local aheadFloor=rayFloor(cur+candDir*probeDist+Vector3.new(0,floorProbeTop,0),inCave and-80 or-90,groundExclude)local floorPenalty=0
if inCave then
if not aheadFloor or aheadFloor.Position.Y<475 then
floorPenalty=-280
elseif not isFly and(isCrawlZonePos(cur+candDir*5,dest)or isCrawlZonePos(Vector3.new(cur.X+candDir.X*probeDist,aheadFloor.Position.Y+3,cur.Z+candDir.Z*probeDist),dest))then
floorPenalty=-280
end
elseif aheadFloor and aheadFloor.Material==Enum.Material.Water and not waterReady and not isFly and cur.Y>SEA_Y+4 then
floorPenalty=-25
end
rays[i]={ang=ang,dir=candDir,clr=clr,eff=overOpen and math.max(clr,math.min(scanDist,clr+10))or clr,floorPenalty=floorPenalty,}end local bestScore=-math.huge local bestDir=goalDir local bestAngle=0 local bestClearance=0 local maxFwdClr=0
for i =1,nRays do local r=rays[i]if math.abs(r.ang)<=88 and r.floorPenalty>=0 and r.eff>maxFwdClr then
maxFwdClr=r.eff
end
end local blockReverse=maxFwdClr>=(isFly and 7.0 or 5.5)for i =1,nRays do local r=rays[i]local left=(i>1 and rays[i-1].floorPenalty>=0)and rays[i-1].eff or r.eff*0.45 local right=(i<nRays and rays[i+1].floorPenalty>=0)and rays[i+1].eff or r.eff*0.45 local smoothClr=0.52*r.eff+0.24*left+0.24*right local alignScore=r.dir:Dot(goalDir)*28 local gDot=r.dir:Dot(scanGoalDir)local backPen=0
if gDot<0 then
if blockReverse then
backPen=(gDot<-0.35)and-90 or-45
elseif gDot<-0.92 then
backPen=-12
end
end local dangerPen=0
if scanDangers and #scanDangers>0 then local candPos=cur+r.dir*20
for _,dg in ipairs(scanDangers)do
if(dest-dg.pos).Magnitude>55 and not(ignoreIdleDanger and not dg.inCombat)then local dNow=Vector2.new(cur.X-dg.pos.X,cur.Z-dg.pos.Z).Magnitude local dNext=Vector2.new(candPos.X-dg.pos.X,candPos.Z-dg.pos.Z).Magnitude
if dNext<dg.avoidRad then
dangerPen+=math.max(0,(dg.avoidRad-dNext)*0.45)+(dNext<dNow and 14 or-6)end
end
end
end local slideBonus=(slideDir and r.dir:Dot(slideDir)>0)and(r.dir:Dot(slideDir)*14)or 0 local momBonus=prevDir and(r.dir:Dot(prevDir)*((blockReverse and gDot<0)and 3 or 12))or 0 local hugBonus=(prefSide~=0 and(r.ang*prefSide>0))and 10 or 0 local straightBonus=(r.ang==0 and r.clr>=scanDist-0.5 and smoothClr>=scanDist*0.72)and 10 or 0 local clrTerm=(r.eff/scanDist)*44+(smoothClr/scanDist)*40 local nearWallPen=(r.clr<4.5)and(-75+r.clr*8)or 0
 local pocketPen=isNearStuckPocket(cur+r.dir*math.min(14,scanDist*0.6))and-85 or 0 local score=clrTerm+nearWallPen+pocketPen+alignScore+slideBonus+momBonus+hugBonus+straightBonus+r.floorPenalty+backPen-dangerPen
if score>bestScore then
bestScore=score
bestDir=r.dir
bestAngle=r.ang
bestClearance=r.clr
end
end
return bestDir,bestAngle,directClear,directLowCurb,bestClearance,fwdClr0,canFlyOver
end
local GRID_DIRS={{1,0},{-1,0},{0,1},{0,-1},{1,1},{1,-1},{-1,1},{-1,-1}}
local function computeGridPath(startPos,destPos,wallExclude,groundExclude,inCave,allowFlyHop)wallExclude=wallExclude or{}groundExclude=groundExclude or{}local flat=Vector3.new(destPos.X-startPos.X,0,destPos.Z-startPos.Z)local totalDist=flat.Magnitude
if totalDist<6 then return nil end local gridFlatDist=Vector2.new(destPos.X-startPos.X,destPos.Z-startPos.Z).Magnitude
 local nearRoof=(not inCave)and gridFlatDist<=90 and(rayCeiling(startPos+Vector3.new(0,1.5,0),110,groundExclude)~=nil
or rayCeiling(destPos+Vector3.new(0,1.5,0),110,groundExclude)~=nil
or(gridFlatDist<=75 and sphereCollidable(startPos+Vector3.new(0,2.8,0),Vector3.new(destPos.X-startPos.X,0,destPos.Z-startPos.Z),1.05,wallExclude)~=nil))local STEP=inCave and 8 or(nearRoof and 4 or(gridFlatDist<=240 and 8 or 16))local gridRad=(STEP==4)and 0.85 or 1.05 local gridDangers=getDangerMobs(nil)local maxSpan=inCave and 360 or 340 local localGoal=totalDist>maxSpan and(startPos+flat.Unit*(maxSpan-30))or destPos
 local gxTarget=math.floor((localGoal.X-startPos.X)/STEP+0.5)local gzTarget=math.floor((localGoal.Z-startPos.Z)/STEP+0.5)local function key(gx,gz)return gx*2001+gz end local function hCost(gx,gz)
 local dx,dz=(gx-gxTarget)*STEP,(gz-gzTarget)*STEP
return math.sqrt(dx*dx+dz*dz)end local startFl=rayFloor(startPos+Vector3.new(0,2.5,0),-14,groundExclude)
 local startY=(startFl and math.abs(startPos.Y-startFl.Position.Y)<=6)and startFl.Position.Y or(startPos.Y-3.0)local goalFl=rayFloor(Vector3.new(localGoal.X,localGoal.Y+2.5,localGoal.Z),-10,groundExclude)local goalTorsoY=(goalFl and math.abs(localGoal.Y-goalFl.Position.Y)<=6.0)and(goalFl.Position.Y+3.0)or localGoal.Y local open={{gx=0,gz=0,x=startPos.X,y=startY,z=startPos.Z,h=99,g=0,f=hCost(0,0)*1.18}}local gScore={[key(0,0)]=0}local cameFrom={}
 local posMap={[key(0,0)]=startPos}local cellCache={}local closed={}local expanded=0 local maxExpand=inCave and 540 or(STEP==4 and 720 or 480)local bestGoalKey=nil local closestKey,closestDist=key(0,0),totalDist
while #open>0 and expanded<maxExpand do local bestIdx=1
for i =2,#open do
if open[i].f<open[bestIdx].f then bestIdx=i end
end local cur=table.remove(open,bestIdx)local ck=key(cur.gx,cur.gz)if not closed[ck]then
closed[ck]=true
expanded=expanded+1 local dToGoal=Vector2.new(cur.x-localGoal.X,cur.z-localGoal.Z).Magnitude
if dToGoal<closestDist then
closestDist=dToGoal
closestKey=ck
end
if dToGoal<=STEP*1.45 then local endFrom=Vector3.new(cur.x,cur.y+3.0,cur.z)local endTo=Vector3.new(localGoal.X,goalTorsoY,localGoal.Z)if(endTo-endFrom).Magnitude<=1.0 or not sphereCollidable(endFrom,endTo-endFrom,gridRad,wallExclude)then
bestGoalKey=ck
break
end
end
for _,d in ipairs(GRID_DIRS)do local ngx,ngz=cur.gx+d[1],cur.gz+d[2]local nk=key(ngx,ngz)if not closed[nk]then local nx=startPos.X+ngx*STEP local nz=startPos.Z+ngz*STEP local cell=cellCache[nk]if cell==nil then local gEx=groundExclude or wallExclude local pTop local ch=rayCeiling(Vector3.new(nx,cur.y+1.0,nz),inCave and 38 or 110,inCave and wallExclude or gEx)if inCave then
pTop=ch and math.min(cur.y+18,ch.Position.Y-1.2)or(cur.y+18)elseif ch then
pTop=math.min(cur.y+10,ch.Position.Y-1.2)else
pTop=math.abs(cur.y-destPos.Y)<=12 and(math.max(cur.y,destPos.Y)+8)or math.max(cur.y+34,destPos.Y+28)end local fl=rayFloor(Vector3.new(nx,pTop,nz),inCave and-85 or-180,groundExclude)if inCave then
if fl and fl.Position.Y>=475 then local inCrawl=isCrawlZonePos(Vector3.new(nx,fl.Position.Y+3,nz),destPos,18)if inCrawl then
cell=false
else local ceilAt=rayCeiling(Vector3.new(nx,fl.Position.Y+1.5,nz),28,wallExclude)local hh=ceilAt and(ceilAt.Position.Y-fl.Position.Y)or 99
cell=(hh>=5.0)and{y=fl.Position.Y,h=hh}or false
end
else
cell=false
end
else local blockedByDanger=false
if gridDangers and #gridDangers>0 and Vector2.new(nx-destPos.X,nz-destPos.Z).Magnitude>42 then
for _,dg in ipairs(gridDangers)do
if dg.rank=="SuperBoss"and Vector2.new(nx-dg.pos.X,nz-dg.pos.Z).Magnitude<math.min(105,dg.criticalRad*0.78)then
blockedByDanger=true
break
end
end
end
if blockedByDanger then
cell=false
else local nY=fl and(fl.Material==Enum.Material.Water and(SEA_Y+3)or fl.Position.Y)or SEA_Y local ceilAt=rayCeiling(Vector3.new(nx,nY+1.5,nz),110,gEx)local hh=ceilAt and(ceilAt.Position.Y-nY)or 99
cell=(hh>=4.8)and{y=nY,h=hh}or false
end
end
cellCache[nk]=cell
end
if cell then local rise=cell.y-cur.y local maxRise=allowFlyHop and 30 or 24
if rise<=maxRise then local fromP=Vector3.new(cur.x,cur.y+3.0,cur.z)local toP=Vector3.new(nx,cell.y+3.2,nz)local blocked=sphereCollidable(fromP,toP-fromP,gridRad,wallExclude)local wpPos=Vector3.new(nx,cell.y+3.5,nz)local flyOverPen=0
if blocked and allowFlyHop and cell.h>=12 and(cur.h or 99)>=12 then local hopY=math.max(cur.y,cell.y)+7.2
if not sphereCollidable(Vector3.new(cur.x,hopY,cur.z),Vector3.new(nx-cur.x,0,nz-cur.z),gridRad,wallExclude)then
blocked=nil
wpPos=Vector3.new(nx,hopY,nz)flyOverPen=5
end
end
if not blocked then local stepLen=(d[1]~=0 and d[2]~=0)and(STEP*1.414)or STEP local slopePen=rise>14 and(rise*2.2)or math.max(0,rise)*0.35 local tightPen=(inCave and cell.h<10)and 6 or 0 local ng=cur.g+stepLen+slopePen+tightPen+flyOverPen
if not gScore[nk]or ng<gScore[nk]then
gScore[nk]=ng
cameFrom[nk]=ck
posMap[nk]=wpPos
table.insert(open,{gx=ngx,gz=ngz,x=nx,y=cell.y,z=nz,h=cell.h,g=ng,f=ng+hCost(ngx,ngz)*1.18})end
end
end
end
end
end
end
end local endKey=bestGoalKey or((closestDist<totalDist*0.72)and closestKey or nil)if not endKey then return nil end local rev={}
 local k=endKey
while k and cameFrom[k]do
table.insert(rev,posMap[k])k=cameFrom[k]end
if #rev==0 then return nil end local rawWps={}for i =#rev,1,-1 do
table.insert(rawWps,rev[i])end
if bestGoalKey then
table.insert(rawWps,localGoal)end
if #rawWps<=2 then return rawWps end local smoothed={rawWps[1]}
 local idx=1
while idx<#rawWps do local a=rawWps[idx]local picked=idx+1
for probe =#rawWps,idx+2,-1 do local b=rawWps[probe]local span=(b-a).Magnitude
if span<=(inCave and 96 or 160)and(not inCave or math.abs(b.Y-a.Y)<=14)then
if not sphereCollidable(a,b-a,gridRad,wallExclude)then
if not inCave then
picked=probe
break
end local mid=(a+b)*0.5 local mfl=rayFloor(mid+Vector3.new(0,6,0),-80,groundExclude)if mfl and mfl.Position.Y>=475 then
picked=probe
break
end
end
end
end
table.insert(smoothed,rawWps[picked])idx=picked
end
return smoothed
end
local GROTTO_EDGES={}do local function addChain(list,closed)for i =1,#list-1 do local a,b=list[i],list[i+1]GROTTO_EDGES[a]=GROTTO_EDGES[a]or{}GROTTO_EDGES[b]=GROTTO_EDGES[b]or{}table.insert(GROTTO_EDGES[a],b)table.insert(GROTTO_EDGES[b],a)end
if closed and #list>=2 then local a,b=list[1],list[2]end
end
addChain({"arch","altar","entE","galW","galM","galE","galEnd","den","denExit","ramp1","ramp2","coilsN","coilsM","coilsS","lakeGate","lakeEntry","lakeE","lakeCenter","lakeW","lakeSW","hallApp","hallEntry","stillBreath","hallCenter","hallNW","abyssRamp","abyssTurn","abyssSlope","abyssMid","abyss","abyssSouth","abyssYanluo"})addChain({"abyssSlope","springsGate","abyssMid"})addChain({"springsIn","naiheBridge","hallTenCourts"})
addChain({"stillBreath","hallWest","hallNW"})addChain({"hallWest","hollowEntry","hollowMid","hollow","hollowW","coffin","coffinS","puppetEntry","puppet"})addChain({"lakeGate","veiledE","veiled1","veiled2","veiled","veiled4","veiledW","veiledExit","hallEntry"})addChain({"veiledExit","hallApp"})end
local function isCaveLegClear(a,b,wallExclude,groundExclude,isFly)local ab=b-a local len=ab.Magnitude
if len<=0.5 then return true end
if len>(isFly and 170 or 140)or math.abs(b.Y-a.Y)>(isFly and 26 or 14)then
return false
end local probeY=isFly and 4.5 or 2.8
if sphereCollidable(a+Vector3.new(0,probeY,0),ab,isFly and 1.35 or 1.05,wallExclude)then
return false
end local gEx=groundExclude or wallExclude local steps=math.clamp(math.ceil(len/(isFly and 24 or 10)),2,isFly and 8 or 16)for i =1,steps-1 do local p=a+ab*(i/steps)local preCl=rayCeiling(p,24,wallExclude)local topY=preCl and math.min(p.Y+12,preCl.Position.Y-1.2)or(p.Y+12)if topY<p.Y-2.0 then return false end local fl=rayFloor(Vector3.new(p.X,topY,p.Z),-46,gEx)if not fl or fl.Position.Y<480 or fl.Position.Y>topY-1.5 then return false end
if not isFly and isCrawlZonePos(Vector3.new(p.X,fl.Position.Y+3,p.Z),b)then return false end
if isFly then local cl=rayCeiling(Vector3.new(p.X,fl.Position.Y+2.0,p.Z),60,wallExclude)if cl and(cl.Position.Y-fl.Position.Y)<6.8 then return false end
end
end
return true
end
local function nearestGrottoNode(pos,wallExclude)local bestId,bestCost=nil,math.huge local wantYS=isYellowSpringsPos(pos)for id,np in pairs(GROTTO_NODES)do
if isYellowSpringsPos(np)==wantYS then local dy=math.abs(np.Y-pos.Y)local d=(np-pos).Magnitude+(dy>20 and dy*12 or 0)if wallExclude and d<=220 then local off=Vector3.new(0,3.5,0)if rayCollidable(pos+off,(np+off)-(pos+off),wallExclude)then
d=d+160
end
end
if d<bestCost then
bestCost=d
bestId=id
end
end
end
return bestId
end
local function computeCaveWaypoints(startPos,destPos,wallExclude,groundExclude,isFly)if not wallExclude or not groundExclude then
wallExclude,groundExclude=buildNavExcludes()end local flat=destPos-startPos
if flat.Magnitude<=170 and isCaveLegClear(startPos,destPos,wallExclude,groundExclude,isFly~=false)then
return{destPos}end
if isYellowSpringsPos(startPos)and isYellowSpringsPos(destPos)then
if isFly~=false then local cruiseY=math.max(startPos.Y,destPos.Y)+12
if flat.Magnitude<=45 then return{destPos}end local midP=Vector3.new((startPos.X+destPos.X)*0.5,cruiseY,(startPos.Z+destPos.Z)*0.5)return{midP,destPos}elseif flat.Magnitude<=140 then
return computeGridPath(startPos,destPos,wallExclude,groundExclude,true,false)or{destPos}end
end
if flat.Magnitude<55 and math.abs(destPos.Y-startPos.Y)<=14 then
return computeGridPath(startPos,destPos,wallExclude,groundExclude,true,isFly~=false)end local sId=nearestGrottoNode(startPos,wallExclude)
 local gId=nearestGrottoNode(destPos,wallExclude)if not sId or not gId or sId==gId then
return computeGridPath(startPos,destPos,wallExclude,groundExclude,true,isFly~=false)end local dist={[sId]=0}
 local prev={}local unvisited={}for id in pairs(GROTTO_NODES)do unvisited[id] =true end
while next(unvisited)do local u,uDist=nil,math.huge
for id in pairs(unvisited)do local d=dist[id]or math.huge
if d<uDist then
uDist=d
u=id
end
end
if not u or u==gId or uDist>=math.huge then break end
unvisited[u]=nil
for _,v in ipairs(GROTTO_EDGES[u]or{})do
if unvisited[v]then local alt=uDist+(GROTTO_NODES[u]-GROTTO_NODES[v]).Magnitude
if alt<(dist[v]or math.huge)then
dist[v]=alt
prev[v]=u
end
end
end
end
if not prev[gId]then return nil end local rev={}
 local curId=gId
while curId do
table.insert(rev,GROTTO_NODES[curId])curId=prev[curId]end local wps={}for i =#rev,1,-1 do
table.insert(wps,rev[i])end local entrySkip=1
for probe =math.min(#wps,4),2,-1 do
if isCaveLegClear(startPos,wps[probe],wallExclude,groundExclude,isFly~=false)then
entrySkip=probe
break
end
end
for _ =1,entrySkip-1 do
table.remove(wps,1)end
if #wps>=1 and(wps[#wps]-destPos).Magnitude<18 then
table.remove(wps,#wps)end
table.insert(wps,destPos)if #wps<=2 then return wps end local pulled={wps[1]}
 local idx=1
while idx<#wps do local pick=idx+1
for probe =math.min(#wps,idx+5),idx+2,-1 do
if isCaveLegClear(wps[idx],wps[probe],wallExclude,groundExclude,isFly~=false)then
pick=probe
break
end
end
table.insert(pulled,wps[pick])idx=pick
end
return pulled
end
local function isRouteSegmentClear(a,b,wallExclude,groundExclude,inCave)local ab=b-a local len=ab.Magnitude
if len<=0.5 then return true end local maxLen=inCave and 240 or 260
if len>maxLen then return false end local maxDy=inCave and 14 or 16
if math.abs(b.Y-a.Y)>maxDy then return false end
if rayCollidable(a+Vector3.new(0,2.0,0),ab,wallExclude)or rayCollidable(a+Vector3.new(0,4.2,0),ab,wallExclude)then
return false
end local gEx=groundExclude or wallExclude local samples=math.clamp(math.ceil(len/(inCave and 9 or 14)),2,inCave and 28 or 12)local prevY=a.Y-3
for i =1,samples-1 do local t=i/samples local p=a+ab*t local rayTop=p.Y+(inCave and 4.5 or 6.5)local rayDepth=inCave and-24 or-26 local fl=rayFloor(Vector3.new(p.X,rayTop,p.Z),rayDepth,gEx)if not fl then
return false
end
if inCave and(fl.Position.Y<480 or isCrawlZonePos(Vector3.new(p.X,fl.Position.Y+3,p.Z),b))then
return false
end
if not inCave and fl.Position.Y<=SEA_Y+0.5 and a.Y>SEA_Y+3 and b.Y>SEA_Y+3 then
return false
end
if math.abs(fl.Position.Y-prevY)>(inCave and 9 or 11)then
return false
end
prevY=fl.Position.Y
end
return true
end
local function isFlightSegmentClear(a,b,wallExclude,groundExclude,inCave)local ab=b-a local len=ab.Magnitude
if len<=0.5 then return true end local maxLen=inCave and 180 or 320
if len>maxLen then return false end
if inCave and math.abs(b.Y-a.Y)>32 then return false end local gEx=groundExclude or wallExclude
if not inCave then
return rayCollidable(a+Vector3.new(0,5,0),ab,wallExclude)==nil
end local samples=math.clamp(math.ceil(len/30),2,7)local minClearHeight=999
for i =0,samples do local p=a+ab*(i/samples)local preCeil=rayCeiling(p,24,wallExclude)local topY=preCeil and math.min(p.Y+14,preCeil.Position.Y-1.2)or(p.Y+14)if topY<p.Y-2.0 then
return false
end local fl=rayFloor(Vector3.new(p.X,topY,p.Z),-90,gEx)if not fl or fl.Position.Y<475 or fl.Position.Y>topY-1.5 then
return false
end local fy=fl.Position.Y local cl=rayCeiling(Vector3.new(p.X,fy+2.0,p.Z),95,wallExclude)if cl then local h=cl.Position.Y-fy
if h<6.8 then return false end
if h<minClearHeight then minClearHeight=h end
end
end local offY=math.min(5.0,math.max(2.6,minClearHeight*0.45))if sphereCollidable(a+Vector3.new(0,offY,0),ab,1.1,wallExclude)then
if minClearHeight<12 or sphereCollidable(a+Vector3.new(0,math.min(8.5,minClearHeight-3.2),0),ab,1.1,wallExclude)then
return false
end
end
return true
end
local function handleFlightLandOrDismount(cur,root,hm,landDest,isFinalLeg,inCave,wallExclude,groundExclude,flyCtx,now,finalFlatDist,horizSpd,toFinal)local wantFid=getFlightSkillId(inCave)local dismountOnly=(inCave and not state.autoCaveFlight)or(not inCave and not state.autoFlight)or(wantFid~=nil and lp:GetAttribute("Skill_"..wantFid.."_Active")~=true)or isInTrialOrBreakthrough()if dismountOnly then
clearFlightAttrs()flyCtx.landingMode=false
hm:MoveTo(cur)if not flyCtx.dismountPending and now-flyCtx.lastFlightToggle>0.85 then
flyCtx.lastFlightToggle=now
flyCtx.dismountPending=true
task.spawn(function()pcall(function()ensureFlight(false)end)flyCtx.dismountPending=false
end)end
return true,nil
end
if flyCtx.keepFlying and wantFid=="Flight"and not dismountOnly then
if finalFlatDist<=(inCave and 14 or 22)then
lp:SetAttribute("FlightBoostHeld",nil)setFlightBKey(false)local toDir=finalFlatDist>0.2 and toFinal.Unit or Vector3.zero
if finalFlatDist>8 then
setFlightWKey(true)hm:MoveTo(Vector3.new(landDest.X,cur.Y,landDest.Z))else
setFlightWKey(false)hm:MoveTo(cur)end
if cur.Y<landDest.Y-2.5 then
lp:SetAttribute("FlightUpHeld",true)lp:SetAttribute("FlightDownHeld",nil)elseif cur.Y>landDest.Y+4.0 then
lp:SetAttribute("FlightUpHeld",nil)lp:SetAttribute("FlightDownHeld",true)else
lp:SetAttribute("FlightUpHeld",nil)lp:SetAttribute("FlightDownHeld",nil)end
return true,(finalFlatDist>4 and toDir or nil)end
return false,nil
end local rushing=state.rushMountUntil and now<state.rushMountUntil local enterRadius=inCave and 16 or math.clamp(horizSpd*0.16+18,rushing and 24 or 28,46)local exitRadius=inCave and 42 or 115 local canStartLand=(isFinalLeg or not inCave)and finalFlatDist<=enterRadius
if canStartLand and not inCave and cur.Y<landDest.Y-10 then local roofBlock=rayCeiling(cur,math.min(90,(landDest.Y-cur.Y)+4),groundExclude)if roofBlock then
canStartLand=false
end
end
if flyCtx.landingMode then
if finalFlatDist>exitRadius then
flyCtx.landingMode=false
flyCtx.landingEnteredAt=0
flyCtx.hoverDescendSince=0
flyCtx.landingStallSince=0
flyCtx.landingMinY=nil
if finalFlatDist>165 then
flyCtx.landingCommitted=false
end
elseif not inCave and cur.Y<landDest.Y-12 then local roofBlock=rayCeiling(cur,math.min(90,(landDest.Y-cur.Y)+4),groundExclude)if roofBlock then
flyCtx.landingMode=false
flyCtx.landingEnteredAt=0
flyCtx.landingCommitted=false
flyCtx.hoverDescendSince=0
flyCtx.landingStallSince=0
flyCtx.landingMinY=nil
end
end
elseif canStartLand then
flyCtx.landingMode=true
flyCtx.landingEnteredAt=now
flyCtx.landingCommitted=true
flyCtx.vertCmd=0
end
if not flyCtx.landingMode then
return false,nil
end
lp:SetAttribute("FlightBoostHeld",nil)local vAll=root.AssemblyLinearVelocity local vFlat=Vector3.new(vAll.X,0,vAll.Z)local toDir=finalFlatDist>0.2 and toFinal.Unit or Vector3.zero local cam=workspace.CurrentCamera local camFlat=cam and Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z)or Vector3.zero local camDir=camFlat.Magnitude>0.05 and camFlat.Unit or(toDir.Magnitude>0.05 and toDir or Vector3.new(0,0,-1))
 local desiredClosing=(finalFlatDist<=5.0)and 0 or math.clamp((finalFlatDist-3.5)*3.2,12,inCave and 65 or 115)local wantVel=toDir*desiredClosing local dv=wantVel-vFlat local alongCam=dv:Dot(camDir)if alongCam<-14 or(finalFlatDist<=6.5 and horizSpd>14 and vFlat:Dot(camDir)>8)then
setFlightBKey(true)hm:MoveTo(cur)elseif finalFlatDist>5.5 and alongCam>10 and camDir:Dot(toDir)>0.45 then
setFlightBKey(false)setFlightWKey(true)hm:MoveTo(Vector3.new(landDest.X,cur.Y,landDest.Z))else
setFlightBKey(false)setFlightWKey(false)hm:MoveTo(finalFlatDist>4.5 and Vector3.new(landDest.X,cur.Y,landDest.Z)or cur)end local usingFlight=(lp:GetAttribute("Skill_Flight_Active")==true)local rawCollideEx=wallExclude or groundExclude local below=rayFloor(cur+Vector3.new(0,2,0),-26,inCave and groundExclude or rawCollideEx)local floorUnder=below and below.Position.Y or nil
 local onHighSurface=(not inCave)and floorUnder~=nil and(floorUnder>landDest.Y+5.0)local predDriftT=math.clamp(math.max(0,cur.Y-landDest.Y)/38,0.12,0.50)local predDropPos=cur+Vector3.new(vAll.X,0,vAll.Z)*predDriftT local predBelow=(not inCave)and(horizSpd>10 or flyCtx.roofedDest)and rayFloor(predDropPos+Vector3.new(0,2,0),-math.max(28,cur.Y-landDest.Y+12),rawCollideEx)or nil
 local predHighSurface=(not inCave)and predBelow~=nil and(predBelow.Position.Y>landDest.Y+5.0)local dropSpan=cur.Y-(landDest.Y+2.2)local directDropBlocked=(dropSpan>4.0)and(rayCollidable(cur,Vector3.new(0,-dropSpan,0),inCave and groundExclude or rawCollideEx)~=nil)local dropClear=(not onHighSurface)and(not predHighSurface)and(not directDropBlocked)local needDismount=false
if not inCave then
if flyCtx.roofedDest then
needDismount=dropClear and(cur.Y>=landDest.Y-3.5)and((finalFlatDist<=13.5 and cur.Y<=landDest.Y+13.5 and(horizSpd<=38 or finalFlatDist<=6.5))or(finalFlatDist<=14.5 and cur.Y<=landDest.Y+9.5 and horizSpd<=48))elseif usingFlight then
needDismount=dropClear and(cur.Y>=landDest.Y-3.5)and((finalFlatDist<=14.5 and cur.Y<=landDest.Y+28 and(horizSpd<=65 or finalFlatDist<=8.0))or(finalFlatDist<=20 and cur.Y<=landDest.Y+11.5 and horizSpd<=78))else
needDismount=dropClear and(cur.Y>=landDest.Y-3.5)and(finalFlatDist<=14 and cur.Y<=landDest.Y+14 and horizSpd<=58)end
else
needDismount=(finalFlatDist<=13 and cur.Y<=landDest.Y+9.5 and horizSpd<=55)or(floorUnder~=nil and finalFlatDist<=16 and cur.Y<=floorUnder+6.5 and math.abs(floorUnder-landDest.Y)<=10)end local slideDir=nil
if not inCave and(onHighSurface or directDropBlocked)and not needDismount then
if finalFlatDist>4.5 then
slideDir=toDir
else
for _,sr in ipairs({14,26,40})do
for deg =0,315,45 do local rad=math.rad(deg)local sd=Vector3.new(math.cos(rad),0,math.sin(rad))local cand=cur+sd*sr local cFl=rayFloor(cand+Vector3.new(0,4,0),-60,rawCollideEx)if cFl and cFl.Position.Y<=landDest.Y+5.0 and rayCollidable(cand,Vector3.new(0,-math.max(8,cur.Y-cFl.Position.Y-2.5),0),rawCollideEx)==nil then
slideDir=sd
break
end
end
if slideDir then break end
end
slideDir=slideDir or toDir
end
setFlightBKey(false)setFlightWKey(true)hm:MoveTo(cur+slideDir*16)elseif not inCave and predHighSurface and not needDismount then
setFlightWKey(false)setFlightBKey(true)hm:MoveTo(cur)end local holdTol=inCave and 5.0 or(usingFlight and 8.5 or 7.0)local predLandY=cur.Y+vAll.Y*0.12
if not needDismount and onHighSurface and floorUnder and cur.Y<floorUnder+9.0 then
lp:SetAttribute("FlightUpHeld",true)lp:SetAttribute("FlightDownHeld",nil)elseif not needDismount and cur.Y<landDest.Y-4.5 and predLandY<landDest.Y+1.0 then
lp:SetAttribute("FlightUpHeld",true)lp:SetAttribute("FlightDownHeld",nil)elseif not needDismount and cur.Y>landDest.Y+holdTol then
lp:SetAttribute("FlightUpHeld",nil)if flyCtx.hoverDescendSince==0 then flyCtx.hoverDescendSince=now end local safeDownNow=not onHighSurface
lp:SetAttribute("FlightDownHeld",safeDownNow and true or nil)if not flyCtx.landingMinY or cur.Y<=flyCtx.landingMinY-1.8 then
flyCtx.landingMinY=cur.Y
flyCtx.landingStallSince=now
end local closeToGround=(not inCave)and(not onHighSurface)and dropClear and floorUnder~=nil and(cur.Y<=floorUnder+9.0 and cur.Y<=landDest.Y+(flyCtx.roofedDest and 14 or 22))local nearHeightStalled=(not onHighSurface)and dropClear and(cur.Y<=landDest.Y+(flyCtx.roofedDest and 15 or 28))and(now-flyCtx.hoverDescendSince>1.1)
 local vertStalled=(not onHighSurface)and dropClear and flyCtx.landingStallSince>0 and(now-flyCtx.landingStallSince>(horizSpd>75 and 0.85 or(inCave and 0.55 or 0.62)))local hardTimeout=(not onHighSurface)and((now-flyCtx.hoverDescendSince)>((not dropClear)and 4.5 or(inCave and 1.8 or 2.6)))if onHighSurface and(now-flyCtx.hoverDescendSince)>3.5 then
flyCtx.landingMode=false
flyCtx.landingCommitted=false
flyCtx.hoverDescendSince=0
flyCtx.landingStallSince=0
flyCtx.landingMinY=nil
elseif closeToGround or nearHeightStalled or vertStalled or hardTimeout then
needDismount=true
end
else
flyCtx.landingStallSince=0
flyCtx.landingMinY=nil
lp:SetAttribute("FlightUpHeld",nil)lp:SetAttribute("FlightDownHeld",nil)if not onHighSurface and dropClear and finalFlatDist<=38 and(flyCtx.landingEnteredAt or 0)>0 and(now-flyCtx.landingEnteredAt)>=2.2 then
needDismount=true
end
end
if needDismount and not flyCtx.dismountPending and now-flyCtx.lastFlightToggle>0.55 then
clearFlightAttrs()flyCtx.landedOnce=true
flyCtx.landedAt=now
flyCtx.lastFlightToggle=now
flyCtx.dismountPending=true
task.spawn(function()pcall(function()ensureFlight(false)end)flyCtx.dismountPending=false
end)end
return true,slideDir or(finalFlatDist>4.0 and toDir or nil)end
local function evalFlightVertical(cur,rawDir,probeAhead,activeTarget,landDest,finalFlatDist,inCave,wallHit,wallExclude,groundExclude,flyCtx,now)local floorHere,floorAhead,floorMid,safeFloor,cruiseY=SEA_Y,SEA_Y,SEA_Y,SEA_Y,cur.Y local headroom,maxSafeY=999,9999
if inCave then local slopeY=math.clamp(activeTarget.Y-cur.Y,-24,24)local midXZ=cur+rawDir*(probeAhead*0.48)local aheadXZ=cur+rawDir*probeAhead local chHit=rayCeiling(cur,110,wallExclude)local chY=chHit and chHit.Position.Y or nil local topHere=chY and math.min(cur.Y+5,chY-1.2)or(cur.Y+5)local gHere=rayFloor(Vector3.new(cur.X,topHere,cur.Z),-160,groundExclude)floorHere=(gHere and gHere.Position.Y>=475)and gHere.Position.Y or activeTarget.Y
 local yMidEst=cur.Y+slopeY*0.45 local cmHit=rayCeiling(Vector3.new(midXZ.X,yMidEst,midXZ.Z),110,wallExclude)or rayCeiling(Vector3.new(midXZ.X,cur.Y,midXZ.Z),110,wallExclude)local cmY=cmHit and cmHit.Position.Y or nil local topMid=cmY and math.min(yMidEst+8,cmY-1.2)or(yMidEst+8)local gMid=rayFloor(Vector3.new(midXZ.X,topMid,midXZ.Z),-160,groundExclude)if(not gMid or gMid.Position.Y<475)and math.abs(topMid-(cur.Y+6))>2 then
 local altTopM=cmY and math.min(cur.Y+6,cmY-1.2)or(cur.Y+6)gMid=rayFloor(Vector3.new(midXZ.X,altTopM,midXZ.Z),-160,groundExclude)end
floorMid=(gMid and gMid.Position.Y>=475)and gMid.Position.Y or floorHere
if not cmY or cmY<floorMid+2.5 then local cm2=rayCeiling(Vector3.new(midXZ.X,floorMid+2.0,midXZ.Z),110,wallExclude)if cm2 then cmY=cm2.Position.Y end
end local yAheadEst=cur.Y+slopeY*0.85 local caHit=rayCeiling(Vector3.new(aheadXZ.X,yAheadEst,aheadXZ.Z),110,wallExclude)or rayCeiling(Vector3.new(aheadXZ.X,cur.Y,aheadXZ.Z),110,wallExclude)local caY=caHit and caHit.Position.Y or nil local topAhead=caY and math.min(yAheadEst+10,caY-1.2)or(yAheadEst+10)local gAhead=rayFloor(Vector3.new(aheadXZ.X,topAhead,aheadXZ.Z),-160,groundExclude)
if(not gAhead or gAhead.Position.Y<475)and math.abs(topAhead-(floorMid+10))>2 then local altTopA=caY and math.min(floorMid+10,caY-1.2)or(floorMid+10)gAhead=rayFloor(Vector3.new(aheadXZ.X,altTopA,aheadXZ.Z),-160,groundExclude)end
floorAhead=(gAhead and gAhead.Position.Y>=475)and gAhead.Position.Y or floorMid
if not caY or caY<floorAhead+2.5 then local ca2=rayCeiling(Vector3.new(aheadXZ.X,floorAhead+2.0,aheadXZ.Z),110,wallExclude)if ca2 then caY=ca2.Position.Y end
end
safeFloor=math.max(floorHere,floorMid,floorAhead)local hHere=(chY or 999)-floorHere local hMid=(cmY or 999)-floorMid local hAhead=(caY or 999)-floorAhead
headroom=math.min(hHere,hMid,hAhead)if hHere<5.8 then
if flyCtx.lowHeadroomSince==0 then flyCtx.lowHeadroomSince=now end
if now-flyCtx.lowHeadroomSince>0.65 and not flyCtx.dismountPending and now-flyCtx.lastFlightToggle>0.85 then
clearFlightAttrs()flyCtx.lastFlightToggle=now
flyCtx.dismountPending=true
task.spawn(function()pcall(function()ensureFlight(false)end)flyCtx.dismountPending=false
end)return floorHere,safeFloor,floorMid,floorAhead,headroom,maxSafeY,cur.Y,true
end
else
flyCtx.lowHeadroomSince=0
end local hereMin=floorHere+(hHere>=14 and 4.8 or 3.6)local hereCeilCap=chY and(chY-3.6)or(floorHere+18)local midCeilCap=cmY and(cmY-3.6)or(floorMid+18)local aheadCeilCap=caY and(caY-3.8)or(floorAhead+18)local midDesired=(hMid<14)and(floorMid+math.max(3.8,hMid*0.44))or math.clamp(math.max(floorMid+6.0,activeTarget.Y+3.5),floorMid+4.8,math.max(floorMid+4.8,math.min(midCeilCap,floorMid+11.5)))local aheadDesired=(hAhead<14)
and(floorAhead+math.max(3.8,hAhead*0.44))or math.clamp(math.max(floorAhead+6.0,activeTarget.Y+3.5),floorAhead+4.8,math.max(floorAhead+4.8,math.min(aheadCeilCap,floorAhead+11.5)))local desiredY
if floorAhead<floorHere-1.5 then
hereMin=floorHere+3.6
maxSafeY=math.max(hereMin,math.min(hereCeilCap,midCeilCap,floorHere+14))desiredY=math.min(midDesired,aheadDesired+3.0)elseif floorAhead>floorHere+1.5 then
maxSafeY=math.max(hereMin,math.min(hereCeilCap,math.max(floorHere,floorMid)+14))desiredY=math.max(midDesired,aheadDesired)else local levelMin=safeFloor+(headroom>=14 and 4.8 or 3.6)hereMin=math.max(hereMin,levelMin)local ceilMin=math.min(hereCeilCap,midCeilCap,aheadCeilCap)maxSafeY=math.max(hereMin,math.min(ceilMin,safeFloor+14))desiredY=(headroom<14)and(safeFloor+math.max(3.8,headroom*0.44))
or math.clamp(math.max(safeFloor+6.2,activeTarget.Y+3.5),hereMin,math.max(hereMin,math.min(ceilMin,safeFloor+11.5)))end
if wallHit and((chY or 999)-cur.Y)>8.5 and(wallHit.Distance or 99)<22 then
desiredY=math.max(desiredY,cur.Y+4.0)end
cruiseY=math.clamp(desiredY,hereMin,math.max(hereMin,maxSafeY))else
flyCtx.lowHeadroomSince=0 local surfCeilHere=rayCeiling(cur+Vector3.new(0,1.0,0),110,groundExclude)local surfCeilMid=rayCeiling(cur+Vector3.new(rawDir.X*(probeAhead*0.5),1.0,rawDir.Z*(probeAhead*0.5)),110,groundExclude)local surfCeilAhead=rayCeiling(cur+Vector3.new(rawDir.X*math.min(probeAhead,18),1.0,rawDir.Z*math.min(probeAhead,18)),110,groundExclude)local surfCeilMin=9999
if surfCeilHere then
surfCeilMin=surfCeilHere.Position.Y
for _,ch in ipairs({surfCeilMid,surfCeilAhead})do
if ch and ch.Position.Y<surfCeilMin then
surfCeilMin=ch.Position.Y
end
end
elseif surfCeilMid and surfCeilAhead then local midTopClear=rayCeiling(surfCeilMid.Position+Vector3.new(0,14,0),90,groundExclude)==nil local aheadTopClear=rayCeiling(surfCeilAhead.Position+Vector3.new(0,14,0),90,groundExclude)==nil
if not(midTopClear and aheadTopClear)then
surfCeilMin=math.min(surfCeilMid.Position.Y,surfCeilAhead.Position.Y)end
end local underCeiling=(surfCeilHere~=nil)or(surfCeilMin<9999 and(surfCeilMin-cur.Y)<32)local topProbeY=underCeiling and math.min(cur.Y+24,surfCeilMin-1.2)or math.max(cur.Y+260,landDest.Y+220)local probeSpan=underCeiling and-140 or-520 local gAhead=rayFloor(Vector3.new(cur.X+rawDir.X*probeAhead,topProbeY,cur.Z+rawDir.Z*probeAhead),probeSpan,groundExclude)
 local gMid=rayFloor(Vector3.new(cur.X+rawDir.X*(probeAhead*0.5),topProbeY,cur.Z+rawDir.Z*(probeAhead*0.5)),probeSpan,groundExclude)local gHere=rayFloor(Vector3.new(cur.X,topProbeY,cur.Z),probeSpan,groundExclude)floorAhead=gAhead and gAhead.Position.Y or SEA_Y
floorMid=gMid and gMid.Position.Y or SEA_Y
floorHere=gHere and gHere.Position.Y or SEA_Y
safeFloor=math.max(floorAhead,floorMid,floorHere,SEA_Y)if underCeiling and surfCeilMin<9999 then
headroom=surfCeilMin-cur.Y
maxSafeY=surfCeilMin-4.0 local minHover=(surfCeilMin-floorHere>=11.5)and(floorHere+7.2)or(floorHere+5.6)local capMax=math.max(minHover,maxSafeY)local desiredSurfY=(finalFlatDist>95)and math.min(maxSafeY,math.max(cur.Y,floorHere+14))or math.min(landDest.Y+8,maxSafeY)cruiseY=math.clamp(math.max(minHover,desiredSurfY),minHover,capMax)else
if surfCeilMin<9999 then
headroom=math.min(headroom,surfCeilMin-cur.Y)maxSafeY=math.min(maxSafeY,surfCeilMin-4.0)end
if flyCtx.keepFlying then
cruiseY=math.clamp(math.max(landDest.Y+2,safeFloor+8,SEA_Y+8.5),safeFloor+6,math.min(maxSafeY,math.max(landDest.Y+30,safeFloor+65)))elseif flyCtx.landingCommitted and finalFlatDist<=125 then local lowTarget=math.max(landDest.Y+8.0,floorHere+7.5,SEA_Y+8.5)cruiseY=surfCeilMin<9999 and math.min(lowTarget,maxSafeY)or lowTarget
else local farProbe=math.min(165,math.max(probeAhead+16,finalFlatDist*0.55))local gFar=(finalFlatDist>65)and rayFloor(Vector3.new(cur.X+rawDir.X*farProbe,topProbeY,cur.Z+rawDir.Z*farProbe),probeSpan,groundExclude)or nil local peakFloor=math.max(safeFloor,gFar and gFar.Position.Y or SEA_Y)local clearBuf=math.clamp(finalFlatDist*0.14,24,68)local highCruise=math.max(peakFloor+clearBuf,landDest.Y+math.min(48,clearBuf),SEA_Y+22)
for _,dg in ipairs(getDangerMobs(state.activeFightMob))do
if dg.rank=="SuperBoss"then local dCur=Vector2.new(cur.X-dg.pos.X,cur.Z-dg.pos.Z).Magnitude local midX,midZ=(cur.X+landDest.X)*0.5,(cur.Z+landDest.Z)*0.5 local dMid=Vector2.new(midX-dg.pos.X,midZ-dg.pos.Z).Magnitude
if dCur<dg.avoidRad or dMid<dg.avoidRad then
highCruise=math.max(highCruise,dg.pos.Y+195)end
end
end
if surfCeilMin<9999 then
highCruise=math.min(highCruise,maxSafeY)end local lowTarget=math.max(landDest.Y+12.0,floorHere+7.5,SEA_Y+8.5)local refHigh=math.max(highCruise,cur.Y)local dropNeeded=math.max(0,refHigh-lowTarget)local diveBand=math.clamp(dropNeeded*1.45+34,95,950)if finalFlatDist>diveBand then
cruiseY=highCruise
else local lowStart=18 local t=math.clamp((finalFlatDist-lowStart)/math.max(1,diveBand-lowStart),0,1)local glideY=lowTarget+math.max(0,refHigh-lowTarget)*(t ^ 1.08)local minTerrainClear=(finalFlatDist>36)and(safeFloor+14)or math.max(floorHere+7.5,SEA_Y+8.5)cruiseY=math.max(glideY,minTerrainClear)if surfCeilMin<9999 then
cruiseY=math.min(cruiseY,maxSafeY)end
end
end
end
end
flyCtx.lastHeadroom=headroom
return floorHere,safeFloor,floorMid,floorAhead,headroom,maxSafeY,cruiseY,false
end
local function stepFlightControl(cur,root,hm,activeTarget,landDest,isFinalLeg,inCave,wallExclude,groundExclude,flyCtx)local now=os.clock()local toFinal=Vector3.new(landDest.X-cur.X,0,landDest.Z-cur.Z)local finalFlatDist=toFinal.Magnitude local horizSpd=Vector3.new(root.AssemblyLinearVelocity.X,0,root.AssemblyLinearVelocity.Z).Magnitude
 local handled,earlyAim=handleFlightLandOrDismount(cur,root,hm,landDest,isFinalLeg,inCave,wallExclude,groundExclude,flyCtx,now,finalFlatDist,horizSpd,toFinal)if handled then return earlyAim end
flyCtx.hoverDescendSince=0 local toActive=Vector3.new(activeTarget.X-cur.X,0,activeTarget.Z-cur.Z)local activeFlatDist=toActive.Magnitude local rawDir=activeFlatDist>0.05 and toActive.Unit or Vector3.new(0,0,-1)local probeAhead=inCave and math.min(34,math.max(10,activeFlatDist*0.85))or math.min(48,math.max(12,activeFlatDist*0.65))
 local wallHit=sphereCollidable(cur+Vector3.new(0,inCave and 2.5 or 3.5,0),rawDir*probeAhead,inCave and 1.35 or 1.55,wallExclude)local floorHere,safeFloor,floorMid,floorAhead,headroom,maxSafeY,cruiseY,ceilAborted=evalFlightVertical(cur,rawDir,probeAhead,activeTarget,landDest,finalFlatDist,inCave,wallHit,wallExclude,groundExclude,flyCtx,now)if ceilAborted then return nil end local flyDir=rawDir
 local pauseForward=false local canFlyOver=false local escActive=flyCtx.escapeTarget~=nil and now<(flyCtx.escapeUntil or 0)if escActive then local toEsc=flyCtx.escapeTarget-cur local escFlat=Vector3.new(toEsc.X,0,toEsc.Z)if toEsc.Magnitude<=3.0 then
flyCtx.escapeTarget=nil
flyCtx.escapeUntil=0
escActive=false
else
if escFlat.Magnitude>0.5 then flyDir=escFlat.Unit end local minEscY=floorHere+3.8
cruiseY=inCave and math.clamp(flyCtx.escapeTarget.Y,minEscY,math.max(minEscY,maxSafeY))or flyCtx.escapeTarget.Y
flyCtx.prevDir=flyDir
end
end
if not escActive and(wallHit or(activeFlatDist>(inCave and 12 or 10)and(now-(flyCtx.lastScanT or 0)>=0.10))or headroom<24)then
if inCave and(wallHit or now-(flyCtx.lastScanT or 0)>=0.10)then
flyCtx.lastScanT=now local scanDir,scanAng,_,_,scanClr,fwdClr,overOk=scanBestDirection(cur,activeTarget,wallExclude,groundExclude,flyCtx.prefSide,true,flyCtx.prevDir,true)flyCtx.lastScanDir=scanDir
flyCtx.lastScanAng=scanAng
flyCtx.lastScanClr=scanClr
flyCtx.lastFwdClr=fwdClr
flyCtx.lastOverOk=overOk
elseif not inCave then
flyCtx.lastScanT=now local scanDir,scanAng,_,_,scanClr,fwdClr,overOk=scanBestDirection(cur,activeTarget,wallExclude,groundExclude,flyCtx.prefSide,false,flyCtx.prevDir,true)flyCtx.lastScanDir=scanDir
flyCtx.lastScanAng=scanAng
flyCtx.lastScanClr=scanClr
flyCtx.lastFwdClr=fwdClr
flyCtx.lastOverOk=overOk
end local scanDir=flyCtx.lastScanDir or rawDir local scanAng=flyCtx.lastScanAng or 0 local scanClr=flyCtx.lastScanClr or probeAhead local fwdClr=flyCtx.lastFwdClr or probeAhead
canFlyOver=flyCtx.lastOverOk==true
if inCave then
if canFlyOver and headroom>=11 then
cruiseY=math.min(maxSafeY,math.max(cruiseY,cur.Y+6.0))flyDir=scanDir
elseif scanClr>=12 then
flyDir=scanDir
if flyCtx.prefSide==0 and math.abs(scanAng)>=12 then
flyCtx.prefSide=(scanAng>0)and 1 or-1
end
elseif fwdClr<9 and scanClr<9 and(maxSafeY-cur.Y)>=4.0 then
pauseForward=true
else
flyDir=scanDir
end
else local underRoof=headroom<26 or maxSafeY<cur.Y+12
if wallHit and(wallHit.Distance or 99)<26 then
if scanClr>=(underRoof and 12 or 22)and math.abs(scanAng)<=(underRoof and 140 or 92)then
flyDir=scanDir
elseif underRoof then
flyDir=scanDir
else
pauseForward=true
end
else
flyDir=scanDir
end
end
if not wallHit then
flyCtx.clearSteps=(flyCtx.clearSteps or 0)+1
if flyCtx.clearSteps>8 then flyCtx.prefSide=0 end
else
flyCtx.clearSteps=0
end
elseif inCave and flyCtx.lastScanDir and(now-(flyCtx.lastScanT or 0)<0.14)and activeFlatDist>12 then
flyDir=flyCtx.lastScanDir
canFlyOver=flyCtx.lastOverOk==true
elseif inCave then
flyCtx.clearSteps=(flyCtx.clearSteps or 0)+1
if flyCtx.clearSteps>8 then flyCtx.prefSide=0 end
end
flyCtx.prevDir=flyDir local velY=root.AssemblyLinearVelocity.Y local usingFlight=(lp:GetAttribute("Skill_Flight_Active")==true)local alreadyBoosting=(lp:GetAttribute("IsFlightBoosting")==true)local leadT=usingFlight and(alreadyBoosting and(inCave and 0.18 or 0.22)or 0.14)or 0.11 local predY=cur.Y+velY*leadT local errY=cruiseY-cur.Y local predErrY=cruiseY-predY local descPredY=cur.Y+math.min(0,velY)*0.20 local canSafeDescend
if not usingFlight then
canSafeDescend=true
elseif inCave then
canSafeDescend=(descPredY-floorHere)>=7.5 and(cur.Y-floorHere)>=6.8
else local rawBelow=rayFloor(cur+Vector3.new(0,1.5,0),-22,wallExclude)local rawFloorY=math.max(floorHere,rawBelow and rawBelow.Position.Y or SEA_Y,SEA_Y)canSafeDescend=(descPredY-rawFloorY)>=7.5 and(cur.Y-rawFloorY)>=7.2
end local canRiseSurf=headroom>=9.5 and cur.Y<maxSafeY-3.5 local nearLanding=(not inCave)and isFinalLeg and(finalFlatDist<=55 or flyCtx.landingCommitted==true)local climbingOver=(not inCave)and canRiseSurf and not flyCtx.landingCommitted and((now<flyCtx.forceClimbUntil)or(wallHit~=nil and pauseForward)or((not nearLanding)and finalFlatDist>60 and cur.Y<math.min(cruiseY-10,safeFloor+26)and math.max(floorAhead,floorMid)>cur.Y-4))
 local blockUpNearLand=(nearLanding and wallHit==nil and cur.Y>math.max(floorHere+5.0,landDest.Y+5.0))or(flyCtx.landingCommitted==true and cur.Y>=landDest.Y-3.5)local surfBoostCruise=(not inCave)and alreadyBoosting and usingFlight local upOn=inCave and(alreadyBoosting and 5.0 or 3.2)or(surfBoostCruise and 24.0 or 5.5)local upOff=inCave and(alreadyBoosting and 1.8 or 1.2)or(surfBoostCruise and 8.0 or 2.0)local prevVert=flyCtx.vertCmd or 0
 local wantUp=(prevVert==1)and(predErrY>upOff)or(predErrY>upOn)local wantDn=(prevVert==-1)and(predErrY<-upOff)or(predErrY<-upOn)if inCave and cur.Y>maxSafeY-0.5 then
flyCtx.vertCmd=canSafeDescend and-1 or 0
elseif(not blockUpNearLand)and(climbingOver or(inCave and(pauseForward or canFlyOver))or wantUp)and(not inCave or cur.Y<maxSafeY-1.1)then
flyCtx.vertCmd=1
elseif wantDn and canSafeDescend then
flyCtx.vertCmd=-1
else
flyCtx.vertCmd=0
end
lp:SetAttribute("FlightUpHeld",flyCtx.vertCmd==1 and true or nil)lp:SetAttribute("FlightDownHeld",flyCtx.vertCmd==-1 and true or nil)if pauseForward then
lp:SetAttribute("FlightBoostHeld",nil)if horizSpd>22 then
setFlightBKey(true)else
setFlightBKey(false)end
setFlightWKey(false)hm:MoveTo(cur)return nil
end local alignDot=flyDir:Dot(rawDir)local boostBlocked=wallHit~=nil
if not inCave and wallHit~=nil and alignDot<0.999 then
boostBlocked=sphereCollidable(cur+Vector3.new(0,3.5,0),flyDir*probeAhead,1.55,wallExclude)~=nil
end local wantBoost=false
if not escActive and lp:GetAttribute("DangerNoBoost")~=true and not state.evadingDanger and not flyCtx.landingMode then
if inCave then local hasMoreWps=not isFinalLeg local caveMinDist=alreadyBoosting and 24 or 30 local caveActiveMin=(alreadyBoosting and hasMoreWps)and 12 or(hasMoreWps and 16 or 22)local caveMaxAng=alreadyBoosting and 32 or 24 local caveMinAlign=alreadyBoosting and 0.82 or 0.86 local caveMinClr=alreadyBoosting and 18 or 22
wantBoost=(not wallHit)and(alignDot>=caveMinAlign)and(activeFlatDist>caveActiveMin)and(finalFlatDist>caveMinDist)and(headroom>=9.0)and((flyCtx.lastFwdClr or 34)>=caveMinClr)and(math.abs(flyCtx.lastScanAng or 0)<=caveMaxAng)else local surfAlignMin=alreadyBoosting and 0.78 or 0.86
if not boostBlocked and alignDot>=surfAlignMin then local surfStartDist=(errY<-35)and 88 or 110 local surfHoldDist=(horizSpd>235)and 58 or 48 local distOk=alreadyBoosting and(finalFlatDist>surfHoldDist)or(finalFlatDist>surfStartDist)local altOk=(cur.Y>=safeFloor+11)or(errY>8 and headroom>=20)wantBoost=distOk and altOk
end
end
end
lp:SetAttribute("FlightBoostHeld",wantBoost and true or nil)if wantBoost and alreadyBoosting and usingFlight then
setFlightBKey(false)setFlightWKey(false)elseif nearLanding and not wantBoost and horizSpd>math.clamp(finalFlatDist*2.5,36,125)then
if horizSpd>math.clamp(finalFlatDist*3.2,55,165)then
setFlightBKey(true)else
setFlightBKey(false)setFlightWKey(false)end
else
setFlightBKey(false)setFlightWKey(true)end local steerLen=math.min(35,math.max(10,activeFlatDist))hm:MoveTo(Vector3.new(cur.X+flyDir.X*steerLen,cur.Y,cur.Z+flyDir.Z*steerLen))local pitchY
if(wantBoost or alreadyBoosting)and usingFlight then local dampErrY=cruiseY-(cur.Y+velY*(inCave and 0.12 or 0.18))local rawSlope=dampErrY/math.max(activeFlatDist,24)if math.abs(dampErrY)>(inCave and 4.5 or 8.0)and math.abs(rawSlope)>0.06 then local mag=math.clamp(0.36+math.abs(rawSlope)*0.48,0.36,0.82)pitchY=(rawSlope>=0 and 1 or-1)*mag
else
pitchY=0
end
else
pitchY=math.clamp(errY/math.max(activeFlatDist,12),-0.62,0.62)end
return Vector3.new(flyDir.X,pitchY,flyDir.Z).Unit
end
local function syncReplayDay()local today=os.date("!%Y-%m-%d")if state.replayDate~=today then
state.replayDate=today
state.replayCounts={}state.replayCooldowns={}end
state.replayCounts=type(state.replayCounts)=="table"and state.replayCounts or{}state.replayCooldowns=type(state.replayCooldowns)=="table"and state.replayCooldowns or{}end
local function getReplayCount(bossKey)syncReplayDay()return tonumber(state.replayCounts[bossKey])or 0
end
local function getPromptPos(pr)if not pr or not pr.Parent then return nil end
if pr.Parent:IsA("BasePart")then return pr.Parent.Position end
if pr.Parent:IsA("Attachment")then return pr.Parent.WorldPosition end
if pr.Parent:IsA("Model")then return pr.Parent:GetPivot().Position end
return nil
end
E.GROTTO_NODES,E.baseCombatHealth,E.classifyTitleTarget,E.combatResourcesReady,E.computeCaveWaypoints,E.computeGridPath,E.getCombatGroundExclude,E.getDangerMobs=GROTTO_NODES,baseCombatHealth,classifyTitleTarget,combatResourcesReady,computeCaveWaypoints,computeGridPath,getCombatGroundExclude,getDangerMobs
E.getMobPos,E.getPromptPos,E.getReplayCount,E.isFlightSegmentClear,E.isInWaterForDash,E.isNearStuckPocket,E.isRouteSegmentClear,E.isSafeToRestoreCollision=getMobPos,getPromptPos,getReplayCount,isFlightSegmentClear,isInWaterForDash,isNearStuckPocket,isRouteSegmentClear,isSafeToRestoreCollision
E.isTrappedInGeometry,E.pickClearApproachPos,E.recordStuckPocket,E.rescueIfUnderground,E.safeCombatGroundPos,E.scanBestDirection,E.setCombatAirAim,E.stepFlightControl=isTrappedInGeometry,pickClearApproachPos,recordStuckPocket,rescueIfUnderground,safeCombatGroundPos,scanBestDirection,setCombatAirAim,stepFlightControl
E.syncReplayDay=syncReplayDay
