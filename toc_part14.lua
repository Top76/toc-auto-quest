local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local RunService=game:GetService("RunService")
local R,autoClaimSectFree,autoCombineMapFragments,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots,autoRefineMaxedManuals,autoSaveNearestShrine,autoUpgradeMeridians=E.R,E.autoClaimSectFree,E.autoCombineMapFragments,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots,E.autoRefineMaxedManuals,E.autoSaveNearestShrine,E.autoUpgradeMeridians
local autoUpgradePathsAndLaws,buildNavExcludes,canEntryBreakthrough,checkAndMendGear,checkMerchantForManuals,claimAllRewards,clearFlightAttrs,collectMapChests,createGui,diagLog=E.autoUpgradePathsAndLaws,E.buildNavExcludes,E.canEntryBreakthrough,E.checkAndMendGear,E.checkMerchantForManuals,E.claimAllRewards,E.clearFlightAttrs,E.collectMapChests,E.createGui,E.diagLog
local diagSafeStr,ensureCaveState,ensureFlight,ensureSectBaseExit,ensureSmithyState,ensureYellowSpringsState,equipBestGearSet,farmStonesForManual,fightMobs,findMySoulBodyPos=E.diagSafeStr,E.ensureCaveState,E.ensureFlight,E.ensureSectBaseExit,E.ensureSmithyState,E.ensureYellowSpringsState,E.equipBestGearSet,E.farmStonesForManual,E.fightMobs,E.findMySoulBodyPos
local getBreakthroughInfoCached,getChar,getNextSoulUpgradeBuy,getQuestById,getQuestStateCached,getUnlockedStations,grindPathAndLaw,hasReadyMapChest,hasReadyOpBossHunt,huntOpBossDrops=E.getBreakthroughInfoCached,E.getChar,E.getNextSoulUpgradeBuy,E.getQuestById,E.getQuestStateCached,E.getUnlockedStations,E.grindPathAndLaw,E.hasReadyMapChest,E.hasReadyOpBossHunt,E.huntOpBossDrops
local isActivelyTraining,isFallenRiftOpenNow,isFlyingNow,isInCaveNow,isInSectBaseNow,isInSmithyNow,isInTrialOrBreakthrough,isSoulDiveSupported,isSoulNightWorkReady,isYellowSpringsPos=E.isActivelyTraining,E.isFallenRiftOpenNow,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInSmithyNow,E.isInTrialOrBreakthrough,E.isSoulDiveSupported,E.isSoulNightWorkReady,E.isYellowSpringsPos
local leaveStation,lp,maybeMeasureStele,needsHeavensBlessing,needsMoreSoulEssence,pickFastestStatToFarm,processQuest,recoverForBoss,rescueIfUnderground,returnSoulToBody=E.leaveStation,E.lp,E.maybeMeasureStele,E.needsHeavensBlessing,E.needsMoreSoulEssence,E.pickFastestStatToFarm,E.processQuest,E.recoverForBoss,E.rescueIfUnderground,E.returnSoulToBody
local runAutoMining,runBossReplays,runFallenRiftCycle,runForgeMatGatherCycle,runForgeUpgradeCycle,runGhostMarketBuyer,runSoulCultivationCycle,runSoulEchoBossHunt,runWinterFortuneCycle,safeInvoke=E.runAutoMining,E.runBossReplays,E.runFallenRiftCycle,E.runForgeMatGatherCycle,E.runForgeUpgradeCycle,E.runGhostMarketBuyer,E.runSoulCultivationCycle,E.runSoulEchoBossHunt,E.runWinterFortuneCycle,E.safeInvoke
local saveUserSettings,sendAntiAfkPulse,setCombatAirAim,shouldFarmStonesForManual,sphereCollidable,state,stepCombatAirSteer,stepSoulProjection,syncAutoPausePills,touchLoopBeat=E.saveUserSettings,E.sendAntiAfkPulse,E.setCombatAirAim,E.shouldFarmStonesForManual,E.sphereCollidable,E.state,E.stepCombatAirSteer,E.stepSoulProjection,E.syncAutoPausePills,E.touchLoopBeat
local trainAtStation,travelTo,tryBreakthrough,tryClaimHeavensBlessing,trySoulShortSnap,tryUseBossSummonTickets=E.trainAtStation,E.travelTo,E.tryBreakthrough,E.tryClaimHeavensBlessing,E.trySoulShortSnap,E.tryUseBossSummonTickets
local function runBeastAwakeningTrial()state.statusText="Soul Breakthrough: Taming Bloodline Beast (Stage 5->6)..."state._lastBeastStats={touches=0,hits=0}local bEnd=os.clock()+126 local navExB=buildNavExcludes()local dodgeSide=1 local lastWindAt=0 local tExitBody=os.clock()
while state.running and(tostring(lp:GetAttribute("SoulTrial")or "")=="BeastAwakening"or(state._activeSoulTrial and state._activeSoulTrial.id=="BeastAwakening"))and os.clock()-tExitBody<1.35 do
touchLoopBeat()local _,hm0,hrp0=getChar()local bp0=findMySoulBodyPos()if hm0 and hrp0 and bp0 then local away=Vector3.new(hrp0.Position.X-bp0.X,0,hrp0.Position.Z-bp0.Z)if away.Magnitude<28 then local dirA=away.Magnitude>0.2 and away.Unit or Vector3.new(1,0,0)hm0.WalkSpeed=math.max(hm0.WalkSpeed,48)hm0:MoveTo(Vector3.new(bp0.X+dirA.X*36,bp0.Y,bp0.Z+dirA.Z*36))else
break
end
end
task.wait(0.05)end
while state.running and(tostring(lp:GetAttribute("SoulTrial")or "")=="BeastAwakening"or(state._activeSoulTrial and state._activeSoulTrial.id=="BeastAwakening"))and os.clock()<bEnd do
touchLoopBeat()local _,hum,hrp=getChar()if not hum or not hrp then task.wait(0.1)continue end local b=state._activeSoulBeast
if b then
state._lastBeastStats={touches=tonumber(b.touches)or 0,hits=tonumber(b.hits)or 0}end local bPos=(b and typeof(b.pos)=="Vector3")and b.pos or nil
if not bPos then local locF=workspace:FindFirstChild("SoulTrialsLocal")local bs=locF and locF:FindFirstChild("BeastSpirit")if bs and bs:IsA("BasePart")then bPos=bs.Position end
end local bodyP=findMySoulBodyPos()if bodyP and(hrp.Position-bodyP).Magnitude<20 then local away=Vector3.new(hrp.Position.X-bodyP.X,0,hrp.Position.Z-bodyP.Z)local dirA=away.Magnitude>0.2 and away.Unit or Vector3.new(1,0,0)hum.WalkSpeed=math.max(hum.WalkSpeed,48)hum:MoveTo(Vector3.new(bodyP.X+dirA.X*34,hrp.Position.Y,bodyP.Z+dirA.Z*34))task.wait(0.05)continue
end
if bPos then local nowB=os.clock()local dodging=(b and nowB<(b.chargeUntil or 0))local toB=bPos-hrp.Position local distB=toB.Magnitude local flatB=Vector3.new(toB.X,0,toB.Z)local dirB=flatB.Magnitude>0.2 and flatB.Unit or Vector3.new(1,0,0)local goalP=bPos
if dodging then
if nowB-lastWindAt>1.2 then dodgeSide=-dodgeSide;lastWindAt=nowB end local perp=Vector3.new(-dirB.Z*dodgeSide,0,dirB.X*dodgeSide)goalP=hrp.Position+perp*26+Vector3.new(0,distB<24 and 18 or 2,0)state.statusText=string.format("Beast Awakening: Dodging Charge (%d/5 touched)...",b and b.touches or 0)else
state.statusText=string.format("Beast Awakening: Chasing Spirit (%d/5 touched)...",b and b.touches or 0)end
if bodyP then
if(goalP-bodyP).Magnitude<22 then local outB=Vector3.new(goalP.X-bodyP.X,0,goalP.Z-bodyP.Z)outB=outB.Magnitude>0.2 and outB.Unit or Vector3.new(1,0,0)goalP=Vector3.new(bodyP.X+outB.X*26,goalP.Y,bodyP.Z+outB.Z*26)else local seg=Vector3.new(goalP.X-hrp.Position.X,0,goalP.Z-hrp.Position.Z)local segLen=seg.Magnitude
if segLen>2 then local uSeg=seg/segLen local rel=Vector3.new(bodyP.X-hrp.Position.X,0,bodyP.Z-hrp.Position.Z)local proj=math.clamp(rel:Dot(uSeg),0,segLen)local closest=Vector3.new(hrp.Position.X,0,hrp.Position.Z)+uSeg*proj local bodyFlat=Vector3.new(bodyP.X,0,bodyP.Z)if(closest-bodyFlat).Magnitude<14 then local side=Vector3.new(-uSeg.Z,0,uSeg.X)if side:Dot(closest-bodyFlat)<0 then side=-side end
goalP=Vector3.new(bodyP.X+side.X*22,goalP.Y,bodyP.Z+side.Z*22)end
end
end
end
if not dodging and(not bodyP or((hrp.Position-bodyP).Magnitude>=20 and(goalP-bodyP).Magnitude>=22))and trySoulShortSnap(goalP,bodyP,false,60)then
task.wait(0.08)continue
end local dv=goalP-hrp.Position local needFlyB=state.autoFlight and(dodging and distB<24 or dv.Magnitude>34 or math.abs(dv.Y)>8 or sphereCollidable(hrp.Position+Vector3.new(0,2,0),dv.Unit*math.min(dv.Magnitude,24),1.2,navExB)~=nil)if needFlyB then
if not isFlyingNow()then pcall(ensureFlight,true)end
if isFlyingNow()then
setCombatAirAim(dv.Magnitude>0.3 and dv.Unit or nil)stepCombatAirSteer(hrp,hum,goalP,3.5,navExB,46)else
hum.WalkSpeed=math.max(hum.WalkSpeed,48)hum:MoveTo(goalP)end
else
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
hum.WalkSpeed=math.max(hum.WalkSpeed,48)hum:MoveTo(goalP)end
end
task.wait(0.05)end
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
end
local function runSoulBreakthroughStep(soulStage,cap,allowWhenPaused)local didStep=false local ess=tonumber(lp:GetAttribute("SoulEssence"))or 0
if soulStage>=6 then
for _ =1,8 do
ess=tonumber(lp:GetAttribute("SoulEssence"))or ess local trId=getNextSoulUpgradeBuy(ess)if not trId then break end local uOk,uRes=safeInvoke(R.SoulCultRequest,4.5,"BuyUpgrade",trId)if uOk and(uRes==true or(type(uRes)=="table"and uRes.ok~=false))then
didStep=true local newLv=(tonumber(lp:GetAttribute("SoulUpgrade"..trId))or 0)state.statusText=string.format("Soul Upgrade: %s (Lv %d/10)",trId,newLv)task.wait(1.15)else
break
end
end
end
ess=tonumber(lp:GetAttribute("SoulEssence"))or ess local diveCd=tostring(lp:GetAttribute("SoulTalents")or ""):find("StillSea",1,true)and 47 or 92 local diveSrvReady=workspace:GetServerTimeNow()>=(tonumber(lp:GetAttribute("SoulDiveReadyAt"))or 0)if soulStage>=3 and isSoulDiveSupported()and(needsMoreSoulEssence(soulStage,ess,cap)or allowWhenPaused)and diveSrvReady and(allowWhenPaused or os.clock()>=(state._nextSoulDiveAt or 0))then
if lp:GetAttribute("SoulProjected")==true then returnSoulToBody(nil)end
equipBestGearSet("Soul",false)leaveStation()if isFlyingNow()then pcall(ensureFlight,false)end
state._soulDiveSession=nil local dvT0=os.clock()local dvEss0=tonumber(lp:GetAttribute("SoulEssence"))or 0 local dOk,dRes,dMsg=safeInvoke(R.SoulCultRequest,5.5,"Dive")if dOk and(dRes==true or(type(dRes)=="table"and dRes.ok~=false))then
didStep=true
state._nextSoulDiveAt=os.clock()+diveCd
state.statusText="Soul Cultivation: Diving for Bright Thoughts (40s)..."local wt=os.clock()while os.clock()-wt<44 and(state._soulDiveSession~=nil or os.clock()-wt<3.0)and state.running do
touchLoopBeat()if not allowWhenPaused and not state.soulOnlyFocusMode and state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then break end
task.wait(0.25)end
diagLog("SOUL","SOUL_DIVE_END",{ok=true,sec=math.floor((os.clock()-dvT0)*10)/10,essDelta=math.max(0,(tonumber(lp:GetAttribute("SoulEssence"))or dvEss0)-dvEss0),reason="ok",})else local dvErr=diagSafeStr(dMsg~=nil and dMsg or dRes,48)if dvErr:find("Unknown",1,true)then state._soulDiveUnsupported=true end
state._nextSoulDiveAt=os.clock()+18
diagLog("SOUL","SOUL_DIVE_END",{ok=false,sec=math.floor((os.clock()-dvT0)*10)/10,essDelta=0,reason=dvErr~=""and dvErr or "invoke_fail",})end
end
ess=tonumber(lp:GetAttribute("SoulEssence"))or 0
if not(cap>0 and ess>=cap and soulStage<6)then return didStep end
if soulStage==1 or soulStage==3 or soulStage==4 or soulStage==5 then local btReadyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0
if lp:GetAttribute("SoulProjected")~=true and workspace:GetServerTimeNow()<btReadyAt then
state.statusText=string.format("Soul Breakthrough: Settling (%ds)...",math.ceil(btReadyAt-workspace:GetServerTimeNow()))return false
end
if lp:GetAttribute("SoulProjected")==true then returnSoulToBody(nil)end
if soulStage==5 then
if isInSmithyNow()then pcall(ensureSmithyState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end local _,_,btHrp=getChar()local plainP=(getgenv and getgenv().__TocEnv and getgenv().__TocEnv.SOUL_OPEN_PLAIN)or Vector3.new(-1290,101,20)if btHrp and(btHrp.Position-plainP).Magnitude>60 then
state.statusText="Soul Breakthrough: Moving to open plain for Beast Awakening..."travelTo(plainP,function()return not state.running or not state.autoQuest end)end
end
if not isActivelyTraining()then local cB,hB,rB=getChar()if cB and hB and rB then
if isFlyingNow()then pcall(ensureFlight,false)end local toolB=cB:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering")if toolB then
if toolB.Parent~=cB then pcall(function()hB:EquipTool(toolB)end)end
pcall(function()toolB:Activate()end)local wtM=os.clock()while os.clock()-wtM<2.2 and not isActivelyTraining()and state.running do task.wait(0.1)end
end
end
end
state._activeSoulTrial=nil local trT0=os.clock()local bOk,bRes,bMsg=safeInvoke(R.SoulCultRequest,5.5,"Breakthrough")if bOk and(bRes==true or(type(bRes)=="table"and bRes.ok~=false))then
state.statusText="Soul Breakthrough: Trial Started!"local wtB=os.clock()while os.clock()-wtB<5 and lp:GetAttribute("SoulTrial")==nil and not state._activeSoulTrial and state.running do
task.wait(0.15)end local tName=tostring(lp:GetAttribute("SoulTrial")or(state._activeSoulTrial and state._activeSoulTrial.id)or "")if tName=="SeveredCord"then
state.statusText="Soul Breakthrough: Walking Severed Cord back to body..."local scEnd=os.clock()+88
while state.running and(tostring(lp:GetAttribute("SoulTrial")or "")=="SeveredCord"or(state._activeSoulTrial and state._activeSoulTrial.id=="SeveredCord"))and os.clock()<scEnd do
touchLoopBeat()local bP=(state._activeSoulTrial and typeof(state._activeSoulTrial.body)=="Vector3"and state._activeSoulTrial.body)or findMySoulBodyPos()if bP then
travelTo(bP,function()return not state.running or(tostring(lp:GetAttribute("SoulTrial")or "")~="SeveredCord"and not state._activeSoulTrial)or os.clock()>=scEnd
end,true,true)end
task.wait(0.15)end
elseif tName=="SoulFurnace"or tName=="TenCourts"then
state.statusText=(tName=="TenCourts")and "Soul Breakthrough: Facing the Ten Courts..."or "Soul Breakthrough: Tempering in Soul Furnace..."local sfEnd=os.clock()+((tName=="TenCourts")and 115 or 65)while state.running and(tostring(lp:GetAttribute("SoulTrial")or "")==tName or(state._activeSoulTrial and state._activeSoulTrial.id==tName))and os.clock()<sfEnd do
touchLoopBeat()task.wait(0.2)end
elseif tName=="BeastAwakening"then
runBeastAwakeningTrial()end local stAfter=tonumber(lp:GetAttribute("SoulStage"))or soulStage local bSt=state._lastBeastStats
diagLog("SOUL","SOUL_TRIAL_END",{trial=tName,fromStage=soulStage,toStage=stAfter,ok=stAfter>soulStage,touches=(tName=="BeastAwakening"and bSt)and bSt.touches or nil,hits=(tName=="BeastAwakening"and bSt)and bSt.hits or nil,sec=math.floor((os.clock()-trT0)*10)/10,reason=stAfter>soulStage and "ok"or "not_advanced",})return true
elseif bOk and bRes==false and bMsg then local bMsgS=diagSafeStr(bMsg,48)state.statusText="Soul Breakthrough: "..bMsgS
diagLog("SOUL","SOUL_TRIAL_END",{trial="invoke",fromStage=soulStage,toStage=soulStage,ok=false,sec=math.floor((os.clock()-trT0)*10)/10,reason=bMsgS})end
else
state.statusText=string.format("Soul Breakthrough Ready (Stage %d->%d): Waiting manual trial!",soulStage,soulStage+1)end
return didStep
end
do local gEnvS14=getgenv and getgenv().__TocEnv
if gEnvS14 then
gEnvS14.runBeastAwakeningTrial=runBeastAwakeningTrial
gEnvS14.runSoulBreakthroughStep=runSoulBreakthroughStep
end
end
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
state.soulOnlyFocusMode=false
pcall(saveUserSettings)state.statusText=string.format("Soul Stage 6 10/10/10 MAXED! Switching back to All-In-One (%d Ess)",sEss)local gDMx=gS and gS.diagLog
if gDMx then pcall(gDMx,"SOUL","SOUL_STAGE6_MAXED",{ess=sEss,status=state.statusText})end
task.wait(1.0)else local clkNow=(gS and gS.getSoulClockHour and gS.getSoulClockHour())or 12 local didEchoBoss=false local readyInS=math.max(0,(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)-workspace:GetServerTimeNow())local hasQR=tostring(lp:GetAttribute("SoulTalents")or ""):find("QuickReturn",1,true)~=nil local echoCut=hasQR and 16.3 or 15.6 local pendE=state._pendingBossEchoPos local hasPendE=(pendE~=nil and os.clock()<(pendE.exp or 0))
 local needMoreS=(gS and gS.needsMoreSoulEssence)and gS.needsMoreSoulEssence(sStage,sEss,sCap)or(sStage<6 or sEss<sCap)if sStage>=2 and clkNow>=5.0 and clkNow<echoCut and readyInS<=65 and not hasPendE and needMoreS and not isInTrialOrBreakthrough()then local okE,resE=pcall(runSoulEchoBossHunt)didEchoBoss=(okE and resE==true)end
if not didEchoBoss then local waitAtEcho=hasPendE and clkNow>=5.0 and clkNow<echoCut and readyInS<=75 local dayTrainWin=(clkNow>=5.0 and clkNow<18.2)and(not waitAtEcho)if dayTrainWin then local okB,bInfo=getBreakthroughInfoCached(6.0)local statMode=state.endgameStatMode or "Auto"local statToFarm=(statMode=="Qi"and "qi")or(statMode=="Physique"and "physique")or pickFastestStatToFarm(okB and bInfo or nil)
 local statCap=statToFarm=="qi"and "Qi"or "Physique"local wantedSpot=(statToFarm=="qi")and state.endgameQiStation or state.endgameBodyStation local filterSet=nil
if wantedSpot and wantedSpot~="Auto"then local chk=getUnlockedStations(statCap,{[wantedSpot]=true})if #chk>0 then filterSet={[wantedSpot]=true}end
end local trainT0=os.clock()state.objText=string.format("Soul-Only Day Train: %s (Night @ 18:20)",statCap)trainAtStation(statToFarm,filterSet,nil,function()if not state.running or not state.autoQuest or not state.soulOnlyFocusMode then return true end
if isSoulNightWorkReady and isSoulNightWorkReady()then return true end local cH=(gS and gS.getSoulClockHour and gS.getSoulClockHour())or 12
if cH>=18.2 or cH<5.0 then return true end local rIn=math.max(0,(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)-workspace:GetServerTimeNow())if sStage>=2 and cH<echoCut and rIn<=55 and os.clock()-trainT0>=45 then return true end
return false
end)else local pendInYS=waitAtEcho and typeof(pendE.pos)=="Vector3"and isYellowSpringsPos(pendE.pos)if isInSmithyNow()then pcall(ensureSmithyState,false)end
if not pendInYS then local _,_,yHrp=getChar()if yHrp and isYellowSpringsPos(yHrp.Position)then pcall(ensureYellowSpringsState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end
end local plainPos=(waitAtEcho and typeof(pendE.pos)=="Vector3")and pendE.pos or((gS and gS.SOUL_OPEN_PLAIN)or Vector3.new(-1290,101,20))local _,hmS,hrpS=getChar()if hrpS and(hrpS.Position-plainPos).Magnitude>(waitAtEcho and 65 or 35)then
state.statusText=waitAtEcho and "Soul-Only: Holding near Boss Echoes..."or "Soul-Only: Moving to flat open plain for Night..."pcall(travelTo,plainPos,function()return not state.running or not state.autoQuest or not state.soulOnlyFocusMode or(isSoulNightWorkReady and isSoulNightWorkReady())end)else
if isFlyingNow()then pcall(ensureFlight,false)end
pcall(equipBestGearSet,"Soul",false)if not isActivelyTraining()and hmS then local cS=lp.Character local toolS=cS and(cS:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering"))if toolS then
if toolS.Parent~=cS then pcall(function()hmS:EquipTool(toolS)end)end
pcall(function()toolS:Activate()end)end
end local hrsToNight=(clkNow>=19 or clkNow<5)and 0 or math.max(0,19.0-clkNow)state.statusText=waitAtEcho
and string.format("Soul-Only: Waiting %ds at Echo Cluster (%d/%d Ess)",math.ceil(readyInS),sEss,sCap)or string.format("Soul-Only: Meditating on Plain (%d/%d Ess | Night in %dm%02ds)",sEss,sCap,math.floor(hrsToNight),math.floor((hrsToNight%1)*60))task.wait(1.0)end
end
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
