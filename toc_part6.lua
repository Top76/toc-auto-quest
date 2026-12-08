local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local getChar,getDangerMobs,hasTrainingTool,isCavePos,isReqUnlocked,lp,resolveZoneStandPos,state,toVec3=E.getChar,E.getDangerMobs,E.hasTrainingTool,E.isCavePos,E.isReqUnlocked,E.lp,E.resolveZoneStandPos,E.state,E.toVec3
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
isZone=true,isRing=(rc~=nil),areaName=zn,stationType=zn,toolName=toolName,mult=tonumber(pl:GetAttribute("Multiplier"))or 1,centerPos=cPos,zoneSize=zSize,ringCenter=rc,ringInner=rIn,ringOuter=rOut,}local pos=resolveZoneStandPos(zMeta,refPos,nil)if pos then local nearSup=isNearSuper(pos)local sk=makeSkipKey("Z",zn,nil)local isSk=(not filterSet)and(nearSup or(skipMap[sk]or 0)>nowClk)zMeta.pos=pos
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
if q and not q.cost then return "physique"end
if p and not p.cost then return "qi"end local qSt=getUnlockedStations("Qi")[1]
 local pSt=getUnlockedStations("Physique")[1]local statsF=lp:FindFirstChild("Stats")local qAreaMult=math.max(1,tonumber(lp:GetAttribute("CurrentQiAreaMultiplier"))or 1)local pAreaMult=math.max(1,tonumber(lp:GetAttribute("CurrentPhysiqueAreaMultiplier"))or 1)local qGain=(statsF and statsF:FindFirstChild("TotalQiGain")and tonumber(statsF.TotalQiGain.Value)or 1)/qAreaMult
 local pGain=(statsF and statsF:FindFirstChild("TotalPhysiqueGain")and tonumber(statsF.TotalPhysiqueGain.Value)or 1)/pAreaMult local qRem=q and math.max(0,(q.cost or 1)-(q.currentAmount or 0))or math.huge local pRem=p and math.max(0,(p.cost or 1)-(p.currentAmount or 0))or math.huge local qEta=qRem/math.max(1,qGain*(qSt and qSt.mult or 1))local pEta=pRem/math.max(1,pGain*(pSt and pSt.mult or 1))return(qEta<=pEta)and "qi"or "physique"end
E.getUnlockedStations,E.pickFastestStatToFarm=getUnlockedStations,pickFastestStatToFarm
