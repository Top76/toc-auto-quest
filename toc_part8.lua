local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local HttpService=game:GetService("HttpService")
local BOSS_DROP_DEFS,CAVE_ENTRANCE_POS,CAVE_GALLERY_POS,CHEST_TIER_DEFS,PATH_TO_WEP_KIND,PILL_BY_ID,R,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline=E.BOSS_DROP_DEFS,E.CAVE_ENTRANCE_POS,E.CAVE_GALLERY_POS,E.CHEST_TIER_DEFS,E.PATH_TO_WEP_KIND,E.PILL_BY_ID,E.R,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline
local autoOptimizeRoots,autoSaveNearestShrine,autoUpgradeMeridians,baseCombatHealth,buildNavExcludes,canEntryBreakthrough,castSkillFast,checkMerchantForManuals,claimAllRewards,classifyTitleTarget=E.autoOptimizeRoots,E.autoSaveNearestShrine,E.autoUpgradeMeridians,E.baseCombatHealth,E.buildNavExcludes,E.canEntryBreakthrough,E.castSkillFast,E.checkMerchantForManuals,E.claimAllRewards,E.classifyTitleTarget
local clearFlightAttrs,collectMapChests,collectReadyBosses,combatResourcesReady,ensureCaveState,ensureFlight,ensureWeaponDrawnState,equipBestManual,equipBestRoots,fireSkillRemote=E.clearFlightAttrs,E.collectMapChests,E.collectReadyBosses,E.combatResourcesReady,E.ensureCaveState,E.ensureFlight,E.ensureWeaponDrawnState,E.equipBestManual,E.equipBestRoots,E.fireSkillRemote
local getBreakthroughInfoCached,getChar,getCombatGroundExclude,getDangerMobs,getFlightSkillId,getMobPos,hasReadyMapChest,isBossMob,isBossSelected,isCavePos=E.getBreakthroughInfoCached,E.getChar,E.getCombatGroundExclude,E.getDangerMobs,E.getFlightSkillId,E.getMobPos,E.hasReadyMapChest,E.isBossMob,E.isBossSelected,E.isCavePos
local isCharSkillReady,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,isInWaterForDash,isLegitAnchor,isSkillBusyAttr,leaveStation,lp=E.isCharSkillReady,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.isInWaterForDash,E.isLegitAnchor,E.isSkillBusyAttr,E.leaveStation,E.lp
local pickClearApproachPos,pickFastestStatToFarm,rayFloor,refreshSkillMeta,resolvePath,safeCombatGroundPos,safeRequestStreamAround,setCombatAirAim,setFlightWKey,sphereCollidable=E.pickClearApproachPos,E.pickFastestStatToFarm,E.rayFloor,E.refreshSkillMeta,E.resolvePath,E.safeCombatGroundPos,E.safeRequestStreamAround,E.setCombatAirAim,E.setFlightWKey,E.sphereCollidable
local state,toVec3,touchLoopBeat,trainAtStation,travelTo,tryBreakthrough=E.state,E.toVec3,E.touchLoopBeat,E.trainAtStation,E.travelTo,E.tryBreakthrough
local function ensureCombatBuffs(inCombat,targetHum,force,pathFocus)local _,hm,hrp=getChar()if not hrp or not hm or hm.Health<=0 or isInTrialOrBreakthrough()then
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
if swordFocus and inCombat then local metaS=refreshSkillMeta(false)if metaS and metaS.owned and metaS.owned.FloatingSword and lp:GetAttribute("Skill_FloatingSword_Active")~=true
and os.clock()-(state.lastSkillUse["FloatingSword"]or 0)>1.5 then
castSkillFast("FloatingSword",hrp.Position)end
end
return
end local nearSuper=false
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-hrp.Position).Magnitude<=235 then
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
 local maxQiEnObj=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("MaxQiEnergy")local hasQiEn=not qiEnObj or not maxQiEnObj or maxQiEnObj.Value<=0 or qiEnObj.Value>=maxQiEnObj.Value*0.15
if owned.QiStrengthening and hasQiEn and lp:GetAttribute("Skill_QiStrengthening_Active")~=true and not isSkillBusyAttr()then
fireSkillRemote("QiStrengthening","ToggleForm")end
if not(isPathGrind and not swordFocus)and inCombat and owned.FloatingSword and lp:GetAttribute("Skill_FloatingSword_Active")~=true
and os.clock()-(state.lastSkillUse["FloatingSword"]or 0)>1.5 then
castSkillFast("FloatingSword",hrp.Position)end
if not groundedOk then return end
if inCombat and owned.DharmaAvatar and lp:GetAttribute("Skill_DharmaAvatar_Active")~=true
and not isSkillBusyAttr()and os.clock()-(state.lastSkillUse["DharmaAvatar"]or 0)>31 then
state.lastSkillUse["DharmaAvatar"]=os.clock()task.spawn(function()fireSkillRemote("DharmaAvatar","Start")task.wait(0.55)fireSkillRemote("DharmaAvatar","Stop")end)end local spBusy=lp:GetAttribute("Skill_SpiritualPressure_Active")==true
or(os.clock()-(state.lastSkillUse["SpiritualPressure"]or 0)<9.5)local allowDomain=inCombat and not nearSuper and not spBusy and isCharSkillReady(hm,hrp)and(not targetHum or targetRatio>=0.35)if allowDomain and owned.SoulflameDomain and lp:GetAttribute("Skill_SoulflameDomain_Active")~=true then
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
local function stepCombatMeleeAndSkills(now,mHrp,bossBlocking,bossStaggered,combatSkills,st,bossFight,pathFocus)local wantKind=pathFocus and PATH_TO_WEP_KIND[pathFocus]or nil local wepReady=(pathFocus~=nil)and ensureWeaponDrawnState(wantKind)or false local swordFocus=(pathFocus=="Sword")local weaveHeavy=(pathFocus=="Fist")or(wantKind~=nil and wepReady)local swordUnarmed=swordFocus and not wepReady
if swordFocus and lp:GetAttribute("SwordManifest")==true and now-(st.lastVolley or 0)>=0.38 then
st.lastVolley=now
lp:SetAttribute("SwordVolleyRequest",(tonumber(lp:GetAttribute("SwordVolleyRequest"))or 0)+1)end
if bossBlocking and now-st.lastLauncher>=4.2 then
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
end local skillInterval=bossStaggered and 0.25 or(swordUnarmed and 0.35 or(weaveHeavy and 1.15 or 0.55))if now-st.lastSkill>=skillInterval then
st.lastSkill=now
for _,sk in ipairs(combatSkills)do local isProj=(sk.id=="QiBlast"or sk.id=="QiBallBarrage"or sk.id=="AzureSword")local skipSoulReap=(sk.id=="SoulReap")and bossFight
if not skipSoulReap and(not bossBlocking or not isProj)and now-(state.lastSkillUse[sk.id]or 0)>sk.cd then local tInst=nil
if sk.id=="SoulReap"then local standIn=mHrp.Parent and mHrp.Parent:FindFirstChild("ServerStandIn")tInst=(standIn and standIn:IsA("ObjectValue")and standIn.Value and standIn.Value.Parent and standIn.Value)or mHrp
end
if castSkillFast(sk.id,mHrp.Position,tInst)then break end
end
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
local function evadeLethalBossIfNeeded(curMob,opts)if not state.running or state.evadingDanger or isInTrialOrBreakthrough()then return false end local _,hm,hrp=getChar()if not hrp or not hm or hm.Health<=0 then return false end local now=os.clock()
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
 local mId=tostring(cand:GetAttribute("MobId")or "")local cp=getMobPos(cand)if wardedMob:GetAttribute("WorldInheritanceGuard")~=nil or cand:GetAttribute("WorldInheritanceGuard")~=nil then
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
local function huntOpBossDrops(allowCave,highTierOnly)state._bossSpawnDirty=false local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs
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
"autoBlessing","autoSectFree","autoCombineMaps","autoRefineManuals","skipLowChestsAtEndgame","autoPathLaw","autoPathTurbo","autoMining","autoBuyJadePick","autoForge","autoMendWeapon","autoBossTickets","autoSoulProj","autoBossReplays","replayYanluo","replayHeartDemon","replayLimit3",}
local function ensureBossFilterDefaults()state.bossFilter=type(state.bossFilter)=="table"and state.bossFilter or{}for _,def in ipairs(BOSS_DROP_DEFS)do
if state.bossFilter[def.mob]==nil then
state.bossFilter[def.mob]=(def.defaultOn==true)end
end
end
local function getSettingsFilePath()if isfolder and pcall(function()return isfolder("dex-explorer/bridge-files")end)and isfolder("dex-explorer/bridge-files")then
return "dex-explorer/bridge-files/toc_settings.json"end
if isfile and pcall(function()return isfile("dex-explorer/bridge-files/toc_auto_quest.lua")end)and isfile("dex-explorer/bridge-files/toc_auto_quest.lua")then
return "dex-explorer/bridge-files/toc_settings.json"end
return "toc_settings.json"end
local function saveUserSettings()if not writefile then return end
ensureBossFilterDefaults()state.autoNoclip=(state.noclipMode=="Always")local payload={noclipMode=state.noclipMode,qiPillChoice=state.qiPillChoice,bodyPillChoice=state.bodyPillChoice,endgameStatMode=state.endgameStatMode,endgameQiStation=state.endgameQiStation,endgameBodyStation=state.endgameBodyStation,chestFilter=state.chestFilter,chestCfgVer=state.chestCfgVer or 2,bossHuntMode=state.bossHuntMode or "Selected",bossFilter=state.bossFilter,
forgeRunePreset=state.forgeRunePreset or "Balanced",replayDate=state.replayDate,replayCounts=state.replayCounts,}for _,k in ipairs(SETTINGS_BOOL_KEYS)do
payload[k]=state[k]==true
end local okE,encoded=pcall(function()return HttpService:JSONEncode(payload)end)if okE and encoded then
pcall(writefile,getSettingsFilePath(),encoded)end
end
local function loadUserSettings()ensureBossFilterDefaults()if not(isfile and readfile)then return end local path=getSettingsFilePath()if not pcall(isfile,path)or not isfile(path)then return end local okR,raw=pcall(readfile,path)if not okR or type(raw)~="string"or #raw<2 then return end local okD,dec=pcall(function()return HttpService:JSONDecode(raw)end)if not okD or type(dec)~="table"then return end
for _,k in ipairs(SETTINGS_BOOL_KEYS)do
if type(dec[k])=="boolean"then
if k~="autoQuest"or getgenv().__TocStartPaused~=true then
state[k]=dec[k]end
end
end local loadedChestVer=tonumber(dec.chestCfgVer)or 0
if loadedChestVer<2 then
state.skipLowChestsAtEndgame=false
state.chestCfgVer=2
else
state.chestCfgVer=loadedChestVer
end
if dec.bossHuntMode=="Selected"or dec.bossHuntMode=="Missing"then
state.bossHuntMode=dec.bossHuntMode
end
if type(dec.bossFilter)=="table"then
for _,def in ipairs(BOSS_DROP_DEFS)do
if type(dec.bossFilter[def.mob])=="boolean"then
state.bossFilter[def.mob]=dec.bossFilter[def.mob]end
end
end
if dec.noclipMode=="Smart"or dec.noclipMode=="Always"or dec.noclipMode=="Off"then
state.noclipMode=dec.noclipMode
elseif type(dec.autoNoclip)=="boolean"then
state.noclipMode=dec.autoNoclip and "Always"or "Smart"end
state.autoNoclip=(state.noclipMode=="Always")if type(dec.qiPillChoice)=="string"then local qPd=PILL_BY_ID[dec.qiPillChoice]state.qiPillChoice=(dec.qiPillChoice=="Auto"or(qPd and(qPd.stat=="Qi"or qPd.stat=="Both")))and dec.qiPillChoice or "Auto"end
if type(dec.bodyPillChoice)=="string"then local bPd=PILL_BY_ID[dec.bodyPillChoice]state.bodyPillChoice=(dec.bodyPillChoice=="Auto"or(bPd and(bPd.stat=="Physique"or bPd.stat=="Both")))and dec.bodyPillChoice or "Auto"end
if dec.endgameStatMode=="Auto"or dec.endgameStatMode=="Qi"or dec.endgameStatMode=="Physique"then
state.endgameStatMode=dec.endgameStatMode
end
if type(dec.endgameQiStation)=="string"and dec.endgameQiStation~=""then
state.endgameQiStation=dec.endgameQiStation
end
if type(dec.endgameBodyStation)=="string"and dec.endgameBodyStation~=""then
state.endgameBodyStation=dec.endgameBodyStation
end
if type(dec.chestFilter)=="table"then
state.chestFilter=state.chestFilter or{}for _,def in ipairs(CHEST_TIER_DEFS)do
if type(dec.chestFilter[def.key])=="boolean"then
state.chestFilter[def.key]=dec.chestFilter[def.key]end
end
end
if dec.forgeRunePreset=="Balanced"or dec.forgeRunePreset=="Cultivation"or dec.forgeRunePreset=="Combat"then
state.forgeRunePreset=dec.forgeRunePreset
end
if type(dec.replayDate)=="string"then state.replayDate=dec.replayDate end
if type(dec.replayCounts)=="table"then state.replayCounts=dec.replayCounts end local todayStr=os.date("!%Y-%m-%d")if state.replayDate~=todayStr then
state.replayDate=todayStr
state.replayCounts={}state.replayCooldowns={}end
if loadedChestVer<2 then
saveUserSettings()end
end
local function isMobAirborne(mHrp,gEx,mob)if mob and(mob:GetAttribute("MobCombatStyle")=="Dragon"or mob:GetAttribute("MobId")=="AzureDragon")then
return true,nil
end
if not mHrp or not mHrp.Parent then return false,nil end local fl=rayFloor(mHrp.Position+Vector3.new(0,6,0),-52,gEx)
 local flY=fl and fl.Position.Y or nil
return(flY==nil)or(mHrp.Position.Y-flY>10.5),flY
end
local function stepCombatAirSteer(hrp,hm,pos,meleeDist,gEx)if not hrp or not hm or not isFlyingNow()then return false end local delta=pos-hrp.Position
 local dist3D=delta.Magnitude local flatDist=Vector2.new(delta.X,delta.Z).Magnitude local predDy=pos.Y-(hrp.Position.Y+hrp.AssemblyLinearVelocity.Y*0.12)local isBoosting=lp:GetAttribute("IsFlightBoosting")==true local wantBoost=lp:GetAttribute("DangerNoBoost")~=true and(dist3D>36 or(isBoosting and dist3D>24))lp:SetAttribute("FlightBoostHeld",wantBoost and true or nil)if predDy>3.4 then
lp:SetAttribute("FlightUpHeld",true)lp:SetAttribute("FlightDownHeld",nil)elseif predDy<-3.4 then local flBelow=gEx and rayFloor(hrp.Position+Vector3.new(0,1.5,0),-18,gEx)or nil local descLeadY=hrp.Position.Y+math.min(0,hrp.AssemblyLinearVelocity.Y)*0.20
if not flBelow or(descLeadY>flBelow.Position.Y+7.5 and hrp.Position.Y>flBelow.Position.Y+7.0)then
lp:SetAttribute("FlightUpHeld",nil)lp:SetAttribute("FlightDownHeld",true)else
lp:SetAttribute("FlightUpHeld",nil)lp:SetAttribute("FlightDownHeld",nil)end
else
lp:SetAttribute("FlightUpHeld",nil)lp:SetAttribute("FlightDownHeld",nil)end
if dist3D>math.max(5.5,meleeDist*0.55)then
setFlightWKey(true)if flatDist>2.0 then
hm:MoveTo(Vector3.new(pos.X,hrp.Position.Y,pos.Z))else
hm:MoveTo(hrp.Position)end
else
setFlightWKey(false)hm:MoveTo(hrp.Position)end
return true
end
local function combatReadiness(mob,hum,questId)local mh=mob and mob:FindFirstChildOfClass("Humanoid")if not hum or hum.Health<=0 or not mh or mh.Health<=0 then return false,"No living character/target"end local baseHp,multiplier=baseCombatHealth(hum)
 local effectiveHp=math.max(hum.MaxHealth,baseHp*multiplier)local ratio=mh.MaxHealth/math.max(1,effectiveHp)if isBossMob(mob,mh,hum)then local id=tostring(mob:GetAttribute("MobId")or mob.Name)local huntCap=state.autoBlockParry and 4.6 or 3.2
if not questId and ratio>huntCap then
return false,string.format("Boss too strong (%.1fx HP): skipping",ratio),"tooStrong"end local forceUntil=state.bossForceAttempt and state.bossForceAttempt[id]or 0
if questId and os.clock()<forceUntil then
return true
end local rank=tostring(mob:GetAttribute("MobRank")or "")local deaths=state.bossDeaths[id]or 0 local tooStrongThresh=(rank=="SuperBoss")and 5.5 or 6.5
if questId and(ratio>tooStrongThresh or(deaths>=1 and ratio>BOSS_MAX_HP_RATIO))then
return false,string.format("Boss too strong (%.1fx HP): train first",ratio),"tooStrong"end
end
return true
end
getgenv().__TocCombatReadiness=combatReadiness
local function fightMobs(obj,stopCond,questId)local pathFocus=obj.pathFocus
leaveStation()autoOptimizeBloodline("Combat")task.spawn(function()pcall(equipBestRoots,"Combat")pcall(equipBestManual,"Combat")pcall(ensureCombatBuffs,false,nil,pathFocus=="Fist",pathFocus)end)local mobSet={}if obj.mob then mobSet[obj.mob]=true end
for _,id in ipairs(obj.mobs or{})do mobSet[id] =true end
for _,id in ipairs(obj.variants or{})do mobSet[id] =true end local wantCave=false
if obj.inCave~=nil then
wantCave=obj.inCave==true
elseif obj.markerTargetPath and tostring(obj.markerTargetPath):find("NineBendsGrotto")then
wantCave=true
elseif obj.text and tostring(obj.text):lower():find("nine bends grotto")then
wantCave=true
elseif isCavePos(toVec3(obj.targetPosition))then
wantCave=true
end
if wantCave and not isInCaveNow()then
autoSaveNearestShrine(CAVE_ENTRANCE_POS,850)if not ensureCaveState(true,stopCond)then
stopCombatBuffs()task.wait(0.8)return
end
elseif not wantCave and isInCaveNow()then
if not ensureCaveState(false,stopCond)then
stopCombatBuffs()task.wait(0.8)return
end
end local fallbackPos=resolveMobFallback(obj,wantCave)if not wantCave then
autoSaveNearestShrine(fallbackPos,850)end local COMBAT_SKILLS={{id="BonePatriarchPalm",cd=16.2},{id="RiftSlash",cd=10.2},{id="AzureSword",cd=9.2},{id="HeavenlyThunder",cd=8.2},{id="DragonVeinRush",cd=5.2},{id="PineFellingFist",cd=6.2},{id="QiBallBarrage",cd=8.2},{id="SoulReap",cd=20.2},{id="QiBlast",cd=2.2},}if pathFocus=="Fist"then
COMBAT_SKILLS={{id="DragonVeinRush",cd=5.2},{id="PineFellingFist",cd=6.2},{id="QiBallBarrage",cd=8.2},}if state._needLawThunder then
table.insert(COMBAT_SKILLS,1,{id="HeavenlyThunder",cd=8.2})end
elseif pathFocus=="Sword"then
COMBAT_SKILLS={{id="HeavenlyThunder",cd=8.2},{id="AzureSword",cd=9.2},{id="RiftSlash",cd=10.2},}elseif pathFocus=="Dagger"or pathFocus=="Spear"or pathFocus=="Saber"then local lawNow=tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0
COMBAT_SKILLS=(lawNow<9)and{{id="HeavenlyThunder",cd=8.2}}or{}elseif state._needLawThunder or state.autoPathTurbo then
COMBAT_SKILLS={{id="HeavenlyThunder",cd=8.2},{id="DragonVeinRush",cd=5.2},{id="PineFellingFist",cd=6.2},{id="QiBallBarrage",cd=8.2},{id="AzureSword",cd=9.2},{id="RiftSlash",cd=10.2},{id="BonePatriarchPalm",cd=16.2},{id="SoulReap",cd=20.2},{id="QiBlast",cd=2.2},}end
while state.running and state.autoQuest and not stopCond()do
touchLoopBeat()if not getChar()then break end local mob=findMatchingMob(mobSet,wantCave,obj.matchFn,obj.ignoreGuardDanger,obj.scoreFn)if not mob then
fallbackPos=resolveMobFallback(obj,wantCave)or fallbackPos
state.statusText=wantCave and "Moving inside Nine Bends Grotto..."or "Waiting for mob spawn..."if fallbackPos then
travelTo(fallbackPos+Vector3.new(0,3,0),stopCond)end
task.wait(0.5)else local mHrp=mob:FindFirstChild("HumanoidRootPart")local mHum=mob:FindFirstChildOfClass("Humanoid")local _,readyHum=getChar()local bossFight=isBossMob(mob,mHum,readyHum)local ready,reason,reasonCode=combatReadiness(mob,readyHum,questId)if not ready then
stopCombatBuffs()state.statusText=reason
if bossFight and readyHum and mHum then
if not questId then
state.bossHuntCooldowns[tostring(mob:GetAttribute("MobId")or mob.Name)]=os.clock()+180
return false
end
if queueBossRecovery(mob,mHum,readyHum,questId,reasonCode or "recover")then
return false
end
end
task.wait(0.8)return false
end local regenStart=os.clock()while state.running and state.autoQuest and readyHum and readyHum.Health>0
and(readyHum.Health<readyHum.MaxHealth*0.85 or(not combatResourcesReady(0.25)and mHum and mHum.MaxHealth*8>readyHum.MaxHealth))and os.clock()-regenStart<6 and not stopCond()do
touchLoopBeat()state.statusText=readyHum.Health<readyHum.MaxHealth*0.85 and "Recovering HP before fight..."or "Recovering energy before fight..."task.wait(0.3)_,readyHum=getChar()end
if not readyHum or readyHum.Health<=0 then
stopCombatBuffs()return false
end
state.statusText="Fighting "..(mob:GetAttribute("MobDisplayName")or mob.Name)autoEquipBestTitle("Combat",classifyTitleTarget(mob,bossFight))local mPosInit=getMobPos(mob)if mPosInit and mHum then
state.activeFightMob=mob local extOk,extSize=pcall(function()return mob:GetExtentsSize()end)
 local mobRad=extOk and extSize and math.clamp(math.max(extSize.X,extSize.Z)*0.42,2.5,8.5)or 3.5 local meleeDist=mobRad+(bossFight and 3.8 or 2.8)local canHoverFlight=state.autoFlight and not wantCave and(getFlightSkillId(false)=="Flight")local attemptBaseHp,attemptMultiplier=baseCombatHealth(readyHum)local initEx=getCombatGroundExclude(getChar(),mob)
 local mobIsDragon=mob:GetAttribute("MobCombatStyle")=="Dragon"or mob:GetAttribute("MobId")=="AzureDragon"local initAir=mobIsDragon or(mHrp~=nil and isMobAirborne(mHrp,initEx,mob))local keepFlyInit=initAir and canHoverFlight local approachPos
if mobIsDragon then
approachPos=mPosInit
elseif mHrp then local navWallEx,navGroundEx=buildNavExcludes()approachPos=pickClearApproachPos(mHrp.Position,meleeDist,navWallEx,navGroundEx,-mHrp.CFrame.LookVector)else
approachPos=mPosInit+Vector3.new(0,1.5,0)end local travelFails=0 local airHandover=false local preRespawnAt=state.lastSmartRespawnAt local initTravelOk=travelTo(approachPos,function()if(not state.respawnTeleporting and preRespawnAt==state.lastSmartRespawnAt and readyHum.Health<=0)or stopCond()or not mob.Parent or mHum.Health<=0 then
return true
end
if not mHrp or not mHrp.Parent then local liveR=mob:FindFirstChild("HumanoidRootPart")if liveR then mHrp=liveR end
end
if keepFlyInit and isFlyingNow()and not isInCaveNow()then local _,_,rNow=getChar()local curMobP=(mHrp and mHrp.Parent)and mHrp.Position or mPosInit
if rNow and(curMobP-rNow.Position).Magnitude<=300 then
airHandover=true
return true
end
end
return false
end,false,false,initAir and{keepFlying=canHoverFlight,forceAirMount=true}or nil)if preRespawnAt~=state.lastSmartRespawnAt then local _,freshHum=getChar()if freshHum then
readyHum=freshHum
attemptBaseHp,attemptMultiplier=baseCombatHealth(readyHum)end
end
if not initTravelOk and not airHandover and mob.Parent and mHum.Health>0 and readyHum.Health>0 and not stopCond()then
travelFails=1
end
if readyHum.Health<=0 then
state.activeFightMob=nil
if bossFight then
if queueBossRecovery(mob,mHum,readyHum,questId,"death",attemptBaseHp,attemptMultiplier)then
stopCombatBuffs()return false
end
end
stopCombatBuffs()task.wait(1.0)return false
end
if not mHrp or not mHrp.Parent then
safeRequestStreamAround(mPosInit,0.35)local twM=os.clock()while(not mHrp or not mHrp.Parent)and mob.Parent and mHum.Health>0 and os.clock()-twM<1.2 do
mHrp=mob:FindFirstChild("HumanoidRootPart")if mHrp then break end
task.wait(0.05)end
end
if not mHrp or not mHrp.Parent then
state.activeFightMob=nil
task.wait(0.25)continue
end
if evadeLethalBossIfNeeded(mob)then
state.activeFightMob=nil
stopCombatBuffs()return false
end local postChar,_,postHrp=getChar()local postAir=mobIsDragon or isMobAirborne(mHrp,getCombatGroundExclude(postChar,mob),mob)if not(postAir and canHoverFlight)and isFlyingNow()then
ensureFlight(false)elseif postAir and canHoverFlight and not isFlyingNow()and postHrp then
ensureFlight(true)end
ensureCombatBuffs(true,mHum,true,pathFocus)local airLocked=mobIsDragon or postAir or initAir local lastAirSeenAt=os.clock()local lastLoopAirHover=false local atkSt={lastAttack=0,lastLauncher=0,lastHeavy=0,lastSkill=0}local lastBuffCheck=os.clock()local previousHealth,previousMaxHealth=readyHum.Health,readyHum.MaxHealth local lowestBossHp,lastBossDamageAt,engaged=mHum.Health,os.clock(),false local RANGED_SKILLS=(pathFocus=="Fist")
and(state._needLawThunder and{{id="HeavenlyThunder",cd=8.2},{id="QiBallBarrage",cd=8.2,range=55}}or{{id="QiBallBarrage",cd=8.2,range=55}})or((pathFocus=="Sword")and{{id="AzureSword",cd=9.2},{id="HeavenlyThunder",cd=8.2}}or((pathFocus=="Dagger"or pathFocus=="Spear"or pathFocus=="Saber")and((tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0)<9 and{{id="HeavenlyThunder",cd=8.2}}or{})
or{{id="QiBlast",cd=2.2},{id="QiBallBarrage",cd=8.2,range=55},{id="AzureSword",cd=9.2},{id="HeavenlyThunder",cd=8.2}}))local function tryGoldenBell(humNow,frac,nowT)if state.autoBlockParry and state.ownedGoldenBell and humNow.Health<humNow.MaxHealth*frac
and nowT-(state.lastSkillUse["GoldenBell"]or 0)>12.4 then
setCombatBlock(false)state.lastSkillUse["GoldenBell"]=nowT
task.spawn(function()pcall(function()R.RequestSkill:FireServer("GoldenBell","Start")end)task.wait(0.65)pcall(function()R.RequestSkill:FireServer("GoldenBell","Stop")end)end)end
end local function tryRangedPoke(hrpNow,mRootNow,nowT,minCd,includeThunder)if nowT-atkSt.lastSkill<minCd then return end
atkSt.lastSkill=nowT local dist=(hrpNow.Position-mRootNow.Position).Magnitude
for _,sk in ipairs(RANGED_SKILLS)do
if(includeThunder or sk.id~="HeavenlyThunder")and dist<=(sk.range or 92)and nowT-(state.lastSkillUse[sk.id]or 0)>sk.cd then
if castSkillFast(sk.id,mRootNow.Position)then break end
end
end
end
while state.running and state.autoQuest and readyHum.Health>0
and not stopCond()and mob.Parent and mHum.Health>0
and mob:GetAttribute("RootedInWard")~=true
and mob:GetAttribute("MobInvulnerable")~=true do
touchLoopBeat()local char,hum,hrp=getChar()if not hrp or not hum or hum~=readyHum then
break
end
if evadeLethalBossIfNeeded(mob)then
state.activeFightMob=nil
stopCombatBuffs()return false
end
if os.clock()-lastBuffCheck>=3 then
lastBuffCheck=os.clock()ensureCombatBuffs(true,mHum,false,pathFocus)end local burst=previousMaxHealth==hum.MaxHealth and previousHealth-hum.Health or 0
previousHealth,previousMaxHealth=hum.Health,hum.MaxHealth local evMeter=tonumber(lp:GetAttribute("EvasiveMeter"))or 0
if R.Evasive and evMeter>=1 and(lp:GetAttribute("ParryStaggered")==true
or lp:GetAttribute("GuardBroken")==true or burst>=hum.MaxHealth*0.22)then
pcall(function()R.Evasive:FireServer("Use")end)end
if bossFight and mHum.Health<lowestBossHp then
lowestBossHp=mHum.Health
lastBossDamageAt=os.clock()end local stalled=bossFight and engaged and(os.clock()-lastBossDamageAt>=25)local lowHpThresh=bossFight and 0.42 or 0.30 local burstThresh=bossFight and 0.38 or 0.50
if hum.Health<hum.MaxHealth*lowHpThresh
or(burst>=hum.MaxHealth*burstThresh and hum.Health<hum.MaxHealth*0.68)or stalled then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
setCombatBlock(false)if not stalled then tryGoldenBell(hum,1.0,os.clock())end
state.statusText=stalled and "Boss took no damage (25s) - resetting"or "Low HP - kiting & poking..."local gEx=getCombatGroundExclude(char,mob)if stalled then local awayDir=(hrp.Position-mHrp.Position)local flatAway=Vector3.new(awayDir.X,0,awayDir.Z)local dirUnit=flatAway.Magnitude>0.1 and flatAway.Unit or Vector3.new(1,0,0)local retreatPos=hrp.Position+dirUnit*44 local safePt=safeCombatGroundPos(hrp.Position,retreatPos,gEx,{char,mob})
if safePt then
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.CFrame=CFrame.lookAt(safePt,Vector3.new(mHrp.Position.X,safePt.Y,mHrp.Position.Z))else
travelTo(retreatPos,stopCond)end
if queueBossRecovery(mob,mHum,readyHum,questId,"noDamage",attemptBaseHp,attemptMultiplier)then
stopCombatBuffs()return false
end
stopCombatBuffs()return false
end
if bossFight and not questId then
state.bossHuntCooldowns[tostring(mob:GetAttribute("MobId")or mob.Name)]=os.clock()+180
stopCombatBuffs()return false
end local rt=os.clock()local kiteDur=bossFight and 8.5 or 5.5
while state.running and state.autoQuest and not stopCond()and mob.Parent and mHum.Health>0
and hum.Parent and hum.Health>0 and hum.Health<hum.MaxHealth*0.78 and os.clock()-rt<kiteDur do
touchLoopBeat()local nowK=os.clock()local kTell=state.mobTells[mob]local kParry=state.autoBlockParry and kTell and kTell.parryStart and not kTell.perilUntil
and nowK>=kTell.parryStart and nowK<=kTell.parryEnd
and(hrp.Position-mHrp.Position).Magnitude<=(mobRad+12)if kParry then
hum:MoveTo(hrp.Position)hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(mHrp.Position.X,hrp.Position.Y,mHrp.Position.Z))setCombatBlock(true)else
setCombatBlock(false)local away=Vector3.new(hrp.Position.X-mHrp.Position.X,0,hrp.Position.Z-mHrp.Position.Z)local radDir=away.Magnitude>0.5 and away.Unit or Vector3.new(1,0,0)local strafeDir=Vector3.new(-radDir.Z,0,radDir.X)local kGoal=mHrp.Position+radDir*44+strafeDir*(math.sin(nowK*1.8)*18)local safeK=safeCombatGroundPos(hrp.Position,kGoal,gEx,{char,mob})if safeK then
if not isFlightBusyOrResidual(hum,hrp)and math.abs(hum.WalkSpeed-36)>0.1 then hum.WalkSpeed=36 end
hum:MoveTo(safeK)else
hum:MoveTo(hrp.Position+radDir*24)end
tryRangedPoke(hrp,mHrp,nowK,0.9,true)end
task.wait(0.08)end
setCombatBlock(false)local bossFrac=mHum.Health/math.max(1,mHum.MaxHealth)if bossFight and(hum.Health<=0 or(hum.Health<hum.MaxHealth*0.45 and not(bossFrac<=0.15 and hum.Health>hum.MaxHealth*0.12)))then
if queueBossRecovery(mob,mHum,readyHum,questId,hum.Health<=0 and "death"or "retreat",attemptBaseHp,attemptMultiplier)then
stopCombatBuffs()return false
end
end
end local now=os.clock()local gEx=getCombatGroundExclude(char,mob)local action=bossFight and tostring(mob:GetAttribute("MobAction")or ""):lower()or ""local tell=state.mobTells[mob]if tell and now>math.max(tell.parryEnd or 0,tell.perilUntil or 0)+0.5 then
state.mobTells[mob]=nil
tell=nil
end local perilActive=tell and tell.perilUntil and now<tell.perilUntil local parryActive=state.autoBlockParry and not perilActive and tell and tell.parryStart
and now>=tell.parryStart and now<=tell.parryEnd
and(now-(state.lastParrySuccessAt or 0)>0.12)and(hrp.Position-mHrp.Position).Magnitude<=(mobRad+12)local dangerous=perilActive or(bossFight and not tell and(action:find("swing",1,true)or action:find("slash",1,true)or action:find("rush",1,true)or action:find("whirl",1,true)or action:find("slam",1,true)or action:find("stomp",1,true)or action:find("cleave",1,true)))
 local bossStaggered=mob:GetAttribute("ParryStaggered")==true or mob:GetAttribute("GuardBroken")==true local bossBlocking=mob:GetAttribute("IsBlocking")==true local mobAirNow=isMobAirborne(mHrp,gEx,mob)if mobAirNow then
airLocked=true
lastAirSeenAt=now
elseif not mobIsDragon and now-lastAirSeenAt>2.5 then
airLocked=false
end local airHover=(mobIsDragon or airLocked or mobAirNow)and canHoverFlight
lastLoopAirHover=airHover
if dangerous and not parryActive and not airHover then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
setCombatBlock(false)tryGoldenBell(hum,0.65,now)local delta=hrp.Position-mHrp.Position local flat=Vector3.new(delta.X,0,delta.Z)if flat.Magnitude<1 then flat=-mHrp.CFrame.LookVector end local side=Vector3.new(-flat.Z,0,flat.X).Unit local dodgeDist=(tell and tell.leapRad and(tell.leapRad+8))or 26 local dodgeDir=(flat.Unit*dodgeDist+side*math.sin(now*2.2)*10).Unit
 local safePt=safeCombatGroundPos(hrp.Position,mHrp.Position+dodgeDir*dodgeDist,gEx,{char,mob})if safePt and not hrp.Anchored then
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.CFrame=CFrame.lookAt(safePt,Vector3.new(mHrp.Position.X,safePt.Y,mHrp.Position.Z))end
if not bossBlocking then tryRangedPoke(hrp,mHrp,now,0.45,state._needLawThunder==true or state.autoPathTurbo==true)end
elseif parryActive and not airHover then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
hum:MoveTo(hrp.Position)hrp.AssemblyLinearVelocity=Vector3.zero local lookVec=Vector3.new(mHrp.Position.X-hrp.Position.X,0,mHrp.Position.Z-hrp.Position.Z)if lookVec.Magnitude>0.15 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(mHrp.Position.X,hrp.Position.Y,mHrp.Position.Z))end
setCombatBlock(true)tryGoldenBell(hum,0.45,now)else
setCombatBlock(false)if bossFight and not isFlyingNow()and lp:GetAttribute("IsFlightBoosting")~=true
and now-(state.lastSkillUse["SpiritualPressure"]or 0)>40.5 then local ownedSk=state.skillMeta and state.skillMeta.owned local hasDomSkill=ownedSk and(ownedSk.SoulflameDomain or ownedSk.AbsoluteZeroDomain)local domOpen=lp:GetAttribute("Skill_SoulflameDomain_Active")==true or lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true local myQiR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0
 local mobQiR=tonumber(mob:GetAttribute("QiRealm")or mob:GetAttribute("MobQiRealm"))local spEffective=(mobQiR==nil)or(myQiR-mobQiR>=1)if spEffective and(domOpen or not hasDomSkill)then
castSkillFast("SpiritualPressure",hrp.Position)end
end local desired=mobIsDragon and mHrp.Position or(mHrp.CFrame*CFrame.new(0,0,meleeDist)).Position
if not airHover and not mobIsDragon and sphereCollidable(mHrp.Position+Vector3.new(0,1.5,0),desired-mHrp.Position,0.85,gEx)then
desired=pickClearApproachPos(mHrp.Position,meleeDist,nil,nil,-mHrp.CFrame.LookVector)end local fl=(not airHover)and rayFloor(Vector3.new(desired.X,math.max(mHrp.Position.Y,hrp.Position.Y)+8,desired.Z),-28,gEx)or nil local targetY=airHover and mHrp.Position.Y or(fl and math.max(mHrp.Position.Y,fl.Position.Y+3)or mHrp.Position.Y)local pos=Vector3.new(desired.X,targetY,desired.Z)
 local distToBoss=Vector2.new(mHrp.Position.X-hrp.Position.X,mHrp.Position.Z-hrp.Position.Z).Magnitude local distToPos=(hrp.Position-pos).Magnitude local aimV=mHrp.Position-hrp.Position local distToMob3D=aimV.Magnitude local vertGap=math.abs(pos.Y-hrp.Position.Y)if airHover then
if dangerous then tryGoldenBell(hum,0.65,now)end
if not isFlyingNow()then
ensureFlight(true)end
if distToMob3D>450 then
setCombatAirAim(nil)local chaseHandover=false local chaseOk=travelTo(pos,function()if readyHum.Health<=0 or stopCond()or not mob.Parent or mHum.Health<=0 then return true end local _,_,rNow=getChar()if rNow~=nil and isFlyingNow()and(mHrp.Position-rNow.Position).Magnitude<=300 then
chaseHandover=true
return true
end
return false
end,false,false,{keepFlying=true,forceAirMount=true})travelFails=(chaseOk or chaseHandover)and 0 or(travelFails+1)if travelFails>=2 then
if bossFight and not questId then
state.bossHuntCooldowns[tostring(mob:GetAttribute("MobId")or mob.Name)]=os.clock()+180
end
stopCombatBuffs()return false
end
elseif isFlyingNow()then
setCombatAirAim(distToMob3D>0.5 and aimV.Unit or nil)stepCombatAirSteer(hrp,hum,pos,meleeDist,gEx)if lp:GetAttribute("IsFlightBoosting")~=true then
if distToMob3D<=meleeDist+14 and vertGap<=16 then
engaged=true
stepCombatMeleeAndSkills(now,mHrp,bossBlocking,bossStaggered,COMBAT_SKILLS,atkSt,bossFight,pathFocus)elseif distToMob3D<=95 and not bossBlocking then
tryRangedPoke(hrp,mHrp,now,0.45,true)end
end
end
elseif distToPos>52 then
setCombatAirAim(nil)local chaseOk=travelTo(pos,function()return readyHum.Health<=0 or stopCond()or not mob.Parent or mHum.Health<=0 end,false,false,airHover and{forceAirMount=true}or nil)if chaseOk then
travelFails=0
else
travelFails=travelFails+1
if travelFails>=2 then
if bossFight and not questId then
state.bossHuntCooldowns[tostring(mob:GetAttribute("MobId")or mob.Name)]=os.clock()+180
end
state.activeFightMob=nil
stopCombatBuffs()return false
end
end
elseif distToBoss>meleeDist+7 or vertGap>10 or distToBoss<mobRad*0.85 then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
if distToPos>14 and now-(state.lastSkillUse["CombatGap"]or 0)>=1.7
and not state.combatBlocking and lp:GetAttribute("IsBlocking")~=true then local gapId=(state.skillMeta and state.skillMeta.owned and state.skillMeta.owned.RiftTear and(now-(state.lastSkillUse["RiftTear"]or 0)>6.2))and "RiftTear"or(state.dashSkillId or "QiDash")if gapId~="QiDash"or not isInWaterForDash(hum,hrp,gEx)then
state.lastSkillUse["CombatGap"]=now
castSkillFast(gapId,pos)end
end
if not isFlightBusyOrResidual(hum,hrp)and math.abs(hum.WalkSpeed-38)>0.1 then hum.WalkSpeed=38 end
hum:MoveTo(pos)if not bossBlocking then tryRangedPoke(hrp,mHrp,now,0.45,state._needLawThunder==true or state.autoPathTurbo==true)end
else
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
engaged=true
hrp.AssemblyLinearVelocity=Vector3.zero local snapPos=distToPos>2.5 and pos or hrp.Position local lookVec=Vector3.new(mHrp.Position.X-snapPos.X,0,mHrp.Position.Z-snapPos.Z)if lookVec.Magnitude>0.15 then
hrp.CFrame=CFrame.lookAt(snapPos,Vector3.new(mHrp.Position.X,snapPos.Y,mHrp.Position.Z))else
hrp.CFrame=CFrame.new(snapPos)end
stepCombatMeleeAndSkills(now,mHrp,bossBlocking,bossStaggered,COMBAT_SKILLS,atkSt,bossFight,pathFocus)end
end
task.wait(lastLoopAirHover and 0.03 or 0.05)end
setCombatBlock(false)state.activeFightMob=nil
if bossFight then local mobId=tostring(mob:GetAttribute("MobId")or mob.Name)if mHum.Health<=0 then
state.bossDeaths[mobId]=nil
state.bossHuntCooldowns[mobId]=nil
elseif readyHum.Health<=0 then
if queueBossRecovery(mob,mHum,readyHum,questId,"death",attemptBaseHp,attemptMultiplier)then
stopCombatBuffs()return false
end
task.wait(1.0)end
end
end
end
end
stopCombatBuffs()if not state.evadingDanger and isFlyingNow()then ensureFlight(false)end
end
E.ensureBossFilterDefaults,E.evadeLethalBossIfNeeded,E.fightMobs,E.gatherHerbs,E.huntOpBossDrops,E.loadUserSettings,E.recoverForBoss,E.saveUserSettings=ensureBossFilterDefaults,evadeLethalBossIfNeeded,fightMobs,gatherHerbs,huntOpBossDrops,loadUserSettings,recoverForBoss,saveUserSettings
E.setCombatBlock=setCombatBlock
