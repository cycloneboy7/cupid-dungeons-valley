local cupid = require("cupid")
local Player = require("src.player")
local Gladiator = require("src.gladiator")
local Combat = require("src.combat")
local Levels = require("src.levels")

local images = {}
local arenaBackground

local WIDTH, HEIGHT = 1280, 720
local FLOOR_Y = 570
local ARENA_LEFT, ARENA_RIGHT = 100,1180

local currentLevel = 1
local currentWalls = {}

local gameState = "menu"
local isMuted = false

local menuButtons = {
    start = { x = 490, y = 330, w = 300, h = 55},
    mute = { x = 490, y = 405, w = 300, h = 55},
    controls = { x = 490, y = 480, w = 300, h = 55}
}

local function loadLevel(index)
    local level = Levels.get(index)

    if not level then
          return
        end

    currentLevel = index
    currentWalls = level.walls

    FLOOR_Y = level.floorY
    ARENA_LEFT = level.boundaries.left
    ARENA_RIGHT = level.boundaries.right

    arenaBackground = love.graphics.newImage(level.background)
    Player.load(level.spawn)
    Player.data.y = FLOOR_Y - Player.data.h
    Gladiator.load()
    Gladiator.data.y = FLOOR_Y - Gladiator.data.h

end

local function drawButton(text, button, mouseX, mouseY)
    local hovered = 
        mouseX >= button.x and
            mouseX <= button.x + button.w and
            mouseY >= button.y and
            mouseY <= button.y + button.h

    if hovered then
        love.graphics.setColor(0.65, 0.18,0.13)
    else
        love.graphics.setColor(0.15, 0.17, 0.22)
    end

    love.graphics.rectangle("fill", button.x, button.y, button.w, button.h, 6, 6)
    love.graphics.setColor(1,1,1)
    local font = love.graphics.getFont()
    local textWidth = font:getWidth(text)
    local textHeight = font:getHeight()
    love.graphics.print(text, button.x + (button.w - textWidth) / 2, button.y + (button.h - textHeight) / 2)
end

local function drawMenu()
    love.graphics.clear(0.04, 0.05, 0.09)
    local mx, my = love.mouse.getPosition()
    local font = love.graphics.getFont()
    
    love.graphics.setColor(0.85,0.78,0.65)
    local title = "You vs Gladiator"
    love.graphics.print(title, (WIDTH - font:getWidth(title)) / 2, 145)

    love.graphics.setColor(0.75, 0.38, 0.2)

    local subtitle = "Can you WIN??"
    love.graphics.print(subtitle, (WIDTH - font:getWidth(subtitle)) / 2, 190)

    love.graphics.setColor(0.6, 0.65, 0.72)
    love.graphics.print(
        "A FIGHT FOR SURVIVAL",
        550,
        250
    )

    drawButton("START GAME", menuButtons.start, mx, my)

    local muteText = isMuted and "MUSIC: OFF" or "MUSIC: ON"
    drawButton(muteText, menuButtons.mute, mx, my)

    drawButton("CONTROLS", menuButtons.controls, mx, my)

    love.graphics.setColor(0.5, 0.5, 0.5)

    love.graphics.setColor(1, 1, 1)
end

local function drawControls()
    love.graphics.clear(0.04, 0.05, 0.09)

    love.graphics.setColor(0.85, 0.78, 0.65)
    love.graphics.print("CONTROLS", 550, 130)

    love.graphics.setColor(1, 1, 1)

    love.graphics.print("A / LEFT ARROW     - Move Left", 430, 250)
    love.graphics.print("D / RIGHT ARROW    - Move Right", 430, 310)
    love.graphics.print("SPACE              - Attack", 430, 370)
    love.graphics.print("ESC                - Quit Game", 430, 430)

    love.graphics.setColor(0.8, 0.35, 0.25)
    love.graphics.print("Press BACKSPACE to return", 480, 540)

    love.graphics.setColor(1, 1, 1)
end
function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")
    images.gladiatorLeft = love.graphics.newImage("sprites/Gladiator-Sprite Sheet-Left.png")
    images.gladiatorRight = love.graphics.newImage("sprites/Gladiator-Sprite Sheet.png")

    images.gladiator = {
        left = images.gladiatorLeft,
        right = images.gladiatorRight
    }
    images.player = love.graphics.newImage("sprites/player/player.png")
    loadLevel(1)

end

function love.draw()

    if gameState == "menu" then
        drawMenu()
        return
    elseif gameState == "controls" then
        drawControls()
        return
    end
    love.graphics.clear(0, 0, 0)
    --Jungle
    love.graphics.setColor(1,1,1)
    local bgW = arenaBackground:getWidth()
    local bgH = arenaBackground:getHeight()
    local cropTop = 200
    local cropHeight = bgH - cropTop
    local backgroundQuad = love.graphics.newQuad(0,cropTop,bgW,cropHeight,bgW,bgH)
    local scale = WIDTH / bgW
    local bgY = HEIGHT - cropHeight * scale
    love.graphics.draw(arenaBackground, backgroundQuad, 0, bgY, 0, scale, scale)
    --gladiaotr
    Gladiator.draw(images.gladiator)
    --player
    Player.draw(images.player)
    Player.drawHealth()
    --UI
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("LEVEL " .. currentLevel, 55, 55)
    love.graphics.print(
        "GLADIATOR HP: " .. Gladiator.data.hp,
        55,
        80
    )
end



function love.update(dt)
    if gameState ~= "playing" then
        return
    end
    cupid.update(dt)
    Player.update(dt, currentWalls, WIDTH, HEIGHT)
    Player.data.x = math.max(ARENA_LEFT, math.min(Player.data.x, ARENA_RIGHT - Player.data.w))
    Player.data.y = FLOOR_Y - Player.data.h

    Combat.update(dt)
    local wasAttacking = Gladiator.data.isAttacking
    Gladiator.update(dt, Player.data)

    if Gladiator.data.isAttacking and not wasAttacking then
        local boss = Gladiator.data
        local player = Player.data

        local distance = math.abs((boss.x + boss.w /2 )- (player.x + player.w / 2 ))

        if distance < 110 then
            Player.takeDamage(75)
        end
    end
    Gladiator.data.x = math.max(ARENA_LEFT, math.min(Gladiator.data.x, ARENA_RIGHT  - Gladiator.data.w))
    Gladiator.data.y = FLOOR_Y - Gladiator.data.h
end

function love.mousepressed(x, y, button)
    if button ~= 1 then return end
    if gameState == "menu" then
        local function clicked(b)
            return x >= b.x and
                x <= b.x + b.w and
                y >= b.y and
                y <= b.y + b.h
        end
        if  clicked(menuButtons.start) then
            gameState = "playing"
        elseif clicked(menuButtons.mute) then
            isMuted = not isMuted
        elseif clicked(menuButtons.controls) then
            gameState = "controls"
        end
    end
end
function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end

    if key == "space" and gameState == "playing" then
        Combat.attack(Player.data, Gladiator.data)
    end

    if gameState == "controls" and key == "backspace" then
        gameState = "menu"
        return
    end
end
