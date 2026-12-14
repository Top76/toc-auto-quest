local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local CoreGui,HttpService,ReplicatedStorage,RunService=game:GetService("CoreGui"),game:GetService("HttpService"),game:GetService("ReplicatedStorage"),game:GetService("RunService")
local BOSS_DROP_DEFS,CHEST_TIER_DEFS,PILL_DEFS,R,autoClaimSectFree,autoCombineMapFragments,autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,autoOptimizeRoots=E.BOSS_DROP_DEFS,E.CHEST_TIER_DEFS,E.PILL_DEFS,E.R,E.autoClaimSectFree,E.autoCombineMapFragments,E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.autoOptimizeRoots
local autoRefineMaxedManuals,autoSaveNearestShrine,autoUpgradeMeridians,autoUpgradePathsAndLaws,canEntryBreakthrough,checkAndMendGear,checkMerchantForManuals,claimAllRewards,clearFlightAttrs,collectMapChests=E.autoRefineMaxedManuals,E.autoSaveNearestShrine,E.autoUpgradeMeridians,E.autoUpgradePathsAndLaws,E.canEntryBreakthrough,E.checkAndMendGear,E.checkMerchantForManuals,E.claimAllRewards,E.clearFlightAttrs,E.collectMapChests
local ensureBossFilterDefaults,ensureCaveState,ensureFlight,ensurePillBuff,ensureSmithyState,ensureYellowSpringsState,equipBestGearSet,farmStonesForManual,fightMobs,getBiSProgressSummary=E.ensureBossFilterDefaults,E.ensureCaveState,E.ensureFlight,E.ensurePillBuff,E.ensureSmithyState,E.ensureYellowSpringsState,E.equipBestGearSet,E.farmStonesForManual,E.fightMobs,E.getBiSProgressSummary
local getBreakthroughInfoCached,getChar,getMobPos,getQuestById,getQuestStateCached,getReplayCount,getUnlockedStations,getUpdate1Snapshot,grindPathAndLaw,hasReadyMapChest=E.getBreakthroughInfoCached,E.getChar,E.getMobPos,E.getQuestById,E.getQuestStateCached,E.getReplayCount,E.getUnlockedStations,E.getUpdate1Snapshot,E.grindPathAndLaw,E.hasReadyMapChest
local hasReadyOpBossHunt,huntOpBossDrops,isActivelyTraining,isBossReplayReady,isBossSelected,isFallenRiftOpenNow,isFlyingNow,isInCaveNow,isInSmithyNow,isInTrialOrBreakthrough=E.hasReadyOpBossHunt,E.huntOpBossDrops,E.isActivelyTraining,E.isBossReplayReady,E.isBossSelected,E.isFallenRiftOpenNow,E.isFlyingNow,E.isInCaveNow,E.isInSmithyNow,E.isInTrialOrBreakthrough
local isSoulNightWorkReady,isYellowSpringsPos,leaveStation,loadUserSettings,lp,maybeMeasureStele,needsHeavensBlessing,pickFastestStatToFarm,processQuest,recoverForBoss=E.isSoulNightWorkReady,E.isYellowSpringsPos,E.leaveStation,E.loadUserSettings,E.lp,E.maybeMeasureStele,E.needsHeavensBlessing,E.pickFastestStatToFarm,E.processQuest,E.recoverForBoss
local rescueIfUnderground,runAutoMining,runFallenRiftCycle,runForgeMatGatherCycle,runForgeUpgradeCycle,runGhostMarketBuyer,runSingleBossReplay,runSoulCultivationCycle,runWinterFortuneCycle,safeInvoke=E.rescueIfUnderground,E.runAutoMining,E.runFallenRiftCycle,E.runForgeMatGatherCycle,E.runForgeUpgradeCycle,E.runGhostMarketBuyer,E.runSingleBossReplay,E.runSoulCultivationCycle,E.runWinterFortuneCycle,E.safeInvoke
local saveUserSettings,scanLiveMapChests,sendAntiAfkPulse,shouldFarmStonesForManual,state,stepSoulProjection,syncAutoPausePills,toVec3,touchLoopBeat,trainAtStation=E.saveUserSettings,E.scanLiveMapChests,E.sendAntiAfkPulse,E.shouldFarmStonesForManual,E.state,E.stepSoulProjection,E.syncAutoPausePills,E.toVec3,E.touchLoopBeat,E.trainAtStation
local travelTo,tryBreakthrough,tryClaimHeavensBlessing,tryUseBossSummonTickets=E.travelTo,E.tryBreakthrough,E.tryClaimHeavensBlessing,E.tryUseBossSummonTickets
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
addU1Toggle("Auto Mend Worn Weapon","autoMendWeapon")addU1Toggle("Auto Use Boss Summon Tickets","autoBossTickets",function()state.lastTicketCheck=0 end)addU1Toggle("Auto Soul Projection (Near Body)","autoSoulProj")mkLbl(pg,nxt(),"BiS 5-Set Forge & Dynamic Gear Swap:",20,nil,Color3.fromRGB(168,224,255),true)addU1Toggle("Auto BiS 5-Set Chaos Forge (+10)","autoBiSForge",function()state.lastForgeCheck=0 end)local rBiSSets=mkRow(pg,nxt(),22)
for idxBS,bsName in ipairs({"Fortune","Combat","Soul","Qi","Body"})do
state.bisSetEnabled=type(state.bisSetEnabled)=="table"and state.bisSetEnabled or{}local onSet=state.bisSetEnabled[bsName]~=false local bsb=mkBtn(rBiSSets,idxBS,(onSet and "✓"or "✕")..bsName,22,onSet and Color3.fromRGB(48,128,86)or Color3.fromRGB(72,54,58),nil,9)bsb.Size=UDim2.new(0.2,-3,1,0)bsb.Activated:Connect(function()state.bisSetEnabled[bsName]=not onSet
state.lastForgeCheck=0
saveUserSettings();buildUpdate1Tab(false)end)end
addU1Toggle("Auto Gather Forge Mats (Heavy Stockpile)","autoGatherForgeMats",function()state.lastForgeMatGatherCheck=0 end)addU1Toggle("Auto Swap Gear Sets (5 Builds)","autoSwapGearSet")addU1Toggle("Auto Salvage Non-Flawless (Safe)","autoSalvageTrash")local rWep=mkRow(pg,nxt(),22)for idxW,wKind in ipairs({"Sword","Dagger","Spear","Greatsword"})do local sel=(state.combatWeaponKind or "Sword")==wKind
 local wb=mkBtn(rWep,idxW,(sel and "▶ "or "")..wKind,22,sel and Color3.fromRGB(168,112,48)or Color3.fromRGB(52,52,64),nil,9)wb.Size=UDim2.new(0.25,-3,1,0)wb.Activated:Connect(function()state.combatWeaponKind=wKind
saveUserSettings();buildUpdate1Tab(false)end)end local rSwap=mkRow(pg,nxt(),22)for idxS,sName in ipairs({"Fortune","Combat","Soul","Qi","Body"})do local sel=state._activeGearSet==sName local sb=mkBtn(rSwap,idxS,sName,22,sel and Color3.fromRGB(52,138,120)or Color3.fromRGB(48,52,66),nil,9)sb.Size=UDim2.new(0.2,-3,1,0)sb.Activated:Connect(function()task.spawn(function()if equipBestGearSet then equipBestGearSet(sName,true)end
buildUpdate1Tab(true)end)end)end
mkLbl(pg,nxt(),"Smart Shops & Endgame Events:",20,nil,Color3.fromRGB(228,200,255),true)addU1Toggle("Merchant Forge Mats (Refined/Silk)","autoBuyMerchantForgeMats",function()state.lastMerchantCheck=0 end)addU1Toggle("Auto Ghost Market (All SpiritStones)","autoGhostMarket",function()state.lastGhostMarketCheck=0 end)do local demOn=state.ghostMarketAllowDemonic==true
 local bGm=mkBtn(pg,nxt(),demOn and "Ghost Market: Essentials + Demonic (No Traps/Jade)"or "Ghost Market: Safe Essentials Only (Rep 0)",22,demOn and Color3.fromRGB(142,74,52)or Color3.fromRGB(54,96,126),nil,10)bGm.Activated:Connect(function()state.ghostMarketAllowDemonic=not demOn
state.lastGhostMarketCheck=0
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
addU1Toggle("Auto VoidTear Portal Travel (24 Spots)","autoVoidTear")addU1Toggle("Auto Equip Best Relics (Qi/Phys/Luck)","autoRelics",function()state._lastRelicSwapAt=0 end)addU1Toggle("Auto Evolve Bloodlines (4/9 -> 9/9)","autoEvolveBloodlines")local rPre=mkRow(pg,nxt(),24)for idxP,pName in ipairs({"Balanced","Cultivation","Combat"})do local sel=(state.forgeRunePreset or "Balanced")==pName local pb=mkBtn(rPre,idxP,(sel and "▶ "or "")..pName,24,
sel and Color3.fromRGB(52,120,150)or Color3.fromRGB(52,52,64),nil,10)pb.Size=UDim2.new(0.333,-3,1,0)pb.Activated:Connect(function()state.forgeRunePreset=pName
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
local function startMainLoop()state.loopGen=(state.loopGen or 0)+1 local myGen=state.loopGen
if state._travelCleanup then pcall(state._travelCleanup)end
if state._stationStateConn then
pcall(function()state._stationStateConn:Disconnect()end)state._stationStateConn=nil
end
if getgenv().__TocActiveTravelCleanups then
for fn in pairs(getgenv().__TocActiveTravelCleanups)do
pcall(fn)end
end
if state._mainThread and state._mainThread~=coroutine.running()then
pcall(task.cancel,state._mainThread)end
state.lastLoopBeat=os.clock()state._mainThread=task.spawn(function()local function runLoopMaintenance(withStele)local maintCtx=(state.endgameStatMode=="Physique")and "Physique"or(state.endgameStatMode=="Qi"and "Qi")or(state._lastRootsCtx=="Physique"and "Physique")or "Qi"pcall(claimAllRewards)pcall(autoUpgradeMeridians)if withStele then pcall(maybeMeasureStele)end
pcall(autoEquipBestTitle,maintCtx)pcall(autoOptimizeBloodline,maintCtx)pcall(autoOptimizeAptitude)pcall(autoOptimizeRoots,false,maintCtx)pcall(checkMerchantForManuals,false)pcall(autoClaimSectFree)pcall(runGhostMarketBuyer,false)pcall(runWinterFortuneCycle,false)pcall(autoCombineMapFragments)pcall(autoRefineMaxedManuals)pcall(autoUpgradePathsAndLaws,false)end
if state.autoQuest and not state.soulOnlyFocusMode and lp:GetAttribute("InFallenRift")~=true and not(state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow())then
runLoopMaintenance(false)end
while state.running and state.loopGen==myGen do
touchLoopBeat()if state._manualU1Task then
task.wait(0.3)elseif not state.autoQuest then
state.statusText="Paused"task.wait(0.4)elseif state.soulOnlyFocusMode then
pcall(rescueIfUnderground,nil)state.autoSoulCultivation=true local gS=getgenv and getgenv().__TocEnv local sStage=tonumber(lp:GetAttribute("SoulStage"))or 1 local sEss=tonumber(lp:GetAttribute("SoulEssence"))or 0 local sCap=tonumber(lp:GetAttribute("SoulEssenceCap"))or 2500
if lp:GetAttribute("InFallenRift")==true then
state.statusText="Soul-Only: Waiting to exit Fallen Rift..."task.wait(1.0)elseif isSoulNightWorkReady and isSoulNightWorkReady()then
pcall(runSoulCultivationCycle,false)elseif sCap>0 and sEss>=sCap and sStage~=1 and sStage~=3 and sStage<6 then
state.statusText=string.format("Soul Breakthrough Ready (Stage %d->%d): Waiting manual trial!",sStage,sStage+1)task.wait(1.5)else local clkNow=(gS and gS.getSoulClockHour and gS.getSoulClockHour())or 12 local didEchoBoss=false
if sStage>=2 and clkNow>=5.0 and clkNow<18.4 and(sStage<6 or sEss<sCap)and not isInTrialOrBreakthrough()then
if hasReadyOpBossHunt and hasReadyOpBossHunt(false,false)then
state.statusText="Soul-Only (Stage 2+): Hunting Surface Boss for Echo..."didEchoBoss=(pcall(huntOpBossDrops,false,false))state.lastSoulCultCheck=0
end
end
if not didEchoBoss then
if isInSmithyNow()then pcall(ensureSmithyState,false)end local _,_,yHrp=getChar()if yHrp and isYellowSpringsPos(yHrp.Position)then pcall(ensureYellowSpringsState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end local plainPos=(gS and gS.SOUL_OPEN_PLAIN)or Vector3.new(-1200,106,150)local _,hmS,hrpS=getChar()if hrpS and(hrpS.Position-plainPos).Magnitude>35 then
state.statusText="Soul-Only: Moving to flat open plain for Night..."pcall(travelTo,plainPos,function()return not state.running or not state.autoQuest or not state.soulOnlyFocusMode or(isSoulNightWorkReady and isSoulNightWorkReady())end)else
if isFlyingNow()then pcall(ensureFlight,false)end
pcall(equipBestGearSet,"Soul",false)if not isActivelyTraining()and hmS then local cS=lp.Character local toolS=cS and(cS:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering"))if toolS then
if toolS.Parent~=cS then pcall(function()hmS:EquipTool(toolS)end)end
pcall(function()toolS:Activate()end)end
end local hrsToNight=(clkNow>=19 or clkNow<5)and 0 or math.max(0,19.0-clkNow)state.statusText=string.format("Soul-Only: Meditating on Plain (%d/%d Ess | Night in %dm%02ds)",sEss,sCap,math.floor(hrsToNight),math.floor((hrsToNight%1)*60))task.wait(1.0)end
end
end
elseif state.bossRecovery then local ok,err=pcall(recoverForBoss,state.bossRecovery)if not ok then
state.statusText="Boss training error: "..tostring(err)task.wait(5)end
else
pcall(rescueIfUnderground,nil)local gateGrindActive=state.autoPathLaw and(state._needLooseGate or state._needUndyingGate)local urgentBoss=state.autoBossHunt and not isInTrialOrBreakthrough()and hasReadyOpBossHunt(true,gateGrindActive)local urgentChest=state.autoChests and not gateGrindActive and not isInTrialOrBreakthrough()and hasReadyMapChest(true,false,nil,true)pcall(checkAndMendGear)pcall(tryUseBossSummonTickets)
if state.autoFallenRift and not state.bossRecovery and not isInTrialOrBreakthrough()and isFallenRiftOpenNow()then
pcall(runFallenRiftCycle,false)end
if state.autoGhostMarket and not state.bossRecovery and not isInTrialOrBreakthrough()and workspace:GetAttribute("GhostMarketOpen")==true and os.clock()-(state.lastGhostMarketCheck or 0)>=90 then
pcall(runGhostMarketBuyer,false)end
if state.autoWinterFortune and not state.bossRecovery and not isInTrialOrBreakthrough()and(tonumber(lp:GetAttribute("AuspiciousSnowEndsAt"))or 0)>workspace:GetServerTimeNow()then
pcall(runWinterFortuneCycle,false)end local urgentSuperBoss=state.autoBossHunt and not isInTrialOrBreakthrough()and hasReadyOpBossHunt(true,true)if urgentSuperBoss then
pcall(huntOpBossDrops,nil,true)end
if state.autoSoulCultivation and not state.bossRecovery and not isInTrialOrBreakthrough()and isSoulNightWorkReady and isSoulNightWorkReady()then
pcall(runSoulCultivationCycle,false)end
if urgentBoss then
pcall(huntOpBossDrops,nil,gateGrindActive)end
if state.autoBossReplays and not gateGrindActive and not state.bossRecovery and not isInTrialOrBreakthrough()then
pcall(runBossReplays,false)end
if state.autoChests and not gateGrindActive and not state.bossRecovery and not isInTrialOrBreakthrough()and(urgentChest or hasReadyMapChest(true,false,nil,true))then
pcall(collectMapChests,false,true)end
if os.clock()-(state.lastMaintAt or 0)>=10 then
state.lastMaintAt=os.clock()runLoopMaintenance(true)end
if not state.savedShrineId then
pcall(autoSaveNearestShrine,nil,650)end
if state.autoBreakthrough and os.clock()-(state.lastAutoBtCheck or 0)>10 then
state.lastAutoBtCheck=os.clock()if not tryBreakthrough("Physique")then
tryBreakthrough("Qi")end
end local ok,qs=getQuestStateCached(false)if not ok or type(qs)~="table"then
state.statusText="Waiting for QuestState..."task.wait(1)else local nextQuest=state.bossRetryQuest and getQuestById(qs,state.bossRetryQuest)state.bossRetryQuest=nil
if nextQuest and nextQuest.status~="Active"and nextQuest.status~="Ready"then nextQuest=nil end local nowT=os.clock()local sideOrder={"SideSpiritHerbs","SideMingLetter","SideQiPilgrimage","SideDragonPeak"}local function pickMain(st,chkSkip)for _,q in ipairs(qs.quests or{})do
if q.questType=="Main"and q.status==st and(not chkSkip or(state.skippedQuests[q.id]or 0)<nowT)then
return q
end
end
end local function pickSide(sts,chkSkip)for _,sid in ipairs(sideOrder)do local sq=getQuestById(qs,sid)if sq and sts[sq.status]and(not chkSkip or(state.skippedQuests[sid]or 0)<nowT)then
return sq
end
end
end
nextQuest=nextQuest or pickMain("Ready")or pickSide({Ready=true,Active=true})or pickSide({Available=true},true)or pickMain("Active")or pickMain("Available",true)if state.autoBossHunt and not state.bossRecovery and hasReadyOpBossHunt(false,gateGrindActive)then
pcall(huntOpBossDrops,nil,gateGrindActive)end
if state.autoChests and not gateGrindActive and not state.bossRecovery and hasReadyMapChest(true,false,nil,true)then
pcall(collectMapChests,false,true)end
if shouldFarmStonesForManual()then
pcall(farmStonesForManual)pcall(checkMerchantForManuals,false)elseif nextQuest then local okRun,err=pcall(processQuest,nextQuest)if not okRun then
state.statusText="Err: "..tostring(err)task.wait(1)end
else
state.questText="Max Farm / Endgame"state.objText="Fastest Realm & Gear Grind"maybeMeasureStele()local didBreak=tryBreakthrough("Physique")or tryBreakthrough("Qi")if not didBreak then
pcall(autoUpgradePathsAndLaws,false)local didPathGrind=false
if not state.bossRecovery then local okPG,pgRes=pcall(grindPathAndLaw)didPathGrind=okPG and pgRes==true
end local didMineOrForge=false
if not didPathGrind and state.autoMining and os.clock()-(state.lastMiningCheck or 0)>=60 then
state.lastMiningCheck=os.clock()local okM,mRes=pcall(runAutoMining,3,1)didMineOrForge=okM and mRes==true
end
if not didPathGrind and(state.autoForge or state.autoBiSForge)and os.clock()-(state.lastForgeCheck or 0)>=45 then
state.lastForgeCheck=os.clock()local okF,fRes=pcall(runForgeUpgradeCycle)didMineOrForge=didMineOrForge or(okF and fRes==true)end
if not didPathGrind and not didMineOrForge and not state.bossRecovery and state.autoGatherForgeMats and os.clock()-(state.lastForgeMatGatherCheck or 0)>=20 then
state.lastForgeMatGatherCheck=os.clock()local okG,gRes=pcall(runForgeMatGatherCycle,false)didMineOrForge=didMineOrForge or(okG and gRes==true)end local didSoulCult=false
if not didPathGrind and not didMineOrForge and not state.bossRecovery and state.autoSoulCultivation and os.clock()-(state.lastSoulCultCheck or 0)>=30 then local okS,sRes=pcall(runSoulCultivationCycle,false)didSoulCult=okS and sRes==true
end local huntedBoss=false
if not didPathGrind and not didSoulCult and state.autoBossHunt and hasReadyOpBossHunt(false)then local huntOk,huntResult=pcall(huntOpBossDrops)huntedBoss=huntOk and huntResult==true
end
if state.autoChests and not state.bossRecovery and hasReadyMapChest(true,false,nil,true)then
pcall(collectMapChests,false,true)end
if not didPathGrind and not didMineOrForge and not didSoulCult and not huntedBoss and not state.bossRecovery then
pcall(stepSoulProjection)local okB,bInfo=getBreakthroughInfoCached(6.0)local statMode=state.endgameStatMode or "Auto"local statToFarm
if statMode=="Qi"then
statToFarm="qi"elseif statMode=="Physique"then
statToFarm="physique"else
statToFarm=pickFastestStatToFarm(okB and bInfo or nil)end local statCap=statToFarm=="qi"and "Qi"or "Physique"if needsHeavensBlessing(statCap)then
pcall(tryClaimHeavensBlessing,statCap)end local wantedSpot=(statToFarm=="qi")and state.endgameQiStation or state.endgameBodyStation local filterSet=nil
if wantedSpot and wantedSpot~="Auto"then local chk=getUnlockedStations(statCap,{[wantedSpot]=true})if #chk>0 then
filterSet={[wantedSpot]=true}end
end local startRev=state.endgameConfigRev or 0
state.objText=string.format("Endgame [%s]: %s (%s)",statMode,statCap,filterSet and wantedSpot or "Auto Best")trainAtStation(statToFarm,filterSet,nil,function()if not state.autoQuest then return true end
if(state.endgameConfigRev or 0)~=startRev then return true end
if state.autoFallenRift and isFallenRiftOpenNow and isFallenRiftOpenNow()then
return true
end local okC,bi=getBreakthroughInfoCached(8.0)if okC and bi then local sNow=workspace:GetServerTimeNow()if canEntryBreakthrough(bi.Physique,sNow)or canEntryBreakthrough(bi.Qi,sNow)then
return true
end
end
return false
end)end
end
end
end
end
touchLoopBeat()task.wait(0.25)end
end)end
pcall(function()local LogService=game:GetService("LogService")table.insert(state.conns,LogService.MessageOut:Connect(function(msg,mType)if not state.running or mType~=Enum.MessageType.MessageError then return end local sMsg=tostring(msg or "")if sMsg:find("toc_",1,true)or sMsg:find("TocAutoQuest",1,true)then
 local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SYS","LUA_ERR",{err=sMsg:sub(1,220)})end
end
end))end)state._watchdogThread=task.spawn(function()local lastAntiAfk=os.clock()local lastDiagSample=0
while state.running do
pcall(syncAutoPausePills)if os.clock()-lastDiagSample>=1.0 then
lastDiagSample=os.clock()local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagSampleWatchdog
if gD then pcall(gD)end
end
if state.autoQuest and os.clock()-lastAntiAfk>=75 then
lastAntiAfk=os.clock()task.spawn(sendAntiAfkPulse)end
if state.autoQuest and state.lastLoopBeat and state.lastLoopBeat>0
and not isInTrialOrBreakthrough()and lp:GetAttribute("TrainingType")~="RootAwakening"and os.clock()-state.lastLoopBeat>=35 then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then pcall(gD,"SYS","WATCHDOG_RESTART",{status=tostring(state.statusText or ""),obj=tostring(state.objText or "")})end
state.lastLoopBeat=os.clock()state.isToolTraining=false
state.toolTrainingStat=nil
state.combatBlocking=false
state._dismountActive=false
state.evadingDanger=false
state.respawnTeleporting=false
state.comboShrineTargetId=nil
if state._travelCleanup then state._travelCleanup()end
pcall(function()RunService:UnbindFromRenderStep("TocFlightSteer")end)pcall(function()RunService:UnbindFromRenderStep("TocCombatFlightSteer")end)pcall(clearFlightAttrs)pcall(function()ensureFlight(false)end)pcall(leaveStation)state.statusText="Watchdog: restarted stalled loop"startMainLoop()end
task.wait(0.45)end
end)startMainLoop()return "FullAutoStarted"
