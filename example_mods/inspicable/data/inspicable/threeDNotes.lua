-- Opponent notes/strums use Gapple's 3D note skin.
-- Auto-loaded for Inspicable (any .lua in data/inspicable/ is loaded).

local SKIN = 'NOTE_assets_3D'
local applied = false

local function apply3D()
    -- Notes that have not spawned yet
    local count = getProperty('unspawnNotes.length')
    if count ~= nil then
        for i = 0, count - 1 do
            if getPropertyFromGroup('unspawnNotes', i, 'mustPress') == false then
                setPropertyFromGroup('unspawnNotes', i, 'texture', SKIN)
            end
        end
    end

    -- Opponent receptors
    local strums = getProperty('opponentStrums.length')
    if strums ~= nil then
        for i = 0, strums - 1 do
            setPropertyFromGroup('opponentStrums', i, 'texture', SKIN)
        end
    end
end

function onCreatePost()
    apply3D()
    applied = true
end

function onUpdate()
    -- Strums can be (re)built after onCreatePost in some builds.
    if not applied then
        apply3D()
        applied = true
    end
end
