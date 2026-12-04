-- Inspicable gameplay mechanics ported from Gapple-Web's GoldenInspicable.
-- Pitchfork dodge (SPACE), camera movement, shake and character cues.

local attacks = {127462.686567165, 132238.805970149, 136119.402985074, 138507.462686566, 141791.044776118}
local sides = {true,true,true,true,true,true,true,true,false,false,true,true,false,false,false,false,false,false,true,true,false,false,true,true,false,false,false,false,true,true,true,true,false,false,false,false,false,false,false,false,true,true,true,true,true,true,true,true,false,false,false,false,true,true,true,true,false,false,false,false,false,true,true,true,true,false,false,false,false,true,true,true,true,false,false,false,false,true,true,true,true,false,false,false,false,true,true,true,true,false,false,false,false,false,false,false,false,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,false,false,false,false,false,false,false,false,true,true,true,true,true,true,true,true,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,true,true}

local attackIndex = 1
local dodgeHeld = false
local dodgePresses = {}
local confirmUntil = -1
local lastBeat = -1
local talkActive = false
local talkUntil = 0
local bases = nil

local SAFE = 135          -- Conductor.safeZoneOffset
local VELOCITY = 1.53     -- 0.45 * scroll speed (3.4)

local function randomAt(beat, lane, salt)
    local x = math.sin(beat * 12.9898 + lane * 78.233 + salt * 33.17) * 43758.5453
    return (x - math.floor(x)) * 2 - 1
end

local function centerFork(tag, cx, cy, halfW, halfH)
    setProperty(tag .. '.x', cx - halfW)
    setProperty(tag .. '.y', cy - halfH)
end

local function expireForks(time)
    while attackIndex <= #attacks and time > attacks[attackIndex] + SAFE do
        setProperty('health', getProperty('health') - 0.4)
        setProperty('misses', getProperty('misses') + 1)
        playAnim('boyfriend', 'singDOWNmiss', true)
        attackIndex = attackIndex + 1
    end
end

function onCreate()
    setPropertyFromClass('GameOverSubstate', 'characterName', 'bf-dead')

    -- Character setup (matches GoldenInspicable's reference anchors)
    setProperty('dad.alpha', 0.000001)
    setProperty('gf.scrollFactor.x', 1)
    setProperty('gf.scrollFactor.y', 1)

    -- Second sprite sheet for the two story animations
    makeAnimatedLuaSprite('inspTalk', 'characters/inspicableTalking', getProperty('dad.x'), getProperty('dad.y'))
    addAnimationByPrefix('inspTalk', 'cantBeHere', 'cantBeHere', 24, false)
    addAnimationByPrefix('inspTalk', 'boyMan', 'boyMan', 24, false)
    scaleObject('inspTalk', 2.5, 2.5)
    setProperty('inspTalk.alpha', 0)
    addLuaSprite('inspTalk', false)

    -- Pitchfork that falls toward the dodge receptor
    makeAnimatedLuaSprite('inspFork', 'pitchfork', 0, 0)
    addAnimationByPrefix('inspFork', 'scroll', 'scroll', 24, false)
    addAnimationByPrefix('inspFork', 'confirm', 'confirm', 24, false)
    scaleObject('inspFork', 0.6, 0.6)
    setObjectCamera('inspFork', 'hud')
    setProperty('inspFork.alpha', 0)
    addLuaSprite('inspFork', true)

    -- SPACE receptor
    makeAnimatedLuaSprite('inspDodge', 'pitchfork', 0, 360)
    addAnimationByPrefix('inspDodge', 'static', 'strum', 24, false)
    addAnimationByPrefix('inspDodge', 'press', 'press', 24, false)
    addAnimationByPrefix('inspDodge', 'confirm', 'confirm', 24, false)
    scaleObject('inspDodge', 0.6, 0.6)
    setObjectCamera('inspDodge', 'hud')
    setProperty('inspDodge.alpha', 0)
    addLuaSprite('inspDodge', true)

    -- Fallback reveal: guarantees the dad is visible even if the update
    -- callback is skipped (e.g. editor playtest from a late section).
    runTimer('inspReveal', 9.55, 1)

    makeLuaText('inspWarn', 'SPACE - DODGE', 420, 430, 475)
    setTextSize('inspWarn', 28)
    setTextAlignment('inspWarn', 'center')
    setTextBorder('inspWarn', 2, '000000')
    setObjectCamera('inspWarn', 'hud')
    setProperty('inspWarn.alpha', 0)
    addLuaText('inspWarn')
end

function onTimerCompleted(tag)
    if tag == 'inspReveal' then
        setProperty('dad.alpha', 1)
    end
end

function beatCue(beat, time)
    if beat == 32 then
        setProperty('dad.alpha', 1)
        setProperty('inspTalk.alpha', 1)
        playAnim('inspTalk', 'cantBeHere', true)
        talkActive = true
        talkUntil = time + 9.5
    elseif beat == 264 then
        playAnim('dad', 'grr', true)
    elseif beat == 356 then
        -- Gapple keeps the dad visible here; only the extra animation plays.
        setProperty('inspTalk.alpha', 1)
        playAnim('inspTalk', 'boyMan', true)
        talkActive = true
        talkUntil = time + 9.7
    end
end

function onUpdatePost(elapsed)
    local time = getProperty('songTime')
    local beat = math.max(0, time) * 201 / 60000

    while lastBeat < math.floor(beat) do
        lastBeat = lastBeat + 1
        beatCue(lastBeat, time)
    end

    -- Dad movement (sinusoidal, enters from off screen at ~beat 38)
    local seconds = math.max(0, time) / 1000
    local x = 240 * (math.sin(seconds * 2 + 1) - math.sin(1))
    local y = 45 * (1 - math.cos(seconds * 4))
    local enter = math.max(0, math.min(1, (seconds - 9.55223880597015) / 0.5))
    enter = enter * enter * (3 - 2 * enter)
    setProperty('dad.x', 156.25 + x - 500 * (1 - enter))
    setProperty('dad.y', -160 + y + 500 * (1 - enter))
    setProperty('inspTalk.x', getProperty('dad.x'))
    setProperty('inspTalk.y', getProperty('dad.y'))

    if talkActive and time >= talkUntil then
        talkActive = false
        setProperty('inspTalk.alpha', 0)
        setProperty('dad.alpha', 1)
    end

    -- Camera focus: follows the active singer, fixed during the intro
    local section = math.floor(beat / 4) + 1
    local player = true
    if sides[section] ~= nil then player = sides[section] end
    local tx = player and 1030 or 570
    local ty = 400
    if beat < 64 then tx, ty = 780, 410 end
    local q = 1 - math.exp(-elapsed * 3)
    setProperty('camFollow.x', getProperty('camFollow.x') + (tx - getProperty('camFollow.x')) * q)
    setProperty('camFollow.y', getProperty('camFollow.y') + (ty - getProperty('camFollow.y')) * q)
    setProperty('camFollowPos.x', getProperty('camFollow.x'))
    setProperty('camFollowPos.y', getProperty('camFollow.y'))

    local zoom = 0.65
    local flash = (beat - 291) * 60000 / 201 / 1000
    if flash >= 0 and flash < 0.298507462686567 then
        zoom = zoom + 1.35 * (flash / 0.298507462686567)
    end
    setProperty('camGame.zoom', zoom)

    -- Receptor jitter at high beats
    if bases == nil then
        bases = {}
        for i = 0, 7 do
            bases[i] = {x = getPropertyFromGroup('strumLineNotes', i, 'x'),
                        y = getPropertyFromGroup('strumLineNotes', i, 'y')}
        end
    end
    local cycle = math.floor(beat)
    local jitter = beat >= 31 and 90 * math.exp(-(beat - cycle) * 4) or 0
    for i = 0, 7 do
        if bases[i] ~= nil then
            setPropertyFromGroup('strumLineNotes', i, 'x', bases[i].x + randomAt(cycle, i, 0) * jitter)
            setPropertyFromGroup('strumLineNotes', i, 'y', bases[i].y + randomAt(cycle, i, 1) * jitter)
        end
    end

    -- SPACE presses
    if keyJustPressed('space') and not dodgeHeld then
        dodgeHeld = true
        dodgePresses[#dodgePresses + 1] = time
    end
    if keyReleased('space') then dodgeHeld = false end

    if time >= confirmUntil then
        playAnim('inspDodge', dodgeHeld and 'press' or 'static', true)
    end
    setProperty('inspDodge.alpha', time < confirmUntil and 1 or (dodgeHeld and 0.85 or 0.6))
    centerFork('inspDodge', 640, 360, 72, 95)

    for i = 1, #dodgePresses do
        local press = dodgePresses[i]
        expireForks(press)
        if attackIndex <= #attacks and math.abs(attacks[attackIndex] - press) <= SAFE then
            confirmUntil = time + 0.15
            playAnim('inspDodge', 'confirm', true)
            attackIndex = attackIndex + 1
        end
    end
    dodgePresses = {}

    expireForks(time)
    centerFork('inspDodge', 640, 360, 72, 95)

    local spawned = attackIndex <= #attacks and attacks[attackIndex] - time <= 1000
    setProperty('inspDodge.visible', spawned or time < confirmUntil)
    setProperty('inspWarn.alpha', spawned and 1 or 0)

    if attackIndex > #attacks then
        setProperty('inspFork.alpha', 0)
        setProperty('inspDodge.visible', time < confirmUntil)
        setProperty('inspWarn.alpha', 0)
    else
        local difference = attacks[attackIndex] - time
        local cy = 360 + difference * VELOCITY
        local shown = spawned and difference >= -SAFE and cy >= -220 and cy <= 940
        setProperty('inspFork.alpha', shown and 1 or 0)
        if shown then
            playAnim('inspFork', 'scroll', true)
            centerFork('inspFork', 640, cy, 72, 95)
        end
    end
end
