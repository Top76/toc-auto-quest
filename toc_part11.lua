local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local BIS_CORE_SETS,BIS_GEAR_SETS,BIS_REFINE_SLOTS_COMBAT,BIS_SET_ORDER,BIS_SLOTS,R,RUNE_BY_PRESET_SLOT,SMITHY_ANVIL_POS,SMITHY_FURNACE_POS,checkAndMendGear=E.BIS_CORE_SETS,E.BIS_GEAR_SETS,E.BIS_REFINE_SLOTS_COMBAT,E.BIS_SET_ORDER,E.BIS_SLOTS,E.R,E.RUNE_BY_PRESET_SLOT,E.SMITHY_ANVIL_POS,E.SMITHY_FURNACE_POS,E.checkAndMendGear
local ensureBestPickaxe,ensureCaveState,ensureSmithyState,fightMobs,findSmithyPrompt,getChar,getForgeGradeMap,getMobPos,getQualityRank,getUpdate1Snapshot=E.ensureBestPickaxe,E.ensureCaveState,E.ensureSmithyState,E.fightMobs,E.findSmithyPrompt,E.getChar,E.getForgeGradeMap,E.getMobPos,E.getQualityRank,E.getUpdate1Snapshot
local hasSatisfiedBiSSlot,isActivelyTraining,isCavePos,isInCaveNow,isInTrialOrBreakthrough,lp,pickForgeSnap,playForgeWorkSession,refreshForgeSnap,runAutoMining=E.hasSatisfiedBiSSlot,E.isActivelyTraining,E.isCavePos,E.isInCaveNow,E.isInTrialOrBreakthrough,E.lp,E.pickForgeSnap,E.playForgeWorkSession,E.refreshForgeSnap,E.runAutoMining
local safeInvoke,safeRequestStreamAround,scoreItemForSet,state,touchLoopBeat,travelTo,triggerPrompt,unpackRemoteOk=E.safeInvoke,E.safeRequestStreamAround,E.scoreItemForSet,E.state,E.touchLoopBeat,E.travelTo,E.triggerPrompt,E.unpackRemoteOk
local function equipBestGearSet(setKey,force)if lp:GetAttribute("SoulProjected")==true then return false end
if(not force and not state.autoSwapGearSet)or not R.ForgeRequest or isInTrialOrBreakthrough()then return false end local setDef=BIS_GEAR_SETS[setKey]if not setDef then return false end local now=os.clock()if not force and state._activeGearSet==setKey and(now-(state._lastGearSwapAt or 0))<12 then
return false
end local snap=state._forgeSnap
if not snap or(now-(state._forgeSnapAt or 0))>25 then
snap=refreshForgeSnap()state._forgeSnapAt=now
end
if not snap or type(snap.items)~="table"or #snap.items==0 then return false end local gradeMap=getForgeGradeMap(nil)
 local changed=false
for _,slotName in ipairs(BIS_SLOTS)do
if slotName=="Weapon"and state._pathWeaponLock then
else local bestIt,bestSc=nil,-1
for _,it in ipairs(snap.items)do
if type(it)=="table"and it.slot==slotName and not it.broken then local sc=scoreItemForSet(it,setKey,gradeMap)if sc>bestSc then bestSc=sc;bestIt=it end
end
end
if bestIt and bestIt.uid and not bestIt.equipped then
if unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Equip",bestIt.uid))then
changed=true
end
end
end
end
state._activeGearSet=setKey
state._lastGearSwapAt=os.clock()if changed then
refreshForgeSnap()state._forgeSnapAt=os.clock()end
return changed
end
local function buildProtectedGearSet(items,gradeMap)local protected={}local bestByKind={}for _,it in ipairs(items or{})do
if type(it)=="table"and it.uid then local g=gradeMap[it.grade]or tonumber(it.grade)or 0 local q=getQualityRank(it.quality)if it.equipped then protected[it.uid]=true end
if g>=6 and(tonumber(it.refine)or 0)>=4 then protected[it.uid]=true end
if it.slot=="Weapon"and it.kind then local sc=g*1000+q*100+(tonumber(it.refine)or 0)*10
if not bestByKind[it.kind]or sc>bestByKind[it.kind].sc then
bestByKind[it.kind]={uid=it.uid,sc=sc}end
end
end
end
for _,info in pairs(bestByKind)do protected[info.uid] =true end
for _,setKey in ipairs(BIS_SET_ORDER)do
for _,slotName in ipairs(BIS_SLOTS)do local bestUid,bestSc=nil,-1
for _,it in ipairs(items or{})do
if type(it)=="table"and it.uid and it.slot==slotName then local sc=scoreItemForSet(it,setKey,gradeMap)if sc>bestSc then bestSc=sc;bestUid=it.uid end
end
end
if bestUid then protected[bestUid]=true end local satOk,satIt=hasSatisfiedBiSSlot(items,setKey,slotName,6,gradeMap,5)if satOk and satIt and satIt.uid then protected[satIt.uid]=true end
end
end
return protected
end
local function salvageRedundantGear(snap,gradeMap)if not state.autoSalvageTrash or not snap or snap.atAnvil~=true or type(snap.items)~="table"then return 0 end local protected=buildProtectedGearSet(snap.items,gradeMap)
 local salvaged=0 local bagCount=#snap.items
for _,it in ipairs(snap.items)do
if not state.running then break end
if type(it)=="table"and it.uid and not protected[it.uid]then local g=gradeMap[it.grade]or tonumber(it.grade)or 0 local q=getQualityRank(it.quality)if q<5 or bagCount>=32 or g<6 then local okS=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Salvage",it.uid))if okS then
salvaged+=1
bagCount-=1
task.wait(0.18)end
end
end
end
return salvaged
end
local function isSetAlreadyAtCap(setKey,slotName,bestMap)local tot={}for _,it in pairs(bestMap)do
if type(it)=="table"and type(it.stats)=="table"then
for k,v in pairs(it.stats)do tot[k] =(tot[k]or 0)+(tonumber(v)or 0)end
end
end
if setKey=="Fortune"then return(tot.Fortune or 0)>=2.60 end
if setKey=="Soul"then return(tot.SoulEssence or 0)>=1.00 end
if setKey=="Qi"then
if slotName=="Helm"then return(tot.QiGain or 0)>=1.00 and(tot.ManualExp or 0)>=0.50 end
return(tot.QiGain or 0)>=1.00
end
if setKey=="Body"then return(tot.PhysiqueGain or 0)>=1.00 end
if setKey=="Combat"then
return(tot.Damage or 0)>=1.20 and(tot.Health or 0)>=1.20 and(tot.Guard or 0)>=0.35
end
return false
end
local function isItemRelevantForSet(it,setKey)if type(it)~="table"then return false end local setDef=BIS_GEAR_SETS[setKey]
 local wantR=setDef and setDef[it.slot]if not wantR then return false end
if setKey=="Combat"then return true end
if it.rune==wantR then return true end
if wantR=="SoulEssence"then return false end
return type(it.stats)=="table"and(tonumber(it.stats[wantR])or 0)>0
end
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
E.ensurePathWeaponReady,E.equipBestGearSet,E.gatherSpiritWood,E.runForgeUpgradeCycle,E.stepSoulProjection=ensurePathWeaponReady,equipBestGearSet,gatherSpiritWood,runForgeUpgradeCycle,stepSoulProjection
