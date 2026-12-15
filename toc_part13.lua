local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local CoreGui,HttpService,ReplicatedStorage,RunService=game:GetService("CoreGui"),game:GetService("HttpService"),game:GetService("ReplicatedStorage"),game:GetService("RunService")
local BOSS_DROP_DEFS,CHEST_TIER_DEFS,PILL_DEFS,R,autoClaimSectFree,checkAndMendGear,checkMerchantForManuals,clearFlightAttrs,diagLog,diagSafeStr=E.BOSS_DROP_DEFS,E.CHEST_TIER_DEFS,E.PILL_DEFS,E.R,E.autoClaimSectFree,E.checkAndMendGear,E.checkMerchantForManuals,E.clearFlightAttrs,E.diagLog,E.diagSafeStr
local ensureBossFilterDefaults,ensureCaveState,ensureFlight,ensurePillBuff,ensureSmithyState,equipBestGearSet,fightMobs,findMySoulBodyPos,getBiSProgressSummary,getChar=E.ensureBossFilterDefaults,E.ensureCaveState,E.ensureFlight,E.ensurePillBuff,E.ensureSmithyState,E.equipBestGearSet,E.fightMobs,E.findMySoulBodyPos,E.getBiSProgressSummary,E.getChar
local getMobPos,getNextSoulUpgradeBuy,getUnlockedStations,getUpdate1Snapshot,huntOpBossDrops,isActivelyTraining,isBossSelected,isFallenRiftOpenNow,isFlyingNow,isInCaveNow=E.getMobPos,E.getNextSoulUpgradeBuy,E.getUnlockedStations,E.getUpdate1Snapshot,E.huntOpBossDrops,E.isActivelyTraining,E.isBossSelected,E.isFallenRiftOpenNow,E.isFlyingNow,E.isInCaveNow
local isInSmithyNow,isInTrialOrBreakthrough,isSoulDiveSupported,leaveStation,loadUserSettings,lp,returnSoulToBody,runAutoMining,runBeastAwakeningTrial,runForgeMatGatherCycle=E.isInSmithyNow,E.isInTrialOrBreakthrough,E.isSoulDiveSupported,E.leaveStation,E.loadUserSettings,E.lp,E.returnSoulToBody,E.runAutoMining,E.runBeastAwakeningTrial,E.runForgeMatGatherCycle
local runForgeUpgradeCycle,runGhostMarketBuyer,runSoulCultivationCycle,runWinterFortuneCycle,safeInvoke,saveUserSettings,scanLiveMapChests,state,syncAutoPausePills,toVec3=E.runForgeUpgradeCycle,E.runGhostMarketBuyer,E.runSoulCultivationCycle,E.runWinterFortuneCycle,E.safeInvoke,E.saveUserSettings,E.scanLiveMapChests,E.state,E.syncAutoPausePills,E.toVec3
local touchLoopBeat,travelTo,triggerPrompt=E.touchLoopBeat,E.travelTo,E.triggerPrompt
local function runSoulBreakthroughStep(soulStage,cap,allowWhenPaused)local didStep=false local ess=tonumber(lp:GetAttribute("SoulEssence"))or 0
if soulStage>=6 then
for _ =1,8 do
ess=tonumber(lp:GetAttribute("SoulEssence"))or ess local trId=getNextSoulUpgradeBuy(ess)if not trId then break end local uOk,uRes=safeInvoke(R.SoulCultRequest,4.5,"BuyUpgrade",trId)if uOk and(uRes==true or(type(uRes)=="table"and uRes.ok~=false))then
didStep=true local newLv=(tonumber(lp:GetAttribute("SoulUpgrade"..trId))or 0)state.statusText=string.format("Soul Upgrade: %s (Lv %d/10)",trId,newLv)task.wait(1.15)else
break
end
end
end
ess=tonumber(lp:GetAttribute("SoulEssence"))or ess local diveCd=tostring(lp:GetAttribute("SoulTalents")or ""):find("StillSea",1,true)and 47 or 92 local diveSrvReady=workspace:GetServerTimeNow()>=(tonumber(lp:GetAttribute("SoulDiveReadyAt"))or 0)if soulStage>=3 and isSoulDiveSupported()and(soulStage<6 or ess<cap or allowWhenPaused)and diveSrvReady and(allowWhenPaused or os.clock()>=(state._nextSoulDiveAt or 0))then
if lp:GetAttribute("SoulProjected")==true then returnSoulToBody(nil)end
equipBestGearSet("Soul",false)leaveStation()if isFlyingNow()then pcall(ensureFlight,false)end
state._soulDiveSession=nil local dvT0=os.clock()local dvEss0=tonumber(lp:GetAttribute("SoulEssence"))or 0 local dOk,dRes,dMsg=safeInvoke(R.SoulCultRequest,5.5,"Dive")if dOk and(dRes==true or(type(dRes)=="table"and dRes.ok~=false))then
didStep=true
state._nextSoulDiveAt=os.clock()+diveCd
state.statusText="Soul Cultivation: Diving for Bright Thoughts (40s)..."local wt=os.clock()while os.clock()-wt<44 and(state._soulDiveSession~=nil or os.clock()-wt<3.0)and state.running do
touchLoopBeat()if not allowWhenPaused and not state.soulOnlyFocusMode and state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then break end
task.wait(0.25)end
diagLog("SOUL","SOUL_DIVE_END",{ok=true,sec=math.floor((os.clock()-dvT0)*10)/10,essDelta=math.max(0,(tonumber(lp:GetAttribute("SoulEssence"))or dvEss0)-dvEss0),reason="ok",})else local dvErr=diagSafeStr(dMsg~=nil and dMsg or dRes,48)if dvErr:find("Unknown",1,true)then state._soulDiveUnsupported=true end
state._nextSoulDiveAt=os.clock()+18
diagLog("SOUL","SOUL_DIVE_END",{ok=false,sec=math.floor((os.clock()-dvT0)*10)/10,essDelta=0,reason=dvErr~=""and dvErr or "invoke_fail",})end
end
ess=tonumber(lp:GetAttribute("SoulEssence"))or 0
if not(cap>0 and ess>=cap and soulStage<6)then return didStep end
if soulStage==1 or soulStage==3 or soulStage==4 or soulStage==5 then local btReadyAt=tonumber(lp:GetAttribute("SoulReadyAt"))or 0
if lp:GetAttribute("SoulProjected")~=true and workspace:GetServerTimeNow()<btReadyAt then
state.statusText=string.format("Soul Breakthrough: Settling (%ds)...",math.ceil(btReadyAt-workspace:GetServerTimeNow()))return false
end
if lp:GetAttribute("SoulProjected")==true then returnSoulToBody(nil)end
if soulStage==5 then
if isInSmithyNow()then pcall(ensureSmithyState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end local _,_,btHrp=getChar()local plainP=(getgenv and getgenv().__TocEnv and getgenv().__TocEnv.SOUL_OPEN_PLAIN)or Vector3.new(-1290,101,20)if btHrp and(btHrp.Position-plainP).Magnitude>60 then
state.statusText="Soul Breakthrough: Moving to open plain for Beast Awakening..."travelTo(plainP,function()return not state.running or not state.autoQuest end)end
end
if not isActivelyTraining()then local cB,hB,rB=getChar()if cB and hB and rB then
if isFlyingNow()then pcall(ensureFlight,false)end local toolB=cB:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering")if toolB then
if toolB.Parent~=cB then pcall(function()hB:EquipTool(toolB)end)end
pcall(function()toolB:Activate()end)local wtM=os.clock()while os.clock()-wtM<2.2 and not isActivelyTraining()and state.running do task.wait(0.1)end
end
end
end
state._activeSoulTrial=nil local trT0=os.clock()local bOk,bRes,bMsg=safeInvoke(R.SoulCultRequest,5.5,"Breakthrough")if bOk and(bRes==true or(type(bRes)=="table"and bRes.ok~=false))then
state.statusText="Soul Breakthrough: Trial Started!"local wtB=os.clock()while os.clock()-wtB<5 and lp:GetAttribute("SoulTrial")==nil and not state._activeSoulTrial and state.running do
task.wait(0.15)end local tName=tostring(lp:GetAttribute("SoulTrial")or(state._activeSoulTrial and state._activeSoulTrial.id)or "")if tName=="SeveredCord"then
state.statusText="Soul Breakthrough: Walking Severed Cord back to body..."local scEnd=os.clock()+88
while state.running and(tostring(lp:GetAttribute("SoulTrial")or "")=="SeveredCord"or(state._activeSoulTrial and state._activeSoulTrial.id=="SeveredCord"))and os.clock()<scEnd do
touchLoopBeat()local bP=(state._activeSoulTrial and typeof(state._activeSoulTrial.body)=="Vector3"and state._activeSoulTrial.body)or findMySoulBodyPos()if bP then
travelTo(bP,function()return not state.running or(tostring(lp:GetAttribute("SoulTrial")or "")~="SeveredCord"and not state._activeSoulTrial)or os.clock()>=scEnd
end,true,true)end
task.wait(0.15)end
elseif tName=="SoulFurnace"or tName=="TenCourts"then
state.statusText=(tName=="TenCourts")and "Soul Breakthrough: Facing the Ten Courts..."or "Soul Breakthrough: Tempering in Soul Furnace..."local sfEnd=os.clock()+((tName=="TenCourts")and 115 or 65)while state.running and(tostring(lp:GetAttribute("SoulTrial")or "")==tName or(state._activeSoulTrial and state._activeSoulTrial.id==tName))and os.clock()<sfEnd do
touchLoopBeat()task.wait(0.2)end
elseif tName=="BeastAwakening"then
runBeastAwakeningTrial()end local stAfter=tonumber(lp:GetAttribute("SoulStage"))or soulStage local bSt=state._lastBeastStats
diagLog("SOUL","SOUL_TRIAL_END",{trial=tName,fromStage=soulStage,toStage=stAfter,ok=stAfter>soulStage,touches=(tName=="BeastAwakening"and bSt)and bSt.touches or nil,hits=(tName=="BeastAwakening"and bSt)and bSt.hits or nil,sec=math.floor((os.clock()-trT0)*10)/10,reason=stAfter>soulStage and "ok"or "not_advanced",})return true
elseif bOk and bRes==false and bMsg then local bMsgS=diagSafeStr(bMsg,48)state.statusText="Soul Breakthrough: "..bMsgS
diagLog("SOUL","SOUL_TRIAL_END",{trial="invoke",fromStage=soulStage,toStage=soulStage,ok=false,sec=math.floor((os.clock()-trT0)*10)/10,reason=bMsgS})end
else
state.statusText=string.format("Soul Breakthrough Ready (Stage %d->%d): Waiting manual trial!",soulStage,soulStage+1)end
return false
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
syncReplayDay()local rpT0=os.clock()local function logReplay(okR,reasonR)diagLog("COMBAT","BOSS_REPLAY_END",{boss=tostring(bossKey),ok=okR==true,sec=math.floor((os.clock()-rpT0)*10)/10,count=getReplayCount(bossKey),reason=reasonR or(okR and "ok"or "failed"),})end
if bossKey=="Yanluo"then
leaveStation()state.statusText=string.format("Boss Replay: Yanluo (%d/3)",getReplayCount("Yanluo")+1)if not ensureCaveState(true)then
state.replayCooldowns.Yanluo=os.clock()+30
logReplay(false,"cave_fail")return false
end
if not travelTo(Vector3.new(-24465,517,56))then
state.replayCooldowns.Yanluo=os.clock()+30
logReplay(false,"travel_fail")return false
end local w1=workspace:FindFirstChild("World1")local yanNpc=w1 and w1:FindFirstChild("NPCs")and w1.NPCs:FindFirstChild("Abyssal Bone Patriarch, Yanluo")local yPrompt=yanNpc and yanNpc:FindFirstChild("YanluoJudgmentPrompt",true)if not yPrompt or not yPrompt.Enabled then
state.replayCooldowns.Yanluo=os.clock()+45
logReplay(false,"no_prompt")return false
end
triggerPrompt(yPrompt)local wtEnter=os.clock()while state.running and os.clock()-wtEnter<12 do
touchLoopBeat()if lp:GetAttribute("InYanluoArena")~=nil then break end
task.wait(0.2)end
if lp:GetAttribute("InYanluoArena")==nil then
state.replayCooldowns.Yanluo=os.clock()+45
logReplay(false,"enter_timeout")return false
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
logReplay(true,"ok")return true
end
state.replayCooldowns.Yanluo=os.clock()+30
logReplay(false,"fight_timeout")return false
elseif bossKey=="HeartDemon"then
leaveStation()state.statusText=string.format("Boss Replay: Tribulation Demon (%d/3)",getReplayCount("HeartDemon")+1)if isInCaveNow()and not ensureCaveState(false)then
state.replayCooldowns.HeartDemon=os.clock()+30
logReplay(false,"cave_exit_fail")return false
end local w1=workspace:FindFirstChild("World1")local tNpcs=w1 and w1:FindFirstChild("TribulationNPCs")local npc=tNpcs and(tNpcs:FindFirstChild("MahayanaElder")or tNpcs:GetChildren()[1])local nPos=npc and(npc:IsA("Model")and npc:GetPivot().Position or(npc:IsA("BasePart")and npc.Position))if not npc or not nPos then
state.replayCooldowns.HeartDemon=os.clock()+60
logReplay(false,"no_npc")return false
end
if not travelTo(nPos+Vector3.new(0,2,0))then
state.replayCooldowns.HeartDemon=os.clock()+30
logReplay(false,"travel_fail")return false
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
logReplay(false,"cannot_face")return false
end local fhd=R.FaceHeartDemon
if fhd and lp:GetAttribute("InHeartDemonArena")==nil then
pcall(function()fhd:FireServer(tribId)end)end local wtEnter=os.clock()while state.running and os.clock()-wtEnter<12 do
touchLoopBeat()if lp:GetAttribute("InHeartDemonArena")~=nil or isInTrialOrBreakthrough()then break end
task.wait(0.2)end
if lp:GetAttribute("InHeartDemonArena")==nil and not isInTrialOrBreakthrough()then
state.replayCooldowns.HeartDemon=os.clock()+45
logReplay(false,"enter_timeout")return false
end local wtDone=os.clock()while state.running and(lp:GetAttribute("InHeartDemonArena")~=nil or isInTrialOrBreakthrough())and os.clock()-wtDone<150 do
touchLoopBeat()task.wait(0.3)end
state.replayCounts.HeartDemon=getReplayCount("HeartDemon")+1
state.replayCooldowns.HeartDemon=os.clock()+6
logReplay(true,"ok")return true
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
local function createGui()local parentGui=(gethui and gethui())or CoreGui local existing=parentGui:FindFirstChild("TocAutoQuestGui")if existing then existing:Destroy()end local sg=Instance.new("ScreenGui")sg.Name="TocAutoQuestGui"sg.ResetOnSpawn=false
sg.ZIndexBehavior=Enum.ZIndexBehavior.Sibling local okP=pcall(function()sg.Parent=parentGui end)if not okP or not sg.Parent then
parentGui=lp:WaitForChild("PlayerGui")local ex2=parentGui:FindFirstChild("TocAutoQuestGui")if ex2 then ex2:Destroy()end
sg.Parent=parentGui
end local fullW,fullH,miniH=320,520,34 local frame=Instance.new("Frame")frame.Size=UDim2.fromOffset(fullW,fullH)frame.Position=UDim2.new(0,16,0.5,-260)frame.BackgroundColor3=Color3.fromRGB(22,20,26)frame.BorderSizePixel=0
frame.Active=true
frame.Draggable=true
frame.Parent=sg
Instance.new("UICorner",frame).CornerRadius=UDim.new(0,10)local stroke=Instance.new("UIStroke",frame)stroke.Color=Color3.fromRGB(212,168,86)stroke.Thickness=1.5 local title=Instance.new("TextLabel")title.Size=UDim2.new(1,-68,0,28)title.Position=UDim2.fromOffset(10,3)title.BackgroundTransparency=1
title.Font=Enum.Font.GothamBold
title.TextSize=13
title.TextColor3=Color3.fromRGB(245,214,145)title.TextXAlignment=Enum.TextXAlignment.Left
title.Text="TOC FULL AUTO"title.Parent=frame local minBtn=Instance.new("TextButton")minBtn.Size=UDim2.fromOffset(24,24)minBtn.Position=UDim2.new(1,-56,0,5)minBtn.BackgroundColor3=Color3.fromRGB(62,60,74)minBtn.Text="-"minBtn.Font=Enum.Font.GothamBold
minBtn.TextSize=14
minBtn.TextColor3=Color3.new(1,1,1)minBtn.Parent=frame
Instance.new("UICorner",minBtn).CornerRadius=UDim.new(0,6)local closeBtn=Instance.new("TextButton")closeBtn.Size=UDim2.fromOffset(24,24)closeBtn.Position=UDim2.new(1,-28,0,5)closeBtn.BackgroundColor3=Color3.fromRGB(160,50,50)closeBtn.Text="X"closeBtn.Font=Enum.Font.GothamBold
closeBtn.TextSize=12
closeBtn.TextColor3=Color3.new(1,1,1)closeBtn.Parent=frame
Instance.new("UICorner",closeBtn).CornerRadius=UDim.new(0,6)local infoLbl=Instance.new("TextLabel")infoLbl.Size=UDim2.new(1,-16,0,62)infoLbl.Position=UDim2.fromOffset(8,34)infoLbl.BackgroundColor3=Color3.fromRGB(32,30,38)infoLbl.Font=Enum.Font.Gotham
infoLbl.TextSize=11
infoLbl.TextColor3=Color3.fromRGB(230,230,235)infoLbl.TextXAlignment=Enum.TextXAlignment.Left
infoLbl.TextYAlignment=Enum.TextYAlignment.Top
infoLbl.TextWrapped=true
infoLbl.Text="Loading..."infoLbl.Parent=frame
Instance.new("UICorner",infoLbl).CornerRadius=UDim.new(0,6)local pad=Instance.new("UIPadding",infoLbl)pad.PaddingLeft=UDim.new(0,7)pad.PaddingTop=UDim.new(0,5)pad.PaddingRight=UDim.new(0,7)local tabBar=Instance.new("Frame")tabBar.Size=UDim2.new(1,-16,0,26)tabBar.Position=UDim2.fromOffset(8,100)tabBar.BackgroundTransparency=1
tabBar.Parent=frame local tabLay=Instance.new("UIListLayout",tabBar)tabLay.FillDirection=Enum.FillDirection.Horizontal
tabLay.Padding=UDim.new(0,4)local bodyWrap=Instance.new("Frame")bodyWrap.Size=UDim2.new(1,-16,1,-138)bodyWrap.Position=UDim2.fromOffset(8,130)bodyWrap.BackgroundTransparency=1
bodyWrap.Parent=frame local tabNames={"Main","Pills","Train","Bosses","Chests","Update1"}local tabButtons,tabPages={},{}local activeTab="Main"for _,tName in ipairs(tabNames)do local tb=Instance.new("TextButton")tb.Size=UDim2.new(1/#tabNames,-3,1,0)tb.Font=Enum.Font.GothamBold
tb.TextSize=10
tb.Text=tName
tb.Parent=tabBar
Instance.new("UICorner",tb).CornerRadius=UDim.new(0,6)tabButtons[tName]=tb local sf=Instance.new("ScrollingFrame")sf.Size=UDim2.fromScale(1,1)sf.BackgroundTransparency=1
sf.BorderSizePixel=0
sf.ScrollBarThickness=4
sf.ScrollBarImageColor3=Color3.fromRGB(212,168,86)sf.CanvasSize=UDim2.new(0,0,0,0)sf.AutomaticCanvasSize=Enum.AutomaticSize.Y
sf.Visible=(tName=="Main")sf.Parent=bodyWrap local lay=Instance.new("UIListLayout",sf)lay.Padding=UDim.new(0,4)lay.SortOrder=Enum.SortOrder.LayoutOrder local sp=Instance.new("UIPadding",sf)sp.PaddingRight=UDim.new(0,6)tabPages[tName]=sf
end local function clearPage(sf)for _,ch in ipairs(sf:GetChildren())do
if ch:IsA("GuiObject")then ch:Destroy()end
end
end local function mkBtn(parent,order,text,h,bg,fg,sz)local b=Instance.new("TextButton")b.LayoutOrder=order
b.Size=UDim2.new(1,0,0,h or 24)b.BackgroundColor3=bg or Color3.fromRGB(52,52,64)b.TextColor3=fg or Color3.new(1,1,1)b.Font=Enum.Font.GothamSemibold
b.TextSize=sz or 11
b.Text=text
b.Parent=parent
Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)return b
end local function mkLbl(parent,order,text,h,bg,fg,alignLeft)local l=Instance.new("TextLabel")l.LayoutOrder=order
l.Size=UDim2.new(1,0,0,h or 20)l.BackgroundColor3=bg or Color3.fromRGB(32,30,38)l.BackgroundTransparency=bg and 0 or 1
l.TextColor3=fg or Color3.fromRGB(245,214,145)l.Font=Enum.Font.GothamBold
l.TextSize=11
l.TextWrapped=true
l.TextXAlignment=alignLeft and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
l.Text=text
l.Parent=parent
if bg then Instance.new("UICorner",l).CornerRadius=UDim.new(0,6)end
return l
end local function mkRow(parent,order,h)local r=Instance.new("Frame")r.LayoutOrder=order
r.Size=UDim2.new(1,0,0,h or 24)r.BackgroundTransparency=1
r.Parent=parent local rl=Instance.new("UIListLayout",r)rl.FillDirection=Enum.FillDirection.Horizontal
rl.Padding=UDim.new(0,4)return r
end local mainRefreshers={}local function refreshMainToggles()for _,fn in ipairs(mainRefreshers)do fn()end
end local mainPage=tabPages.Main local mainOrd=0 local NOCLIP_MODES={"Smart","Always","Off"}local NOCLIP_STYLE={Smart={text="Noclip: SMART",bg=Color3.fromRGB(42,132,148)},Always={text="Noclip: ALWAYS",bg=Color3.fromRGB(184,118,38)},Off={text="Noclip: OFF",bg=Color3.fromRGB(70,70,82)},}for _,t in ipairs({{"Auto Quest","autoQuest"},{"Auto Pills","autoPills"},{"Auto Pause Pills","autoPausePills"},
{"Auto Breakthrough","autoBreakthrough"},{"Auto Buy Manuals/Pills","autoManuals"},{"Auto Apt/Roots/Gear","autoUpgrade"},{"Auto Save Spawn","autoSaveShrine"},{"Smart Respawn Return","autoRespawnReturn"},{"Fast Travel Shrines","autoFastTravel"},{"Auto Flight (High)","autoFlight"},{"Scan & Avoid","autoScanAvoid"},{"Jump & Dash Boost","autoJumpTravel"},{"Noclip Mode","noclipMode"},
{"Hunt OP Boss Drops","autoBossHunt"},{"Boss Fight Replays","autoBossReplays"},{"Auto Collect Chests","autoChests"},{"Auto Block & Parry","autoBlockParry"},{"Cave Flight","autoCaveFlight"},{"Auto Heaven's Blessing","autoBlessing"},{"Auto Sect Daily (Free)","autoSectFree"},{"Auto Combine Maps","autoCombineMaps"},{"Auto Refine Manuals","autoRefineManuals"},})do
mainOrd+=1 local label,key=t[1],t[2]local btn=mkBtn(mainPage,mainOrd,"",24)local function ref()if key=="noclipMode"then local stDef=NOCLIP_STYLE[state.noclipMode]or NOCLIP_STYLE.Smart
btn.BackgroundColor3=stDef.bg
btn.Text=stDef.text
else
btn.BackgroundColor3=state[key]and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82)btn.Text=label..": "..(state[key]and "ON"or "OFF")end
end
btn.Activated:Connect(function()if key=="noclipMode"then local idx=table.find(NOCLIP_MODES,state.noclipMode)or 1
state.noclipMode=NOCLIP_MODES[(idx%#NOCLIP_MODES)+1]state.autoNoclip=(state.noclipMode=="Always")else
state[key]=not state[key]if key=="autoQuest"and not state[key]then
leaveStation()elseif key=="autoPausePills"and state[key]then
pcall(syncAutoPausePills)elseif key=="autoChests"and state[key]then
state.lastChestCheck=0
state._chestSpawnDirty=true
elseif key=="autoBossHunt"and state[key]then
state._bossSpawnDirty=true
elseif key=="autoBlessing"and state[key]then
state.lastBlessingAttempt=0
elseif key=="autoSectFree"and state[key]then
state.lastSectCheck=0
elseif key=="autoCombineMaps"and state[key]then
state.lastMiscCheck=0
elseif key=="autoRefineManuals"and state[key]then
state.lastRefineCheck=0
end
end
saveUserSettings()ref()end)ref()table.insert(mainRefreshers,ref)end local function buildPillsTab(forceFetch)local pg=tabPages.Pills
clearPage(pg)if forceFetch or not state.pillInvCache or os.clock()-(state.pillInvCacheAt or 0)>=6 then local okI,invI=safeInvoke(R.GetPillInventory,4.0)if okI and type(invI)=="table"then
state.pillInvCache=invI
state.pillInvCacheAt=os.clock()end
end local owned=(state.pillInvCache and type(state.pillInvCache.owned)=="table")and state.pillInvCache.owned or{}local ab=lp:FindFirstChild("ActiveBuffs")local ord=0 local function nxt()ord+=1;return ord end local r1=mkRow(pg,nxt(),24)
 local bAP=mkBtn(r1,1,"Auto Pills: "..(state.autoPills and "ON"or "OFF"),24,state.autoPills and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bAP.Size=UDim2.new(0.5,-2,1,0)bAP.Activated:Connect(function()state.autoPills=not state.autoPills
saveUserSettings();refreshMainToggles();buildPillsTab(false)end)local bPP=mkBtn(r1,2,"Auto Pause: "..(state.autoPausePills and "ON"or "OFF"),24,state.autoPausePills and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bPP.Size=UDim2.new(0.5,-2,1,0)bPP.Activated:Connect(function()state.autoPausePills=not state.autoPausePills
if state.autoPausePills then pcall(syncAutoPausePills)end
saveUserSettings();refreshMainToggles();buildPillsTab(false)end)local bFb=mkBtn(pg,nxt(),"Fallback Auto if 0 Owned: "..(state.pillFallbackAuto and "ON"or "OFF"),24,state.pillFallbackAuto and Color3.fromRGB(165,118,42)or Color3.fromRGB(64,64,76))bFb.Activated:Connect(function()state.pillFallbackAuto=not state.pillFallbackAuto
state.lastPillCheck=0
saveUserSettings();buildPillsTab(false)end)local r2=mkRow(pg,nxt(),22)local bAllA=mkBtn(r2,1,"Reset Both: Auto",22,Color3.fromRGB(58,78,112))bAllA.Size=UDim2.new(0.5,-2,1,0)bAllA.Activated:Connect(function()state.qiPillChoice="Auto";state.bodyPillChoice="Auto";state.lastPillCheck=0
saveUserSettings()task.spawn(function()pcall(syncAutoPausePills)end)buildPillsTab(false)end)local bRef=mkBtn(r2,2,"Refresh Bag",22,Color3.fromRGB(62,60,74))bRef.Size=UDim2.new(0.5,-2,1,0)bRef.Activated:Connect(function()buildPillsTab(true)end)local function buffBadge(pid)local ch=ab and ab:FindFirstChild(pid)if not ch then return ""end local rem=tonumber(ch:GetAttribute("RemainingTime"))or 0
if rem<=0 then return ""end
return ch:GetAttribute("Paused")==true and " [PAUSED]"or " [ACTIVE]"end local function addPillSection(statCap,headerTxt,curChoice,isQi)mkLbl(pg,nxt(),headerTxt.." (Selected: "..tostring(curChoice)..")",20,nil,Color3.fromRGB(245,214,145),true)
 local aSel=(curChoice=="Auto")local bAuto=mkBtn(pg,nxt(),(aSel and "▶ "or "  ").."Auto (Smart by Realm)",24,aSel and Color3.fromRGB(52,130,82)or Color3.fromRGB(45,44,54))bAuto.TextXAlignment=Enum.TextXAlignment.Left
bAuto.Activated:Connect(function()if isQi then state.qiPillChoice="Auto"else state.bodyPillChoice="Auto"end
state.lastPillCheck=0
saveUserSettings()task.spawn(function()pcall(syncAutoPausePills)local tr,stC=isActivelyTraining()if tr and stC==statCap then pcall(ensurePillBuff,statCap,true)end
if activeTab=="Pills"and sg.Parent then buildPillsTab(false)end
end)buildPillsTab(false)end)for _,pd in ipairs(PILL_DEFS)do
if pd.stat==statCap or pd.stat=="Both"then local sel=(curChoice==pd.id)local cnt=tonumber(owned[pd.id])or 0 local bdg=buffBadge(pd.id)local txt=string.format("%s%s [%s x%s] (%d)%s",sel and "▶ "or "  ",pd.name,pd.rarity,tostring(pd.mult),cnt,bdg)local col=sel and Color3.fromRGB(52,130,82)or(bdg==" [ACTIVE]"and Color3.fromRGB(52,85,118)or Color3.fromRGB(45,44,54))
 local bp=mkBtn(pg,nxt(),txt,24,col,cnt>0 and Color3.new(1,1,1)or Color3.fromRGB(165,165,175),11)bp.TextXAlignment=Enum.TextXAlignment.Left
bp.Activated:Connect(function()if isQi then state.qiPillChoice=pd.id else state.bodyPillChoice=pd.id end
state.lastPillCheck=0
saveUserSettings()task.spawn(function()pcall(syncAutoPausePills)local tr,stC=isActivelyTraining()if tr and stC==statCap then pcall(ensurePillBuff,statCap,true)end
if activeTab=="Pills"and sg.Parent then buildPillsTab(false)end
end)buildPillsTab(false)end)end
end
end
addPillSection("Qi","Qi Training Pill:",state.qiPillChoice,true)addPillSection("Physique","Body Training Pill:",state.bodyPillChoice,false)end local function buildTrainTab()local pg=tabPages.Train
clearPage(pg)local ord=0 local function nxt()ord+=1;return ord end
mkLbl(pg,nxt(),"Endgame Training (After All Quests Done)",20,nil,Color3.fromRGB(245,214,145),true)local rMode=mkRow(pg,nxt(),26)for idxM,mInfo in ipairs({{"Auto","Auto"},{"Qi","Qi"},{"Body","Physique"}})do local lbl,modeVal=mInfo[1],mInfo[2]local sel=(state.endgameStatMode==modeVal)local mb=mkBtn(rMode,idxM,(sel and "▶ "or "")..lbl,26,sel and Color3.fromRGB(52,140,82)or Color3.fromRGB(56,55,68),nil,11)mb.Size=UDim2.new(0.333,-3,1,0)
mb.Activated:Connect(function()state.endgameStatMode=modeVal
state.endgameConfigRev=(state.endgameConfigRev or 0)+1
saveUserSettings()buildTrainTab()end)end local curSummary=string.format("Mode: %s | Qi: %s | Body: %s",tostring(state.endgameStatMode),tostring(state.endgameQiStation),tostring(state.endgameBodyStation))mkLbl(pg,nxt(),curSummary,28,Color3.fromRGB(34,33,42),Color3.fromRGB(220,220,230),false)local rAct=mkRow(pg,nxt(),22)local bRef=mkBtn(rAct,1,"Refresh Spots",22,Color3.fromRGB(62,60,74))bRef.Size=UDim2.new(0.5,-2,1,0)
bRef.Activated:Connect(function()buildTrainTab()end)local bClr=mkBtn(rAct,2,"Reset Spots: Auto Best",22,Color3.fromRGB(58,78,112))bClr.Size=UDim2.new(0.5,-2,1,0)bClr.Activated:Connect(function()state.endgameQiStation="Auto";state.endgameBodyStation="Auto"state.endgameConfigRev=(state.endgameConfigRev or 0)+1
saveUserSettings()buildTrainTab()end)local function addSpotList(statCap,titleTxt,curVal,isQi)mkLbl(pg,nxt(),titleTxt,20,nil,Color3.fromRGB(245,214,145),true)local aSel=(curVal=="Auto")local ba=mkBtn(pg,nxt(),(aSel and "▶ "or "  ").."Auto Best (Highest Unlocked)",24,aSel and Color3.fromRGB(52,130,82)or Color3.fromRGB(45,44,54))ba.TextXAlignment=Enum.TextXAlignment.Left
ba.Activated:Connect(function()if isQi then state.endgameQiStation="Auto"else state.endgameBodyStation="Auto"end
state.endgameConfigRev=(state.endgameConfigRev or 0)+1
saveUserSettings()buildTrainTab()end)local okS,list=pcall(getUnlockedStations,statCap,nil,true)if okS and type(list)=="table"then local dedup,ordered={},{}for _,st in ipairs(list)do local nm=st.areaName or st.stationType
if nm and not dedup[nm]then
dedup[nm]=st
table.insert(ordered,st)elseif nm and dedup[nm]and st.mult>(dedup[nm].mult or 0)then
dedup[nm].mult=st.mult
end
end
table.sort(ordered,function(a,b)return(a.mult or 0)>(b.mult or 0)end)for _,st in ipairs(ordered)do
 local nm=st.areaName or st.stationType local sel=(curVal==nm)local tag=st.isZone and " [Zone]"or(st.inCave and " [Cave]"or "")local txt=string.format("%s%s%s (x%s)",sel and "▶ "or "  ",tostring(nm),tag,fmtMult(st.mult))local bs=mkBtn(pg,nxt(),txt,23,sel and Color3.fromRGB(52,130,82)or Color3.fromRGB(44,43,52),nil,11)bs.TextXAlignment=Enum.TextXAlignment.Left
bs.Activated:Connect(function()if isQi then state.endgameQiStation=nm else state.endgameBodyStation=nm end
state.endgameConfigRev=(state.endgameConfigRev or 0)+1
saveUserSettings()buildTrainTab()end)end
end
end
if state.endgameStatMode~="Physique"then
addSpotList("Qi","Qi Spots (Unlocked):",state.endgameQiStation,true)end
if state.endgameStatMode~="Qi"then
addSpotList("Physique","Body Spots (Unlocked):",state.endgameBodyStation,false)end
end local function scanLiveBosses()local _,myHum,myHrp=getChar()local myHp=myHum and myHum.MaxHealth or 0 local now,srvNow=os.clock(),workspace:GetServerTimeNow()local am=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")and workspace.World1.MobSpawns:FindFirstChild("ActiveMobs")local pres=ReplicatedStorage:FindFirstChild("QiSense")and ReplicatedStorage.QiSense:FindFirstChild("Presences")
 local ms=workspace:FindFirstChild("World1")and workspace.World1:FindFirstChild("MobSpawns")local aliveById,nextSpawnById={},{}if am then
for _,m in ipairs(am:GetChildren())do local mid=m:GetAttribute("MobId")local mh=m:FindFirstChildOfClass("Humanoid")local mp=getMobPos(m)if mid and mh and mh.Health>0 then local d=(myHrp and mp)and math.floor((mp-myHrp.Position).Magnitude+0.5)or-1 local prev=aliveById[mid]if not prev or(d>=0 and(prev.dist<0 or d<prev.dist))then
aliveById[mid]={dist=d,hp=mh.MaxHealth}end
end
end
end
if pres then
for _,cfg in ipairs(pres:GetChildren())do
if cfg:GetAttribute("Kind")=="Boss"then local mid=cfg:GetAttribute("MobId")if mid and not aliveById[mid]then local pp=toVec3(cfg:GetAttribute("Position"))local d=(myHrp and pp)and math.floor((pp-myHrp.Position).Magnitude+0.5)or-1
aliveById[mid]={dist=d,hp=0}end
end
end
end
if ms then
for _,sp in ipairs(ms:GetDescendants())do
if sp~=am and not sp:IsDescendantOf(am)then local mid=sp:GetAttribute("MobId")local nextAt=tonumber(sp:GetAttribute("NextSpawnAt"))if mid and nextAt and nextAt>srvNow then local rem=math.floor(nextAt-srvNow)if not nextSpawnById[mid]or rem<nextSpawnById[mid]then
nextSpawnById[mid]=rem
end
end
end
end
end local res={}for _,def in ipairs(BOSS_DROP_DEFS)do local al=aliveById[def.mob]if not al and def.variants then
for _,v in ipairs(def.variants)do
if aliveById[v]then al=aliveById[v];break end
end
end local cdRem=math.max(0,math.floor((state.bossHuntCooldowns[def.mob]or 0)-now))local tooStrong=(al~=nil and al.hp>0 and myHp>0 and myHp<al.hp*def.minHpRatio)res[def.mob]={alive=(al~=nil),dist=al and al.dist or-1,tooStrong=tooStrong,nextIn=nextSpawnById[def.mob],cdRem=cdRem,}end
return res
end local function buildBossesTab()local pg=tabPages.Bosses local prevPos=pg.CanvasPosition
clearPage(pg)ensureBossFilterDefaults()local ord=0 local function nxt()ord+=1;return ord end local bAB=mkBtn(pg,nxt(),"Auto Hunt Bosses: "..(state.autoBossHunt and "ON"or "OFF"),24,state.autoBossHunt and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bAB.Activated:Connect(function()state.autoBossHunt=not state.autoBossHunt
if state.autoBossHunt then state._bossSpawnDirty=true end
saveUserSettings();refreshMainToggles();buildBossesTab()end)local isSelMode=((state.bossHuntMode or "Selected")=="Selected")local bHMode=mkBtn(pg,nxt(),"Hunt Mode: "..(isSelMode and "SELECTED (ALL SPAWNS)"or "MISSING DROPS ONLY"),24,isSelMode and Color3.fromRGB(52,120,150)or Color3.fromRGB(160,110,42))bHMode.Activated:Connect(function()state.bossHuntMode=isSelMode and "Missing"or "Selected"state._bossSpawnDirty=true
saveUserSettings();buildBossesTab()end)local bCave=mkBtn(pg,nxt(),"Include Cave Bosses: "..(state.bossIncludeCave~=false and "ON"or "OFF"),24,state.bossIncludeCave~=false and Color3.fromRGB(52,140,82)or Color3.fromRGB(125,65,65))bCave.Activated:Connect(function()state.bossIncludeCave=(state.bossIncludeCave==false)state._bossSpawnDirty=true
saveUserSettings();buildBossesTab()end)mkLbl(pg,nxt(),"Boss Fight Replays (First 3 Fights Give Drops):",20,nil,Color3.fromRGB(245,214,145),true)local bRep=mkBtn(pg,nxt(),"Boss Fight Replays: "..(state.autoBossReplays and "ON"or "OFF"),24,state.autoBossReplays and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bRep.Activated:Connect(function()state.autoBossReplays=not state.autoBossReplays
saveUserSettings();refreshMainToggles();buildBossesTab()end)local rRep=mkRow(pg,nxt(),22)local yCnt=getReplayCount("Yanluo")local bRepY=mkBtn(rRep,1,string.format("Yanluo (%d/3): %s",yCnt,state.replayYanluo~=false and "ON"or "OFF"),22,state.replayYanluo~=false and Color3.fromRGB(52,120,150)or Color3.fromRGB(70,70,82))bRepY.Size=UDim2.new(0.35,-2,1,0)bRepY.Activated:Connect(function()state.replayYanluo=(state.replayYanluo==false)
saveUserSettings();buildBossesTab()end)local dCnt=getReplayCount("HeartDemon")local bRepD=mkBtn(rRep,2,string.format("Demon (%d/3): %s",dCnt,state.replayHeartDemon~=false and "ON"or "OFF"),22,state.replayHeartDemon~=false and Color3.fromRGB(52,120,150)or Color3.fromRGB(70,70,82))bRepD.Size=UDim2.new(0.35,-2,1,0)bRepD.Activated:Connect(function()state.replayHeartDemon=(state.replayHeartDemon==false)saveUserSettings();buildBossesTab()end)
 local bRepLim=mkBtn(rRep,3,state.replayLimit3~=false and "Stop @ 3"or "Unlimited",22,state.replayLimit3~=false and Color3.fromRGB(160,110,42)or Color3.fromRGB(92,68,138))bRepLim.Size=UDim2.new(0.30,-2,1,0)bRepLim.Activated:Connect(function()state.replayLimit3=(state.replayLimit3==false)saveUserSettings();buildBossesTab()end)local rRepAct=mkRow(pg,nxt(),22)local bRepRst=mkBtn(rRepAct,1,"Reset 3/3 Count",22,Color3.fromRGB(62,60,74))
bRepRst.Size=UDim2.new(0.45,-2,1,0)bRepRst.Activated:Connect(function()state.replayCounts={}state.replayCooldowns={}saveUserSettings();buildBossesTab()end)local bRepNow=mkBtn(rRepAct,2,"Run Replay Now",22,Color3.fromRGB(52,140,82))bRepNow.Size=UDim2.new(0.55,-2,1,0)bRepNow.Activated:Connect(function()if state._manualU1Task then return end
state._manualU1Task=true
task.spawn(function()pcall(runBossReplays,true)state._manualU1Task=nil
saveUserSettings()pcall(buildBossesTab)end)end)local gEnvR=getgenv and getgenv().__TocEnv local riftInfo=(gEnvR and gEnvR.getFallenRiftClockInfo and gEnvR.getFallenRiftClockInfo())or{open=false,opensIn=0,closesIn=0}local riftTimeStr
if riftInfo.open then
riftTimeStr=riftInfo.closesIn>0
and string.format("OPEN (%dm%02ds left)",math.floor(riftInfo.closesIn/60),riftInfo.closesIn%60)or "OPEN"elseif riftInfo.opensIn>0 then
riftTimeStr=string.format("Opens in %dm%02ds",math.floor(riftInfo.opensIn/60),riftInfo.opensIn%60)else
riftTimeStr="Closed"end
mkLbl(pg,nxt(),"Fallen Rift Bosses (Loose Immortal) — "..riftTimeStr,20,nil,riftInfo.open and Color3.fromRGB(160,255,190)or Color3.fromRGB(245,214,145),true)local rRift=mkRow(pg,nxt(),22)local bRiftAuto=mkBtn(rRift,1,"Auto Fallen Rift: "..(state.autoFallenRift and "ON"or "OFF"),22,state.autoFallenRift and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bRiftAuto.Size=UDim2.new(0.58,-2,1,0)bRiftAuto.Activated:Connect(function()
state.autoFallenRift=not(state.autoFallenRift==true)state.lastFallenRiftCheck=0
saveUserSettings();buildBossesTab()end)local bRiftGo=mkBtn(rRift,2,riftInfo.open and "Enter Rift Now"or "Wait Rift",22,riftInfo.open and Color3.fromRGB(130,75,185)or Color3.fromRGB(58,56,68))bRiftGo.Size=UDim2.new(0.42,-2,1,0)bRiftGo.Activated:Connect(function()if state._manualU1Task or not(gEnvR and gEnvR.isFallenRiftOpenNow and gEnvR.isFallenRiftOpenNow())then return end
state._manualU1Task=true
task.spawn(function()pcall(gEnvR.runFallenRiftCycle,true)state._manualU1Task=nil
pcall(buildBossesTab)end)end)do local stayOn=state.fallenRiftStayAfterBoss~=false local bRiftStay=mkBtn(pg,nxt(),stayOn and "After Rift Bosses: Stay & Farm (Ore/Mobs)"or "After Rift Bosses: Leave & Farm Outside",22,stayOn and Color3.fromRGB(48,126,108)or Color3.fromRGB(148,102,46),nil,10)bRiftStay.Activated:Connect(function()state.fallenRiftStayAfterBoss=not stayOn
if state.fallenRiftStayAfterBoss then state._fallenRiftClearedOpensAt=nil end
state.lastFallenRiftCheck=0
saveUserSettings();buildBossesTab()end)end local pityMap,pityOwnedMap={},{}local bpRawUI=lp:GetAttribute("BossPity")if type(bpRawUI)=="string"and bpRawUI~=""then local okP,bpD=pcall(function()return HttpService:JSONDecode(bpRawUI)end)if okP and type(bpD)=="table"then
pityMap=type(bpD.b)=="table"and bpD.b or{}pityOwnedMap=type(bpD.o)=="table"and bpD.o or{}end
end local ownedRelicStr=tostring(lp:GetAttribute("RelicsOwned")or "")local genPity=pityMap.FallenImmortalGeneral and tonumber(pityMap.FallenImmortalGeneral.FallenImmortalSeal)or 0 local genHasSeal=ownedRelicStr:find("FallenImmortalSeal",1,true)~=nil local ascHasHeart=ownedRelicStr:find("FallenSovereignHeart",1,true)~=nil local ascHasSkill=pityOwnedMap.FallenImmortalAscendant and pityOwnedMap.FallenImmortalAscendant.HeartDemonHarvest==true
 local ascPity=pityMap.FallenImmortalAscendant and tonumber(pityMap.FallenImmortalAscendant.FallenSovereignHeart)or 0
mkLbl(pg,nxt(),string.format("  • Fallen Immortal General [B] | Jade Seal: %s",genHasSeal and "OWNED"or("Pity "..tostring(genPity))),20,Color3.fromRGB(36,34,46),Color3.fromRGB(220,215,240),true)mkLbl(pg,nxt(),string.format("  • Heart-Demon Ascendant [SB] | Heart: %s | Harvest: %s",ascHasHeart and "OWNED"or("Pity "..tostring(ascPity).."/150"),ascHasSkill and "OWNED"or "Need"),20,Color3.fromRGB(40,32,48),Color3.fromRGB(245,195,225),true)
 local rPre=mkRow(pg,nxt(),22)local bMaj=mkBtn(rPre,1,"Major (6)",22,Color3.fromRGB(58,78,112))bMaj.Size=UDim2.new(0.26,-2,1,0)bMaj.Activated:Connect(function()for _,def in ipairs(BOSS_DROP_DEFS)do state.bossFilter[def.mob] =(def.defaultOn ==true)end
state.bossHuntCooldowns={};state._bossSpawnDirty=true
saveUserSettings();buildBossesTab()end)local bAll=mkBtn(rPre,2,"All ("..#BOSS_DROP_DEFS..")",22,Color3.fromRGB(64,110,86))bAll.Size=UDim2.new(0.24,-2,1,0)bAll.Activated:Connect(function()for _,def in ipairs(BOSS_DROP_DEFS)do state.bossFilter[def.mob] =true end
state.bossHuntCooldowns={};state._bossSpawnDirty=true
saveUserSettings();buildBossesTab()end)local bNon=mkBtn(rPre,3,"None",22,Color3.fromRGB(98,62,68))bNon.Size=UDim2.new(0.22,-2,1,0)bNon.Activated:Connect(function()for _,def in ipairs(BOSS_DROP_DEFS)do state.bossFilter[def.mob] =false end
saveUserSettings();buildBossesTab()end)local bClr=mkBtn(rPre,4,"Clear CD",22,Color3.fromRGB(62,60,74))bClr.Size=UDim2.new(0.28,-2,1,0)bClr.Activated:Connect(function()state.bossHuntCooldowns={};state.lastBossHunt=0;state.lastCaveBossHunt=0
state._bossSpawnDirty=true
buildBossesTab()end)mkLbl(pg,nxt(),"Select Bosses (Click to Toggle):",20,nil,Color3.fromRGB(245,214,145),true)local okRadar,radar=pcall(scanLiveBosses)radar=(okRadar and type(radar)=="table")and radar or{}for _,def in ipairs(BOSS_DROP_DEFS)do local on=isBossSelected(def)local info=radar[def.mob]or{}local tag=(def.tier=="SuperBoss"and "[SB]"or(def.tier=="MiniBoss"and "[Mini]"or "[B]"))
..(def.cave and "[Cave]"or "")local stBadge
if info.tooStrong then
stBadge="TooStrong"elseif info.alive then
stBadge=info.dist>=0 and("ALIVE "..tostring(info.dist).."m")or "ALIVE"elseif(info.cdRem or 0)>0 then
stBadge="CD "..tostring(info.cdRem).."s"elseif info.nextIn and info.nextIn>0 then
stBadge=info.nextIn>=60
and string.format("in %dm%02ds",math.floor(info.nextIn/60),info.nextIn%60)or string.format("in %ds",info.nextIn)else
stBadge="Wait"end local bg=on
and(info.alive and Color3.fromRGB(48,128,76)or Color3.fromRGB(50,88,66))or(info.alive and Color3.fromRGB(68,62,46)or Color3.fromRGB(44,43,52))local fg=(info.alive and not info.tooStrong)and(on and Color3.fromRGB(220,255,220)or Color3.fromRGB(245,214,145))or(on and Color3.new(1,1,1)or Color3.fromRGB(165,165,175))local pitySuffix=""local bpBoss=pityMap[def.mob]if type(bpBoss)=="table"then local maxP=0
for _,pv in pairs(bpBoss)do local n=tonumber(pv)or 0
if n>maxP then maxP=n end
end
if maxP>0 then
pitySuffix=" | P:"..tostring(maxP)end
end local txt=string.format("%s%s %s | %s%s",on and "▶ "or "  ",def.name or def.mob,tag,stBadge,pitySuffix)local bb=mkBtn(pg,nxt(),txt,24,bg,fg,10)bb.TextXAlignment=Enum.TextXAlignment.Left
bb.Activated:Connect(function()local nxtOn=not isBossSelected(def)state.bossFilter[def.mob]=nxtOn
state.bossHuntCooldowns[def.mob]=nil
for _,v in ipairs(def.variants or{})do state.bossHuntCooldowns[v] =nil end
if nxtOn then state._bossSpawnDirty=true end
saveUserSettings();buildBossesTab()end)end
task.defer(function()if pg.Parent then pg.CanvasPosition=prevPos end
end)end local function buildChestsTab()local pg=tabPages.Chests local prevPos=pg.CanvasPosition
clearPage(pg)local ord=0 local function nxt()ord+=1;return ord end local bAC=mkBtn(pg,nxt(),"Auto Collect Chests: "..(state.autoChests and "ON"or "OFF"),24,state.autoChests and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bAC.Activated:Connect(function()state.autoChests=not state.autoChests
if state.autoChests then state.lastChestCheck=0;state._chestSpawnDirty=true end
saveUserSettings();refreshMainToggles();buildChestsTab()end)local isAll=(state.chestCollectAll~=false)local bMode=mkBtn(pg,nxt(),"Collection Mode: "..(isAll and "ALL CHESTS"or "CUSTOM FILTER"),24,isAll and Color3.fromRGB(52,120,150)or Color3.fromRGB(160,110,42))bMode.Activated:Connect(function()state.chestCollectAll=not isAll
state.lastChestCheck=0;state._chestSpawnDirty=true
saveUserSettings();buildChestsTab()end)local bGrd=mkBtn(pg,nxt(),"Include Guarded Chests (Rep): "..(state.chestIncludeGuarded~=false and "ON"or "OFF"),24,state.chestIncludeGuarded~=false and Color3.fromRGB(52,140,82)or Color3.fromRGB(125,65,65))bGrd.Activated:Connect(function()state.chestIncludeGuarded=(state.chestIncludeGuarded==false)state.lastChestCheck=0;state._chestSpawnDirty=true
saveUserSettings();buildChestsTab()end)local bSkipLow=mkBtn(pg,nxt(),"Skip T1-3 @ >=1Mx (Jade Cap): "..(state.skipLowChestsAtEndgame==true and "ON"or "OFF"),24,state.skipLowChestsAtEndgame==true and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82))bSkipLow.Activated:Connect(function()state.skipLowChestsAtEndgame=not(state.skipLowChestsAtEndgame==true)state.chestCfgVer=2
state.lastChestCheck=0;state._chestSpawnDirty=true
saveUserSettings();buildChestsTab()end)local rPre=mkRow(pg,nxt(),22)local bAllOn=mkBtn(rPre,1,"All Tiers ON",22,Color3.fromRGB(58,78,112))bAllOn.Size=UDim2.new(0.34,-2,1,0)bAllOn.Activated:Connect(function()state.chestCollectAll=true
for _,def in ipairs(CHEST_TIER_DEFS)do state.chestFilter[def.key] =true end
state.lastChestCheck=0;saveUserSettings();buildChestsTab()end)local bJade=mkBtn(rPre,2,"Jade Only (T3-5)",22,Color3.fromRGB(80,105,155))bJade.Size=UDim2.new(0.36,-2,1,0)bJade.Activated:Connect(function()state.chestCollectAll=false
state.chestFilter={T1=false,T2=false,T3=true,T4=true,T5=true,Buried=false}state.lastChestCheck=0;saveUserSettings();buildChestsTab()end)local bRef=mkBtn(rPre,3,"Scan Map",22,Color3.fromRGB(62,60,74))bRef.Size=UDim2.new(0.30,-2,1,0)bRef.Activated:Connect(function()buildChestsTab()end)mkLbl(pg,nxt(),"Chest Tiers & Rarity Filter:",20,nil,Color3.fromRGB(245,214,145),true)for _,def in ipairs(CHEST_TIER_DEFS)do
 local on=isAll or(state.chestFilter and state.chestFilter[def.key]==true)local tag=isAll and "ON (All)"or(on and "ON"or "OFF")local c=def.color local fg=on and Color3.fromRGB(c[1],c[2],c[3])or Color3.fromRGB(145,145,155)local bg=on and Color3.fromRGB(40,48,52)or Color3.fromRGB(42,38,44)local bt=mkBtn(pg,nxt(),string.format("  %s  —  %s",def.label,tag),23,bg,fg,11)bt.TextXAlignment=Enum.TextXAlignment.Left
bt.Activated:Connect(function()if state.chestCollectAll~=false then
state.chestCollectAll=false
for _,d2 in ipairs(CHEST_TIER_DEFS)do
state.chestFilter[d2.key]=(d2.key~=def.key)end
else
state.chestFilter[def.key]=not(state.chestFilter[def.key]==true)end
state.lastChestCheck=0
saveUserSettings();buildChestsTab()end)end local okSc,live=pcall(scanLiveMapChests)live=(okSc and type(live)=="table")and live or{}mkLbl(pg,nxt(),string.format("Live Chests on Map (%d):",#live),20,nil,Color3.fromRGB(245,214,145),true)if #live==0 then
mkLbl(pg,nxt(),"  No active chests detected right now",22,Color3.fromRGB(32,30,38),Color3.fromRGB(170,170,180),true)else
for i =1,math.min(#live,14)do local item=live[i]local c=item.color or{200,200,200}local dimmed=(item.status=="Filtered Out"or item.status=="Skipped (Jade Cap)"or item.sealedEvent)local fg=dimmed and Color3.fromRGB(155,155,165)or Color3.fromRGB(c[1],c[2],c[3])local dStr=item.dist>=0 and(tostring(item.dist).."m")or "?m"local txt=string.format(" %s | %s (%s)",item.tierLabel,item.status,dStr)mkLbl(pg,nxt(),txt,22,Color3.fromRGB(34,33,42),fg,true)end
end
task.defer(function()if pg.Parent then pg.CanvasPosition=prevPos end
end)end local function buildUpdate1Tab(forceFetch)local pg=tabPages.Update1 local prevPos=pg.CanvasPosition
clearPage(pg)local ord=0 local function nxt()ord+=1;return ord end local snap=getUpdate1Snapshot(forceFetch==true)mkLbl(pg,nxt(),"Fast-Max Progress (Update 1):",20,nil,Color3.fromRGB(245,214,145),true)
 local gateText=string.format("Path Fist Lv.%d/16 | Law Thunder Lv.%d/3 (%d comp)",snap.fistLv or 0,snap.lawThunderLv or 0,snap.lawThunderComp or 0)mkLbl(pg,nxt(),gateText,24,Color3.fromRGB(34,33,42),Color3.fromRGB(215,245,220),true)local sumText=string.format("Awaken: %d/5 | BloodEvo: %d/9 | Relics: %d/10 | Mine Lv.%d | Forge Lv.%d",snap.awakenDone or 0,snap.evoDone or 0,snap.relicsOwned or 0,snap.miningLv or 1,snap.forgingLv or 1)
mkLbl(pg,nxt(),sumText,28,Color3.fromRGB(34,33,42),Color3.fromRGB(245,214,145),true)local bis=getBiSProgressSummary and getBiSProgressSummary(snap.forge)or nil local bisText=bis and string.format("BiS Chaos Flawless: Cbt %d/5 | Frt %d/5 | Qi %d/5 | Bdy %d/5 | Sol %d/5 (Set: %s)",bis.Combat and bis.Combat.flawless or 0,bis.Fortune and bis.Fortune.flawless or 0,bis.Qi and bis.Qi.flawless or 0,bis.Body and bis.Body.flawless or 0,
bis.Soul and bis.Soul.flawless or 0,tostring(state._activeGearSet or "None"))or "BiS Chaos Flawless: Scanning..."mkLbl(pg,nxt(),bisText,28,Color3.fromRGB(30,36,44),Color3.fromRGB(168,224,255),true)local gEnvU1=getgenv and getgenv().__TocEnv local rInfoU1=(gEnvU1 and gEnvU1.getFallenRiftClockInfo and gEnvU1.getFallenRiftClockInfo())or{open=false,opensIn=0,closesIn=0}local rStrU1=rInfoU1.open
and(rInfoU1.closesIn>0 and string.format("OPEN %dm%02ds",math.floor(rInfoU1.closesIn/60),rInfoU1.closesIn%60)or "OPEN")or(rInfoU1.opensIn>0 and string.format("in %dm%02ds",math.floor(rInfoU1.opensIn/60),rInfoU1.opensIn%60)or "Closed")local egText=string.format("Soul Stage %d/6 | Jade: %d | Petals: %d | Rift: %s | Ghost: %s",snap.soulStage or 1,snap.jade or 0,snap.winterPetals or 0,rStrU1,
workspace:GetAttribute("GhostMarketOpen")==true and "OPEN"or "Closed")mkLbl(pg,nxt(),egText,24,Color3.fromRGB(34,33,42),Color3.fromRGB(228,200,255),true)local fMats=snap.forge and snap.forge.materials or{}local matText=string.format("Mats: Silk %d/50 | Wood %d/30 | Hide %d/60 | Coal %d/150 | Chaos %d (Ore %d)",tonumber(fMats.SpiritSilk)or 0,tonumber(fMats.SpiritWood)or 0,tonumber(fMats.BeastHide)or 0,tonumber(fMats.SpiritCoal)or 0,
tonumber(fMats.ChaosIronIngot)or 0,tonumber(fMats.PrimordialChaosOre)or 0)mkLbl(pg,nxt(),matText,26,Color3.fromRGB(32,38,36),Color3.fromRGB(190,245,200),true)if state._wearUrgent then
mkLbl(pg,nxt(),"Weapon Wear Alert: "..tostring(state._wearUrgent).." (Needs Mend)",22,Color3.fromRGB(120,48,48),Color3.new(1,1,1),true)end local function addU1Toggle(lbl,key,cb)local on=state[key]==true local b=mkBtn(pg,nxt(),lbl..": "..(on and "ON"or "OFF"),24,on and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82),nil,11)b.Activated:Connect(function()state[key]=not(state[key]==true)if cb then cb()end
saveUserSettings()buildUpdate1Tab(false)end)end
addU1Toggle("Auto Path/Law + Breakthrough","autoPathLaw")addU1Toggle("Turbo Grind Fist Lv20 & Law Lv9","autoPathTurbo")addU1Toggle("Auto Mine Cave Ore (Perfect)","autoMining",function()state.lastMiningCheck=0 end)addU1Toggle("Buy Jade Dragon Pick (150 Jade)","autoBuyJadePick")addU1Toggle("Auto Smelt, Forge & Equip Gear","autoForge",function()state.lastForgeCheck=0 end)addU1Toggle("Auto Forge Minigame (3D Perfect)","autoForgeMinigame")
addU1Toggle("Auto Mend Worn Weapon","autoMendWeapon")addU1Toggle("Auto Use Boss Summon Tickets","autoBossTickets",function()state.lastTicketCheck=0 end)addU1Toggle("Auto Soul Projection (Near Body)","autoSoulProj")mkLbl(pg,nxt(),"BiS 5-Set Forge & Dynamic Gear Swap:",20,nil,Color3.fromRGB(168,224,255),true)addU1Toggle("Auto BiS 5-Set Chaos Forge (+10)","autoBiSForge",function()state.lastForgeCheck=0 end)
addU1Toggle("Use Jade for +7..+10 Refine","autoJadeRefine",function()state.lastForgeCheck=0 end)local rBiSSets=mkRow(pg,nxt(),22)for idxBS,bsName in ipairs({"Fortune","Combat","Soul","Qi","Body"})do
state.bisSetEnabled=type(state.bisSetEnabled)=="table"and state.bisSetEnabled or{}local onSet=state.bisSetEnabled[bsName]~=false local bsb=mkBtn(rBiSSets,idxBS,(onSet and "✓"or "✕")..bsName,22,onSet and Color3.fromRGB(48,128,86)or Color3.fromRGB(72,54,58),nil,9)bsb.Size=UDim2.new(0.2,-3,1,0)bsb.Activated:Connect(function()state.bisSetEnabled[bsName]=not onSet
state.lastForgeCheck=0
saveUserSettings();buildUpdate1Tab(false)end)end
addU1Toggle("Auto Gather Forge Mats (Heavy Stockpile)","autoGatherForgeMats",function()state.lastForgeMatGatherCheck=0 end)addU1Toggle("Auto Swap Gear Sets (5 Builds)","autoSwapGearSet")addU1Toggle("Auto Salvage Non-Flawless (Safe)","autoSalvageTrash")local rWep=mkRow(pg,nxt(),22)for idxW,wKind in ipairs({"Sword","Dagger","Spear","Greatsword"})do local sel=(state.combatWeaponKind or "Sword")==wKind
 local wb=mkBtn(rWep,idxW,(sel and "▶ "or "")..wKind,22,sel and Color3.fromRGB(168,112,48)or Color3.fromRGB(52,52,64),nil,9)wb.Size=UDim2.new(0.25,-3,1,0)wb.Activated:Connect(function()state.combatWeaponKind=wKind
saveUserSettings();buildUpdate1Tab(false)end)end local rSwap=mkRow(pg,nxt(),22)for idxS,sName in ipairs({"Fortune","Combat","Soul","Qi","Body"})do local sel=state._activeGearSet==sName local sb=mkBtn(rSwap,idxS,sName,22,sel and Color3.fromRGB(52,138,120)or Color3.fromRGB(48,52,66),nil,9)sb.Size=UDim2.new(0.2,-3,1,0)sb.Activated:Connect(function()task.spawn(function()if equipBestGearSet then equipBestGearSet(sName,true)end
buildUpdate1Tab(true)end)end)end
mkLbl(pg,nxt(),"Smart Shops & Endgame Events:",20,nil,Color3.fromRGB(228,200,255),true)addU1Toggle("Auto Buy Supplies (All SpiritStones, No Jade)","autoBuySupplies",function()state.lastMerchantCheck=0;state.lastMerchantSuppliesAt=0;state.merchantSuppliesResetAt=0 end)addU1Toggle("Merchant Forge Mats (Capped Fallback)","autoBuyMerchantForgeMats",function()state.lastMerchantCheck=0 end)
addU1Toggle("Auto Ghost Market (No Jade)","autoGhostMarket",function()state.lastGhostMarketCheck=0 end)do local gmMode=state.ghostMarketBuyMode or((state.ghostMarketAllowDemonic==false)and "Safe"or "Essentials")local gmLbl=(gmMode=="All")and "Ghost Market: Buy ALL SpiritStones (No Jade/Trap)"or((gmMode=="Essentials")and "Ghost Market: Essentials + Demonic (No Jade)"or "Ghost Market: Safe Essentials Only (Rep 0)")
 local gmCol=(gmMode=="All")and Color3.fromRGB(56,134,92)or((gmMode=="Essentials")and Color3.fromRGB(142,74,52)or Color3.fromRGB(54,96,126))local bGm=mkBtn(pg,nxt(),gmLbl,22,gmCol,nil,10)bGm.Activated:Connect(function()local nextM=(gmMode=="Essentials")and "All"or((gmMode=="All")and "Safe"or "Essentials")state.ghostMarketBuyMode=nextM
state.ghostMarketAllowDemonic=(nextM~="Safe")state.lastGhostMarketCheck=0
saveUserSettings();buildUpdate1Tab(false)end)end
addU1Toggle("Auto Winter Fortune 2026","autoWinterFortune",function()state.lastWinterCheck=0 end)addU1Toggle("Auto Sect Shop (Pillars/Pills)","autoSectShop",function()state.lastSectShopCheck=0 end)addU1Toggle("Auto Fallen Rift (Tier 6 Ore + Boss)","autoFallenRift",function()state.lastFallenRiftCheck=0 end)do local stayOn=state.fallenRiftStayAfterBoss~=false
 local bRiftStayU1=mkBtn(pg,nxt(),stayOn and "Fallen Rift After Boss: Stay & Farm (Ore/Mobs)"or "Fallen Rift After Boss: Leave & Farm Outside",22,stayOn and Color3.fromRGB(48,126,108)or Color3.fromRGB(148,102,46),nil,10)bRiftStayU1.Activated:Connect(function()state.fallenRiftStayAfterBoss=not stayOn
if state.fallenRiftStayAfterBoss then state._fallenRiftClearedOpensAt=nil end
state.lastFallenRiftCheck=0
saveUserSettings();buildUpdate1Tab(false)end)end
addU1Toggle("Auto Soul Cultivation (Stage 1->6)","autoSoulCultivation",function()state.lastSoulCultCheck=0 end)do local soOn=state.soulOnlyFocusMode==true local bSoulOnly=mkBtn(pg,nxt(),soOn and "Soul-Only Focus Mode: ON (Pure Soul Farm)"or "Soul-Only Focus Mode: OFF (Normal All-In-One)",22,soOn and Color3.fromRGB(130,68,172)or Color3.fromRGB(58,56,70),nil,10)bSoulOnly.Activated:Connect(function()state.soulOnlyFocusMode=not soOn
if state.soulOnlyFocusMode then state.autoSoulCultivation=true end
state.lastSoulCultCheck=0
saveUserSettings();buildUpdate1Tab(false)end)end
addU1Toggle("Soul Noclip + Short Snap (<=60m)","soulNoclipSnap")addU1Toggle("Auto VoidTear Portal Travel (24 Spots)","autoVoidTear")addU1Toggle("Auto Equip Best Relics (Qi/Phys/Luck)","autoRelics",function()state._lastRelicSwapAt=0 end)addU1Toggle("Auto Evolve Bloodlines (4/9 -> 9/9)","autoEvolveBloodlines")local rPre=mkRow(pg,nxt(),24)for idxP,pName in ipairs({"Balanced","Cultivation","Combat"})do
 local sel=(state.forgeRunePreset or "Balanced")==pName local pb=mkBtn(rPre,idxP,(sel and "▶ "or "")..pName,24,sel and Color3.fromRGB(52,120,150)or Color3.fromRGB(52,52,64),nil,10)pb.Size=UDim2.new(0.333,-3,1,0)pb.Activated:Connect(function()state.forgeRunePreset=pName
saveUserSettings();buildUpdate1Tab(false)end)end local function runManualU1(fn)if state._manualU1Task then return end
task.spawn(function()state._manualU1Task=true local prevAQ=state.autoQuest
state.autoQuest=true
pcall(fn)state.autoQuest=prevAQ
state._manualU1Task=nil
pcall(buildUpdate1Tab,true)end)end local rAct=mkRow(pg,nxt(),24)local bMine=mkBtn(rAct,1,"Mine Cave Now",24,Color3.fromRGB(64,110,86),nil,10)bMine.Size=UDim2.new(0.333,-3,1,0)bMine.Activated:Connect(function()runManualU1(function()runAutoMining(3,1,true)end)end)local bFrg=mkBtn(rAct,2,"Smelt & Forge",24,Color3.fromRGB(160,110,42),nil,10)bFrg.Size=UDim2.new(0.333,-3,1,0)
bFrg.Activated:Connect(function()runManualU1(function()runForgeUpgradeCycle(true)end)end)local bMend=mkBtn(rAct,3,"Mend Gear",24,Color3.fromRGB(58,78,112),nil,10)bMend.Size=UDim2.new(0.333,-3,1,0)bMend.Activated:Connect(function()runManualU1(function()state._wearUrgent="Manual";checkAndMendGear()end)end)local rAct2=mkRow(pg,nxt(),24)local bBis=mkBtn(rAct2,1,"Build BiS Now",24,Color3.fromRGB(142,92,168),nil,10)bBis.Size=UDim2.new(0.333,-3,1,0)
bBis.Activated:Connect(function()runManualU1(function()local prevB=state.autoBiSForge
state.autoBiSForge=true
runForgeUpgradeCycle(true)state.autoBiSForge=prevB
end)end)local bShop=mkBtn(rAct2,2,"Smart Shops",24,Color3.fromRGB(54,122,134),nil,10)bShop.Size=UDim2.new(0.333,-3,1,0)bShop.Activated:Connect(function()runManualU1(function()pcall(checkMerchantForManuals,true)pcall(autoClaimSectFree)pcall(runGhostMarketBuyer,true)pcall(runWinterFortuneCycle,true)end)end)local bSoul=mkBtn(rAct2,3,"Soul Cult",24,Color3.fromRGB(92,74,152),nil,10)bSoul.Size=UDim2.new(0.333,-3,1,0)
bSoul.Activated:Connect(function()runManualU1(function()runSoulCultivationCycle(true)end)end)local rAct3=mkRow(pg,nxt(),24)local bGather=mkBtn(rAct3,1,"Gather Forge Mats Now (Silk/Wood/Hide/Smelt)",24,Color3.fromRGB(48,126,94),nil,10)bGather.Size=UDim2.new(1,0,1,0)bGather.Activated:Connect(function()runManualU1(function()runForgeMatGatherCycle(true)end)end)local dSt=state._diag local dc=(dSt and dSt.counts)or{}
 local szKB=math.floor((((dSt and dSt.fileBytes)or 0)/1024)*10)/10 local szStr=szKB>=1024 and string.format("%.2fMB",szKB/1024)or string.format("%.1fKB",szKB)mkLbl(pg,nxt(),"Movement & Diagnostics Log (JSONL 100MB Auto-Rotate):",20,nil,Color3.fromRGB(245,214,145),true)local diagSummaryTxt=string.format("Stuck: %d | Stall: %d | Fail: %d | Err: %d | File: %s\nLast: %s",dc.STUCK_POCKET or 0,dc.IDLE_STALL or 0,dc.TRAVEL_FAIL or 0,
(dc.LUA_ERR or 0)+(dc.REMOTE_ERR or 0)+(dc.REMOTE_TIMEOUT or 0),szStr,tostring((dSt and dSt.lastEventText)or "Ready"):sub(1,60))mkLbl(pg,nxt(),diagSummaryTxt,32,Color3.fromRGB(30,32,42),Color3.fromRGB(195,225,255),true)local rDiag=mkRow(pg,nxt(),24)local logOn=state.autoDiagLog~=false local bLogTog=mkBtn(rDiag,1,"Log: "..(logOn and "ON"or "OFF"),24,logOn and Color3.fromRGB(52,140,82)or Color3.fromRGB(70,70,82),nil,10)
bLogTog.Size=UDim2.new(0.30,-2,1,0)bLogTog.Activated:Connect(function()state.autoDiagLog=not(state.autoDiagLog~=false)saveUserSettings();buildUpdate1Tab(false)end)local bLogCopy=mkBtn(rDiag,2,"Copy Summary",24,Color3.fromRGB(58,96,142),nil,10)bLogCopy.Size=UDim2.new(0.42,-2,1,0)bLogCopy.Activated:Connect(function()local gD=getgenv and getgenv().__TocEnv local txt=(gD and gD.diagBuildSummary and gD.diagBuildSummary())or "No log data yet"
if setclipboard then
pcall(setclipboard,txt)bLogCopy.Text="Copied!"task.delay(1.2,function()if bLogCopy and bLogCopy.Parent then bLogCopy.Text="Copy Summary"end end)end
end)local bLogClr=mkBtn(rDiag,3,"Clear Log",24,Color3.fromRGB(125,58,62),nil,10)bLogClr.Size=UDim2.new(0.28,-2,1,0)bLogClr.Activated:Connect(function()local gD=getgenv and getgenv().__TocEnv
if gD and gD.diagClear then pcall(gD.diagClear)end
buildUpdate1Tab(false)end)task.defer(function()if pg.Parent then pg.CanvasPosition=prevPos end
end)end local function selectTab(name)activeTab=name
for _,tn in ipairs(tabNames)do
tabPages[tn].Visible=(tn==name)tabButtons[tn].BackgroundColor3=(tn==name)and Color3.fromRGB(212,168,86)or Color3.fromRGB(45,43,54)tabButtons[tn].TextColor3=(tn==name)and Color3.fromRGB(24,22,28)or Color3.fromRGB(230,230,235)end
if name=="Pills"then
task.spawn(buildPillsTab,false)elseif name=="Train"then
task.spawn(buildTrainTab)elseif name=="Bosses"then
task.spawn(buildBossesTab)elseif name=="Chests"then
task.spawn(buildChestsTab)elseif name=="Update1"then
task.spawn(buildUpdate1Tab,true)end
end
for _,tn in ipairs(tabNames)do
tabButtons[tn].Activated:Connect(function()selectTab(tn)end)end
selectTab("Main")local minimized=false
minBtn.Activated:Connect(function()minimized=not minimized
infoLbl.Visible=not minimized
tabBar.Visible=not minimized
bodyWrap.Visible=not minimized
frame.Size=UDim2.fromOffset(fullW,minimized and miniH or fullH)minBtn.Text=minimized and "+"or "-"end)closeBtn.Activated:Connect(function()if getgenv().__TocAutoQuestStop then getgenv().__TocAutoQuestStop()end
end)task.spawn(function()local lastTabRef=0
while state.running and sg.Parent do
infoLbl.Text=string.format("Quest: %s\nTask: %s\nStatus: %s",state.questText,state.objText,state.statusText)local now=os.clock()if not minimized and now-lastTabRef>=2.2 then
lastTabRef=now
if activeTab=="Chests"then
pcall(buildChestsTab)elseif activeTab=="Bosses"then
pcall(buildBossesTab)elseif activeTab=="Pills"then
pcall(buildPillsTab,false)elseif activeTab=="Update1"then
pcall(buildUpdate1Tab,false)end
end
task.wait(0.25)end
end)return sg
end
loadUserSettings()
local gui=createGui()getgenv().__TocAutoQuestStop=function()state.running=false
state.autoQuest=false
state.loopGen=(state.loopGen or 0)+1
if state._travelCleanup then pcall(state._travelCleanup)end
if state._stationStateConn then
pcall(function()state._stationStateConn:Disconnect()end)state._stationStateConn=nil
end
if getgenv().__TocActiveTravelCleanups then
for fn in pairs(getgenv().__TocActiveTravelCleanups)do
pcall(fn)end
end
if state._watchdogThread and state._watchdogThread~=coroutine.running()then
pcall(task.cancel,state._watchdogThread)end
state._watchdogThread=nil
if state._mainThread and state._mainThread~=coroutine.running()then
pcall(task.cancel,state._mainThread)end
state._mainThread=nil
state.isToolTraining=false
state.toolTrainingStat=nil
state.respawnTeleporting=false
state.comboShrineTargetId=nil
state.evadingDanger=false
if state.hurtConn then
pcall(function()state.hurtConn:Disconnect()end)state.hurtConn=nil
end
for _,c in ipairs(state.conns)do
pcall(function()c:Disconnect()end)end
pcall(function()RunService:UnbindFromRenderStep("TocFlightSteer")end)pcall(function()RunService:UnbindFromRenderStep("TocTrialFlightSteer")end)pcall(function()RunService:UnbindFromRenderStep("TocCombatFlightSteer")end)pcall(clearFlightAttrs)pcall(function()ensureFlight(false)end)pcall(leaveStation)if gui and gui.Parent then gui:Destroy()end
end
do local gEnv=getgenv and getgenv().__TocEnv
if gEnv then
gEnv.fightMobs=fightMobs
gEnv.huntOpBossDrops=huntOpBossDrops
end
end
for _,attrName in ipairs({"CurrentTrainingStation","TrainingStationState","IsBreakingThrough","InBreakthroughTrial"})do
table.insert(state.conns,lp:GetAttributeChangedSignal(attrName):Connect(function()pcall(syncAutoPausePills)end))end
E.runBossReplays,E.runSoulBreakthroughStep=runBossReplays,runSoulBreakthroughStep
