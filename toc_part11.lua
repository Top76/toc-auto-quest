local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local R,SECT_HALL_LAND,SMITHY_FURNACE_POS,autoEquipBestRelics,buildNavExcludes,checkMerchantForManuals,ensureCaveState,ensureFlight,ensureSmithyState,ensureYellowSpringsState=E.R,E.SECT_HALL_LAND,E.SMITHY_FURNACE_POS,E.autoEquipBestRelics,E.buildNavExcludes,E.checkMerchantForManuals,E.ensureCaveState,E.ensureFlight,E.ensureSmithyState,E.ensureYellowSpringsState
local equipBestGearSet,farmBeastHide,farmSpiritSilk,findSmithyPrompt,gatherSpiritWood,getChar,getForgeMatDeficits,getMobPos,hasFlightClearance,hasUrgentUpdate1Work=E.equipBestGearSet,E.farmBeastHide,E.farmSpiritSilk,E.findSmithyPrompt,E.gatherSpiritWood,E.getChar,E.getForgeMatDeficits,E.getMobPos,E.hasFlightClearance,E.hasUrgentUpdate1Work
local isActivelyTraining,isCavePos,isFallenRiftOpenNow,isFlyingNow,isInCaveNow,isInSmithyNow,isInTrialOrBreakthrough,isInsideSectHall,isSoulNightWorkReady,isYellowSpringsPos=E.isActivelyTraining,E.isCavePos,E.isFallenRiftOpenNow,E.isFlyingNow,E.isInCaveNow,E.isInSmithyNow,E.isInTrialOrBreakthrough,E.isInsideSectHall,E.isSoulNightWorkReady,E.isYellowSpringsPos
local leaveStation,lp,rayFloor,refreshForgeSnap,runAutoMining,runForgeUpgradeCycle,safeInvoke,setCombatAirAim,sphereCollidable,state=E.leaveStation,E.lp,E.rayFloor,E.refreshForgeSnap,E.runAutoMining,E.runForgeUpgradeCycle,E.safeInvoke,E.setCombatAirAim,E.sphereCollidable,E.state
local stepCombatAirSteer,touchLoopBeat,travelTo,triggerPrompt,unpackRemoteOk=E.stepCombatAirSteer,E.touchLoopBeat,E.travelTo,E.triggerPrompt,E.unpackRemoteOk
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
end local ok,sOk,rMsg,rData=safeInvoke(R.GhostMarketRequest,5.5,"GetState",nil,nil)local data=(type(rData)=="table"and rData)or(type(rMsg)=="table"and rMsg)if not(ok and sOk and type(data)=="table")then local msgStr=tostring(rMsg or ""):lower()if msgStr:find("far",1,true)or msgStr:find("stall",1,true)or msgStr:find("closer",1,true)or msgStr:find("near",1,true)or msgStr:find("slow",1,true)then
if travelToGhostStall()then
ok,sOk,rMsg,rData=safeInvoke(R.GhostMarketRequest,5.5,"GetState",nil,nil)data=(type(rData)=="table"and rData)or(type(rMsg)=="table"and rMsg)end
end
end
if not(ok and sOk and type(data)=="table")then return false end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and tonumber(lp.Stats.SpiritStones.Value)or 0
 local allowDemonic=(state.ghostMarketAllowDemonic==true)local boughtAny=false local walkedToStall=false local offers={}local offerBuckets={type(data.forbidden)=="table"and data.forbidden.offers or nil,type(data.curios)=="table"and data.curios.offers or nil,data.offers,}for _,bucket in ipairs(offerBuckets)do
if type(bucket)=="table"then
for _,o in ipairs(bucket)do
if type(o)=="table"and o.id and o.sell~=true and tostring(o.action or "Buy")=="Buy"and not GHOST_MARKET_BLOCKED[o.id]then local cur=tostring(o.currency or "")local curLo=cur:lower()local isSpiritStones=(cur=="SpiritStones"or cur=="Stones"or curLo:find("stone",1,true)~=nil)and(curLo:find("jade",1,true)==nil)local prio=GHOST_MARKET_SAFE_ESSENTIALS[o.id]or(allowDemonic and GHOST_MARKET_DEMONIC_ESSENTIALS[o.id])or nil
if isSpiritStones and prio then
table.insert(offers,{o=o,prio=prio})end
end
end
end
end
table.sort(offers,function(a,b)return a.prio>b.prio end)for _,entry in ipairs(offers)do
 local o=entry.o local left=tonumber(o.left)or 0 local price=tonumber(o.price)or math.huge
if left>0 and not o.blocked and price>0 and price<=stones then local buyQty=math.min(left,math.floor(stones/price))if buyQty>0 then local actName=o.action or "Buy"local bOk,bSrv,bMsg=safeInvoke(R.GhostMarketRequest,5.5,actName,o.id,buyQty)if not(bOk and bSrv)and not walkedToStall then local bm=tostring(bMsg or ""):lower()if bm:find("far",1,true)or bm:find("stall",1,true)or bm:find("closer",1,true)or bm:find("near",1,true)then
walkedToStall=travelToGhostStall()if walkedToStall then
bOk,bSrv,bMsg=safeInvoke(R.GhostMarketRequest,5.5,actName,o.id,buyQty)end
end
end
if bOk and bSrv then
stones-=price*buyQty
boughtAny=true
state.statusText=string.format("Ghost Market: Bought %dx %s",buyQty,tostring(o.displayName or o.name or o.id))task.wait(0.35)elseif buyQty>1 then
for _ =1,buyQty do
if stones<price then break end local b1Ok,b1Srv=safeInvoke(R.GhostMarketRequest,5.5,actName,o.id,1)if b1Ok and b1Srv then
stones-=price
boughtAny=true
state.statusText="Ghost Market: Bought "..tostring(o.displayName or o.name or o.id)task.wait(0.3)else
break
end
end
end
end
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
end local didWork=false local riftDeadline=os.clock()+1200 local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs local ascSeenAliveAt=0
while state.running and(allowWhenPaused or state.autoQuest)and isInFallenRiftNow()and os.clock()<riftDeadline do
touchLoopBeat()local bossUp,bossId=hasLiveFallenRiftBoss()if bossUp and(bossId=="FallenImmortalAscendant"or bossId=="AscendantBoundHeart")then
ascSeenAliveAt=os.clock()end
if not state.fallenRiftStayAfterBoss and isFallenRiftAllBossesDead()then
if ascSeenAliveAt>0 and(os.clock()-ascSeenAliveAt)<9.0 then
state.statusText="Fallen Rift: Waiting Ascendant harvest drop..."local hEnd=ascSeenAliveAt+9.0
while state.running and(allowWhenPaused or state.autoQuest)and isInFallenRiftNow()and os.clock()<hEnd do
touchLoopBeat()task.wait(0.25)end
end local curOpens=tonumber(workspace:GetAttribute("FallenRiftOpensAt"))or 0
if curOpens>0 then state._fallenRiftClearedOpensAt=curOpens end
if leaveFallenRiftNow(allowWhenPaused)then
didWork=true
break
end
end
if bossUp and fightFn then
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
state.statusText="Fallen Rift: Mining Primordial Chaos Ore..."if travelTo(bestV.pos+Vector3.new(0,1.5,-2.5),function()return not isInFallenRiftNow()or hasLiveFallenRiftBoss()or(not state.fallenRiftStayAfterBoss and isFallenRiftAllBossesDead())end,true,true)and not hasLiveFallenRiftBoss()and(state.fallenRiftStayAfterBoss or not isFallenRiftAllBossesDead())then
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
end,},function()return not state.running or(not allowWhenPaused and not state.autoQuest)or not isInFallenRiftNow()or os.clock()>=fightEnd or hasLiveFallenRiftBoss()or(not state.fallenRiftStayAfterBoss and isFallenRiftAllBossesDead())end,nil)didWork=true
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
end local isNewFerry=(not prev)or(prev.id~=payload.id)state._activeFerry={id=payload.id,pos=payload.pos,phase=payload.phase,gate=typeof(payload.gate)=="Vector3"and payload.gate or(prev and prev.id==payload.id and prev.gate or nil),wraiths=wMap,endsAt=tonumber(payload.endsAt)or(workspace:GetServerTimeNow()+120),startedAt=(not isNewFerry and prev.startedAt)or os.clock(),updatedAt=os.clock(),}if isNewFerry then local _,_,sHrp=getChar()
 local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SOUL","SOUL_FERRY_START",{id=tostring(payload.id),dist=(sHrp and typeof(payload.pos)=="Vector3")and math.floor((payload.pos-sHrp.Position).Magnitude)or-1,target=payload.pos,})end
end
elseif kind=="ferryEnd"and type(payload)=="table"then local prevF=state._activeFerry local durSec=(prevF and prevF.id==payload.id and prevF.startedAt)and(math.floor((os.clock()-prevF.startedAt)*10)/10)or-1
if prevF and prevF.id==payload.id then
state._activeFerry=nil
end local gainNum=tonumber(payload.gain)or 0 local outStr=tostring(payload.outcome or "unknown")local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SOUL","SOUL_FERRY_END",{id=tostring(payload.id or ""),outcome=outStr,gain=gainNum,sec=durSec,status=string.format("%s (+%d in %.1fs)",outStr,gainNum,durSec>=0 and durSec or 0),})end
if gainNum>0 then
state.statusText=string.format("Soul Ferried (%s): +%d Essence",outStr,gainNum)end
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
elseif kind=="dive"or kind=="DiveStart"or(type(payload)=="table"and type(payload.thoughts)=="table")then
state._soulDiveSession=payload
if state.autoSoulCultivation and R.SoulCultRequest and type(payload)=="table"and type(payload.thoughts)=="table"then local startedAt=tonumber(payload.startedAt)or workspace:GetServerTimeNow()for _,th in ipairs(payload.thoughts)do
if type(th)=="table"and th.id~=nil and not th.dark then local tid=th.id local spawnWait=math.max(0.10,(startedAt+(tonumber(th.at)or 0))-workspace:GetServerTimeNow()+0.16)task.delay(spawnWait,function()if state.running and state._soulDiveSession~=nil then
pcall(function()R.SoulCultRequest:InvokeServer("DiveCatch",tid)end)end
end)end
end
end
elseif kind=="diveEnd"or kind=="DiveEnd"then
state._soulDiveSession=nil
elseif kind=="gaze"and type(payload)=="table"and typeof(payload.pos)=="Vector3"then
state._activeSoulGaze={pos=payload.pos,radius=tonumber(payload.radius)or 40,endsAt=tonumber(ReplicatedStorage:GetAttribute("SoulGazeEndsAt"))or(workspace:GetServerTimeNow()+120),}elseif kind=="gazeEnd"then
state._activeSoulGaze=nil
elseif kind=="Thought"and type(payload)=="table"and payload.id~=nil and not payload.dark then
if state.autoSoulCultivation and R.SoulCultRequest then
task.delay(0.08,function()if state.running then pcall(function()R.SoulCultRequest:InvokeServer("DiveCatch",payload.id)end)end
end)end
elseif kind=="court"or kind=="CourtCue"or kind=="Court"then
if state.autoSoulCultivation and R.SoulCultRequest then
task.delay(0.05,function()if state.running then pcall(function()R.SoulCultRequest:InvokeServer("CourtPress")end)end
end)end
elseif(kind=="furnace"or kind=="Furnace")and type(payload)=="table"then
if state.autoSoulCultivation and R.SoulCultRequest then local heatV=tonumber(payload.heat or payload.pos or payload.value or 0.5)or 0.5 local lowV=tonumber(payload.low)local highV=tonumber(payload.high)local midV=(lowV and highV)and((lowV+highV)*0.5)or(tonumber(payload.center or payload.target or 0.5)or 0.5)pcall(function()R.SoulCultRequest:InvokeServer("FurnaceHold",heatV<midV)end)end
end
end))end
local SOUL_TALENT_PRIORITY={"Ferryman","KeenEars","StillSea","QuickReturn","LongCord","EyeSeeker","SteadyHeart"}
local SOUL_OPEN_PLAIN=Vector3.new(-1290,101,20)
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
local function returnSoulToBody(bodyPos)setCombatAirAim(nil)if lp:GetAttribute("SoulProjected")~=true then return true end local retStart=os.clock()
 local bPos=findMySoulBodyPos()or bodyPos
if bPos then local _,hum,hrp=getChar()if hum and hrp then local gEx=buildNavExcludes()local t0=os.clock()local lastP,stillAt=hrp.Position,t0
while state.running and lp:GetAttribute("SoulProjected")==true and os.clock()-t0<12 do
touchLoopBeat()_,hum,hrp=getChar()if not hum or not hrp then break end
bPos=findMySoulBodyPos()or bPos local dv=bPos-hrp.Position local d3=dv.Magnitude local vGap=math.abs(dv.Y)if(hrp.Position-lastP).Magnitude>=2.2 then
lastP=hrp.Position
stillAt=os.clock()end local stuck=d3>6 and(os.clock()-stillAt>=0.7)local blocked=d3>5 and sphereCollidable(hrp.Position+Vector3.new(0,2,0),dv.Unit*math.min(d3,36),1.35,gEx)if stuck then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SOUL","SOUL_STUCK",{phase="return",dist=math.floor(d3),target=bPos,status="Soul Return stuck",})end
end
if d3<=10.5 and not blocked and vGap<=4.5 then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
hum.WalkSpeed=math.max(hum.WalkSpeed,40)hum:MoveTo(bPos)task.wait(0.1)elseif state.autoFlight and(d3>12 or vGap>4.0 or blocked or stuck or isFlyingNow())then
if not isFlyingNow()then ensureFlight(true)end
if isFlyingNow()then local steerPt=bPos+Vector3.new(0,2.2,0)if bPos.Y-hrp.Position.Y>6 then
steerPt=Vector3.new(hrp.Position.X-dv.Unit.X*4,bPos.Y+12,hrp.Position.Z-dv.Unit.Z*4)elseif blocked or stuck then local climbY=math.max(hrp.Position.Y,bPos.Y)+(stuck and 22 or 12)steerPt=Vector3.new(hrp.Position.X+dv.Unit.X*8,climbY,hrp.Position.Z+dv.Unit.Z*8)end local toS=steerPt-hrp.Position
setCombatAirAim(toS.Magnitude>0.3 and toS.Unit or nil)stepCombatAirSteer(hrp,hum,steerPt,4,gEx,48)else
hum.WalkSpeed=math.max(hum.WalkSpeed,40)hum:MoveTo(bPos)if blocked or stuck then hum.Jump=true end
end
task.wait(0.05)else
hum.WalkSpeed=math.max(hum.WalkSpeed,40)hum:MoveTo(bPos)if blocked or stuck then hum.Jump=true end
task.wait(0.1)end
end
end
end
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end local usedRemote=false local _,_,remHrp=getChar()local remDist=(remHrp and bPos)and math.floor((remHrp.Position-bPos).Magnitude)or-1
if lp:GetAttribute("SoulProjected")==true and R.SoulRequest then
usedRemote=true
pcall(safeInvoke,R.SoulRequest,4.5,"Return")task.wait(0.25)end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SOUL","SOUL_RETURN",{method=usedRemote and "remote_fallback"or "body_merge",sec=math.floor((os.clock()-retStart)*10)/10,distLeft=remDist,status=usedRemote and("Remote Return (dist="..tostring(remDist)..")")or "Body Merge OK",})end
return lp:GetAttribute("SoulProjected")~=true
end
local function findNearestLiveSoulEcho()if type(state._soulEchoMap)~="table"then return nil end local nowE=os.clock()
 local _,_,hrpE=getChar()local bestEc,bestD=nil,math.huge
for eid,ec in pairs(state._soulEchoMap)do
if not ec or(ec.exp and ec.exp<=nowE)or typeof(ec.pos)~="Vector3"then
state._soulEchoMap[eid]=nil
elseif ec.pos.X<14000 and not isCavePos(ec.pos)then local d=hrpE and(hrpE.Position-ec.pos).Magnitude or 0
if d<bestD then bestD=d;bestEc=ec end
end
end
return bestEc
end
local function hasActiveSoulGaze()local gz=state._activeSoulGaze
if type(gz)~="table"or typeof(gz.pos)~="Vector3"then return false end local srvEnd=tonumber(ReplicatedStorage:GetAttribute("SoulGazeEndsAt"))or gz.endsAt or 0
if srvEnd<=workspace:GetServerTimeNow()then
state._activeSoulGaze=nil
return false
end
return true
end
isSoulNightWorkReady=function()if not state.autoSoulCultivation or lp:GetAttribute("SoulCultivationUnlocked")~=true then return false end
if lp:GetAttribute("InFallenRift")==true then return false end local soulStage=tonumber(lp:GetAttribute("SoulStage"))or 1
 local ess=tonumber(lp:GetAttribute("SoulEssence"))or 0 local cap=tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500 local nowSrv=workspace:GetServerTimeNow()local readyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0 local projReady=(lp:GetAttribute("SoulProjected")==true)or(nowSrv>=readyAt and os.clock()>=(state._soulNightCooldownUntil or 0))if cap>0 and ess>=cap and(soulStage==1 or soulStage==3)then return projReady end
if soulStage>=5 and hasActiveSoulGaze()then return true end
if soulStage>=3 and(cap<=0 or ess<cap)then local diveReadyAt=tonumber(lp:GetAttribute("SoulDiveReadyAt"))or 0
if nowSrv>=diveReadyAt and os.clock()>=(state._nextSoulDiveAt or 0)then return true end
end
if soulStage>=2 and(cap<=0 or ess<cap)and projReady and findNearestLiveSoulEcho()~=nil then
return true
end
if not isSoulNightNow()then return false end
if cap>0 and ess>=cap then return false end
return projReady
end
local function runSoulCultivationCycle(allowWhenPaused)if(not allowWhenPaused and not state.autoSoulCultivation)or not R.SoulCultRequest or isInTrialOrBreakthrough()then return false end
if lp:GetAttribute("SoulCultivationUnlocked")~=true or lp:GetAttribute("InFallenRift")==true then return false end local nightNow=isSoulNightNow()
 local soulStage=tonumber(lp:GetAttribute("SoulStage"))or 1 local hasDayWork=(soulStage>=2 and findNearestLiveSoulEcho()~=nil)or(soulStage>=3 and workspace:GetServerTimeNow()>=(tonumber(lp:GetAttribute("SoulDiveReadyAt"))or 0)and os.clock()>=(state._nextSoulDiveAt or 0))or(soulStage>=5 and hasActiveSoulGaze())local minGap=(nightNow or lp:GetAttribute("SoulProjected")==true or hasDayWork)and 6 or 35
if not allowWhenPaused and os.clock()-(state.lastSoulCultCheck or 0)<minGap then return false end
state.lastSoulCultCheck=os.clock()local okS,s1,s2=safeInvoke(R.SoulCultRequest,5.5,"State")local snap=(okS and type(s2)=="table"and s2)or(okS and type(s1)=="table"and s1)or{}local didAny=false local tPts=tonumber(lp:GetAttribute("SoulTalentPoints"))or 0
if tPts>0 then local ownT=tostring(lp:GetAttribute("SoulTalents")or "")for _,tid in ipairs(SOUL_TALENT_PRIORITY)do
if tPts<=0 then break end
if not ownT:find(tid,1,true)then local tOk,tRes=safeInvoke(R.SoulCultRequest,4.5,"PickTalent",tid)if tOk and(tRes==true or(type(tRes)=="table"and tRes.ok~=false))then
tPts-=1
didAny=true
state.statusText="Soul Talent: "..tid
task.wait(0.15)end
end
end
end local cap=tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500 local ess=tonumber(lp:GetAttribute("SoulEssence"))or tonumber(snap.essence)or 0
if soulStage>=5 and hasActiveSoulGaze()and(allowWhenPaused or state.soulOnlyFocusMode or not(state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()))then local gz=state._activeSoulGaze
if gz and typeof(gz.pos)=="Vector3"then
equipBestGearSet("Soul",false)leaveStation()state.statusText="Soul Cultivation: Standing in Xuanmu's Gaze..."if travelTo(gz.pos+Vector3.new(0,1.5,0),function()return not state.running or(not allowWhenPaused and not state.autoQuest)or not hasActiveSoulGaze()end)then
 local gzDead=os.clock()+125
while state.running and(allowWhenPaused or state.autoQuest)and hasActiveSoulGaze()and os.clock()<gzDead do
touchLoopBeat()if not allowWhenPaused and not state.soulOnlyFocusMode and state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then break end local _,_,gHrp=getChar()if gHrp and(gHrp.Position-gz.pos).Magnitude>math.max(12,(gz.radius or 40)-8)then
travelTo(gz.pos+Vector3.new(0,1.5,0),function()return not state.running or not hasActiveSoulGaze()end)end
task.wait(0.4)end
didAny=true
end
end
end local needMoreEss=(cap<=0 or ess<cap)local liveEcho=(soulStage>=2 and needMoreEss)and findNearestLiveSoulEcho()or nil local wantNightFerry=nightNow and needMoreEss and R.SoulRequest~=nil local wantDayEcho=(not nightNow)and needMoreEss and(liveEcho~=nil)and R.SoulRequest~=nil
if(wantNightFerry or wantDayEcho or lp:GetAttribute("SoulProjected")==true)and(allowWhenPaused or state.soulOnlyFocusMode or not(state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()))then local readyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0 local preProjPos=nil
if lp:GetAttribute("SoulProjected")~=true and workspace:GetServerTimeNow()>=readyAt then
equipBestGearSet("Soul",false)if isInSmithyNow()then
ensureSmithyState(false)end local _,_,ysHrp=getChar()if ysHrp and isYellowSpringsPos(ysHrp.Position)then
ensureYellowSpringsState(false)end
if isInCaveNow()then
ensureCaveState(false)end local _,_,openHrp=getChar()if openHrp then local navExChk=buildNavExcludes()if isInsideSectHall(openHrp.Position)then
state.statusText="Soul Cultivation: Leaving Sect Hall..."travelTo(SECT_HALL_LAND,function()return not state.running or(not allowWhenPaused and not state.autoQuest)or isInTrialOrBreakthrough()end)_,_,openHrp=getChar()end
if openHrp then
if wantDayEcho and liveEcho then local echoTether=math.max(120,(tonumber(lp:GetAttribute("SoulStageTether"))or 600)-80)if(openHrp.Position-liveEcho.pos).Magnitude>echoTether then
state.statusText="Soul Echo: Moving near Boss Echo..."travelTo(liveEcho.pos+Vector3.new(12,2,12),function()return not state.running or(not allowWhenPaused and not state.autoQuest)or isInTrialOrBreakthrough()end)end
else local farFromPlain=(openHrp.Position-SOUL_OPEN_PLAIN).Magnitude>110 local tightWalls=0
for _,dir4 in ipairs({Vector3.new(9,0,0),Vector3.new(-9,0,0),Vector3.new(0,0,9),Vector3.new(0,0,-9)})do
if sphereCollidable(openHrp.Position+Vector3.new(0,2.2,0),dir4,1.1,navExChk)then
tightWalls+=1
end
end
if farFromPlain or tightWalls>=1 or not hasFlightClearance(openHrp.Position,navExChk)then
state.statusText="Soul Cultivation: Moving to flat open plain..."travelTo(SOUL_OPEN_PLAIN,function()return not state.running or(not allowWhenPaused and not state.autoQuest)or isInTrialOrBreakthrough()end)end
end
end
end
if not isActivelyTraining()then local char,hum,hrp=getChar()if char and hum and hrp then
if isFlyingNow()then ensureFlight(false)end local tool=char:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering")if tool then
if tool.Parent~=char then pcall(function()hum:EquipTool(tool)end)end
pcall(function()tool:Activate()end)local wtT=os.clock()while os.clock()-wtT<2.2 and not isActivelyTraining()and state.running do
task.wait(0.1)end
end
end
end
preProjPos=select(3,getChar())and select(3,getChar()).Position or nil
if isActivelyTraining()then
state.statusText="Soul Cultivation: Projecting Soul (Night Ferry)..."local pOk,pRes=unpackRemoteOk(safeInvoke(R.SoulRequest,5.5,"Project"))local wtP=os.clock()while os.clock()-wtP<2.5 and lp:GetAttribute("SoulProjected")~=true and state.running do
task.wait(0.08)end
if lp:GetAttribute("SoulProjected")~=true then
state._soulNightCooldownUntil=os.clock()+30
else
task.wait(1.45)end
else
state._soulNightCooldownUntil=os.clock()+20
end
end
if lp:GetAttribute("SoulProjected")==true then local bodyPos=findMySoulBodyPos()or preProjPos
do local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SOUL","SOUL_PROJECT",{stage=soulStage,ess=tonumber(lp:GetAttribute("SoulEssence"))or ess,body=bodyPos,})end
end local tether=math.max(120,(tonumber(lp:GetAttribute("SoulStageTether"))or 250)-22)local ferryEnd=os.clock()+(allowWhenPaused and 90 or(wantDayEcho and 55 or 620))local function shouldStopFerry()if not state.running or(not allowWhenPaused and not state.autoQuest)then return true end
if lp:GetAttribute("SoulProjected")~=true or os.clock()>=ferryEnd then return true end
if not allowWhenPaused and not state.soulOnlyFocusMode then
if state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then return true end
end local eNow=tonumber(lp:GetAttribute("SoulEssence"))or 0
if cap>0 and eNow>=cap and soulStage<6 then return true end
if not isSoulNightNow()and not state._activeFerry then
if soulStage<2 or findNearestLiveSoulEcho()==nil then return true end
end
return false
end local function clampToTether(pt)if not bodyPos or not pt then return pt end local dv=pt-bodyPos
if dv.Magnitude>tether then
return bodyPos+dv.Unit*tether
end
return pt
end local soulNavEx=buildNavExcludes()local soulLastPos=select(3,getChar())and select(3,getChar()).Position or Vector3.zero local soulStillAt=os.clock()local soulEscUntil=0 local soulEscPt=nil local soulEscCycle=0 local function avoidBodyTouch(curPos,destPos)if not bodyPos or not curPos or not destPos then return destPos end local dToDest=(destPos-bodyPos).Magnitude
if dToDest<18 then local outV=Vector3.new(destPos.X-bodyPos.X,0,destPos.Z-bodyPos.Z)if outV.Magnitude<0.2 then outV=Vector3.new(curPos.X-bodyPos.X,0,curPos.Z-bodyPos.Z)end
if outV.Magnitude<0.2 then outV=Vector3.new(1,0,0)end
return Vector3.new(bodyPos.X+outV.Unit.X*22,destPos.Y,bodyPos.Z+outV.Unit.Z*22)end
if(curPos-bodyPos).Magnitude<5.5 then return destPos end local seg=destPos-curPos
 local segLen=seg.Magnitude
if segLen>2 then local t=math.clamp((bodyPos-curPos):Dot(seg)/(segLen*segLen),0,1)local closest=curPos+seg*t
if(closest-bodyPos).Magnitude<16 then local flatSeg=Vector3.new(seg.X,0,seg.Z)local side=flatSeg.Magnitude>0.1 and Vector3.new(-flatSeg.Z,0,flatSeg.X).Unit or Vector3.new(1,0,0)if(curPos-bodyPos):Dot(side)<0 then side=-side end
return Vector3.new(bodyPos.X+side.X*22,destPos.Y,bodyPos.Z+side.Z*22)end
end
return destPos
end local function moveSoulToward(goalPos,allowBoost,phaseTag,anchorPos)local _,hum,hrp=getChar()if not hum or not hrp or not goalPos then return 999 end local safeGoal=avoidBodyTouch(hrp.Position,clampToTether(goalPos))
 local dv=safeGoal-hrp.Position local dist3D=dv.Magnitude local flatDv=Vector3.new(dv.X,0,dv.Z)local distFlat=flatDv.Magnitude local vGap=math.abs(dv.Y)local nowS=os.clock()local isGuiding=(phaseTag=="guide")local isDevouring=(phaseTag=="devour")local isWaiting=(phaseTag=="waiting")local preferGround=(isGuiding or isDevouring or isWaiting or phaseTag=="wraith"or phaseTag=="regroup")
if(hrp.Position-soulLastPos).Magnitude>=2.2 or(isGuiding and anchorPos and(hrp.Position-anchorPos).Magnitude<=22)then
soulLastPos=hrp.Position
soulStillAt=nowS
end local stuckSec=(dist3D>6 and not(isGuiding and anchorPos and(hrp.Position-anchorPos).Magnitude<=22))and(nowS-soulStillAt)or 0 local stuck=stuckSec>=0.85 local blocked=dist3D>5.5 and sphereCollidable(hrp.Position+Vector3.new(0,2.0,0),dv.Unit*math.min(dist3D,30),1.3,soulNavEx)if stuck then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SOUL","SOUL_STUCK",{phase=tostring(phaseTag or "move"),dist=math.floor(dist3D),target=safeGoal,blocked=blocked,status=tostring(state.statusText or "Soul stuck"),})end
end local needFly=false
if state.autoFlight then
if preferGround then
needFly=dist3D>45 or vGap>10 or(blocked~=nil and stuckSec>=1.5)if isFlyingNow()and not needFly and distFlat<=26 and vGap<=10 and not blocked then
setCombatAirAim(nil)ensureFlight(false)end
else
needFly=dist3D>16 or vGap>5 or(blocked~=nil)or stuck or isFlyingNow()end
end
if needFly or(isFlyingNow()and not preferGround)then
if not isFlyingNow()then
ensureFlight(true)end
if isFlyingNow()then local steerPt=safeGoal+Vector3.new(0,isDevouring and 0 or(dist3D<=12 and 0.4 or 1.4),0)local ceilHit=(blocked or stuck)and sphereCollidable(hrp.Position+Vector3.new(0,1.6,0),Vector3.new(0,18,0),1.15,soulNavEx)or nil
if soulEscPt and nowS<soulEscUntil then
if(hrp.Position-soulEscPt).Magnitude<=4.5 or(not ceilHit and not blocked)then
soulEscPt=nil
soulEscUntil=0
else
steerPt=soulEscPt
end
end
if(not soulEscPt or nowS>=soulEscUntil)and(blocked or stuck)then local fwd=flatDv.Magnitude>0.05 and flatDv.Unit or Vector3.new(1,0,0)local rt=Vector3.new(-fwd.Z,0,fwd.X)if ceilHit or stuckSec>=1.25 then
soulEscCycle+=1 local cands={(-fwd+rt).Unit,(-fwd-rt).Unit,rt,-rt,-fwd,(fwd+rt).Unit,(fwd-rt).Unit,}local bestDir,bestScore,bestDist=-fwd,-1e9,14 local probeY=ceilHit and-0.8 or 1.4
for idx =0,#cands-1 do local ci=((idx+soulEscCycle)%#cands)+1 local cDir=cands[ci]local h=sphereCollidable(hrp.Position+Vector3.new(0,probeY,0),cDir*20,1.1,soulNavEx)local clrD=h and math.max(0,h.Distance-2.0)or 20 local endP=hrp.Position+cDir*math.max(8,math.min(18,clrD))local skyOpen=not sphereCollidable(endP+Vector3.new(0,1.6,0),Vector3.new(0,22,0),1.1,soulNavEx)local sc=clrD+(skyOpen and 24 or 0)+(idx==0 and 1.5 or 0)if sc>bestScore then
bestScore=sc
bestDir=cDir
bestDist=math.max(10,math.min(20,clrD))end
end local escY=hrp.Position.Y+(ceilHit and-2.2 or 0.8)local flEsc=rayFloor(hrp.Position+bestDir*bestDist+Vector3.new(0,6,0),-20,soulNavEx)if flEsc and escY<flEsc.Position.Y+3.0 then escY=flEsc.Position.Y+3.0 end
soulEscPt=clampToTether(Vector3.new(hrp.Position.X+bestDir.X*bestDist,escY,hrp.Position.Z+bestDir.Z*bestDist))soulEscUntil=nowS+(ceilHit and 1.15 or 0.90)steerPt=soulEscPt
else local climbY=math.min(math.max(hrp.Position.Y,safeGoal.Y)+(stuck and 16 or 12),safeGoal.Y+22)local stepF=(blocked and blocked.Distance<=8)and-5 or 6
steerPt=Vector3.new(hrp.Position.X+fwd.X*stepF,climbY,hrp.Position.Z+fwd.Z*stepF)end
elseif(not soulEscPt or nowS>=soulEscUntil)and dist3D>14 then local flHere=rayFloor(hrp.Position+Vector3.new(0,6,0),-24,soulNavEx)local aheadPt=hrp.Position+dv.Unit*math.min(dist3D,12)local flAhead=rayFloor(aheadPt+Vector3.new(0,8,0),-26,soulNavEx)local maxFloor=math.max(flHere and flHere.Position.Y or-1e9,flAhead and flAhead.Position.Y or-1e9)if maxFloor>-1e8 and steerPt.Y<maxFloor+4.5 then
steerPt=Vector3.new(steerPt.X,maxFloor+4.5,steerPt.Z)end
end local toS=steerPt-hrp.Position
setCombatAirAim(toS.Magnitude>0.3 and toS.Unit or nil)stepCombatAirSteer(hrp,hum,steerPt,3.5,soulNavEx,allowBoost and 42 or 999)return dist3D
end
end
setCombatAirAim(nil)hum.WalkSpeed=math.max(hum.WalkSpeed,isGuiding and 34 or(isDevouring and 46 or 44))hum:MoveTo(safeGoal)if blocked or stuck then hum.Jump=true end
return dist3D
end local function holdSafeRing(hrpNow)local maxRing=math.min(tether*0.58,130)local bDist=bodyPos and(hrpNow.Position-bodyPos).Magnitude or 60
if bodyPos and(bDist>maxRing or bDist<38)then local outV=Vector3.new(hrpNow.Position.X-bodyPos.X,0,hrpNow.Position.Z-bodyPos.Z)if outV.Magnitude<0.4 then outV=Vector3.new(1,0,0)end local tgtRad=(bDist<38)and 60 or 68
moveSoulToward(Vector3.new(bodyPos.X+outV.Unit.X*tgtRad,bodyPos.Y,bodyPos.Z+outV.Unit.Z*tgtRad),false,"regroup")return true
end
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
return false
end
if bodyPos and not wantDayEcho then local _,hum0,hrp0=getChar()if hum0 and hrp0 and(hrp0.Position-bodyPos).Magnitude<45 then local out0=Vector3.new(hrp0.Position.X-bodyPos.X,0,hrp0.Position.Z-bodyPos.Z)if out0.Magnitude<0.4 then out0=Vector3.new(0,0,1)else out0=out0.Unit end local rt0=Vector3.new(-out0.Z,0,out0.X)local bestOut,bestCost=out0,1e9
for _,cd in ipairs({out0,(out0+rt0).Unit,(out0-rt0).Unit,rt0,-rt0})do local fl30=rayFloor(bodyPos+cd*30+Vector3.new(0,40,0),-100,soulNavEx)local fl60=rayFloor(bodyPos+cd*56+Vector3.new(0,40,0),-100,soulNavEx)local wHit=sphereCollidable(bodyPos+Vector3.new(0,3,0),cd*56,1.2,soulNavEx)if fl30 and fl60 and fl30.Material~=Enum.Material.Water and fl60.Material~=Enum.Material.Water then
 local dyMax=math.max(math.abs(fl30.Position.Y-bodyPos.Y),math.abs(fl60.Position.Y-bodyPos.Y))local cost=dyMax+(wHit and 80 or 0)if cost<bestCost then bestCost=cost;bestOut=cd end
end
end local standSpot=clampToTether(Vector3.new(bodyPos.X+bestOut.X*56,bodyPos.Y,bodyPos.Z+bestOut.Z*56))local stEnd=os.clock()+2.8
while state.running and lp:GetAttribute("SoulProjected")==true and os.clock()<stEnd do local _,hmI,rI=getChar()if not hmI or not rI or(rI.Position-bodyPos).Magnitude>=50 then break end
hmI.WalkSpeed=math.max(hmI.WalkSpeed,44)hmI:MoveTo(standSpot)task.wait(0.08)end
end
end
state.statusText="Soul Ferrying: Waiting for Lost Soul (Night)..."local lastFerryInvoke=0
while not shouldStopFerry()do
touchLoopBeat()bodyPos=findMySoulBodyPos()or bodyPos local _,hum,hrp=getChar()if not hum or not hrp then break end local ferry=state._activeFerry local activeStep=false
if ferry and(tonumber(ferry.endsAt)or 0)>workspace:GetServerTimeNow()and typeof(ferry.pos)=="Vector3"then
didAny=true
activeStep=true
if ferry.phase=="waiting"then
state.statusText="Soul Ferrying: Approaching Lost Soul..."local distS=moveSoulToward(ferry.pos,true,"waiting")if distS<=12.5 and os.clock()-lastFerryInvoke>=1.1 then
lastFerryInvoke=os.clock()local repNow=tonumber(lp:GetAttribute("Reputation"))or 0 local ferryAct=(repNow<=0 or(snap and snap.path=="Demonic"))and "devour"or "guide"pcall(safeInvoke,R.SoulCultRequest,4.0,"Ferry",ferry.id,ferryAct)end
elseif ferry.phase=="guide"and typeof(ferry.gate)=="Vector3"then local nearWraithPos,nearWDist=nil,36
for _,wr in pairs(ferry.wraiths or{})do local wp=type(wr)=="table"and wr.pos or wr
if typeof(wp)=="Vector3"then local wd=(wp-ferry.pos).Magnitude
if wd<nearWDist then
nearWDist=wd
nearWraithPos=wp
end
end
end
if nearWraithPos then
state.statusText="Soul Ferrying: Banishing Wraith..."moveSoulToward(nearWraithPos,true,"wraith",ferry.pos)elseif(hrp.Position-ferry.pos).Magnitude>22 then
state.statusText="Soul Ferrying: Regrouping to Lost Soul..."moveSoulToward(ferry.pos,true,"regroup",ferry.pos)else
state.statusText="Soul Ferrying: Guiding Lost Soul to Gate (+120)..."local toGate=ferry.gate-ferry.pos local leadPt=toGate.Magnitude>11 and(ferry.pos+toGate.Unit*12)or ferry.gate
moveSoulToward(leadPt,false,"guide",ferry.pos)end
elseif ferry.phase=="devour"then
state.statusText="Soul Ferrying: Chasing Lost Soul..."moveSoulToward(ferry.pos,true,"devour")end
elseif soulStage>=2 and state._soulEchoMap then local bestEc,bestED=nil,tether local nowE=os.clock()for eid,ec in pairs(state._soulEchoMap)do
if ec.exp and ec.exp<=nowE then
state._soulEchoMap[eid]=nil
elseif bodyPos and(ec.pos-bodyPos).Magnitude<=tether then local dE=(hrp.Position-ec.pos).Magnitude
if dE<bestED then bestED=dE;bestEc=ec end
end
end
if bestEc then
activeStep=true
state.statusText="Soul Echo: Moving to Boss Echo..."if moveSoulToward(bestEc.pos,true,"waiting")<=10 then
pcall(safeInvoke,R.SoulCultRequest,4.0,"Echo",bestEc.id)state._soulEchoMap[bestEc.id]=nil
didAny=true
end
else
activeStep=holdSafeRing(hrp)end
else
state.statusText=string.format("Soul Ferrying: Watching Night (%d/%d Ess)...",tonumber(lp:GetAttribute("SoulEssence"))or 0,cap)activeStep=holdSafeRing(hrp)end
task.wait(activeStep and 0.05 or 0.12)end
setCombatAirAim(nil)state.statusText="Soul Cultivation: Returning Soul to Body..."returnSoulToBody(bodyPos)state._soulNightCooldownUntil=os.clock()+3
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
ess=tonumber(lp:GetAttribute("SoulEssence"))or ess local diveCd=tostring(lp:GetAttribute("SoulTalents")or ""):find("StillSea",1,true)and 47 or 92 local diveSrvReady=workspace:GetServerTimeNow()>=(tonumber(lp:GetAttribute("SoulDiveReadyAt"))or 0)if soulStage>=3 and(soulStage<6 or ess<cap or allowWhenPaused)and diveSrvReady and(allowWhenPaused or os.clock()>=(state._nextSoulDiveAt or 0))then
if lp:GetAttribute("SoulProjected")==true then returnSoulToBody(nil)end
equipBestGearSet("Soul",false)leaveStation()if isFlyingNow()then pcall(ensureFlight,false)end
state._soulDiveSession=nil local dOk,dRes=safeInvoke(R.SoulCultRequest,5.5,"Dive")if dOk and(dRes==true or(type(dRes)=="table"and dRes.ok~=false))then
didAny=true
state._nextSoulDiveAt=os.clock()+diveCd
state.statusText="Soul Cultivation: Diving for Bright Thoughts (40s)..."local wt=os.clock()while os.clock()-wt<44 and(state._soulDiveSession~=nil or os.clock()-wt<3.0)and state.running do
touchLoopBeat()if not allowWhenPaused and not state.soulOnlyFocusMode and state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then break end
task.wait(0.25)end
else
state._nextSoulDiveAt=os.clock()+18
end
end
ess=tonumber(lp:GetAttribute("SoulEssence"))or ess
if cap>0 and ess>=cap and soulStage<6 then
if soulStage==1 or soulStage==3 then local btReadyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0
if lp:GetAttribute("SoulProjected")~=true and workspace:GetServerTimeNow()<btReadyAt then
state.statusText=string.format("Soul Breakthrough: Settling (%ds)...",math.ceil(btReadyAt-workspace:GetServerTimeNow()))return didAny
end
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
elseif tr and tr.id=="SoulFurnace"then
state.statusText="Soul Breakthrough: Tempering in Soul Furnace..."local sfEnd=os.clock()+65
while state.running and state._activeSoulTrial and os.clock()<sfEnd do
touchLoopBeat()task.wait(0.2)end
end
end
else
state.statusText=string.format("Soul Breakthrough Ready (Stage %d->%d): Waiting manual trial!",soulStage,soulStage+1)end
end
return didAny
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.isFallenRiftOpenNow=isFallenRiftOpenNow
gEnv.getFallenRiftClockInfo=getFallenRiftClockInfo
gEnv.isSoulNightNow=isSoulNightNow
gEnv.getSoulClockHour=getSoulClockHour
gEnv.SOUL_OPEN_PLAIN=SOUL_OPEN_PLAIN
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
E.getFallenRiftClockInfo,E.getReplayCount,E.isBossReplayReady,E.isSoulNightNow,E.runFallenRiftCycle,E.runForgeMatGatherCycle,E.runGhostMarketBuyer,E.runSingleBossReplay=getFallenRiftClockInfo,getReplayCount,isBossReplayReady,isSoulNightNow,runFallenRiftCycle,runForgeMatGatherCycle,runGhostMarketBuyer,runSingleBossReplay
E.runSoulCultivationCycle,E.runWinterFortuneCycle=runSoulCultivationCycle,runWinterFortuneCycle
