local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local CAVE_GALLERY_POS,R,Remotes,autoEquipBestRelics,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots,autoUpgradeMeridians,baseCombatHealth=E.CAVE_GALLERY_POS,E.R,E.Remotes,E.autoEquipBestRelics,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots,E.autoUpgradeMeridians,E.baseCombatHealth
local canEntryBreakthrough,checkMerchantForManuals,claimAllRewards,clearFlightAttrs,collectMapChests,collectReadyBosses,combatResourcesReady,ensureFlight,ensurePillBuff,equipBestManual=E.canEntryBreakthrough,E.checkMerchantForManuals,E.claimAllRewards,E.clearFlightAttrs,E.collectMapChests,E.collectReadyBosses,E.combatResourcesReady,E.ensureFlight,E.ensurePillBuff,E.equipBestManual
local equipBestRoots,findQiAreaPart,getBreakthroughInfoCached,getChar,getDangerMobs,getMobPos,getUnlockedStations,hasReadyMapChest,hasReadyOpBossHunt,isBossSelected=E.equipBestRoots,E.findQiAreaPart,E.getBreakthroughInfoCached,E.getChar,E.getDangerMobs,E.getMobPos,E.getUnlockedStations,E.hasReadyMapChest,E.hasReadyOpBossHunt,E.isBossSelected
local isCavePos,isCurrentlyInTargetZone,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,isInWaterForDash,isLegitAnchor,isOpenSkyStandable,leaveStation=E.isCavePos,E.isCurrentlyInTargetZone,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.isInWaterForDash,E.isLegitAnchor,E.isOpenSkyStandable,E.leaveStation
local lp,maybeSaveTrainShrine,periodicTrainMaint,pickFastestStatToFarm,rayFloor,rescueIfUnderground,resolvePath,resolveZoneStandPos,safeInvoke,safeRequestStreamAround=E.lp,E.maybeSaveTrainShrine,E.periodicTrainMaint,E.pickFastestStatToFarm,E.rayFloor,E.rescueIfUnderground,E.resolvePath,E.resolveZoneStandPos,E.safeInvoke,E.safeRequestStreamAround
local setCombatAirAim,state,syncAutoPausePills,toVec3,touchLoopBeat,trainAtStation,travelTo,tryBreakthrough=E.setCombatAirAim,E.state,E.syncAutoPausePills,E.toVec3,E.touchLoopBeat,E.trainAtStation,E.travelTo,E.tryBreakthrough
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
ensureFlight(false)end local char,hum=getChar()if not char or not hum then return false end local tool=lp.Backpack:FindFirstChild(toolName)or char:FindFirstChild(toolName)if not tool then
 local wtTool=os.clock()while state.running and state.autoQuest and not stopCond()and os.clock()-wtTool<1.8 do
task.wait(0.1)char,hum=getChar()if not char or not hum then return false end
tool=lp.Backpack:FindFirstChild(toolName)or char:FindFirstChild(toolName)if tool then break end
end
end
if not tool then return false end
autoEquipBestTitle(statCap)autoOptimizeBloodline(statCap)equipBestRoots(statCap)equipBestManual(statCap)pcall(autoEquipBestRelics,statCap,false)do local gEnvG=getgenv and getgenv().__TocEnv
if gEnvG and gEnvG.equipBestGearSet then
task.spawn(pcall,gEnvG.equipBestGearSet,statCap=="Physique"and "Body"or "Qi",false)end
end
hum:EquipTool(tool)if zoneInfo and zoneInfo.mult then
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
lastDangerT=nowT local gEv=getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded local clearedYan=false
if zoneInfo and zoneInfo.areaName=="Hall of the Ten Courts"and r2 then local w1=workspace:FindFirstChild("World1")local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")local mobsF=am or(w1 and w1:FindFirstChild("Mobs"))local yanMob=nil
if mobsF then
for _,m in ipairs(mobsF:GetChildren())do local mid=tostring(m:GetAttribute("MobId")or m.Name)if mid=="YanluoKing"or mid:find("YanluoKing",1,true)then local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if mh and mh.Health>0 and mp and(mp-r2.Position).Magnitude<=190 then
yanMob=m;break
end
end
end
end local crFn=getgenv and getgenv().__TocCombatReadiness local fFn=getgenv().__TocEnv and getgenv().__TocEnv.fightMobs
if yanMob and fFn and(not crFn or crFn(yanMob,h2))then
finishTool()pcall(fFn,{mob="YanluoKing",inCave=true,targetPosition=landPos or r2.Position,text="Clearing respawned Yanluo King (Hall of Ten Courts)",},stopCond)local _,hRes,rRes=getChar()if hRes and hRes.Health>0 and rRes then local t2=lp.Backpack:FindFirstChild(toolName)or hRes.Parent:FindFirstChild(toolName)if t2 then pcall(function()hRes:EquipTool(t2)end)end
state.isToolTraining=true
state.toolTrainingStat=statCap
clearedYan=true
else
return false
end
end
end
if not clearedYan and gEv and gEv(nil,{training=true})then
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
if state.autoFallenRift and nowT-lastUrgentBossChk>=1.2 then local gEnvR=getgenv and getgenv().__TocEnv
if gEnvR and gEnvR.isFallenRiftOpenNow and gEnvR.isFallenRiftOpenNow()then
break
end
end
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
local function refreshSkillMeta(force)local now=os.clock()if not force and state.skillMeta and(now-(state.skillMeta.at or 0)<30)then
return state.skillMeta
end local ok,sState=safeInvoke(R.GetSkillState,5.5)if ok and type(sState)=="table"then local byId={}for _,s in ipairs(sState.skills or{})do
byId[s.id]=s
end
state.skillMeta={at=now,raw=sState,byId=byId,owned=sState.ownedSkills or{}}state.ownedGoldenBell=state.skillMeta.owned.GoldenBell==true
state.dashSkillId=state.skillMeta.owned.VoidStep and "VoidStep"or "QiDash"end
return state.skillMeta
end
local function isSkillBusyAttr()return lp:GetAttribute("HitStunned")==true
or lp:GetAttribute("IsFlightBoosting")==true
or lp:GetAttribute("IsCallingThunder")==true
or lp:GetAttribute("IsChargingQiBlast")==true
or lp:GetAttribute("IsDharmaCharging")==true
or lp:GetAttribute("IsGoldenBell")==true
or lp:GetAttribute("IsSoulReaping")==true
or lp:GetAttribute("Skill_QiankunSack_Active")==true
or os.clock()<(state._channelBusyUntil or 0)end
local function fireSkillRemote(...)local args=table.pack(...)return pcall(function()R.RequestSkill:FireServer(table.unpack(args,1,args.n))end)end
local function isCharSkillReady(hm,hrp)return hm and hrp and hrp.Parent and hm.Health>0
and hm:GetState()~=Enum.HumanoidStateType.Dead
and lp:GetAttribute("RespawnCovered")~=true
and(os.clock()-(state.lastCharSpawnAt or 0)>=0.75)end
local function castSkillImpl(skillId,aimPos,isAsync,targetInst)if isSkillBusyAttr()then
return false
end
if isAsync and(lp:GetAttribute("IsAbsoluteZeroDomainGrowing")==true or lp:GetAttribute("IsSoulflameDomainGrowing")==true
or state.combatBlocking or lp:GetAttribute("IsBlocking")==true)then
return false
end local meta=isAsync and refreshSkillMeta(false)or refreshSkillMeta(state.skillMeta==nil)local info=meta and meta.byId and meta.byId[skillId]if not info or not info.owned or info.replaced==true then return false end local baseCd=tonumber(info.cooldown)or 0
if skillId=="QiBlast"then
baseCd=math.max(baseCd,4.8)elseif skillId=="FloatingSword"then
baseCd=math.max(baseCd,6.5)elseif baseCd>0 then
baseCd=baseCd+0.15
end local nowSk=os.clock()if state._skillCdUntil and nowSk<(state._skillCdUntil[skillId]or 0)then
return false
end local lastUse=state.lastSkillUse[skillId]if baseCd>0 and lastUse and(nowSk-lastUse)<baseCd then
return false
end
if not isAsync and(state.combatBlocking or lp:GetAttribute("IsBlocking")==true)then
state.combatBlocking=false
fireSkillRemote("Block","Stop")end local _,hm,hrp=getChar()if not hrp then return false end
if(skillId=="SoulflameDomain"or skillId=="AbsoluteZeroDomain")and not isCharSkillReady(hm,hrp)then
return false
end local tPos=aimPos or(hrp.Position+hrp.CFrame.LookVector*20)local dir=(tPos-hrp.Position)dir=dir.Magnitude>0.1 and dir.Unit or hrp.CFrame.LookVector local payload
if skillId=="QiDash"or skillId=="VoidStep"then local lv,rv=hrp.CFrame.LookVector,hrp.CFrame.RightVector local f,rt=dir:Dot(Vector3.new(lv.X,0,lv.Z)),dir:Dot(Vector3.new(rv.X,0,rv.Z))local dStr=math.abs(f)>=math.abs(rt)and(f>=0 and "Forward"or "Backward")or(rt>=0 and "Right"or "Left")payload={direction=dStr,lockTarget=nil}else
payload={aimOrigin=hrp.Position,aimDirection=dir,targetPosition=tPos,targetInstance=targetInst}end
if skillId=="QiBlast"then
fireSkillRemote("QiBlast","PrepareCast",payload)local function releaseBlast()if isAsync and not state.running then return end
state.lastSkillUse["QiBlast"]=os.clock()local _,_,rNow=getChar()local pNow=(isAsync and rNow)and{aimOrigin=rNow.Position,aimDirection=(tPos-rNow.Position).Magnitude>0.1 and(tPos-rNow.Position).Unit or dir,targetPosition=tPos,targetInstance=targetInst}or payload
fireSkillRemote("QiBlast","QuickRelease",pNow)end
if isAsync then task.delay(0.08,releaseBlast)else task.wait(0.08);releaseBlast()end
elseif skillId=="HeavenlyThunder"then
fireSkillRemote("HeavenlyThunder","Cast",payload)elseif info.skillType=="Toggle"then
fireSkillRemote(skillId,info.category=="Form"and "ToggleForm"or "Toggle")elseif info.skillType=="Channel"or skillId=="QiankunSack"or(info.input and info.input.action=="Hold")then local dur=(skillId=="QiankunSack")and 0.65 or(isAsync and 0.35 or 0.25)state._channelBusyUntil=os.clock()+dur+0.18
fireSkillRemote(skillId,"Start",payload)if isAsync then
task.delay(dur,function()fireSkillRemote(skillId,"Stop")end)else
task.wait(dur)fireSkillRemote(skillId,"Stop")end
else
fireSkillRemote(skillId,"Cast",payload)end
state.lastSkillUse[skillId]=os.clock()local gDC=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagRecordSkillCast
if gDC then pcall(gDC,skillId,state.activeFightMob,state._manaGuardActive==true)end
return true
end
local function castSkillFast(skillId,aimPos,targetInst)return castSkillImpl(skillId,aimPos,true,targetInst)end
local function castSkill(skillId,aimPos,targetInst)return castSkillImpl(skillId,aimPos,false,targetInst)end
if getgenv and getgenv().__TocEnv then
getgenv().__TocEnv.castSkill=castSkill
end
local PATH_TO_WEP_KIND={Dagger="Dagger",Spear="Spear",Saber="Greatsword",Sword="Sword"}
local function ensureWeaponDrawnState(wantKind)local char,hum=getChar()if not char or not hum or hum.Health<=0 then return false end
if wantKind==nil then
if lp:GetAttribute("WeaponDrawn")==true then
pcall(function()hum:UnequipTools()end)end
return true
end
if lp:GetAttribute("WeaponKind")~=wantKind then return false end
if lp:GetAttribute("WeaponDrawn")==true then return true end local tool=nil
for _,c in ipairs(char:GetChildren())do
if c:IsA("Tool")and c:GetAttribute("CombatWeapon")==true then tool=c;break end
end
if not tool then local bp=lp:FindFirstChildOfClass("Backpack")if bp then
for _,c in ipairs(bp:GetChildren())do
if c:IsA("Tool")and c:GetAttribute("CombatWeapon")==true then tool=c;break end
end
end
end
if tool then
if tool.Parent~=char then
pcall(function()hum:EquipTool(tool)end)end
return true
elseif R.ForgeRequest and os.clock()-(state._lastWepResync or 0)>=6 then
state._lastWepResync=os.clock()task.spawn(function()pcall(function()R.ForgeRequest:InvokeServer("ResyncWeapon")end)end)end
return false
end
local function ensureFloatingSwordForm(wantOriginal)if lp:GetAttribute("Awakened_FloatingSword")~=true or not R.PathRequest then return false end
wantOriginal=(wantOriginal==true)local nowF=os.clock()if state._fsFormOrig==wantOriginal and nowF-(state._fsFormAt or 0)<45 then
return true
end
if nowF-(state._fsFormAt or 0)<0.9 then return false end
state._fsFormAt=nowF local okF,r1=pcall(function()return R.PathRequest:InvokeServer("SetForm",{skill="FloatingSword",on=not wantOriginal})end)if okF and r1~=false then
state._fsFormOrig=wantOriginal local wrongActive=(wantOriginal and lp:GetAttribute("SwordManifest")==true)or((not wantOriginal)and lp:GetAttribute("Skill_FloatingSword_Active")==true and lp:GetAttribute("SwordManifest")~=true)if wrongActive then local _,_,hrpF=getChar()if hrpF then local posF,dirF=hrpF.Position,hrpF.CFrame.LookVector
pcall(function()R.RequestSkill:FireServer("FloatingSword","Cast",{aimOrigin=posF,aimDirection=dirF,targetPosition=posF+dirF*10,targetInstance=nil,})end)state.lastSkillUse["FloatingSword"]=nowF-1.2
end
end
return true
end
return false
end
local function ensureCombatBuffs(inCombat,targetHum,force,pathFocus,bossFight,preferOrigSword)local _,hm,hrp=getChar()if not hrp or not hm or hm.Health<=0 or isInTrialOrBreakthrough()then
return
end local flying=isFlyingNow()local groundedOk=(not flying)and(not hrp.Anchored)and(not isLegitAnchor())local myHp=hm.MaxHealth local isPathGrind=(pathFocus~=nil)local swordFocus=(pathFocus=="Sword")local targetRatio=(targetHum and targetHum.MaxHealth or 0)/math.max(1,myHp)local throttleDmg=isPathGrind and(not targetHum or targetRatio<0.05)if isPathGrind and not swordFocus and lp:GetAttribute("Skill_FloatingSword_Active")==true then
 local posStop=hrp.Position local dirStop=hrp.CFrame.LookVector
pcall(function()R.RequestSkill:FireServer("FloatingSword","Cast",{aimOrigin=posStop,aimDirection=dirStop,targetPosition=posStop+dirStop*10,targetInstance=nil,})end)end
if throttleDmg then
if lp:GetAttribute("Skill_QiStrengthening_Active")==true and not isSkillBusyAttr()then
fireSkillRemote("QiStrengthening","ToggleForm")end
if lp:GetAttribute("Skill_SoulflameDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("SoulflameDomain","Toggle")end
if lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("AbsoluteZeroDomain","Toggle")end
if swordFocus and inCombat and not state._manaGuardActive then local metaS=refreshSkillMeta(false)if metaS and metaS.owned and metaS.owned.FloatingSword and lp:GetAttribute("Skill_FloatingSword_Active")~=true
and os.clock()-(state.lastSkillUse["FloatingSword"]or 0)>6.5 then
castSkillFast("FloatingSword",hrp.Position)end
end
return
end local activeMob=state.activeFightMob local nearSuper=false
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and dg.mob~=activeMob and(dg.pos-hrp.Position).Magnitude<=235 then
nearSuper=true
break
end
end
if nearSuper then
if lp:GetAttribute("Skill_SoulflameDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("SoulflameDomain","Toggle")end
if lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("AbsoluteZeroDomain","Toggle")end
end
if not force and os.clock()-(state.lastCombatBuffCheck or 0)<1.5 then
return
end
state.lastCombatBuffCheck=os.clock()local meta=refreshSkillMeta(false)local owned=meta and meta.owned
if not owned then return end local qiEnObj=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("CurrentQiEnergy")
 local maxQiEnObj=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("MaxQiEnergy")local qiFracNow=(qiEnObj and maxQiEnObj and maxQiEnObj.Value>0)and(qiEnObj.Value/maxQiEnObj.Value)or 1.0
if not state._manaGuardActive and qiFracNow<0.20 then
state._manaGuardActive=true
state._manaGuardAt=os.clock()local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SKILL","MANA_GUARD",{on=true,qiPct=math.floor(qiFracNow*100),status="Mana Guard ON (<20%)"})end
elseif state._manaGuardActive and qiFracNow>=0.45 then local durM=math.floor((os.clock()-(state._manaGuardAt or os.clock()))*10)/10
state._manaGuardActive=false local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SKILL","MANA_GUARD",{on=false,qiPct=math.floor(qiFracNow*100),sec=durM,status="Mana Guard OFF (>=45%)"})end
end
if state._manaGuardActive then
if lp:GetAttribute("Skill_QiStrengthening_Active")==true and not isSkillBusyAttr()then
fireSkillRemote("QiStrengthening","ToggleForm")end
if lp:GetAttribute("Skill_SoulflameDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("SoulflameDomain","Toggle")end
if lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)fireSkillRemote("AbsoluteZeroDomain","Toggle")end
end local hasQiEn=(not state._manaGuardActive)and(qiFracNow>=0.20)if owned.QiStrengthening and hasQiEn and lp:GetAttribute("Skill_QiStrengthening_Active")~=true and not isSkillBusyAttr()then
fireSkillRemote("QiStrengthening","ToggleForm")end
if not(isPathGrind and not swordFocus)and inCombat and owned.FloatingSword and not state._manaGuardActive then local wantOrigFS=(preferOrigSword==true)or((not bossFight)and targetRatio<0.65)ensureFloatingSwordForm(wantOrigFS)local fsInfo=meta.byId and meta.byId.FloatingSword local fsCd=math.max(6.5,(fsInfo and tonumber(fsInfo.cooldown)or 0)+0.25)if lp:GetAttribute("Skill_FloatingSword_Active")~=true and lp:GetAttribute("SwordManifest")~=true
and os.clock()-(state.lastSkillUse["FloatingSword"]or 0)>fsCd then
castSkillFast("FloatingSword",hrp.Position)end
end
if not groundedOk then return end
if inCombat and owned.DharmaAvatar and lp:GetAttribute("Skill_DharmaAvatar_Active")~=true
and not isSkillBusyAttr()and os.clock()-(state.lastSkillUse["DharmaAvatar"]or 0)>31 then
state.lastSkillUse["DharmaAvatar"]=os.clock()task.spawn(function()fireSkillRemote("DharmaAvatar","Start")task.wait(0.55)fireSkillRemote("DharmaAvatar","Stop")end)end local spBusy=lp:GetAttribute("Skill_SpiritualPressure_Active")==true
or(os.clock()-(state.lastSkillUse["SpiritualPressure"]or 0)<9.5)local allowDomain=inCombat and not nearSuper and not spBusy and not state._manaGuardActive and isCharSkillReady(hm,hrp)and(not targetHum or targetRatio>=0.35)if allowDomain and owned.SoulflameDomain and lp:GetAttribute("Skill_SoulflameDomain_Active")~=true then
state.lastDomainToggleAt=os.clock()fireSkillRemote("SoulflameDomain","Toggle")end
if allowDomain and owned.AbsoluteZeroDomain and lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")~=true then
state.lastDomainToggleAt=os.clock()fireSkillRemote("AbsoluteZeroDomain","Toggle")end
end
local function setCombatBlock(want)if want then local nowB=os.clock()if state.combatBlocking then
if nowB-(state.combatBlockAt or 0)>0.55 then
state.combatBlocking=false
state.combatBlockAt=0
pcall(function()R.RequestSkill:FireServer("Block","Stop")end)end
return
end local srvNow=workspace:GetServerTimeNow()local whiffUntil=tonumber(lp:GetAttribute("ParryWhiffUntil"))or 0 local posture=tonumber(lp:GetAttribute("Posture"))or 0
if lp:GetAttribute("GuardBroken")==true or lp:GetAttribute("ParryStaggered")==true
or nowB<(state.guardBrokenUntil or 0)or srvNow<whiffUntil or posture>=0.88 then
return
end local stF=lp:FindFirstChild("Stats")local cSt=stF and stF:FindFirstChild("CurrentStamina")and tonumber(stF.CurrentStamina.Value)or 100 local mSt=stF and stF:FindFirstChild("MaxStamina")and math.max(1,tonumber(stF.MaxStamina.Value)or 100)or 100
if(cSt/mSt)<0.25 then return end local _,hm,hrp=getChar()if hm and hrp then
hm:MoveTo(hrp.Position)end
state.combatBlocking=true
state.combatBlockAt=nowB
pcall(function()R.RequestSkill:FireServer("Block","Start")end)elseif state.combatBlocking or lp:GetAttribute("IsBlocking")==true or lp:GetAttribute("Skill_Block_Active")==true then
state.combatBlocking=false
state.combatBlockAt=0
pcall(function()R.RequestSkill:FireServer("Block","Stop")end)end
end
local SMART_SKILL_SPEC={RiftSlash={range=260,pwr=3.0,dType="Hybrid",proj=false,aoe=16,burst=true},BonePatriarchPalm={range=88,pwr=2.8,dType="Qi",proj=false,aoe=12,burst=true},AzureSword={range=70,pwr=2.2,dType="Qi",proj=true,aoe=9,burst=true},QiankunSack={range=16,pwr=1.7,dType="Qi",proj=false,aoe=24,burst=true,groundOnly=true},HeartDemonHarvest={range=38,pwr=1.6,dType="Qi",proj=false,aoe=40,heal=true,burst=true},
PineFellingFist={range=15,pwr=1.6,dType="Physique",proj=false,aoe=4},RedPlumSnow={range=70,pwr=1.5,dType="Qi",proj=true,aoe=10,burst=true},WhiteDeerTreadsSnow={range=56,pwr=1.3,dType="Qi",proj=false,aoe=8,gap=true},DragonVeinRush={range=22,pwr=1.0,dType="Physique",proj=false,aoe=4},HeavenlyThunder={range=108,pwr=2.4,dType="Qi",proj=false,aoe=16,burst=true},QiBlast={range=98,pwr=1.0,dType="Qi",proj=true,aoe=5,filler=true},
QiBallBarrage={range=58,pwr=0.9,dType="Physique",proj=true,aoe=4,filler=true},SoulReap={range=120,pwr=1.2,dType="Direct",proj=false,aoe=0},}
local function countNearbyHostiles(centerPos,rad)local w1=workspace:FindFirstChild("World1")local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")local f=am or(w1 and w1:FindFirstChild("Mobs"))if not f or not centerPos then return 1 end local cnt=0
for _,m in ipairs(f:GetChildren())do local mh=m:FindFirstChildOfClass("Humanoid")local mr=m:FindFirstChild("HumanoidRootPart")if mh and mh.Health>0 and mr and(mr.Position-centerPos).Magnitude<=rad then
cnt+=1
end
end
return math.max(1,cnt)end
local WEAPON_KIND_TO_PATH={Sword="Sword",Dagger="Dagger",Spear="Spear",Greatsword="Saber"}
local function fireSwordManifestVolley(now,mHrp,st)if not mHrp or not mHrp.Parent then return false end
if lp:GetAttribute("SwordManifest")~=true then return false end local sm=R.SwordManifest or Remotes:FindFirstChild("SwordManifest")if sm then
if now-(st.lastSwordAim or 0)>=0.24 then
st.lastSwordAim=now
pcall(function()sm:FireServer("Aim",mHrp.Position,mHrp)end)end
if now-(st.lastVolley or 0)>=0.39 then
st.lastVolley=now
pcall(function()sm:FireServer("Volley",mHrp.Position,mHrp)end)return true
end
return false
end
if now-(st.lastVolley or 0)>=0.39 then
st.lastVolley=now
lp:SetAttribute("SwordVolleyRequest",(tonumber(lp:GetAttribute("SwordVolleyRequest"))or 0)+1)return true
end
return false
end
local function stepCombatMeleeAndSkills(now,mHrp,bossBlocking,bossStaggered,combatSkills,st,bossFight,pathFocus)local wantKind=pathFocus and PATH_TO_WEP_KIND[pathFocus]or nil local wepReady=false
if pathFocus~=nil then
wepReady=ensureWeaponDrawnState(wantKind)else local eqKind=lp:GetAttribute("WeaponKind")local eqPath=eqKind and WEAPON_KIND_TO_PATH[eqKind]or nil local fistStg=tonumber(lp:GetAttribute("PathStage_Fist"))or 0 local eqStg=eqPath and(tonumber(lp:GetAttribute("PathStage_"..eqPath))or 0)or-1
if eqPath and eqStg>=fistStg then
wepReady=ensureWeaponDrawnState(eqKind)else
ensureWeaponDrawnState(nil)end
end local swordFocus=(pathFocus=="Sword")local weaveHeavy=(pathFocus=="Fist")or(wantKind~=nil and wepReady)local swordUnarmed=swordFocus and not wepReady
fireSwordManifestVolley(now,mHrp,st)if bossBlocking and now-st.lastLauncher>=4.2 then
st.lastLauncher=now
st.lastAttack=now
state.swingId+=1
R.BasicCombatAttack:FireServer("Launcher",state.swingId)elseif weaveHeavy and not bossBlocking and now-(st.lastHeavy or 0)>=3.55 and now-st.lastAttack>=0.36 then
st.lastHeavy=now
st.lastAttack=now
state.swingId+=1
R.BasicCombatAttack:FireServer("Heavy",state.swingId)elseif weaveHeavy and not bossBlocking and not isFlyingNow()and now-(st.lastLauncher or 0)>=5.05 and now-st.lastAttack>=0.36 then
st.lastLauncher=now
st.lastAttack=now
state.swingId+=1
R.BasicCombatAttack:FireServer("Launcher",state.swingId)elseif bossFight and st.wantHeavy and not bossBlocking and now-(st.lastHeavy or 0)>=2.2 and now-st.lastAttack>=0.32 then
st.wantHeavy=false
st.lastHeavy=now
st.lastAttack=now
state.swingId+=1
R.BasicCombatAttack:FireServer("Heavy",state.swingId)elseif now-st.lastAttack>=(swordUnarmed and 1.35 or(weaveHeavy and 0.505 or 0.51))then
st.lastAttack=now
state.comboIdx=(state.comboIdx%4)+1
state.swingId+=1
R.BasicCombatAttack:FireServer(state.comboIdx,state.swingId)if bossFight and state.comboIdx==4 then
st.wantHeavy=true
end
end local skillInterval=bossStaggered and 0.22 or(swordUnarmed and 0.35 or(weaveHeavy and 1.15 or 0.48))if now-st.lastSkill>=skillInterval then
st.lastSkill=now local _,myHum,myHrp=getChar()local dist3D=(myHrp and mHrp)and(mHrp.Position-myHrp.Position).Magnitude or 10 local flying=isFlyingNow()local meta=refreshSkillMeta(false)local owned=meta and meta.owned or{}local artsSnap=state._pathSnap and state._pathSnap.arts or nil
if pathFocus~=nil then
for _,sk in ipairs(combatSkills)do local sp=SMART_SKILL_SPEC[sk.id]local isProj=sp and sp.proj or(sk.id=="QiBlast"or sk.id=="QiBallBarrage"or sk.id=="AzureSword")local maxR=sp and sp.range or 100 local awInfo=artsSnap and artsSnap[sk.id]local realCd=(sk.id=="DragonVeinRush"and awInfo and awInfo.awakened)and 2.1 or sk.cd
if owned[sk.id]and dist3D<=maxR and(not bossBlocking or not isProj)and now-(state.lastSkillUse[sk.id]or 0)>realCd then
if castSkillFast(sk.id,mHrp.Position)then break end
end
end
else local statsF=lp:FindFirstChild("Stats")local qiVal=statsF and statsF:FindFirstChild("Qi")and tonumber(statsF.Qi.Value)or 1 local phyVal=statsF and statsF:FindFirstChild("Physique")and tonumber(statsF.Physique.Value)or 1 local qiBias=math.clamp(qiVal/math.max(1,phyVal),0.4,2.5)local phyBias=math.clamp(phyVal/math.max(1,qiVal),0.4,2.5)local qiEnObj=statsF and statsF:FindFirstChild("CurrentQiEnergy")
 local maxQiEnObj=statsF and statsF:FindFirstChild("MaxQiEnergy")local qiEnFrac=(qiEnObj and maxQiEnObj and maxQiEnObj.Value>0)and(qiEnObj.Value/maxQiEnObj.Value)or 1 local hasQiBlades=math.max(tonumber(lp:GetAttribute("PathStage_Sword"))or 0,tonumber(lp:GetAttribute("PathStage_Fist"))or 0)>=4 local hpFrac=(myHum and myHum.MaxHealth>0)and(myHum.Health/myHum.MaxHealth)or 1 local nearCnt=countNearbyHostiles(mHrp.Position,36)
 local bestSk,bestScore=nil,-1
for _,sk in ipairs(combatSkills)do
if owned[sk.id]then local sp=SMART_SKILL_SPEC[sk.id]or{}local info=meta and meta.byId and meta.byId[sk.id]local awInfo=artsSnap and artsSnap[sk.id]local isAwakened=(type(awInfo)=="table"and awInfo.awakened==true)local cd=math.max(tonumber(sk.cd)or 0,(info and tonumber(info.cooldown)or 0)+0.15)local basePwr=sp.pwr or(info and tonumber(info.power)or 1.0)local effAoe=sp.aoe or 0 local effBurst=sp.burst==true local effFiller=sp.filler==true
if isAwakened then
if sk.id=="DragonVeinRush"then
cd=2.1
basePwr=1.95
effAoe=22
effBurst=true
elseif sk.id=="RiftSlash"then
basePwr=4.2
effAoe=24
effBurst=true
elseif sk.id=="QiBlast"then
cd=4.1
basePwr=2.0
effBurst=true
effFiller=false
end
end local maxR=sp.range or(info and info.targeting and tonumber(info.targeting.range)or 90)if maxR<=0 then maxR=(effAoe>0)and effAoe or 35 end local skipSoulReap=(sk.id=="SoulReap")and bossFight local skipQiBladeReserve=hasQiBlades and effFiller and qiEnFrac<0.15 local skipManaGuard=(state._manaGuardActive==true)and not(sp.heal and hpFrac<0.65)and not(bossStaggered and(sk.id=="RiftSlash"or sk.id=="HeavenlyThunder"))if not skipSoulReap
and not skipQiBladeReserve
and not skipManaGuard
and not(sp.groundOnly and flying)and dist3D<=maxR
and(not bossBlocking or not sp.proj)and now-(state.lastSkillUse[sk.id]or 0)>cd then local statMult=(sp.dType=="Qi"and qiBias)or(sp.dType=="Physique"and phyBias)or(sp.dType=="Hybrid"and math.max(qiBias,phyBias))or 1.0 local sc=basePwr*statMult*100
if effAoe>=8 and nearCnt>=2 then
sc=sc*(1+0.35*math.min(4,nearCnt-1))end
if bossStaggered then
sc=sc*(effBurst and 1.85 or(effFiller and 0.30 or 1.0))elseif effFiller then
sc=sc*0.72
end
if not bossStaggered and type(awInfo)=="table"and not isAwakened
and(tonumber(awInfo.wins)or 0)>=100 and(tonumber(awInfo.level)or 0)<50 then
sc=sc+90
end
if sp.heal and hpFrac<0.85 then
sc=sc+450
end
if state._needLawThunder and sk.id=="HeavenlyThunder"then
sc=sc+350
end
if sc>bestScore then
bestScore=sc
bestSk=sk
end
end
end
end
if bestSk then local tInst=nil
if bestSk.id=="SoulReap"then local standIn=mHrp.Parent and mHrp.Parent:FindFirstChild("ServerStandIn")tInst=(standIn and standIn:IsA("ObjectValue")and standIn.Value and standIn.Value.Parent and standIn.Value)or mHrp
end
castSkillFast(bestSk.id,mHrp.Position,tInst)end
end
end
end
local function gatherHerbs(stopCond)leaveStation()local folder=workspace.World1:FindFirstChild("SpiritHerbs")if not folder then return false end
while state.running and state.autoQuest and not(stopCond and stopCond())do
touchLoopBeat()local _,_,hrp=getChar()if not hrp then break end local bestHerb,bestPrompt,bestPos,bestDist=nil,nil,nil,math.huge
for _,herb in ipairs(folder:GetChildren())do
if herb:GetAttribute("PickedLocally")==nil then local prompt=herb:FindFirstChildWhichIsA("ProximityPrompt",true)if prompt and prompt.Enabled then local pos=prompt.Parent:IsA("BasePart")and prompt.Parent.Position or herb:GetPivot().Position local d=(pos-hrp.Position).Magnitude
if d<bestDist then
bestDist=d
bestHerb=herb
bestPrompt=prompt
bestPos=pos
end
end
end
end
if not bestHerb then break end
state.statusText="Gathering "..bestHerb.Name
if travelTo(bestPos+Vector3.new(0,1.5,-2.5),stopCond)then
task.wait(0.2)local _,_,curHrp=getChar()if curHrp and bestPrompt.Enabled then
workspace.CurrentCamera.CFrame=CFrame.lookAt(curHrp.Position+Vector3.new(0,3,-4),bestPos)task.wait(0.25)fireproximityprompt(bestPrompt)task.wait(0.5)if bestHerb:GetAttribute("PickedLocally")==nil and bestPrompt.Enabled then local dur=bestPrompt.HoldDuration or 2.9
pcall(function()bestPrompt:InputHoldBegin()end)task.wait(dur+0.15)pcall(function()bestPrompt:InputHoldEnd()end)task.wait(0.4)end
end
end
end
end
local function stopCombatBuffs()state.activeFightMob=nil
setCombatAirAim(nil)clearFlightAttrs()setCombatBlock(false)if lp:GetAttribute("Skill_SoulflameDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)pcall(function()R.RequestSkill:FireServer("SoulflameDomain","Toggle")end)end
if lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true then
state.lastDomainToggleAt=math.max(state.lastDomainToggleAt or 0,os.clock()-0.6)pcall(function()R.RequestSkill:FireServer("AbsoluteZeroDomain","Toggle")end)end
if lp:GetAttribute("Skill_FloatingSword_Active")==true then local _,_,hrpStop=getChar()local posStop=hrpStop and hrpStop.Position or Vector3.zero local dirStop=hrpStop and hrpStop.CFrame.LookVector or Vector3.new(0,0,-1)pcall(function()R.RequestSkill:FireServer("FloatingSword","Cast",{aimOrigin=posStop,aimDirection=dirStop,targetPosition=posStop+dirStop*10,targetInstance=nil,})end)end
end
local SAFEZONE_SHRINE_POS=Vector3.new(1269,96,-16)
local function evadeLethalBossIfNeeded(curMob,opts)if not state.running or state.evadingDanger or isInTrialOrBreakthrough()then return false end
if lp:GetAttribute("InFallenRift")==true then return false end local _,hm,hrp=getChar()if not hrp or not hm or hm.Health<=0 then return false end
if hrp.Position.X>14000 then return false end local now=os.clock()
 local travelChk=opts and opts.travelCheck local trainingChk=opts and opts.training local checkPos=(opts and opts.dest)or hrp.Position local gEnv=getgenv and getgenv().__TocEnv local p=hrp.Position local inSect=gEnv and gEnv.isInsideSectHall and gEnv.isInsideSectHall(p)local inSectZone=inSect or(p.X>=960 and p.X<=1040 and p.Z>=-142 and p.Z<=-60 and p.Y>=72 and p.Y<=120)local dangers=getDangerMobs(curMob or state.activeFightMob)
 local dangerNow=lp:GetAttribute("DangerKind")=="Mob"local hpDrop=hm.Health<hm.MaxHealth*0.90
if trainingChk and lp:GetAttribute("CurrentTrainingStation")~=nil and not(hm.Health<hm.MaxHealth*0.95)then
return false
end
if travelChk and state.rushMountUntil and now<state.rushMountUntil and not hpDrop then
return false
end local threat,threatDist=nil,math.huge
for _,dg in ipairs(dangers)do local dHere=(dg.pos-p).Magnitude local dRef=(dg.pos-checkPos).Magnitude local alerted=state.dangerAlert and now<state.dangerAlert.untilAt
and(state.dangerAlert.mob==dg.mob or state.dangerAlert.mob==nil)local isSup=dg.rank=="SuperBoss"and dg.ratio>=5.0 local hot=alerted or dg.inCombat
or(not isSup and dangerNow and dHere<=145)or(isSup and hpDrop and dHere<=185)or(isSup and dangerNow and dHere<=135)local maxTrig=hot and(isSup and 220 or 135)or((trainingChk or travelChk)and(isSup and 92 or 65)or(isSup and 125 or 85))if not((inSectZone or(travelChk and isFlyingNow()))and not hot)and(dHere<=maxTrig or(not travelChk and dRef<=maxTrig*0.9))and dHere<threatDist then
if not travelChk or hot or dg.pos.Y>p.Y-95 then
threat=dg
threatDist=dHere
end
end
end
if not threat then return false end
if opts and opts.dryRun then return true end
state.evadingDanger=true
state.lastDangerEvade=now local dName=threat.mob and(threat.mob:GetAttribute("MobDisplayName")or threat.mob.Name)or "Boss"state.statusText="Evading "..tostring(dName).."!"local okRun=pcall(function()stopCombatBuffs()leaveStation()local surf=not isInCaveNow()local toShrine=Vector3.new(SAFEZONE_SHRINE_POS.X-hrp.Position.X,0,SAFEZONE_SHRINE_POS.Z-hrp.Position.Z)local toThreat=Vector3.new(threat.pos.X-hrp.Position.X,0,threat.pos.Z-hrp.Position.Z)
 local shrinePathClear=true
if toShrine.Magnitude>30 and toThreat.Magnitude>5 and toThreat.Magnitude<toShrine.Magnitude+40 then local sDir=toShrine.Unit local proj=math.clamp(toThreat:Dot(sDir),0,toShrine.Magnitude)local closestPt=Vector3.new(hrp.Position.X,0,hrp.Position.Z)+sDir*proj
if(closestPt-Vector3.new(threat.pos.X,0,threat.pos.Z)).Magnitude<135 then
shrinePathClear=false
end
end local useShrine=surf and shrinePathClear
and((hrp.Position-SAFEZONE_SHRINE_POS).Magnitude<=550)and((threat.pos-SAFEZONE_SHRINE_POS).Magnitude>=245)local fleeDest
if useShrine then
fleeDest=SAFEZONE_SHRINE_POS
else local away=Vector3.new(hrp.Position.X-threat.pos.X,0,hrp.Position.Z-threat.pos.Z)local dir=away.Magnitude>1 and away.Unit or Vector3.new(1,0,0)local rawFlee=threat.pos+dir*390 local wCenter=gEnv and gEnv.WORLD_CENTER or Vector3.new(0,0,0)local maxRad=(gEnv and gEnv.MAX_SURFACE_RADIUS or 2200)-40
if surf and Vector2.new(rawFlee.X-wCenter.X,rawFlee.Z-wCenter.Z).Magnitude>maxRad then local toCtr=Vector3.new(wCenter.X-threat.pos.X,0,wCenter.Z-threat.pos.Z)dir=toCtr.Magnitude>1 and toCtr.Unit or Vector3.new(0,0,1)rawFlee=threat.pos+dir*390
end
fleeDest=Vector3.new(rawFlee.X,math.max(hrp.Position.Y+45,threat.pos.Y+95,surf and 240 or 505),rawFlee.Z)end local evadeDashId=state.dashSkillId or "QiDash"if not inSect and not isFlyingNow()and lp:GetAttribute("IsFlightBoosting")~=true and lp:GetAttribute("FlightBoostHeld")~=true
and(evadeDashId~="QiDash"or not isInWaterForDash(hm,hrp,nil))then
pcall(function()castSkillFast(evadeDashId,fleeDest)end)end local tStart=os.clock()local lastSafeOut=false
while state.running and os.clock()-tStart<8.5 do
touchLoopBeat()local _,chm,chr=getChar()if not chr or not chm or chm.Health<=0 then break end local mRoot=threat.mob and threat.mob.Parent and threat.mob:FindFirstChild("HumanoidRootPart")local dPosNow=mRoot and mRoot.Position or threat.pos local distNow=(chr.Position-dPosNow).Magnitude local atSafeShrine=useShrine and((chr.Position-SAFEZONE_SHRINE_POS).Magnitude<=35)lastSafeOut=atSafeShrine or distNow>=255
 local stillHot=(threat.mob and threat.mob:GetAttribute("MobInCombat")==true)or(lp:GetAttribute("DangerKind")=="Mob")or(state.dangerAlert and os.clock()<state.dangerAlert.untilAt)if(atSafeShrine or distNow>=350)and not stillHot then
if isFlyingNow()and gEnv and gEnv.ensureFlight then gEnv.ensureFlight(false)end
chr.AssemblyLinearVelocity=Vector3.zero
break
end
if atSafeShrine or distNow>=350 then
if isFlyingNow()and gEnv and gEnv.ensureFlight then gEnv.ensureFlight(false)end
task.wait(0.35)else
if state.autoFlight and surf and not isFlyingNow()and gEnv and gEnv.buildNavExcludes and gEnv.hasFlightClearance and gEnv.ensureFlight then local wallEx=gEnv.buildNavExcludes()if gEnv.hasFlightClearance(chr.Position,wallEx,false)then
gEnv.ensureFlight(true)end
end
if isFlyingNow()then
travelTo(fleeDest,function()local _,_,r2=getChar()if not state.running or not r2 then return true end
return os.clock()-tStart>=7.5 or(r2.Position-dPosNow).Magnitude>=360
or(useShrine and(r2.Position-SAFEZONE_SHRINE_POS).Magnitude<=32)end,true)else local sd=(gEnv and gEnv.isInsideSectHall and gEnv.isInsideSectHall(chr.Position))and gEnv.SECT_HALL_DOOR and gEnv.SECT_HALL_DOOR[2]or fleeDest
if not isFlightBusyOrResidual(chm,chr)and math.abs(chm.WalkSpeed-40)>0.1 then
chm.WalkSpeed=40
end
if sd.Y>chr.Position.Y+3.5 then chm.Jump=true end
chm:MoveTo(sd)task.wait(0.18)end
end
end
if lastSafeOut and isFlyingNow()and gEnv and gEnv.ensureFlight then gEnv.ensureFlight(false)end
end)state.evadingDanger=false
state.lastCombatBuffCheck=0
state.dangerAlert=nil
state.statusText="Safe from "..tostring(dName)if not okRun then task.wait(0.5)end
return true
end
if getgenv and getgenv().__TocEnv then
getgenv().__TocEnv.evadeLethalBossIfNeeded=evadeLethalBossIfNeeded
end
local function isWardBreakerFor(wardedMob,wardPos,cand)if not cand or cand==wardedMob then return false end
if cand:GetAttribute("MobInvulnerable")==true or cand:GetAttribute("RootedInWard")==true then return false end local spName=tostring(cand:GetAttribute("MobSpawnName")or "")
 local mId=tostring(cand:GetAttribute("MobId")or "")local cp=getMobPos(cand)if tostring(wardedMob:GetAttribute("MobId")or "")=="FallenImmortalAscendant"then
return mId=="AscendantBoundHeart"end
if wardedMob:GetAttribute("WorldInheritanceGuard")~=nil or cand:GetAttribute("WorldInheritanceGuard")~=nil then
return cand:GetAttribute("WorldInheritanceGuard")~=nil and cp~=nil and wardPos~=nil and(cp-wardPos).Magnitude<=135
end
return spName:sub(1,11)=="AltarPuppet"or((mId=="CorpsePuppet"or mId=="IronCorpse")and cp~=nil and wardPos~=nil and(cp-wardPos).Magnitude<=65)end
local function findMatchingMob(mobSet,wantCave,matchFn,ignoreGuardDanger,scoreFn)local char,myHum,hrp=getChar()if not hrp then return nil end local am=workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")if not am then return nil end local dangers=getDangerMobs(nil)
 local myMaxHp=myHum and myHum.MaxHealth or 100000 local wardedTarget,wardedPos=nil,nil
if not matchFn then
for _,m in ipairs(am:GetChildren())do local mobId=m:GetAttribute("MobId")if mobSet[mobId]and(m:GetAttribute("RootedInWard")==true or m:GetAttribute("MobInvulnerable")==true)then local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if mh and mh.Health>0 and mp and(wantCave==nil or isCavePos(mp)==wantCave)then
wardedTarget=m
wardedPos=mp
break
end
end
end
end local best,bestScore=nil,math.huge
for _,m in ipairs(am:GetChildren())do local mobId=m:GetAttribute("MobId")local invul=(m:GetAttribute("MobInvulnerable")==true or m:GetAttribute("RootedInWard")==true)local isMatch
if matchFn then
isMatch=(matchFn(m)==true)elseif wardedTarget then
isMatch=isWardBreakerFor(wardedTarget,wardedPos,m)else
isMatch=(mobSet[mobId]==true)end
if isMatch and not invul then local hum=m:FindFirstChildOfClass("Humanoid")local mPos=getMobPos(m)if hum and hum.Health>0 and mPos and(wantCave==nil or isCavePos(mPos)==wantCave)then local d=(mPos-hrp.Position).Magnitude local ratio=hum.MaxHealth/math.max(1,myMaxHp)local rank=tostring(m:GetAttribute("MobRank")or "")local dangerPenalty=0
if ratio>2 then
dangerPenalty=100000+math.min(ratio,1000)*1000
end
if rank=="SuperBoss"then
dangerPenalty=dangerPenalty+500000
elseif rank=="Boss"then
dangerPenalty=dangerPenalty+150000
end
if dangerPenalty==0 then
for _,dg in ipairs(dangers)do
if dg.mob~=m and not(ignoreGuardDanger and(dg.mob:GetAttribute("WorldInheritanceGuard")~=nil or mobSet[dg.mob:GetAttribute("MobId")]))then local md=(mPos-dg.pos).Magnitude
if md<dg.avoidRad then
dangerPenalty=dg.rank=="SuperBoss"and 250000 or 40000
break
end
end
end
end local score=scoreFn and scoreFn(m,d,ratio,rank,dangerPenalty)or(d+dangerPenalty)if score<bestScore then
bestScore=score
best=m
end
end
end
end
return best
end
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
local function huntOpBossDrops(allowCave,highTierOnly)if lp:GetAttribute("InFallenRift")==true then return false end
state._bossSpawnDirty=false local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs
if not fightFn then return false end local am=workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")if not am then return false end local readyList=collectReadyBosses(allowCave)if highTierOnly then
 local hi={}for _,item in ipairs(readyList)do local m=item.def and item.def.mob
if m=="HeartDemon"or m=="AzureDragon"or m=="YanluoKing"or m=="SwordPatriarch"then
hi[#hi+1]=item
end
end
readyList=hi
end
if #readyList==0 then return false end local anyKilled=false
 local lockCave=nil local kills=0
for _,item in ipairs(readyList)do
touchLoopBeat()local def=item.def
if(lockCave==nil or lockCave==def.cave)and kills<3 and isBossSelected(def)then local mSet={[def.mob]=true}for _,v in ipairs(def.variants or{})do mSet[v] =true end local tracked={}for _,m in ipairs(am:GetChildren())do
if mSet[m:GetAttribute("MobId")]then local mh=m:FindFirstChildOfClass("Humanoid")if mh and mh.Health>0 then tracked[m]=mh end
end
end
if next(tracked)or(item.presence and item.presence.Parent)then
if def.cave then state.lastCaveBossHunt=os.clock()end
lockCave=def.cave local candPos=(item.mob and getMobPos(item.mob))or item.pos local targetPos=candPos or def.fallbackPos local killed=false local wardMatchFn
if def.wardBoss then
wardMatchFn=function(m)if m:GetAttribute("MobInvulnerable")==true or m:GetAttribute("RootedInWard")==true then
return false
end local liveBoss=nil
for tm,tmh in pairs(tracked)do
if tm.Parent and tmh.Health>0 then liveBoss=tm;break end
end
if not liveBoss then
for _,cand in ipairs(am:GetChildren())do
if mSet[cand:GetAttribute("MobId")]then local ch=cand:FindFirstChildOfClass("Humanoid")if ch and ch.Health>0 then liveBoss=cand;break end
end
end
end
if liveBoss and(liveBoss:GetAttribute("MobInvulnerable")==true or liveBoss:GetAttribute("RootedInWard")==true)then local bmPos=getMobPos(liveBoss)or targetPos local wardAlive=false
for _,m2 in ipairs(am:GetChildren())do local h2=m2:FindFirstChildOfClass("Humanoid")if h2 and h2.Health>0 and isWardBreakerFor(liveBoss,bmPos,m2)then
wardAlive=true
break
end
end
if wardAlive then
return isWardBreakerFor(liveBoss,bmPos,m)end
return false
end
return mSet[m:GetAttribute("MobId")]==true
end
end
fightFn({mob=def.mob,variants=def.variants,inCave=def.cave,targetPosition=targetPos,ignoreGuardDanger=(def.wardBoss==true),matchFn=wardMatchFn,text="Boss Hunt: "..(def.name or def.mob),},function()if not state.running or not state.autoQuest or not state.autoBossHunt or not isBossSelected(def)then return true end
for tm,tmh in pairs(tracked)do
if not tm.Parent or tmh.Health<=0 then
killed=true
return true
end
end
if not next(tracked)then
for _,m in ipairs(am:GetChildren())do
if mSet[m:GetAttribute("MobId")]then local mh=m:FindFirstChildOfClass("Humanoid")if mh and mh.Health>0 then tracked[m]=mh end
end
end
if item.presence and not item.presence.Parent and not next(tracked)then
killed=true
return true
end
end
return false
end,nil)local cdDur=killed and(def.cd or 8)or(isBossSelected(def)and math.max(60,def.cd or 60)or 0)if cdDur>0 then local untilT=os.clock()+cdDur
state.bossHuntCooldowns[item.cid]=untilT
state.bossHuntCooldowns[def.mob]=untilT
end
if killed then
anyKilled=true
kills+=1
state.dropNeedSnap=nil
state.skillMeta=nil
if not item.fast then break end
end
end
end
end
state.lastBossHunt=os.clock()return anyKilled
end
local BOSS_MAX_HP_RATIO=4.5
local function bossRecoveryPlan(reason,deaths,baseHp,bossHp,healthMultiplier,now)local targetHp=0
if reason=="tooStrong"or reason=="noDamage"or deaths>=2 or bossHp>baseHp*healthMultiplier*BOSS_MAX_HP_RATIO then local growth=reason=="death"and 1.35 or(reason=="tooStrong"or reason=="retreat")and 1.15 or 1.2
targetHp=math.max(baseHp*growth,bossHp/(BOSS_MAX_HP_RATIO*healthMultiplier))end
return targetHp,now
end
local function queueBossRecovery(mob,targetHum,hum,questId,reason,attemptBaseHp,attemptMultiplier)local id=tostring(mob:GetAttribute("MobId")or mob.Name)if reason=="death"and state.bossForceAttempt then
state.bossForceAttempt[id]=nil
end local deaths=state.bossDeaths[id]or 0
if reason~="tooStrong"then
deaths=deaths+1
state.bossDeaths[id]=deaths
end
if not questId then
state.bossHuntCooldowns[id]=os.clock()+180
return false
end local baseHp,multiplier=baseCombatHealth(hum)if reason=="death"and attemptBaseHp then
baseHp,multiplier=attemptBaseHp,attemptMultiplier
end local ratio=targetHum.MaxHealth/math.max(1,baseHp*multiplier)if deaths<2 and reason~="noDamage"and reason~="tooStrong"and ratio<=BOSS_MAX_HP_RATIO then
return false
end local targetHp,retryAt=bossRecoveryPlan(reason,deaths,baseHp,targetHum.MaxHealth,multiplier,os.clock())local stats=lp:FindFirstChild("Stats")local qR=stats and stats:FindFirstChild("QiRealm")and stats.QiRealm.Value or 0 local pR=stats and stats:FindFirstChild("PhysiqueRealm")and stats.PhysiqueRealm.Value or 0 local qVal=stats and stats:FindFirstChild("Qi")and stats.Qi.Value or 0
 local pVal=stats and stats:FindFirstChild("Physique")and stats.Physique.Value or 0 local now=os.clock()local dur=(reason=="noDamage")and 60 or(ratio>BOSS_MAX_HP_RATIO*2 and 240 or 120)state.bossRecovery={name=mob:GetAttribute("MobDisplayName")or mob.Name,mobId=id,questId=questId,bossHp=targetHum.MaxHealth,healthMultiplier=multiplier,startHp=baseHp*multiplier,startStatsSum=qVal+pVal,targetHp=targetHp,needBreakthrough=(reason=="noDamage"),
startQiRealm=qR,startPhysRealm=pR,lastQiRealm=qR,lastPhysRealm=pR,retryAt=retryAt,untilAt=now+dur,extensions=0,}state.statusText=string.format("Training before %s (%.1fx HP)",state.bossRecovery.name,ratio)return true
end
local function recoverForBoss(plan)touchLoopBeat()local _,hum=getChar()local name=plan.name
if not hum or hum.Health<=0 or os.clock()<plan.retryAt or isInTrialOrBreakthrough()then
state.statusText="Recovering before retrying "..name
task.wait(0.6)return
end
if os.clock()-(state.lastRecoverMaint or 0)>=20 then
state.lastRecoverMaint=os.clock()pcall(claimAllRewards)pcall(autoUpgradeMeridians)pcall(autoOptimizeAptitude)pcall(autoOptimizeRoots,false,"Qi")pcall(checkMerchantForManuals,false)end
if state.autoChests and not isInCaveNow()and os.clock()-(state.lastRecoverChest or 0)>=180 and hasReadyMapChest(true,true)then
state.lastRecoverChest=os.clock()pcall(collectMapChests,true)end local stats=lp:FindFirstChild("Stats")local qR=stats and stats:FindFirstChild("QiRealm")and stats.QiRealm.Value or 0 local pR=stats and stats:FindFirstChild("PhysiqueRealm")and stats.PhysiqueRealm.Value or 0 local qVal=stats and stats:FindFirstChild("Qi")and stats.Qi.Value or 0 local pVal=stats and stats:FindFirstChild("Physique")and stats.Physique.Value or 0
 local curBaseHp,curMult=baseCombatHealth(hum)local curEffHp=math.max(hum.MaxHealth,curBaseHp*(plan.healthMultiplier or curMult or 1))local curRatio=plan.bossHp and(plan.bossHp/math.max(1,curEffHp))or 0 local realmGained=qR>(plan.startQiRealm or qR)or pR>(plan.startPhysRealm or pR)local realmStep=qR>(plan.lastQiRealm or plan.startQiRealm or qR)or pR>(plan.lastPhysRealm or plan.startPhysRealm or pR)local hpReady=curBaseHp>=(plan.targetHp or 0)
 local safeEnough=(not plan.bossHp)or(curRatio<=5.2)local timedOut=os.clock()>=(plan.untilAt or math.huge)if realmStep and not hpReady and not safeEnough then
plan.lastQiRealm=qR
plan.lastPhysRealm=pR
plan.extensions=0
plan.untilAt=os.clock()+180
plan.startHp=math.max(plan.startHp or 0,curEffHp)plan.startStatsSum=math.max(plan.startStatsSum or 0,qVal+pVal)timedOut=false
elseif timedOut and not hpReady and not safeEnough then local madeProgress=realmGained
or(curEffHp>(plan.startHp or 0)*1.04)or((qVal+pVal)>(plan.startStatsSum or 0)*1.05)local maxExt=(curRatio>12 or plan.needBreakthrough)and 8 or 2
if madeProgress and(plan.extensions or 0)<maxExt then
plan.extensions=(plan.extensions or 0)+1
plan.untilAt=os.clock()+180
plan.startHp=math.max(plan.startHp or 0,curEffHp)plan.startStatsSum=math.max(plan.startStatsSum or 0,qVal+pVal)timedOut=false
end
end
if(hpReady and not plan.needBreakthrough)or(realmGained and safeEnough and not plan.needBreakthrough)or(realmGained and not plan.bossHp)or timedOut then
if timedOut and not hpReady and not safeEnough and curRatio>15 then
plan.untilAt=os.clock()+120
return
end
if hum.Health<hum.MaxHealth*0.90 or not combatResourcesReady(0.25)then
state.statusText="Recovering HP & energy before retrying "..name
task.wait(0.6)return
end
if timedOut and not safeEnough and plan.mobId then
state.bossForceAttempt=state.bossForceAttempt or{}state.bossForceAttempt[plan.mobId]=os.clock()+210
end
if plan.mobId then
state.bossDeaths[plan.mobId]=(realmGained or hpReady)and nil or math.min(state.bossDeaths[plan.mobId]or 0,1)end
state.bossRecovery=nil
state.bossRetryQuest=plan.questId
return
end
state.questText="Powering up for "..name local okB,bInfo=getBreakthroughInfoCached(3.0)local stat="Physique"if okB and type(bInfo)=="table"then local pInfo=bInfo.Physique
if plan.needBreakthrough or(pInfo and pInfo.requiredQiRealm and qR<pInfo.requiredQiRealm and(pInfo.percent or 0)>=0.98)then
stat=pickFastestStatToFarm(bInfo)if stat~="qi"and plan.needBreakthrough and bInfo.Qi and bInfo.Qi.cost then
stat="qi"end
stat=(stat=="qi")and "Qi"or "Physique"elseif pInfo and pInfo.canBreakthrough~=true and not pInfo.cost then
stat="Qi"end
end
state.objText=string.format("Train %s (HP %.3g / %.3g)",stat,curBaseHp,plan.targetHp or 0)if os.clock()-(state.lastAutoBtCheck or 0)>=8 then
state.lastAutoBtCheck=os.clock()if tryBreakthrough("Physique")or tryBreakthrough("Qi")then
return
end
end
if stat=="Physique"and isInCaveNow()then local gEnv=getgenv and getgenv().__TocEnv
if gEnv and gEnv.ensureCaveState then
gEnv.ensureCaveState(false,function()return not state.running or not state.autoQuest end)end
end local deadline=math.min(os.clock()+30,plan.untilAt or(os.clock()+30))local trained=trainAtStation(stat:lower(),nil,nil,function()local _,currentHum=getChar()if not state.running or not state.autoQuest or isInTrialOrBreakthrough()then return true end
if not currentHum or currentHum.Health<=0 or os.clock()>=deadline then return true end
if not plan.needBreakthrough and baseCombatHealth(currentHum)>=(plan.targetHp or 0)then return true end local okC,bi=getBreakthroughInfoCached(5.0)if okC and bi then
 local sNow=workspace:GetServerTimeNow()if canEntryBreakthrough(bi.Physique,sNow)or canEntryBreakthrough(bi.Qi,sNow)then
return true
end
end
return false
end)if not trained then task.wait(2)end
end
local SETTINGS_BOOL_KEYS={"autoQuest","autoPills","autoPausePills","autoBreakthrough","autoManuals","autoUpgrade","autoSaveShrine","autoRespawnReturn","autoFastTravel","autoFlight","autoScanAvoid","autoJumpTravel","autoNoclip","autoBossHunt","bossIncludeCave","autoChests","autoBlockParry","autoCaveFlight","pillFallbackAuto","chestCollectAll","chestIncludeGuarded",
"autoBlessing","autoSectFree","autoCombineMaps","autoRefineManuals","skipLowChestsAtEndgame","autoPathLaw","autoPathTurbo","autoMining","autoBuyJadePick","autoForge","autoForgeMinigame","autoBiSForge","autoGatherForgeMats","autoSwapGearSet","autoSalvageTrash","autoBuyMerchantForgeMats","autoGhostMarket","ghostMarketAllowDemonic","autoWinterFortune","autoSectShop",
"autoFallenRift","fallenRiftStayAfterBoss","autoSoulCultivation","soulOnlyFocusMode","autoVoidTear","autoRelics","autoEvolveBloodlines","autoMendWeapon","autoBossTickets","autoSoulProj","autoBossReplays","replayYanluo","replayHeartDemon","replayLimit3","autoDiagLog",}
E.BOSS_MAX_HP_RATIO,E.SETTINGS_BOOL_KEYS,E.castSkill,E.castSkillFast,E.ensureCombatBuffs,E.ensureFloatingSwordForm,E.evadeLethalBossIfNeeded,E.findMatchingMob=BOSS_MAX_HP_RATIO,SETTINGS_BOOL_KEYS,castSkill,castSkillFast,ensureCombatBuffs,ensureFloatingSwordForm,evadeLethalBossIfNeeded,findMatchingMob
E.fireSwordManifestVolley,E.gatherHerbs,E.huntOpBossDrops,E.queueBossRecovery,E.recoverForBoss,E.refreshSkillMeta,E.resolveMobFallback,E.setCombatBlock=fireSwordManifestVolley,gatherHerbs,huntOpBossDrops,queueBossRecovery,recoverForBoss,refreshSkillMeta,resolveMobFallback,setCombatBlock
E.stepCombatMeleeAndSkills,E.stopCombatBuffs=stepCombatMeleeAndSkills,stopCombatBuffs
