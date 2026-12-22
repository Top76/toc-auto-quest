local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService=game:GetService("ReplicatedStorage"),game:GetService("RunService")
local BIS_SET_ORDER,BIS_SLOTS,R,SECT_HALL_LAND,SMITHY_FURNACE_POS,autoEquipBestRelics,buildNavExcludes,checkMerchantForManuals,collectReadyBosses,ensureCaveState=E.BIS_SET_ORDER,E.BIS_SLOTS,E.R,E.SECT_HALL_LAND,E.SMITHY_FURNACE_POS,E.autoEquipBestRelics,E.buildNavExcludes,E.checkMerchantForManuals,E.collectReadyBosses,E.ensureCaveState
local ensureFlight,ensurePathWeaponReady,ensureSmithyState,ensureYellowSpringsState,equipBestGearSet,findNearestAlchemyHerb,findSmithyPrompt,gatherSpiritWood,getAlchemyStateCached,getBiSProgressSummary=E.ensureFlight,E.ensurePathWeaponReady,E.ensureSmithyState,E.ensureYellowSpringsState,E.equipBestGearSet,E.findNearestAlchemyHerb,E.findSmithyPrompt,E.gatherSpiritWood,E.getAlchemyStateCached,E.getBiSProgressSummary
local getChar,getForgeGradeMap,getMobPos,getSectGateVeils,hasPendingGardenWork,hasReadyAlchemyCauldronWork,hasReadyOpBossHunt,hasSatisfiedBiSSlot,isAlchemyAutoBossHuntActive,isAlchemyDailyCappedIdle=E.getChar,E.getForgeGradeMap,E.getMobPos,E.getSectGateVeils,E.hasPendingGardenWork,E.hasReadyAlchemyCauldronWork,E.hasReadyOpBossHunt,E.hasSatisfiedBiSSlot,E.isAlchemyAutoBossHuntActive,E.isAlchemyDailyCappedIdle
local isAtPeakRealms,isBossSelected,isCavePos,isFallenRiftPos,isFlyingNow,isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough,isInsideSectGateVeil,isTravelScreenLoading=E.isAtPeakRealms,E.isBossSelected,E.isCavePos,E.isFallenRiftPos,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough,E.isInsideSectGateVeil,E.isTravelScreenLoading
local isWildHerbGatherEnabledNow,isYellowSpringsPos,leaveStation,lp,pickAlchemyRecipe,pickBestPlantableSeed,pickSafeBossGearSet,rayFloor,refreshForgeSnap,runAutoMining=E.isWildHerbGatherEnabledNow,E.isYellowSpringsPos,E.leaveStation,E.lp,E.pickAlchemyRecipe,E.pickBestPlantableSeed,E.pickSafeBossGearSet,E.rayFloor,E.refreshForgeSnap,E.runAutoMining
local runForgeUpgradeCycle,safeInvoke,state,touchLoopBeat,travelTo,triggerPrompt,unpackRemoteOk=E.runForgeUpgradeCycle,E.safeInvoke,E.state,E.touchLoopBeat,E.travelTo,E.triggerPrompt,E.unpackRemoteOk
local isFallenRiftOpenNow
local function hasUrgentUpdate1Work()if state.autoMendWeapon and state._wearUrgent~=nil then return true end
if state.autoBossTickets and os.clock()-(state.lastTicketCheck or 0)>=18 then return true end
if state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then return true end
if workspace:GetAttribute("GhostMarketOpen")~=true then
state._gmNightCleared=false
elseif state.autoGhostMarket and not state._gmNightCleared and os.clock()-(state.lastGhostMarketCheck or 0)>=90 then
return true
end
if state.autoWinterFortune and(tonumber(lp:GetAttribute("AuspiciousSnowEndsAt"))or 0)>workspace:GetServerTimeNow()then return true end local snwFn=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.isSoulNightWorkReady
if state.autoSoulCultivation and snwFn and snwFn()then return true end
if state.alchemyOnlyMode and lp:GetAttribute("InFallenRift")~=true and not isAlchemyDailyCappedIdle()then
return true
end
if state.autoAlchemy and not state.miningOnlyMode and lp:GetAttribute("InFallenRift")~=true then
if isWildHerbGatherEnabledNow(nil)and findNearestAlchemyHerb(185)~=nil then local stA=getAlchemyStateCached(false,45)local dG=tonumber(stA and stA.daily and stA.daily.gathers)or 0
if dG<150 then return true end
end
if state.autoAlchemyGarden and os.clock()-(state.lastAlchemyGardenCheck or 0)>=35 and hasPendingGardenWork(nil,false)then
return true
end
if state.autoAlchemyRefine and os.clock()-(state.lastAlchemyCheck or 0)>=35 and hasReadyAlchemyCauldronWork(false)then
return true
end
end
return false
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.hasUrgentUpdate1Work=hasUrgentUpdate1Work
gEnv.isWildHerbGatherEnabledNow=isWildHerbGatherEnabledNow
gEnv.isAlchemyDailyCappedIdle=isAlchemyDailyCappedIdle
gEnv.isBossSelected=isBossSelected
gEnv.isAlchemyAutoBossHuntActive=isAlchemyAutoBossHuntActive
gEnv.collectReadyBosses=collectReadyBosses
gEnv.pickBestPlantableSeed=pickBestPlantableSeed
gEnv.pickAlchemyRecipe=pickAlchemyRecipe
gEnv.gatherSpiritWood=gatherSpiritWood
gEnv.ensurePathWeaponReady=ensurePathWeaponReady
gEnv.equipBestGearSet=equipBestGearSet
gEnv.pickSafeBossGearSet=pickSafeBossGearSet
gEnv.getBiSProgressSummary=getBiSProgressSummary
end
end
local FORGE_STOCKPILE_TARGETS={SpiritSilk=50,SpiritWood=30,BeastHide=60,SpiritCoal=150,ChaosIronIngot=40,}
local PUPPET_HOLLOW_POS=Vector3.new(-24790,510,1265)
local BEAST_HIDE_FARM_POS=Vector3.new(-1000,62,274)
local function getForgeMatDeficits(snap)local s=snap or state._forgeSnap or refreshForgeSnap()local mats=(type(s)=="table"and type(s.materials)=="table")and s.materials or{}local qR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0 local silk=tonumber(mats.SpiritSilk)or 0 local wood=tonumber(mats.SpiritWood)or 0 local hide=tonumber(mats.BeastHide)or 0 local coal=tonumber(mats.SpiritCoal)or 0
 local chaosOre=tonumber(mats.PrimordialChaosOre)or 0 local chaosIngot=tonumber(mats.ChaosIronIngot)or 0 local deficits={}local canSmeltChaos=(chaosOre>=3 and coal>=1)if state.autoBiSForge and qR>=11 and type(s)=="table"and type(s.items)=="table"then local fcModD=ReplicatedStorage:FindFirstChild("Forging")and ReplicatedStorage.Forging:FindFirstChild("ForgeConfig")local okFCD,FCD=pcall(function()return fcModD and require(fcModD)end)
 local gMapD=(okFCD and type(FCD)=="table")and getForgeGradeMap(FCD)or{}local soulOnD=ReplicatedStorage:GetAttribute("SoulCultivationOn")==true local setCfgD=type(state.bisSetEnabled)=="table"and state.bisSetEnabled or{}local missingBiSSlot=false
for _,setKey in ipairs(BIS_SET_ORDER)do
if setCfgD[setKey]~=false and(setKey~="Soul"or soulOnD)then
for _,slotName in ipairs(BIS_SLOTS)do
if not hasSatisfiedBiSSlot(s.items,setKey,slotName,6,gMapD,5)then
missingBiSSlot=true
break
end
end
if missingBiSSlot then break end
end
end
if not missingBiSSlot then
return deficits,mats,canSmeltChaos
end
end local function push(id,have,target,prio,source)if have<target then
table.insert(deficits,{id=id,have=have,target=target,need=target-have,prio=prio,source=source})end
end
if silk<12 then
push("SpiritSilk",silk,FORGE_STOCKPILE_TARGETS.SpiritSilk,200,"PuppetHollow")else
push("SpiritSilk",silk,FORGE_STOCKPILE_TARGETS.SpiritSilk,130,"PuppetHollow")end
if wood<4 then
push("SpiritWood",wood,FORGE_STOCKPILE_TARGETS.SpiritWood,170,"SpiritTrees")else
push("SpiritWood",wood,FORGE_STOCKPILE_TARGETS.SpiritWood,100,"SpiritTrees")end
if hide<6 then
push("BeastHide",hide,FORGE_STOCKPILE_TARGETS.BeastHide,160,"SpiritWolf")else
push("BeastHide",hide,FORGE_STOCKPILE_TARGETS.BeastHide,80,"SpiritWolf")end
push("SpiritCoal",coal,FORGE_STOCKPILE_TARGETS.SpiritCoal,coal<15 and 180 or 70,"Mining")if qR<11 then local oreByTier={"BlackIronOre","ColdIronOre","FlameCopperOre","StarIronOre","ProfoundGoldOre"}local ingByTier={"BlackIronIngot","ColdIronIngot","FlameCopperIngot","StarIronIngot","ProfoundGoldIngot"}local tIdx=math.clamp(math.floor((qR+1)/2),1,5)
 local curIng=(tonumber(mats[ingByTier[tIdx]])or 0)+math.floor((tonumber(mats[oreByTier[tIdx]])or 0)/3)push(oreByTier[tIdx],curIng,25,110,"MiningTier"..tIdx)end
table.sort(deficits,function(a,b)return a.prio>b.prio end)return deficits,mats,canSmeltChaos
end
local function enterPuppetHollowFast(stopCond)local _,_,hrp=getChar()if hrp and isCavePos(hrp.Position)and not isYellowSpringsPos(hrp.Position)then
return true
end
if hrp and not isCavePos(hrp.Position)then
if ensureYellowSpringsState(true,stopCond)then
if ensureYellowSpringsState(false,stopCond)then local _,_,hrp2=getChar()if hrp2 and isCavePos(hrp2.Position)and not isYellowSpringsPos(hrp2.Position)then
return true
end
end
end
elseif hrp and isYellowSpringsPos(hrp.Position)then
if ensureYellowSpringsState(false,stopCond)then local _,_,hrp2=getChar()if hrp2 and isCavePos(hrp2.Position)and not isYellowSpringsPos(hrp2.Position)then
return true
end
end
end
return ensureCaveState(true,stopCond)end
local function farmSpiritSilk(targetCount,maxDurationSec,allowWhenPaused)targetCount=tonumber(targetCount)or FORGE_STOCKPILE_TARGETS.SpiritSilk
maxDurationSec=tonumber(maxDurationSec)or 105 local snap0=refreshForgeSnap()local startSilk=tonumber(snap0 and snap0.materials and snap0.materials.SpiritSilk)or 0
if startSilk>=targetCount then return false end
ensureSmithyState(false)local deadline=os.clock()+maxDurationSec local stopFn=function()if not state.running or(not allowWhenPaused and not state.autoQuest)or isInTrialOrBreakthrough()or os.clock()>=deadline then
return true
end
if not allowWhenPaused and(hasUrgentUpdate1Work()or(state.autoBossHunt and hasReadyOpBossHunt(true)))then
return true
end
return false
end
if not enterPuppetHollowFast(stopFn)then return false end
equipBestGearSet("Fortune",false)pcall(autoEquipBestRelics,"DropLuck",false)local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs
if not fightFn then return false end local curSilk=startSilk
 local lastCheck=os.clock()local didAny=false
while not stopFn()and curSilk<targetCount do
touchLoopBeat()local sliceEnd=math.min(deadline,os.clock()+18)fightFn({mobs={"PuppetMaster","CorpsePuppet"},inCave=true,gearSet="Fortune",preferOrigSword=true,targetPosition=PUPPET_HOLLOW_POS,scoreFn=function(m,d)local dist=tonumber(d)or 0 local mid=tostring(m:GetAttribute("MobId")or m.Name)if mid=="PuppetMaster"then return dist-500 end local mp=getMobPos(m)if mp and(mp-PUPPET_HOLLOW_POS).Magnitude<=150 then return dist-100 end
return dist+200
end,text=string.format("Farming SpiritSilk (%d/%d) [Fortune Set]",curSilk,targetCount),},function()return stopFn()or os.clock()>=sliceEnd
end,nil)didAny=true
if os.clock()-lastCheck>=10 or os.clock()>=sliceEnd then
lastCheck=os.clock()local sn=refreshForgeSnap()curSilk=tonumber(sn and sn.materials and sn.materials.SpiritSilk)or curSilk
if(state.autoBiSForge or state.autoForge)and(curSilk-startSilk)>=6 and curSilk>=6 then
break
end
end
end
return didAny
end
local function farmBeastHide(targetCount,maxDurationSec,allowWhenPaused)targetCount=tonumber(targetCount)or FORGE_STOCKPILE_TARGETS.BeastHide
maxDurationSec=tonumber(maxDurationSec)or 90 local snap0=refreshForgeSnap()local startHide=tonumber(snap0 and snap0.materials and snap0.materials.BeastHide)or 0
if startHide>=targetCount then return false end
ensureSmithyState(false)local deadline=os.clock()+maxDurationSec local stopFn=function()if not state.running or(not allowWhenPaused and not state.autoQuest)or isInTrialOrBreakthrough()or os.clock()>=deadline then
return true
end
if not allowWhenPaused and(hasUrgentUpdate1Work()or(state.autoBossHunt and hasReadyOpBossHunt(true)))then
return true
end
return false
end
if isInCaveNow()and not ensureCaveState(false,stopFn)then return false end
equipBestGearSet("Fortune",false)pcall(autoEquipBestRelics,"DropLuck",false)local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs
if not fightFn then return false end local curHide=startHide
 local didAny=false
while not stopFn()and curHide<targetCount do
touchLoopBeat()local sliceEnd=math.min(deadline,os.clock()+18)fightFn({mobs={"SpiritWolf"},inCave=false,gearSet="Fortune",preferOrigSword=true,targetPosition=BEAST_HIDE_FARM_POS,text=string.format("Farming BeastHide (%d/%d) [Fortune Set]",curHide,targetCount),},function()return stopFn()or os.clock()>=sliceEnd
end,nil)didAny=true local sn=refreshForgeSnap()curHide=tonumber(sn and sn.materials and sn.materials.BeastHide)or curHide
end
return didAny
end
local function runForgeMatGatherCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoGatherForgeMats)or not R.ForgeRequest or isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true then
return false
end
if not allowWhenPaused and hasUrgentUpdate1Work()then return false end local didAny=false
 local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and tonumber(lp.Stats.SpiritStones.Value)or 0 local nowC=os.clock()local supDue=(state.lastMerchantSuppliesAt or 0)==0
or((state.merchantSuppliesResetAt or 0)>0 and nowC>=state.merchantSuppliesResetAt and(nowC-(state.lastMerchantSuppliesAt or 0))>=35)or((nowC-(state.lastMerchantSuppliesAt or 0))>=480)if stones>=100000 and(supDue or(allowWhenPaused and(nowC-(state.lastMerchantSuppliesAt or 0))>=60))then
pcall(checkMerchantForManuals,true)end local deficits,mats,canSmeltChaos=getForgeMatDeficits(nil)if canSmeltChaos and(tonumber(mats.PrimordialChaosOre)or 0)>=3 and(tonumber(mats.SpiritCoal)or 0)>=1 then
if ensureSmithyState(true)then
travelTo(SMITHY_FURNACE_POS+Vector3.new(0,1.5,2.5))local fChk=refreshForgeSnap()if not(fChk and fChk.atFurnace==true)then local fp=findSmithyPrompt("Furnace")if fp then triggerPrompt(fp);task.wait(0.2)end
end local makeN=math.min(math.floor((tonumber(mats.PrimordialChaosOre)or 0)/3),tonumber(mats.SpiritCoal)or 0,50)if makeN>0 then
state.statusText=string.format("Pre-smelting %dx ChaosIronIngot...",makeN)if unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Smelt",6,makeN))then
didAny=true
refreshForgeSnap()end
end
ensureSmithyState(false)end
end
deficits,mats=getForgeMatDeficits(nil)local top=deficits[1]if top then
if top.id=="SpiritSilk"then
if farmSpiritSilk(top.target,105,allowWhenPaused)then didAny=true end
elseif top.id=="SpiritWood"then
if gatherSpiritWood(top.target,90)then didAny=true end
elseif top.id=="BeastHide"then
if farmBeastHide(top.target,90,allowWhenPaused)then didAny=true end
elseif top.id=="SpiritCoal"or tostring(top.source):find("Mining",1,true)then local minTier=tonumber(tostring(top.source):match("MiningTier(%d+)"))or 1
if runAutoMining(5,minTier,allowWhenPaused)then didAny=true end
end
end
if(state.autoBiSForge or state.autoForge)and(didAny or(tonumber(mats.SpiritSilk)or 0)>=2)then local okF,fRes=pcall(runForgeUpgradeCycle,allowWhenPaused)if okF and fRes==true then didAny=true end
end
return didAny
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.getForgeMatDeficits=getForgeMatDeficits
gEnv.runForgeMatGatherCycle=runForgeMatGatherCycle
end
end
local GHOST_MARKET_SAFE_ESSENTIALS={SummoningTalisman=105,SecretFragment=100,SealedMap=92,}
local GHOST_MARKET_DEMONIC_ESSENTIALS={BloodMoonIncense=115,GraveRobbersCoin=110,KarmicDebtTalisman=102,BloodSeaScripture=98,HeavenSeveringIncense=88,HeavenDefyingPill=84,FateStealingDice=82,HeavenDeceivingCharm=80,StolenRootEssence=78,}
local GHOST_MARKET_HARD_BLOCKED={BloodBurningPill=true,SoulDevouringPill=true,BloodTemperingStone=true,ReplicaOfTheNight=true,InkReplicaOfTheNight=true,GhostMask=true,PorcelainGhostMask=true,BloodyLedger=true,WashYourName=true,}
local function runSoulEchoBossHunt()local w1E=workspace:FindFirstChild("World1")local amE=w1E and w1E:FindFirstChild("MobSpawns")and w1E.MobSpawns:FindFirstChild("ActiveMobs")local gF=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.fightMobs
if not(amE and gF)then return false end local readyIn=math.max(0,(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)-workspace:GetServerTimeNow())
 local miniOk=os.clock()>=(state._soulMiniBossEchoAt or 0)local targets,hasMajor={},false local FALLBACK_ECHO_POS={AzureDragon=Vector3.new(1002,94,-60),SwordPatriarch=Vector3.new(1000,93,-124),SwordMasterBao=Vector3.new(1236,232,-232),GiftedSwordDisciple=Vector3.new(1001,79,107),YanluoKing=Vector3.new(-25420,526,480),WhiteImpermanence=Vector3.new(-25385,526,650),BlackImpermanence=Vector3.new(-25375,526,650),
BanditBossZheng=Vector3.new(14,115,-203),RogueSectLeader=Vector3.new(-214,103,-334),SpiritWolf=Vector3.new(-1006,66,275),}local YS_ECHO_ANCHOR=Vector3.new(-25351,532,672)local _,_,curEchoHrp=getChar()local curInYS=curEchoHrp~=nil and isYellowSpringsPos(curEchoHrp.Position)local function collectTargets(priMap,allowYS)for _,m in ipairs(amE:GetChildren())do local mid=tostring(m:GetAttribute("MobId")or "")local pri=priMap[mid]or 0
if pri>0 then local mh=m:FindFirstChildOfClass("Humanoid")local mp=(m:FindFirstChild("HumanoidRootPart")and m.HumanoidRootPart.Position)or FALLBACK_ECHO_POS[mid]local inYS=mp~=nil and isYellowSpringsPos(mp)local zoneOk=allowYS and inYS or(not allowYS and mp~=nil and mp.X<14000 and not isCavePos(mp))if mh and mh.Health>0 and mp and zoneOk and m:GetAttribute("RootedInWard")~=true then
table.insert(targets,{mob=m,hum=mh,id=mid,pos=mp,pri=pri,inYS=inYS})if pri>=2 then hasMajor=true end
end
end
end
end local clkH=(getgenv and getgenv().__TocEnv and getgenv().__TocEnv.getSoulClockHour and getgenv().__TocEnv.getSoulClockHour())or 12 local hasQR=tostring(lp:GetAttribute("SoulTalents")or ""):find("QuickReturn",1,true)~=nil local miniWindowOk=(clkH<(hasQR and 16.0 or 13.8))if curInYS then
collectTargets({YanluoKing=4},true)if miniOk and(hasMajor or(hasQR and miniWindowOk))then
collectTargets({WhiteImpermanence=1,BlackImpermanence=1},true)end
end
if #targets==0 then
collectTargets({AzureDragon=4,SwordPatriarch=3,SwordMasterBao=2},false)if miniOk and(hasMajor or(hasQR and miniWindowOk))then
collectTargets({GiftedSwordDisciple=1},false)end
end
if #targets==0 and not curInYS then
collectTargets({YanluoKing=4},true)if miniOk and(hasMajor or(hasQR and miniWindowOk))then
collectTargets({WhiteImpermanence=1,BlackImpermanence=1},true)end
end
if #targets==0 and hasQR and miniOk and miniWindowOk and readyIn<=40 then
collectTargets({BanditBossZheng=1,RogueSectLeader=1,SpiritWolf=1},false)end
if #targets==0 then return false end
table.sort(targets,function(a,b)return a.pri>b.pri end)
 local killed,miniDone,sweepEnd=0,false,os.clock()+105
state._pendingBossEchoQueue=state._pendingBossEchoQueue or{}local lastKillPos,swordKills,ysKills=nil,0,0
for _,t in ipairs(targets)do
if not state.running or not state.autoQuest or not state.soulOnlyFocusMode or os.clock()>=sweepEnd then break end
if t.pri==1 and miniDone then continue end
if t.mob.Parent and t.hum.Health>0 then
state.statusText="Soul-Only Echo Sweep: "..t.id.."..."local bEnd=math.min(sweepEnd,os.clock()+36)pcall(gF,{mobs={t.id},inCave=t.inYS==true,targetPosition=t.pos,gearSet="Combat",text="Soul Echo Boss: "..t.id,},function()return not state.running or not state.autoQuest or not state.soulOnlyFocusMode
or not t.mob.Parent or t.hum.Health<=0 or os.clock()>=bEnd
end,nil)if not t.mob.Parent or t.hum.Health<=0 then
killed+=1 local lpK=(t.mob.Parent and t.mob:FindFirstChild("HumanoidRootPart")and t.mob.HumanoidRootPart.Position)or t.pos
lastKillPos=lpK
if t.inYS then ysKills+=1
elseif t.pri>=2 or t.id=="GiftedSwordDisciple"then swordKills+=1 end
if t.pri==1 then
miniDone=true
state._soulMiniBossEchoAt=os.clock()+185
end
table.insert(state._pendingBossEchoQueue,{pos=lpK,id=t.id,exp=os.clock()+540,major=(t.pri>=2)})end
end
end
if killed>0 and lastKillPos then local anchorP=(ysKills>=1 and YS_ECHO_ANCHOR)or(swordKills>=1 and SECT_HALL_LAND)or lastKillPos
state._pendingBossEchoPos={pos=anchorP,exp=os.clock()+540,major=hasMajor}state.lastSoulCultCheck=0
return true
end
return false
end
local function getUnspentSoulTalentPoints()local total=tonumber(lp:GetAttribute("SoulTalentPoints"))or 0
if total<=0 then return 0 end local ownStr=tostring(lp:GetAttribute("SoulTalents")or "")
 local spent=0
for tok in ownStr:gmatch("[^,%s]+")do
if tok~=""then spent+=1 end
end
return math.max(0,total-spent)end
local function runGhostMarketBuyer(allowWhenPaused)if workspace:GetAttribute("GhostMarketOpen")~=true then
state._gmNightCleared=false
if not allowWhenPaused then return false end
end
if(not allowWhenPaused and not state.autoGhostMarket)or not R.GhostMarketRequest or isInTrialOrBreakthrough()then return false end
if lp:GetAttribute("SoulProjected")==true or lp:GetAttribute("InFallenRift")==true then return false end
if not allowWhenPaused and state._gmNightCleared then return false end
if not allowWhenPaused and os.clock()-(state.lastGhostMarketCheck or 0)<90 then return false end
state.lastGhostMarketCheck=os.clock()local function travelToGhostStall()local w1=workspace:FindFirstChild("World1")local gmPr=nil local gmF=w1 and w1:FindFirstChild("GhostMarket")if gmF then
gmPr=gmF:FindFirstChild("GhostMarketPrompt",true)or gmF:FindFirstChildWhichIsA("ProximityPrompt",true)end
if not gmPr and w1 then
for _,d in ipairs(w1:GetDescendants())do
if d:IsA("ProximityPrompt")and d.Enabled then local fn=d:GetFullName():lower()if fn:find("ghost",1,true)or fn:find("masked",1,true)then gmPr=d;break end
end
end
end
if gmPr and gmPr.Parent then
leaveStation()if isInCaveNow()then ensureCaveState(false)end local pos=gmPr.Parent:IsA("BasePart")and gmPr.Parent.Position or gmPr.Parent:GetPivot().Position
if travelTo(pos+Vector3.new(0,1.5,-3))then
task.wait(0.45)return true
end
end
return false
end local walkedInit=false local ok,sOk,rMsg,rData=safeInvoke(R.GhostMarketRequest,5.5,"GetState",nil,nil)local data=(type(rData)=="table"and rData)or(type(rMsg)=="table"and rMsg)if not(ok and sOk and type(data)=="table")then local msgStr=tostring(rMsg or ""):lower()if msgStr:find("far",1,true)or msgStr:find("stall",1,true)or msgStr:find("closer",1,true)or msgStr:find("near",1,true)or msgStr:find("slow",1,true)then
if travelToGhostStall()then
walkedInit=true
ok,sOk,rMsg,rData=safeInvoke(R.GhostMarketRequest,5.5,"GetState",nil,nil)data=(type(rData)=="table"and rData)or(type(rMsg)=="table"and rMsg)end
end
end
if not(ok and sOk and type(data)=="table")then local gDG0=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog local gSafe0=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSafeStr local rStr0=gSafe0 and gSafe0(rMsg,48)or "get_state_fail"if rStr0:lower():find("gone",1,true)or rStr0:lower():find("closed",1,true)or rStr0:lower():find("night",1,true)then
state._gmNightCleared=true
end
if gDG0 then pcall(gDG0,"ECON","SHOP_STATE",{shop="GhostMarket",walked=walkedInit,bought=0,offers=0,ok=false,reason=rStr0})end
return false
end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and tonumber(lp.Stats.SpiritStones.Value)or 0 local gmMode=state.ghostMarketBuyMode or((state.ghostMarketAllowDemonic==false)and "Safe"or "Essentials")local boughtAny=false local boughtCnt=0 local walkedToStall=walkedInit local offers={}local offerBuckets={type(data.forbidden)=="table"and data.forbidden.offers or nil,
type(data.curios)=="table"and data.curios.offers or nil,data.offers,}for _,bucket in ipairs(offerBuckets)do
if type(bucket)=="table"then
for _,o in ipairs(bucket)do
if type(o)=="table"and o.id and o.sell~=true and tostring(o.action or "Buy")=="Buy"and not GHOST_MARKET_HARD_BLOCKED[o.id]then local cur=tostring(o.currency or "")local curLo=cur:lower()local isSpiritStones=(cur=="SpiritStones"or cur=="Stones"or curLo:find("stone",1,true)~=nil)and(curLo:find("jade",1,true)==nil)local prio=nil
if gmMode=="All"then
prio=GHOST_MARKET_SAFE_ESSENTIALS[o.id]or GHOST_MARKET_DEMONIC_ESSENTIALS[o.id]or 50
elseif gmMode=="Essentials"then
prio=GHOST_MARKET_SAFE_ESSENTIALS[o.id]or GHOST_MARKET_DEMONIC_ESSENTIALS[o.id]or nil
else
prio=GHOST_MARKET_SAFE_ESSENTIALS[o.id]or nil
end
if(o.id=="HeavenDefyingPill"or o.id=="HeavenDeceivingCharm")and isAtPeakRealms and isAtPeakRealms()then
prio=nil
end
if isSpiritStones and prio then
table.insert(offers,{o=o,prio=prio})end
end
end
end
end
table.sort(offers,function(a,b)return a.prio>b.prio end)
 local hadFailedOffer=false local function invokeGhostBuy(actName,offerId,qty)local bOk,bSrv,bMsg
for attempt =1,3 do
task.wait(attempt==1 and 0.65 or 0.95)bOk,bSrv,bMsg=safeInvoke(R.GhostMarketRequest,5.5,actName,offerId,qty)if bOk and bSrv then return true,true,bMsg end local bm=tostring(bMsg or ""):lower()if not walkedToStall and(bm:find("far",1,true)or bm:find("stall",1,true)or bm:find("closer",1,true)or bm:find("near",1,true))then
walkedToStall=travelToGhostStall()if not walkedToStall then break end
elseif not(bm:find("slow",1,true)or bm:find("wait",1,true)or bm:find("fast",1,true)or bm:find("moment",1,true))then
break
end
end
return bOk,bSrv,bMsg
end
for _,entry in ipairs(offers)do local o=entry.o local left=tonumber(o.left)or 0 local price=tonumber(o.price)or math.huge
if left>0 and not o.blocked and price>0 and price<=stones then local buyQty=math.min(left,math.floor(stones/price))if buyQty>0 then local actName=o.action or "Buy"local bOk,bSrv,bMsg=invokeGhostBuy(actName,o.id,buyQty)local gDG=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if bOk and bSrv then
stones-=price*buyQty
boughtAny=true
boughtCnt+=buyQty
state.statusText=string.format("Ghost Market: Bought %dx %s",buyQty,tostring(o.displayName or o.name or o.id))if gDG then pcall(gDG,"ECON","SHOP_BUY",{shop="GhostMarket",id=tostring(o.id),qty=buyQty,price=price*buyQty,cur="SpiritStones",status=state.statusText})end
elseif buyQty>1 then local gotAny1=false local lastFailMsg=bMsg
for _ =1,buyQty do
if stones<price then break end local b1Ok,b1Srv,b1Msg=invokeGhostBuy(actName,o.id,1)if b1Ok and b1Srv then
stones-=price
boughtAny=true
boughtCnt+=1
gotAny1=true
state.statusText="Ghost Market: Bought "..tostring(o.displayName or o.name or o.id)if gDG then pcall(gDG,"ECON","SHOP_BUY",{shop="GhostMarket",id=tostring(o.id),qty=1,price=price,cur="SpiritStones",status=state.statusText})end
else
lastFailMsg=b1Msg
hadFailedOffer=true
break
end
end
if not gotAny1 then
hadFailedOffer=true local gSafeG=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSafeStr local fmStr=gSafeG and gSafeG(lastFailMsg,48)or "failed"if gDG then pcall(gDG,"ECON","SHOP_FAIL",{shop="GhostMarket",id=tostring(o.id),qty=buyQty,msg=fmStr,status="GhostMarket FAIL "..tostring(o.id)..": "..fmStr:sub(1,32)})end
end
else
hadFailedOffer=true local gSafeG2=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSafeStr local bmStr=gSafeG2 and gSafeG2(bMsg,48)or "failed"if gDG then pcall(gDG,"ECON","SHOP_FAIL",{shop="GhostMarket",id=tostring(o.id),qty=buyQty,msg=bmStr,status="GhostMarket FAIL "..tostring(o.id)..": "..bmStr:sub(1,32)})end
end
end
end
end
if walkedToStall or hadFailedOffer then local gDG2=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDG2 then pcall(gDG2,"ECON","SHOP_STATE",{shop="GhostMarket",walked=walkedToStall,bought=boughtCnt,offers=#offers,ok=not hadFailedOffer,reason=hadFailedOffer and "partial_fail"or "ok"})end
end
if hadFailedOffer then
state.lastGhostMarketCheck=os.clock()-65
else
state._gmNightCleared=true
end
return boughtAny
end
local function runWinterFortuneCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoWinterFortune)or not R.WinterRequest or isInTrialOrBreakthrough()then return false end local snowActiveNow=(tonumber(lp:GetAttribute("AuspiciousSnowEndsAt"))or 0)>workspace:GetServerTimeNow()
 local wCooldown=snowActiveNow and 4 or 45
if not allowWhenPaused and os.clock()-(state.lastWinterCheck or 0)<wCooldown then return false end
state.lastWinterCheck=os.clock()local okS,s1,s2,s3=safeInvoke(R.WinterRequest,5.5,"State")local snap=(type(s3)=="table"and s3)or(type(s2)=="table"and s2)or(type(s1)=="table"and s1)if not okS or type(snap)~="table"or snap.open==false then return false end local didAny=false
 local needClaim=(snap.bonusClaimed==false)and(allowWhenPaused or os.clock()-(state._lastWinterBonusTry or 0)>=600)if not needClaim and type(snap.dailies)=="table"then
for _,d in ipairs(snap.dailies)do
if type(d)=="table"and not d.claimed and(tonumber(d.progress)or 0)>=(tonumber(d.goal)or 1)then
needClaim=true;break
end
end
end
if not needClaim and type(snap.claimed)=="table"and(tonumber(snap.reached)or 0)>0 then
for ti =1,tonumber(snap.reached)do
if not snap.claimed["t"..ti]then needClaim=true;break end
end
end
if needClaim then
state._lastWinterBonusTry=os.clock()local cOk=safeInvoke(R.WinterRequest,5.5,"ClaimAll")if cOk then
didAny=true
state.statusText="Winter Fortune: Claimed Rewards"task.wait(0.25)local okS2,a1,a2,a3=safeInvoke(R.WinterRequest,5.5,"State")local snap2=(type(a3)=="table"and a3)or(type(a2)=="table"and a2)or(type(a1)=="table"and a1)if okS2 and type(snap2)=="table"then snap=snap2 end
end
end local snowEnds=tonumber(lp:GetAttribute("AuspiciousSnowEndsAt"))or 0 local rainActive=(type(snap.rain)=="table"and snap.rain.active==true)or snowEnds>workspace:GetServerTimeNow()if rainActive then local snowF=workspace:FindFirstChild("WinterSnowLocal")if snowF then
for _ =1,10 do
if not state.running then break end local bestPos,bestPr,bestD=nil,nil,math.huge local _,_,hrp=getChar()if not hrp then break end
for _,item in ipairs(snowF:GetChildren())do local pos=nil
pcall(function()pos=item:IsA("BasePart")and item.Position or item:GetPivot().Position end)if pos then local d=(pos-hrp.Position).Magnitude
if d<bestD then
bestD=d;bestPos=pos
bestPr=item:FindFirstChildWhichIsA("ProximityPrompt",true)end
end
end
if not bestPos then break end
leaveStation()state.statusText="Winter Fortune: Gathering Snow Lotus..."if travelTo(bestPos+Vector3.new(0,1.5,0))then
if bestPr and bestPr.Enabled then triggerPrompt(bestPr)else task.wait(0.25)end
didAny=true
else
break
end
end
end
end local petals=tonumber(snap.petals)or tonumber(lp:GetAttribute("WinterPetals"))or 0 local skillsOwned=type(snap.skillsOwned)=="table"and snap.skillsOwned or{}local bought=type(snap.bought)=="table"and snap.bought or{}local boughtToday=type(snap.boughtToday)=="table"and snap.boughtToday or{}local function tryBuyWinter(id,price)if petals<price then return false end local bOk,r1,r2=safeInvoke(R.WinterRequest,5.5,"Buy",{id=id})
 local gDW=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if bOk and(r1==true or(type(r1)=="table"and r1.ok~=false)or r2==true)then
petals-=price
didAny=true
state.statusText="Winter Shop: Bought "..id
if gDW then pcall(gDW,"ECON","SHOP_BUY",{shop="WinterShop",id=tostring(id),qty=1,price=price,cur="Petals",status=state.statusText})end
task.wait(0.3)return true
elseif gDW then local gSafeW=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSafeStr local wErr=gSafeW and gSafeW(type(r1)=="table"and r1 or(r2~=nil and r2 or r1),64)or "failed"pcall(gDW,"ECON","SHOP_FAIL",{shop="WinterShop",id=tostring(id),qty=1,msg=wErr,status="WinterShop FAIL: "..tostring(id)})end
return false
end
if not skillsOwned.WhiteDeerTreadsSnow then
if petals>=3000 then tryBuyWinter("WhiteDeerTreadsSnow",3000)end
return didAny
end
if not skillsOwned.RedPlumSnow and petals>=300 then tryBuyWinter("RedPlumSnow",300)end
if not skillsOwned.QiankunSack and petals>=7500 then tryBuyWinter("QiankunSack",7500)end
if(tonumber(boughtToday.RootToken)or 0)<1 and petals>=900 then tryBuyWinter("RootToken",900)end
if(tonumber(boughtToday.AptitudeToken)or 0)<1 and petals>=600 then tryBuyWinter("AptitudeToken",600)end
if(tonumber(boughtToday.FortunePill)or 0)<1 and petals>=250 then tryBuyWinter("FortunePill",250)end
for _ =(tonumber(boughtToday.MysticPill)or 0)+1,3 do
if petals<250 or not tryBuyWinter("MysticPill",250)then break end
end
for _ =(tonumber(boughtToday.LightningPill)or 0)+1,3 do
if petals<200 or not tryBuyWinter("LightningPill",200)then break end
end
return didAny
end
local FALLEN_RIFT_CENTER=Vector3.new(18000,1200,-4000)
local FALLEN_RIFT_MOBS={"AscendantBoundHeart","FallenImmortalAscendant","FallenImmortalGeneral","FallenImmortalCommander","FallenImmortalWarden","FallenImmortalGuard",}
local function isInFallenRiftNow()if isInSectBaseNow()then return false end
if lp:GetAttribute("InFallenRift")==true then return true end local _,_,hrp=getChar()return hrp~=nil and isFallenRiftPos(hrp.Position)end
local function getFallenRiftClockInfo()local srvNow=workspace:GetServerTimeNow()local phase=tostring(workspace:GetAttribute("FallenRiftPhase")or "")local opensAt=tonumber(workspace:GetAttribute("FallenRiftOpensAt"))or 0 local closesAt=tonumber(workspace:GetAttribute("FallenRiftClosesAt"))or 0
if phase==""then local frMod=ReplicatedStorage:FindFirstChild("FallenRift")and ReplicatedStorage.FallenRift:FindFirstChild("FallenRiftConfig")if frMod then local okC,cfg=pcall(require,frMod)if okC and type(cfg)=="table"and type(cfg.clock)=="function"then local okT,p,t1,t2=pcall(cfg.clock,srvNow)if okT and type(p)=="string"then
phase=p
if p=="Open"then
closesAt=tonumber(t1)or closesAt
else
opensAt=tonumber(t1)or opensAt
closesAt=tonumber(t2)or closesAt
end
end
end
end
end local isOpen=(phase=="Open")return{phase=phase~=""and phase or "Closed",open=isOpen,opensIn=(not isOpen and opensAt>srvNow)and math.max(0,math.floor(opensAt-srvNow))or 0,closesIn=(isOpen and closesAt>srvNow)and math.max(0,math.floor(closesAt-srvNow))or 0,}end
local function hasLiveFallenRiftBoss()local w1=workspace:FindFirstChild("World1")local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")if not am then return false,nil end local bestPri,bestId=0,nil
for _,m in ipairs(am:GetChildren())do local mid=tostring(m:GetAttribute("MobId")or "")local pri=(mid=="AscendantBoundHeart"and 3)or(mid=="FallenImmortalAscendant"and 2)or(mid=="FallenImmortalGeneral"and 1)or 0
if pri>bestPri then local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if mh and mh.Health>0 and mp and isFallenRiftPos(mp)then
bestPri=pri
bestId=mid
end
end
end
return bestPri>0,bestId
end
local function isFallenRiftAllBossesDead()if hasLiveFallenRiftBoss()then return false end
return tostring(workspace:GetAttribute("FallenRiftAscendant")or "")=="Fallen"end
isFallenRiftOpenNow=function()if lp:GetAttribute("FallenRiftEligible")~=true then return false end
if isInFallenRiftNow()then return true end
if getFallenRiftClockInfo().open~=true then return false end
if not state.fallenRiftStayAfterBoss then
if isFallenRiftAllBossesDead()then return false end local curOpens=tonumber(workspace:GetAttribute("FallenRiftOpensAt"))or 0
if curOpens>0 and state._fallenRiftClearedOpensAt==curOpens then return false end
end
return true
end
local function leaveFallenRiftNow(allowWhenPaused)if not isInFallenRiftNow()then return true end
leaveStation()if(os.clock()-(state.lastHurtAt or 0)<4.5)or lp:GetAttribute("DangerKind")=="Mob"then
state.statusText="Fallen Rift: Clearing hurt-lock to leave..."local hlW=os.clock()while state.running and(allowWhenPaused or state.autoQuest)and isInFallenRiftNow()and os.clock()-hlW<4.8
and((os.clock()-(state.lastHurtAt or 0)<4.3)or lp:GetAttribute("DangerKind")=="Mob")do
touchLoopBeat()task.wait(0.2)end
end local req=R.FallenRiftRequest or(ReplicatedStorage:FindFirstChild("FallenRift")and ReplicatedStorage.FallenRift:FindFirstChild("Request"))if req then
pcall(safeInvoke,req,4.0,"Leave")local wtR=os.clock()while os.clock()-wtR<1.2 and isInFallenRiftNow()and state.running do
touchLoopBeat()task.wait(0.1)end
if not isInFallenRiftNow()then return true end
end local exitCf=workspace:GetAttribute("FallenRiftExitCFrame")local w1=workspace:FindFirstChild("World1")local wFr=w1 and w1:FindFirstChild("FallenRift")local exitPr=wFr and wFr:FindFirstChild("LeaveRift",true)if not(exitPr and exitPr:IsA("ProximityPrompt"))and wFr then local markers=wFr:FindFirstChild("Markers")local exObj=markers and markers:FindFirstChild("Exit")exitPr=exObj and exObj:FindFirstChildWhichIsA("ProximityPrompt",true)end
 local exitPos=nil
if exitPr and exitPr.Parent then local par=exitPr.Parent
exitPos=par:IsA("Attachment")and par.WorldPosition or(par:IsA("BasePart")and par.Position or(par:IsA("Model")and par:GetPivot().Position or nil))end
if not exitPos and typeof(exitCf)=="CFrame"then
exitPos=exitCf.Position
end
if exitPos then
state.statusText="Fallen Rift: Bosses dead, leaving Rift..."for attempt =1,3 do
if not state.running or not isInFallenRiftNow()then break end
travelTo(exitPos+Vector3.new(0,1.5,0),function()return not state.running or not isInFallenRiftNow()end,true,true)if not isInFallenRiftNow()then break end
if not(exitPr and exitPr.Parent)and wFr then
exitPr=wFr:FindFirstChild("LeaveRift",true)end
if exitPr and exitPr:IsA("ProximityPrompt")then
triggerPrompt(exitPr,function()return not isInFallenRiftNow()end)end local wtL=os.clock()while os.clock()-wtL<3.0 and isInFallenRiftNow()and state.running do
touchLoopBeat()task.wait(0.15)end
if not isInFallenRiftNow()then break end
if(os.clock()-(state.lastHurtAt or 0)<4.5)then task.wait(2.2)end
end
end
return not isInFallenRiftNow()end
local function runFallenRiftCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoFallenRift)or isInTrialOrBreakthrough()then return false end
if not isFallenRiftOpenNow()then return false end
leaveStation()if isFlyingNow()then pcall(ensureFlight,false)end
equipBestGearSet("Combat",false)pcall(autoEquipBestRelics,"DropLuck",false)if not isInFallenRiftNow()then local req=R.FallenRiftRequest or(ReplicatedStorage:FindFirstChild("FallenRift")and ReplicatedStorage.FallenRift:FindFirstChild("Request"))if not req then return false end
state.statusText="Fallen Rift: Crossing into Rift..."if(os.clock()-(state.lastHurtAt or 0)<4.5)or lp:GetAttribute("DangerKind")=="Mob"then
state.statusText="Fallen Rift: Clearing hurt-lock..."local hlWait=os.clock()while state.running and(allowWhenPaused or state.autoQuest)and os.clock()-hlWait<4.6
and((os.clock()-(state.lastHurtAt or 0)<4.3)or lp:GetAttribute("DangerKind")=="Mob")do
touchLoopBeat()task.wait(0.2)end
end
for attempt =1,5 do
if not state.running or(not allowWhenPaused and not state.autoQuest)then return false end
if isInFallenRiftNow()then break end local okE,r1,r2=safeInvoke(req,6.0,"Enter")local wt=os.clock()while os.clock()-wt<3.0 and not isInFallenRiftNow()and state.running do
touchLoopBeat()task.wait(0.15)end
if isInFallenRiftNow()then break end local msg=tostring(r2 or r1 or ""):lower()if msg:find("closed")or msg:find("eligible")then break end
if attempt<5 then
state.statusText="Fallen Rift: Waiting hurt-lock to enter..."task.wait(1.8)end
end
if not isInFallenRiftNow()then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"COMBAT","RIFT_ENTER_FAIL",{status=tostring(state.statusText or "")})end
return false
end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"COMBAT","RIFT_ENTER",{ok=true})end local wAnc=os.clock()while state.running and os.clock()-wAnc<6.0 do local _,_,hR=getChar()if hR and not hR.Anchored and not isTravelScreenLoading()then break end
touchLoopBeat();task.wait(0.12)end
end local didWork=false local riftT0=os.clock()local riftOres=0 local riftExitReason="server_closed"local riftDeadline=os.clock()+1200 local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs local ascSeenAliveAt=0
while state.running and(allowWhenPaused or state.autoQuest)and isInFallenRiftNow()and os.clock()<riftDeadline do
touchLoopBeat()local bossUp,bossId=hasLiveFallenRiftBoss()if bossUp and(bossId=="FallenImmortalAscendant"or bossId=="AscendantBoundHeart")then
ascSeenAliveAt=os.clock()end
if not state.fallenRiftStayAfterBoss and isFallenRiftAllBossesDead()then
if ascSeenAliveAt>0 and(os.clock()-ascSeenAliveAt)<9.0 then
state.statusText="Fallen Rift: Waiting Ascendant harvest drop..."local hEnd=ascSeenAliveAt+9.0
while state.running and(allowWhenPaused or state.autoQuest)and isInFallenRiftNow()and os.clock()<hEnd do
touchLoopBeat()task.wait(0.25)end
end local curOpens=tonumber(workspace:GetAttribute("FallenRiftOpensAt"))or 0
if curOpens>0 then state._fallenRiftClearedOpensAt=curOpens end
if leaveFallenRiftNow(allowWhenPaused)then
didWork=true
riftExitReason="cleared_bosses"break
end
end
if bossUp and fightFn then local riftBossHp=0 local amB=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")if amB then
for _,mb in ipairs(amB:GetChildren())do local mid=tostring(mb:GetAttribute("MobId")or "")if mid=="FallenImmortalAscendant"or mid=="FallenImmortalGeneral"then local mh=mb:FindFirstChildOfClass("Humanoid")if mh and mh.Health>0 and mh.MaxHealth>riftBossHp then riftBossHp=mh.MaxHealth end
end
end
end local riftBossGear=pickSafeBossGearSet(riftBossHp,3.0)equipBestGearSet(riftBossGear,false)pcall(autoEquipBestRelics,"DropLuck",false)local sliceEnd=os.clock()+120
fightFn({mobs={"AscendantBoundHeart","FallenImmortalAscendant","FallenImmortalGeneral"},inCave=false,ignoreGuardDanger=true,ignoreReadiness=true,keepBuffs=true,targetPosition=FALLEN_RIFT_CENTER,gearSet=riftBossGear,text="Fallen Rift Boss: "..tostring(bossId or "Fallen Immortal"),scoreFn=function(m,d)local mid=tostring(m:GetAttribute("MobId")or m.Name)local dist=tonumber(d)or 0
if mid=="AscendantBoundHeart"then return dist-20000 end
if mid=="FallenImmortalAscendant"then return dist-10000 end
if mid=="FallenImmortalGeneral"then return dist-8000 end
return dist
end,},function()if not state.running or(not allowWhenPaused and not state.autoQuest)or not isInFallenRiftNow()or os.clock()>=sliceEnd then
return true
end local stillBoss=hasLiveFallenRiftBoss()return not stillBoss
end,nil)didWork=true
else
if isFlyingNow()then pcall(ensureFlight,false)end local minedChaos=false local veinsF=workspace:FindFirstChild("StudioOnly_MiningVeins")if veinsF and R.MiningRequest then local bestV,bestD=nil,math.huge local _,_,hrp=getChar()for _,v in ipairs(veinsF:GetChildren())do local tier=tonumber(v:GetAttribute("Tier"))or 0 local left=tonumber(v:GetAttribute("Left"))or 0 local pr=v:FindFirstChildWhichIsA("ProximityPrompt",true)
if tier>=6 and left>0 and pr and pr.Enabled then local vp=v:IsA("BasePart")and v.Position or v:GetPivot().Position
if vp.X>14000 and hrp then local d=(vp-hrp.Position).Magnitude
if d<bestD then bestD=d;bestV={prompt=pr,pos=vp}end
end
end
end
if bestV then
state.statusText="Fallen Rift: Mining Primordial Chaos Ore..."if travelTo(bestV.pos+Vector3.new(0,1.5,-2.5),function()return not isInFallenRiftNow()or hasLiveFallenRiftBoss()or(not state.fallenRiftStayAfterBoss and isFallenRiftAllBossesDead())end,true,true)and not hasLiveFallenRiftBoss()and(state.fallenRiftStayAfterBoss or not isFallenRiftAllBossesDead())then
state._mineSession=nil
triggerPrompt(bestV.prompt)local wtM=os.clock()while os.clock()-wtM<3.0 and not state._mineSession and state.running and not hasLiveFallenRiftBoss()do task.wait(0.05)end local ms=state._mineSession
if ms and ms.session then
for sIdx =(ms.index or 1),5 do
if not state.running or ms.ended or hasLiveFallenRiftBoss()then break end
touchLoopBeat()local wt=((sIdx==(ms.index or 1))and(ms.lead or 0.9)or 1.0)+0.8
task.wait(wt)if ms.ended or hasLiveFallenRiftBoss()then break end
pcall(function()R.MiningRequest:InvokeServer("Strike",ms.session,sIdx,0.8)end)end
minedChaos=true
riftOres+=1
didWork=true
end
end
end
end
if not minedChaos and not hasLiveFallenRiftBoss()then
if fightFn then local fightEnd=os.clock()+18
fightFn({mobs=FALLEN_RIFT_MOBS,inCave=false,ignoreGuardDanger=true,ignoreReadiness=true,targetPosition=FALLEN_RIFT_CENTER,gearSet=pickSafeBossGearSet(0,3.0),text="Fallen Rift: Hunting Fallen Court",scoreFn=function(m,d)local mid=tostring(m:GetAttribute("MobId")or m.Name)local dist=tonumber(d)or 0
if mid=="AscendantBoundHeart"then return dist-20000 end
if mid=="FallenImmortalAscendant"then return dist-10000 end
if mid=="FallenImmortalGeneral"then return dist-8000 end
if mid=="FallenImmortalCommander"then return dist-5000 end
if mid=="FallenImmortalWarden"then return dist-3000 end
return dist-1000
end,},function()return not state.running or(not allowWhenPaused and not state.autoQuest)or not isInFallenRiftNow()or os.clock()>=fightEnd or hasLiveFallenRiftBoss()or(not state.fallenRiftStayAfterBoss and isFallenRiftAllBossesDead())end,nil)didWork=true
else
task.wait(0.5)end
end
end
end
if riftExitReason=="server_closed"then
if not state.running or(not allowWhenPaused and not state.autoQuest)then riftExitReason="paused"elseif os.clock()>=riftDeadline then riftExitReason="timeout"end
end
do local gDRx=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDRx then
pcall(gDRx,"COMBAT","RIFT_EXIT",{sec=math.floor((os.clock()-riftT0)*10)/10,ore=riftOres,stay=state.fallenRiftStayAfterBoss==true,reason=riftExitReason,})end
end
state.lastFallenRiftCheck=os.clock()return didWork
end
state._activeFerry=nil
state._soulEchoMap=state._soulEchoMap or{}state._activeSoulTrial=nil
if R.SoulCultEvent and R.SoulCultEvent:IsA("RemoteEvent")then
table.insert(state.conns,R.SoulCultEvent.OnClientEvent:Connect(function(kind,payload)if not state.running then return end
if kind=="ferry"and type(payload)=="table"and payload.id~=nil then local prev=state._activeFerry local wMap={}if type(payload.wraiths)=="table"then
for k,wr in pairs(payload.wraiths)do
if type(wr)=="table"and typeof(wr.pos)=="Vector3"then local wid=wr.id~=nil and wr.id or k
wMap[wid]=wr.pos
elseif typeof(wr)=="Vector3"then
wMap[k]=wr
end
end
end local isNewFerry=(not prev)or(prev.id~=payload.id)state._activeFerry={id=payload.id,pos=payload.pos,phase=payload.phase,gate=typeof(payload.gate)=="Vector3"and payload.gate or(prev and prev.id==payload.id and prev.gate or nil),wraiths=wMap,endsAt=tonumber(payload.endsAt)or(workspace:GetServerTimeNow()+120),startedAt=(not isNewFerry and prev.startedAt)or os.clock(),updatedAt=os.clock(),}if isNewFerry then local _,_,sHrp=getChar()
 local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SOUL","SOUL_FERRY_START",{id=tostring(payload.id),dist=(sHrp and typeof(payload.pos)=="Vector3")and math.floor((payload.pos-sHrp.Position).Magnitude)or-1,target=payload.pos,})end
end
elseif kind=="ferryEnd"and type(payload)=="table"then local prevF=state._activeFerry local durSec=(prevF and prevF.id==payload.id and prevF.startedAt)and(math.floor((os.clock()-prevF.startedAt)*10)/10)or-1
if prevF and prevF.id==payload.id then
state._activeFerry=nil
end local gainNum=tonumber(payload.gain)or 0 local outStr=tostring(payload.outcome or "unknown")local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SOUL","SOUL_FERRY_END",{id=tostring(payload.id or ""),outcome=outStr,gain=gainNum,sec=durSec,status=string.format("%s (+%d in %.1fs)",outStr,gainNum,durSec>=0 and durSec or 0),})end
if gainNum>0 then
state.statusText=string.format("Soul Ferried (%s): +%d Essence",outStr,gainNum)end
elseif kind=="wraith"and type(payload)=="table"and payload.id~=nil then
if state._activeFerry and type(state._activeFerry.wraiths)=="table"then
state._activeFerry.wraiths[payload.id]=nil
end
elseif kind=="echoes"and type(payload)=="table"then
state._soulEchoMap=state._soulEchoMap or{}state._soulEchoIgnore=state._soulEchoIgnore or{}local nowIgn=os.clock()for _,rid in ipairs(payload.remove or{})do
state._soulEchoMap[rid]=nil
end
for _,ec in ipairs(payload.add or{})do
if type(ec)=="table"and ec.id~=nil and typeof(ec.pos)=="Vector3"and(state._soulEchoIgnore[ec.id]or 0)<=nowIgn then
state._soulEchoMap[ec.id]={id=ec.id,pos=ec.pos,kind=ec.kind,exp=nowIgn+580}end
end
elseif kind=="echoHeard"and type(payload)=="table"then
if state._soulEchoMap and payload.id~=nil then
state._soulEchoMap[payload.id]=nil
end
if payload.id~=nil then
state._soulEchoIgnore=state._soulEchoIgnore or{}state._soulEchoIgnore[payload.id]=os.clock()+600
end
elseif kind=="trial"and type(payload)=="table"then
state._furnaceHolding=nil
state._activeSoulBeast=nil
state._activeSoulTrial={id=payload.id,body=typeof(payload.body)=="Vector3"and payload.body or nil,startedAt=os.clock(),}elseif kind=="trialEnd"then
state._activeSoulTrial=nil
state._activeSoulBeast=nil
if state._furnaceHolding~=nil then
state._furnaceHolding=nil
if R.SoulCultRequest then
task.spawn(function()pcall(function()R.SoulCultRequest:InvokeServer("FurnaceHold",false)end)end)end
end
elseif kind=="dive"or kind=="DiveStart"or(type(payload)=="table"and type(payload.thoughts)=="table")then
state._soulDiveSession=payload
if state.autoSoulCultivation and R.SoulCultRequest and type(payload)=="table"and type(payload.thoughts)=="table"then local startedAt=tonumber(payload.startedAt)or workspace:GetServerTimeNow()for _,th in ipairs(payload.thoughts)do
if type(th)=="table"and th.id~=nil and not th.dark then local tid=th.id local spawnWait=math.max(0.10,(startedAt+(tonumber(th.t0)or tonumber(th.at)or 0))-workspace:GetServerTimeNow()+0.22)task.delay(spawnWait,function()if state.running and state._soulDiveSession~=nil then
pcall(function()R.SoulCultRequest:InvokeServer("DiveCatch",tid)end)end
end)end
end
end
elseif kind=="diveEnd"or kind=="DiveEnd"then
state._soulDiveSession=nil
elseif kind=="gaze"and type(payload)=="table"and typeof(payload.pos)=="Vector3"then
state._activeSoulGaze={pos=payload.pos,radius=tonumber(payload.radius)or 40,endsAt=tonumber(ReplicatedStorage:GetAttribute("SoulGazeEndsAt"))or(workspace:GetServerTimeNow()+120),}elseif kind=="gazeEnd"then
state._activeSoulGaze=nil
elseif kind=="Thought"and type(payload)=="table"and payload.id~=nil and not payload.dark then
if state.autoSoulCultivation and R.SoulCultRequest then
task.delay(0.08,function()if state.running then pcall(function()R.SoulCultRequest:InvokeServer("DiveCatch",payload.id)end)end
end)end
elseif kind=="court"or kind=="CourtCue"or kind=="Court"then
if state.autoSoulCultivation and R.SoulCultRequest then
if type(payload)=="table"and tonumber(payload.t0)and tonumber(payload.speed)then local cNum=payload.court
state._courtToken=(state._courtToken or 0)+1 local myTok=state._courtToken local t0=tonumber(payload.t0)local spd=tonumber(payload.speed)or 0.6 local ph=tonumber(payload.phase)or 0 local lurch=tonumber(payload.lurch)or 0 local zone=tonumber(payload.zone)or 0.16 local dl=tonumber(payload.deadline)or(t0+7)task.spawn(function()while state.running and state._courtToken==myTok do local nowS=workspace:GetServerTimeNow()if nowS>=dl-0.12 then
pcall(function()R.SoulCultRequest:InvokeServer("CourtPress")end)break
end
if nowS>=t0+0.04 then local dt=nowS-t0 local ang=6.283185307179586*spd*dt+ph
if lurch>0 then ang=ang+lurch*2*math.sin(2.324778563656447*dt)end
if math.abs(math.sin(ang))<=zone*0.45 then
pcall(function()R.SoulCultRequest:InvokeServer("CourtPress")end)break
end
end
RunService.Heartbeat:Wait()end
end)else
task.delay(0.05,function()if state.running then pcall(function()R.SoulCultRequest:InvokeServer("CourtPress")end)end
end)end
end
elseif kind=="courtMark"then
state._courtToken=(state._courtToken or 0)+1
elseif kind=="beast"and type(payload)=="table"and typeof(payload.pos)=="Vector3"then local prevB=state._activeSoulBeast
state._activeSoulBeast={pos=payload.pos,touches=tonumber(payload.touches)or 0,hits=tonumber(payload.hits)or 0,endsAt=tonumber(payload.endsAt)or(workspace:GetServerTimeNow()+120),chargeUntil=(prevB and prevB.chargeUntil)or 0,chargeFrom=(prevB and prevB.chargeFrom)or payload.pos,}elseif kind=="beastWind"then
if state._activeSoulBeast then
state._activeSoulBeast.chargeUntil=os.clock()+1.85
state._activeSoulBeast.chargeFrom=state._activeSoulBeast.pos
else
state._activeSoulBeast={pos=nil,touches=0,hits=0,endsAt=workspace:GetServerTimeNow()+120,chargeUntil=os.clock()+1.85}end
elseif kind=="beastTouch"then
if state._activeSoulBeast then
state._activeSoulBeast.touches=tonumber(type(payload)=="table"and payload.touches)or((state._activeSoulBeast.touches or 0)+1)state._activeSoulBeast.chargeUntil=0
end
elseif(kind=="furnace"or kind=="Furnace")and type(payload)=="table"then
if state.autoSoulCultivation and R.SoulCultRequest then local heatV=tonumber(payload.heat or payload.pos or payload.value or 0.5)or 0.5 local lowV=tonumber(payload.low)local highV=tonumber(payload.high)local midV=(lowV and highV)and((lowV+highV)*0.5)or(tonumber(payload.center or payload.target or 0.5)or 0.5)local wantHold=state._furnaceHolding
if wantHold==nil then
wantHold=(heatV<midV)elseif heatV<midV-0.025 then
wantHold=true
elseif heatV>midV+0.025 then
wantHold=false
end
if wantHold~=state._furnaceHolding then
state._furnaceHolding=wantHold
task.spawn(function()pcall(function()R.SoulCultRequest:InvokeServer("FurnaceHold",wantHold)end)end)end
end
end
end))end
local SOUL_TALENT_PRIORITY={"Ferryman","KeenEars","QuickReturn","EyeSeeker","SteadyHeart","LongCord","StillSea"}
local SOUL_OPEN_PLAIN=Vector3.new(-1290,101,20)
local SOUL_UPGRADE_COSTS={500,750,1700,2500,7000,11000,17000,24000,120000,240000}
local SOUL_UPGRADE_TRACKS={"QiFlow","PhysiqueFlow","RootedBody"}
local function areAllSoulUpgradesMaxed()for _,tr in ipairs(SOUL_UPGRADE_TRACKS)do
if(tonumber(lp:GetAttribute("SoulUpgrade"..tr))or 0)<10 then return false end
end
return true
end
local function getNextSoulUpgradeBuy(essNow)local bestTr,bestCost=nil,math.huge
for _,tr in ipairs(SOUL_UPGRADE_TRACKS)do local lv=tonumber(lp:GetAttribute("SoulUpgrade"..tr))or 0
if lv<10 then local cost=SOUL_UPGRADE_COSTS[lv+1]or math.huge
if essNow>=cost and cost<bestCost then
bestCost=cost
bestTr=tr
end
end
end
return bestTr,bestCost
end
local function needsMoreSoulEssence(soulStage,ess,cap)if soulStage<6 then return cap<=0 or ess<cap end
return not areAllSoulUpgradesMaxed()end
local function isSoulDiveSupported()if state._soulDiveUnsupported then return false end local scMod=ReplicatedStorage:FindFirstChild("SoulCultivation")and ReplicatedStorage.SoulCultivation:FindFirstChild("Config")if scMod then
 local okC,cfg=pcall(require,scMod)if okC and type(cfg)=="table"and type(cfg.Trainings)=="table"then
for _,tr in pairs(cfg.Trainings)do
if type(tr)=="table"and tr.id=="Dive"then return true end
end
state._soulDiveUnsupported=true
return false
end
end
return false
end
local function getSafeDayEchoEnd(isMajor)if tostring(lp:GetAttribute("SoulTalents")or ""):find("QuickReturn",1,true)then return 16.3 end
return isMajor and 15.6 or 13.8
end
local function getSoulClockHour()local scMod=ReplicatedStorage:FindFirstChild("SoulCultivation")and ReplicatedStorage.SoulCultivation:FindFirstChild("Config")if scMod then local okC,cfg=pcall(require,scMod)if okC and type(cfg)=="table"and type(cfg.clock)=="function"then local okH,hr=pcall(cfg.clock,workspace:GetServerTimeNow())if okH and type(hr)=="number"then return hr end
end
end
return game:GetService("Lighting").ClockTime
end
local function isSoulNightNow()local hr=getSoulClockHour()return hr>=19.0 or hr<5.0
end
local function findMySoulBodyPos()local bodies=workspace:FindFirstChild("SoulBodies")if bodies then
for _,sb in ipairs(bodies:GetChildren())do local ow=tonumber(sb:GetAttribute("SoulOwner")or sb:GetAttribute("OwnerUserId"))if ow==lp.UserId or sb.Name==(lp.Name.."'s body")then local hrpB=sb:FindFirstChild("HumanoidRootPart")if hrpB and hrpB:IsA("BasePart")then return hrpB.Position end local okP,p=pcall(function()return sb:IsA("BasePart")and sb.Position or sb:GetPivot().Position end)if okP and typeof(p)=="Vector3"then return p end
end
end
end
return nil
end
do local soulNcSaved={}local soulNcOn=false
table.insert(state.conns,RunService.Stepped:Connect(function()local isProj=state.running and lp:GetAttribute("SoulProjected")==true local c=lp.Character
if not(isProj and c)then
if soulNcOn then
soulNcOn=false
for p,orig in pairs(soulNcSaved)do
if p and p.Parent then pcall(function()p.CanCollide=orig end)end
end
soulNcSaved={}end
return
end local nowStepped=os.clock()local wantNc=(state.soulNoclipSnap==true)and((isFlyingNow()and nowStepped<(state._soulSmartPhaseUntil or 0))or nowStepped<(state._soulSnapPhaseUntil or 0))if wantNc then
soulNcOn=true
for _,p in ipairs(c:GetDescendants())do
if p:IsA("BasePart")then
if soulNcSaved[p]==nil then soulNcSaved[p]=p.CanCollide end
if p.CanCollide then p.CanCollide=false end
end
end
elseif soulNcOn then
soulNcOn=false
for p,orig in pairs(soulNcSaved)do
if p and p.Parent then pcall(function()p.CanCollide=orig end)end
end
soulNcSaved={}local rStop=c:FindFirstChild("HumanoidRootPart")if rStop then local vStop=rStop.AssemblyLinearVelocity
if vStop.Y<0 then rStop.AssemblyLinearVelocity=Vector3.new(vStop.X,0,vStop.Z)end
end
end local hrpN=c:FindFirstChild("HumanoidRootPart")if hrpN then local pN=hrpN.Position local safeY=nil
if isYellowSpringsPos(pN)then
if pN.Y<508 then safeY=532 end
elseif isCavePos(pN)then
if pN.Y<475 then safeY=515 end
elseif pN.Y<12 then
safeY=42
end
if safeY then local vel=hrpN.AssemblyLinearVelocity local rotN=hrpN.CFrame-hrpN.CFrame.Position
hrpN.CFrame=CFrame.new(pN.X,safeY,pN.Z)*rotN
hrpN.AssemblyLinearVelocity=Vector3.new(vel.X,math.max(0,vel.Y),vel.Z)local gDR=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDR then pcall(gDR,"SOUL","SOUL_RESCUE",{mode="floor_rescue",fromY=math.floor(pN.Y),toY=safeY})end
end
end
end))end
local function trySoulShortSnap(targetPos,bodyPos,allowNearBody,snapMaxDist)if state.soulNoclipSnap~=true or lp:GetAttribute("SoulProjected")~=true or typeof(targetPos)~="Vector3"then return false end local nowS=os.clock()if nowS<(state._soulSnapBackoffUntil or 0)or nowS<(state._soulSnapNextAt or 0)then return false end local _,_,hrp=getChar()if not hrp then return false end local prevSnap=state._soulLastSnap
if prevSnap and(nowS-prevSnap.at)<=0.85 and(nowS-prevSnap.at)>=0.08 then
if(hrp.Position-prevSnap.to).Magnitude>18 and(hrp.Position-prevSnap.from).Magnitude<(prevSnap.to-prevSnap.from).Magnitude*0.5 then
state._soulSnapRbCount=((nowS-(state._soulSnapRbAt or 0))<=6 and(state._soulSnapRbCount or 0)or 0)+1
state._soulSnapRbAt=nowS
state._soulLastSnap=nil
if state._soulSnapRbCount>=2 then
state._soulSnapBackoffUntil=nowS+30
state._soulSnapRbCount=0
return false
end
end
end local maxD=snapMaxDist or 60 local dist=(targetPos-hrp.Position).Magnitude
if dist>maxD or dist<2.0 then return false end
if not allowNearBody and bodyPos and(targetPos-bodyPos).Magnitude<20 then return false end local landY=targetPos.Y
 local exS=buildNavExcludes()local fl=allowNearBody
and rayFloor(targetPos+Vector3.new(0,3.5,0),-10,exS)or rayFloor(targetPos+Vector3.new(0,10,0),-28,exS)if fl and fl.Material~=Enum.Material.Water and landY<fl.Position.Y+3.0 then
landY=fl.Position.Y+3.0
end local destP=Vector3.new(targetPos.X,landY,targetPos.Z)local fromP=hrp.Position
for _,vPos in ipairs(getSectGateVeils())do local hD=Vector2.new(destP.X-vPos.X,destP.Z-vPos.Z).Magnitude
if hD<24 and destP.Y>=vPos.Y-14 and destP.Y<vPos.Y+26 then
destP=Vector3.new(destP.X,vPos.Y+29,destP.Z)else local seg=Vector2.new(destP.X-fromP.X,destP.Z-fromP.Z)local l2=seg.X*seg.X+seg.Y*seg.Y
if l2>1e-4 then local ts=math.clamp(((vPos.X-fromP.X)*seg.X+(vPos.Z-fromP.Z)*seg.Y)/l2,0,1)local hMid=Vector2.new(fromP.X+seg.X*ts-vPos.X,fromP.Z+seg.Y*ts-vPos.Z).Magnitude local yMid=fromP.Y+(destP.Y-fromP.Y)*ts
if hMid<20 and yMid>=vPos.Y-14 and yMid<vPos.Y+24 then
return false
end
end
end
end
state._soulSnapPhaseUntil=nowS+0.10 local rot=hrp.CFrame-hrp.CFrame.Position
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.CFrame=CFrame.new(destP)*rot
state._soulSnapNextAt=nowS+0.16
state._soulLastSnap={from=fromP,to=destP,at=nowS}return true
end
local function returnSoulToBody(bodyPos)local fn=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.returnSoulToBody
if fn then return fn(bodyPos)end
return lp:GetAttribute("SoulProjected")~=true
end
local function findNearestLiveSoulEcho()if type(state._soulEchoMap)~="table"then return nil end local nowE=os.clock()
 local _,_,hrpE=getChar()local projNowE=(lp:GetAttribute("SoulProjected")==true)local curCaveE=hrpE~=nil and isCavePos(hrpE.Position)local curYSE=hrpE~=nil and isYellowSpringsPos(hrpE.Position)local bestEc,bestD=nil,math.huge
for eid,ec in pairs(state._soulEchoMap)do
if not ec or(ec.exp and ec.exp<=nowE)or typeof(ec.pos)~="Vector3"then
state._soulEchoMap[eid]=nil
elseif ec.pos.X<14000 and(not isCavePos(ec.pos)or isYellowSpringsPos(ec.pos))and not isInsideSectGateVeil(ec.pos)and((not projNowE)or(isCavePos(ec.pos)==curCaveE and isYellowSpringsPos(ec.pos)==curYSE))then local d=hrpE and(hrpE.Position-ec.pos).Magnitude or 0
if d<bestD then bestD=d;bestEc=ec end
end
end
return bestEc
end
local function hasActiveSoulGaze()local gz=state._activeSoulGaze
if type(gz)~="table"or typeof(gz.pos)~="Vector3"then return false end local srvEnd=tonumber(ReplicatedStorage:GetAttribute("SoulGazeEndsAt"))or gz.endsAt or 0
if srvEnd<=workspace:GetServerTimeNow()then
state._activeSoulGaze=nil
return false
end
return true
end
local function isSoulNightWorkReady()if not state.autoSoulCultivation or lp:GetAttribute("SoulCultivationUnlocked")~=true then return false end
if lp:GetAttribute("InFallenRift")==true then return false end local curTrial=tostring(lp:GetAttribute("SoulTrial")or "")if curTrial=="SeveredCord"or curTrial=="SoulFurnace"or curTrial=="TenCourts"or curTrial=="BeastAwakening"then return true end
if getUnspentSoulTalentPoints()>0 then return true end local soulStage=tonumber(lp:GetAttribute("SoulStage"))or 1
 local ess=tonumber(lp:GetAttribute("SoulEssence"))or 0 local cap=tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500 local nowSrv=workspace:GetServerTimeNow()local readyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0 local projReady=(lp:GetAttribute("SoulProjected")==true)or(nowSrv>=readyAt and os.clock()>=(state._soulNightCooldownUntil or 0))if soulStage>=6 and getNextSoulUpgradeBuy(ess)~=nil then return true end
if cap>0 and ess>=cap and(soulStage==1 or soulStage==3 or soulStage==4 or soulStage==5)then return projReady end local needEss=needsMoreSoulEssence(soulStage,ess,cap)if soulStage>=5 and needEss and hasActiveSoulGaze()then return true end
if soulStage>=3 and needEss and lp:GetAttribute("SoulProjected")~=true and isSoulDiveSupported()then local diveReadyAt=tonumber(lp:GetAttribute("SoulDiveReadyAt"))or 0
if nowSrv>=diveReadyAt and os.clock()>=(state._nextSoulDiveAt or 0)then return true end
end local clkH=getSoulClockHour()local pendE=state._pendingBossEchoPos local hasPendEcho=(pendE~=nil and os.clock()<(pendE.exp or 0)and not isInsideSectGateVeil(pendE.pos))local safeDayEchoWindow=(clkH>=5.0 and clkH<getSafeDayEchoEnd(hasPendEcho and pendE.major))if not((state.soulOnlyFocusMode or state.soulDualTask)and soulStage>=5 and clkH>=5.0 and clkH<18.2)then
if soulStage>=2 and needEss and projReady and safeDayEchoWindow and(findNearestLiveSoulEcho()~=nil or hasPendEcho)then
return true
end
end
if not isSoulNightNow()then return false end
if not needEss then return false end
return projReady
end
E.SOUL_OPEN_PLAIN,E.SOUL_TALENT_PRIORITY,E.areAllSoulUpgradesMaxed,E.findMySoulBodyPos,E.findNearestLiveSoulEcho,E.getFallenRiftClockInfo,E.getForgeMatDeficits,E.getNextSoulUpgradeBuy=SOUL_OPEN_PLAIN,SOUL_TALENT_PRIORITY,areAllSoulUpgradesMaxed,findMySoulBodyPos,findNearestLiveSoulEcho,getFallenRiftClockInfo,getForgeMatDeficits,getNextSoulUpgradeBuy
E.getSafeDayEchoEnd,E.getSoulClockHour,E.getUnspentSoulTalentPoints,E.hasActiveSoulGaze,E.hasUrgentUpdate1Work,E.isFallenRiftOpenNow,E.isSoulDiveSupported,E.isSoulNightNow=getSafeDayEchoEnd,getSoulClockHour,getUnspentSoulTalentPoints,hasActiveSoulGaze,hasUrgentUpdate1Work,isFallenRiftOpenNow,isSoulDiveSupported,isSoulNightNow
E.isSoulNightWorkReady,E.leaveFallenRiftNow,E.needsMoreSoulEssence,E.returnSoulToBody,E.runFallenRiftCycle,E.runForgeMatGatherCycle,E.runGhostMarketBuyer,E.runSoulEchoBossHunt=isSoulNightWorkReady,leaveFallenRiftNow,needsMoreSoulEssence,returnSoulToBody,runFallenRiftCycle,runForgeMatGatherCycle,runGhostMarketBuyer,runSoulEchoBossHunt
E.runWinterFortuneCycle,E.trySoulShortSnap=runWinterFortuneCycle,trySoulShortSnap
