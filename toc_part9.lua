local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local BOSS_MAX_HP_RATIO,CAVE_ENTRANCE_POS,R,autoEquipBestRelics,autoEquipBestTitle,autoOptimizeBloodline,autoSaveNearestShrine,autoUpgradeMeridians,baseCombatHealth,buildNavExcludes=E.BOSS_MAX_HP_RATIO,E.CAVE_ENTRANCE_POS,E.R,E.autoEquipBestRelics,E.autoEquipBestTitle,E.autoOptimizeBloodline,E.autoSaveNearestShrine,E.autoUpgradeMeridians,E.baseCombatHealth,E.buildNavExcludes
local canEntryBreakthrough,castSkill,castSkillFast,classifyTitleTarget,combatResourcesReady,ensureCaveState,ensureCombatBuffs,ensureFlight,ensureFloatingSwordForm,equipBestManual=E.canEntryBreakthrough,E.castSkill,E.castSkillFast,E.classifyTitleTarget,E.combatResourcesReady,E.ensureCaveState,E.ensureCombatBuffs,E.ensureFlight,E.ensureFloatingSwordForm,E.equipBestManual
local equipBestRoots,evadeLethalBossIfNeeded,findMatchingMob,fireSwordManifestVolley,gatherHerbs,getBreakthroughInfoCached,getChar,getCombatGroundExclude,getFlightSkillId,getMobPos=E.equipBestRoots,E.evadeLethalBossIfNeeded,E.findMatchingMob,E.fireSwordManifestVolley,E.gatherHerbs,E.getBreakthroughInfoCached,E.getChar,E.getCombatGroundExclude,E.getFlightSkillId,E.getMobPos
local getQuestStateCached,getUnlockedStations,hasReadyMapChest,hasReadyOpBossHunt,isBossMob,isCavePos,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInTrialOrBreakthrough=E.getQuestStateCached,E.getUnlockedStations,E.hasReadyMapChest,E.hasReadyOpBossHunt,E.isBossMob,E.isCavePos,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough
local isInWaterForDash,isYellowSpringsPos,leaveStation,lp,pickClearApproachPos,queueBossRecovery,rayFloor,refreshSkillMeta,resolveMobFallback,resolvePath=E.isInWaterForDash,E.isYellowSpringsPos,E.leaveStation,E.lp,E.pickClearApproachPos,E.queueBossRecovery,E.rayFloor,E.refreshSkillMeta,E.resolveMobFallback,E.resolvePath
local safeCombatGroundPos,safeInvoke,safeRequestStreamAround,setCombatAirAim,setCombatBlock,setFlightWKey,sphereCollidable,state,stepCombatMeleeAndSkills,stopCombatBuffs=E.safeCombatGroundPos,E.safeInvoke,E.safeRequestStreamAround,E.setCombatAirAim,E.setCombatBlock,E.setFlightWKey,E.sphereCollidable,E.state,E.stepCombatMeleeAndSkills,E.stopCombatBuffs
local talkToNpc,toVec3,touchLoopBeat,trainAtStation,trainWithTool,travelTo,triggerPrompt,tryBreakthrough=E.talkToNpc,E.toVec3,E.touchLoopBeat,E.trainAtStation,E.trainWithTool,E.travelTo,E.triggerPrompt,E.tryBreakthrough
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
local function fightMobs(obj,stopCond,questId)local pathFocus=obj.pathFocus
leaveStation()autoOptimizeBloodline("Combat")task.spawn(function()pcall(equipBestRoots,"Combat")pcall(equipBestManual,"Combat")pcall(autoEquipBestRelics,pathFocus and "Insight"or "DropLuck",false)local gEnvG=getgenv and getgenv().__TocEnv
if gEnvG and gEnvG.equipBestGearSet and not pathFocus then
pcall(gEnvG.equipBestGearSet,obj.gearSet or "Combat",false)end
pcall(ensureCombatBuffs,false,nil,pathFocus=="Fist",pathFocus)end)local mobSet={}if obj.mob then mobSet[obj.mob]=true end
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
if wantCave and not isInCaveNow()then local targetV=toVec3(obj.targetPosition)local deepShortcutOk=false
if targetV and targetV.X<-24250 and not isYellowSpringsPos(targetV)and state.autoFastTravel then local gEnvS=getgenv and getgenv().__TocEnv
if gEnvS and gEnvS.ensureYellowSpringsState then
if gEnvS.ensureYellowSpringsState(true,stopCond)and gEnvS.ensureYellowSpringsState(false,stopCond)then local _,_,hrpS=getChar()if hrpS and isCavePos(hrpS.Position)and not isYellowSpringsPos(hrpS.Position)then
deepShortcutOk=true
end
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
autoSaveNearestShrine(fallbackPos,850)end local COMBAT_SKILLS={{id="RiftSlash",cd=10.2},{id="BonePatriarchPalm",cd=16.2},{id="AzureSword",cd=9.2},{id="QiankunSack",cd=18.2},{id="HeartDemonHarvest",cd=16.2},{id="RedPlumSnow",cd=9.2},{id="WhiteDeerTreadsSnow",cd=12.2},{id="HeavenlyThunder",cd=5.0},{id="PineFellingFist",cd=6.2},{id="DragonVeinRush",cd=5.2},{id="QiBallBarrage",cd=8.2},{id="SoulReap",cd=20.2},{id="QiBlast",cd=2.2},}
if pathFocus=="Fist"then
COMBAT_SKILLS={{id="DragonVeinRush",cd=5.2},{id="PineFellingFist",cd=6.2},{id="QiBallBarrage",cd=8.2},}if state._needLawThunder then
table.insert(COMBAT_SKILLS,1,{id="HeavenlyThunder",cd=8.2})end
elseif pathFocus=="Sword"then
COMBAT_SKILLS={{id="HeavenlyThunder",cd=8.2},{id="AzureSword",cd=9.2},{id="RiftSlash",cd=10.2},}elseif pathFocus=="Dagger"or pathFocus=="Spear"or pathFocus=="Saber"then local lawNow=tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0
COMBAT_SKILLS=(lawNow<9)and{{id="HeavenlyThunder",cd=8.2}}or{}elseif state._needLawThunder or state.autoPathTurbo then
COMBAT_SKILLS={{id="HeavenlyThunder",cd=5.0},{id="DragonVeinRush",cd=5.2},{id="PineFellingFist",cd=6.2},{id="QiBallBarrage",cd=8.2},{id="AzureSword",cd=9.2},{id="RiftSlash",cd=10.2},{id="BonePatriarchPalm",cd=16.2},{id="SoulReap",cd=20.2},{id="QiBlast",cd=2.2},}end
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
 local mobRad=extOk and extSize and math.clamp(math.max(extSize.X,extSize.Z)*0.42,2.5,8.5)or 3.5 local meleeDist=mobRad+(bossFight and 3.8 or 2.8)local canHoverFlight=state.autoFlight and not wantCave and(getFlightSkillId(false)=="Flight")local mobIdStr=tostring(mob:GetAttribute("MobId")or "")local hasSwordManifestKit=(lp:GetAttribute("Awakened_FloatingSword")==true)or(lp:GetAttribute("SwordManifest")==true)
or(state.skillMeta and state.skillMeta.owned and state.skillMeta.owned.FloatingSword==true)local isAerialKiteTarget=(obj.aerialKite==true)or(mobIdStr=="FallenImmortalAscendant"or mobIdStr=="AscendantBoundHeart"or mobIdStr=="FallenImmortalGeneral"or mobIdStr=="HeartDemon")local aerialKite=canHoverFlight and(pathFocus==nil)and hasSwordManifestKit and isAerialKiteTarget local attemptBaseHp,attemptMultiplier=baseCombatHealth(readyHum)
 local initEx=getCombatGroundExclude(getChar(),mob)local mobIsDragon=mob:GetAttribute("MobCombatStyle")=="Dragon"or mobIdStr=="AzureDragon"local initAir=mobIsDragon or aerialKite or(mHrp~=nil and isMobAirborne(mHrp,initEx,mob))local keepFlyInit=initAir and canHoverFlight local approachPos
if mobIsDragon then
approachPos=mPosInit
elseif aerialKite then local _,_,curR=getChar()local awayF=curR and Vector3.new(curR.Position.X-mPosInit.X,0,curR.Position.Z-mPosInit.Z)or Vector3.new(1,0,0)local awayU=awayF.Magnitude>1 and awayF.Unit or Vector3.new(1,0,0)approachPos=mPosInit+awayU*44+Vector3.new(0,28,0)elseif mHrp then local navWallEx,navGroundEx=buildNavExcludes()approachPos=pickClearApproachPos(mHrp.Position,meleeDist,navWallEx,navGroundEx,-mHrp.CFrame.LookVector)else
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
end local postChar,_,postHrp=getChar()local postAir=mobIsDragon or aerialKite or isMobAirborne(mHrp,getCombatGroundExclude(postChar,mob),mob)if not(postAir and canHoverFlight)and isFlyingNow()then
ensureFlight(false)elseif postAir and canHoverFlight and not isFlyingNow()and postHrp then
ensureFlight(true)end
ensureCombatBuffs(true,mHum,true,pathFocus,bossFight or aerialKite,obj.preferOrigSword==true)local airLocked=mobIsDragon or aerialKite or postAir or initAir local lastAirSeenAt=os.clock()local lastLoopAirHover=false local atkSt={lastAttack=0,lastLauncher=0,lastHeavy=0,lastSkill=0}local lastBuffCheck=os.clock()local previousHealth,previousMaxHealth=readyHum.Health,readyHum.MaxHealth
 local lowestBossHp,lastBossDamageAt,engaged=mHum.Health,os.clock(),false local RANGED_SKILLS=(pathFocus=="Fist")and(state._needLawThunder and{{id="HeavenlyThunder",cd=8.2},{id="QiBallBarrage",cd=8.2,range=55}}or{{id="QiBallBarrage",cd=8.2,range=55}})or((pathFocus=="Sword")and{{id="RiftSlash",cd=10.2,range=260},{id="AzureSword",cd=9.2,range=70},{id="HeavenlyThunder",cd=8.2,range=108}}
or((pathFocus=="Dagger"or pathFocus=="Spear"or pathFocus=="Saber")and((tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0)<9 and{{id="HeavenlyThunder",cd=8.2,range=108}}or{})or{{id="RiftSlash",cd=10.2,range=260},{id="SoulReap",cd=8.2,range=120,trashOnly=true},{id="HeavenlyThunder",cd=5.0,range=108},{id="QiBlast",cd=5.2,range=98},{id="BonePatriarchPalm",cd=16.2,range=88},{id="AzureSword",cd=9.2,range=70},{id="RedPlumSnow",cd=9.2,range=70},
{id="QiBallBarrage",cd=8.2,range=58},{id="WhiteDeerTreadsSnow",cd=12.2,range=56},}))local function tryGoldenBell(humNow,frac,nowT,forcePosture)local posture=tonumber(lp:GetAttribute("Posture"))or 0 local wantBell=humNow.Health<humNow.MaxHealth*frac or(forcePosture and posture>=forcePosture)if state.autoBlockParry and state.ownedGoldenBell and wantBell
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
end local airHover=(mobIsDragon or aerialKite or airLocked or mobAirNow)and canHoverFlight
lastLoopAirHover=airHover
if dangerous and not parryActive and not airHover then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
setCombatBlock(false)tryGoldenBell(hum,0.80,now,0.70)local delta=hrp.Position-mHrp.Position local flat=Vector3.new(delta.X,0,delta.Z)if flat.Magnitude<1 then flat=-mHrp.CFrame.LookVector end local side=Vector3.new(-flat.Z,0,flat.X).Unit local dodgeDist=(tell and tell.leapRad and(tell.leapRad+8))or 26 local dodgeDir=(flat.Unit*dodgeDist+side*math.sin(now*2.2)*10).Unit local evadeTarget=mHrp.Position+dodgeDir*dodgeDist
if state.dashSkillId=="VoidStep"and now-(state.lastSkillUse["VoidStep"]or 0)>1.7 then
castSkillFast("VoidStep",evadeTarget)end local safePt=safeCombatGroundPos(hrp.Position,evadeTarget,gEx,{char,mob})if safePt and not hrp.Anchored then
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
if aerialKite then local orbitAng=now*0.65 local hoverRad=(mobIdStr=="AscendantBoundHeart")and 34 or 46
desired=mHrp.Position+Vector3.new(math.cos(orbitAng)*hoverRad,28,math.sin(orbitAng)*hoverRad)elseif mobIsDragon then
desired=mHrp.Position
else
desired=(mHrp.CFrame*CFrame.new(0,0,meleeDist)).Position
end
if not airHover and not mobIsDragon and sphereCollidable(mHrp.Position+Vector3.new(0,1.5,0),desired-mHrp.Position,0.85,gEx)then
desired=pickClearApproachPos(mHrp.Position,meleeDist,nil,nil,-mHrp.CFrame.LookVector)end local fl=(not airHover)and rayFloor(Vector3.new(desired.X,math.max(mHrp.Position.Y,hrp.Position.Y)+8,desired.Z),-28,gEx)or nil local targetY=aerialKite and desired.Y or(airHover and mHrp.Position.Y or(fl and math.max(mHrp.Position.Y,fl.Position.Y+3)or mHrp.Position.Y))local pos=Vector3.new(desired.X,targetY,desired.Z)
 local distToBoss=Vector2.new(mHrp.Position.X-hrp.Position.X,mHrp.Position.Z-hrp.Position.Z).Magnitude local distToPos=(hrp.Position-pos).Magnitude local aimV=mHrp.Position-hrp.Position local distToMob3D=aimV.Magnitude local vertGap=math.abs(pos.Y-hrp.Position.Y)if airHover then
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
elseif isFlyingNow()then local toPosV=pos-hrp.Position local steerAim=(aerialKite and toPosV.Magnitude>9.0)and toPosV.Unit or(distToMob3D>0.5 and aimV.Unit or nil)setCombatAirAim(steerAim)stepCombatAirSteer(hrp,hum,pos,aerialKite and 14 or meleeDist,gEx,aerialKite and 60 or nil)if aerialKite then
if distToMob3D<=105 then
engaged=true
ensureFloatingSwordForm(false)local fsInfoK=state.skillMeta and state.skillMeta.byId and state.skillMeta.byId.FloatingSword local fsCdK=math.max(4.5,(fsInfoK and tonumber(fsInfoK.cooldown)or 0)+0.25)if lp:GetAttribute("SwordManifest")~=true and lp:GetAttribute("Skill_FloatingSword_Active")~=true
and now-(state.lastSkillUse["FloatingSword"]or 0)>fsCdK then
castSkillFast("FloatingSword",mHrp.Position,mHrp)end
fireSwordManifestVolley(now,mHrp,atkSt)if not bossBlocking and lp:GetAttribute("IsFlightBoosting")~=true then
tryRangedPoke(hrp,mHrp,now,0.35,true,false)end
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
elseif distToBoss>meleeDist+7 or vertGap>10 or distToBoss<mobRad*0.85 then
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
end local gEnv=getgenv and getgenv().__TocEnv
if gEnv and gEnv.autoUpgradePathsAndLaws then
pcall(gEnv.autoUpgradePathsAndLaws,false)end local statFull=preEntry and(tonumber(preEntry.percent)or 0)>=1 local gateBlocked=(rType=="Qi"and state._needLooseGate)or(rType=="Physique"and state._needUndyingGate)if statFull and gateBlocked then
pcall(autoUpgradeMeridians)local didGate=false
if gEnv and gEnv.grindPathAndLaw then local okG,resG=pcall(gEnv.grindPathAndLaw)didGate=okG and resG==true
end
if not didGate then
if state.autoMining and gEnv and gEnv.runAutoMining and os.clock()-(state.lastMiningCheck or 0)>=300 then
state.lastMiningCheck=os.clock()pcall(gEnv.runAutoMining,3,1)elseif state.autoForge and gEnv and gEnv.runForgeUpgradeCycle and(state._wearUrgent~=nil or os.clock()-(state.lastForgeCheck or 0)>=300)then
state.lastForgeCheck=os.clock()pcall(gEnv.runForgeUpgradeCycle)else
task.wait(0.8)end
end
return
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
local SMITHY_DOOR_POS=Vector3.new(-1724.1,92.0,-577.2)
local SMITHY_EXIT_POS=Vector3.new(-1726.0,-158.0,-3987.6)
local SMITHY_PICK_POS=Vector3.new(-1740.6,-155.6,-4028.6)
local SMITHY_FURNACE_POS=Vector3.new(-1760.2,-159.9,-4013.4)
local SMITHY_ANVIL_POS=Vector3.new(-1753.4,-159.3,-4007.7)
local VEIN_ZONE_ANCHORS={Vector3.new(-24471,512,82),Vector3.new(-24541,518,971),Vector3.new(-24733,512,1114),Vector3.new(-23342,551,345),Vector3.new(-23841,600,3),Vector3.new(-25380,524,703),}
local function isInSmithyNow()local _,_,hrp=getChar()return hrp~=nil and hrp.Position.Z<-3000 and hrp.Position.X>-5000
end
local function findSmithyPrompt(kind)local buildings=workspace:FindFirstChild("Map")and workspace.Map:FindFirstChild("Buildings")if kind=="Enter"then
if buildings then
for _,d in ipairs(buildings:GetDescendants())do
if d.Name=="SmithyDoorPrompt"and d:IsA("ProximityPrompt")then
return d
end
end
end
return nil
end local sm=workspace:FindFirstChild("StudioOnly_Smithy")if not sm then return nil end
if kind=="Leave"then
for _,d in ipairs(sm:GetDescendants())do
if d.Name=="SmithyDoorPrompt"and d:IsA("ProximityPrompt")then return d end
end
elseif kind=="Pick"then
for _,d in ipairs(sm:GetDescendants())do
if d:IsA("ProximityPrompt")and d.Name=="BuyPick"then return d end
end
elseif kind=="Furnace"then local h=sm:FindFirstChild("Hearth")return h and h:FindFirstChild("ForgePrompt",true)elseif kind=="Anvil"then
 local st=sm:FindFirstChild("Station")return st and st:FindFirstChild("ForgePrompt",true)end
return nil
end
local function ensureSmithyState(wantInside)if lp:GetAttribute("InFallenRift")==true then return false end local _,_,hrp=getChar()if not hrp then return false end local currentlyInside=isInSmithyNow()if currentlyInside==wantInside then return true end
leaveStation()if wantInside then
if isInCaveNow()then
if not ensureCaveState(false)then return false end
end
state.statusText="Heading to Blacksmith Gan's Smithy..."if not travelTo(SMITHY_DOOR_POS+Vector3.new(0,1.5,4))then return false end local pr=findSmithyPrompt("Enter")if pr then
triggerPrompt(pr)end local wt=os.clock()while os.clock()-wt<5 and state.running and not isInSmithyNow()do
task.wait(0.1)end
return isInSmithyNow()else
state.statusText="Leaving Blacksmith Gan's Smithy..."travelTo(SMITHY_EXIT_POS+Vector3.new(0,1.5,0))local pr=findSmithyPrompt("Leave")if pr then
triggerPrompt(pr)end local wt=os.clock()while os.clock()-wt<5 and state.running and isInSmithyNow()do
task.wait(0.1)end
return not isInSmithyNow()end
end
local function unpackRemoteOk(invokeOk,...)if not invokeOk then return false,nil,nil,nil end local argc=select("#",...)
 local r1=select(1,...)local tbl1,tbl2,msg=nil,nil,nil
for i =1,argc do local v=select(i,...)if type(v)=="table"then
if tbl1==nil then tbl1=v elseif tbl2==nil then tbl2=v end
elseif type(v)=="string"and #v>0 and msg==nil then
msg=v
end
end local success=(r1==true)or(type(r1)=="table")return success,tbl1,msg,tbl2
end
local function isFullForgeSnap(t)return type(t)=="table"and(type(t.materials)=="table"or type(t.items)=="table"or type(t.masteries)=="table")end
local function pickForgeSnap(t1,t2)if isFullForgeSnap(t2)then return t2 end
if isFullForgeSnap(t1)then return t1 end
return nil
end
local function getUpdate1Snapshot(forceFetch)local now=os.clock()if not forceFetch and state._u1Snap and(now-state._u1Snap.at<8)then
return state._u1Snap
end
if(forceFetch or not isFullForgeSnap(state._forgeSnap))and R.ForgeRequest then local okF,t1,_,t2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"GetState"))local fullF=pickForgeSnap(t1,t2)if okF and fullF then state._forgeSnap=fullF end
end
if(forceFetch or not state._pathSnap)and R.PathRequest then local okA,artsT=unpackRemoteOk(safeInvoke(R.PathRequest,4.5,"GetArts"))local okE,evoT=unpackRemoteOk(safeInvoke(R.PathRequest,4.5,"GetEvolution"))state._pathSnap=state._pathSnap or{at=now}if okA and type(artsT)=="table"then state._pathSnap.arts=artsT end
if okE and type(evoT)=="table"then state._pathSnap.evo=evoT end
end local snap={at=now,fistLv=tonumber(lp:GetAttribute("PathLevel_Fist"))or 0,lawThunderLv=tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0,lawThunderComp=tonumber(lp:GetAttribute("LawComp_Thunder"))or 0,miningLv=1,forgingLv=1,relicsOwned=0,awakenDone=0,evoDone=0,soulStage=tonumber(lp:GetAttribute("SoulStage"))or 1,winterPetals=tonumber(lp:GetAttribute("WinterPetals"))or 0,
jade=(lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value))or tonumber(lp:GetAttribute("Jade"))or 0,gates=state._pathSnap and state._pathSnap.depth and state._pathSnap.depth.gates or nil,arts=state._pathSnap and state._pathSnap.arts or nil,evo=state._pathSnap and state._pathSnap.evo or nil,forge=state._forgeSnap,mining=state._miningSnap,}local relAttr=lp:GetAttribute("RelicsOwned")
if type(relAttr)=="string"and #relAttr>0 then local rCnt=0
for id in string.gmatch(relAttr,"[^,%s]+")do
if #id>0 then rCnt+=1 end
end
snap.relicsOwned=rCnt
else local rcMod=ReplicatedStorage:FindFirstChild("Modules")and ReplicatedStorage.Modules:FindFirstChild("RelicConfig")if rcMod then local okR,rc=pcall(require,rcMod)if okR and type(rc)=="table"and type(rc.ownedIds)=="function"then local okO,ids=pcall(rc.ownedIds,lp)if okO and type(ids)=="table"then snap.relicsOwned=#ids end
end
end
end
if type(snap.arts)=="table"then
for _,v in pairs(snap.arts)do
if type(v)=="table"and v.awakened then snap.awakenDone+=1 end
end
end
if type(snap.evo)=="table"and type(snap.evo.lines)=="table"then
for _,v in pairs(snap.evo.lines)do
if type(v)=="table"and v.evolved then snap.evoDone+=1 end
end
end
if type(snap.forge)=="table"and type(snap.forge.masteries)=="table"then
for _,m in ipairs(snap.forge.masteries)do
if m.id=="Forging"then snap.forgingLv=tonumber(m.level)or 1
elseif m.id=="Mining"then snap.miningLv=tonumber(m.level)or 1 end
end
end
state._u1Snap=snap
return snap
end
local function isGateCleared(gatesTbl,gateKey)if type(gatesTbl)~="table"or type(gatesTbl[gateKey])~="table"then return false end
for _,req in ipairs(gatesTbl[gateKey])do
if req.ok~=true then return false end
end
return true
end
local function autoUpgradePathsAndLaws(force)if not state.autoPathLaw or isInTrialOrBreakthrough()then return false end local now=os.clock()if not force and now-(state.lastPathCheck or 0)<12 then return false end
state.lastPathCheck=now
if not R.PathRequest then return false end local okD,depthTbl=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"GetDepth"))
 local okA,artsTbl=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"GetArts"))local okE,evoTbl=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"GetEvolution"))state._pathSnap={at=now,depth=(okD and type(depthTbl)=="table")and depthTbl or(state._pathSnap and state._pathSnap.depth),arts=(okA and type(artsTbl)=="table")and artsTbl or(state._pathSnap and state._pathSnap.arts),
evo=(okE and type(evoTbl)=="table")and evoTbl or(state._pathSnap and state._pathSnap.evo),}local dTbl=state._pathSnap.depth local qR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0 local pR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("PhysiqueRealm")and tonumber(lp.Stats.PhysiqueRealm.Value)or 0 local gates=dTbl and dTbl.gates
state._needLooseGate=(qR==10)and not isGateCleared(gates,"LooseImmortal")state._needUndyingGate=(pR==10)and not isGateCleared(gates,"UndyingBody")state._needLawThunder=(tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0)<3 and(qR>=10 or state.autoPathTurbo)local didAct=false local pMod=ReplicatedStorage:FindFirstChild("Paths")local pcReq=pMod and pMod:FindFirstChild("PathConfig")local okPC,PC=pcall(function()return pcReq and require(pcReq)end)
if okPC and type(PC)=="table"then
for _,pDef in ipairs(PC.Paths or{})do local pid=pDef.id local curStage=tonumber(lp:GetAttribute("PathStage_"..pid))or 0 local maxStage=tonumber(PC.MaxStage)or(PC.Stages and #PC.Stages)or 6 local insight=tonumber(lp:GetAttribute("PathInsight_"..pid))or 0 local wins=tonumber(lp:GetAttribute("PathWins_"..pid))or 0 local duels=tonumber(lp:GetAttribute("PathDuels_"..pid))or 0 local realm=tonumber(lp:GetAttribute("PathRealm"))or qR
 local nxtStg=(curStage<maxStage and PC.Stages)and PC.Stages[curStage+1]or nil
if type(nxtStg)=="table"then local needIns=(PC.stageInsight and tonumber(PC.stageInsight(curStage+1)))or tonumber(nxtStg.insight)or 99999999 local needWins=tonumber(nxtStg.victories)or 0 local needDuels=tonumber(nxtStg.duels)or 0 local needRealm=tonumber(nxtStg.realm)or 0 local needBodyR=tonumber(nxtStg.bodyRealm)or 0
if insight>=needIns and wins>=needWins and duels>=needDuels and realm>=needRealm and pR>=needBodyR then local okB=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"Breakthrough",pid))if okB then
didAct=true
state.statusText=string.format("Path Stage %d: %s",curStage+1,tostring(pDef.name or pid))task.wait(0.25)end
end
end
end
end
if type(state._pathSnap.arts)=="table"then
for sid,info in pairs(state._pathSnap.arts)do
if type(info)=="table"and info.owned then
if not info.awakened and(tonumber(info.level)or 0)>=50 and(tonumber(info.wins)or 0)>=100 then local okAw=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"Awaken",sid))if okAw then
didAct=true
state.statusText="Awakened Skill: "..tostring(sid)task.wait(0.25)end
elseif info.awakened and info.formOff==true then
safeInvoke(R.PathRequest,5.5,"SetForm",{skill=sid,on=true})end
end
end
end local eTbl=state._pathSnap.evo
if type(eTbl)=="table"and eTbl.active and type(eTbl.lines)=="table"then local ln=eTbl.lines[eTbl.active]if type(ln)=="table"and ln.owned and not ln.evolved
and(tonumber(ln.purity)or 0)>=60 and(tonumber(ln.hunts)or 0)>=150
and(tonumber(ln.essence)or 0)>=(tonumber(ln.cost)or 9999)then local okEv=unpackRemoteOk(safeInvoke(R.PathRequest,5.5,"Evolve",nil))if okEv then
didAct=true
state.statusText="Evolved Bloodline: "..tostring(eTbl.active)task.wait(0.25)end
end
end
if didAct then
task.spawn(autoUpgradeMeridians)getUpdate1Snapshot(true)end
return didAct
end
local function findFastPathMobCluster()local _,myHum,myHrp=getChar()if not myHum or myHum.Health<=0 then return nil end local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")if not am then return nil end local statsF=lp:FindFirstChild("Stats")
 local qR=statsF and statsF:FindFirstChild("QiRealm")and tonumber(statsF.QiRealm.Value)or 0 local pR=statsF and statsF:FindFirstChild("PhysiqueRealm")and tonumber(statsF.PhysiqueRealm.Value)or 0 local myMaxR=math.max(qR,pR)if myMaxR>=10 then local ysPrio={WhiteImpermanence=-650,BlackImpermanence=-650,HorseFaceGaoler=-320,DrownedShade=-200,OxHeadGaoler=0,}return{
mobs={"WhiteImpermanence","BlackImpermanence","HorseFaceGaoler","DrownedShade","OxHeadGaoler"},inCave=true,pos=Vector3.new(-25480,526,680),name="Yellow Springs Realm-10 Pack",scoreFn=function(m,d,_ratio,_rank,dangerPenalty)local id=tostring(m:GetAttribute("MobId")or "")return d+dangerPenalty+(ysPrio[id]or 200)end,}end local myHp=myHum.MaxHealth
 local inCave=isInCaveNow()local bestScore,bestMob=-math.huge,nil
for _,m in ipairs(am:GetChildren())do
if m:GetAttribute("RootedInWard")~=true and m:GetAttribute("MobInvulnerable")~=true and m:GetAttribute("IsTrainingDummy")~=true then local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)local rk=tostring(m:GetAttribute("MobRank")or "Mob")local mobR=tonumber(m:GetAttribute("MobRealm")or m:GetAttribute("MobQiRealm")or m:GetAttribute("QiRealm")or m:GetAttribute("Realm"))or 0
if mh and mh.Health>0 and mp and rk~="SuperBoss"and mh.MaxHealth<=myHp*0.35 then local mc=isCavePos(mp)local d=myHrp and(mp-myHrp.Position).Magnitude or 9999 local gap=myMaxR-mobR local realmSc=(gap<=0 and 3000)or(gap==1 and 2200)or(gap==2 and 1200)or-3000 local rankSc=(rk=="Boss"and 180)or(rk=="MiniBoss"and 120)or(rk=="Elite"and 60)or 20 local sc=realmSc+rankSc+(mc==inCave and 200 or 0)-math.min(250,d*0.01)if sc>bestScore then
bestScore=sc
bestMob={mob=m:GetAttribute("MobId"),inCave=mc,pos=mp,name=m:GetAttribute("MobDisplayName")or m.Name}end
end
end
end
if bestMob then return bestMob end
return{mob=myMaxR>=9 and "DrownedShade"or "CorpsePuppet",inCave=true,pos=myMaxR>=9 and Vector3.new(-25380,524,703)or Vector3.new(-24560,520,915),name=myMaxR>=9 and "Drowned Shade"or "Corpse Puppet"}end
local function grindPathAndLaw()if isInTrialOrBreakthrough()then return false end
autoUpgradePathsAndLaws(state._needUndyingGate==nil)pcall(autoUpgradeMeridians)local qR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0 local pR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("PhysiqueRealm")and tonumber(lp.Stats.PhysiqueRealm.Value)or 0 local fistLv=tonumber(lp:GetAttribute("PathLevel_Fist"))or 0 local swordLv=tonumber(lp:GetAttribute("PathLevel_Sword"))or 0
 local daggerLv=tonumber(lp:GetAttribute("PathLevel_Dagger"))or 0 local spearLv=tonumber(lp:GetAttribute("PathLevel_Spear"))or 0 local saberLv=tonumber(lp:GetAttribute("PathLevel_Saber"))or 0 local lawLv=tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0 local wantGate=(state.autoPathLaw and((qR==10 and(lawLv<3 or fistLv<16 or state._needLooseGate))or(pR==10 and(fistLv<13 or state._needUndyingGate))))
 local wantTurbo=state.autoPathTurbo==true and(fistLv<20 or lawLv<9)if not(wantGate or wantTurbo)then return false end local needFistFirst=(qR==10 and(fistLv<16 or state._needLooseGate))or fistLv<13
 local targetPath,targetCap="Fist",16
if not needFistFirst and state._needUndyingGate then
state._wepCraftCd=state._wepCraftCd or{}local nowC=os.clock()local cands={}if swordLv<9 and lp:GetAttribute("WeaponKind")=="Sword"then cands[#cands+1]={p="Sword",cap=9}end
if daggerLv<8 then cands[#cands+1]={p="Dagger",cap=8}end
if spearLv<8 then cands[#cands+1]={p="Spear",cap=8}end
if saberLv<8 then cands[#cands+1]={p="Saber",cap=8}end
if swordLv<12 then cands[#cands+1]={p="Sword",cap=12}end
if swordLv<16 then cands[#cands+1]={p="Sword",cap=16}end
cands[#cands+1]={p="Fist",cap=20}local gEnv=getgenv and getgenv().__TocEnv local prepWep=gEnv and gEnv.ensurePathWeaponReady
for _,c in ipairs(cands)do
if c.p=="Fist"then
targetPath,targetCap=c.p,c.cap
break
elseif(state._wepCraftCd[c.p]or 0)<=nowC then local okW,resW=pcall(function()return prepWep and prepWep(c.p)end)if okW and resW==true then
targetPath,targetCap=c.p,c.cap
break
else
state._wepCraftCd[c.p]=os.clock()+75
if c.p=="Sword"then
targetPath,targetCap="Sword",c.cap
break
end
end
elseif c.p=="Sword"then
targetPath,targetCap="Sword",c.cap
break
end
end
end local cluster=findFastPathMobCluster()if not cluster or(not cluster.mob and not cluster.mobs)then return false end local deadline=os.clock()+180
 local lastInlineUp=os.clock()local function fmtObj()local pLv=tonumber(lp:GetAttribute("PathLevel_"..targetPath))or 0 local pIn=tonumber(lp:GetAttribute("PathInsight_"..targetPath))or 0 local lLv=tonumber(lp:GetAttribute("LawLevel_Thunder"))or 0 local mp=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("MeridianPoints")and tonumber(lp.Stats.MeridianPoints.Value)or 0
return string.format("%s Lv.%d/%d (%d) | Law Lv.%d | MPts:%d",targetPath,pLv,targetCap,pIn,lLv,mp)end
state.questText=state._needUndyingGate and("Meridian Grind ("..targetPath.."+Law)")or "Path & Law Turbo Grind"state.objText=fmtObj()fightMobs({mob=cluster.mob,mobs=cluster.mobs,inCave=cluster.inCave,targetPosition=cluster.pos,scoreFn=cluster.scoreFn,pathFocus=targetPath,text="Grind: "..tostring(cluster.name),},function()local nowT=os.clock()if not state.running or not state.autoQuest or isInTrialOrBreakthrough()or nowT>=deadline then
return true
end local wantWepKind=(targetPath=="Saber"and "Greatsword")or(targetPath~="Fist"and targetPath)or nil
if wantWepKind~=nil and lp:GetAttribute("WeaponKind")~=wantWepKind then
if state._wearAlertSetAt==nil or os.clock()-state._wearAlertSetAt>5 then
state._wearAlertSetAt=os.clock()local fs=state._forgeSnap
if fs and type(fs.items)=="table"then
for _,it in ipairs(fs.items)do local ed=type(it)=="table"and it.edge
if type(it)=="table"and it.equipped and it.slot=="Weapon"and(it.broken or(type(ed)=="table"and(ed.row=="Shattered"or(tonumber(ed.left)or 1)<=0)))then
state._wearUrgent="Shattered"break
end
end
end
end
end
if state.autoMendWeapon and state._wearUrgent~=nil then return true end
if nowT-lastInlineUp>=15 then
lastInlineUp=nowT
pcall(autoUpgradePathsAndLaws,false)pcall(autoUpgradeMeridians)state.objText=fmtObj()if wantGate and not state._needLooseGate and not state._needUndyingGate then
return true
end local curLv=tonumber(lp:GetAttribute("PathLevel_"..targetPath))or 0
if targetPath~="Fist"and curLv>=targetCap then
return true
end
end
if state.autoBossHunt and hasReadyOpBossHunt(true,wantGate)then return true end
if state.autoChests and not wantGate and hasReadyMapChest(true,false,nil,true)then return true end
return false
end,nil)autoUpgradePathsAndLaws(true)pcall(autoUpgradeMeridians)return true
end
local function tryUseBossSummonTickets()if not state.autoBossTickets or not R.GetBossSummons or not R.RequestBossSummon or isInTrialOrBreakthrough()then
return false
end local now=os.clock()if now-(state.lastTicketCheck or 0)<18 then return false end
state.lastTicketCheck=now
if now<(state._ticketNoOwnedUntil or 0)then return false end local okS,res=safeInvoke(R.GetBossSummons,5.5)
 local list=(okS and type(res)=="table")and(res.summons or res)or nil
if type(list)~="table"then return false end
for _,entry in ipairs(list)do
if type(entry)=="table"and entry.down==true and entry.mobId and entry.key then local selected=state.bossFilter and state.bossFilter[entry.mobId]==true
if selected and(state.bossHuntCooldowns[entry.mobId]or 0)<=now then local okU,rU=safeInvoke(R.RequestBossSummon,5.5,"useTicket",entry.key)if okU and type(rU)=="table"and rU.ok then
state._bossSpawnDirty=true
state.statusText="Summoned Boss via Ticket: "..tostring(entry.name or entry.mobId)return true
elseif okU and type(rU)=="table"and not rU.ok then local msg=tostring(rU.message or ""):lower()if msg:find("ticket",1,true)or msg:find("none",1,true)then
state._ticketNoOwnedUntil=now+90
return false
end
end
end
end
end
return false
end
E.SMITHY_ANVIL_POS,E.SMITHY_FURNACE_POS,E.SMITHY_PICK_POS,E.VEIN_ZONE_ANCHORS,E.autoUpgradePathsAndLaws,E.ensureSmithyState,E.fightMobs,E.findSmithyPrompt=SMITHY_ANVIL_POS,SMITHY_FURNACE_POS,SMITHY_PICK_POS,VEIN_ZONE_ANCHORS,autoUpgradePathsAndLaws,ensureSmithyState,fightMobs,findSmithyPrompt
E.getQuestById,E.getUpdate1Snapshot,E.grindPathAndLaw,E.isInSmithyNow,E.pickForgeSnap,E.processQuest,E.stepCombatAirSteer,E.tryUseBossSummonTickets=getQuestById,getUpdate1Snapshot,grindPathAndLaw,isInSmithyNow,pickForgeSnap,processQuest,stepCombatAirSteer,tryUseBossSummonTickets
E.unpackRemoteOk=unpackRemoteOk
