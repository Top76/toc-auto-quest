local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ProximityPromptService,ReplicatedStorage=game:GetService("ProximityPromptService"),game:GetService("ReplicatedStorage")
local CAVE_ENTRANCE_POS,R,RARITY_RANK,Remotes,SHRINE_FALLBACK_POS,buildNavExcludes,diagLog,ensureFlight,getChar,getDangerMobs=E.CAVE_ENTRANCE_POS,E.R,E.RARITY_RANK,E.Remotes,E.SHRINE_FALLBACK_POS,E.buildNavExcludes,E.diagLog,E.ensureFlight,E.getChar,E.getDangerMobs
local getPromptPos,invokeShrineActionAt,isCavePos,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInSectBaseNow,isInTrialOrBreakthrough,isTravelScreenLoading,isYellowSpringsPos=E.getPromptPos,E.invokeShrineActionAt,E.isCavePos,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInSectBaseNow,E.isInTrialOrBreakthrough,E.isTravelScreenLoading,E.isYellowSpringsPos
local leaveStation,lp,pickClearApproachPos,safeInvoke,safeRequestStreamAround,sphereCollidable,state,touchLoopBeat,travelTo,tryShrineFastTravel=E.leaveStation,E.lp,E.pickClearApproachPos,E.safeInvoke,E.safeRequestStreamAround,E.sphereCollidable,E.state,E.touchLoopBeat,E.travelTo,E.tryShrineFastTravel
local trySmartRespawnReturn,tryVoidTearFastTravel=E.trySmartRespawnReturn,E.tryVoidTearFastTravel
local function triggerPrompt(prompt,offset,fastRush,verifyFn)if not prompt or not prompt.Parent then return false end local pPos=prompt.Parent:IsA("BasePart")and prompt.Parent.Position
or(prompt.Parent:IsA("Attachment")and prompt.Parent.WorldPosition)or(prompt.Parent:IsA("Model")and prompt.Parent:GetPivot().Position)if not pPos then return false end local function logPF(reason,distV)diagLog("MOVE","PROMPT_FAIL",{action=tostring(prompt.ActionText or prompt.Name or ""):sub(1,28),obj=tostring(prompt.Parent and prompt.Parent.Name or ""):sub(1,28),dist=math.floor((distV or 999)*10)/10,hold=tonumber(prompt.HoldDuration)or 0,ok=false,
reason=reason,})end local wallExP,groundExP=buildNavExcludes()local prefDir=nil
if prompt.Parent:IsA("BasePart")then
prefDir=prompt.Parent.CFrame.LookVector
elseif prompt.Parent.Parent then local parRoot=prompt.Parent.Parent:FindFirstChild("HumanoidRootPart")if parRoot and parRoot:IsA("BasePart")then
prefDir=parRoot.CFrame.LookVector
end
end local dest
if offset==nil then
dest=pickClearApproachPos(pPos,3.5,wallExP,groundExP,prefDir)else local offFlat=Vector3.new(offset.X,0,offset.Z)if offFlat.Magnitude>0.5 and sphereCollidable(pPos+Vector3.new(0,1.8,0),offFlat,0.9,wallExP)then
dest=pickClearApproachPos(pPos,math.max(2.8,offFlat.Magnitude),wallExP,groundExP,prefDir)else
dest=pPos+offset
end
end local actLim=math.min((tonumber(prompt.MaxActivationDistance)or 10)-0.6,11.2)local _,hum0,hrp=getChar()if not hrp then return false end
if(hrp.Position-pPos).Magnitude<=actLim+6 and isFlightBusyOrResidual(hum0,hrp)then
ensureFlight(false)_,hum0,hrp=getChar()if not hrp then return false end
end
if(hrp.Position-pPos).Magnitude>actLim then local promptStop=nil
if fastRush then
promptStop=function()if not prompt or not prompt.Parent or not prompt.Enabled then return true end local _,_,rNow=getChar()return rNow~=nil and(rNow.Position-pPos).Magnitude<=actLim
end
end
if not travelTo(dest,promptStop)then
_,_,hrp=getChar()local dFail=hrp and(hrp.Position-pPos).Magnitude or 999
if not hrp or dFail>math.min((tonumber(prompt.MaxActivationDistance)or 10)-0.3,11.5)then
logPF("travel_fail",dFail)return false
end
end
end local _,hum1,hrp1=getChar()hrp=hrp1
if not hrp then return false end
if isFlightBusyOrResidual(hum1,hrp)then
ensureFlight(false)_,hum1,hrp=getChar()if not hrp then return false end
end local maxTriggerRange=math.min((tonumber(prompt.MaxActivationDistance)or 10)-0.3,11.5)if(hrp.Position-pPos).Magnitude>maxTriggerRange then
if hum1 and hum1.Parent then local walkT=os.clock()while state.running and hrp and hrp.Parent and hum1 and hum1.Parent
and(hrp.Position-pPos).Magnitude>actLim and os.clock()-walkT<1.4 do
hum1:MoveTo(dest)task.wait(0.05)end
if hrp and hrp.Parent and hum1 and hum1.Parent then hum1:MoveTo(hrp.Position)end
end
if not hrp or(hrp.Position-pPos).Magnitude>maxTriggerRange then
travelTo(dest,nil)_,hum1,hrp=getChar()if not hrp then return false end
if isFlightBusyOrResidual(hum1,hrp)then ensureFlight(false)end
_,hum1,hrp=getChar()if not hrp or(hrp.Position-pPos).Magnitude>maxTriggerRange then
logPF("out_of_range",hrp and(hrp.Position-pPos).Magnitude or 999)return false
end
end
end
if isFlyingNow()then
logPF("still_flying",hrp and(hrp.Position-pPos).Magnitude or 999)return false
end
if fastRush and hum1 and hum1.Parent and hrp and hrp.Parent then local landT=os.clock()while state.running and hum1.Parent and hum1.FloorMaterial==Enum.Material.Air and os.clock()-landT<0.25 do
task.wait(0.03)end local closeDist=(prompt.RequiresLineOfSight==false)and math.min(actLim,10.5)or math.min(actLim,6.2)if(hrp.Position-pPos).Magnitude>closeDist then local stepT=os.clock()while state.running and hrp.Parent and hum1.Parent and(hrp.Position-pPos).Magnitude>closeDist and os.clock()-stepT<0.45 do
hum1:MoveTo(pPos)task.wait(0.04)end
if hrp.Parent and hum1.Parent then hum1:MoveTo(hrp.Position)end
end
end local shown=false local c=ProximityPromptService.PromptShown:Connect(function(p)if p==prompt then shown=true end
end)if not fastRush then
if Vector3.new(pPos.X-hrp.Position.X,0,pPos.Z-hrp.Position.Z).Magnitude>0.2 then
workspace.CurrentCamera.CFrame=CFrame.lookAt(hrp.Position+Vector3.new(0,3,-5),pPos)end local t=os.clock()while not(shown or prompt.Enabled==false)and os.clock()-t<0.7 do
task.wait(0.05)end
end
if not prompt.Enabled then
c:Disconnect()logPF("disabled",hrp and(hrp.Position-pPos).Magnitude or 999)return false
end local prevStation=lp:GetAttribute("CurrentTrainingStation")local prevType=lp:GetAttribute("TrainingType")local prevShrineOpen=lp:GetAttribute("ShrinePanelOpen")local pg=lp:FindFirstChild("PlayerGui")local dlg=pg and pg:FindFirstChild("Dialogue")local holdDur=tonumber(prompt.HoldDuration)or 0 local isDigPrompt=(prompt.Name=="Dig"or tostring(prompt.ActionText):lower()=="dig")local function isNowTriggered()
if verifyFn and verifyFn()then return true end
return(lp:GetAttribute("CurrentTrainingStation")~=prevStation)or(lp:GetAttribute("TrainingType")~=prevType)or(lp:GetAttribute("ShrinePanelOpen")~=prevShrineOpen)or(dlg and dlg.Enabled==true)end
if isDigPrompt and holdDur>0 then local _,hmPre,hrpPre=getChar()if hmPre and hrpPre and(hrpPre.Position-pPos).Magnitude>4.5 then local tWalkD=os.clock()while state.running and hmPre.Parent and hrpPre.Parent and(hrpPre.Position-pPos).Magnitude>4.3 and os.clock()-tWalkD<1.2 do
hmPre:MoveTo(pPos)task.wait(0.05)end
if hmPre.Parent and hrpPre.Parent then hmPre:MoveTo(hrpPre.Position)end
end
if lp:GetAttribute("Skill_QiSense_Active")~=true then
pcall(function()R.RequestSkill:FireServer("QiSense","Toggle")end)task.wait(0.25)end
if fastRush and Vector3.new(pPos.X-hrp.Position.X,0,pPos.Z-hrp.Position.Z).Magnitude>0.2 then
workspace.CurrentCamera.CFrame=CFrame.lookAt(hrp.Position+Vector3.new(0,3,-5),pPos)end local twS=os.clock()while not shown and os.clock()-twS<0.55 and prompt.Enabled and prompt.Parent do
task.wait(0.04)end
if prompt.Enabled and prompt.Parent then local _,hmD,hrpD=getChar()if hmD and hrpD then pcall(function()hmD:MoveTo(hrpD.Position)end)end
state._inPromptHold=true
pcall(function()prompt:InputHoldBegin()end)local hEnd=os.clock()+holdDur+0.55
while os.clock()<hEnd and prompt.Enabled and prompt.Parent and state.running do task.wait(0.06)end
pcall(function()prompt:InputHoldEnd()end)state._inPromptHold=false
end
else
fireproximityprompt(prompt)if holdDur>0 then local tw=os.clock()while not isNowTriggered()and os.clock()-tw<0.45 do
task.wait(0.03)end
if not isNowTriggered()and prompt.Enabled and prompt.Parent then local twS=os.clock()while not shown and os.clock()-twS<0.30 do
task.wait(0.03)end
state._inPromptHold=true
pcall(function()prompt:InputHoldBegin()end)task.wait(holdDur+0.14)pcall(function()prompt:InputHoldEnd()end)state._inPromptHold=false
end
end
end
c:Disconnect()if verifyFn then local vt=os.clock()while not verifyFn()and os.clock()-vt<0.65 do
task.wait(0.04)end local vOk=verifyFn()==true
if not vOk then logPF("verify_fail",hrp and(hrp.Position-pPos).Magnitude or 999)end
return vOk
end
return true
end
do local e=getgenv and getgenv().__TocEnv
if not e and getgenv then
e={}getgenv().__TocEnv=e
end
if e then
e.travelTo=travelTo
e.triggerPrompt=triggerPrompt
end
end
local CAVE_GROTTO_EXIT_POS=Vector3.new(-24088.5,607.8,-1.6)
local CAVE_ABYSS_EXIT_POS=Vector3.new(-24455.3,518.1,51.5)
local function isDeepAbyssCavePos(p)return p~=nil and isCavePos(p)and((p.X<=-24040 and p.Z>=35)or(p.Z>=640 and p.X<=-23850))end
local function findCaveArchPrompt(wantExit)if not wantExit then local props=workspace:FindFirstChild("Map")and workspace.Map:FindFirstChild("Props")local arch=props and props:FindFirstChild("Other")and props.Other:FindFirstChild("CaveArch")local pr=arch and arch:FindFirstChildWhichIsA("ProximityPrompt",true)if pr then return pr end
else local _,_,hrp=getChar()local p=hrp and hrp.Position local preferAbyss=isDeepAbyssCavePos(p)local cave=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("Cave")local arches=cave and cave:FindFirstChild("Arches")local grottoArch=arches and arches:FindFirstChild("GrottoArch")local abyssArch=arches and arches:FindFirstChild("AbyssArch")local gPr=grottoArch and grottoArch:FindFirstChildWhichIsA("ProximityPrompt",true)
 local aPr=abyssArch and abyssArch:FindFirstChildWhichIsA("ProximityPrompt",true)if preferAbyss then
if aPr then return aPr end
if cave and p and(p-CAVE_ABYSS_EXIT_POS).Magnitude<=120 then local bestAbyssPr,bestAbyssD=nil,120
for _,d in ipairs(cave:GetDescendants())do
if d:IsA("ProximityPrompt")then local dp=getPromptPos(d)local dd=dp and(dp-CAVE_ABYSS_EXIT_POS).Magnitude or math.huge
if dd<bestAbyssD then local act=tostring(d.ActionText):lower()if act:find("exit")or act:find("leave")or d.Name=="CavePrompt"then
bestAbyssD=dd
bestAbyssPr=d
end
end
end
end
if bestAbyssPr then return bestAbyssPr end
end
return nil
end
if gPr then return gPr end
if aPr and p and getPromptPos(aPr)and(getPromptPos(aPr)-p).Magnitude<=120 then return aPr end
if cave then
for _,d in ipairs(cave:GetDescendants())do
if d:IsA("ProximityPrompt")then local act=tostring(d.ActionText):lower()if act:find("exit")or act:find("leave")or d.Name=="CavePrompt"then
return d
end
end
end
end
end
for _,d in ipairs(workspace:GetDescendants())do
if d:IsA("ProximityPrompt")then local act=tostring(d.ActionText):lower()local obj=tostring(d.ObjectText):lower()if wantExit then
if(act:find("exit")or act:find("leave"))and(obj:find("grotto")or obj:find("cave")or d:GetFullName():find("Cave"))then
return d
end
elseif act:find("enter")and obj:find("grotto")then
return d
end
end
end
return nil
end
local ensureCaveState
local function logPortalTransit(portal,dir,method,ok,t0,retries,reason)diagLog("MOVE","PORTAL_TRANSIT",{portal=portal,dir=dir,method=method,ok=ok==true,sec=math.floor((os.clock()-t0)*100)/100,retries=retries or 0,reason=reason or(ok and "ok"or "timeout"),})end
local function ensureYellowSpringsState(wantInYS,stopCond)if lp:GetAttribute("InFallenRift")==true then return false end local _,_,hrp0=getChar()if not hrp0 then return false end local curYS=isYellowSpringsPos(hrp0.Position)if curYS==wantInYS then
 local tW=os.clock()while state.running and os.clock()-tW<15 and(not ProximityPromptService.Enabled or isTravelScreenLoading())do
touchLoopBeat();task.wait(0.12)end local _,_,hW=getChar()if hW and isYellowSpringsPos(hW.Position)==wantInYS then return true end
end local pT0=os.clock()local w1=workspace:FindFirstChild("World1")if wantInYS then local ysTarget=SHRINE_FALLBACK_POS.YellowSprings
if not isInCaveNow()then
if lp:GetAttribute("InCombat")==true or lp:GetAttribute("DangerKind")~=nil then local cWaitEnd=os.clock()+4.5
while state.running and os.clock()<cWaitEnd
and(lp:GetAttribute("InCombat")==true or lp:GetAttribute("DangerKind")~=nil)do
if stopCond and stopCond()then break end local nearSupW=false local _,_,hChkW=getChar()if hChkW then
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-hChkW.Position).Magnitude<=120 then nearSupW=true;break end
end
end
if nearSupW then break end
task.wait(0.2)end
end
if tryVoidTearFastTravel(ysTarget,stopCond)then local _,_,hW=getChar()if hW and isYellowSpringsPos(hW.Position)then logPortalTransit("YellowSprings","enter","VoidTear",true,pT0,0,"ok");return true end
elseif tryShrineFastTravel(ysTarget,stopCond)then local _,_,hW=getChar()if hW and isYellowSpringsPos(hW.Position)then logPortalTransit("YellowSprings","enter","Shrine",true,pT0,0,"ok");return true end
elseif trySmartRespawnReturn(ysTarget,stopCond)then
tryShrineFastTravel(ysTarget,stopCond)local _,_,hW=getChar()if hW and isYellowSpringsPos(hW.Position)then logPortalTransit("YellowSprings","enter","RespawnShrine",true,pT0,0,"ok");return true end
end
if not isInCaveNow()and ensureCaveState then
if not ensureCaveState(true,stopCond)then logPortalTransit("YellowSprings","enter","CavePrereq",false,pT0,0,"cave_enter_fail");return false end
end
end local _,_,hChkYS=getChar()if hChkYS and isYellowSpringsPos(hChkYS.Position)then return true end local sa=w1 and w1:FindFirstChild("Cave")and w1.Cave:FindFirstChild("Arches")and w1.Cave.Arches:FindFirstChild("SpringsArch")
 local pr=sa and sa:FindFirstChildWhichIsA("ProximityPrompt",true)local pPos=getPromptPos(pr)or Vector3.new(-24496.3,518.0,387.0)state.statusText="Heading to Yellow Springs Arch..."state._portalDangerBypass=true local function nearSpringsArch()local _,_,hA=getChar()if not hA then return false end local saL=w1 and w1:FindFirstChild("Cave")and w1.Cave:FindFirstChild("Arches")and w1.Cave.Arches:FindFirstChild("SpringsArch")
 local prL=saL and saL:FindFirstChildWhichIsA("ProximityPrompt",true)local lpPos=getPromptPos(prL)or pPos
return(hA.Position-lpPos).Magnitude<=9.5
end local function saStop()return(stopCond and stopCond())or nearSpringsArch()end local okArch=nearSpringsArch()or travelTo(pPos+Vector3.new(0,1.5,0),saStop,true)if not okArch and not(stopCond and stopCond())and nearSpringsArch()then okArch=true end local saTries=0
if okArch then local function inYSNow()local _,_,rChk=getChar()return rChk~=nil and isYellowSpringsPos(rChk.Position)end local function inYSOrCrossing()return inYSNow()or isTravelScreenLoading()or not ProximityPromptService.Enabled
end
for _tryA =1,3 do
if inYSNow()or not state.running or not state.autoQuest then break end
sa=w1 and w1:FindFirstChild("Cave")and w1.Cave:FindFirstChild("Arches")and w1.Cave.Arches:FindFirstChild("SpringsArch")pr=sa and sa:FindFirstChildWhichIsA("ProximityPrompt",true)if not pr then break end
saTries=_tryA
if triggerPrompt(pr,Vector3.new(0,1.5,0),true,inYSOrCrossing)then
state._portalDangerBypass=nil
state.statusText="Descending to Yellow Springs..."local t0=os.clock()while state.running and state.autoQuest and os.clock()-t0<(isTravelScreenLoading()and 25 or 6.5)do
touchLoopBeat()local _,_,hrpN=getChar()if hrpN and not hrpN.Anchored and ProximityPromptService.Enabled and not isTravelScreenLoading()and isYellowSpringsPos(hrpN.Position)then
task.wait(0.08)logPortalTransit("YellowSprings","enter","SpringsArch",true,pT0,saTries-1,"ok")return true
end
task.wait(0.12)end
else
task.wait(0.25)end
end
end
state._portalDangerBypass=nil local _,_,hrpF=getChar()local okF=hrpF~=nil and isYellowSpringsPos(hrpF.Position)logPortalTransit("YellowSprings","enter","SpringsArch",okF,pT0,math.max(0,saTries-1),okF and "ok"or(not okArch and "travel_fail"or(pr and "fade_timeout"or "no_prompt")))return okF
else local sg=w1 and w1:FindFirstChild("YellowSprings")and w1.YellowSprings:FindFirstChild("SpringsGate")local pr=sg and sg:FindFirstChildWhichIsA("ProximityPrompt",true)local pPos=getPromptPos(pr)or Vector3.new(-25500.0,525.8,420.4)state.statusText="Heading to Yellow Springs Exit..."state._portalDangerBypass=true local function nearSpringsGate()local _,_,hG=getChar()if not hG then return false end
 local sgL=w1 and w1:FindFirstChild("YellowSprings")and w1.YellowSprings:FindFirstChild("SpringsGate")local prL=sgL and sgL:FindFirstChildWhichIsA("ProximityPrompt",true)local lpPos=getPromptPos(prL)or pPos
return(hG.Position-lpPos).Magnitude<=9.5
end local function sgStop()return(stopCond and stopCond())or nearSpringsGate()end local okGate=nearSpringsGate()or travelTo(pPos+Vector3.new(0,1.5,6.5),sgStop,true,true)if not okGate and not(stopCond and stopCond())and nearSpringsGate()then okGate=true end local tries=0
if okGate then local function leftYSNow()local _,_,rChk=getChar()return rChk~=nil and not isYellowSpringsPos(rChk.Position)end local function leftYSOrCrossing()return leftYSNow()or isTravelScreenLoading()or not ProximityPromptService.Enabled
end
for _tryG =1,3 do
if leftYSNow()or not state.running or not state.autoQuest then break end
sg=w1 and w1:FindFirstChild("YellowSprings")and w1.YellowSprings:FindFirstChild("SpringsGate")pr=sg and sg:FindFirstChildWhichIsA("ProximityPrompt",true)if not pr then break end
tries=_tryG
if triggerPrompt(pr,Vector3.new(0,1.5,4.5),true,leftYSOrCrossing)then
state._portalDangerBypass=nil
state.statusText="Returning to Nine Bends Grotto..."local t0=os.clock()while state.running and state.autoQuest and os.clock()-t0<(isTravelScreenLoading()and 25 or 6.5)do
touchLoopBeat()local _,_,hrpN=getChar()if hrpN and not hrpN.Anchored and ProximityPromptService.Enabled and not isTravelScreenLoading()and not isYellowSpringsPos(hrpN.Position)then
task.wait(0.08)logPortalTransit("YellowSprings","exit","SpringsGate",true,pT0,tries-1,"ok")return true
end
task.wait(0.12)end
else
task.wait(0.25)end
end
end
state._portalDangerBypass=nil local _,_,hrpF=getChar()local okF=hrpF~=nil and not isYellowSpringsPos(hrpF.Position)logPortalTransit("YellowSprings","exit","SpringsGate",okF,pT0,math.max(0,tries-1),okF and "ok"or(okGate and "gate_fail"or "travel_fail"))return okF
end
end
ensureCaveState=function(wantInCave,stopCond)if lp:GetAttribute("InFallenRift")==true then return false end local _,_,hrpChk=getChar()
 local startedInYS=(hrpChk~=nil and isYellowSpringsPos(hrpChk.Position))if not startedInYS and isInCaveNow()==wantInCave then local tW=os.clock()while state.running and os.clock()-tW<15 and(not ProximityPromptService.Enabled or isTravelScreenLoading())do
touchLoopBeat();task.wait(0.12)end
if isInCaveNow()==wantInCave then return true end
end local cT0=os.clock()if not wantInCave and startedInYS then local surfGoal=SHRINE_FALLBACK_POS.SectIsle
if tryShrineFastTravel(surfGoal,stopCond)or trySmartRespawnReturn(surfGoal,stopCond)then local _,_,hOut=getChar()if hOut and not isCavePos(hOut.Position)and not isYellowSpringsPos(hOut.Position)then
logPortalTransit("NineBendsGrotto","exit","YSShrineWarp",true,cT0,0,"ok")return true
end
end
state._ysExitShortcutFailAt=os.clock()if not ensureYellowSpringsState(false,stopCond)then return false end
_,_,hrpChk=getChar()end
if not wantInCave and isInCaveNow()and trySmartRespawnReturn(SHRINE_FALLBACK_POS.SectIsle,stopCond)then local _,_,hOut=getChar()if hOut and not isCavePos(hOut.Position)then
logPortalTransit("NineBendsGrotto","exit","Respawn",true,cT0,0,"ok")return true
end
end
if not wantInCave and not startedInYS and state.autoFastTravel and os.clock()-(state._ysExitShortcutFailAt or 0)>45
and hrpChk and isCavePos(hrpChk.Position)and not isYellowSpringsPos(hrpChk.Position)and hrpChk.Position.X<-24420 then
if ensureYellowSpringsState(true,stopCond)then local surfGoal2=SHRINE_FALLBACK_POS.SectIsle
if tryShrineFastTravel(surfGoal2,stopCond)then local _,_,hOut2=getChar()if hOut2 and not isCavePos(hOut2.Position)and not isYellowSpringsPos(hOut2.Position)then
logPortalTransit("NineBendsGrotto","exit","YSShortcut",true,cT0,0,"ok")return true
end
end
state._ysExitShortcutFailAt=os.clock()if not ensureYellowSpringsState(false,stopCond)then return false end
end
end
if isInCaveNow()==wantInCave and ProximityPromptService.Enabled then
return true
end local function caveReady(expected)if isTravelScreenLoading()then return false end local _,_,hrp=getChar()if not hrp or hrp.Anchored or not ProximityPromptService.Enabled then return false end
return isCavePos(hrp.Position)==expected
end
if wantInCave then
state.statusText="Heading to Nine Bends Grotto entrance..."local pr=findCaveArchPrompt(false)local enterPos=getPromptPos(pr)or CAVE_ENTRANCE_POS local _,_,hrpGate=getChar()if hrpGate and((hrpGate.Position-enterPos).Magnitude>22 or hrpGate.Position.Y>enterPos.Y+14)then
travelTo(enterPos+Vector3.new(0,2,22),stopCond,true)ensureFlight(false)end local function nearEnterArch()local _,_,hEn=getChar()if not hEn then return false end local prEn=findCaveArchPrompt(false)
 local ep=getPromptPos(prEn)or enterPos
return(hEn.Position-ep).Magnitude<=9.5
end local function enterStopCond()return(stopCond and stopCond())or nearEnterArch()end local okEn=nearEnterArch()or travelTo(enterPos+Vector3.new(0,1.5,0),enterStopCond,true)if not okEn and not(stopCond and stopCond())and nearEnterArch()then okEn=true end
if not okEn then
logPortalTransit("NineBendsGrotto","enter","CaveArch",false,cT0,0,"travel_fail")return false
end
pr=findCaveArchPrompt(false)if pr and triggerPrompt(pr,Vector3.new(0,1.5,0))then
state.statusText="Entering Nine Bends Grotto..."local t0=os.clock()while state.running and state.autoQuest and os.clock()-t0<25 do
if caveReady(true)then
task.wait(0.08)logPortalTransit("NineBendsGrotto","enter","CaveArch",true,cT0,0,"ok")return true
end
task.wait(0.10)end
end local okC=caveReady(true)logPortalTransit("NineBendsGrotto","enter","CaveArch",okC,cT0,0,okC and "ok"or(pr and "fade_timeout"or "no_prompt"))return okC
else
state.statusText="Exiting Nine Bends Grotto..."local _,_,hrpEx=getChar()local preferAbyss=isDeepAbyssCavePos(hrpEx and hrpEx.Position)local pr=findCaveArchPrompt(true)local exitPos=getPromptPos(pr)or(preferAbyss and CAVE_ABYSS_EXIT_POS or CAVE_GROTTO_EXIT_POS)state._portalDangerBypass=true local function nearExitArch()local _,_,hE=getChar()if not hE then return false end local prLive=findCaveArchPrompt(true)
 local livePos=getPromptPos(prLive)if livePos and(hE.Position-livePos).Magnitude<=9.5 then return true end
return(hE.Position-exitPos).Magnitude<=9.5
end local function exitStopCond()if stopCond and stopCond()then return true end
return nearExitArch()end local okEx=nearExitArch()or travelTo(exitPos,exitStopCond,true)if not okEx and not(stopCond and stopCond())and nearExitArch()then okEx=true end local exTries=0
if okEx then
safeRequestStreamAround(exitPos,0.35)local function leftCaveNow()local _,_,rChk=getChar()return rChk~=nil and not isCavePos(rChk.Position)end local function leftCaveOrCrossing()return leftCaveNow()or isTravelScreenLoading()or not ProximityPromptService.Enabled
end
for _tryC =1,2 do
if leftCaveNow()or not state.running or not state.autoQuest then break end
pr=findCaveArchPrompt(true)if not pr then break end
exTries=_tryC
if triggerPrompt(pr,Vector3.new(0,1.5,0),true,leftCaveOrCrossing)then
state._portalDangerBypass=nil
state.statusText="Leaving Nine Bends Grotto..."local t0=os.clock()while state.running and state.autoQuest and os.clock()-t0<(isTravelScreenLoading()and 25 or 8.0)do
if caveReady(false)then
task.wait(0.08)state.statusText="Returned to Surface"logPortalTransit("NineBendsGrotto","exit","CaveArch",true,cT0,exTries-1,"ok")return true
end
task.wait(0.10)end
else
task.wait(0.25)end
end
end
state._portalDangerBypass=nil local okC=caveReady(false)if okC then state.statusText="Returned to Surface"end
logPortalTransit("NineBendsGrotto","exit","CaveArch",okC,cT0,math.max(0,exTries-1),okC and "ok"or(not okEx and "travel_fail"or(pr and "fade_timeout"or "no_prompt")))return okC
end
end
local function autoSaveNearestShrine(refPos,maxDist)if not state.autoSaveShrine or not state.running or not state.autoQuest then return false end
if lp:GetAttribute("SoulProjected")==true or isInCaveNow()or isCavePos(refPos)or isInTrialOrBreakthrough()then return false end
if lp:GetAttribute("ShrinesTaught")~=true or lp:GetAttribute("TrainingType")=="RootAwakening"then return false end local folder=workspace.World1:FindFirstChild("SpawnShrines")if not folder then return false end local _,_,hrp=getChar()if not hrp then return false end local anchor=refPos or hrp.Position
 local bestShrine,bestPrompt,bestPos,bestId,bestDist=nil,nil,nil,nil,maxDist or math.huge
for _,s in ipairs(folder:GetChildren())do local pr=s:FindFirstChild("SetSpawnPrompt",true)or s:FindFirstChildWhichIsA("ProximityPrompt",true)if pr and pr.Enabled and pr.Parent then local pPos=getPromptPos(pr)if pPos then local d=(pPos-anchor).Magnitude
if d<bestDist then
bestDist=d
bestShrine=s
bestPrompt=pr
bestPos=pPos
bestId=s:GetAttribute("ShrineId")or s.Name
end
end
end
end local curSpawn=lp:GetAttribute("SpawnShrine")if not bestShrine or not bestId or curSpawn==bestId or state.savedShrineId==bestId then
return false
end
if bestPos then
for _,dg in ipairs(getDangerMobs(nil))do
if dg.rank=="SuperBoss"and(dg.pos-bestPos).Magnitude<=300 then
return false
end
end
end local prevStatus=state.statusText
state.statusText="Saving spawn @ "..tostring(bestShrine:GetAttribute("ShrineName")or bestShrine.Name)local okSrv=invokeShrineActionAt(bestId,bestPos,bestPrompt,"SetSpawn",nil)local okSave=okSrv or(lp:GetAttribute("SpawnShrine")==bestId)if okSave then
state.savedShrineId=bestId
state.savedShrinePos=bestPos
task.wait(0.2)end
state.statusText=prevStatus
return okSave
end
table.insert(state.conns,lp.CharacterAdded:Connect(function(char)task.spawn(function()local hrp=char:WaitForChild("HumanoidRootPart",8)task.wait(0.4)local srvSpawn=lp:GetAttribute("SpawnShrine")if srvSpawn then
state.savedShrineId=srvSpawn
elseif hrp and state.savedShrinePos and(hrp.Position-state.savedShrinePos).Magnitude>140 then
state.savedShrineId=nil
end
end)end))
local function claimAllRewards()if not state.autoUpgrade or isInTrialOrBreakthrough()then return end
if os.clock()-state.lastRewardCheck<45 then return end
state.lastRewardCheck=os.clock()local ok,rs=safeInvoke(R.GetRewardsState,5.5)if not ok or type(rs)~="table"then return end
if rs.daily and not rs.daily.claimedToday then
safeInvoke(R.ClaimReward,5.5,"Daily",rs.daily.current)task.wait(1.1)end
if rs.playtime and type(rs.playtime.claimed)=="table"then local secs=tonumber(rs.playtime.seconds)or 0 local okCfg,cfg=pcall(function()return require(ReplicatedStorage.Modules.RewardsConfig)end)if okCfg and cfg and cfg.Playtime then
for i,entry in ipairs(cfg.Playtime)do
if not rs.playtime.claimed[i]and secs>=(entry.minutes or 9999)*60 then
safeInvoke(R.ClaimReward,5.5,"Playtime",i)task.wait(1.15)end
end
end
end
end
local function autoOptimizeAptitude()if not state.autoUpgrade or isInTrialOrBreakthrough()then return end local tokens=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("AptitudeAwakeningTokens")and lp.Stats.AptitudeAwakeningTokens.Value or 0
if tokens<=0 then return end local ok,tState=safeInvoke(R.GetTalentState,5.5)if not ok or type(tState)~="table"then return end local curRarity=tState.aptitude and tState.aptitude.rarity or "Common"
 local curRank=RARITY_RANK[curRarity]or 99 local okTim,rollTiming=pcall(function()return require(ReplicatedStorage.Modules.AptitudeRollTiming)end)
 local minRevealTbl=(okTim and type(rollTiming)=="table"and type(rollTiming.MinimumReveal)=="table")and rollTiming.MinimumReveal or nil local function shouldStop(rank,rem)if rank>=4 then return true end
if rank>=3 and rem<10 then return true end
if rank>=2 and rem<=2 then return true end
return false
end
if shouldStop(curRank,tokens)then return end
leaveStation()state.statusText="Rolling Aptitude ("..tokens.." tokens)..."while state.running and state.autoUpgrade and tokens>0 and not shouldStop(curRank,tokens)do
touchLoopBeat()state.lastAptRoll=nil
R.RequestRollAptitude:FireServer()local t=os.clock()while not state.lastAptRoll and os.clock()-t<4.5 do
task.wait(0.05)end local res=state.lastAptRoll
if not res or not res.success or type(res.result)~="table"then
task.wait(1.2)break
end
curRarity=res.result.rarity or curRarity
curRank=RARITY_RANK[curRarity]or 99
tokens=lp.Stats.AptitudeAwakeningTokens.Value
state.statusText=string.format("Rolled %s (%s)!",tostring(res.result.displayName),curRarity)local minRev=minRevealTbl and tonumber(minRevealTbl[curRarity])or nil local waitSec=minRev and(minRev+0.1)or 1.05
task.wait(waitSec)end
end
local function equipBestRoots(context,force)if not state.autoUpgrade then return end local now=os.clock()if not force and state._lastRootsCtx==context and now-(state._lastRootsAt or 0)<45 then
return
end local ok,rState=safeInvoke(R.GetRootState,5.5)if not ok or type(rState)~="table"then return end
state._lastRootsCtx=context
state._lastRootsAt=os.clock()local unlockedSlots=tonumber(rState.unlockedSlots)or 1 local ownedList={}for rootId,owned in pairs(rState.ownedRoots or{})do
if owned then local info=rState.roots and rState.roots[rootId]local qM=info and tonumber(info.qiMultiplier)or 1 local pM=info and tonumber(info.physiqueMultiplier)or 1 local eM=info and tonumber(info.manualExpMultiplier)or 1 local mainScore,supScore
if context=="Physique"then
mainScore=pM*100+qM*15+eM*5
supScore=pM*100+eM*12+qM*5
elseif context=="Qi"then
mainScore=qM*100+pM*15+eM*5
supScore=qM*100+eM*12+pM*5
else
mainScore=(pM+qM)*60+eM*5
supScore=mainScore
end
table.insert(ownedList,{id=rootId,mainScore=mainScore,supScore=supScore})end
end
if #ownedList==0 then return end
table.sort(ownedList,function(a,b)return a.mainScore>b.mainScore end)
 local mainPick=table.remove(ownedList,1)table.sort(ownedList,function(a,b)return a.supScore>b.supScore end)table.insert(ownedList,1,mainPick)
 local equipped=rState.equippedRoots or{}for slot =1,unlockedSlots do local best=ownedList[slot]if best and equipped[tostring(slot)]~=best.id and equipped[slot]~=best.id then
safeInvoke(R.EquipRoot,5.5,best.id,slot)task.wait(0.15)end
end
end
local function autoEquipBestTitle(context,targetMeta)if not state.autoUpgrade or isInTrialOrBreakthrough()then return end local tKey=(type(targetMeta)=="table"and targetMeta.key)or tostring(context)
 local now=os.clock()if state.lastTitleContext==context and state.lastTitleTargetKey==tKey and now-(state.lastTitleCheck or 0)<20 then return end
state.lastTitleCheck=now
state.lastTitleContext=context
state.lastTitleTargetKey=tKey local getR=R.GetTitleState or Remotes:FindFirstChild("GetTitleState")local sbR=R.SetBonusTitle or Remotes:FindFirstChild("SetBonusTitle")local eqR=R.EquipTitle or Remotes:FindFirstChild("EquipTitle")local applyR=sbR or eqR
if not getR or not applyR then return end local ts=state.cachedTitleState
if type(ts)~="table"or type(ts.owned)~="table"or(now-(state.lastTitleFetchAt or 0)>=45)then local ok,fresh=safeInvoke(getR,5.5)if ok and type(fresh)=="table"and type(fresh.owned)=="table"then
state.cachedTitleState=fresh
state.lastTitleFetchAt=os.clock()ts=fresh
elseif type(ts)~="table"or type(ts.owned)~="table"then
return
end
end local okCfg,TitleConfig=pcall(function()return require(ReplicatedStorage.Modules.TitleConfig)end)if not okCfg or type(TitleConfig)~="table"or type(TitleConfig.Titles)~="table"then return end local bestId,bestScore=nil,-1
for id,isOwned in pairs(ts.owned)do
if isOwned then local info=TitleConfig.Titles[id]local b=info and info.bonus local s=0
if type(b)=="table"then local amt=tonumber(b.amount)or 0
if b.kind=="cultivation"then
s=(context=="Combat"or context=="Stones")and(amt*35)or(amt*300)elseif b.kind=="qiGain"then
s=(context=="Qi")and(amt*260)or(amt*60)elseif b.kind=="physiqueGain"then
s=(context=="Physique")and(amt*260)or(amt*60)elseif b.kind=="damage"then
if context=="Combat"then local w
if b.target=="All"then
w=240
elseif type(targetMeta)=="table"then
if b.target=="Bosses"then w=targetMeta.isBoss and 260 or 0
elseif b.target=="Mobs"then w=(not targetMeta.isBoss)and 260 or 0
else w=targetMeta[b.target]and 290 or 0 end
else
w=(b.target=="Mobs"and 160)or(b.target=="Bosses"and 150)or 110
end
s=amt*w
else
s=amt*((b.target=="All")and 40 or 10)end
elseif b.kind=="maxHealth"then
s=(context=="Combat")and(amt*90)or(amt*35)elseif b.kind=="spiritStones"then
s=(context=="Stones")and(amt*350)or(amt*50)end
end
if s>bestScore then
bestScore=s
bestId=id
end
end
end local curActive=sbR and(ts.bonus or ts.equipped)or ts.equipped
if bestId and bestId~=curActive then
if os.clock()-(state.lastTitleRemoteAt or 0)<1.6 then
state.lastTitleCheck=os.clock()-17
return
end
state.lastTitleRemoteAt=os.clock()local eqOk,eqRet=safeInvoke(applyR,5.5,bestId)if eqOk and eqRet then
if sbR then
ts.bonus=bestId
else
ts.equipped=bestId
end
else
state.lastTitleCheck=os.clock()-16
end
end
end
local function autoEquipBestRelics(ctx,force)if(not force and not state.autoRelics)or isInTrialOrBreakthrough()then return false end local rRem=R.RelicRequest or Remotes:FindFirstChild("RelicRequest")if not rRem then return false end
ctx=ctx or "Qi"local now=os.clock()if not force and state._activeRelicCtx==ctx and(now-(state._lastRelicSwapAt or 0))<15 then
return false
end local ownStr=lp:GetAttribute("RelicsOwned")if type(ownStr)~="string"or #ownStr==0 then return false end local rcMod=ReplicatedStorage:FindFirstChild("Modules")and ReplicatedStorage.Modules:FindFirstChild("RelicConfig")
 local okRC,RC=pcall(function()return rcMod and require(rcMod)end)if not okRC or type(RC)~="table"or type(RC.Relics)~="table"then return false end local ownedList={}for id in string.gmatch(ownStr,"[^,%s]+")do
if RC.Relics[id]then table.insert(ownedList,id)end
end
if #ownedList==0 then return false end local function scoreRelic(id)
 local b=RC.Relics[id]and RC.Relics[id].buffs or{}local q=(tonumber(b.qiGain)or 1)-1 local p=(tonumber(b.physiqueGain)or 1)-1 local ins=(tonumber(b.insight)or 1)-1 local dl=(tonumber(b.dropLuck)or 1)-1 local ss=(tonumber(b.spiritStones)or 1)-1
if ctx=="Qi"then return q*200+ins*40+dl*10
elseif ctx=="Physique"or ctx=="Body"then return p*200+ins*40+dl*10
elseif ctx=="Insight"then return ins*600+q*20+p*20+dl*15
elseif ctx=="DropLuck"or ctx=="Combat"then return dl*600+q*20+p*20+ss*15
elseif ctx=="Stones"then return ss*500+dl*100
end
return(q+p)*100+dl*80
end
table.sort(ownedList,function(a,b)return scoreRelic(a)>scoreRelic(b)end)
 local wantSet={}local wantOrder={}for i =1,math.min(2,#ownedList)do
wantSet[ownedList[i]]=true
table.insert(wantOrder,ownedList[i])end local eqStr=tostring(lp:GetAttribute("RelicsEquipped")or "")local curEq={}for id in string.gmatch(eqStr,"[^,%s]+")do
if #id>0 then curEq[id]=true end
end local changed=false
for id in pairs(curEq)do
if not wantSet[id]then local okU,srvU=safeInvoke(rRem,4.5,"Unequip",id)if okU and srvU then changed=true end
task.wait(0.08)end
end
for _,id in ipairs(wantOrder)do
if not curEq[id]then local okE,srvE=safeInvoke(rRem,4.5,"Equip",id)if okE and srvE then changed=true end
task.wait(0.08)end
end
state._activeRelicCtx=ctx
state._lastRelicSwapAt=os.clock()return changed
end
local function autoOptimizeBloodline(context)if not state.autoUpgrade or isInTrialOrBreakthrough()then return end
if os.clock()-(state.lastBloodlineCheck or 0)<22 and context==state.lastBloodlineContext then return end
state.lastBloodlineCheck=os.clock()state.lastBloodlineContext=context local br=R.BloodlineRequest or Remotes:FindFirstChild("BloodlineRequest")if not br then return end local okCfg,BC=pcall(function()return require(ReplicatedStorage.Modules.BloodlineConfig)end)if not okCfg or type(BC)~="table"or type(BC.Bloodlines)~="table"then return end local okP,r1,r2,r3=safeInvoke(br,5.5,"state")if not okP or not r1 then return end
 local bs=(type(r3)=="table"and r3)or(type(r2)=="table"and r2)if type(bs)~="table"or not bs.ready then return end local function scoreBloodline(id,purity)
 local cfg=BC.Bloodlines[id]if not cfg or cfg.adminOnly then return-1 end local frac=math.clamp((tonumber(purity)or 0)/100,0,1)
 local b=cfg.bonuses or{}local qB=((tonumber(b.qi)or 1)-1)*frac local pB=((tonumber(b.physique)or 1)-1)*frac local dB=(tonumber(b.damage)or 0)*frac local rB=(tonumber(b.regen)or 0)*frac local w=context=="Qi"and{120,30,80,40}or(context=="Combat"and{40,70,260,60}or{30,120,90,40})return qB*w[1]+pB*w[2]+dB*w[3]+rB*w[4]end local ess=type(bs.essence)=="table"and bs.essence or{}
 local owned=type(bs.owned)=="table"and bs.owned or{}local cap=math.floor(tonumber(bs.cap)or 30)local candidates={}for id,cfg in pairs(BC.Bloodlines)do
if type(cfg)=="table"and not cfg.adminOnly then local have=owned[id]local curP=have and(tonumber(type(have)=="table"and have.purity or 0)or 0)or 100
table.insert(candidates,{id=id,cfg=cfg,sc=scoreBloodline(id,curP),pot=scoreBloodline(id,100)})end
end
table.sort(candidates,function(a,b)return a.pot>b.pot end)
 local needAwaken,needSwitch,needPurify,needExtraPurify=false,false,false,false local bestOwnedId,bestOwnedScore=nil,-1
for _,item in ipairs(candidates)do local id,cfg=item.id,item.cfg local have=owned[id]local eAmt=math.floor(tonumber(ess[id])or 0)if not have and cfg.awakenCost and eAmt>=cfg.awakenCost then
needAwaken=true
end
if have then
if item.sc>bestOwnedScore then
bestOwnedScore=item.sc
bestOwnedId=id
end local curP=math.floor(tonumber(type(have)=="table"and have.purity or 0)or 0)local pCost=tonumber(cfg.essencePerPurity)or 1
if curP<cap and curP<100 and eAmt>=pCost*12 then
needExtraPurify=true
end
end
end local actInfo=bs.active and owned[bs.active]local actScore=actInfo and scoreBloodline(bs.active,tonumber(type(actInfo)=="table"and actInfo.purity or 0)or 0)or-1
if state.autoEvolveBloodlines and context=="Combat"and(tonumber(bs.switchCooldown)or 0)<=0
and state._pathSnap and type(state._pathSnap.evo)=="table"and type(state._pathSnap.evo.lines)=="table"then
for eid,ln in pairs(state._pathSnap.evo.lines)do
if type(ln)=="table"and ln.owned and not ln.evolved
and(tonumber(ln.purity)or 0)>=60 and(tonumber(ln.essence)or 0)>=(tonumber(ln.cost)or 9999)and(tonumber(ln.hunts)or 0)<150 and owned[eid]then
bestOwnedId=eid
bestOwnedScore=math.max(bestOwnedScore,actScore*1.1)break
end
end
end
if bestOwnedId and bs.active~=bestOwnedId and bestOwnedScore>actScore*1.01 and(tonumber(bs.switchCooldown)or 0)<=0 then
needSwitch=true
end local purifyTarget=bestOwnedId or bs.active
if purifyTarget and owned[purifyTarget]then local cfg=BC.Bloodlines[purifyTarget]local info=owned[purifyTarget]local curPur=math.floor(tonumber(type(info)=="table"and info.purity or 0)or 0)local perP=cfg and tonumber(cfg.essencePerPurity)or 1 local eAmt=math.floor(tonumber(ess[purifyTarget])or 0)local _,_,cHrp=getChar()local bloodAltar=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("BloodlineAltar")
 local nearAltar=cHrp and bloodAltar and(cHrp.Position-bloodAltar:GetPivot().Position).Magnitude<=140
if curPur<cap and curPur<100 and eAmt>=perP*((isInCaveNow()and nearAltar)and 6 or 10)then
needPurify=true
end
end
if not needAwaken and not needSwitch and not needPurify and not(isInCaveNow()and needExtraPurify)then return end local altar=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("BloodlineAltar")if not altar then return end local altarPos=altar:GetPivot().Position
if not isInCaveNow()then
if not needAwaken and not needPurify then return end
if not ensureCaveState(true)then return end
end local _,_,hrp=getChar()if not hrp then return end
if(hrp.Position-altarPos).Magnitude>14 then
if isInCaveNow()and(hrp.Position-altarPos).Magnitude>140 and not needAwaken and not needSwitch and not needPurify and not needExtraPurify then
return
end
state.statusText="Visiting Bloodline Altar..."if not travelTo(altarPos+Vector3.new(0,1.5,-4))then return end
end
for _,item in ipairs(candidates)do local id,cfg=item.id,item.cfg local have=owned[id]local eAmt=math.floor(tonumber(ess[id])or 0)if not have and cfg.awakenCost and eAmt>=cfg.awakenCost then local aOk,aRes=safeInvoke(br,5.5,"awaken",id)if aOk and aRes then
state.statusText="Awakened Bloodline: "..tostring(cfg.displayName or id)task.wait(0.3)local p2,s2,t2,u2=safeInvoke(br,5.5,"state")local ns=p2 and s2 and((type(u2)=="table"and u2)or(type(t2)=="table"and t2))if type(ns)=="table"then
bs=ns
owned=type(bs.owned)=="table"and bs.owned or{}ess=type(bs.essence)=="table"and bs.essence or{}end
end
end
end
bestOwnedId,bestOwnedScore=nil,-1
for _,item in ipairs(candidates)do local have=owned[item.id]if have then local scNow=scoreBloodline(item.id,tonumber(type(have)=="table"and have.purity or 0)or 0)if scNow>bestOwnedScore then
bestOwnedScore=scNow
bestOwnedId=item.id
end
end
end
if bestOwnedId and bs.active~=bestOwnedId and(tonumber(bs.switchCooldown)or 0)<=0 then
safeInvoke(br,5.5,"setActive",bestOwnedId)task.wait(0.25)end local function absorbForId(targetId,maxLoops)local cfg,info=BC.Bloodlines[targetId],owned[targetId]if not cfg or not info then return end local curPur=math.floor(tonumber(type(info)=="table"and info.purity or 0)or 0)
 local perP=tonumber(cfg.essencePerPurity)or 1 local eAmt=math.floor(tonumber(ess[targetId])or 0)local loops=0
while curPur<cap and curPur<100 and eAmt>=perP and loops<(maxLoops or 20)do
loops+=1 local rOk,rRet=safeInvoke(br,5.5,"absorb",targetId)if not rOk or not rRet then break end
eAmt-=perP
curPur+=1
task.wait(0.12)end
end local refineTarget=bestOwnedId or bs.active
if refineTarget and owned[refineTarget]then
absorbForId(refineTarget,25)end
for _,item in ipairs(candidates)do
if item.id~=refineTarget and owned[item.id]then
absorbForId(item.id,15)end
end
end
local function autoOptimizeRoots(forceVisit,context)if not state.autoUpgrade or isInTrialOrBreakthrough()then return end
if lp:GetAttribute("TrainingType")=="RootAwakening"then return end local tokens=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("RootAwakeningTokens")and lp.Stats.RootAwakeningTokens.Value or 0
 local essence=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("RootEssence")and lp.Stats.RootEssence.Value or 0
if tokens<=0 and essence<10 then
equipBestRoots(context)return
end local useAnywhere=state.rootAnywhereUnlocked local infoR=R.RootAltarInfo or Remotes:FindFirstChild("RootAltarInfo")if useAnywhere==nil or(not useAnywhere and os.clock()-(state.rootAnywhereCheckedAt or 0)>=60)then
state.rootAnywhereCheckedAt=os.clock()if infoR then local okI,rInfo=safeInvoke(infoR,5.5,"Anywhere")if okI and type(rInfo)=="table"and rInfo.unlocked==true then
useAnywhere=true
state.rootAnywhereUnlocked=true
else
useAnywhere=false
state.rootAnywhereUnlocked=false
end
end
end local altarPart=not useAnywhere and(workspace:FindFirstChild("Altar")and workspace.Altar:FindFirstChild("AltarStation")and workspace.Altar.AltarStation:FindFirstChild("Interaction"))or nil local targetArg=useAnywhere and "Anywhere"or altarPart
if not targetArg then
equipBestRoots(context)return
end
if not useAnywhere and not forceVisit and tokens<2 and essence<20 then
equipBestRoots(context)return
end local prevStatus=state.statusText
state.statusText=useAnywhere and "Awakening Spiritual Roots (Anywhere)..."or "Awakening Spiritual Roots..."local fails=0 local batchRolls=0
while state.running and state.autoUpgrade and not isInTrialOrBreakthrough()and batchRolls<45 do
touchLoopBeat()local tok=lp.Stats.RootAwakeningTokens.Value local ess=lp.Stats.RootEssence.Value local mode=(tok>0 and "Token")or(ess>=10 and "Essence")or nil
if not mode then break end local ok,succ,resTbl=safeInvoke(R.RootAltarAwaken,5.5,targetArg,mode)if ok and succ then
fails=0
batchRolls=batchRolls+1
if useAnywhere then local pace=type(resTbl)=="table"and tonumber(resTbl.pace)or 1.25
task.wait(math.clamp(pace+0.1,0.25,3.0))else local wtR=os.clock()while lp:GetAttribute("TrainingType")=="RootAwakening"and os.clock()-wtR<4.5 do
touchLoopBeat()task.wait(0.2)end
task.wait(1.0)end
else
fails=fails+1
if fails>=3 then break end
task.wait(1.4)end
end
if not useAnywhere then
pcall(function()R.RootAltarLeave:FireServer()end)local wt=os.clock()while lp:GetAttribute("TrainingType")=="RootAwakening"and os.clock()-wt<4 do
touchLoopBeat()task.wait(0.15)end
task.wait(0.3)end
state.statusText=prevStatus
equipBestRoots(context,batchRolls>0)end
local function maybeMeasureStele()if not state.autoUpgrade or isInCaveNow()or isInTrialOrBreakthrough()then return end
if os.clock()-(state.lastSteleAttempt or 0)<90 then return end local okCfg,SC=pcall(function()return require(ReplicatedStorage.Modules.SteleConfig)end)
 local stats=lp:FindFirstChild("Stats")local qVal=stats and stats:FindFirstChild("Qi")and tonumber(stats.Qi.Value)or 0 local pVal=stats and stats:FindFirstChild("Physique")and tonumber(stats.Physique.Value)or 0 local bestStat=math.max(qVal,pVal)local qualTier,ownedTier=0,0
if okCfg and type(SC)=="table"and type(SC.Tiers)=="table"then
for _,tier in pairs(SC.Tiers)do local idx=tonumber(tier.index)or 0
if bestStat>=(tonumber(tier.min)or math.huge)and idx>qualTier then
qualTier=idx
end
end local getR=R.GetTitleState or Remotes:FindFirstChild("GetTitleState")if getR then local okT,ts=safeInvoke(getR,5.5)if okT and type(ts)=="table"and type(ts.owned)=="table"then
for _,tier in pairs(SC.Tiers)do local idx=tonumber(tier.index)or 0
if tier.id and ts.owned[tier.id]and idx>ownedTier then
ownedTier=idx
end
end
if ts.owned.SteleBreaker then
state.lastSteleAttempt=os.clock()+3600
return
end
end
end
end
if qualTier<2 or qualTier<=ownedTier then
state.lastSteleAttempt=os.clock()return
end
state.lastSteleAttempt=os.clock()state.statusText="Testing Heaven-Measuring Stele..."leaveStation()local gEnv=getgenv and getgenv().__TocEnv local function stopFly()if gEnv and gEnv.isFlyingNow and gEnv.isFlyingNow()and gEnv.ensureFlight then gEnv.ensureFlight(false)end end local function getPr()return workspace:FindFirstChild("TitleTest")and workspace.TitleTest:FindFirstChild("StelePrompt",true)end
stopFly()local stPr=getPr()local stelePos=(stPr and stPr.Parent and(stPr.Parent:IsA("BasePart")and stPr.Parent.Position or stPr.Parent:GetPivot().Position))or Vector3.new(1003.4,79.5,70.6)if gEnv and gEnv.evadeLethalBossIfNeeded and gEnv.evadeLethalBossIfNeeded(nil,{dest=stelePos})then
state.lastSteleAttempt=os.clock()-75
return
end
if not stPr then travelTo(stelePos+Vector3.new(0,2,5));stPr=getPr()end
if stPr and stPr.Enabled and stPr.Parent then local steleEv,armed,gotResult=R.SteleEvent or Remotes:FindFirstChild("SteleEvent"),false,false local scConn=steleEv and steleEv.OnClientEvent:Connect(function(kind,a1,a2)if kind=="Armed"and(a2==lp or a1==lp or tostring(a1)=="TitleTest")then armed=true
elseif kind=="Result"or kind=="Cancelled"or kind=="Denied"then gotResult=true end
end)if triggerPrompt(stPr,Vector3.new(0,1.5,5))then
autoEquipBestTitle("Combat")if gEnv and gEnv.equipBestManual then pcall(gEnv.equipBestManual,"Combat")end local w=os.clock()while not armed and not gotResult and os.clock()-w<2.2 and state.running do task.wait(0.08)end
if armed or lp:GetAttribute("SteleVerdictActive")==true then
stopFly()local _,_,hrp=getChar()if hrp then
hrp.AssemblyLinearVelocity=Vector3.zero
hrp.CFrame=CFrame.lookAt(Vector3.new(stelePos.X,stelePos.Y,stelePos.Z+4.5),stelePos)end
if not isInSectBaseNow()and lp:GetAttribute("Skill_QiStrengthening_Active")~=true and os.clock()>=(state._actionBusyUntil or 0)and os.clock()>=((state._skillCdUntil and state._skillCdUntil["QiStrengthening"])or 0)then
state._actionBusyUntil=math.max(state._actionBusyUntil or 0,os.clock()+0.35)pcall(function()R.RequestSkill:FireServer("QiStrengthening","ToggleForm")end)end
if gEnv and gEnv.castSkillFast then
for _,sid in ipairs({"BonePatriarchPalm","RiftSlash","AzureSword","HeavenlyThunder","PineFellingFist","DragonVeinRush"})do
if not gotResult and state.running and gEnv.castSkillFast(sid,stelePos)then task.wait(0.12)end
end
end local h0=os.clock()while not gotResult and os.clock()-h0<5.0 and state.running do
touchLoopBeat()state.comboIdx,state.swingId=(state.comboIdx%4)+1,(state.swingId or 0)+1
pcall(function()R.BasicCombatAttack:FireServer(state.comboIdx,state.swingId)end)task.wait(0.2)end
end local t=os.clock()while not gotResult and(lp:GetAttribute("SteleVerdictActive")==true or os.clock()-t<2.5)and os.clock()-t<6 and state.running do task.wait(0.2)end
autoEquipBestTitle("Combat")end
if scConn then scConn:Disconnect()end
end
end
local function autoUpgradeMeridians()if(not state.autoUpgrade and not state.autoPathLaw and not state._needUndyingGate)or isInTrialOrBreakthrough()then return end local ptsObj=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("MeridianPoints")
 local pts=ptsObj and tonumber(ptsObj.Value)or 0
if pts<=0 then return end local cleansedCnt=0
for _pass =1,24 do
pts=ptsObj and tonumber(ptsObj.Value)or 0
if pts<=0 or not state.running or isInTrialOrBreakthrough()then break end local ok,ms=safeInvoke(R.GetMeridianState,5.5)if not ok or type(ms)~="table"then break end local maxTier=tonumber(ms.meridianTierUnlocked)or 1 local cleansed=ms.cleansedMeridians or{}local awakenedCount=0
for id,info in pairs(ms.meridians or{})do
if not info.vessel and(tonumber(cleansed[id])or 0)>=3 then
awakenedCount=awakenedCount+1
end
end local vesselsUnlocked=(awakenedCount>=12)local best=nil
for id,info in pairs(ms.meridians or{})do
if(not info.vessel)or vesselsUnlocked then local tierCnt=type(info.tierCosts)=="table"and #info.tierCosts or 0 local capTier=info.vessel and tierCnt or math.min(maxTier,tierCnt)local curT=tonumber(cleansed[id])or 0
if curT<capTier then local cost=info.tierCosts and info.tierCosts[curT+1]or 999
if cost<=pts then local bonus=info.tierBonuses and info.tierBonuses[curT+1]local gain=bonus and((bonus.qi or 0)+(bonus.physique or 0))or 0 local prio
if info.vessel then
prio=10000-cost
elseif state._needUndyingGate or maxTier>=3 then
prio=5000-cost*10+(gain/math.max(cost,1))else
prio=gain/math.max(cost,1)end
if not best or prio>best.prio then
best={id=id,cost=cost,prio=prio,name=info.displayName or id}end
end
end
end
end
if not best then break end
R.RequestCleanseMeridian:FireServer(best.id)cleansedCnt+=1
state.statusText="Meridian: "..tostring(best.name)task.wait(0.35)end
if cleansedCnt>0 then
diagLog("PROG","PATH_UPGRADE",{target="Meridian",count=cleansedCnt,ok=true})end
end
local function getManualGradeShare(mState,id)if id and type(mState)=="table"and type(mState.refine)=="table"and type(mState.grades)=="table"then local rInfo=mState.refine[id]if type(rInfo)=="table"and rInfo.grade and type(mState.grades[rInfo.grade])=="table"then
return tonumber(mState.grades[rInfo.grade].share)or 1
end
end
return 1
end
local function scaledManualMult(base,rarity,level,mState,id,info)local b=tonumber(base)or 1
if b<=1 then return 1 end
if type(info)=="table"and info.sectOnly==true and(lp:GetAttribute("SectId")or "")==""then
return 1
end local scales=type(mState.rarityScales)=="table"and mState.rarityScales or{}local rScale=(type(info)=="table"and tonumber(info.levelScale))or tonumber(scales[rarity])or 1.5 local maxLv=tonumber(mState.maxLevel)or 10 local frac=maxLv>1 and math.clamp((level-1)/(maxLv-1),0,1)or 0 local gradeShare=getManualGradeShare(mState,id)return 1+(b-1)*(1+(rScale-1)*frac)*gradeShare
end
local function equipBestManual(statType,force)if not state.autoManuals then return end local now=os.clock()if not force and state._lastManualCtx==statType and now-(state._lastManualAt or 0)<45 then
return
end local ok,mState=safeInvoke(R.GetManualState,5.5)if not ok or type(mState)~="table"or type(mState.ownedManuals)~="table"then return end
state._lastManualCtx=statType
state._lastManualAt=os.clock()local mastery=type(mState.manualMastery)=="table"and mState.manualMastery or{}local maxLv=tonumber(mState.maxLevel)or 10 local inSect=(lp:GetAttribute("SectId")or "")~=""local bestId,bestScore=mState.equippedManual,-1
for id,owned in pairs(mState.ownedManuals)do
if owned then local info=mState.manuals and mState.manuals[id]if info then local mLv=mastery[id]and tonumber(mastery[id].level)or 1 local rar=info.rarity or "Common"local sectInactive=(info.sectOnly==true)and not inSect local pMult=sectInactive and 1 or scaledManualMult(info.basePhysiqueMultiplier or info.physiqueMultiplier,rar,mLv,mState,id,info)
 local qMult=sectInactive and 1 or scaledManualMult(info.baseQiMultiplier or info.qiMultiplier,rar,mLv,mState,id,info)local eMult=sectInactive and 1 or scaledManualMult(info.baseExpMultiplier or info.expMultiplier,rar,mLv,mState,id,info)local gradeShare=getManualGradeShare(mState,id)local dmgBonus=sectInactive and 0 or(math.max(0,(tonumber(info.damageMultiplier)or 1)-1)*gradeShare)if info.meritLevels then
dmgBonus=dmgBonus*(math.clamp(mLv,1,maxLv)/math.max(1,maxLv))end local dmgM=1+dmgBonus local score=1
if statType=="Physique"then
score=pMult*1000+eMult*15+dmgM*5+qMult*2
elseif statType=="Qi"then
score=qMult*1000+eMult*15+dmgM*5+pMult*2
else
score=dmgM*1000+(pMult+qMult)*5+mLv
end
if score>bestScore then
bestScore=score
bestId=id
end
end
end
end
if bestId and bestId~=mState.equippedManual then
R.RequestEquipManual:FireServer(bestId)end
end
local function autoClaimSectFree()if not state.autoSectFree or isInTrialOrBreakthrough()then return end local sid=lp:GetAttribute("SectId")if sid==nil or sid==""or sid==0 then return end local now=os.clock()if now-(state.lastSectCheck or 0)<120 then return end
state.lastSectCheck=now local sectR=R.SectRequest or Remotes:FindFirstChild("SectRequest")if not sectR then return end local ok,res=safeInvoke(sectR,5.5,"view")if not ok or type(res)~="table"or type(res.view)~="table"or res.view.inSect~=true then return end local acts=res.view.activities
if type(acts)~="table"then return end local mList=type(acts.missions)=="table"and type(acts.missions.list)=="table"and acts.missions.list or nil
if mList then
for _,m in ipairs(mList)do
if type(m)=="table"and m.ready==true and m.claimed~=true and m.index then
safeInvoke(sectR,5.5,"claimMission",m.index)task.wait(0.2)end
end
end
if type(acts.manual)=="table"and acts.manual.owned==false then
safeInvoke(sectR,5.5,"studyManual")task.wait(0.2)end
if state.autoSectShop and type(acts.shop)=="table"then local merit=tonumber(res.view.merit or res.view.contribution or acts.shop.merit or acts.shop.contribution)or 0 local buyPriority={PillarOfTheSect=100,FortunePill=90,MysticPill=80,RootTokens=70,AptitudeTokens=65,}local pool={}local needPillarTitle=false
for _,listKey in ipairs({"fixed","items","offers","stock","list"})do
if type(acts.shop[listKey])=="table"then
for _,it in ipairs(acts.shop[listKey])do
if type(it)=="table"and it.id then
if it.id=="PillarOfTheSect"and it.owned~=true and it.soldOut~=true then
needPillarTitle=true
end
if buyPriority[it.id]then
table.insert(pool,it)end
end
end
end
end
table.sort(pool,function(a,b)return(buyPriority[a.id]or 0)>(buyPriority[b.id]or 0)end)
 local gardenReserve=0
if state.autoAlchemyGardenMerit==true then local gSt=state._alchemySnap and state._alchemySnap.garden local gLv=tonumber(gSt and gSt.level)or 0
if gLv<5 then local gMeritNeeds={100,150,300,600,1000}gardenReserve=gMeritNeeds[gLv+1]or 1000
end
end
for _,it in ipairs(pool)do local left=(it.left~=nil)and tonumber(it.left)or((it.stock~=nil)and tonumber(it.stock)or 1)local price=tonumber(it.price)or math.huge local owned=it.owned==true or it.soldOut==true
if needPillarTitle and it.id~="PillarOfTheSect"and(merit-price)<2000 then
elseif gardenReserve>0 and it.id~="PillarOfTheSect"and(merit-price)<gardenReserve then
elseif not owned and left>0 and price<=merit then local bOk,bRes=safeInvoke(sectR,5.5,"shopBuy",it.id)local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if bOk and type(bRes)=="table"and bRes.ok~=false then
merit=math.max(0,merit-price)if it.id=="PillarOfTheSect"then needPillarTitle=false end
state.statusText="Bought Sect Shop: "..tostring(it.name or it.id)if gD then pcall(gD,"ECON","SHOP_BUY",{shop="SectShop",id=tostring(it.id),qty=1,price=price,cur="Merit",status="SectShop: "..tostring(it.name or it.id)})end
task.wait(0.25)elseif gD then
pcall(gD,"ECON","SHOP_FAIL",{shop="SectShop",id=tostring(it.id),qty=1,msg=tostring(type(bRes)=="table"and(bRes.message or bRes.error)or bRes),status="SectShop FAIL: "..tostring(it.id)})end
end
end
end
end
local function autoCombineMapFragments()if not state.autoCombineMaps or isInTrialOrBreakthrough()then return end local now=os.clock()if now-(state.lastMiscCheck or 0)<60 then return end
state.lastMiscCheck=now local miscR=R.MiscRequest or Remotes:FindFirstChild("MiscRequest")if not miscR then return end local ok,res=safeInvoke(miscR,5.5,"state")if not ok or type(res)~="table"or type(res.state)~="table"then return end local ms=res.state
 local need=tonumber(ms.fragmentsPerMap)or 5 local frags=tonumber(ms.fragments)or 0 local loops=0
while frags>=need and loops<5 and state.running do
loops+=1 local okC,cRes=safeInvoke(miscR,5.5,"combine")if okC and type(cRes)=="table"and cRes.ok then
ms=type(cRes.state)=="table"and cRes.state or ms
frags=tonumber(ms.fragments)or(frags-need)else
break
end
task.wait(0.15)end
if type(ms.scriptures)=="table"then
for _,sc in ipairs(ms.scriptures)do
if type(sc)=="table"and sc.id and sc.maxed~=true then local scNeed=tonumber(sc.need)or 999 local scCnt=tonumber(sc.count)or 0
if scCnt>=scNeed then local okSc,scRes=safeInvoke(miscR,5.5,"craft",sc.id)if okSc and type(scRes)=="table"and scRes.ok then
state.statusText="Crafted Mythic Scripture: "..tostring(sc.manualName or sc.id)local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"PROG","SCRIPTURE_CRAFT",{id=tostring(sc.id),ok=true})end
end
task.wait(0.2)end
end
end
end local gEnv=getgenv and getgenv().__TocEnv local allowBuried=(not gEnv or not gEnv.isChestAllowed or gEnv.isChestAllowed("Buried",false))if state.autoChests and allowBuried and not isInCaveNow()and(tonumber(ms.maps)or 0)>0 and ms.hunting~=true then
safeInvoke(miscR,5.5,"useMap")state.lastChestCheck=0
end
end
local function autoRefineMaxedManuals()if not state.autoRefineManuals or isInTrialOrBreakthrough()then return end local now=os.clock()if now-(state.lastRefineCheck or 0)<60 then return end
state.lastRefineCheck=now local refR=R.RequestRefineManual or Remotes:FindFirstChild("RequestRefineManual")if not refR then return end local ok,mState=safeInvoke(R.GetManualState,5.5)if not ok or type(mState)~="table"or type(mState.refine)~="table"or type(mState.ownedManuals)~="table"then return end local stones=lp:FindFirstChild("Stats")and lp.Stats:FindFirstChild("SpiritStones")and tonumber(lp.Stats.SpiritStones.Value)or 0
 local cands={}for id,rInfo in pairs(mState.refine)do
if mState.ownedManuals[id]and type(rInfo)=="table"and rInfo.ready==true then local cost=tonumber(rInfo.cost)or math.huge
if stones>=cost then local info=mState.manuals and mState.manuals[id]local rarRank=(info and RARITY_RANK[info.rarity])or 0 local maxBase=info and math.max(tonumber(info.baseQiMultiplier)or 1,tonumber(info.basePhysiqueMultiplier)or 1)or 1
table.insert(cands,{id=id,cost=cost,equipped=(id==mState.equippedManual)and 1 or 0,rarRank=rarRank,maxBase=maxBase,})end
end
end
if #cands==0 then return end
table.sort(cands,function(a,b)if a.equipped~=b.equipped then return a.equipped>b.equipped end
if a.rarRank~=b.rarRank then return a.rarRank>b.rarRank end
if a.maxBase~=b.maxBase then return a.maxBase>b.maxBase end
return a.cost<b.cost
end)pcall(function()refR:FireServer(cands[1].id)end)state._lastManualAt=0
task.wait(0.3)end
local BLESSING_SHRINE_FALLBACK=Vector3.new(-1451.04,169.65,476.73)
local function needsHeavensBlessing(statCap)if not state.autoBlessing or not state.running or not state.autoQuest then return false end
if lp:GetAttribute("BlessingMahayana")~=true then return false end
if isInCaveNow()or isInTrialOrBreakthrough()or state.bossRecovery then return false end
if os.clock()-(state.lastBlessingAttempt or 0)<45 then return false end local normStat=(tostring(statCap):lower()=="qi")and "Qi"or "Physique"
 local srvNow=workspace:GetServerTimeNow()local boostAttr=(normStat=="Qi")and "ServerBoost_BlessingQi"or "ServerBoost_BlessingPhysique"if(tonumber(workspace:GetAttribute(boostAttr))or 0)>srvNow+30 then
return false
end
if(tonumber(workspace:GetAttribute("BlessingLockUntil"))or 0)>srvNow+2 then
return false
end
if(tonumber(lp:GetAttribute("BlessingReadyAt"))or 0)>srvNow+2 then
return false
end
return true
end
local function tryClaimHeavensBlessing(statCap)local normStat=(tostring(statCap):lower()=="qi")and "Qi"or "Physique"if not needsHeavensBlessing(normStat)then return false end local actR=R.BlessingAction or Remotes:FindFirstChild("BlessingAction")if not actR then return false end
state.lastBlessingAttempt=os.clock()local prevStatus=state.statusText
state.statusText="Claiming Heaven's Blessing ("..normStat..")..."leaveStation()local function findBlessShrine()local w1=workspace:FindFirstChild("World1")local bs=w1 and w1:FindFirstChild("BlessingShrines")if bs then
for _,ch in ipairs(bs:GetChildren())do local pr=ch:FindFirstChild("BlessPrompt",true)or ch:FindFirstChildWhichIsA("ProximityPrompt",true)local pos=(pr and getPromptPos(pr))or(ch:IsA("Model")and ch:GetPivot().Position)or(ch:IsA("BasePart")and ch.Position)or nil
if pos then return pos,pr end
end
end
return BLESSING_SHRINE_FALLBACK,nil
end local sPos,sPrompt=findBlessShrine()local okTravel=travelTo(sPos+Vector3.new(0,2,-4),function()return not state.running or not state.autoQuest or not state.autoBlessing or isInTrialOrBreakthrough()end)if not okTravel then
 local _,_,hrpChk=getChar()if not hrpChk or(hrpChk.Position-sPos).Magnitude>14 then
state.statusText=prevStatus
return false
end
end local _,hmB,hrpB=getChar()if isFlightBusyOrResidual(hmB,hrpB)then
ensureFlight(false)end
sPos,sPrompt=findBlessShrine()if sPrompt and sPrompt.Parent and sPrompt.Enabled then
triggerPrompt(sPrompt,Vector3.new(0,1.5,-3.5),true)task.wait(0.15)end local okCall,okSrv=safeInvoke(actR,5.5,"Bless",normStat)pcall(function()local uiEv=ReplicatedStorage:FindFirstChild("UIEvents")local camEv=uiEv and uiEv:FindFirstChild("CloseAllMenus")if camEv and camEv:IsA("BindableEvent")then camEv:Fire()end local pg=lp:FindFirstChild("PlayerGui")local bp=pg and pg:FindFirstChild("BlessingPanel")
 local eb=bp and bp:FindFirstChild("ExitButton",true)if bp and bp.Enabled and eb and firesignal then firesignal(eb.Activated)end
end)if okCall and okSrv then
state.statusText="Meditating for Heaven's Blessing ("..normStat..")..."local t0=os.clock()local sawChannel=false
while state.running and state.autoQuest and os.clock()-t0<6.5 do
touchLoopBeat()local ch=lp:GetAttribute("BlessingChannel")if ch~=nil and ch~=false and ch~=""then
sawChannel=true
elseif sawChannel or os.clock()-t0>=1.2 then
break
end
task.wait(0.12)end
task.wait(0.15)end
state.statusText=prevStatus local boostAttr=(normStat=="Qi")and "ServerBoost_BlessingQi"or "ServerBoost_BlessingPhysique"return(tonumber(workspace:GetAttribute(boostAttr))or 0)>workspace:GetServerTimeNow()end
local MANUAL_BUY_PRIORITY={"bloodSeaScripture","primordialOrigin","nineHeavens","frostPlumHeartSutra","dragonBone","starforgeBreathing","celestialRiver","titanMarrow","thunderPulse","vajraBody","flowingCloud","ironBody",}
E.MANUAL_BUY_PRIORITY,E.autoClaimSectFree,E.autoCombineMapFragments,E.autoEquipBestRelics,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots=MANUAL_BUY_PRIORITY,autoClaimSectFree,autoCombineMapFragments,autoEquipBestRelics,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots
E.autoRefineMaxedManuals,E.autoSaveNearestShrine,E.autoUpgradeMeridians,E.claimAllRewards,E.ensureCaveState,E.ensureYellowSpringsState,E.equipBestManual,E.equipBestRoots=autoRefineMaxedManuals,autoSaveNearestShrine,autoUpgradeMeridians,claimAllRewards,ensureCaveState,ensureYellowSpringsState,equipBestManual,equipBestRoots
E.maybeMeasureStele,E.needsHeavensBlessing,E.triggerPrompt,E.tryClaimHeavensBlessing=maybeMeasureStele,needsHeavensBlessing,triggerPrompt,tryClaimHeavensBlessing
