local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local R,SMITHY_ANVIL_POS,SMITHY_FURNACE_POS,SMITHY_PICK_POS,VEIN_ZONE_ANCHORS,autoEquipBestRelics,checkMerchantForManuals,ensureCaveState,ensureSmithyState,ensureYellowSpringsState=E.R,E.SMITHY_ANVIL_POS,E.SMITHY_FURNACE_POS,E.SMITHY_PICK_POS,E.VEIN_ZONE_ANCHORS,E.autoEquipBestRelics,E.checkMerchantForManuals,E.ensureCaveState,E.ensureSmithyState,E.ensureYellowSpringsState
local fightMobs,findSmithyPrompt,getChar,getMobPos,getUpdate1Snapshot,hasReadyOpBossHunt,isActivelyTraining,isCavePos,isInCaveNow,isInTrialOrBreakthrough=E.fightMobs,E.findSmithyPrompt,E.getChar,E.getMobPos,E.getUpdate1Snapshot,E.hasReadyOpBossHunt,E.isActivelyTraining,E.isCavePos,E.isInCaveNow,E.isInTrialOrBreakthrough
local isYellowSpringsPos,lp,pickForgeSnap,safeInvoke,safeRequestStreamAround,state,touchLoopBeat,travelTo,triggerPrompt,unpackRemoteOk=E.isYellowSpringsPos,E.lp,E.pickForgeSnap,E.safeInvoke,E.safeRequestStreamAround,E.state,E.touchLoopBeat,E.travelTo,E.triggerPrompt,E.unpackRemoteOk
local function ensureBestPickaxe()if not R.MiningRequest then return nil end local okS,ms=unpackRemoteOk(safeInvoke(R.MiningRequest,5.5,"State"))if not okS or type(ms)~="table"then return nil end
state._miningSnap=ms local owned=type(ms.owned)=="table"and ms.owned or{}local stones=tonumber(ms.stones)or 0 local jade=tonumber(ms.jade)or 0 local wantId=nil
if(state.autoBuyJadePick or state.autoBiSForge)and not owned.JadeDragon and jade>=150 then
wantId="JadeDragon"elseif not owned.ColdIron and stones>=25000 then
wantId="ColdIron"elseif not owned.ColdIron and not owned.Miner and stones>=2500 then
wantId="Miner"end
if wantId then local bOk,bState=unpackRemoteOk(safeInvoke(R.MiningRequest,5.5,"Buy",wantId))if bOk then
if type(bState)=="table"then
state._miningSnap=bState
else local okS2,ms2=unpackRemoteOk(safeInvoke(R.MiningRequest,5.5,"State"))if okS2 and type(ms2)=="table"then state._miningSnap=ms2 end
end
state.statusText="Bought Pickaxe: "..wantId
else
if ensureSmithyState(true)then
travelTo(SMITHY_PICK_POS+Vector3.new(0,1.5,3))local bOk2,bState2=unpackRemoteOk(safeInvoke(R.MiningRequest,5.5,"Buy",wantId))if bOk2 then
if type(bState2)=="table"then
state._miningSnap=bState2
else local okS2,ms2=unpackRemoteOk(safeInvoke(R.MiningRequest,5.5,"State"))if okS2 and type(ms2)=="table"then state._miningSnap=ms2 end
end
state.statusText="Bought Pickaxe: "..wantId
end
ensureSmithyState(false)end
end
end
return state._miningSnap
end
local function runAutoMining(maxVeins,wantMinTier,allowWhenPaused,wantMaxTier)if isInTrialOrBreakthrough()or not R.MiningRequest then return false end
if allowWhenPaused then state._manualU1Task=true end local function finishMine(res)if allowWhenPaused then state._manualU1Task=nil end
return res
end local mSt=ensureBestPickaxe()if not mSt or(not mSt.pick and not(mSt.owned and(mSt.owned.Miner or mSt.owned.ColdIron or mSt.owned.JadeDragon)))then
return finishMine(false)end local minTier=tonumber(wantMinTier)or 1
 local maxTier=tonumber(wantMaxTier)local coalOnlyR11=false
if not allowWhenPaused then local qRM=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and tonumber(lp.Stats.QiRealm.Value)or 0
if qRM>=11 then
coalOnlyR11=true local fSnapM=state._forgeSnap or refreshForgeSnap()local coalM=tonumber(fSnapM and fSnapM.materials and fSnapM.materials.SpiritCoal)or 0
if coalM>=80 then
return finishMine(false)end
end
end local mcMod=ReplicatedStorage:FindFirstChild("Mining")and ReplicatedStorage.Mining:FindFirstChild("MiningConfig")local okMC,MC=pcall(function()return mcMod and require(mcMod)end)
 local strikeCfg=okMC and type(MC)=="table"and MC.Strike or{Close={1.15,1.05,0.96,0.88,0.8},Between=1,Lead=0.9,Count=5}if not isInCaveNow()then
if not ensureCaveState(true)then return finishMine(false)end
end local veinsFolder=workspace:FindFirstChild("StudioOnly_MiningVeins")if not veinsFolder or #veinsFolder:GetChildren()<3 then
for _,anc in ipairs(VEIN_ZONE_ANCHORS)do
safeRequestStreamAround(anc,0.35)end
task.wait(0.2)veinsFolder=workspace:FindFirstChild("StudioOnly_MiningVeins")end
if not veinsFolder then return finishMine(false)end local minedAny,countDone,capVeins=false,0,math.max(1,tonumber(maxVeins)or 3)while state.running and(allowWhenPaused or state.autoQuest)and countDone<capVeins and not isInTrialOrBreakthrough()do
touchLoopBeat()local _,_,hrp=getChar()if not hrp then break end local bestV,bestScore=nil,-math.huge
for _,v in ipairs(veinsFolder:GetChildren())do local left=tonumber(v:GetAttribute("Left"))or 5 local tier=tonumber(v:GetAttribute("Tier"))or 1 local pr=v:FindFirstChildWhichIsA("ProximityPrompt",true)if left>0 and pr and pr.Enabled and tier>=minTier and(not maxTier or tier<=maxTier)then local vp=v:IsA("BasePart")and v.Position or v:GetPivot().Position local d=(vp-hrp.Position).Magnitude local sc=coalOnlyR11 and(-d)or(tier*500-d)
if sc>bestScore then
bestScore=sc
bestV={model=v,prompt=pr,pos=vp,tier=tier,ore=v:GetAttribute("Ore")or v.Name}end
end
end
if not bestV then break end
state.statusText=string.format("Mining [T%d] %s...",bestV.tier,tostring(bestV.ore))if not travelTo(bestV.pos+Vector3.new(0,1.5,-2.5))then break end
state._mineSession=nil
triggerPrompt(bestV.prompt)local wtS=os.clock()while os.clock()-wtS<3.5 and not state._mineSession and state.running do
task.wait(0.05)end local ms=state._mineSession
if ms and ms.session then local tIdx=ms.tier or bestV.tier local closeDt=(strikeCfg.Close and strikeCfg.Close[tIdx])or 0.96 local swingTotal=tonumber(strikeCfg.Count)or 5
for sIdx =(ms.index or 1),swingTotal do
if not state.running or ms.ended then break end
touchLoopBeat()local waitBase=(sIdx==(ms.index or 1))and(ms.lead or strikeCfg.Lead or 0.9)or(strikeCfg.Between or 1.0)local targetTime=waitBase+closeDt local tWait=os.clock()while os.clock()-tWait<targetTime and not ms.ended and state.running do
task.wait(0.02)end
if ms.ended then break end local okSt=pcall(function()return R.MiningRequest:InvokeServer("Strike",ms.session,sIdx,closeDt)end)if not okSt then break end
end
countDone+=1
minedAny=true
state.lastMiningCheck=os.clock()else
break
end
end
return finishMine(minedAny)end
local function refreshForgeSnap()if not R.ForgeRequest then return nil end local okF,t1,_,t2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"GetState"))
 local fullF=pickForgeSnap(t1,t2)if okF and fullF then
state._forgeSnap=fullF
return fullF
end
return state._forgeSnap
end
local function checkAndMendGear()if not state.autoMendWeapon or not R.ForgeRequest or isInTrialOrBreakthrough()then return false end local snap=refreshForgeSnap()
 local mendList={}if snap and type(snap.items)=="table"then
for _,it in ipairs(snap.items)do
if type(it)=="table"and(it.equipped or it.slot=="Weapon")then local ed=type(it.edge)=="table"and it.edge or nil
if it.broken then
table.insert(mendList,{uid=it.uid,mode="Repair",name=it.name or it.kind})elseif ed~=nil then local maxD=tonumber(ed.max)or 0 local curD=tonumber(ed.left)or maxD local frac=tonumber(ed.ratio)or(maxD>0 and(curD/maxD))or 1 local edgeRow=tostring(ed.row or "")if edgeRow=="Shattered"or(maxD>0 and curD<=0)or(it.equipped and frac<0.55)or(not it.equipped and frac<0.35)then
table.insert(mendList,{uid=it.uid,mode="Mend",name=it.name or it.kind})end
end
end
end
end
if #mendList==0 and not state._wearUrgent then return false end
if #mendList==0 then
state._wearUrgent=nil
return false
end
if not ensureSmithyState(true)then return false end
travelTo(SMITHY_ANVIL_POS+Vector3.new(0,1.5,2.5))for _anv =1,2 do local aChk=refreshForgeSnap()if aChk and aChk.atAnvil==true then break end local ap=findSmithyPrompt("Anvil")if ap then triggerPrompt(ap);task.wait(0.35)end
end
for _,req in ipairs(mendList)do
state.statusText=string.format("%sing %s...",req.mode,tostring(req.name))local okM=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,req.mode,req.uid))if not okM and req.mode=="Mend"then
safeInvoke(R.ForgeRequest,5.5,"Repair",req.uid)end
task.wait(0.25)end
state._wearUrgent=nil
refreshForgeSnap()ensureSmithyState(false)return #mendList>0
end
local RUNE_BY_PRESET_SLOT={Balanced={Weapon="QiGain",Helm="Damage",Body="PhysiqueGain",Bracers="ManualExp",Boots="Health"},Cultivation={Weapon="QiGain",Helm="PhysiqueGain",Body="ManualExp",Bracers="QiGain",Boots="PhysiqueGain"},Combat={Weapon="Health",Helm="Damage",Body="Guard",Bracers="Guard",Boots="Damage"},}
local function playForgeWorkSession(workTbl)if type(workTbl)~="table"or not workTbl.session or not R.ForgeRequest then return false end local fcMod=ReplicatedStorage:FindFirstChild("Forging")and ReplicatedStorage.Forging:FindFirstChild("ForgeConfig")
 local okFC,FC=pcall(function()return fcMod and require(fcMod)end)
 local W=okFC and type(FC)=="table"and FC.Work or nil local sid=workTbl.session local band=workTbl.band or{0.62,0.84}local midBand=0.5*(band[1]+band[2])local burn=tonumber(workTbl.burn)or(W and W.Heat and W.Heat.Burn)or 0.93 local needHeat=tonumber(workTbl.need)or(W and W.Heat and W.Heat.Need)or 1.4 local rise=(W and W.Heat and W.Heat.Rise)or 0.42 local fall=(W and W.Heat and W.Heat.Fall)or 0.2
 local heat=tonumber(workTbl.start)or(W and W.Heat and W.Heat.Start)or 0.12 local inBand,pumpOn,t0,lastT=0,true,os.clock(),os.clock()local trace={heatTries=0,hits=0}local function sendPump(onOff)task.spawn(function()local okP,_,pData=pcall(function()return R.ForgeRequest:InvokeServer("Pump",sid,onOff)end)if okP and type(pData)=="table"and tonumber(pData.heat)then
heat=heat+(pData.heat-heat)*0.6
end
end)end
sendPump(true)local okH,hData=false,nil
for hTry =1,5 do
trace.heatTries=hTry
while state.running and inBand<needHeat+0.08 and(os.clock()-t0)<14 do
task.wait(0.03)local nowT=os.clock()local dt=math.clamp(nowT-lastT,0.005,0.25)lastT=nowT
if okFC and FC and type(FC.heatStep)=="function"then local nH,dB=FC.heatStep(heat,pumpOn,dt,band[1],band[2],burn)heat=nH
inBand=math.max(0,inBand+dB)else
heat=math.clamp(heat+(pumpOn and rise or-fall)*dt,0,1)if heat>=band[1]and heat<=band[2]then inBand+=dt end
end local wantPump=heat<midBand
if wantPump~=pumpOn then
pumpOn=wantPump
sendPump(pumpOn)end
end
if pumpOn then pumpOn=false;sendPump(false)end
okH,hData=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Heated",sid))if okH then break end
if type(hData)=="table"and tonumber(hData.inBand)then
inBand=math.min(inBand,tonumber(hData.inBand))else
inBand=math.max(0,inBand-0.35)end
if type(hData)=="table"and tonumber(hData.heat)then
heat=tonumber(hData.heat)end
pumpOn=heat<midBand
sendPump(pumpOn)lastT=os.clock()end
trace.okH=okH
if not okH then
pcall(function()R.ForgeRequest:InvokeServer("WorkAbandon")end)getgenv().__LastForgeTrace=trace
return false
end
task.wait((W and W.Shape and W.Shape.Beat)or 0.65)local steps=(type(hData)=="table"and hData.steps)or workTbl.steps or{}local finalHitData=hData
for i,stp in ipairs(steps)do
if not state.running then break end
touchLoopBeat()local lead=(i==1)and((W and W.Shape and W.Shape.Lead)or 1.5)or((W and W.Shape and W.Shape.Between)or 0.4)local closeDt=tonumber(stp.close)or 0.96
task.wait(lead+closeDt)local okHit,hitTbl=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Hit",sid,i,closeDt))if okHit then trace.hits+=1 end
if okHit and type(hitTbl)=="table"then finalHitData=hitTbl end
end local honeSpec=(type(finalHitData)=="table"and finalHitData.hone)or workTbl.hone
if type(honeSpec)=="table"then local leadH=tonumber(honeSpec.lead)or(W and W.Hone and W.Hone.Lead)or 1.8 local durH=tonumber(honeSpec.duration)or(W and W.Hone and W.Hone.Duration)or 6 local hRise=(W and W.Hone and W.Hone.Rise)or 0.7 local hFall=(W and W.Hone and W.Hone.Fall)or 0.55 local needle=tonumber(honeSpec.start)or(W and W.Hone and W.Hone.Start)or 0.15 local hOn=true
task.wait(leadH)local hs=os.clock()task.spawn(function()pcall(function()R.ForgeRequest:InvokeServer("Hone",sid,true)end)end)while state.running and os.clock()-hs<durH do local el=os.clock()-hs local ctr=(okFC and FC and type(FC.honeCenter)=="function")and FC.honeCenter(honeSpec.spec,math.clamp(el,0,durH))or 0.5 local wantH=needle<ctr
if wantH~=hOn then
hOn=wantH local curH=hOn
task.spawn(function()pcall(function()R.ForgeRequest:InvokeServer("Hone",sid,curH)end)end)end
needle=math.clamp(needle+(hOn and hRise or-hFall)*0.05,0,1)task.wait(0.05)end local okHd,hDone=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"HoneDone",sid))trace.okHd=okHd
if type(hDone)=="table"then finalHitData=hDone end
end local qSpec=(type(finalHitData)=="table"and finalHitData.quench)or workTbl.quench
if type(qSpec)=="table"and type(qSpec.band)=="table"then local qMid=0.5*(qSpec.band[1]+qSpec.band[2])local qDt=((tonumber(qSpec.start)or 0.82)-qMid)/math.max(0.05,tonumber(qSpec.rate)or 0.16)local qLead=tonumber(qSpec.lead)or(W and W.Quench and W.Quench.Lead)or 0.9
task.wait(qLead+math.max(0.1,qDt))local qOk,qT1,_,qT2=unpackRemoteOk(safeInvoke(R.ForgeRequest,5.5,"Quench",sid,qDt))trace.qOk=qOk
getgenv().__LastForgeTrace=trace local qFull=pickForgeSnap(qT1,qT2)if qOk and qFull then state._forgeSnap=qFull end
return qOk
end
getgenv().__LastForgeTrace=trace
return okH
end
local BIS_SET_ORDER={"Fortune","Combat","Soul","Qi","Body"}
local BIS_CORE_SETS={Fortune=true,Combat=true,Soul=true}
local BIS_SLOTS={"Helm","Body","Bracers","Boots","Weapon"}
local BIS_REFINE_SLOTS_COMBAT={"Weapon","Helm","Body","Boots","Bracers"}
local QUALITY_RANK={Crude=1,Common=2,Fine=3,Superior=4,Flawless=5}
local function getQualityRank(q)return tonumber(q)or QUALITY_RANK[tostring(q or "")]or 1
end
local BIS_GEAR_SETS={Combat={Helm="Damage",Body="Guard",Bracers="Guard",Boots="Damage",Weapon="Health",minGrade=1},Fortune={Helm="Fortune",Body="Fortune",Bracers="Fortune",Boots="Fortune",Weapon="Fortune",minGrade=1},Soul={Helm="SoulEssence",Body="SoulEssence",Bracers="SoulEssence",Boots="SoulEssence",Weapon="SoulEssence",minGrade=6},Qi={Helm="ManualExp",Body="QiGain",Bracers="QiGain",Boots="QiGain",Weapon="QiGain",minGrade=1},
Body={Helm="PhysiqueGain",Body="Health",Bracers="PhysiqueGain",Boots="PhysiqueGain",Weapon="PhysiqueGain",minGrade=1},}
local BIS_SUBSTAT_EQUIV_MIN={Fortune=0.215,QiGain=0.089,PhysiqueGain=0.089,ManualExp=0.125,Health=0.105,Guard=0.085,Damage=0.095,}
local function hasSatisfiedBiSSlot(items,setKey,slotName,targetGradeIdx,gradeMap,minQual)local setDef=BIS_GEAR_SETS[setKey]if not setDef or type(items)~="table"then return false,nil,nil end local wantRune=setDef[slotName]if not wantRune then return false,nil,nil end
minQual=tonumber(minQual)or 5 local wantWepKind=(setKey=="Combat"and slotName=="Weapon")and(state.combatWeaponKind or "Sword")or nil local subMin=(wantRune~="SoulEssence")and BIS_SUBSTAT_EQUIV_MIN[wantRune]or nil
if wantRune=="Health"and slotName=="Body"then subMin=0.24 end local exactBest,subBest,subBestVal=nil,nil,-1
for _,it in ipairs(items)do
if type(it)=="table"and not it.broken and it.slot==slotName then local gNum=gradeMap[it.grade]or tonumber(it.grade)or 0 local qNum=getQualityRank(it.quality)if gNum>=targetGradeIdx and qNum>=minQual and(not wantWepKind or it.kind==wantWepKind)then
if it.rune==wantRune then
if not exactBest or(tonumber(it.refine)or 0)>(tonumber(exactBest.refine)or 0)then
exactBest=it
end
elseif subMin and type(it.stats)=="table"then local sv=tonumber(it.stats[wantRune])or 0
if sv>=subMin and sv>subBestVal then
subBestVal=sv
subBest=it
end
end
end
end
end
if exactBest then return true,exactBest,"exact"end
if subBest then return true,subBest,"substat"end
return false,nil,nil
end
local function getForgeGradeMap(FC)local map={}if type(FC)=="table"and type(FC.Grades)=="table"then
for _,g in ipairs(FC.Grades)do map[g.id] =g.index end
else
map={Mortal=1,Spirit=2,Earth=3,Heaven=4,Immortal=5,Chaos=6}end
return map
end
local function scoreItemForSet(it,setKey,gradeMap)if type(it)~="table"or not it.slot then return-1 end local setDef=BIS_GEAR_SETS[setKey]if not setDef then return-1 end local wantRune=setDef[it.slot]if not wantRune then return-1 end local g=gradeMap[it.grade]or tonumber(it.grade)or 0
 local q=getQualityRank(it.quality)local runeMatch=(it.rune==wantRune)and 1 or 0 local ref=tonumber(it.refine)or 0 local statVal=(type(it.stats)=="table"and tonumber(it.stats[wantRune]))or 0 local wepPref=0
if it.slot=="Weapon"then local wantKind=(setKey=="Combat")and(state.combatWeaponKind or "Sword")or "Dagger"if it.kind==wantKind then wepPref=40 end
end
if setKey=="Fortune"or setKey=="Qi"or setKey=="Body"or setKey=="Soul"then
return math.floor(statVal*1000000)+runeMatch*50000+g*5000+q*800+ref*100+wepPref
end
return g*100000+runeMatch*25000+q*4000+ref*300+statVal*100+wepPref
end
local function getBiSProgressSummary(snap)local s=snap or state._forgeSnap local gradeMap=getForgeGradeMap(nil)local items=(s and s.items)or{}local out={}for _,setKey in ipairs(BIS_SET_ORDER)do local done,flawless6=0,0
for _,slotName in ipairs(BIS_SLOTS)do
if hasSatisfiedBiSSlot(items,setKey,slotName,6,gradeMap,1)then
done+=1
end
if hasSatisfiedBiSSlot(items,setKey,slotName,6,gradeMap,5)then
flawless6+=1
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
 local q=getQualityRank(it.quality)local curRef=tonumber(it.refine)or 0 local isChaosFlawless=(g>=6 and q>=5)local targetRef=tonumber(targetCap)or(isChaosFlawless and 10 or((tonumber(mats.TemperingStone)or 0)>=20 and 6 or 3))local jadeFloor=tonumber(minJadeForBless)or 12
if curRef>=targetRef then return false end local didRefine=false
for _ =1,10 do
if not state.running or curRef>=targetRef then break end local jade=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("Jade")and tonumber(lp.Stats.Jade.Value)or 0 local refStones=tonumber(mats.RefinedTemperingStone)or 0 local tempStones=tonumber(mats.TemperingStone)or 0
if tempStones<=0 then break end local blessOn=false local stoneArg=nil
if curRef>=3 and curRef<7 and refStones>0 then
stoneArg="Refined"end
if curRef>=6 then
if not isChaosFlawless or not hasJadePick or jade<jadeFloor then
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
end local needsSalvage=state.autoSalvageTrash and type(snap.items)=="table"and(#snap.items>=28 or hasObsoleteSalvage)local function buildSmartRefinePlan(curSnap,curMats)local plan={}if not state.autoBiSForge or(tonumber(curMats.TemperingStone)or 0)<=0 or type(curSnap and curSnap.items)~="table"then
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
 local maxTarget=isCF and(isCore and 10 or(coreAllAt10 and 10 or 6))or(tempSt>=20 and 6 or 3)local minJade=isCore and 12 or 120
if curRef<maxTarget and(curRef<6 or(isCF and hasJadePick and curJade>=minJade))then
seenUid[bestIt.uid]=true
table.insert(plan,{item=bestIt,setKey=setKey,targetCap=maxTarget,minJade=minJade})end
end
end
end
end
end
end
return plan
end local hasRefineCand=#buildSmartRefinePlan(snap,mats)>0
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
if state.autoSalvageTrash and snap and snap.atAnvil==true and(#(snap.items or{})>=26 or hasObsoleteSalvage)then local scnt=salvageRedundantGear(snap,gradeIdxById)if scnt>0 then
didAny=true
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
didAny=true
snap=refreshForgeSnap()or state._forgeSnap
mats=(snap and snap.materials)or mats
end
end
if snap and type(snap.items)=="table"and(tonumber(mats.TemperingStone)or 0)>0 then local refPlan=buildSmartRefinePlan(snap,mats)for _,rp in ipairs(refPlan)do
if not state.running or(tonumber(mats.TemperingStone)or 0)<=0 then break end
if refineBiSItem(rp.item,hasJadePick,gradeIdxById,mats,rp.targetCap,rp.minJade)then
didAny=true
snap=refreshForgeSnap()or snap
mats=(snap and snap.materials)or mats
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
local isSoulNightWorkReady
local function hasUrgentUpdate1Work()if state.autoMendWeapon and state._wearUrgent~=nil then return true end
if state.autoBossTickets and os.clock()-(state.lastTicketCheck or 0)>=18 then return true end
if state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then return true end
if state.autoGhostMarket and workspace:GetAttribute("GhostMarketOpen")==true and os.clock()-(state.lastGhostMarketCheck or 0)>=90 then return true end
if state.autoWinterFortune and(tonumber(lp:GetAttribute("AuspiciousSnowEndsAt"))or 0)>workspace:GetServerTimeNow()then return true end
if state.autoSoulCultivation and isSoulNightWorkReady and isSoulNightWorkReady()then return true end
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
local GHOST_MARKET_BLOCKED={BloodBurningPill=true,HeavenDefyingPill=true,HeavenDeceivingCharm=true,SoulDevouringPill=true,BloodTemperingStone=true,ReplicaOfTheNight=true,InkReplicaOfTheNight=true,GhostMask=true,PorcelainGhostMask=true,BloodyLedger=true,WashYourName=true,}
local function runSoulEchoBossHunt()local w1E=workspace:FindFirstChild("World1")local amE=w1E and w1E:FindFirstChild("MobSpawns")and w1E.MobSpawns:FindFirstChild("ActiveMobs")if not amE then return false end local bestMob,bestHum,bestBm,bestBp,bestPri=nil,nil,nil,nil,0
for _,m in ipairs(amE:GetChildren())do local mid=tostring(m:GetAttribute("MobId")or "")local pri=(mid=="AzureDragon"and 4)or(mid=="BanditBossZheng"and 3)or(mid=="SwordMasterBao"and 2)or(mid=="SwordPatriarch"and 1)or 0
if pri>bestPri then local mh=m:FindFirstChildOfClass("Humanoid")local mp=m:FindFirstChild("HumanoidRootPart")and m.HumanoidRootPart.Position
if mh and mh.Health>0 and mp and mp.X<14000 and not isCavePos(mp)and m:GetAttribute("RootedInWard")~=true then
bestPri=pri;bestMob=m;bestHum=mh;bestBm=mid;bestBp=mp
end
end
end local gF=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.fightMobs
if not(bestMob and bestHum and bestBm and bestBp and gF)then return false end
state.statusText="Soul-Only (Stage 2+): Hunting "..bestBm.." for Echo..."local bEnd=os.clock()+45
pcall(gF,{mobs={bestBm},inCave=false,targetPosition=bestBp,gearSet="Combat",text="Soul Echo Boss: "..bestBm,},function()return not state.running or not state.autoQuest or not state.soulOnlyFocusMode
or not bestMob.Parent or bestHum.Health<=0 or os.clock()>=bEnd
end,nil)if not bestMob.Parent or bestHum.Health<=0 then local lastP=(bestMob.Parent and bestMob:FindFirstChild("HumanoidRootPart")and bestMob.HumanoidRootPart.Position)or bestBp
state._pendingBossEchoPos={pos=lastP,exp=os.clock()+540}state.lastSoulCultCheck=0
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
E.GHOST_MARKET_BLOCKED,E.GHOST_MARKET_DEMONIC_ESSENTIALS,E.GHOST_MARKET_SAFE_ESSENTIALS,E.checkAndMendGear,E.ensurePathWeaponReady,E.equipBestGearSet,E.gatherSpiritWood,E.getBiSProgressSummary=GHOST_MARKET_BLOCKED,GHOST_MARKET_DEMONIC_ESSENTIALS,GHOST_MARKET_SAFE_ESSENTIALS,checkAndMendGear,ensurePathWeaponReady,equipBestGearSet,gatherSpiritWood,getBiSProgressSummary
E.getForgeMatDeficits,E.getUnspentSoulTalentPoints,E.hasUrgentUpdate1Work,E.isFallenRiftOpenNow,E.isSoulNightWorkReady,E.runAutoMining,E.runForgeMatGatherCycle,E.runForgeUpgradeCycle=getForgeMatDeficits,getUnspentSoulTalentPoints,hasUrgentUpdate1Work,isFallenRiftOpenNow,isSoulNightWorkReady,runAutoMining,runForgeMatGatherCycle,runForgeUpgradeCycle
E.runSoulEchoBossHunt,E.stepSoulProjection=runSoulEchoBossHunt,stepSoulProjection
