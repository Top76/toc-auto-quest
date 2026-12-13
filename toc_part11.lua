local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local R,SMITHY_ANVIL_POS,SMITHY_FURNACE_POS,autoEquipBestRelics,checkAndMendGear,checkMerchantForManuals,ensureCaveState,ensureFlight,ensureSmithyState,ensureYellowSpringsState=E.R,E.SMITHY_ANVIL_POS,E.SMITHY_FURNACE_POS,E.autoEquipBestRelics,E.checkAndMendGear,E.checkMerchantForManuals,E.ensureCaveState,E.ensureFlight,E.ensureSmithyState,E.ensureYellowSpringsState
local equipBestGearSet,fightMobs,findSmithyPrompt,getBiSProgressSummary,getChar,getMobPos,getUpdate1Snapshot,hasReadyOpBossHunt,isActivelyTraining,isCavePos=E.equipBestGearSet,E.fightMobs,E.findSmithyPrompt,E.getBiSProgressSummary,E.getChar,E.getMobPos,E.getUpdate1Snapshot,E.hasReadyOpBossHunt,E.isActivelyTraining,E.isCavePos
local isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,isYellowSpringsPos,leaveStation,lp,pickForgeSnap,playForgeWorkSession,refreshForgeSnap,runAutoMining=E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.isYellowSpringsPos,E.leaveStation,E.lp,E.pickForgeSnap,E.playForgeWorkSession,E.refreshForgeSnap,E.runAutoMining
local runForgeUpgradeCycle,safeInvoke,safeRequestStreamAround,state,touchLoopBeat,travelTo,triggerPrompt,unpackRemoteOk=E.runForgeUpgradeCycle,E.safeInvoke,E.safeRequestStreamAround,E.state,E.touchLoopBeat,E.travelTo,E.triggerPrompt,E.unpackRemoteOk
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
state.lastGhostMarketCheck=os.clock()local ok,sOk,rMsg,rData=safeInvoke(R.GhostMarketRequest,5.5,"GetState",nil,nil)local data=(type(rData)=="table"and rData)or(type(rMsg)=="table"and rMsg)if not(ok and sOk and type(data)=="table")then local msgStr=tostring(rMsg or ""):lower()if msgStr:find("far",1,true)or msgStr:find("stall",1,true)or msgStr:find("closer",1,true)or msgStr:find("near",1,true)or msgStr:find("slow",1,true)then
 local w1=workspace:FindFirstChild("World1")local gmPr=nil local gmF=w1 and w1:FindFirstChild("GhostMarket")if gmF then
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
task.wait(0.6)ok,sOk,rMsg,rData=safeInvoke(R.GhostMarketRequest,5.5,"GetState",nil,nil)data=(type(rData)=="table"and rData)or(type(rMsg)=="table"and rMsg)end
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
local function isInFallenRiftNow()if lp:GetAttribute("InFallenRift")==true then return true end local _,_,hrp=getChar()return hrp~=nil and hrp.Position.X>14000
end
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
isFallenRiftOpenNow=function()if lp:GetAttribute("FallenRiftEligible")~=true then return false end
if isInFallenRiftNow()then return true end
return getFallenRiftClockInfo().open==true
end
local function hasLiveFallenRiftBoss()local w1=workspace:FindFirstChild("World1")local am=w1 and w1:FindFirstChild("MobSpawns")and w1.MobSpawns:FindFirstChild("ActiveMobs")if not am then return false,nil end local bestPri,bestId=0,nil
for _,m in ipairs(am:GetChildren())do local mid=tostring(m:GetAttribute("MobId")or "")local pri=(mid=="AscendantBoundHeart"and 3)or(mid=="FallenImmortalAscendant"and 2)or(mid=="FallenImmortalGeneral"and 1)or 0
if pri>bestPri then local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if mh and mh.Health>0 and mp and mp.X>14000 then
bestPri=pri
bestId=mid
end
end
end
return bestPri>0,bestId
end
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
if gD then pcall(gD,"COMBAT","RIFT_ENTER",{ok=true})end
end local didWork=false local riftDeadline=os.clock()+1200 local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs
while state.running and(allowWhenPaused or state.autoQuest)and isInFallenRiftNow()and os.clock()<riftDeadline do
touchLoopBeat()local bossUp,bossId=hasLiveFallenRiftBoss()if bossUp and fightFn then
equipBestGearSet("Combat",false)pcall(autoEquipBestRelics,"DropLuck",false)local sliceEnd=os.clock()+45
fightFn({mobs={"AscendantBoundHeart","FallenImmortalAscendant","FallenImmortalGeneral"},inCave=false,ignoreGuardDanger=true,ignoreReadiness=true,targetPosition=FALLEN_RIFT_CENTER,gearSet="Combat",text="Fallen Rift Boss: "..tostring(bossId or "Fallen Immortal"),scoreFn=function(m,d)local mid=tostring(m:GetAttribute("MobId")or m.Name)local dist=tonumber(d)or 0
if mid=="AscendantBoundHeart"then return dist-20000 end
if mid=="FallenImmortalAscendant"then return dist-10000 end
if mid=="FallenImmortalGeneral"then return dist-8000 end
return dist
end,},function()if not state.running or(not allowWhenPaused and not state.autoQuest)or not isInFallenRiftNow()or os.clock()>=sliceEnd then
return true
end local stillBoss=hasLiveFallenRiftBoss()return not stillBoss
end,nil)didWork=true
else local minedChaos=false local veinsF=workspace:FindFirstChild("StudioOnly_MiningVeins")if veinsF and R.MiningRequest then local bestV,bestD=nil,math.huge local _,_,hrp=getChar()for _,v in ipairs(veinsF:GetChildren())do local tier=tonumber(v:GetAttribute("Tier"))or 0 local left=tonumber(v:GetAttribute("Left"))or 0 local pr=v:FindFirstChildWhichIsA("ProximityPrompt",true)if tier>=6 and left>0 and pr and pr.Enabled then
 local vp=v:IsA("BasePart")and v.Position or v:GetPivot().Position
if vp.X>14000 and hrp then local d=(vp-hrp.Position).Magnitude
if d<bestD then bestD=d;bestV={prompt=pr,pos=vp}end
end
end
end
if bestV then
state.statusText="Fallen Rift: Mining Primordial Chaos Ore..."if travelTo(bestV.pos+Vector3.new(0,1.5,-2.5),function()return not isInFallenRiftNow()or hasLiveFallenRiftBoss()end,true,true)and not hasLiveFallenRiftBoss()then
state._mineSession=nil
triggerPrompt(bestV.prompt)local wtM=os.clock()while os.clock()-wtM<3.0 and not state._mineSession and state.running and not hasLiveFallenRiftBoss()do task.wait(0.05)end local ms=state._mineSession
if ms and ms.session then
for sIdx =(ms.index or 1),5 do
if not state.running or ms.ended or hasLiveFallenRiftBoss()then break end
touchLoopBeat()local wt=((sIdx==(ms.index or 1))and(ms.lead or 0.9)or 1.0)+0.8
task.wait(wt)if ms.ended or hasLiveFallenRiftBoss()then break end
pcall(function()R.MiningRequest:InvokeServer("Strike",ms.session,sIdx,0.8)end)end
minedChaos=true
didWork=true
end
end
end
end
if not minedChaos and not hasLiveFallenRiftBoss()then
if fightFn then local fightEnd=os.clock()+18
fightFn({mobs=FALLEN_RIFT_MOBS,inCave=false,ignoreGuardDanger=true,ignoreReadiness=true,targetPosition=FALLEN_RIFT_CENTER,gearSet="Combat",text="Fallen Rift: Hunting Fallen Court",scoreFn=function(m,d)local mid=tostring(m:GetAttribute("MobId")or m.Name)local dist=tonumber(d)or 0
if mid=="AscendantBoundHeart"then return dist-20000 end
if mid=="FallenImmortalAscendant"then return dist-10000 end
if mid=="FallenImmortalGeneral"then return dist-8000 end
if mid=="FallenImmortalCommander"then return dist-5000 end
if mid=="FallenImmortalWarden"then return dist-3000 end
return dist-1000
end,},function()return not state.running or(not allowWhenPaused and not state.autoQuest)or not isInFallenRiftNow()or os.clock()>=fightEnd or hasLiveFallenRiftBoss()end,nil)didWork=true
else
task.wait(0.5)end
end
end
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
end
state._activeFerry={id=payload.id,pos=payload.pos,phase=payload.phase,gate=typeof(payload.gate)=="Vector3"and payload.gate or(prev and prev.id==payload.id and prev.gate or nil),wraiths=wMap,endsAt=tonumber(payload.endsAt)or(workspace:GetServerTimeNow()+120),updatedAt=os.clock(),}elseif kind=="ferryEnd"and type(payload)=="table"then
if state._activeFerry and state._activeFerry.id==payload.id then
state._activeFerry=nil
end
if tonumber(payload.gain)and tonumber(payload.gain)>0 then
state.statusText=string.format("Soul Ferried (%s): +%d Essence",tostring(payload.outcome or "ok"),tonumber(payload.gain))end
elseif kind=="wraith"and type(payload)=="table"and payload.id~=nil then
if state._activeFerry and type(state._activeFerry.wraiths)=="table"then
state._activeFerry.wraiths[payload.id]=nil
end
elseif kind=="echoes"and type(payload)=="table"then
state._soulEchoMap=state._soulEchoMap or{}for _,rid in ipairs(payload.remove or{})do
state._soulEchoMap[rid]=nil
end
for _,ec in ipairs(payload.add or{})do
if type(ec)=="table"and ec.id~=nil and typeof(ec.pos)=="Vector3"then
state._soulEchoMap[ec.id]={id=ec.id,pos=ec.pos,kind=ec.kind,exp=os.clock()+580}end
end
elseif kind=="echoHeard"and type(payload)=="table"then
if state._soulEchoMap and payload.id~=nil then
state._soulEchoMap[payload.id]=nil
end
elseif kind=="trial"and type(payload)=="table"then
state._activeSoulTrial={id=payload.id,body=typeof(payload.body)=="Vector3"and payload.body or nil,startedAt=os.clock(),}elseif kind=="trialEnd"then
state._activeSoulTrial=nil
elseif kind=="DiveStart"or(type(payload)=="table"and type(payload.thoughts)=="table")then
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
end
end))end
local SOUL_TALENT_PRIORITY={"Ferryman","KeenEars","StillSea","QuickReturn","SteadyHeart","LongCord","EyeSeeker"}
local function getSoulClockHour()local scMod=ReplicatedStorage:FindFirstChild("SoulCultivation")and ReplicatedStorage.SoulCultivation:FindFirstChild("Config")if scMod then local okC,cfg=pcall(require,scMod)if okC and type(cfg)=="table"and type(cfg.clock)=="function"then local okH,hr=pcall(cfg.clock,workspace:GetServerTimeNow())if okH and type(hr)=="number"then return hr end
end
end
return game:GetService("Lighting").ClockTime
end
local function isSoulNightNow()local hr=getSoulClockHour()return hr>=19.0 or hr<5.0
end
local function findMySoulBodyPos()local bodies=workspace:FindFirstChild("SoulBodies")if bodies then
for _,sb in ipairs(bodies:GetChildren())do
if tonumber(sb:GetAttribute("OwnerUserId"))==lp.UserId then local okP,p=pcall(function()return sb:IsA("BasePart")and sb.Position or sb:GetPivot().Position end)if okP and typeof(p)=="Vector3"then return p end
end
end
end
return nil
end
local function returnSoulToBody(bodyPos)if lp:GetAttribute("SoulProjected")~=true then return true end local bPos=findMySoulBodyPos()or bodyPos
if bPos then local _,hum,hrp=getChar()if hum and hrp then local t0=os.clock()while state.running and lp:GetAttribute("SoulProjected")==true and os.clock()-t0<8 do
touchLoopBeat()_,hum,hrp=getChar()if not hum or not hrp then break end
if(hrp.Position-bPos).Magnitude<=5.5 then
hum:MoveTo(bPos)task.wait(0.25)else
hum.WalkSpeed=math.max(hum.WalkSpeed,36)hum:MoveTo(bPos)task.wait(0.12)end
end
end
end
if lp:GetAttribute("SoulProjected")==true and R.SoulRequest then
pcall(safeInvoke,R.SoulRequest,4.5,"Return")task.wait(0.25)end
return lp:GetAttribute("SoulProjected")~=true
end
isSoulNightWorkReady=function()if not state.autoSoulCultivation or lp:GetAttribute("SoulCultivationUnlocked")~=true then return false end
if lp:GetAttribute("InFallenRift")==true then return false end local soulStage=tonumber(lp:GetAttribute("SoulStage"))or 1
 local ess=tonumber(lp:GetAttribute("SoulEssence"))or 0 local cap=tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500
if cap>0 and ess>=cap and soulStage==1 then return true end
if not isSoulNightNow()then return false end
if soulStage>=6 and cap>0 and ess>=cap then return false end local readyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0
if lp:GetAttribute("SoulProjected")~=true and workspace:GetServerTimeNow()<readyAt then return false end
return os.clock()>=(state._soulNightCooldownUntil or 0)end
local function runSoulCultivationCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoSoulCultivation)or not R.SoulCultRequest or isInTrialOrBreakthrough()then return false end
if lp:GetAttribute("SoulCultivationUnlocked")~=true or lp:GetAttribute("InFallenRift")==true then return false end local nightNow=isSoulNightNow()
 local minGap=(nightNow or lp:GetAttribute("SoulProjected")==true)and 8 or 40
if not allowWhenPaused and os.clock()-(state.lastSoulCultCheck or 0)<minGap then return false end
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
end local cap=tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500 local ess=tonumber(lp:GetAttribute("SoulEssence"))or tonumber(snap.essence)or 0 local wantNightFerry=nightNow and(soulStage<6 or ess<cap)and R.SoulRequest~=nil
if(wantNightFerry or lp:GetAttribute("SoulProjected")==true)and(allowWhenPaused or not(state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()))then local readyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0
if lp:GetAttribute("SoulProjected")~=true and workspace:GetServerTimeNow()>=readyAt then
equipBestGearSet("Soul",false)local _,_,ysHrp=getChar()if ysHrp and isYellowSpringsPos(ysHrp.Position)then
ensureYellowSpringsState(false)end
if isInCaveNow()then
ensureCaveState(false)end
if not isActivelyTraining()then local char,hum,hrp=getChar()if char and hum and hrp then
if isFlyingNow()then ensureFlight(false)end local tool=char:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering")if tool then
if tool.Parent~=char then pcall(function()hum:EquipTool(tool)end)end
pcall(function()tool:Activate()end)local wtT=os.clock()while os.clock()-wtT<2.2 and not isActivelyTraining()and state.running do
task.wait(0.1)end
end
end
end
if isActivelyTraining()then
state.statusText="Soul Cultivation: Projecting Soul (Night Ferry)..."local pOk,pRes=unpackRemoteOk(safeInvoke(R.SoulRequest,5.5,"Project"))local wtP=os.clock()while os.clock()-wtP<2.5 and lp:GetAttribute("SoulProjected")~=true and state.running do
task.wait(0.08)end
if lp:GetAttribute("SoulProjected")~=true then
state._soulNightCooldownUntil=os.clock()+30
end
else
state._soulNightCooldownUntil=os.clock()+20
end
end
if lp:GetAttribute("SoulProjected")==true then local bodyPos=findMySoulBodyPos()or(select(3,getChar())and select(3,getChar()).Position)local tether=math.max(120,(tonumber(lp:GetAttribute("SoulStageTether"))or 250)-22)local ferryEnd=os.clock()+(allowWhenPaused and 65 or 180)local function shouldStopFerry()if not state.running or(not allowWhenPaused and not state.autoQuest)then return true end
if lp:GetAttribute("SoulProjected")~=true or os.clock()>=ferryEnd then return true end
if not allowWhenPaused then
if state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then return true end
if state.autoBossHunt and hasReadyOpBossHunt and hasReadyOpBossHunt(true,false)then return true end
end local eNow=tonumber(lp:GetAttribute("SoulEssence"))or 0
if cap>0 and eNow>=cap and soulStage==1 then return true end
if not isSoulNightNow()and not state._activeFerry then return true end
return false
end local function clampToTether(pt)if not bodyPos or not pt then return pt end local dv=pt-bodyPos
if dv.Magnitude>tether then
return bodyPos+dv.Unit*tether
end
return pt
end local function moveSoulToward(goalPos)local _,hum,hrp=getChar()if not hum or not hrp or not goalPos then return 999 end local safeGoal=clampToTether(goalPos)if not isFlyingNow()then
hum.WalkSpeed=math.max(hum.WalkSpeed,38)end
hum:MoveTo(safeGoal)return(hrp.Position-safeGoal).Magnitude
end
state.statusText="Soul Ferrying: Waiting for Lost Soul (Night)..."local lastFerryInvoke=0
while not shouldStopFerry()do
touchLoopBeat()bodyPos=findMySoulBodyPos()or bodyPos local _,hum,hrp=getChar()if not hum or not hrp then break end local ferry=state._activeFerry
if ferry and(tonumber(ferry.endsAt)or 0)>workspace:GetServerTimeNow()and typeof(ferry.pos)=="Vector3"then
didAny=true
if ferry.phase=="waiting"then
state.statusText="Soul Ferrying: Approaching Lost Soul..."local distS=moveSoulToward(ferry.pos)if distS<=11.5 and os.clock()-lastFerryInvoke>=1.2 then
lastFerryInvoke=os.clock()local ferryAct=(snap.path=="Demonic")and "devour"or "guide"pcall(safeInvoke,R.SoulCultRequest,4.0,"Ferry",ferry.id,ferryAct)end
elseif ferry.phase=="guide"and typeof(ferry.gate)=="Vector3"then local nearWraithPos,nearWDist=nil,28
for _,wr in pairs(ferry.wraiths or{})do local wp=type(wr)=="table"and wr.pos or wr
if typeof(wp)=="Vector3"then local wd=(wp-ferry.pos).Magnitude
if wd<nearWDist then
nearWDist=wd
nearWraithPos=wp
end
end
end
if nearWraithPos then
state.statusText="Soul Ferrying: Banishing Wraith..."moveSoulToward(nearWraithPos)elseif(hrp.Position-ferry.pos).Magnitude>26 then
state.statusText="Soul Ferrying: Regrouping with Lost Soul..."moveSoulToward(ferry.pos)else
state.statusText="Soul Ferrying: Guiding Lost Soul to Gate (+120)..."local toGate=ferry.gate-ferry.pos local leadPt=toGate.Magnitude>14 and(ferry.pos+toGate.Unit*16)or ferry.gate
moveSoulToward(leadPt)end
elseif ferry.phase=="devour"then
state.statusText="Soul Ferrying: Catching Lost Soul..."moveSoulToward(ferry.pos)end
elseif soulStage>=2 and state._soulEchoMap then local bestEc,bestED=nil,tether local nowE=os.clock()for eid,ec in pairs(state._soulEchoMap)do
if ec.exp and ec.exp<=nowE then
state._soulEchoMap[eid]=nil
elseif bodyPos and(ec.pos-bodyPos).Magnitude<=tether then local dE=(hrp.Position-ec.pos).Magnitude
if dE<bestED then bestED=dE;bestEc=ec end
end
end
if bestEc then
state.statusText="Soul Echo: Moving to Boss Echo..."if moveSoulToward(bestEc.pos)<=9 then
pcall(safeInvoke,R.SoulCultRequest,4.0,"Echo",bestEc.id)state._soulEchoMap[bestEc.id]=nil
didAny=true
end
elseif bodyPos and(hrp.Position-bodyPos).Magnitude>35 then
moveSoulToward(bodyPos)end
else
state.statusText=string.format("Soul Ferrying: Watching Night (%d/%d Ess)...",tonumber(lp:GetAttribute("SoulEssence"))or 0,cap)if bodyPos and(hrp.Position-bodyPos).Magnitude>35 then
moveSoulToward(bodyPos)end
end
task.wait(0.12)end
state.statusText="Soul Cultivation: Returning Soul to Body..."returnSoulToBody(bodyPos)state._soulNightCooldownUntil=os.clock()+12
end
end
ess=tonumber(lp:GetAttribute("SoulEssence"))or ess
if soulStage>=6 and ess>=500 then
for _,trackId in ipairs({"QiFlow","PhysiqueFlow","RootedBody"})do local uOk,uRes=safeInvoke(R.SoulCultRequest,4.5,"BuyUpgrade",trackId)if uOk and(uRes==true or(type(uRes)=="table"and uRes.ok~=false))then
didAny=true
state.statusText="Soul Upgrade: "..trackId
task.wait(0.2)end
end
end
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
end
ess=tonumber(lp:GetAttribute("SoulEssence"))or ess
if cap>0 and ess>=cap and soulStage<6 then
if lp:GetAttribute("SoulProjected")==true then returnSoulToBody(nil)end
state._activeSoulTrial=nil local bOk,bRes=safeInvoke(R.SoulCultRequest,5.5,"Breakthrough")if bOk and(bRes==true or(type(bRes)=="table"and bRes.ok~=false))then
didAny=true
state.statusText="Soul Breakthrough: Trial Started!"local wtB=os.clock()while os.clock()-wtB<5 and not state._activeSoulTrial and state.running do
task.wait(0.15)end local tr=state._activeSoulTrial
if tr and tr.id=="SeveredCord"and typeof(tr.body)=="Vector3"then
state.statusText="Soul Breakthrough: Walking Severed Cord back to body..."local scEnd=os.clock()+88
while state.running and state._activeSoulTrial and os.clock()<scEnd do
touchLoopBeat()travelTo(tr.body,function()return not state.running or not state._activeSoulTrial or os.clock()>=scEnd
end,true,true)task.wait(0.2)end
end
end
end
return didAny
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.isFallenRiftOpenNow=isFallenRiftOpenNow
gEnv.getFallenRiftClockInfo=getFallenRiftClockInfo
gEnv.isSoulNightNow=isSoulNightNow
gEnv.isSoulNightWorkReady=isSoulNightWorkReady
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
E.ensurePathWeaponReady,E.gatherSpiritWood,E.getFallenRiftClockInfo,E.getForgeMatDeficits,E.getReplayCount,E.hasUrgentUpdate1Work,E.isBossReplayReady,E.isFallenRiftOpenNow=ensurePathWeaponReady,gatherSpiritWood,getFallenRiftClockInfo,getForgeMatDeficits,getReplayCount,hasUrgentUpdate1Work,isBossReplayReady,isFallenRiftOpenNow
E.isSoulNightNow,E.isSoulNightWorkReady,E.runFallenRiftCycle,E.runForgeMatGatherCycle,E.runGhostMarketBuyer,E.runSingleBossReplay,E.runSoulCultivationCycle,E.runWinterFortuneCycle=isSoulNightNow,isSoulNightWorkReady,runFallenRiftCycle,runForgeMatGatherCycle,runGhostMarketBuyer,runSingleBossReplay,runSoulCultivationCycle,runWinterFortuneCycle
E.stepSoulProjection=stepSoulProjection
