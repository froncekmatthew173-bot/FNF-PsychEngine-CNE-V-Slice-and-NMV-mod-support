-- Draws the custom healthBarOverlay.png as a frame around the health bar.
-- Auto-loaded for Inspicable (any .lua in data/inspicable/ is loaded).

local TAG = 'inspHealthOverlay'

function onCreate()
    makeLuaSprite(TAG, 'healthBarOverlay', 0, 0)
    setObjectCamera(TAG, 'hud')
    setScrollFactor(TAG, 0, 0)
    addLuaSprite(TAG, false)
end

function onCreatePost()
    local w = getProperty('healthBarBG.width')
    local h = getProperty('healthBarBG.height')
    if w == nil then w = 601 end
    if h == nil then h = 19 end

    setGraphicSize(TAG, w, h)
    updateHitbox(TAG)

    local x = getProperty('healthBarBG.x')
    local y = getProperty('healthBarBG.y')
    if x == nil then x = screenWidth / 2 - w / 2 end
    if y == nil then y = screenHeight * 0.89 end
    setProperty(TAG .. '.x', x)
    setProperty(TAG .. '.y', y)

    local visible = getProperty('healthBarBG.visible')
    if visible ~= nil then setProperty(TAG .. '.visible', visible) end

    -- Sit between the black bar background and the coloured fill.
    local order = getObjectOrder('healthBar')
    if order ~= nil then setObjectOrder(TAG, order) end
end

function onUpdate()
    local x = getProperty('healthBarBG.x')
    local y = getProperty('healthBarBG.y')
    if x ~= nil then setProperty(TAG .. '.x', x) end
    if y ~= nil then setProperty(TAG .. '.y', y) end
end
