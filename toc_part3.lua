local E=assert(getgenv().__TocEnv,"Missing __TocEnv")
local ProximityPromptService,ReplicatedStorage,RunService,VirtualInputManager=game:GetService("ProximityPromptService"),game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("VirtualInputManager")
local CAVE_ENTRANCE_POS,MAX_SURFACE_RADIUS,R,RARITY_RANK,Remotes,SEA_Y,SECT_HALL_DOOR,SECT_HALL_LAND=E.CAVE_ENTRANCE_POS,E.MAX_SURFACE_RADIUS,E.R,E.RARITY_RANK,E.Remotes,E.SEA_Y,E.SECT_HALL_DOOR,E.SECT_HALL_LAND
local WORLD_CENTER,buildNavExcludes,clearFlightAttrs,computeCaveWaypoints,computeGridPath,computeLearnedWaypoints,ensureFlight,ensureWaterRunning=E.WORLD_CENTER,E.buildNavExcludes,E.clearFlightAttrs,E.computeCaveWaypoints,E.computeGridPath,E.computeLearnedWaypoints,E.ensureFlight,E.ensureWaterRunning
local findEscapePoint,getChar,getDangerMobs,getPromptPos,hasFlightClearance,isCavePos,isFlightBusyOrResidual,isFlightSegmentClear=E.findEscapePoint,E.getChar,E.getDangerMobs,E.getPromptPos,E.hasFlightClearance,E.isCavePos,E.isFlightBusyOrResidual,E.isFlightSegmentClear
local isFlyingNow,isInCaveNow,isInTrialOrBreakthrough,isInWaterForDash,isInsideSectHall,isRouteSegmentClear,isTrappedInGeometry,leaveStation=E.isFlyingNow,E.isInCaveNow,E.isInTrialOrBreakthrough,E.isInWaterForDash,E.isInsideSectHall,E.isRouteSegmentClear,E.isTrappedInGeometry,E.leaveStation
local linkGraphNodes,lp,maybeAutoCaveFlightFloatingSword,penalizeRouteEdge,rayCeiling,rayCollidable,rayFloor,recordLearnedRoute=E.linkGraphNodes,E.lp,E.maybeAutoCaveFlightFloatingSword,E.penalizeRouteEdge,E.rayCeiling,E.rayCollidable,E.rayFloor,E.recordLearnedRoute
local rescueIfUnderground,safeInvoke,safeRequestStreamAround,scanBestDirection,state,stepFlightControl,touchLoopBeat,tryShrineFastTravel=E.rescueIfUnderground,E.safeInvoke,E.safeRequestStreamAround,E.scanBestDirection,E.state,E.stepFlightControl,E.touchLoopBeat,E.tryShrineFastTravel
local trySmartRespawnReturn,unstickAnchor=E.trySmartRespawnReturn,E.unstickAnchor
local ensureCaveState
local function travelTo(dest, stopCond, _skipCaveCheck, _skipFastTravel)
if not state.running or not state.autoQuest then return false end
 local wt = os.clock()
while state.running and state.autoQuest and (not ProximityPromptService.Enabled) and os.clock() - wt < 15 do
task.wait(0.1)
end
 local char, hum, hrp = getChar()
if not hrp then return false end
leaveStation()
unstickAnchor(hum, hrp)
if hrp.Anchored and not isFlyingNow() then return false end
if not _skipCaveCheck then
 local wantCave = isCavePos(dest)
if wantCave ~= isInCaveNow() then
 local ecs = ensureCaveState or (getgenv().__TocEnv and getgenv().__TocEnv.ensureCaveState)
if not ecs or not ecs(wantCave, stopCond) then
return false
end
char, hum, hrp = getChar()
if not hrp then return false end
end
end
if not isInCaveNow() then
 local flatR = Vector2.new(dest.X - WORLD_CENTER.X, dest.Z - WORLD_CENTER.Z).Magnitude
 local statsF = lp:FindFirstChild("Stats")
 local qR = statsF and statsF:FindFirstChild("QiRealm") and statsF.QiRealm.Value or 0
if flatR > (qR >= 9 and 7050 or MAX_SURFACE_RADIUS) then
state.statusText = "Blocked unsafe out-of-bounds target"
return false
end
end
 local p0 = hrp.Position
if (p0 - dest).Magnitude <= 5 then
if isFlightBusyOrResidual(hum, hrp) then ensureFlight(false) end
return true
end
if not _skipFastTravel and not _skipCaveCheck and not state.evadingDanger then
 local ftFn = tryShrineFastTravel or (getgenv().__TocEnv and getgenv().__TocEnv.tryShrineFastTravel)
if ftFn and ftFn(dest, stopCond) then
char, hum, hrp = getChar()
if not hrp then return false end
p0 = hrp.Position
if (p0 - dest).Magnitude <= 5 then
if isFlightBusyOrResidual(hum, hrp) then ensureFlight(false) end
return true
end
elseif trySmartRespawnReturn(dest, stopCond) then
char, hum, hrp = getChar()
if not hrp then return false end
p0 = hrp.Position
if (p0 - dest).Magnitude <= 5 then
if isFlightBusyOrResidual(hum, hrp) then ensureFlight(false) end
return true
end
if ftFn and ftFn(dest, stopCond) then
char, hum, hrp = getChar()
if not hrp then return false end
p0 = hrp.Position
if (p0 - dest).Magnitude <= 5 then
if isFlightBusyOrResidual(hum, hrp) then ensureFlight(false) end
return true
end
end
end
end
ensureWaterRunning()
 local prevWalkSpeed = (hum.WalkSpeed > 0 and not isFlyingNow() and lp:GetAttribute("FlightStartPending") == nil) and hum.WalkSpeed or 16
 local wallExclude, groundExclude = buildNavExcludes()
 local initDist3D = (p0 - dest).Magnitude
 local initFlatDist = Vector2.new(dest.X - p0.X, dest.Z - p0.Z).Magnitude
 local inCaveInit = isInCaveNow()
 local inSectInit = (not inCaveInit) and isInsideSectHall(p0)
 local destInSect = (not inCaveInit) and isInsideSectHall(dest)
 local roofedDest = destInSect
 local landDest = dest
if not inCaveInit then
if destInSect and not inSectInit then
landDest = SECT_HALL_LAND
elseif not destInSect then
 local roofHit = rayCeiling(dest + Vector3.new(0, 1.5, 0), 120, groundExclude)
or rayFloor(dest + Vector3.new(0, 120, 0), -110, groundExclude)
if roofHit and roofHit.Position.Y > dest.Y + 6.5 then
roofedDest = true
 local approachFrom = Vector3.new(p0.X - dest.X, 0, p0.Z - dest.Z)
 local baseAng = approachFrom.Magnitude > 1 and math.atan2(approachFrom.Z, approachFrom.X) or 0
 local bestLand, bestScore = nil, -math.huge
for stepDeg = 0, 337.5, 22.5 do
 local rad = baseAng + math.rad(stepDeg)
 local dir = Vector3.new(math.cos(rad), 0, math.sin(rad))
for _, radDist in ipairs({24, 36, 48, 64, 82, 100}) do
 local candXZ = Vector3.new(dest.X + dir.X * radDist, dest.Y + 2, dest.Z + dir.Z * radDist)
if rayCeiling(candXZ + Vector3.new(0, 1.5, 0), 120, groundExclude) == nil then
 local fl = rayFloor(candXZ + Vector3.new(0, 14, 0), -36, groundExclude)
if fl and fl.Position.Y >= SEA_Y - 1 then
 local pathClear = not rayCollidable(dest + Vector3.new(0, 2, 0), Vector3.new(dir.X * radDist, 0, dir.Z * radDist), wallExclude)
 local sc = (pathClear and 120 or 0) - math.abs(fl.Position.Y - dest.Y) - radDist * 0.25 - (stepDeg == 0 and 0 or 5)
if sc > bestScore then
bestScore = sc
bestLand = Vector3.new(candXZ.X, fl.Position.Y + 2, candXZ.Z)
end
end
end
end
end
if bestLand then
landDest = bestLand
end
end
end
end
 local allowFlightInit = state.autoFlight and (not inCaveInit or state.autoCaveFlight) and not isInTrialOrBreakthrough()
 local initLandDist = (landDest ~= dest) and (p0 - landDest).Magnitude or initFlatDist
if allowFlightInit then
 local rushingInit = state.rushMountUntil and os.clock() < state.rushMountUntil
 local elevDrop = math.abs(dest.Y - p0.Y) > 25 and initFlatDist > 30
 local mountDist = inCaveInit and 28 or (rushingInit and 45 or (elevDrop and 55 or 95))
 local dismountDist = inCaveInit and 16 or (rushingInit and 12 or 38)
if not (inSectInit and not destInSect) and (initDist3D > mountDist or initLandDist > mountDist) and initLandDist > dismountDist and hasFlightClearance(p0, wallExclude, inCaveInit, groundExclude) then
ensureFlight(true)
char, hum, hrp = getChar()
if not hrp then return false end
p0 = hrp.Position
elseif initFlatDist <= dismountDist and isFlightBusyOrResidual(hum, hrp) then
ensureFlight(false)
char, hum, hrp = getChar()
if not hrp then return false end
p0 = hrp.Position
end
elseif isFlightBusyOrResidual(hum, hrp) then
ensureFlight(false)
char, hum, hrp = getChar()
if not hrp then return false end
p0 = hrp.Position
end
safeRequestStreamAround(dest, 0)
 local savedCollide = {}
 local noclipActive = false
 local emergencyNoclipUntil = 0
 local escapeTarget, escapeUntil = nil, 0
 local function setCharNoclip(on)
 local c = lp.Character
if not c then return end
if on and not noclipActive then
noclipActive = true
for _, d in ipairs(c:GetDescendants()) do
if d:IsA("BasePart") then
if savedCollide[d] == nil then savedCollide[d] = d.CanCollide end
d.CanCollide = false
end
end
elseif not on and noclipActive then
noclipActive = false
for part, origCollide in pairs(savedCollide) do
if part and part.Parent then
pcall(function() part.CanCollide = origCollide end)
end
end
savedCollide = {}
end
end
 local reg = getgenv().__TocActiveTravelCleanups
if not reg then
reg = {}
getgenv().__TocActiveTravelCleanups = reg
end
for prevCleanup in pairs(reg) do
pcall(prevCleanup)
end
if state._travelCleanup then state._travelCleanup() end
 local myLoopGen = state.loopGen
 local conn, noclipConn
 local travelClosed = false
 local cleanupTravel
cleanupTravel = function()
if travelClosed then return end
travelClosed = true
reg[cleanupTravel] = nil
if conn then conn:Disconnect() end
if noclipConn then noclipConn:Disconnect() end
setCharNoclip(false)
if state._travelCleanup == cleanupTravel then
state._travelCleanup = nil
end
pcall(function() RunService:UnbindFromRenderStep("TocFlightSteer") end)
clearFlightAttrs()
end
state._travelCleanup = cleanupTravel
reg[cleanupTravel] = true
noclipConn = RunService.Stepped:Connect(function()
if travelClosed or not state.running or not state.autoQuest or state.loopGen ~= myLoopGen then
cleanupTravel()
return
end
 local nowS = os.clock()
 local wantNoclip = state.autoNoclip or (nowS < emergencyNoclipUntil)
if not state.autoNoclip then
 local c = lp.Character
 local r = c and c:FindFirstChild("HumanoidRootPart")
if r then
if isTrappedInGeometry(r.Position, wallExclude, c) then
emergencyNoclipUntil = math.max(emergencyNoclipUntil, nowS + 0.45)
wantNoclip = true
 local esc = (escapeTarget and nowS < escapeUntil) and escapeTarget
or findEscapePoint(r.Position, dest, wallExclude, groundExclude, isInCaveNow(), isFlyingNow(), c)
if esc then
escapeTarget = esc
escapeUntil = nowS + 0.85
 local h = c:FindFirstChildOfClass("Humanoid")
if isFlyingNow() then
r.CFrame = CFrame.new(r.Position:Lerp(esc, math.min(0.45, 12 / math.max(1, (esc - r.Position).Magnitude))))
elseif h and h.Health > 0 then
h.WalkSpeed = math.max(h.WalkSpeed, 32)
h:MoveTo(esc)
end
end
elseif not wantNoclip then
escapeTarget = nil
end
end
end
if wantNoclip then
if not noclipActive then setCharNoclip(true) end
 local c = lp.Character
if c then
for _, d in ipairs(c:GetDescendants()) do
if d:IsA("BasePart") and d.CanCollide then
if savedCollide[d] == nil then savedCollide[d] = true end
d.CanCollide = false
end
end
 local r = c:FindFirstChild("HumanoidRootPart")
if r and not isFlyingNow() and not isInCaveNow() and not roofedDest then
 local surfHit = rayFloor(Vector3.new(r.Position.X, math.max(r.Position.Y + 8, dest.Y + 14), r.Position.Z), -32, groundExclude)
if surfHit and dest.Y >= surfHit.Position.Y - 4 and r.Position.Y < surfHit.Position.Y + 2.8 then
 local v = r.AssemblyLinearVelocity
r.AssemblyLinearVelocity = Vector3.new(v.X, math.max(0, v.Y), v.Z)
r.CFrame = CFrame.new(r.Position.X, surfHit.Position.Y + 3.2, r.Position.Z)
end
end
end
elseif noclipActive then
setCharNoclip(false)
end
end)
if lp:GetAttribute("IsSprinting") ~= true then
pcall(function() R.SetSprinting:FireServer(true) end)
end
 local flyWasActive = isFlyingNow()
 local prevFlyingFrame = flyWasActive
 local travelStart = os.clock()
 local speed = 38
 local useCFrame = false
 local arrived = false
 local done = false
 local lastStream = 0
 local lastScan = 0
 local lastJump = 0
 local lastAirJump = 0
 local airJumps = 0
 local lastDash = 0
 local lastLookahead = 0
 local lastSmartDetour = 0
 local mountPending = false
 local steerAim = nil
 local lastProgressT = os.clock()
 local lastProgressPos = hrp.Position
 local anchorT = os.clock()
 local anchorPos = hrp.Position
 local wallHitDist = nil
 local clearSince = 0
 local stuckStage = 0
 local flyCtx = {
prefSide = 0,
hoverDescendSince = 0,
landingMode = false,
landingStallSince = 0,
forceClimbUntil = 0,
lastFlightToggle = os.clock(),
dismountPending = false,
lowHeadroomSince = 0,
walkGridDone = false,
}
 local waypoints = nil
 local wpNodeIds = nil
 local wpIdx = 1
 local hasCaveRoute = false
 local hasLearnedRoute = false
 local recordedPts = (state.autoRouteMemory and not flyWasActive and hrp) and { p0 } or {}
 local function spliceSmartDetour(cur, inCave, allowHop)
 local hopTarget = (waypoints and wpIdx <= #waypoints) and waypoints[wpIdx] or dest
 local replaceIdx = false
if waypoints and wpIdx < #waypoints then
 local wpFlat = Vector2.new(hopTarget.X - cur.X, hopTarget.Z - cur.Z).Magnitude
if wpFlat < 40 then
hopTarget = waypoints[wpIdx + 1]
replaceIdx = true
end
end
 local hop = computeGridPath(cur, hopTarget, wallExclude, groundExclude, inCave, allowHop)
if not hop then return false end
if waypoints and wpIdx <= #waypoints then
if replaceIdx then table.remove(waypoints, wpIdx) end
for ri = #hop, 1, -1 do
table.insert(waypoints, wpIdx, hop[ri])
end
else
waypoints = hop
wpIdx = 1
end
return true
end
 local landedForRoof = false
 local hasRoofWaypoints = false
 local function buildDoorInWaypoints(curPos)
if destInSect and not isInsideSectHall(curPos) then
 local wps = {}
if curPos.Z < -134 or math.abs(curPos.X - 1000) > 55 then
 local pre = computeGridPath(curPos, SECT_HALL_DOOR[1], wallExclude, groundExclude, false, false)
if pre then
for _, pt in ipairs(pre) do table.insert(wps, pt) end
else
table.insert(wps, landDest)
end
end
if curPos.Z > -112 or curPos.Z < -134 or math.abs(curPos.X - 1000) > 55 then
table.insert(wps, SECT_HALL_DOOR[1])
end
if curPos.Z > -131 or curPos.Z < -134 or math.abs(curPos.X - 1000) > 55 then
table.insert(wps, SECT_HALL_DOOR[2])
end
table.insert(wps, SECT_HALL_DOOR[3])
table.insert(wps, dest)
return wps
elseif roofedDest then
return computeGridPath(curPos, dest, wallExclude, groundExclude, false, false)
end
return nil
end
if inSectInit and not destInSect then
waypoints = { SECT_HALL_DOOR[3], SECT_HALL_DOOR[2], SECT_HALL_DOOR[1], dest }
hasRoofWaypoints = true
elseif not flyWasActive and (destInSect or roofedDest) and not inSectInit then
waypoints = buildDoorInWaypoints(p0)
hasRoofWaypoints = waypoints ~= nil
end
if not waypoints and inCaveInit then
waypoints = computeCaveWaypoints(p0, dest, wallExclude, groundExclude, flyWasActive)
if waypoints then
hasCaveRoute = true
end
end
if not waypoints and not (destInSect and not inSectInit) and state.autoRouteMemory and not flyWasActive then
waypoints, wpNodeIds = computeLearnedWaypoints(p0, dest, inCaveInit, wallExclude, groundExclude)
if waypoints then
hasLearnedRoute = true
end
end
if not waypoints and not (destInSect and not inSectInit) and state.autoScanAvoid and not state.autoNoclip then
 local initFlat = Vector2.new(dest.X - p0.X, dest.Z - p0.Z).Magnitude
 local surfCheck = (not inCaveInit) and (not flyWasActive or initFlat <= 150)
 local surfRoofed = surfCheck and (rayCeiling(p0 + Vector3.new(0, 1.0, 0), 110, groundExclude) ~= nil or rayCeiling(dest + Vector3.new(0, 1.0, 0), 110, groundExclude) ~= nil)
 local flatVec = Vector3.new(dest.X - p0.X, 0, dest.Z - p0.Z)
 local surfBlocked = surfCheck and initFlat <= 260 and flatVec.Magnitude > 6
and rayCollidable(p0 + Vector3.new(0, 2.0, 0), flatVec.Unit * math.min(55, initFlat), wallExclude) ~= nil
 local surfNearDanger = false
if surfCheck then
for _, dg in ipairs(getDangerMobs(state.activeFightMob)) do
if dg.rank == "SuperBoss" and (Vector2.new(p0.X - dg.pos.X, p0.Z - dg.pos.Z).Magnitude < dg.avoidRad + 40
or Vector2.new((p0.X + dest.X) * 0.5 - dg.pos.X, (p0.Z + dest.Z) * 0.5 - dg.pos.Z).Magnitude < dg.avoidRad) then
surfNearDanger = true
break
end
end
end
if inCaveInit or surfRoofed or surfBlocked or surfNearDanger or (not flyWasActive and initFlat <= 260) or (not flyWasActive and dest.Y - p0.Y > 18 and initFlat <= 380) then
waypoints = computeGridPath(p0, dest, wallExclude, groundExclude, inCaveInit, flyWasActive)
end
end
 local cachedDir = Vector3.new(dest.X - p0.X, 0, dest.Z - p0.Z)
cachedDir = cachedDir.Magnitude > 0.05 and cachedDir.Unit or Vector3.new(0, 0, -1)
 local cachedDirectClear = true
 local cachedLowCurb = false
 local cachedClearance = 16
pcall(function() RunService:UnbindFromRenderStep("TocFlightSteer") end)
RunService:BindToRenderStep("TocFlightSteer", Enum.RenderPriority.Input.Value, function()
if steerAim and state.running and state.autoQuest and isFlyingNow() then
 local cam = workspace.CurrentCamera
if cam then
 local cp = cam.CFrame.Position
 local curLook = cam.CFrame.LookVector
 local smoothAlpha = isInCaveNow() and 0.78 or 0.55
 local smoothLook = curLook:Lerp(steerAim, smoothAlpha)
if smoothLook.Magnitude > 0.01 then
cam.CFrame = CFrame.lookAt(cp, cp + smoothLook.Unit)
else
cam.CFrame = CFrame.lookAt(cp, cp + steerAim)
end
end
end
end)
conn = RunService.Heartbeat:Connect(function(dt)
if travelClosed or done or not state.running or not state.autoQuest or state.loopGen ~= myLoopGen then
done = true
cleanupTravel()
return
end
if not _skipCaveCheck and isInTrialOrBreakthrough() then
done = true
cleanupTravel()
return
end
if stopCond and stopCond() then
done = true
cleanupTravel()
return
end
 local c, hm, root = getChar()
if not root then
done = true
cleanupTravel()
return
end
hm.Sit = false
hm.PlatformStand = false
 local cur = root.Position
 local flat = Vector3.new(dest.X - cur.X, 0, dest.Z - cur.Z)
 local flatDist = flat.Magnitude
 local fullDist = (dest - cur).Magnitude
 local flying = isFlyingNow()
if flying then
flyWasActive = true
recordedPts = {}
end
if not flying and (fullDist <= 5 or (flatDist <= 5 and math.abs(cur.Y - dest.Y) <= 10)) then
root.AssemblyLinearVelocity = Vector3.zero
if fullDist <= 6 then
 local flArr = (not isInCaveNow()) and rayFloor(Vector3.new(dest.X, dest.Y + 10, dest.Z), -24, groundExclude) or nil
 local safeY = (flArr and dest.Y >= flArr.Position.Y - 4) and math.max(dest.Y, flArr.Position.Y + 3.2) or dest.Y
root.CFrame = CFrame.new(dest.X, safeY, dest.Z)
end
arrived = true
done = true
cleanupTravel()
return
end
 local inCave = isInCaveNow()
 local now = os.clock()
if prevFlyingFrame and not flying and not inCave and not hasLearnedRoute and not hasCaveRoute then
if destInSect or roofedDest then
landedForRoof = true
waypoints = buildDoorInWaypoints(cur)
hasRoofWaypoints = waypoints ~= nil
wpIdx = 1
flyCtx.walkGridDone = true
else
waypoints = nil
wpIdx = 1
flyCtx.walkGridDone = false
end
end
prevFlyingFrame = flying
if waypoints and wpIdx <= #waypoints then
 local wpTolXZ = flying and ((inCave and wpIdx < #waypoints) and 22 or 15)
or ((hasRoofWaypoints and wpIdx < #waypoints) and 5.0 or ((inCave and wpIdx < #waypoints) and 18 or 11))
 local wpUpY = (flying and not inCave) and 600 or (flying and 26 or 18)
 local wpDnY = (inCave or flying) and 24 or 999
while wpIdx <= #waypoints do
 local wp = waypoints[wpIdx]
if Vector2.new(wp.X - cur.X, wp.Z - cur.Z).Magnitude <= wpTolXZ
and cur.Y <= wp.Y + wpUpY and cur.Y >= wp.Y - wpDnY then
wpIdx = wpIdx + 1
else
break
end
end
if not (hasRoofWaypoints and wpIdx < #waypoints) then
if not flying then
 local curToDest = Vector2.new(dest.X - cur.X, dest.Z - cur.Z)
while wpIdx < #waypoints do
 local wp = waypoints[wpIdx]
 local nextWp = waypoints[wpIdx + 1]
 local curToWp = Vector2.new(wp.X - cur.X, wp.Z - cur.Z)
 local wpToDest = Vector2.new(dest.X - wp.X, dest.Z - wp.Z)
if curToDest.Magnitude > 1 and curToDest.Magnitude < wpToDest.Magnitude + 4 and curToWp:Dot(curToDest) < -20 then
if isRouteSegmentClear(cur, nextWp, wallExclude, groundExclude, inCave) then
wpIdx = wpIdx + 1
else
break
end
else
break
end
end
end
 local lookaheadInt = flying and 0.16 or 0.25
if wpIdx < #waypoints and stuckStage == 0 and now - lastLookahead >= lookaheadInt then
lastLookahead = now
 local clearFn = flying and isFlightSegmentClear or isRouteSegmentClear
for probe = math.min(#waypoints, wpIdx + 6), wpIdx + 1, -1 do
if clearFn(cur, waypoints[probe], wallExclude, groundExclude, inCave) then
if not flying and hasLearnedRoute and wpNodeIds and wpNodeIds[wpIdx - 1] and wpNodeIds[probe] then
linkGraphNodes(wpNodeIds[wpIdx - 1], wpNodeIds[probe], (waypoints[probe] - waypoints[wpIdx - 1]).Magnitude)
end
wpIdx = probe
break
end
end
end
end
end
 local activeTarget = (waypoints and wpIdx <= #waypoints) and waypoints[wpIdx] or dest
 local isFinalLeg = (not waypoints) or (wpIdx >= #waypoints)
if flying then
 local flyTarget = isFinalLeg and landDest or activeTarget
steerAim = stepFlightControl(cur, root, hm, flyTarget, landDest, isFinalLeg, inCave, wallExclude, groundExclude, flyCtx)
 local flyFlat = Vector2.new(flyTarget.X - cur.X, flyTarget.Z - cur.Z).Magnitude
if state.autoScanAvoid and not (state.autoNoclip or now < emergencyNoclipUntil)
and flyFlat > (inCave and 20 or 16) and now - lastSmartDetour >= 1.5
and (flyCtx.lastFwdClr or 99) < (inCave and 16 or 20)
and (not flyCtx.lastOverOk or (flyCtx.lastHeadroom or 99) < 18)
and ((flyCtx.lastScanClr or 99) < 17 or math.abs(flyCtx.lastScanAng or 0) > 65) then
lastSmartDetour = now
if not spliceSmartDetour(cur, inCave, true) and (flyCtx.lastScanClr or 99) < 7 then
 local esc = findEscapePoint(cur, dest, wallExclude, groundExclude, inCave, true, lp.Character)
if esc then
emergencyNoclipUntil = now + 0.9
setCharNoclip(true)
flyCtx.escapeUntil = now + 0.9
end
end
end
else
steerAim = nil
flyCtx.hoverDescendSince = 0
flyCtx.landingMode = false
flyCtx.landingStallSince = 0
flyCtx.landingMinY = nil
flyCtx.lowHeadroomSince = 0
flyCtx.prevDir = nil
flyCtx.lastFwdClr = nil
flyCtx.lastScanClr = nil
flyCtx.lastScanAng = nil
flyCtx.lastOverOk = nil
clearFlightAttrs()
 local blockRoofFly = landedForRoof or (hasRoofWaypoints and wpIdx < #waypoints)
or ((destInSect and not inSectInit) and cur.Y <= landDest.Y + 26 and (cur - landDest).Magnitude <= 140)
 local allowFlightNow = state.autoFlight and (not inCave or state.autoCaveFlight) and not useCFrame and not isInTrialOrBreakthrough() and not blockRoofFly
 local mountDist = inCave and 28 or (flyWasActive and 135 or 95)
 local flatMountDist = inCave and 24 or (flyWasActive and 130 or 90)
 local verticalDropOnly = (not inCave) and flatDist <= 65 and cur.Y >= landDest.Y - 12
if allowFlightNow
and (not verticalDropOnly)
and (fullDist > mountDist or flatDist > flatMountDist)
and not mountPending and now - flyCtx.lastFlightToggle > 1.4
and hasFlightClearance(cur, wallExclude, inCave, groundExclude) then
flyCtx.lastFlightToggle = now
mountPending = true
task.spawn(function()
pcall(function() ensureFlight(true) end)
mountPending = false
end)
end
if not waypoints and state.autoScanAvoid and not state.autoNoclip and not useCFrame then
if inCave then
waypoints = computeCaveWaypoints(cur, dest, wallExclude, groundExclude, false)
if waypoints then
hasCaveRoute = true
else
waypoints = computeGridPath(cur, dest, wallExclude, groundExclude, inCave, false)
end
wpIdx = 1
elseif not flyCtx.walkGridDone then
 local flatWalkVec = Vector3.new(dest.X - cur.X, 0, dest.Z - cur.Z)
 local needWalkGrid = (dest.Y - cur.Y > 18 and flatDist <= 380)
or (flatDist <= 140 and (rayCeiling(dest + Vector3.new(0, 1.0, 0), 110, groundExclude) ~= nil
or (flatWalkVec.Magnitude > 6 and rayCollidable(cur + Vector3.new(0, 2.5, 0), flatWalkVec.Unit * math.min(48, flatDist), wallExclude) ~= nil)))
if needWalkGrid then
flyCtx.walkGridDone = true
waypoints = computeGridPath(cur, dest, wallExclude, groundExclude, false, false)
wpIdx = 1
end
end
end
activeTarget = (waypoints and wpIdx <= #waypoints) and waypoints[wpIdx] or dest
 local activeFlat = Vector3.new(activeTarget.X - cur.X, 0, activeTarget.Z - cur.Z)
 local activeFlatDist = activeFlat.Magnitude
 local useScan = state.autoScanAvoid and not (state.autoNoclip or now < emergencyNoclipUntil)
 local scanInterval = hasLearnedRoute and 0.14 or 0.08
if useScan then
if activeFlatDist < 7 then
cachedDir = activeFlatDist > 0.05 and activeFlat.Unit or flat.Unit
cachedDirectClear = true
cachedLowCurb = false
cachedClearance = activeFlatDist
elseif now - lastScan >= scanInterval then
lastScan = now
 local bestDir, bestAng, dirClr, lowCurb, clr, fwdClr, overOk = scanBestDirection(cur, activeTarget, wallExclude, groundExclude, flyCtx.prefSide, inCave, cachedDir, false, hasRoofWaypoints and wpIdx < #waypoints)
cachedDir = bestDir
cachedDirectClear = dirClr
cachedLowCurb = lowCurb
cachedClearance = clr
if dirClr then
if clearSince == 0 then clearSince = now end
if (not wallHitDist or flatDist < wallHitDist - 10) and now - clearSince > 0.45 then
flyCtx.prefSide = 0
wallHitDist = nil
end
else
clearSince = 0
if not wallHitDist then wallHitDist = flatDist end
if flyCtx.prefSide == 0 and bestAng ~= 0 then
flyCtx.prefSide = (bestAng > 0) and 1 or -1
end
if not (hasRoofWaypoints and wpIdx < #waypoints) and not lowCurb and not overOk and activeFlatDist > 16 and now - lastSmartDetour >= 1.5
and (fwdClr or clr) < 13 and (clr < 12 or math.abs(bestAng) > 65) then
lastSmartDetour = now
 local okDet = spliceSmartDetour(cur, inCave, false)
if not okDet and clr < 6.5 then
 local esc = findEscapePoint(cur, dest, wallExclude, groundExclude, inCave, false, lp.Character)
if esc then
emergencyNoclipUntil = now + 1.0
setCharNoclip(true)
hm:MoveTo(esc)
end
end
if okDet then
activeTarget = (waypoints and wpIdx <= #waypoints) and waypoints[wpIdx] or dest
activeFlat = Vector3.new(activeTarget.X - cur.X, 0, activeTarget.Z - cur.Z)
activeFlatDist = activeFlat.Magnitude
end
end
end
end
else
cachedDir = activeFlatDist > 0.05 and activeFlat.Unit or flat.Unit
cachedDirectClear = true
cachedLowCurb = false
cachedClearance = 16
end
if not useCFrame then
hm.WalkSpeed = (hasLearnedRoute and stuckStage == 0) and 44 or (inCave and 40 or speed)
 local steerDist = math.min(activeFlatDist, 20)
 local targetY = cur.Y < (SEA_Y + 1) and math.max(activeTarget.Y, SEA_Y + 4) or activeTarget.Y
hm:MoveTo(Vector3.new(cur.X + cachedDir.X * steerDist, targetY, cur.Z + cachedDir.Z * steerDist))
if hm.FloorMaterial ~= Enum.Material.Air then
airJumps = 0
end
 local onWater = (cur.Y < SEA_Y + 1.5 and lp:GetAttribute("Skill_WaterRunning_Active") == true)
 local needHop = onWater or cachedLowCurb
 local roofWalk = (hasRoofWaypoints and wpIdx < #waypoints) or isInsideSectHall(cur)
if not inCave and state.autoJumpTravel then
if activeTarget.Y > cur.Y + 3.5 or (not roofWalk and ((not cachedDirectClear) or (flatDist > 22 and now - lastJump >= 1.05))) then
needHop = true
end
if not roofWalk and hm.FloorMaterial == Enum.Material.Air and airJumps < 4 and now - lastAirJump >= 0.45
and (not cachedDirectClear or activeTarget.Y > cur.Y + 4 or stuckStage >= 1) then
lastAirJump = now
airJumps = airJumps + 1
task.spawn(function()
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
task.wait(0.05)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
end)
end
end
if cachedDirectClear and activeFlatDist >= 26 and flatDist > 26
and (inCave or (state.autoJumpTravel and cachedClearance >= 14))
and not roofWalk and not cachedLowCurb
and math.abs(activeTarget.Y - cur.Y) <= (inCave and 18 or 8)
and hm.FloorMaterial ~= Enum.Material.Air
and now - lastDash >= (hasLearnedRoute and 1.55 or 1.7)
and lp:GetAttribute("IsFlightBoosting") ~= true
and lp:GetAttribute("FlightBoostHeld") ~= true
and lp:GetAttribute("IsAbsoluteZeroDomainGrowing") ~= true
and lp:GetAttribute("IsSoulflameDomainGrowing") ~= true then
 local dashProbeLen = inCave and 38 or 24
 local dashOk = not rayCollidable(cur + Vector3.new(0, 2.2, 0), cachedDir * dashProbeLen, wallExclude)
if dashOk and inCave then
 local midFl = rayFloor(cur + cachedDir * 20 + Vector3.new(0, 12, 0), -36, groundExclude)
if not midFl or midFl.Position.Y < 480 then
dashOk = false
end
end
 local dashId = state.dashSkillId or "QiDash"
if dashOk and not state.combatBlocking and lp:GetAttribute("IsBlocking") ~= true
and (dashId ~= "QiDash" or not isInWaterForDash(hm, root, groundExclude)) then
lastDash = now
state.lastSkillUse[dashId] = now
 local lv, rv = root.CFrame.LookVector, root.CFrame.RightVector
 local f = cachedDir:Dot(Vector3.new(lv.X, 0, lv.Z))
 local rt = cachedDir:Dot(Vector3.new(rv.X, 0, rv.Z))
 local dStr = math.abs(f) >= math.abs(rt) and (f >= 0 and "Forward" or "Backward") or (rt >= 0 and "Right" or "Left")
pcall(function()
R.RequestSkill:FireServer(dashId, "Cast", {
direction = dStr,
lockTarget = nil,
})
end)
end
end
if needHop then
lastJump = now
hm.Jump = true
end
else
 local stepSpeed = math.min(speed, 28)
 local maxStep = stepSpeed * math.min(dt, 0.05)
 local stepDir = cachedDir
 local noclipNow = state.autoNoclip or (now < emergencyNoclipUntil)
 local fwdHit = (not noclipNow) and rayCollidable(cur + Vector3.new(0, 1.5, 0), stepDir * 4.5, wallExclude) or nil
 local moveVec
if fwdHit then
 local topClimb = (not inCave) and rayFloor(cur + stepDir * 4 + Vector3.new(0, 35, 0), -50, groundExclude) or nil
if topClimb and topClimb.Position.Y > cur.Y + 2 and topClimb.Position.Y <= cur.Y + 26 and activeTarget.Y > cur.Y + 6 then
moveVec = (stepDir * 0.45 + Vector3.new(0, 0.9, 0)).Unit * maxStep
else
 local rVec = Vector3.new(-stepDir.Z, 0, stepDir.X)
 local side = (flyCtx.prefSide ~= 0) and (rVec * flyCtx.prefSide) or rVec
if rayCollidable(cur + Vector3.new(0, 1.5, 0), side * 5, wallExclude) then
side = -side
end
moveVec = (side * 0.85 + Vector3.new(0, 0.45, 0)).Unit * maxStep
end
elseif noclipNow and math.abs(cur.Y - activeTarget.Y) > 6 and activeFlatDist <= 28 then
 local toDest = activeTarget - cur
moveVec = toDest.Magnitude > maxStep and (toDest.Unit * maxStep) or toDest
else
 local step = stepDir * maxStep
 local nx = cur.X + step.X
 local nz = cur.Z + step.Z
 local rayStartY = inCave and (cur.Y + 12) or (math.abs(cur.Y - activeTarget.Y) <= 12 and (math.max(cur.Y, activeTarget.Y) + 7) or math.max(cur.Y + 45, activeTarget.Y + 15))
 local rayDepth = inCave and -95 or -350
 local gRay = rayFloor(Vector3.new(nx, rayStartY, nz), rayDepth, groundExclude)
 local groundY = gRay and gRay.Position.Y or (inCave and cur.Y or SEA_Y)
 local safeY = inCave and math.max(groundY + 3.2, 495) or math.max(groundY + 3.2, SEA_Y + 2.95)
 local dy = safeY - cur.Y
if activeFlatDist < 20 then
 local alpha = math.clamp(1 - (activeFlatDist / 20), 0, 1)
dy = (safeY + (activeTarget.Y - safeY) * alpha) - cur.Y
end
moveVec = Vector3.new(step.X, math.clamp(dy, -maxStep, maxStep), step.Z)
if moveVec.Magnitude > maxStep then
moveVec = moveVec.Unit * maxStep
end
end
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = CFrame.new(cur + moveVec)
end
end
if state.autoRouteMemory and not flying and not noclipActive and stuckStage < 2
and inCave == inCaveInit then
 local lastRec = recordedPts[#recordedPts]
 local minStep = inCave and 16 or 28
if hm.FloorMaterial ~= Enum.Material.Air or rayFloor(cur, -8, groundExclude) ~= nil then
if not lastRec or (cur - lastRec).Magnitude >= minStep then
table.insert(recordedPts, cur)
end
end
end
if now - lastStream > 2.5 then
lastStream = now
safeRequestStreamAround(root.Position, 0)
end
 local progressInterval = inCave and 0.9 or 0.8
if now - lastProgressT > progressInterval then
 local moved = (root.Position - lastProgressPos).Magnitude
 local minMoved = inCave and 2.5 or 3.5
if not flying then
if moved < minMoved and flatDist > 10 then
hm.Jump = true
elseif moved >= 12 and useCFrame and cachedDirectClear then
useCFrame = false
end
end
lastProgressT = now
lastProgressPos = root.Position
end
if flying and root.Anchored and (now - flyCtx.lastFlightToggle) < 5.5 then
anchorT = now
anchorPos = root.Position
end
 local stallWindow = flying and 2.0 or 1.8
if now - anchorT >= stallWindow then
 local anchorDist = (root.Position - anchorPos).Magnitude
if anchorDist < 6 and fullDist > 6 then
stuckStage = stuckStage + 1
if flying then
if stuckStage == 1 then
if inCave and hasLearnedRoute and wpNodeIds then
penalizeRouteEdge(wpNodeIds[wpIdx - 1], wpNodeIds[wpIdx])
hasLearnedRoute = false
wpNodeIds = nil
 local cw = computeCaveWaypoints(cur, dest, wallExclude, groundExclude, flying)
if cw then hasCaveRoute = true end
waypoints = cw or computeGridPath(cur, dest, wallExclude, groundExclude, true, true)
wpIdx = 1
elseif inCave then
if not spliceSmartDetour(cur, true, true) then
 local cw = computeCaveWaypoints(cur, dest, wallExclude, groundExclude, flying)
if cw then hasCaveRoute = true end
waypoints = cw or computeGridPath(cur, dest, wallExclude, groundExclude, true, true)
wpIdx = 1
end
else
flyCtx.forceClimbUntil = now + 1.4
end
elseif stuckStage >= 2 and not flyCtx.dismountPending and now - flyCtx.lastFlightToggle > 0.85 then
clearFlightAttrs()
flyCtx.lastFlightToggle = now
flyCtx.dismountPending = true
task.spawn(function()
pcall(function() ensureFlight(false) end)
flyCtx.dismountPending = false
end)
 local cw = inCave and computeCaveWaypoints(cur, dest, wallExclude, groundExclude, flying) or nil
if cw then hasCaveRoute = true end
waypoints = inCave and (cw or computeGridPath(cur, dest, wallExclude, groundExclude, true, false)) or nil
wpIdx = 1
end
elseif stuckStage == 1 then
if hasRoofWaypoints and wpIdx < #waypoints and destInSect and not isInsideSectHall(cur) then
waypoints = buildDoorInWaypoints(cur)
wpIdx = 1
elseif hasRoofWaypoints and wpIdx < #waypoints and not destInSect and isInsideSectHall(cur) then
waypoints = { SECT_HALL_DOOR[3], SECT_HALL_DOOR[2], SECT_HALL_DOOR[1], dest }
wpIdx = 1
elseif hasLearnedRoute and wpNodeIds then
penalizeRouteEdge(wpNodeIds[wpIdx - 1], wpNodeIds[wpIdx])
hasLearnedRoute = false
wpNodeIds = nil
 local cw = inCave and computeCaveWaypoints(cur, dest, wallExclude, groundExclude, flying) or nil
if cw then hasCaveRoute = true end
waypoints = cw or computeGridPath(cur, dest, wallExclude, groundExclude, inCave, false)
wpIdx = 1
elseif flatDist <= 22 and cur.Y > dest.Y + 8 and not inCave then
 local offPt = nil
for a = 0, 315, 45 do
 local r = math.rad(a)
 local cand = Vector3.new(cur.X + math.cos(r) * 40, dest.Y + 2, cur.Z + math.sin(r) * 40)
 local cRoof = rayCeiling(cand + Vector3.new(0, 1.5, 0), 120, groundExclude) or rayFloor(cand + Vector3.new(0, 120, 0), -110, groundExclude)
 local fl = rayFloor(cand + Vector3.new(0, 14, 0), -36, groundExclude)
if (not cRoof or cRoof.Position.Y <= dest.Y + 8) and fl and fl.Position.Y <= dest.Y + 8
and not rayCollidable(cur + Vector3.new(0, 2, 0), Vector3.new(math.cos(r) * 40, 0, math.sin(r) * 40), wallExclude) then
offPt = Vector3.new(cand.X, fl.Position.Y + 2, cand.Z)
break
end
end
waypoints = offPt and {offPt, dest} or (landDest ~= dest and {landDest, dest} or nil)
wpIdx = 1
if not waypoints then useCFrame = true end
else
if inCave and hasCaveRoute and waypoints and wpIdx < #waypoints then
 local nextChamber = waypoints[wpIdx]
 local hopWps = computeGridPath(cur, nextChamber, wallExclude, groundExclude, inCave)
if hopWps then
for ri = #hopWps, 1, -1 do
table.insert(waypoints, wpIdx, hopWps[ri])
end
else
useCFrame = true
end
else
 local newWps = computeGridPath(cur, dest, wallExclude, groundExclude, inCave)
if newWps then
waypoints = newWps
wpIdx = 1
else
if not inCave then waypoints = nil end
useCFrame = true
end
end
end
lastScan = 0
elseif stuckStage == 2 then
if not inCave then
waypoints = nil
elseif not (waypoints and wpIdx <= #waypoints) then
waypoints = computeCaveWaypoints(cur, dest, wallExclude, groundExclude, flying)
if waypoints then hasCaveRoute = true end
wpIdx = 1
end
if flatDist <= 24 and cur.Y > dest.Y + 8 and not inCave then
useCFrame = true
emergencyNoclipUntil = now + 2.5
elseif not useCFrame then
useCFrame = true
else
flyCtx.prefSide = (flyCtx.prefSide ~= 0) and -flyCtx.prefSide or 1
wallHitDist = flatDist
end
lastScan = 0
elseif stuckStage >= 3 then
emergencyNoclipUntil = now + 2.5
useCFrame = true
flyCtx.prefSide = (flyCtx.prefSide ~= 0) and -flyCtx.prefSide or 1
lastScan = 0
end
elseif anchorDist >= 9 then
stuckStage = 0
end
anchorT = now
anchorPos = root.Position
end
end)
 local evadeTriggered = false
while not done and not travelClosed do
touchLoopBeat()
 local nowLoop = os.clock()
if nowLoop - travelStart > (flyWasActive and 65 or 45) then
done = true
break
end
 local gEv = (not state.evadingDanger) and (getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded)
if gEv and (nowLoop - (state.lastTravelDangerChk or 0) >= 0.35) then
state.lastTravelDangerChk = nowLoop
if gEv(state.activeFightMob, {travelCheck = true, dest = dest, dryRun = true}) then
evadeTriggered = true
done = true
break
end
end
maybeAutoCaveFlightFloatingSword()
task.wait(0.05)
end
steerAim = nil
if travelClosed and not done then return false end
cleanupTravel()
if evadeTriggered then
 local gEv = getgenv().__TocEnv and getgenv().__TocEnv.evadeLethalBossIfNeeded
if gEv then
gEv(state.activeFightMob, {travelCheck = true, dest = dest})
end
if isFlyingNow() then ensureFlight(false) end
pcall(function()
if not isInTrialOrBreakthrough() then
hum.WalkSpeed = prevWalkSpeed
if hrp and hrp.Parent then hum:MoveTo(hrp.Position) end
end
end)
return false
end
 local dt0 = os.clock()
while flyCtx.dismountPending and os.clock() - dt0 < 1.9 do
task.wait(0.03)
end
 local _, humLand, hrpLand = getChar()
if isFlightBusyOrResidual(humLand, hrpLand) then
ensureFlight(false)
end
pcall(function()
 local _, hNow, rNow = getChar()
if hNow then hum = hNow end
if rNow then hrp = rNow end
if not isInTrialOrBreakthrough() then
hum.WalkSpeed = prevWalkSpeed
if hrp and hrp.Parent then
if flyWasActive then hrp.AssemblyLinearVelocity = Vector3.zero end
hum:MoveTo(hrp.Position)
end
end
end)
 local lastPt = recordedPts[#recordedPts]
if state.autoRouteMemory and #recordedPts >= 2 and (not inCaveInit or not flyWasActive) and not (inSectInit or destInSect) then
if arrived and (dest - p0).Magnitude >= 40 then
if not rayCollidable(lastPt + Vector3.new(0, 2, 0), dest - lastPt, wallExclude) then
table.insert(recordedPts, dest)
end
recordLearnedRoute(recordedPts, inCaveInit, wallExclude, groundExclude)
elseif not arrived and #recordedPts >= 5 and (lastPt - p0).Magnitude >= 80 and hum and hum.Health > 0 then
recordLearnedRoute(recordedPts, inCaveInit, wallExclude, groundExclude)
end
end
if arrived then
 local rushing = state.rushMountUntil and os.clock() < state.rushMountUntil
if flyWasActive then
if not rushing then task.wait(0.2) end
 local _, hm2, r2 = getChar()
 local walkTol = rushing and 8.5 or 5.5
if hm2 and r2 and (r2.Position - dest).Magnitude > walkTol then
 local st = os.clock()
while state.running and state.autoQuest and r2 and r2.Parent and (r2.Position - dest).Magnitude > walkTol and os.clock() - st < 1.2 do
hm2:MoveTo(dest)
task.wait(0.05)
end
if hm2 and r2 and r2.Parent then hm2:MoveTo(r2.Position) end
end
elseif not rushing then
task.wait(0.25)
end
end
rescueIfUnderground(dest)
return arrived
end
local function finishDialogue(timeout)
 local pg = lp:FindFirstChild("PlayerGui")
 local dlg = pg and pg:FindFirstChild("Dialogue")
if not dlg then return false end
 local t0 = os.clock()
while not dlg.Enabled and os.clock() - t0 < (timeout or 1.5) do
task.wait(0.05)
end
if not dlg.Enabled then return false end
 local cont = dlg:FindFirstChild("DialogueContinueHitbox", true)
 local btn1 = dlg:FindFirstChild("Dialogue Button 1", true)
 local btn1Hit = btn1 and btn1:FindFirstChild("DialogueChoiceHitbox")
for _ = 1, 25 do
if not dlg.Enabled or not state.running then break end
if btn1 and btn1.Visible and btn1Hit then
pcall(function() firesignal(btn1Hit.Activated) end)
elseif cont then
pcall(function() firesignal(cont.Activated) end)
end
task.wait(0.15)
end
return true
end
local function triggerPrompt(prompt, offset, fastRush)
if not prompt or not prompt.Parent then return false end
 local pPos = prompt.Parent:IsA("BasePart") and prompt.Parent.Position
or (prompt.Parent:IsA("Attachment") and prompt.Parent.WorldPosition)
or (prompt.Parent:IsA("Model") and prompt.Parent:GetPivot().Position)
if not pPos then return false end
 local prefOff = offset or Vector3.new(0, 1.5, -3.5)
 local dest = pPos + prefOff
 local actLim = math.min((tonumber(prompt.MaxActivationDistance) or 10) - 0.8, 9)
 local _, hum0, hrp = getChar()
if not hrp then return false end
if (hrp.Position - pPos).Magnitude <= actLim + 6 and isFlightBusyOrResidual(hum0, hrp) then
ensureFlight(false)
_, hum0, hrp = getChar()
if not hrp then return false end
end
if (hrp.Position - pPos).Magnitude > actLim then
 local promptStop = nil
if fastRush then
promptStop = function()
if not prompt or not prompt.Parent or not prompt.Enabled then return true end
 local _, _, rNow = getChar()
return rNow ~= nil and (rNow.Position - pPos).Magnitude <= actLim
end
end
if not travelTo(dest, promptStop) then
_, _, hrp = getChar()
if not hrp or (hrp.Position - pPos).Magnitude > math.min((tonumber(prompt.MaxActivationDistance) or 10) - 0.4, 9.6) then
return false
end
end
end
 local _, hum1, hrp1 = getChar()
hrp = hrp1
if not hrp then return false end
if isFlightBusyOrResidual(hum1, hrp) then
ensureFlight(false)
_, hum1, hrp = getChar()
if not hrp then return false end
end
 local maxTriggerRange = math.min((tonumber(prompt.MaxActivationDistance) or 10) - 0.3, 9.7)
if (hrp.Position - pPos).Magnitude > maxTriggerRange then
if hum1 and hum1.Parent then
 local walkT = os.clock()
while state.running and hrp and hrp.Parent and hum1 and hum1.Parent
and (hrp.Position - pPos).Magnitude > actLim and os.clock() - walkT < 1.4 do
hum1:MoveTo(dest)
task.wait(0.05)
end
if hrp and hrp.Parent and hum1 and hum1.Parent then hum1:MoveTo(hrp.Position) end
end
if not hrp or (hrp.Position - pPos).Magnitude > maxTriggerRange then
travelTo(dest, nil)
_, hum1, hrp = getChar()
if not hrp then return false end
if isFlightBusyOrResidual(hum1, hrp) then ensureFlight(false) end
_, hum1, hrp = getChar()
if not hrp or (hrp.Position - pPos).Magnitude > maxTriggerRange then return false end
end
end
if isFlyingNow() then return false end
if not fastRush then
 local shown = false
 local c = ProximityPromptService.PromptShown:Connect(function(p)
if p == prompt then shown = true end
end)
if Vector3.new(pPos.X - hrp.Position.X, 0, pPos.Z - hrp.Position.Z).Magnitude > 0.2 then
workspace.CurrentCamera.CFrame = CFrame.lookAt(hrp.Position + Vector3.new(0, 3, -5), pPos)
end
 local t = os.clock()
while not (shown or prompt.Enabled == false) and os.clock() - t < 0.7 do
task.wait(0.05)
end
c:Disconnect()
end
if not prompt.Enabled then return false end
 local prevStation = lp:GetAttribute("CurrentTrainingStation")
 local prevType = lp:GetAttribute("TrainingType")
 local prevShrineOpen = lp:GetAttribute("ShrinePanelOpen")
 local pg = lp:FindFirstChild("PlayerGui")
 local dlg = pg and pg:FindFirstChild("Dialogue")
fireproximityprompt(prompt)
 local holdDur = tonumber(prompt.HoldDuration) or 0
if holdDur > 0 then
task.wait(0.15)
 local triggered = (lp:GetAttribute("CurrentTrainingStation") ~= prevStation)
or (lp:GetAttribute("TrainingType") ~= prevType)
or (lp:GetAttribute("ShrinePanelOpen") ~= prevShrineOpen)
or (dlg and dlg.Enabled == true)
if not triggered and prompt.Enabled and prompt.Parent then
pcall(function() prompt:InputHoldBegin() end)
task.wait(holdDur + 0.15)
pcall(function() prompt:InputHoldEnd() end)
end
end
return true
end
do
 local e = getgenv and getgenv().__TocEnv
if not e and getgenv then
e = {}
getgenv().__TocEnv = e
end
if e then
e.travelTo = travelTo
e.triggerPrompt = triggerPrompt
end
end
local function findCaveArchPrompt(wantExit)
if not wantExit then
 local props = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Props")
 local arch = props and props:FindFirstChild("Other") and props.Other:FindFirstChild("CaveArch")
 local pr = arch and arch:FindFirstChildWhichIsA("ProximityPrompt", true)
if pr then return pr end
else
 local cave = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("Cave")
 local arches = cave and cave:FindFirstChild("Arches")
 local grottoArch = arches and arches:FindFirstChild("GrottoArch")
 local abyssArch = arches and arches:FindFirstChild("AbyssArch")
 local gPr = grottoArch and grottoArch:FindFirstChildWhichIsA("ProximityPrompt", true)
 local aPr = abyssArch and abyssArch:FindFirstChildWhichIsA("ProximityPrompt", true)
if aPr and gPr then
 local _, _, hrp = getChar()
 local p = hrp and hrp.Position
if p and isCavePos(p) and ((p.X <= -24040 and p.Z >= 35) or (p.Z >= 640 and p.X <= -23850)) then
return aPr
end
return gPr
end
if gPr then return gPr end
if aPr then return aPr end
if cave then
for _, d in ipairs(cave:GetDescendants()) do
if d:IsA("ProximityPrompt") then
 local act = tostring(d.ActionText):lower()
if act:find("exit") or act:find("leave") or d.Name == "CavePrompt" then
return d
end
end
end
end
end
for _, d in ipairs(workspace:GetDescendants()) do
if d:IsA("ProximityPrompt") then
 local act = tostring(d.ActionText):lower()
 local obj = tostring(d.ObjectText):lower()
if wantExit then
if (act:find("exit") or act:find("leave")) and (obj:find("grotto") or obj:find("cave") or d:GetFullName():find("Cave")) then
return d
end
elseif act:find("enter") and obj:find("grotto") then
return d
end
end
end
return nil
end
ensureCaveState = function(wantInCave, stopCond)
if (lp:GetAttribute("InCave") == true) == wantInCave and ProximityPromptService.Enabled then
return true
end
 local function caveReady(expected)
 local _, _, hrp = getChar()
if not hrp or hrp.Anchored or not ProximityPromptService.Enabled then return false end
 local inC = lp:GetAttribute("InCave") == true
return inC == expected
end
if wantInCave then
state.statusText = "Heading to Nine Bends Grotto entrance..."
 local pr = findCaveArchPrompt(false)
 local enterPos = getPromptPos(pr) or CAVE_ENTRANCE_POS
 local _, _, hrpGate = getChar()
if hrpGate and ((hrpGate.Position - enterPos).Magnitude > 22 or hrpGate.Position.Y > enterPos.Y + 14) then
travelTo(enterPos + Vector3.new(0, 2, 22), stopCond, true)
ensureFlight(false)
end
if not travelTo(enterPos + Vector3.new(0, 1.5, 0), stopCond, true) then
return false
end
pr = findCaveArchPrompt(false)
if pr and triggerPrompt(pr, Vector3.new(0, 1.5, 0)) then
state.statusText = "Entering Nine Bends Grotto..."
 local t0 = os.clock()
while state.running and state.autoQuest and os.clock() - t0 < 25 do
if caveReady(true) then
task.wait(0.5)
return true
end
task.wait(0.15)
end
end
return caveReady(true)
else
state.statusText = "Exiting Nine Bends Grotto..."
 local pr = findCaveArchPrompt(true)
 local exitPos = getPromptPos(pr) or Vector3.new(-24101, 608, -2)
if not travelTo(exitPos, stopCond, true) then
return false
end
pr = findCaveArchPrompt(true)
if pr and triggerPrompt(pr, Vector3.new(0, 1.5, 0)) then
state.statusText = "Leaving Nine Bends Grotto..."
 local t0 = os.clock()
while state.running and state.autoQuest and os.clock() - t0 < 25 do
if caveReady(false) then
task.wait(0.5)
return true
end
task.wait(0.15)
end
end
return caveReady(false)
end
end
local function talkToNpc(npcName)
finishDialogue(0.1)
state.statusText = "Talking to " .. tostring(npcName)
 local npc = workspace.World1.NPCs:FindFirstChild(npcName)
if not npc and workspace.World1:FindFirstChild("TribulationNPCs") then
npc = workspace.World1.TribulationNPCs:FindFirstChild(npcName)
end
if not npc and isInCaveNow() then
ensureCaveState(false)
task.wait(0.4)
npc = workspace.World1.NPCs:FindFirstChild(npcName)
if not npc and workspace.World1:FindFirstChild("TribulationNPCs") then
npc = workspace.World1.TribulationNPCs:FindFirstChild(npcName)
end
end
if not npc then return false end
state.statusText = "Talking to " .. tostring(npcName)
 local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
if not prompt then return false end
if triggerPrompt(prompt, Vector3.new(0, 1.5, -4)) then
finishDialogue(2.0)
task.wait(0.35)
return true
end
return false
end
local function claimAllRewards()
if not state.autoUpgrade or isInTrialOrBreakthrough() then return end
if os.clock() - state.lastRewardCheck < 45 then return end
state.lastRewardCheck = os.clock()
 local ok, rs = safeInvoke(R.GetRewardsState, 5.5)
if not ok or type(rs) ~= "table" then return end
if rs.daily and not rs.daily.claimedToday then
safeInvoke(R.ClaimReward, 5.5, "Daily", rs.daily.current)
task.wait(1.1)
end
if rs.playtime and type(rs.playtime.claimed) == "table" then
 local secs = tonumber(rs.playtime.seconds) or 0
 local okCfg, cfg = pcall(function() return require(ReplicatedStorage.Modules.RewardsConfig) end)
if okCfg and cfg and cfg.Playtime then
for i, entry in ipairs(cfg.Playtime) do
if not rs.playtime.claimed[i] and secs >= (entry.minutes or 9999) * 60 then
safeInvoke(R.ClaimReward, 5.5, "Playtime", i)
task.wait(1.15)
end
end
end
end
end
local function autoOptimizeAptitude()
if not state.autoUpgrade or isInTrialOrBreakthrough() then return end
 local tokens = lp:FindFirstChild("Stats") and lp.Stats:FindFirstChild("AptitudeAwakeningTokens") and lp.Stats.AptitudeAwakeningTokens.Value or 0
if tokens <= 0 then return end
 local ok, tState = safeInvoke(R.GetTalentState, 5.5)
if not ok or type(tState) ~= "table" then return end
 local curRarity = tState.aptitude and tState.aptitude.rarity or "Common"
 local curRank = RARITY_RANK[curRarity] or 1
 local function shouldStop(rank, rem)
if rank >= 4 then return true end
if rank >= 3 and rem < 10 then return true end
if rank >= 2 and rem <= 2 then return true end
return false
end
if shouldStop(curRank, tokens) then return end
leaveStation()
state.statusText = "Rolling Aptitude (" .. tokens .. " tokens)..."
while state.running and state.autoUpgrade and tokens > 0 and not shouldStop(curRank, tokens) do
touchLoopBeat()
state.lastAptRoll = nil
R.RequestRollAptitude:FireServer()
 local t = os.clock()
while not state.lastAptRoll and os.clock() - t < 4.5 do
task.wait(0.05)
end
 local res = state.lastAptRoll
if not res or not res.success or type(res.result) ~= "table" then
task.wait(1.2)
break
end
curRarity = res.result.rarity or curRarity
curRank = RARITY_RANK[curRarity] or 1
tokens = lp.Stats.AptitudeAwakeningTokens.Value
state.statusText = string.format("Rolled %s (%s)!", tostring(res.result.displayName), curRarity)
 local readyAt = res.state and tonumber(res.state.rollReadyAt) or 0
 local waitSec = math.max(0.25, readyAt - workspace:GetServerTimeNow() + 0.3)
task.wait(waitSec)
end
end
local function equipBestRoots(context)
 local ok, rState = safeInvoke(R.GetRootState, 5.5)
if not ok or type(rState) ~= "table" then return end
 local unlockedSlots = tonumber(rState.unlockedSlots) or 1
 local ownedList = {}
for rootId, owned in pairs(rState.ownedRoots or {}) do
if owned then
 local info = rState.roots and rState.roots[rootId]
 local qM = info and tonumber(info.qiMultiplier) or 1
 local pM = info and tonumber(info.physiqueMultiplier) or 1
 local eM = info and tonumber(info.manualExpMultiplier) or 1
 local mainScore, supScore
if context == "Physique" then
mainScore = pM * 100 + qM * 15 + eM * 5
supScore = pM * 100 + eM * 12 + qM * 5
elseif context == "Qi" then
mainScore = qM * 100 + pM * 15 + eM * 5
supScore = qM * 100 + eM * 12 + pM * 5
else
mainScore = (pM + qM) * 60 + eM * 5
supScore = mainScore
end
table.insert(ownedList, {id = rootId, mainScore = mainScore, supScore = supScore})
end
end
if #ownedList == 0 then return end
table.sort(ownedList, function(a, b) return a.mainScore > b.mainScore end)
 local mainPick = table.remove(ownedList, 1)
table.sort(ownedList, function(a, b) return a.supScore > b.supScore end)
table.insert(ownedList, 1, mainPick)
 local equipped = rState.equippedRoots or {}
for slot = 1, unlockedSlots do
 local best = ownedList[slot]
if best and equipped[tostring(slot)] ~= best.id and equipped[slot] ~= best.id then
safeInvoke(R.EquipRoot, 5.5, best.id, slot)
task.wait(0.15)
end
end
end
local function autoEquipBestTitle(context, targetMeta)
if not state.autoUpgrade or isInTrialOrBreakthrough() then return end
 local tKey = (type(targetMeta) == "table" and targetMeta.key) or tostring(context)
 local now = os.clock()
if state.lastTitleContext == context and state.lastTitleTargetKey == tKey and now - (state.lastTitleCheck or 0) < 20 then return end
state.lastTitleCheck = now
state.lastTitleContext = context
state.lastTitleTargetKey = tKey
 local getR = R.GetTitleState or Remotes:FindFirstChild("GetTitleState")
 local sbR = R.SetBonusTitle or Remotes:FindFirstChild("SetBonusTitle")
 local eqR = R.EquipTitle or Remotes:FindFirstChild("EquipTitle")
 local applyR = sbR or eqR
if not getR or not applyR then return end
 local ts = state.cachedTitleState
if type(ts) ~= "table" or type(ts.owned) ~= "table" or (now - (state.lastTitleFetchAt or 0) >= 45) then
 local ok, fresh = safeInvoke(getR, 5.5)
if ok and type(fresh) == "table" and type(fresh.owned) == "table" then
state.cachedTitleState = fresh
state.lastTitleFetchAt = os.clock()
ts = fresh
elseif type(ts) ~= "table" or type(ts.owned) ~= "table" then
return
end
end
 local okCfg, TitleConfig = pcall(function() return require(ReplicatedStorage.Modules.TitleConfig) end)
if not okCfg or type(TitleConfig) ~= "table" or type(TitleConfig.Titles) ~= "table" then return end
 local bestId, bestScore = nil, -1
for id, isOwned in pairs(ts.owned) do
if isOwned then
 local info = TitleConfig.Titles[id]
 local b = info and info.bonus
 local s = 0
if type(b) == "table" then
 local amt = tonumber(b.amount) or 0
if b.kind == "cultivation" then
s = (context == "Combat" or context == "Stones") and (amt * 35) or (amt * 300)
elseif b.kind == "qiGain" then
s = (context == "Qi") and (amt * 260) or (amt * 60)
elseif b.kind == "physiqueGain" then
s = (context == "Physique") and (amt * 260) or (amt * 60)
elseif b.kind == "damage" then
if context == "Combat" then
 local w
if b.target == "All" then
w = 240
elseif type(targetMeta) == "table" then
if b.target == "Bosses" then w = targetMeta.isBoss and 260 or 0
elseif b.target == "Mobs" then w = (not targetMeta.isBoss) and 260 or 0
else w = targetMeta[b.target] and 290 or 0 end
else
w = (b.target == "Mobs" and 160) or (b.target == "Bosses" and 150) or 110
end
s = amt * w
else
s = amt * ((b.target == "All") and 40 or 10)
end
elseif b.kind == "maxHealth" then
s = (context == "Combat") and (amt * 90) or (amt * 35)
elseif b.kind == "spiritStones" then
s = (context == "Stones") and (amt * 350) or (amt * 50)
end
end
if s > bestScore then
bestScore = s
bestId = id
end
end
end
 local curActive = sbR and (ts.bonus or ts.equipped) or ts.equipped
if bestId and bestId ~= curActive then
if os.clock() - (state.lastTitleRemoteAt or 0) < 1.6 then
state.lastTitleCheck = os.clock() - 17
return
end
state.lastTitleRemoteAt = os.clock()
 local eqOk, eqRet = safeInvoke(applyR, 5.5, bestId)
if eqOk and eqRet then
if sbR then
ts.bonus = bestId
else
ts.equipped = bestId
end
else
state.lastTitleCheck = os.clock() - 16
end
end
end
local function autoOptimizeBloodline(context)
if not state.autoUpgrade or isInTrialOrBreakthrough() then return end
if os.clock() - (state.lastBloodlineCheck or 0) < 22 and context ~= "Combat" and context == state.lastBloodlineContext then return end
state.lastBloodlineCheck = os.clock()
state.lastBloodlineContext = context
 local br = R.BloodlineRequest or Remotes:FindFirstChild("BloodlineRequest")
if not br then return end
 local okCfg, BC = pcall(function() return require(ReplicatedStorage.Modules.BloodlineConfig) end)
if not okCfg or type(BC) ~= "table" or type(BC.Bloodlines) ~= "table" then return end
 local okP, r1, r2, r3 = safeInvoke(br, 5.5, "state")
if not okP or not r1 then return end
 local bs = (type(r3) == "table" and r3) or (type(r2) == "table" and r2)
if type(bs) ~= "table" or not bs.ready then return end
 local function scoreBloodline(id, purity)
 local cfg = BC.Bloodlines[id]
if not cfg or cfg.adminOnly then return -1 end
 local frac = math.clamp((tonumber(purity) or 0) / 100, 0, 1)
 local b = cfg.bonuses or {}
 local qB = ((tonumber(b.qi) or 1) - 1) * frac
 local pB = ((tonumber(b.physique) or 1) - 1) * frac
 local dB = (tonumber(b.damage) or 0) * frac
 local rB = (tonumber(b.regen) or 0) * frac
 local w = context == "Qi" and {120, 30, 80, 40} or (context == "Combat" and {40, 70, 260, 60} or {30, 120, 90, 40})
return qB * w[1] + pB * w[2] + dB * w[3] + rB * w[4]
end
 local ess = type(bs.essence) == "table" and bs.essence or {}
 local owned = type(bs.owned) == "table" and bs.owned or {}
 local cap = math.floor(tonumber(bs.cap) or 30)
 local candidates = {}
for id, cfg in pairs(BC.Bloodlines) do
if type(cfg) == "table" and not cfg.adminOnly then
 local have = owned[id]
 local curP = have and (tonumber(type(have) == "table" and have.purity or 0) or 0) or 100
table.insert(candidates, {id = id, cfg = cfg, sc = scoreBloodline(id, curP), pot = scoreBloodline(id, 100)})
end
end
table.sort(candidates, function(a, b) return a.pot > b.pot end)
 local needAwaken, needSwitch, needPurify, needExtraPurify = false, false, false, false
 local bestOwnedId, bestOwnedScore = nil, -1
for _, item in ipairs(candidates) do
 local id, cfg = item.id, item.cfg
 local have = owned[id]
 local eAmt = math.floor(tonumber(ess[id]) or 0)
if not have and cfg.awakenCost and eAmt >= cfg.awakenCost then
needAwaken = true
end
if have then
if item.sc > bestOwnedScore then
bestOwnedScore = item.sc
bestOwnedId = id
end
 local curP = math.floor(tonumber(type(have) == "table" and have.purity or 0) or 0)
 local pCost = tonumber(cfg.essencePerPurity) or 1
if curP < cap and curP < 100 and eAmt >= pCost * 12 then
needExtraPurify = true
end
end
end
 local actInfo = bs.active and owned[bs.active]
 local actScore = actInfo and scoreBloodline(bs.active, tonumber(type(actInfo) == "table" and actInfo.purity or 0) or 0) or -1
if bestOwnedId and bs.active ~= bestOwnedId and bestOwnedScore > actScore * 1.01 and (tonumber(bs.switchCooldown) or 0) <= 0 then
needSwitch = true
end
 local purifyTarget = bestOwnedId or bs.active
if purifyTarget and owned[purifyTarget] then
 local cfg = BC.Bloodlines[purifyTarget]
 local info = owned[purifyTarget]
 local curPur = math.floor(tonumber(type(info) == "table" and info.purity or 0) or 0)
 local perP = cfg and tonumber(cfg.essencePerPurity) or 1
 local eAmt = math.floor(tonumber(ess[purifyTarget]) or 0)
 local _, _, cHrp = getChar()
 local bloodAltar = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("BloodlineAltar")
 local nearAltar = cHrp and bloodAltar and (cHrp.Position - bloodAltar:GetPivot().Position).Magnitude <= 140
if curPur < cap and curPur < 100 and eAmt >= perP * ((isInCaveNow() and nearAltar) and 6 or 10) then
needPurify = true
end
end
if not needAwaken and not needSwitch and not needPurify and not (isInCaveNow() and needExtraPurify) then return end
 local altar = workspace:FindFirstChild("World1") and workspace.World1:FindFirstChild("BloodlineAltar")
if not altar then return end
 local altarPos = altar:GetPivot().Position
if not isInCaveNow() then
if not needAwaken and not needPurify then return end
if not ensureCaveState(true) then return end
end
 local _, _, hrp = getChar()
if not hrp then return end
if (hrp.Position - altarPos).Magnitude > 14 then
if isInCaveNow() and (hrp.Position - altarPos).Magnitude > 140 and not needAwaken and not needSwitch and not needPurify and not needExtraPurify then
return
end
state.statusText = "Visiting Bloodline Altar..."
if not travelTo(altarPos + Vector3.new(0, 1.5, -4)) then return end
end
for _, item in ipairs(candidates) do
 local id, cfg = item.id, item.cfg
 local have = owned[id]
 local eAmt = math.floor(tonumber(ess[id]) or 0)
if not have and cfg.awakenCost and eAmt >= cfg.awakenCost then
 local aOk, aRes = safeInvoke(br, 5.5, "awaken", id)
if aOk and aRes then
state.statusText = "Awakened Bloodline: " .. tostring(cfg.displayName or id)
task.wait(0.3)
 local p2, s2, t2, u2 = safeInvoke(br, 5.5, "state")
 local ns = p2 and s2 and ((type(u2) == "table" and u2) or (type(t2) == "table" and t2))
if type(ns) == "table" then
bs = ns
owned = type(bs.owned) == "table" and bs.owned or {}
ess = type(bs.essence) == "table" and bs.essence or {}
end
end
end
end
bestOwnedId, bestOwnedScore = nil, -1
for _, item in ipairs(candidates) do
 local have = owned[item.id]
if have then
 local scNow = scoreBloodline(item.id, tonumber(type(have) == "table" and have.purity or 0) or 0)
if scNow > bestOwnedScore then
bestOwnedScore = scNow
bestOwnedId = item.id
end
end
end
if bestOwnedId and bs.active ~= bestOwnedId and (tonumber(bs.switchCooldown) or 0) <= 0 then
safeInvoke(br, 5.5, "setActive", bestOwnedId)
task.wait(0.25)
end
 local function absorbForId(targetId, maxLoops)
 local cfg, info = BC.Bloodlines[targetId], owned[targetId]
if not cfg or not info then return end
 local curPur = math.floor(tonumber(type(info) == "table" and info.purity or 0) or 0)
 local perP = tonumber(cfg.essencePerPurity) or 1
 local eAmt = math.floor(tonumber(ess[targetId]) or 0)
 local loops = 0
while curPur < cap and curPur < 100 and eAmt >= perP and loops < (maxLoops or 20) do
loops += 1
 local rOk, rRet = safeInvoke(br, 5.5, "absorb", targetId)
if not rOk or not rRet then break end
eAmt -= perP
curPur += 1
task.wait(0.12)
end
end
 local refineTarget = bestOwnedId or bs.active
if refineTarget and owned[refineTarget] then
absorbForId(refineTarget, 25)
end
for _, item in ipairs(candidates) do
if item.id ~= refineTarget and owned[item.id] then
absorbForId(item.id, 15)
end
end
end
E.autoEquipBestTitle,E.autoOptimizeAptitude,E.autoOptimizeBloodline,E.claimAllRewards=autoEquipBestTitle,autoOptimizeAptitude,autoOptimizeBloodline,claimAllRewards
E.ensureCaveState,E.equipBestRoots,E.talkToNpc,E.travelTo,E.triggerPrompt=ensureCaveState,equipBestRoots,talkToNpc,travelTo,triggerPrompt
