local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local CoreGui,ReplicatedStorage,RunService=game:GetService("CoreGui"),game:GetService("ReplicatedStorage"),game:GetService("RunService")
local BOSS_MAX_HP_RATIO,CAVE_ENTRANCE_POS,CHEST_TIER_DEFS,PILL_DEFS,R,autoClaimSectFree,autoCombineMapFragments,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline=E.BOSS_MAX_HP_RATIO,E.CAVE_ENTRANCE_POS,E.CHEST_TIER_DEFS,E.PILL_DEFS,E.R,E.autoClaimSectFree,E.autoCombineMapFragments,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline
local autoOptimizeRoots,autoRefineMaxedManuals,autoSaveNearestShrine,autoUpgradeMeridians,baseCombatHealth,buildNavExcludes,canEntryBreakthrough,castSkill,castSkillFast,checkMerchantForManuals=E.autoOptimizeRoots,E.autoRefineMaxedManuals,E.autoSaveNearestShrine,E.autoUpgradeMeridians,E.baseCombatHealth,E.buildNavExcludes,E.canEntryBreakthrough,E.castSkill,E.castSkillFast,E.checkMerchantForManuals
local claimAllRewards,classifyTitleTarget,clearFlightAttrs,collectMapChests,combatResourcesReady,ensureCaveState,ensureCombatBuffs,ensureFlight,ensurePillBuff,equipBestManual=E.claimAllRewards,E.classifyTitleTarget,E.clearFlightAttrs,E.collectMapChests,E.combatResourcesReady,E.ensureCaveState,E.ensureCombatBuffs,E.ensureFlight,E.ensurePillBuff,E.equipBestManual
local equipBestRoots,evadeLethalBossIfNeeded,farmStonesForManual,findMatchingMob,gatherHerbs,getBreakthroughInfoCached,getChar,getCombatGroundExclude,getFlightSkillId,getMobPos=E.equipBestRoots,E.evadeLethalBossIfNeeded,E.farmStonesForManual,E.findMatchingMob,E.gatherHerbs,E.getBreakthroughInfoCached,E.getChar,E.getCombatGroundExclude,E.getFlightSkillId,E.getMobPos
local getQuestStateCached,getUnlockedStations,hasReadyMapChest,huntOpBossDrops,isActivelyTraining,isBossMob,isCavePos,isFlightBusyOrResidual,isFlyingNow,isInCaveNow=E.getQuestStateCached,E.getUnlockedStations,E.hasReadyMapChest,E.huntOpBossDrops,E.isActivelyTraining,E.isBossMob,E.isCavePos,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow
local isInTrialOrBreakthrough,isInWaterForDash,isMobAirborne,leaveStation,loadUserSettings,lp,maybeMeasureStele,needsHeavensBlessing,pickClearApproachPos,pickFastestStatToFarm=E.isInTrialOrBreakthrough,E.isInWaterForDash,E.isMobAirborne,E.leaveStation,E.loadUserSettings,E.lp,E.maybeMeasureStele,E.needsHeavensBlessing,E.pickClearApproachPos,E.pickFastestStatToFarm
local queueBossRecovery,rayFloor,recoverForBoss,rescueIfUnderground,resolveMobFallback,resolvePath,safeCombatGroundPos,safeInvoke,safeRequestStreamAround,saveUserSettings=E.queueBossRecovery,E.rayFloor,E.recoverForBoss,E.rescueIfUnderground,E.resolveMobFallback,E.resolvePath,E.safeCombatGroundPos,E.safeInvoke,E.safeRequestStreamAround,E.saveUserSettings
local scanLiveMapChests,sendAntiAfkPulse,setCombatAirAim,setCombatBlock,shouldFarmStonesForManual,sphereCollidable,state,stepCombatAirSteer,stepCombatMeleeAndSkills,stopCombatBuffs=E.scanLiveMapChests,E.sendAntiAfkPulse,E.setCombatAirAim,E.setCombatBlock,E.shouldFarmStonesForManual,E.sphereCollidable,E.state,E.stepCombatAirSteer,E.stepCombatMeleeAndSkills,E.stopCombatBuffs
local syncAutoPausePills,talkToNpc,toVec3,touchLoopBeat,trainAtStation,trainWithTool,travelTo,triggerPrompt,tryBreakthrough,tryClaimHeavensBlessing=E.syncAutoPausePills,E.talkToNpc,E.toVec3,E.touchLoopBeat,E.trainAtStation,E.trainWithTool,E.travelTo,E.triggerPrompt,E.tryBreakthrough,E.tryClaimHeavensBlessing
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
local function fightMobs(obj,stopCond,questId)leaveStation()autoOptimizeBloodline("Combat")task.spawn(function()pcall(equipBestRoots,"Combat")pcall(equipBestManual,"Combat")pcall(ensureCombatBuffs,false)end)local mobSet={}if obj.mob then mobSet[obj.mob]=true end
for _,id in ipairs(obj.mobs or{})do mobSet[id] =true end
for _,id in ipairs(obj.variants or{})do mobSet[id] =true end local wantCave=false
if obj.markerTargetPath and tostring(obj.markerTargetPath):find("NineBendsGrotto")then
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
autoSaveNearestShrine(fallbackPos,850)end local COMBAT_SKILLS={{id="BonePatriarchPalm",cd=16.2},{id="RiftSlash",cd=10.2},{id="AzureSword",cd=9.2},{id="HeavenlyThunder",cd=8.2},{id="DragonVeinRush",cd=5.2},{id="PineFellingFist",cd=6.2},{id="QiBallBarrage",cd=8.2},{id="SoulReap",cd=20.2},{id="QiBlast",cd=2.2},}while state.running and state.autoQuest and not stopCond()do
touchLoopBeat()if not getChar()then break end local mob=findMatchingMob(mobSet,wantCave,obj.matchFn,obj.ignoreGuardDanger)if not mob then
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
ensureCombatBuffs(true,mHum,true)local airLocked=mobIsDragon or postAir or initAir local lastAirSeenAt=os.clock()local lastLoopAirHover=false local atkSt={lastAttack=0,lastLauncher=0,lastSkill=0}local lastBuffCheck=os.clock()local previousHealth,previousMaxHealth=readyHum.Health,readyHum.MaxHealth local lowestBossHp,lastBossDamageAt,engaged=mHum.Health,os.clock(),false
 local RANGED_SKILLS={{id="QiBlast",cd=2.2},{id="QiBallBarrage",cd=8.2,range=55},{id="AzureSword",cd=9.2},{id="HeavenlyThunder",cd=8.2}}local function tryGoldenBell(humNow,frac,nowT)if state.autoBlockParry and state.ownedGoldenBell and humNow.Health<humNow.MaxHealth*frac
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
and not stopCond()and mob.Parent and mHum.Health>0 do
touchLoopBeat()local char,hum,hrp=getChar()if not hrp or not hum or hum~=readyHum then
break
end
if evadeLethalBossIfNeeded(mob)then
state.activeFightMob=nil
stopCombatBuffs()return false
end
if os.clock()-lastBuffCheck>=3 then
lastBuffCheck=os.clock()ensureCombatBuffs(true,mHum)end local burst=previousMaxHealth==hum.MaxHealth and previousHealth-hum.Health or 0
previousHealth,previousMaxHealth=hum.Health,hum.MaxHealth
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
and(hrp.Position-mHrp.Position).Magnitude<=30
if kParry then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(mHrp.Position.X,hrp.Position.Y,mHrp.Position.Z))setCombatBlock(true)else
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
and(now-(state.lastParrySuccessAt or 0)>0.12)and(hrp.Position-mHrp.Position).Magnitude<=30 local dangerous=perilActive or(bossFight and not tell and(action:find("swing",1,true)or action:find("slash",1,true)or action:find("rush",1,true)or action:find("whirl",1,true)or action:find("slam",1,true)or action:find("stomp",1,true)or action:find("cleave",1,true)))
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
if not bossBlocking then tryRangedPoke(hrp,mHrp,now,0.45,false)end
elseif parryActive and not airHover then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
hrp.AssemblyLinearVelocity=Vector3.zero local lookVec=Vector3.new(mHrp.Position.X-hrp.Position.X,0,mHrp.Position.Z-hrp.Position.Z)if lookVec.Magnitude>0.15 then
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
stepCombatMeleeAndSkills(now,mHrp,bossBlocking,bossStaggered,COMBAT_SKILLS,atkSt,bossFight)elseif distToMob3D<=95 and not bossBlocking then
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
hum:MoveTo(pos)if not bossBlocking then tryRangedPoke(hrp,mHrp,now,0.45,false)end
else
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
engaged=true
hrp.AssemblyLinearVelocity=Vector3.zero local snapPos=distToPos>2.5 and pos or hrp.Position local lookVec=Vector3.new(mHrp.Position.X-snapPos.X,0,mHrp.Position.Z-snapPos.Z)if lookVec.Magnitude>0.15 then
hrp.CFrame=CFrame.lookAt(snapPos,Vector3.new(mHrp.Position.X,snapPos.Y,mHrp.Position.Z))else
hrp.CFrame=CFrame.new(snapPos)end
stepCombatMeleeAndSkills(now,mHrp,bossBlocking,bossStaggered,COMBAT_SKILLS,atkSt,bossFight)end
end
task.wait(lastLoopAirHover and 0.03 or 0.05)end
state.activeFightMob=nil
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
local function isObjComplete(obj)if obj.complete==true then return true end local target=tonumber(obj.target)or 1
 local cur=tonumber(obj.current)or 0
return cur>=target
end
local function getQuestById(qs,qid)for _,q in ipairs(qs.quests or{})do
if q.id==qid then return q end
end
return nil
end
local function processQuest(quest)local qid=quest.id
state.questText=tostring(quest.displayName or qid)if quest.status=="Available"then
if quest.npcName then
talkToNpc(quest.npcName)task.wait(0.3)local okQ,qsNow=getQuestStateCached(true)if okQ and qsNow then local qNow=getQuestById(qsNow,qid)if qNow and qNow.status=="Available"then
state.skippedQuests[qid]=os.clock()+300
end
end
end
return
end
if quest.status=="Ready"then
state.objText="Return to "..tostring(quest.npcName or "NPC")if quest.npcName then
talkToNpc(quest.npcName)else
R.QuestRewardsClaim:FireServer(qid)end
return
end local targetObj,targetIdx=nil,nil
for idx,obj in ipairs(quest.objectiveStates or{})do
if not isObjComplete(obj)then
targetObj=obj
targetIdx=idx
break
end
end
if not targetObj then
if quest.npcName then talkToNpc(quest.npcName)end
return
end
state.objText=targetObj.target~=nil
and string.format("%s (%s/%s)",tostring(targetObj.text or targetObj.objectiveType),tostring(math.floor(targetObj.current or 0)),tostring(targetObj.target))or tostring(targetObj.text or targetObj.objectiveType)local oType=targetObj.objectiveType or targetObj.type local function objDone()if not state.running or not state.autoQuest then return true end
if oType=="StatAtLeast"then local sName=targetObj.stat=="qi"and "Qi"or "Physique"local val=lp.Stats and lp.Stats:FindFirstChild(sName)and lp.Stats[sName].Value or 0
if val>=(tonumber(targetObj.target)or 0)then return true end
elseif oType=="RealmAtLeast"then local rName=(targetObj.realmType or "Physique").."Realm"local val=lp.Stats and lp.Stats:FindFirstChild(rName)and lp.Stats[rName].Value or 0
if val>=(tonumber(targetObj.target)or 0)then return true end
end
return false
end local lastPoll=0 local cachedDone=false local function pollObjDone()if objDone()then return true end
if os.clock()-lastPoll<0.45 then return cachedDone end
lastPoll=os.clock()local ok,qs=getQuestStateCached(false)if ok and qs then local q=getQuestById(qs,qid)if not q or q.status=="Completed"or q.status=="Ready"then
cachedDone=true
return true
end local o=q.objectiveStates and q.objectiveStates[targetIdx]if not o or isObjComplete(o)then
cachedDone=true
return true
end
state.objText=string.format("%s (%s/%s)",tostring(o.text),tostring(math.floor(o.current or 0)),tostring(o.target))end
return false
end
if oType=="SkillUsed"then
leaveStation()if isFlyingNow()then ensureFlight(false)end
setCombatBlock(false)state.statusText="Casting "..tostring(targetObj.skill)if not castSkill(targetObj.skill)then
task.wait(0.6)end
task.wait(0.8)elseif oType=="MeridianCleansed"then
autoUpgradeMeridians()local ok,ms=safeInvoke(R.GetMeridianState,5.5)if ok and type(ms)=="table"and(ms.meridianPoints or 0)>0 then
for mId,_ in pairs(ms.meridians or{})do
if not(ms.cleansedMeridians and ms.cleansedMeridians[mId])then
R.RequestCleanseMeridian:FireServer(mId)task.wait(0.4)break
end
end
else local altar=resolvePath(targetObj.markerTargetPath)local pr=altar and altar:FindFirstChildWhichIsA("ProximityPrompt",true)if pr then triggerPrompt(pr)end
task.wait(1)end
elseif oType=="StatAtLeast"then
trainAtStation(targetObj.stat,nil,targetObj.markerTargetPath,pollObjDone,toVec3(targetObj.targetPosition),true)elseif oType=="Trained"then
if targetObj.tool then local mi=targetObj.markerTargetPath and resolvePath(targetObj.markerTargetPath)or nil local tPos=toVec3(targetObj.targetPosition)or(mi and(mi:IsA("BasePart")and mi.Position or mi:GetPivot().Position))or nil local toolStat=(targetObj.tool=="Qi Gathering")and "Qi"or "Physique"if not targetObj.trainArea and getUnlockedStations then local bestZ=nil
for _,item in ipairs(getUnlockedStations(toolStat,nil,true))do
if item.isZone and not item.skipped then
bestZ=item
break
end
end
if bestZ and bestZ.pos then
trainWithTool(targetObj.tool,bestZ.pos,pollObjDone,bestZ,nil,true)else
trainWithTool(targetObj.tool,tPos,pollObjDone,{areaName=mi and mi.Name,mult=1},nil,true)end
else
trainWithTool(targetObj.tool,tPos,pollObjDone,(targetObj.trainArea or(mi and mi.Name))and{areaName=targetObj.trainArea or mi.Name}or nil)end
else local filter={}if targetObj.stations then
for _,s in ipairs(targetObj.stations)do filter[s] =true end
elseif targetObj.station then
filter[targetObj.station]=true
end local multi=type(targetObj.stations)=="table"and #targetObj.stations>1 local filterOrNil=next(filter)and filter or nil
trainAtStation(targetObj.stat,filterOrNil,targetObj.markerTargetPath,pollObjDone,toVec3(targetObj.targetPosition),(not filterOrNil)or multi)end
elseif oType=="MobDefeated"then
fightMobs(targetObj,pollObjDone,qid)elseif oType=="RealmAtLeast"then local rType=targetObj.realmType or "Physique"if not tryBreakthrough(rType)and not isInTrialOrBreakthrough()then local okPre,bPre=getBreakthroughInfoCached(2.0)local preEntry=okPre and bPre and bPre[rType]if preEntry and canEntryBreakthrough(preEntry)then
tryBreakthrough(rType)return
end local lastBtCheck=0 local hintPos=toVec3(targetObj.trainAtPosition or((targetObj.trainAt or targetObj.trainArea)and targetObj.targetPosition))trainAtStation(string.lower(rType),nil,nil,function()if isInTrialOrBreakthrough()or pollObjDone()then return true end
if os.clock()-lastBtCheck<1.5 then return false end
lastBtCheck=os.clock()local ok,bInfo=getBreakthroughInfoCached(3.0)local entry=ok and bInfo and bInfo[rType]return canEntryBreakthrough(entry)end,hintPos,true)tryBreakthrough(rType)end
elseif oType=="NpcSpoken"then
talkToNpc(targetObj.npcName)elseif oType=="Deed"then
if targetObj.id=="GatherHerb"then
gatherHerbs(pollObjDone)else local inst=resolvePath(targetObj.markerTargetPath)local pos=toVec3(targetObj.targetPosition)if not pos and inst then
pos=inst:IsA("BasePart")and inst.Position or inst:GetPivot().Position
end
if pos then
state.statusText="Visiting "..tostring(targetObj.text)travelTo(pos+Vector3.new(0,2,0),pollObjDone)local pr=inst and inst:FindFirstChildWhichIsA("ProximityPrompt",true)if pr then triggerPrompt(pr)end
task.wait(1.2)else
state.statusText="Missing Deed target: "..tostring(targetObj.id)task.wait(1.2)end
end
elseif oType=="ConstellationChosen"then local ok,ss=safeInvoke(R.SevenStarsAltar,5.5,"state")local sData=ok and type(ss)=="table"and(ss.state or ss)if not(sData and(sData.canChoose or sData.chosen~=nil))then local lastCheck=0
trainAtStation("qi",nil,nil,function()if pollObjDone()then return true end
if os.clock()-lastCheck<2.5 then return false end
lastCheck=os.clock()local o2,s2=safeInvoke(R.SevenStarsAltar,5.5,"state")local d2=o2 and type(s2)=="table"and(s2.state or s2)return d2 and(d2.canChoose or d2.chosen~=nil)end)ok,ss=safeInvoke(R.SevenStarsAltar,5.5,"state")sData=ok and type(ss)=="table"and(ss.state or ss)end
if sData and sData.canChoose and sData.chosen==nil then local altar=resolvePath(targetObj.markerTargetPath)local pr=altar and altar:FindFirstChildWhichIsA("ProximityPrompt",true)if pr then triggerPrompt(pr)end local okCfg,sc=pcall(function()return require(ReplicatedStorage.Modules.StarConfig)end)
 local c1=okCfg and sc and sc.Constellations and sc.Constellations[1]local cid=(type(c1)=="table"and c1.id)or c1 or "AzureDragon"safeInvoke(R.SevenStarsAltar,5.5,"choose",cid)end
task.wait(1)elseif oType=="HeartDemonDefeated"then
if lp:GetAttribute("InHeartDemonArena")==nil and not isInTrialOrBreakthrough()then local okB,bInfo=getBreakthroughInfoCached(2.0)local qiEntry=okB and type(bInfo)=="table"and bInfo.Qi or nil local qiTarget=qiEntry and tonumber(qiEntry.cost)local qiCur=(qiEntry and tonumber(qiEntry.currentAmount))or(lp.Stats and lp.Stats:FindFirstChild("Qi")and tonumber(lp.Stats.Qi.Value)or 0)
 local isQiPlace=type(targetObj.markerTargetPath)=="string"and targetObj.markerTargetPath:find("QiAreas",1,true)~=nil local needQi=(qiTarget~=nil and qiCur<qiTarget)or(qiTarget==nil and(isQiPlace or tostring(targetObj.text or ""):lower():find("hold",1,true)~=nil))if needQi then local lastQiCheck,qiDone=os.clock(),false
trainAtStation("qi",nil,nil,function()if pollObjDone()or lp:GetAttribute("InHeartDemonArena")~=nil or isInTrialOrBreakthrough()then
return true
end
if os.clock()-lastQiCheck<1.5 then return qiDone end
lastQiCheck=os.clock()if qiTarget then local qNow=lp.Stats and lp.Stats:FindFirstChild("Qi")and tonumber(lp.Stats.Qi.Value)or 0
if qNow>=qiTarget then qiDone=true;return true end
end local ok2,bi2=getBreakthroughInfoCached(3.0)local qe2=ok2 and type(bi2)=="table"and bi2.Qi or nil
if qe2 and((qe2.cost and(qe2.currentAmount or 0)>=qe2.cost)or qe2.canAttemptTribulation==true)then
qiDone=true
return true
end
return false
end,toVec3(targetObj.targetPosition),true)if pollObjDone()or lp:GetAttribute("InHeartDemonArena")~=nil or isInTrialOrBreakthrough()then return end local okPost,bPost=getBreakthroughInfoCached(0)
 local qPost=okPost and type(bPost)=="table"and bPost.Qi or nil local curAfter=(qPost and tonumber(qPost.currentAmount))or(lp.Stats and lp.Stats:FindFirstChild("Qi")and tonumber(lp.Stats.Qi.Value)or 0)local costAfter=(qPost and tonumber(qPost.cost))or qiTarget
if not costAfter or curAfter<costAfter then
return
end local okQs,qsFresh=getQuestStateCached(true)local qFresh=okQs and qsFresh and getQuestById(qsFresh,qid)local oFresh=qFresh and qFresh.objectiveStates and qFresh.objectiveStates[targetIdx]if oFresh then targetObj=oFresh end
end
end
state.statusText="Facing Heart Demon..."local markerPath=(type(targetObj.markerTargetPath)=="string"and not targetObj.markerTargetPath:find("QiAreas",1,true))and targetObj.markerTargetPath or "World1.TribulationNPCs.MahayanaElder.Interaction"local inst=resolvePath(markerPath)or resolvePath("World1.TribulationNPCs.MahayanaElder.Interaction")local pos=(markerPath==targetObj.markerTargetPath and toVec3(targetObj.targetPosition))
or(inst and(inst:IsA("BasePart")and inst.Position or inst:GetPivot().Position))local tribId=(inst and inst:GetAttribute("TribulationId"))or "Mahayana"local dlgEv=R.ShowTribulationDialogue local dlgConn=dlgEv and dlgEv.OnClientEvent:Connect(function(payload)if type(payload)=="table"and type(payload.tribulationId)=="string"then
tribId=payload.tribulationId
end
end)if pos then
travelTo(pos+Vector3.new(0,2,0),pollObjDone)end local pr=inst and inst:FindFirstChildWhichIsA("ProximityPrompt",true)if pr then
triggerPrompt(pr)task.wait(0.35)end
if dlgConn then dlgConn:Disconnect()end local fhd=R.FaceHeartDemon
if fhd and lp:GetAttribute("InHeartDemonArena")==nil then
pcall(function()fhd:FireServer(tribId)end)end local wt=os.clock()while state.running and state.autoQuest and not pollObjDone()and(lp:GetAttribute("InHeartDemonArena")~=nil or isInTrialOrBreakthrough()or os.clock()-wt<6)do
touchLoopBeat()task.wait(0.35)end
else
state.statusText="Unhandled objective: "..tostring(oType)task.wait(1.5)end
end
local function fmtMult(m)m=tonumber(m)or 1
if m>=1000000 then
return(string.format("%.1fM",m/1000000):gsub("%.0M$","M"))elseif m>=1000 then
return(string.format("%.1fK",m/1000):gsub("%.0K$","K"))end
return tostring(m)end
local function createGui()local parentGui=(gethui and gethui())or CoreGui local existing=parentGui:FindFirstChild("TocAutoQuestGui")if existing then existing:Destroy()end local sg=Instance.new("ScreenGui")sg.Name="TocAutoQuestGui"sg.ResetOnSpawn=false
sg.ZIndexBehavior=Enum.ZIndexBehavior.Sibling local okP=pcall(function()sg.Parent=parentGui end)if not okP or not sg.Parent then
parentGui=lp:WaitForChild("PlayerGui")local ex2=parentGui:FindFirstChild("TocAutoQuestGui")if ex2 then ex2:Destroy()end
sg.Parent=parentGui
end local fullW,fullH,miniH=320,520,34 local frame=Instance.new("Frame")frame.Size=UDim2.fromOffset(fullW,fullH)frame.Position=UDim2.new(0,16,0.5,-260)frame.BackgroundColor3=Color3.fromRGB(22,20,26)frame.BorderSizePixel=0
frame.Active=true
frame.Draggable=true
frame.Parent=sg
Instance.new("UICorner",frame).CornerRadius=UDim.new(0,10)local stroke=Instance.new("UIStroke",frame)stroke.Color=Color3.fromRGB(212,168,86)stroke.Thickness=1.5 local title=Instance.new("TextLabel")title.Size=UDim2.new(1,-68,0,28)title.Position=UDim2.fromOffset(10,3)title.BackgroundTransparency=1
title.Font=Enum.Font.GothamBold
title.TextSize=13
title.TextColor3=Color3.fromRGB(245,214,145)title.TextXAlignment=Enum.TextXAlignment.Left
title.Text="TOC FULL AUTO"title.Parent=frame local minBtn=Instance.new("TextButton")minBtn.Size=UDim2.fromOffset(24,24)minBtn.Position=UDim2.new(1,-56,0,5)minBtn.BackgroundColor3=Color3.fromRGB(62,60,74)minBtn.Text="-"minBtn.Font=Enum.Font.GothamBold
minBtn.TextSize=14
minBtn.TextColor3=Color3.new(1,1,1)minBtn.Parent=frame
Instance.new("UICorner",minBtn).CornerRadius=UDim.new(0,6)local closeBtn=Instance.new("TextButton")closeBtn.Size=UDim2.fromOffset(24,24)closeBtn.Position=UDim2.new(1,-28,0,5)closeBtn.BackgroundColor3=Color3.fromRGB(160,50,50)closeBtn.Text="X"closeBtn.Font=Enum.Font.GothamBold
closeBtn.TextSize=12
closeBtn.TextColor3=Color3.new(1,1,1)closeBtn.Parent=frame
Instance.new("UICorner",closeBtn).CornerRadius=UDim.new(0,6)local infoLbl=Instance.new("TextLabel")infoLbl.Size=UDim2.new(1,-16,0,62)infoLbl.Position=UDim2.fromOffset(8,34)infoLbl.BackgroundColor3=Color3.fromRGB(32,30,38)infoLbl.Font=Enum.Font.Gotham
infoLbl.TextSize=11
infoLbl.TextColor3=Color3.fromRGB(230,230,235)infoLbl.TextXAlignment=Enum.TextXAlignment.Left
infoLbl.TextYAlignment=Enum.TextYAlignment.Top
infoLbl.TextWrapped=true
infoLbl.Text="Loading..."infoLbl.Parent=frame
Instance.new("UICorner",infoLbl).CornerRadius=UDim.new(0,6)local pad=Instance.new("UIPadding",infoLbl)pad.PaddingLeft=UDim.new(0,7)pad.PaddingTop=UDim.new(0,5)pad.PaddingRight=UDim.new(0,7)local tabBar=Instance.new("Frame")tabBar.Size=UDim2.new(1,-16,0,26)tabBar.Position=UDim2.fromOffset(8,100)tabBar.BackgroundTransparency=1
tabBar.Parent=frame local tabLay=Instance.new("UIListLayout",tabBar)tabLay.FillDirection=Enum.FillDirection.Horizontal
tabLay.Padding=UDim.new(0,4)local bodyWrap=Instance.new("Frame")bodyWrap.Size=UDim2.new(1,-16,1,-138)bodyWrap.Position=UDim2.fromOffset(8,130)bodyWrap.BackgroundTransparency=1
bodyWrap.Parent=frame local tabNames={"Main","Pills","Train","Chests"}local tabButtons,tabPages={},{}local activeTab="Main"for _,tName in ipairs(tabNames)do local tb=Instance.new("TextButton")tb.Size=UDim2.new(0.25,-3,1,0)tb.Font=Enum.Font.GothamBold
tb.TextSize=11
tb.Text=tName
tb.Parent=tabBar
Instance.new("UICorner",tb).CornerRadius=UDim.new(0,6)tabButtons[tName]=tb local sf=Instance.new("ScrollingFrame")sf.Size=UDim2.fromScale(1,1)sf.BackgroundTransparency=1
sf.BorderSizePixel=0
sf.ScrollBarThickness=4
sf.ScrollBarImageColor3=Color3.fromRGB(212,168,86)sf.CanvasSize=UDim2.new(0,0,0,0)sf.AutomaticCanvasSize=Enum.AutomaticSize.Y
sf.Visible=(tName=="Main")sf.Parent=bodyWrap local lay=Instance.new("UIListLayout",sf)lay.Padding=UDim.new(0,4)lay.SortOrder=Enum.SortOrder.LayoutOrder local sp=Instance.new("UIPadding",sf)sp.PaddingRight=UDim.new(0,6)tabPages[tName]=sf
end local function clearPage(sf)for _,ch in ipairs(sf:GetChildren())do
if ch:IsA("GuiObject")then ch:Destroy()end
end
end local function mkBtn(parent,order,text,h,bg,fg,sz)local b=Instance.new("TextButton")b.LayoutOrder=order
b.Size=UDim2.new(1,0,0,h or 24)b.BackgroundColor3=bg or Color3.fromRGB(52,52,64)b.TextColor3=fg or Color3.new(1,1,1)b.Font=Enum.Font.GothamSemibold
b.TextSize=sz or 11
b.Text=text
b.Parent=parent
Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)return b
end local function mkLbl(parent,order,text,h,bg,fg,alignLeft)local l=Instance.new("TextLabel")l.LayoutOrder=order
l.Size=UDim2.new(1,0,0,h or 20)l.BackgroundColor3=bg or Color3.fromRGB(32,30,38)l.BackgroundTransparency=bg and 0 or 1
l.TextColor3=fg or Color3.fromRGB(245,214,145)l.Font=Enum.Font.GothamBold
l.TextSize=11
l.TextWrapped=true
l.TextXAlignment=alignLeft and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
l.Text=text
l.Parent=parent
if bg then Instance.new("UICorner",l).CornerRadius=UDim.new(0,6)end
return l
end local function mkRow(parent,order,h)local r=Instance.new("Frame")r.LayoutOrder=order
r.Size=UDim2.new(1,0,0,h or 24)r.BackgroundTransparency=1
r.Parent=parent local rl=Instance.new("UIListLayout",r)rl.FillDirection=Enum.FillDirection.Horizontal
rl.Padding=UDim.new(0,4)return r
end local mainRefreshers={}local function refreshMainToggles()for _,fn in ipairs(mainRefreshers)do fn()end
end local mainPage=tabPages.Main local mainOrd=0 local NOCLIP_MODES={"Smart","Always","Off"}local NOCLIP_STYLE={Smart={text="Noclip: SMART",bg=Color3.fromRGB(42,132,148)},Always={text="Noclip: ALWAYS",bg=Color3.fromRGB(184,118,38)},Off={text="Noclip: OFF",bg=Color3.fromRGB(70,70,82)},}for _,t in ipairs({{"Auto Quest","autoQuest"},{"Auto Pills","autoPills"},{"Auto Pause Pills","autoPausePills"},
{"Auto Breakthrough","autoBreakthrough"},{"Auto Buy Manuals/Pills","autoManuals"},{"Auto Apt/Roots/Gear","autoUpgrade"},{"Auto Save Spawn","autoSaveShrine"},{"Smart Respawn Return","autoRespawnReturn"},{"Fast Travel Shrines","autoFastTravel"},{"Auto Flight (High)","autoFlight"},{"Scan & Avoid","autoScanAvoid"},{"Jump & Dash Boost","autoJumpTravel"},{"Noclip Mode","noclipMode"},
{"Hunt OP Boss Drops","autoBossHunt"},{"Auto Collect Chests","autoChests"},{"Auto Block & Parry","autoBlockParry"},{"Cave Flight","autoCaveFlight"},{"Auto Heaven's Blessing","autoBlessing"},{"Auto Sect Daily (Free)","autoSectFree"},{"Auto Combine Maps","autoCombineMaps"},{"Auto Refine Manuals","autoRefineManuals"},})do
mainOrd+=1 local label,key=t[1],t[2]local btn=mkBtn(mainPage,mainOrd,"",24)local function ref()if key=="noclipMode"then local stDef=NOCLIP_STYLE[state.noclipMode]or NOCLIP_STYLE.Smart
btn.BackgroundColor3=stDef.bg
btn.Text=stDef.text
else
btn.BackgroundColor3=state[key]and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82)btn.Text=label..": "..(state[key]and "ON"or "OFF")end
end
btn.Activated:Connect(function()if key=="noclipMode"then local idx=table.find(NOCLIP_MODES,state.noclipMode)or 1
state.noclipMode=NOCLIP_MODES[(idx%#NOCLIP_MODES)+1]state.autoNoclip=(state.noclipMode=="Always")else
state[key]=not state[key]if key=="autoQuest"and not state[key]then
leaveStation()elseif key=="autoPausePills"and state[key]then
pcall(syncAutoPausePills)elseif key=="autoChests"and state[key]then
state.lastChestCheck=0
elseif key=="autoBlessing"and state[key]then
state.lastBlessingAttempt=0
elseif key=="autoSectFree"and state[key]then
state.lastSectCheck=0
elseif key=="autoCombineMaps"and state[key]then
state.lastMiscCheck=0
elseif key=="autoRefineManuals"and state[key]then
state.lastRefineCheck=0
end
end
saveUserSettings()ref()end)ref()table.insert(mainRefreshers,ref)end local function buildPillsTab(forceFetch)local pg=tabPages.Pills
clearPage(pg)if forceFetch or not state.pillInvCache or os.clock()-(state.pillInvCacheAt or 0)>=6 then local okI,invI=safeInvoke(R.GetPillInventory,4.0)if okI and type(invI)=="table"then
state.pillInvCache=invI
state.pillInvCacheAt=os.clock()end
end local owned=(state.pillInvCache and type(state.pillInvCache.owned)=="table")and state.pillInvCache.owned or{}local ab=lp:FindFirstChild("ActiveBuffs")local ord=0 local function nxt()ord+=1;return ord end local r1=mkRow(pg,nxt(),24)
 local bAP=mkBtn(r1,1,"Auto Pills: "..(state.autoPills and "ON"or "OFF"),24,state.autoPills and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bAP.Size=UDim2.new(0.5,-2,1,0)bAP.Activated:Connect(function()state.autoPills=not state.autoPills
saveUserSettings();refreshMainToggles();buildPillsTab(false)end)local bPP=mkBtn(r1,2,"Auto Pause: "..(state.autoPausePills and "ON"or "OFF"),24,state.autoPausePills and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bPP.Size=UDim2.new(0.5,-2,1,0)bPP.Activated:Connect(function()state.autoPausePills=not state.autoPausePills
if state.autoPausePills then pcall(syncAutoPausePills)end
saveUserSettings();refreshMainToggles();buildPillsTab(false)end)local bFb=mkBtn(pg,nxt(),"Fallback Auto if 0 Owned: "..(state.pillFallbackAuto and "ON"or "OFF"),24,state.pillFallbackAuto and Color3.fromRGB(165,118,42)or Color3.fromRGB(64,64,76))bFb.Activated:Connect(function()state.pillFallbackAuto=not state.pillFallbackAuto
state.lastPillCheck=0
saveUserSettings();buildPillsTab(false)end)local r2=mkRow(pg,nxt(),22)local bAllA=mkBtn(r2,1,"Reset Both: Auto",22,Color3.fromRGB(58,78,112))bAllA.Size=UDim2.new(0.5,-2,1,0)bAllA.Activated:Connect(function()state.qiPillChoice="Auto";state.bodyPillChoice="Auto";state.lastPillCheck=0
saveUserSettings()task.spawn(function()pcall(syncAutoPausePills)end)buildPillsTab(false)end)local bRef=mkBtn(r2,2,"Refresh Bag",22,Color3.fromRGB(62,60,74))bRef.Size=UDim2.new(0.5,-2,1,0)bRef.Activated:Connect(function()buildPillsTab(true)end)local function buffBadge(pid)local ch=ab and ab:FindFirstChild(pid)if not ch then return ""end local rem=tonumber(ch:GetAttribute("RemainingTime"))or 0
if rem<=0 then return ""end
return ch:GetAttribute("Paused")==true and " [PAUSED]"or " [ACTIVE]"end local function addPillSection(statCap,headerTxt,curChoice,isQi)mkLbl(pg,nxt(),headerTxt.." (Selected: "..tostring(curChoice)..")",20,nil,Color3.fromRGB(245,214,145),true)
 local aSel=(curChoice=="Auto")local bAuto=mkBtn(pg,nxt(),(aSel and "▶ "or "  ").."Auto (Smart by Realm)",24,aSel and Color3.fromRGB(52,130,82)or Color3.fromRGB(45,44,54))bAuto.TextXAlignment=Enum.TextXAlignment.Left
bAuto.Activated:Connect(function()if isQi then state.qiPillChoice="Auto"else state.bodyPillChoice="Auto"end
state.lastPillCheck=0
saveUserSettings()task.spawn(function()pcall(syncAutoPausePills)local tr,stC=isActivelyTraining()if tr and stC==statCap then pcall(ensurePillBuff,statCap,true)end
if activeTab=="Pills"and sg.Parent then buildPillsTab(false)end
end)buildPillsTab(false)end)for _,pd in ipairs(PILL_DEFS)do
if pd.stat==statCap or pd.stat=="Both"then local sel=(curChoice==pd.id)local cnt=tonumber(owned[pd.id])or 0 local bdg=buffBadge(pd.id)local txt=string.format("%s%s [%s x%s] (%d)%s",sel and "▶ "or "  ",pd.name,pd.rarity,tostring(pd.mult),cnt,bdg)local col=sel and Color3.fromRGB(52,130,82)or(bdg==" [ACTIVE]"and Color3.fromRGB(52,85,118)or Color3.fromRGB(45,44,54))
 local bp=mkBtn(pg,nxt(),txt,24,col,cnt>0 and Color3.new(1,1,1)or Color3.fromRGB(165,165,175),11)bp.TextXAlignment=Enum.TextXAlignment.Left
bp.Activated:Connect(function()if isQi then state.qiPillChoice=pd.id else state.bodyPillChoice=pd.id end
state.lastPillCheck=0
saveUserSettings()task.spawn(function()pcall(syncAutoPausePills)local tr,stC=isActivelyTraining()if tr and stC==statCap then pcall(ensurePillBuff,statCap,true)end
if activeTab=="Pills"and sg.Parent then buildPillsTab(false)end
end)buildPillsTab(false)end)end
end
end
addPillSection("Qi","Qi Training Pill:",state.qiPillChoice,true)addPillSection("Physique","Body Training Pill:",state.bodyPillChoice,false)end local function buildTrainTab()local pg=tabPages.Train
clearPage(pg)local ord=0 local function nxt()ord+=1;return ord end
mkLbl(pg,nxt(),"Endgame Training (After All Quests Done)",20,nil,Color3.fromRGB(245,214,145),true)local rMode=mkRow(pg,nxt(),26)for idxM,mInfo in ipairs({{"Auto","Auto"},{"Qi","Qi"},{"Body","Physique"}})do local lbl,modeVal=mInfo[1],mInfo[2]local sel=(state.endgameStatMode==modeVal)local mb=mkBtn(rMode,idxM,(sel and "▶ "or "")..lbl,26,sel and Color3.fromRGB(52,140,82)or Color3.fromRGB(56,55,68),nil,11)mb.Size=UDim2.new(0.333,-3,1,0)
mb.Activated:Connect(function()state.endgameStatMode=modeVal
state.endgameConfigRev=(state.endgameConfigRev or 0)+1
saveUserSettings()buildTrainTab()end)end local curSummary=string.format("Mode: %s | Qi: %s | Body: %s",tostring(state.endgameStatMode),tostring(state.endgameQiStation),tostring(state.endgameBodyStation))mkLbl(pg,nxt(),curSummary,28,Color3.fromRGB(34,33,42),Color3.fromRGB(220,220,230),false)local rAct=mkRow(pg,nxt(),22)local bRef=mkBtn(rAct,1,"Refresh Spots",22,Color3.fromRGB(62,60,74))bRef.Size=UDim2.new(0.5,-2,1,0)
bRef.Activated:Connect(function()buildTrainTab()end)local bClr=mkBtn(rAct,2,"Reset Spots: Auto Best",22,Color3.fromRGB(58,78,112))bClr.Size=UDim2.new(0.5,-2,1,0)bClr.Activated:Connect(function()state.endgameQiStation="Auto";state.endgameBodyStation="Auto"state.endgameConfigRev=(state.endgameConfigRev or 0)+1
saveUserSettings()buildTrainTab()end)local function addSpotList(statCap,titleTxt,curVal,isQi)mkLbl(pg,nxt(),titleTxt,20,nil,Color3.fromRGB(245,214,145),true)local aSel=(curVal=="Auto")local ba=mkBtn(pg,nxt(),(aSel and "▶ "or "  ").."Auto Best (Highest Unlocked)",24,aSel and Color3.fromRGB(52,130,82)or Color3.fromRGB(45,44,54))ba.TextXAlignment=Enum.TextXAlignment.Left
ba.Activated:Connect(function()if isQi then state.endgameQiStation="Auto"else state.endgameBodyStation="Auto"end
state.endgameConfigRev=(state.endgameConfigRev or 0)+1
saveUserSettings()buildTrainTab()end)local okS,list=pcall(getUnlockedStations,statCap,nil,true)if okS and type(list)=="table"then local dedup,ordered={},{}for _,st in ipairs(list)do local nm=st.areaName or st.stationType
if nm and not dedup[nm]then
dedup[nm]=st
table.insert(ordered,st)elseif nm and dedup[nm]and st.mult>(dedup[nm].mult or 0)then
dedup[nm].mult=st.mult
end
end
table.sort(ordered,function(a,b)return(a.mult or 0)>(b.mult or 0)end)for _,st in ipairs(ordered)do
 local nm=st.areaName or st.stationType local sel=(curVal==nm)local tag=st.isZone and " [Zone]"or(st.inCave and " [Cave]"or "")local txt=string.format("%s%s%s (x%s)",sel and "▶ "or "  ",tostring(nm),tag,fmtMult(st.mult))local bs=mkBtn(pg,nxt(),txt,23,sel and Color3.fromRGB(52,130,82)or Color3.fromRGB(44,43,52),nil,11)bs.TextXAlignment=Enum.TextXAlignment.Left
bs.Activated:Connect(function()if isQi then state.endgameQiStation=nm else state.endgameBodyStation=nm end
state.endgameConfigRev=(state.endgameConfigRev or 0)+1
saveUserSettings()buildTrainTab()end)end
end
end
if state.endgameStatMode~="Physique"then
addSpotList("Qi","Qi Spots (Unlocked):",state.endgameQiStation,true)end
if state.endgameStatMode~="Qi"then
addSpotList("Physique","Body Spots (Unlocked):",state.endgameBodyStation,false)end
end local function buildChestsTab()local pg=tabPages.Chests
clearPage(pg)local ord=0 local function nxt()ord+=1;return ord end local bAC=mkBtn(pg,nxt(),"Auto Collect Chests: "..(state.autoChests and "ON"or "OFF"),24,state.autoChests and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bAC.Activated:Connect(function()state.autoChests=not state.autoChests
if state.autoChests then state.lastChestCheck=0 end
saveUserSettings();refreshMainToggles();buildChestsTab()end)local isAll=(state.chestCollectAll~=false)local bMode=mkBtn(pg,nxt(),"Collection Mode: "..(isAll and "ALL CHESTS"or "CUSTOM FILTER"),24,isAll and Color3.fromRGB(52,120,150)or Color3.fromRGB(160,110,42))bMode.Activated:Connect(function()state.chestCollectAll=not isAll
state.lastChestCheck=0
saveUserSettings();buildChestsTab()end)local bGrd=mkBtn(pg,nxt(),"Include Guarded Chests (Rep): "..(state.chestIncludeGuarded~=false and "ON"or "OFF"),24,state.chestIncludeGuarded~=false and Color3.fromRGB(52,140,82)or Color3.fromRGB(125,65,65))bGrd.Activated:Connect(function()state.chestIncludeGuarded=(state.chestIncludeGuarded==false)state.lastChestCheck=0
saveUserSettings();buildChestsTab()end)local bSkipLow=mkBtn(pg,nxt(),"Skip T1-3 @ >=1Mx (Jade Cap): "..(state.skipLowChestsAtEndgame~=false and "ON"or "OFF"),24,state.skipLowChestsAtEndgame~=false and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bSkipLow.Activated:Connect(function()state.skipLowChestsAtEndgame=(state.skipLowChestsAtEndgame==false)state.lastChestCheck=0
saveUserSettings();buildChestsTab()end)local rPre=mkRow(pg,nxt(),22)local bAllOn=mkBtn(rPre,1,"All Tiers ON",22,Color3.fromRGB(58,78,112))bAllOn.Size=UDim2.new(0.34,-2,1,0)bAllOn.Activated:Connect(function()state.chestCollectAll=true
for _,def in ipairs(CHEST_TIER_DEFS)do state.chestFilter[def.key] =true end
state.lastChestCheck=0;saveUserSettings();buildChestsTab()end)local bJade=mkBtn(rPre,2,"Jade Only (T3-5)",22,Color3.fromRGB(80,105,155))bJade.Size=UDim2.new(0.36,-2,1,0)bJade.Activated:Connect(function()state.chestCollectAll=false
state.chestFilter={T1=false,T2=false,T3=true,T4=true,T5=true,Buried=false}state.lastChestCheck=0;saveUserSettings();buildChestsTab()end)local bRef=mkBtn(rPre,3,"Scan Map",22,Color3.fromRGB(62,60,74))bRef.Size=UDim2.new(0.30,-2,1,0)bRef.Activated:Connect(function()buildChestsTab()end)mkLbl(pg,nxt(),"Chest Tiers & Rarity Filter:",20,nil,Color3.fromRGB(245,214,145),true)for _,def in ipairs(CHEST_TIER_DEFS)do
 local on=isAll or(state.chestFilter and state.chestFilter[def.key]==true)local tag=isAll and "ON (All)"or(on and "ON"or "OFF")local c=def.color local fg=on and Color3.fromRGB(c[1],c[2],c[3])or Color3.fromRGB(145,145,155)local bg=on and Color3.fromRGB(40,48,52)or Color3.fromRGB(42,38,44)local bt=mkBtn(pg,nxt(),string.format("  %s  —  %s",def.label,tag),23,bg,fg,11)bt.TextXAlignment=Enum.TextXAlignment.Left
bt.Activated:Connect(function()if state.chestCollectAll~=false then
state.chestCollectAll=false
for _,d2 in ipairs(CHEST_TIER_DEFS)do
state.chestFilter[d2.key]=(d2.key~=def.key)end
else
state.chestFilter[def.key]=not(state.chestFilter[def.key]==true)end
state.lastChestCheck=0
saveUserSettings();buildChestsTab()end)end local okSc,live=pcall(scanLiveMapChests)live=(okSc and type(live)=="table")and live or{}mkLbl(pg,nxt(),string.format("Live Chests on Map (%d):",#live),20,nil,Color3.fromRGB(245,214,145),true)if #live==0 then
mkLbl(pg,nxt(),"  No active chests detected right now",22,Color3.fromRGB(32,30,38),Color3.fromRGB(170,170,180),true)else
for i =1,math.min(#live,14)do local item=live[i]local c=item.color or{200,200,200}local fg=(item.status=="Filtered Out"or item.sealedEvent)and Color3.fromRGB(155,155,165)or Color3.fromRGB(c[1],c[2],c[3])local dStr=item.dist>=0 and(tostring(item.dist).."m")or "?m"local txt=string.format(" %s | %s (%s)",item.tierLabel,item.status,dStr)mkLbl(pg,nxt(),txt,22,Color3.fromRGB(34,33,42),fg,true)end
end
end local function selectTab(name)activeTab=name
for _,tn in ipairs(tabNames)do
tabPages[tn].Visible=(tn==name)tabButtons[tn].BackgroundColor3=(tn==name)and Color3.fromRGB(212,168,86)or Color3.fromRGB(45,43,54)tabButtons[tn].TextColor3=(tn==name)and Color3.fromRGB(24,22,28)or Color3.fromRGB(230,230,235)end
if name=="Pills"then
task.spawn(buildPillsTab,false)elseif name=="Train"then
task.spawn(buildTrainTab)elseif name=="Chests"then
task.spawn(buildChestsTab)end
end
for _,tn in ipairs(tabNames)do
tabButtons[tn].Activated:Connect(function()selectTab(tn)end)end
selectTab("Main")local minimized=false
minBtn.Activated:Connect(function()minimized=not minimized
infoLbl.Visible=not minimized
tabBar.Visible=not minimized
bodyWrap.Visible=not minimized
frame.Size=UDim2.fromOffset(fullW,minimized and miniH or fullH)minBtn.Text=minimized and "+"or "-"end)closeBtn.Activated:Connect(function()if getgenv().__TocAutoQuestStop then getgenv().__TocAutoQuestStop()end
end)task.spawn(function()local lastTabRef=0
while state.running and sg.Parent do
infoLbl.Text=string.format("Quest: %s\nTask: %s\nStatus: %s",state.questText,state.objText,state.statusText)local now=os.clock()if not minimized and now-lastTabRef>=2.2 then
lastTabRef=now
if activeTab=="Chests"then
pcall(buildChestsTab)elseif activeTab=="Pills"then
pcall(buildPillsTab,false)end
end
task.wait(0.25)end
end)return sg
end
loadUserSettings()
local gui=createGui()getgenv().__TocAutoQuestStop=function()state.running=false
state.autoQuest=false
state.loopGen=(state.loopGen or 0)+1
if state._travelCleanup then pcall(state._travelCleanup)end
if state._stationStateConn then
pcall(function()state._stationStateConn:Disconnect()end)state._stationStateConn=nil
end
if getgenv().__TocActiveTravelCleanups then
for fn in pairs(getgenv().__TocActiveTravelCleanups)do
pcall(fn)end
end
if state._watchdogThread and state._watchdogThread~=coroutine.running()then
pcall(task.cancel,state._watchdogThread)end
state._watchdogThread=nil
if state._mainThread and state._mainThread~=coroutine.running()then
pcall(task.cancel,state._mainThread)end
state._mainThread=nil
state.isToolTraining=false
state.toolTrainingStat=nil
state.respawnTeleporting=false
state.comboShrineTargetId=nil
state.evadingDanger=false
if state.hurtConn then
pcall(function()state.hurtConn:Disconnect()end)state.hurtConn=nil
end
for _,c in ipairs(state.conns)do
pcall(function()c:Disconnect()end)end
pcall(function()RunService:UnbindFromRenderStep("TocFlightSteer")end)pcall(function()RunService:UnbindFromRenderStep("TocTrialFlightSteer")end)pcall(function()RunService:UnbindFromRenderStep("TocCombatFlightSteer")end)pcall(clearFlightAttrs)pcall(function()ensureFlight(false)end)pcall(leaveStation)if gui and gui.Parent then gui:Destroy()end
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.fightMobs=fightMobs
gEnv.huntOpBossDrops=huntOpBossDrops
end
end
for _,attrName in ipairs({"CurrentTrainingStation","TrainingStationState","IsBreakingThrough","InBreakthroughTrial"})do
table.insert(state.conns,lp:GetAttributeChangedSignal(attrName):Connect(function()pcall(syncAutoPausePills)end))end
local function startMainLoop()state.loopGen=(state.loopGen or 0)+1 local myGen=state.loopGen
if state._travelCleanup then pcall(state._travelCleanup)end
if state._stationStateConn then
pcall(function()state._stationStateConn:Disconnect()end)state._stationStateConn=nil
end
if getgenv().__TocActiveTravelCleanups then
for fn in pairs(getgenv().__TocActiveTravelCleanups)do
pcall(fn)end
end
if state._mainThread and state._mainThread~=coroutine.running()then
pcall(task.cancel,state._mainThread)end
state.lastLoopBeat=os.clock()state._mainThread=task.spawn(function()local function runLoopMaintenance(withStele)local maintCtx=(state.endgameStatMode=="Physique")and "Physique"or(state.endgameStatMode=="Qi"and "Qi")or(state._lastRootsCtx=="Physique"and "Physique")or "Qi"pcall(claimAllRewards)pcall(autoUpgradeMeridians)if withStele then pcall(maybeMeasureStele)end
pcall(autoEquipBestTitle,maintCtx)pcall(autoOptimizeBloodline,maintCtx)pcall(autoOptimizeAptitude)pcall(autoOptimizeRoots,false,maintCtx)pcall(checkMerchantForManuals,false)pcall(autoClaimSectFree)pcall(autoCombineMapFragments)pcall(autoRefineMaxedManuals)end
if state.autoQuest then
runLoopMaintenance(false)end
while state.running and state.loopGen==myGen do
touchLoopBeat()if not state.autoQuest then
state.statusText="Paused"task.wait(0.4)elseif state.bossRecovery then local ok,err=pcall(recoverForBoss,state.bossRecovery)if not ok then
state.statusText="Boss training error: "..tostring(err)task.wait(5)end
else
pcall(rescueIfUnderground,nil)runLoopMaintenance(true)if not state.savedShrineId then
pcall(autoSaveNearestShrine,nil,650)end
if state.autoBreakthrough and os.clock()-(state.lastAutoBtCheck or 0)>10 then
state.lastAutoBtCheck=os.clock()if not tryBreakthrough("Physique")then
tryBreakthrough("Qi")end
end local ok,qs=getQuestStateCached(false)if not ok or type(qs)~="table"then
state.statusText="Waiting for QuestState..."task.wait(1)else local nextQuest=state.bossRetryQuest and getQuestById(qs,state.bossRetryQuest)state.bossRetryQuest=nil
if nextQuest and nextQuest.status~="Active"and nextQuest.status~="Ready"then nextQuest=nil end local nowT=os.clock()local sideOrder={"SideSpiritHerbs","SideMingLetter","SideQiPilgrimage","SideDragonPeak"}local function pickMain(st,chkSkip)for _,q in ipairs(qs.quests or{})do
if q.questType=="Main"and q.status==st and(not chkSkip or(state.skippedQuests[q.id]or 0)<nowT)then
return q
end
end
end local function pickSide(sts,chkSkip)for _,sid in ipairs(sideOrder)do local sq=getQuestById(qs,sid)if sq and sts[sq.status]and(not chkSkip or(state.skippedQuests[sid]or 0)<nowT)then
return sq
end
end
end
nextQuest=nextQuest or pickMain("Ready")or pickSide({Ready=true,Active=true})or pickSide({Available=true},true)or pickMain("Active")or pickMain("Available",true)if state.autoBossHunt and not state.bossRecovery and os.clock()-(state.lastBossHunt or 0)>=90 then
state.lastBossHunt=os.clock()pcall(huntOpBossDrops)end
if state.autoChests and not state.bossRecovery and hasReadyMapChest(true)then
pcall(collectMapChests)end
if shouldFarmStonesForManual()then
pcall(farmStonesForManual)pcall(checkMerchantForManuals,false)elseif nextQuest then local okRun,err=pcall(processQuest,nextQuest)if not okRun then
state.statusText="Err: "..tostring(err)task.wait(1)end
else
state.questText="Max Farm / Endgame"state.objText="Fastest Realm & Gear Grind"maybeMeasureStele()local didBreak=tryBreakthrough("Physique")or tryBreakthrough("Qi")if not didBreak then local huntedBoss=false
if state.autoBossHunt and os.clock()-(state.lastBossHunt or 0)>90 then
state.lastBossHunt=os.clock()local huntOk,huntResult=pcall(huntOpBossDrops)huntedBoss=huntOk and huntResult==true
end
if state.autoChests and not state.bossRecovery and hasReadyMapChest(true)then
pcall(collectMapChests)end
if not huntedBoss and not state.bossRecovery then local okB,bInfo=getBreakthroughInfoCached(6.0)local statMode=state.endgameStatMode or "Auto"local statToFarm
if statMode=="Qi"then
statToFarm="qi"elseif statMode=="Physique"then
statToFarm="physique"else
statToFarm=pickFastestStatToFarm(okB and bInfo or nil)end local statCap=statToFarm=="qi"and "Qi"or "Physique"if needsHeavensBlessing(statCap)then
pcall(tryClaimHeavensBlessing,statCap)end local wantedSpot=(statToFarm=="qi")and state.endgameQiStation or state.endgameBodyStation local filterSet=nil
if wantedSpot and wantedSpot~="Auto"then local chk=getUnlockedStations(statCap,{[wantedSpot]=true})if #chk>0 then
filterSet={[wantedSpot]=true}end
end local startRev=state.endgameConfigRev or 0
state.objText=string.format("Endgame [%s]: %s (%s)",statMode,statCap,filterSet and wantedSpot or "Auto Best")trainAtStation(statToFarm,filterSet,nil,function()if not state.autoQuest then return true end
if(state.endgameConfigRev or 0)~=startRev then return true end local okC,bi=getBreakthroughInfoCached(8.0)if okC and bi then
 local sNow=workspace:GetServerTimeNow()if canEntryBreakthrough(bi.Physique,sNow)or canEntryBreakthrough(bi.Qi,sNow)then
return true
end
end
return false
end)end
end
end
end
end
touchLoopBeat()task.wait(0.25)end
end)end
state._watchdogThread=task.spawn(function()local lastAntiAfk=os.clock()while state.running do
pcall(syncAutoPausePills)if state.autoQuest and os.clock()-lastAntiAfk>=75 then
lastAntiAfk=os.clock()task.spawn(sendAntiAfkPulse)end
if state.autoQuest and state.lastLoopBeat and state.lastLoopBeat>0
and not isInTrialOrBreakthrough()and lp:GetAttribute("TrainingType")~="RootAwakening"and os.clock()-state.lastLoopBeat>=35 then
state.lastLoopBeat=os.clock()state.isToolTraining=false
state.toolTrainingStat=nil
state.combatBlocking=false
state._dismountActive=false
state.evadingDanger=false
state.respawnTeleporting=false
state.comboShrineTargetId=nil
if state._travelCleanup then state._travelCleanup()end
pcall(function()RunService:UnbindFromRenderStep("TocFlightSteer")end)pcall(function()RunService:UnbindFromRenderStep("TocCombatFlightSteer")end)pcall(clearFlightAttrs)pcall(function()ensureFlight(false)end)pcall(leaveStation)state.statusText="Watchdog: restarted stalled loop"startMainLoop()end
task.wait(0.45)end
end)startMainLoop()return "FullAutoStarted"
