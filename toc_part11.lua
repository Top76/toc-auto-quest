local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local ALCHEMY_WILD_MEADOW_POS,BIS_CORE_SETS,BIS_GEAR_SETS,BIS_REFINE_SLOTS_COMBAT,BIS_SET_ORDER,BIS_SLOTS,R,RUNE_BY_PRESET_SLOT,SMITHY_ANVIL_POS,SMITHY_FURNACE_POS=E.ALCHEMY_WILD_MEADOW_POS,E.BIS_CORE_SETS,E.BIS_GEAR_SETS,E.BIS_REFINE_SLOTS_COMBAT,E.BIS_SET_ORDER,E.BIS_SLOTS,E.R,E.RUNE_BY_PRESET_SLOT,E.SMITHY_ANVIL_POS,E.SMITHY_FURNACE_POS
local UPDATE2_CODES,VILLAGE_CAULDRON_POS,buildNavExcludes,buildProtectedGearSet,checkAndMendGear,ensureBestPickaxe,ensureCaveState,ensureFlight,ensureSmithyState,equipBestGearSet=E.UPDATE2_CODES,E.VILLAGE_CAULDRON_POS,E.buildNavExcludes,E.buildProtectedGearSet,E.checkAndMendGear,E.ensureBestPickaxe,E.ensureCaveState,E.ensureFlight,E.ensureSmithyState,E.equipBestGearSet
local fightMobs,findSmithyPrompt,getChar,getForgeGradeMap,getMobPos,getQualityRank,getUpdate1Snapshot,hasSatisfiedBiSSlot,isActivelyTraining,isCavePos=E.fightMobs,E.findSmithyPrompt,E.getChar,E.getForgeGradeMap,E.getMobPos,E.getQualityRank,E.getUpdate1Snapshot,E.hasSatisfiedBiSSlot,E.isActivelyTraining,E.isCavePos
local isFlyingNow,isInCaveNow,isInSmithyNow,isInTrialOrBreakthrough,isItemRelevantForSet,isSectBaseServer,isSetAlreadyAtCap,lp,pickClearApproachPos,pickForgeSnap=E.isFlyingNow,E.isInCaveNow,E.isInSmithyNow,E.isInTrialOrBreakthrough,E.isItemRelevantForSet,E.isSectBaseServer,E.isSetAlreadyAtCap,E.lp,E.pickClearApproachPos,E.pickForgeSnap
local playForgeWorkSession,refreshForgeSnap,rescueIfUnderground,runAutoMining,safeInvoke,safeRequestStreamAround,salvageRedundantGear,scoreItemForSet,state,touchLoopBeat=E.playForgeWorkSession,E.refreshForgeSnap,E.rescueIfUnderground,E.runAutoMining,E.safeInvoke,E.safeRequestStreamAround,E.salvageRedundantGear,E.scoreItemForSet,E.state,E.touchLoopBeat
local travelTo,triggerPrompt,unpackRemoteOk=E.travelTo,E.triggerPrompt,E.unpackRemoteOk
local function refineBiSItem(it,hasJadePick,gradeMap,mats,targetCap,minJadeForBless)if type(it)~="table"or not it.uid or not R.ForgeRequest then return false end local g=gradeMap[it.grade]or tonumber(it.grade)or 0
 local q=getQualityRank(it.quality)local curRef=tonumber(it.refine)or 0 local isChaosFlawless=(g>=6 and q>=5)local targetRef=tonumber(targetCap)or(isChaosFlawless and 10 or((tonumber(mats.TemperingStone)or 0)>=20 and 6 or 3))if state.autoJadeRefine~=true then targetRef=math.min(targetRef,6)end local jadeFloor=tonumber(minJadeForBless)or 12
if curRef>=targetRef then return false end local didRefine=false
 local fcModR=ReplicatedStorage:FindFirstChild("Forging")and ReplicatedStorage.Forging:FindFirstChild("ForgeConfig")local okFCR,FCR=pcall(function()return fcModR and require(fcModR)end)
 local gradeDefR=(okFCR and type(FCR)=="table"and FCR.Grades)and FCR.Grades[g]or nil
for _ =1,10 do
if not state.running or curRef>=targetRef then break end local jade=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value)or 0 local refStones=tonumber(mats.RefinedTemperingStone)or 0 local tempStones=tonumber(mats.TemperingStone)or 0 local needIng,needSt=1,(curRef>=6 and 3 or(curRef>=3 and 2 or 1))if okFCR and type(FCR)=="table"and type(FCR.refineCost)=="function"then
 local okC,cIng,cSt=pcall(FCR.refineCost,curRef,g)if okC and tonumber(cSt)then needIng=tonumber(cIng)or needIng;needSt=tonumber(cSt)end
end
if tempStones<needSt then break end
if gradeDefR and gradeDefR.ingot and(tonumber(mats[gradeDefR.ingot])or 0)<needIng then break end local blessOn=false local stoneArg=nil
if curRef>=3 and curRef<7 and refStones>0 then
stoneArg="Refined"end
if curRef>=6 then
if state.autoJadeRefine~=true or not isChaosFlawless or not hasJadePick or jade<jadeFloor then
break
end
blessOn=true
end local refBefore=curRef local jadeBefore=jade local okR,r1,_,r2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Refine",it.uid,blessOn,stoneArg))local gDF=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if not okR then local gSafe=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSafeStr local errReason=gSafe and gSafe(r1,48)or((type(r1)=="table"and(r1.message or r1.reason or r1.error or r1.outcome or r1.result))or(type(r1)=="string"and r1)or "failed")if type(errReason)~="string"then errReason="failed"end
if gDF then pcall(gDF,"FORGE","FORGE_REFINE",{item=tostring(it.name or it.kind or it.uid),before=refBefore,after=curRef,bless=blessOn,jadeUsed=0,ok=false,status=string.format("%s +%d (%s)",tostring(it.kind or it.slot),refBefore,errReason:sub(1,28))})end
task.wait(0.35)break
end
didRefine=true local newSnap=pickForgeSnap(r1,r2)or refreshForgeSnap()if newSnap then
mats=newSnap.materials or mats local foundNew=nil
for _,cand in ipairs(newSnap.items or{})do
if type(cand)=="table"and cand.uid==it.uid then foundNew=cand;break end
end local nextRef=(foundNew and tonumber(foundNew.refine))or curRef local jadeAfter=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value)or jadeBefore local jUsed=math.max(0,jadeBefore-jadeAfter)if gDF then
pcall(gDF,"FORGE","FORGE_REFINE",{item=tostring(it.name or it.kind or it.uid):sub(1,42),before=refBefore,after=nextRef,bless=blessOn,jadeUsed=jUsed,ok=nextRef>refBefore,status=string.format("%s +%d->+%d%s",tostring(it.kind or it.slot),refBefore,nextRef,jUsed>0 and(" (-"..jUsed.." Jade)")or ""),})end
if not foundNew or foundNew.broken then break end
curRef=nextRef
else
break
end
task.wait(0.35)end
if didRefine then
pcall(function()R.ForgeRequest:InvokeServer("RefineEnd")end)end
return didRefine
end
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
end local refPlanPre=buildSmartRefinePlan(snap,mats)local hasOtherSmithyWork=canSmelt or(#wantedCrafts>0)or needsSalvage local tempStonePre=tonumber(mats.TemperingStone)or 0 local hasRefineCand=(#refPlanPre>0)and(allowWhenPaused or hasOtherSmithyWork or tempStonePre>=20)if not hasOtherSmithyWork and not hasRefineCand then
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
for _,sb in ipairs(bodies:GetChildren())do local ow=tonumber(sb:GetAttribute("SoulOwner")or sb:GetAttribute("OwnerUserId"))if ow==lp.UserId or sb.Name==(lp.Name.."'s body")then local sp=sb:IsA("BasePart")and sb.Position or sb:GetPivot().Position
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
local function redeemKnownCodes(force)if not R.RedeemCode then return 0 end
if not force and not state.autoRedeemCodes then return 0 end
state._codesRedeemed=type(state._codesRedeemed)=="table"and state._codesRedeemed or{}local redeemed=0
for _,code in ipairs(UPDATE2_CODES)do
if force or not state._codesRedeemed[code]then local okCall,okSrv,msg=safeInvoke(R.RedeemCode,5.5,code)state._codesRedeemed[code]=true local isOk=okCall and(okSrv==true)if isOk then redeemed+=1 end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SYS","CODE_REDEEM",{code=code,ok=isOk,msg=tostring(msg or okSrv or ""):sub(1,80),})end
task.wait(0.35)end
end
return redeemed
end
local function getAlchemyConfig()if state._alchemyCfg==nil then local alchF=ReplicatedStorage:FindFirstChild("Alchemy")local mod=alchF and alchF:FindFirstChild("AlchemyConfig")local okC,cfg=pcall(function()return mod and require(mod)end)state._alchemyCfg=(okC and type(cfg)=="table"and type(cfg.Recipes)=="table")and cfg or false
end
return state._alchemyCfg~=false and state._alchemyCfg or nil
end
local function invokeAlchemy(action,...)if not R.AlchemyRequest then return false,"No AlchemyRequest",nil end local okCall,r1,r2,r3=safeInvoke(R.AlchemyRequest,6.0,action,...)if not okCall then
return false,tostring(r1 or "InvokeFailed"),nil
end
return r1==true,r2,r3
end
local function getAlchemyStateCached(forceFetch,ttl)local now=os.clock()if not forceFetch and type(state._alchemySnap)=="table"and(now-(state._alchemySnapAt or 0)<(ttl or 20))then
return state._alchemySnap
end local ok,_,data=invokeAlchemy("State")if ok and type(data)=="table"then
state._alchemySnap=data
state._alchemySnapAt=now
return data
end
return state._alchemySnap
end
local function findNearestAlchemyHerb(maxDist)local alchLoc=workspace:FindFirstChild("AlchemyLocal")if not alchLoc then return nil end local _,_,hrp=getChar()if not hrp then return nil end local curPos=hrp.Position
 local best,bestD=nil,maxDist or 220
for _,mdl in ipairs(alchLoc:GetChildren())do local id=string.match(mdl.Name,"^Herb_(.+)$")if id then local pp=mdl:FindFirstChild("GatherPrompt",true)if pp and pp:IsA("ProximityPrompt")and pp.Enabled~=false then local pPos
if pp.Parent and pp.Parent:IsA("BasePart")then
pPos=pp.Parent.Position
elseif mdl:IsA("Model")then local okP,cf=pcall(function()return mdl:GetPivot()end)if okP and typeof(cf)=="CFrame"then pPos=cf.Position end
end
if pPos then local d=(pPos-curPos).Magnitude
if d<=bestD then
bestD=d
best={id=id,model=mdl,prompt=pp,pos=pPos,hold=tonumber(pp.HoldDuration)or 2.5,dist=d,name=tostring(pp.ObjectText or "Wild Herb"),}end
end
end
end
end
return best
end
local function gatherNearbyAlchemyHerbs(inSectBase,forceGather)if not R.AlchemyRequest then return false end
if not forceGather and(not state.autoAlchemy or not state.autoAlchemyGather)then return false end
if not inSectBase and(isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true)then return false end local now=os.clock()if not forceGather and not inSectBase and now-(state.lastAlchemyGatherCheck or 0)<12 then
return false
end local maxRadius=inSectBase and 2500 or(forceGather and 360 or 200)local firstNode=findNearestAlchemyHerb(maxRadius)if not firstNode then
state.lastAlchemyGatherCheck=now
return false
end local st=getAlchemyStateCached(false,30)local ac=getAlchemyConfig()local dailyG=tonumber(st and st.daily and st.daily.gathers)or 0 local softCap=tonumber(ac and ac.Tuning and ac.Tuning.Gather and ac.Tuning.Gather.SoftCap)or 150 local hardCap=tonumber(ac and ac.Tuning and ac.Tuning.Gather and ac.Tuning.Gather.HardCap)or 300 local capLimit=(inSectBase or forceGather)and hardCap or softCap
if dailyG>=capLimit then
state.lastAlchemyGatherCheck=now
return false
end local gathered=0 local maxPerPass=inSectBase and 6 or 3
for _ =1,maxPerPass do
if not state.running or not state.autoQuest then break end
if not inSectBase and lp:GetAttribute("InFallenRift")==true then break end local node=findNearestAlchemyHerb(maxRadius)if not node then break end local prevStatus=state.statusText
state.statusText=string.format("Alchemy: Gathering %s (%.0fm)...",node.name,node.dist)local gT0=os.clock()local arrived=travelTo(node.pos,function()return not state.running or not state.autoQuest
or not node.model or not node.model.Parent
or(not inSectBase and lp:GetAttribute("InFallenRift")==true)end)if arrived and node.model and node.model.Parent then
if isFlyingNow()then pcall(ensureFlight,false)end local _,_,hrpG=getChar()if hrpG and(hrpG.Position-node.pos).Magnitude<=14.5 then local holdSec=math.clamp(node.hold,0.5,4.0)invokeAlchemy("GatherStart",node.id)local w0=os.clock()while state.running and state.autoQuest and os.clock()-w0<holdSec+0.18 do
touchLoopBeat()task.wait(0.08)end local okG,gMsg,gRes=invokeAlchemy("Gather",node.id)if okG then
gathered+=1
state._alchemySnapAt=0
end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT","ALCHEMY_GATHER",{herb=node.name,ok=okG,sec=math.floor((os.clock()-gT0)*100)/100,seed=type(gRes)=="table"and gRes.seed==true or false,msg=(not okG)and tostring(gMsg or ""):sub(1,60)or nil,})end
end
end
state.statusText=prevStatus
task.wait(0.15)end
state.lastAlchemyGatherCheck=os.clock()return gathered>0
end
local function solveAlchemyFirePresses(ac,seed,grade,widen,seconds)local Fire=ac and ac.Tuning and ac.Tuning.Fire
if not ac or not Fire or type(ac.fireNew)~="function"or type(ac.fireStep)~="function"then
return{},0
end local stepDt=tonumber(Fire.Step)or(1/60)local totalSteps=math.floor((tonumber(seconds)or tonumber(Fire.Seconds)or 6)/stepDt+0.5)local sim=ac.fireNew(seed,grade,widen)local presses={}local held=false local lastToggle=-10 local half=tonumber(sim.half)or 0.11 local eps=math.min(0.012,half*0.14)for i =1,totalSteps do local tAhead=math.min(totalSteps,i+2)*stepDt local target=ac.fireBand(seed,tAhead)
 local curErr=math.abs((sim.heat or 0.3)-ac.fireBand(seed,i*stepDt))local canToggle=(i-lastToggle>=3)or(curErr>half*0.45)if canToggle then
if not held and sim.heat<target-eps then
held=true
lastToggle=i
table.insert(presses,i)elseif held and sim.heat>target+eps then
held=false
lastToggle=i
table.insert(presses,i)end
end
ac.fireStep(sim,held)end local score=type(ac.fireScore)=="function"and ac.fireScore(sim)or 0
return presses,score
end
local function playAlchemyRefineSession(ac,sess,stopCond)if type(sess)~="table"or not sess.session then
return false,nil,"No session"end local rec=ac.RecipeById and ac.RecipeById[sess.recipe]
 local rawGrade=(rec and rec.grade)or 1 local effGrade=(rec and rec.trial)and math.min(rawGrade+1,#(ac.Grades or{}))or rawGrade local winClose,winPerf=ac.window(effGrade)local closeTime=tonumber(sess.close)or tonumber(winClose)or 0.95 local perfHalf=tonumber(sess.perfect)or tonumber(winPerf)or 0.05 local between=tonumber(sess.between)or(ac.Tuning and ac.Tuning.Refine and ac.Tuning.Refine.Between)or 0.55 local sessionId=sess.session
 local curIndex=tonumber(sess.index)or 1 local pendingFire=type(sess.fire)=="table"and sess.fire or nil local widen=tonumber(sess.widen)or 1 local function highPrecWait(waitSec)local target=os.clock()+waitSec
while os.clock()<target do
if not state.running or(stopCond and stopCond())then return false end local rem=target-os.clock()if rem>0.05 then
touchLoopBeat()task.wait(math.min(rem-0.025,0.2))else
task.wait()end
end
return true
end local result=nil local okSession=false local errMsg=nil local tStart=os.clock()for _ =1,32 do
if not state.running or(stopCond and stopCond())or(os.clock()-tStart>55)then
errMsg="Aborted"break
end
if pendingFire then local fSec=tonumber(pendingFire.seconds)or(ac.Tuning and ac.Tuning.Fire and ac.Tuning.Fire.Seconds)or 6 local presses,simScore=solveAlchemyFirePresses(ac,pendingFire.seed or 0,effGrade,widen,fSec)state.statusText=string.format("Alchemy: Controlling Fire (%s | %.0f%%)...",tostring(sess.recipe),simScore*100)if not highPrecWait(fSec+0.16)then
errMsg="FireAborted"break
end local okF,fMsg,fData=invokeAlchemy("Fire",sessionId,presses)if not okF or type(fData)~="table"then
errMsg=tostring(fMsg or "FireFail")break
end
pendingFire=nil
if fData.index then curIndex=tonumber(fData.index)or curIndex end
if fData.between then between=tonumber(fData.between)or between end
if fData.done then
result=fData.result or fData
okSession=true
break
end
else local jitter=(math.random()*2-1)*math.min(0.006,perfHalf*0.15)local sendTime=math.max(0.05,closeTime+jitter)state.statusText=string.format("Alchemy: Refining %s (Pulse %d)...",tostring(sess.recipe),curIndex)if not highPrecWait(between+sendTime)then
errMsg="PulseAborted"break
end local okP,pMsg,pData=invokeAlchemy("Pulse",sessionId,curIndex,sendTime)if not okP or type(pData)~="table"then
errMsg=tostring(pMsg or "PulseFail")break
end
if pData.index then curIndex=tonumber(pData.index)or(curIndex+1)end
if pData.between then between=tonumber(pData.between)or between end
if pData.done then
result=pData.result or pData
okSession=true
break
end
if type(pData.fire)=="table"then
pendingFire=pData.fire
end
end
end
if not okSession then
pcall(invokeAlchemy,"Abandon")end
state._alchemySnapAt=0
return okSession,result,errMsg
end
local function canAffordAlchemyRecipe(st,rec)if type(st)~="table"or type(rec)~="table"or rec.shelf then return false end local herbs=type(st.herbs)=="table"and st.herbs or{}if type(rec.cost)=="table"then
for hId,need in pairs(rec.cost)do
if(tonumber(herbs[hId])or 0)<(tonumber(need)or 0)then
return false
end
end
end
if not rec.trial then local fuel=tonumber(st.fuel and st.fuel[rec.grade])or 0
if(tonumber(st.stones)or 0)<fuel then
return false
end
end
if type(rec.infuse)=="table"and rec.infuse.pill then local owned=type(st.owned)=="table"and st.owned or{}if(tonumber(owned[rec.infuse.pill])or 0)<1 then
return false
end
end
return true
end
local function countCraftableRecipes(st,rec)if not canAffordAlchemyRecipe(st,rec)then return 0 end local herbs=type(st.herbs)=="table"and st.herbs or{}
 local maxN=99
if type(rec.cost)=="table"then
for hId,need in pairs(rec.cost)do local n=tonumber(need)or 0
if n>0 then
maxN=math.min(maxN,math.floor((tonumber(herbs[hId])or 0)/n))end
end
end
if not rec.trial then local fuel=tonumber(st.fuel and st.fuel[rec.grade])or 0
if fuel>0 then
maxN=math.min(maxN,math.floor((tonumber(st.stones)or 0)/fuel))end
end
return math.max(0,maxN)end
local function pickAlchemyRecipe(ac,st)if not ac or type(st)~="table"or type(st.alchemy)~="table"then return nil,false,0 end local lv=math.max(1,tonumber(st.alchemy.level)or 1)if st.alchemy.ready==true then
 local bRec=ac.RecipeById and ac.RecipeById["B"..lv]if bRec and canAffordAlchemyRecipe(st,bRec)then
return bRec.id,true,1
end
end local prefPhys=(state.endgameStatMode=="Physique")local laneOrder=prefPhys and{"P","Q","D"}or{"Q","P","D"}local minGrade=math.max(1,lv-2)for g =lv,minGrade,-1 do
if st.open and st.open[g]==true then
for _,pfx in ipairs(laneOrder)do local rec=ac.RecipeById and ac.RecipeById[pfx..g]if rec and canAffordAlchemyRecipe(st,rec)then
return rec.id,false,countCraftableRecipes(st,rec)end
end
end
end
if lv<=6 then
for _,infId in ipairs({"IFortune","IMystic","ILightning","IFire","IJade","IIce"})do local rec=ac.RecipeById and ac.RecipeById[infId]if rec and(rec.grade or 1)<=lv and canAffordAlchemyRecipe(st,rec)then
return rec.id,false,countCraftableRecipes(st,rec)end
end
end
return nil,false,0
end
local function findAlchemyCauldronPos()local okCS,cs=pcall(function()return game:GetService("CollectionService")end)
 local _,_,hrp=getChar()local curPos=hrp and hrp.Position or nil
if okCS and cs then local bestPos,bestD=nil,math.huge
for _,inst in ipairs(cs:GetTagged("AlchemyStation"))do
if inst:IsDescendantOf(workspace)then local p=inst:IsA("BasePart")and inst.Position
or(inst:IsA("Model")and inst:GetPivot().Position)if p then local d=curPos and(p-curPos).Magnitude or 0
if d<bestD then bestD=d;bestPos=p end
end
end
end
if bestPos then return bestPos end
end local cst=workspace:FindFirstChild("CauldronStation")if cst then local root=cst:FindFirstChild("Root")if root and root:IsA("BasePart")then return root.Position end local okP,cf=pcall(function()return cst:GetPivot()end)if okP and typeof(cf)=="CFrame"then return cf.Position end
end
if not isSectBaseServer()then
return VILLAGE_CAULDRON_POS
end
return nil
end
local function hasReadyAlchemyCauldronWork(forceCheck)if not R.AlchemyRequest or not state.autoAlchemy or not state.autoAlchemyRefine then return false end local st=getAlchemyStateCached(forceCheck==true,25)
 local ac=getAlchemyConfig()if not st or not ac then return false end local fn=st.furnaceNext
if type(fn)=="table"and(tonumber(st.stones)or 0)>=(tonumber(fn.stones)or math.huge)and(tonumber(st.herbs and st.herbs.LotusSeed)or 0)>=(tonumber(fn.seeds)or math.huge)then
return true
end local recId,isTrial,cnt=pickAlchemyRecipe(ac,st)if not recId then return false end
if isTrial or forceCheck or state.alchemyOnlyMode then return true end local _,_,hrp=getChar()
 local cPos=findAlchemyCauldronPos()if hrp and cPos and(hrp.Position-cPos).Magnitude<=220 then
return cnt>=1
end
return cnt>=2
end
local function runAlchemyCauldronCycle(forceVisit)if not R.AlchemyRequest then return false end
if not forceVisit and(not state.autoAlchemy or not state.autoAlchemyRefine)then return false end
if not isSectBaseServer()and(isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true)then return false end
if not forceVisit and os.clock()-(state.lastAlchemyCheck or 0)<35 then return false end local ac=getAlchemyConfig()
 local st=getAlchemyStateCached(true,0)if not ac or type(st)~="table"then
state.lastAlchemyCheck=os.clock()return false
end local fn=st.furnaceNext local canUpgradeFurnace=type(fn)=="table"and(tonumber(st.stones)or 0)>=(tonumber(fn.stones)or math.huge)and(tonumber(st.herbs and st.herbs.LotusSeed)or 0)>=(tonumber(fn.seeds)or math.huge)local firstRec,isFirstTrial,firstCnt=pickAlchemyRecipe(ac,st)local wantShelf=(state.autoAlchemyShelf==true)and((tonumber(st.alchemy and st.alchemy.level)or 1)>=10)local wantJadeShop=(state.autoAlchemyJadeShop==true)
if not forceVisit and not canUpgradeFurnace and not firstRec and not wantShelf and not wantJadeShop then
state.lastAlchemyCheck=os.clock()return false
end
if not forceVisit and not canUpgradeFurnace and not isFirstTrial and not state.alchemyOnlyMode and firstCnt<2 then local _,_,hrp0=getChar()local cPos0=findAlchemyCauldronPos()if not(hrp0 and cPos0 and(hrp0.Position-cPos0).Magnitude<=220)then
state.lastAlchemyCheck=os.clock()return false
end
end local cPos=findAlchemyCauldronPos()if not cPos then
state.lastAlchemyCheck=os.clock()return false
end local prevStatus=state.statusText local _,_,hrp=getChar()if not hrp or(hrp.Position-cPos).Magnitude>16 then
state.statusText="Alchemy: Traveling to Cauldron..."if not isSectBaseServer()then
if isInSmithyNow()then pcall(ensureSmithyState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end
end local wallEx,groundEx=buildNavExcludes()local standPos=pickClearApproachPos(cPos,5.5,wallEx,groundEx,Vector3.new(0,0,1))if not travelTo(standPos,function()return not state.running or not state.autoQuest
or(not isSectBaseServer()and lp:GetAttribute("InFallenRift")==true)end)then
state.statusText=prevStatus
state.lastAlchemyCheck=os.clock()return false
end
if isFlyingNow()then pcall(ensureFlight,false)end
end
st=getAlchemyStateCached(true,0)if not st then
state.statusText=prevStatus
state.lastAlchemyCheck=os.clock()return false
end
if type(st.refining)=="table"and st.refining.session then
playAlchemyRefineSession(ac,st.refining,function()return not state.autoQuest end)st=getAlchemyStateCached(true,0)or st
end local didWork=false
if type(st.furnaceNext)=="table"and(tonumber(st.stones)or 0)>=(tonumber(st.furnaceNext.stones)or math.huge)and(tonumber(st.herbs and st.herbs.LotusSeed)or 0)>=(tonumber(st.furnaceNext.seeds)or math.huge)then local okU,uMsg=invokeAlchemy("Upgrade")if okU then
didWork=true
st=getAlchemyStateCached(true,0)or st
end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT","ALCHEMY_FURNACE",{ok=okU,tier=st.furnace,msg=(not okU)and tostring(uMsg or ""):sub(1,50)or nil})end
end local maxCrafts=(isSectBaseServer()or forceVisit)and 10 or 5
for _ =1,maxCrafts do
if not state.running or not state.autoQuest then break end
if not isSectBaseServer()and lp:GetAttribute("InFallenRift")==true then break end local recId,isTrial=pickAlchemyRecipe(ac,st)if not recId then break end local rT0=os.clock()local okB,bMsg,sess=invokeAlchemy("Begin",recId)if not okB or type(sess)~="table"then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT","ALCHEMY_REFINE",{recipe=recId,trial=isTrial,ok=false,msg=tostring(bMsg or ""):sub(1,60)})end
break
end local okPlay,res,pErr=playAlchemyRefineSession(ac,sess,function()return not state.autoQuest or(not isSectBaseServer()and lp:GetAttribute("InFallenRift")==true)end)if okPlay then didWork=true end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT",isTrial and "ALCHEMY_TRIAL"or "ALCHEMY_REFINE",{recipe=recId,ok=okPlay,purity=type(res)=="table"and res.purity or nil,quality=type(res)=="table"and res.quality or nil,won=type(res)=="table"and type(res.trial)=="table"and res.trial.won or nil,sec=math.floor((os.clock()-rT0)*100)/100,err=pErr,})end
task.wait(0.25)st=getAlchemyStateCached(true,0)if not st then break end
end
if state.autoAlchemyJadeShop==true and st.starter~=true then local starterJade=tonumber(ac.Shop and ac.Shop.Starter and ac.Shop.Starter.jade)or 75
if(tonumber(st.jade)or 0)>=starterJade then local okSt=invokeAlchemy("BuyStarter")if okSt then
didWork=true
st=getAlchemyStateCached(true,0)or st
end
end
end
if state.autoAlchemyShelf==true then local lv=tonumber(st.alchemy and st.alchemy.level)or 1
if lv>=10 and type(ac.Shelf)=="table"then local topG=math.min(14,lv)local sh=ac.Shelf[topG]if sh and(tonumber(st.jade)or 0)>=(tonumber(sh.jade)or math.huge)then local hasShelf=false
for _,p in ipairs(st.pills or{})do
if type(p)=="table"and(p.recipe==("S"..topG)or tostring(p.key or ""):find("S"..topG,1,true))then
hasShelf=true;break
end
end
if not hasShelf then local okSh=invokeAlchemy("BuyPill",topG)if okSh then
didWork=true
st=getAlchemyStateCached(true,0)or st
end
end
end
end
end
state.statusText=prevStatus
state.lastAlchemyCheck=os.clock()return didWork
end
local function pickBestPlantableSeed(ac,st)if not ac or type(st)~="table"or type(st.seeds)~="table"then return nil end local bestId,bestGrade=nil,-1
for seedId,cnt in pairs(st.seeds)do
if(tonumber(cnt)or 0)>0 then local h=ac.HerbById and ac.HerbById[seedId]local g=(h and tonumber(h.grade))or 1
if g>bestGrade then
bestGrade=g
bestId=seedId
end
end
end
return bestId
end
local function runAlchemyGardenCycle(forceRun)if not R.AlchemyRequest then return false end
if not forceRun and(not state.autoAlchemy or not state.autoAlchemyGarden)then return false end
if not forceRun and os.clock()-(state.lastAlchemyGardenCheck or 0)<25 then return false end local ac=getAlchemyConfig()
 local st=getAlchemyStateCached(true,0)local g=type(st)=="table"and st.garden or nil
if not ac or type(g)~="table"or g.atBase~=true then
state.lastAlchemyGardenCheck=os.clock()return false
end local gCfg=ac.Tuning and ac.Tuning.Garden or{}local raised,harvested,planted,watered,dewed=0,0,0,0,0
if state.autoAlchemyGardenMerit==true then local levels=gCfg.Levels or{}for _ =1,5 do local curLv=tonumber(g.level)or 0 local nextLv=levels[curLv+1]if not nextLv or(tonumber(g.merit)or 0)<(tonumber(nextLv.merit)or math.huge)then break end local okR=invokeAlchemy("Raise",curLv+1)if not okR then break end
raised+=1
task.wait(0.25)st=getAlchemyStateCached(true,0)g=st and st.garden or g
end local extras=gCfg.Extras or{}for _,exId in ipairs({"Scarecrow","Well"})do local ex=extras[exId]local ownedEx=type(g.extras)=="table"and g.extras[exId]==true
if ex and not ownedEx and(tonumber(g.level)or 0)>=(tonumber(ex.level)or 1)and(tonumber(g.merit)or 0)>=(tonumber(ex.merit)or math.huge)then local okE=invokeAlchemy("BuyExtra",exId)if okE then
raised+=1
task.wait(0.25)st=getAlchemyStateCached(true,0)g=st and st.garden or g
end
end
end
end local unlocked=tonumber(g.unlocked)or 0 local plots=type(g.plots)=="table"and g.plots or{}local hasWell=type(g.extras)=="table"and g.extras.Well==true local nowSrv=workspace:GetServerTimeNow()local growingList={}for idx =1,unlocked do local p=plots[idx]or plots[tostring(idx)]local hasCrop=type(p)=="table"and(p.herb~=nil or p.seed~=nil or p.id~=nil)if hasCrop then local rem=tonumber(p.left)or tonumber(p.remaining)local isReady=(p.ready==true)
or(rem~=nil and rem<=0)or(tonumber(p.readyAt)~=nil and tonumber(p.readyAt)<=nowSrv)if isReady then local okH=invokeAlchemy("Harvest",idx)if okH then
harvested+=1
hasCrop=false
task.wait(0.2)st=getAlchemyStateCached(true,0)or st
g=st.garden or g
end
end
end
if not hasCrop then local seedId=pickBestPlantableSeed(ac,st)if seedId then local okPl=invokeAlchemy("Plant",idx,seedId)if okPl then
planted+=1
hasCrop=true
if type(st.seeds)=="table"then
st.seeds[seedId]=math.max(0,(tonumber(st.seeds[seedId])or 1)-1)end
task.wait(0.2)if not hasWell then local okW=invokeAlchemy("Water",idx)if okW then watered+=1;task.wait(0.15)end
end local h=ac.HerbById and ac.HerbById[seedId]table.insert(growingList,{idx=idx,grade=(h and h.grade)or 1})end
end
else
if not hasWell and p.watered~=true then local okW=invokeAlchemy("Water",idx)if okW then watered+=1;task.wait(0.15)end
end local hId=p.herb or p.seed or p.id local h=hId and ac.HerbById and ac.HerbById[hId]table.insert(growingList,{idx=idx,grade=(h and h.grade)or 1})end
end local dewLeft=tonumber(g.dewLeft)or 0
if dewLeft>0 and #growingList>0 then
table.sort(growingList,function(a,b)return a.grade>b.grade end)for _,gPlot in ipairs(growingList)do
if dewLeft<=0 then break end local okDew=invokeAlchemy("Dew",gPlot.idx)if okDew then
dewed+=1
dewLeft-=1
task.wait(0.2)end
end
end
state._alchemySnapAt=0
state.lastAlchemyGardenCheck=os.clock()if raised+harvested+planted+watered+dewed>0 then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT","ALCHEMY_GARDEN",{raised=raised,harvested=harvested,planted=planted,watered=watered,dewed=dewed,})end
return true
end
return false
end
local function pickBestAlchemyPillForStat(statType,minMult)if not R.AlchemyRequest or not state.autoAlchemyUsePills then return nil end local ac=getAlchemyConfig()
 local st=getAlchemyStateCached(false,25)if not ac or type(st)~="table"or type(st.pills)~="table"then return nil end local best,bestMult=nil,tonumber(minMult)or 0
for _,p in ipairs(st.pills)do
if type(p)=="table"and type(p.key)=="string"then local cnt=tonumber(p.count)or tonumber(p.n)or 1
if cnt>0 then local rId,qual,traits=p.recipe,tonumber(p.quality),p.traits
if(not rId or not qual)and type(ac.parseKey)=="function"then local okK,pr,pq,pt=pcall(ac.parseKey,p.key)if okK and pr then
rId=rId or pr
qual=qual or tonumber(pq)traits=traits or pt
end
end
if rId and type(ac.effect)=="function"then local okE,eff=pcall(ac.effect,rId,qual or 4,traits or "")if okE and type(eff)=="table"then local lane=tostring(eff.lane or "")local matches=(statType==nil)or(lane=="Both")or(lane==statType)local m=tonumber(eff.mult)or 0
if matches and m>bestMult then
bestMult=m
best={key=p.key,recipe=rId,mult=m,seconds=tonumber(eff.seconds)or 600,lane=lane}end
end
end
end
end
end
return best
end
local function runSectBaseSoloStep()state.questText="Sect Base Solo Mode (Update 2)"state.objText="Spirit Field + Herb Isle + Sect Cauldron"pcall(redeemKnownCodes,false)pcall(runAlchemyGardenCycle,false)if gatherNearbyAlchemyHerbs(true,false)then
task.wait(0.25)return
end
if runAlchemyCauldronCycle(false)then
task.wait(0.25)return
end local st=getAlchemyStateCached(false,25)local lv=tonumber(st and st.alchemy and st.alchemy.level)or 1 local gPlots=tonumber(st and st.garden and st.garden.unlocked)or 0 local gLv=tonumber(st and st.garden and st.garden.level)or 0
state.statusText=string.format("Sect Base Solo: Alch Lv.%d/14 | Garden Lv.%d (%d plots) | Waiting Herb Isle...",lv,gLv,gPlots)task.wait(1.5)end
local function runAlchemyFocusStep()state.questText="Alchemy Focus Mode (Rank 1->14)"state.objText="Wild Meadow Herbs -> VillageCauldron Perfect Refine"pcall(rescueIfUnderground,nil)local gE=getgenv and getgenv().__TocEnv
if lp:GetAttribute("SoulProjected")==true and gE and gE.returnSoulToBody then
pcall(gE.returnSoulToBody,nil)end
if lp:GetAttribute("InFallenRift")==true and gE and gE.leaveFallenRiftNow then
pcall(gE.leaveFallenRiftNow,false)task.wait(0.4)return
end
if isInSmithyNow()then pcall(ensureSmithyState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end local st0=getAlchemyStateCached(false,20)local ac=getAlchemyConfig()local dailyG=tonumber(st0 and st0.daily and st0.daily.gathers)or 0 local hardCap=tonumber(ac and ac.Tuning and ac.Tuning.Gather and ac.Tuning.Gather.HardCap)or 300
if dailyG<hardCap and findNearestAlchemyHerb(420)~=nil then
if gatherNearbyAlchemyHerbs(false,true)then
task.wait(0.15)return
end
end
if hasReadyAlchemyCauldronWork(true)then
if runAlchemyCauldronCycle(true)then
task.wait(0.2)return
end
end local _,hmA,hrpA=getChar()if hrpA and(hrpA.Position-ALCHEMY_WILD_MEADOW_POS).Magnitude>22 then
state.statusText="Alchemy Focus: Moving to Wild Meadow (Outside Safezone)..."pcall(travelTo,ALCHEMY_WILD_MEADOW_POS,function()return not state.running or not state.autoQuest or not state.alchemyOnlyMode
or(dailyG<hardCap and findNearestAlchemyHerb(380)~=nil)end)return
end
if isFlyingNow()then pcall(ensureFlight,false)end
if not isActivelyTraining()and hmA then local cA=lp.Character local toolA=cA and(cA:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering"))if toolA then
if toolA.Parent~=cA then pcall(function()hmA:EquipTool(toolA)end)end
pcall(function()toolA:Activate()end)end
end local st=getAlchemyStateCached(false,25)local aLv=tonumber(st and st.alchemy and st.alchemy.level)or 1 local aInto=tonumber(st and st.alchemy and st.alchemy.into)or 0 local aNeed=tonumber(st and st.alchemy and st.alchemy.need)or 0 local hLv=tonumber(st and st.herbalism and st.herbalism.level)or 1 local dG=tonumber(st and st.daily and st.daily.gathers)or dailyG
state.statusText=string.format("Alchemy Focus: Rank %d/14 (%d/%d) | Herb Lv.%d | Today %d/%d | Waiting Wild Herb...",aLv,aInto,aNeed,hLv,dG,hardCap)task.wait(0.6)end
E.ensurePathWeaponReady,E.findNearestAlchemyHerb,E.gatherNearbyAlchemyHerbs,E.gatherSpiritWood,E.getAlchemyConfig,E.getAlchemyStateCached,E.hasReadyAlchemyCauldronWork,E.invokeAlchemy=ensurePathWeaponReady,findNearestAlchemyHerb,gatherNearbyAlchemyHerbs,gatherSpiritWood,getAlchemyConfig,getAlchemyStateCached,hasReadyAlchemyCauldronWork,invokeAlchemy
E.pickBestAlchemyPillForStat,E.playAlchemyRefineSession,E.redeemKnownCodes,E.runAlchemyCauldronCycle,E.runAlchemyFocusStep,E.runAlchemyGardenCycle,E.runForgeUpgradeCycle,E.runSectBaseSoloStep=pickBestAlchemyPillForStat,playAlchemyRefineSession,redeemKnownCodes,runAlchemyCauldronCycle,runAlchemyFocusStep,runAlchemyGardenCycle,runForgeUpgradeCycle,runSectBaseSoloStep
E.solveAlchemyFirePresses,E.stepSoulProjection=solveAlchemyFirePresses,stepSoulProjection
