local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local HttpService,ReplicatedStorage=game:GetService("HttpService"),game:GetService("ReplicatedStorage")
local CAVE_GALLERY_POS,CHEST_TIER_DEFS,MAX_SURFACE_RADIUS,R,Remotes,SEA_Y,WORLD_CENTER,autoEquipBestTitle,buildNavExcludes,diagEnsureState=E.CAVE_GALLERY_POS,E.CHEST_TIER_DEFS,E.MAX_SURFACE_RADIUS,E.R,E.Remotes,E.SEA_Y,E.WORLD_CENTER,E.autoEquipBestTitle,E.buildNavExcludes,E.diagEnsureState
local diagFlush,diagGetPaths,diagLog,diagLoopPercentiles,ensureCaveState,finishDialogue,getChar,getDangerMobs,getMobPos,isCavePos=E.diagFlush,E.diagGetPaths,E.diagLog,E.diagLoopPercentiles,E.ensureCaveState,E.finishDialogue,E.getChar,E.getDangerMobs,E.getMobPos,E.isCavePos
local isInCaveNow,isInTrialOrBreakthrough,leaveStation,lp,pickClearApproachPos,rayCollidable,rayFloor,resolvePath,safeInvoke,state=E.isInCaveNow,E.isInTrialOrBreakthrough,E.leaveStation,E.lp,E.pickClearApproachPos,E.rayCollidable,E.rayFloor,E.resolvePath,E.safeInvoke,E.state
local toVec3,touchLoopBeat,travelTo,triggerPrompt=E.toVec3,E.touchLoopBeat,E.travelTo,E.triggerPrompt
local function isReqUnlocked(curR,curS,curV,reqR,reqS,reqV)reqR=tonumber(reqR)or 0
if curR>reqR then return true end
if curR<reqR then return false end
reqS=tonumber(reqS)if reqS then return curS>=reqS end
reqV=tonumber(reqV)or 0
return reqV<=0 or curV>=reqV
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
local function diagBuildSummary()diagFlush(true)local d=diagEnsureState()local now=os.clock()local up=math.max(1,math.floor(now-(d.startedAt or now)))local pMain=diagGetPaths()local szKB=math.floor(((d.fileBytes or 0)/1024)*10)/10 local szStr=szKB>=1024 and string.format("%.2f MB",szKB/1024)or string.format("%.1f KB",szKB)local c=d.counts or{}local bVerS=tostring((getgenv and getgenv().__TocBuildVer)or "dev")local hrsS=math.max(0.01,up/3600)
 local lp50S,lp95S=diagLoopPercentiles(d)local pTrS=d.pillTrainSec or 0 local pTotS=pTrS+(d.pillNoPillSec or 0)local pEffS=pTotS>0 and math.floor((100*pTrS)/pTotS)or 100 local lines={string.format("=== TOC Auto Quest Diagnostics Summary (Ver: %s | Uptime: %dm%02ds | File: %s [%s]) ===",bVerS,math.floor(up/60),up%60,pMain,szStr),
string.format("KPI: Ess/hr=%.0f | Jade/hr=%.1f | Kills/hr=%.1f | PillEff=%d%% (waste=%ds) | LoopP50=%.1fms P95=%.1fms | Mem=%dKB",(c._soulEssGain or 0)/hrsS,(c._jadeGain or 0)/hrsS,(c.COMBAT_KILL or 0)/hrsS,pEffS,d.pillWasteSec or 0,lp50S,lp95S,math.floor(collectgarbage("count"))),string.format("MOVE: Stuck=%d | IdleStall=%d | FlyLoop=%d | FlyFlap=%d | TravelFail=%d | TravelSlow=%d | WarpOK=%d | WarpMiss=%d",
c.STUCK_POCKET or 0,c.IDLE_STALL or 0,c.FLIGHT_LOOP or 0,c.FLIGHT_FLAP or 0,c.TRAVEL_FAIL or 0,c.TRAVEL_SLOW or 0,c.WARP_OK or 0,c.WARP_MISS or 0),string.format("COMBAT: HeavyHit=%d | BossStall=%d | BossRetreat=%d | BossDeath=%d | KiteDrop=%d | RiftEnter=%d | ManaGuard=%d | SkReject=%d",c.HEAVY_HIT or 0,c.BOSS_STALL or 0,c.BOSS_RETREAT or 0,c.BOSS_DEATH or 0,c.AERIAL_KITE_DROP or 0,c.RIFT_ENTER or 0,c.MANA_GUARD or 0,c.SKILL_REJECT or 0),
string.format("SOUL: Proj=%d | Guided=%d | Failed=%d | SoulStuck=%d | Rescue=%d | ReturnRemote=%d | EssGain=+%d",c.SOUL_PROJECT or 0,c.SOUL_FERRY_OK or 0,c.SOUL_FERRY_FAIL or 0,c.SOUL_STUCK or 0,c.SOUL_RESCUE or 0,c.SOUL_RETURN_REMOTE or 0,c._soulEssGain or 0),string.format("ECON: Jade=%d (+%d/-%d) | ShopOK=%d | ShopFail=%d | Craft=%d | Refine=%dok/%dfail | Salvage=%d",
(lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value))or 0,c._jadeGain or 0,c._jadeSpent or 0,c.SHOP_BUY or 0,c.SHOP_FAIL or 0,c.FORGE_CRAFT or 0,c.FORGE_REFINE_OK or 0,c.FORGE_REFINE_FAIL or 0,c._salvageTotal or 0),string.format("PERF: WastedTrips=%d (%.0fs) | ManaGuard=%.0fs | RemoteSlow=%d | Kills=%d",c.WASTED_TRIP or 0,c._wastedTripSec or 0,c._manaGuardSec or 0,c.REMOTE_SLOW or 0,c.COMBAT_KILL or 0),
string.format("SYS: Watchdog=%d | RemoteTimeout=%d | RemoteErr=%d | LuaErr=%d",c.WATCHDOG_RESTART or 0,c.REMOTE_TIMEOUT or 0,c.REMOTE_ERR or 0,c.LUA_ERR or 0),}local phCopy={}local totalPh=0
for k,v in pairs(d.phases or{})do phCopy[k] =v;totalPh+=v end
if d.curPhase then local dt=now-(d.curPhaseAt or now)phCopy[d.curPhase]=(phCopy[d.curPhase]or 0)+dt
totalPh+=dt
end
if totalPh>0 then local pList={}for k,v in pairs(phCopy)do table.insert(pList,{k =k,v =v})end
table.sort(pList,function(a,b)return a.v>b.v end)
 local pParts={}for _,it in ipairs(pList)do
table.insert(pParts,string.format("%s %.0fs (%.0f%%)",it.k,it.v,100*it.v/totalPh))end
table.insert(lines,"PHASES: "..table.concat(pParts," | "))end local sinkRows,sinkTotal={},0
for sk,sv in pairs(d.statusSecs or{})do
if sv>=2 then table.insert(sinkRows,{k=sk,v=sv});sinkTotal+=sv end
end
if #sinkRows>0 and sinkTotal>0 then
table.sort(sinkRows,function(a,b)return a.v>b.v end)table.insert(lines,"[TOP TIME SINKS (status | sec | %)]")for i =1,math.min(#sinkRows,8)do
table.insert(lines,string.format("  #%-2d %-46s %4.0fs (%2.0f%%)",i,sinkRows[i].k,sinkRows[i].v,100*sinkRows[i].v/sinkTotal))end
end local kRows={}for mk,ks in pairs(d.killStats or{})do
if ks.kills>0 then table.insert(kRows,{mk=mk,ks=ks})end
end
if #kRows>0 then
table.sort(kRows,function(a,b)return a.ks.secSum>b.ks.secSum end)table.insert(lines,"[COMBAT TTK (mob | kills | avgSec | totalSec)]")for i =1,math.min(#kRows,6)do
 local ks=kRows[i].ks
table.insert(lines,string.format("  %-24s x%-3d avg=%4.1fs total=%.0fs",kRows[i].mk,ks.kills,ks.secSum/math.max(1,ks.kills),ks.secSum))end
end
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
do local gEnvD2=getgenv and getgenv().__TocEnv
if gEnvD2 then
gEnvD2.diagBuildSummary=diagBuildSummary
end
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
 local topY=inCavePart and(part.Position.Y+math.min(h.Y,22))or math.max(part.Position.Y+h.Y+140,520)if(zoneInfo.areaName or zoneInfo.stationType)=="Hall of the Ten Courts"then
topY=math.min(topY,536)end local botY=part.Position.Y-h.Y-25 local bestPos,bestScore=nil,-math.huge local bestLoosePos,bestLooseScore=nil,-math.huge local skyOffsets={Vector3.zero,Vector3.new(7,0,0),Vector3.new(-7,0,0),Vector3.new(0,0,7),Vector3.new(0,0,-7),}local function evalLocal(lx,lz)local wp=part.CFrame:PointToWorldSpace(Vector3.new(lx,0,lz))local hit,hitEx=rayZoneSurface(wp.X,topY,botY,wp.Z,groundEx)
if not hit or hit.Normal.Y<0.72 then return end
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
local BOSS_DROP_DEFS={{mob="HeartDemon",name="Heart Demon",tier="SuperBoss",cave=false,defaultOn=true,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(-1712,152,-386),titles={"UnshakenDaoHeart"},skills={"RiftSlash","DharmaAvatar","RiftTear"},blood={"HeartDemon","WhiteTiger","AzureDragon"},relics={"HeartDemonMirror","DaoHeartLotus"}},
{mob="AzureDragon",name="Qinglong, Azure Dragon",tier="SuperBoss",cave=false,defaultOn=true,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(1002,94,-60),titles={"AzureDragonSlayer"},skills={"HeavenlyThunder","AzureSword"},blood={"AzureDragon","VermillionBird"},relics={"AzureDragonPearl","ReverseDragonScale"}},
{mob="YanluoKing",name="Yanluo, King of Ten Courts",tier="SuperBoss",cave=true,defaultOn=true,minHpRatio=0.22,cd=8,fallbackPos=Vector3.new(-25420,524,480),summonKey="NineBendsGrotto/YanluoKingSpawn",skills={"BonePatriarchPalm","SoulReap"},relics={"JudgesBrush","LifeDeathLedger"}},
{mob="SwordPatriarch",name="Zhenyu, Sword Patriarch",tier="Boss",cave=false,defaultOn=true,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(1000,93,-124),skills={"FloatingSword"},blood={"Celestial","AzureDragon","WhiteTiger","VermillionBird"}},{mob="PuppetMaster",name="Puppet Master",tier="Boss",cave=true,wardBoss=true,defaultOn=false,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(-24790,509,1270),titles={"PuppetBreaker"}},
{mob="Xuemang",name="Canglan, Sea Serpent",variants={"SeaSerpent"},tier="SuperBoss",cave=true,defaultOn=true,minHpRatio=0.22,cd=8,fallbackPos=Vector3.new(-24470,518,250),titles={"BloodMistSlayer"},blood={"BloodMistPython","VermillionBird","TideStalker"}},
{mob="SwordMasterBao",name="Swordmaster, Bao",tier="Boss",cave=false,defaultOn=true,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(1236,232,-232),titles={"SwordHeart"},blood={"WhiteTiger","Celestial","NineTailedFox"}},{mob="WhiteImpermanence",name="White Impermanence, Xie Bi'an",tier="MiniBoss",cave=true,defaultOn=false,minHpRatio=0.25,cd=30,fallbackPos=Vector3.new(-25385,526,650),titles={"Impermanence"}},
{mob="BlackImpermanence",name="Black Impermanence, Fan Wujiu",tier="MiniBoss",cave=true,defaultOn=false,minHpRatio=0.25,cd=30,fallbackPos=Vector3.new(-25375,526,650),titles={"Impermanence"}},{mob="TideStalker",name="Tide Stalker",tier="MiniBoss",cave=true,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(-23770,532,700),titles={"TideWalker"},blood={"TideStalker"}},
{mob="GiftedSwordDisciple",name="Gifted Sword Disciple",tier="MiniBoss",cave=false,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(1001,108,108),titles={"SwordHeart"},blood={"Celestial"}},{mob="BloodMistPython",name="Blood Mist Python",tier="MiniBoss",cave=true,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(-23355,556,490),blood={"BloodMistPython"}},
{mob="SpiritWolf",name="Corrupted Sword Wolf",tier="MiniBoss",cave=false,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(-1006,66,275),titles={"LoneWolf"},blood={"SpiritWolf","NineTailedFox"}},{mob="RogueSectLeader",name="Rogue Sect Leader",tier="MiniBoss",cave=false,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(-214,103,-334),onlyMissing=true,blood={"HeartDemon"}},
{mob="BanditBossZheng",name="Bandit Boss, Zheng",tier="MiniBoss",cave=false,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(14,115,-203),onlyMissing=true,titles={"BanditKing"},blood={"SpiritWolf"}},}
local function isBossSelected(def)local bf=state.bossFilter
if type(bf)=="table"then
for _,d in ipairs(BOSS_DROP_DEFS)do
if bf[d.mob]==true then return bf[def.mob]==true end
end
if not state._alchemyBossForce then return false end
elseif not state._alchemyBossForce then
return def.defaultOn==true
end
return def.mob=="AzureDragon"or def.mob=="YanluoKing"or def.mob=="Xuemang"or def.mob=="SwordPatriarch"or def.mob=="SwordMasterBao"end
local function getDropNeedSnapshot()local now,prev=os.clock(),state.dropNeedSnap
if prev and(now-prev.at<12)then return prev end local ts0=state.cachedTitleState
 local snap={at=now,titles=(ts0 and ts0.owned)or(prev and prev.titles)or{},skills=prev and prev.skills or{},bloodOwned=prev and prev.bloodOwned or{},bloodEss=prev and prev.bloodEss or{},activeBlood=prev and prev.activeBlood,cap=prev and prev.cap or 30,}local getT=R.GetTitleState or Remotes:FindFirstChild("GetTitleState")if getT then local okT,ts=safeInvoke(getT,5.5)if okT and type(ts)=="table"and type(ts.owned)=="table"then
snap.titles=ts.owned
state.cachedTitleState=ts
end
end local okS,ss=safeInvoke(R.GetSkillState,5.5)if okS and type(ss)=="table"and type(ss.ownedSkills)=="table"then snap.skills=ss.ownedSkills end local br=R.BloodlineRequest or Remotes:FindFirstChild("BloodlineRequest")if br then local okB,r1,r2,r3=safeInvoke(br,5.5,"state")local bs=okB and r1 and((type(r3)=="table"and r3)or(type(r2)=="table"and r2))if type(bs)=="table"then
if type(bs.owned)=="table"then snap.bloodOwned=bs.owned end
if type(bs.essence)=="table"then snap.bloodEss=bs.essence end
snap.activeBlood=bs.active
snap.cap=math.floor(tonumber(bs.cap)or 30)end
end local relicsOwned={}local ownedStr=lp:GetAttribute("RelicsOwned")if type(ownedStr)=="string"and ownedStr~=""then local rcMod=ReplicatedStorage:FindFirstChild("Modules")and ReplicatedStorage.Modules:FindFirstChild("RelicConfig")if rcMod then local okR,rc=pcall(require,rcMod)if okR and type(rc)=="table"and type(rc.ownedIds)=="function"then local okO,ids=pcall(rc.ownedIds,ownedStr)if okO and type(ids)=="table"then
for _,rid in ipairs(ids)do relicsOwned[tostring(rid)] =true end
end
end
end
for tok in ownedStr:gmatch("[^,%s]+")do
if tok~=""then relicsOwned[tok]=true end
end
end
snap.relics=relicsOwned local bpRaw=lp:GetAttribute("BossPity")if type(bpRaw)=="string"and bpRaw~=""then local okP,bp=pcall(function()return HttpService:JSONDecode(bpRaw)end)if okP and type(bp)=="table"then
snap.pityOwned=type(bp.o)=="table"and bp.o or{}snap.pityCounts=type(bp.b)=="table"and bp.b or{}end
end
state.dropNeedSnap=snap
return snap
end
local function collectReadyBosses(allowCave)local _,myHum,myHrp=getChar()if not myHum or myHum.Health<=0 then return{}end local myHp=myHum.MaxHealth
 local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")local pres=ReplicatedStorage:FindFirstChild("QiSense")and ReplicatedStorage.QiSense:FindFirstChild("Presences")if not am and not pres then return{}end local now=os.clock()
 local inCave=isInCaveNow()local mode=state._alchemyBossForce and "Selected"or(state.bossHuntMode or "Selected")local snap=getDropNeedSnapshot()local dangers=getDangerMobs(nil)local okTC,TC=pcall(function()return require(ReplicatedStorage.Modules.TitleConfig)end)
 local titleMap=okTC and type(TC)=="table"and TC.Titles or nil local qR=lp.Stats and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0 local pR=lp.Stats and lp.Stats:FindFirstChild("PhysiqueRealm")and tonumber(lp.Stats.PhysiqueRealm.Value)or 0 local myRealm=math.max(qR,pR)local out={}for _,def in ipairs(BOSS_DROP_DEFS)do local isMajorBoss=(def.tier=="SuperBoss"or def.tier=="Boss")
 local caveAllowed=not def.cave or(allowCave~=false and state.bossIncludeCave~=false
and(allowCave==true or inCave or isMajorBoss or(now-(state.lastCaveBossHunt or 0))>=90))if caveAllowed and isBossSelected(def)then local needScore,majorNeed,hardNeed=0,false,false
for _,tid in ipairs(def.titles or{})do
if not snap.titles[tid]then local b=titleMap and titleMap[tid]and titleMap[tid].bonus
if b and b.kind=="maxHealth"then
needScore+=6
else
needScore+=40
majorNeed=true
end
end
end
for _,sid in ipairs(def.skills or{})do
if not snap.skills[sid]then needScore+=45;majorNeed=true;hardNeed=true end
end
for _,bid in ipairs(def.blood or{})do local bo=snap.bloodOwned[bid]if not bo then
needScore+=((tonumber(snap.bloodEss[bid])or 0)>=30 and 50 or 35)majorNeed=true
hardNeed=true
else local pur=tonumber(type(bo)=="table"and bo.purity or 0)or 0
if pur<snap.cap then
if snap.activeBlood==bid then
needScore+=22
majorNeed=true
else
needScore+=8
end
end
end
end
for _,rid in ipairs(def.relics or{})do
if not(snap.relics and snap.relics[rid])then
needScore+=55
majorNeed=true
hardNeed=true
end
end
if def.mob=="YanluoKing"and(state._needLooseGate or(lp:GetAttribute("YanluoJudgmentReady")==true and lp:GetAttribute("YanluoJudgmentReplay")~=true))then
needScore+=50;majorNeed=true
end
if def.mob=="AzureDragon"and state._needLawThunder then
needScore+=45;majorNeed=true
end local modeOk=(mode=="Selected")or((not inCave or def.cave or majorNeed)and(not def.onlyMissing or needScore>=25)and needScore>0)if modeOk and(state.bossHuntCooldowns[def.mob]or 0)<=now then local mSet={[def.mob]=true}for _,v in ipairs(def.variants or{})do mSet[v] =true end local bestMob,bestHp,bestPos=nil,-1,nil
if am then
for _,m in ipairs(am:GetChildren())do
if mSet[m:GetAttribute("MobId")]then local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if mh and mh.Health>0 and mp and mh.MaxHealth>bestHp then local nearDanger=false
for _,dg in ipairs(dangers)do local skipWard=def.wardBoss and(tostring(dg.mob:GetAttribute("MobSpawnName")or ""):sub(1,11)=="AltarPuppet")if dg.mob~=m and not skipWard and((dg.rank=="SuperBoss"and(mp-dg.pos).Magnitude<280)or(dg.ratio>=5 and(mp-dg.pos).Magnitude<115))then
nearDanger=true
break
end
end
if not nearDanger then
bestMob=m
bestHp=mh.MaxHealth
bestPos=mp
end
end
end
end
end local presCand,presPos=nil,nil
if not bestMob and pres then
for _,cfg in ipairs(pres:GetChildren())do
if cfg:GetAttribute("Kind")=="Boss"and mSet[cfg:GetAttribute("MobId")]then local pRealm=tonumber(cfg:GetAttribute("Realm"))or 0 local ppPos=toVec3(cfg:GetAttribute("Position"))or def.fallbackPos
if ppPos and myRealm+1>=pRealm then
presCand=cfg
presPos=ppPos
bestHp=myHp
break
end
end
end
end
if bestMob or presCand then local cid=bestMob and tostring(bestMob:GetAttribute("MobId")or def.mob)or def.mob local targetPos=bestPos or presPos or def.fallbackPos local cdUntil=math.max(state.bossHuntCooldowns[cid]or 0,state.bossHuntCooldowns[def.mob]or 0)if(not bestMob or myHp>=bestHp*def.minHpRatio)and cdUntil<=now then local tierScore=(def.tier=="SuperBoss"and 120)or(def.tier=="Boss"and 90)or 30
 local speedBonus=(bestHp<=myHp*0.05 and 25)or(bestHp<=myHp*0.40 and 12 or 0)local caveBonus=(def.cave==inCave)and 20 or 0 local distPen=(myHrp and targetPos)and math.min(25,(targetPos-myHrp.Position).Magnitude*0.004)or 0
table.insert(out,{def=def,mob=bestMob,presence=presCand,pos=targetPos,cid=cid,hp=bestHp,fast=(bestHp<=myHp*0.45),majorNeed=majorNeed,hardNeed=hardNeed,score=tierScore+needScore+speedBonus+caveBonus-distPen,})end
end
end
end
end
table.sort(out,function(a,b)return a.score>b.score end)return out
end
local function isBossMob(mob,mHum,myHum)if not mob then return false end local rank=tostring(mob:GetAttribute("MobRank")or "")if rank=="Boss"or rank=="SuperBoss"or rank=="MiniBoss"then
return true
end
if mHum and myHum and mHum.MaxHealth>=myHum.MaxHealth*2.5 then
return true
end
return false
end
local function hasReadyOpBossHunt(forTrainInterrupt,highTierOnly)if not state.autoBossHunt or state.bossRecovery or isInTrialOrBreakthrough()then return false end local list=collectReadyBosses(nil)if highTierOnly then
 local hi={}for _,item in ipairs(list)do local m=item.def and item.def.mob
if m=="HeartDemon"or m=="AzureDragon"or m=="YanluoKing"or m=="SwordPatriarch"or m=="Xuemang"or m=="SwordMasterBao"then
hi[#hi+1]=item
end
end
list=hi
end
if #list==0 then return false end
if(state.bossHuntMode or "Selected")=="Selected"then
return true
end
if forTrainInterrupt then local elapsed=os.clock()-(state.lastBossHunt or 0)local caveElapsed=os.clock()-(state.lastCaveBossHunt or 0)for _,item in ipairs(list)do
if item.hardNeed and elapsed>=60 then return true end
if item.majorNeed and elapsed>=120 and(not item.def.cave or caveElapsed>=150)then
return true
end
end
return false
end
return true
end
local function shouldFarmStonesForManual()if not state.autoManuals or state.bossRecovery or isInTrialOrBreakthrough()then return false end local offer=state.merchantTargetOffer
if not offer or not offer.price then return false end local resetAt=state.lastMerchantManualResetAt or 0
 local now=os.clock()if resetAt<=0 or(resetAt-now)<150 then return false end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and lp.Stats.SpiritStones.Value or 0
if stones>=offer.price then return false end
return stones>=offer.price*0.45 or(offer.price-stones)<=15000000
end
local function farmStonesForManual()local offer=state.merchantTargetOffer
if not offer then return false end
autoEquipBestTitle("Stones")local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs local huntFn=gEnv and gEnv.huntOpBossDrops local deadline=math.min(os.clock()+180,(state.lastMerchantManualResetAt or(os.clock()+180))-75)while state.running and state.autoQuest and shouldFarmStonesForManual()and os.clock()<deadline do local stones=lp.Stats.SpiritStones.Value
state.questText="Smart Farm: "..tostring(offer.name)state.objText=string.format("Spirit Stones %.3g / %.3g",stones,offer.price)if huntFn and huntFn(nil)then
elseif fightFn then local _,myHum=getChar()local myHp=myHum and myHum.MaxHealth or 1000 local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")local bestId,bestHp=nil,-1
if am then local dangers=getDangerMobs(nil)for _,m in ipairs(am:GetChildren())do local mId=tostring(m:GetAttribute("MobId")or m.Name)local mh=m:FindFirstChildOfClass("Humanoid")local mr=m:FindFirstChild("HumanoidRootPart")if mh and mh.Health>0 then local nearDanger=false
if mr then
for _,dg in ipairs(dangers)do
if dg.mob~=m and((dg.rank=="SuperBoss"and(mr.Position-dg.pos).Magnitude<320)or(dg.ratio>=5 and(mr.Position-dg.pos).Magnitude<125))then
nearDanger=true
break
end
end
end local bossM=isBossMob(m,mh,myHum)local maxRatio=bossM and 2.5 or 1.25
if not nearDanger and mh.MaxHealth<=myHp*maxRatio and mh.MaxHealth>bestHp then
bestHp=mh.MaxHealth
bestId=mId
end
end
end
end
if not bestId then
task.wait(1)break
end
fightFn({mob=bestId,text="Farming Spirit Stones: "..bestId},function()local curS=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and lp.Stats.SpiritStones.Value or 0
return not state.running or not state.autoQuest or curS>=offer.price or os.clock()>=deadline
or isInTrialOrBreakthrough()or hasReadyOpBossHunt()end,nil)else
break
end
end
return true
end
local function isChestClaimMine(model)local claimSide=model:GetAttribute("ClaimSide")if claimSide~=nil then local sid=lp:GetAttribute("SectId")local mySide=(sid~=nil and sid~=""and sid~=0)and("sect:"..tostring(sid))or("solo:"..tostring(lp.UserId))if claimSide~=mySide then return false end
end local cu=model:GetAttribute("ClaimUsers")return type(cu)~="string"or cu:find(","..tostring(lp.UserId)..",",1,true)~=nil
end
local function isChestUnavailable(ch,srvNow)if not ch or not ch.Parent or ch:GetAttribute("OpenedAt")~=nil or ch:GetAttribute("VanishAt")~=nil then
return true
end
return(tonumber(ch:GetAttribute("ClaimUntil"))or 0)>(srvNow or workspace:GetServerTimeNow())and not isChestClaimMine(ch)end
local function classifyChest(ch,nameHint,pathHint,isBuried)if isBuried then
return "Buried",0,"[Map] Buried Chest",false,{75,215,210}end local tier=ch and tonumber(ch:GetAttribute("Tier"))or nil
 local rawName=tostring((ch and ch.Name)or nameHint or pathHint or "")local low=string.lower(rawName)if not tier or tier<1 or tier>5 then
if low:find("immortal",1,true)then
tier=5
elseif low:find("heaven",1,true)then
tier=4
elseif low:find("earth",1,true)then
tier=3
elseif low:find("spirit",1,true)then
tier=2
elseif low:find("mortal",1,true)then
tier=1
end
end local jade=(ch and ch:GetAttribute("GivesJade")==true)or(tier~=nil and tier>=3)local def=tier and CHEST_TIER_DEFS[tier]if def then local lbl=jade and string.format("[T%d %s ★Jade]",tier,def.name)or string.format("[T%d %s]",tier,def.name)return def.key,tier,lbl,jade,def.color
end
return "T1",1,"[T1? Unknown]",jade,{185,190,200}end
local function isChestAllowed(tierKey,isGuarded)if isGuarded and state.chestIncludeGuarded==false then
return false
end
if state.chestCollectAll~=false then
return true
end local cf=state.chestFilter
if type(cf)~="table"then
return true
end
return cf[tierKey or "T1"]==true
end
local function findChestModelNear(pos,pathHint)local wi=workspace:FindFirstChild("WorldInheritance")if pos and wi then local bestM,bestD=nil,32
for _,ch in ipairs(wi:GetChildren())do
if ch:IsA("Model")then local body=ch:FindFirstChild("Body")local cp=(body and body:IsA("BasePart")and body.Position)or ch:GetPivot().Position
if cp then local d=(cp-pos).Magnitude
if d<=bestD then
bestD=d
bestM=ch
end
end
end
end
return bestM
end
return pathHint and resolvePath(pathHint)or nil
end
local function isEndgameChestSkipped(tierNum,isBuried,trainMult)if isBuried or state.skipLowChestsAtEndgame~=true or not tierNum or tierNum<1 or tierNum>3 then
return false
end local jadeCur=tonumber(lp:GetAttribute("InheritanceJade"))or 0 local jadeCap=tonumber(lp:GetAttribute("InheritanceJadeCap"))or 5
if jadeCap<=0 or jadeCur<jadeCap then return false end local effMult=math.max(tonumber(trainMult)or 0,tonumber(state.activeTrainMult)or 0,tonumber(state.peakTrainMult)or 0)if effMult<1000000 and os.clock()-(state.peakTrainMultAt or 0)>=60 then
state.peakTrainMultAt=os.clock()local bestQ=getUnlockedStations("Qi",nil,true)[1]local bestP=getUnlockedStations("Physique",nil,true)[1]state.peakTrainMult=math.max(state.peakTrainMult or 0,bestQ and tonumber(bestQ.mult)or 0,bestP and tonumber(bestP.mult)or 0)effMult=math.max(effMult,state.peakTrainMult)end
return effMult>=1000000
end
local function scanLiveMapChests()local _,_,myHrp=getChar()local now,srvNow=os.clock(),workspace:GetServerTimeNow()local out,seenPos={},{}local function calcDist(pos)return(myHrp and pos)and math.floor((pos-myHrp.Position).Magnitude+0.5)or-1
end local wi=workspace:FindFirstChild("WorldInheritance")if wi then
for _,ch in ipairs(wi:GetChildren())do
if ch:IsA("Model")and ch:GetAttribute("Live")~=false and not isChestUnavailable(ch,srvNow)then local body=ch:FindFirstChild("Body")local pp=ch:FindFirstChild("OpenPrompt",true)local pos=(body and body:IsA("BasePart")and body.Position)or ch:GetPivot().Position
if pos then
table.insert(seenPos,pos)end local isGuarded=(ch:GetAttribute("Guarded")==true and(tonumber(ch:GetAttribute("GuardsLeft"))or 0)>0)or ch:GetAttribute("Sealed")==true local isSealedEv=ch:GetAttribute("Event")~=nil and(isGuarded or not(pp and pp.Enabled))local tKey,tierNum,tLabel,jade,tColor=classifyChest(ch,ch.Name,nil,false)
 local key=pos and string.format("WI:%s:%s:%d:%d",ch.Name,tostring(ch:GetAttribute("SpawnedAt")or 0),math.floor(pos.X+0.5),math.floor(pos.Z+0.5))or ch.Name local stText
if isSealedEv then
stText="Sealed Event"elseif not isChestAllowed(tKey,isGuarded)then
stText="Filtered Out"elseif isEndgameChestSkipped(tierNum,false,nil)then
stText="Skipped (Jade Cap)"elseif(state.chestCooldowns[key]or 0)>now then
stText="Cooldown"elseif isGuarded then local gl=tonumber(ch:GetAttribute("GuardsLeft"))or 0
stText=gl>0 and("Guarded ("..tostring(gl)..")")or "Guarded"else
stText="Ready"end
table.insert(out,{name=ch.Name,tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,color=tColor,dist=calcDist(pos),status=stText,guarded=isGuarded,sealedEvent=isSealedEv,})end
end
end local pres=ReplicatedStorage:FindFirstChild("QiSense")and ReplicatedStorage.QiSense:FindFirstChild("Presences")if pres then
for _,cfg in ipairs(pres:GetChildren())do
if cfg:GetAttribute("Kind")=="Chest"then local pathTarget=cfg:GetAttribute("Path")local pos=toVec3(cfg:GetAttribute("Position"))local m=findChestModelNear(pos,pathTarget)if not pos and m then local body=m:FindFirstChild("Body")pos=(body and body:IsA("BasePart")and body.Position)or(m:IsA("Model")and m:GetPivot().Position)or(m:IsA("BasePart")and m.Position)or nil
end local dup=false
if pos then
for _,sp in ipairs(seenPos)do
if(sp-pos).Magnitude<=28 then
dup=true
break
end
end
end
if not dup and(not m or(m:IsA("Model")and not isChestUnavailable(m,srvNow)))then local nmHint=cfg:GetAttribute("Name")or cfg.Name local tKey,tierNum,tLabel,jade,tColor=classifyChest(m,nmHint,pathTarget,false)local isEv=(cfg.Name=="SealEvent")or(pathTarget~=nil and pathTarget:find("SealEvent",1,true)~=nil)local key=pos and string.format("QP:%s:%d:%d",cfg.Name,math.floor(pos.X+0.5),math.floor(pos.Z+0.5))or nil local stText=isEv and "Sealed Event"
or(not isChestAllowed(tKey,false)and "Filtered Out")or(isEndgameChestSkipped(tierNum,false,nil)and "Skipped (Jade Cap)")or(key and(state.chestCooldowns[key]or 0)>now and "Cooldown")or "Ready (Far)"table.insert(out,{name=tostring(nmHint),tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,color=tColor,dist=calcDist(pos),status=stText,sealedEvent=isEv,})end
end
end
end local bq=workspace:FindFirstChild("BuriedQi")if bq then
for _,part in ipairs(bq:GetChildren())do
if part.Name=="MapChest"and part:IsA("BasePart")then local pos=part.Position local key=string.format("MC:%d:%d",math.floor(pos.X+0.5),math.floor(pos.Z+0.5))local tKey,tierNum,tLabel,jade,tColor=classifyChest(part,part.Name,nil,true)local stText=(not isChestAllowed(tKey,false)and "Filtered Out")or((state.chestCooldowns[key]or 0)>now and "Cooldown"or "Ready")table.insert(out,{
name="Buried Map Chest",tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,color=tColor,dist=calcDist(pos),status=stText,})end
end
end
table.sort(out,function(a,b)if a.tier~=b.tier then return a.tier>b.tier end
return a.dist<b.dist
end)return out
end
local function getReadyMapChests(trainMult)if not state.autoChests or state.bossRecovery or isInTrialOrBreakthrough()then return{}end local _,myHum,myHrp=getChar()if not myHum or myHum.Health<=0 or not myHrp then return{}end local myHp,now,srvNow=myHum.MaxHealth,os.clock(),workspace:GetServerTimeNow()
 local curQiR=lp.Stats and lp.Stats:FindFirstChild("QiRealm")and lp.Stats.QiRealm.Value or 0 local maxSurfRad=(curQiR>=9)and 7050 or MAX_SURFACE_RADIUS local jadeCur=tonumber(lp:GetAttribute("InheritanceJade"))or 0 local jadeCap=tonumber(lp:GetAttribute("InheritanceJadeCap"))or 5 local jadeCapped=(jadeCap>0)and(jadeCur>=jadeCap)local dangers=getDangerMobs(nil)
 local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")local list,seenPos={},{}local inCaveNow=isInCaveNow()local function canVisitPos(pos,ignoreGuards)if not pos then
return false
end
if isCavePos(pos)then
if pos.X<-28000 or pos.X>-20000 or pos.Y<450 then
return false
end
elseif Vector2.new(pos.X-WORLD_CENTER.X,pos.Z-WORLD_CENTER.Z).Magnitude>maxSurfRad then
return false
end
for _,dg in ipairs(dangers)do
if not(ignoreGuards and dg.mob:GetAttribute("WorldInheritanceGuard")~=nil)then local d=(dg.pos-pos).Magnitude
if(dg.rank=="SuperBoss"and d<280)or(dg.ratio>=5 and d<110)then
return false
end
end
end
return true
end local wi=workspace:FindFirstChild("WorldInheritance")if wi then
for _,ch in ipairs(wi:GetChildren())do
if ch:IsA("Model")and ch:GetAttribute("Live")~=false and not isChestUnavailable(ch,srvNow)then local body=ch:FindFirstChild("Body")local pp=ch:FindFirstChild("OpenPrompt",true)local pos=(body and body:IsA("BasePart")and body.Position)or ch:GetPivot().Position local isGuarded=(ch:GetAttribute("Guarded")==true and(tonumber(ch:GetAttribute("GuardsLeft"))or 0)>0)or ch:GetAttribute("Sealed")==true
 local isSealedEvent=ch:GetAttribute("Event")~=nil and(isGuarded or not(pp and pp.Enabled))if pos then table.insert(seenPos,pos)end
if pos and not isSealedEvent and(not pp or pp.Enabled or isGuarded)and canVisitPos(pos,isGuarded)then local key=string.format("WI:%s:%s:%d:%d",ch.Name,tostring(ch:GetAttribute("SpawnedAt")or 0),math.floor(pos.X+0.5),math.floor(pos.Z+0.5))if(state.chestCooldowns[key]or 0)<=now then local safeGuards=true
if isGuarded and am then
for _,m in ipairs(am:GetChildren())do
if m:GetAttribute("WorldInheritanceGuard")~=nil then local mh=m:FindFirstChildOfClass("Humanoid")local mr=m:FindFirstChild("HumanoidRootPart")if mh and mh.Health>0 and mr and(mr.Position-pos).Magnitude<=125 and mh.MaxHealth>myHp*2.8 then
safeGuards=false;break
end
end
end
end
if safeGuards then local tKey,tier,tLabel,jade=classifyChest(ch,ch.Name,nil,false)if isChestAllowed(tKey,isGuarded)and not isEndgameChestSkipped(tier,false,trainMult)then local dist=(pos-myHrp.Position).Magnitude local jadeBonus=(jade and not jadeCapped)and 180 or 0 local posCave=isCavePos(pos)local sameSideBonus=(posCave==inCaveNow)and 120 or 0
table.insert(list,{key=key,model=ch,prompt=pp,pos=pos,inCave=posCave,guarded=isGuarded,dist=dist,tierKey=tKey,tier=tier,tierLabel=tLabel,jade=jade,score=jadeBonus+sameSideBonus+tier*35+(isGuarded and-80 or 200)-dist*0.03,})end
else
state.chestCooldowns[key]=now+90
end
end
end
end
end
end local pres=ReplicatedStorage:FindFirstChild("QiSense")and ReplicatedStorage.QiSense:FindFirstChild("Presences")if pres then
for _,cfg in ipairs(pres:GetChildren())do
if cfg:GetAttribute("Kind")=="Chest"and cfg.Name~="SealEvent"then local pathTarget=cfg:GetAttribute("Path")local pos=toVec3(cfg:GetAttribute("Position"))local m=findChestModelNear(pos,pathTarget)if not pos and m then local body=m:FindFirstChild("Body")pos=(body and body:IsA("BasePart")and body.Position)or(m:IsA("Model")and m:GetPivot().Position)or(m:IsA("BasePart")and m.Position)or nil
end local key=pos and string.format("QP:%s:%d:%d",cfg.Name,math.floor(pos.X+0.5),math.floor(pos.Z+0.5))if key and(not pathTarget or not pathTarget:find("SealEvent",1,true))and(state.chestCooldowns[key]or 0)<=now and canVisitPos(pos,false)then local dup=false
for _,sp in ipairs(seenPos)do
if(sp-pos).Magnitude<=28 then dup=true;break end
end
if not dup and(not m or(m:IsA("Model")and not isChestUnavailable(m,srvNow)))then local tKey,tierNum,tLabel,jade=classifyChest(m,cfg:GetAttribute("Name")or cfg.Name,pathTarget,false)local isG=(m~=nil)and((m:GetAttribute("Guarded")==true and(tonumber(m:GetAttribute("GuardsLeft"))or 0)>0)or m:GetAttribute("Sealed")==true)if isChestAllowed(tKey,isG)and not isEndgameChestSkipped(tierNum,false,trainMult)then local dist=(pos-myHrp.Position).Magnitude
 local jadeBonus=(jade and not jadeCapped)and 180 or 0 local posCave=isCavePos(pos)local sameSideBonus=(posCave==inCaveNow)and 120 or 0
table.insert(list,{key=key,model=m,presence=cfg,path=pathTarget,pos=pos,inCave=posCave,guarded=isG,dist=dist,nameHint=cfg:GetAttribute("Name")or cfg.Name,tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,score=jadeBonus+sameSideBonus+tierNum*35+120-dist*0.03,})end
end
end
end
end
end local bq=workspace:FindFirstChild("BuriedQi")if bq then
for _,part in ipairs(bq:GetChildren())do
if part.Name=="MapChest"and part:IsA("BasePart")then local pos=part.Position local key=string.format("MC:%d:%d",math.floor(pos.X+0.5),math.floor(pos.Z+0.5))if(state.chestCooldowns[key]or 0)<=now and canVisitPos(pos,false)then local tKey,tierNum,tLabel,jade=classifyChest(part,part.Name,nil,true)if isChestAllowed(tKey,false)then local dist=(pos-myHrp.Position).Magnitude local posCave=isCavePos(pos)
 local sameSideBonus=(posCave==inCaveNow)and 120 or 0
table.insert(list,{key=key,model=part,prompt=part:FindFirstChildWhichIsA("ProximityPrompt"),pos=pos,inCave=posCave,isBuried=true,dist=dist,tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,score=260+sameSideBonus-dist*0.03,})end
end
end
end
end
table.sort(list,function(a,b)return a.score>b.score end)return list
end
local function hasReadyMapChest(force,allowDuringRecovery,trainMult,inCaveAllowed)if not state.autoChests or(state.bossRecovery and not allowDuringRecovery)or isInTrialOrBreakthrough()then
state._chestReadyHint=false
return false
end local inCave=isInCaveNow()local now=os.clock()if not force and not state._chestReadyHint and now-(state.lastChestCheck or 0)<2.0 then
return false
end
state.lastChestCheck=now local list=getReadyMapChests(trainMult)local ready=false
if inCave then
for _,item in ipairs(list)do
if item.inCave or(inCaveAllowed and(item.jade or item.isBuried or(item.tier or 0)>=3 or(now-(state.lastCaveChestExit or 0)>=90)))then
ready=true
break
end
end
else
ready=#list>0
end
state._chestReadyHint=ready
return ready
end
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
local function collectMapChests(allowDuringRecovery,allowCaveExit)if lp:GetAttribute("InFallenRift")==true then return false end
state._chestReadyHint=false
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
if not item then break end local chT0=os.clock()local chTier=tostring(item.tierLabel or "Chest")local chGuarded=item.guarded==true local chBuried=item.isBuried==true local jCh0=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value)or 0 local function logChest(okC,reasonC)local jCh1=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value)or jCh0
diagLog("CHEST","CHEST_RESULT",{tier=chTier,guarded=chGuarded,buried=chBuried,ok=okC==true,sec=math.floor((os.clock()-chT0)*10)/10,jade=math.max(0,jCh1-jCh0),reason=reasonC or(okC and "ok"or "failed"),})end
leaveStation()if curInCave and not item.inCave then
state.lastCaveChestExit=os.clock()local gEnvC=getgenv and getgenv().__TocEnv
if gEnvC and gEnvC.ensureCaveState then
if not gEnvC.ensureCaveState(false,function()return not state.running or not state.autoQuest or not state.autoChests end)then
logChest(false,"cave_exit_fail")break
end
end
end local gEnv=getgenv and getgenv().__TocEnv
if item.guarded then local fightFn=gEnv and gEnv.fightMobs local ch,cPos,guardEnd=item.model,item.pos,os.clock()+55 local guardArrivedAt,lastGuardSeenAt=nil,nil local noGuardBail=false
if not fightFn or not ch or not ch.Parent then
state.chestCooldowns[item.key]=os.clock()+90
logChest(false,"guard_gone")item=nil
else
fightFn({targetPosition=cPos,inCave=item.inCave==true,ignoreGuardDanger=true,text="Chest Guards: "..(item.tierLabel or ch.Name),matchFn=function(m)local mr=m:FindFirstChild("HumanoidRootPart")local hit=m:GetAttribute("WorldInheritanceGuard")~=nil and m:GetAttribute("MobInvulnerable")~=true
and mr~=nil and(mr.Position-cPos).Magnitude<=145
if hit then lastGuardSeenAt=os.clock()end
return hit
end,},function()local nowG=os.clock()local _,_,rG=getChar()if rG and(rG.Position-cPos).Magnitude<=150 then
if not guardArrivedAt then guardArrivedAt=nowG end
if not lastGuardSeenAt and nowG-guardArrivedAt>=8.5 then
noGuardBail=true
return true
end
end
return not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough()or nowG>=guardEnd or isChestUnavailable(ch)or((tonumber(ch:GetAttribute("GuardsLeft"))or 0)<=0 and ch:GetAttribute("Sealed")~=true)end,nil)if isChestUnavailable(ch)or(tonumber(ch:GetAttribute("GuardsLeft"))or 0)>0 or ch:GetAttribute("Sealed")==true then
state.chestCooldowns[item.key]=os.clock()+90
logChest(false,noGuardBail and "no_guards_near"or "guards_timeout")item=nil
end
end
end
if item then local targetModel=item.model or findChestModelNear(item.pos,item.path)local rKey,_,rLabel=classifyChest(targetModel,item.nameHint,item.path,item.isBuried)chTier=tostring(rLabel or chTier)local isG=(targetModel~=nil and not item.isBuried)and((targetModel:GetAttribute("Guarded")==true and(tonumber(targetModel:GetAttribute("GuardsLeft"))or 0)>0)or targetModel:GetAttribute("Sealed")==true)if not isChestAllowed(rKey,isG)then
state.chestCooldowns[item.key]=os.clock()+30
item=nil
else
state.statusText="Collecting "..(rLabel or item.tierLabel or "[Chest]")..(item.isBuried and ""or(" "..(targetModel and targetModel.Name or "")))end
end
if item then local targetModel=item.model or findChestModelNear(item.pos,item.path)local abortedGone=false local chTravelDead=os.clock()+28 local function stopCh()if os.clock()>=chTravelDead then return true end
if not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough()then return true end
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
end local chGoal=pickClearApproachPos(item.pos,3.2)or pickClearApproachPos(item.pos,6.2)or(item.pos+Vector3.new(0,2.0,0))local trOk=travelTo(chGoal,stopCh)if not trOk and not abortedGone then local _,_,chHrpTry=getChar()if chHrpTry and(chHrpTry.Position-item.pos).Magnitude>10 then local wideGoal=pickClearApproachPos(item.pos,6.5)if wideGoal and(wideGoal-chGoal).Magnitude>2 then
chTravelDead=os.clock()+12
trOk=travelTo(wideGoal,stopCh)end
end
end
if abortedGone then
logChest(false,"gone")continue
end local _,_,curChHrp=getChar()if not trOk and(not curChHrp or(curChHrp.Position-item.pos).Magnitude>13)then
state.chestCooldowns[item.key]=os.clock()+180
logChest(false,"travel_fail")continue
end
if not targetModel and item.pos then
targetModel=findChestModelNear(item.pos,item.path)end
if targetModel then local rKey2,_,rLabel2=classifyChest(targetModel,item.nameHint,item.path,item.isBuried)chTier=tostring(rLabel2 or chTier)local isG2=(not item.isBuried)and((targetModel:GetAttribute("Guarded")==true and(tonumber(targetModel:GetAttribute("GuardsLeft"))or 0)>0)or targetModel:GetAttribute("Sealed")==true)if not isChestAllowed(rKey2,isG2)then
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
if not pp.Parent or not pp.Enabled then gotIt=true;break end
triggerPrompt(pp,item.isBuried and Vector3.new(0,1.0,0)or Vector3.new(0,2.5,-2.8),true)local wDone=os.clock()+(item.isBuried and 1.6 or 0.4)while os.clock()<wDone do
if not targetModel or not targetModel.Parent or not pp.Parent
or(not item.isBuried and(not pp.Enabled or targetModel:GetAttribute("OpenedAt")~=nil))then
gotIt=true;break
end
task.wait(0.08)end
if gotIt then break end
end
end
if gotIt then
openedAny=true
logChest(true,"ok")task.wait(0.20)elseif not abortedGone and item then
state.chestCooldowns[item.key]=os.clock()+90
logChest(false,(pp and pp.Parent)and "prompt_fail"or "no_prompt")end
end
end
state.lastChestCheck=os.clock()state._chestSpawnDirty=false
return openedAny
end
local function isWardBreakerFor(wardedMob,wardPos,cand)if not cand or cand==wardedMob then return false end
if cand:GetAttribute("MobInvulnerable")==true or cand:GetAttribute("RootedInWard")==true then return false end local spName=tostring(cand:GetAttribute("MobSpawnName")or "")
 local mId=tostring(cand:GetAttribute("MobId")or "")local cp=getMobPos(cand)if tostring(wardedMob:GetAttribute("MobId")or "")=="FallenImmortalAscendant"then
return mId=="AscendantBoundHeart"end
if wardedMob:GetAttribute("WorldInheritanceGuard")~=nil or cand:GetAttribute("WorldInheritanceGuard")~=nil then
return cand:GetAttribute("WorldInheritanceGuard")~=nil and cp~=nil and wardPos~=nil and(cp-wardPos).Magnitude<=135
end
return spName:sub(1,11)=="AltarPuppet"or((mId=="CorpsePuppet"or mId=="IronCorpse")and cp~=nil and wardPos~=nil and(cp-wardPos).Magnitude<=65)end
local function resolveMobFallback(obj,wantCave)local pos=toVec3(obj.targetPosition)if not pos and obj.markerTargetPath then local inst=resolvePath(obj.markerTargetPath)if inst then
pos=inst:IsA("BasePart")and inst.Position or inst:GetPivot().Position
end
end
if not pos then local qbt=workspace:FindFirstChild("QuestBeamTarget")if qbt then local qPos=qbt:IsA("BasePart")and qbt.Position or qbt:GetPivot().Position
if wantCave==nil or isCavePos(qPos)==wantCave then
pos=qPos
end
end
end
if not pos and wantCave then
pos=CAVE_GALLERY_POS
end
return pos
end
E.BOSS_DROP_DEFS,E.collectMapChests,E.collectReadyBosses,E.diagBuildSummary,E.farmStonesForManual,E.findQiAreaPart,E.getDropNeedSnapshot,E.getUnlockedStations=BOSS_DROP_DEFS,collectMapChests,collectReadyBosses,diagBuildSummary,farmStonesForManual,findQiAreaPart,getDropNeedSnapshot,getUnlockedStations
E.hasReadyMapChest,E.hasReadyOpBossHunt,E.hasTrainingTool,E.isBossMob,E.isBossSelected,E.isChestAllowed,E.isCurrentlyInTargetZone,E.isOpenSkyStandable=hasReadyMapChest,hasReadyOpBossHunt,hasTrainingTool,isBossMob,isBossSelected,isChestAllowed,isCurrentlyInTargetZone,isOpenSkyStandable
E.isWardBreakerFor,E.pickFastestStatToFarm,E.resolveMobFallback,E.resolveZoneStandPos,E.scanLiveMapChests,E.shouldFarmStonesForManual,E.talkToNpc=isWardBreakerFor,pickFastestStatToFarm,resolveMobFallback,resolveZoneStandPos,scanLiveMapChests,shouldFarmStonesForManual,talkToNpc
