local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local R,buildNavExcludes,ensureCaveState,ensureFlight,ensureSmithyState,findSectBaseExitVeilPos,getChar,isActivelyTraining,isAlchemyAutoBossHuntActive,isFlyingNow=E.R,E.buildNavExcludes,E.ensureCaveState,E.ensureFlight,E.ensureSmithyState,E.findSectBaseExitVeilPos,E.getChar,E.isActivelyTraining,E.isAlchemyAutoBossHuntActive,E.isFlyingNow
local isInCaveNow,isInSectBaseNow,isInSmithyNow,isInTrialOrBreakthrough,isSectBaseServer,leaveStation,lp,pickClearApproachPos,rescueIfUnderground,safeInvoke=E.isInCaveNow,E.isInSectBaseNow,E.isInSmithyNow,E.isInTrialOrBreakthrough,E.isSectBaseServer,E.leaveStation,E.lp,E.pickClearApproachPos,E.rescueIfUnderground,E.safeInvoke
local state,touchLoopBeat,travelTo,unstickAnchor=E.state,E.touchLoopBeat,E.travelTo,E.unstickAnchor
local function redeemKnownCodes(force)local UPDATE2_CODES={"5kLikes","SorryForDelay","Update2"}if not R.RedeemCode then return 0 end
if not force and not state.autoRedeemCodes then return 0 end
state._codesRedeemed=type(state._codesRedeemed)=="table"and state._codesRedeemed or{}local redeemed=0
for _,code in ipairs(UPDATE2_CODES)do
if force or not state._codesRedeemed[code]then local okCall,okSrv,msg=safeInvoke(R.RedeemCode,5.5,code)state._codesRedeemed[code]=true local isOk=okCall and(okSrv==true)if isOk then redeemed+=1 end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"SYS","CODE_REDEEM",{code=code,ok=isOk,msg=tostring(msg or okSrv or ""):sub(1,80),})end
task.wait(0.35)end
end
return redeemed
end
local function getAlchemyConfig()if state._alchemyCfg==nil then local alchF=ReplicatedStorage:FindFirstChild("Alchemy")local mod=alchF and alchF:FindFirstChild("AlchemyConfig")local okC,cfg=pcall(function()return mod and require(mod)end)state._alchemyCfg=(okC and type(cfg)=="table"and type(cfg.Recipes)=="table")and cfg or false
end
return state._alchemyCfg~=false and state._alchemyCfg or nil
end
local function invokeAlchemy(action,...)if not R.AlchemyRequest then return false,"No AlchemyRequest",nil end local okCall,r1,r2,r3=safeInvoke(R.AlchemyRequest,6.0,action,...)if not okCall then
return false,tostring(r1 or "InvokeFailed"),nil
end
return r1==true,r2,r3
end
local function getAlchemyStateCached(forceFetch,ttl)local now=os.clock()if not forceFetch and type(state._alchemySnap)=="table"and(now-(state._alchemySnapAt or 0)<(ttl or 20))then
return state._alchemySnap
end local ok,_,data=invokeAlchemy("State")if ok and type(data)=="table"then
state._alchemySnap=data
state._alchemySnapAt=now
return data
end
return state._alchemySnap
end
local function findNearestAlchemyHerb(maxDist)local alchLoc=workspace:FindFirstChild("AlchemyLocal")if not alchLoc then return nil end local _,_,hrp=getChar()if not hrp then return nil end local curPos=hrp.Position
 local best,bestD=nil,maxDist or 220
for _,mdl in ipairs(alchLoc:GetChildren())do local id=string.match(mdl.Name,"^Herb_(.+)$")if id then local pp=mdl:FindFirstChild("GatherPrompt",true)if pp and pp:IsA("ProximityPrompt")and pp.Enabled~=false then local pPos
if pp.Parent and pp.Parent:IsA("BasePart")then
pPos=pp.Parent.Position
elseif mdl:IsA("Model")then local okP,cf=pcall(function()return mdl:GetPivot()end)if okP and typeof(cf)=="CFrame"then pPos=cf.Position end
end
if pPos then local d=(pPos-curPos).Magnitude
if d<=bestD then
bestD=d
best={id=id,model=mdl,prompt=pp,pos=pPos,hold=tonumber(pp.HoldDuration)or 2.5,dist=d,name=tostring(pp.ObjectText or "Wild Herb"),}end
end
end
end
end
return best
end
local function isWildHerbGatherEnabledNow(st)if not state.autoAlchemy or not state.autoAlchemyGather then return false end
st=st or getAlchemyStateCached(false,45)local lv=tonumber(st and st.alchemy and st.alchemy.level)or tonumber(lp:GetAttribute("AlchemyLevel"))or 1
if lv>=14 then local mode=state.alchemyMaxRankWildMode or "FurnaceT5"if mode=="Off"then return false end
if mode=="FurnaceT5"then local ac=getAlchemyConfig()local maxTier=tonumber(ac and ac.Tuning and ac.Tuning.Furnace and ac.Tuning.Furnace.MaxTier)or 5 local curTier=tonumber(st and st.furnace)or 1
if curTier>=maxTier and type(st and st.furnaceNext)~="table"then
return false
end
end
end
return true
end
local function gatherNearbyAlchemyHerbs(inSectBase,forceGather)if not R.AlchemyRequest then return false end
if not isWildHerbGatherEnabledNow(nil)then return false end
if not inSectBase and(isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true)then return false end local now=os.clock()if not forceGather and not inSectBase and now-(state.lastAlchemyGatherCheck or 0)<12 then
return false
end local maxRadius=inSectBase and 2500 or(forceGather and 360 or 200)local firstNode=findNearestAlchemyHerb(maxRadius)if not firstNode then
state.lastAlchemyGatherCheck=now
return false
end local st=getAlchemyStateCached(false,30)local ac=getAlchemyConfig()local dailyG=tonumber(st and st.daily and st.daily.gathers)or 0 local softCap=tonumber(ac and ac.Tuning and ac.Tuning.Gather and ac.Tuning.Gather.SoftCap)or 150 local hardCap=tonumber(ac and ac.Tuning and ac.Tuning.Gather and ac.Tuning.Gather.HardCap)or 300 local capLimit=(inSectBase or forceGather)and hardCap or softCap
if dailyG>=capLimit then
state.lastAlchemyGatherCheck=now
return false
end local gathered=0 local maxPerPass=inSectBase and 6 or 3
for _ =1,maxPerPass do
if not state.running or not state.autoQuest then break end
if not inSectBase and lp:GetAttribute("InFallenRift")==true then break end local node=findNearestAlchemyHerb(maxRadius)if not node then break end local prevStatus=state.statusText
state.statusText=string.format("Alchemy: Gathering %s (%.0fm)...",node.name,node.dist)local gT0=os.clock()local arrived=travelTo(node.pos,function()return not state.running or not state.autoQuest
or not node.model or not node.model.Parent
or(not inSectBase and lp:GetAttribute("InFallenRift")==true)end)if arrived and node.model and node.model.Parent then
if isFlyingNow()then pcall(ensureFlight,false)end local _,_,hrpG=getChar()if hrpG and(hrpG.Position-node.pos).Magnitude<=14.5 then local holdSec=math.clamp(node.hold,0.5,4.0)local tStartG=os.clock()invokeAlchemy("GatherStart",node.id)local w0=os.clock()while state.running and state.autoQuest and os.clock()-w0<holdSec+0.28 do
touchLoopBeat()task.wait(0.08)end local okG,gMsg,gRes=invokeAlchemy("Gather",node.id)if okG then
gathered+=1
state._alchemySnapAt=0
end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT","ALCHEMY_GATHER",{herb=node.name,ok=okG,sec=math.floor((os.clock()-gT0)*100)/100,seed=type(gRes)=="table"and gRes.seed==true or false,msg=(not okG)and tostring(gMsg or ""):sub(1,60)or nil,})end
end
end
state.statusText=prevStatus
task.wait(0.15)end
state.lastAlchemyGatherCheck=os.clock()return gathered>0
end
local function solveAlchemyFirePresses(ac,seed,grade,widen,seconds)local Fire=ac and ac.Tuning and ac.Tuning.Fire
if not ac or not Fire or type(ac.fireNew)~="function"or type(ac.fireStep)~="function"then
return{},0
end local stepDt=tonumber(Fire.Step)or(1/60)local totalSteps=math.floor((tonumber(seconds)or tonumber(Fire.Seconds)or 6)/stepDt+0.5)local sim=ac.fireNew(seed,grade,widen)local presses={}local held=false local lastToggle=-10 local half=tonumber(sim.half)or 0.11 local eps=math.min(0.012,half*0.14)for i =1,totalSteps do local tAhead=math.min(totalSteps,i+2)*stepDt local target=ac.fireBand(seed,tAhead)
 local curErr=math.abs((sim.heat or 0.3)-ac.fireBand(seed,i*stepDt))local canToggle=(i-lastToggle>=3)or(curErr>half*0.45)if canToggle then
if not held and sim.heat<target-eps then
held=true
lastToggle=i
table.insert(presses,i)elseif held and sim.heat>target+eps then
held=false
lastToggle=i
table.insert(presses,i)end
end
ac.fireStep(sim,held)end local score=type(ac.fireScore)=="function"and ac.fireScore(sim)or 0
return presses,score
end
local function playAlchemyRefineSession(ac,sess,stopCond,beginAt,beginRttSec)if type(sess)~="table"or not sess.session then
return false,nil,"No session"end local rec=ac.RecipeById and ac.RecipeById[sess.recipe]
 local rawGrade=(rec and rec.grade)or 1 local effGrade=(rec and rec.trial)and math.min(rawGrade+1,#(ac.Grades or{}))or rawGrade local winClose,winPerf=ac.window(effGrade)local closeTime=tonumber(sess.close)or tonumber(winClose)or 0.95 local perfHalf=tonumber(sess.perfect)or tonumber(winPerf)or 0.05 local baseBetween=tonumber(sess.between)or(ac.Tuning and ac.Tuning.Refine and ac.Tuning.Refine.Between)or 0.55
 local nextDelay=tonumber(sess.ringIn)or tonumber(sess.lead)or(ac.Tuning and ac.Tuning.Refine and ac.Tuning.Refine.Lead)or 1.2 local sessionId=sess.session local curIndex=tonumber(sess.index)or 1 local pendingFire=type(sess.fire)=="table"and sess.fire or nil local widen=tonumber(sess.widen)or 1 local ewmaRtt=math.clamp(tonumber(beginRttSec)or 0.08,0.02,0.22)local lastCallAt=(tonumber(beginAt)or os.clock())-math.min(ewmaRtt*0.5,0.075)
 local function highPrecWaitUntil(targetClock)while os.clock()<targetClock do
if not state.running or(stopCond and stopCond())then return false end local rem=targetClock-os.clock()if rem>0.05 then
touchLoopBeat()task.wait(math.min(rem-0.025,0.2))else
task.wait()end
end
return true
end local perfCnt,goodCnt,missCnt,fireSc,maxRttMs=0,0,0,nil,0 local missLog={}local result=nil local okSession=false local errMsg=nil local tStart=os.clock()for _ =1,32 do
if not state.running or(stopCond and stopCond())or(os.clock()-tStart>55)then
errMsg="Aborted"break
end
if pendingFire then local fSec=tonumber(pendingFire.seconds)or(ac.Tuning and ac.Tuning.Fire and ac.Tuning.Fire.Seconds)or 6 local presses,simScore=solveAlchemyFirePresses(ac,pendingFire.seed or 0,effGrade,widen,fSec)state.statusText=string.format("Alchemy: Controlling Fire (%s | %.0f%%)...",tostring(sess.recipe),simScore*100)local fireStartAt=os.clock()if not highPrecWaitUntil(fireStartAt+fSec+0.30)then
errMsg="FireAborted"break
end local tFCall=os.clock()local okF,fMsg,fData=invokeAlchemy("Fire",sessionId,presses)local tFAfter=os.clock()local fRtt=math.max(0,tFAfter-tFCall)maxRttMs=math.max(maxRttMs,math.floor(fRtt*1000))ewmaRtt=ewmaRtt*0.65+math.clamp(fRtt,0.02,0.25)*0.35
lastCallAt=tFAfter-math.min(fRtt*0.5,0.075)if not okF or type(fData)~="table"then
errMsg=tostring(fMsg or "FireFail")break
end
if tonumber(fData.score)then
fireSc=math.floor(tonumber(fData.score)*1000)/1000
end
pendingFire=nil
if fData.index then curIndex=tonumber(fData.index)or curIndex end
nextDelay=tonumber(fData.between)or 1.6
if fData.done then
result=fData.result or fData
okSession=true
break
end
else local sendTime=math.max(0.05,closeTime)state.statusText=string.format("Alchemy: Refining %s (Pulse %d)...",tostring(sess.recipe),curIndex)local leadComp=math.max(0,math.min(ewmaRtt*0.5,0.075)-0.018)local targetAt=math.max(os.clock()+0.04,lastCallAt+nextDelay+sendTime-leadComp)if not highPrecWaitUntil(targetAt)then
errMsg="PulseAborted"break
end local tPCall=os.clock()local okP,pMsg,pData=invokeAlchemy("Pulse",sessionId,curIndex,sendTime)local tPAfter=os.clock()local pRtt=math.max(0,tPAfter-tPCall)maxRttMs=math.max(maxRttMs,math.floor(pRtt*1000))ewmaRtt=ewmaRtt*0.65+math.clamp(pRtt,0.02,0.25)*0.35
lastCallAt=tPAfter-math.min(pRtt*0.5,0.075)if not okP or type(pData)~="table"then
errMsg=tostring(pMsg or "PulseFail")break
end local vd=tostring(pData.verdict or "")if vd=="Perfect"then
perfCnt+=1
elseif vd=="Good"then
goodCnt+=1
table.insert(missLog,string.format("G#%d(%dms)",curIndex,math.floor(pRtt*1000)))elseif vd=="Miss"then
missCnt+=1
table.insert(missLog,string.format("M#%d(%dms)",curIndex,math.floor(pRtt*1000)))end
if pData.index then curIndex=tonumber(pData.index)or(curIndex+1)end
nextDelay=tonumber(pData.between)or baseBetween
if pData.done then
result=pData.result or pData
okSession=true
break
end
if type(pData.fire)=="table"then
pendingFire=pData.fire
end
end
end
if not okSession then
pcall(invokeAlchemy,"Abandon")end
state._alchemySnapAt=0
return okSession,result,errMsg,{perf=perfCnt,good=goodCnt,miss=missCnt,fireSc=fireSc,maxRttMs=maxRttMs,missInfo=(#missLog>0)and table.concat(missLog,",")or nil,}end
local function canAffordAlchemyRecipe(st,rec)if type(st)~="table"or type(rec)~="table"or rec.shelf then return false end local herbs=type(st.herbs)=="table"and st.herbs or{}if type(rec.cost)=="table"then
for hId,need in pairs(rec.cost)do
if(tonumber(herbs[hId])or 0)<(tonumber(need)or 0)then
return false
end
end
end
if not rec.trial then local fuel=tonumber(st.fuel and st.fuel[rec.grade])or 0
if(tonumber(st.stones)or 0)<fuel then
return false
end
end
if type(rec.infuse)=="table"and rec.infuse.pill then local owned=type(st.owned)=="table"and st.owned or{}if(tonumber(owned[rec.infuse.pill])or 0)<1 then
return false
end
end
return true
end
local function countCraftableRecipes(st,rec)if not canAffordAlchemyRecipe(st,rec)then return 0 end local herbs=type(st.herbs)=="table"and st.herbs or{}
 local maxN=99
if type(rec.cost)=="table"then
for hId,need in pairs(rec.cost)do local n=tonumber(need)or 0
if n>0 then
maxN=math.min(maxN,math.floor((tonumber(herbs[hId])or 0)/n))end
end
end
if not rec.trial then local fuel=tonumber(st.fuel and st.fuel[rec.grade])or 0
if fuel>0 then
maxN=math.min(maxN,math.floor((tonumber(st.stones)or 0)/fuel))end
end
return math.max(0,maxN)end
local function respectsBreakthroughReserve(st,rec,bRec)if type(bRec)~="table"or type(bRec.cost)~="table"or type(rec)~="table"or type(rec.cost)~="table"then
return true
end local herbs=type(st.herbs)=="table"and st.herbs or{}for hId,bNeed in pairs(bRec.cost)do local rNeed=tonumber(rec.cost[hId])or 0
if rNeed>0 then local have=tonumber(herbs[hId])or 0
if(have-rNeed)<(tonumber(bNeed)or 0)then
return false
end
end
end
return true
end
local function pickAlchemyRecipe(ac,st)if not ac or type(st)~="table"or type(st.alchemy)~="table"then return nil,false,0 end local lv=math.max(1,tonumber(st.alchemy.level)or 1)if st.alchemy.ready==true then
 local bRec=ac.RecipeById and ac.RecipeById["B"..lv]if bRec and canAffordAlchemyRecipe(st,bRec)then
return bRec.id,true,1
end
return nil,false,0
end local needXp=tonumber(st.alchemy.need)or 0 local intoXp=tonumber(st.alchemy.into)or 0 local reservePct=(lv>=10)and 0.45 or 0.72 local bReserve=(lv<14 and needXp>0 and intoXp>=needXp*reservePct)and(ac.RecipeById and ac.RecipeById["B"..lv])or nil local infuseByGrade={[1]={"IJade","IIce"},[2]={"ILightning","IFire"},[4]={"IMystic"},[6]={"IFortune"},}local prefPhys=(state.endgameStatMode=="Physique")
 local laneOrder=prefPhys and{"P","Q","D"}or{"Q","P","D"}if lv>=10 then local dlCnt=tonumber(st.herbs and st.herbs.DragonLingzhi)or 0 local slCnt=tonumber(st.herbs and st.herbs.SnowLotus)or 0
if slCnt>dlCnt then
laneOrder={"P","Q","D"}elseif dlCnt>slCnt then
laneOrder={"Q","P","D"}end
end local minGrade=math.max(1,lv-2)for g =lv,minGrade,-1 do
if lv>=11 and g>=10 and g<lv then continue end
if st.open and st.open[g]==true then local infList=infuseByGrade[g]if infList then
for _,infId in ipairs(infList)do local iRec=ac.RecipeById and ac.RecipeById[infId]if iRec and canAffordAlchemyRecipe(st,iRec)and(not bReserve or respectsBreakthroughReserve(st,iRec,bReserve))then
return iRec.id,false,countCraftableRecipes(st,iRec)end
end
end
for _,pfx in ipairs(laneOrder)do local rec=ac.RecipeById and ac.RecipeById[pfx..g]if rec and canAffordAlchemyRecipe(st,rec)and(not bReserve or respectsBreakthroughReserve(st,rec,bReserve))then
return rec.id,false,countCraftableRecipes(st,rec)end
end
end
end
return nil,false,0
end
local function collectAlchemyPillEntries(pillsTbl)local out={}if type(pillsTbl)~="table"then return out end
for k,v in pairs(pillsTbl)do
if type(k)=="string"and(tonumber(v)or 0)>0 then
table.insert(out,{key=k,count=tonumber(v)or 1})elseif type(v)=="table"and type(v.key)=="string"then local c=tonumber(v.count)or tonumber(v.n)or 1
if c>0 then
table.insert(out,{key=v.key,count=c,recipe=v.recipe,quality=v.quality,traits=v.traits})end
end
end
return out
end
local function ensureAlchemyPouchRoom(ac,st,minFree,dryRun)if not ac or type(st)~="table"or type(st.pills)~="table"then return 0,nil end local entries=collectAlchemyPillEntries(st.pills)
 local totalKinds=#entries local maxStacks=tonumber(ac.Tuning and ac.Tuning.MaxStacks)or 80 local triggerAt=maxStacks-(minFree or 4)if totalKinds<triggerAt then return 0,nil end local cands={}for _,p in ipairs(entries)do
if type(p)=="table"and type(p.key)=="string"then local rId,qual,traits=p.recipe,tonumber(p.quality),p.traits
if(not rId or not qual)and type(ac.parseKey)=="function"then local okK,pr,pq,pt=pcall(ac.parseKey,p.key)if okK and pr then
rId=rId or pr
qual=qual or tonumber(pq)traits=traits or pt
end
end local rec=rId and ac.RecipeById and ac.RecipeById[rId]local isLost=(rec==nil)local isProtected=(not isLost)and(rec.shelf==true
or(type(rId)=="string"and rId:sub(1,1)=="S")or((tonumber(rec.grade)or 0)>=14 and(qual or 1)>=9))local eff=(rId and type(ac.effect)=="function")and select(2,pcall(ac.effect,rId,qual or 1,traits or ""))or nil local mult=(type(eff)=="table"and tonumber(eff.mult))or 1 local gr=(rec and tonumber(rec.grade))or 1
table.insert(cands,{key=p.key,recipe=tostring(rId or "?"),count=math.max(1,tonumber(p.count)or 1),isLost=isLost,mult=mult,grade=gr,qual=qual or 1,protected=isProtected==true,})end
end
table.sort(cands,function(a,b)if a.protected~=b.protected then return not a.protected end
if a.isLost~=b.isLost then return a.isLost end local aG14,bG14=(a.grade>=14),(b.grade>=14)if aG14~=bG14 then return not aG14 end local aOne,bOne=(a.count==1),(b.count==1)if aOne~=bOne then return aOne end
if a.grade~=b.grade then return a.grade<b.grade end
if a.count~=b.count then return a.count<b.count end
if a.mult~=b.mult then return a.mult<b.mult end
return a.qual<b.qual
end)local targetFree=maxStacks-(minFree or 4)-2 local needDrop=math.max(0,totalKinds-targetFree)if dryRun then
return needDrop,cands[1]end local dropped=0
for i =1,#cands do
if dropped>=needDrop then break end local c=cands[i]if c.protected then break end local cleared,usedN,method=false,0,"use"if c.isLost then
method="discard"cleared=invokeAlchemy("Discard",c.key)==true
elseif c.count<=5 then
for _u =1,c.count do local okU=invokeAlchemy("Use",c.key)if okU then
usedN+=1
task.wait(0.18)else
break
end
end
cleared=(usedN>=c.count)end
if cleared then
dropped+=1 local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT","ALCHEMY_DISCARD",{method=method,recipe=c.recipe,grade=c.grade,mult=c.mult,count=c.count,left=totalKinds-dropped,})end
task.wait(0.15)end
end
if dropped>0 then
state._alchemySnapAt=0
state._alchemyPouchBlockedUntil=0
end
return dropped,cands[1]end
local function findAlchemyCauldronPos()local okCS,cs=pcall(function()return game:GetService("CollectionService")end)
 local _,_,hrp=getChar()local curPos=hrp and hrp.Position or nil
if okCS and cs then local bestPos,bestD=nil,math.huge
for _,inst in ipairs(cs:GetTagged("AlchemyStation"))do
if inst:IsDescendantOf(workspace)then local p=inst:IsA("BasePart")and inst.Position
or(inst:IsA("Model")and inst:GetPivot().Position)if p then local d=curPos and(p-curPos).Magnitude or 0
if d<bestD then bestD=d;bestPos=p end
end
end
end
if bestPos then return bestPos end
end local cst=workspace:FindFirstChild("CauldronStation")if cst then local root=cst:FindFirstChild("Root")if root and root:IsA("BasePart")then return root.Position end local okP,cf=pcall(function()return cst:GetPivot()end)if okP and typeof(cf)=="CFrame"then return cf.Position end
end
if not isSectBaseServer()then
return Vector3.new(-1100,143.1,610)end
return nil
end
local function hasReadyAlchemyCauldronWork(forceCheck)if not R.AlchemyRequest or not state.autoAlchemy or not state.autoAlchemyRefine then return false end local st=getAlchemyStateCached(forceCheck==true,25)
 local ac=getAlchemyConfig()if not st or not ac then return false end local fn=st.furnaceNext
if type(fn)=="table"and(tonumber(st.stones)or 0)>=(tonumber(fn.stones)or math.huge)and(tonumber(st.herbs and st.herbs.LotusSeed)or 0)>=(tonumber(fn.seeds)or math.huge)then
return true
end local recId,isTrial,cnt=pickAlchemyRecipe(ac,st)if not recId then return false end
if not isTrial and os.clock()<(state._alchemyPouchBlockedUntil or 0)then return false end
if isTrial or forceCheck or state.alchemyOnlyMode then return true end local _,_,hrp=getChar()
 local cPos=findAlchemyCauldronPos()if hrp and cPos and(hrp.Position-cPos).Magnitude<=220 then
return cnt>=1
end
return cnt>=2
end
local function runAlchemyCauldronCycle(forceVisit)if not R.AlchemyRequest then return false end
if not forceVisit and(not state.autoAlchemy or not state.autoAlchemyRefine)then return false end
if not isSectBaseServer()and(isInTrialOrBreakthrough()or lp:GetAttribute("InFallenRift")==true)then return false end
if not forceVisit and os.clock()-(state.lastAlchemyCheck or 0)<35 then return false end local ac=getAlchemyConfig()
 local st=getAlchemyStateCached(true,0)if not ac or type(st)~="table"then
state.lastAlchemyCheck=os.clock()return false
end local fn=st.furnaceNext local canUpgradeFurnace=type(fn)=="table"and(tonumber(st.stones)or 0)>=(tonumber(fn.stones)or math.huge)and(tonumber(st.herbs and st.herbs.LotusSeed)or 0)>=(tonumber(fn.seeds)or math.huge)local firstRec,isFirstTrial,firstCnt=pickAlchemyRecipe(ac,st)local wantShelf=(state.autoAlchemyShelf==true)and((tonumber(st.alchemy and st.alchemy.level)or 1)>=10)local wantJadeShop=(state.autoAlchemyJadeShop==true)
if not forceVisit and not canUpgradeFurnace and not firstRec and not wantShelf and not wantJadeShop then
state.lastAlchemyCheck=os.clock()return false
end
if not forceVisit and not canUpgradeFurnace and not isFirstTrial and not state.alchemyOnlyMode and firstCnt<2 then local _,_,hrp0=getChar()local cPos0=findAlchemyCauldronPos()if not(hrp0 and cPos0 and(hrp0.Position-cPos0).Magnitude<=220)then
state.lastAlchemyCheck=os.clock()return false
end
end local cPos=findAlchemyCauldronPos()if not cPos then
state.lastAlchemyCheck=os.clock()return false
end local prevStatus=state.statusText local _,_,hrp=getChar()if not hrp or(hrp.Position-cPos).Magnitude>16 then
state.statusText="Alchemy: Traveling to Cauldron..."if isInSectBaseNow()then local gBr=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.walkSectBaseBridgeRoute
if gBr then
pcall(gBr,true,function()return not state.running or not state.autoQuest end)end local _,humC,hrpC=getChar()if humC and hrpC and(hrpC.Position-cPos).Magnitude>12 then
 local tWalk=os.clock()while state.running and state.autoQuest and isInSectBaseNow()and os.clock()-tWalk<6 do local _,h2,r2=getChar()if not h2 or not r2 or(r2.Position-cPos).Magnitude<=10 then break end
h2:MoveTo(cPos)task.wait(0.1)end
end
else
if isInSmithyNow()then pcall(ensureSmithyState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end local wallEx,groundEx=buildNavExcludes()local standPos=pickClearApproachPos(cPos,5.5,wallEx,groundEx,Vector3.new(0,0,1))if not travelTo(standPos,function()return not state.running or not state.autoQuest
or lp:GetAttribute("InFallenRift")==true
end)then
state.statusText=prevStatus
state.lastAlchemyCheck=os.clock()return false
end
if isFlyingNow()then pcall(ensureFlight,false)end
end
end
st=getAlchemyStateCached(true,0)if not st then
state.statusText=prevStatus
state.lastAlchemyCheck=os.clock()return false
end
if type(st.refining)=="table"and st.refining.session then
playAlchemyRefineSession(ac,st.refining,function()return not state.autoQuest end)st=getAlchemyStateCached(true,0)or st
end local didWork=false
if type(st.furnaceNext)=="table"and(tonumber(st.stones)or 0)>=(tonumber(st.furnaceNext.stones)or math.huge)and(tonumber(st.herbs and st.herbs.LotusSeed)or 0)>=(tonumber(st.furnaceNext.seeds)or math.huge)then local okU,uMsg=invokeAlchemy("Upgrade")if okU then
didWork=true
st=getAlchemyStateCached(true,0)or st
end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT","ALCHEMY_FURNACE",{ok=okU,tier=st.furnace,msg=(not okU)and tostring(uMsg or ""):sub(1,50)or nil})end
end
if ensureAlchemyPouchRoom(ac,st,4,false)>0 then
st=getAlchemyStateCached(true,0)or st
end local maxCrafts=(isSectBaseServer()or forceVisit)and 10 or 5
for _ =1,maxCrafts do
if not state.running or not state.autoQuest then break end
if not isSectBaseServer()and lp:GetAttribute("InFallenRift")==true then break end
if ensureAlchemyPouchRoom(ac,st,2,false)>0 then
st=getAlchemyStateCached(true,0)or st
end local recId,isTrial=pickAlchemyRecipe(ac,st)if not recId then break end local rT0=os.clock()local okB,bMsg,sess=invokeAlchemy("Begin",recId)local beginAnchor=os.clock()local beginRttMs=math.floor((beginAnchor-rT0)*1000)if not okB or type(sess)~="table"then local msgLow=tostring(bMsg or ""):lower()if msgLow:find("satchel",1,true)or msgLow:find("full",1,true)or msgLow:find("80",1,true)then
state._alchemyPouchBlockedUntil=os.clock()+180
end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT","ALCHEMY_REFINE",{recipe=recId,trial=isTrial,ok=false,msg=tostring(bMsg or ""):sub(1,60)})end
break
end local okPlay,res,pErr,pStats=playAlchemyRefineSession(ac,sess,function()return not state.autoQuest or(not isSectBaseServer()and lp:GetAttribute("InFallenRift")==true)end,beginAnchor,beginAnchor-rT0)if okPlay then didWork=true end local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then
pcall(gD,"ACT",isTrial and "ALCHEMY_TRIAL"or "ALCHEMY_REFINE",{recipe=recId,ok=okPlay,purity=type(res)=="table"and res.purity or nil,quality=type(res)=="table"and res.quality or nil,won=type(res)=="table"and type(res.trial)=="table"and res.trial.won or nil,perf=pStats and pStats.perf or nil,good=pStats and pStats.good or nil,miss=pStats and pStats.miss or nil,missInfo=pStats and pStats.missInfo or nil,fireSc=pStats and pStats.fireSc or nil,
maxRttMs=math.max(beginRttMs,(pStats and pStats.maxRttMs)or 0),sec=math.floor((os.clock()-rT0)*100)/100,err=pErr,})end
task.wait(0.25)st=getAlchemyStateCached(true,0)if not st then break end
end
if state.autoAlchemyJadeShop==true and st.starter~=true then local starterJade=tonumber(ac.Shop and ac.Shop.Starter and ac.Shop.Starter.jade)or 75
if(tonumber(st.jade)or 0)>=starterJade then local okSt=invokeAlchemy("BuyStarter")if okSt then
didWork=true
st=getAlchemyStateCached(true,0)or st
end
end
end
if state.autoAlchemyShelf==true then local lv=tonumber(st.alchemy and st.alchemy.level)or 1
if lv>=10 and type(ac.Shelf)=="table"then local topG=math.min(14,lv)local sh=ac.Shelf[topG]if sh and(tonumber(st.jade)or 0)>=(tonumber(sh.jade)or math.huge)then local hasShelf=false
for _,p in ipairs(collectAlchemyPillEntries(st.pills))do
if p.recipe==("S"..topG)or tostring(p.key or ""):find("S"..topG,1,true)then
hasShelf=true;break
end
end
if not hasShelf then local okSh=invokeAlchemy("BuyPill",topG)if okSh then
didWork=true
st=getAlchemyStateCached(true,0)or st
end
end
end
end
end
state.statusText=prevStatus
state.lastAlchemyCheck=os.clock()return didWork
end
local function pickBestPlantableSeed(ac,st,minGrade,growingCounts)if not ac or type(st)~="table"or type(st.seeds)~="table"then return nil end local floorG=tonumber(minGrade)or 1
 local lv=math.max(1,tonumber(st.alchemy and st.alchemy.level)or 1)local herbs=type(st.herbs)=="table"and st.herbs or{}local growing=growingCounts
if type(growing)~="table"then
growing={}local g=type(st.garden)=="table"and st.garden or nil local plots=type(g and g.plots)=="table"and g.plots or{}local unlocked=tonumber(g and g.unlocked)or 0 local nowSrv=workspace:GetServerTimeNow()for idx =1,unlocked do local p=plots[idx]or plots[tostring(idx)]if type(p)=="table"and p.open~=false then local hId=p.herb or p.seed or p.crop or p.id
if hId then local rem=tonumber(p.left)or tonumber(p.remaining)local isReady=(p.ready==true)or(rem~=nil and rem<=0)or(tonumber(p.readyAt)~=nil and tonumber(p.readyAt)<=nowSrv)if not isReady then
growing[hId]=(growing[hId]or 0)+1
end
end
end
end
end local neededSet={}local trialNeed={}local recById=ac.RecipeById
if type(recById)=="table"then
for _,pfx in ipairs({"B","Q","P","D"})do local rec=recById[pfx..lv]if type(rec)=="table"and type(rec.cost)=="table"then
for hId,amt in pairs(rec.cost)do local n=tonumber(amt)or 0
if n>0 and ac.HerbById and ac.HerbById[hId]and(type(ac.plantable)~="function"or ac.plantable(hId))then
neededSet[hId]=true
if pfx=="B"and st.alchemy and st.alchemy.ready==true then
trialNeed[hId]=n
end
end
end
end
end
end local bestId,bestUrgent,bestNeeded,bestGrade,bestEff,bestCnt=nil,false,false,-1,math.huge,-1
for seedId,cnt in pairs(st.seeds)do local sCnt=tonumber(cnt)or 0
if sCnt>0 and(type(ac.plantable)~="function"or ac.plantable(seedId))then local h=ac.HerbById and ac.HerbById[seedId]local g=(h and tonumber(h.grade))or 1
if g>=floorG then local isNeeded=(neededSet[seedId]==true)local eff=(tonumber(herbs[seedId])or 0)+(tonumber(growing[seedId])or 0)*8 local isUrgent=(trialNeed[seedId]~=nil)and(eff<trialNeed[seedId])local better=false
if not bestId then
better=true
elseif isUrgent~=bestUrgent then
better=isUrgent
elseif isNeeded~=bestNeeded then
better=isNeeded
elseif isNeeded then
if eff~=bestEff then
better=eff<bestEff
elseif g~=bestGrade then
better=g>bestGrade
elseif sCnt~=bestCnt then
better=sCnt>bestCnt
else
better=tostring(seedId)<tostring(bestId)end
else
if g~=bestGrade then
better=g>bestGrade
elseif eff~=bestEff then
better=eff<bestEff
elseif sCnt~=bestCnt then
better=sCnt>bestCnt
else
better=tostring(seedId)<tostring(bestId)end
end
if better then
bestId,bestUrgent,bestNeeded,bestGrade,bestEff,bestCnt=seedId,isUrgent,isNeeded,g,eff,sCnt
end
end
end
end
return bestId
end
local function hasPendingGardenWork(st,forceCheck)if not R.AlchemyRequest or not state.autoAlchemy or not state.autoAlchemyGarden then return false end local ac=getAlchemyConfig()st=st or getAlchemyStateCached(forceCheck==true,25)
 local g=type(st)=="table"and st.garden or nil
if not ac or type(g)~="table"or g.member~=true then return false end local gCfg=ac.Tuning and ac.Tuning.Garden or{}if state.autoAlchemyGardenMerit==true then
 local curLv=tonumber(g.level)or 0 local nextLv=(gCfg.Levels or{})[curLv+1]if nextLv and(tonumber(g.merit)or 0)>=(tonumber(nextLv.merit)or math.huge)then return true end local extras=gCfg.Extras or{}for _,exId in ipairs({"Scarecrow","Well"})do
 local ex=extras[exId]if ex and not(type(g.extras)=="table"and g.extras[exId]==true)and curLv>=(tonumber(ex.level)or 1)and(tonumber(g.merit)or 0)>=(tonumber(ex.merit)or math.huge)then
return true
end
end
end local lv=math.max(1,tonumber(st.alchemy and st.alchemy.level)or 1)local unlocked=tonumber(g.unlocked)or 0 local reserveSlots=(lv>=10)and unlocked or((lv>=4 and unlocked>=4)and((unlocked>=6)and 2 or 1)or 0)local usefulMinGrade=(lv>=10)and 10 or math.max(1,lv-2)local plots=type(g.plots)=="table"and g.plots or{}local hasWell=type(g.extras)=="table"and g.extras.Well==true local nowSrv=workspace:GetServerTimeNow()
 local hasHighSeed=pickBestPlantableSeed(ac,st,usefulMinGrade)~=nil local hasAnySeed=hasHighSeed or(pickBestPlantableSeed(ac,st,1)~=nil)local growingCnt,emptyCnt=0,0
for idx =1,unlocked do local p=plots[idx]or plots[tostring(idx)]if type(p)~="table"or p.open~=false then local hasCrop=type(p)=="table"and(p.herb~=nil or p.seed~=nil or p.crop~=nil or p.id~=nil)if not hasCrop then
emptyCnt+=1
else local rem=tonumber(p.left)or tonumber(p.remaining)local isReady=(p.ready==true)or(rem~=nil and rem<=0)or(tonumber(p.readyAt)~=nil and tonumber(p.readyAt)<=nowSrv)if isReady then return true end
if not hasWell and p.watered~=true then return true end
growingCnt+=1
end
end
end
if emptyCnt>0 and(hasHighSeed or(hasAnySeed and emptyCnt>reserveSlots))then
return true
end
if state.autoAlchemyGardenDew==true and growingCnt>0 and(tonumber(g.dewLeft)or 0)>0 then
return true
end
return false
end
local function getSectBaseRootPos()local sw=workspace:FindFirstChild("SectWorld")local sbId=tostring(lp:GetAttribute("InSectBase")or lp:GetAttribute("SectId")or "")if sw and sbId~=""then local sb=sw:FindFirstChild("SectBase_"..sbId)local rt=sb and sb:FindFirstChild("Root")if rt and rt:IsA("BasePart")then return rt.Position end
end local ev=findSectBaseExitVeilPos()return Vector3.new(ev.X,ev.Y-6.6,ev.Z-96)end
local function walkSectBaseBridgeRoute(toHerbIsle,stopCond)if not isInSectBaseNow()then return false end local r=getSectBaseRootPos()
 local _,_,hrp0=getChar()if not hrp0 then return false end
if not toHerbIsle and not(hrp0.Position.X<r.X-50 and hrp0.Position.Z<r.Z-50)then
return true
end
if toHerbIsle and(hrp0.Position.X<r.X-150 and hrp0.Position.Z<r.Z-150)then
return true
end local pts=toHerbIsle and{r+Vector3.new(0,3,66),r+Vector3.new(4,3,30),r+Vector3.new(-16,3,12),r+Vector3.new(-32,3,-32),r+Vector3.new(-56.6,3,-56.6),r+Vector3.new(-103.3,3,-103.3),r+Vector3.new(-135.1,3,-135.1),r+Vector3.new(-164.8,3,-164.8),r+Vector3.new(-178,3,-178),}or{r+Vector3.new(-164.8,3,-164.8),r+Vector3.new(-135.1,3,-135.1),r+Vector3.new(-103.3,3,-103.3),r+Vector3.new(-56.6,3,-56.6),r+Vector3.new(-32,3,-32),r+Vector3.new(-16,3,12),
r+Vector3.new(4,3,30),r+Vector3.new(0,3,66),}state.statusText=toHerbIsle and "SectBase: Crossing Bridge to HerbIsle..."or "SectBase: Crossing HerbIsle Bridge to Gate..."if isFlyingNow()then pcall(ensureFlight,false)end local startIdx,bestD=1,math.huge
for i,p in ipairs(pts)do local d=Vector2.new(hrp0.Position.X-p.X,hrp0.Position.Z-p.Z).Magnitude
if d<bestD then bestD=d;startIdx=i end
end local sideSign=1
for i =startIdx,#pts do local wp=pts[i]local tWp=os.clock()local lastP,stillAt=nil,tWp local sidestepPt,sidestepUntil=nil,0
while state.running and isInSectBaseNow()and os.clock()-tWp<12 do
if stopCond and stopCond()then return false end
touchLoopBeat()local _,hum,hrp=getChar()if not hum or not hrp or hum.Health<=0 then task.wait(0.2);continue end local nowS=os.clock()local d=Vector2.new(hrp.Position.X-wp.X,hrp.Position.Z-wp.Z).Magnitude
if d<=7.5 then break end
if not lastP or(hrp.Position-lastP).Magnitude>=1.8 then
lastP=hrp.Position;stillAt=nowS
elseif nowS-stillAt>=0.9 then
sideSign=-sideSign local fwd=Vector3.new(wp.X-hrp.Position.X,0,wp.Z-hrp.Position.Z)fwd=fwd.Magnitude>0.1 and fwd.Unit or Vector3.new(1,0,0)local rt=Vector3.new(-fwd.Z,0,fwd.X)*sideSign
sidestepPt=hrp.Position+rt*10-fwd*4
sidestepUntil=nowS+0.65
hum.Jump=true
stillAt=nowS
end
hum.WalkSpeed=math.max(hum.WalkSpeed,42)if sidestepPt and nowS<sidestepUntil then
hum:MoveTo(sidestepPt)else
sidestepPt=nil
hum:MoveTo(wp)end
task.wait(0.1)end
end
return true
end
local function enterInServerSectBase(stopCond)if isInSectBaseNow()then return true end
if isSectBaseServer()or not R.SectRequest then return false end local sectId=lp:GetAttribute("SectId")if not sectId or sectId==""then return false end local sw=workspace:FindFirstChild("SectWorld")if not sw then return false end
if lp:GetAttribute("InFallenRift")==true then return false end
if isInSmithyNow()then pcall(ensureSmithyState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end
if isFlyingNow()then pcall(ensureFlight,false)end
pcall(leaveStation)do local _,humPre,hrpPre=getChar()if humPre then pcall(function()humPre:UnequipTools()end)end
if hrpPre and hrpPre.Anchored then pcall(unstickAnchor,humPre,hrpPre)end
end local function findGateVeil()local tg=sw:FindFirstChild("TokenGate_"..tostring(lp.UserId))local tv=tg and tg:FindFirstChild("Veil")if tv and tv:IsA("BasePart")then return tv,true end local mg=sw:FindFirstChild("MountainGate_"..tostring(sectId))
 local mv=mg and mg:FindFirstChild("Veil")if mv and mv:IsA("BasePart")then return mv,false end
return nil,false
end local veil,isToken=findGateVeil()local nowSrv=workspace:GetServerTimeNow()local tokReady=tonumber(lp:GetAttribute("SectTokenReady"))or 0
if not isToken and nowSrv>=tokReady then local _,_,hrp0=getChar()if hrp0 then local okT,resT=safeInvoke(R.SectRequest,5.5,"token")if okT and type(resT)=="table"and resT.ok then local w0=os.clock()while os.clock()-w0<2.5 do
veil,isToken=findGateVeil()if isToken and veil then break end
task.wait(0.1)end
end
end
end
if not veil then return false end local prevStatus=state.statusText
state.statusText=isToken and "Sect Base: Stepping into Sect Token Gate..."or "Sect Base: Flying to Sect Mountain Gate..."local vPos=veil.Position local _,_,hrpCur=getChar()if hrpCur and(hrpCur.Position-vPos).Magnitude>22 then local appDir=(hrpCur.Position-vPos)appDir=Vector3.new(appDir.X,0,appDir.Z)appDir=appDir.Magnitude>0.1 and appDir.Unit or veil.CFrame.LookVector local appPos=vPos+appDir*16 local arrived=travelTo(appPos,function()
return not state.running or not state.autoQuest or isInSectBaseNow()or(stopCond and stopCond())or not veil.Parent
end)if isInSectBaseNow()then
state.statusText=prevStatus
return true
end
if not arrived or not veil.Parent then
state.statusText=prevStatus
return false
end
end
if isFlyingNow()then pcall(ensureFlight,false)end local tEnter=os.clock()local lastGoAt=0
while state.running and not isInSectBaseNow()and os.clock()-tEnter<10.0 do
if stopCond and stopCond()then break end
if not veil or not veil.Parent then break end
touchLoopBeat()local _,hum,hrp=getChar()if hum and hrp then local toVeil=veil.Position-hrp.Position local flatDist=Vector2.new(toVeil.X,toVeil.Z).Magnitude
if flatDist>2.5 then
hum:MoveTo(veil.Position)else local dir=veil.CFrame.LookVector local off=((math.floor((os.clock()-tEnter)*2)%2)==0)and(dir*4.5)or(-dir*4.5)hum:MoveTo(veil.Position+off)end
end local sgc=lp:FindFirstChild("PlayerGui")and lp.PlayerGui:FindFirstChild("SectGateChoice")local choiceOpen=sgc and sgc.Enabled==true
if(choiceOpen or(os.clock()-tEnter>=0.7))and(os.clock()-lastGoAt>=0.8)then
lastGoAt=os.clock()local okG,resG=safeInvoke(R.SectRequest,5.5,"gateGo","server")if sgc and sgc.Enabled then pcall(function()sgc.Enabled=false end)end
if okG and type(resG)=="table"and resG.ok then local wIn=os.clock()while not isInSectBaseNow()and os.clock()-wIn<3.5 do
task.wait(0.1)end
if isInSectBaseNow()then break end
end
end
task.wait(0.12)end
state.statusText=prevStatus
return isInSectBaseNow()end
local function runAlchemyGardenCycle(forceRun)if not R.AlchemyRequest then return false end
if not forceRun and(not state.autoAlchemy or not state.autoAlchemyGarden)then return false end
if not forceRun and os.clock()-(state.lastAlchemyGardenCheck or 0)<25 then return false end local ac=getAlchemyConfig()
 local st=getAlchemyStateCached(true,0)local g=type(st)=="table"and st.garden or nil
if not ac or type(g)~="table"or g.atBase~=true then
state.lastAlchemyGardenCheck=os.clock()return false
end local gCfg=ac.Tuning and ac.Tuning.Garden or{}local raised,harvested,planted,watered,dewed=0,0,0,0,0
if state.autoAlchemyGardenMerit==true then local levels=gCfg.Levels or{}for _ =1,5 do local curLv=tonumber(g.level)or 0 local nextLv=levels[curLv+1]if not nextLv or(tonumber(g.merit)or 0)<(tonumber(nextLv.merit)or math.huge)then break end local okR=invokeAlchemy("Raise",curLv+1)if not okR then break end
raised+=1
task.wait(0.25)st=getAlchemyStateCached(true,0)g=st and st.garden or g
end local extras=gCfg.Extras or{}for _,exId in ipairs({"Scarecrow","Well"})do local ex=extras[exId]local ownedEx=type(g.extras)=="table"and g.extras[exId]==true
if ex and not ownedEx and(tonumber(g.level)or 0)>=(tonumber(ex.level)or 1)and(tonumber(g.merit)or 0)>=(tonumber(ex.merit)or math.huge)then local okE=invokeAlchemy("BuyExtra",exId)if okE then
raised+=1
task.wait(0.25)st=getAlchemyStateCached(true,0)g=st and st.garden or g
end
end
end
end local plantedMix={}for _pass =1,10 do
if not state.running then break end local passAct=0 local unlocked=tonumber(g.unlocked)or 0 local plots=type(g.plots)=="table"and g.plots or{}local hasWell=type(g.extras)=="table"and g.extras.Well==true local nowSrv=workspace:GetServerTimeNow()local growingList={}local growingCounts={}local lvG=math.max(1,tonumber(st.alchemy and st.alchemy.level)or 1)
 local reserveSlots=(lvG>=10)and unlocked or((lvG>=4 and unlocked>=4)and((unlocked>=6)and 2 or 1)or 0)local usefulMinGrade=(lvG>=10)and 10 or math.max(1,lvG-2)local emptyRemaining=0
for idx0 =1,unlocked do local p0=plots[idx0]or plots[tostring(idx0)]if type(p0)~="table"or p0.open~=false then local h0=type(p0)=="table"and(p0.herb or p0.seed or p0.crop or p0.id)or nil
if not h0 then
emptyRemaining+=1
else local r0=tonumber(p0.left)or tonumber(p0.remaining)if(p0.ready==true)or(r0~=nil and r0<=0)or(tonumber(p0.readyAt)~=nil and tonumber(p0.readyAt)<=nowSrv)then
emptyRemaining+=1
else
growingCounts[h0]=(growingCounts[h0]or 0)+1
end
end
end
end
for idx =1,unlocked do local p=plots[idx]or plots[tostring(idx)]if type(p)=="table"and p.open==false then continue end local hasCrop=type(p)=="table"and(p.herb~=nil or p.seed~=nil or p.crop~=nil or p.id~=nil)if hasCrop then local rem=tonumber(p.left)or tonumber(p.remaining)local isReady=(p.ready==true)or(rem~=nil and rem<=0)or(tonumber(p.readyAt)~=nil and tonumber(p.readyAt)<=nowSrv)if isReady then local okH=invokeAlchemy("Harvest",idx)
if okH then
harvested+=1
passAct+=1
hasCrop=false
task.wait(0.2)st=getAlchemyStateCached(true,0)or st
g=st.garden or g
plots=type(g.plots)=="table"and g.plots or plots
end
end
end
if not hasCrop then local seedId=pickBestPlantableSeed(ac,st,usefulMinGrade,growingCounts)if not seedId and emptyRemaining>reserveSlots then
seedId=pickBestPlantableSeed(ac,st,1,growingCounts)end
if seedId then local okPl=invokeAlchemy("Plant",idx,seedId)if okPl then
planted+=1
passAct+=1
emptyRemaining=math.max(0,emptyRemaining-1)hasCrop=true
growingCounts[seedId]=(growingCounts[seedId]or 0)+1
plantedMix[seedId]=(plantedMix[seedId]or 0)+1
if type(st.seeds)=="table"then
st.seeds[seedId]=math.max(0,(tonumber(st.seeds[seedId])or 1)-1)end
task.wait(0.2)if not hasWell then local okW=invokeAlchemy("Water",idx)if okW then watered+=1;passAct+=1;task.wait(0.15)end
end local h=ac.HerbById and ac.HerbById[seedId]table.insert(growingList,{idx=idx,grade=(h and h.grade)or 1})end
end
else
if not hasWell and p.watered~=true then local okW=invokeAlchemy("Water",idx)if okW then watered+=1;passAct+=1;task.wait(0.15)end
end local hId=p.herb or p.seed or p.crop or p.id local h=hId and ac.HerbById and ac.HerbById[hId]table.insert(growingList,{idx=idx,grade=(h and h.grade)or 1})end
end local dewLeft=(state.autoAlchemyGardenDew==true)and(tonumber(g.dewLeft)or 0)or 0
if dewLeft>0 and #growingList>0 then
table.sort(growingList,function(a,b)return a.grade>b.grade end)for _,gPlot in ipairs(growingList)do
if dewLeft<=0 then break end local okDew=invokeAlchemy("Dew",gPlot.idx)if okDew then
dewed+=1
passAct+=1
dewLeft-=1
task.wait(0.22)end
end
end
if passAct==0 then break end
st=getAlchemyStateCached(true,0)g=type(st)=="table"and st.garden or nil
if not g or g.atBase~=true then break end
end
state._alchemySnapAt=0
state.lastAlchemyGardenCheck=os.clock()if raised+harvested+planted+watered+dewed>0 then local gD=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.diagLog
if gD then local seedParts={}for kS,nS in pairs(plantedMix)do
table.insert(seedParts,tostring(kS).."x"..tostring(nS))end
table.sort(seedParts)pcall(gD,"ACT","ALCHEMY_GARDEN",{raised=raised,harvested=harvested,planted=planted,watered=watered,dewed=dewed,seeds=(#seedParts>0)and table.concat(seedParts,",")or nil,})end
return true
end
return false
end
local function visitSectBaseForGardenAndCauldron(forceVisit)if isSectBaseServer()then local didG=runAlchemyGardenCycle(forceVisit==true)local didC=runAlchemyCauldronCycle(forceVisit==true)return didG or didC
end
if not forceVisit and not hasPendingGardenWork(nil,false)then return false end
if not forceVisit and os.clock()-(state.lastAlchemyGardenCheck or 0)<30 then return false end
if not isInSectBaseNow()then
if not enterInServerSectBase(function()return not state.autoQuest end)then
state.lastAlchemyGardenCheck=os.clock()return false
end
end local didG=runAlchemyGardenCycle(true)local gEx=getgenv and getgenv().__TocEnv and getgenv().__TocEnv.ensureSectBaseExit
if gEx and isInSectBaseNow()then
pcall(gEx,function()return not state.running or not state.autoQuest end)end
return didG
end
local function pickBestAlchemyPillForStat(statType,minMult)if not R.AlchemyRequest or not state.autoAlchemyUsePills then return nil end local ac=getAlchemyConfig()
 local st=getAlchemyStateCached(false,25)if not ac or type(st)~="table"or type(st.pills)~="table"then return nil end local best,bestMult=nil,tonumber(minMult)or 0
for _,p in ipairs(collectAlchemyPillEntries(st.pills))do
if type(p)=="table"and type(p.key)=="string"then local cnt=tonumber(p.count)or tonumber(p.n)or 1
if cnt>0 then local rId,qual,traits=p.recipe,tonumber(p.quality),p.traits
if(not rId or not qual)and type(ac.parseKey)=="function"then local okK,pr,pq,pt=pcall(ac.parseKey,p.key)if okK and pr then
rId=rId or pr
qual=qual or tonumber(pq)traits=traits or pt
end
end
if rId and type(ac.effect)=="function"then local okE,eff=pcall(ac.effect,rId,qual or 4,traits or "")if okE and type(eff)=="table"then local lane=tostring(eff.lane or "")local matches=(statType==nil)or(lane=="Both")or(lane==statType)local m=tonumber(eff.mult)or 0
if matches and m>bestMult then
bestMult=m
best={key=p.key,recipe=rId,mult=m,seconds=tonumber(eff.seconds)or 600,lane=lane}end
end
end
end
end
end
return best
end
local function runSectBaseSoloStep()state.questText="Sect Base Solo Mode (Update 2)"state.objText="Spirit Field + Herb Isle + Sect Cauldron"pcall(redeemKnownCodes,false)pcall(runAlchemyGardenCycle,false)if gatherNearbyAlchemyHerbs(true,false)then
task.wait(0.25)return
end
if runAlchemyCauldronCycle(false)then
task.wait(0.25)return
end local st=getAlchemyStateCached(false,25)local lv=tonumber(st and st.alchemy and st.alchemy.level)or 1 local gPlots=tonumber(st and st.garden and st.garden.unlocked)or 0 local gLv=tonumber(st and st.garden and st.garden.level)or 0
state.statusText=string.format("Sect Base Solo: Alch Lv.%d/14 | Garden Lv.%d (%d plots) | Waiting Herb Isle...",lv,gLv,gPlots)task.wait(1.5)end
local function needsAlchemyBossHunt(st,ac)if not isAlchemyAutoBossHuntActive()then return false,false,nil end
return true,true,"5 Great Alchemy Bosses (Essence/G10-14 Seeds)"end
local function runAlchemyFocusStep()state.questText="Alchemy Focus Mode (Rank 1->14)"state.objText="Wild Herbs + Garden + Boss Supplies -> Perfect Refine"pcall(rescueIfUnderground,nil)local gE=getgenv and getgenv().__TocEnv
if lp:GetAttribute("SoulProjected")==true and gE and gE.returnSoulToBody then
pcall(gE.returnSoulToBody,nil)end
if lp:GetAttribute("InFallenRift")==true and gE and gE.leaveFallenRiftNow then
pcall(gE.leaveFallenRiftNow,false)task.wait(0.4)return
end
if isInSmithyNow()then pcall(ensureSmithyState,false)end
if isInCaveNow()then pcall(ensureCaveState,false)end
if state.autoAlchemyGarden and hasPendingGardenWork(nil,false)then
if visitSectBaseForGardenAndCauldron(false)then
task.wait(0.2)return
end
end local st0=getAlchemyStateCached(false,20)local ac=getAlchemyConfig()local dailyG=tonumber(st0 and st0.daily and st0.daily.gathers)or 0 local hardCap=tonumber(ac and ac.Tuning and ac.Tuning.Gather and ac.Tuning.Gather.HardCap)or 300 local wildOn=isWildHerbGatherEnabledNow(st0)if wildOn and dailyG<hardCap and findNearestAlchemyHerb(420)~=nil then
if gatherNearbyAlchemyHerbs(false,true)then
task.wait(0.15)return
end
end
if hasReadyAlchemyCauldronWork(true)then
if runAlchemyCauldronCycle(true)then
task.wait(0.2)return
end
end local wantBoss,hiOnly,bossReason=needsAlchemyBossHunt(st0,ac)if wantBoss and gE and gE.huntOpBossDrops and os.clock()-(state.lastAlchemyBossCheck or 0)>=25 then
state.lastAlchemyBossCheck=os.clock()state.statusText="Alchemy Focus: Hunting "..tostring(bossReason or "Bosses").."..."state._alchemyBossForce="Great"local okH,killed=pcall(gE.huntOpBossDrops,true,false)state._alchemyBossForce=nil
if okH and killed==true then
state._alchemySnapAt=0
task.wait(0.25)return
end
end local _,hmA,hrpA=getChar()local curPos=hrpA and hrpA.Position or nil local inVilSafe=curPos~=nil and curPos.X>=-1218 and curPos.X<=-1052 and curPos.Z>=510 and curPos.Z<=685 local tooFarFromCauldron=curPos~=nil and(curPos-Vector3.new(-1100,143.1,610)).Magnitude>375
if curPos and(inVilSafe or tooFarFromCauldron)then
state.statusText="Alchemy Focus: Moving to Wild Meadow (Outside Safezone)..."pcall(travelTo,Vector3.new(-1100,134,780),function()if not state.running or not state.autoQuest or not state.alchemyOnlyMode then return true end
if not wildOn or dailyG>=hardCap then return false end local _,_,rCur=getChar()if rCur and(rCur.Position-Vector3.new(-1100,143.1,610)).Magnitude<=460 then
return findNearestAlchemyHerb(380)~=nil
end
return false
end)return
end
if isFlyingNow()then pcall(ensureFlight,false)end
if not isActivelyTraining()and hmA then local cA=lp.Character local toolA=cA and(cA:FindFirstChild("Qi Gathering")or lp.Backpack:FindFirstChild("Qi Gathering"))if toolA then
if toolA.Parent~=cA then pcall(function()hmA:EquipTool(toolA)end)end
pcall(function()toolA:Activate()end)end
end local st=getAlchemyStateCached(false,25)local aLv=tonumber(st and st.alchemy and st.alchemy.level)or 1 local aInto=tonumber(st and st.alchemy and st.alchemy.into)or 0 local aNeed=tonumber(st and st.alchemy and st.alchemy.need)or 0 local hLv=tonumber(st and st.herbalism and st.herbalism.level)or 1 local dG=tonumber(st and st.daily and st.daily.gathers)or dailyG
state.statusText=string.format("Alchemy Focus: Rank %d/14 (%d/%d) | Herb Lv.%d | Today %d/%d | Waiting Wild Herb...",aLv,aInto,aNeed,hLv,dG,hardCap)task.wait(0.6)end
local function isAlchemyDailyCappedIdle()local stA=getAlchemyStateCached(false,25)local ac=getAlchemyConfig()local dailyG=tonumber(stA and stA.daily and stA.daily.gathers)or 0 local hardCap=tonumber(ac and ac.Tuning and ac.Tuning.Gather and ac.Tuning.Gather.HardCap)or 300
if isWildHerbGatherEnabledNow(stA)and dailyG<hardCap then return false end
if state.autoAlchemyGarden and hasPendingGardenWork(nil,false)then return false end
if hasReadyAlchemyCauldronWork(true)then return false end
return true
end
local function patchWorldReadyClient()local rs=game:GetService("ReplicatedStorage")local mods=rs:FindFirstChild("Modules")local wrMs=mods and mods:FindFirstChild("WorldReady")if not wrMs then return false end local okR,wr=pcall(require,wrMs)if not okR or type(wr)~="table"or type(wr.wait)~="function"then return false end
if wr._tocPatchVer==2 then return true end
wr._origWait=wr._origWait or wr.wait local dirs={Vector3.new(1,0,0),Vector3.new(-1,0,0),Vector3.new(0,0,1),Vector3.new(0,0,-1)}local function supported(pos,rp,depth,spread,allowWater)local function floor(pt)local hit=workspace:Raycast(pt+Vector3.new(0,2,0),Vector3.new(0,-1,0)*(depth+2),rp)if hit and hit.Normal.Y>=0.35 then
if hit.Material==Enum.Material.Water then return allowWater end local inst=hit.Instance
if hit.Position.Y<pt.Y then
return inst==workspace.Terrain or inst.Anchored
end
end
return false
end
if not floor(pos)then return false end local cnt=0
for _,d in ipairs(dirs)do
if floor(pos+d*spread)then
cnt=cnt+1
if cnt>=2 then return true end
end
end
return false
end
wr.wait=function(a1)local opts=(type(a1)=="table")and a1 or{}local t0=os.clock()local char=lp.Character local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude
rp.RespectCanCollide=true
rp.IgnoreWater=(opts.dry==true)local travel=opts.travel local ownScr=nil local shown=false local okOut=false local lastTarget=nil local targetStart=t0 local groundSince=nil local lim=opts.limit or wr.CAP or 60 local gFor=wr.GROUND_FOR or 0.4 local sAfter=wr.SCREEN_AFTER or 0.8
while true do local now=os.clock()local el=now-t0
if el>=lim or lp.Character~=char then break end
if opts.cancelled and opts.cancelled()then break end local hrp=char and char:FindFirstChild("HumanoidRootPart")if not hrp then break end local target=opts.target or hrp.Position
if not lastTarget or(target-lastTarget).Magnitude>16 then
lastTarget=target
targetStart=now
groundSince=nil
end local near=(not opts.target)or(hrp.Position-target).Magnitude<=8
if not near and not opts.strict and not travel and el>=1.5 then
okOut=true
break
end
rp.FilterDescendantsInstances={char}rp.CollisionGroup=hrp.CollisionGroup local age=now-targetStart local spread=(age<1.5)and 5 or 0.8 local okG=near and supported(target,rp,opts.depth or 14,spread,not opts.dry)if near and not okG and not opts.strict and age>=5 then
okG=supported(target,rp,512,1,true)end
if okG then
groundSince=groundSince or now
if now-groundSince>=gFor then
okOut=true
break
end
else
groundSince=nil
end
if not travel and not shown and opts.screen~=false and el>=sAfter then
shown=true local tsM=mods:FindFirstChild("TravelScreen")local okT,tsT=pcall(function()return tsM and require(tsM)end)if okT and type(tsT)=="table"and type(tsT.show)=="function"then
 local okS,scr=pcall(tsT.show,{status=opts.status or "Returning"})ownScr=okS and scr or nil
end
end local scr=travel or ownScr
if scr and type(scr.setProgress)=="function"then
pcall(scr.setProgress,scr,okG and 0.9 or 0.65)end
task.wait(0.08)end
if ownScr then
pcall(ownScr.setProgress,ownScr,1)task.spawn(function()pcall(ownScr.finish,ownScr)end)end
return okOut
end
wr._tocPatchVer=2
return true
end
pcall(patchWorldReadyClient)
E.ensureAlchemyPouchRoom,E.enterInServerSectBase,E.findNearestAlchemyHerb,E.gatherNearbyAlchemyHerbs,E.getAlchemyConfig,E.getAlchemyStateCached,E.hasPendingGardenWork,E.hasReadyAlchemyCauldronWork=ensureAlchemyPouchRoom,enterInServerSectBase,findNearestAlchemyHerb,gatherNearbyAlchemyHerbs,getAlchemyConfig,getAlchemyStateCached,hasPendingGardenWork,hasReadyAlchemyCauldronWork
E.invokeAlchemy,E.isAlchemyDailyCappedIdle,E.isWildHerbGatherEnabledNow,E.needsAlchemyBossHunt,E.pickAlchemyRecipe,E.pickBestAlchemyPillForStat,E.pickBestPlantableSeed,E.playAlchemyRefineSession=invokeAlchemy,isAlchemyDailyCappedIdle,isWildHerbGatherEnabledNow,needsAlchemyBossHunt,pickAlchemyRecipe,pickBestAlchemyPillForStat,pickBestPlantableSeed,playAlchemyRefineSession
E.redeemKnownCodes,E.runAlchemyCauldronCycle,E.runAlchemyFocusStep,E.runAlchemyGardenCycle,E.runSectBaseSoloStep,E.solveAlchemyFirePresses,E.visitSectBaseForGardenAndCauldron,E.walkSectBaseBridgeRoute=redeemKnownCodes,runAlchemyCauldronCycle,runAlchemyFocusStep,runAlchemyGardenCycle,runSectBaseSoloStep,solveAlchemyFirePresses,visitSectBaseForGardenAndCauldron,walkSectBaseBridgeRoute
