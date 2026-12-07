local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local CHEST_TIER_DEFS,MAX_SURFACE_RADIUS,R,Remotes,WORLD_CENTER,autoClaimSectFree,autoCombineMapFragments,autoEquipBestTitle,autoOptimizeBloodline,autoRefineMaxedManuals=E.CHEST_TIER_DEFS,E.MAX_SURFACE_RADIUS,E.R,E.Remotes,E.WORLD_CENTER,E.autoClaimSectFree,E.autoCombineMapFragments,E.autoEquipBestTitle,E.autoOptimizeBloodline,E.autoRefineMaxedManuals
local autoSaveNearestShrine,autoUpgradeMeridians,claimAllRewards,ensureCaveState,ensureFlight,ensurePillBuff,equipBestManual,equipBestRoots,findQiAreaPart,finishDialogue=E.autoSaveNearestShrine,E.autoUpgradeMeridians,E.claimAllRewards,E.ensureCaveState,E.ensureFlight,E.ensurePillBuff,E.equipBestManual,E.equipBestRoots,E.findQiAreaPart,E.finishDialogue
local getChar,getDangerMobs,getMobPos,hasAffordableManualUpgrade,hasTrainingTool,isCavePos,isCurrentlyInTargetZone,isFlightBusyOrResidual,isFlyingNow,isInCaveNow=E.getChar,E.getDangerMobs,E.getMobPos,E.hasAffordableManualUpgrade,E.hasTrainingTool,E.isCavePos,E.isCurrentlyInTargetZone,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow
local isInTrialOrBreakthrough,isOpenSkyStandable,isReqUnlocked,leaveStation,lp,needsHeavensBlessing,rayFloor,rescueIfUnderground,resolvePath,resolveZoneStandPos=E.isInTrialOrBreakthrough,E.isOpenSkyStandable,E.isReqUnlocked,E.leaveStation,E.lp,E.needsHeavensBlessing,E.rayFloor,E.rescueIfUnderground,E.resolvePath,E.resolveZoneStandPos
local safeInvoke,safeRequestStreamAround,state,syncAutoPausePills,toVec3,touchLoopBeat,travelTo,triggerPrompt=E.safeInvoke,E.safeRequestStreamAround,E.state,E.syncAutoPausePills,E.toVec3,E.touchLoopBeat,E.travelTo,E.triggerPrompt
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
local BOSS_DROP_DEFS={{mob="HeartDemon",name="Heart Demon",tier="SuperBoss",cave=false,defaultOn=true,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(-1712,152,-386),titles={"UnshakenDaoHeart"},skills={"RiftSlash","DharmaAvatar","RiftTear"},blood={"HeartDemon","WhiteTiger","AzureDragon"}},
{mob="AzureDragon",name="Qinglong, Azure Dragon",tier="SuperBoss",cave=false,defaultOn=true,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(1002,94,-60),titles={"AzureDragonSlayer"},skills={"HeavenlyThunder","AzureSword"},blood={"AzureDragon","VermillionBird"}},
{mob="SwordPatriarch",name="Zhenyu, Sword Patriarch",tier="Boss",cave=false,defaultOn=true,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(1000,93,-124),blood={"Celestial","AzureDragon","WhiteTiger","VermillionBird"}},{mob="PuppetMaster",name="Puppet Master",tier="Boss",cave=true,wardBoss=true,defaultOn=true,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(-24790,509,1270),titles={"PuppetBreaker"}},
{mob="Xuemang",name="Canglan, Sea Serpent",variants={"SeaSerpent"},tier="SuperBoss",cave=true,defaultOn=true,minHpRatio=0.22,cd=8,fallbackPos=Vector3.new(-24470,518,250),titles={"BloodMistSlayer"},blood={"BloodMistPython","VermillionBird","TideStalker"}},
{mob="SwordMasterBao",name="Swordmaster, Bao",tier="Boss",cave=false,defaultOn=true,minHpRatio=0.25,cd=8,fallbackPos=Vector3.new(1236,232,-232),titles={"SwordHeart"},blood={"WhiteTiger","Celestial","NineTailedFox"}},{mob="TideStalker",name="Tide Stalker",tier="MiniBoss",cave=true,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(-23770,532,700),titles={"TideWalker"},blood={"TideStalker"}},
{mob="GiftedSwordDisciple",name="Gifted Sword Disciple",tier="MiniBoss",cave=false,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(1001,108,108),titles={"SwordHeart"},blood={"Celestial"}},{mob="BloodMistPython",name="Blood Mist Python",tier="MiniBoss",cave=true,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(-23355,556,490),blood={"BloodMistPython"}},
{mob="SpiritWolf",name="Corrupted Sword Wolf",tier="MiniBoss",cave=false,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(-1006,66,275),blood={"SpiritWolf","NineTailedFox"}},{mob="RogueSectLeader",name="Rogue Sect Leader",tier="MiniBoss",cave=false,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(-214,103,-334),onlyMissing=true,blood={"HeartDemon"}},
{mob="BanditBossZheng",name="Bandit Boss, Zheng",tier="MiniBoss",cave=false,defaultOn=false,minHpRatio=0.25,cd=45,fallbackPos=Vector3.new(14,115,-203),onlyMissing=true,titles={"BanditKing"},blood={"SpiritWolf"}},}
local function isBossSelected(def)if type(state.bossFilter)~="table"then return def.defaultOn==true end local v=state.bossFilter[def.mob]if v==nil then return def.defaultOn==true end
return v==true
end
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
end
state.dropNeedSnap=snap
return snap
end
local function collectReadyBosses(allowCave)local _,myHum,myHrp=getChar()if not myHum or myHum.Health<=0 then return{}end local myHp=myHum.MaxHealth
 local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")local pres=ReplicatedStorage:FindFirstChild("QiSense")and ReplicatedStorage.QiSense:FindFirstChild("Presences")if not am and not pres then return{}end local now=os.clock()
 local inCave=isInCaveNow()local mode=state.bossHuntMode or "Selected"local snap=getDropNeedSnapshot()local dangers=getDangerMobs(nil)local okTC,TC=pcall(function()return require(ReplicatedStorage.Modules.TitleConfig)end)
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
local function hasReadyOpBossHunt(forTrainInterrupt)if not state.autoBossHunt or state.bossRecovery or isInTrialOrBreakthrough()then return false end local list=collectReadyBosses(nil)if #list==0 then return false end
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
local function collectMapChests(allowDuringRecovery,allowCaveExit)state._chestReadyHint=false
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
if not item then break end
leaveStation()if curInCave and not item.inCave then
state.lastCaveChestExit=os.clock()local gEnvC=getgenv and getgenv().__TocEnv
if gEnvC and gEnvC.ensureCaveState then
if not gEnvC.ensureCaveState(false,function()return not state.running or not state.autoQuest or not state.autoChests end)then
break
end
end
end local gEnv=getgenv and getgenv().__TocEnv
if item.guarded then local fightFn=gEnv and gEnv.fightMobs local ch,cPos,guardEnd=item.model,item.pos,os.clock()+65
if not fightFn or not ch or not ch.Parent then
state.chestCooldowns[item.key]=os.clock()+90
item=nil
else
fightFn({targetPosition=cPos,ignoreGuardDanger=true,text="Chest Guards: "..(item.tierLabel or ch.Name),matchFn=function(m)local mr=m:FindFirstChild("HumanoidRootPart")return m:GetAttribute("WorldInheritanceGuard")~=nil and m:GetAttribute("MobInvulnerable")~=true
and mr~=nil and(mr.Position-cPos).Magnitude<=135
end,},function()return not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough()or os.clock()>=guardEnd or isChestUnavailable(ch)or((tonumber(ch:GetAttribute("GuardsLeft"))or 0)<=0 and ch:GetAttribute("Sealed")~=true)end,nil)if isChestUnavailable(ch)or(tonumber(ch:GetAttribute("GuardsLeft"))or 0)>0 or ch:GetAttribute("Sealed")==true then
state.chestCooldowns[item.key]=os.clock()+90
item=nil
end
end
end
if item then local targetModel=item.model or findChestModelNear(item.pos,item.path)local rKey,_,rLabel=classifyChest(targetModel,item.nameHint,item.path,item.isBuried)local isG=(targetModel~=nil and not item.isBuried)and((targetModel:GetAttribute("Guarded")==true and(tonumber(targetModel:GetAttribute("GuardsLeft"))or 0)>0)or targetModel:GetAttribute("Sealed")==true)if not isChestAllowed(rKey,isG)then
state.chestCooldowns[item.key]=os.clock()+30
item=nil
else
state.statusText="Collecting "..(rLabel or item.tierLabel or "[Chest]")..(item.isBuried and ""or(" "..(targetModel and targetModel.Name or "")))end
end
if item then local targetModel=item.model or findChestModelNear(item.pos,item.path)local abortedGone=false local function stopCh()if not state.running or not state.autoQuest or not state.autoChests or isInTrialOrBreakthrough()then return true end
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
end
travelTo(item.pos+Vector3.new(0,3.5,-2.5),stopCh)if abortedGone then
continue
end
if not targetModel and item.pos then
targetModel=findChestModelNear(item.pos,item.path)end
if targetModel then local rKey2,_,rLabel2=classifyChest(targetModel,item.nameHint,item.path,item.isBuried)local isG2=(not item.isBuried)and((targetModel:GetAttribute("Guarded")==true and(tonumber(targetModel:GetAttribute("GuardsLeft"))or 0)>0)or targetModel:GetAttribute("Sealed")==true)if not isChestAllowed(rKey2,isG2)then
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
triggerPrompt(pp,Vector3.new(0,2.5,-2.8),true)task.wait(0.35)if item.isBuried then
if not targetModel or not targetModel.Parent then gotIt=true;break end
elseif not targetModel or not targetModel.Parent or targetModel:GetAttribute("OpenedAt")~=nil or not pp.Parent or not pp.Enabled then
gotIt=true;break
end
end
end
if gotIt then
openedAny=true
task.wait(0.20)elseif not abortedGone then
state.chestCooldowns[item.key]=os.clock()+90
end
end
end
state.lastChestCheck=os.clock()state._chestSpawnDirty=false
return openedAny
end
local trainWithTool,maybeSaveTrainShrine,periodicTrainMaint
local function trainAtStation(statType,filterSet,markerPath,stopCond,targetPos,preferBest)local statCap=statType=="qi"and "Qi"or "Physique"autoOptimizeBloodline(statCap)task.spawn(function()pcall(autoEquipBestTitle,statCap)pcall(equipBestRoots,statCap)pcall(equipBestManual,statCap)end)local function readCurProgress()local curRealm=lp.Stats and lp.Stats:FindFirstChild(statCap.."Realm")and lp.Stats[statCap.."Realm"].Value or 0
 local curStage=lp:GetAttribute(statCap.."Stage")or 1
return curRealm,curStage
end local expectedTool=(statCap=="Qi")and "Qi Gathering"or "Body Tempering"if readCurProgress()>=1 and os.clock()-(state.lastCharSpawnAt or 0)<3.5 and not hasTrainingTool(expectedTool)then local wtT=os.clock()while state.running and os.clock()-wtT<1.2 and not hasTrainingTool(expectedTool)do
task.wait(0.05)end
end local grottoHint=type(markerPath)=="string"and markerPath:find("NineBendsGrotto",1,true)~=nil
if isInCaveNow()and not grottoHint then local curR=readCurProgress()local wantExit=(targetPos~=nil and not isCavePos(targetPos))or(statCap=="Physique"and(not filterSet or filterSet.GrottoPillar~=true)and curR>=4)if wantExit then
leaveStation()ensureCaveState(false,stopCond)task.wait(0.35)end
end local function findChosenStation()local curRealm,curStage=readCurProgress()local sawLockedTarget=false local markerCand=nil
if markerPath then local targetInst=resolvePath(markerPath)if targetInst then local pr=targetInst:FindFirstChildWhichIsA("ProximityPrompt",true)if pr and pr.Parent then local reqRealm=pr.Parent:GetAttribute("StationRealm")or 0 local reqStage=pr.Parent:GetAttribute("RequiredStage")or 1
if(curRealm>reqRealm)or(curRealm==reqRealm and curStage>=reqStage)then
markerCand={prompt=pr,stationType=pr.Parent:GetAttribute("StationType")or pr.Parent.Parent.Name,mult=pr.Parent:GetAttribute("StationMultiplier")or 1,pos=pr.Parent:IsA("BasePart")and pr.Parent.Position or pr.Parent:GetPivot().Position,}markerCand.inCave=isCavePos(markerCand.pos)else
sawLockedTarget=true
end
end
end
end local cands=getUnlockedStations(statCap,filterSet)if markerCand then local markerNearSup=false
if markerCand.pos then
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-markerCand.pos).Magnitude<=210 then
markerNearSup=true
break
end
end
end local best=cands[1]local canUpgrade=preferBest or filterSet==nil or(filterSet and best and filterSet[best.stationType])if best and not best.skipped and canUpgrade and(markerNearSup or best.mult>markerCand.mult)then
return best,false,cands
end
return markerCand,false,cands
end
if cands[1]then
return cands[1],false,cands
end
if targetPos then local world=workspace:FindFirstChild("World1")local stations=world and world:FindFirstChild("TrainingStations")if stations then local bestNear,bestDist=nil,55
for _,d in ipairs(stations:GetDescendants())do
if d:IsA("ProximityPrompt")and d.Parent then local p=d.Parent local stType=p:GetAttribute("StationType")local stStat=p:GetAttribute("StationStat")if stType and stStat==statCap and(not filterSet or filterSet[stType])then local pos=p:IsA("BasePart")and p.Position or p:GetPivot().Position local dist=(pos-targetPos).Magnitude
if dist<bestDist then local reqR=p:GetAttribute("StationRealm")or 0 local reqS=p:GetAttribute("RequiredStage")or 1
if(curRealm>reqR)or(curRealm==reqR and curStage>=reqS)then
bestDist=dist
bestNear={prompt=d,stationType=stType,mult=p:GetAttribute("StationMultiplier")or 1,pos=pos,inCave=isCavePos(pos)}else
sawLockedTarget=true
end
end
end
end
end
if bestNear then return bestNear,false end
end
end
return nil,sawLockedTarget
end local function armStationRush(goalPos)local _,_,r0=getChar()local d=(r0 and goalPos)and(r0.Position-goalPos).Magnitude or 1600 local cap=(goalPos and not isCavePos(goalPos))and 38 or 24
state.rushMountUntil=math.max(state.rushMountUntil or 0,os.clock()+math.clamp(d/85+16,18,cap))end local chosen,sawLocked,candList=findChosenStation()if not chosen and not sawLocked and(targetPos~=nil or grottoHint)then local cdKey=tostring(markerPath or targetPos)if(state.stationLockCooldown[cdKey]or 0)<os.clock()then
leaveStation()state.statusText="Heading to quest station..."if targetPos then
armStationRush(targetPos)travelTo(targetPos+Vector3.new(0,2,0),stopCond)else local gEnv=getgenv and getgenv().__TocEnv
if gEnv and gEnv.ensureCaveState then gEnv.ensureCaveState(true,stopCond)end
end local wt=os.clock()while os.clock()-wt<2.5 and not(markerPath and resolvePath(markerPath))do
task.wait(0.1)end
chosen,sawLocked,candList=findChosenStation()if not chosen and sawLocked then
state.stationLockCooldown[cdKey]=os.clock()+20
end
end
end local usedFallback=false
if not chosen and(filterSet or markerPath)then local fb=getUnlockedStations(statCap,nil)chosen=fb[1]candList=fb
usedFallback=true
end
if not chosen then
state.rushMountUntil=nil
state.statusText="No unlocked "..statCap.." station!"task.wait(1)return false
end local queue={}local seenCand={}local function pushCand(item)if not item then return end local k=item.skipKey or(tostring(item.stationType).."@"..tostring(item.pos))if not seenCand[k]then
seenCand[k]=true
table.insert(queue,item)end
end
pushCand(chosen)if(not filterSet)or usedFallback then
for _,item in ipairs(candList or{})do
pushCand(item)if #queue>=3 then break end
end
end local mountedStation=false
for _,cand in ipairs(queue)do
if not state.running or not state.autoQuest or isInTrialOrBreakthrough()or stopCond()then
state.rushMountUntil=nil
return false
end
chosen=cand local function markSkip()local _,hChk=getChar()if not filterSet and chosen.skipKey and state.running and state.autoQuest and hChk and hChk.Health>0
and not isInTrialOrBreakthrough()and not(stopCond and stopCond())then
state.stationSkipUntil=state.stationSkipUntil or{}state.stationSkipUntil[chosen.skipKey]=os.clock()+45
end
end
if chosen.isZone then
if chosen.pos and not isCavePos(chosen.pos)then
armStationRush(chosen.pos)else
state.rushMountUntil=nil
end local gEnvZ=getgenv and getgenv().__TocEnv local trainToolFn=(gEnvZ and gEnvZ.trainWithTool)or trainWithTool local okZone=trainToolFn(chosen.toolName,chosen.pos,stopCond,chosen,usedFallback and nil or filterSet,preferBest or usedFallback or(filterSet==nil))if okZone then
return true
end
markSkip()else local candReady=true
if(chosen.inCave==true)~=isInCaveNow()then local gEnv=getgenv and getgenv().__TocEnv
if gEnv and gEnv.ensureCaveState then
leaveStation()if not gEnv.ensureCaveState(chosen.inCave==true,stopCond)then
candReady=false
end
end
end
if candReady and(not chosen.prompt or not chosen.prompt.Parent)then
if chosen.pos then
leaveStation()state.statusText="Heading to "..tostring(chosen.stationType or statCap).."..."armStationRush(chosen.pos)local reached=travelTo(chosen.pos+Vector3.new(0,2,0),stopCond)local _,_,rpNow=getChar()if reached or(rpNow and(rpNow.Position-chosen.pos).Magnitude<=55)then
safeRequestStreamAround(chosen.pos,0.8)local wt=os.clock()while os.clock()-wt<4.5 do local bestMatch,bestMatchDist=nil,math.huge
for _,c in ipairs(getUnlockedStations(statCap,nil))do
if c.stationType==chosen.stationType and c.prompt and c.prompt.Parent then local dMatch=(chosen.pos and c.pos)and(c.pos-chosen.pos).Magnitude or 0
if not bestMatch or((not c.skipped and bestMatch.skipped)or((c.skipped==bestMatch.skipped)and dMatch<bestMatchDist))then
bestMatch=c
bestMatchDist=dMatch
end
end
end
if bestMatch then
chosen=bestMatch
break
end
task.wait(0.12)end
end
end
if not chosen.prompt or not chosen.prompt.Parent then
candReady=false
end
end
if candReady then
state.statusText=string.format(usedFallback and "Pre-farming %s @ %s (x%s)"or "Training %s @ %s (x%s)",statCap,tostring(chosen.stationType),tostring(chosen.mult))if lp:GetAttribute("CurrentTrainingStation")~=chosen.stationType then
leaveStation()local _,hmPre,rpPre=getChar()if isFlightBusyOrResidual(hmPre,rpPre)and(not chosen.pos or not rpPre or(rpPre.Position-chosen.pos).Magnitude<=28)then
ensureFlight(false)end local gEnvS=getgenv and getgenv().__TocEnv local saveShrineFn=(gEnvS and gEnvS.maybeSaveTrainShrine)or maybeSaveTrainShrine
saveShrineFn(chosen.pos)local function isMountedNow()return lp:GetAttribute("CurrentTrainingStation")~=nil
end local _,_,rpArr=getChar()if not rpArr or not chosen.pos or(rpArr.Position-chosen.pos).Magnitude>28 then
armStationRush(chosen.pos)else
state.rushMountUntil=nil
end local mounted=triggerPrompt(chosen.prompt,Vector3.new(0,1.5,0),true,isMountedNow)or triggerPrompt(chosen.prompt,Vector3.new(0,1.5,-3.5),true,isMountedNow)if not mounted and not isMountedNow()then
state.rushMountUntil=nil local _,hmRetry,rpRetry=getChar()if isFlightBusyOrResidual(hmRetry,rpRetry)then
ensureFlight(false)end
task.wait(0.15)if chosen.prompt and chosen.prompt.Parent then
mounted=triggerPrompt(chosen.prompt,Vector3.new(0,1.5,-2.8),false,isMountedNow)end
end
if mounted and not isMountedNow()then local t=os.clock()while lp:GetAttribute("CurrentTrainingStation")==nil and os.clock()-t<1.8 do
task.wait(0.03)end
end
state.rushMountUntil=nil
end
if lp:GetAttribute("CurrentTrainingStation")~=nil then
mountedStation=true
break
end local _,hmStuck,rpStuck=getChar()if isFlightBusyOrResidual(hmStuck,rpStuck)then
ensureFlight(false)end
end
state.rushMountUntil=nil
markSkip()end
end
if not mountedStation or lp:GetAttribute("CurrentTrainingStation")==nil then
state.rushMountUntil=nil
return false
end local startRealm,startStage=readCurProgress()local mountedAt=os.clock()local lastCheck=os.clock()local lastUnlockCheck=os.clock()local lastUpdCheck=os.clock()local lastUrgentBossChk=mountedAt local lastUrgentChestChk=mountedAt local lastDangerT=0 local didEntryPill=false
state.activeTrainMult=chosen.mult or 1 local lastStationFire=0 local function fireStationIfIdle()if not state.running or not state.autoQuest then return end
if lp:GetAttribute("CurrentTrainingStation")==nil then return end
if lp:GetAttribute("TrainingStationState")=="Idle"and lp:GetAttribute("IsBreakingThrough")~=true then local nowF=os.clock()if nowF-lastStationFire>=0.16 then
lastStationFire=nowF
state.lastStationActionAt=nowF
R.TrainingStationAction:FireServer()end
end
end
if state._stationStateConn then
pcall(function()state._stationStateConn:Disconnect()end)state._stationStateConn=nil
end local stStateConn=lp:GetAttributeChangedSignal("TrainingStationState"):Connect(fireStationIfIdle)state._stationStateConn=stStateConn local function cleanupStationLoop()if stStateConn then
pcall(function()stStateConn:Disconnect()end)if state._stationStateConn==stStateConn then
state._stationStateConn=nil
end
stStateConn=nil
end
state.activeTrainMult=nil
end
fireStationIfIdle()while state.running and state.autoQuest and not isInTrialOrBreakthrough()and not stopCond()do
touchLoopBeat()if lp:GetAttribute("CurrentTrainingStation")==nil then
break
end local nowT=os.clock()if nowT-lastDangerT>=0.45 or lp:GetAttribute("DangerKind")=="Mob"or(state.dangerAlert and nowT<state.dangerAlert.untilAt)then
lastDangerT=nowT local gEv=getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded
if gEv and gEv(nil,{training=true})then
cleanupStationLoop()return false
end
end
if isFlyingNow()then
ensureFlight(false)end
fireStationIfIdle()if not didEntryPill and lp:GetAttribute("TrainingStationState")=="Action"and lp:GetAttribute("IsBreakingThrough")~=true then
didEntryPill=true
state.lastPillCheck=0
ensurePillBuff(statCap)end
if os.clock()-lastUnlockCheck>2.5 then
lastUnlockCheck=os.clock()local nowUnlocked=false local curR,curS=readCurProgress()if usedFallback then
if curR>startRealm or curS>startStage then
nowUnlocked=true
elseif markerPath then local tInst=resolvePath(markerPath)local pr=tInst and tInst:FindFirstChildWhichIsA("ProximityPrompt",true)if pr and pr.Parent then local reqR=pr.Parent:GetAttribute("StationRealm")or 0 local reqS=pr.Parent:GetAttribute("RequiredStage")or 1
nowUnlocked=(curR>reqR)or(curR==reqR and curS>=reqS)end
elseif filterSet then
nowUnlocked=#getUnlockedStations(statCap,filterSet)>0
end
elseif(not filterSet or preferBest or(filterSet and next(filterSet)))and os.clock()-mountedAt>=5.0 then local bestNow=getUnlockedStations(statCap,filterSet,nil,245)[1]if bestNow and not bestNow.skipped and bestNow.mult>(chosen.mult or 1)then
nowUnlocked=true
end
end
if nowUnlocked then break end
end
if os.clock()-lastCheck>4 then
lastCheck=os.clock()ensurePillBuff(statCap)end
if nowT-mountedAt>=0.8 then
if state.autoBossHunt and(state._bossSpawnDirty or nowT-lastUrgentBossChk>=1.2)then
state._bossSpawnDirty=false
lastUrgentBossChk=nowT
if hasReadyOpBossHunt(true)then break end
end
if state.autoChests and(state._chestSpawnDirty or nowT-lastUrgentChestChk>=1.5)then
state._chestSpawnDirty=false
lastUrgentChestChk=nowT
if hasReadyMapChest(true,false,chosen.mult,true)then break end
end
end
if os.clock()-lastUpdCheck>18 then
lastUpdCheck=os.clock()local gEnvM=getgenv and getgenv().__TocEnv local maintFn=(gEnvM and gEnvM.periodicTrainMaint)or periodicTrainMaint
if maintFn(statCap,chosen.mult)then
break
end
end
task.wait(0.04)end
cleanupStationLoop()leaveStation()return true
end
maybeSaveTrainShrine=function(pos)if not pos then return end local _,_,hrp=getChar()if not hrp then return end
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-pos).Magnitude<=420 then
return
end
end
if(hrp.Position-pos).Magnitude<=65 then
autoSaveNearestShrine(pos,45)end
end
periodicTrainMaint=function(statCap,mult)claimAllRewards()autoUpgradeMeridians()autoEquipBestTitle(statCap)autoOptimizeBloodline(statCap)equipBestRoots(statCap)equipBestManual(statCap)pcall(autoClaimSectFree)pcall(autoCombineMapFragments)pcall(autoRefineMaxedManuals)if needsHeavensBlessing(statCap)then
return true
end
return hasAffordableManualUpgrade()or hasReadyOpBossHunt(true)or shouldFarmStonesForManual()or hasReadyMapChest(true,false,mult,true)end
trainWithTool=function(toolName,targetPos,stopCond,zoneInfo,zoneFilter,zonePreferBest)leaveStation()local statCap=toolName=="Qi Gathering"and "Qi"or "Physique"local areaLabel=tostring((zoneInfo and(zoneInfo.areaName or zoneInfo.stationType))or toolName)local isZoneTarget=zoneInfo~=nil and(zoneInfo.isZone==true or findQiAreaPart(zoneInfo.areaName or zoneInfo.stationType)~=nil)if isZoneTarget and not zoneInfo.isZone then
zoneInfo.isZone=true
end local failedZoneSpots={}local origPos=targetPos local landPos=targetPos local _,_,hrpInit=getChar()local alreadyInZone=isZoneTarget and hrpInit and isCurrentlyInTargetZone(hrpInit.Position,zoneInfo,statCap)if alreadyInZone then
landPos=hrpInit.Position
state.rushMountUntil=nil
elseif origPos then
state.statusText="Heading to "..areaLabel.."..."if isZoneTarget then
landPos=resolveZoneStandPos(zoneInfo,hrpInit and hrpInit.Position,failedZoneSpots)or origPos
else local fl0=rayFloor(origPos+Vector3.new(0,40,0),-180)if fl0 and fl0.Position.Y>=origPos.Y-28 then
landPos=fl0.Position
end
end
if not travelTo(landPos+Vector3.new(0,3.5,0),stopCond)then
state.rushMountUntil=nil
return false
end
safeRequestStreamAround(landPos,0.45)local _,_,hrpLand=getChar()if isZoneTarget then
if hrpLand and isCurrentlyInTargetZone(hrpLand.Position,zoneInfo,statCap)then
landPos=hrpLand.Position
else local refined=resolveZoneStandPos(zoneInfo,(hrpLand and hrpLand.Position)or landPos,failedZoneSpots)if refined then
landPos=refined local flatDiff=hrpLand and Vector2.new(hrpLand.Position.X-landPos.X,hrpLand.Position.Z-landPos.Z).Magnitude or 999 local yDiff=hrpLand and math.abs(hrpLand.Position.Y-landPos.Y)or 999
if flatDiff>18 or yDiff>14 then
travelTo(landPos+Vector3.new(0,3.5,0),stopCond)end
end
end
else local probeY=math.max(origPos.Y+80,(hrpLand and hrpLand.Position.Y or origPos.Y)+120)local fl1=rayFloor(Vector3.new(origPos.X,probeY,origPos.Z),-300)local wtS=os.clock()while(not fl1 or fl1.Position.Y<origPos.Y-28)and os.clock()-wtS<0.6 do
task.wait(0.1)fl1=rayFloor(Vector3.new(origPos.X,probeY,origPos.Z),-300)end
if fl1 and(fl1.Position.Y>=origPos.Y-28 or not rayFloor(origPos+Vector3.new(0,40,0),-180))then
landPos=fl1.Position
end
if rescueIfUnderground(landPos)then
_,_,hrpLand=getChar()end
if hrpLand then local flatDiff=Vector2.new(hrpLand.Position.X-landPos.X,hrpLand.Position.Z-landPos.Z).Magnitude local yDiff=math.abs(hrpLand.Position.Y-landPos.Y)if flatDiff>16 or yDiff>14 then
travelTo(landPos+Vector3.new(0,3.5,0),stopCond)rescueIfUnderground(landPos)end
end
end
maybeSaveTrainShrine(landPos)state.rushMountUntil=nil
end local _,hmPre,rpPre=getChar()if isFlightBusyOrResidual(hmPre,rpPre)then
ensureFlight(false)end local char,hum=getChar()if not char or not hum then return false end local tool=lp.Backpack:FindFirstChild(toolName)or char:FindFirstChild(toolName)if not tool then return false end
autoEquipBestTitle(statCap)autoOptimizeBloodline(statCap)equipBestRoots(statCap)equipBestManual(statCap)hum:EquipTool(tool)if zoneInfo and zoneInfo.mult then
state.statusText=string.format("Training %s @ %s (x%s)",statCap,tostring(zoneInfo.areaName or zoneInfo.stationType),tostring(zoneInfo.mult))elseif zoneInfo and zoneInfo.areaName then
state.statusText="Training "..statCap.." @ "..tostring(zoneInfo.areaName)else
state.statusText="Tool training: "..toolName
end local function finishTool()state.isToolTraining=false
state.toolTrainingStat=nil
if state.autoPausePills then
syncAutoPausePills(true)end local _,hEnd=getChar()if hEnd then pcall(function()hEnd:UnequipTools()end)end local tEx=os.clock()while lp:GetAttribute("TrainingState")=="Exiting"and os.clock()-tEx<0.8 do
task.wait(0.05)end
end local mountedAt=os.clock()local lastPillT,lastUnlockT,lastUpdT,lastDangerT,zoneInactiveSince,zoneRetryCount=os.clock(),os.clock(),os.clock(),0,0,0 local lastUrgentBossChk,lastUrgentChestChk=mountedAt,mountedAt
if state.running and state.autoQuest and not isInTrialOrBreakthrough()and not stopCond()then
state.isToolTraining=true
state.toolTrainingStat=statCap
state.lastPillCheck=0
ensurePillBuff(statCap)end
while state.running and state.autoQuest and not isInTrialOrBreakthrough()and not stopCond()do
touchLoopBeat()local c2,h2,r2=getChar()if not c2 or not h2 or h2.Health<=0 then break end local nowT=os.clock()if nowT-lastDangerT>=0.45 or lp:GetAttribute("DangerKind")=="Mob"or(state.dangerAlert and nowT<state.dangerAlert.untilAt)then
lastDangerT=nowT local gEv=getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded
if gEv and gEv(nil,{training=true})then
finishTool()return false
end
end
if isFlyingNow()then
ensureFlight(false)end
if landPos and r2 and r2.Position.Y<landPos.Y-2.5 and not(isZoneTarget and isOpenSkyStandable(r2.Position))then
rescueIfUnderground(landPos)_,_,r2=getChar()end local outOfBounds=false
if landPos and r2 and not isFlyingNow()then
if isZoneTarget then
outOfBounds=not isCurrentlyInTargetZone(r2.Position,zoneInfo,statCap)else
outOfBounds=(r2.Position-landPos).Magnitude>28
end
end
if outOfBounds then
pcall(function()h2:UnequipTools()end)state.statusText="Returning to "..areaLabel.."..."if isZoneTarget then
landPos=resolveZoneStandPos(zoneInfo,r2.Position,failedZoneSpots)or landPos
end
travelTo(landPos+Vector3.new(0,3.5,0),stopCond)ensureFlight(false)if not isZoneTarget or not isOpenSkyStandable(r2.Position)then
rescueIfUnderground(landPos)end
end
if not tool or not tool.Parent then
tool=lp.Backpack:FindFirstChild(toolName)or c2:FindFirstChild(toolName)if not tool then break end
end
if tool.Parent~=c2 then
pcall(function()h2:EquipTool(tool)end)end
if toolName~="Qi Gathering"or(lp:GetAttribute("TrainingState")~="Training"and lp:GetAttribute("TrainingState")~="Entering")then
pcall(function()tool:Activate()end)end
if isZoneTarget and zoneInfo.mult and zoneInfo.mult>=100 and r2 and not isFlyingNow()and not outOfBounds then local areaAttr=(statCap=="Qi")and "CurrentQiAreaMultiplier"or "CurrentPhysiqueAreaMultiplier"local activeAreaMult=tonumber(lp:GetAttribute(areaAttr))or 1
if activeAreaMult<zoneInfo.mult and(lp:GetAttribute("TrainingState")=="Training"or lp:GetAttribute("TrainingState")=="Entering")then
if zoneInactiveSince==0 then
zoneInactiveSince=nowT
elseif nowT-zoneInactiveSince>=2.2 then
zoneInactiveSince=nowT
zoneRetryCount=zoneRetryCount+1
if zoneRetryCount>3 then
finishTool()return false
end
table.insert(failedZoneSpots,r2.Position)pcall(function()h2:UnequipTools()end)local retryPos=resolveZoneStandPos(zoneInfo,r2.Position,failedZoneSpots)or origPos
landPos=retryPos or landPos
safeRequestStreamAround(landPos,0.5)travelTo(landPos+Vector3.new(0,3.5,0),stopCond)ensureFlight(false)if not isOpenSkyStandable(landPos)then
rescueIfUnderground(landPos)end
end
else
zoneInactiveSince=0
zoneRetryCount=0
end
else
zoneInactiveSince=0
end
if zoneInfo and zoneInfo.mult and(not zoneFilter or zonePreferBest)and nowT-lastUnlockT>2.5 and nowT-mountedAt>=5.0 then
lastUnlockT=nowT local bestNow=getUnlockedStations(statCap,zoneFilter,nil,245)[1]if bestNow and not bestNow.skipped and bestNow.mult>(zoneInfo.mult or 1)then
break
end
end
if nowT-lastPillT>4 then
lastPillT=nowT
ensurePillBuff(statCap)end
if nowT-mountedAt>=0.8 then
if state.autoBossHunt and(state._bossSpawnDirty or nowT-lastUrgentBossChk>=1.2)then
state._bossSpawnDirty=false
lastUrgentBossChk=nowT
if hasReadyOpBossHunt(true)then break end
end
if state.autoChests and(state._chestSpawnDirty or nowT-lastUrgentChestChk>=1.5)then
state._chestSpawnDirty=false
lastUrgentChestChk=nowT
if hasReadyMapChest(true,false,zoneInfo and zoneInfo.mult or 1,true)then break end
end
end
if nowT-lastUpdT>18 then
lastUpdT=nowT
if periodicTrainMaint(statCap,zoneInfo and zoneInfo.mult or 1)then
break
end
end
task.wait(0.12)end
finishTool()return true
end
E.BOSS_DROP_DEFS,E.collectMapChests,E.collectReadyBosses,E.farmStonesForManual,E.getUnlockedStations,E.hasReadyMapChest,E.hasReadyOpBossHunt,E.isBossMob=BOSS_DROP_DEFS,collectMapChests,collectReadyBosses,farmStonesForManual,getUnlockedStations,hasReadyMapChest,hasReadyOpBossHunt,isBossMob
E.isBossSelected,E.isChestAllowed,E.maybeSaveTrainShrine,E.periodicTrainMaint,E.pickFastestStatToFarm,E.scanLiveMapChests,E.shouldFarmStonesForManual,E.talkToNpc=isBossSelected,isChestAllowed,maybeSaveTrainShrine,periodicTrainMaint,pickFastestStatToFarm,scanLiveMapChests,shouldFarmStonesForManual,talkToNpc
E.trainAtStation,E.trainWithTool=trainAtStation,trainWithTool
