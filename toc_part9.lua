local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local HttpService=game:GetService("HttpService")
local BOSS_DROP_DEFS,CAVE_ENTRANCE_POS,CAVE_GALLERY_POS,CHEST_TIER_DEFS,PILL_BY_ID,R,SAFEZONE_SHRINE_POS,SHRINE_FALLBACK_POS,adjustTargetAvoidSectGates,autoEquipBestRelics=E.BOSS_DROP_DEFS,E.CAVE_ENTRANCE_POS,E.CAVE_GALLERY_POS,E.CHEST_TIER_DEFS,E.PILL_BY_ID,E.R,E.SAFEZONE_SHRINE_POS,E.SHRINE_FALLBACK_POS,E.adjustTargetAvoidSectGates,E.autoEquipBestRelics
local autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots,autoSaveNearestShrine,autoUpgradeMeridians,baseCombatHealth,buildNavExcludes,canEntryBreakthrough,castSkillFast=E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots,E.autoSaveNearestShrine,E.autoUpgradeMeridians,E.baseCombatHealth,E.buildNavExcludes,E.canEntryBreakthrough,E.castSkillFast
local checkMerchantForManuals,claimAllRewards,classifyTitleTarget,collectMapChests,collectReadyBosses,combatResourcesReady,ensureCaveState,ensureCombatBuffs,ensureFlight,ensureFloatingSwordForm=E.checkMerchantForManuals,E.claimAllRewards,E.classifyTitleTarget,E.collectMapChests,E.collectReadyBosses,E.combatResourcesReady,E.ensureCaveState,E.ensureCombatBuffs,E.ensureFlight,E.ensureFloatingSwordForm
local equipBestManual,equipBestRoots,fireSwordManifestVolley,getBreakthroughInfoCached,getChar,getCombatGroundExclude,getDangerMobs,getFlightSkillId,getMobPos,getSectGateVeils=E.equipBestManual,E.equipBestRoots,E.fireSwordManifestVolley,E.getBreakthroughInfoCached,E.getChar,E.getCombatGroundExclude,E.getDangerMobs,E.getFlightSkillId,E.getMobPos,E.getSectGateVeils
local hasReadyMapChest,isBossMob,isBossSelected,isCavePos,isFallenRiftPos,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough=E.hasReadyMapChest,E.isBossMob,E.isBossSelected,E.isCavePos,E.isFallenRiftPos,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough
local isInWaterForDash,isSectBasePos,isYellowSpringsPos,leaveStation,lp,pickClearApproachPos,pickFastestStatToFarm,rayFloor,refreshSkillMeta,resolvePath=E.isInWaterForDash,E.isSectBasePos,E.isYellowSpringsPos,E.leaveStation,E.lp,E.pickClearApproachPos,E.pickFastestStatToFarm,E.rayFloor,E.refreshSkillMeta,E.resolvePath
local safeCombatGroundPos,safeRequestStreamAround,setCombatAirAim,setCombatBlock,setFlightWKey,sphereCollidable,state,stepCombatMeleeAndSkills,stopCombatBuffs,toVec3=E.safeCombatGroundPos,E.safeRequestStreamAround,E.setCombatAirAim,E.setCombatBlock,E.setFlightWKey,E.sphereCollidable,E.state,E.stepCombatMeleeAndSkills,E.stopCombatBuffs,E.toVec3
local touchLoopBeat,trainAtStation,travelTo,tryBreakthrough,tryShrineFastTravel,trySmartRespawnReturn=E.touchLoopBeat,E.trainAtStation,E.travelTo,E.tryBreakthrough,E.tryShrineFastTravel,E.trySmartRespawnReturn
local function evadeLethalBossIfNeeded(curMob,opts)if not state.running or state.evadingDanger or isInTrialOrBreakthrough()then return false end
if lp:GetAttribute("InFallenRift")==true or isInSectBaseNow()then return false end local _,hm,hrp=getChar()if not hrp or not hm or hm.Health<=0 then return false end
if isFallenRiftPos(hrp.Position)or isSectBasePos(hrp.Position)then return false end local now=os.clock()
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
"autoBlessing","autoSectFree","autoCombineMaps","autoRefineManuals","skipLowChestsAtEndgame","autoPathLaw","autoPathTurbo","autoMining","autoBuyJadePick","autoForge","autoForgeMinigame","autoBiSForge","autoJadeRefine","autoGatherForgeMats","autoSwapGearSet","autoSalvageTrash","autoBuyMerchantForgeMats","autoBuySupplies","autoGhostMarket","ghostMarketAllowDemonic","autoWinterFortune","autoSectShop",
"autoFallenRift","fallenRiftStayAfterBoss","autoSoulCultivation","soulOnlyFocusMode","soulNoclipSnap","soulDualTask","soulDualTaskPath","autoVoidTear","autoRelics","autoEvolveBloodlines","autoMendWeapon","autoBossTickets","autoSoulProj","autoBossReplays","replayYanluo","replayHeartDemon","replayLimit3","autoDiagLog",}
local function ensureBossFilterDefaults()state.bossFilter=type(state.bossFilter)=="table"and state.bossFilter or{}for _,def in ipairs(BOSS_DROP_DEFS)do
if state.bossFilter[def.mob]==nil then
state.bossFilter[def.mob]=(def.defaultOn==true)end
end
state.bisSetEnabled=type(state.bisSetEnabled)=="table"and state.bisSetEnabled or{}for _,sk in ipairs({"Combat","Fortune","Soul","Qi","Body"})do
if state.bisSetEnabled[sk]==nil then
state.bisSetEnabled[sk]=true
end
end
end
local function getSettingsFilePath()if isfolder and pcall(function()return isfolder("dex-explorer/bridge-files")end)and isfolder("dex-explorer/bridge-files")then
return "dex-explorer/bridge-files/toc_settings.json"end
if isfile and pcall(function()return isfile("dex-explorer/bridge-files/toc_auto_quest.lua")end)and isfile("dex-explorer/bridge-files/toc_auto_quest.lua")then
return "dex-explorer/bridge-files/toc_settings.json"end
return "toc_settings.json"end
local function saveUserSettings()if not writefile then return end
ensureBossFilterDefaults()state.autoNoclip=(state.noclipMode=="Always")local payload={noclipMode=state.noclipMode,qiPillChoice=state.qiPillChoice,bodyPillChoice=state.bodyPillChoice,endgameStatMode=state.endgameStatMode,endgameQiStation=state.endgameQiStation,endgameBodyStation=state.endgameBodyStation,chestFilter=state.chestFilter,chestCfgVer=state.chestCfgVer or 2,bossHuntMode=state.bossHuntMode or "Selected",bossFilter=state.bossFilter,
forgeRunePreset=state.forgeRunePreset or "Balanced",combatWeaponKind=state.combatWeaponKind or "Sword",ghostMarketBuyMode=state.ghostMarketBuyMode or "Essentials",bisSetEnabled=state.bisSetEnabled,replayDate=state.replayDate,replayCounts=state.replayCounts,}for _,k in ipairs(SETTINGS_BOOL_KEYS)do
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
if dec.ghostMarketBuyMode=="All"or dec.ghostMarketBuyMode=="Essentials"or dec.ghostMarketBuyMode=="Safe"then
state.ghostMarketBuyMode=dec.ghostMarketBuyMode
else
state.ghostMarketBuyMode=(state.ghostMarketAllowDemonic==false)and "Safe"or "Essentials"end
if type(dec.bossFilter)=="table"then
for _,def in ipairs(BOSS_DROP_DEFS)do
if type(dec.bossFilter[def.mob])=="boolean"then
state.bossFilter[def.mob]=dec.bossFilter[def.mob]end
end
end
if type(dec.bisSetEnabled)=="table"then
for _,sk in ipairs({"Combat","Fortune","Soul","Qi","Body"})do
if type(dec.bisSetEnabled[sk])=="boolean"then
state.bisSetEnabled[sk]=dec.bisSetEnabled[sk]end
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
if dec.combatWeaponKind=="Sword"or dec.combatWeaponKind=="Dagger"or dec.combatWeaponKind=="Spear"or dec.combatWeaponKind=="Greatsword"then
state.combatWeaponKind=dec.combatWeaponKind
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
local function stepCombatAirSteer(hrp,hm,pos,meleeDist,gEx,boostThresh)if not hrp or not hm or not isFlyingNow()then return false end local delta=pos-hrp.Position
 local dist3D=delta.Magnitude local flatDist=Vector2.new(delta.X,delta.Z).Magnitude local predDy=pos.Y-(hrp.Position.Y+hrp.AssemblyLinearVelocity.Y*0.12)local isBoosting=lp:GetAttribute("IsFlightBoosting")==true local bOn=boostThresh or 36 local bOff=math.max(20,bOn-12)local wantBoost=lp:GetAttribute("DangerNoBoost")~=true and(dist3D>bOn or(isBoosting and dist3D>bOff))lp:SetAttribute("FlightBoostHeld",wantBoost and true or nil)if predDy>3.4 then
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
local function fightMobs(obj,stopCond,questId)local pathFocus=obj.pathFocus local isSoulProjCombat=(lp:GetAttribute("SoulProjected")==true)leaveStation()if not isSoulProjCombat then
autoOptimizeBloodline("Combat")task.spawn(function()pcall(equipBestRoots,"Combat")pcall(equipBestManual,"Combat")pcall(autoEquipBestRelics,pathFocus and "Insight"or "DropLuck",false)local gEnvG=getgenv and getgenv().__TocEnv
if gEnvG and gEnvG.equipBestGearSet and not pathFocus then
pcall(gEnvG.equipBestGearSet,obj.gearSet or "Combat",false)end
pcall(ensureCombatBuffs,false,nil,pathFocus=="Fist",pathFocus)end)else
task.spawn(function()pcall(ensureCombatBuffs,false,nil,pathFocus=="Fist",pathFocus)end)end local mobSet={}if obj.mob then mobSet[obj.mob]=true end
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
if isSoulProjCombat then
elseif wantCave and not isInCaveNow()then local targetV=toVec3(obj.targetPosition)local deepShortcutOk=false
if targetV and targetV.X<-24250 and not isYellowSpringsPos(targetV)and state.autoFastTravel then local gEnvS=getgenv and getgenv().__TocEnv local ysDest=SHRINE_FALLBACK_POS.YellowSprings local warpedYS=false
if gEnvS and gEnvS.tryVoidTearFastTravel and gEnvS.tryVoidTearFastTravel(ysDest,stopCond)then local _,_,hW=getChar()warpedYS=hW~=nil and isYellowSpringsPos(hW.Position)elseif tryShrineFastTravel(ysDest,stopCond)then local _,_,hW=getChar()warpedYS=hW~=nil and isYellowSpringsPos(hW.Position)elseif trySmartRespawnReturn(ysDest,stopCond)then
tryShrineFastTravel(ysDest,stopCond)local _,_,hW=getChar()warpedYS=hW~=nil and isYellowSpringsPos(hW.Position)end
if warpedYS and gEnvS and gEnvS.ensureYellowSpringsState and gEnvS.ensureYellowSpringsState(false,stopCond)then local _,_,hrpS=getChar()if hrpS and isCavePos(hrpS.Position)and not isYellowSpringsPos(hrpS.Position)then
deepShortcutOk=true
end
end
end
if not deepShortcutOk then
autoSaveNearestShrine(CAVE_ENTRANCE_POS,850)if not ensureCaveState(true,stopCond)then
stopCombatBuffs()task.wait(0.8)return
end
end
elseif not wantCave and isInCaveNow()then
if not ensureCaveState(false,stopCond)then
stopCombatBuffs()task.wait(0.8)return
end
end local fallbackPos=resolveMobFallback(obj,wantCave)if not wantCave and lp:GetAttribute("InFallenRift")~=true then
autoSaveNearestShrine(fallbackPos,850)end local COMBAT_SKILLS={{id="RiftSlash",cd=10.2},{id="BonePatriarchPalm",cd=16.2},{id="AzureSword",cd=9.2},{id="QiankunSack",cd=18.2},{id="HeartDemonHarvest",cd=16.2},{id="RedPlumSnow",cd=9.2},{id="WhiteDeerTreadsSnow",cd=12.2},{id="HeavenlyThunder",cd=5.0},{id="PineFellingFist",cd=6.2},{id="DragonVeinRush",cd=5.2},{id="QiBallBarrage",cd=8.2},
{id="QiBlast",cd=lp:GetAttribute("Awakened_QiBlast")==true and 12.45 or 8.2},}if pathFocus=="Fist"then
COMBAT_SKILLS={{id="DragonVeinRush",cd=5.2},{id="PineFellingFist",cd=6.2},{id="QiBallBarrage",cd=8.2},}if state._needLawThunder then
table.insert(COMBAT_SKILLS,1,{id="HeavenlyThunder",cd=8.2})end
elseif pathFocus=="Sword"then
COMBAT_SKILLS={{id="HeavenlyThunder",cd=8.2},{id="AzureSword",cd=9.2},{id="RiftSlash",cd=10.2},}elseif pathFocus=="Dagger"or pathFocus=="Spear"or pathFocus=="Saber"then local lawNow=tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0
COMBAT_SKILLS=(lawNow<9)and{{id="HeavenlyThunder",cd=8.2}}or{}elseif state._needLawThunder or state.autoPathTurbo then
COMBAT_SKILLS={{id="HeavenlyThunder",cd=5.0},{id="DragonVeinRush",cd=5.2},{id="PineFellingFist",cd=6.2},{id="QiBallBarrage",cd=8.2},{id="AzureSword",cd=9.2},{id="RiftSlash",cd=10.2},{id="BonePatriarchPalm",cd=16.2},{id="QiBlast",cd=8.2},}end
while state.running and state.autoQuest and not stopCond()do
touchLoopBeat()if not getChar()then break end local mob=findMatchingMob(mobSet,wantCave,obj.matchFn,obj.ignoreGuardDanger,obj.scoreFn)if not mob then
fallbackPos=resolveMobFallback(obj,wantCave)or fallbackPos
state.statusText=wantCave and "Moving inside Nine Bends Grotto..."or "Waiting for mob spawn..."if fallbackPos then
travelTo(fallbackPos+Vector3.new(0,3,0),stopCond)end
task.wait(0.5)else local mHrp=mob:FindFirstChild("HumanoidRootPart")local mHum=mob:FindFirstChildOfClass("Humanoid")local _,readyHum=getChar()local bossFight=isBossMob(mob,mHum,readyHum)local ready,reason,reasonCode
if obj.ignoreReadiness==true then
ready=true
else
ready,reason,reasonCode=combatReadiness(mob,readyHum,questId)end
if not ready then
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
end local regenStart=os.clock()local regenLanded=false
while state.running and state.autoQuest and readyHum and readyHum.Health>0
and(readyHum.Health<readyHum.MaxHealth*0.85 or(not combatResourcesReady(0.25)and mHum and mHum.MaxHealth*8>readyHum.MaxHealth))and os.clock()-regenStart<6 and not stopCond()do
touchLoopBeat()if not regenLanded and isFlyingNow()then
regenLanded=true
ensureFlight(false)end
state.statusText=readyHum.Health<readyHum.MaxHealth*0.85 and "Recovering HP before fight..."or "Recovering energy before fight..."task.wait(0.3)_,readyHum=getChar()end
if not readyHum or readyHum.Health<=0 then
stopCombatBuffs()return false
end
state.statusText="Fighting "..(mob:GetAttribute("MobDisplayName")or mob.Name)autoEquipBestTitle("Combat",classifyTitleTarget(mob,bossFight))local mPosInit=getMobPos(mob)if mPosInit and mHum then
state.activeFightMob=mob local extOk,extSize=pcall(function()return mob:GetExtentsSize()end)
 local mobRad=extOk and extSize and math.clamp(math.max(extSize.X,extSize.Z)*0.42,2.5,8.5)or 3.5 local meleeDist=mobRad+(bossFight and 3.6 or(pathFocus=="Dagger"and 1.8 or 2.5))local canHoverFlight=state.autoFlight and not wantCave and(getFlightSkillId(false)=="Flight")local mobIdStr=tostring(mob:GetAttribute("MobId")or "")local hasSwordManifestKit=(lp:GetAttribute("Awakened_FloatingSword")==true)or(lp:GetAttribute("SwordManifest")==true)
or(state.skillMeta and state.skillMeta.owned and state.skillMeta.owned.FloatingSword==true)local isAerialKiteTarget=(obj.aerialKite==true)or(mobIdStr=="FallenImmortalAscendant"or mobIdStr=="AscendantBoundHeart"or mobIdStr=="FallenImmortalGeneral"or mobIdStr=="HeartDemon")local aerialKite=canHoverFlight and(pathFocus==nil)and hasSwordManifestKit and isAerialKiteTarget local attemptBaseHp,attemptMultiplier=baseCombatHealth(readyHum)
 local initEx=getCombatGroundExclude(getChar(),mob)local mobIsDragon=mob:GetAttribute("MobCombatStyle")=="Dragon"or mobIdStr=="AzureDragon"local initAir=mobIsDragon or aerialKite or(mHrp~=nil and isMobAirborne(mHrp,initEx,mob))local keepFlyInit=initAir and canHoverFlight local approachPos
if mobIsDragon then
approachPos=mPosInit
elseif aerialKite then local _,_,curR=getChar()local awayF=curR and Vector3.new(curR.Position.X-mPosInit.X,0,curR.Position.Z-mPosInit.Z)or Vector3.new(1,0,0)local awayU=awayF.Magnitude>1 and awayF.Unit or Vector3.new(1,0,0)approachPos=mPosInit+awayU*44+Vector3.new(0,28,0)elseif mHrp then local navWallEx,navGroundEx=buildNavExcludes()approachPos=pickClearApproachPos(mHrp.Position,meleeDist,navWallEx,navGroundEx,-mHrp.CFrame.LookVector)else
approachPos=mPosInit+Vector3.new(0,1.5,0)end local travelFails=0 local airHandover=false local preRespawnAt=state.lastSmartRespawnAt local _,_,initHrpChk=getChar()local shortFlatMobApproach=(not bossFight)and(not initAir)and initHrpChk~=nil
and Vector2.new(approachPos.X-initHrpChk.Position.X,approachPos.Z-initHrpChk.Position.Z).Magnitude<=82
and math.abs(approachPos.Y-initHrpChk.Position.Y)<=10 local initTravelOpts=initAir and{keepFlying=canHoverFlight,forceAirMount=true}or(shortFlatMobApproach and{noFlight=true}or nil)local initTravelOk=travelTo(approachPos,function()if(not state.respawnTeleporting and preRespawnAt==state.lastSmartRespawnAt and readyHum.Health<=0)or stopCond()or not mob.Parent or mHum.Health<=0 then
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
end,false,false,initTravelOpts)if preRespawnAt~=state.lastSmartRespawnAt then local _,freshHum=getChar()if freshHum then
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
end local postChar,_,postHrp=getChar()local postAir=mobIsDragon or aerialKite or isMobAirborne(mHrp,getCombatGroundExclude(postChar,mob),mob)if not(postAir and canHoverFlight)and isFlyingNow()then
ensureFlight(false)elseif postAir and canHoverFlight and not isFlyingNow()and postHrp then
ensureFlight(true)end
ensureCombatBuffs(true,mHum,true,pathFocus,bossFight or aerialKite,obj.preferOrigSword==true)local airLocked=mobIsDragon or aerialKite or postAir or initAir local lastAirSeenAt=os.clock()local lastLoopAirHover=false local mobFightT0=os.clock()local atkSt={lastAttack=state._meleeLastAttack or 0,lastLauncher=state._meleeLastLauncher or 0,lastHeavy=state._meleeLastHeavy or 0,lastSkill=0,mobT0=mobFightT0}local lastBuffCheck=os.clock()
 local previousHealth,previousMaxHealth=readyHum.Health,readyHum.MaxHealth local lowestBossHp,lastBossDamageAt,engaged=mHum.Health,os.clock(),false local RANGED_SKILLS=(pathFocus=="Fist")and(state._needLawThunder and{{id="HeavenlyThunder",cd=8.2},{id="QiBallBarrage",cd=8.2,range=55}}or{{id="QiBallBarrage",cd=8.2,range=55}})
or((pathFocus=="Sword")and{{id="RiftSlash",cd=10.2,range=260},{id="AzureSword",cd=9.2,range=70},{id="HeavenlyThunder",cd=8.2,range=108}}or((pathFocus=="Dagger"or pathFocus=="Spear"or pathFocus=="Saber")and((tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0)<9 and{{id="HeavenlyThunder",cd=8.2,range=108}}or{})or{{id="RiftSlash",cd=10.2,range=260},{id="HeavenlyThunder",cd=5.0,range=108},
{id="QiBlast",cd=lp:GetAttribute("Awakened_QiBlast")==true and 12.45 or 8.2,range=98},{id="BonePatriarchPalm",cd=16.2,range=88},{id="AzureSword",cd=9.2,range=70},{id="RedPlumSnow",cd=9.2,range=70},{id="QiBallBarrage",cd=8.2,range=58},{id="WhiteDeerTreadsSnow",cd=12.2,range=56},}))local function tryGoldenBell(humNow,frac,nowT,forcePosture)local posture=tonumber(lp:GetAttribute("Posture"))or 0
 local wantBell=humNow.Health<humNow.MaxHealth*frac or(forcePosture and posture>=forcePosture)if state.autoBlockParry and state.ownedGoldenBell and wantBell
and nowT-(state.lastSkillUse["GoldenBell"]or 0)>12.4 then
setCombatBlock(false)state.lastSkillUse["GoldenBell"]=nowT
task.spawn(function()pcall(function()R.RequestSkill:FireServer("GoldenBell","Start")end)task.wait(0.65)pcall(function()R.RequestSkill:FireServer("GoldenBell","Stop")end)end)end
end local function tryRangedPoke(hrpNow,mRootNow,nowT,minCd,includeThunder,allowSoulReap)if nowT-atkSt.lastSkill<minCd then return false end local dist=(hrpNow.Position-mRootNow.Position).Magnitude
 local metaR=refreshSkillMeta(false)local ownedR=metaR and metaR.owned or{}local manaGuarding=(state._manaGuardActive==true)for _,sk in ipairs(RANGED_SKILLS)do local infoR=metaR and metaR.byId and metaR.byId[sk.id]local effCd=math.max(tonumber(sk.cd)or 0,(infoR and tonumber(infoR.cooldown)or 0)+0.15)local allowedInGuard=(not manaGuarding)or(aerialKite and(sk.id=="HeavenlyThunder"or sk.id=="RiftSlash"))if ownedR[sk.id]and allowedInGuard
and(includeThunder or sk.id~="HeavenlyThunder")and(not sk.trashOnly or allowSoulReap==true)and dist<=(sk.range or 92)and nowT-(state.lastSkillUse[sk.id]or 0)>effCd then local tInst=nil
if sk.id=="SoulReap"then local standIn=mRootNow.Parent and mRootNow.Parent:FindFirstChild("ServerStandIn")tInst=(standIn and standIn:IsA("ObjectValue")and standIn.Value and standIn.Value.Parent and standIn.Value)or mRootNow
end
atkSt.lastSkill=nowT
if castSkillFast(sk.id,mRootNow.Position,tInst)then return true end
end
end
return false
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
lastBuffCheck=os.clock()ensureCombatBuffs(true,mHum,false,pathFocus,bossFight or aerialKite,obj.preferOrigSword==true)end local burst=previousMaxHealth==hum.MaxHealth and previousHealth-hum.Health or 0
previousHealth,previousMaxHealth=hum.Health,hum.MaxHealth
if burst>=hum.MaxHealth*0.18 then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"COMBAT","HEAVY_HIT",{mob=tostring(mob:GetAttribute("MobId")or mob.Name),dmgPct=math.floor((burst/math.max(1,hum.MaxHealth))*1000)/10,hpPct=math.floor((hum.Health/math.max(1,hum.MaxHealth))*1000)/10,dist=mHrp and math.floor((hrp.Position-mHrp.Position).Magnitude)or-1,blk=lp:GetAttribute("IsBlocking")==true,kite=aerialKite==true,})end
end local evMeter=tonumber(lp:GetAttribute("EvasiveMeter"))or 0
if R.Evasive and evMeter>=1 and(lp:GetAttribute("ParryStaggered")==true
or lp:GetAttribute("GuardBroken")==true or burst>=hum.MaxHealth*0.22)then
pcall(function()R.Evasive:FireServer("Use")end)end
if bossFight and mHum.Health<lowestBossHp then
lowestBossHp=mHum.Health
lastBossDamageAt=os.clock()end local stallLim=(mobIdStr=="FallenImmortalAscendant"or mobIdStr=="AscendantBoundHeart")and 45 or 25 local stalled=bossFight and engaged and(os.clock()-lastBossDamageAt>=stallLim)local lowHpThresh=bossFight and(aerialKite and 0.28 or 0.42)or 0.30 local burstThresh=bossFight and 0.38 or 0.50
if hum.Health<hum.MaxHealth*lowHpThresh
or(not aerialKite and burst>=hum.MaxHealth*burstThresh and hum.Health<hum.MaxHealth*0.68)or stalled then
setCombatAirAim(nil)if not aerialKite and isFlyingNow()then ensureFlight(false)end
setCombatBlock(false)if not stalled then tryGoldenBell(hum,1.0,os.clock())end
state.statusText=stalled and "Boss took no damage (25s) - resetting"or "Low HP - kiting & poking..."local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"COMBAT",stalled and "BOSS_STALL"or "BOSS_RETREAT",{mob=tostring(mob:GetAttribute("MobId")or mob.Name),hpPct=math.floor((hum.Health/math.max(1,hum.MaxHealth))*1000)/10,bossPct=math.floor((mHum.Health/math.max(1,mHum.MaxHealth))*1000)/10,kite=aerialKite==true,})end local gEx=getCombatGroundExclude(char,mob)if stalled then local awayDir=(hrp.Position-mHrp.Position)local flatAway=Vector3.new(awayDir.X,0,awayDir.Z)
 local dirUnit=flatAway.Magnitude>0.1 and flatAway.Unit or Vector3.new(1,0,0)local retreatPos=hrp.Position+dirUnit*44 local safePt=safeCombatGroundPos(hrp.Position,retreatPos,gEx,{char,mob})if safePt then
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
end local nearGateVeil=nil
for _,vPos in ipairs(getSectGateVeils())do local hMobG=Vector2.new(mHrp.Position.X-vPos.X,mHrp.Position.Z-vPos.Z).Magnitude
if hMobG<28 and math.abs(mHrp.Position.Y-vPos.Y)<24 then
nearGateVeil=vPos
break
end
end local gateAirKite=(nearGateVeil~=nil and canHoverFlight)local effAerialKite=aerialKite or gateAirKite local airHover=(mobIsDragon or effAerialKite or airLocked or mobAirNow)and canHoverFlight
lastLoopAirHover=airHover
if dangerous and not parryActive and not airHover then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
setCombatBlock(false)tryGoldenBell(hum,0.80,now,0.70)local delta=hrp.Position-mHrp.Position local flat=Vector3.new(delta.X,0,delta.Z)if flat.Magnitude<1 then flat=-mHrp.CFrame.LookVector end local side=Vector3.new(-flat.Z,0,flat.X).Unit local dodgeDist=(tell and tell.leapRad and(tell.leapRad+8))or 26 local dodgeDir=(flat.Unit*dodgeDist+side*math.sin(now*2.2)*10).Unit local evadeTarget=mHrp.Position+dodgeDir*dodgeDist
if state.dashSkillId=="VoidStep"and now-(state.lastSkillUse["VoidStep"]or 0)>1.7 then
castSkillFast("VoidStep",evadeTarget)end local safePt=safeCombatGroundPos(hrp.Position,evadeTarget,gEx,{char,mob})if safePt then safePt=adjustTargetAvoidSectGates(hrp.Position,safePt,false)end
if safePt and not hrp.Anchored then
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.CFrame=CFrame.lookAt(safePt,Vector3.new(mHrp.Position.X,safePt.Y,mHrp.Position.Z))end
if not bossBlocking then tryRangedPoke(hrp,mHrp,now,0.45,state._needLawThunder==true or state.autoPathTurbo==true)end
elseif parryActive and not airHover then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
hum:MoveTo(hrp.Position)hrp.AssemblyLinearVelocity=Vector3.zero local lookVec=Vector3.new(mHrp.Position.X-hrp.Position.X,0,mHrp.Position.Z-hrp.Position.Z)if lookVec.Magnitude>0.15 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(mHrp.Position.X,hrp.Position.Y,mHrp.Position.Z))end
setCombatBlock(true)tryGoldenBell(hum,0.55,now,0.75)else
setCombatBlock(false)if bossFight and not isFlyingNow()and lp:GetAttribute("IsFlightBoosting")~=true
and now-(state.lastSkillUse["SpiritualPressure"]or 0)>40.5 then local ownedSk=state.skillMeta and state.skillMeta.owned local hasDomSkill=ownedSk and(ownedSk.SoulflameDomain or ownedSk.AbsoluteZeroDomain)local domOpen=lp:GetAttribute("Skill_SoulflameDomain_Active")==true or lp:GetAttribute("Skill_AbsoluteZeroDomain_Active")==true local myQiR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0
 local mobQiR=tonumber(mob:GetAttribute("QiRealm")or mob:GetAttribute("MobQiRealm"))local spEffective=(mobQiR==nil)or(myQiR-mobQiR>=1)if spEffective and(domOpen or not hasDomSkill)then
castSkillFast("SpiritualPressure",hrp.Position)end
end local desired
if effAerialKite then local orbitAng=now*0.65 local hoverRad=gateAirKite and 30 or((mobIdStr=="AscendantBoundHeart")and 34 or 46)local hoverY=nearGateVeil and math.max(mHrp.Position.Y+26,nearGateVeil.Y+24)or(mHrp.Position.Y+28)desired=Vector3.new(mHrp.Position.X+math.cos(orbitAng)*hoverRad,hoverY,mHrp.Position.Z+math.sin(orbitAng)*hoverRad)elseif nearGateVeil then
 local outV=Vector3.new(hrp.Position.X-nearGateVeil.X,0,hrp.Position.Z-nearGateVeil.Z)if outV.Magnitude<0.2 then outV=Vector3.new(0,0,1)else outV=outV.Unit end
desired=Vector3.new(nearGateVeil.X+outV.X*30,mHrp.Position.Y,nearGateVeil.Z+outV.Z*30)elseif mobIsDragon then
desired=mHrp.Position
else
desired=(mHrp.CFrame*CFrame.new(0,0,meleeDist)).Position
end
if not airHover and not mobIsDragon and not nearGateVeil and sphereCollidable(mHrp.Position+Vector3.new(0,1.5,0),desired-mHrp.Position,0.85,gEx)then
desired=pickClearApproachPos(mHrp.Position,meleeDist,nil,nil,-mHrp.CFrame.LookVector)end local fl=(not airHover)and rayFloor(Vector3.new(desired.X,math.max(mHrp.Position.Y,hrp.Position.Y)+8,desired.Z),-28,gEx)or nil local targetY=effAerialKite and desired.Y or(airHover and mHrp.Position.Y or(fl and math.max(mHrp.Position.Y,fl.Position.Y+3)or mHrp.Position.Y))
 local pos=adjustTargetAvoidSectGates(hrp.Position,Vector3.new(desired.X,targetY,desired.Z),airHover)local distToBoss=Vector2.new(mHrp.Position.X-hrp.Position.X,mHrp.Position.Z-hrp.Position.Z).Magnitude local distToPos=(hrp.Position-pos).Magnitude local aimV=mHrp.Position-hrp.Position local distToMob3D=aimV.Magnitude local vertGap=math.abs(pos.Y-hrp.Position.Y)if airHover then
if dangerous then tryGoldenBell(hum,0.65,now)end
if not isFlyingNow()then
if aerialKite and engaged then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"COMBAT","AERIAL_KITE_DROP",{mob=mobIdStr,dist=math.floor(distToMob3D)})end
end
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
elseif isFlyingNow()then local toPosV=pos-hrp.Position local steerAim=(effAerialKite and toPosV.Magnitude>9.0)and toPosV.Unit or(distToMob3D>0.5 and aimV.Unit or nil)setCombatAirAim(steerAim)stepCombatAirSteer(hrp,hum,pos,effAerialKite and 14 or meleeDist,gEx,effAerialKite and 60 or nil)if effAerialKite then
if distToMob3D<=105 then
engaged=true
ensureFloatingSwordForm(false)local fsActiveNow=(lp:GetAttribute("SwordManifest")==true or lp:GetAttribute("Skill_FloatingSword_Active")==true)if fsActiveNow then
state._fsWasActive=true
elseif state._fsWasActive then
state._fsWasActive=false
state._fsEndedAt=now
end local fsInfoK=state.skillMeta and state.skillMeta.byId and state.skillMeta.byId.FloatingSword local fsCdK=math.max(10.5,(fsInfoK and tonumber(fsInfoK.cooldown)or 0)+0.5)local fsCdUntil=state._skillCdUntil and state._skillCdUntil["FloatingSword"]or 0
if not fsActiveNow
and now>=fsCdUntil
and now-(state._fsEndedAt or 0)>=fsCdK
and now-(state.lastSkillUse["FloatingSword"]or 0)>fsCdK then
castSkillFast("FloatingSword",mHrp.Position,mHrp)end
fireSwordManifestVolley(now,mHrp,atkSt)if not bossBlocking and lp:GetAttribute("IsFlightBoosting")~=true then
tryRangedPoke(hrp,mHrp,now,0.35,true,not bossFight)end
end
elseif lp:GetAttribute("IsFlightBoosting")~=true then
if distToMob3D<=meleeDist+14 and vertGap<=16 then
engaged=true
stepCombatMeleeAndSkills(now,mHrp,bossBlocking,bossStaggered,COMBAT_SKILLS,atkSt,bossFight,pathFocus)elseif distToMob3D<=95 and not bossBlocking then
fireSwordManifestVolley(now,mHrp,atkSt)tryRangedPoke(hrp,mHrp,now,0.45,true,not bossFight)end
end
end
elseif distToPos>52 then
setCombatAirAim(nil)if not bossBlocking and distToMob3D<=255 then local lvFar=Vector3.new(mHrp.Position.X-hrp.Position.X,0,mHrp.Position.Z-hrp.Position.Z)if lvFar.Magnitude>0.2 then
hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position+lvFar.Unit)end
if distToMob3D<=105 then fireSwordManifestVolley(now,mHrp,atkSt)end
tryRangedPoke(hrp,mHrp,now,0.30,true,not bossFight)end
if not bossFight and distToMob3D<=108 and vertGap<=18
and not sphereCollidable(hrp.Position+Vector3.new(0,2,0),mHrp.Position-hrp.Position,1.0,gEx)then
if isFlyingNow()then ensureFlight(false)end
if not isFlightBusyOrResidual(hum,hrp)and math.abs(hum.WalkSpeed-38)>0.1 then hum.WalkSpeed=38 end
hum:MoveTo(pos)else local chaseOk=travelTo(pos,function()if readyHum.Health<=0 or stopCond()or not mob.Parent or mHum.Health<=0 then return true end
if not bossBlocking then local _,_,curH=getChar()if curH and(mHrp.Position-curH.Position).Magnitude<=108 then
tryRangedPoke(curH,mHrp,os.clock(),0.45,true,not bossFight)end
end
return false
end,false,false,airHover and{forceAirMount=true}or nil)if chaseOk then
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
end
elseif nearGateVeil then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
if distToPos>4 then
if not isFlightBusyOrResidual(hum,hrp)and math.abs(hum.WalkSpeed-38)>0.1 then hum.WalkSpeed=38 end
hum:MoveTo(pos)end
if not bossBlocking and distToMob3D<=108 then
engaged=true
fireSwordManifestVolley(now,mHrp,atkSt)tryRangedPoke(hrp,mHrp,now,0.35,true,not bossFight)end
elseif distToBoss>meleeDist+(pathFocus~=nil and 3.5 or 6.0)or vertGap>10 or distToBoss<mobRad*0.85 then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
if distToPos>14 and now-(state.lastSkillUse["CombatGap"]or 0)>=1.7
and not state.combatBlocking and lp:GetAttribute("IsBlocking")~=true then local ow=state.skillMeta and state.skillMeta.owned or{}local gapId=(ow.RiftTear and(now-(state.lastSkillUse["RiftTear"]or 0)>6.2))and "RiftTear"or(not pathFocus and ow.WhiteDeerTreadsSnow and distToPos>=16 and distToPos<=54 and(now-(state.lastSkillUse["WhiteDeerTreadsSnow"]or 0)>12.2))and "WhiteDeerTreadsSnow"or(state.dashSkillId or "QiDash")
if gapId~="QiDash"or not isInWaterForDash(hum,hrp,gEx)then
state.lastSkillUse["CombatGap"]=now
castSkillFast(gapId,gapId=="WhiteDeerTreadsSnow"and mHrp.Position or pos)end
end
if not isFlightBusyOrResidual(hum,hrp)and math.abs(hum.WalkSpeed-38)>0.1 then hum.WalkSpeed=38 end
hum:MoveTo(pos)if not bossBlocking then
fireSwordManifestVolley(now,mHrp,atkSt)tryRangedPoke(hrp,mHrp,now,0.35,true,not bossFight)end
else
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
engaged=true
hrp.AssemblyLinearVelocity=Vector3.zero local snapPos=distToPos>1.8 and pos or hrp.Position local lookVec=Vector3.new(mHrp.Position.X-snapPos.X,0,mHrp.Position.Z-snapPos.Z)if lookVec.Magnitude>0.15 then
hrp.CFrame=CFrame.lookAt(snapPos,Vector3.new(mHrp.Position.X,snapPos.Y,mHrp.Position.Z))else
hrp.CFrame=CFrame.new(snapPos)end
stepCombatMeleeAndSkills(now,mHrp,bossBlocking,bossStaggered,COMBAT_SKILLS,atkSt,bossFight,pathFocus)end
end
task.wait(lastLoopAirHover and 0.03 or 0.05)end
setCombatBlock(false)state.activeFightMob=nil
if mHum.Health<=0 then local gDK=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDK then
pcall(gDK,"COMBAT","COMBAT_KILL",{mob=tostring(mob:GetAttribute("MobId")or mob.Name),sec=math.floor((os.clock()-mobFightT0)*10)/10,})end
end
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
E.ensureBossFilterDefaults,E.evadeLethalBossIfNeeded,E.fightMobs,E.huntOpBossDrops,E.loadUserSettings,E.recoverForBoss,E.saveUserSettings,E.stepCombatAirSteer=ensureBossFilterDefaults,evadeLethalBossIfNeeded,fightMobs,huntOpBossDrops,loadUserSettings,recoverForBoss,saveUserSettings,stepCombatAirSteer
