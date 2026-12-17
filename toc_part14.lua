local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService=game:GetService("ReplicatedStorage"),game:GetService("RunService")
local R,autoClaimSectFree,autoCombineMapFragments,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots,autoRefineMaxedManuals,autoSaveNearestShrine,autoUpgradeMeridians=E.R,E.autoClaimSectFree,E.autoCombineMapFragments,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots,E.autoRefineMaxedManuals,E.autoSaveNearestShrine,E.autoUpgradeMeridians
local autoUpgradePathsAndLaws,canEntryBreakthrough,checkAndMendGear,checkMerchantForManuals,claimAllRewards,clearFlightAttrs,collectMapChests,createGui,diagLog,diagSafeStr=E.autoUpgradePathsAndLaws,E.canEntryBreakthrough,E.checkAndMendGear,E.checkMerchantForManuals,E.claimAllRewards,E.clearFlightAttrs,E.collectMapChests,E.createGui,E.diagLog,E.diagSafeStr
local ensureCaveState,ensureFlight,ensurePillBuff,ensureSectBaseExit,ensureSmithyState,ensureYellowSpringsState,equipBestGearSet,farmStonesForManual,fightMobs,findMySoulBodyPos=E.ensureCaveState,E.ensureFlight,E.ensurePillBuff,E.ensureSectBaseExit,E.ensureSmithyState,E.ensureYellowSpringsState,E.equipBestGearSet,E.farmStonesForManual,E.fightMobs,E.findMySoulBodyPos
local getBreakthroughInfoCached,getChar,getNextSoulUpgradeBuy,getQuestById,getQuestStateCached,getUnlockedStations,grindPathAndLaw,hasActiveSoulGaze,hasAffordableManualUpgrade,hasReadyMapChest=E.getBreakthroughInfoCached,E.getChar,E.getNextSoulUpgradeBuy,E.getQuestById,E.getQuestStateCached,E.getUnlockedStations,E.grindPathAndLaw,E.hasActiveSoulGaze,E.hasAffordableManualUpgrade,E.hasReadyMapChest
local hasReadyOpBossHunt,huntOpBossDrops,isActivelyTraining,isCavePos,isFallenRiftOpenNow,isFlyingNow,isInCaveNow,isInSectBaseNow,isInSmithyNow,isInTrialOrBreakthrough=E.hasReadyOpBossHunt,E.huntOpBossDrops,E.isActivelyTraining,E.isCavePos,E.isFallenRiftOpenNow,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInSmithyNow,E.isInTrialOrBreakthrough
local isSoulDiveSupported,isSoulNightNow,isSoulNightWorkReady,isYellowSpringsPos,leaveStation,lp,maybeMeasureStele,needsHeavensBlessing,needsMoreSoulEssence,pickFastestStatToFarm=E.isSoulDiveSupported,E.isSoulNightNow,E.isSoulNightWorkReady,E.isYellowSpringsPos,E.leaveStation,E.lp,E.maybeMeasureStele,E.needsHeavensBlessing,E.needsMoreSoulEssence,E.pickFastestStatToFarm
local pillMatchesStat,processQuest,recoverForBoss,refreshForgeSnap,rescueIfUnderground,returnSoulToBody,runAutoMining,runBeastAwakeningTrial,runBossReplays,runFallenRiftCycle=E.pillMatchesStat,E.processQuest,E.recoverForBoss,E.refreshForgeSnap,E.rescueIfUnderground,E.returnSoulToBody,E.runAutoMining,E.runBeastAwakeningTrial,E.runBossReplays,E.runFallenRiftCycle
local runForgeMatGatherCycle,runForgeUpgradeCycle,runGhostMarketBuyer,runSoulCultivationCycle,runSoulEchoBossHunt,runWinterFortuneCycle,safeInvoke,saveUserSettings,sendAntiAfkPulse,setCombatAirAim=E.runForgeMatGatherCycle,E.runForgeUpgradeCycle,E.runGhostMarketBuyer,E.runSoulCultivationCycle,E.runSoulEchoBossHunt,E.runWinterFortuneCycle,E.safeInvoke,E.saveUserSettings,E.sendAntiAfkPulse,E.setCombatAirAim
local shouldFarmStonesForManual,state,stepCombatAirSteer,syncAutoPausePills,touchLoopBeat,trainAtStation,travelTo,triggerPrompt,tryBreakthrough,tryClaimHeavensBlessing=E.shouldFarmStonesForManual,E.state,E.stepCombatAirSteer,E.syncAutoPausePills,E.touchLoopBeat,E.trainAtStation,E.travelTo,E.triggerPrompt,E.tryBreakthrough,E.tryClaimHeavensBlessing
local trySoulShortSnap,tryUseBossSummonTickets,unpackRemoteOk=E.trySoulShortSnap,E.tryUseBossSummonTickets,E.unpackRemoteOk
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
local function runDaytimeSoulProjBossCycle(isAllInOne)local gEnv=getgenv and getgenv().__TocEnv or{}local soulStage=tonumber(lp:GetAttribute("SoulStage"))or 1
if soulStage<5 or not R.SoulRequest or not R.SoulCultRequest then return false end
if lp:GetAttribute("InFallenRift")==true or isInTrialOrBreakthrough()then return false end local getClk=gEnv.getSoulClockHour
 local clk0=getClk and getClk()or 12 local allInOne=(isAllInOne==true)if not allInOne and(clk0<5.0 or clk0>=18.2)then return false end local FALLBACK_POS={YanluoKing=Vector3.new(-25420,524,480),WhiteImpermanence=Vector3.new(-25385,525,650),BlackImpermanence=Vector3.new(-25375,525,650),Xuemang=Vector3.new(-24459,513,302),}
 local YS_MOB_IDS={"OxHeadGaoler","HorseFaceGaoler","WanderingShade","DrownedShade"}local function logEv(kind,fields)local gD=gEnv.diagLog
if gD then pcall(gD,"SOUL",kind,fields)end
end local function hasGameAutoTrain()if lp:GetAttribute("AutoTrain")==true or lp:GetAttribute("AutoTrainEnabled")==true or lp:GetAttribute("HasAutoTrain")==true then
return true
end
if state._gameAutoTrain~=nil then return state._gameAutoTrain==true end local getSetR=ReplicatedStorage:FindFirstChild("Remotes")and ReplicatedStorage.Remotes:FindFirstChild("GetSettings")if getSetR then
 local okS,sTbl=safeInvoke(getSetR,3.5)if okS and type(sTbl)=="table"then
state._gameAutoTrain=(sTbl.autoTrain==true or sTbl.autoTrain=="true")return state._gameAutoTrain==true
end
end
return false
end local function needsSoulEssNow()local stC=tonumber(lp:GetAttribute("SoulStage"))or soulStage local eC=tonumber(lp:GetAttribute("SoulEssence"))or 0 local cC=tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500
if gEnv.needsMoreSoulEssence then
return gEnv.needsMoreSoulEssence(stC,eC,cC)end
return stC<6 or eC<cC
end local function pickProjGearSet()if not allInOne then return "Soul"end local stC=tonumber(lp:GetAttribute("SoulStage"))or soulStage
if stC>=6 and gEnv.areAllSoulUpgradesMaxed and gEnv.areAllSoulUpgradesMaxed()then
return "Fortune"end
return needsSoulEssNow()and "Soul"or "Fortune"end local function isModeActiveNow()if not state.running or not state.autoQuest then return false end
if allInOne then return state.soulDualTask==true and not state.soulOnlyFocusMode end
return state.soulOnlyFocusMode==true
end local function resolveDayTrainSpot(forceStatCap)local statCap=forceStatCap
if not statCap then local okB,bInfo=getBreakthroughInfoCached(6.0)local statMode=state.endgameStatMode or "Auto"local statLower=(statMode=="Qi"and "qi")or(statMode=="Physique"and "physique")or pickFastestStatToFarm(okB and bInfo or nil)if statLower=="physique"and(os.clock()<(state._soulPhysProjBlockedUntil or 0)or not hasGameAutoTrain())then
statLower="qi"end
statCap=(statLower=="physique")and "Physique"or "Qi"end local isPhy=(statCap=="Physique")local YS_PLAZA_IDLE=Vector3.new(-25480,526,540)local spot={statCap=statCap,toolName=isPhy and "Body Tempering"or "Qi Gathering",areaName=isPhy and "Hall of the Ten Courts"or "Naihe Bridge",pos=isPhy and Vector3.new(-25360,530,675)or Vector3.new(-25605,537,598),idleRing=YS_PLAZA_IDLE,expectedMult=250000000,
multAttr=isPhy and "CurrentPhysiqueAreaMultiplier"or "CurrentQiAreaMultiplier",nameAttr=isPhy and "CurrentPhysiqueAreaName"or "CurrentQiAreaName",}local cands=getUnlockedStations(statCap)if type(cands)=="table"then
for _,stC in ipairs(cands)do
if stC and stC.pos and isYellowSpringsPos(stC.pos)and(stC.mult or 1)>=1000000 then
spot.pos=stC.pos
spot.areaName=tostring(stC.areaName or stC.stationType or spot.areaName)if spot.areaName=="Hall of the Ten Courts"and(spot.pos.Y>534 or spot.pos.Y<=525)then
spot.pos=Vector3.new(-25360,530,675)elseif spot.areaName=="Naihe Bridge"then
spot.pos=Vector3.new(-25600,531,600)end
spot.toolName=tostring(stC.toolName or spot.toolName)spot.expectedMult=tonumber(stC.mult)or spot.expectedMult
spot.idleRing=YS_PLAZA_IDLE
break
end
end
end
return spot
end local activeSpot=resolveDayTrainSpot(nil)local chosenGear=pickProjGearSet()local tagLabel=allInOne and "Dual-Task"or "Soul-Proj Day"local activePathFocus=nil local activePathStartLv=nil local function pickAndEquipLowestPathWeapon()if not(allInOne and state.soulDualTaskPath==true)then return nil end local paths={{p="Saber",kind="Greatsword"},{p="Spear",kind="Spear"},{p="Dagger",kind="Dagger"},{p="Fist",kind=nil},{p="Sword",kind="Sword"},}
for _,e in ipairs(paths)do
e.lv=tonumber(lp:GetAttribute("PathLevel_"..e.p))or 0
e.ins=tonumber(lp:GetAttribute("PathInsight_"..e.p))or 0
end
table.sort(paths,function(a,b)if a.lv~=b.lv then return a.lv<b.lv end
return a.ins<b.ins
end)local snap=R.ForgeRequest and refreshForgeSnap()or nil local function isWepBad(it)if type(it)~="table"or it.broken==true then return true end local ed=type(it.edge)=="table"and it.edge or nil
return ed~=nil and(ed.row=="Shattered"or(tonumber(ed.left)or 1)<=0)end
for _,e in ipairs(paths)do
if e.kind==nil then
return "Fist"elseif snap and type(snap.items)=="table"then
 local bestIt,bestSc=nil,-1
for _,it in ipairs(snap.items)do
if type(it)=="table"and it.kind==e.kind and not isWepBad(it)then local sc=(tonumber(it.grade)or 1)*100+(tonumber(it.refine)or 0)if sc>bestSc then bestSc=sc;bestIt=it end
end
end
if bestIt then
if not bestIt.equipped or lp:GetAttribute("WeaponKind")~=e.kind then
unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Equip",bestIt.uid))task.wait(0.2)if lp:GetAttribute("WeaponKind")~=e.kind then
pcall(function()R.ForgeRequest:InvokeServer("ResyncWeapon")end)task.wait(0.2)end
end
if lp:GetAttribute("WeaponKind")==e.kind then
return e.p
end
end
end
end
return "Fist"end
if lp:GetAttribute("SoulProjected")~=true then local readyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0
if workspace:GetServerTimeNow()<readyAt then return false end
if isInSmithyNow()then pcall(ensureSmithyState,false)end local _,_,h0=getChar()if not h0 or not isYellowSpringsPos(h0.Position)then
state.statusText=tagLabel..": Entering Yellow Springs (x250M)..."if not ensureYellowSpringsState(true,function()return not isModeActiveNow()end)then
return false
end
end local function tryProjectAtSpot(spot)local _,_,hS=getChar()local curM0=tonumber(lp:GetAttribute(spot.multAttr))or 1 local lowEdge=(spot.areaName=="Hall of the Ten Courts"and hS and hS.Position.Y<=525.2)or(spot.areaName=="Naihe Bridge"and hS and hS.Position.X>-25595.5)if(curM0<(spot.expectedMult or 1)or lowEdge)and hS and(hS.Position-spot.pos).Magnitude>6 then
state.statusText=string.format("%s: Moving to %s (%s x%dM)...",tagLabel,spot.areaName,spot.statCap,math.floor((spot.expectedMult or 1)/1000000))travelTo(spot.pos,function()local cN=getClk and getClk()or 12 local _,_,hChk=getChar()local ySafe=(spot.areaName~="Hall of the Ten Courts")or(hChk and hChk.Position.Y>=526)local xSafe=(spot.areaName~="Naihe Bridge")or(hChk and hChk.Position.X<=-25596)
if ySafe and xSafe and(tonumber(lp:GetAttribute(spot.multAttr))or 1)>=(spot.expectedMult or 1)and not isFlyingNow()then return true end
return(not isModeActiveNow())or((not allInOne)and(cN>=18.2 or cN<5.0))end)end local multNow=tonumber(lp:GetAttribute(spot.multAttr))or 1
if multNow<(spot.expectedMult or 1)then local _,hmN,rN=getChar()if hmN and rN then
if isFlyingNow()then pcall(ensureFlight,false)end local nEnd=os.clock()+2.5
while os.clock()<nEnd and(tonumber(lp:GetAttribute(spot.multAttr))or 1)<(spot.expectedMult or 1)and state.running do
hmN:MoveTo(spot.pos)task.wait(0.12)end
end
end
pcall(equipBestGearSet,chosenGear,true)if allInOne and state.soulDualTaskPath==true then local okPF,resPF=pcall(pickAndEquipLowestPathWeapon)if okPF and resPF then activePathFocus=resPF end
end
if isFlyingNow()then pcall(ensureFlight,false)end local cP,hmP,rP=getChar()if not(cP and hmP and rP)then return false,"no_char"end local tTool=cP:FindFirstChild(spot.toolName)or lp.Backpack:FindFirstChild(spot.toolName)if not tTool then return false,"no_tool"end local function isToolReadyState()
 local trSt=lp:GetAttribute("TrainingState")return(trSt=="Training"or trSt=="Action")and lp:GetAttribute("TrainingType")==spot.statCap
end
if not isToolReadyState()then
if tTool.Parent~=cP then pcall(function()hmP:EquipTool(tTool)end)end
pcall(function()tTool:Activate()end)local wtT=os.clock()while os.clock()-wtT<3.5 and not isToolReadyState()and state.running do
if spot.statCap=="Physique"then pcall(function()tTool:Activate()end)end
task.wait(0.1)end
end
if not isToolReadyState()and not isActivelyTraining()then
return false,"not_training"end
state._dayProjSpot=spot
pcall(ensurePillBuff,spot.statCap,true)pcall(syncAutoPausePills,false)local statObj=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(spot.statCap)local valBefore=statObj and tonumber(statObj.Value)or 0
state.statusText=string.format("%s: Projecting %s @ %s (%s gear)...",tagLabel,spot.statCap,spot.areaName,chosenGear)unpackRemoteOk(safeInvoke(R.SoulRequest,5.5,"Project"))local wtP=os.clock()while os.clock()-wtP<2.5 and lp:GetAttribute("SoulProjected")~=true and state.running do
task.wait(0.08)end
if lp:GetAttribute("SoulProjected")~=true then
return false,"project_rejected"end
task.wait(1.35)local bInit=findMySoulBodyPos()or rP.Position local _,hmOut,rOut=getChar()if hmOut and rOut and bInit and(rOut.Position-bInit).Magnitude<28 then local clearGoal=Vector3.new(spot.idleRing.X,math.max(bInit.Y+12,spot.idleRing.Y+10),spot.idleRing.Z)local walkClearGoal=(spot.areaName=="Naihe Bridge")and Vector3.new(bInit.X,bInit.Y,bInit.Z-36)or spot.idleRing
pcall(function()hmOut.Jump=true end)local didFlyOut=false
if state.autoFlight and not isFlyingNow()then
pcall(ensureFlight,true)didFlyOut=isFlyingNow()end local stepEnd=os.clock()+2.2
while state.running and lp:GetAttribute("SoulProjected")==true and os.clock()<stepEnd do
_,hmOut,rOut=getChar()if not hmOut or not rOut then break end local dOut=(rOut.Position-bInit).Magnitude
if dOut>=30 then break end
if isFlyingNow()then local dirOut=clearGoal-rOut.Position
setCombatAirAim(dirOut.Magnitude>0.3 and dirOut.Unit or nil)stepCombatAirSteer(rOut,hmOut,clearGoal,4,nil,95)else
if dOut<14 then pcall(function()hmOut.Jump=true end)end
hmOut.WalkSpeed=math.max(hmOut.WalkSpeed,46)hmOut:MoveTo(walkClearGoal)end
task.wait(0.08)end
setCombatAirAim(nil)if didFlyOut and isFlyingNow()then pcall(ensureFlight,false)end
end
if lp:GetAttribute("SoulProjected")~=true then
return false,"unprojected_early",bInit
end
if spot.statCap=="Physique"and statObj then local chkEnd=os.clock()+3.2 local gained=false
while state.running and lp:GetAttribute("SoulProjected")==true and os.clock()<chkEnd do
if(tonumber(statObj.Value)or valBefore)>valBefore then
gained=true
break
end
task.wait(0.2)end
if lp:GetAttribute("SoulProjected")~=true then
return false,"unprojected_early",bInit
end
if not gained then
return false,"no_physique_gain",bInit
end
state._soulPhysNoGainStreak=0
state._soulPhysProjBlockedUntil=0
end
return true,"ok",bInit
end local okSpot,failReason,bInit=tryProjectAtSpot(activeSpot)if not okSpot and activeSpot.statCap=="Physique"then
if failReason=="no_physique_gain"then
state._soulPhysNoGainStreak=(state._soulPhysNoGainStreak or 0)+1
if state._soulPhysNoGainStreak>=2 then
state._soulPhysProjBlockedUntil=os.clock()+300
end
logEv("SOUL_DAY_PROJ_STAT_FALLBACK",{fromStat="Physique",toStat="Qi",reason=tostring(failReason),streak=state._soulPhysNoGainStreak,status=string.format("Physique projection no gain (streak=%d); falling back to Qi @ Naihe Bridge (x250M)",state._soulPhysNoGainStreak),})end
if lp:GetAttribute("SoulProjected")==true then
pcall(returnSoulToBody,bInit)state._dayProjSpot=nil
state._dayProjPathFocus=nil
if state.autoPausePills then pcall(syncAutoPausePills,true)end
return false
end
if failReason=="no_physique_gain"then
activeSpot=resolveDayTrainSpot("Qi")okSpot,failReason,bInit=tryProjectAtSpot(activeSpot)end
end
if not okSpot or lp:GetAttribute("SoulProjected")~=true then
state._dayProjSpot=nil
state._dayProjPathFocus=nil
if state.autoPausePills then pcall(syncAutoPausePills,true)end
state._soulNightCooldownUntil=os.clock()+15
return false
end
state._dayProjSpot=activeSpot
state._dayProjPathFocus=activePathFocus
activePathStartLv=activePathFocus and(tonumber(lp:GetAttribute("PathLevel_"..activePathFocus))or 0)or nil local realMult=tonumber(lp:GetAttribute(activeSpot.multAttr))or 1 local realArea=tostring(lp:GetAttribute(activeSpot.nameAttr)or activeSpot.areaName)logEv("SOUL_DAY_PROJ_START",{stage=soulStage,ess=tonumber(lp:GetAttribute("SoulEssence"))or 0,pos=bInit,gear=chosenGear,path=activePathFocus or "none",
wep=tostring(lp:GetAttribute("WeaponKind")or ""),mode=allInOne and "all_in_one"or "soul_only",stat=activeSpot.statCap,tool=activeSpot.toolName,area=realArea,mult=realMult,status=string.format("Projected %s @ %s (x%dM | %s | %s)",activeSpot.statCap,realArea,math.floor(realMult/1000000),chosenGear,activePathFocus or "Free"),})else
if type(state._dayProjSpot)=="table"then
activeSpot=state._dayProjSpot
else
state._dayProjSpot=activeSpot
end
if allInOne and state.soulDualTaskPath==true then
activePathFocus=state._dayProjPathFocus
if not activePathFocus then local wk=tostring(lp:GetAttribute("WeaponKind")or "")local wkMap={Greatsword="Saber",Spear="Spear",Dagger="Dagger",Sword="Sword"}activePathFocus=wkMap[wk]or "Fist"state._dayProjPathFocus=activePathFocus
end
activePathStartLv=tonumber(lp:GetAttribute("PathLevel_"..activePathFocus))or 0
end
end
if lp:GetAttribute("SoulProjected")==true and type(activeSpot)=="table"then
state._dayProjSpot=activeSpot
pcall(ensurePillBuff,activeSpot.statCap,true)pcall(syncAutoPausePills,false)end local cycT0=os.clock()local essStart=tonumber(lp:GetAttribute("SoulEssence"))or 0 local statObjDT=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(activeSpot.statCap)local statStartDT=statObjDT and tonumber(statObjDT.Value)or 0 local pathWins0=activePathFocus and(tonumber(lp:GetAttribute("PathWins_"..activePathFocus))or 0)or 0
 local pathIns0=activePathFocus and(tonumber(lp:GetAttribute("PathInsight_"..activePathFocus))or 0)or 0 local pillRunTicks,pillTotTicks=0,0 local kills,echoes,mobBursts=0,0,0 local exitReason="done"local bodyPos=findMySoulBodyPos()or activeSpot.pos local idleRingPos=Vector3.new(-25480,526,540)local lastEchoInvoke=0 local lastBatchPreemptChk=0 local lastBtPreemptChk=0 local lastPillMaint=os.clock()local startRevDT=state.endgameConfigRev or 0
 local function avoidBodyDetour(curP,goalP)if not bodyPos or not curP or not goalP then return goalP end local dGoalB=(goalP-bodyPos).Magnitude
if dGoalB<22 then local outV=Vector3.new(goalP.X-bodyPos.X,0,goalP.Z-bodyPos.Z)if outV.Magnitude<0.2 then outV=Vector3.new(1,0,0)end
return Vector3.new(bodyPos.X+outV.Unit.X*26,goalP.Y,bodyPos.Z+outV.Unit.Z*26)end local seg=goalP-curP
 local sLen=seg.Magnitude
if sLen>4 then local t=math.clamp((bodyPos-curP):Dot(seg)/(sLen*sLen),0,1)local closest=curP+seg*t
if(closest-bodyPos).Magnitude<20 then local fSeg=Vector3.new(seg.X,0,seg.Z)local side=fSeg.Magnitude>0.2 and Vector3.new(-fSeg.Z,0,fSeg.X).Unit or Vector3.new(1,0,0)if(curP-bodyPos):Dot(side)<0 then side=-side end
return Vector3.new(bodyPos.X+side.X*28,math.max(curP.Y,bodyPos.Y)+6,bodyPos.Z+side.Z*28)end
end
return goalP
end local function soulHpRatio()local _,hmS=getChar()if hmS and hmS.MaxHealth and hmS.MaxHealth>0 then
return hmS.Health/hmS.MaxHealth
end
return 1.0
end local function shouldExitDayCycle()if not isModeActiveNow()then
return true,"paused_or_off"end
if lp:GetAttribute("SoulProjected")~=true then
return true,"unprojected"end
if lp:GetAttribute("SoulTrial")~=nil or isInTrialOrBreakthrough()then
return true,"trial"end
if soulHpRatio()<0.35 then
return true,"hp_retreat"end local cH=getClk and getClk()or 12
 local needS=needsSoulEssNow()if allInOne then
if(state.endgameConfigRev or 0)~=startRevDT then return true,"config_changed"end
if state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then
return true,"fallen_rift"end
if state.autoGhostMarket and workspace:GetAttribute("GhostMarketOpen")==true and not state._gmNightCleared then
return true,"ghost_market"end
if state.autoMendWeapon and state._wearUrgent~=nil then
return true,"wear_urgent"end
if state.autoSoulCultivation and needS and(cH>=18.2 or cH<5.0)then
return true,"night_prep"end
if state.autoSoulCultivation and needS and hasActiveSoulGaze and hasActiveSoulGaze()then
return true,"gaze_spawned"end local nowChk=os.clock()if nowChk-lastBtPreemptChk>=8.0 then
lastBtPreemptChk=nowChk local okC,bi=getBreakthroughInfoCached(8.0)if okC and bi then local sNow=workspace:GetServerTimeNow()if canEntryBreakthrough(bi.Physique,sNow)or canEntryBreakthrough(bi.Qi,sNow)then
return true,"breakthrough"end
end
end
if(nowChk-cycT0)>=90 and(nowChk-lastBatchPreemptChk)>=4.0 then
lastBatchPreemptChk=nowChk
if state.autoBossHunt and hasReadyOpBossHunt and hasReadyOpBossHunt(true)then
return true,"surface_boss"end
if state.autoChests and hasReadyMapChest and hasReadyMapChest(true,false,250000000,false)then
return true,"surface_chest"end
if state.autoManuals and hasAffordableManualUpgrade and hasAffordableManualUpgrade()then
return true,"merchant"end
if(state.autoForge or state.autoBiSForge)and(nowChk-(state.lastForgeCheck or 0))>=300 then local fSnap=state._forgeSnap local fMats=type(fSnap)=="table"and fSnap.materials or nil local fTemp=fMats and(tonumber(fMats.TemperingStone)or 0)or 0 local fItems=type(fSnap)=="table"and type(fSnap.items)=="table"and #fSnap.items or 0
if fTemp>=20 or fItems>=35 or(nowChk-(state.lastForgeCheck or 0))>=900 then
return true,"smithy"end
end
if state.soulDualTaskPath==true and activePathFocus and workspace:GetServerTimeNow()>=(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)then local curPLv=tonumber(lp:GetAttribute("PathLevel_"..activePathFocus))or 0
if curPLv>(activePathStartLv or curPLv)then
for _,op in ipairs({"Saber","Spear","Dagger","Fist","Sword"})do
if op~=activePathFocus and(tonumber(lp:GetAttribute("PathLevel_"..op))or 0)<curPLv then
return true,"path_rotate"end
end
end
end
end
else
if cH>=18.2 or cH<5.0 then
return true,"night_prep"end local stNow=tonumber(lp:GetAttribute("SoulStage"))or soulStage
if stNow>=6 and gEnv.areAllSoulUpgradesMaxed and gEnv.areAllSoulUpgradesMaxed()then
return true,"stage6_maxed"end
if hasActiveSoulGaze and hasActiveSoulGaze()then
return true,"gaze_spawned"end
if not needS then
return true,"ess_capped"end
end
return false,nil
end local function echoMiniSpotKey(pos)return math.floor(pos.X/12)..":"..math.floor(pos.Z/12)end local function findNearestReachableEcho(curPos)if not needsSoulEssNow()or type(state._soulEchoMap)~="table"or not curPos then return nil end local nowE=os.clock()
 local curInYS=isYellowSpringsPos(curPos)local miniCdMap=state._soulMiniEchoSpotCd local bestEc,bestD=nil,math.huge
for eid,ec in pairs(state._soulEchoMap)do
if not ec or(ec.exp and ec.exp<=nowE)or typeof(ec.pos)~="Vector3"then
state._soulEchoMap[eid]=nil
elseif isYellowSpringsPos(ec.pos)==curInYS and isCavePos(ec.pos)==isCavePos(curPos)then local spotKey=(ec.kind=="MiniBoss")and echoMiniSpotKey(ec.pos)or nil local onSpotCd=spotKey and miniCdMap and(miniCdMap[spotKey]or 0)>nowE
if not onSpotCd then local dE=(curPos-ec.pos).Magnitude
if dE<bestD then bestD=dE;bestEc=ec end
end
end
end
return bestEc,bestD
end local function claimLiveEchoesNow(maxSec)if not needsSoulEssNow()then return false,false end local deadline=os.clock()+(maxSec or 14)
 local claimedAny=false
while os.clock()<deadline do
touchLoopBeat()local ex,exR=shouldExitDayCycle()if ex then exitReason=exR;return claimedAny,true end local _,hm,hrp=getChar()if not hm or not hrp then break end
bodyPos=findMySoulBodyPos()or bodyPos local ec,dE=findNearestReachableEcho(hrp.Position)if not ec then break end
state.statusText=string.format("Soul-Proj Day: Claiming Boss Echo (%dm)...",math.floor(dE or 0))local snapped=trySoulShortSnap(ec.pos,bodyPos,false,60)_,hm,hrp=getChar()if not hrp then break end local dNow=(hrp.Position-ec.pos).Magnitude local needClose=(ec._tries or 0)>=1 and(dNow>7.5 or math.abs(hrp.Position.Y-ec.pos.Y)>4.5)if(not snapped and dNow>9.0)or needClose then local tgtP=avoidBodyDetour(hrp.Position,ec.pos)
if state.autoFlight and(dNow>16 or math.abs(tgtP.Y-hrp.Position.Y)>4)then
if not isFlyingNow()then pcall(ensureFlight,true)end
if isFlyingNow()then local yOff=needClose and 0.5 or 2 local toE=(tgtP+Vector3.new(0,yOff,0))-hrp.Position
setCombatAirAim(toE.Magnitude>0.3 and toE.Unit or nil)stepCombatAirSteer(hrp,hm,tgtP+Vector3.new(0,yOff,0),3.0,nil,95)else
hm.WalkSpeed=math.max(hm.WalkSpeed,46)hm:MoveTo(tgtP)end
else
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
hm.WalkSpeed=math.max(hm.WalkSpeed,46)hm:MoveTo(tgtP)end
elseif dNow<=9.2 and os.clock()-lastEchoInvoke>=1.12 then
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
lastEchoInvoke=os.clock()local e0=tonumber(lp:GetAttribute("SoulEssence"))or 0 local eOk,eRes,eMsg=safeInvoke(R.SoulCultRequest,4.0,"Echo",ec.id)ec._tries=(ec._tries or 0)+1 local okClaim=eOk and(eRes==true or(type(eRes)=="table"and eRes.ok~=false))local rejMsg=(not okClaim)and((type(eRes)=="table"and tostring(eRes.message or eRes.reason or ""))or tostring(eMsg or ""))or ""local rejLo=rejMsg:lower()
 local isCdRej=(not okClaim)and(rejLo:find("cool",1,true)or rejLo:find("wait",1,true)or rejLo:find("soon",1,true)or(ec.kind=="MiniBoss"and dNow<=8.5 and ec._tries>=1))if okClaim or isCdRej or ec._tries>=3 then local nowCl=os.clock()if okClaim and ec.kind=="MiniBoss"then
state._soulMiniEchoSpotCd=state._soulMiniEchoSpotCd or{}state._soulMiniEchoSpotCd[echoMiniSpotKey(ec.pos)]=nowCl+182
elseif isCdRej and ec.kind=="MiniBoss"then
state._soulMiniEchoSpotCd=state._soulMiniEchoSpotCd or{}state._soulMiniEchoSpotCd[echoMiniSpotKey(ec.pos)]=math.max(state._soulMiniEchoSpotCd[echoMiniSpotKey(ec.pos)]or 0,nowCl+45)ec._tries=0
end
if okClaim or not isCdRej then
state._soulEchoMap[ec.id]=nil
state._soulEchoIgnore=state._soulEchoIgnore or{}state._soulEchoIgnore[ec.id]=nowCl+(okClaim and 600 or 180)local eDelta=math.max(0,(tonumber(lp:GetAttribute("SoulEssence"))or e0)-e0)if okClaim then
echoes+=1
claimedAny=true
end
logEv("SOUL_ECHO",{id=tostring(ec.id),ok=okClaim==true,tries=ec._tries,essDelta=eDelta,msg=(not okClaim and #rejMsg>0)and rejMsg:sub(1,48)or nil,mode="day_proj",})end
end
end
task.wait(0.08)end
setCombatAirAim(nil)return claimedAny,false
end local function findNextDayBossTarget(allowGrotto)local w1B=workspace:FindFirstChild("World1")local amB=w1B and w1B:FindFirstChild("MobSpawns")and w1B.MobSpawns:FindFirstChild("ActiveMobs")if not amB then return nil end local miniOk=os.clock()>=(state._soulMiniBossEchoAt or 0)
 local bestT=nil
for _,m in ipairs(amB:GetChildren())do local mid=tostring(m:GetAttribute("MobId")or "")local pri,inYS=0,true
if mid=="YanluoKing"then
pri,inYS=4,true
elseif miniOk and(mid=="WhiteImpermanence"or mid=="BlackImpermanence")then
pri,inYS=1,true
elseif allowGrotto and mid=="Xuemang"then
pri,inYS=3,false
end
if pri>0 and m:GetAttribute("RootedInWard")~=true and m:GetAttribute("MobInvulnerable")~=true then local mh=m:FindFirstChildOfClass("Humanoid")local mp=(m:FindFirstChild("HumanoidRootPart")and m.HumanoidRootPart.Position)or FALLBACK_POS[mid]if mh and mh.Health>0 and mp then local zoneMatch=inYS and isYellowSpringsPos(mp)or(not inYS and isCavePos(mp)and not isYellowSpringsPos(mp))if zoneMatch and(not bestT or pri>bestT.pri)then
bestT={mob=m,hum=mh,id=mid,pos=mp,pri=pri,inYS=inYS}end
end
end
end
return bestT
end
while state.running do
touchLoopBeat()local ex,exR=shouldExitDayCycle()if ex then exitReason=exR;break end
bodyPos=findMySoulBodyPos()or bodyPos
if os.clock()-lastPillMaint>=30 then
lastPillMaint=os.clock()pcall(ensurePillBuff,activeSpot.statCap,false)pcall(syncAutoPausePills,false)pillTotTicks+=1 local abDT=lp:FindFirstChild("ActiveBuffs")if abDT then
for _,b in ipairs(abDT:GetChildren())do
if(tonumber(b:GetAttribute("RemainingTime"))or 0)>0 and b:GetAttribute("Paused")~=true and pillMatchesStat(b,activeSpot.statCap)then
pillRunTicks+=1;break
end
end
end
if allInOne and state.autoPathLaw then
pcall(autoUpgradePathsAndLaws,false)end
end local _,stoppedInEcho=claimLiveEchoesNow(16)if stoppedInEcho then break end local stNow=tonumber(lp:GetAttribute("SoulStage"))or soulStage local essNow=tonumber(lp:GetAttribute("SoulEssence"))or 0
if stNow>=6 and gEnv.getNextSoulUpgradeBuy then local nxtU=gEnv.getNextSoulUpgradeBuy(essNow)if nxtU and R.SoulCultRequest then local uOk,uRes=safeInvoke(R.SoulCultRequest,4.5,"BuyUpgrade",nxtU)if uOk and(uRes==true or(type(uRes)=="table"and uRes.ok~=false))then
logEv("SOUL_UPGRADE",{track=tostring(nxtU),ess=tonumber(lp:GetAttribute("SoulEssence"))or essNow,mode="day_proj"})end
end
end local cH=getClk and getClk()or 12 local allowGrotto=(state._soulArchBlocked~=true)and(allInOne or cH<17.6)local tgt=findNextDayBossTarget(allowGrotto)if tgt then local _,_,curH=getChar()local curInYS=curH~=nil and isYellowSpringsPos(curH.Position)local canFight=true
if tgt.inYS~=curInYS then
state.statusText=tgt.inYS and(tagLabel..": Returning through SpringsArch...")or(tagLabel..": Probing SpringsGate -> Xuemang...")local okX=ensureYellowSpringsState(tgt.inYS,function()local eX=shouldExitDayCycle()return eX
end)if not okX then
canFight=false
if not tgt.inYS then
state._soulArchBlocked=true
logEv("SOUL_ARCH_BLOCKED",{target=tgt.id,status="SpringsGate sealed/unavailable for Soul; staying in Yellow Springs"})end
end
end
if canFight then
state.statusText=string.format("%s: Slaying %s (Body %s x250M)...",tagLabel,tgt.id,activeSpot.statCap)local bEnd=os.clock()+42
pcall(fightMobs,{mobs={tgt.id},inCave=true,targetPosition=tgt.pos,gearSet=chosenGear,text=tagLabel.." Boss: "..tgt.id,},function()local eF=shouldExitDayCycle()if eF or not tgt.mob.Parent or tgt.hum.Health<=0 or os.clock()>=bEnd then return true end
return false
end,nil)if not tgt.mob.Parent or tgt.hum.Health<=0 then
kills+=1
if tgt.pri==1 then
state._soulMiniBossEchoAt=os.clock()+185
end local wEc0=os.clock()while os.clock()-wEc0<3.0 do local _,_,hK=getChar()if hK and findNearestReachableEcho(hK.Position)~=nil then break end local eW,eWR=shouldExitDayCycle()if eW then exitReason=eWR;break end
task.wait(0.15)end local _,stp2=claimLiveEchoesNow(14)if stp2 then break end
end
if not tgt.inYS then local _,_,hAfter=getChar()if hAfter and not isYellowSpringsPos(hAfter.Position)then
pcall(ensureYellowSpringsState,true,function()return not state.running end)end
end
end
elseif allInOne then local didPromptTask=false local _,_,curH3=getChar()if curH3 and not isYellowSpringsPos(curH3.Position)then
pcall(ensureYellowSpringsState,true,function()return not state.running end)_,_,curH3=getChar()end
if curH3 and isYellowSpringsPos(curH3.Position)and(not state._soulChestSealed or not state._soulMineSealed)then local w1P=workspace:FindFirstChild("World1")local bestPr,bestKind,bestPPos,bestPD=nil,nil,nil,380
if w1P then
for _,d in ipairs(w1P:GetDescendants())do
if d:IsA("ProximityPrompt")and d.Enabled and d.Parent then local p=d.Parent:IsA("BasePart")and d.Parent.Position or(d.Parent:IsA("Model")and d.Parent:GetPivot().Position)if p and isYellowSpringsPos(p)and(not bodyPos or(p-bodyPos).Magnitude>=20)then local actL=tostring(d.ActionText or ""):lower()local objL=(tostring(d.ObjectText or "")..tostring(d.Parent.Name or "")):lower()local kP=nil
if(not state._soulChestSealed)and state.autoChests and(actL:find("open")or actL:find("dig")or objL:find("chest"))then
kP="chest"elseif(not state._soulMineSealed)and state.autoMining and(actL:find("mine")or objL:find("ore"))then
kP="mine"end
if kP then local dp=(p-curH3.Position).Magnitude
if dp<bestPD then bestPD=dp;bestPr=d;bestKind=kP;bestPPos=p end
end
end
end
end
end
if bestPr and bestPPos then
didPromptTask=true
state.statusText=string.format("%s: Interacting YS %s...",tagLabel,bestKind)local okTr=travelTo(avoidBodyDetour(curH3.Position,bestPPos),function()local eP=shouldExitDayCycle()return eP or not bestPr.Parent or not bestPr.Enabled
end)if okTr and bestPr.Parent and bestPr.Enabled then
triggerPrompt(bestPr,Vector3.new(0,2.0,-2.5),true)task.wait(0.45)if bestPr.Parent and bestPr.Enabled then local fKey=(bestKind=="chest")and "_soulChestSealFails"or "_soulMineSealFails"state[fKey]=(state[fKey]or 0)+1
if state[fKey]>=2 then
if bestKind=="chest"then state._soulChestSealed=true else state._soulMineSealed=true end
logEv("SOUL_TASK_SEALED",{task=bestKind,status="YS "..bestKind.." prompt sealed for Soul; delegating to Main Body"})end
end
end
end
end
if not didPromptTask then local mobT0=os.clock()local mobEnd=mobT0+18
mobBursts+=1 local mobPathF=(state.soulDualTaskPath==true)and activePathFocus or nil
state.statusText=mobPathF
and string.format("%s: Farming YS Mobs [%s] (Body %s x250M)...",tagLabel,mobPathF,activeSpot.statCap)or string.format("%s: Farming YS Mobs (Body %s x250M)...",tagLabel,activeSpot.statCap)pcall(fightMobs,{mobs=YS_MOB_IDS,inCave=true,targetPosition=idleRingPos,gearSet=chosenGear,pathFocus=mobPathF,text=tagLabel..(mobPathF and(": YS Mobs ["..mobPathF.."]")or ": YS Mobs"),},function()local eM=shouldExitDayCycle()
if eM or os.clock()>=mobEnd then return true end local _,_,hM=getChar()if hM and findNearestReachableEcho(hM.Position)~=nil then return true end
if(os.clock()-mobT0)>=4.0 and findNextDayBossTarget(false)~=nil then return true end
return false
end,nil)task.wait(0.25)end
else local _,hmI,hrpI=getChar()if hrpI and not isYellowSpringsPos(hrpI.Position)then
pcall(ensureYellowSpringsState,true,function()return not state.running end)_,hmI,hrpI=getChar()end
if hmI and hrpI then local distBody=bodyPos and(hrpI.Position-bodyPos).Magnitude or 40 local distRing=(hrpI.Position-idleRingPos).Magnitude local dyRing=math.abs(idleRingPos.Y-hrpI.Position.Y)if distBody<24 or distRing>45 then local dGoal=avoidBodyDetour(hrpI.Position,idleRingPos)local dGoalDist=(hrpI.Position-dGoal).Magnitude local wantFlyR=state.autoFlight and(isFlyingNow()and(dGoalDist>16 or dyRing>5)or(dGoalDist>48 or dyRing>10))
if wantFlyR then
if not isFlyingNow()then pcall(ensureFlight,true)end
if isFlyingNow()then local toR=(dGoal+Vector3.new(0,2,0))-hrpI.Position
setCombatAirAim(toR.Magnitude>0.3 and toR.Unit or nil)stepCombatAirSteer(hrpI,hmI,dGoal+Vector3.new(0,2,0),4,nil,95)else
hmI.WalkSpeed=math.max(hmI.WalkSpeed,42)hmI:MoveTo(dGoal)end
else
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
hmI.WalkSpeed=math.max(hmI.WalkSpeed,42)hmI:MoveTo(dGoal)end
else
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
end
end local gainedSoFar=math.max(0,(tonumber(lp:GetAttribute("SoulEssence"))or essStart)-essStart)state.statusText=string.format("Soul-Proj Day: %s @ %s | %d Kills, %d Echoes (+%d Ess | Night @ 18:20)",activeSpot.statCap,activeSpot.areaName,kills,echoes,gainedSoFar)task.wait(0.8)end
end
setCombatAirAim(nil)if exitReason=="hp_retreat"then
logEv("SOUL_HP_RETREAT",{hpPct=math.floor(soulHpRatio()*100),kills=kills,echoes=echoes})end local _,_,hEnd=getChar()if lp:GetAttribute("SoulProjected")==true and hEnd and bodyPos and isYellowSpringsPos(bodyPos)and not isYellowSpringsPos(hEnd.Position)then
pcall(ensureYellowSpringsState,true,function()return not state.running end)end
if lp:GetAttribute("SoulProjected")==true then
state.statusText="Soul-Proj Day: Merging back to body (Banking Soul Pouch)..."pcall(returnSoulToBody,bodyPos)end
state._dayProjSpot=nil
state._dayProjPathFocus=nil
if state.autoPausePills then
pcall(syncAutoPausePills,true)end
if allInOne and state.soulDualTaskPath and lp:GetAttribute("SoulProjected")~=true then
pcall(autoUpgradePathsAndLaws,false)end local essEnd=tonumber(lp:GetAttribute("SoulEssence"))or essStart local cycSec=math.floor((os.clock()-cycT0)*10)/10 local statEndDT=statObjDT and tonumber(statObjDT.Value)or statStartDT local statDeltaDT=math.max(0,statEndDT-statStartDT)if activeSpot and activeSpot.statCap=="Physique"and statDeltaDT>0 then
state._soulPhysNoGainStreak=0
state._soulPhysProjBlockedUntil=0
end local pWinsDelta=activePathFocus and math.max(0,(tonumber(lp:GetAttribute("PathWins_"..activePathFocus))or pathWins0)-pathWins0)or 0 local pInsDelta=activePathFocus and math.max(0,(tonumber(lp:GetAttribute("PathInsight_"..activePathFocus))or pathIns0)-pathIns0)or 0 local pillOkDT=(pillTotTicks==0)or(pillRunTicks>0)logEv("SOUL_DAY_PROJ_END",{sec=cycSec,kills=kills,echoes=echoes,mobBursts=mobBursts,essDelta=math.max(0,essEnd-essStart),
stat=activeSpot and activeSpot.statCap or "",statDelta=statDeltaDT,path=activePathFocus or "",pathWins=pWinsDelta,pathIns=pInsDelta,pillOk=pillOkDT,reason=tostring(exitReason),status=string.format("Ended (%s): %d kills, %d echoes, +%d Ess | %s +%dW/+%dI",tostring(exitReason),kills,echoes,math.max(0,essEnd-essStart),activePathFocus or "Free",pWinsDelta,pInsDelta),})return true
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.fightMobs=fightMobs
gEnv.huntOpBossDrops=huntOpBossDrops
gEnv.runDaytimeSoulProjBossCycle=runDaytimeSoulProjBossCycle
end
end
for _,attrName in ipairs({"CurrentTrainingStation","TrainingStationState","IsBreakingThrough","InBreakthroughTrial","SoulProjected"})do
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
 local needMoreS=(gS and gS.needsMoreSoulEssence)and gS.needsMoreSoulEssence(sStage,sEss,sCap)or(sStage<6 or sEss<sCap)if sStage>=5 and clkNow>=5.0 and clkNow<18.2 and needMoreS and not isInTrialOrBreakthrough()and(lp:GetAttribute("SoulProjected")==true or readyInS<=0)then local okDp,resDp=pcall(runDaytimeSoulProjBossCycle)if not okDp then
state.statusText="Soul-Proj Day Err: "..tostring(resDp):sub(1,56)local gD=gS and gS.diagLog
if gD then pcall(gD,"SYS","LUA_ERR",{msg=tostring(resDp),status="runDaytimeSoulProjBossCycle"})end
end
didEchoBoss=(okDp and resDp==true)elseif sStage>=2 and sStage<5 and clkNow>=5.0 and clkNow<echoCut and readyInS<=65 and not hasPendE and needMoreS and not isInTrialOrBreakthrough()then local okE,resE=pcall(runSoulEchoBossHunt)didEchoBoss=(okE and resE==true)end
if not didEchoBoss then local waitAtEcho=(sStage<5)and hasPendE and clkNow>=5.0 and clkNow<echoCut and readyInS<=75 local dayTrainWin=(clkNow>=5.0 and clkNow<18.2)and(not waitAtEcho)if dayTrainWin then local okB,bInfo=getBreakthroughInfoCached(6.0)local statMode=state.endgameStatMode or "Auto"local statToFarm=(statMode=="Qi"and "qi")or(statMode=="Physique"and "physique")or pickFastestStatToFarm(okB and bInfo or nil)
 local statCap=statToFarm=="qi"and "Qi"or "Physique"local wantedSpot=(statToFarm=="qi")and state.endgameQiStation or state.endgameBodyStation local filterSet=nil
if wantedSpot and wantedSpot~="Auto"then local chk=getUnlockedStations(statCap,{[wantedSpot]=true})if #chk>0 then filterSet={[wantedSpot]=true}end
end local trainT0=os.clock()state.objText=string.format("Soul-Only Day Train: %s (Night @ 18:20)",statCap)trainAtStation(statToFarm,filterSet,nil,function()if not state.running or not state.autoQuest or not state.soulOnlyFocusMode then return true end
if isSoulNightWorkReady and isSoulNightWorkReady()then return true end local cH=(gS and gS.getSoulClockHour and gS.getSoulClockHour())or 12
if cH>=18.2 or cH<5.0 then return true end local rIn=math.max(0,(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)-workspace:GetServerTimeNow())if sStage>=5 and rIn<=0 and os.clock()-trainT0>=4 then return true end
if sStage>=2 and sStage<5 and cH<echoCut and rIn<=55 and os.clock()-trainT0>=45 then return true end
return false
end)else local pendInYS=waitAtEcho and typeof(pendE.pos)=="Vector3"and isYellowSpringsPos(pendE.pos)if isInSmithyNow()then pcall(ensureSmithyState,false)end
if not pendInYS then local _,_,yHrp=getChar()if isInCaveNow()or(yHrp and isYellowSpringsPos(yHrp.Position))then pcall(ensureCaveState,false)end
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
if not didPathGrind and not didMineOrForge and not state.bossRecovery and state.autoSoulCultivation
and(lp:GetAttribute("SoulProjected")~=true or(isSoulNightNow and isSoulNightNow()))and os.clock()-(state.lastSoulCultCheck or 0)>=30 then local okS,sRes=pcall(runSoulCultivationCycle,false)didSoulCult=okS and sRes==true
end local huntedBoss=false
if not didPathGrind and not didSoulCult and state.autoBossHunt and hasReadyOpBossHunt(false)then local huntOk,huntResult=pcall(huntOpBossDrops)huntedBoss=huntOk and huntResult==true
end
if state.autoChests and not state.bossRecovery and hasReadyMapChest(true,false,nil,true)then
pcall(collectMapChests,false,true)end
if not didPathGrind and not didMineOrForge and not didSoulCult and not huntedBoss and not state.bossRecovery then local gEnvDT=getgenv and getgenv().__TocEnv or{}local sStageDT=tonumber(lp:GetAttribute("SoulStage"))or 1 local readyInDT=math.max(0,(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)-workspace:GetServerTimeNow())local clkDT=gEnvDT.getSoulClockHour and gEnvDT.getSoulClockHour()or 12
 local needEssDT=(not gEnvDT.needsMoreSoulEssence)or gEnvDT.needsMoreSoulEssence(sStageDT,tonumber(lp:GetAttribute("SoulEssence"))or 0,tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500)local nightHoldDT=state.autoSoulCultivation and needEssDT and(clkDT>=18.2 or clkDT<5.0)local didDualTask=false
if state.soulDualTask and sStageDT>=5 and not nightHoldDT
and not(state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow())and(lp:GetAttribute("SoulProjected")==true or readyInDT<=0)then local okDT,resDT=pcall(runDaytimeSoulProjBossCycle,true)if not okDT then local gDE=gEnvDT.diagLog
if gDE then pcall(gDE,"SYS","LUA_ERR",{msg=tostring(resDT),status="runDaytimeSoulProjBossCycle(allInOne)"})end
end
didDualTask=(okDT and resDT==true)end
if not didDualTask then local okB,bInfo=getBreakthroughInfoCached(6.0)local statMode=state.endgameStatMode or "Auto"local statToFarm
if statMode=="Qi"then
statToFarm="qi"elseif statMode=="Physique"then
statToFarm="physique"else
statToFarm=pickFastestStatToFarm(okB and bInfo or nil)end local statCap=statToFarm=="qi"and "Qi"or "Physique"if needsHeavensBlessing(statCap)then
pcall(tryClaimHeavensBlessing,statCap)end local wantedSpot=(statToFarm=="qi")and state.endgameQiStation or state.endgameBodyStation local filterSet=nil
if wantedSpot and wantedSpot~="Auto"then local chk=getUnlockedStations(statCap,{[wantedSpot]=true})if #chk>0 then
filterSet={[wantedSpot]=true}end
end local startRev=state.endgameConfigRev or 0 local trainDT0=os.clock()state.objText=string.format("Endgame [%s]: %s (%s)",statMode,statCap,filterSet and wantedSpot or "Auto Best")trainAtStation(statToFarm,filterSet,nil,function()if not state.autoQuest then return true end
if(state.endgameConfigRev or 0)~=startRev then return true end
if state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then
return true
end
if state.soulDualTask and sStageDT>=5 and os.clock()-trainDT0>=5.0 then local rInNow=math.max(0,(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)-workspace:GetServerTimeNow())local cNowDT=gEnvDT.getSoulClockHour and gEnvDT.getSoulClockHour()or 12 local nHold=state.autoSoulCultivation and needEssDT and(cNowDT>=18.2 or cNowDT<5.0)if rInNow<=0 and not nHold then return true end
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
