local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local RunService=game:GetService("RunService")
local autoClaimSectFree,autoCombineMapFragments,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots,autoRefineMaxedManuals,autoSaveNearestShrine,autoUpgradeMeridians,autoUpgradePathsAndLaws=E.autoClaimSectFree,E.autoCombineMapFragments,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots,E.autoRefineMaxedManuals,E.autoSaveNearestShrine,E.autoUpgradeMeridians,E.autoUpgradePathsAndLaws
local canEntryBreakthrough,checkAndMendGear,checkMerchantForManuals,claimAllRewards,clearFlightAttrs,collectMapChests,ensureCaveState,ensureFlight,ensureSectBaseExit,ensureSmithyState=E.canEntryBreakthrough,E.checkAndMendGear,E.checkMerchantForManuals,E.claimAllRewards,E.clearFlightAttrs,E.collectMapChests,E.ensureCaveState,E.ensureFlight,E.ensureSectBaseExit,E.ensureSmithyState
local ensureYellowSpringsState,equipBestGearSet,farmStonesForManual,getBreakthroughInfoCached,getChar,getQuestById,getQuestStateCached,getUnlockedStations,grindPathAndLaw,hasReadyMapChest=E.ensureYellowSpringsState,E.equipBestGearSet,E.farmStonesForManual,E.getBreakthroughInfoCached,E.getChar,E.getQuestById,E.getQuestStateCached,E.getUnlockedStations,E.grindPathAndLaw,E.hasReadyMapChest
local hasReadyOpBossHunt,huntOpBossDrops,isActivelyTraining,isFallenRiftOpenNow,isFlyingNow,isInCaveNow,isInSectBaseNow,isInSmithyNow,isInTrialOrBreakthrough,isSoulNightWorkReady=E.hasReadyOpBossHunt,E.huntOpBossDrops,E.isActivelyTraining,E.isFallenRiftOpenNow,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInSmithyNow,E.isInTrialOrBreakthrough,E.isSoulNightWorkReady
local isYellowSpringsPos,leaveStation,lp,maybeMeasureStele,needsHeavensBlessing,pickFastestStatToFarm,processQuest,recoverForBoss,rescueIfUnderground,runAutoMining=E.isYellowSpringsPos,E.leaveStation,E.lp,E.maybeMeasureStele,E.needsHeavensBlessing,E.pickFastestStatToFarm,E.processQuest,E.recoverForBoss,E.rescueIfUnderground,E.runAutoMining
local runBossReplays,runFallenRiftCycle,runForgeMatGatherCycle,runForgeUpgradeCycle,runGhostMarketBuyer,runSoulCultivationCycle,runSoulEchoBossHunt,runWinterFortuneCycle,sendAntiAfkPulse,shouldFarmStonesForManual=E.runBossReplays,E.runFallenRiftCycle,E.runForgeMatGatherCycle,E.runForgeUpgradeCycle,E.runGhostMarketBuyer,E.runSoulCultivationCycle,E.runSoulEchoBossHunt,E.runWinterFortuneCycle,E.sendAntiAfkPulse,E.shouldFarmStonesForManual
local state,stepSoulProjection,syncAutoPausePills,touchLoopBeat,trainAtStation,travelTo,tryBreakthrough,tryClaimHeavensBlessing,tryUseBossSummonTickets=E.state,E.stepSoulProjection,E.syncAutoPausePills,E.touchLoopBeat,E.trainAtStation,E.travelTo,E.tryBreakthrough,E.tryClaimHeavensBlessing,E.tryUseBossSummonTickets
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
state.lastLoopBeat=os.clock()pcall(function()local gS0=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSampleWatchdog
if gS0 then gS0(nil)end
end)state._mainThread=task.spawn(function()local function runLoopMaintenance(withStele)local mT0=os.clock()local slowName,slowSec=nil,0 local function runStep(nm,fn,a1,a2)local sT=os.clock()pcall(fn,a1,a2)local dt=os.clock()-sT
if dt>slowSec then slowSec=dt;slowName=nm end
end local maintCtx=(state.endgameStatMode=="Physique")and "Physique"or(state.endgameStatMode=="Qi"and "Qi")or(state._lastRootsCtx=="Physique"and "Physique")or "Qi"runStep("claimAllRewards",claimAllRewards)runStep("autoUpgradeMeridians",autoUpgradeMeridians)if withStele then runStep("maybeMeasureStele",maybeMeasureStele)end
runStep("autoEquipBestTitle",autoEquipBestTitle,maintCtx)runStep("autoOptimizeBloodline",autoOptimizeBloodline,maintCtx)runStep("autoOptimizeAptitude",autoOptimizeAptitude)runStep("autoOptimizeRoots",autoOptimizeRoots,false,maintCtx)runStep("autoClaimSectFree",autoClaimSectFree)runStep("runWinterFortuneCycle",runWinterFortuneCycle,false)runStep("autoCombineMapFragments",autoCombineMapFragments)
runStep("autoRefineMaxedManuals",autoRefineMaxedManuals)runStep("autoUpgradePathsAndLaws",autoUpgradePathsAndLaws,false)local mTot=os.clock()-mT0
if mTot>1.5 then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SYS","MAINT_SLOW",{sec=math.floor(mTot*100)/100,task=tostring(slowName or "unknown"),taskSec=math.floor(slowSec*100)/100,})end
end
end
if state.autoQuest and not state.soulOnlyFocusMode and lp:GetAttribute("InFallenRift")~=true and not(state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow())then
runLoopMaintenance(false)end
while state.running and state.loopGen==myGen do local loopTick0=os.clock()touchLoopBeat()if state._manualU1Task then
task.wait(0.3)elseif not state.autoQuest then
state.statusText="Paused"task.wait(0.4)elseif isInSectBaseNow()then
pcall(ensureSectBaseExit,function()return not state.running or not state.autoQuest end)task.wait(0.3)elseif state.soulOnlyFocusMode then
pcall(rescueIfUnderground,nil)state.autoSoulCultivation=true local gS=getgenv and getgenv().__TocEnv local sStage=tonumber(lp:GetAttribute("SoulStage"))or 1 local sEss=tonumber(lp:GetAttribute("SoulEssence"))or 0 local sCap=tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500
if lp:GetAttribute("InFallenRift")==true then
state.statusText="Soul-Only: Waiting to exit Fallen Rift..."task.wait(1.0)elseif isSoulNightWorkReady and isSoulNightWorkReady()then local okSc,errSc=pcall(runSoulCultivationCycle,false)if not okSc then
state.statusText="Soul Cycle Error: "..tostring(errSc):sub(1,60)local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SYS","LUA_ERR",{msg=tostring(errSc),status="runSoulCultivationCycle"})end
end
task.wait(0.25)elseif sCap>0 and sEss>=sCap and sStage==2 then
state.statusText="Soul Breakthrough Ready (Stage 2->3): Waiting manual Mirror trial!"task.wait(1.5)elseif sStage>=6 and gS and gS.areAllSoulUpgradesMaxed and gS.areAllSoulUpgradesMaxed()then
state.statusText=string.format("Soul-Only: STAGE 6 + ALL UPGRADES MAXED 10/10! (%d Ess)",sEss)task.wait(2.0)else local clkNow=(gS and gS.getSoulClockHour and gS.getSoulClockHour())or 12 local didEchoBoss=false local readyInS=math.max(0,(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)-workspace:GetServerTimeNow())local hasQR=tostring(lp:GetAttribute("SoulTalents")or ""):find("QuickReturn",1,true)~=nil local echoCut=hasQR and 16.3 or 15.6
 local pendE=state._pendingBossEchoPos local hasPendE=(pendE~=nil and os.clock()<(pendE.exp or 0))local needMoreS=(gS and gS.needsMoreSoulEssence)and gS.needsMoreSoulEssence(sStage,sEss,sCap)or(sStage<6 or sEss<sCap)if sStage>=2 and clkNow>=5.0 and clkNow<echoCut and readyInS<=65 and not hasPendE and needMoreS and not isInTrialOrBreakthrough()then local okE,resE=pcall(runSoulEchoBossHunt)didEchoBoss=(okE and resE==true)end
if not didEchoBoss then local waitAtEcho=hasPendE and clkNow>=5.0 and clkNow<echoCut and readyInS<=75
if isInSmithyNow()then pcall(ensureSmithyState,false)end local _,_,yHrp=getChar()if yHrp and isYellowSpringsPos(yHrp.Position)then pcall(ensureYellowSpringsState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end local plainPos=(waitAtEcho and typeof(pendE.pos)=="Vector3")and pendE.pos or((gS and gS.SOUL_OPEN_PLAIN)or Vector3.new(-1290,101,20))local _,hmS,hrpS=getChar()if hrpS and(hrpS.Position-plainPos).Magnitude>(waitAtEcho and 65 or 35)then
state.statusText=waitAtEcho and "Soul-Only: Holding near Boss Echoes..."or "Soul-Only: Moving to flat open plain for Night..."pcall(travelTo,plainPos,function()return not state.running or not state.autoQuest or not state.soulOnlyFocusMode or(isSoulNightWorkReady and isSoulNightWorkReady())end)else
if isFlyingNow()then pcall(ensureFlight,false)end
pcall(equipBestGearSet,"Soul",false)if not isActivelyTraining()and hmS then local cS=lp.Character local toolS=cS and(cS:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering"))if toolS then
if toolS.Parent~=cS then pcall(function()hmS:EquipTool(toolS)end)end
pcall(function()toolS:Activate()end)end
end local hrsToNight=(clkNow>=19 or clkNow<5)and 0 or math.max(0,19.0-clkNow)state.statusText=waitAtEcho
and string.format("Soul-Only: Waiting %ds at Echo Cluster (%d/%d Ess)",math.ceil(readyInS),sEss,sCap)or string.format("Soul-Only: Meditating on Plain (%d/%d Ess | Night in %dm%02ds)",sEss,sCap,math.floor(hrsToNight),math.floor((hrsToNight%1)*60))task.wait(1.0)end
end
end
elseif state.bossRecovery then local ok,err=pcall(recoverForBoss,state.bossRecovery)if not ok then
state.statusText="Boss training error: "..tostring(err)task.wait(5)end
else
pcall(rescueIfUnderground,nil)local gateGrindActive=state.autoPathLaw and(state._needLooseGate or state._needUndyingGate)local urgentBoss=state.autoBossHunt and not isInTrialOrBreakthrough()and hasReadyOpBossHunt(true,gateGrindActive)local urgentChest=state.autoChests and not gateGrindActive and not isInTrialOrBreakthrough()and hasReadyMapChest(true,false,nil,true)pcall(checkAndMendGear)pcall(tryUseBossSummonTickets)do
 local gLm=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagRecordMainLoopMs
if gLm then pcall(gLm,(os.clock()-loopTick0)*1000)end
end
if state.autoFallenRift and not state.bossRecovery and not isInTrialOrBreakthrough()and isFallenRiftOpenNow()then
pcall(runFallenRiftCycle,false)end
if workspace:GetAttribute("GhostMarketOpen")~=true then
state._gmNightCleared=false
elseif state.autoGhostMarket and not state._gmNightCleared and not state.bossRecovery and not isInTrialOrBreakthrough()and os.clock()-(state.lastGhostMarketCheck or 0)>=90 then
pcall(runGhostMarketBuyer,false)end
if state.autoWinterFortune and not state.bossRecovery and not isInTrialOrBreakthrough()and(tonumber(lp:GetAttribute("AuspiciousSnowEndsAt"))or 0)>workspace:GetServerTimeNow()then
pcall(runWinterFortuneCycle,false)end local urgentSuperBoss=state.autoBossHunt and not isInTrialOrBreakthrough()and hasReadyOpBossHunt(true,true)if urgentSuperBoss then
pcall(huntOpBossDrops,nil,true)end
if state.autoSoulCultivation and not state.bossRecovery and not isInTrialOrBreakthrough()and isSoulNightWorkReady and isSoulNightWorkReady()then
pcall(runSoulCultivationCycle,false)end
if urgentBoss then
pcall(huntOpBossDrops,nil,gateGrindActive)end
if state.autoBossReplays and not gateGrindActive and not state.bossRecovery and not isInTrialOrBreakthrough()then
pcall(runBossReplays,false)end
if state.autoChests and not gateGrindActive and not state.bossRecovery and not isInTrialOrBreakthrough()and(urgentChest or hasReadyMapChest(true,false,nil,true))then
pcall(collectMapChests,false,true)end
if os.clock()-(state.lastMaintAt or 0)>=10 then
state.lastMaintAt=os.clock()runLoopMaintenance(true)end
if not state.bossRecovery and not isInTrialOrBreakthrough()then
pcall(checkMerchantForManuals,false)end
if not state.savedShrineId then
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
nextQuest=nextQuest or pickMain("Ready")or pickSide({Ready=true,Active=true})or pickSide({Available=true},true)or pickMain("Active")or pickMain("Available",true)if state.autoBossHunt and not state.bossRecovery and hasReadyOpBossHunt(false,gateGrindActive)then
pcall(huntOpBossDrops,nil,gateGrindActive)end
if state.autoChests and not gateGrindActive and not state.bossRecovery and hasReadyMapChest(true,false,nil,true)then
pcall(collectMapChests,false,true)end
if shouldFarmStonesForManual()then
pcall(farmStonesForManual)pcall(checkMerchantForManuals,false)elseif nextQuest then local okRun,err=pcall(processQuest,nextQuest)if not okRun then
state.statusText="Err: "..tostring(err)task.wait(1)end
else
state.questText="Max Farm / Endgame"state.objText="Fastest Realm & Gear Grind"maybeMeasureStele()local didBreak=tryBreakthrough("Physique")or tryBreakthrough("Qi")if not didBreak then
pcall(autoUpgradePathsAndLaws,false)local didPathGrind=false
if not state.bossRecovery then local okPG,pgRes=pcall(grindPathAndLaw)didPathGrind=okPG and pgRes==true
end local didMineOrForge=false
if not didPathGrind and state.autoMining and os.clock()-(state.lastMiningCheck or 0)>=60 then
state.lastMiningCheck=os.clock()local okM,mRes=pcall(runAutoMining,3,1)didMineOrForge=okM and mRes==true
end
if not didPathGrind and(state.autoForge or state.autoBiSForge)and os.clock()-(state.lastForgeCheck or 0)>=45 then
state.lastForgeCheck=os.clock()local okF,fRes=pcall(runForgeUpgradeCycle)didMineOrForge=didMineOrForge or(okF and fRes==true)end
if not didPathGrind and not didMineOrForge and not state.bossRecovery and state.autoGatherForgeMats and os.clock()-(state.lastForgeMatGatherCheck or 0)>=20 then
state.lastForgeMatGatherCheck=os.clock()local okG,gRes=pcall(runForgeMatGatherCycle,false)didMineOrForge=didMineOrForge or(okG and gRes==true)end local didSoulCult=false
if not didPathGrind and not didMineOrForge and not state.bossRecovery and state.autoSoulCultivation and os.clock()-(state.lastSoulCultCheck or 0)>=30 then local okS,sRes=pcall(runSoulCultivationCycle,false)didSoulCult=okS and sRes==true
end local huntedBoss=false
if not didPathGrind and not didSoulCult and state.autoBossHunt and hasReadyOpBossHunt(false)then local huntOk,huntResult=pcall(huntOpBossDrops)huntedBoss=huntOk and huntResult==true
end
if state.autoChests and not state.bossRecovery and hasReadyMapChest(true,false,nil,true)then
pcall(collectMapChests,false,true)end
if not didPathGrind and not didMineOrForge and not didSoulCult and not huntedBoss and not state.bossRecovery then
pcall(stepSoulProjection)local okB,bInfo=getBreakthroughInfoCached(6.0)local statMode=state.endgameStatMode or "Auto"local statToFarm
if statMode=="Qi"then
statToFarm="qi"elseif statMode=="Physique"then
statToFarm="physique"else
statToFarm=pickFastestStatToFarm(okB and bInfo or nil)end local statCap=statToFarm=="qi"and "Qi"or "Physique"if needsHeavensBlessing(statCap)then
pcall(tryClaimHeavensBlessing,statCap)end local wantedSpot=(statToFarm=="qi")and state.endgameQiStation or state.endgameBodyStation local filterSet=nil
if wantedSpot and wantedSpot~="Auto"then local chk=getUnlockedStations(statCap,{[wantedSpot]=true})if #chk>0 then
filterSet={[wantedSpot]=true}end
end local startRev=state.endgameConfigRev or 0
state.objText=string.format("Endgame [%s]: %s (%s)",statMode,statCap,filterSet and wantedSpot or "Auto Best")trainAtStation(statToFarm,filterSet,nil,function()if not state.autoQuest then return true end
if(state.endgameConfigRev or 0)~=startRev then return true end
if state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then
return true
end local okC,bi=getBreakthroughInfoCached(8.0)if okC and bi then local sNow=workspace:GetServerTimeNow()if canEntryBreakthrough(bi.Physique,sNow)or canEntryBreakthrough(bi.Qi,sNow)then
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
pcall(function()local LogService=game:GetService("LogService")table.insert(state.conns,LogService.MessageOut:Connect(function(msg,mType)if not state.running or mType~=Enum.MessageType.MessageError then return end local sMsg=tostring(msg or "")if sMsg:find("toc_",1,true)or sMsg:find("TocAutoQuest",1,true)then
 local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SYS","LUA_ERR",{err=sMsg:sub(1,220)})end
end
end))end)state._watchdogThread=task.spawn(function()local lastAntiAfk=os.clock()local lastDiagSample=0
while state.running do
pcall(syncAutoPausePills)if os.clock()-lastDiagSample>=1.0 then
lastDiagSample=os.clock()local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSampleWatchdog
if gD then
pcall(gD,nil)end
end
if state.autoQuest and os.clock()-lastAntiAfk>=75 then
lastAntiAfk=os.clock()task.spawn(sendAntiAfkPulse)end
if state.autoQuest and state.lastLoopBeat and state.lastLoopBeat>0
and not isInTrialOrBreakthrough()and lp:GetAttribute("TrainingType")~="RootAwakening"and os.clock()-state.lastLoopBeat>=35 then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SYS","WATCHDOG_RESTART",{status=tostring(state.statusText or ""),obj=tostring(state.objText or "")})end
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
