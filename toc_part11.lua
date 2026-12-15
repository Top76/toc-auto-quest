local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local BIS_CORE_SETS,BIS_GEAR_SETS,BIS_REFINE_SLOTS_COMBAT,BIS_SET_ORDER,BIS_SLOTS,R,RUNE_BY_PRESET_SLOT,SECT_HALL_LAND,SMITHY_ANVIL_POS,SMITHY_FURNACE_POS=E.BIS_CORE_SETS,E.BIS_GEAR_SETS,E.BIS_REFINE_SLOTS_COMBAT,E.BIS_SET_ORDER,E.BIS_SLOTS,E.R,E.RUNE_BY_PRESET_SLOT,E.SECT_HALL_LAND,E.SMITHY_ANVIL_POS,E.SMITHY_FURNACE_POS
local autoEquipBestRelics,buildProtectedGearSet,checkAndMendGear,checkMerchantForManuals,ensureBestPickaxe,ensureCaveState,ensureSmithyState,ensureYellowSpringsState,equipBestGearSet,fightMobs=E.autoEquipBestRelics,E.buildProtectedGearSet,E.checkAndMendGear,E.checkMerchantForManuals,E.ensureBestPickaxe,E.ensureCaveState,E.ensureSmithyState,E.ensureYellowSpringsState,E.equipBestGearSet,E.fightMobs
local findSmithyPrompt,getBiSProgressSummary,getChar,getForgeGradeMap,getMobPos,getQualityRank,getUpdate1Snapshot,hasReadyOpBossHunt,hasSatisfiedBiSSlot,isActivelyTraining=E.findSmithyPrompt,E.getBiSProgressSummary,E.getChar,E.getForgeGradeMap,E.getMobPos,E.getQualityRank,E.getUpdate1Snapshot,E.hasReadyOpBossHunt,E.hasSatisfiedBiSSlot,E.isActivelyTraining
local isCavePos,isFallenRiftPos,isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough,isItemRelevantForSet,isSetAlreadyAtCap,isYellowSpringsPos,leaveStation,lp=E.isCavePos,E.isFallenRiftPos,E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough,E.isItemRelevantForSet,E.isSetAlreadyAtCap,E.isYellowSpringsPos,E.leaveStation,E.lp
local pickForgeSnap,playForgeWorkSession,refineBiSItem,refreshForgeSnap,runAutoMining,safeInvoke,safeRequestStreamAround,salvageRedundantGear,scoreItemForSet,state=E.pickForgeSnap,E.playForgeWorkSession,E.refineBiSItem,E.refreshForgeSnap,E.runAutoMining,E.safeInvoke,E.safeRequestStreamAround,E.salvageRedundantGear,E.scoreItemForSet,E.state
local touchLoopBeat,travelTo,triggerPrompt,unpackRemoteOk=E.touchLoopBeat,E.travelTo,E.triggerPrompt,E.unpackRemoteOk
local function runForgeUpgradeCycle(allowWhenPaused)if lp:GetAttribute("InFallenRift")==true then return false end
if(not allowWhenPaused and not state.autoForge and not state.autoBiSForge)or not R.ForgeRequest or isInTrialOrBreakthrough()then return false end
if allowWhenPaused then state._manualU1Task=true end local snap=refreshForgeSnap()if not snap then
if allowWhenPaused then state._manualU1Task=nil end
return false
end
state._forgeSnapAt=os.clock()local mats=type(snap.materials)=="table"and snap.materials or{}local fcMod=ReplicatedStorage:FindFirstChild("Forging")and ReplicatedStorage.Forging:FindFirstChild("ForgeConfig")local okFC,FC=pcall(function()return fcMod and require(fcMod)end)if not okFC or type(FC)~="table"then
if allowWhenPaused then state._manualU1Task=nil end
return false
end local qR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0 local gradeIdxById=getForgeGradeMap(FC)local hasJadePick=(state._miningSnap and type(state._miningSnap.owned)=="table"and state._miningSnap.owned.JadeDragon==true)or(tonumber(lp:GetAttribute("MinerPickTier"))or 0)>=3
if not hasJadePick and(state.autoBuyJadePick or state.autoBiSForge)then local ms=ensureBestPickaxe()hasJadePick=(ms and type(ms.owned)=="table"and ms.owned.JadeDragon==true)or(tonumber(lp:GetAttribute("MinerPickTier"))or 0)>=3
end local minSmeltGrade=(qR>=11)and 6 or math.max(1,math.min(5,math.floor((qR+1)/2)))local canSmelt=false local coal=tonumber(mats.SpiritCoal)or 0
if coal>=1 then
for _,g in ipairs(FC.Grades or{})do
if(g.index or 0)>=minSmeltGrade and(tonumber(mats[g.ore])or 0)>=3 then
canSmelt=true
break
end
end
end local function hasMatsForRecipe(kDef,g,curMats)for _,req in ipairs(kDef.recipe or{})do local mName=req[1]if mName=="ingot"then mName=g.ingot
elseif mName=="catalyst"then mName=g.catalyst end
if mName and(tonumber(curMats[mName])or 0)<(tonumber(req[2])or 1)then
return false
end
end
for _,ex in ipairs(g.extra or{})do
if(tonumber(curMats[ex[1]])or 0)<(tonumber(ex[2])or 1)then
return false
end
end
return true
end local function computeWantedCrafts(curSnap,curMats)local list={}local items=(curSnap and curSnap.items)or{}if state.autoBiSForge then local targetGradeIdx=(qR>=11)and 6 or math.min(#(FC.Grades or{}),math.max(1,math.floor((qR+1)/2)))local targetG=FC.Grades and FC.Grades[targetGradeIdx]if not targetG then return list end local soulOn=ReplicatedStorage:GetAttribute("SoulCultivationOn")==true
 local planned={}local setCfg=type(state.bisSetEnabled)=="table"and state.bisSetEnabled or{}for _,setKey in ipairs(BIS_SET_ORDER)do local setDef=BIS_GEAR_SETS[setKey]local enabledSet=(setCfg[setKey]~=false)local soulAllowed=(setKey~="Soul")or(soulOn and targetGradeIdx>=6)if enabledSet and soulAllowed and targetGradeIdx>=(setDef.minGrade or 1)then
for _,slotName in ipairs(BIS_SLOTS)do local wantRune=setDef[slotName]local kindId=(slotName=="Weapon")and((setKey=="Combat")and(state.combatWeaponKind or "Sword")or "Dagger")or slotName local kDef=FC.KindById and FC.KindById[kindId]local pKey=slotName..":"..kindId..":"..tostring(wantRune)if kDef and not planned[pKey]then local satisfied=hasSatisfiedBiSSlot(items,setKey,slotName,targetGradeIdx,gradeIdxById,5)local runeAllowed=true
if type(FC.runesFor)=="function"then local okR,allowed=pcall(FC.runesFor,kDef.id,targetGradeIdx)if okR and type(allowed)=="table"and #allowed>0 and not table.find(allowed,wantRune)then
runeAllowed=false
end
end
if not satisfied and runeAllowed and hasMatsForRecipe(kDef,targetG,curMats)then
planned[pKey]=true
table.insert(list,{kind=kDef.id,slot=kDef.slot,grade=targetG.id,gradeIdx=targetG.index,rune=wantRune,setKey=setKey})if #list>=3 then return list end
end
end
end
end
end
return list
end local slotKinds={"Helm","Body","Bracers","Boots",state.combatWeaponKind or "Sword"}local bestOwnedBySlot={}for _,it in ipairs(items)do
if type(it)=="table"and not it.broken and it.slot then local gNum=gradeIdxById[it.grade]or tonumber(it.grade)or 0
if it.slot~="Weapon"or it.kind==(state.combatWeaponKind or "Sword")then
bestOwnedBySlot[it.slot]=math.max(bestOwnedBySlot[it.slot]or 0,gNum)end
end
end
for _,kId in ipairs(slotKinds)do local kDef=FC.KindById and FC.KindById[kId]if kDef then local curG=bestOwnedBySlot[kDef.slot]or 0 local bestG=nil
for gi =#FC.Grades,curG+1,-1 do local g=FC.Grades[gi]if qR>=(g.realm or 1)and hasMatsForRecipe(kDef,g,curMats)then
bestG=g;break
end
end
if bestG then
table.insert(list,{kind=kDef.id,slot=kDef.slot,grade=bestG.id,gradeIdx=bestG.index})end
end
end
return list
end local didEquipAny=false
if state.autoBiSForge then
didEquipAny=equipBestGearSet(state._activeGearSet or "Combat",true)snap=state._forgeSnap or snap
else local eqCur,bestOwned={},{}for _,it in ipairs(snap.items or{})do
if type(it)=="table"and it.slot then local gNum=gradeIdxById[it.grade]or tonumber(it.grade)or 0
if it.equipped then eqCur[it.slot]=math.max(eqCur[it.slot]or 0,gNum)end
if not bestOwned[it.slot]or gNum>bestOwned[it.slot].g then
bestOwned[it.slot]={g=gNum,uid=it.uid}end
end
end
for slotName,best in pairs(bestOwned)do
if best.uid and best.g>(eqCur[slotName]or 0)then
if unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Equip",best.uid))then didEquipAny=true end
end
end
if didEquipAny then snap=refreshForgeSnap()or snap end
end local wantedCrafts=computeWantedCrafts(snap,mats)local hasObsoleteSalvage=false
if state.autoSalvageTrash and type(snap.items)=="table"then local protChk=buildProtectedGearSet(snap.items,gradeIdxById)for _,it in ipairs(snap.items)do
if type(it)=="table"and it.uid and not protChk[it.uid]then local gN=gradeIdxById[it.grade]or tonumber(it.grade)or 0 local qN=getQualityRank(it.quality)if gN<6 or qN<5 or #snap.items>=32 then
hasObsoleteSalvage=true
break
end
end
end
end local needsSalvage=hasObsoleteSalvage local function buildSmartRefinePlan(curSnap,curMats)local plan={}if not state.autoBiSForge or(tonumber(curMats.TemperingStone)or 0)<=0 or type(curSnap and curSnap.items)~="table"then
return plan
end local items=curSnap.items local curJade=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value)or 0 local tempSt=tonumber(curMats.TemperingStone)or 0 local setCfg=type(state.bisSetEnabled)=="table"and state.bisSetEnabled or{}local bestBySet={}local coreAllAt6,coreAllAt10=true,true
for _,setKey in ipairs(BIS_SET_ORDER)do
if setCfg[setKey]~=false then local bMap={}for _,slotName in ipairs(BIS_SLOTS)do local bestIt,bestSc=nil,-1
for _,it in ipairs(items)do
if type(it)=="table"and it.slot==slotName and not it.broken then local sc=scoreItemForSet(it,setKey,gradeIdxById)if sc>bestSc then bestSc=sc;bestIt=it end
end
end
if bestIt then bMap[slotName]=bestIt end
end
bestBySet[setKey]=bMap
if BIS_CORE_SETS[setKey]then
for _,slotName in ipairs(BIS_SLOTS)do local bi=bMap[slotName]if bi and isItemRelevantForSet(bi,setKey)and not isSetAlreadyAtCap(setKey,slotName,bMap)then local gN=gradeIdxById[bi.grade]or tonumber(bi.grade)or 0 local qN=getQualityRank(bi.quality)local rN=tonumber(bi.refine)or 0
if gN>=6 and qN>=5 then
if rN<6 then coreAllAt6=false end
if rN<10 then coreAllAt10=false end
end
end
end
end
end
end local seenUid={}for _,setKey in ipairs(BIS_SET_ORDER)do local bMap=bestBySet[setKey]if bMap then local isCore=BIS_CORE_SETS[setKey]==true
if isCore or coreAllAt6 then local slotSeq=(setKey=="Combat")and BIS_REFINE_SLOTS_COMBAT or BIS_SLOTS
for _,slotName in ipairs(slotSeq)do local bestIt=bMap[slotName]if bestIt and bestIt.uid and not seenUid[bestIt.uid]and isItemRelevantForSet(bestIt,setKey)and not isSetAlreadyAtCap(setKey,slotName,bMap)then local gN=gradeIdxById[bestIt.grade]or tonumber(bestIt.grade)or 0 local qN=getQualityRank(bestIt.quality)local curRef=tonumber(bestIt.refine)or 0 local isCF=(gN>=6 and qN>=5)if(qR<11)or isCF then
 local maxTarget=isCF and(isCore and 10 or(coreAllAt10 and 10 or 6))or(tempSt>=20 and 6 or 3)if state.autoJadeRefine~=true then maxTarget=math.min(maxTarget,6)end local minJade=isCore and 12 or 120 local needIng,needSt=1,(curRef>=6 and 3 or(curRef>=3 and 2 or 1))if type(FC.refineCost)=="function"then local okC,cIng,cSt=pcall(FC.refineCost,curRef,gN)if okC and tonumber(cSt)then needIng=tonumber(cIng)or needIng;needSt=tonumber(cSt)end
end local gDefP=FC.Grades and FC.Grades[gN]local haveIng=(not gDefP or not gDefP.ingot)and 999 or(tonumber(curMats[gDefP.ingot])or 0)if curRef<maxTarget and tempSt>=needSt and haveIng>=needIng
and(curRef<6 or(state.autoJadeRefine==true and isCF and hasJadePick and curJade>=minJade))then
seenUid[bestIt.uid]=true
table.insert(plan,{item=bestIt,setKey=setKey,targetCap=maxTarget,minJade=minJade,needSt=needSt})end
end
end
end
end
end
end
return plan
end local refPlanPre=buildSmartRefinePlan(snap,mats)local hasOtherSmithyWork=canSmelt or(#wantedCrafts>0)or needsSalvage local tempStonePre=tonumber(mats.TemperingStone)or 0 local hasRefineCand=(#refPlanPre>0)and(allowWhenPaused or hasOtherSmithyWork or tempStonePre>=6)if not hasOtherSmithyWork and not hasRefineCand then
if didEquipAny then getUpdate1Snapshot(true)end
if allowWhenPaused then state._manualU1Task=nil end
return didEquipAny
end local smithyTripT0=os.clock()if not ensureSmithyState(true)then
if allowWhenPaused then state._manualU1Task=nil end
return didEquipAny
end local smithyWorkT0=os.clock()local smithyTravelSec=smithyWorkT0-smithyTripT0 local didAny=didEquipAny
if canSmelt then
travelTo(SMITHY_FURNACE_POS+Vector3.new(0,1.5,2.5))local fChk=refreshForgeSnap()if not(fChk and fChk.atFurnace==true)then local fp=findSmithyPrompt("Furnace")if fp then triggerPrompt(fp);task.wait(0.2)end
end
for gi =#FC.Grades,minSmeltGrade,-1 do local g=FC.Grades[gi]local oreCnt=tonumber(mats[g.ore])or 0 local coalCnt=tonumber(mats.SpiritCoal)or 0 local makeN=math.min(math.floor(oreCnt/3),coalCnt,50)if makeN>0 then
state.statusText=string.format("Smelting %dx %s...",makeN,g.ingot)local rOk,sT1,_,sT2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Smelt",g.index,makeN))if rOk then
didAny=true local fullSm=pickForgeSnap(sT1,sT2)if fullSm then
state._forgeSnap=fullSm;snap=fullSm;mats=fullSm.materials or mats
else local refS=refreshForgeSnap()if refS then snap=refS;mats=refS.materials or mats end
end
end
end
end
wantedCrafts=computeWantedCrafts(snap,mats)end
if #wantedCrafts>0 or needsSalvage or hasRefineCand then
travelTo(SMITHY_ANVIL_POS+Vector3.new(0,1.5,2.5))local aChk=refreshForgeSnap()if not(aChk and aChk.atAnvil==true)then local ap=findSmithyPrompt("Anvil")if ap then triggerPrompt(ap);task.wait(0.25)end
aChk=refreshForgeSnap()end
snap=aChk or snap
mats=(snap and snap.materials)or mats
if state.autoSalvageTrash and snap and snap.atAnvil==true and hasObsoleteSalvage then local scnt=salvageRedundantGear(snap,gradeIdxById)if scnt>0 then
didAny=true local gDF=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDF then pcall(gDF,"FORGE","FORGE_SALVAGE",{count=scnt,status="Salvaged "..scnt.." gear"})end
snap=refreshForgeSnap()or snap
mats=(snap and snap.materials)or mats
wantedCrafts=computeWantedCrafts(snap,mats)end
end local presetMap=RUNE_BY_PRESET_SLOT[state.forgeRunePreset or "Balanced"]or RUNE_BY_PRESET_SLOT.Balanced
for _,cw in ipairs(wantedCrafts)do
if not state.running then break end
if cw.setKey and hasSatisfiedBiSSlot(snap and snap.items or{},cw.setKey,cw.slot,cw.gradeIdx,gradeIdxById,5)then
continue
end local kDefCur=FC.KindById and FC.KindById[cw.kind]local gCur=FC.Grades and FC.Grades[cw.gradeIdx]if kDefCur and gCur and not hasMatsForRecipe(kDefCur,gCur,mats)then
continue
end
if #(snap and snap.items or{})>=39 and state.autoSalvageTrash then
salvageRedundantGear(snap,gradeIdxById)snap=refreshForgeSnap()or snap
end
if #(snap and snap.items or{})>=40 then break end local runeId=cw.rune or presetMap[cw.slot]or "Health"if type(FC.runesFor)=="function"then local okR,allowed=pcall(FC.runesFor,cw.kind,cw.gradeIdx)if okR and type(allowed)=="table"and #allowed>0 and not table.find(allowed,runeId)then
if cw.setKey then
continue
end
runeId=allowed[1]end
end
state.statusText=string.format("Forging %s %s (%s)...",cw.grade,cw.kind,runeId)local bOk,workRes,_,bSnap=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Begin",cw.kind,cw.gradeIdx,runeId))if bOk then
if type(workRes)=="table"and workRes.mode=="Work"then
playForgeWorkSession(workRes)else local bFull=pickForgeSnap(workRes,bSnap)if bFull then state._forgeSnap=bFull end
end
didAny=true local gDF=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDF then pcall(gDF,"FORGE","FORGE_CRAFT",{grade=tostring(cw.grade),kind=tostring(cw.kind),rune=tostring(runeId),set=tostring(cw.setKey or ""),status=string.format("Crafted %s %s (%s)",tostring(cw.grade),tostring(cw.kind),tostring(runeId))})end
snap=refreshForgeSnap()or state._forgeSnap
mats=(snap and snap.materials)or mats
end
end
if snap and snap.atAnvil==true and type(snap.items)=="table"and(tonumber(mats.TemperingStone)or 0)>0 then local refPlan=buildSmartRefinePlan(snap,mats)for _,rp in ipairs(refPlan)do local curSt=tonumber(mats.TemperingStone)or 0
if not state.running or curSt<(rp.needSt or 1)then break end local okRef=refineBiSItem(rp.item,hasJadePick,gradeIdxById,mats,rp.targetCap,rp.minJade)snap=refreshForgeSnap()or snap
mats=(snap and snap.materials)or mats
if okRef then
didAny=true
elseif not(snap and snap.atAnvil==true)or(tonumber(mats.TemperingStone)or 0)<(rp.needSt or 1)then
break
end
end
end
if state.autoSalvageTrash and snap and snap.atAnvil==true then local scnt2=salvageRedundantGear(snap,gradeIdxById)if scnt2>0 then
didAny=true local gDF=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDF then pcall(gDF,"FORGE","FORGE_SALVAGE",{count=scnt2,status="Salvaged "..scnt2 .." gear"})end
end
end
end
if state.autoBiSForge then
equipBestGearSet(state._activeGearSet or "Combat",true)end local gDTs=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDTs then local sNow=os.clock()local sTot=math.floor((sNow-smithyTripT0)*10)/10 local sTrv=math.floor(smithyTravelSec*10)/10 local sWrk=math.floor(math.max(0,sNow-smithyWorkT0)*10)/10
pcall(gDTs,"PERF","TRIP_END",{where="Smithy",travelSec=sTrv,workSec=sWrk,sec=sTot,didWork=didAny==true})end
if not didAny then local gDW=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDW then local elS=math.floor((os.clock()-smithyTripT0)*10)/10
pcall(gDW,"PERF","WASTED_TRIP",{where="Smithy",sec=elS,status=string.format("Smithy trip (%.1fs): 0 work",elS)})end
end
ensureSmithyState(false)state.lastForgeCheck=os.clock()getUpdate1Snapshot(true)if allowWhenPaused then state._manualU1Task=nil end
return didAny
end
local function gatherSpiritWood(needCount,maxDurationSec)needCount=math.max(1,tonumber(needCount)or 1)maxDurationSec=tonumber(maxDurationSec)or 90 local snap=refreshForgeSnap()local curWood=tonumber(snap and snap.materials and snap.materials.SpiritWood)or 0
if curWood>=needCount then return true end
ensureSmithyState(false)if isInCaveNow()and not ensureCaveState(false)then return false end local t0=os.clock()
 local gEnvU=getgenv and getgenv().__TocEnv
for _ =1,18 do
if not state.running or isInTrialOrBreakthrough()or os.clock()-t0>maxDurationSec then break end
if gEnvU and gEnvU.hasUrgentUpdate1Work and gEnvU.hasUrgentUpdate1Work()then break end
touchLoopBeat()local _,_,hrp=getChar()if not hrp then break end local trees=workspace:FindFirstChild("StudioOnly_SpiritTrees")if not trees then
safeRequestStreamAround(Vector3.new(-1210,190,-180),0.5)task.wait(0.25)trees=workspace:FindFirstChild("StudioOnly_SpiritTrees")end
if not trees then break end local bestT,bestP,bestPos,bestD=nil,nil,nil,math.huge
for _,tr in ipairs(trees:GetChildren())do local pr=tr:FindFirstChild("GatherWood",true)if pr and pr:IsA("ProximityPrompt")and pr.Enabled then local tp=tr:GetPivot().Position local d=(tp-hrp.Position).Magnitude
if d<bestD then
bestD=d
bestT=tr
bestP=pr
bestPos=tp
end
end
end
if not bestT or not bestP or not bestPos then break end
state.statusText=string.format("Gathering Spirit Wood (%d/%d)...",curWood,needCount)if travelTo(bestPos+Vector3.new(0,2,-4))then
task.wait(0.15)if bestP.Enabled then local dur=tonumber(bestP.HoldDuration)or 2.9
pcall(function()fireproximityprompt(bestP)end)task.wait(0.25)if bestP.Enabled then
pcall(function()bestP:InputHoldBegin()end)task.wait(dur+0.2)pcall(function()bestP:InputHoldEnd()end)task.wait(0.35)end
end
end
snap=refreshForgeSnap()curWood=tonumber(snap and snap.materials and snap.materials.SpiritWood)or curWood
if curWood>=needCount then return true end
end
return curWood>=needCount
end
do local afgPadHeld=false local afgStruck=false local afgFoldedAt=0 local afgQuenched=false local afgSceneHooked=false local function afgSetPad(pad,want)if want==afgPadHeld then return end
afgPadHeld=want
if type(firesignal)=="function"and pad then
pcall(firesignal,want and pad.MouseButton1Down or pad.MouseButton1Up)else
pcall(function()VirtualInputManager:SendKeyEvent(want,Enum.KeyCode.Space,false,game)end)end
end local function afgReadDialVal(dial)local np=dial and dial:FindFirstChild("NeedlePivot")if not np then return nil end
return math.clamp((np.Rotation+90)/180,0,1)end local function afgReadDialBand(dial,fallbackBand)if type(fallbackBand)=="table"and tonumber(fallbackBand[1])and tonumber(fallbackBand[2])then
 local lo,hi=tonumber(fallbackBand[1]),tonumber(fallbackBand[2])return 0.5*(lo+hi),lo,hi
end
if not dial then return nil,nil,nil end local lo,hi=nil,nil
for i =1,30 do local seg=dial:FindFirstChild("Seg"..i)if seg and seg.BackgroundTransparency<0.35 then local v=(i-0.5)/30
if not lo then lo=v end
hi=v
end
end
if lo and hi then return 0.5*(lo+hi),lo,hi end
return nil,nil,nil
end local function afgReadHoneCenter(dial)local arc=dial and dial:FindFirstChild("HoneArc")if not arc or not arc.Visible then return nil end local okP,pts=pcall(function()return arc:GetControlPoints()end)if not okP or type(pts)~="table"or #pts<2 then return nil end local function ptToVal(cp)
 local px,py=cp.Position.X.Scale,cp.Position.Y.Scale local cosA=math.clamp((px-0.5)/0.335,-1,1)local sinA=math.clamp((0.8406-py)/(0.335*1.6),-1,1)local ang=math.atan2(sinA,cosA)if ang<0 then ang=0 end
return math.clamp(1-(ang/math.pi),0,1)end local v1,v2=ptToVal(pts[1]),ptToVal(pts[#pts])return 0.5*(v1+v2)end local function tryHookForgeSceneStart()if afgSceneHooked then return end local pg=lp:FindFirstChild("PlayerGui")
 local fg=pg and pg:FindFirstChild("Forge")local ss=fg and fg:FindFirstChild("SceneStart")if ss and ss:IsA("BindableEvent")then
afgSceneHooked=true
table.insert(state.conns,ss.Event:Connect(function(workTbl)if type(workTbl)=="table"then
state._manualForgeWork=workTbl
afgStruck=false
afgQuenched=false
afgFoldedAt=0
end
end))end
end
tryHookForgeSceneStart()table.insert(state.conns,RunService.RenderStepped:Connect(function()if not state.running then
if afgPadHeld then afgSetPad(nil,false)end
return
end
if not afgSceneHooked then tryHookForgeSceneStart()end local pg=lp:FindFirstChild("PlayerGui")local hud=pg and pg:FindFirstChild("AnvilSceneHud")local pad=hud and hud:FindFirstChild("Pad")if not state.autoForgeMinigame or not hud or not hud.Enabled then
if afgPadHeld then afgSetPad(pad,false)end
afgStruck=false
afgQuenched=false
return
end local work=state._manualForgeWork local foldBtn=hud:FindFirstChild("Fold")local target=hud:FindFirstChild("Target")local dial=hud:FindFirstChild("Dial")local heatHeld=hud:FindFirstChild("HeatHeld")local honeTime=hud:FindFirstChild("HoneTime")if foldBtn and foldBtn.Visible then
afgSetPad(pad,false)if os.clock()-afgFoldedAt>=0.8 then
afgFoldedAt=os.clock()if type(firesignal)=="function"then
pcall(firesignal,foldBtn.Activated)else
pcall(function()VirtualInputManager:SendKeyEvent(true,Enum.KeyCode.F,false,game)end)task.delay(0.05,function()pcall(function()VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.F,false,game)end)end)end
end
return
end
if target and target.Visible then
afgSetPad(pad,false)local closer=target:FindFirstChild("Closer")local aim=target:FindFirstChild("Aim")local sc=closer and closer.Size.X.Scale or 9
if sc>1.35 then
afgStruck=false
elseif not afgStruck and sc<=1.035 and sc>=0.45 and aim then
afgStruck=true
if type(firesignal)=="function"then
pcall(firesignal,aim.MouseButton1Down)task.delay(0.03,function()pcall(firesignal,aim.MouseButton1Up)end)else local cPos=aim.AbsolutePosition+aim.AbsoluteSize*0.5
pcall(function()VirtualInputManager:SendMouseButtonEvent(cPos.X,cPos.Y,0,true,game,1)task.delay(0.03,function()VirtualInputManager:SendMouseButtonEvent(cPos.X,cPos.Y,0,false,game,1)end)end)end
end
return
end
if dial and dial.Visible and heatHeld and heatHeld.Visible then
afgQuenched=false
afgStruck=false local val=afgReadDialVal(dial)local mid=afgReadDialBand(dial,work and work.band)or 0.73
if val then
if val<mid-0.015 then
afgSetPad(pad,true)elseif val>mid+0.015 then
afgSetPad(pad,false)end
end
return
end
if dial and dial.Visible and honeTime and honeTime.Visible then
afgQuenched=false local val=afgReadDialVal(dial)local ctr=afgReadHoneCenter(dial)or 0.5
if val then
if val<ctr-0.012 then
afgSetPad(pad,true)elseif val>ctr+0.012 then
afgSetPad(pad,false)end
end
return
end local capLbl=dial and dial:FindFirstChild("Caption")if dial and dial.Visible and capLbl and capLbl.Text=="Color"then local val=afgReadDialVal(dial)local qMid,qLo=afgReadDialBand(dial,work and work.quench and work.quench.band)if not afgQuenched and val and qMid and val<=qMid+0.015 and val>=(qLo or 0.08)-0.08 then
afgQuenched=true
if type(firesignal)=="function"and pad then
pcall(firesignal,pad.MouseButton1Down)task.delay(0.05,function()pcall(firesignal,pad.MouseButton1Up)end)else
pcall(function()VirtualInputManager:SendKeyEvent(true,Enum.KeyCode.Space,false,game)end)task.delay(0.05,function()pcall(function()VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)end)end)end
else
afgSetPad(pad,false)end
return
end
afgSetPad(pad,false)end))end
local function ensurePathWeaponReady(pathId)local kindMap={Dagger="Dagger",Spear="Spear",Saber="Greatsword",Sword="Sword"}local kind=kindMap[pathId]if not kind then return true end
if not R.ForgeRequest or isInTrialOrBreakthrough()then return false end local snap=refreshForgeSnap()if not snap then return false end local function isWepDamaged(it)if type(it)~="table"then return true end local ed=type(it.edge)=="table"and it.edge or nil
return it.broken==true or(ed~=nil and(ed.row=="Shattered"or(tonumber(ed.left)or 1)<=0))end local function findOwned()
 local bestIt=nil
for _,it in ipairs((snap and snap.items)or{})do
if type(it)=="table"and it.kind==kind then
if not bestIt or(not isWepDamaged(it)and isWepDamaged(bestIt))or((tonumber(it.grade)or 1)>(tonumber(bestIt.grade)or 1))then
bestIt=it
end
end
end
return bestIt
end local owned=findOwned()if owned then
if isWepDamaged(owned)then
state._wearUrgent="Shattered"checkAndMendGear()snap=refreshForgeSnap()or snap
owned=findOwned()end
if owned and not isWepDamaged(owned)then
if not owned.equipped or lp:GetAttribute("WeaponKind")~=kind then
unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Equip",owned.uid))task.wait(0.2)if lp:GetAttribute("WeaponKind")~=kind then
pcall(function()R.ForgeRequest:InvokeServer("ResyncWeapon")end)task.wait(0.2)end
end
return lp:GetAttribute("WeaponKind")==kind
end
end local fcMod=ReplicatedStorage:FindFirstChild("Forging")and ReplicatedStorage.Forging:FindFirstChild("ForgeConfig")local okFC,FC=pcall(function()return fcMod and require(fcMod)end)
 local kDef=okFC and type(FC)=="table"and FC.KindById and FC.KindById[kind]if not kDef then return false end local needIngot,needWood,needHide=4,2,1
for _,req in ipairs(kDef.recipe or{})do
if req[1]=="ingot"then needIngot=tonumber(req[2])or needIngot
elseif req[1]=="SpiritWood"then needWood=tonumber(req[2])or needWood
elseif req[1]=="BeastHide"then needHide=tonumber(req[2])or needHide end
end local mats=snap.materials or{}if(tonumber(mats.BeastHide)or 0)<needHide then return false end local curIngot=tonumber(mats.BlackIronIngot)or 0
 local curOre=tonumber(mats.BlackIronOre)or 0 local curCoal=tonumber(mats.SpiritCoal)or 0 local needSmelt=math.max(0,needIngot-curIngot)if curOre<needSmelt*3 or curCoal<needSmelt then
state.statusText=string.format("Mining Black Iron for %s...",kind)runAutoMining(3,1,false,1)snap=refreshForgeSnap()or snap
mats=snap.materials or{}curIngot=tonumber(mats.BlackIronIngot)or 0
curOre=tonumber(mats.BlackIronOre)or 0
curCoal=tonumber(mats.SpiritCoal)or 0
needSmelt=math.max(0,needIngot-curIngot)if curOre<needSmelt*3 or curCoal<needSmelt then return false end
end
if(tonumber(mats.SpiritWood)or 0)<needWood then
if not gatherSpiritWood(needWood)then return false end
snap=refreshForgeSnap()or snap
mats=snap.materials or{}end
if not ensureSmithyState(true)then return false end
if needSmelt>0 then
travelTo(SMITHY_FURNACE_POS+Vector3.new(0,1.5,2.5))local fChk=refreshForgeSnap()if not(fChk and fChk.atFurnace==true)then local fp=findSmithyPrompt("Furnace")if fp then triggerPrompt(fp);task.wait(0.2)end
end
state.statusText=string.format("Smelting %dx BlackIronIngot for %s...",needSmelt,kind)local rOk,sT1,_,sT2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Smelt",1,needSmelt))if rOk then local fullSm=pickForgeSnap(sT1,sT2)if fullSm then state._forgeSnap=fullSm;snap=fullSm else snap=refreshForgeSnap()or snap end
end
end
travelTo(SMITHY_ANVIL_POS+Vector3.new(0,1.5,2.5))for _anv =1,2 do local aChk=refreshForgeSnap()if aChk and aChk.atAnvil==true then break end local ap=findSmithyPrompt("Anvil")if ap then triggerPrompt(ap);task.wait(0.35)end
end local runeId="Damage"if type(FC.runesFor)=="function"then local okR,allowed=pcall(FC.runesFor,kind)if okR and type(allowed)=="table"and #allowed>0 and not table.find(allowed,runeId)then
runeId=allowed[1]end
end
state.statusText=string.format("Forging Mortal %s for Meridian Points...",kind)local bOk,workRes,_,bSnap=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Begin",kind,1,runeId))if bOk then
if type(workRes)=="table"and workRes.mode=="Work"then
playForgeWorkSession(workRes)else local bFull=pickForgeSnap(workRes,bSnap)if bFull then state._forgeSnap=bFull end
end
snap=refreshForgeSnap()or state._forgeSnap
owned=findOwned()if owned then
unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Equip",owned.uid))task.wait(0.2)pcall(function()R.ForgeRequest:InvokeServer("ResyncWeapon")end)end
end
ensureSmithyState(false)state.lastForgeCheck=os.clock()getUpdate1Snapshot(true)return owned~=nil and lp:GetAttribute("WeaponKind")==kind
end
local function stepSoulProjection()if not state.autoSoulProj or not R.SoulRequest or lp:GetAttribute("SoulProjectionUnlocked")~=true then return false end
if lp:GetAttribute("SoulProjected")==true or lp:GetAttribute("IsFloatingMeditation")==true then return false end local training=isActivelyTraining()if not training then return false end local now=os.clock()if now-(state.lastSoulProjCheck or 0)<15 then return false end
state.lastSoulProjCheck=now local readyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0
if workspace:GetServerTimeNow()<readyAt then return false end local okP,pRes=unpackRemoteOk(safeInvoke(R.SoulRequest,5.5,"Project"))if not okP then return false end local wtP=os.clock()while os.clock()-wtP<2.0 and lp:GetAttribute("SoulProjected")~=true and state.running do
task.wait(0.05)end local _,_,sHrp=getChar()local anchorPos=sHrp and sHrp.Position local bodies=workspace:FindFirstChild("SoulBodies")if bodies then
for _,sb in ipairs(bodies:GetChildren())do
if tonumber(sb:GetAttribute("OwnerUserId"))==lp.UserId then local sp=sb:IsA("BasePart")and sb.Position or sb:GetPivot().Position
if sp then anchorPos=sp;break end
end
end
end
if anchorPos then local targetMobId=nil local bestD=220 local _,myH=getChar()local myHp=myH and myH.MaxHealth or 1e12 local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")if am then
for _,m in ipairs(am:GetChildren())do
if m:GetAttribute("RootedInWard")~=true and m:GetAttribute("MobInvulnerable")~=true then local rk=tostring(m:GetAttribute("MobRank")or "")local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if rk~="SuperBoss"and mh and mh.Health>0 and mh.MaxHealth<=myHp*0.35 and mp then local d=(mp-anchorPos).Magnitude
if d<bestD then
bestD=d
targetMobId=m:GetAttribute("MobId")end
end
end
end
end
if targetMobId then
state.statusText="Soul Projection: Harvesting near body..."local deadline=os.clock()+16
fightMobs({mob=targetMobId,inCave=isCavePos(anchorPos),targetPosition=anchorPos,text="Soul Hunting..."},function()local _,_,curH=getChar()if os.clock()>=deadline or not state.running or not state.autoSoulProj or lp:GetAttribute("SoulProjected")~=true then return true end
return curH~=nil and(curH.Position-anchorPos).Magnitude>210
end,nil)else
task.wait(1.0)end
travelTo(anchorPos,function()return lp:GetAttribute("SoulProjected")~=true or not state.running
end)local _,rHum=getChar()if rHum and lp:GetAttribute("SoulProjected")==true then local rt0=os.clock()while os.clock()-rt0<1.5 and lp:GetAttribute("SoulProjected")==true and state.running do
rHum:MoveTo(anchorPos)task.wait(0.1)end
end
if lp:GetAttribute("SoulProjected")==true and R.SoulRequest then
unpackRemoteOk(safeInvoke(R.SoulRequest,5.5,"Return"))task.wait(0.25)end
end
return true
end
local isFallenRiftOpenNow
local function hasUrgentUpdate1Work()if state.autoMendWeapon and state._wearUrgent~=nil then return true end
if state.autoBossTickets and os.clock()-(state.lastTicketCheck or 0)>=18 then return true end
if state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then return true end
if state.autoGhostMarket and workspace:GetAttribute("GhostMarketOpen")==true and os.clock()-(state.lastGhostMarketCheck or 0)>=90 then return true end
if state.autoWinterFortune and(tonumber(lp:GetAttribute("AuspiciousSnowEndsAt"))or 0)>workspace:GetServerTimeNow()then return true end local snwFn=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.isSoulNightWorkReady
if state.autoSoulCultivation and snwFn and snwFn()then return true end
return false
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.hasUrgentUpdate1Work=hasUrgentUpdate1Work
gEnv.gatherSpiritWood=gatherSpiritWood
gEnv.ensurePathWeaponReady=ensurePathWeaponReady
gEnv.equipBestGearSet=equipBestGearSet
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
local GHOST_MARKET_DEMONIC_ESSENTIALS={BloodMoonIncense=115,GraveRobbersCoin=110,KarmicDebtTalisman=102,BloodSeaScripture=98,HeavenSeveringIncense=88,FateStealingDice=82,StolenRootEssence=78,}
local GHOST_MARKET_HARD_BLOCKED={BloodBurningPill=true,BloodTemperingStone=true,ReplicaOfTheNight=true,InkReplicaOfTheNight=true,GhostMask=true,PorcelainGhostMask=true,BloodyLedger=true,WashYourName=true,}
local function runSoulEchoBossHunt()local w1E=workspace:FindFirstChild("World1")local amE=w1E and w1E:FindFirstChild("MobSpawns")and w1E.MobSpawns:FindFirstChild("ActiveMobs")local gF=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.fightMobs
if not(amE and gF)then return false end local readyIn=math.max(0,(tonumber(lp:GetAttribute("SoulReadyAt"))or 0)-workspace:GetServerTimeNow())
 local miniOk=os.clock()>=(state._soulMiniBossEchoAt or 0)local targets,hasMajor={},false local FALLBACK_ECHO_POS={AzureDragon=Vector3.new(1002,94,-60),SwordPatriarch=Vector3.new(1000,93,-124),SwordMasterBao=Vector3.new(1236,232,-232),GiftedSwordDisciple=Vector3.new(1001,79,107),BanditBossZheng=Vector3.new(14,115,-203),RogueSectLeader=Vector3.new(-214,103,-334),SpiritWolf=Vector3.new(-1006,66,275),}local function collectTargets(priMap)
for _,m in ipairs(amE:GetChildren())do local mid=tostring(m:GetAttribute("MobId")or "")local pri=priMap[mid]or 0
if pri>0 then local mh=m:FindFirstChildOfClass("Humanoid")local mp=(m:FindFirstChild("HumanoidRootPart")and m.HumanoidRootPart.Position)or FALLBACK_ECHO_POS[mid]if mh and mh.Health>0 and mp and mp.X<14000 and not isCavePos(mp)and m:GetAttribute("RootedInWard")~=true then
table.insert(targets,{mob=m,hum=mh,id=mid,pos=mp,pri=pri})if pri>=2 then hasMajor=true end
end
end
end
end local clkH=(getgenv and getgenv().__TocEnv and getgenv().__TocEnv.getSoulClockHour and getgenv().__TocEnv.getSoulClockHour())or 12 local hasQR=tostring(lp:GetAttribute("SoulTalents")or ""):find("QuickReturn",1,true)~=nil local miniWindowOk=(clkH<(hasQR and 16.0 or 13.8))collectTargets({AzureDragon=4,SwordPatriarch=3,SwordMasterBao=2})if miniOk and(hasMajor or(hasQR and miniWindowOk))then
collectTargets({GiftedSwordDisciple=1})end
if #targets==0 and hasQR and miniOk and miniWindowOk and readyIn<=40 then
collectTargets({BanditBossZheng=1,RogueSectLeader=1,SpiritWolf=1})end
if #targets==0 then return false end
table.sort(targets,function(a,b)return a.pri>b.pri end)
 local killed,miniDone,sweepEnd=0,false,os.clock()+105
state._pendingBossEchoQueue=state._pendingBossEchoQueue or{}local lastKillPos,swordKills=nil,0
for _,t in ipairs(targets)do
if not state.running or not state.autoQuest or not state.soulOnlyFocusMode or os.clock()>=sweepEnd then break end
if t.pri==1 and miniDone then continue end
if t.mob.Parent and t.hum.Health>0 then
state.statusText="Soul-Only Echo Sweep: "..t.id.."..."local bEnd=math.min(sweepEnd,os.clock()+32)pcall(gF,{mobs={t.id},inCave=false,targetPosition=t.pos,gearSet="Combat",text="Soul Echo Boss: "..t.id,},function()return not state.running or not state.autoQuest or not state.soulOnlyFocusMode
or not t.mob.Parent or t.hum.Health<=0 or os.clock()>=bEnd
end,nil)if not t.mob.Parent or t.hum.Health<=0 then
killed+=1 local lpK=(t.mob.Parent and t.mob:FindFirstChild("HumanoidRootPart")and t.mob.HumanoidRootPart.Position)or t.pos
lastKillPos=lpK
if t.pri>=2 or t.id=="GiftedSwordDisciple"then swordKills+=1 end
if t.pri==1 then
miniDone=true
state._soulMiniBossEchoAt=os.clock()+185
end
table.insert(state._pendingBossEchoQueue,{pos=lpK,id=t.id,exp=os.clock()+540,major=(t.pri>=2)})end
end
end
if killed>0 and lastKillPos then local anchorP=(swordKills>=1)and SECT_HALL_LAND or lastKillPos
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
local function runGhostMarketBuyer(allowWhenPaused)if(not allowWhenPaused and not state.autoGhostMarket)or not R.GhostMarketRequest or isInTrialOrBreakthrough()then return false end
if lp:GetAttribute("SoulProjected")==true or lp:GetAttribute("InFallenRift")==true then return false end
if not allowWhenPaused and workspace:GetAttribute("GhostMarketOpen")~=true then return false end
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
if not(ok and sOk and type(data)=="table")then local gDG0=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog local gSafe0=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSafeStr
if gDG0 then pcall(gDG0,"ECON","SHOP_STATE",{shop="GhostMarket",walked=walkedInit,bought=0,offers=0,ok=false,reason=gSafe0 and gSafe0(rMsg,48)or "get_state_fail"})end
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
E.FALLEN_RIFT_CENTER,E.FALLEN_RIFT_MOBS,E.ensurePathWeaponReady,E.gatherSpiritWood,E.getFallenRiftClockInfo,E.getForgeMatDeficits,E.getUnspentSoulTalentPoints,E.hasLiveFallenRiftBoss=FALLEN_RIFT_CENTER,FALLEN_RIFT_MOBS,ensurePathWeaponReady,gatherSpiritWood,getFallenRiftClockInfo,getForgeMatDeficits,getUnspentSoulTalentPoints,hasLiveFallenRiftBoss
E.hasUrgentUpdate1Work,E.isFallenRiftAllBossesDead,E.isFallenRiftOpenNow,E.isInFallenRiftNow,E.leaveFallenRiftNow,E.runForgeMatGatherCycle,E.runForgeUpgradeCycle,E.runGhostMarketBuyer=hasUrgentUpdate1Work,isFallenRiftAllBossesDead,isFallenRiftOpenNow,isInFallenRiftNow,leaveFallenRiftNow,runForgeMatGatherCycle,runForgeUpgradeCycle,runGhostMarketBuyer
E.runSoulEchoBossHunt,E.runWinterFortuneCycle,E.stepSoulProjection=runSoulEchoBossHunt,runWinterFortuneCycle,stepSoulProjection
