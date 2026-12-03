"""Exercise the actual travel cleanup closure with mocked Roblox connections.

Usage: python test_travel_cleanup.py PATH_TO_LUAU
"""
import pathlib
import subprocess
import sys
import tempfile

source = pathlib.Path(__file__).with_name('auto_quest.lua').read_text(encoding='utf-8')
start = source.index('    local conn, noclipConn\n')
end = source.index('    noclipConn = RunService.Stepped:Connect', start)
closure = source[start:end]
harness = '''
local state = {}
local disconnected, restored, cleared, unbound = 0, 0, 0, 0
local RunService = { UnbindFromRenderStep = function() unbound += 1 end }
local function setCharNoclip(on) assert(not on); restored += 1 end
local function clearFlightAttrs() cleared += 1 end
local function connect()
    return { Disconnect = function() disconnected += 1 end }
end
local function newTravel()
__CLOSURE__
    conn, noclipConn = connect(), connect()
    return cleanupTravel, function() return travelClosed end
end
local oldCleanup, oldClosed = newTravel()
assert(not oldClosed())
oldCleanup()
assert(oldClosed() and state._travelCleanup == nil)
assert(disconnected == 2 and restored == 1 and cleared == 1 and unbound == 1)
local newCleanup, newClosed = newTravel()
oldCleanup()
assert(not newClosed() and state._travelCleanup == newCleanup)
assert(disconnected == 2 and restored == 1 and cleared == 1 and unbound == 1)
newCleanup()
newCleanup()
assert(newClosed() and state._travelCleanup == nil)
assert(disconnected == 4 and restored == 2 and cleared == 2 and unbound == 2)
-- A late cleanup must never clear another travel's input/render ownership.
local lateCleanup = newTravel()
local owner = function() end
state._travelCleanup = owner
lateCleanup()
assert(state._travelCleanup == owner)
assert(disconnected == 6 and cleared == 2 and unbound == 2)
print('PASS: cancellation disconnects both callbacks; cleanup is idempotent; new owner survives')
'''.replace('__CLOSURE__', closure)
with tempfile.NamedTemporaryFile(mode='w', suffix='.luau', prefix='toc-cleanup-',
                                 dir=pathlib.Path(__file__).resolve().parent,
                                 encoding='utf-8', delete=False) as temp:
    temp.write(harness)
    script = pathlib.Path(temp.name)
try:
    subprocess.run([sys.argv[1], str(script)], check=True)
finally:
    script.unlink()
