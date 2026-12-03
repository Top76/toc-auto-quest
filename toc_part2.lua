local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local HttpService,Players,ReplicatedStorage=game:GetService("HttpService"),game:GetService("Players"),game:GetService("ReplicatedStorage")
local R,Remotes,SEA_Y,buildNavExcludes,clearFlightAttrs,ensureFlight,getChar,getDangerMobs,getFlightSkillId,isCavePos=E.R,E.Remotes,E.SEA_Y,E.buildNavExcludes,E.clearFlightAttrs,E.ensureFlight,E.getChar,E.getDangerMobs,E.getFlightSkillId,E.isCavePos
local isCrawlZonePos,isFlightBusyOrResidual,isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,isInsideSectHall,lp,rayCeiling,rayCollidable,rayFloor=E.isCrawlZonePos,E.isFlightBusyOrResidual,E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.isInsideSectHall,E.lp,E.rayCeiling,E.rayCollidable,E.rayFloor
local safeInvoke,scanBestDirection,setFlightBKey,setFlightWKey,sphereCollidable,state,syncAutoPausePills,touchLoopBeat=E.safeInvoke,E.scanBestDirection,E.setFlightBKey,E.setFlightWKey,E.sphereCollidable,E.state,E.syncAutoPausePills,E.touchLoopBeat
local GROTTO_NODES = {
arch        = Vector3.new(-24090, 606, -2),
altar       = Vector3.new(-23992, 602, 12),
entE        = Vector3.new(-23964, 601, 12),
galW        = Vector3.new(-23824, 601, 12),
galM        = Vector3.new(-23796, 600, 40),
galE        = Vector3.new(-23698, 599, 54),
galEnd      = Vector3.new(-23572, 594, 68),
den         = Vector3.new(-23460, 594, 124),
denExit     = Vector3.new(-23404, 590, 180),
ramp1       = Vector3.new(-23390, 576, 250),
ramp2       = Vector3.new(-23376, 558, 320),
coilsN      = Vector3.new(-23362, 552, 376),
coilsM      = Vector3.new(-23348, 552, 432),
coilsS      = Vector3.new(-23446, 552, 530),
lakeGate    = Vector3.new(-23544, 542, 586),
lakeEntry   = Vector3.new(-23600, 537, 628),
lakeE       = Vector3.new(-23628, 536, 642),
lakeCenter  = Vector3.new(-23754, 536, 648),
lakeW       = Vector3.new(-23880, 528, 656),
lakeSW      = Vector3.new(-23908, 528, 684),
hallApp     = Vector3.new(-23936, 537, 698),
hallEntry   = Vector3.new(-24062, 527, 712),
stillBreath = Vector3.new(-24104, 524, 698),
hallCenter  = Vector3.new(-24146, 524, 656),
hallWest    = Vector3.new(-24230, 524, 684),
hallNW      = Vector3.new(-24230, 524, 656),
abyssRamp   = Vector3.new(-24300, 522, 586),
abyssTurn   = Vector3.new(-24370, 516, 474),
abyssSlope  = Vector3.new(-24384, 514, 432),
abyssMid    = Vector3.new(-24398, 514, 320),
abyss       = Vector3.new(-24398, 508, 194),
abyssSouth  = Vector3.new(-24440, 514, 110),
abyssYanluo = Vector3.new(-24468, 514, 54),
veiledE     = Vector3.new(-23646, 541, 563),
veiled1     = Vector3.new(-23716, 542, 523),
veiled2     = Vector3.new(-23796, 541, 523),
veiled      = Vector3.new(-23866, 539, 513),
veiled4     = Vector3.new(-23926, 537, 563),
veiledW     = Vector3.new(-23976, 532, 623),
veiledExit  = Vector3.new(-24006, 529, 673),
hollowEntry = Vector3.new(-24356, 522, 726),
hollowMid   = Vector3.new(-24440, 520, 824),
hollow      = Vector3.new(-24524, 517, 894),
hollowW     = Vector3.new(-24622, 517, 964),
coffin      = Vector3.new(-24720, 512, 1062),
coffinS     = Vector3.new(-24776, 511, 1132),
puppetEntry = Vector3.new(-24776, 506, 1258),
puppet      = Vector3.new(-24790, 506, 1272),
}
local GROTTO_EDGES = {}
do
 local function addChain(list, closed)
for i = 1, #list - 1 do
 local a, b = list[i], list[i + 1]
GROTTO_EDGES[a] = GROTTO_EDGES[a] or {}
GROTTO_EDGES[b] = GROTTO_EDGES[b] or {}
table.insert(GROTTO_EDGES[a], b)
table.insert(GROTTO_EDGES[b], a)
end
if closed and #list >= 2 then
 local a, b = list[1], list[2]
end
end
addChain({"arch", "altar", "entE", "galW", "galM", "galE", "galEnd", "den", "denExit", "ramp1", "ramp2", "coilsN", "coilsM", "coilsS", "lakeGate", "lakeEntry", "lakeE", "lakeCenter", "lakeW", "lakeSW", "hallApp", "hallEntry", "stillBreath", "hallCenter", "hallNW", "abyssRamp", "abyssTurn", "abyssSlope", "abyssMid", "abyss", "abyssSouth", "abyssYanluo"})
addChain({"stillBreath", "hallWest", "hallNW"})
addChain({"hallWest", "hollowEntry", "hollowMid", "hollow", "hollowW", "coffin", "coffinS", "puppetEntry", "puppet"})
addChain({"lakeGate", "veiledE", "veiled1", "veiled2", "veiled", "veiled4", "veiledW", "veiledExit", "hallEntry"})
addChain({"veiledExit", "hallApp"})
end
local function isCaveLegClear(a, b, wallExclude, groundExclude, isFly)
 local ab = b - a
 local len = ab.Magnitude
if len <= 0.5 then return true end
if len > (isFly and 170 or 140) or math.abs(b.Y - a.Y) > (isFly and 26 or 14) then
return false
end
 local probeY = isFly and 4.5 or 2.8
if sphereCollidable(a + Vector3.new(0, probeY, 0), ab, isFly and 1.35 or 1.05, wallExclude) then
return false
end
 local gEx = groundExclude or wallExclude
 local steps = math.clamp(math.ceil(len / (isFly and 24 or 10)), 2, isFly and 8 or 16)
for i = 1, steps - 1 do
 local p = a + ab * (i / steps)
 local fl = rayFloor(p + Vector3.new(0, 14, 0), -46, gEx)
if not fl or fl.Position.Y < 480 then return false end
if not isFly and isCrawlZonePos(Vector3.new(p.X, fl.Position.Y + 3, p.Z), b) then return false end
if isFly then
 local cl = rayCeiling(Vector3.new(p.X, fl.Position.Y + 2.0, p.Z), 60, wallExclude)
if cl and (cl.Position.Y - fl.Position.Y) < 6.8 then return false end
end
end
return true
end
local function nearestGrottoNode(pos, wallExclude)
 local bestId, bestCost = nil, math.huge
for id, np in pairs(GROTTO_NODES) do
 local dy = math.abs(np.Y - pos.Y)
 local d = (np - pos).Magnitude + (dy > 20 and dy * 12 or 0)
if wallExclude and d <= 220 then
 local off = Vector3.new(0, 3.5, 0)
if rayCollidable(pos + off, (np + off) - (pos + off), wallExclude) then
d = d + 160
end
end
if d < bestCost then
bestCost = d
bestId = id
end
end
return bestId
end
local function computeCaveWaypoints(startPos, destPos, wallExclude, groundExclude, isFly)
if not wallExclude or not groundExclude then
wallExclude, groundExclude = buildNavExcludes()
end
 local flat = destPos - startPos
if flat.Magnitude <= 170 and isCaveLegClear(startPos, destPos, wallExclude, groundExclude, isFly ~= false) then
return {destPos}
end
if flat.Magnitude < 55 and math.abs(destPos.Y - startPos.Y) <= 14 then
return nil
end
 local sId = nearestGrottoNode(startPos, wallExclude)
 local gId = nearestGrottoNode(destPos, wallExclude)
if not sId or not gId or sId == gId then
return nil
end
 local dist = {[sId] = 0}
 local prev = {}
 local unvisited = {}
for id in pairs(GROTTO_NODES) do unvisited[id] = true end
while next(unvisited) do
 local u, uDist = nil, math.huge
for id in pairs(unvisited) do
 local d = dist[id] or math.huge
if d < uDist then
uDist = d
u = id
end
end
if not u or u == gId or uDist >= math.huge then break end
unvisited[u] = nil
for _, v in ipairs(GROTTO_EDGES[u] or {}) do
if unvisited[v] then
 local alt = uDist + (GROTTO_NODES[u] - GROTTO_NODES[v]).Magnitude
if alt < (dist[v] or math.huge) then
dist[v] = alt
prev[v] = u
end
end
end
end
if not prev[gId] then return nil end
 local rev = {}
 local curId = gId
while curId do
table.insert(rev, GROTTO_NODES[curId])
curId = prev[curId]
end
 local wps = {}
for i = #rev, 1, -1 do
table.insert(wps, rev[i])
end
 local entrySkip = 1
for probe = math.min(#wps, 4), 2, -1 do
if isCaveLegClear(startPos, wps[probe], wallExclude, groundExclude, isFly ~= false) then
entrySkip = probe
break
end
end
for _ = 1, entrySkip - 1 do
table.remove(wps, 1)
end
if #wps >= 1 and (wps[#wps] - destPos).Magnitude < 18 then
table.remove(wps, #wps)
end
table.insert(wps, destPos)
if #wps <= 2 then return wps end
 local pulled = {wps[1]}
 local idx = 1
while idx < #wps do
 local pick = idx + 1
for probe = math.min(#wps, idx + 5), idx + 2, -1 do
if isCaveLegClear(wps[idx], wps[probe], wallExclude, groundExclude, isFly ~= false) then
pick = probe
break
end
end
table.insert(pulled, wps[pick])
idx = pick
end
return pulled
end
local function getRouteFilePath()
if isfolder and pcall(function() return isfolder("dex-explorer/bridge-files") end) and isfolder("dex-explorer/bridge-files") then
return "dex-explorer/bridge-files/toc_routes.json"
end
if isfile and pcall(function() return isfile("dex-explorer/bridge-files/toc_auto_quest.lua") end) and isfile("dex-explorer/bridge-files/toc_auto_quest.lua") then
return "dex-explorer/bridge-files/toc_routes.json"
end
return "toc_routes.json"
end
local function ensureRouteGraph()
 local g = state.routeGraph
if type(g) ~= "table" or type(g.nodes) ~= "table" then
g = { nextId = 1, nodes = {}, edges = {}, caveVer = 2 }
if isfile and readfile then
 local path = getRouteFilePath()
if isfile(path) then
 local okR, raw = pcall(readfile, path)
if okR and type(raw) == "string" and #raw > 2 then
 local okD, dec = pcall(function() return HttpService:JSONDecode(raw) end)
if okD and type(dec) == "table" and type(dec.nodes) == "table" and type(dec.edges) == "table" then
g.nextId = tonumber(dec.nextId) or 1
g.caveVer = tonumber(dec.caveVer) or 1
for k, n in pairs(dec.nodes) do
g.nodes[tostring(k)] = n
end
for k, eMap in pairs(dec.edges) do
g.edges[tostring(k)] = eMap
end
end
end
end
end
state.routeGraph = g
end
if g.caveVer ~= 2 then
g.caveVer = 2
 local drop = {}
for k, n in pairs(g.nodes) do
if type(n) == "table" and n.cave == true then
drop[k] = true
g.nodes[k] = nil
if g.edges then g.edges[k] = nil end
end
end
if type(g.edges) == "table" then
for _, eMap in pairs(g.edges) do
if type(eMap) == "table" then
for id in pairs(drop) do eMap[id] = nil end
end
end
end
if writefile then
 local okE, encoded = pcall(function() return HttpService:JSONEncode(g) end)
if okE and encoded then pcall(writefile, getRouteFilePath(), encoded) end
end
end
return g
end
local function saveRouteGraph(force)
 local now = os.clock()
if not force and now - (state.routeLastSave or 0) < 6 then return end
 local g = state.routeGraph
if not g or not writefile then return end
state.routeLastSave = now
 local count = 0
for _ in pairs(g.nodes) do count += 1 end
if count > 420 then
 local arr = {}
for id, n in pairs(g.nodes) do
table.insert(arr, {id = id, hits = n.hits or 1})
end
table.sort(arr, function(a, b) return a.hits < b.hits end)
for i = 1, count - 380 do
 local deadId = arr[i].id
g.nodes[deadId] = nil
g.edges[deadId] = nil
for _, eMap in pairs(g.edges) do
eMap[deadId] = nil
end
end
end
 local okE, encoded = pcall(function() return HttpService:JSONEncode(g) end)
if okE and encoded then
pcall(writefile, getRouteFilePath(), encoded)
end
end
local function findNearestGraphNode(pos, inCave, maxDist)
 local g = ensureRouteGraph()
 local bestId, bestNode, bestCost = nil, nil, math.huge
 local maxDy = inCave and 24 or 55
for id, n in pairs(g.nodes) do
if (n.cave == true) == (inCave == true) then
 local dy = math.abs(n.y - pos.Y)
if dy <= maxDy then
 local np = Vector3.new(n.x, n.y, n.z)
 local d = (np - pos).Magnitude
if d <= maxDist and d < bestCost then
bestCost = d
bestId = id
bestNode = n
end
end
end
end
return bestId, bestNode, bestCost
end
local function addGraphNode(pos, inCave)
 local g = ensureRouteGraph()
 local mergeR = inCave and 16 or 24
 local existId, existNode = findNearestGraphNode(pos, inCave, mergeR)
if existId and existNode then
existNode.hits = (existNode.hits or 1) + 1
return existId, existNode
end
 local id = tostring(g.nextId)
g.nextId = g.nextId + 1
 local node = { x = math.floor(pos.X * 10 + 0.5) / 10, y = math.floor(pos.Y * 10 + 0.5) / 10, z = math.floor(pos.Z * 10 + 0.5) / 10, cave = inCave == true, hits = 1 }
g.nodes[id] = node
return id, node
end
local function linkGraphNodes(idA, idB, dist)
if not idA or not idB or idA == idB then return end
 local g = ensureRouteGraph()
g.edges[idA] = g.edges[idA] or {}
g.edges[idB] = g.edges[idB] or {}
 local eA = g.edges[idA][idB]
if eA then
eA.cost = math.min(eA.cost or dist, dist)
eA.fails = 0
else
g.edges[idA][idB] = { cost = math.floor(dist * 10 + 0.5) / 10, fails = 0 }
end
 local eB = g.edges[idB][idA]
if eB then
eB.cost = math.min(eB.cost or dist, dist)
eB.fails = 0
else
g.edges[idB][idA] = { cost = math.floor(dist * 10 + 0.5) / 10, fails = 0 }
end
end
local function penalizeRouteEdge(idA, idB)
if not idA or not idB or not state.routeGraph then return end
 local g = state.routeGraph
for _, pair in ipairs({{idA, idB}, {idB, idA}}) do
 local eMap = g.edges[pair[1]]
 local e = eMap and eMap[pair[2]]
if e then
e.fails = (e.fails or 0) + 1
if e.fails >= 2 then
eMap[pair[2]] = nil
end
end
end
saveRouteGraph(false)
end
local function isRouteSegmentClear(a, b, wallExclude, groundExclude, inCave)
 local ab = b - a
 local len = ab.Magnitude
if len <= 0.5 then return true end
 local maxLen = inCave and 240 or 260
if len > maxLen then return false end
 local maxDy = inCave and 14 or 16
if math.abs(b.Y - a.Y) > maxDy then return false end
if rayCollidable(a + Vector3.new(0, 2.0, 0), ab, wallExclude)
or rayCollidable(a + Vector3.new(0, 4.2, 0), ab, wallExclude) then
return false
end
 local gEx = groundExclude or wallExclude
 local samples = math.clamp(math.ceil(len / (inCave and 9 or 14)), 2, inCave and 28 or 12)
 local prevY = a.Y - 3
for i = 1, samples - 1 do
 local t = i / samples
 local p = a + ab * t
 local rayTop = p.Y + (inCave and 4.5 or 6.5)
 local rayDepth = inCave and -24 or -26
 local fl = rayFloor(Vector3.new(p.X, rayTop, p.Z), rayDepth, gEx)
if not fl then
return false
end
if inCave and (fl.Position.Y < 480 or isCrawlZonePos(Vector3.new(p.X, fl.Position.Y + 3, p.Z), b)) then
return false
end
if not inCave and fl.Position.Y <= SEA_Y + 0.5 and a.Y > SEA_Y + 3 and b.Y > SEA_Y + 3 then
return false
end
if math.abs(fl.Position.Y - prevY) > (inCave and 9 or 11) then
return false
end
prevY = fl.Position.Y
end
return true
end
local function computeLearnedWaypoints(startPos, destPos, inCave, wallExclude, groundExclude)
if not state.autoRouteMemory then return nil, nil end
if (destPos - startPos).Magnitude < 45 then return nil, nil end
 local g = ensureRouteGraph()
 local searchR = inCave and 115 or 130
 local maxDy = inCave and 24 or 55
 local dist, prev, open, goalCost = {}, {}, {}, {}
 local hasStart, hasGoal = false, false
for id, n in pairs(g.nodes) do
if (n.cave == true) == (inCave == true) then
 local v = Vector3.new(n.x, n.y, n.z)
if math.abs(n.y - startPos.Y) <= maxDy then
 local ds = (v - startPos).Magnitude
if ds <= searchR and (ds <= 16 or not rayCollidable(startPos + Vector3.new(0, 2, 0), v - startPos, wallExclude)) then
dist[id] = ds * 0.5
open[id] = true
hasStart = true
end
end
if math.abs(n.y - destPos.Y) <= maxDy then
 local de = (v - destPos).Magnitude
if de <= searchR and (de <= 16 or not rayCollidable(destPos + Vector3.new(0, 2, 0), v - destPos, wallExclude)) then
goalCost[id] = de * 0.5
hasGoal = true
end
end
end
end
if not hasStart or not hasGoal then return nil, nil end
 local bestGoal, bestScore = nil, math.huge
while next(open) do
 local u, uDist = nil, math.huge
for id in pairs(open) do
 local d = dist[id] or math.huge
if d < uDist then uDist = d; u = id end
end
if not u or uDist >= math.huge or uDist >= bestScore then break end
open[u] = nil
if goalCost[u] then
 local sc = uDist + goalCost[u]
if sc < bestScore then
bestScore = sc
bestGoal = u
end
end
for v, edge in pairs(g.edges[u] or {}) do
if g.nodes[v] and (edge.fails or 0) < 2 then
 local alt = uDist + (edge.cost or 1)
if alt < (dist[v] or math.huge) then
dist[v] = alt
prev[v] = u
open[v] = true
end
end
end
end
if not bestGoal then return nil, nil end
 local revIds = {}
 local cur = bestGoal
while cur do
table.insert(revIds, cur)
cur = prev[cur]
end
if #revIds < 1 then return nil, nil end
 local wps, nodeIds = {}, {}
for i = #revIds, 1, -1 do
 local nid = revIds[i]
 local n = g.nodes[nid]
table.insert(wps, Vector3.new(n.x, n.y, n.z))
table.insert(nodeIds, nid)
end
 local entrySkip = 1
for probe = math.min(#wps, 8), 2, -1 do
if isRouteSegmentClear(startPos, wps[probe], wallExclude, groundExclude, inCave) then
entrySkip = probe
break
end
end
for _ = 1, entrySkip - 1 do
table.remove(wps, 1)
table.remove(nodeIds, 1)
end
for probe = math.max(1, #wps - 7), #wps do
if isRouteSegmentClear(wps[probe], destPos, wallExclude, groundExclude, inCave) then
while #wps > probe do
table.remove(wps, #wps)
table.remove(nodeIds, #nodeIds)
end
break
end
end
if #wps >= 1 and (wps[#wps] - destPos).Magnitude < 16 then
table.remove(wps, #wps)
table.remove(nodeIds, #nodeIds)
end
table.insert(wps, destPos)
 local pulledWps, pulledIds = {}, {}
 local idx = 1
 local graphUpdated = false
while idx <= #wps do
table.insert(pulledWps, wps[idx])
table.insert(pulledIds, nodeIds[idx])
if idx == #wps then break end
 local nextIdx = idx + 1
for probe = math.min(#wps, idx + 8), idx + 2, -1 do
if isRouteSegmentClear(wps[idx], wps[probe], wallExclude, groundExclude, inCave) then
nextIdx = probe
if nodeIds[idx] and nodeIds[probe] then
linkGraphNodes(nodeIds[idx], nodeIds[probe], (wps[probe] - wps[idx]).Magnitude)
graphUpdated = true
end
break
end
end
idx = nextIdx
end
if graphUpdated then
saveRouteGraph(false)
end
return pulledWps, pulledIds
end
local function recordLearnedRoute(pts, inCave, wallExclude, groundExclude)
if not state.autoRouteMemory or #pts < 2 then return end
 local simp = {pts[1]}
 local anchor = 1
 local maxSeg = inCave and 240 or 260
while anchor < #pts do
 local nextIdx = anchor + 1
 local a = pts[anchor]
 local lim = math.min(#pts, anchor + 18)
for probe = lim, anchor + 2, -1 do
 local b = pts[probe]
if (b - a).Magnitude <= maxSeg and isRouteSegmentClear(a, b, wallExclude, groundExclude, inCave) then
nextIdx = probe
break
end
end
table.insert(simp, pts[nextIdx])
anchor = nextIdx
end
 local g = ensureRouteGraph()
 local added = {}
 local prevId, prevPos = nil, nil
for _, pt in ipairs(simp) do
 local id, node = addGraphNode(pt, inCave)
 local nVec = Vector3.new(node.x, node.y, node.z)
table.insert(added, {id = id, pos = nVec})
if prevId and prevId ~= id and (nVec - prevPos).Magnitude <= maxSeg
and isRouteSegmentClear(prevPos, nVec, wallExclude, groundExclude, inCave) then
linkGraphNodes(prevId, id, (nVec - prevPos).Magnitude)
end
prevId = id
prevPos = nVec
end
 local maxCross = inCave and 140 or 165
 local crossBudget = 60
for _, item in ipairs(added) do
if crossBudget <= 0 then break end
 local existingEdges = g.edges[item.id]
for otherId, otherNode in pairs(g.nodes) do
if crossBudget <= 0 then break end
if otherId ~= item.id and (otherNode.cave == true) == (inCave == true)
and (not existingEdges or not existingEdges[otherId]) then
 local oVec = Vector3.new(otherNode.x, otherNode.y, otherNode.z)
 local d = (oVec - item.pos).Magnitude
if d >= 10 and d <= maxCross and isRouteSegmentClear(item.pos, oVec, wallExclude, groundExclude, inCave) then
linkGraphNodes(item.id, otherId, d)
crossBudget = crossBudget - 1
end
end
end
end
saveRouteGraph(true)
end
local function shortcutRouteGraph(inCave, wallExclude, groundExclude, maxChecks)
 local g = ensureRouteGraph()
 local ids = {}
for id, n in pairs(g.nodes) do
if inCave == nil or (n.cave == true) == (inCave == true) then
table.insert(ids, id)
end
end
 local maxCross = inCave and 150 or 175
 local budget = maxChecks or 450
 local linked = 0
for i = 1, #ids do
if budget <= 0 then break end
 local idA = ids[i]
 local nA = g.nodes[idA]
if nA then
 local vA = Vector3.new(nA.x, nA.y, nA.z)
 local eA = g.edges[idA]
for j = i + 1, #ids do
if budget <= 0 then break end
 local idB = ids[j]
 local nB = g.nodes[idB]
if nB and (nB.cave == true) == (nA.cave == true) and (not eA or not eA[idB]) then
 local vB = Vector3.new(nB.x, nB.y, nB.z)
 local d = (vB - vA).Magnitude
if d >= 10 and d <= maxCross then
budget = budget - 1
if isRouteSegmentClear(vA, vB, wallExclude, groundExclude, nA.cave == true) then
linkGraphNodes(idA, idB, d)
linked = linked + 1
end
end
end
end
end
end
if linked > 0 then
saveRouteGraph(true)
end
return linked
end
local function isFlightSegmentClear(a, b, wallExclude, groundExclude, inCave)
 local ab = b - a
 local len = ab.Magnitude
if len <= 0.5 then return true end
 local maxLen = inCave and 180 or 320
if len > maxLen then return false end
if inCave and math.abs(b.Y - a.Y) > 32 then return false end
 local gEx = groundExclude or wallExclude
if not inCave then
return rayCollidable(a + Vector3.new(0, 5, 0), ab, wallExclude) == nil
end
 local samples = math.clamp(math.ceil(len / 30), 2, 7)
 local minClearHeight = 999
for i = 0, samples do
 local p = a + ab * (i / samples)
 local fl = rayFloor(p + Vector3.new(0, 16, 0), -90, gEx)
if not fl or fl.Position.Y < 475 then
return false
end
 local fy = fl.Position.Y
 local cl = rayCeiling(Vector3.new(p.X, fy + 2.0, p.Z), 95, wallExclude)
if cl then
 local h = cl.Position.Y - fy
if h < 6.8 then return false end
if h < minClearHeight then minClearHeight = h end
end
end
 local offY = math.min(5.0, math.max(2.6, minClearHeight * 0.45))
if sphereCollidable(a + Vector3.new(0, offY, 0), ab, 1.1, wallExclude) then
if minClearHeight < 12 or sphereCollidable(a + Vector3.new(0, math.min(8.5, minClearHeight - 3.2), 0), ab, 1.1, wallExclude) then
return false
end
end
return true
end
local function handleFlightLandOrDismount(cur, root, hm, landDest, isFinalLeg, inCave, groundExclude, flyCtx, now, finalFlatDist, horizSpd, toFinal)
 local wantFid = getFlightSkillId(inCave)
 local dismountOnly = (inCave and not state.autoCaveFlight)
or (not inCave and not state.autoFlight)
or (wantFid ~= nil and lp:GetAttribute("Skill_" .. wantFid .. "_Active") ~= true)
or isInTrialOrBreakthrough()
if dismountOnly then
clearFlightAttrs()
flyCtx.landingMode = false
hm:MoveTo(cur)
if not flyCtx.dismountPending and now - flyCtx.lastFlightToggle > 0.85 then
flyCtx.lastFlightToggle = now
flyCtx.dismountPending = true
task.spawn(function()
pcall(function() ensureFlight(false) end)
flyCtx.dismountPending = false
end)
end
return true, nil
end
 local rushing = state.rushMountUntil and now < state.rushMountUntil
 local enterRadius = inCave and 14 or (rushing and 24 or 30)
 local exitRadius = inCave and 32 or (rushing and 65 or 85)
 local canStartLand = (isFinalLeg or not inCave) and finalFlatDist <= enterRadius
if canStartLand and not inCave and cur.Y < landDest.Y - 10 then
 local roofBlock = rayCeiling(cur, math.min(90, (landDest.Y - cur.Y) + 4), groundExclude)
if roofBlock then
canStartLand = false
end
end
if flyCtx.landingMode then
if finalFlatDist > exitRadius then
flyCtx.landingMode = false
flyCtx.hoverDescendSince = 0
flyCtx.landingStallSince = 0
flyCtx.landingMinY = nil
elseif not inCave and cur.Y < landDest.Y - 12 then
 local roofBlock = rayCeiling(cur, math.min(90, (landDest.Y - cur.Y) + 4), groundExclude)
if roofBlock then
flyCtx.landingMode = false
flyCtx.hoverDescendSince = 0
flyCtx.landingStallSince = 0
flyCtx.landingMinY = nil
end
end
elseif canStartLand then
flyCtx.landingMode = true
end
if not flyCtx.landingMode then
return false, nil
end
lp:SetAttribute("FlightBoostHeld", nil)
lp:SetAttribute("FlightUpHeld", nil)
setFlightBKey(false)
 local vFlat = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z)
 local toDir = finalFlatDist > 0.2 and toFinal.Unit or Vector3.zero
 local fwdVel = vFlat:Dot(toDir)
 local maxClosing = math.clamp(finalFlatDist * 2.0, 20, 75)
if finalFlatDist > 11 and horizSpd < maxClosing and fwdVel < maxClosing * 0.85 then
setFlightWKey(true)
hm:MoveTo(Vector3.new(landDest.X, cur.Y, landDest.Z))
elseif finalFlatDist > 5.5 and horizSpd < 28 then
setFlightWKey(false)
hm:MoveTo(Vector3.new(landDest.X, cur.Y, landDest.Z))
else
setFlightWKey(false)
hm:MoveTo(cur)
end
 local hoverTol = inCave and 5.5 or 14
 local below = rayFloor(cur + Vector3.new(0, 2, 0), -18, groundExclude)
 local floorUnder = below and below.Position.Y or nil
 local needDismount = (cur.Y <= landDest.Y + hoverTol) and (horizSpd <= 75 or finalFlatDist <= 10)
if cur.Y > landDest.Y + hoverTol then
if flyCtx.hoverDescendSince == 0 then flyCtx.hoverDescendSince = now end
lp:SetAttribute("FlightDownHeld", true)
if not flyCtx.landingMinY or cur.Y <= flyCtx.landingMinY - 2.0 then
flyCtx.landingMinY = cur.Y
flyCtx.landingStallSince = now
end
 local closeToGround = not inCave and floorUnder ~= nil and (
cur.Y <= floorUnder + 9.5 and (floorUnder > landDest.Y + 6 or cur.Y <= landDest.Y + 22)
)
 local nearHeightStalled = (cur.Y <= landDest.Y + 28) and (now - flyCtx.hoverDescendSince > 2.0)
 local vertStalled = flyCtx.landingStallSince > 0 and (now - flyCtx.landingStallSince > (horizSpd > 75 and 1.10 or (inCave and 0.70 or 0.85)))
 local hardTimeout = (now - flyCtx.hoverDescendSince) > (inCave and 2.5 or 4.8)
if closeToGround or nearHeightStalled or vertStalled or hardTimeout then
needDismount = true
end
else
flyCtx.landingStallSince = 0
flyCtx.landingMinY = nil
lp:SetAttribute("FlightDownHeld", nil)
end
if needDismount and not flyCtx.dismountPending and now - flyCtx.lastFlightToggle > 0.85 then
clearFlightAttrs()
flyCtx.lastFlightToggle = now
flyCtx.dismountPending = true
task.spawn(function()
pcall(function() ensureFlight(false) end)
flyCtx.dismountPending = false
end)
end
return true, (finalFlatDist > 8 and toDir or nil)
end
local function evalFlightVertical(cur, rawDir, probeAhead, activeTarget, landDest, finalFlatDist, inCave, wallHit, wallExclude, groundExclude, flyCtx, now)
 local floorHere, floorAhead, floorMid, safeFloor, cruiseY = SEA_Y, SEA_Y, SEA_Y, SEA_Y, cur.Y
 local headroom, maxSafeY = 999, 9999
if inCave then
 local chHit = rayCeiling(cur, 110, wallExclude)
 local cmHit = rayCeiling(cur + rawDir * (probeAhead * 0.48), 110, wallExclude)
 local caHit = rayCeiling(cur + rawDir * probeAhead, 110, wallExclude)
 local chY = chHit and chHit.Position.Y or nil
 local cmY = cmHit and cmHit.Position.Y or nil
 local caY = caHit and caHit.Position.Y or nil
 local topHere = chY and math.min(cur.Y + 5, chY - 1.2) or (cur.Y + 5)
 local topMid = cmY and math.min(cur.Y + 8, cmY - 1.2) or (cur.Y + 8)
 local topAhead = caY and math.min(cur.Y + 10, caY - 1.2) or (cur.Y + 10)
 local gHere = rayFloor(Vector3.new(cur.X, topHere, cur.Z), -160, groundExclude)
 local gMid = rayFloor(Vector3.new(cur.X + rawDir.X * (probeAhead * 0.48), topMid, cur.Z + rawDir.Z * (probeAhead * 0.48)), -160, groundExclude)
 local gAhead = rayFloor(Vector3.new(cur.X + rawDir.X * probeAhead, topAhead, cur.Z + rawDir.Z * probeAhead), -160, groundExclude)
floorHere = (gHere and gHere.Position.Y >= 475) and gHere.Position.Y or activeTarget.Y
floorMid = (gMid and gMid.Position.Y >= 475) and gMid.Position.Y or floorHere
floorAhead = (gAhead and gAhead.Position.Y >= 475) and gAhead.Position.Y or floorMid
safeFloor = math.max(floorHere, floorMid, floorAhead)
 local ceilMin = math.min(chY or 999, cmY or 999, caY or 999)
 local headroomHere = (chY or 999) - floorHere
headroom = ceilMin - safeFloor
if headroomHere < 5.8 then
if flyCtx.lowHeadroomSince == 0 then flyCtx.lowHeadroomSince = now end
if now - flyCtx.lowHeadroomSince > 0.65 and not flyCtx.dismountPending and now - flyCtx.lastFlightToggle > 0.85 then
clearFlightAttrs()
flyCtx.lastFlightToggle = now
flyCtx.dismountPending = true
task.spawn(function()
pcall(function() ensureFlight(false) end)
flyCtx.dismountPending = false
end)
return floorHere, safeFloor, floorMid, floorAhead, headroom, maxSafeY, cur.Y, true
end
else
flyCtx.lowHeadroomSince = 0
end
 local minSafeY = safeFloor + (headroom >= 14 and 4.8 or 3.6)
 local ceilCap = (ceilMin < 999) and (ceilMin - 4.0) or (safeFloor + 18)
maxSafeY = math.min(ceilCap, safeFloor + 14)
 local desiredY = (headroom < 14)
and (safeFloor + math.max(3.8, headroom * 0.44))
or math.clamp(math.max(safeFloor + 6.2, activeTarget.Y + 3.5), safeFloor + 4.8, math.min(ceilCap, safeFloor + 11.5))
if wallHit and (ceilMin - cur.Y) > 8.5 and (wallHit.Distance or 99) < 22 then
desiredY = math.max(desiredY, cur.Y + 4.0)
end
cruiseY = math.clamp(desiredY, minSafeY, math.max(minSafeY, maxSafeY))
else
flyCtx.lowHeadroomSince = 0
 local surfCeilHere = rayCeiling(cur + Vector3.new(0, 1.0, 0), 110, groundExclude)
 local surfCeilMid = rayCeiling(cur + Vector3.new(rawDir.X * (probeAhead * 0.5), 1.0, rawDir.Z * (probeAhead * 0.5)), 110, groundExclude)
 local surfCeilAhead = rayCeiling(cur + Vector3.new(rawDir.X * math.min(probeAhead, 18), 1.0, rawDir.Z * math.min(probeAhead, 18)), 110, groundExclude)
 local surfCeilMin = 9999
for _, ch in ipairs({surfCeilHere, surfCeilMid, surfCeilAhead}) do
if ch and ch.Position.Y < surfCeilMin then
surfCeilMin = ch.Position.Y
end
end
 local underCeiling = (surfCeilHere ~= nil) or (surfCeilMid ~= nil and surfCeilAhead ~= nil and (surfCeilMin - cur.Y) < 32)
 local topProbeY = underCeiling and math.min(cur.Y + 24, surfCeilMin - 1.2) or math.max(cur.Y + 260, landDest.Y + 220)
 local probeSpan = underCeiling and -140 or -520
 local gAhead = rayFloor(Vector3.new(cur.X + rawDir.X * probeAhead, topProbeY, cur.Z + rawDir.Z * probeAhead), probeSpan, groundExclude)
 local gMid = rayFloor(Vector3.new(cur.X + rawDir.X * (probeAhead * 0.5), topProbeY, cur.Z + rawDir.Z * (probeAhead * 0.5)), probeSpan, groundExclude)
 local gHere = rayFloor(Vector3.new(cur.X, topProbeY, cur.Z), probeSpan, groundExclude)
floorAhead = gAhead and gAhead.Position.Y or SEA_Y
floorMid = gMid and gMid.Position.Y or SEA_Y
floorHere = gHere and gHere.Position.Y or SEA_Y
safeFloor = math.max(floorAhead, floorMid, floorHere, SEA_Y)
if underCeiling and surfCeilMin < 9999 then
headroom = surfCeilMin - cur.Y
maxSafeY = surfCeilMin - 4.0
 local minHover = (surfCeilMin - floorHere >= 11.5) and (floorHere + 7.2) or (floorHere + 5.6)
 local capMax = math.max(minHover, maxSafeY)
 local desiredSurfY = (finalFlatDist > 95) and math.min(maxSafeY, math.max(cur.Y, floorHere + 14)) or math.min(landDest.Y + 8, maxSafeY)
cruiseY = math.clamp(math.max(minHover, desiredSurfY), minHover, capMax)
else
if surfCeilMin < 9999 then
headroom = math.min(headroom, surfCeilMin - cur.Y)
maxSafeY = math.min(maxSafeY, surfCeilMin - 4.0)
end
 local rushing = state.rushMountUntil and now < state.rushMountUntil
 local approachBand = rushing and 145 or 135
 local highCruise = math.max(landDest.Y + 90, safeFloor + 65, 380)
for _, dg in ipairs(getDangerMobs(nil)) do
if dg.rank == "SuperBoss" then
 local dCur = Vector2.new(cur.X - dg.pos.X, cur.Z - dg.pos.Z).Magnitude
 local midX, midZ = (cur.X + landDest.X) * 0.5, (cur.Z + landDest.Z) * 0.5
 local dMid = Vector2.new(midX - dg.pos.X, midZ - dg.pos.Z).Magnitude
if dCur < dg.avoidRad or dMid < dg.avoidRad then
highCruise = math.max(highCruise, dg.pos.Y + 195)
end
end
end
if surfCeilMin < 9999 then
highCruise = math.min(highCruise, maxSafeY)
end
if finalFlatDist > approachBand then
cruiseY = highCruise
else
 local lowStart = rushing and 16 or 20
 local t = math.clamp((finalFlatDist - lowStart) / math.max(1, approachBand - lowStart), 0, 1)
 local lowTarget = math.max(landDest.Y + 5.5, floorHere + 5.5, SEA_Y + 5)
cruiseY = lowTarget + math.max(0, highCruise - lowTarget) * (t ^ 1.25)
if surfCeilMin < 9999 then
cruiseY = math.min(cruiseY, maxSafeY)
end
end
end
end
flyCtx.lastHeadroom = headroom
return floorHere, safeFloor, floorMid, floorAhead, headroom, maxSafeY, cruiseY, false
end
local function stepFlightControl(cur, root, hm, activeTarget, landDest, isFinalLeg, inCave, wallExclude, groundExclude, flyCtx)
 local now = os.clock()
 local toFinal = Vector3.new(landDest.X - cur.X, 0, landDest.Z - cur.Z)
 local finalFlatDist = toFinal.Magnitude
 local horizSpd = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
 local handled, earlyAim = handleFlightLandOrDismount(cur, root, hm, landDest, isFinalLeg, inCave, groundExclude, flyCtx, now, finalFlatDist, horizSpd, toFinal)
if handled then return earlyAim end
flyCtx.hoverDescendSince = 0
 local toActive = Vector3.new(activeTarget.X - cur.X, 0, activeTarget.Z - cur.Z)
 local activeFlatDist = toActive.Magnitude
 local rawDir = activeFlatDist > 0.05 and toActive.Unit or Vector3.new(0, 0, -1)
 local probeAhead = inCave and math.min(34, math.max(10, activeFlatDist * 0.85)) or math.min(48, math.max(12, activeFlatDist * 0.65))
 local wallHit = sphereCollidable(cur + Vector3.new(0, inCave and 2.5 or 3.5, 0), rawDir * probeAhead, inCave and 1.35 or 1.55, wallExclude)
 local floorHere, safeFloor, floorMid, floorAhead, headroom, maxSafeY, cruiseY, ceilAborted = evalFlightVertical(
cur, rawDir, probeAhead, activeTarget, landDest, finalFlatDist, inCave, wallHit, wallExclude, groundExclude, flyCtx, now
)
if ceilAborted then return nil end
 local flyDir = rawDir
 local pauseForward = false
 local canFlyOver = false
if wallHit or (activeFlatDist > (inCave and 12 or 10) and (now - (flyCtx.lastScanT or 0) >= 0.10)) or headroom < 24 then
if inCave and (wallHit or now - (flyCtx.lastScanT or 0) >= 0.10) then
flyCtx.lastScanT = now
 local scanDir, scanAng, _, _, scanClr, fwdClr, overOk = scanBestDirection(cur, activeTarget, wallExclude, groundExclude, flyCtx.prefSide, true, flyCtx.prevDir, true)
flyCtx.lastScanDir = scanDir
flyCtx.lastScanAng = scanAng
flyCtx.lastScanClr = scanClr
flyCtx.lastFwdClr = fwdClr
flyCtx.lastOverOk = overOk
elseif not inCave then
flyCtx.lastScanT = now
 local scanDir, scanAng, _, _, scanClr, fwdClr, overOk = scanBestDirection(cur, activeTarget, wallExclude, groundExclude, flyCtx.prefSide, false, flyCtx.prevDir, true)
flyCtx.lastScanDir = scanDir
flyCtx.lastScanAng = scanAng
flyCtx.lastScanClr = scanClr
flyCtx.lastFwdClr = fwdClr
flyCtx.lastOverOk = overOk
end
 local scanDir = flyCtx.lastScanDir or rawDir
 local scanAng = flyCtx.lastScanAng or 0
 local scanClr = flyCtx.lastScanClr or probeAhead
 local fwdClr = flyCtx.lastFwdClr or probeAhead
canFlyOver = flyCtx.lastOverOk == true
if inCave then
if canFlyOver and headroom >= 11 then
cruiseY = math.min(maxSafeY, math.max(cruiseY, cur.Y + 6.0))
flyDir = scanDir
elseif scanClr >= 12 then
flyDir = scanDir
if flyCtx.prefSide == 0 and math.abs(scanAng) >= 12 then
flyCtx.prefSide = (scanAng > 0) and 1 or -1
end
elseif fwdClr < 9 and scanClr < 9 and (maxSafeY - cur.Y) >= 4.0 then
pauseForward = true
else
flyDir = scanDir
end
else
 local underRoof = headroom < 26 or maxSafeY < cur.Y + 12
if wallHit and (wallHit.Distance or 99) < 26 then
if scanClr >= (underRoof and 12 or 22) and math.abs(scanAng) <= (underRoof and 140 or 92) then
flyDir = scanDir
elseif underRoof then
flyDir = scanDir
else
pauseForward = true
end
else
flyDir = scanDir
end
end
if not wallHit then
flyCtx.clearSteps = (flyCtx.clearSteps or 0) + 1
if flyCtx.clearSteps > 8 then flyCtx.prefSide = 0 end
else
flyCtx.clearSteps = 0
end
elseif inCave and flyCtx.lastScanDir and (now - (flyCtx.lastScanT or 0) < 0.14) and activeFlatDist > 12 then
flyDir = flyCtx.lastScanDir
canFlyOver = flyCtx.lastOverOk == true
elseif inCave then
flyCtx.clearSteps = (flyCtx.clearSteps or 0) + 1
if flyCtx.clearSteps > 8 then flyCtx.prefSide = 0 end
end
flyCtx.prevDir = flyDir
 local errY = cruiseY - cur.Y
 local usingFlight = (lp:GetAttribute("Skill_Flight_Active") == true)
 local canSafeDescend = (not usingFlight) or (inCave and (cur.Y - math.max(floorHere, floorMid, floorAhead)) >= 8.2 or (not inCave and (cur.Y - floorHere) >= 6.8))
 local canRiseSurf = headroom >= 9.5 and cur.Y < maxSafeY - 3.5
 local nearLanding = (not inCave) and isFinalLeg and finalFlatDist <= 42
 local climbingOver = (not inCave) and canRiseSurf and (
(now < flyCtx.forceClimbUntil)
or (wallHit ~= nil and pauseForward)
or ((not nearLanding) and finalFlatDist > 54 and cur.Y < math.min(cruiseY - 10, safeFloor + 28) and math.max(floorAhead, floorMid) > cur.Y - 4)
)
 local blockUpNearLand = nearLanding and wallHit == nil and cur.Y > math.max(floorHere + 5.5, landDest.Y + 5.5)
if inCave and cur.Y > maxSafeY - 0.5 then
lp:SetAttribute("FlightUpHeld", nil)
lp:SetAttribute("FlightDownHeld", canSafeDescend and true or nil)
elseif (not blockUpNearLand) and (climbingOver or (inCave and (pauseForward or canFlyOver)) or errY > 2.3) and (not inCave or cur.Y < maxSafeY - 1.1) then
lp:SetAttribute("FlightUpHeld", true)
lp:SetAttribute("FlightDownHeld", nil)
elseif errY < -2.3 and canSafeDescend then
lp:SetAttribute("FlightUpHeld", nil)
lp:SetAttribute("FlightDownHeld", true)
else
lp:SetAttribute("FlightUpHeld", nil)
lp:SetAttribute("FlightDownHeld", nil)
end
if pauseForward then
lp:SetAttribute("FlightBoostHeld", nil)
if horizSpd > 22 then
setFlightBKey(true)
else
setFlightBKey(false)
end
setFlightWKey(false)
hm:MoveTo(cur)
return nil
end
setFlightBKey(false)
 local alignDot = flyDir:Dot(rawDir)
 local wantBoost = false
if lp:GetAttribute("DangerNoBoost") ~= true and not wallHit and alignDot >= 0.88 and not state.evadingDanger and not flyCtx.landingMode then
if inCave then
wantBoost = (activeFlatDist > 26) and (finalFlatDist > 32) and (headroom >= 9.5) and ((flyCtx.lastFwdClr or 34) >= 24) and (math.abs(flyCtx.lastScanAng or 0) <= 22)
else
wantBoost = (finalFlatDist > 300) and (cur.Y >= safeFloor + 18) and (horizSpd < 220 or finalFlatDist > 450)
end
end
lp:SetAttribute("FlightBoostHeld", wantBoost and true or nil)
if wantBoost and lp:GetAttribute("IsFlightBoosting") == true then
setFlightWKey(false)
elseif nearLanding and horizSpd > math.clamp(finalFlatDist * 2.2, 32, 95) then
setFlightWKey(false)
else
setFlightWKey(true)
end
 local steerLen = math.min(35, math.max(10, activeFlatDist))
hm:MoveTo(Vector3.new(cur.X + flyDir.X * steerLen, cur.Y, cur.Z + flyDir.Z * steerLen))
 local pitchY = math.clamp(errY / math.max(activeFlatDist, 10), -0.45, 0.45)
return Vector3.new(flyDir.X, pitchY, flyDir.Z).Unit
end
local function maybeAutoCaveFlightFloatingSword()
if not state.running or not state.autoQuest or not state.autoCaveFlight or state.autoCaveFlightSword == false then return end
if state.evadingDanger or state.bossRecovery or isInTrialOrBreakthrough() then return end
 local now = os.clock()
if state.rushMountUntil ~= nil then return end
if lp:GetAttribute("CurrentTrainingStation") ~= nil then return end
if not (isInCaveNow() and isFlyingNow()) then return end
if lp:GetAttribute("IsAbsoluteZeroDomainGrowing") == true or lp:GetAttribute("IsSoulflameDomainGrowing") == true then return end
if lp:GetAttribute("Skill_FloatingSword_Active") == true then return end
if now - (state.lastCaveSwordCheck or 0) < 0.35 then return end
state.lastCaveSwordCheck = now
if now - (state.lastSkillUse["FloatingSword"] or 0) < 10.5 then return end
 local _, myHum, hrp = getChar()
if not hrp or not myHum or myHum.Health <= 0 then return end
 local curPos = hrp.Position
 local myHp = myHum.MaxHealth
 local meta = state.skillMeta
if not meta or not meta.owned then
if now - (state.lastSkillMetaFetchAt or 0) >= 15 then
state.lastSkillMetaFetchAt = now
 local okS, sState = safeInvoke(R.GetSkillState, 5.5)
if okS and type(sState) == "table" then
 local byId = {}
for _, s in ipairs(sState.skills or {}) do byId[s.id] = s end
state.skillMeta = { at = now, raw = sState, byId = byId, owned = sState.ownedSkills or {} }
meta = state.skillMeta
end
end
end
if not (meta and meta.owned and meta.owned.FloatingSword) then return end
for _, dg in ipairs(getDangerMobs(nil)) do
if isCavePos(dg.pos) or (dg.pos - curPos).Magnitude <= math.max((dg.avoidRad or 195) + 90, 280) then
return
end
end
 local w1 = workspace:FindFirstChild("World1")
 local shrines = w1 and w1:FindFirstChild("SpawnShrines")
if shrines then
for _, s in ipairs(shrines:GetChildren()) do
 local sp = s:IsA("BasePart") and s.Position or s:GetPivot().Position
if sp and (sp - curPos).Magnitude <= 140 then
return
end
end
end
 local shops = w1 and w1:FindFirstChild("Shops")
 local pv = shops and shops:FindFirstChild("PillPavilion")
 local mp = pv and pv:FindFirstChild("Counter") and pv.Counter:FindFirstChild("MerchantPrompt")
 local mpPos = (mp and mp.Parent and mp.Parent:IsA("BasePart") and mp.Parent.Position) or Vector3.new(-1110, 158, 672)
if (mpPos - curPos).Magnitude <= 140 then return end
 local ms = w1 and w1:FindFirstChild("MobSpawns")
 local am = ms and ms:FindFirstChild("ActiveMobs")
if not am then return end
 local aimPos, bestDist = nil, 130
for _, m in ipairs(am:GetChildren()) do
 local mh = m:FindFirstChildOfClass("Humanoid")
 local mr = m:FindFirstChild("HumanoidRootPart")
if mh and mh.Health > 0 and mr then
 local d = (mr.Position - curPos).Magnitude
if d <= bestDist and mh.MaxHealth <= myHp * 0.45 then
bestDist = d
aimPos = mr.Position
end
end
end
if not aimPos then return end
state.lastSkillUse["FloatingSword"] = os.clock()
 local dir = aimPos - curPos
dir = dir.Magnitude > 0.1 and dir.Unit or hrp.CFrame.LookVector
pcall(function()
R.RequestSkill:FireServer("FloatingSword", "Cast", {
aimOrigin = curPos,
aimDirection = dir,
targetPosition = aimPos,
targetInstance = nil,
})
end)
end
local SHRINE_FALLBACK_POS = {
MortalOrigin = Vector3.new(-162, 115, 131),
SpiritRoot = Vector3.new(-1135, 152, 632),
SectIsle = Vector3.new(1269, 78, -12),
}
local function closeShrinePanel()
 local pg = lp:FindFirstChild("PlayerGui")
 local sp = pg and pg:FindFirstChild("ShrinePanel")
if sp and sp.Enabled then
 local ex = sp:FindFirstChild("ExitButton", true)
if ex and firesignal then
pcall(function() firesignal(ex.Activated) end)
task.wait(0.03)
end
if lp:GetAttribute("ShrinePanelOpen") ~= nil then
 local uiEv = ReplicatedStorage:FindFirstChild("UIEvents")
 local closeAll = uiEv and uiEv:FindFirstChild("CloseAllMenus")
if closeAll and closeAll:IsA("BindableEvent") then
pcall(function() closeAll:Fire("__CloseShrine__") end)
end
end
 local tw = os.clock()
while sp.Parent and sp.Enabled and os.clock() - tw < 0.45 do
task.wait(0.05)
end
if sp.Parent and sp.Enabled then
sp.Enabled = false
 local mainF = sp:FindFirstChild("Main")
if mainF and mainF:IsA("GuiObject") then mainF.Visible = false end
end
 local mb = game:GetService("Lighting"):FindFirstChild("MenuBlur")
if mb and mb:GetAttribute("MenuOwner") == "ShrinePanel" then
pcall(function()
mb:SetAttribute("MenuOwner", nil)
mb.Size = 0
mb.Enabled = false
end)
end
end
if lp:GetAttribute("ShrinePanelOpen") ~= nil then
 local actR = R.ShrineAction or (ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("ShrineAction"))
if actR then
pcall(function() actR:InvokeServer("Close") end)
end
pcall(function() lp:SetAttribute("ShrinePanelOpen", nil) end)
end
end
local function getShrineCatalog()
 local okSc, sc = pcall(function() return require(ReplicatedStorage.Modules.ShrineConfig) end)
 local unlocked = okSc and type(sc) == "table" and type(sc.unlockedSet) == "function" and sc.unlockedSet(lp) or nil
if not unlocked then
unlocked = {MortalOrigin = true}
 local attr = lp:GetAttribute("ShrinesUnlocked")
if type(attr) == "string" then
for id in string.gmatch(attr, "[^,]+") do
unlocked[id] = true
end
end
end
 local byId = {}
if okSc and type(sc) == "table" and type(sc.byId) == "table" then
for id, info in pairs(sc.byId) do
if typeof(info.position) == "Vector3" then
byId[id] = {id = id, pos = info.position, arrivalPos = info.position, unlocked = unlocked[id] == true}
end
end
end
for id, fbPos in pairs(SHRINE_FALLBACK_POS) do
if not byId[id] then
byId[id] = {id = id, pos = fbPos, arrivalPos = fbPos, unlocked = unlocked[id] == true}
end
end
 local w1 = workspace:FindFirstChild("World1")
 local folder = w1 and w1:FindFirstChild("SpawnShrines")
if folder then
for _, s in ipairs(folder:GetChildren()) do
 local id = s:GetAttribute("ShrineId") or s.Name
 local pr = s:FindFirstChild("SetSpawnPrompt", true) or s:FindFirstChildWhichIsA("ProximityPrompt", true)
 local pPos = (pr and pr.Parent and (pr.Parent:IsA("Attachment") and pr.Parent.WorldPosition or (pr.Parent:IsA("BasePart") and pr.Parent.Position or pr.Parent:GetPivot().Position)))
or (s:IsA("BasePart") and s.Position or s:GetPivot().Position)
 local arr = s:FindFirstChild("Arrival")
 local arrPos = (arr and arr:IsA("BasePart") and arr.Position) or pPos
 local item = byId[id] or {id = id, unlocked = unlocked[id] == true}
if pPos then item.pos = pPos end
if arrPos then item.arrivalPos = arrPos end
item.shrine = s
item.prompt = pr
byId[id] = item
end
end
 local list = {}
for _, item in pairs(byId) do
table.insert(list, item)
end
return list
end
local function getSpawnShrineInfo()
 local spawnId = lp:GetAttribute("SpawnShrine") or "MortalOrigin"
for _, item in ipairs(getShrineCatalog()) do
if item.id == spawnId then
return spawnId, item.arrivalPos or item.pos
end
end
return spawnId, SHRINE_FALLBACK_POS[spawnId]
end
local function trySmartRespawnReturn(dest, stopCond)
if not state.autoRespawnReturn or not state.running or not state.autoQuest then return false end
if state.evadingDanger or state.respawnTeleporting or isInTrialOrBreakthrough() then return false end
if isInCaveNow() or isCavePos(dest) then return false end
if not Players.CharacterAutoLoads then return false end
if os.clock() - (state.lastSmartRespawnAt or 0) < 12 then return false end
if lp:GetAttribute("IsBreakingThrough") == true
or lp:GetAttribute("IsAwakeningRoot") == true
or lp:GetAttribute("IsRollingAptitude") == true
or lp:GetAttribute("TrainingType") == "RootAwakening" then
return false
end
if lp:GetAttribute("InCombat") == true
or lp:GetAttribute("DangerKind") ~= nil
or (state.dangerAlert and os.clock() < state.dangerAlert.untilAt) then
return false
end
 local char, hum, hrp = getChar()
if not char or not hum or not hrp or hum.Health <= 0 or (hrp.Anchored and not isFlyingNow()) then
return false
end
if hum:GetStateEnabled(Enum.HumanoidStateType.Dead) == false then return false end
if isInsideSectHall(hrp.Position) then return false end
for _, dg in ipairs(getDangerMobs(nil)) do
if (dg.pos - hrp.Position).Magnitude <= 140 then
return false
end
end
 local spawnId, spawnPos = getSpawnShrineInfo()
if not spawnPos then return false end
 local curDist = (hrp.Position - dest).Magnitude
 local spawnDist = (spawnPos - dest).Magnitude
 local directOk = curDist >= 3500 and spawnDist <= 1500 and (curDist - spawnDist) >= 2500
 local comboTargetId = nil
if not directOk and state.autoFastTravel and curDist >= 4800
and lp:GetAttribute("ShrinesTaught") == true
and (R.ShrineAction or (ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("ShrineAction")))
and (os.clock() - (state.lastHurtAt or 0) >= 4.0) then
 local spawnSafe = true
for _, dg in ipairs(getDangerMobs(nil)) do
if (dg.pos - spawnPos).Magnitude <= 140 then
spawnSafe = false
break
end
end
if spawnSafe then
 local bestDestDist = math.huge
for _, item in ipairs(getShrineCatalog()) do
if item.unlocked and item.id ~= spawnId and item.arrivalPos then
 local d = (item.arrivalPos - dest).Magnitude
if d < bestDestDist then
bestDestDist = d
comboTargetId = item.id
end
end
end
if not comboTargetId or bestDestDist > 1200 or (curDist - bestDestDist) < 3800 then
comboTargetId = nil
end
end
end
if not directOk and not comboTargetId then
return false
end
if stopCond and stopCond() then return false end
clearFlightAttrs()
if isFlyingNow() then
ensureFlight(false)
char, hum, hrp = getChar()
if not char or not hum or not hrp or hum.Health <= 0 then return false end
end
pcall(function() hum:UnequipTools() end)
state.isToolTraining = false
state.toolTrainingStat = nil
if state.autoPausePills then
pcall(syncAutoPausePills, true)
end
if stopCond and stopCond() then return false end
 local prevStatus = state.statusText
state.respawnTeleporting = true
state.lastSmartRespawnAt = os.clock()
state.statusText = comboTargetId
and string.format("Smart Respawn -> %s -> %s", tostring(spawnId), tostring(comboTargetId))
or string.format("Smart Respawn -> %s (-%.0f studs)", tostring(spawnId), curDist - spawnDist)
 local newChar, newHrp, newHum = nil, nil, nil
 local conn = lp.CharacterAdded:Connect(function(c)
newChar = c
end)
pcall(function() hum.Health = 0 end)
 local t0 = os.clock()
while state.running and os.clock() - t0 < 12 do
touchLoopBeat()
if newChar and newChar.Parent then
newHrp = newChar:FindFirstChild("HumanoidRootPart")
newHum = newChar:FindFirstChildOfClass("Humanoid")
if newHrp and newHum and newHum.Health > 0 then
break
end
end
task.wait(0.05)
end
if conn then conn:Disconnect() end
if newChar and newHrp and newHum then
 local tCov = os.clock()
while state.running and lp:GetAttribute("RespawnCovered") == true and os.clock() - tCov < 6 do
touchLoopBeat()
task.wait(0.05)
end
end
task.wait(0.15)
state.lastSmartRespawnAt = os.clock()
state.respawnTeleporting = false
state.statusText = prevStatus
 local okRespawn = newChar ~= nil and newHrp ~= nil and newHum ~= nil and newHum.Health > 0
state.comboShrineTargetId = okRespawn and comboTargetId or nil
return okRespawn
end
local function getPromptPos(pr)
if not pr or not pr.Parent then return nil end
if pr.Parent:IsA("BasePart") then return pr.Parent.Position end
if pr.Parent:IsA("Attachment") then return pr.Parent.WorldPosition end
if pr.Parent:IsA("Model") then return pr.Parent:GetPivot().Position end
return nil
end
local function invokeShrineActionAt(shrineId, shrinePos, prompt, action, arg, stopCond)
 local actR = R.ShrineAction or Remotes:FindFirstChild("ShrineAction")
if not actR then return false, "NoShrineAction" end
 local _, _, hrp = getChar()
if not hrp then return false, "NoChar" end
 local gEnv = getgenv and getgenv().__TocEnv
 local ttFn = gEnv and gEnv.travelTo
 local tpFn = gEnv and gEnv.triggerPrompt
 local usePos = prompt and getPromptPos(prompt) or shrinePos
if usePos and (hrp.Position - usePos).Magnitude > 11 then
if not ttFn or not ttFn(usePos + Vector3.new(0, 1.5, -3), stopCond, false, true) then
_, _, hrp = getChar()
if not hrp or (hrp.Position - usePos).Magnitude > 11.5 then
return false, "TooFar"
end
end
end
 local _, hmNow, hrpNow = getChar()
if isFlightBusyOrResidual(hmNow, hrpNow) then
ensureFlight(false)
end
 local pRef = prompt
if not pRef or not pRef.Parent then
 local folder = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("SpawnShrines")
if folder then
for _, s in ipairs(folder:GetChildren()) do
if (s:GetAttribute("ShrineId") or s.Name) == shrineId then
pRef = s:FindFirstChild("SetSpawnPrompt", true) or s:FindFirstChildWhichIsA("ProximityPrompt", true)
break
end
end
end
end
if lp:GetAttribute("ShrinePanelOpen") ~= shrineId then
if not pRef or not pRef.Enabled then
return false, "PromptDisabled"
end
if not tpFn or not tpFn(pRef, Vector3.new(0, 2, -3.5), true) then
return false, "PromptFailed"
end
 local tw = os.clock()
while state.running and lp:GetAttribute("ShrinePanelOpen") ~= shrineId and os.clock() - tw < 1.2 do
task.wait(0.04)
end
if lp:GetAttribute("ShrinePanelOpen") ~= shrineId then
closeShrinePanel()
return false, "PanelNotOpen"
end
end
 local okCall, okSrv, msg = safeInvoke(actR, 5.0, action, arg)
closeShrinePanel()
return okCall and (okSrv == true), msg
end
local function tryShrineFastTravel(dest, stopCond)
 local wantCombo = state.comboShrineTargetId
state.comboShrineTargetId = nil
if not state.autoFastTravel or not state.running or not state.autoQuest then return false end
if state.evadingDanger or state.respawnTeleporting or isInTrialOrBreakthrough() then return false end
if isInCaveNow() or isCavePos(dest) or lp:GetAttribute("ShrinesTaught") ~= true then return false end
 local actR = R.ShrineAction or Remotes:FindFirstChild("ShrineAction")
if not actR then return false end
if lp:GetAttribute("InCombat") == true or lp:GetAttribute("DangerKind") ~= nil
or (state.dangerAlert and os.clock() < state.dangerAlert.untilAt) then
return false
end
 local _, _, hrp = getChar()
if not hrp or isInsideSectHall(hrp.Position) then return false end
for _, dg in ipairs(getDangerMobs(nil)) do
if (dg.pos - hrp.Position).Magnitude <= 140 then
return false
end
end
 local catalog = getShrineCatalog()
 local fromShrine, fromDist = nil, math.huge
 local toShrine, toDist = nil, math.huge
for _, s in ipairs(catalog) do
 local sd = s.pos and (hrp.Position - s.pos).Magnitude or math.huge
if sd < fromDist then
fromDist = sd
fromShrine = s
end
end
if not fromShrine or not fromShrine.pos or fromDist > 550 then return false end
for _, s in ipairs(catalog) do
if s.unlocked and s.id ~= fromShrine.id and s.arrivalPos then
 local dd = (s.arrivalPos - dest).Magnitude
if dd < toDist then
toDist = dd
toShrine = s
end
end
end
if not toShrine then return false end
 local curDist = (hrp.Position - dest).Magnitude
 local okGain = (toDist + 180 < curDist) and (
(fromDist <= 20 and curDist >= 600 and (curDist - toDist) >= 450)
or (curDist >= 1100 and (curDist - (fromDist + toDist)) >= 750)
)
if not okGain then return false end
for _, dg in ipairs(getDangerMobs(nil)) do
if dg.rank == "SuperBoss" and (dg.pos - fromShrine.pos).Magnitude <= 180 then
return false
end
end
 local prevStatus = state.statusText
 local needWait = math.max(
0,
4.25 - (os.clock() - (state.lastShrineTravelAt or 0)),
6.35 - (os.clock() - (state.lastCharSpawnAt or 0)),
6.35 - (os.clock() - (state.lastHurtAt or 0))
)
 local allowWait = (wantCombo == toShrine.id) or (fromDist <= 30 and (curDist - toDist) >= 1800)
if needWait > 0.15 and (not allowWait or needWait > 6.5) then
return false
end
 local gEnv = getgenv and getgenv().__TocEnv
 local ttFn = gEnv and gEnv.travelTo
if fromDist > 11 then
state.statusText = "Heading to Shrine (" .. tostring(fromShrine.id) .. ")..."
if not ttFn or not ttFn(fromShrine.pos + Vector3.new(0, 1.5, -3), stopCond, false, true) then
state.statusText = prevStatus
return false
end
end
 local unlockAt = math.max(
(state.lastShrineTravelAt or 0) + 4.25,
(state.lastCharSpawnAt or 0) + 6.35,
(state.lastHurtAt or 0) + 6.35
)
while state.running and state.autoQuest and os.clock() < unlockAt do
if (stopCond and stopCond()) or isInTrialOrBreakthrough() or lp:GetAttribute("DangerKind") ~= nil or lp:GetAttribute("InCombat") == true then
state.statusText = prevStatus
return false
end
touchLoopBeat()
state.statusText = string.format("Fast Travel ready in %.1fs -> %s", math.max(0.1, unlockAt - os.clock()), tostring(toShrine.id))
task.wait(0.12)
unlockAt = math.max(
(state.lastShrineTravelAt or 0) + 4.25,
(state.lastCharSpawnAt or 0) + 6.35,
(state.lastHurtAt or 0) + 6.35
)
end
if (stopCond and stopCond()) or not state.running or not state.autoQuest then
state.statusText = prevStatus
return false
end
state.statusText = "Fast Travel -> " .. tostring(toShrine.id)
 local okTravel, msg = invokeShrineActionAt(fromShrine.id, fromShrine.pos, fromShrine.prompt, "Travel", toShrine.id, stopCond)
if okTravel then
state.lastShrineTravelAt = os.clock()
task.wait(0.15)
elseif type(msg) == "string" and msg:lower():find("fighting", 1, true) then
state.lastHurtAt = os.clock()
end
state.statusText = prevStatus
return okTravel
end
local function autoSaveNearestShrine(refPos, maxDist)
if not state.autoSaveShrine or not state.running or not state.autoQuest then return false end
if isInCaveNow() or isCavePos(refPos) or isInTrialOrBreakthrough() then return false end
if lp:GetAttribute("ShrinesTaught") ~= true or lp:GetAttribute("TrainingType") == "RootAwakening" then return false end
 local folder = workspace.World1:FindFirstChild("SpawnShrines")
if not folder then return false end
 local _, _, hrp = getChar()
if not hrp then return false end
 local anchor = refPos or hrp.Position
 local bestShrine, bestPrompt, bestPos, bestId, bestDist = nil, nil, nil, nil, maxDist or math.huge
for _, s in ipairs(folder:GetChildren()) do
 local pr = s:FindFirstChild("SetSpawnPrompt", true) or s:FindFirstChildWhichIsA("ProximityPrompt", true)
if pr and pr.Enabled and pr.Parent then
 local pPos = getPromptPos(pr)
if pPos then
 local d = (pPos - anchor).Magnitude
if d < bestDist then
bestDist = d
bestShrine = s
bestPrompt = pr
bestPos = pPos
bestId = s:GetAttribute("ShrineId") or s.Name
end
end
end
end
 local curSpawn = lp:GetAttribute("SpawnShrine")
if not bestShrine or not bestId or curSpawn == bestId or state.savedShrineId == bestId then
return false
end
if bestPos then
for _, dg in ipairs(getDangerMobs(nil)) do
if dg.rank == "SuperBoss" and (dg.pos - bestPos).Magnitude <= 300 then
return false
end
end
end
 local prevStatus = state.statusText
state.statusText = "Saving spawn @ " .. tostring(bestShrine:GetAttribute("ShrineName") or bestShrine.Name)
 local okSrv = invokeShrineActionAt(bestId, bestPos, bestPrompt, "SetSpawn", nil)
 local okSave = okSrv or (lp:GetAttribute("SpawnShrine") == bestId)
if okSave then
state.savedShrineId = bestId
state.savedShrinePos = bestPos
task.wait(0.2)
end
state.statusText = prevStatus
return okSave
end
table.insert(state.conns, lp.CharacterAdded:Connect(function(char)
task.spawn(function()
 local hrp = char:WaitForChild("HumanoidRootPart", 8)
task.wait(0.4)
 local srvSpawn = lp:GetAttribute("SpawnShrine")
if srvSpawn then
state.savedShrineId = srvSpawn
elseif hrp and state.savedShrinePos and (hrp.Position - state.savedShrinePos).Magnitude > 140 then
state.savedShrineId = nil
end
end)
end))
E.autoSaveNearestShrine,E.closeShrinePanel,E.computeCaveWaypoints,E.computeLearnedWaypoints,E.getPromptPos,E.getShrineCatalog,E.isFlightSegmentClear=autoSaveNearestShrine,closeShrinePanel,computeCaveWaypoints,computeLearnedWaypoints,getPromptPos,getShrineCatalog,isFlightSegmentClear
E.isRouteSegmentClear,E.linkGraphNodes,E.maybeAutoCaveFlightFloatingSword,E.penalizeRouteEdge,E.recordLearnedRoute,E.stepFlightControl=isRouteSegmentClear,linkGraphNodes,maybeAutoCaveFlightFloatingSword,penalizeRouteEdge,recordLearnedRoute,stepFlightControl
E.tryShrineFastTravel,E.trySmartRespawnReturn=tryShrineFastTravel,trySmartRespawnReturn
