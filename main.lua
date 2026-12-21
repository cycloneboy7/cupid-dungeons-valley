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


function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end

    if key == "space" then
        Combat.attack(Player.data, Gladiator.data)
    end
end
