local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local HttpService=game:GetService("HttpService")
local SEA_Y,buildNavExcludes,clearFlightAttrs,ensureFlight,getDangerMobs,getFlightSkillId,isCavePos,isCrawlZonePos,isInTrialOrBreakthrough,lp=E.SEA_Y,E.buildNavExcludes,E.clearFlightAttrs,E.ensureFlight,E.getDangerMobs,E.getFlightSkillId,E.isCavePos,E.isCrawlZonePos,E.isInTrialOrBreakthrough,E.lp
local rayCeiling,rayCollidable,rayFloor,scanBestDirection,setFlightBKey,setFlightWKey,sphereCollidable,state=E.rayCeiling,E.rayCollidable,E.rayFloor,E.scanBestDirection,E.setFlightBKey,E.setFlightWKey,E.sphereCollidable,E.state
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
 local landTrigger = inCave and (isFinalLeg and finalFlatDist <= 12) or (not inCave and finalFlatDist <= (rushing and 9 or 14))
if landTrigger and not inCave and cur.Y < landDest.Y - 10 then
 local roofBlock = rayCeiling(cur, math.min(90, (landDest.Y - cur.Y) + 4), groundExclude)
if roofBlock then
landTrigger = false
end
end
if not landTrigger then
return false, nil
end
lp:SetAttribute("FlightBoostHeld", nil)
if finalFlatDist > 5.5 then
setFlightWKey(true)
hm:MoveTo(Vector3.new(landDest.X, cur.Y, landDest.Z))
else
setFlightWKey(false)
hm:MoveTo(cur)
end
 local hoverTol = inCave and 5.5 or (rushing and 9.5 or 15)
 local maxWait = inCave and 1.1 or (rushing and 0.85 or 1.9)
 local needDismount = (cur.Y <= landDest.Y + hoverTol) and (horizSpd <= 72 or finalFlatDist <= 8)
if cur.Y > landDest.Y + hoverTol then
if flyCtx.hoverDescendSince == 0 then flyCtx.hoverDescendSince = now end
lp:SetAttribute("FlightUpHeld", nil)
lp:SetAttribute("FlightDownHeld", true)
 local below = rayFloor(cur, -9, groundExclude)
if (not inCave and below and below.Position.Y > landDest.Y + 6) or (now - flyCtx.hoverDescendSince > maxWait) then
needDismount = true
end
else
lp:SetAttribute("FlightUpHeld", nil)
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
return true, (finalFlatDist > 5.5 and toFinal.Unit or nil)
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
 local capMax = math.max(floorHere + 4.6, maxSafeY)
cruiseY = math.clamp(math.max(floorHere + 5.5, math.min(landDest.Y + 8, maxSafeY)), floorHere + 4.5, capMax)
else
if surfCeilMin < 9999 then
headroom = math.min(headroom, surfCeilMin - cur.Y)
maxSafeY = math.min(maxSafeY, surfCeilMin - 4.0)
end
 local rushing = state.rushMountUntil and now < state.rushMountUntil
 local approachBand = rushing and 110 or 54
if finalFlatDist > approachBand then
cruiseY = math.max(landDest.Y + 90, safeFloor + 65, 380)
for _, dg in ipairs(getDangerMobs(nil)) do
if dg.rank == "SuperBoss" then
 local dCur = Vector2.new(cur.X - dg.pos.X, cur.Z - dg.pos.Z).Magnitude
 local midX, midZ = (cur.X + landDest.X) * 0.5, (cur.Z + landDest.Z) * 0.5
 local dMid = Vector2.new(midX - dg.pos.X, midZ - dg.pos.Z).Magnitude
if dCur < dg.avoidRad or dMid < dg.avoidRad then
cruiseY = math.max(cruiseY, dg.pos.Y + 195)
end
end
end
if surfCeilMin < 9999 then
cruiseY = math.min(cruiseY, maxSafeY)
end
else
if rushing then
 local t = math.clamp((finalFlatDist - 10) / 100, 0, 1)
cruiseY = math.max(landDest.Y + 5 + t * 120, floorHere + 4.5 + t * 90, SEA_Y + 5)
else
 local t = math.clamp((finalFlatDist - 14) / 40, 0, 1)
cruiseY = math.max(landDest.Y + 6 + t * 60, floorHere + 5 + t * 44, SEA_Y + 5)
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
 local climbingOver = (not inCave) and canRiseSurf and ((now < flyCtx.forceClimbUntil)
or (wallHit ~= nil and pauseForward)
or (finalFlatDist > 54 and cur.Y < math.min(cruiseY - 10, safeFloor + 28) and math.max(floorAhead, floorMid) > cur.Y - 4))
if inCave and cur.Y > maxSafeY - 0.5 then
lp:SetAttribute("FlightUpHeld", nil)
lp:SetAttribute("FlightDownHeld", canSafeDescend and true or nil)
elseif (climbingOver or (inCave and (pauseForward or canFlyOver)) or errY > 2.3) and (not inCave or cur.Y < maxSafeY - 1.1) then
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
if lp:GetAttribute("DangerNoBoost") ~= true and not wallHit and alignDot >= 0.88 and not state.evadingDanger then
if inCave then
wantBoost = (activeFlatDist > 26) and (finalFlatDist > 32) and (headroom >= 9.5) and ((flyCtx.lastFwdClr or 34) >= 24) and (math.abs(flyCtx.lastScanAng or 0) <= 22)
else
wantBoost = (finalFlatDist > 260) and (cur.Y >= safeFloor + 18) and (horizSpd < 220 or finalFlatDist > 450)
end
end
lp:SetAttribute("FlightBoostHeld", wantBoost and true or nil)
if wantBoost and lp:GetAttribute("IsFlightBoosting") == true then
setFlightWKey(false)
else
setFlightWKey(true)
end
 local steerLen = math.min(35, math.max(10, activeFlatDist))
hm:MoveTo(Vector3.new(cur.X + flyDir.X * steerLen, cur.Y, cur.Z + flyDir.Z * steerLen))
 local pitchY = math.clamp(errY / math.max(activeFlatDist, 10), -0.45, 0.45)
return Vector3.new(flyDir.X, pitchY, flyDir.Z).Unit
end
E.computeCaveWaypoints,E.computeLearnedWaypoints,E.isFlightSegmentClear,E.isRouteSegmentClear,E.linkGraphNodes,E.penalizeRouteEdge=computeCaveWaypoints,computeLearnedWaypoints,isFlightSegmentClear,isRouteSegmentClear,linkGraphNodes,penalizeRouteEdge
E.recordLearnedRoute,E.stepFlightControl=recordLearnedRoute,stepFlightControl
