local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local MANUAL_BUY_PRIORITY,PILL_BY_ID,R,Remotes,buildNavExcludes,clearFlightAttrs,diagLog,ensureCaveState,ensureFlight,equipBestManual=E.MANUAL_BUY_PRIORITY,E.PILL_BY_ID,E.R,E.Remotes,E.buildNavExcludes,E.clearFlightAttrs,E.diagLog,E.ensureCaveState,E.ensureFlight,E.equipBestManual
local firePillPause,getBreakthroughInfoCached,getChar,getSelectedPill,invalidateBreakthroughCache,isActivelyTraining,isFlightBusyOrResidual,isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough=E.firePillPause,E.getBreakthroughInfoCached,E.getChar,E.getSelectedPill,E.invalidateBreakthroughCache,E.isActivelyTraining,E.isFlightBusyOrResidual,E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough
local leaveStation,lp,pickClearApproachPos,pillMatchesStat,safeInvoke,setFlightWKey,state,syncAutoPausePills,toVec3,touchLoopBeat=E.leaveStation,E.lp,E.pickClearApproachPos,E.pillMatchesStat,E.safeInvoke,E.setFlightWKey,E.state,E.syncAutoPausePills,E.toVec3,E.touchLoopBeat
local travelTo,triggerPrompt=E.travelTo,E.triggerPrompt
local function needsManualUpgrade(mid,mState)local owned=mState and mState.ownedManuals local manuals=mState and mState.manuals
if not owned or owned[mid]or not manuals then return false end local cand=manuals[mid]if not cand or cand.merchantDisabled then return false end local cQi=tonumber(cand.baseQiMultiplier or cand.qiMultiplier)or 1
 local cPhys=tonumber(cand.basePhysiqueMultiplier or cand.physiqueMultiplier)or 1 local maxQi,maxPhys,maxHyb=1,1,1
for oid,have in pairs(owned)do local oi=have and manuals[oid]if oi then local oq=tonumber(oi.baseQiMultiplier or oi.qiMultiplier)or 1 local op=tonumber(oi.basePhysiqueMultiplier or oi.physiqueMultiplier)or 1
if oq>maxQi then maxQi=oq end
if op>maxPhys then maxPhys=op end
if oi.statType=="Hybrid"then
maxHyb=math.max(maxHyb,math.min(oq,op))end
end
end
if cand.statType=="Qi"then return cQi>math.max(maxQi,maxHyb)end
if cand.statType=="Physique"then return cPhys>math.max(maxPhys,maxHyb)end
return math.max(cQi,cPhys)>maxHyb
end
local function hasAffordableManualUpgrade()if isInTrialOrBreakthrough()then return false end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and lp.Stats.SpiritStones.Value or 0
 local nowClk=os.clock()if(state.autoBuySupplies or state.autoBuyMerchantForgeMats or state.autoGatherForgeMats)and stones>=100000 then local lastSup=state.lastMerchantSuppliesAt or 0 local resetAt=state.merchantSuppliesResetAt or 0
if(lastSup==0)or(resetAt>0 and nowClk>=resetAt and(nowClk-lastSup)>=35)or(resetAt==0 and(nowClk-lastSup)>=600)then
return true
end
end
if not state.autoManuals then return false end
if stones<25000 then return false end
if state.lastMerchantCheck==0 then return not isInCaveNow()end local needTop=state._manualNeedTopCache
if needTop==nil or nowClk-(state._manualNeedTopAt or 0)>=45 then local okM,ms=safeInvoke(R.GetManualState,5.5)if okM and type(ms)=="table"and type(ms.ownedManuals)=="table"then
needTop=false
for _,mid in ipairs(MANUAL_BUY_PRIORITY)do
if needsManualUpgrade(mid,ms)then
needTop=true
break
end
end
state._manualNeedTopCache=needTop
state._manualNeedTopAt=os.clock()elseif needTop==nil then
needTop=false
end
end
if state.autoPills and not isInCaveNow()and stones>=250000 and(nowClk-state.lastMerchantCheck>=240)and(state.lastMerchantSawTopPill~=false or nowClk>=(state.lastMerchantPillResetAt or 0))then local okI,inv=safeInvoke(R.GetPillInventory,5.5)local ownP=okI and type(inv)=="table"and inv.owned or nil
if ownP and((tonumber(ownP.FortunePill)or 0)+(tonumber(ownP.MysticPill)or 0))<2 then
return true
end
end
if not needTop then return false end
if(state.lastMerchantManualResetAt or 0)>0 and nowClk>=state.lastMerchantManualResetAt and(nowClk-state.lastMerchantCheck>=45)then
return not isInCaveNow()or stones>=1500000
end local offer=state.merchantTargetOffer
if not offer or not offer.price then return false end
if isInCaveNow()and stones<math.max(offer.price,1500000)then
return false
end
if stones>=offer.price and(nowClk-state.lastMerchantCheck>=45)then
return true
end
return false
end
local function checkMerchantForManuals(forceVisit)if lp:GetAttribute("InFallenRift")==true then return false end
if(not state.autoManuals and not state.autoBuySupplies and not state.autoBuyMerchantForgeMats and not state.autoGatherForgeMats)or isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true then return end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and lp.Stats.SpiritStones.Value or 0
if stones<20000 then return end local function getMp()
 local sh=workspace.World1:FindFirstChild("Shops")local pv=sh and sh:FindFirstChild("PillPavilion")return pv and pv.Counter:FindFirstChild("MerchantPrompt")end local mp=getMp()
 local _,_,hrp=getChar()if not hrp then return end local mpPos=(mp and mp.Parent and mp.Parent.Position)or Vector3.new(-1110,158,672)
 local near=(hrp.Position-mpPos).Magnitude<=7.5 and math.abs(hrp.Position.Y-mpPos.Y)<=5 local nowM=os.clock()local wantForgeVisit=(state.autoBuySupplies or state.autoBuyMerchantForgeMats or state.autoGatherForgeMats)and stones>=50000
and nowM>=(state.merchantSuppliesResetAt or 0)and(nowM-(state.lastMerchantSuppliesAt or 0)>=90)local wantPillVisit=state.autoPills
and stones>=500000
and nowM>=(state.lastMerchantPillResetAt or 0)and(nowM-(state.lastMerchantCheck or 0)>=180)if not near and not forceVisit and not hasAffordableManualUpgrade()and not wantForgeVisit and not wantPillVisit then
return
end local visitedMerchant=not near local merchantTripT0=os.clock()if not near then local prevMerchantStatus=state.statusText
state.statusText="Visiting Merchant for OP Manuals/Pills..."local wallEx,groundEx=buildNavExcludes()local function computeStandPos()local prefDir=(mp and mp.Parent and mp.Parent:IsA("BasePart"))and mp.Parent.CFrame.LookVector or Vector3.new(0,0,-1)return pickClearApproachPos(mpPos,4.5,wallEx,groundEx,prefDir)end local standPos=computeStandPos()if not travelTo(standPos)then
state.statusText=prevMerchantStatus
return
end
mp=getMp()if mp and mp.Parent then
mpPos=mp.Parent.Position
standPos=computeStandPos()end local _,hmM,hrpM=getChar()if isFlightBusyOrResidual(hmM,hrpM)then
ensureFlight(false)_,hmM,hrpM=getChar()end
if hrpM and((hrpM.Position-mpPos).Magnitude>8 or math.abs(hrpM.Position.Y-standPos.Y)>5)then
if(hrpM.Position-standPos).Magnitude>14 then
travelTo(standPos)_,hmM,hrpM=getChar()elseif hmM then local stW=os.clock()while state.running and hrpM and hrpM.Parent and hmM and hmM.Parent
and(hrpM.Position-mpPos).Magnitude>7.5 and os.clock()-stW<1.8 do
hmM:MoveTo(standPos)task.wait(0.05)end
if hrpM and hrpM.Parent and hmM and hmM.Parent then hmM:MoveTo(hrpM.Position)end
end
end
end
if not mp or not mp.Parent then return end local merchantWorkT0=os.clock()
 local merchantTravelSec=visitedMerchant and(merchantWorkT0-merchantTripT0)or 0
state.lastMerchantCheck=os.clock()state.lastMerchantStonesSnap=stones local ok,okSrv,rMsg,rData=safeInvoke(R.MerchantRequest,5.5,"GetState",nil,nil)local data=(type(rData)=="table"and rData)or(type(rMsg)=="table"and rMsg)if not ok or not okSrv or type(data)~="table"then
state.lastMerchantCheck=os.clock()-165
return
end local minMissing=math.huge local boughtAny=false local boughtSuppliesOrPills=false local bestMissingOffer=nil
state.lastBuyManualDebug=nil local okMS,msSnap=safeInvoke(R.GetManualState,5.5)local validMs=okMS and type(msSnap)=="table"and type(msSnap.ownedManuals)=="table"if type(data.manuals)=="table"then local byId={}local prioritySet={}for _,mid in ipairs(MANUAL_BUY_PRIORITY)do prioritySet[mid] =true end
for _,offer in ipairs(data.manuals.offers or{})do
byId[offer.id]=offer local wantThis=(validMs and needsManualUpgrade(offer.id,msSnap))or(not validMs and not offer.owned and(prioritySet[offer.id]or(tonumber(offer.physiqueMultiplier)or 1)>=1.8 or(tonumber(offer.qiMultiplier)or 1)>=1.8))if wantThis then local p=tonumber(offer.price)or math.huge
if p<minMissing and p>stones then
minMissing=p
bestMissingOffer={id=offer.id,name=tostring(offer.displayName or offer.id),price=p}end
end
end
for _,mid in ipairs(MANUAL_BUY_PRIORITY)do local offer=byId[mid]local wantBuy=offer and not offer.owned and(not validMs or needsManualUpgrade(mid,msSnap))if wantBuy then local price=tonumber(offer.price)or math.huge
if price<=stones then
task.wait(0.7)local bOk,sOk,bMsg
for tryBuy =1,3 do
bOk,sOk,bMsg=safeInvoke(R.MerchantRequest,5.5,"BuyManual",offer.id,1)if bOk and sOk then break end
if not tostring(bMsg):lower():find("slow")then break end
task.wait(0.9)end
if bOk and sOk then
stones-=price
boughtAny=true
offer.owned=true
if validMs then msSnap.ownedManuals[mid]=true end
state.statusText="Bought OP Manual: "..tostring(offer.displayName or offer.id)task.wait(0.7)else
state.lastBuyManualDebug={id=offer.id,ok=bOk,srv=sOk,msg=tostring(bMsg)}end
elseif price<minMissing then
minMissing=price
bestMissingOffer={id=offer.id,name=tostring(offer.displayName or offer.id),price=price}end
end
end
end local manualEndsIn=(type(data.manuals)=="table"and tonumber(data.manuals.endsIn))or 900
state.lastMerchantManualResetAt=os.clock()+math.max(15,manualEndsIn)+3
state.lastMerchantMinMissingCost=minMissing
state.merchantTargetOffer=bestMissingOffer
state.lastMerchantSnapshot=data.manuals and data.manuals.offers local pillOffersRaw=type(data.pills)=="table"and data.pills.offers or{}local pillEndsIn=(type(data.pills)=="table"and tonumber(data.pills.endsIn))or 300
state.lastMerchantPillResetAt=os.clock()+math.max(30,pillEndsIn)+3 local sawTopPill=false
for _,offer in ipairs(pillOffersRaw)do local oid=tostring(offer.id or "")if(oid=="FortunePill"or oid=="MysticPill")and(tonumber(offer.left)or 0)>0 then
sawTopPill=true
break
end
end
state.lastMerchantSawTopPill=sawTopPill
if state.autoPills and type(data.pills)=="table"and stones>40000 then local pillOffers={}for _,offer in ipairs(pillOffersRaw)do
table.insert(pillOffers,offer)end
table.sort(pillOffers,function(a,b)return(tonumber(a.multiplier)or 1)>(tonumber(b.multiplier)or 1)end)
 local missingTargetManual=false
if validMs then
for _,mid in ipairs(MANUAL_BUY_PRIORITY)do
if mid~="ironBody"and needsManualUpgrade(mid,msSnap)then
missingTargetManual=true
break
end
end
end local saveGoal=(minMissing<math.huge)and minMissing or 0 local savingForManual=(minMissing<1e9)or(missingTargetManual and stones<50000000)for _,offer in ipairs(pillOffers)do local mult=tonumber(offer.multiplier)or 1 local owned=tonumber(offer.owned)or 0 local left=tonumber(offer.left)or 0 local price=tonumber(offer.price)or math.huge local isWeakPill=mult<=1.5 local maxWant=(stones>=5000000 and mult>=2.0)and 8 or(savingForManual and 2 or 4)
if owned<maxWant and left>0 and not(isWeakPill and(price>20000 or savingForManual or stones>=300000))then local allowBuy=false
if not savingForManual then
allowBuy=(price*2<=stones)elseif stones>=saveGoal+price then
allowBuy=true
elseif mult>=2.0 and owned<2 and price<=stones*0.08 and stones>=150000 then
allowBuy=true
end
if allowBuy then local qty=math.min(maxWant-owned,left,math.floor(stones/math.max(price,1)))if qty>0 and not(savingForManual and saveGoal>0 and(stones-price*qty)<saveGoal and price*qty>stones*0.12)then
task.wait(0.75)local pOkB,pSrvB=safeInvoke(R.MerchantRequest,5.5,"BuyPill",offer.id,qty)if pOkB and pSrvB then
stones-=price*qty
boughtSuppliesOrPills=true
end
task.wait(0.3)end
end
end
end
end
if type(data.supplies)=="table"then
state.lastMerchantSuppliesAt=os.clock()local rst=tonumber(data.supplies.endsIn or data.supplies.resetIn or data.supplies.restockIn or data.supplies.nextResetIn)if rst and rst>10 then
state.merchantSuppliesResetAt=os.clock()+rst+3
end
end
if(state.autoBuySupplies or state.autoBuyMerchantForgeMats or state.autoGatherForgeMats)and type(data.supplies)=="table"and stones>=50000 then local buyAllSupplies=(state.autoBuySupplies==true)local wantForgeMats={SpiritSilk={prio=100,cap=9999},RefinedTemperingStone={prio=98,cap=9999},TemperingStone={prio=95,cap=9999},ImmortalMarrow={prio=92,cap=9999},PrimordialChaosOre={prio=90,cap=9999},DragonScale={prio=85,cap=9999},
SpiritWood={prio=80,cap=150},SpiritCoal={prio=75,cap=300},BeastHide={prio=65,cap=200},}local function getMatKey(offer)local rawId=tostring(offer.id or "")local stripped=rawId:gsub("^mat:","")if type(offer.material)=="string"and offer.material~=""then return offer.material end
return stripped
end local supOffers={}for _,offer in ipairs(data.supplies.offers or{})do
if type(offer)=="table"and offer.id then local cfg=wantForgeMats[getMatKey(offer)]if buyAllSupplies then
table.insert(supOffers,{offer=offer,cfg={prio=cfg and cfg.prio or 60,cap=9999999}})elseif cfg then
table.insert(supOffers,{offer=offer,cfg=cfg})end
end
end
table.sort(supOffers,function(a,b)return a.cfg.prio>b.cfg.prio end)for _,entry in ipairs(supOffers)do
 local offer,cfg=entry.offer,entry.cfg local left=tonumber(offer.left)or 0 local ownedM=tonumber(offer.owned)or 0 local price=tonumber(offer.price)or math.huge local curOk=(offer.currency==nil)or(type(offer.currency)=="string"and(offer.currency==""or offer.currency=="SpiritStones"or offer.currency=="Stones"))local needQty=buyAllSupplies and left or math.max(0,cfg.cap-ownedM)if left>0 and needQty>0 and curOk and price>0 and price<=stones then
 local maxBudget=buyAllSupplies and(stones*0.85)or(stones*0.35)local qty=math.min(left,needQty,math.floor(maxBudget/math.max(price,1)))if qty>0 then
task.wait(0.6)local bOk,sOk,bMsg
for _ =1,3 do
bOk,sOk,bMsg=safeInvoke(R.MerchantRequest,5.5,"BuyToken",offer.id,qty)if bOk and sOk then break end
if not tostring(bMsg or ""):lower():find("slow")then break end
task.wait(0.85)end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if bOk and sOk then
stones-=price*qty
boughtSuppliesOrPills=true
state.statusText=string.format("Supplies Bought %dx %s",qty,tostring(offer.displayName or offer.name or offer.id))if gD then pcall(gD,"ECON","SHOP_BUY",{shop="Supplies",id=tostring(offer.id),qty=qty,price=price*qty,cur="SpiritStones",status=state.statusText})end
task.wait(0.3)elseif gD then
pcall(gD,"ECON","SHOP_FAIL",{shop="Supplies",id=tostring(offer.id),qty=qty,msg=tostring(bMsg),status="Supplies FAIL "..tostring(offer.id)..": "..tostring(bMsg):sub(1,30)})end
end
end
end
end
if visitedMerchant then local didAnyMerchant=(boughtAny or boughtSuppliesOrPills)==true
if not didAnyMerchant then local mBackoff=os.clock()+300
state.merchantSuppliesResetAt=math.max(state.merchantSuppliesResetAt or 0,mBackoff)state.lastMerchantPillResetAt=math.max(state.lastMerchantPillResetAt or 0,mBackoff)end local gDT=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDT then local mNow=os.clock()local mTot=math.floor((mNow-merchantTripT0)*10)/10 local mTrv=math.floor(merchantTravelSec*10)/10 local mWrk=math.floor(math.max(0,mNow-merchantWorkT0)*10)/10
pcall(gDT,"PERF","TRIP_END",{where="Merchant",travelSec=mTrv,workSec=mWrk,sec=mTot,didWork=didAnyMerchant})end
end
if boughtAny then
state._manualNeedTopAt=0
equipBestManual((state.endgameStatMode=="Physique")and "Physique"or "Qi",true)else
state.statusText="Merchant checked"if visitedMerchant and not boughtSuppliesOrPills then
state.lastMerchantPillResetAt=math.max(state.lastMerchantPillResetAt or 0,os.clock()+720)local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then local elM=math.floor((os.clock()-merchantTripT0)*10)/10
pcall(gD,"PERF","WASTED_TRIP",{where="Merchant",sec=elM,status=string.format("Merchant trip (%.1fs): 0 bought",elM)})end
end
end
end
local TrialRunService=game:GetService("RunService")table.insert(state.conns,R.BreakthroughTrial.OnClientEvent:Connect(function(kind,data)if kind=="Result"or kind=="End"or kind=="Cancel"then
state.circuitTrialActive=false
state.circuitToken=nil
pcall(function()VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)end)return
end
if not state.running or not state.autoBreakthrough then return end
if kind~="Start"or type(data)~="table"or type(data.schedule)~="table"then return end
state.statusText="Solving Breakthrough Trial!"local tok={}state.circuitToken=tok
state.circuitTrialActive=true local sched=data.schedule local lead=tonumber(data.lead)or 2.6 local startAt=os.clock()+lead+0.015
task.spawn(function()local holding=false
for _,p in ipairs(sched.prompts or{})do
touchLoopBeat()if not state.running or not state.autoBreakthrough or state.circuitToken~=tok then break end
if p.kind=="tap"or p.kind=="hold"then local hitAt=startAt+p.t
while os.clock()<hitAt-0.05 and state.running and state.circuitToken==tok do
task.wait(0.02)end
while os.clock()<hitAt and state.running and state.circuitToken==tok do
TrialRunService.Heartbeat:Wait()end
if not state.running or state.circuitToken~=tok then break end
holding=true
VirtualInputManager:SendKeyEvent(true,Enum.KeyCode.Space,false,game)local relAfter=p.kind=="hold"and(tonumber(p.len)or 1.4)or 0.045 local relAt=os.clock()+relAfter
while os.clock()<relAt-0.04 and state.running and state.circuitToken==tok do
task.wait(0.02)end
while os.clock()<relAt and state.running and state.circuitToken==tok do
TrialRunService.Heartbeat:Wait()end
VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)holding=false
end
end
if holding then
VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)end
if state.circuitToken==tok then
state.circuitTrialActive=false
end
end)end))
local function setTrialBlock(trial,wantBlock)if not trial then return end
if wantBlock and not trial.blocking then
trial.blocking=true
pcall(function()R.RequestSkill:FireServer("Block","Start")end)elseif not wantBlock and trial.blocking then
trial.blocking=false
pcall(function()R.RequestSkill:FireServer("Block","Stop")end)end
end
local function clearTrialFlightAttrs()pcall(function()RunService:UnbindFromRenderStep("TocTrialFlightSteer")end)if state.activeTrial then
state.activeTrial.steerBound=nil
state.activeTrial.steerAim=nil
end
clearFlightAttrs()end
local function getTrialAttackTarget(trial)local _,_,myRoot=getChar()for _,nm in ipairs({"HeartDemon","StoneSage"})do local m=workspace:FindFirstChild(nm)if m and m:IsA("Model")then local ssi=m:FindFirstChild("ServerStandIn")local standIn=ssi and ssi:IsA("ObjectValue")and ssi.Value or nil local sHum=standIn and standIn:FindFirstChildOfClass("Humanoid")local owner=standIn and standIn:GetAttribute("SparStandInFor")if standIn then
if(owner==nil or owner==lp.UserId)and(not sHum or sHum.Health>0)then local r=m:FindFirstChild("HumanoidRootPart")or standIn:FindFirstChild("HumanoidRootPart")if r then return r end
end
elseif m:GetAttribute("LockOnTarget")==true then local r=m:FindFirstChild("HumanoidRootPart")local mHum=m:FindFirstChildOfClass("Humanoid")if r and(not mHum or mHum.Health>0)and(not myRoot or(r.Position-myRoot.Position).Magnitude<250)then
return r
end
end
end
end local sparF=workspace:FindFirstChild("SparStandIns")if sparF then
for _,d in ipairs(sparF:GetChildren())do local owner=d:GetAttribute("SparStandInFor")local hum=d:FindFirstChildOfClass("Humanoid")local r=d:FindFirstChild("HumanoidRootPart")if(owner==nil or owner==lp.UserId)and hum and hum.Health>0 and r then
return r
end
end
end local folders={workspace:FindFirstChild("ActiveTrial")}if trial and(trial.engine=="Duel"or trial.trialId=="HeartDemon")then local ms=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")if ms and ms:FindFirstChild("ActiveMobs")then table.insert(folders,ms.ActiveMobs)end
end local activeTrialF=workspace:FindFirstChild("ActiveTrial")for _,f in ipairs(folders)do
if f then
for _,d in ipairs(f:GetChildren())do local hum=d:FindFirstChildOfClass("Humanoid")local r=d:FindFirstChild("HumanoidRootPart")if hum and hum.Health>0 and r and d~=lp.Character and(not myRoot or(r.Position-myRoot.Position).Magnitude<250)then
if not trial or trial.trialId~="HeartDemon"or d.Name:find("Demon")or d:GetAttribute("IsHeartDemon")or f==activeTrialF then
return r
end
end
end
end
end
return nil
end
local function findTraverseTarget(trialId)local atFolder=workspace:FindFirstChild("ActiveTrial")if not atFolder then return nil end local _,_,hrp=getChar()if not hrp then return nil end local bestMote,bestDist=nil,math.huge
 local corePos,bflyPos,ringPos=nil,nil,nil
for _,d in ipairs(atFolder:GetDescendants())do
if d:IsA("BasePart")and(d.Transparency<1 or d.Name=="Core"or d.Name=="Butterfly"or d.Name=="Mote")then local nm=d.Name
if nm=="Mote"then local dist=(d.Position-hrp.Position).Magnitude
if dist<bestDist then
bestDist=dist
bestMote=d.Position
end
elseif nm=="Butterfly"then
bflyPos=d.Position
elseif nm=="Core"then
corePos=d.Position
elseif trialId=="GravityFormation"and(nm=="GoldRing"or nm=="JadeRing"or(d.Parent and(d.Parent.Name=="JadeRing"or d.Parent.Name=="GoldRing")))then local col=d.Color
if nm=="GoldRing"or(col and col.G>col.R)then local dist=(d.Position-hrp.Position).Magnitude
if dist<bestDist then
bestDist=dist
ringPos=d.Position
end
end
end
elseif d:IsA("Model")and trialId=="GravityFormation"and(d.Name=="JadeRing"or d.Name=="GoldRing")then local p=d:GetPivot().Position local dist=(p-hrp.Position).Magnitude
if dist>4 and dist<bestDist then
bestDist=dist
ringPos=p
end
end
end
if trialId=="GravityFormation"then return ringPos end
if trialId=="ButterflyDream"then return bflyPos or corePos end
return bestMote or corePos
end
local function evalTrialHazards(trial,hum,hrp,nowSrv)local needBlock,lookTarget,holdStill,absorbTarget,soonestAbsorb=false,nil,false,nil,math.huge local dodgeVec=Vector3.zero
for hid,h in pairs(trial.hazards)do local hAt=h.at or nowSrv local expAt=h.kind=="wave"and(hAt+(h.maxRadius or 30)/math.max(1,h.speed or 14)+0.4)or(hAt+0.58)if nowSrv>expAt then
trial.hazards[hid]=nil
elseif h.kind=="press"then
if hAt-nowSrv<=0.65 and nowSrv<=hAt+0.28 then
holdStill=true
end
elseif h.kind=="wave"then local wPos=toVec3(h.pos)if wPos and nowSrv>=hAt-0.15 then local curR=math.max(0,(nowSrv-hAt)*(h.speed or 14))local dist=Vector2.new(hrp.Position.X-wPos.X,hrp.Position.Z-wPos.Z).Magnitude
if curR<=(h.maxRadius or 30)+1 and math.abs(dist-curR)<=5.5 and hum then
hum.Jump=true
end
end
elseif h.kind=="band"then local bPos,bDir=toVec3(h.pos),toVec3(h.dir)if bPos and bDir then local fdir=Vector3.new(bDir.X,0,bDir.Z)fdir=fdir.Magnitude>0.05 and fdir.Unit or Vector3.new(0,0,-1)local rel=Vector3.new(hrp.Position.X-bPos.X,0,hrp.Position.Z-bPos.Z)local proj=rel:Dot(fdir)local perp=rel-fdir*proj local halfW=(h.width or 4)*0.5+2.5
if proj>=-2 and proj<=(h.length or 40)+2 and perp.Magnitude<halfW then local inGap=h.gap and h.gapAt and math.abs(proj-h.gapAt)<math.max(1.5,h.gap*0.45)if not inGap then
dodgeVec=dodgeVec+(perp.Magnitude>0.2 and perp.Unit or Vector3.new(-fdir.Z,0,fdir.X))end
end
end
elseif h.kind=="absorb"then local aPos=toVec3(h.pos)if aPos then
if hAt<soonestAbsorb then
soonestAbsorb=hAt
absorbTarget=aPos
end
if hAt-nowSrv<=0.65 and(hrp.Position-aPos).Magnitude<=(h.radius or 7)+2.5 then
needBlock=true
lookTarget=aPos
end
end
elseif h.kind=="shot"or h.kind=="seeker"or h.kind=="great"or h.kind=="strike"then
if hAt-nowSrv<=0.48 and nowSrv<=hAt+0.16 then
needBlock=true
lookTarget=toVec3(h.from or h.pos)end
elseif h.pos then local hPos=toVec3(h.pos)if hPos then local rad=(h.radius or 7)+3.5 local diff=Vector3.new(hrp.Position.X-hPos.X,0,hrp.Position.Z-hPos.Z)if diff.Magnitude<rad then
dodgeVec=dodgeVec+(diff.Magnitude>0.2 and diff.Unit or Vector3.new(1,0,0))end
end
end
end
return needBlock,lookTarget,holdStill,absorbTarget,dodgeVec
end
local function getPadLivePos(trial,idx)local plats=trial.layout and trial.layout.platforms local pl=plats and plats[idx]if not pl or pl.rotten then return nil,tonumber(pl and pl.r)or 3,true end local base=toVec3(pl.p)if not base then return nil,3,false end local ps=trial.padState and trial.padState[idx]if ps and ps.fallen then return nil,tonumber(pl.r)or 3,true end local nowSrv=workspace:GetServerTimeNow()
 local yOff=0
if pl.bob and pl.bob.period and pl.bob.amp then
yOff=yOff+pl.bob.amp*math.sin(nowSrv*2*math.pi/pl.bob.period+(pl.bob.phase or 0))end local sunk=false
if ps and ps.sinkAt and nowSrv>=ps.sinkAt then local sk=trial.layout.sink or{down=1,hold=3.5,up=1.2}local depth=trial.layout.sinkDepth or 9 local el=nowSrv-ps.sinkAt
if el<sk.down then
yOff=yOff-depth*(el/math.max(0.1,sk.down))sunk=true
elseif el<sk.down+sk.hold then
yOff=yOff-depth
sunk=true
elseif el<sk.down+sk.hold+sk.up then
yOff=yOff-depth*(1-(el-sk.down-sk.hold)/math.max(0.1,sk.up))if el<sk.down+sk.hold+sk.up*0.75 then sunk=true end
else
ps.sinkAt=nil
end
end
if ps and ps.crumbleAt and nowSrv>=ps.crumbleAt then
ps.fallen=true
return nil,tonumber(pl.r)or 3,true
end
return Vector3.new(base.X,base.Y+yOff,base.Z),tonumber(pl.r)or 3,sunk
end
local function stepTraversePlatforms(trial,hum,hrp)if lp:GetAttribute("IsSprinting")==true then
pcall(function()R.SetSprinting:FireServer(false)end)end
if not trial.go then
hum.WalkSpeed=16
hum:MoveTo(hrp.Position)return
end local plats=trial.layout and trial.layout.platforms
if type(plats)~="table"or #plats==0 then local dp=findTraverseTarget(trial.trialId)if dp then
hum.WalkSpeed=20
hum:MoveTo(dp)if dp.Y>hrp.Position.Y+3.5 then hum.Jump=true end
end
return
end
hum.WalkSpeed=22 local curIdx=math.clamp(trial.padIdx or 1,1,#plats)if curIdx>=#plats then local gp=getPadLivePos(trial,#plats)if gp then hum:MoveTo(gp)end
return
end local nextIdx=curIdx+1
while nextIdx<#plats do local pl=plats[nextIdx]local ps=trial.padState and trial.padState[nextIdx]if(pl and pl.rotten)or(ps and ps.fallen)then
nextIdx=nextIdx+1
else
break
end
end local curPos,curR=getPadLivePos(trial,curIdx)local nextPos,nextR,nextBad=getPadLivePos(trial,nextIdx)if not nextPos then return end local hrpPos=hrp.Position
 local flatToNext=Vector2.new(nextPos.X-hrpPos.X,nextPos.Z-hrpPos.Z).Magnitude local grounded=(hum.FloorMaterial~=Enum.Material.Air)if grounded then
trial.airJumpsOnPad=0
end local needMote=trial.moteSet and trial.moteSet[nextIdx]and not(trial.takenMotes and trial.takenMotes[nextIdx])local reachTol=needMote and math.min(1.5,math.max(1.0,nextR*0.50))or math.max(1.5,nextR*0.72)if flatToNext<=reachTol and math.abs(hrpPos.Y-nextPos.Y)<=6.5 and grounded then
trial.padIdx=nextIdx
trial.landedAt=os.clock()trial.airJumpsOnPad=0
hum:MoveTo(nextPos)return
end
if curPos and trial.moteSet and trial.moteSet[curIdx]and not(trial.takenMotes and trial.takenMotes[curIdx])and os.clock()-(trial.landedAt or 0)<0.75 then
hum:MoveTo(curPos)return
end local isHeavy=trial.gravityEpoch~=nil and workspace:GetServerTimeNow()>=trial.gravityEpoch and hum.JumpHeight<5.5 local flatToCur=curPos and Vector2.new(curPos.X-hrpPos.X,curPos.Z-hrpPos.Z).Magnitude or 99
if grounded and curPos and flatToCur<=curR+0.9 then
if os.clock()-(trial.landedAt or 0)<0.10 then
hum:MoveTo(curPos)return
end local curCrumbleSoon=trial.padState and trial.padState[curIdx]and trial.padState[curIdx].crumbleAt
and(trial.padState[curIdx].crumbleAt-workspace:GetServerTimeNow()<0.7)if not curCrumbleSoon and(nextBad or isHeavy)then
hum:MoveTo(curPos)return
end
hum:MoveTo(nextPos)local edgeTrigger=math.max(0.25,math.min(curR*0.55,curR-1.55))if flatToCur>=edgeTrigger and(flatToNext>4.0 or nextPos.Y>hrpPos.Y+0.5)then
hum.Jump=true
end
return
end
if not grounded then
if flatToNext<=1.35 then
hum:MoveTo(Vector3.new(hrpPos.X,nextPos.Y,hrpPos.Z))else
hum:MoveTo(nextPos)end local vy=hrp.AssemblyLinearVelocity.Y
if vy<6 and hrpPos.Y<=nextPos.Y+6.5 and flatToNext>nextR*0.72
and os.clock()-(trial.lastAirJumpAt or 0)>=0.36
and(trial.airJumpsOnPad or 0)<4 then
trial.lastAirJumpAt=os.clock()trial.airJumpsOnPad=(trial.airJumpsOnPad or 0)+1
task.spawn(function()VirtualInputManager:SendKeyEvent(true,Enum.KeyCode.Space,false,game)task.wait(0.05)VirtualInputManager:SendKeyEvent(false,Enum.KeyCode.Space,false,game)end)end
else
if flatToCur>curR+1.5 and flatToNext>nextR+1.5 then
for pi =1,#plats do local pp=getPadLivePos(trial,pi)local pr=tonumber(plats[pi].r)or 3
if pp and Vector2.new(pp.X-hrpPos.X,pp.Z-hrpPos.Z).Magnitude<=pr+0.8 and math.abs(hrpPos.Y-pp.Y)<=5.5 then
trial.padIdx=pi
trial.landedAt=os.clock()trial.airJumpsOnPad=0
hum:MoveTo(pp)return
end
end
end
hum:MoveTo(nextPos)if flatToNext>4.5 or nextPos.Y>hrpPos.Y+1.0 then
hum.Jump=true
end
end
end
local function getRingLivePos(ring,nowSrv)local p=toVec3(ring.p)if not p or not ring.drift then return p end local n=toVec3(ring.n)or Vector3.new(0,0,-1)
 local v1=Vector3.new(0,1,0):Cross(n)v1=v1.Magnitude>0.05 and v1.Unit or Vector3.new(1,0,0)local v2=n:Cross(v1).Unit local ang=nowSrv*ring.drift.w+ring.drift.ph
return p+(v1*math.cos(ang)+v2*math.sin(ang))*ring.drift.a
end
local function nearestOnPolyline(pts,pos)local best,bestD=nil,math.huge
for i =1,#pts-1 do local a,b=toVec3(pts[i]),toVec3(pts[i+1])if a and b then local ab=b-a local ab2=ab:Dot(ab)local u=ab2>0.01 and math.clamp((pos-a):Dot(ab)/ab2,0,1)or 0 local cp=a+ab*u local d=(pos-cp).Magnitude
if d<bestD then
bestD=d
best=cp
end
end
end
return best
end
local function computeFlightDodge(trial,pos,ourVel,fwd,distToTarget,isDirectRing,ringRadius,nowSrv)local dodgeVec=Vector3.zero
for sid,s in pairs(trial.shots)do local sFrom,sTo=toVec3(s.from),toVec3(s.to)local sAt=tonumber(s.at)or nowSrv local spd=tonumber(s.speed)or 86 local segVec=(sFrom and sTo)and(sTo-sFrom)or nil local segLen=segVec and segVec.Magnitude or 0 local expAt=s.homing and(sAt+(tonumber(s.life)or 2.6)+0.5)or(segVec and(sAt+segLen/math.max(spd,1)+0.6)or(sAt+4.5))if nowSrv>expAt then
trial.shots[sid]=nil
else local sp,sv=toVec3(s.p),toVec3(s.v)local tMin,tMax=0,0.85
if(not sp or not sv)and sFrom and segVec and segLen>0.1 then
sv=(segVec/segLen)*spd
tMin=math.max(0,sAt-nowSrv)tMax=math.min(0.95,sAt+segLen/math.max(spd,1)-nowSrv)sp=sFrom+sv*(nowSrv-sAt)end
if sp and sv and tMax>=tMin then local dv=ourVel-sv local dp=pos-sp local dv2=dv:Dot(dv)local tau=dv2>1 and math.clamp(-dp:Dot(dv)/dv2,tMin,tMax)or tMin local rel=(pos+ourVel*tau)-(sp+sv*tau)local safeR=(tonumber(s.r)or 5)+6.5
if rel.Magnitude<safeR then local away=rel-fwd*rel:Dot(fwd)if away.Magnitude<0.25 then
away=fwd:Cross(Vector3.yAxis)if away.Magnitude<0.25 then away=Vector3.xAxis end
end
dodgeVec=dodgeVec+away.Unit*math.clamp((safeR+3.5-rel.Magnitude)*2.0,8,20)end
end
end
end
if dodgeVec.Magnitude<=0.1 then return dodgeVec end
if isDirectRing and distToTarget<24 then local maxRingShift=math.max(2.0,math.min(ringRadius*0.55,4.8))if dodgeVec.Magnitude>maxRingShift then
dodgeVec=dodgeVec.Unit*maxRingShift
end
elseif dodgeVec.Magnitude>22 then
dodgeVec=dodgeVec.Unit*22
end local line=trial.layout and trial.layout.line
if type(line)=="table"and #line>=2 then local nearPt=nearestOnPolyline(line,pos+dodgeVec)local corridor=tonumber(trial.layout.corridor)or 50
if nearPt and(pos+dodgeVec-nearPt).Magnitude>corridor-14 then local inDir=nearPt-pos
inDir=inDir-fwd*inDir:Dot(fwd)if inDir.Magnitude>0.25 then
dodgeVec=inDir.Unit*math.min(dodgeVec.Magnitude,14)end
end
end
return dodgeVec
end
local function stepFlightTrial(trial,hum,hrp,nowSrv)local hasFlightSpeed=lp:GetAttribute("TrialFlightSpeed")~=nil local courseGo=trial.courseEpoch~=nil and nowSrv>=trial.courseEpoch
if not hasFlightSpeed and not courseGo then
clearTrialFlightAttrs()if hum then hum:Move(Vector3.zero,false)end
return
end
if not trial.steerBound then
trial.steerBound=true
pcall(function()RunService:UnbindFromRenderStep("TocFlightSteer")end)pcall(function()RunService:UnbindFromRenderStep("TocTrialFlightSteer")end)RunService:BindToRenderStep("TocTrialFlightSteer",Enum.RenderPriority.Camera.Value+8,function()if not trial.steerAim or not state.running or not state.autoBreakthrough
or state.activeTrial~=trial or not trial.active then
return
end
if lp:GetAttribute("Skill_Flight_Active")~=true then return end local cam=workspace.CurrentCamera
if not cam or cam.CameraType==Enum.CameraType.Scriptable then return end local cp=cam.CFrame.Position
 local sm=cam.CFrame.LookVector:Lerp(trial.steerAim,0.72)local dir=sm.Magnitude>0.01 and sm.Unit or trial.steerAim
cam.CFrame=CFrame.lookAt(cp,cp+dir)end)end local targetPos=nil local ringRadius=9.0 local isDirectRing=true local rings=trial.layout and trial.layout.rings
if type(rings)=="table"and #rings>0 then local idx=math.clamp(trial.ringIdx or 1,1,#rings)local directPos=getRingLivePos(rings[idx],nowSrv)ringRadius=tonumber(rings[idx].r)or 8.5
if directPos and(directPos-hrp.Position).Magnitude>145 and #rings>=3 then local nearIdx,nearDist=idx,math.huge
for i =1,#rings do local rp=getRingLivePos(rings[i],nowSrv)if rp then local d=(rp-hrp.Position).Magnitude
if d<nearDist then
nearDist=d
nearIdx=i
end
end
end
if math.abs(nearIdx-idx)>=2 then
isDirectRing=false
if nearDist>26 then
targetPos=getRingLivePos(rings[nearIdx],nowSrv)else local stepIdx=nearIdx>idx and(nearIdx-1)or(nearIdx+1)targetPos=getRingLivePos(rings[stepIdx],nowSrv)end
end
end
if not targetPos then targetPos=directPos end
end
if not targetPos then
targetPos=findTraverseTarget("GravityFormation")end
if not targetPos or not hum then return end local toTarget=targetPos-hrp.Position
 local distToTarget=toTarget.Magnitude local fwd=distToTarget>0.1 and toTarget.Unit or Vector3.new(0,0,-1)local ourVel=hrp.AssemblyLinearVelocity local dodgeVec=computeFlightDodge(trial,hrp.Position,ourVel,fwd,distToTarget,isDirectRing,ringRadius,nowSrv)local carrotDist=math.clamp(distToTarget,6,30)local aim=((isDirectRing and distToTarget<24)or distToTarget<=carrotDist)and(targetPos+dodgeVec)or(hrp.Position+fwd*carrotDist+dodgeVec)
 local diff=aim-hrp.Position
trial.steerAim=diff.Magnitude>0.1 and diff.Unit or fwd local flat=Vector3.new(diff.X,0,diff.Z)local flatMag=flat.Magnitude
hum:Move(flatMag>0.2 and flat.Unit or Vector3.zero,false)setFlightWKey(lp:GetAttribute("Skill_Flight_Active")==true and flatMag>0.2)local slope=diff.Y/math.max(flatMag,1)local wantUp=diff.Y>1.0 and(slope>0.12 or flatMag<14)local wantDown=(not wantUp)and diff.Y<-1.0 and(slope<-0.12 or flatMag<14)lp:SetAttribute("FlightUpHeld",wantUp and true or nil)lp:SetAttribute("FlightDownHeld",wantDown and true or nil)local cam=workspace.CurrentCamera
 local camAligned=(not cam)or cam.CFrame.LookVector:Dot(trial.steerAim)>0.65 local wantBoost=(flatMag>=8 or math.abs(diff.Y)<7)and camAligned
lp:SetAttribute("FlightBoostHeld",wantBoost and true or nil)if not hasFlightSpeed and lp:GetAttribute("Skill_Flight_Active")~=true then
hum.WalkSpeed=24
hum:MoveTo(aim)if diff.Y>3.5 then hum.Jump=true end
end
end
local DUEL_SKILL_ORDER={"PineFellingFist","BonePatriarchPalm","RiftSlash","AzureSword","DragonVeinRush","QiBallBarrage"}
local function stepDuelTrial(trial,hum,hrp,nowSrv,lastAtk)local needBlock,lookTarget,holdStill,_,dodgeVec=evalTrialHazards(trial,hum,hrp,nowSrv)local da=trial.duelAction
if da then local expAt=(da.parryCueAt or da.at or nowSrv)+0.25
if nowSrv>expAt then
trial.duelAction=nil
elseif da.parryCueAt and nowSrv>=da.parryCueAt-0.16 and nowSrv<=da.parryCueAt+0.18 then
needBlock=true
elseif da.at and not da.parryCueAt and nowSrv>=da.at-0.24 and nowSrv<=da.at+0.12 then
needBlock=true
end
end local enemy=getTrialAttackTarget(trial)local enemyPos=enemy and enemy.Position or(trial.duel and toVec3(trial.duel.position))if holdStill then
if hum then hum:MoveTo(hrp.Position)end
setTrialBlock(trial,needBlock)return lastAtk
end
if needBlock then local lt=lookTarget or enemyPos
if lt and Vector3.new(lt.X-hrp.Position.X,0,lt.Z-hrp.Position.Z).Magnitude>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(lt.X,hrp.Position.Y,lt.Z))end
if hum then hum:MoveTo(hrp.Position)end
setTrialBlock(trial,true)return lastAtk
end
setTrialBlock(trial,false)if dodgeVec.Magnitude>0.1 and hum then
hum:MoveTo(hrp.Position+dodgeVec.Unit*10)return lastAtk
end
if not enemyPos then return lastAtk end local flat=Vector3.new(enemyPos.X-hrp.Position.X,0,enemyPos.Z-hrp.Position.Z)if flat.Magnitude>5.5 and hum then
hum:MoveTo(enemyPos)elseif hum then
hum:MoveTo(hrp.Position)if flat.Magnitude>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(enemyPos.X,hrp.Position.Y,enemyPos.Z))end
end local meta=state.skillMeta
if(not meta or os.clock()-(meta.at or 0)>=30)and not trial.skillFetchPending then
trial.skillFetchPending=true
task.spawn(function()local okS,sState=safeInvoke(R.GetSkillState,5.5)if okS and type(sState)=="table"then local byId={}for _,s in ipairs(sState.skills or{})do byId[s.id] =s end
state.skillMeta={at=os.clock(),raw=sState,byId=byId,owned=sState.ownedSkills or{}}state.ownedGoldenBell=state.skillMeta.owned.GoldenBell==true
state.dashSkillId=state.skillMeta.owned.VoidStep and "VoidStep"or "QiDash"end
trial.skillFetchPending=false
end)end
if not isInSectBaseNow()and meta and meta.owned and meta.owned.QiStrengthening and lp:GetAttribute("Skill_QiStrengthening_Active")~=true
and os.clock()>=(state._actionBusyUntil or 0)and os.clock()>=((state._skillCdUntil and state._skillCdUntil["QiStrengthening"])or 0)and os.clock()-(trial.lastQiFormTry or 0)>=2.0 then
trial.lastQiFormTry=os.clock()state._actionBusyUntil=math.max(state._actionBusyUntil or 0,os.clock()+0.35)pcall(function()R.RequestSkill:FireServer("QiStrengthening","ToggleForm")end)end
if flat.Magnitude<=12 and not(trial.duel and trial.duel.blocking)and os.clock()-(trial.lastDuelSkill or 0)>=0.75 then local castFn=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.castSkill local byId=meta and meta.byId
if castFn and type(byId)=="table"then
for _,sid in ipairs(DUEL_SKILL_ORDER)do local sk=byId[sid]if sk and sk.owned and not sk.replaced then local cd=tonumber(sk.cooldown)or 0 local lastUse=state.lastSkillUse[sid]if(cd<=0 or not lastUse or(os.clock()-lastUse)>=cd)and castFn(sid,enemyPos)then
trial.lastDuelSkill=os.clock()break
end
end
end
end
end
if flat.Magnitude<=9.5 and os.clock()-lastAtk>=0.2 then
lastAtk=os.clock()state.comboIdx=(state.comboIdx%4)+1
state.swingId=state.swingId+1
R.BasicCombatAttack:FireServer(state.comboIdx,state.swingId)end
return lastAtk
end
local function seekAndAttemptTribulation(tribId)local rb=Remotes:FindFirstChild("BeginSeekingTribulation")if type(lp:GetAttribute("SeekingTribulation"))~="string"and rb and tribId then
pcall(function()rb:FireServer(tribId)end)task.wait(0.8)end local routePos=lp:GetAttribute("TribulationRoutePosition")if typeof(routePos)~="Vector3"then local tg=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("TribulationGrounds")routePos=tg and tg:GetAttribute("Ground1At")end
if typeof(routePos)=="Vector3"then
state.statusText="Heading to Tribulation Ground..."travelTo(routePos+Vector3.new(0,2,0))task.wait(0.35)local tg=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("TribulationGrounds")local pr=tg and tg:FindFirstChild("LocalTribulationPrompt",true)local inter=tg and tg:FindFirstChild("Interaction",true)if pr then
triggerPrompt(pr,Vector3.new(0,1.5,0))elseif inter and Remotes:FindFirstChild("AttemptTribulationAtGround")then
pcall(function()Remotes.AttemptTribulationAtGround:FireServer(inter)end)end
task.wait(1.2)end
end
local function stepMountainTrial(trial,hum,hrp,nowSrv,lastAtk)if trial.duel~=nil or trial.engine=="Duel"or getTrialAttackTarget(trial)~=nil then
return stepDuelTrial(trial,hum,hrp,nowSrv,lastAtk)end local atFolder=workspace:FindFirstChild("ActiveTrial")if not atFolder or not hum then return lastAtk end local mossList,wayList,peakPos={},{},nil
for _,d in ipairs(atFolder:GetDescendants())do
if d:IsA("BasePart")then local nm=d.Name
if nm:match("^Moss%d+$")then
table.insert(mossList,d)elseif nm:match("^Step%d+$")or nm:match("^Ledge%d+$")or nm:match("^Ridge%d+$")then
table.insert(wayList,{pos=Vector3.new(d.Position.X,d.Position.Y+d.Size.Y*0.5,d.Position.Z),part=d})elseif nm=="Peak"then
peakPos=Vector3.new(d.Position.X,d.Position.Y+d.Size.Y*0.5+1,d.Position.Z)elseif nm=="PeakGlow"and not peakPos then
peakPos=d.Position
end
end
end
table.sort(wayList,function(a,b)return a.pos.Y<b.pos.Y end)if peakPos then table.insert(wayList,{pos=peakPos})end local activeMoss=nil
for _,m in ipairs(mossList)do local v4=hrp.Position.Z-(m.Position.Z-0.12)local v5=math.abs(hrp.Position.X-m.Position.X)local dy=hrp.Position.Y-m.Position.Y
if v4>-0.6 and v4<3.4 and v5<=m.Size.X*0.5+0.8 and dy>=-m.Size.Y*0.5-3.4 and dy<=m.Size.Y*0.5+3.6 then
activeMoss=m
break
end
end local boulderDodgeX=0
for bid,b in pairs(trial.boulders)do
if nowSrv>(b.at or nowSrv)+8 then
trial.boulders[bid]=nil
else local bFrom,bTo=toVec3(b.from),toVec3(b.to)if bFrom and bTo then local bDir=bTo-bFrom local bLen=bDir.Magnitude
if bLen>0.1 then local unit=bDir/bLen local tHit=math.clamp((hrp.Position-bFrom):Dot(unit),0,bLen)local closest=bFrom+unit*tHit
if(hrp.Position-closest).Magnitude<(b.r or 3)+4.2 and math.abs(hrp.Position.X-closest.X)<(b.r or 3)+3.2 then
boulderDodgeX=boulderDodgeX+(hrp.Position.X>=closest.X and 1 or-1)end
end
end
end
end local inQuake=trial.quakeStart and nowSrv>=trial.quakeStart-0.35 and nowSrv<(trial.quakeEnd or 0)if inQuake then
if activeMoss and not hum.PlatformStand then
hum:Move(Vector3.new(0,0,-1),false)else
hum:Move(Vector3.zero,false)end
return lastAtk
end
if activeMoss and hum.PlatformStand then
if boulderDodgeX~=0 then
hum:Move(Vector3.new(math.sign(boulderDodgeX),0,-0.25).Unit,false)else
hum:Move(Vector3.new(0,0,-1),false)end
return lastAtk
end
if boulderDodgeX~=0 then
hum:Move(Vector3.new(math.sign(boulderDodgeX),0,0),false)return lastAtk
end local targetWp=peakPos
for _,wp in ipairs(wayList)do
if wp.pos.Y>hrp.Position.Y-1.5 and(wp.pos-hrp.Position).Magnitude>3.5 then
targetWp=wp.pos
break
end
end
if not targetWp then return lastAtk end
if targetWp.Y-hrp.Position.Y>6 then local bestMoss,bestMD=nil,math.huge
for _,m in ipairs(mossList)do local topY=m.Position.Y+m.Size.Y*0.5 local botY=m.Position.Y-m.Size.Y*0.5
if topY>=hrp.Position.Y+2 and botY<=hrp.Position.Y+8 then local d=(m.Position-hrp.Position).Magnitude
if d<bestMD then bestMD=d;bestMoss=m end
end
end
if bestMoss then local facePt=Vector3.new(bestMoss.Position.X,hrp.Position.Y,bestMoss.Position.Z+1.4)if(hrp.Position-facePt).Magnitude<=3.5 then
hum:Move(Vector3.new(0,0,-1),false)if hrp.Position.Y<bestMoss.Position.Y-bestMoss.Size.Y*0.5+3 and hum.FloorMaterial~=Enum.Material.Air then
hum.Jump=true
end
else
hum:MoveTo(facePt)if bestMoss.Position.Y-bestMoss.Size.Y*0.5>hrp.Position.Y+1.5 then hum.Jump=true end
end
return lastAtk
end
end
hum:MoveTo(targetWp)if targetWp.Y>hrp.Position.Y+1.8 then hum.Jump=true end
return lastAtk
end
local function startActiveTrialLoop(trial)task.spawn(function()local lastAttack=0
while state.running and state.autoBreakthrough and state.activeTrial==trial and trial.active do
touchLoopBeat()local now=workspace:GetServerTimeNow()local _,hum,hrp=getChar()if hrp then
if trial.trialId=="WoodenMen"then local urgentHazard=nil local soonestStrike=math.huge
for hid,h in pairs(trial.hazards)do
if now>h.at+0.15 then
trial.hazards[hid]=nil
elseif h.kind=="strike"and h.at-now<soonestStrike then
soonestStrike=h.at-now
urgentHazard=h
end
end
if urgentHazard and urgentHazard.at-now<=0.42 and now<=urgentHazard.at+0.14 then local dPos=urgentHazard.dummy and trial.dummies[urgentHazard.dummy]and trial.dummies[urgentHazard.dummy].pos
if dPos then
if hum then hum:MoveTo(hrp.Position)end local lv=Vector3.new(dPos.X-hrp.Position.X,0,dPos.Z-hrp.Position.Z)if lv.Magnitude>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(dPos.X,hrp.Position.Y,dPos.Z))end
end
setTrialBlock(trial,true)else
setTrialBlock(trial,false)local openDummy=nil
for _,d in pairs(trial.dummies)do
if not d.broken and(d.openUntil or 0)>now+0.05 then
openDummy=d
break
end
end
if openDummy and openDummy.pos then local dPos=openDummy.pos local flatDir=Vector3.new(hrp.Position.X-dPos.X,0,hrp.Position.Z-dPos.Z)local dist=flatDir.Magnitude
if dist>5.2 then local standPos=dPos+(dist>0.1 and flatDir.Unit or Vector3.new(0,0,1))*4.0
if hum then hum:MoveTo(Vector3.new(standPos.X,hrp.Position.Y,standPos.Z))end
else
if hum then hum:MoveTo(hrp.Position)end
if dist>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(dPos.X,hrp.Position.Y,dPos.Z))end
end
if dist<=7.5 and os.clock()-lastAttack>=0.16 then
lastAttack=os.clock()state.comboIdx=(state.comboIdx%4)+1
state.swingId=state.swingId+1
R.BasicCombatAttack:FireServer(state.comboIdx,state.swingId)end
elseif urgentHazard and urgentHazard.dummy and trial.dummies[urgentHazard.dummy]then local dPos=trial.dummies[urgentHazard.dummy].pos local flatDir=Vector3.new(hrp.Position.X-dPos.X,0,hrp.Position.Z-dPos.Z)local dist=flatDir.Magnitude
if dist>6.5 and hum then local standPos=dPos+(dist>0.1 and flatDir.Unit or Vector3.new(0,0,1))*4.8
hum:MoveTo(Vector3.new(standPos.X,hrp.Position.Y,standPos.Z))else
if hum then hum:MoveTo(hrp.Position)end
if dist>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(dPos.X,hrp.Position.Y,dPos.Z))end
end
end
end
elseif trial.engine=="Duel"or trial.trialId=="HeartDemon"or lp:GetAttribute("InHeartDemonArena")~=nil or trial.duel~=nil then
lastAttack=stepDuelTrial(trial,hum,hrp,now,lastAttack)elseif trial.engine=="Traverse"or trial.trialId=="SoulBirth"or trial.trialId=="ButterflyDream"or trial.trialId=="PlumPoles"then
setTrialBlock(trial,false)if hum then
stepTraversePlatforms(trial,hum,hrp)end
elseif trial.engine=="Flight"or trial.trialId=="GravityFormation"then
setTrialBlock(trial,false)stepFlightTrial(trial,hum,hrp,now)elseif trial.engine=="Mountain"or trial.trialId=="StoneSage"then
setTrialBlock(trial,false)lastAttack=stepMountainTrial(trial,hum,hrp,now,lastAttack)elseif trial.engine=="Rebirth"or trial.trialId=="HundredDeaths"then
setTrialBlock(trial,false)if hum and not isFlightBusyOrResidual(hum,hrp)and math.abs(hum.WalkSpeed-38)>0.1 then
hum.WalkSpeed=38
end local bloodTarget,bloodDist=nil,math.huge
if type(trial.bloodMotes)=="table"then
for _,bm in ipairs(trial.bloodMotes)do
if not bm.taken and typeof(bm.pos)=="Vector3"then local dist=Vector2.new(bm.pos.X-hrp.Position.X,bm.pos.Z-hrp.Position.Z).Magnitude
if dist<bloodDist then
bloodDist=dist
bloodTarget=bm.pos
end
end
end
end
if not bloodTarget then local atF=workspace:FindFirstChild("ActiveTrial")if atF then
for _,d in ipairs(atF:GetDescendants())do
if d:IsA("BasePart")and d.Parent then local nl=d.Name:lower()local isBloodMote=d.Name=="BloodMote"local pe=isBloodMote and d:FindFirstChildOfClass("ParticleEmitter")or nil local moteAlive=isBloodMote and(not pe or pe.Enabled)local isDrop=moteAlive or(d.Transparency<0.95 and(nl:find("drop",1,true)or nl:find("blood",1,true)or(d.Shape==Enum.PartType.Ball and d.Color.R>0.65 and d.Color.G<0.4)))
if isDrop and math.abs(d.Position.Y-hrp.Position.Y)<=18 then local dist=Vector2.new(d.Position.X-hrp.Position.X,d.Position.Z-hrp.Position.Z).Magnitude
if dist<bloodDist then
bloodDist=dist
bloodTarget=d.Position
end
end
end
end
end
end
if bloodTarget and hum then
hum:MoveTo(Vector3.new(bloodTarget.X,hrp.Position.Y,bloodTarget.Z))else local needBlock,lookTarget,holdStill,absorbTarget,dodgeVec=evalTrialHazards(trial,hum,hrp,now)if holdStill then
if hum then hum:MoveTo(hrp.Position)end
setTrialBlock(trial,needBlock)elseif dodgeVec.Magnitude>0.1 and hum then
hum:MoveTo(hrp.Position+dodgeVec.Unit*11)elseif absorbTarget and hum then
hum:MoveTo(absorbTarget)elseif needBlock and lookTarget then
if Vector3.new(lookTarget.X-hrp.Position.X,0,lookTarget.Z-hrp.Position.Z).Magnitude>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(lookTarget.X,hrp.Position.Y,lookTarget.Z))end
setTrialBlock(trial,true)end
end
elseif(trial.engine=="Insight"or trial.trialId=="InkWash")and not(trial.go and hum)then
setTrialBlock(trial,false)else local isIns=trial.engine=="Insight"or trial.trialId=="InkWash"local needBlock,lookTarget,holdStill,absorbTarget,dodgeVec=evalTrialHazards(trial,hum,hrp,now)if holdStill then
if hum then hum:MoveTo(hrp.Position)end
setTrialBlock(trial,needBlock)elseif needBlock then
if lookTarget and Vector3.new(lookTarget.X-hrp.Position.X,0,lookTarget.Z-hrp.Position.Z).Magnitude>0.1 then
hrp.CFrame=CFrame.lookAt(hrp.Position,Vector3.new(lookTarget.X,hrp.Position.Y,lookTarget.Z))end
setTrialBlock(trial,true)else
setTrialBlock(trial,false)if dodgeVec.Magnitude>0.1 and hum then
hum:MoveTo(hrp.Position+dodgeVec.Unit*(isIns and 10 or 11))elseif absorbTarget and hum then
hum:MoveTo(absorbTarget)elseif isIns and trial.inkTargetPhase and trial.layout and type(trial.layout.circles)=="table"then
for _,c in ipairs(trial.layout.circles)do
if c.phase==trial.inkTargetPhase and c.pos then
hum:MoveTo(toVec3(c.pos)or c.pos)break
end
end
end
end
end
end
if trial.engine=="Traverse"or trial.trialId=="SoulBirth"or trial.trialId=="ButterflyDream"or trial.trialId=="PlumPoles"or trial.engine=="Flight"or trial.trialId=="GravityFormation"or trial.engine=="Mountain"or trial.trialId=="StoneSage"then
task.wait()else
task.wait(0.05)end
end
setTrialBlock(trial,false)clearTrialFlightAttrs()end)end
table.insert(state.conns,R.ActiveTrial.OnClientEvent:Connect(function(kind,a2,a3)if kind=="Begin"and type(a3)=="table"then local moteSet={}if a3.layout and type(a3.layout.motes)=="table"then
for _,idx in ipairs(a3.layout.motes)do
moteSet[idx]=true
end
end local btModOk,btMod=pcall(function()return require(ReplicatedStorage.Modules.BreakthroughTrials)end)
 local btDef=btModOk and btMod and btMod.List and btMod.List[a3.trialId]local trial={id=a2,trialId=a3.trialId,engine=a3.engine or(btDef and btDef.engine),arena=a3.arena,layout=a3.layout or{},dummies={},hazards={},shots={},boulders={},padState={},moteSet=moteSet,takenMotes={},padIdx=1,ringIdx=1,landedAt=0,go=false,active=true,blocking=false,}if type(trial.layout.dummies)=="table"then
for i,pos in ipairs(trial.layout.dummies)do
trial.dummies[i]={index=i,pos=pos,openUntil=0,broken=false}end
end
state.activeTrial=trial
if state.running and state.autoBreakthrough then
state.statusText="Active Trial: "..tostring(a3.trialId)startActiveTrialLoop(trial)end
return
end local trial=state.activeTrial
if not trial and kind~="Ending"and kind~="Result"then local ibt=lp:GetAttribute("InBreakthroughTrial")if ibt~=nil and ibt~=false and ibt~=""then local btModOk,btMod=pcall(function()return require(ReplicatedStorage.Modules.BreakthroughTrials)end)
 local btDef=btModOk and btMod and btMod.List and btMod.List[tostring(ibt)]trial={id=a2,trialId=tostring(ibt),engine=btDef and btDef.engine,dummies={},hazards={},shots={},boulders={},padState={},moteSet={},takenMotes={},padIdx=1,ringIdx=1,landedAt=0,go=true,active=true,blocking=false,}local atFolder=workspace:FindFirstChild("ActiveTrial")if atFolder then local idx=0
for _,d in ipairs(atFolder:GetDescendants())do
if d:IsA("BasePart")and d.Name=="WingChunDummy"then
idx=idx+1
trial.dummies[idx]={index=idx,pos=d.Position,openUntil=0,broken=false}end
end
end
state.activeTrial=trial
if state.running and state.autoBreakthrough then
state.statusText="Active Trial: "..tostring(ibt)startActiveTrialLoop(trial)end
end
end
if not trial or trial.id~=a2 then return end
if kind=="Go"then
trial.go=true
trial.landedAt=os.clock()return
elseif kind=="Missed"then
return
elseif kind=="Summit"then
trial.summitReached=true
return
elseif kind=="Returned"then
trial.quakeEnd=0
return
end
if type(a3)~="table"then return end
if kind=="Hazard"then local hid=a3.id or a3.hid or tostring(os.clock())trial.hazards[hid]=a3
elseif kind=="Resolve"then
if a3.hid then trial.hazards[a3.hid]=nil end
elseif kind=="Mote"then
if a3.index then
trial.takenMotes[a3.index]=true local padForMote=trial.layout and type(trial.layout.motes)=="table"and trial.layout.motes[a3.index]if padForMote then
trial.takenMotes[padForMote]=true
end
end
elseif kind=="Sink"and a3.index then
trial.padState[a3.index]=trial.padState[a3.index]or{}trial.padState[a3.index].sinkAt=a3.at or workspace:GetServerTimeNow()elseif kind=="Crumble"and a3.index then
trial.padState[a3.index]=trial.padState[a3.index]or{}trial.padState[a3.index].crumbleAt=a3.at or workspace:GetServerTimeNow()elseif kind=="Restore"and a3.index then
trial.padState[a3.index]=nil
elseif kind=="Reached"and(a3.furthest or a3.index)then local rIdx=tonumber(a3.furthest or a3.index)or 1
if rIdx>(trial.padIdx or 1)and not(trial.moteSet and trial.moteSet[trial.padIdx]and not trial.takenMotes[trial.padIdx])then
trial.padIdx=rIdx
end
elseif kind=="Gravity"then
trial.gravityEpoch=a3.epoch or workspace:GetServerTimeNow()elseif kind=="Course"then
trial.courseEpoch=a3.epoch or workspace:GetServerTimeNow()trial.ringIdx=1
elseif kind=="Ring"then local rIdx=tonumber(a3.index)or(trial.ringIdx or 1)trial.ringIdx=rIdx+1
elseif kind=="Shot"then local sid=a3.id or tostring(os.clock())trial.shots[sid]=a3
elseif kind=="Steer"then local s=a3.id and trial.shots[a3.id]if s then
if a3.p then s.p=a3.p end
if a3.v then s.v=a3.v end
if a3.at then s.at=a3.at end
end
elseif kind=="Struck"then
if a3.id then trial.shots[a3.id]=nil end
elseif kind=="Boulder"then
trial.boulderSeq=(trial.boulderSeq or 0)+1
trial.boulders[tostring(a3.at or os.clock()).."_"..tostring(trial.boulderSeq)]=a3
elseif kind=="Quake"then local at=tonumber(a3.at)or workspace:GetServerTimeNow()trial.quakeStart=at
trial.quakeEnd=at+(tonumber(a3.dur)or 1.5)elseif kind=="Duel"then
trial.engine="Duel"trial.duel=a3
elseif kind=="DuelAction"then
trial.engine="Duel"trial.duelAction=a3
elseif kind=="DuelPhase"then
trial.duelPhase=a3.phase
elseif kind=="DuelParried"then
trial.duelAction=nil
elseif kind=="Ask"and a3.from and a3.rel then local okBT,btMod=pcall(function()return require(ReplicatedStorage.Modules.BreakthroughTrials)end)if okBT and btMod then
 local want=nil
if a3.rel=="gen"and btMod.generates then
want=btMod.generates(a3.from)elseif a3.rel=="over"and btMod.overcomes then
want=btMod.overcomes(a3.from)elseif(a3.rel=="genBy"or a3.rel=="overBy")and trial.layout and type(trial.layout.circles)=="table"then local fn=(a3.rel=="genBy")and btMod.generates or btMod.overcomes
for _,c in ipairs(trial.layout.circles)do
if fn and fn(c.phase)==a3.from then
want=c.phase
break
end
end
end
trial.inkTargetPhase=want
end
elseif kind=="Answer"then
trial.inkTargetPhase=nil
elseif kind=="Dummy"then local d=trial.dummies[a3.index]if d then
if a3.openUntil and not a3.struck then
d.openUntil=a3.openUntil
elseif a3.struck then
d.openUntil=a3.openUntil or 0
end
if a3.broken then d.broken=true end
end
elseif kind=="Shatter"and type(a3.motes)=="table"then
trial.bloodMotes={}for mi,mp in ipairs(a3.motes)do
trial.bloodMotes[mi]={pos=toVec3(mp)or mp,taken=false}end
elseif kind=="Gathered"and a3.index and trial.bloodMotes and trial.bloodMotes[a3.index]then
trial.bloodMotes[a3.index].taken=true
elseif kind=="Reform"or kind=="Dawn"then
trial.bloodMotes=nil
elseif kind=="Ending"or kind=="Result"then
trial.active=false
setTrialBlock(trial,false)clearTrialFlightAttrs()end
end))do local savedT=getgenv().__TocSavedTrial local curIbt=lp:GetAttribute("InBreakthroughTrial")if savedT and curIbt~=nil and curIbt~=false and curIbt~=""and tostring(curIbt)==tostring(savedT.trialId)then
getgenv().__TocSavedTrial=nil
savedT.active=true
savedT.blocking=false
savedT.shots=savedT.shots or{}savedT.boulders=savedT.boulders or{}if type(savedT.layout)=="table"and type(savedT.layout.motes)=="table"then
savedT.moteSet=savedT.moteSet or{}savedT.takenMotes=savedT.takenMotes or{}for mi,pi in ipairs(savedT.layout.motes)do
savedT.moteSet[pi]=true
if savedT.takenMotes[mi]then savedT.takenMotes[pi]=true end
end
end
state.activeTrial=savedT
if state.running and state.autoBreakthrough then
state.statusText="Active Trial: "..tostring(savedT.trialId)startActiveTrialLoop(savedT)end
end
end
local function ensurePillBuff(statType,force)if not state.autoPills then return end
if not force and state.autoPausePills and not isActivelyTraining()then return end
if not force and os.clock()-state.lastPillCheck<5 then return end
state.lastPillCheck=os.clock()local wanted=getSelectedPill(statType)local activeBuffs=lp:FindFirstChild("ActiveBuffs")if wanted~="Auto"then
state.pillFallbackActive=state.pillFallbackActive or{}if activeBuffs then local wb=activeBuffs:FindFirstChild(wanted)if wb and(tonumber(wb:GetAttribute("RemainingTime"))or 0)>0 then
state.pillFallbackActive[statType]=nil
if state.autoPausePills then
syncAutoPausePills()end
if wb:GetAttribute("Paused")==true and R.SetPillPaused then
if firePillPause(wanted,false)then
state.autoPausedByScript[wanted]=nil
task.wait(0.15)end
end
return
end
end local okW,invW=safeInvoke(R.GetPillInventory,5.5)if okW and type(invW)=="table"and type(invW.owned)=="table"then
state.pillInvCache=invW
state.pillInvCacheAt=os.clock()if(tonumber(invW.owned[wanted])or 0)>0 then
state.pillFallbackActive[statType]=nil
if state.autoPausePills and activeBuffs then
for _,b in ipairs(activeBuffs:GetChildren())do
if b.Name~=wanted and(tonumber(b:GetAttribute("RemainingTime"))or 0)>0 and b:GetAttribute("Paused")~=true then
if firePillPause(b.Name,true)then
state.autoPausedByScript[b.Name]=true
end
end
end
end
R.ActivatePill:FireServer(wanted)task.wait(0.2)return
end
end
if not state.pillFallbackAuto then
return
end
state.pillFallbackActive[statType]=true
elseif state.pillFallbackActive and statType then
state.pillFallbackActive[statType]=nil
end local bestPausedName,bestPausedMult=nil,-1
if activeBuffs then
for _,b in ipairs(activeBuffs:GetChildren())do local rem=tonumber(b:GetAttribute("RemainingTime"))or 1
if rem>0 and pillMatchesStat(b,statType)then
if b:GetAttribute("Paused")~=true then
return
end local m=tonumber(b:GetAttribute("Multiplier"))or 1
if m>bestPausedMult then
bestPausedMult=m
bestPausedName=b.Name
end
end
end
end
if bestPausedName and R.SetPillPaused then
if state.autoAlchemyUsePills and R.AlchemyRequest then local gA0=getgenv and getgenv().__TocEnv local pickFn0=gA0 and gA0.pickBestAlchemyPillForStat local invFn0=gA0 and gA0.invokeAlchemy
if pickFn0 and invFn0 then local okAP0,bestAP0=pcall(pickFn0,statType,bestPausedMult)if okAP0 and type(bestAP0)=="table"and bestAP0.key then local okU0=pcall(invFn0,"Use",bestAP0.key)if okU0 then
state._alchemySnapAt=0
task.wait(0.2)return
end
end
end
end
if firePillPause(bestPausedName,false)then
state.autoPausedByScript[bestPausedName]=nil
task.wait(0.15)end
return
end local ok,inv=safeInvoke(R.GetPillInventory,5.5)if not ok or type(inv)~="table"or type(inv.owned)~="table"then return end
state.pillInvCache=inv
state.pillInvCacheAt=os.clock()local qR=lp.Stats and lp.Stats:FindFirstChild("QiRealm")and lp.Stats.QiRealm.Value or 0 local pR=lp.Stats and lp.Stats:FindFirstChild("PhysiqueRealm")and lp.Stats.PhysiqueRealm.Value or 0 local useTopFirst=(math.max(qR,pR)>=3)local fortuneCount=tonumber(inv.owned.FortunePill)or 0 local saveFortune=fortuneCount<=5 and not(state.bossRecovery~=nil and math.max(qR,pR)>=8)local order
if useTopFirst then
if saveFortune then
order=statType=="Physique"and{"MysticPill","FirePill","IcePill","FortunePill"}or{"MysticPill","LightningPill","JadePill","FortunePill"}else
order=statType=="Physique"and{"FortunePill","MysticPill","FirePill","IcePill"}or{"FortunePill","MysticPill","LightningPill","JadePill"}end
else
order=statType=="Physique"and{"FirePill","IcePill","MysticPill","FortunePill"}or{"LightningPill","JadePill","MysticPill","FortunePill"}end local bestBaseMult=0
for _,pillId in ipairs(order)do
if(tonumber(inv.owned[pillId])or 0)>0 then local pd=PILL_BY_ID[pillId]local bm=pd and tonumber(pd.mult)or 1.5
if bm>bestBaseMult then bestBaseMult=bm end
end
end
if state.autoAlchemyUsePills and R.AlchemyRequest then local gA=getgenv and getgenv().__TocEnv local pickFn=gA and gA.pickBestAlchemyPillForStat local invFn=gA and gA.invokeAlchemy
if pickFn and invFn then local okAP,bestAP=pcall(pickFn,statType,math.max(1.5,bestBaseMult))if okAP and type(bestAP)=="table"and bestAP.key then local okU=pcall(invFn,"Use",bestAP.key)if okU then
state._alchemySnapAt=0
task.wait(0.2)return
end
end
end
end
for _,pillId in ipairs(order)do
if(tonumber(inv.owned[pillId])or 0)>0 then
R.ActivatePill:FireServer(pillId)task.wait(0.2)return
end
end
end
local function tryBreakthrough(pathType)if not state.autoBreakthrough then return false end local wt=os.clock()while lp:GetAttribute("TrainingType")=="RootAwakening"and os.clock()-wt<5 do
task.wait(0.2)end local ok,info=getBreakthroughInfoCached(4.0)if not ok or type(info)~="table"then return false end local entry=info[pathType]if not entry then return false end local srvNow=workspace:GetServerTimeNow()
 local prevRealm=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(pathType.."Realm")and lp.Stats[pathType.."Realm"].Value or 0
if isInTrialOrBreakthrough()then
elseif pathType=="Qi"and entry.canBreakthrough~=true and lp:GetAttribute("YanluoJudgmentReady")==true and lp:GetAttribute("YanluoJudgmentReplay")~=true and lp:GetAttribute("InYanluoArena")==nil then local w1=workspace:FindFirstChild("World1")local yanNpc=w1 and w1:FindFirstChild("NPCs")and w1.NPCs:FindFirstChild("Abyssal Bone Patriarch, Yanluo")local yPrompt=yanNpc and yanNpc:FindFirstChild("YanluoJudgmentPrompt",true)
if yPrompt or(tonumber(entry.percent)or 0)>=1 then
leaveStation()state.statusText="Facing Yanluo's Judgment..."if ensureCaveState(true)then
if travelTo(Vector3.new(-24465,517,56))then
w1=workspace:FindFirstChild("World1")yanNpc=w1 and w1:FindFirstChild("NPCs")and w1.NPCs:FindFirstChild("Abyssal Bone Patriarch, Yanluo")yPrompt=yanNpc and yanNpc:FindFirstChild("YanluoJudgmentPrompt",true)if yPrompt and yPrompt.Enabled then
triggerPrompt(yPrompt)end
end
end
end
elseif type(lp:GetAttribute("SeekingTribulation"))=="string"then
leaveStation()seekAndAttemptTribulation(lp:GetAttribute("SeekingTribulation"))elseif entry.requiresTribulation==true and entry.canAttemptTribulation==true then
if entry.cooldownEndsAt and srvNow<entry.cooldownEndsAt then return false end
leaveStation()invalidateBreakthroughCache()seekAndAttemptTribulation(entry.tribulationId or "Mahayana")elseif entry.canBreakthrough==true then
if entry.cooldownEndsAt and srvNow<entry.cooldownEndsAt then
return false
end
leaveStation()invalidateBreakthroughCache()state.statusText="Breaking through ("..pathType..")!"R.RequestBreakthrough:FireServer(pathType)else
if pathType=="Qi"and(entry.percent or 0)>=1 then
if tostring(entry.nextRealm or "")=="Loose Immortal"then local msg=tostring(entry.reason or "").." "..tostring(entry.blockedMessage or "")if msg:lower():find("law",1,true)or msg:lower():find("path",1,true)or msg:lower():find("yanluo",1,true)then
state._needLooseGate=true
end
else
state._needLooseGate=false
end
elseif pathType=="Physique"and(entry.percent or 0)>=1 and tostring(entry.nextRealm or "")=="Undying Body"then
state._needUndyingGate=true
end
return false
end local btT0=os.clock()local t=os.clock()local sawStarted=false
while os.clock()-t<240 and state.running do
touchLoopBeat()local active=isInTrialOrBreakthrough()if active then sawStarted=true end local curRealm=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(pathType.."Realm")and lp.Stats[pathType.."Realm"].Value or 0
if curRealm>prevRealm and not active then
break
end
if not active and(sawStarted or os.clock()-t>8.0)then
break
end
task.wait(0.25)end
if state.activeTrial then
state.activeTrial.active=false
setTrialBlock(state.activeTrial,false)end
clearTrialFlightAttrs()task.wait(1.0)local newRealm=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(pathType.."Realm")and lp.Stats[pathType.."Realm"].Value or 0 local btOk=newRealm>prevRealm
diagLog("PROG","BREAKTHROUGH",{target=tostring(pathType),fromLv=prevRealm,toLv=newRealm,ok=btOk,sec=math.floor((os.clock()-btT0)*10)/10,reason=btOk and "ok"or(sawStarted and "trial_failed"or "no_start"),})return btOk
end
E.checkMerchantForManuals,E.ensurePillBuff,E.hasAffordableManualUpgrade,E.tryBreakthrough=checkMerchantForManuals,ensurePillBuff,hasAffordableManualUpgrade,tryBreakthrough
