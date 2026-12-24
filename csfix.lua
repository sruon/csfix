addon.name    = 'csfix'
addon.author  = 'sruon'
addon.version = '1.0'
addon.desc    = 'Fixes cutscenes that freeze on an empty message or on a 3D move at high frame rates.'

require('common')

--[[
Empty messages: some events print a message with no text, then wait for it to close (opcode 0x23). Ashita drops
empty text before the game sees it, so the message never opens and the event waits forever. When the wait flag is
set but no message is queued or open for 30 frames, clear the flag.

3D moves: opcode 0x5A moves an actor in a straight line and stops once one frame's step covers the distance left.
Each frame the actor starts again from its ground height, so a target a little off the ground is never reached
when the step is small, as it is at high frame rates. When such a move has no horizontal distance left and the
actor has not moved for 10 frames, finish it the way the game does: put the actor on the target and step past the
opcode.
--]]

-- TODO: Borne by the Wind, Sauromugue Champaign [S] (98) event 5, params 98 0 2963 0 0 0 1 0: above 60 fps Barnabas (routine 31, 0x1F walk) reaches the door before it has opened and stops against it, and the scene waits on him forever

local mem = ashita.memory
local msgFlag, msgQueue, msgWindows, actors
local waitFrames = 0
local stalls = {}

ashita.events.register('load', 'load_cb', function()
    -- the code that sets the message wait flag to 2; it also loads both event message windows
    local msg = mem.find(0, 0, '8B0D????????E8????????8B0D????????E8????????A1????????C605????????02', 0, 0)
    -- a call to the message queue getter, which ends with mov ecx, queue
    local call = mem.find(0, 0, 'E8????????8BC8E8????????85C074??6804130000', 0, 0)
    -- opcode 0x70 handler, which reads the actor table
    local act = mem.find(0, 0, '568BF133C0668B46028B0C85????????85C974??8B912C010000', 0, 0)
    if msg == 0 or call == 0 or act == 0 then
        print('[csfix] Game code not found, csfix is off.')
        return
    end

    msgWindows = { mem.read_uint32(msg + 0x02), mem.read_uint32(msg + 0x0D) }
    msgFlag = mem.read_uint32(msg + 0x1D)
    msgQueue = mem.read_uint32(call + 5 + mem.read_int32(call + 1) + 0x0F)
    actors = mem.read_uint32(act + 0x0C)
end)

-- a missing window counts as open, so nothing is cleared
local function messageOpen(window)
    local p = mem.read_uint32(window)
    return p == 0 or mem.read_uint32(p + 0x1C) ~= 0
end

local function fixEmptyMessage()
    if mem.read_uint8(msgFlag) ~= 1 or mem.read_uint32(msgQueue) ~= 0 or messageOpen(msgWindows[1]) or messageOpen(msgWindows[2]) then
        waitFrames = 0
        return
    end

    waitFrames = waitFrames + 1
    if waitFrames == 30 then
        mem.write_uint8(msgFlag, 0)
        waitFrames = 0
        print('[csfix] Closed an empty event message.')
    end
end

-- event thread: position struct at +0x260, current request slot index at +0x258;
-- each slot is 0x20 bytes: script position at +0x26, move target at +0x28
local function fixStalledMove(i, ev, ep)
    local pos = mem.read_uint32(ev + 0x260)
    local slot = ev + mem.read_uint16(ev + 0x258) * 0x20
    if pos == 0 or mem.read_uint16(slot + 0x26) ~= ep then
        return
    end

    local x, y, z = mem.read_float(pos + 0x140), mem.read_float(pos + 0x144), mem.read_float(pos + 0x148)
    local tx, ty, tz = mem.read_float(slot + 0x28), mem.read_float(slot + 0x2C), mem.read_float(slot + 0x30)
    local s = stalls[i]
    if s == nil or s.ep ~= ep or math.abs(s.x - x) + math.abs(s.y - y) + math.abs(s.z - z) > 0.0001 or (tx - x) ^ 2 + (tz - z) ^ 2 > 0.000001 then
        stalls[i] = { ep = ep, x = x, y = y, z = z, frames = 0 }
        return
    end

    s.frames = s.frames + 1
    if s.frames < 10 then
        return
    end

    mem.write_float(pos + 0x140, tx)
    mem.write_float(pos + 0x144, ty)
    mem.write_float(pos + 0x148, tz)
    mem.write_uint16(ev + 0x256, ep + 2)
    mem.write_uint16(slot + 0x26, ep + 2)
    stalls[i] = nil
    print(('[csfix] Finished a stuck move (%s).'):format(AshitaCore:GetMemoryManager():GetEntity():GetName(i) or '?'))
end

-- actors under event control (+0x120 bit 7) have an event thread at +0xD4: code at +0x20, position in it at +0x256
local function fixStalledMoves()
    for i = 0, 0x8FF do
        local atel = mem.read_uint32(actors + i * 4)
        local ev = atel ~= 0 and bit.band(mem.read_uint32(atel + 0x120), 0x80) ~= 0 and mem.read_uint32(atel + 0xD4) or 0
        local code = ev ~= 0 and mem.read_uint32(ev + 0x20) or 0
        local ep = code ~= 0 and mem.read_uint16(ev + 0x256) or 0
        if code ~= 0 and mem.read_uint8(code + ep) == 0x5A and mem.read_uint8(code + ep + 1) == 1 then
            fixStalledMove(i, ev, ep)
        else
            stalls[i] = nil
        end
    end
end

ashita.events.register('d3d_present', 'present_cb', function()
    if actors == nil then
        return
    end

    fixEmptyMessage()

    local player = GetPlayerEntity()
    if player ~= nil and player.StatusServer == 4 then
        fixStalledMoves()
    elseif next(stalls) ~= nil then
        stalls = {}
    end
end)
