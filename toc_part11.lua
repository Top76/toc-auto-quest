local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local R,RUNE_BY_PRESET_SLOT,SMITHY_ANVIL_POS,SMITHY_FURNACE_POS,autoEquipBestRelics,checkAndMendGear,checkMerchantForManuals,ensureBestPickaxe,ensureCaveState,ensureSmithyState=E.R,E.RUNE_BY_PRESET_SLOT,E.SMITHY_ANVIL_POS,E.SMITHY_FURNACE_POS,E.autoEquipBestRelics,E.checkAndMendGear,E.checkMerchantForManuals,E.ensureBestPickaxe,E.ensureCaveState,E.ensureSmithyState
local ensureYellowSpringsState,fightMobs,findSmithyPrompt,getChar,getMobPos,getUpdate1Snapshot,hasReadyOpBossHunt,isActivelyTraining,isCavePos,isInCaveNow=E.ensureYellowSpringsState,E.fightMobs,E.findSmithyPrompt,E.getChar,E.getMobPos,E.getUpdate1Snapshot,E.hasReadyOpBossHunt,E.isActivelyTraining,E.isCavePos,E.isInCaveNow
local isInTrialOrBreakthrough,isYellowSpringsPos,leaveStation,lp,pickForgeSnap,playForgeWorkSession,refreshForgeSnap,runAutoMining,safeInvoke,safeRequestStreamAround=E.isInTrialOrBreakthrough,E.isYellowSpringsPos,E.leaveStation,E.lp,E.pickForgeSnap,E.playForgeWorkSession,E.refreshForgeSnap,E.runAutoMining,E.safeInvoke,E.safeRequestStreamAround
local state,toVec3,touchLoopBeat,travelTo,triggerPrompt,unpackRemoteOk=E.state,E.toVec3,E.touchLoopBeat,E.travelTo,E.triggerPrompt,E.unpackRemoteOk
local BIS_SET_ORDER={"Combat","Fortune","Qi","Body","Soul"}
local BIS_SLOTS={"Helm","Body","Bracers","Boots","Weapon"}
local QUALITY_RANK={Crude=1,Common=2,Fine=3,Superior=4,Flawless=5}
local function getQualityRank(q)return tonumber(q)or QUALITY_RANK[tostring(q or "")]or 1
end
local BIS_GEAR_SETS={Combat={Helm="Damage",Body="Guard",Bracers="Guard",Boots="Damage",Weapon="Health",minGrade=1},Fortune={Helm="Fortune",Body="Fortune",Bracers="Fortune",Boots="Fortune",Weapon="Fortune",minGrade=1},Qi={Helm="ManualExp",Body="QiGain",Bracers="QiGain",Boots="QiGain",Weapon="QiGain",minGrade=1},Body={Helm="PhysiqueGain",Body="Health",Bracers="PhysiqueGain",Boots="PhysiqueGain",Weapon="PhysiqueGain",minGrade=1},
Soul={Helm="SoulEssence",Body="SoulEssence",Bracers="SoulEssence",Boots="SoulEssence",Weapon="SoulEssence",minGrade=6},}
local function getForgeGradeMap(FC)local map={}if type(FC)=="table"and type(FC.Grades)=="table"then
for _,g in ipairs(FC.Grades)do map[g.id] =g.index end
else
map={Mortal=1,Spirit=2,Earth=3,Heaven=4,Immortal=5,Chaos=6}end
return map
end
local function scoreItemForSet(it,setKey,gradeMap)if type(it)~="table"or not it.slot then return-1 end local setDef=BIS_GEAR_SETS[setKey]if not setDef then return-1 end local wantRune=setDef[it.slot]if not wantRune then return-1 end local g=gradeMap[it.grade]or tonumber(it.grade)or 0
 local q=getQualityRank(it.quality)local runeMatch=(it.rune==wantRune)and 1 or 0 local ref=tonumber(it.refine)or 0 local subBonus=0
if type(it.stats)=="table"then
subBonus=(tonumber(it.stats[wantRune])or 0)*100
end local wepPref=0
if it.slot=="Weapon"then local wantKind=(setKey=="Combat")and(state.combatWeaponKind or "Sword")or "Dagger"if it.kind==wantKind then wepPref=40 end
end
return g*100000+runeMatch*25000+q*4000+ref*300+subBonus+wepPref
end
local function getBiSProgressSummary(snap)local s=snap or state._forgeSnap local gradeMap=getForgeGradeMap(nil)local out={}for _,setKey in ipairs(BIS_SET_ORDER)do local done,flawless6=0,0
for _,slotName in ipairs(BIS_SLOTS)do local bestIt,bestSc=nil,-1
for _,it in ipairs((s and s.items)or{})do
if type(it)=="table"and it.slot==slotName then local sc=scoreItemForSet(it,setKey,gradeMap)if sc>bestSc then bestSc=sc;bestIt=it end
end
end
if bestIt then local g=gradeMap[bestIt.grade]or tonumber(bestIt.grade)or 0 local q=getQualityRank(bestIt.quality)local wantR=BIS_GEAR_SETS[setKey][slotName]if g>=6 and bestIt.rune==wantR then
done+=1
if q>=5 then flawless6+=1 end
end
end
end
out[setKey]={chaos=done,flawless=flawless6}end
return out
end
local function equipBestGearSet(setKey,force)if(not force and not state.autoSwapGearSet)or not R.ForgeRequest or isInTrialOrBreakthrough()then return false end local setDef=BIS_GEAR_SETS[setKey]if not setDef then return false end local now=os.clock()if not force and state._activeGearSet==setKey and(now-(state._lastGearSwapAt or 0))<12 then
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
local function salvageRedundantGear(snap,gradeMap)if not state.autoSalvageTrash or not snap or snap.atAnvil~=true or type(snap.items)~="table"then return 0 end local protected={}
 local bestByKind={}for _,it in ipairs(snap.items)do
if type(it)=="table"and it.uid then
if it.equipped then protected[it.uid]=true end
if(tonumber(it.refine)or 0)>=4 then protected[it.uid]=true end
if it.slot=="Weapon"and it.kind then local g=gradeMap[it.grade]or tonumber(it.grade)or 0 local q=getQualityRank(it.quality)local sc=g*1000+q*100+(tonumber(it.refine)or 0)*10
if not bestByKind[it.kind]or sc>bestByKind[it.kind].sc then
bestByKind[it.kind]={uid=it.uid,sc=sc}end
end
end
end
for _,info in pairs(bestByKind)do protected[info.uid] =true end
for _,setKey in ipairs(BIS_SET_ORDER)do
for _,slotName in ipairs(BIS_SLOTS)do local bestUid,bestSc=nil,-1
for _,it in ipairs(snap.items)do
if type(it)=="table"and it.uid and it.slot==slotName then local sc=scoreItemForSet(it,setKey,gradeMap)if sc>bestSc then bestSc=sc;bestUid=it.uid end
end
end
if bestUid then protected[bestUid]=true end
end
end local salvaged=0 local bagCount=#snap.items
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
local function refineBiSItem(it,hasJadePick,gradeMap,mats)if type(it)~="table"or not it.uid or not R.ForgeRequest then return false end local g=gradeMap[it.grade]or tonumber(it.grade)or 0
 local q=getQualityRank(it.quality)local curRef=tonumber(it.refine)or 0 local isChaosFlawless=(g>=6 and q>=5)local targetRef=isChaosFlawless and 10 or((tonumber(mats.TemperingStone)or 0)>=20 and 6 or 3)if curRef>=targetRef then return false end local didRefine=false
for _ =1,10 do
if not state.running or curRef>=targetRef then break end local jade=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value)or 0 local refStones=tonumber(mats.RefinedTemperingStone)or 0 local tempStones=tonumber(mats.TemperingStone)or 0
if tempStones<=0 then break end local blessOn=false local stoneArg=nil
if curRef>=3 and curRef<7 and refStones>0 then
stoneArg="Refined"end
if curRef>=6 then
if not isChaosFlawless or not hasJadePick or jade<12 then
break
end
blessOn=true
end local okR,r1,_,r2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Refine",it.uid,blessOn,stoneArg))if not okR then break end
didRefine=true local newSnap=pickForgeSnap(r1,r2)or refreshForgeSnap()if newSnap then
mats=newSnap.materials or mats local foundNew=nil
for _,cand in ipairs(newSnap.items or{})do
if type(cand)=="table"and cand.uid==it.uid then foundNew=cand;break end
end
if not foundNew or foundNew.broken then break end
curRef=tonumber(foundNew.refine)or curRef
else
break
end
task.wait(0.22)end
if didRefine then
pcall(function()R.ForgeRequest:InvokeServer("RefineEnd")end)end
return didRefine
end
local function runForgeUpgradeCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoForge and not state.autoBiSForge)or not R.ForgeRequest or isInTrialOrBreakthrough()then return false end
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
end local function computeWantedCrafts(curSnap,curMats)local list={}if state.autoBiSForge then local targetGradeIdx=(qR>=11)and 6 or math.min(#(FC.Grades or{}),math.max(1,math.floor((qR+1)/2)))local targetG=FC.Grades and FC.Grades[targetGradeIdx]if not targetG then return list end
for _,setKey in ipairs(BIS_SET_ORDER)do local setDef=BIS_GEAR_SETS[setKey]if targetGradeIdx>=(setDef.minGrade or 1)then
for _,slotName in ipairs(BIS_SLOTS)do local wantRune=setDef[slotName]local kindId=(slotName=="Weapon")and((setKey=="Combat")and(state.combatWeaponKind or "Sword")or "Dagger")or slotName local kDef=FC.KindById and FC.KindById[kindId]if kDef then local hasFlawlessTarget=false
for _,it in ipairs((curSnap and curSnap.items)or{})do
if type(it)=="table"and it.slot==slotName then local gNum=gradeIdxById[it.grade]or tonumber(it.grade)or 0 local qNum=getQualityRank(it.quality)if gNum>=targetGradeIdx and qNum>=5 and it.rune==wantRune then
hasFlawlessTarget=true
break
end
end
end
if not hasFlawlessTarget and hasMatsForRecipe(kDef,targetG,curMats)then
table.insert(list,{kind=kDef.id,slot=kDef.slot,grade=targetG.id,gradeIdx=targetG.index,rune=wantRune,setKey=setKey})if #list>=3 then return list end
end
end
end
end
end
return list
end local slotKinds={"Helm","Body","Bracers","Boots",state.combatWeaponKind or "Sword"}local eqBySlot={}for _,it in ipairs((curSnap and curSnap.items)or{})do
if type(it)=="table"and it.equipped and it.slot then eqBySlot[it.slot]=it end
end
for _,kId in ipairs(slotKinds)do local kDef=FC.KindById and FC.KindById[kId]if kDef then local curEq=eqBySlot[kDef.slot]local curG=(curEq and(gradeIdxById[curEq.grade]or tonumber(curEq.grade)))or 0 local bestG=nil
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
end local wantedCrafts=computeWantedCrafts(snap,mats)local needsSalvage=state.autoSalvageTrash and type(snap.items)=="table"and #snap.items>=28 local hasRefineCand=false
if state.autoBiSForge and(tonumber(mats.TemperingStone)or 0)>0 and type(snap.items)=="table"then local curJade=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value)or 0 local tempSt=tonumber(mats.TemperingStone)or 0
for _,setKey in ipairs(BIS_SET_ORDER)do
for _,slotName in ipairs(BIS_SLOTS)do local bestIt,bestSc=nil,-1
for _,it in ipairs(snap.items)do
if type(it)=="table"and it.slot==slotName and not it.broken then local sc=scoreItemForSet(it,setKey,gradeIdxById)if sc>bestSc then bestSc=sc;bestIt=it end
end
end
if bestIt then local gN=gradeIdxById[bestIt.grade]or tonumber(bestIt.grade)or 0 local qN=getQualityRank(bestIt.quality)local curRef=tonumber(bestIt.refine)or 0 local isCF=(gN>=6 and qN>=5)local tgtRef=isCF and 10 or(tempSt>=20 and 6 or 3)if curRef<tgtRef then
if curRef<7 or(isCF and hasJadePick and curJade>=12)then
hasRefineCand=true
break
end
end
end
end
if hasRefineCand then break end
end
end
if not canSmelt and #wantedCrafts==0 and not needsSalvage and not hasRefineCand then
if didEquipAny then getUpdate1Snapshot(true)end
if allowWhenPaused then state._manualU1Task=nil end
return didEquipAny
end
if not ensureSmithyState(true)then
if allowWhenPaused then state._manualU1Task=nil end
return didEquipAny
end local didAny=didEquipAny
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
if state.autoSalvageTrash and snap and snap.atAnvil==true and #(snap.items or{})>=26 then local scnt=salvageRedundantGear(snap,gradeIdxById)if scnt>0 then
didAny=true
snap=refreshForgeSnap()or snap
mats=(snap and snap.materials)or mats
wantedCrafts=computeWantedCrafts(snap,mats)end
end local presetMap=RUNE_BY_PRESET_SLOT[state.forgeRunePreset or "Balanced"]or RUNE_BY_PRESET_SLOT.Balanced
for _,cw in ipairs(wantedCrafts)do
if not state.running then break end
if #(snap and snap.items or{})>=39 and state.autoSalvageTrash then
salvageRedundantGear(snap,gradeIdxById)snap=refreshForgeSnap()or snap
end
if #(snap and snap.items or{})>=40 then break end local runeId=cw.rune or presetMap[cw.slot]or "Health"if type(FC.runesFor)=="function"then local okR,allowed=pcall(FC.runesFor,cw.kind)if okR and type(allowed)=="table"and #allowed>0 and not table.find(allowed,runeId)and runeId~="SoulEssence"then
runeId=allowed[1]end
end
state.statusText=string.format("Forging %s %s (%s)...",cw.grade,cw.kind,runeId)local bOk,workRes,_,bSnap=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Begin",cw.kind,cw.gradeIdx,runeId))if bOk then
if type(workRes)=="table"and workRes.mode=="Work"then
playForgeWorkSession(workRes)else local bFull=pickForgeSnap(workRes,bSnap)if bFull then state._forgeSnap=bFull end
end
didAny=true
snap=refreshForgeSnap()or state._forgeSnap
mats=(snap and snap.materials)or mats
end
end
if snap and type(snap.items)=="table"and(tonumber(mats.TemperingStone)or 0)>0 then local refinedSet={}for _,setKey in ipairs(BIS_SET_ORDER)do
for _,slotName in ipairs(BIS_SLOTS)do local bestIt,bestSc=nil,-1
for _,it in ipairs(snap.items)do
if type(it)=="table"and it.slot==slotName and not it.broken then local sc=scoreItemForSet(it,setKey,gradeIdxById)if sc>bestSc then bestSc=sc;bestIt=it end
end
end
if bestIt and bestIt.uid and not refinedSet[bestIt.uid]then
refinedSet[bestIt.uid]=true
if refineBiSItem(bestIt,hasJadePick,gradeIdxById,mats)then
didAny=true
snap=refreshForgeSnap()or snap
mats=(snap and snap.materials)or mats
end
end
end
end
end
if state.autoSalvageTrash and snap and snap.atAnvil==true then local scnt2=salvageRedundantGear(snap,gradeIdxById)if scnt2>0 then didAny=true end
end
end
if state.autoBiSForge then
equipBestGearSet(state._activeGearSet or "Combat",true)end
ensureSmithyState(false)getUpdate1Snapshot(true)if allowWhenPaused then state._manualU1Task=nil end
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
ensureSmithyState(false)getUpdate1Snapshot(true)return owned~=nil and lp:GetAttribute("WeaponKind")==kind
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
if state.autoWinterFortune and(tonumber(lp:GetAttribute("AuspiciousSnowEndsAt"))or 0)>workspace:GetServerTimeNow()then return true end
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
 local chaosOre=tonumber(mats.PrimordialChaosOre)or 0 local chaosIngot=tonumber(mats.ChaosIronIngot)or 0 local deficits={}local function push(id,have,target,prio,source)if have<target then
table.insert(deficits,{id=id,have=have,target=target,need=target-have,prio=prio,source=source})end
end
if wood<4 then
push("SpiritWood",wood,FORGE_STOCKPILE_TARGETS.SpiritWood,170,"SpiritTrees")else
push("SpiritWood",wood,FORGE_STOCKPILE_TARGETS.SpiritWood,100,"SpiritTrees")end
if hide<6 then
push("BeastHide",hide,FORGE_STOCKPILE_TARGETS.BeastHide,160,"SpiritWolf")else
push("BeastHide",hide,FORGE_STOCKPILE_TARGETS.BeastHide,80,"SpiritWolf")end
push("SpiritCoal",coal,FORGE_STOCKPILE_TARGETS.SpiritCoal,coal<15 and 180 or 70,"Mining")if qR<11 then local oreByTier={"BlackIronOre","ColdIronOre","FlameCopperOre","StarIronOre","ProfoundGoldOre"}local ingByTier={"BlackIronIngot","ColdIronIngot","FlameCopperIngot","StarIronIngot","ProfoundGoldIngot"}local tIdx=math.clamp(math.floor((qR+1)/2),1,5)
 local curIng=(tonumber(mats[ingByTier[tIdx]])or 0)+math.floor((tonumber(mats[oreByTier[tIdx]])or 0)/3)push(oreByTier[tIdx],curIng,25,110,"MiningTier"..tIdx)end
table.sort(deficits,function(a,b)return a.prio>b.prio end)
 local canSmeltChaos=(chaosOre>=3 and coal>=1)return deficits,mats,canSmeltChaos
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
equipBestGearSet("Fortune",false)local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs
if not fightFn then return false end local curSilk=startSilk
 local lastCheck=os.clock()local didAny=false
while not stopFn()and curSilk<targetCount do
touchLoopBeat()local sliceEnd=math.min(deadline,os.clock()+18)fightFn({mobs={"PuppetMaster","CorpsePuppet"},inCave=true,gearSet="Fortune",targetPosition=PUPPET_HOLLOW_POS,scoreFn=function(m)local mid=tostring(m:GetAttribute("MobId")or m.Name)if mid=="PuppetMaster"then return 1000 end local mp=getMobPos(m)if mp and(mp-PUPPET_HOLLOW_POS).Magnitude<=140 then return 600 end
return 200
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
equipBestGearSet("Fortune",false)local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs
if not fightFn then return false end local curHide=startHide
 local didAny=false
while not stopFn()and curHide<targetCount do
touchLoopBeat()local sliceEnd=math.min(deadline,os.clock()+18)fightFn({mobs={"SpiritWolf"},inCave=false,gearSet="Fortune",targetPosition=BEAST_HIDE_FARM_POS,text=string.format("Farming BeastHide (%d/%d) [Fortune Set]",curHide,targetCount),},function()return stopFn()or os.clock()>=sliceEnd
end,nil)didAny=true local sn=refreshForgeSnap()curHide=tonumber(sn and sn.materials and sn.materials.BeastHide)or curHide
end
return didAny
end
local function runForgeMatGatherCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoGatherForgeMats)or not R.ForgeRequest or isInTrialOrBreakthrough()then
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
local GHOST_MARKET_SAFE_BUYS={SummoningTalisman=100,SecretFragment=95,SealedMap=90,}
local GHOST_MARKET_DEMONIC_BUYS={BloodSeaScripture=110,BloodMoonIncense=105,GraveRobbersCoin=98,KarmicDebtTalisman=92,HeavenSeveringIncense=85,FateStealingDice=80,}
local GHOST_MARKET_BLOCKED={BloodBurningPill=true,BloodTemperingStone=true,ReplicaOfTheNight=true,InkReplicaOfTheNight=true,GhostMask=true,PorcelainGhostMask=true,BloodyLedger=true,WashYourName=true,HeavenDefyingPill=true,HeavenDeceivingCharm=true,}
local function runGhostMarketBuyer(allowWhenPaused)if(not allowWhenPaused and not state.autoGhostMarket)or not R.GhostMarketRequest or isInTrialOrBreakthrough()then return false end
if not allowWhenPaused and workspace:GetAttribute("GhostMarketOpen")~=true then return false end
if not allowWhenPaused and os.clock()-(state.lastGhostMarketCheck or 0)<90 then return false end
state.lastGhostMarketCheck=os.clock()local ok,sOk,rMsg,rData=safeInvoke(R.GhostMarketRequest,5.5,"GetState",nil,nil)local data=(type(rData)=="table"and rData)or(type(rMsg)=="table"and rMsg)if not(ok and sOk and type(data)=="table")then local msgStr=tostring(rMsg or ""):lower()if msgStr:find("closer",1,true)or msgStr:find("near",1,true)then local w1=workspace:FindFirstChild("World1")local gmPr=nil
if w1 then
for _,d in ipairs(w1:GetDescendants())do
if d:IsA("ProximityPrompt")and d.Enabled then local fn=d:GetFullName():lower()if fn:find("ghost",1,true)or fn:find("masked",1,true)then gmPr=d;break end
end
end
end
if gmPr and gmPr.Parent then
leaveStation()local pos=gmPr.Parent:IsA("BasePart")and gmPr.Parent.Position or gmPr.Parent:GetPivot().Position
if travelTo(pos+Vector3.new(0,1.5,-3))then
ok,sOk,rMsg,rData=safeInvoke(R.GhostMarketRequest,5.5,"GetState",nil,nil)data=(type(rData)=="table"and rData)or(type(rMsg)=="table"and rMsg)end
end
end
end
if not(ok and sOk and type(data)=="table")then return false end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and tonumber(lp.Stats.SpiritStones.Value)or 0
 local boughtAny=false local offers={}for _,o in ipairs(data.offers or{})do
if type(o)=="table"and o.id and not GHOST_MARKET_BLOCKED[o.id]then local prio=GHOST_MARKET_SAFE_BUYS[o.id]or(state.ghostMarketAllowDemonic and GHOST_MARKET_DEMONIC_BUYS[o.id])or nil
if prio then table.insert(offers,{o=o,prio=prio})end
end
end
table.sort(offers,function(a,b)return a.prio>b.prio end)for _,entry in ipairs(offers)do
 local o=entry.o local cur=tostring(o.currency or "SpiritStones")local left=tonumber(o.left)or 0 local price=tonumber(o.price)or math.huge
if left>0 and not o.blocked and(cur=="SpiritStones"or cur=="Stones")and price<=stones then local actName=o.action or "Buy"local bOk,bSrv=safeInvoke(R.GhostMarketRequest,5.5,actName,o.id,left)if bOk and bSrv then
stones-=price*left
boughtAny=true
state.statusText="Ghost Market: Bought "..tostring(o.name or o.id)task.wait(0.35)end
end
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
if bOk and(r1==true or(type(r1)=="table"and r1.ok~=false)or r2==true)then
petals-=price
didAny=true
state.statusText="Winter Shop: Bought "..id
task.wait(0.3)return true
end
return false
end
if not skillsOwned.WhiteDeerTreadsSnow then
if petals>=3000 then tryBuyWinter("WhiteDeerTreadsSnow",3000)end
return didAny
end
if not skillsOwned.RedPlumSnow and petals>=300 then tryBuyWinter("RedPlumSnow",300)end
if not skillsOwned.QiankunSack and petals>=7500 then tryBuyWinter("QiankunSack",7500)end
if(tonumber(bought.RootToken)or 0)<3 and petals>=900 then tryBuyWinter("RootToken",900)end
if(tonumber(bought.AptitudeToken)or 0)<5 and petals>=600 then tryBuyWinter("AptitudeToken",600)end
if(tonumber(boughtToday.FortunePill)or 0)<1 and petals>=250 then tryBuyWinter("FortunePill",250)end
if(tonumber(boughtToday.MysticPill)or 0)<3 and petals>=250 then tryBuyWinter("MysticPill",250)end
if(tonumber(boughtToday.LightningPill)or 0)<3 and petals>=200 then tryBuyWinter("LightningPill",200)end
return didAny
end
local FALLEN_RIFT_CENTER=Vector3.new(18000,1200,-4000)
local FALLEN_RIFT_MOBS={"AscendantBoundHeart","FallenImmortalAscendant","FallenImmortalGeneral","FallenImmortalCommander","FallenImmortalWarden","FallenImmortalGuard",}
local function isInFallenRiftNow()local _,_,hrp=getChar()return hrp~=nil and hrp.Position.X>14000
end
local function findActiveFallenRiftFissure()local w1=workspace:FindFirstChild("World1")local fr=w1 and w1:FindFirstChild("FallenRift")local fis=fr and fr:FindFirstChild("Fissures")if not fis then return nil end
for _,c in ipairs(fis:GetChildren())do local pr=c:FindFirstChildWhichIsA("ProximityPrompt",true)if pr and pr.Enabled then local pos=nil
pcall(function()pos=c:IsA("BasePart")and c.Position or c:GetPivot().Position end)if pos then return pr,pos end
end
end
return nil
end
isFallenRiftOpenNow=function()if lp:GetAttribute("FallenRiftEligible")~=true then return false end
if isInFallenRiftNow()then return true end local pr=findActiveFallenRiftFissure()return pr~=nil
end
local function runFallenRiftCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoFallenRift)or isInTrialOrBreakthrough()then return false end
if not isFallenRiftOpenNow()then return false end
leaveStation()equipBestGearSet("Combat",false)pcall(autoEquipBestRelics,"DropLuck",false)if not isInFallenRiftNow()then local pr,fPos=findActiveFallenRiftFissure()if not pr or not fPos then return false end
if isInCaveNow()then ensureCaveState(false)end
state.statusText="Fallen Rift: Entering Fissure..."if travelTo(fPos+Vector3.new(0,2,-3))then
triggerPrompt(pr)local wt=os.clock()while os.clock()-wt<5 and not isInFallenRiftNow()and state.running do
task.wait(0.15)end
end
if not isInFallenRiftNow()then return false end
end local didWork=false local riftDeadline=os.clock()+120
while state.running and(allowWhenPaused or state.autoQuest)and isInFallenRiftNow()and os.clock()<riftDeadline do
touchLoopBeat()local minedChaos=false local veinsF=workspace:FindFirstChild("StudioOnly_MiningVeins")if veinsF and R.MiningRequest then local bestV,bestD=nil,math.huge local _,_,hrp=getChar()for _,v in ipairs(veinsF:GetChildren())do local tier=tonumber(v:GetAttribute("Tier"))or 0 local left=tonumber(v:GetAttribute("Left"))or 0 local pr=v:FindFirstChildWhichIsA("ProximityPrompt",true)if tier>=6 and left>0 and pr and pr.Enabled then
 local vp=v:IsA("BasePart")and v.Position or v:GetPivot().Position
if vp.X>14000 and hrp then local d=(vp-hrp.Position).Magnitude
if d<bestD then bestD=d;bestV={prompt=pr,pos=vp}end
end
end
end
if bestV then
state.statusText="Fallen Rift: Mining Primordial Chaos Ore..."if travelTo(bestV.pos+Vector3.new(0,1.5,-2.5))then
state._mineSession=nil
triggerPrompt(bestV.prompt)local wtM=os.clock()while os.clock()-wtM<3.0 and not state._mineSession and state.running do task.wait(0.05)end local ms=state._mineSession
if ms and ms.session then
for sIdx =(ms.index or 1),5 do
if not state.running or ms.ended then break end
touchLoopBeat()local wt=((sIdx==(ms.index or 1))and(ms.lead or 0.9)or 1.0)+0.8
task.wait(wt)if ms.ended then break end
pcall(function()R.MiningRequest:InvokeServer("Strike",ms.session,sIdx,0.8)end)end
minedChaos=true
didWork=true
end
end
end
end
if not minedChaos then local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs
if fightFn then local fightEnd=os.clock()+35
fightFn({mobs=FALLEN_RIFT_MOBS,targetPosition=FALLEN_RIFT_CENTER,gearSet="Combat",text="Fallen Rift: Hunting Fallen Immortals",scoreFn=function(m,d)local mid=tostring(m:GetAttribute("MobId")or m.Name)local dist=tonumber(d)or 0
if mid=="AscendantBoundHeart"then return dist-20000 end
if mid=="FallenImmortalAscendant"then return dist-10000 end
if mid=="FallenImmortalGeneral"then return dist-8000 end
if mid=="FallenImmortalCommander"then return dist-5000 end
if mid=="FallenImmortalWarden"then return dist-3000 end
return dist-1000
end,},function()return not state.running or(not allowWhenPaused and not state.autoQuest)or not isInFallenRiftNow()or os.clock()>=fightEnd
end,nil)didWork=true
else
task.wait(1)end
end
end
state.lastFallenRiftCheck=os.clock()return didWork
end
if R.SoulCultEvent and R.SoulCultEvent:IsA("RemoteEvent")then
table.insert(state.conns,R.SoulCultEvent.OnClientEvent:Connect(function(kind,payload)if not state.running then return end
if kind=="DiveStart"or(type(payload)=="table"and type(payload.thoughts)=="table")then
state._soulDiveSession=payload
if state.autoSoulCultivation and R.SoulCultRequest and type(payload)=="table"and type(payload.thoughts)=="table"then
task.spawn(function()for _,th in ipairs(payload.thoughts)do
if not state.running then break end
if type(th)=="table"and th.id~=nil and not th.dark then
task.wait(0.12)pcall(function()R.SoulCultRequest:InvokeServer("DiveCatch",th.id)end)end
end
end)end
elseif kind=="DiveEnd"then
state._soulDiveSession=nil
elseif kind=="Thought"and type(payload)=="table"and payload.id~=nil and not payload.dark then
if state.autoSoulCultivation and R.SoulCultRequest then
task.delay(0.08,function()if state.running then pcall(function()R.SoulCultRequest:InvokeServer("DiveCatch",payload.id)end)end
end)end
elseif kind=="CourtCue"or kind=="Court"then
if state.autoSoulCultivation and R.SoulCultRequest then
task.delay(0.05,function()if state.running then pcall(function()R.SoulCultRequest:InvokeServer("CourtPress")end)end
end)end
elseif kind=="Furnace"and type(payload)=="table"then
if state.autoSoulCultivation and R.SoulCultRequest then local posV=tonumber(payload.pos or payload.value or 0.5)or 0.5 local midV=tonumber(payload.center or payload.target or 0.5)or 0.5
pcall(function()R.SoulCultRequest:InvokeServer("FurnaceHold",posV<midV)end)end
elseif(kind=="Echo"or kind=="EchoSpawn")and type(payload)=="table"and payload.id~=nil then
state._soulEchoQueue=state._soulEchoQueue or{}table.insert(state._soulEchoQueue,{id=payload.id,pos=toVec3(payload.pos or payload.position),exp=os.clock()+580})elseif(kind=="Ferry"or kind=="FerrySpawn"or kind=="LostSoul")and type(payload)=="table"and payload.id~=nil then
state._soulFerryQueue=state._soulFerryQueue or{}table.insert(state._soulFerryQueue,{id=payload.id,choices=payload.choices,exp=os.clock()+180})if state.autoSoulCultivation and R.SoulCultRequest then
task.delay(0.25,function()if state.running then local chVal=(type(payload.choices)=="table"and payload.choices[1])or "Guide"pcall(function()R.SoulCultRequest:InvokeServer("Ferry",payload.id,chVal)end)end
end)end
end
end))end
local SOUL_TALENT_PRIORITY={"Ferryman","KeenEars","StillSea","QuickReturn","SteadyHeart","LongCord","EyeSeeker"}
local function runSoulCultivationCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoSoulCultivation)or not R.SoulCultRequest or isInTrialOrBreakthrough()then return false end
if lp:GetAttribute("SoulCultivationUnlocked")~=true then return false end
if not allowWhenPaused and os.clock()-(state.lastSoulCultCheck or 0)<40 then return false end
state.lastSoulCultCheck=os.clock()local soulStage=tonumber(lp:GetAttribute("SoulStage"))or 1 local okS,s1,s2=safeInvoke(R.SoulCultRequest,5.5,"State")local snap=(type(s2)=="table"and s2)or(type(s1)=="table"and s1)if not okS or type(snap)~="table"then return false end local didAny=false
 local tPts=tonumber(lp:GetAttribute("SoulTalentPoints"))or 0
if tPts>0 then local ownT=tostring(lp:GetAttribute("SoulTalents")or "")for _,tid in ipairs(SOUL_TALENT_PRIORITY)do
if tPts<=0 then break end
if not ownT:find(tid,1,true)then local tOk,tRes=safeInvoke(R.SoulCultRequest,4.5,"PickTalent",tid)if tOk and(tRes==true or(type(tRes)=="table"and tRes.ok~=false))then
tPts-=1
didAny=true
state.statusText="Soul Talent: "..tid
task.wait(0.15)end
end
end
end
if soulStage>=2 and type(state._soulEchoQueue)=="table"and #state._soulEchoQueue>0 then local nowE=os.clock()local _,_,hrpE=getChar()local remain={}for _,ec in ipairs(state._soulEchoQueue)do
if ec.exp and ec.exp>nowE then local distE=(hrpE and ec.pos)and(hrpE.Position-ec.pos).Magnitude or 999
if distE<=35 then
if distE>9 and ec.pos then travelTo(ec.pos)end local eOk,eRes=safeInvoke(R.SoulCultRequest,4.5,"Echo",ec.id)if eOk and(eRes==true or(type(eRes)=="table"and eRes.ok~=false))then
didAny=true
state.statusText="Soul Echo: Claimed Boss Essence"else
table.insert(remain,ec)end
else
table.insert(remain,ec)end
end
end
state._soulEchoQueue=remain
end local ess=tonumber(lp:GetAttribute("SoulEssence"))or tonumber(snap.essence)or 0
if ess>0 or allowWhenPaused then
for _,trackId in ipairs({"QiFlow","PhysiqueFlow","RootedBody"})do local uOk,uRes=safeInvoke(R.SoulCultRequest,4.5,"BuyUpgrade",trackId)if uOk and(uRes==true or(type(uRes)=="table"and uRes.ok~=false))then
didAny=true
state.statusText="Soul Upgrade: "..trackId
task.wait(0.2)end
end
end local cap=tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500
ess=tonumber(lp:GetAttribute("SoulEssence"))or ess local diveCd=tostring(lp:GetAttribute("SoulTalents")or ""):find("StillSea",1,true)and 47 or 92
if soulStage>=3 and(ess<cap or allowWhenPaused)and(allowWhenPaused or os.clock()>=(state._nextSoulDiveAt or 0))then
equipBestGearSet("Soul",false)local dOk,dRes=safeInvoke(R.SoulCultRequest,5.5,"Dive")if dOk and(dRes==true or(type(dRes)=="table"and dRes.ok~=false))then
didAny=true
state._nextSoulDiveAt=os.clock()+diveCd
state.statusText="Soul Cultivation: Diving for Bright Thoughts..."local wt=os.clock()while os.clock()-wt<12 and state._soulDiveSession~=nil and state.running do
touchLoopBeat()task.wait(0.25)end
else
state._nextSoulDiveAt=os.clock()+diveCd
end
elseif soulStage<3 and state.autoSoulProj then
pcall(stepSoulProjection)end
ess=tonumber(lp:GetAttribute("SoulEssence"))or ess
if cap>0 and ess>=cap then local bOk,bRes=safeInvoke(R.SoulCultRequest,5.5,"Breakthrough")if bOk and(bRes==true or(type(bRes)=="table"and bRes.ok~=false))then
didAny=true
state.statusText="Soul Cultivation: Breakthrough started!"task.wait(2.0)end
end
return didAny
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.isFallenRiftOpenNow=isFallenRiftOpenNow
gEnv.runGhostMarketBuyer=runGhostMarketBuyer
gEnv.runWinterFortuneCycle=runWinterFortuneCycle
gEnv.runFallenRiftCycle=runFallenRiftCycle
gEnv.runSoulCultivationCycle=runSoulCultivationCycle
end
end
local function syncReplayDay()local today=os.date("!%Y-%m-%d")if state.replayDate~=today then
state.replayDate=today
state.replayCounts={}state.replayCooldowns={}end
state.replayCounts=type(state.replayCounts)=="table"and state.replayCounts or{}state.replayCooldowns=type(state.replayCooldowns)=="table"and state.replayCooldowns or{}end
local function getReplayCount(bossKey)syncReplayDay()return tonumber(state.replayCounts[bossKey])or 0
end
local function isBossReplayReady(bossKey,ignoreMaster)if not ignoreMaster and not state.autoBossReplays then return false end
if state.bossRecovery or isInTrialOrBreakthrough()then return false end
syncReplayDay()if state.replayLimit3~=false and getReplayCount(bossKey)>=3 then
return false
end
if(state.replayCooldowns[bossKey]or 0)>os.clock()then
return false
end
if bossKey=="Yanluo"then
if state.replayYanluo==false then return false end
return lp:GetAttribute("YanluoJudgmentReady")==true and lp:GetAttribute("InYanluoArena")==nil
elseif bossKey=="HeartDemon"then
if state.replayHeartDemon==false then return false end
if lp:GetAttribute("InHeartDemonArena")~=nil then return false end local w1=workspace:FindFirstChild("World1")
 local tNpcs=w1 and w1:FindFirstChild("TribulationNPCs")local qR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and lp.Stats.QiRealm.Value or 0 local pR=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("PhysiqueRealm")and lp.Stats.PhysiqueRealm.Value or 0
return tNpcs~=nil and math.max(qR,pR)>=10
end
return false
end
local function runSingleBossReplay(bossKey,ignoreMaster)if not isBossReplayReady(bossKey,ignoreMaster)then return false end local gEnv=getgenv and getgenv().__TocEnv
 local fightFn=gEnv and gEnv.fightMobs
if not fightFn then return false end
syncReplayDay()if bossKey=="Yanluo"then
leaveStation()state.statusText=string.format("Boss Replay: Yanluo (%d/3)",getReplayCount("Yanluo")+1)if not ensureCaveState(true)then
state.replayCooldowns.Yanluo=os.clock()+30
return false
end
if not travelTo(Vector3.new(-24465,517,56))then
state.replayCooldowns.Yanluo=os.clock()+30
return false
end local w1=workspace:FindFirstChild("World1")local yanNpc=w1 and w1:FindFirstChild("NPCs")and w1.NPCs:FindFirstChild("Abyssal Bone Patriarch, Yanluo")local yPrompt=yanNpc and yanNpc:FindFirstChild("YanluoJudgmentPrompt",true)if not yPrompt or not yPrompt.Enabled then
state.replayCooldowns.Yanluo=os.clock()+45
return false
end
triggerPrompt(yPrompt)local wtEnter=os.clock()while state.running and os.clock()-wtEnter<12 do
touchLoopBeat()if lp:GetAttribute("InYanluoArena")~=nil then break end
task.wait(0.2)end
if lp:GetAttribute("InYanluoArena")==nil then
state.replayCooldowns.Yanluo=os.clock()+45
return false
end local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")local wtMob=os.clock()local bossMob=nil
while state.running and lp:GetAttribute("InYanluoArena")~=nil and os.clock()-wtMob<20 do
touchLoopBeat()if am then
for _,m in ipairs(am:GetChildren())do
if m:GetAttribute("MobId")=="YanluoJudgment"and(m:GetAttribute("ArenaOwner")==nil or m:GetAttribute("ArenaOwner")==lp.UserId)then local mh=m:FindFirstChildOfClass("Humanoid")if mh and mh.Health>0 then
bossMob=m
break
end
end
end
end
if bossMob then break end
task.wait(0.25)end local killed=false local fightEnd=os.clock()+140
if bossMob then
fightFn({mob="YanluoJudgment",inCave=true,ignoreGuardDanger=true,matchFn=function(m)return m:GetAttribute("MobId")=="YanluoJudgment"and(m:GetAttribute("ArenaOwner")==nil or m:GetAttribute("ArenaOwner")==lp.UserId)end,text="Boss Replay: Yanluo Judgment",},function()if not state.running or lp:GetAttribute("InYanluoArena")==nil or os.clock()>=fightEnd then
return true
end
if not bossMob.Parent then
killed=true
return true
end local mh=bossMob:FindFirstChildOfClass("Humanoid")if mh and mh.Health<=0 then
killed=true
return true
end
return false
end,nil)end local wtExit=os.clock()while state.running and lp:GetAttribute("InYanluoArena")~=nil and os.clock()-wtExit<14 do
touchLoopBeat()task.wait(0.25)end
if killed or lp:GetAttribute("InYanluoArena")==nil then
state.replayCounts.Yanluo=getReplayCount("Yanluo")+1
state.replayCooldowns.Yanluo=os.clock()+6
return true
end
state.replayCooldowns.Yanluo=os.clock()+30
return false
elseif bossKey=="HeartDemon"then
leaveStation()state.statusText=string.format("Boss Replay: Tribulation Demon (%d/3)",getReplayCount("HeartDemon")+1)if isInCaveNow()and not ensureCaveState(false)then
state.replayCooldowns.HeartDemon=os.clock()+30
return false
end local w1=workspace:FindFirstChild("World1")local tNpcs=w1 and w1:FindFirstChild("TribulationNPCs")local npc=tNpcs and(tNpcs:FindFirstChild("MahayanaElder")or tNpcs:GetChildren()[1])local nPos=npc and(npc:IsA("Model")and npc:GetPivot().Position or(npc:IsA("BasePart")and npc.Position))if not npc or not nPos then
state.replayCooldowns.HeartDemon=os.clock()+60
return false
end
if not travelTo(nPos+Vector3.new(0,2,0))then
state.replayCooldowns.HeartDemon=os.clock()+30
return false
end local tribId=npc:GetAttribute("TribulationId")or "Mahayana"local gotDlg,canDemon=false,true local dlgEv=R.ShowTribulationDialogue local dlgConn=dlgEv and dlgEv.OnClientEvent:Connect(function(payload)if type(payload)=="table"then
gotDlg=true
if type(payload.tribulationId)=="string"then tribId=payload.tribulationId end
if payload.canFaceDemon~=nil then canDemon=(payload.canFaceDemon==true)end
end
end)local pr=npc:FindFirstChildWhichIsA("ProximityPrompt",true)if pr then
triggerPrompt(pr)local wtD=os.clock()while not gotDlg and os.clock()-wtD<1.5 do task.wait(0.05)end
end
if dlgConn then dlgConn:Disconnect()end
if gotDlg and not canDemon then
state.replayCooldowns.HeartDemon=os.clock()+90
return false
end local fhd=R.FaceHeartDemon
if fhd and lp:GetAttribute("InHeartDemonArena")==nil then
pcall(function()fhd:FireServer(tribId)end)end local wtEnter=os.clock()while state.running and os.clock()-wtEnter<12 do
touchLoopBeat()if lp:GetAttribute("InHeartDemonArena")~=nil or isInTrialOrBreakthrough()then break end
task.wait(0.2)end
if lp:GetAttribute("InHeartDemonArena")==nil and not isInTrialOrBreakthrough()then
state.replayCooldowns.HeartDemon=os.clock()+45
return false
end local wtDone=os.clock()while state.running and(lp:GetAttribute("InHeartDemonArena")~=nil or isInTrialOrBreakthrough())and os.clock()-wtDone<150 do
touchLoopBeat()task.wait(0.3)end
state.replayCounts.HeartDemon=getReplayCount("HeartDemon")+1
state.replayCooldowns.HeartDemon=os.clock()+6
return true
end
return false
end
local function runBossReplays(ignoreMaster)if not ignoreMaster and not state.autoBossReplays then return false end
if isBossReplayReady("Yanluo",ignoreMaster)then
return runSingleBossReplay("Yanluo",ignoreMaster)elseif isBossReplayReady("HeartDemon",ignoreMaster)then
return runSingleBossReplay("HeartDemon",ignoreMaster)end
return false
end
local function fmtMult(m)m=tonumber(m)or 1
if m>=1000000 then
return(string.format("%.1fM",m/1000000):gsub("%.0M$","M"))elseif m>=1000 then
return(string.format("%.1fK",m/1000):gsub("%.0K$","K"))end
return tostring(m)end
E.ensurePathWeaponReady,E.equipBestGearSet,E.fmtMult,E.gatherSpiritWood,E.getBiSProgressSummary,E.getForgeMatDeficits,E.getReplayCount,E.hasUrgentUpdate1Work=ensurePathWeaponReady,equipBestGearSet,fmtMult,gatherSpiritWood,getBiSProgressSummary,getForgeMatDeficits,getReplayCount,hasUrgentUpdate1Work
E.isFallenRiftOpenNow,E.runBossReplays,E.runFallenRiftCycle,E.runForgeMatGatherCycle,E.runForgeUpgradeCycle,E.runGhostMarketBuyer,E.runSoulCultivationCycle,E.runWinterFortuneCycle=isFallenRiftOpenNow,runBossReplays,runFallenRiftCycle,runForgeMatGatherCycle,runForgeUpgradeCycle,runGhostMarketBuyer,runSoulCultivationCycle,runWinterFortuneCycle
E.stepSoulProjection=stepSoulProjection
