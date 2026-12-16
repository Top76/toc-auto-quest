local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local CoreGui,HttpService,ReplicatedStorage=game:GetService("CoreGui"),game:GetService("HttpService"),game:GetService("ReplicatedStorage")
local BOSS_DROP_DEFS,CHEST_TIER_DEFS,PILL_DEFS,R,SECT_HALL_LAND,adjustTargetAvoidSectGates,autoClaimSectFree,buildNavExcludes,checkAndMendGear,checkMerchantForManuals=E.BOSS_DROP_DEFS,E.CHEST_TIER_DEFS,E.PILL_DEFS,E.R,E.SECT_HALL_LAND,E.adjustTargetAvoidSectGates,E.autoClaimSectFree,E.buildNavExcludes,E.checkAndMendGear,E.checkMerchantForManuals
local diagLog,ensureBossFilterDefaults,ensureCaveState,ensureFlight,ensurePillBuff,ensureYellowSpringsState,equipBestGearSet,findMySoulBodyPos,fmtMult,getBiSProgressSummary=E.diagLog,E.ensureBossFilterDefaults,E.ensureCaveState,E.ensureFlight,E.ensurePillBuff,E.ensureYellowSpringsState,E.equipBestGearSet,E.findMySoulBodyPos,E.fmtMult,E.getBiSProgressSummary
local getChar,getMobPos,getReplayCount,getUnlockedStations,getUpdate1Snapshot,isActivelyTraining,isBossReplayReady,isBossSelected,isFlyingNow,isInCaveNow=E.getChar,E.getMobPos,E.getReplayCount,E.getUnlockedStations,E.getUpdate1Snapshot,E.isActivelyTraining,E.isBossReplayReady,E.isBossSelected,E.isFlyingNow,E.isInCaveNow
local isInTrialOrBreakthrough,isYellowSpringsPos,leaveStation,loadUserSettings,lp,rayFloor,runAutoMining,runForgeMatGatherCycle,runForgeUpgradeCycle,runGhostMarketBuyer=E.isInTrialOrBreakthrough,E.isYellowSpringsPos,E.leaveStation,E.loadUserSettings,E.lp,E.rayFloor,E.runAutoMining,E.runForgeMatGatherCycle,E.runForgeUpgradeCycle,E.runGhostMarketBuyer
local runSoulCultivationCycle,runWinterFortuneCycle,safeInvoke,saveUserSettings,scanLiveMapChests,setCombatAirAim,sphereCollidable,state,stepCombatAirSteer,syncAutoPausePills=E.runSoulCultivationCycle,E.runWinterFortuneCycle,E.safeInvoke,E.saveUserSettings,E.scanLiveMapChests,E.setCombatAirAim,E.sphereCollidable,E.state,E.stepCombatAirSteer,E.syncAutoPausePills
local syncReplayDay,toVec3,touchLoopBeat,travelTo,triggerPrompt,trySoulShortSnap=E.syncReplayDay,E.toVec3,E.touchLoopBeat,E.travelTo,E.triggerPrompt,E.trySoulShortSnap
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
task.spawn(function()local gRB=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.runBossReplays;if gRB then pcall(gRB,true)end
state._manualU1Task=nil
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
addU1Toggle("Soul Noclip + Short Snap (<=60m)","soulNoclipSnap")addU1Toggle("All-In-One Soul Dual-Task (Train + Farm)","soulDualTask")addU1Toggle("Dual-Task Farm Lowest Path","soulDualTaskPath")addU1Toggle("Auto VoidTear Portal Travel (24 Spots)","autoVoidTear")addU1Toggle("Auto Equip Best Relics (Qi/Phys/Luck)","autoRelics",function()state._lastRelicSwapAt=0 end)addU1Toggle("Auto Evolve Bloodlines (4/9 -> 9/9)","autoEvolveBloodlines")
 local rPre=mkRow(pg,nxt(),24)for idxP,pName in ipairs({"Balanced","Cultivation","Combat"})do local sel=(state.forgeRunePreset or "Balanced")==pName local pb=mkBtn(rPre,idxP,(sel and "▶ "or "")..pName,24,sel and Color3.fromRGB(52,120,150)or Color3.fromRGB(52,52,64),nil,10)pb.Size=UDim2.new(0.333,-3,1,0)pb.Activated:Connect(function()state.forgeRunePreset=pName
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
local function returnSoulToBodyImpl(bodyPos)setCombatAirAim(nil)if lp:GetAttribute("SoulTrial")~=nil then return false end
if lp:GetAttribute("SoulProjected")~=true then return true end local retStart=os.clock()
 local bPos=findMySoulBodyPos()or bodyPos
if bPos then local _,hum,hrp=getChar()if hum and hrp then
if isYellowSpringsPos(bPos)~=isYellowSpringsPos(hrp.Position)and ensureYellowSpringsState then
pcall(ensureYellowSpringsState,isYellowSpringsPos(bPos))_,hum,hrp=getChar()end
end
if hum and hrp then local gEx=buildNavExcludes()local initD3=(bPos-hrp.Position).Magnitude local retTimeout=math.max(16,math.min(45,math.floor(initD3/30)+12))if initD3<6.0 then
hum.WalkSpeed=math.max(hum.WalkSpeed,40)hum:MoveTo(bPos+Vector3.new(9,0,0))task.wait(0.45)end local t0=os.clock()local lastP,stillAt,lastRetStuckAt,nearBodySince=hrp.Position,t0,0,nil
while state.running and lp:GetAttribute("SoulProjected")==true and os.clock()-t0<retTimeout do
touchLoopBeat()_,hum,hrp=getChar()if not hum or not hrp then break end
bPos=findMySoulBodyPos()or bPos local dv=bPos-hrp.Position local d3=dv.Magnitude
if d3>10 and d3<=60 then local approachP=bPos-dv.Unit*5.5
if trySoulShortSnap(approachP,bPos,true,60)then
task.wait(0.12)continue
end
end
if d3<=6.5 then
nearBodySince=nearBodySince or os.clock()if os.clock()-nearBodySince>=2.2 then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end local outR=Vector3.new(hrp.Position.X-bPos.X,0,hrp.Position.Z-bPos.Z)outR=outR.Magnitude>0.2 and outR.Unit or Vector3.new(1,0,0)hum.WalkSpeed=math.max(hum.WalkSpeed,42)hum:MoveTo(Vector3.new(bPos.X+outR.X*9.5,bPos.Y,bPos.Z+outR.Z*9.5))task.wait(0.55)nearBodySince=os.clock()continue
end
else
nearBodySince=nil
end local vGap=math.abs(dv.Y)if(hrp.Position-lastP).Magnitude>=2.2 then
lastP=hrp.Position
stillAt=os.clock()end local stuckSecRet=(d3>6)and(os.clock()-stillAt)or 0 local stuck=stuckSecRet>=0.7 local ncRet=(state.soulNoclipSnap==true)local blocked=d3>5 and sphereCollidable(hrp.Position+Vector3.new(0,2,0),dv.Unit*math.min(d3,36),1.35,gEx)if ncRet and isFlyingNow()and(blocked or stuck)then
state._soulSmartPhaseUntil=os.clock()+1.1
end
if stuckSecRet>=2.4 and ncRet then local hopDir=dv.Magnitude>0.5 and Vector3.new(dv.X,0,dv.Z)or Vector3.new(1,0,0)hopDir=hopDir.Magnitude>0.2 and hopDir.Unit or Vector3.new(1,0,0)local hopDist=math.min(26,math.max(12,d3-6))local hopXY=hrp.Position+hopDir*hopDist local flH=rayFloor(Vector3.new(hopXY.X,math.max(hrp.Position.Y,bPos.Y)+28,hopXY.Z),-60,gEx)local hopY=flH and(flH.Position.Y+4.0)or(math.max(hrp.Position.Y,bPos.Y)+12)
if isYellowSpringsPos(hopXY)and hopY<526 then hopY=530 end local hopPos=Vector3.new(hopXY.X,hopY,hopXY.Z)state._soulSnapPhaseUntil=os.clock()+0.35
hrp.AssemblyLinearVelocity=Vector3.zero local rotH=hrp.CFrame-hrp.CFrame.Position
hrp.CFrame=CFrame.new(hopPos)*rotH
lastP=hopPos
stillAt=os.clock()local gDRH=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gDRH then pcall(gDRH,"SOUL","SOUL_RESCUE",{mode="return_hop",fromY=math.floor(hrp.Position.Y),toY=math.floor(hopY)})end
task.wait(0.1)continue
end
if stuck and os.clock()-lastRetStuckAt>=2.5 then
lastRetStuckAt=os.clock()local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SOUL","SOUL_STUCK",{phase="return",dist=math.floor(d3),target=bPos,status="Soul Return stuck",})end
end
if d3<=10.5 and not blocked and vGap<=4.5 then
setCombatAirAim(nil)if isFlyingNow()then ensureFlight(false)end
hum.WalkSpeed=math.max(hum.WalkSpeed,40)hum:MoveTo(bPos)task.wait(0.1)elseif state.autoFlight and(d3>12 or vGap>4.0 or blocked or stuck or isFlyingNow())then
if not isFlyingNow()then ensureFlight(true)end
if isFlyingNow()then
if os.clock()<(state._flightLoopBreakUntil or 0)then local climbP=hrp.Position+Vector3.new(0,22,0)setCombatAirAim(Vector3.new(0,1,0))stepCombatAirSteer(hrp,hum,climbP,4,nil,999)else local steerPt=bPos+Vector3.new(0,2.2,0)if not ncRet then
if(bPos-SECT_HALL_LAND).Magnitude<35 and hrp.Position.Z<-130 and hrp.Position.Y<185 then
steerPt=Vector3.new(hrp.Position.X+dv.Unit.X*10,192,hrp.Position.Z+dv.Unit.Z*10)elseif bPos.Y-hrp.Position.Y>6 then
steerPt=Vector3.new(hrp.Position.X-dv.Unit.X*4,bPos.Y+12,hrp.Position.Z-dv.Unit.Z*4)elseif blocked or stuck then local climbY=math.max(hrp.Position.Y,bPos.Y)+(stuck and 22 or 12)steerPt=Vector3.new(hrp.Position.X+dv.Unit.X*8,climbY,hrp.Position.Z+dv.Unit.Z*8)end
end
steerPt=adjustTargetAvoidSectGates(hrp.Position,steerPt,true)local toS=steerPt-hrp.Position
setCombatAirAim(toS.Magnitude>0.3 and toS.Unit or nil)stepCombatAirSteer(hrp,hum,steerPt,4,ncRet and nil or gEx,95)end
else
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
if getgenv and getgenv().__TocEnv then
getgenv().__TocEnv.returnSoulToBody=returnSoulToBodyImpl
end
local function runBeastAwakeningTrial()state.statusText="Soul Breakthrough: Taming Bloodline Beast (Stage 5->6)..."state._lastBeastStats={touches=0,hits=0}local bEnd=os.clock()+126 local navExB=buildNavExcludes()local dodgeSide=1 local lastWindAt=0 local tExitBody=os.clock()
while state.running and(tostring(lp:GetAttribute("SoulTrial")or "")=="BeastAwakening"or(state._activeSoulTrial and state._activeSoulTrial.id=="BeastAwakening"))and os.clock()-tExitBody<1.35 do
touchLoopBeat()local _,hm0,hrp0=getChar()local bp0=findMySoulBodyPos()if hm0 and hrp0 and bp0 then local away=Vector3.new(hrp0.Position.X-bp0.X,0,hrp0.Position.Z-bp0.Z)if away.Magnitude<28 then local dirA=away.Magnitude>0.2 and away.Unit or Vector3.new(1,0,0)hm0.WalkSpeed=math.max(hm0.WalkSpeed,48)hm0:MoveTo(Vector3.new(bp0.X+dirA.X*36,bp0.Y,bp0.Z+dirA.Z*36))else
break
end
end
task.wait(0.05)end
while state.running and(tostring(lp:GetAttribute("SoulTrial")or "")=="BeastAwakening"or(state._activeSoulTrial and state._activeSoulTrial.id=="BeastAwakening"))and os.clock()<bEnd do
touchLoopBeat()local _,hum,hrp=getChar()if not hum or not hrp then task.wait(0.1)continue end local b=state._activeSoulBeast
if b then
state._lastBeastStats={touches=tonumber(b.touches)or 0,hits=tonumber(b.hits)or 0}end local bPos=(b and typeof(b.pos)=="Vector3")and b.pos or nil
if not bPos then local locF=workspace:FindFirstChild("SoulTrialsLocal")local bs=locF and locF:FindFirstChild("BeastSpirit")if bs and bs:IsA("BasePart")then bPos=bs.Position end
end local bodyP=findMySoulBodyPos()if bodyP and(hrp.Position-bodyP).Magnitude<20 then local away=Vector3.new(hrp.Position.X-bodyP.X,0,hrp.Position.Z-bodyP.Z)local dirA=away.Magnitude>0.2 and away.Unit or Vector3.new(1,0,0)hum.WalkSpeed=math.max(hum.WalkSpeed,48)hum:MoveTo(Vector3.new(bodyP.X+dirA.X*34,hrp.Position.Y,bodyP.Z+dirA.Z*34))task.wait(0.05)continue
end
if bPos then local nowB=os.clock()local dodging=(b and nowB<(b.chargeUntil or 0))local toB=bPos-hrp.Position local distB=toB.Magnitude local flatB=Vector3.new(toB.X,0,toB.Z)local dirB=flatB.Magnitude>0.2 and flatB.Unit or Vector3.new(1,0,0)local goalP=bPos
if dodging then
if nowB-lastWindAt>1.2 then dodgeSide=-dodgeSide;lastWindAt=nowB end local perp=Vector3.new(-dirB.Z*dodgeSide,0,dirB.X*dodgeSide)goalP=hrp.Position+perp*26+Vector3.new(0,distB<24 and 18 or 2,0)state.statusText=string.format("Beast Awakening: Dodging Charge (%d/5 touched)...",b and b.touches or 0)else
state.statusText=string.format("Beast Awakening: Chasing Spirit (%d/5 touched)...",b and b.touches or 0)end
if bodyP then
if(goalP-bodyP).Magnitude<22 then local outB=Vector3.new(goalP.X-bodyP.X,0,goalP.Z-bodyP.Z)outB=outB.Magnitude>0.2 and outB.Unit or Vector3.new(1,0,0)goalP=Vector3.new(bodyP.X+outB.X*26,goalP.Y,bodyP.Z+outB.Z*26)else local seg=Vector3.new(goalP.X-hrp.Position.X,0,goalP.Z-hrp.Position.Z)local segLen=seg.Magnitude
if segLen>2 then local uSeg=seg/segLen local rel=Vector3.new(bodyP.X-hrp.Position.X,0,bodyP.Z-hrp.Position.Z)local proj=math.clamp(rel:Dot(uSeg),0,segLen)local closest=Vector3.new(hrp.Position.X,0,hrp.Position.Z)+uSeg*proj local bodyFlat=Vector3.new(bodyP.X,0,bodyP.Z)if(closest-bodyFlat).Magnitude<14 then local side=Vector3.new(-uSeg.Z,0,uSeg.X)if side:Dot(closest-bodyFlat)<0 then side=-side end
goalP=Vector3.new(bodyP.X+side.X*22,goalP.Y,bodyP.Z+side.Z*22)end
end
end
end
if not dodging and(not bodyP or((hrp.Position-bodyP).Magnitude>=20 and(goalP-bodyP).Magnitude>=22))and trySoulShortSnap(goalP,bodyP,false,60)then
task.wait(0.08)continue
end local dv=goalP-hrp.Position local needFlyB=state.autoFlight and(dodging and distB<24 or dv.Magnitude>34 or math.abs(dv.Y)>8 or sphereCollidable(hrp.Position+Vector3.new(0,2,0),dv.Unit*math.min(dv.Magnitude,24),1.2,navExB)~=nil)if needFlyB then
if not isFlyingNow()then pcall(ensureFlight,true)end
if isFlyingNow()then
setCombatAirAim(dv.Magnitude>0.3 and dv.Unit or nil)stepCombatAirSteer(hrp,hum,goalP,3.5,navExB,46)else
hum.WalkSpeed=math.max(hum.WalkSpeed,48)hum:MoveTo(goalP)end
else
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
hum.WalkSpeed=math.max(hum.WalkSpeed,48)hum:MoveTo(goalP)end
end
task.wait(0.05)end
setCombatAirAim(nil)if isFlyingNow()then pcall(ensureFlight,false)end
end
E.createGui,E.runBeastAwakeningTrial,E.runSingleBossReplay=createGui,runBeastAwakeningTrial,runSingleBossReplay
