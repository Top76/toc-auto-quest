local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local CHEST_TIER_DEFS,DUEL_SKILL_ORDER,MAX_SURFACE_RADIUS,R,Remotes,SEA_Y,WORLD_CENTER,autoEquipBestTitle,buildNavExcludes,clearTrialFlightAttrs=E.CHEST_TIER_DEFS,E.DUEL_SKILL_ORDER,E.MAX_SURFACE_RADIUS,E.R,E.Remotes,E.SEA_Y,E.WORLD_CENTER,E.autoEquipBestTitle,E.buildNavExcludes,E.clearTrialFlightAttrs
local evalTrialHazards,firePillPause,getBreakthroughInfoCached,getChar,getDangerMobs,getSelectedPill,getTrialAttackTarget,invalidateBreakthroughCache,isActivelyTraining,isCavePos=E.evalTrialHazards,E.firePillPause,E.getBreakthroughInfoCached,E.getChar,E.getDangerMobs,E.getSelectedPill,E.getTrialAttackTarget,E.invalidateBreakthroughCache,E.isActivelyTraining,E.isCavePos
local isInCaveNow,isInTrialOrBreakthrough,leaveStation,lp,pillMatchesStat,rayCollidable,rayFloor,resolvePath,safeInvoke,setTrialBlock=E.isInCaveNow,E.isInTrialOrBreakthrough,E.leaveStation,E.lp,E.pillMatchesStat,E.rayCollidable,E.rayFloor,E.resolvePath,E.safeInvoke,E.setTrialBlock
local state,stepFlightTrial,stepTraversePlatforms,syncAutoPausePills,toVec3,touchLoopBeat,travelTo,triggerPrompt=E.state,E.stepFlightTrial,E.stepTraversePlatforms,E.syncAutoPausePills,E.toVec3,E.touchLoopBeat,E.travelTo,E.triggerPrompt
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
if meta and meta.owned and meta.owned.QiStrengthening and lp:GetAttribute("Skill_QiStrengthening_Active")~=true
and os.clock()-(trial.lastQiFormTry or 0)>=2.0 then
trial.lastQiFormTry=os.clock()pcall(function()R.RequestSkill:FireServer("QiStrengthening","ToggleForm")end)end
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
setTrialBlock(trial,false)lastAttack=stepMountainTrial(trial,hum,hrp,now,lastAttack)elseif(trial.engine=="Insight"or trial.trialId=="InkWash")and not(trial.go and hum)then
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
order=statType=="Physique"and{"FirePill","IcePill","MysticPill","FortunePill"}or{"LightningPill","JadePill","MysticPill","FortunePill"}end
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
elseif type(lp:GetAttribute("SeekingTribulation"))=="string"then
leaveStation()seekAndAttemptTribulation(lp:GetAttribute("SeekingTribulation"))elseif entry.requiresTribulation==true and entry.canAttemptTribulation==true then
if entry.cooldownEndsAt and srvNow<entry.cooldownEndsAt then return false end
leaveStation()invalidateBreakthroughCache()seekAndAttemptTribulation(entry.tribulationId or "Mahayana")elseif entry.canBreakthrough==true then
if entry.cooldownEndsAt and srvNow<entry.cooldownEndsAt then
return false
end
leaveStation()invalidateBreakthroughCache()state.statusText="Breaking through ("..pathType..")!"R.RequestBreakthrough:FireServer(pathType)else
return false
end local t=os.clock()local sawStarted=false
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
clearTrialFlightAttrs()task.wait(1.0)local newRealm=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild(pathType.."Realm")and lp.Stats[pathType.."Realm"].Value or 0
return newRealm>prevRealm
end
local function isReqUnlocked(curR,curS,curV,reqR,reqS,reqV)reqR=tonumber(reqR)or 0
if curR>reqR then return true end
if curR<reqR then return false end
reqS=tonumber(reqS)if reqS then return curS>=reqS end
reqV=tonumber(reqV)or 0
return reqV<=0 or curV>=reqV
end
local function hasTrainingTool(toolName)local c=lp.Character
return(lp.Backpack and lp.Backpack:FindFirstChild(toolName)~=nil)or(c and c:FindFirstChild(toolName)~=nil)end
local function buildZoneRayExcludes()local _,groundEx=buildNavExcludes()local mapTerrain=workspace:FindFirstChild("Map")and workspace.Map:FindFirstChild("Terrain")if mapTerrain and mapTerrain:FindFirstChild("Foliages")then
table.insert(groundEx,mapTerrain.Foliages)end
return groundEx
end
local function findQiAreaPart(areaName)if not areaName then return nil end local w1=workspace:FindFirstChild("World1")
 local qa=w1 and w1:FindFirstChild("QiAreas")if not qa then return nil end local exact=qa:FindFirstChild(areaName)if exact and exact:IsA("BasePart")then return exact end
for _,ch in ipairs(qa:GetChildren())do
if ch:IsA("BasePart")and(ch.Name==areaName or ch:GetAttribute("FollowsPlaced")==areaName)then
return ch
end
end
return nil
end
local function rayZoneSurface(wx,topY,botY,wz,baseEx)local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude
rp.IgnoreWater=false local ex=baseEx and{table.unpack(baseEx)}or buildZoneRayExcludes()local dir=Vector3.new(0,botY-topY,0)local origin=Vector3.new(wx,topY,wz)for _ =1,10 do
rp.FilterDescendantsInstances=ex local hit=workspace:Raycast(origin,dir,rp)if not hit then break end local inst=hit.Instance local nm=inst.Name local lowFull=inst:GetFullName():lower()local isClutter=nm=="LocalWaterRunningSupport"or nm=="LocalAirWalkSupport"or lowFull:find("lily",1,true)~=nil or lowFull:find("flower",1,true)~=nil
or lowFull:find("foliage",1,true)~=nil or lowFull:find("spruce",1,true)~=nil
if not isClutter and(hit.Material==Enum.Material.Water or inst.CanCollide)then
return hit,ex
end
table.insert(ex,inst)end
return nil,ex
end
local function isOpenSkyStandable(worldPos)if not worldPos then return false end local groundEx=buildZoneRayExcludes()if rayCollidable(worldPos+Vector3.new(0,2.2,0),Vector3.new(0,260,0),groundEx)~=nil then
return false
end local fl=rayFloor(worldPos+Vector3.new(0,4,0),-18,groundEx)if fl then return true end
return math.abs(worldPos.Y-SEA_Y)<=6
end
local function isPointInsideZone(worldPos,zoneInfo,margin)if not worldPos or not zoneInfo then return false end
margin=margin or 0
if zoneInfo.isRing and zoneInfo.ringCenter then local rc=zoneInfo.ringCenter local d=Vector2.new(worldPos.X-rc.X,worldPos.Z-rc.Z).Magnitude local rIn=(zoneInfo.ringInner or 6000)+margin local rOut=math.min((zoneInfo.ringOuter or 7000)-margin,6940)return d>=rIn and d<=rOut and math.abs(worldPos.Y-SEA_Y)<=45
end local part=findQiAreaPart(zoneInfo.areaName or zoneInfo.stationType)if part then local rel=part.CFrame:PointToObjectSpace(worldPos)local h=part.Size*0.5
return math.abs(rel.X)<=math.max(1,h.X-margin)and math.abs(rel.Y)<=math.max(1,h.Y-margin)and math.abs(rel.Z)<=math.max(1,h.Z-margin)end
if zoneInfo.centerPos and zoneInfo.zoneSize then local c,h=zoneInfo.centerPos,zoneInfo.zoneSize*0.5
return math.abs(worldPos.X-c.X)<=math.max(1,h.X-margin)and math.abs(worldPos.Y-c.Y)<=math.max(1,h.Y-margin)and math.abs(worldPos.Z-c.Z)<=math.max(1,h.Z-margin)end
return false
end
local function isCurrentlyInTargetZone(pos,zoneInfo,statCap)if not pos or not zoneInfo then return false end
if not isOpenSkyStandable(pos)then return false end local isPhy=(statCap=="Physique")
 local multAttr=isPhy and "CurrentPhysiqueAreaMultiplier"or "CurrentQiAreaMultiplier"local nameAttr=isPhy and "CurrentPhysiqueAreaName"or "CurrentQiAreaName"local activeMult=tonumber(lp:GetAttribute(multAttr))or 1 local activeName=lp:GetAttribute(nameAttr)local targetName=zoneInfo.areaName or zoneInfo.stationType
if zoneInfo.mult and zoneInfo.mult>1 and activeMult>=zoneInfo.mult
and(not targetName or not activeName or activeName==targetName)then
return true
end
return isPointInsideZone(pos,zoneInfo,4)end
local function resolveZoneStandPos(zoneInfo,refPos,avoidPosList)if not zoneInfo then return refPos end local function notAvoided(p)if not avoidPosList or #avoidPosList==0 then return true end
for _,ap in ipairs(avoidPosList)do
if Vector2.new(p.X-ap.X,p.Z-ap.Z).Magnitude<26 then
return false
end
end
return true
end
if zoneInfo.isRing and zoneInfo.ringCenter then local rc=zoneInfo.ringCenter local rIn=tonumber(zoneInfo.ringInner)or 6000 local rOut=math.min(tonumber(zoneInfo.ringOuter)or 7000,6940)local flat=refPos and Vector3.new(refPos.X-rc.X,0,refPos.Z-rc.Z)or Vector3.new(1,0,0)local d=flat.Magnitude local dir=d>1 and flat.Unit or Vector3.new(1,0,0)if refPos and d>=rIn+40 and d<=rOut-40 and isOpenSkyStandable(refPos)and notAvoided(refPos)then
return Vector3.new(refPos.X,SEA_Y+2,refPos.Z)end local rTarget
if d<rIn+40 then
rTarget=math.min(rOut-120,rIn+220)else
rTarget=math.max(rIn+120,rOut-220)end
if avoidPosList and #avoidPosList>0 then local aAng=(#avoidPosList*0.55)local cs,sn=math.cos(aAng),math.sin(aAng)dir=Vector3.new(dir.X*cs-dir.Z*sn,0,dir.X*sn+dir.Z*cs).Unit
end
return Vector3.new(rc.X,SEA_Y+2,rc.Z)+dir*rTarget
end
if refPos and isPointInsideZone(refPos,zoneInfo,6)and isOpenSkyStandable(refPos)and notAvoided(refPos)then
return refPos
end local part=findQiAreaPart(zoneInfo.areaName or zoneInfo.stationType)if part then local h=part.Size*0.5 local groundEx=buildZoneRayExcludes()local dangers=getDangerMobs(nil)local margin=math.min(10,h.X*0.22,h.Z*0.22)local spanX,spanZ=math.max(4,h.X-margin),math.max(4,h.Z-margin)local stepX,stepZ=math.max(10,spanX/4),math.max(10,spanZ/4)local topY=math.max(part.Position.Y+h.Y+140,520)local botY=part.Position.Y-h.Y-25
 local bestPos,bestScore=nil,-math.huge local bestLoosePos,bestLooseScore=nil,-math.huge local skyOffsets={Vector3.zero,Vector3.new(7,0,0),Vector3.new(-7,0,0),Vector3.new(0,0,7),Vector3.new(0,0,-7),}local function evalLocal(lx,lz)local wp=part.CFrame:PointToWorldSpace(Vector3.new(lx,0,lz))local hit,hitEx=rayZoneSurface(wp.X,topY,botY,wp.Z,groundEx)if not hit or hit.Normal.Y<0.72 then return end local sp=hit.Position+Vector3.new(0,3.2,0)
if not isPointInsideZone(sp,zoneInfo,6)or not notAvoided(sp)then return end
for _,dg in ipairs(dangers)do
if dg.rank=="SuperBoss"and(dg.pos-sp).Magnitude<=245 then return end
end local isSolid=(hit.Material~=Enum.Material.Water)local distRef=refPos and Vector2.new(sp.X-refPos.X,sp.Z-refPos.Z).Magnitude or 0 local score=(isSolid and 160 or 0)+hit.Normal.Y*60+(hit.Normal.Y>=0.92 and 25 or 0)
-(sp.Y-(part.Position.Y-h.Y))*0.40-distRef*0.25
if rayCollidable(sp+Vector3.new(0,2.2,0),Vector3.new(0,240,0),hitEx)~=nil then return end
if score>bestLooseScore then
bestLooseScore=score
bestLoosePos=sp
end
if hit.Normal.Y<0.84 then return end
for i =2,#skyOffsets do
if rayCollidable(sp+skyOffsets[i]+Vector3.new(0,2.4,0),Vector3.new(0,240,0),hitEx)~=nil then
return
end
end
if score>bestScore then
bestScore=score
bestPos=sp
end
end
evalLocal(0,0)for lx =-spanX,spanX,stepX do
for lz =-spanZ,spanZ,stepZ do
evalLocal(lx,lz)end
end
if bestPos or bestLoosePos then return bestPos or bestLoosePos end
end local cPos=zoneInfo.centerPos or zoneInfo.pos local sz=zoneInfo.zoneSize
if cPos and sz then local halfMin=math.min(sz.X,sz.Z)*0.5
if halfMin>=50 and refPos then local flat=Vector3.new(refPos.X-cPos.X,0,refPos.Z-cPos.Z)if flat.Magnitude>5 then local approach=cPos+flat.Unit*math.clamp(halfMin*0.45,25,130)return Vector3.new(approach.X,math.max(SEA_Y+6,cPos.Y),approach.Z)end
end
end
return cPos
end
local function getUnlockedStations(statType,filterSet,allowZones,superRad)if allowZones==nil then allowZones=(filterSet==nil)end local superLim=superRad or 210 local statsF=lp:FindFirstChild("Stats")local curRealm=statsF and statsF:FindFirstChild(statType.."Realm")and statsF[statType.."Realm"].Value or 0 local curStage=lp:GetAttribute(statType.."Stage")or 1
 local curVal=statsF and statsF:FindFirstChild(statType)and tonumber(statsF[statType].Value)or 0
state.knownStations=state.knownStations or{}state.knownStations[statType]=state.knownStations[statType]or{}state.stationSkipUntil=state.stationSkipUntil or{}local cache=state.knownStations[statType]local skipMap=state.stationSkipUntil local candidates,safeLoadedTypes,anyLoadedTypes={},{},{}local _,_,hrpNow=getChar()local refPos=hrpNow and hrpNow.Position local dangers=getDangerMobs(nil)local nowClk=os.clock()local function isNearSuper(pos)
if not pos then return false end
for _,dg in ipairs(dangers)do
if dg.rank=="SuperBoss"and(dg.pos-pos).Magnitude<=superLim then
return true
end
end
return false
end local function makeSkipKey(prefix,name,pos)if pos then
return string.format("%s:%s@%d,%d",prefix,tostring(name),math.floor(pos.X+0.5),math.floor(pos.Z+0.5))end
return prefix..":"..tostring(name)end local world=workspace:FindFirstChild("World1")
 local stations=world and world:FindFirstChild("TrainingStations")if stations then
for _,d in ipairs(stations:GetDescendants())do
if d:IsA("ProximityPrompt")and d.Parent then local p=d.Parent local stType=p:GetAttribute("StationType")local stStat=p:GetAttribute("StationStat")if stType and stStat==statType then local reqRealm=p:GetAttribute("StationRealm")or 0 local reqStage=p:GetAttribute("RequiredStage")or 1 local mult=p:GetAttribute("StationMultiplier")or 1 local pos=p:IsA("BasePart")and p.Position or p:GetPivot().Position local nearSup=isNearSuper(pos)
 local prev=cache[stType]if not prev or mult>(prev.mult or 0)or(mult==(prev.mult or 0)and not nearSup)then
cache[stType]={stationType=stType,mult=mult,reqR=reqRealm,reqS=reqStage,pos=pos,inCave=isCavePos(pos),}end
if(not filterSet or filterSet[stType])and isReqUnlocked(curRealm,curStage,curVal,reqRealm,reqStage,0)then
anyLoadedTypes[stType]=true
if not nearSup then safeLoadedTypes[stType]=true end local sk=makeSkipKey("S",stType,pos)local isSk=(not filterSet)and(nearSup or(skipMap[sk]or 0)>nowClk)table.insert(candidates,{prompt=d,stationType=stType,mult=mult,pos=pos,inCave=isCavePos(pos),nearSuperBoss=nearSup,skipKey=sk,skipped=isSk,})end
end
end
end
end local cat=ReplicatedStorage:FindFirstChild("TrainingStationCatalog")if cat then local catBest={}for _,cfg in ipairs(cat:GetChildren())do local stType=cfg:GetAttribute("StationType")local stStat=cfg:GetAttribute("Stat")or cfg:GetAttribute("RealmType")if stType and stStat==statType and not safeLoadedTypes[stType]and(not filterSet or filterSet[stType])then local reqR=cfg:GetAttribute("Realm")or 0 local reqS=cfg:GetAttribute("Stage")
 local reqV=cfg:GetAttribute("RequiredStat")or 0 local mult=cfg:GetAttribute("Multiplier")or 1 local pos=toVec3(cfg:GetAttribute("Position"))if pos and isReqUnlocked(curRealm,curStage,curVal,reqR,reqS,reqV)then local cave=isCavePos(pos)local nearSup=isNearSuper(pos)local sk=makeSkipKey("S",stType,pos)local isSk=(not filterSet)and(nearSup or(skipMap[sk]or 0)>nowClk)local prev=catBest[stType]local dNew=refPos and(pos-refPos).Magnitude or 0
 local dPrev=prev and refPos and(prev.pos-refPos).Magnitude or math.huge local betterSafe=prev and(not isSk and prev.skipped)local sameSafe=prev and(isSk==prev.skipped)if not prev or mult>prev.mult or(mult==prev.mult and(betterSafe or(sameSafe and((not cave and prev.inCave)or(cave==prev.inCave and dNew<dPrev)))))then
catBest[stType]={stationType=stType,mult=mult,pos=pos,inCave=cave,catalog=true,nearSuperBoss=nearSup,skipKey=sk,skipped=isSk,}end
end
end
end
for stType,item in pairs(catBest)do
if not(anyLoadedTypes[stType]and item.skipped)then
anyLoadedTypes[stType]=true
table.insert(candidates,item)end
end
end
for stType,info in pairs(cache)do
if not anyLoadedTypes[stType]and(not filterSet or filterSet[stType])then
if isReqUnlocked(curRealm,curStage,curVal,info.reqR or 0,info.reqS or 1,0)then local nearSup=isNearSuper(info.pos)local sk=makeSkipKey("S",stType,info.pos)local isSk=(not filterSet)and(nearSup or(skipMap[sk]or 0)>nowClk)table.insert(candidates,{prompt=nil,stationType=stType,mult=info.mult,pos=info.pos,inCave=info.inCave,cached=true,nearSuperBoss=nearSup,skipKey=sk,skipped=isSk,})end
end
end
if allowZones or filterSet then local toolName=statType=="Qi"and "Qi Gathering"or "Body Tempering"local qiSense=ReplicatedStorage:FindFirstChild("QiSense")local places=qiSense and qiSense:FindFirstChild("Places")if places and(statType~="Qi"or curRealm>=1)and(hasTrainingTool(toolName)or curRealm>=1)then
for _,pl in ipairs(places:GetChildren())do
if pl:GetAttribute("Kind")=="Zone"and pl:GetAttribute("Stat")==statType then local zn=pl:GetAttribute("Name")or pl.Name
if(allowZones or(filterSet and filterSet[zn]))and isReqUnlocked(curRealm,curStage,curVal,pl:GetAttribute("Realm")or 0,pl:GetAttribute("Stage"),pl:GetAttribute("RequiredStat")or 0)then local cPos=toVec3(pl:GetAttribute("Position"))local zSize=toVec3(pl:GetAttribute("Size"))local rc=toVec3(pl:GetAttribute("RingCenter"))local rIn=tonumber(pl:GetAttribute("RingInner"))or 6000 local rOut=tonumber(pl:GetAttribute("RingOuter"))or 7000 local zMeta={
isZone=true,isRing=(rc~=nil),areaName=zn,stationType=zn,toolName=toolName,mult=tonumber(pl:GetAttribute("Multiplier"))or 1,centerPos=cPos,zoneSize=zSize,ringCenter=rc,ringInner=rIn,ringOuter=rOut,}local pos=resolveZoneStandPos(zMeta,refPos,nil)if pos then local nearSup=isNearSuper(pos)local sk=makeSkipKey("Z",zn,nil)local isSk=(not filterSet)and(nearSup or(skipMap[sk]or 0)>nowClk)zMeta.pos=pos
zMeta.inCave=isCavePos(pos)zMeta.nearSuperBoss=nearSup
zMeta.skipKey=sk
zMeta.skipped=isSk
table.insert(candidates,zMeta)end
end
end
end
end
end
table.sort(candidates,function(a,b)if(a.skipped==true)~=(b.skipped==true)then return not a.skipped end
if a.mult~=b.mult then return a.mult>b.mult end
if(a.inCave==true)~=(b.inCave==true)then return not a.inCave end
if(a.prompt~=nil)~=(b.prompt~=nil)then return a.prompt~=nil end
if refPos and a.pos and b.pos then
return(a.pos-refPos).Magnitude<(b.pos-refPos).Magnitude
end
return false
end)return candidates
end
local function pickFastestStatToFarm(bInfo)if type(bInfo)~="table"then return "physique"end local q,p=bInfo.Qi,bInfo.Physique
 local qRealm=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("QiRealm")and lp.Stats.QiRealm.Value or 0 local pRealm=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("PhysiqueRealm")and lp.Stats.PhysiqueRealm.Value or 0 local qReadyAmount=q and q.cost and(q.currentAmount or 0)>=q.cost local pReadyAmount=p and p.cost and(p.currentAmount or 0)>=p.cost
if qReadyAmount and not pReadyAmount then
return "physique"end
if pReadyAmount and not qReadyAmount then
return "qi"end
if q and q.requiredPhysiqueRealm and pRealm<q.requiredPhysiqueRealm and(q.percent or 0)>=0.99 then
return "physique"end
if p and p.requiredQiRealm and qRealm<p.requiredQiRealm and(p.percent or 0)>=0.99 then
return "qi"end
if q and not q.cost then return "physique"end
if p and not p.cost then return "qi"end local qSt=getUnlockedStations("Qi")[1]
 local pSt=getUnlockedStations("Physique")[1]local statsF=lp:FindFirstChild("Stats")local qAreaMult=math.max(1,tonumber(lp:GetAttribute("CurrentQiAreaMultiplier"))or 1)local pAreaMult=math.max(1,tonumber(lp:GetAttribute("CurrentPhysiqueAreaMultiplier"))or 1)local qGain=(statsF and statsF:FindFirstChild("TotalQiGain")and tonumber(statsF.TotalQiGain.Value)or 1)/qAreaMult
 local pGain=(statsF and statsF:FindFirstChild("TotalPhysiqueGain")and tonumber(statsF.TotalPhysiqueGain.Value)or 1)/pAreaMult local qRem=q and math.max(0,(q.cost or 1)-(q.currentAmount or 0))or math.huge local pRem=p and math.max(0,(p.cost or 1)-(p.currentAmount or 0))or math.huge local qEta=qRem/math.max(1,qGain*(qSt and qSt.mult or 1))local pEta=pRem/math.max(1,pGain*(pSt and pSt.mult or 1))return(qEta<=pEta)and "qi"or "physique"end
local BOSS_DROP_DEFS={{mob="HeartDemon",cave=false,minHpRatio=0.25,cd=90,titles={"UnshakenDaoHeart"},skills={"RiftSlash","DharmaAvatar","RiftTear"},blood={"HeartDemon","WhiteTiger","AzureDragon"}},{mob="AzureDragon",cave=false,minHpRatio=0.25,cd=90,titles={"AzureDragonSlayer"},skills={"HeavenlyThunder","AzureSword"},blood={"AzureDragon","VermillionBird"}},
{mob="SwordPatriarch",cave=false,minHpRatio=0.25,cd=90,blood={"Celestial","AzureDragon","WhiteTiger","VermillionBird"}},{mob="Xuemang",variants={"SeaSerpent"},cave=true,minHpRatio=0.22,cd=90,fallbackPos=Vector3.new(-24494,513,309),titles={"BloodMistSlayer"},blood={"BloodMistPython","VermillionBird","TideStalker"}},{mob="SwordMasterBao",cave=false,minHpRatio=0.25,cd=90,titles={"SwordHeart"},blood={"WhiteTiger","Celestial","NineTailedFox"}},
{mob="GiftedSwordDisciple",cave=false,minHpRatio=0.25,cd=90,titles={"SwordHeart"},blood={"Celestial"}},{mob="TideStalker",cave=true,minHpRatio=0.25,cd=90,fallbackPos=Vector3.new(-23750,535,650),titles={"TideWalker"},blood={"TideStalker"}},{mob="BanditBossZheng",cave=false,minHpRatio=0.25,cd=150,onlyMissing=true,titles={"BanditKing"},blood={"SpiritWolf"}},
{mob="RogueSectLeader",cave=false,minHpRatio=0.25,cd=150,onlyMissing=true,blood={"HeartDemon"}},}
local function getDropNeedSnapshot()local now,prev=os.clock(),state.dropNeedSnap
if prev and(now-prev.at<12)then return prev end local ts0=state.cachedTitleState
 local snap={at=now,titles=(ts0 and ts0.owned)or(prev and prev.titles)or{},skills=prev and prev.skills or{},bloodOwned=prev and prev.bloodOwned or{},bloodEss=prev and prev.bloodEss or{},activeBlood=prev and prev.activeBlood,cap=prev and prev.cap or 30,}local getT=R.GetTitleState or Remotes:FindFirstChild("GetTitleState")if getT then local okT,ts=safeInvoke(getT,5.5)if okT and type(ts)=="table"and type(ts.owned)=="table"then
snap.titles=ts.owned
state.cachedTitleState=ts
end
end local okS,ss=safeInvoke(R.GetSkillState,5.5)if okS and type(ss)=="table"and type(ss.ownedSkills)=="table"then snap.skills=ss.ownedSkills end local br=R.BloodlineRequest or Remotes:FindFirstChild("BloodlineRequest")if br then local okB,r1,r2,r3=safeInvoke(br,5.5,"state")local bs=okB and r1 and((type(r3)=="table"and r3)or(type(r2)=="table"and r2))if type(bs)=="table"then
if type(bs.owned)=="table"then snap.bloodOwned=bs.owned end
if type(bs.essence)=="table"then snap.bloodEss=bs.essence end
snap.activeBlood=bs.active
snap.cap=math.floor(tonumber(bs.cap)or 30)end
end
state.dropNeedSnap=snap
return snap
end
local function collectReadyBosses(allowCave)local _,myHum=getChar()if not myHum or myHum.Health<=0 then return{}end local myHp=myHum.MaxHealth
 local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")if not am then return{}end local now=os.clock()
 local inCave=isInCaveNow()if allowCave==nil then
allowCave=inCave or(now-(state.lastCaveBossHunt or 0)>=150)end local snap=getDropNeedSnapshot()local dangers=getDangerMobs(nil)local okTC,TC=pcall(function()return require(ReplicatedStorage.Modules.TitleConfig)end)
 local titleMap=okTC and type(TC)=="table"and TC.Titles or nil local out={}for _,def in ipairs(BOSS_DROP_DEFS)do
if allowCave or not def.cave then local needScore,majorNeed,hardNeed=0,false,false
for _,tid in ipairs(def.titles or{})do
if not snap.titles[tid]then local b=titleMap and titleMap[tid]and titleMap[tid].bonus
if b and b.kind=="maxHealth"then
needScore+=6
else
needScore+=40
majorNeed=true
end
end
end
for _,sid in ipairs(def.skills or{})do
if not snap.skills[sid]then needScore+=45;majorNeed=true;hardNeed=true end
end
for _,bid in ipairs(def.blood or{})do local bo=snap.bloodOwned[bid]if not bo then
needScore+=((tonumber(snap.bloodEss[bid])or 0)>=30 and 50 or 35)majorNeed=true
hardNeed=true
else local pur=tonumber(type(bo)=="table"and bo.purity or 0)or 0
if pur<snap.cap then
if snap.activeBlood==bid then
needScore+=22
majorNeed=true
else
needScore+=8
end
end
end
end
if(not inCave or def.cave or majorNeed)and(not def.onlyMissing or needScore>=25)then local mSet={[def.mob]=true}for _,v in ipairs(def.variants or{})do mSet[v] =true end local bestMob,bestHp=nil,-1
for _,m in ipairs(am:GetChildren())do
if mSet[m:GetAttribute("MobId")]then local mh=m:FindFirstChildOfClass("Humanoid")local mr=m:FindFirstChild("HumanoidRootPart")if mh and mh.Health>0 and mh.MaxHealth>bestHp then local nearDanger=false
if mr then
for _,dg in ipairs(dangers)do
if dg.mob~=m and((dg.rank=="SuperBoss"and(mr.Position-dg.pos).Magnitude<320)or(dg.ratio>=5 and(mr.Position-dg.pos).Magnitude<125))then
nearDanger=true
break
end
end
end
if not nearDanger then
bestMob=m
bestHp=mh.MaxHealth
end
end
end
end
if bestMob then local cid=tostring(bestMob:GetAttribute("MobId")or bestMob.Name)if myHp>=bestHp*def.minHpRatio and(state.bossHuntCooldowns[cid]or 0)<=now then local speedBonus=(bestHp<=myHp*0.05 and 25)or(bestHp<=myHp*0.40 and 12 or 0)table.insert(out,{def=def,mob=bestMob,cid=cid,hp=bestHp,fast=(bestHp<=myHp*0.45),majorNeed=majorNeed,hardNeed=hardNeed,score=needScore+speedBonus})end
end
end
end
end
table.sort(out,function(a,b)return a.score>b.score end)return out
end
local function isBossMob(mob,mHum,myHum)if not mob then return false end local rank=tostring(mob:GetAttribute("MobRank")or "")if rank=="Boss"or rank=="SuperBoss"or rank=="MiniBoss"then
return true
end
if mHum and myHum and mHum.MaxHealth>=myHum.MaxHealth*2.5 then
return true
end
return false
end
local function hasReadyOpBossHunt(forTrainInterrupt)if not state.autoBossHunt or state.bossRecovery or isInTrialOrBreakthrough()then return false end local elapsed=os.clock()-(state.lastBossHunt or 0)
 local minCd=forTrainInterrupt and 240 or 90
if elapsed<minCd then
if not forTrainInterrupt or elapsed<120 then return false end
for _,item in ipairs(collectReadyBosses(nil))do
if item.hardNeed then return true end
end
return false
end local list=collectReadyBosses(nil)if forTrainInterrupt then local caveElapsed=os.clock()-(state.lastCaveBossHunt or 0)for _,item in ipairs(list)do
if item.majorNeed and(not item.def.cave or caveElapsed>=240)then
return true
end
end
return false
end
return #list>0
end
local function shouldFarmStonesForManual()if not state.autoManuals or state.bossRecovery or isInTrialOrBreakthrough()then return false end local offer=state.merchantTargetOffer
if not offer or not offer.price then return false end local resetAt=state.lastMerchantManualResetAt or 0
 local now=os.clock()if resetAt<=0 or(resetAt-now)<150 then return false end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and lp.Stats.SpiritStones.Value or 0
if stones>=offer.price then return false end
return stones>=offer.price*0.45 or(offer.price-stones)<=15000000
end
local function farmStonesForManual()local offer=state.merchantTargetOffer
if not offer then return false end
autoEquipBestTitle("Stones")local gEnv=getgenv and getgenv().__TocEnv local fightFn=gEnv and gEnv.fightMobs local huntFn=gEnv and gEnv.huntOpBossDrops local deadline=math.min(os.clock()+180,(state.lastMerchantManualResetAt or(os.clock()+180))-75)while state.running and state.autoQuest and shouldFarmStonesForManual()and os.clock()<deadline do local stones=lp.Stats.SpiritStones.Value
state.questText="Smart Farm: "..tostring(offer.name)state.objText=string.format("Spirit Stones %.3g / %.3g",stones,offer.price)if huntFn and huntFn(nil)then
elseif fightFn then local _,myHum=getChar()local myHp=myHum and myHum.MaxHealth or 1000 local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")local bestId,bestHp=nil,-1
if am then local dangers=getDangerMobs(nil)for _,m in ipairs(am:GetChildren())do local mId=tostring(m:GetAttribute("MobId")or m.Name)local mh=m:FindFirstChildOfClass("Humanoid")local mr=m:FindFirstChild("HumanoidRootPart")if mh and mh.Health>0 then local nearDanger=false
if mr then
for _,dg in ipairs(dangers)do
if dg.mob~=m and((dg.rank=="SuperBoss"and(mr.Position-dg.pos).Magnitude<320)or(dg.ratio>=5 and(mr.Position-dg.pos).Magnitude<125))then
nearDanger=true
break
end
end
end local bossM=isBossMob(m,mh,myHum)local maxRatio=bossM and 2.5 or 1.25
if not nearDanger and mh.MaxHealth<=myHp*maxRatio and mh.MaxHealth>bestHp then
bestHp=mh.MaxHealth
bestId=mId
end
end
end
end
if not bestId then
task.wait(1)break
end
fightFn({mob=bestId,text="Farming Spirit Stones: "..bestId},function()local curS=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and lp.Stats.SpiritStones.Value or 0
return not state.running or not state.autoQuest or curS>=offer.price or os.clock()>=deadline
or isInTrialOrBreakthrough()or hasReadyOpBossHunt()end,nil)else
break
end
end
return true
end
local function isChestClaimMine(model)local claimSide=model:GetAttribute("ClaimSide")if claimSide~=nil then local sid=lp:GetAttribute("SectId")local mySide=(sid~=nil and sid~=""and sid~=0)and("sect:"..tostring(sid))or("solo:"..tostring(lp.UserId))if claimSide~=mySide then return false end
end local cu=model:GetAttribute("ClaimUsers")return type(cu)~="string"or cu:find(","..tostring(lp.UserId)..",",1,true)~=nil
end
local function isChestUnavailable(ch,srvNow)if not ch or not ch.Parent or ch:GetAttribute("OpenedAt")~=nil or ch:GetAttribute("VanishAt")~=nil then
return true
end
return(tonumber(ch:GetAttribute("ClaimUntil"))or 0)>(srvNow or workspace:GetServerTimeNow())and not isChestClaimMine(ch)end
local function classifyChest(ch,nameHint,pathHint,isBuried)if isBuried then
return "Buried",0,"[Map] Buried Chest",false,{75,215,210}end local tier=ch and tonumber(ch:GetAttribute("Tier"))or nil
 local rawName=tostring((ch and ch.Name)or nameHint or pathHint or "")local low=string.lower(rawName)if not tier or tier<1 or tier>5 then
if low:find("immortal",1,true)then
tier=5
elseif low:find("heaven",1,true)then
tier=4
elseif low:find("earth",1,true)then
tier=3
elseif low:find("spirit",1,true)then
tier=2
elseif low:find("mortal",1,true)then
tier=1
end
end local jade=(ch and ch:GetAttribute("GivesJade")==true)or(tier~=nil and tier>=3)local def=tier and CHEST_TIER_DEFS[tier]if def then local lbl=jade and string.format("[T%d %s ★Jade]",tier,def.name)or string.format("[T%d %s]",tier,def.name)return def.key,tier,lbl,jade,def.color
end
return "T1",1,"[T1? Unknown]",jade,{185,190,200}end
local function isChestAllowed(tierKey,isGuarded)if isGuarded and state.chestIncludeGuarded==false then
return false
end
if state.chestCollectAll~=false then
return true
end local cf=state.chestFilter
if type(cf)~="table"then
return true
end
return cf[tierKey or "T1"]==true
end
local function scanLiveMapChests()local _,_,myHrp=getChar()local now,srvNow=os.clock(),workspace:GetServerTimeNow()local out,seenPos={},{}local function calcDist(pos)return(myHrp and pos)and math.floor((pos-myHrp.Position).Magnitude+0.5)or-1
end local wi=workspace:FindFirstChild("WorldInheritance")if wi then
for _,ch in ipairs(wi:GetChildren())do
if ch:IsA("Model")and ch:GetAttribute("Live")~=false and not isChestUnavailable(ch,srvNow)then local body=ch:FindFirstChild("Body")local pp=ch:FindFirstChild("OpenPrompt",true)local pos=(body and body:IsA("BasePart")and body.Position)or ch:GetPivot().Position
if pos then
table.insert(seenPos,pos)end local isGuarded=(ch:GetAttribute("Guarded")==true and(tonumber(ch:GetAttribute("GuardsLeft"))or 0)>0)or ch:GetAttribute("Sealed")==true local isSealedEv=ch:GetAttribute("Event")~=nil and(isGuarded or not(pp and pp.Enabled))local tKey,tierNum,tLabel,jade,tColor=classifyChest(ch,ch.Name,nil,false)
 local key=pos and string.format("WI:%s:%s:%d:%d",ch.Name,tostring(ch:GetAttribute("SpawnedAt")or 0),math.floor(pos.X+0.5),math.floor(pos.Z+0.5))or ch.Name local stText
if isSealedEv then
stText="Sealed Event"elseif not isChestAllowed(tKey,isGuarded)then
stText="Filtered Out"elseif(state.chestCooldowns[key]or 0)>now then
stText="Cooldown"elseif isGuarded then local gl=tonumber(ch:GetAttribute("GuardsLeft"))or 0
stText=gl>0 and("Guarded ("..tostring(gl)..")")or "Guarded"else
stText="Ready"end
table.insert(out,{name=ch.Name,tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,color=tColor,dist=calcDist(pos),status=stText,guarded=isGuarded,sealedEvent=isSealedEv,})end
end
end local pres=ReplicatedStorage:FindFirstChild("QiSense")and ReplicatedStorage.QiSense:FindFirstChild("Presences")if pres then
for _,cfg in ipairs(pres:GetChildren())do
if cfg:GetAttribute("Kind")=="Chest"then local pathTarget=cfg:GetAttribute("Path")local m=pathTarget and resolvePath(pathTarget)or nil local pos=toVec3(cfg:GetAttribute("Position"))if not pos and m then local body=m:FindFirstChild("Body")pos=(body and body:IsA("BasePart")and body.Position)or(m:IsA("Model")and m:GetPivot().Position)or(m:IsA("BasePart")and m.Position)or nil
end local dup=false
if pos then
for _,sp in ipairs(seenPos)do
if(sp-pos).Magnitude<=28 then
dup=true
break
end
end
end
if not dup and(not m or(m:IsA("Model")and not isChestUnavailable(m,srvNow)))then local nmHint=cfg:GetAttribute("Name")or cfg.Name local tKey,tierNum,tLabel,jade,tColor=classifyChest(m,nmHint,pathTarget,false)local isEv=(cfg.Name=="SealEvent")or(pathTarget~=nil and pathTarget:find("SealEvent",1,true)~=nil)local stText=isEv and "Sealed Event"or(isChestAllowed(tKey,false)and "Ready (Far)"or "Filtered Out")table.insert(out,{
name=tostring(nmHint),tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,color=tColor,dist=calcDist(pos),status=stText,sealedEvent=isEv,})end
end
end
end local bq=workspace:FindFirstChild("BuriedQi")if bq then
for _,part in ipairs(bq:GetChildren())do
if part.Name=="MapChest"and part:IsA("BasePart")then local pos=part.Position local key=string.format("MC:%d:%d",math.floor(pos.X+0.5),math.floor(pos.Z+0.5))local tKey,tierNum,tLabel,jade,tColor=classifyChest(part,part.Name,nil,true)local stText=(not isChestAllowed(tKey,false)and "Filtered Out")or((state.chestCooldowns[key]or 0)>now and "Cooldown"or "Ready")table.insert(out,{
name="Buried Map Chest",tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,color=tColor,dist=calcDist(pos),status=stText,})end
end
end
table.sort(out,function(a,b)if a.tier~=b.tier then return a.tier>b.tier end
return a.dist<b.dist
end)return out
end
local function getReadyMapChests(trainMult)if not state.autoChests or state.bossRecovery or isInTrialOrBreakthrough()then return{}end local _,myHum,myHrp=getChar()if not myHum or myHum.Health<=0 or not myHrp then return{}end local myHp,now,srvNow=myHum.MaxHealth,os.clock(),workspace:GetServerTimeNow()
 local curQiR=lp.Stats and lp.Stats:FindFirstChild("QiRealm")and lp.Stats.QiRealm.Value or 0 local maxSurfRad=(curQiR>=9)and 7050 or MAX_SURFACE_RADIUS local jadeCur=tonumber(lp:GetAttribute("InheritanceJade"))or 0 local jadeCap=tonumber(lp:GetAttribute("InheritanceJadeCap"))or 5 local jadeCapped=(jadeCap>0)and(jadeCur>=jadeCap)
 local effTrainMult=math.max(tonumber(trainMult)or 0,tonumber(state.activeTrainMult)or 0,tonumber(state.peakTrainMult)or 0)if jadeCapped and(state.skipLowChestsAtEndgame~=false)and effTrainMult<1000000 and(now-(state.peakTrainMultAt or 0)>=60)then
state.peakTrainMultAt=now local bestQ=getUnlockedStations("Qi",nil,true)[1]local bestP=getUnlockedStations("Physique",nil,true)[1]local bestM=math.max(bestQ and tonumber(bestQ.mult)or 0,bestP and tonumber(bestP.mult)or 0)state.peakTrainMult=math.max(state.peakTrainMult or 0,bestM)effTrainMult=math.max(effTrainMult,state.peakTrainMult)end local skipLowAtEndgame=jadeCapped and(state.skipLowChestsAtEndgame~=false)and(effTrainMult>=1000000)
 local dangers=getDangerMobs(nil)local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")local list,seenPos={},{}local function canVisitPos(pos,ignoreGuards)if not pos or isCavePos(pos)or Vector2.new(pos.X-WORLD_CENTER.X,pos.Z-WORLD_CENTER.Z).Magnitude>maxSurfRad then
return false
end
for _,dg in ipairs(dangers)do
if not(ignoreGuards and dg.mob:GetAttribute("WorldInheritanceGuard")~=nil)then local d=(dg.pos-pos).Magnitude
if(dg.rank=="SuperBoss"and d<280)or(dg.ratio>=5 and d<110)then
return false
end
end
end
return true
end local wi=workspace:FindFirstChild("WorldInheritance")if wi then
for _,ch in ipairs(wi:GetChildren())do
if ch:IsA("Model")and ch:GetAttribute("Live")~=false and not isChestUnavailable(ch,srvNow)then local body=ch:FindFirstChild("Body")local pp=ch:FindFirstChild("OpenPrompt",true)local pos=(body and body:IsA("BasePart")and body.Position)or ch:GetPivot().Position local isGuarded=(ch:GetAttribute("Guarded")==true and(tonumber(ch:GetAttribute("GuardsLeft"))or 0)>0)or ch:GetAttribute("Sealed")==true
 local isSealedEvent=ch:GetAttribute("Event")~=nil and(isGuarded or not(pp and pp.Enabled))if pos then table.insert(seenPos,pos)end
if pos and not isSealedEvent and(not pp or pp.Enabled or isGuarded)and canVisitPos(pos,isGuarded)then local key=string.format("WI:%s:%s:%d:%d",ch.Name,tostring(ch:GetAttribute("SpawnedAt")or 0),math.floor(pos.X+0.5),math.floor(pos.Z+0.5))if(state.chestCooldowns[key]or 0)<=now then local safeGuards=true
if isGuarded and am then
for _,m in ipairs(am:GetChildren())do
if m:GetAttribute("WorldInheritanceGuard")~=nil then local mh=m:FindFirstChildOfClass("Humanoid")local mr=m:FindFirstChild("HumanoidRootPart")if mh and mh.Health>0 and mr and(mr.Position-pos).Magnitude<=125 and mh.MaxHealth>myHp*2.8 then
safeGuards=false;break
end
end
end
end
if safeGuards then local tKey,tier,tLabel,jade=classifyChest(ch,ch.Name,nil,false)if isChestAllowed(tKey,isGuarded)and not(skipLowAtEndgame and tier>=1 and tier<=3)then local dist=(pos-myHrp.Position).Magnitude local jadeBonus=(jade and not jadeCapped)and 180 or 0
table.insert(list,{key=key,model=ch,prompt=pp,pos=pos,guarded=isGuarded,dist=dist,tierKey=tKey,tier=tier,tierLabel=tLabel,jade=jade,score=jadeBonus+tier*35+(isGuarded and-80 or 200)-dist*0.03,})end
else
state.chestCooldowns[key]=now+90
end
end
end
end
end
end local pres=ReplicatedStorage:FindFirstChild("QiSense")and ReplicatedStorage.QiSense:FindFirstChild("Presences")if pres then
for _,cfg in ipairs(pres:GetChildren())do
if cfg:GetAttribute("Kind")=="Chest"and cfg.Name~="SealEvent"then local pathTarget=cfg:GetAttribute("Path")local m=pathTarget and resolvePath(pathTarget)or nil local pos=toVec3(cfg:GetAttribute("Position"))if not pos and m then local body=m:FindFirstChild("Body")pos=(body and body:IsA("BasePart")and body.Position)or(m:IsA("Model")and m:GetPivot().Position)or(m:IsA("BasePart")and m.Position)or nil
end local key=pos and string.format("QP:%s:%d:%d",cfg.Name,math.floor(pos.X+0.5),math.floor(pos.Z+0.5))if key and(not pathTarget or not pathTarget:find("SealEvent",1,true))and(state.chestCooldowns[key]or 0)<=now and canVisitPos(pos,false)then local dup=false
for _,sp in ipairs(seenPos)do
if(sp-pos).Magnitude<=28 then dup=true;break end
end
if not dup and(not m or(m:IsA("Model")and not isChestUnavailable(m,srvNow)))then local tKey,tierNum,tLabel,jade=classifyChest(m,cfg:GetAttribute("Name")or cfg.Name,pathTarget,false)local isG=(m~=nil)and((m:GetAttribute("Guarded")==true and(tonumber(m:GetAttribute("GuardsLeft"))or 0)>0)or m:GetAttribute("Sealed")==true)if isChestAllowed(tKey,isG)and not(skipLowAtEndgame and tierNum>=1 and tierNum<=3)then local dist=(pos-myHrp.Position).Magnitude
 local jadeBonus=(jade and not jadeCapped)and 180 or 0
table.insert(list,{key=key,model=m,path=pathTarget,pos=pos,guarded=isG,dist=dist,nameHint=cfg:GetAttribute("Name")or cfg.Name,tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,score=jadeBonus+tierNum*35+120-dist*0.03,})end
end
end
end
end
end local bq=workspace:FindFirstChild("BuriedQi")if bq then
for _,part in ipairs(bq:GetChildren())do
if part.Name=="MapChest"and part:IsA("BasePart")then local pos=part.Position local key=string.format("MC:%d:%d",math.floor(pos.X+0.5),math.floor(pos.Z+0.5))if(state.chestCooldowns[key]or 0)<=now and canVisitPos(pos,false)then local tKey,tierNum,tLabel,jade=classifyChest(part,part.Name,nil,true)if isChestAllowed(tKey,false)then local dist=(pos-myHrp.Position).Magnitude
table.insert(list,{key=key,model=part,prompt=part:FindFirstChildWhichIsA("ProximityPrompt"),pos=pos,isBuried=true,dist=dist,tierKey=tKey,tier=tierNum,tierLabel=tLabel,jade=jade,score=260-dist*0.03,})end
end
end
end
end
table.sort(list,function(a,b)return a.score>b.score end)return list
end
local function hasReadyMapChest(force,allowDuringRecovery,trainMult)if not state.autoChests or(state.bossRecovery and not allowDuringRecovery)or isInTrialOrBreakthrough()or isInCaveNow()then
state._chestReadyHint=false
return false
end local now=os.clock()if not force and not state._chestReadyHint and now-(state.lastChestCheck or 0)<8 then
return false
end
state.lastChestCheck=now local ready=#getReadyMapChests(trainMult)>0
state._chestReadyHint=ready
return ready
end
E.classifyChest,E.collectReadyBosses,E.ensurePillBuff,E.farmStonesForManual,E.findQiAreaPart,E.getReadyMapChests,E.getUnlockedStations,E.hasReadyMapChest=classifyChest,collectReadyBosses,ensurePillBuff,farmStonesForManual,findQiAreaPart,getReadyMapChests,getUnlockedStations,hasReadyMapChest
E.hasReadyOpBossHunt,E.hasTrainingTool,E.isBossMob,E.isChestAllowed,E.isChestUnavailable,E.isCurrentlyInTargetZone,E.isOpenSkyStandable,E.pickFastestStatToFarm=hasReadyOpBossHunt,hasTrainingTool,isBossMob,isChestAllowed,isChestUnavailable,isCurrentlyInTargetZone,isOpenSkyStandable,pickFastestStatToFarm
E.resolveZoneStandPos,E.scanLiveMapChests,E.shouldFarmStonesForManual,E.tryBreakthrough=resolveZoneStandPos,scanLiveMapChests,shouldFarmStonesForManual,tryBreakthrough
