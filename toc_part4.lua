local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local R,RARITY_RANK,Remotes,buildNavExcludes,clearFlightAttrs,ensureCaveState,ensureFlight,getChar,getDangerMobs,getPromptPos=E.R,E.RARITY_RANK,E.Remotes,E.buildNavExcludes,E.clearFlightAttrs,E.ensureCaveState,E.ensureFlight,E.getChar,E.getDangerMobs,E.getPromptPos
local invokeShrineActionAt,isCavePos,isFlightBusyOrResidual,isInCaveNow,isInTrialOrBreakthrough,leaveStation,lp,pickClearApproachPos,safeInvoke,setFlightWKey=E.invokeShrineActionAt,E.isCavePos,E.isFlightBusyOrResidual,E.isInCaveNow,E.isInTrialOrBreakthrough,E.leaveStation,E.lp,E.pickClearApproachPos,E.safeInvoke,E.setFlightWKey
local state,toVec3,touchLoopBeat,travelTo,triggerPrompt=E.state,E.toVec3,E.touchLoopBeat,E.travelTo,E.triggerPrompt
local function autoSaveNearestShrine(refPos,maxDist)if not state.autoSaveShrine or not state.running or not state.autoQuest then return false end
if isInCaveNow()or isCavePos(refPos)or isInTrialOrBreakthrough()then return false end
if lp:GetAttribute("ShrinesTaught")~=true or lp:GetAttribute("TrainingType")=="RootAwakening"then return false end local folder=workspace.World1:FindFirstChild("SpawnShrines")if not folder then return false end local _,_,hrp=getChar()if not hrp then return false end local anchor=refPos or hrp.Position
 local bestShrine,bestPrompt,bestPos,bestId,bestDist=nil,nil,nil,nil,maxDist or math.huge
for _,s in ipairs(folder:GetChildren())do local pr=s:FindFirstChild("SetSpawnPrompt",true)or s:FindFirstChildWhichIsA("ProximityPrompt",true)if pr and pr.Enabled and pr.Parent then local pPos=getPromptPos(pr)if pPos then local d=(pPos-anchor).Magnitude
if d<bestDist then
bestDist=d
bestShrine=s
bestPrompt=pr
bestPos=pPos
bestId=s:GetAttribute("ShrineId")or s.Name
end
end
end
end local curSpawn=lp:GetAttribute("SpawnShrine")if not bestShrine or not bestId or curSpawn==bestId or state.savedShrineId==bestId then
return false
end
if bestPos then
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-bestPos).Magnitude<=300 then
return false
end
end
end local prevStatus=state.statusText
state.statusText="Saving spawn @ "..tostring(bestShrine:GetAttribute("ShrineName")or bestShrine.Name)local okSrv=invokeShrineActionAt(bestId,bestPos,bestPrompt,"SetSpawn",nil)local okSave=okSrv or(lp:GetAttribute("SpawnShrine")==bestId)if okSave then
state.savedShrineId=bestId
state.savedShrinePos=bestPos
task.wait(0.2)end
state.statusText=prevStatus
return okSave
end
table.insert(state.conns,lp.CharacterAdded:Connect(function(char)task.spawn(function()local hrp=char:WaitForChild("HumanoidRootPart",8)task.wait(0.4)local srvSpawn=lp:GetAttribute("SpawnShrine")if srvSpawn then
state.savedShrineId=srvSpawn
elseif hrp and state.savedShrinePos and(hrp.Position-state.savedShrinePos).Magnitude>140 then
state.savedShrineId=nil
end
end)end))
local function claimAllRewards()if not state.autoUpgrade or isInTrialOrBreakthrough()then return end
if os.clock()-state.lastRewardCheck<45 then return end
state.lastRewardCheck=os.clock()local ok,rs=safeInvoke(R.GetRewardsState,5.5)if not ok or type(rs)~="table"then return end
if rs.daily and not rs.daily.claimedToday then
safeInvoke(R.ClaimReward,5.5,"Daily",rs.daily.current)task.wait(1.1)end
if rs.playtime and type(rs.playtime.claimed)=="table"then local secs=tonumber(rs.playtime.seconds)or 0 local okCfg,cfg=pcall(function()return require(ReplicatedStorage.Modules.RewardsConfig)end)if okCfg and cfg and cfg.Playtime then
for i,entry in ipairs(cfg.Playtime)do
if not rs.playtime.claimed[i]and secs>=(entry.minutes or 9999)*60 then
safeInvoke(R.ClaimReward,5.5,"Playtime",i)task.wait(1.15)end
end
end
end
end
local function autoOptimizeAptitude()if not state.autoUpgrade or isInTrialOrBreakthrough()then return end local tokens=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("AptitudeAwakeningTokens")and lp.Stats.AptitudeAwakeningTokens.Value or 0
if tokens<=0 then return end local ok,tState=safeInvoke(R.GetTalentState,5.5)if not ok or type(tState)~="table"then return end local curRarity=tState.aptitude and tState.aptitude.rarity or "Common"
 local curRank=RARITY_RANK[curRarity]or 99 local okTim,rollTiming=pcall(function()return require(ReplicatedStorage.Modules.AptitudeRollTiming)end)
 local minRevealTbl=(okTim and type(rollTiming)=="table"and type(rollTiming.MinimumReveal)=="table")and rollTiming.MinimumReveal or nil local function shouldStop(rank,rem)if rank>=4 then return true end
if rank>=3 and rem<10 then return true end
if rank>=2 and rem<=2 then return true end
return false
end
if shouldStop(curRank,tokens)then return end
leaveStation()state.statusText="Rolling Aptitude ("..tokens.." tokens)..."while state.running and state.autoUpgrade and tokens>0 and not shouldStop(curRank,tokens)do
touchLoopBeat()state.lastAptRoll=nil
R.RequestRollAptitude:FireServer()local t=os.clock()while not state.lastAptRoll and os.clock()-t<4.5 do
task.wait(0.05)end local res=state.lastAptRoll
if not res or not res.success or type(res.result)~="table"then
task.wait(1.2)break
end
curRarity=res.result.rarity or curRarity
curRank=RARITY_RANK[curRarity]or 99
tokens=lp.Stats.AptitudeAwakeningTokens.Value
state.statusText=string.format("Rolled %s (%s)!",tostring(res.result.displayName),curRarity)local minRev=minRevealTbl and tonumber(minRevealTbl[curRarity])or nil local waitSec=minRev and(minRev+0.1)or 1.05
task.wait(waitSec)end
end
local function equipBestRoots(context,force)if not state.autoUpgrade then return end local now=os.clock()if not force and state._lastRootsCtx==context and now-(state._lastRootsAt or 0)<45 then
return
end local ok,rState=safeInvoke(R.GetRootState,5.5)if not ok or type(rState)~="table"then return end
state._lastRootsCtx=context
state._lastRootsAt=os.clock()local unlockedSlots=tonumber(rState.unlockedSlots)or 1 local ownedList={}for rootId,owned in pairs(rState.ownedRoots or{})do
if owned then local info=rState.roots and rState.roots[rootId]local qM=info and tonumber(info.qiMultiplier)or 1 local pM=info and tonumber(info.physiqueMultiplier)or 1 local eM=info and tonumber(info.manualExpMultiplier)or 1 local mainScore,supScore
if context=="Physique"then
mainScore=pM*100+qM*15+eM*5
supScore=pM*100+eM*12+qM*5
elseif context=="Qi"then
mainScore=qM*100+pM*15+eM*5
supScore=qM*100+eM*12+pM*5
else
mainScore=(pM+qM)*60+eM*5
supScore=mainScore
end
table.insert(ownedList,{id=rootId,mainScore=mainScore,supScore=supScore})end
end
if #ownedList==0 then return end
table.sort(ownedList,function(a,b)return a.mainScore>b.mainScore end)
 local mainPick=table.remove(ownedList,1)table.sort(ownedList,function(a,b)return a.supScore>b.supScore end)table.insert(ownedList,1,mainPick)
 local equipped=rState.equippedRoots or{}for slot =1,unlockedSlots do local best=ownedList[slot]if best and equipped[tostring(slot)]~=best.id and equipped[slot]~=best.id then
safeInvoke(R.EquipRoot,5.5,best.id,slot)task.wait(0.15)end
end
end
local function autoEquipBestTitle(context,targetMeta)if not state.autoUpgrade or isInTrialOrBreakthrough()then return end local tKey=(type(targetMeta)=="table"and targetMeta.key)or tostring(context)
 local now=os.clock()if state.lastTitleContext==context and state.lastTitleTargetKey==tKey and now-(state.lastTitleCheck or 0)<20 then return end
state.lastTitleCheck=now
state.lastTitleContext=context
state.lastTitleTargetKey=tKey local getR=R.GetTitleState or Remotes:FindFirstChild("GetTitleState")local sbR=R.SetBonusTitle or Remotes:FindFirstChild("SetBonusTitle")local eqR=R.EquipTitle or Remotes:FindFirstChild("EquipTitle")local applyR=sbR or eqR
if not getR or not applyR then return end local ts=state.cachedTitleState
if type(ts)~="table"or type(ts.owned)~="table"or(now-(state.lastTitleFetchAt or 0)>=45)then local ok,fresh=safeInvoke(getR,5.5)if ok and type(fresh)=="table"and type(fresh.owned)=="table"then
state.cachedTitleState=fresh
state.lastTitleFetchAt=os.clock()ts=fresh
elseif type(ts)~="table"or type(ts.owned)~="table"then
return
end
end local okCfg,TitleConfig=pcall(function()return require(ReplicatedStorage.Modules.TitleConfig)end)if not okCfg or type(TitleConfig)~="table"or type(TitleConfig.Titles)~="table"then return end local bestId,bestScore=nil,-1
for id,isOwned in pairs(ts.owned)do
if isOwned then local info=TitleConfig.Titles[id]local b=info and info.bonus local s=0
if type(b)=="table"then local amt=tonumber(b.amount)or 0
if b.kind=="cultivation"then
s=(context=="Combat"or context=="Stones")and(amt*35)or(amt*300)elseif b.kind=="qiGain"then
s=(context=="Qi")and(amt*260)or(amt*60)elseif b.kind=="physiqueGain"then
s=(context=="Physique")and(amt*260)or(amt*60)elseif b.kind=="damage"then
if context=="Combat"then local w
if b.target=="All"then
w=240
elseif type(targetMeta)=="table"then
if b.target=="Bosses"then w=targetMeta.isBoss and 260 or 0
elseif b.target=="Mobs"then w=(not targetMeta.isBoss)and 260 or 0
else w=targetMeta[b.target]and 290 or 0 end
else
w=(b.target=="Mobs"and 160)or(b.target=="Bosses"and 150)or 110
end
s=amt*w
else
s=amt*((b.target=="All")and 40 or 10)end
elseif b.kind=="maxHealth"then
s=(context=="Combat")and(amt*90)or(amt*35)elseif b.kind=="spiritStones"then
s=(context=="Stones")and(amt*350)or(amt*50)end
end
if s>bestScore then
bestScore=s
bestId=id
end
end
end local curActive=sbR and(ts.bonus or ts.equipped)or ts.equipped
if bestId and bestId~=curActive then
if os.clock()-(state.lastTitleRemoteAt or 0)<1.6 then
state.lastTitleCheck=os.clock()-17
return
end
state.lastTitleRemoteAt=os.clock()local eqOk,eqRet=safeInvoke(applyR,5.5,bestId)if eqOk and eqRet then
if sbR then
ts.bonus=bestId
else
ts.equipped=bestId
end
else
state.lastTitleCheck=os.clock()-16
end
end
end
local function autoOptimizeBloodline(context)if not state.autoUpgrade or isInTrialOrBreakthrough()then return end
if os.clock()-(state.lastBloodlineCheck or 0)<22 and context==state.lastBloodlineContext then return end
state.lastBloodlineCheck=os.clock()state.lastBloodlineContext=context local br=R.BloodlineRequest or Remotes:FindFirstChild("BloodlineRequest")if not br then return end local okCfg,BC=pcall(function()return require(ReplicatedStorage.Modules.BloodlineConfig)end)if not okCfg or type(BC)~="table"or type(BC.Bloodlines)~="table"then return end local okP,r1,r2,r3=safeInvoke(br,5.5,"state")if not okP or not r1 then return end
 local bs=(type(r3)=="table"and r3)or(type(r2)=="table"and r2)if type(bs)~="table"or not bs.ready then return end local function scoreBloodline(id,purity)
 local cfg=BC.Bloodlines[id]if not cfg or cfg.adminOnly then return-1 end local frac=math.clamp((tonumber(purity)or 0)/100,0,1)
 local b=cfg.bonuses or{}local qB=((tonumber(b.qi)or 1)-1)*frac local pB=((tonumber(b.physique)or 1)-1)*frac local dB=(tonumber(b.damage)or 0)*frac local rB=(tonumber(b.regen)or 0)*frac local w=context=="Qi"and{120,30,80,40}or(context=="Combat"and{40,70,260,60}or{30,120,90,40})return qB*w[1]+pB*w[2]+dB*w[3]+rB*w[4]end local ess=type(bs.essence)=="table"and bs.essence or{}
 local owned=type(bs.owned)=="table"and bs.owned or{}local cap=math.floor(tonumber(bs.cap)or 30)local candidates={}for id,cfg in pairs(BC.Bloodlines)do
if type(cfg)=="table"and not cfg.adminOnly then local have=owned[id]local curP=have and(tonumber(type(have)=="table"and have.purity or 0)or 0)or 100
table.insert(candidates,{id=id,cfg=cfg,sc=scoreBloodline(id,curP),pot=scoreBloodline(id,100)})end
end
table.sort(candidates,function(a,b)return a.pot>b.pot end)
 local needAwaken,needSwitch,needPurify,needExtraPurify=false,false,false,false local bestOwnedId,bestOwnedScore=nil,-1
for _,item in ipairs(candidates)do local id,cfg=item.id,item.cfg local have=owned[id]local eAmt=math.floor(tonumber(ess[id])or 0)if not have and cfg.awakenCost and eAmt>=cfg.awakenCost then
needAwaken=true
end
if have then
if item.sc>bestOwnedScore then
bestOwnedScore=item.sc
bestOwnedId=id
end local curP=math.floor(tonumber(type(have)=="table"and have.purity or 0)or 0)local pCost=tonumber(cfg.essencePerPurity)or 1
if curP<cap and curP<100 and eAmt>=pCost*12 then
needExtraPurify=true
end
end
end local actInfo=bs.active and owned[bs.active]local actScore=actInfo and scoreBloodline(bs.active,tonumber(type(actInfo)=="table"and actInfo.purity or 0)or 0)or-1
if bestOwnedId and bs.active~=bestOwnedId and bestOwnedScore>actScore*1.01 and(tonumber(bs.switchCooldown)or 0)<=0 then
needSwitch=true
end local purifyTarget=bestOwnedId or bs.active
if purifyTarget and owned[purifyTarget]then local cfg=BC.Bloodlines[purifyTarget]local info=owned[purifyTarget]local curPur=math.floor(tonumber(type(info)=="table"and info.purity or 0)or 0)local perP=cfg and tonumber(cfg.essencePerPurity)or 1 local eAmt=math.floor(tonumber(ess[purifyTarget])or 0)local _,_,cHrp=getChar()local bloodAltar=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("BloodlineAltar")
 local nearAltar=cHrp and bloodAltar and(cHrp.Position-bloodAltar:GetPivot().Position).Magnitude<=140
if curPur<cap and curPur<100 and eAmt>=perP*((isInCaveNow()and nearAltar)and 6 or 10)then
needPurify=true
end
end
if not needAwaken and not needSwitch and not needPurify and not(isInCaveNow()and needExtraPurify)then return end local altar=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("BloodlineAltar")if not altar then return end local altarPos=altar:GetPivot().Position
if not isInCaveNow()then
if not needAwaken and not needPurify then return end
if not ensureCaveState(true)then return end
end local _,_,hrp=getChar()if not hrp then return end
if(hrp.Position-altarPos).Magnitude>14 then
if isInCaveNow()and(hrp.Position-altarPos).Magnitude>140 and not needAwaken and not needSwitch and not needPurify and not needExtraPurify then
return
end
state.statusText="Visiting Bloodline Altar..."if not travelTo(altarPos+Vector3.new(0,1.5,-4))then return end
end
for _,item in ipairs(candidates)do local id,cfg=item.id,item.cfg local have=owned[id]local eAmt=math.floor(tonumber(ess[id])or 0)if not have and cfg.awakenCost and eAmt>=cfg.awakenCost then local aOk,aRes=safeInvoke(br,5.5,"awaken",id)if aOk and aRes then
state.statusText="Awakened Bloodline: "..tostring(cfg.displayName or id)task.wait(0.3)local p2,s2,t2,u2=safeInvoke(br,5.5,"state")local ns=p2 and s2 and((type(u2)=="table"and u2)or(type(t2)=="table"and t2))if type(ns)=="table"then
bs=ns
owned=type(bs.owned)=="table"and bs.owned or{}ess=type(bs.essence)=="table"and bs.essence or{}end
end
end
end
bestOwnedId,bestOwnedScore=nil,-1
for _,item in ipairs(candidates)do local have=owned[item.id]if have then local scNow=scoreBloodline(item.id,tonumber(type(have)=="table"and have.purity or 0)or 0)if scNow>bestOwnedScore then
bestOwnedScore=scNow
bestOwnedId=item.id
end
end
end
if bestOwnedId and bs.active~=bestOwnedId and(tonumber(bs.switchCooldown)or 0)<=0 then
safeInvoke(br,5.5,"setActive",bestOwnedId)task.wait(0.25)end local function absorbForId(targetId,maxLoops)local cfg,info=BC.Bloodlines[targetId],owned[targetId]if not cfg or not info then return end local curPur=math.floor(tonumber(type(info)=="table"and info.purity or 0)or 0)
 local perP=tonumber(cfg.essencePerPurity)or 1 local eAmt=math.floor(tonumber(ess[targetId])or 0)local loops=0
while curPur<cap and curPur<100 and eAmt>=perP and loops<(maxLoops or 20)do
loops+=1 local rOk,rRet=safeInvoke(br,5.5,"absorb",targetId)if not rOk or not rRet then break end
eAmt-=perP
curPur+=1
task.wait(0.12)end
end local refineTarget=bestOwnedId or bs.active
if refineTarget and owned[refineTarget]then
absorbForId(refineTarget,25)end
for _,item in ipairs(candidates)do
if item.id~=refineTarget and owned[item.id]then
absorbForId(item.id,15)end
end
end
local function autoOptimizeRoots(forceVisit,context)if not state.autoUpgrade or isInTrialOrBreakthrough()then return end
if lp:GetAttribute("TrainingType")=="RootAwakening"then return end local tokens=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("RootAwakeningTokens")and lp.Stats.RootAwakeningTokens.Value or 0
 local essence=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("RootEssence")and lp.Stats.RootEssence.Value or 0
if tokens<=0 and essence<10 then
equipBestRoots(context)return
end local useAnywhere=state.rootAnywhereUnlocked local infoR=R.RootAltarInfo or Remotes:FindFirstChild("RootAltarInfo")if useAnywhere==nil or(not useAnywhere and os.clock()-(state.rootAnywhereCheckedAt or 0)>=60)then
state.rootAnywhereCheckedAt=os.clock()if infoR then local okI,rInfo=safeInvoke(infoR,5.5,"Anywhere")if okI and type(rInfo)=="table"and rInfo.unlocked==true then
useAnywhere=true
state.rootAnywhereUnlocked=true
else
useAnywhere=false
state.rootAnywhereUnlocked=false
end
end
end local altarPart=not useAnywhere and(workspace:FindFirstChild("Altar")and workspace.Altar:FindFirstChild("AltarStation")and workspace.Altar.AltarStation:FindFirstChild("Interaction"))or nil local targetArg=useAnywhere and "Anywhere"or altarPart
if not targetArg then
equipBestRoots(context)return
end
if not useAnywhere and not forceVisit and tokens<2 and essence<20 then
equipBestRoots(context)return
end local prevStatus=state.statusText
state.statusText=useAnywhere and "Awakening Spiritual Roots (Anywhere)..."or "Awakening Spiritual Roots..."local fails=0 local batchRolls=0
while state.running and state.autoUpgrade and not isInTrialOrBreakthrough()and batchRolls<45 do
touchLoopBeat()local tok=lp.Stats.RootAwakeningTokens.Value local ess=lp.Stats.RootEssence.Value local mode=(tok>0 and "Token")or(ess>=10 and "Essence")or nil
if not mode then break end local ok,succ,resTbl=safeInvoke(R.RootAltarAwaken,5.5,targetArg,mode)if ok and succ then
fails=0
batchRolls=batchRolls+1
if useAnywhere then local pace=type(resTbl)=="table"and tonumber(resTbl.pace)or 1.25
task.wait(math.clamp(pace+0.1,0.25,3.0))else local wtR=os.clock()while lp:GetAttribute("TrainingType")=="RootAwakening"and os.clock()-wtR<4.5 do
touchLoopBeat()task.wait(0.2)end
task.wait(1.0)end
else
fails=fails+1
if fails>=3 then break end
task.wait(1.4)end
end
if not useAnywhere then
pcall(function()R.RootAltarLeave:FireServer()end)local wt=os.clock()while lp:GetAttribute("TrainingType")=="RootAwakening"and os.clock()-wt<4 do
touchLoopBeat()task.wait(0.15)end
task.wait(0.3)end
state.statusText=prevStatus
equipBestRoots(context,batchRolls>0)end
local function maybeMeasureStele()if not state.autoUpgrade or isInCaveNow()or isInTrialOrBreakthrough()then return end
if os.clock()-(state.lastSteleAttempt or 0)<90 then return end local okCfg,SC=pcall(function()return require(ReplicatedStorage.Modules.SteleConfig)end)
 local stats=lp:FindFirstChild("Stats")local qVal=stats and stats:FindFirstChild("Qi")and tonumber(stats.Qi.Value)or 0 local pVal=stats and stats:FindFirstChild("Physique")and tonumber(stats.Physique.Value)or 0 local bestStat=math.max(qVal,pVal)local qualTier,ownedTier=0,0
if okCfg and type(SC)=="table"and type(SC.Tiers)=="table"then
for _,tier in pairs(SC.Tiers)do local idx=tonumber(tier.index)or 0
if bestStat>=(tonumber(tier.min)or math.huge)and idx>qualTier then
qualTier=idx
end
end local getR=R.GetTitleState or Remotes:FindFirstChild("GetTitleState")if getR then local okT,ts=safeInvoke(getR,5.5)if okT and type(ts)=="table"and type(ts.owned)=="table"then
for _,tier in pairs(SC.Tiers)do local idx=tonumber(tier.index)or 0
if tier.id and ts.owned[tier.id]and idx>ownedTier then
ownedTier=idx
end
end
if ts.owned.SteleBreaker then
state.lastSteleAttempt=os.clock()+3600
return
end
end
end
end
if qualTier<2 or qualTier<=ownedTier then
state.lastSteleAttempt=os.clock()return
end
state.lastSteleAttempt=os.clock()state.statusText="Testing Heaven-Measuring Stele..."leaveStation()local gEnv=getgenv and getgenv().__TocEnv local function stopFly()if gEnv and gEnv.isFlyingNow and gEnv.isFlyingNow()and gEnv.ensureFlight then gEnv.ensureFlight(false)end end local function getPr()return workspace:FindFirstChild("TitleTest")and workspace.TitleTest:FindFirstChild("StelePrompt",true)end
stopFly()local stPr=getPr()local stelePos=(stPr and stPr.Parent and(stPr.Parent:IsA("BasePart")and stPr.Parent.Position or stPr.Parent:GetPivot().Position))or Vector3.new(1003.4,79.5,70.6)if gEnv and gEnv.evadeLethalBossIfNeeded and gEnv.evadeLethalBossIfNeeded(nil,{dest=stelePos})then
state.lastSteleAttempt=os.clock()-75
return
end
if not stPr then travelTo(stelePos+Vector3.new(0,2,5));stPr=getPr()end
if stPr and stPr.Enabled and stPr.Parent then local steleEv,armed,gotResult=R.SteleEvent or Remotes:FindFirstChild("SteleEvent"),false,false local scConn=steleEv and steleEv.OnClientEvent:Connect(function(kind,a1,a2)if kind=="Armed"and(a2==lp or a1==lp or tostring(a1)=="TitleTest")then armed=true
elseif kind=="Result"or kind=="Cancelled"or kind=="Denied"then gotResult=true end
end)if triggerPrompt(stPr,Vector3.new(0,1.5,5))then
autoEquipBestTitle("Combat")if gEnv and gEnv.equipBestManual then pcall(gEnv.equipBestManual,"Combat")end local w=os.clock()while not armed and not gotResult and os.clock()-w<2.2 and state.running do task.wait(0.08)end
if armed or lp:GetAttribute("SteleVerdictActive")==true then
stopFly()local _,_,hrp=getChar()if hrp then
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.CFrame=CFrame.lookAt(Vector3.new(stelePos.X,stelePos.Y,stelePos.Z+4.5),stelePos)end
if lp:GetAttribute("Skill_QiStrengthening_Active")~=true then pcall(function()R.RequestSkill:FireServer("QiStrengthening","ToggleForm")end)end
if gEnv and gEnv.castSkillFast then
for _,sid in ipairs({"BonePatriarchPalm","RiftSlash","AzureSword","HeavenlyThunder","PineFellingFist","DragonVeinRush"})do
if not gotResult and state.running and gEnv.castSkillFast(sid,stelePos)then task.wait(0.12)end
end
end local h0=os.clock()while not gotResult and os.clock()-h0<5.0 and state.running do
touchLoopBeat()state.comboIdx,state.swingId=(state.comboIdx%4)+1,(state.swingId or 0)+1
pcall(function()R.BasicCombatAttack:FireServer(state.comboIdx,state.swingId)end)task.wait(0.2)end
end local t=os.clock()while not gotResult and(lp:GetAttribute("SteleVerdictActive")==true or os.clock()-t<2.5)and os.clock()-t<6 and state.running do task.wait(0.2)end
autoEquipBestTitle("Combat")end
if scConn then scConn:Disconnect()end
end
end
local function autoUpgradeMeridians()if not state.autoUpgrade or isInTrialOrBreakthrough()then return end local pts=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("MeridianPoints")and lp.Stats.MeridianPoints.Value or 0
if pts<=0 then return end local ok,ms=safeInvoke(R.GetMeridianState,5.5)if not ok or type(ms)~="table"then return end local maxTier=tonumber(ms.meridianTierUnlocked)or 1
 local cleansed=ms.cleansedMeridians or{}local list={}for id,info in pairs(ms.meridians or{})do local curT=tonumber(cleansed[id])or 0
if curT<maxTier then local cost=info.tierCosts and info.tierCosts[curT+1]or 999 local bonus=info.tierBonuses and info.tierBonuses[curT+1]local gain=bonus and((bonus.qi or 0)+(bonus.physique or 0))or 0
if cost<=pts then
table.insert(list,{id=id,ratio=gain/math.max(cost,1),cost=cost})end
end
end
table.sort(list,function(a,b)return a.ratio>b.ratio end)for _,item in ipairs(list)do
if lp.Stats.MeridianPoints.Value>=item.cost then
R.RequestCleanseMeridian:FireServer(item.id)task.wait(0.35)end
end
end
local function getManualGradeShare(mState,id)if id and type(mState)=="table"and type(mState.refine)=="table"and type(mState.grades)=="table"then local rInfo=mState.refine[id]if type(rInfo)=="table"and rInfo.grade and type(mState.grades[rInfo.grade])=="table"then
return tonumber(mState.grades[rInfo.grade].share)or 1
end
end
return 1
end
local function scaledManualMult(base,rarity,level,mState,id,info)local b=tonumber(base)or 1
if b<=1 then return 1 end
if type(info)=="table"and info.sectOnly==true and(lp:GetAttribute("SectId")or "")==""then
return 1
end local scales=type(mState.rarityScales)=="table"and mState.rarityScales or{}local rScale=(type(info)=="table"and tonumber(info.levelScale))or tonumber(scales[rarity])or 1.5 local maxLv=tonumber(mState.maxLevel)or 10 local frac=maxLv>1 and math.clamp((level-1)/(maxLv-1),0,1)or 0 local gradeShare=getManualGradeShare(mState,id)return 1+(b-1)*(1+(rScale-1)*frac)*gradeShare
end
local function equipBestManual(statType,force)if not state.autoManuals then return end local now=os.clock()if not force and state._lastManualCtx==statType and now-(state._lastManualAt or 0)<45 then
return
end local ok,mState=safeInvoke(R.GetManualState,5.5)if not ok or type(mState)~="table"or type(mState.ownedManuals)~="table"then return end
state._lastManualCtx=statType
state._lastManualAt=os.clock()local mastery=type(mState.manualMastery)=="table"and mState.manualMastery or{}local maxLv=tonumber(mState.maxLevel)or 10 local inSect=(lp:GetAttribute("SectId")or "")~=""local bestId,bestScore=mState.equippedManual,-1
for id,owned in pairs(mState.ownedManuals)do
if owned then local info=mState.manuals and mState.manuals[id]if info then local mLv=mastery[id]and tonumber(mastery[id].level)or 1 local rar=info.rarity or "Common"local sectInactive=(info.sectOnly==true)and not inSect local pMult=sectInactive and 1 or scaledManualMult(info.basePhysiqueMultiplier or info.physiqueMultiplier,rar,mLv,mState,id,info)
 local qMult=sectInactive and 1 or scaledManualMult(info.baseQiMultiplier or info.qiMultiplier,rar,mLv,mState,id,info)local eMult=sectInactive and 1 or scaledManualMult(info.baseExpMultiplier or info.expMultiplier,rar,mLv,mState,id,info)local gradeShare=getManualGradeShare(mState,id)local dmgBonus=sectInactive and 0 or(math.max(0,(tonumber(info.damageMultiplier)or 1)-1)*gradeShare)if info.meritLevels then
dmgBonus=dmgBonus*(math.clamp(mLv,1,maxLv)/math.max(1,maxLv))end local dmgM=1+dmgBonus local score=1
if statType=="Physique"then
score=pMult*1000+eMult*15+dmgM*5+qMult*2
elseif statType=="Qi"then
score=qMult*1000+eMult*15+dmgM*5+pMult*2
else
score=dmgM*1000+(pMult+qMult)*5+mLv
end
if score>bestScore then
bestScore=score
bestId=id
end
end
end
end
if bestId and bestId~=mState.equippedManual then
R.RequestEquipManual:FireServer(bestId)end
end
local function autoClaimSectFree()if not state.autoSectFree or isInTrialOrBreakthrough()then return end local sid=lp:GetAttribute("SectId")if sid==nil or sid==""or sid==0 then return end local now=os.clock()if now-(state.lastSectCheck or 0)<120 then return end
state.lastSectCheck=now local sectR=R.SectRequest or Remotes:FindFirstChild("SectRequest")if not sectR then return end local ok,res=safeInvoke(sectR,5.5,"view")if not ok or type(res)~="table"or type(res.view)~="table"or res.view.inSect~=true then return end local acts=res.view.activities
if type(acts)~="table"then return end local mList=type(acts.missions)=="table"and type(acts.missions.list)=="table"and acts.missions.list or nil
if mList then
for _,m in ipairs(mList)do
if type(m)=="table"and m.ready==true and m.claimed~=true and m.index then
safeInvoke(sectR,5.5,"claimMission",m.index)task.wait(0.2)end
end
end
if type(acts.manual)=="table"and acts.manual.owned==false then
safeInvoke(sectR,5.5,"studyManual")task.wait(0.2)end
end
local function autoCombineMapFragments()if not state.autoCombineMaps or isInTrialOrBreakthrough()then return end local now=os.clock()if now-(state.lastMiscCheck or 0)<60 then return end
state.lastMiscCheck=now local miscR=R.MiscRequest or Remotes:FindFirstChild("MiscRequest")if not miscR then return end local ok,res=safeInvoke(miscR,5.5,"state")if not ok or type(res)~="table"or type(res.state)~="table"then return end local ms=res.state
 local need=tonumber(ms.fragmentsPerMap)or 5 local frags=tonumber(ms.fragments)or 0 local loops=0
while frags>=need and loops<5 and state.running do
loops+=1 local okC,cRes=safeInvoke(miscR,5.5,"combine")if okC and type(cRes)=="table"and cRes.ok then
ms=type(cRes.state)=="table"and cRes.state or ms
frags=tonumber(ms.fragments)or(frags-need)else
break
end
task.wait(0.15)end local gEnv=getgenv and getgenv().__TocEnv local allowBuried=(not gEnv or not gEnv.isChestAllowed or gEnv.isChestAllowed("Buried",false))if state.autoChests and allowBuried and not isInCaveNow()and(tonumber(ms.maps)or 0)>0 and ms.hunting~=true then
safeInvoke(miscR,5.5,"useMap")state.lastChestCheck=0
end
end
local function autoRefineMaxedManuals()if not state.autoRefineManuals or isInTrialOrBreakthrough()then return end local now=os.clock()if now-(state.lastRefineCheck or 0)<60 then return end
state.lastRefineCheck=now local refR=R.RequestRefineManual or Remotes:FindFirstChild("RequestRefineManual")if not refR then return end local ok,mState=safeInvoke(R.GetManualState,5.5)if not ok or type(mState)~="table"or type(mState.refine)~="table"or type(mState.ownedManuals)~="table"then return end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and tonumber(lp.Stats.SpiritStones.Value)or 0
 local cands={}for id,rInfo in pairs(mState.refine)do
if mState.ownedManuals[id]and type(rInfo)=="table"and rInfo.ready==true then local cost=tonumber(rInfo.cost)or math.huge
if stones>=cost then local info=mState.manuals and mState.manuals[id]local rarRank=(info and RARITY_RANK[info.rarity])or 0 local maxBase=info and math.max(tonumber(info.baseQiMultiplier)or 1,tonumber(info.basePhysiqueMultiplier)or 1)or 1
table.insert(cands,{id=id,cost=cost,equipped=(id==mState.equippedManual)and 1 or 0,rarRank=rarRank,maxBase=maxBase,})end
end
end
if #cands==0 then return end
table.sort(cands,function(a,b)if a.equipped~=b.equipped then return a.equipped>b.equipped end
if a.rarRank~=b.rarRank then return a.rarRank>b.rarRank end
if a.maxBase~=b.maxBase then return a.maxBase>b.maxBase end
return a.cost<b.cost
end)pcall(function()refR:FireServer(cands[1].id)end)state._lastManualAt=0
task.wait(0.3)end
local BLESSING_SHRINE_FALLBACK=Vector3.new(-1451.04,169.65,476.73)
local function needsHeavensBlessing(statCap)if not state.autoBlessing or not state.running or not state.autoQuest then return false end
if lp:GetAttribute("BlessingMahayana")~=true then return false end
if isInCaveNow()or isInTrialOrBreakthrough()or state.bossRecovery then return false end
if os.clock()-(state.lastBlessingAttempt or 0)<45 then return false end local normStat=(tostring(statCap):lower()=="qi")and "Qi"or "Physique"
 local srvNow=workspace:GetServerTimeNow()local boostAttr=(normStat=="Qi")and "ServerBoost_BlessingQi"or "ServerBoost_BlessingPhysique"if(tonumber(workspace:GetAttribute(boostAttr))or 0)>srvNow+30 then
return false
end
if(tonumber(workspace:GetAttribute("BlessingLockUntil"))or 0)>srvNow+2 then
return false
end
if(tonumber(lp:GetAttribute("BlessingReadyAt"))or 0)>srvNow+2 then
return false
end
return true
end
local function tryClaimHeavensBlessing(statCap)local normStat=(tostring(statCap):lower()=="qi")and "Qi"or "Physique"if not needsHeavensBlessing(normStat)then return false end local actR=R.BlessingAction or Remotes:FindFirstChild("BlessingAction")if not actR then return false end
state.lastBlessingAttempt=os.clock()local prevStatus=state.statusText
state.statusText="Claiming Heaven's Blessing ("..normStat..")..."leaveStation()local function findBlessShrine()local w1=workspace:FindFirstChild("World1")local bs=w1 and w1:FindFirstChild("BlessingShrines")if bs then
for _,ch in ipairs(bs:GetChildren())do local pr=ch:FindFirstChild("BlessPrompt",true)or ch:FindFirstChildWhichIsA("ProximityPrompt",true)local pos=(pr and getPromptPos(pr))or(ch:IsA("Model")and ch:GetPivot().Position)or(ch:IsA("BasePart")and ch.Position)or nil
if pos then return pos,pr end
end
end
return BLESSING_SHRINE_FALLBACK,nil
end local sPos,sPrompt=findBlessShrine()local okTravel=travelTo(sPos+Vector3.new(0,2,-4),function()return not state.running or not state.autoQuest or not state.autoBlessing or isInTrialOrBreakthrough()end)if not okTravel then
 local _,_,hrpChk=getChar()if not hrpChk or(hrpChk.Position-sPos).Magnitude>14 then
state.statusText=prevStatus
return false
end
end local _,hmB,hrpB=getChar()if isFlightBusyOrResidual(hmB,hrpB)then
ensureFlight(false)end
sPos,sPrompt=findBlessShrine()if sPrompt and sPrompt.Parent and sPrompt.Enabled then
triggerPrompt(sPrompt,Vector3.new(0,1.5,-3.5),true)task.wait(0.15)end local okCall,okSrv=safeInvoke(actR,5.5,"Bless",normStat)pcall(function()local uiEv=ReplicatedStorage:FindFirstChild("UIEvents")local camEv=uiEv and uiEv:FindFirstChild("CloseAllMenus")if camEv and camEv:IsA("BindableEvent")then camEv:Fire()end local pg=lp:FindFirstChild("PlayerGui")local bp=pg and pg:FindFirstChild("BlessingPanel")
 local eb=bp and bp:FindFirstChild("ExitButton",true)if bp and bp.Enabled and eb and firesignal then firesignal(eb.Activated)end
end)if okCall and okSrv then
state.statusText="Meditating for Heaven's Blessing ("..normStat..")..."local t0=os.clock()local sawChannel=false
while state.running and state.autoQuest and os.clock()-t0<6.5 do
touchLoopBeat()local ch=lp:GetAttribute("BlessingChannel")if ch~=nil and ch~=false and ch~=""then
sawChannel=true
elseif sawChannel or os.clock()-t0>=1.2 then
break
end
task.wait(0.12)end
task.wait(0.15)end
state.statusText=prevStatus local boostAttr=(normStat=="Qi")and "ServerBoost_BlessingQi"or "ServerBoost_BlessingPhysique"return(tonumber(workspace:GetAttribute(boostAttr))or 0)>workspace:GetServerTimeNow()end
local MANUAL_BUY_PRIORITY={"primordialOrigin","nineHeavens","dragonBone","starforgeBreathing","celestialRiver","titanMarrow","thunderPulse","vajraBody","flowingCloud","ironBody",}
local function needsManualUpgrade(mid,mState)local owned=mState and mState.ownedManuals local manuals=mState and mState.manuals
if not owned or owned[mid]or not manuals then return false end local cand=manuals[mid]if not cand or cand.merchantDisabled then return false end local cQi=tonumber(cand.baseQiMultiplier or cand.qiMultiplier)or 1
 local cPhys=tonumber(cand.basePhysiqueMultiplier or cand.physiqueMultiplier)or 1 local maxQi,maxPhys,maxHyb=1,1,1
for oid,have in pairs(owned)do local oi=have and manuals[oid]if oi then local oq=tonumber(oi.baseQiMultiplier or oi.qiMultiplier)or 1 local op=tonumber(oi.basePhysiqueMultiplier or oi.physiqueMultiplier)or 1
if oq>maxQi then maxQi=oq end
if op>maxPhys then maxPhys=op end
if oi.statType=="Hybrid"then
maxHyb=math.max(maxHyb,math.min(oq,op))end
end
end
if cand.statType=="Qi"then return cQi>math.max(maxQi,maxHyb)end
if cand.statType=="Physique"then return cPhys>math.max(maxPhys,maxHyb)end
return math.max(cQi,cPhys)>maxHyb
end
local function hasAffordableManualUpgrade()if not state.autoManuals or isInTrialOrBreakthrough()then return false end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and lp.Stats.SpiritStones.Value or 0
if stones<25000 then return false end local nowClk=os.clock()if state.lastMerchantCheck==0 then return not isInCaveNow()end local needTop=state._manualNeedTopCache
if needTop==nil or nowClk-(state._manualNeedTopAt or 0)>=45 then local okM,ms=safeInvoke(R.GetManualState,5.5)if okM and type(ms)=="table"and type(ms.ownedManuals)=="table"then
needTop=false
for _,mid in ipairs(MANUAL_BUY_PRIORITY)do
if needsManualUpgrade(mid,ms)then
needTop=true
break
end
end
state._manualNeedTopCache=needTop
state._manualNeedTopAt=os.clock()elseif needTop==nil then
needTop=false
end
end
if state.autoPills and not isInCaveNow()and stones>=250000 and(nowClk-state.lastMerchantCheck>=240)and(state.lastMerchantSawTopPill~=false or nowClk>=(state.lastMerchantPillResetAt or 0))then local okI,inv=safeInvoke(R.GetPillInventory,5.5)local ownP=okI and type(inv)=="table"and inv.owned or nil
if ownP and((tonumber(ownP.FortunePill)or 0)+(tonumber(ownP.MysticPill)or 0))<2 then
return true
end
end
if not needTop then return false end
if(state.lastMerchantManualResetAt or 0)>0 and nowClk>=state.lastMerchantManualResetAt and(nowClk-state.lastMerchantCheck>=45)then
return not isInCaveNow()or stones>=1500000
end local offer=state.merchantTargetOffer
if not offer or not offer.price then return false end
if isInCaveNow()and stones<math.max(offer.price,1500000)then
return false
end
if stones>=offer.price and(nowClk-state.lastMerchantCheck>=45)then
return true
end
return false
end
local function checkMerchantForManuals(forceVisit)if not state.autoManuals or isInTrialOrBreakthrough()then return end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and lp.Stats.SpiritStones.Value or 0
if stones<20000 then return end local function getMp()
 local sh=workspace.World1:FindFirstChild("Shops")local pv=sh and sh:FindFirstChild("PillPavilion")return pv and pv.Counter:FindFirstChild("MerchantPrompt")end local mp=getMp()
 local _,_,hrp=getChar()if not hrp then return end local mpPos=(mp and mp.Parent and mp.Parent.Position)or Vector3.new(-1110,158,672)
 local near=(hrp.Position-mpPos).Magnitude<=7.5 and math.abs(hrp.Position.Y-mpPos.Y)<=5
if not near and not forceVisit and not hasAffordableManualUpgrade()then
return
end
if not near then local prevMerchantStatus=state.statusText
state.statusText="Visiting Merchant for OP Manuals/Pills..."local wallEx,groundEx=buildNavExcludes()local function computeStandPos()local prefDir=(mp and mp.Parent and mp.Parent:IsA("BasePart"))and mp.Parent.CFrame.LookVector or Vector3.new(0,0,-1)return pickClearApproachPos(mpPos,4.5,wallEx,groundEx,prefDir)end local standPos=computeStandPos()if not travelTo(standPos)then
state.statusText=prevMerchantStatus
return
end
mp=getMp()if mp and mp.Parent then
mpPos=mp.Parent.Position
standPos=computeStandPos()end local _,hmM,hrpM=getChar()if isFlightBusyOrResidual(hmM,hrpM)then
ensureFlight(false)_,hmM,hrpM=getChar()end
if hrpM and((hrpM.Position-mpPos).Magnitude>8 or math.abs(hrpM.Position.Y-standPos.Y)>5)then
if(hrpM.Position-standPos).Magnitude>14 then
travelTo(standPos)_,hmM,hrpM=getChar()elseif hmM then local stW=os.clock()while state.running and hrpM and hrpM.Parent and hmM and hmM.Parent
and(hrpM.Position-mpPos).Magnitude>7.5 and os.clock()-stW<1.8 do
hmM:MoveTo(standPos)task.wait(0.05)end
if hrpM and hrpM.Parent and hmM and hmM.Parent then hmM:MoveTo(hrpM.Position)end
end
end
end
if not mp or not mp.Parent then return end
state.lastMerchantCheck=os.clock()state.lastMerchantStonesSnap=stones local ok,okSrv,rMsg,rData=safeInvoke(R.MerchantRequest,5.5,"GetState",nil,nil)local data=(type(rData)=="table"and rData)or(type(rMsg)=="table"and rMsg)if not ok or not okSrv or type(data)~="table"then
state.lastMerchantCheck=os.clock()-165
return
end local minMissing=math.huge local boughtAny=false local bestMissingOffer=nil
state.lastBuyManualDebug=nil local okMS,msSnap=safeInvoke(R.GetManualState,5.5)local validMs=okMS and type(msSnap)=="table"and type(msSnap.ownedManuals)=="table"if type(data.manuals)=="table"then local byId={}local prioritySet={}for _,mid in ipairs(MANUAL_BUY_PRIORITY)do prioritySet[mid] =true end
for _,offer in ipairs(data.manuals.offers or{})do
byId[offer.id]=offer local wantThis=(validMs and needsManualUpgrade(offer.id,msSnap))or(not validMs and not offer.owned and(prioritySet[offer.id]or(tonumber(offer.physiqueMultiplier)or 1)>=1.8 or(tonumber(offer.qiMultiplier)or 1)>=1.8))if wantThis then local p=tonumber(offer.price)or math.huge
if p<minMissing and p>stones then
minMissing=p
bestMissingOffer={id=offer.id,name=tostring(offer.displayName or offer.id),price=p}end
end
end
for _,mid in ipairs(MANUAL_BUY_PRIORITY)do local offer=byId[mid]local wantBuy=offer and not offer.owned and(not validMs or needsManualUpgrade(mid,msSnap))if wantBuy then local price=tonumber(offer.price)or math.huge
if price<=stones then
task.wait(0.7)local bOk,sOk,bMsg
for tryBuy =1,3 do
bOk,sOk,bMsg=safeInvoke(R.MerchantRequest,5.5,"BuyManual",offer.id,1)if bOk and sOk then break end
if not tostring(bMsg):lower():find("slow")then break end
task.wait(0.9)end
if bOk and sOk then
stones-=price
boughtAny=true
offer.owned=true
if validMs then msSnap.ownedManuals[mid]=true end
state.statusText="Bought OP Manual: "..tostring(offer.displayName or offer.id)task.wait(0.7)else
state.lastBuyManualDebug={id=offer.id,ok=bOk,srv=sOk,msg=tostring(bMsg)}end
elseif price<minMissing then
minMissing=price
bestMissingOffer={id=offer.id,name=tostring(offer.displayName or offer.id),price=price}end
end
end
end local manualEndsIn=(type(data.manuals)=="table"and tonumber(data.manuals.endsIn))or 900
state.lastMerchantManualResetAt=os.clock()+math.max(15,manualEndsIn)+3
state.lastMerchantMinMissingCost=minMissing
state.merchantTargetOffer=bestMissingOffer
state.lastMerchantSnapshot=data.manuals and data.manuals.offers local pillOffersRaw=type(data.pills)=="table"and data.pills.offers or{}local pillEndsIn=(type(data.pills)=="table"and tonumber(data.pills.endsIn))or 300
state.lastMerchantPillResetAt=os.clock()+math.max(30,pillEndsIn)+3 local sawTopPill=false
for _,offer in ipairs(pillOffersRaw)do local oid=tostring(offer.id or "")if(oid=="FortunePill"or oid=="MysticPill")and(tonumber(offer.left)or 0)>0 then
sawTopPill=true
break
end
end
state.lastMerchantSawTopPill=sawTopPill
if state.autoPills and type(data.pills)=="table"and stones>40000 then local pillOffers={}for _,offer in ipairs(pillOffersRaw)do
table.insert(pillOffers,offer)end
table.sort(pillOffers,function(a,b)return(tonumber(a.multiplier)or 1)>(tonumber(b.multiplier)or 1)end)
 local missingTargetManual=false
if validMs then
for _,mid in ipairs(MANUAL_BUY_PRIORITY)do
if mid~="ironBody"and needsManualUpgrade(mid,msSnap)then
missingTargetManual=true
break
end
end
end local saveGoal=(minMissing<math.huge)and minMissing or 0 local savingForManual=(minMissing<1e9)or(missingTargetManual and stones<50000000)for _,offer in ipairs(pillOffers)do local mult=tonumber(offer.multiplier)or 1 local owned=tonumber(offer.owned)or 0 local left=tonumber(offer.left)or 0 local price=tonumber(offer.price)or math.huge local isWeakPill=mult<=1.5 local maxWant=(stones>=5000000 and mult>=2.0)and 8 or(savingForManual and 2 or 4)
if owned<maxWant and left>0 and not(isWeakPill and(price>20000 or savingForManual or stones>=300000))then local allowBuy=false
if not savingForManual then
allowBuy=(price*2<=stones)elseif stones>=saveGoal+price then
allowBuy=true
elseif mult>=2.0 and owned<2 and price<=stones*0.08 and stones>=150000 then
allowBuy=true
end
if allowBuy then local qty=math.min(maxWant-owned,left,math.floor(stones/math.max(price,1)))if qty>0 and not(savingForManual and saveGoal>0 and(stones-price*qty)<saveGoal and price*qty>stones*0.12)then
task.wait(0.75)safeInvoke(R.MerchantRequest,5.5,"BuyPill",offer.id,qty)stones-=price*qty
task.wait(0.3)end
end
end
end
end
if boughtAny then
state._manualNeedTopAt=0
equipBestManual((state.endgameStatMode=="Physique")and "Physique"or "Qi",true)else
state.statusText="Merchant checked"end
end
local TrialRunService=game:GetService("RunService")table.insert(state.conns,R.BreakthroughTrial.OnClientEvent:Connect(function(kind,data)if kind=="Result"or kind=="End"or kind=="Cancel"then
state.circuitTrialActive=false
state.circuitToken=nil
pcall(function()VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)end)return
end
if not state.running or not state.autoBreakthrough then return end
if kind~="Start"or type(data)~="table"or type(data.schedule)~="table"then return end
state.statusText="Solving Breakthrough Trial!"local tok={}state.circuitToken=tok
state.circuitTrialActive=true local sched=data.schedule local lead=tonumber(data.lead)or 2.6 local startAt=os.clock()+lead+0.015
task.spawn(function()local holding=false
for _,p in ipairs(sched.prompts or{})do
touchLoopBeat()if not state.running or not state.autoBreakthrough or state.circuitToken~=tok then break end
if p.kind=="tap"or p.kind=="hold"then local hitAt=startAt+p.t
while os.clock()<hitAt-0.05 and state.running and state.circuitToken==tok do
task.wait(0.02)end
while os.clock()<hitAt and state.running and state.circuitToken==tok do
TrialRunService.Heartbeat:Wait()end
if not state.running or state.circuitToken~=tok then break end
holding=true
VirtualInputManager:SendKeyEvent(true,Enum.KeyCode.Space,false,game)local relAfter=p.kind=="hold"and(tonumber(p.len)or 1.4)or 0.045 local relAt=os.clock()+relAfter
while os.clock()<relAt-0.04 and state.running and state.circuitToken==tok do
task.wait(0.02)end
while os.clock()<relAt and state.running and state.circuitToken==tok do
TrialRunService.Heartbeat:Wait()end
VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)holding=false
end
end
if holding then
VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)end
if state.circuitToken==tok then
state.circuitTrialActive=false
end
end)end))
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
E.DUEL_SKILL_ORDER,E.autoClaimSectFree,E.autoCombineMapFragments,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots,E.autoRefineMaxedManuals=DUEL_SKILL_ORDER,autoClaimSectFree,autoCombineMapFragments,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots,autoRefineMaxedManuals
E.autoSaveNearestShrine,E.autoUpgradeMeridians,E.checkMerchantForManuals,E.claimAllRewards,E.clearTrialFlightAttrs,E.equipBestManual,E.equipBestRoots,E.evalTrialHazards=autoSaveNearestShrine,autoUpgradeMeridians,checkMerchantForManuals,claimAllRewards,clearTrialFlightAttrs,equipBestManual,equipBestRoots,evalTrialHazards
E.getTrialAttackTarget,E.hasAffordableManualUpgrade,E.maybeMeasureStele,E.needsHeavensBlessing,E.setTrialBlock,E.stepFlightTrial,E.stepTraversePlatforms,E.tryClaimHeavensBlessing=getTrialAttackTarget,hasAffordableManualUpgrade,maybeMeasureStele,needsHeavensBlessing,setTrialBlock,stepFlightTrial,stepTraversePlatforms,tryClaimHeavensBlessing
