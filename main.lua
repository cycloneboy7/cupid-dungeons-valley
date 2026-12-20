local cupid = require("cupid")
local Player = require("src.player")
local Gladiator = require("src.gladiator")
local Combat = require("src.combat")
local Levels = require("src.levels")

local images = {}
local arenaImages = {}

local WIDTH, HEIGHT = 1280, 720
local FLOOR_Y = 585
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

    FLOOR_Y = level.floorY + 5
    ARENA_LEFT = level.boundaries.left
    ARENA_RIGHT = level.boundaries.right

    arenaImages.cloudsBack = love.graphics.newImage(level.background.cloudsBack)
    arenaImages.bgBack = love.graphics.newImage(level.background.bgBack)
    arenaImages.bgFront = love.graphics.newImage(level.background.bgFront)
    arenaImages.cloudsFront = love.graphics.newImage(level.background.cloudsFront)
    -- Load foreground assets
    arenaImages.tileset = love.graphics.newImage(level.foreground.tileset)
    arenaImages.trees = love.graphics.newImage(level.foreground.trees)

    Player.load(level.spawn)
    Player.data.y = FLOOR_Y - Player.data.h
    Gladiator.load()
    Gladiator.data.y = FLOOR_Y - Gladiator.data.h

end

function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")

    images.player = love.graphics.newImage("sprites/player/player.png")
    images.gladiatorLeft = love.graphics.newImage("sprites/Gladiator-Sprite Sheet-Left.png")
    images.gladiatorRight = love.graphics.newImage("sprites/Gladiator-Sprite Sheet.png")
    arenaImages.trees = love.graphics.newImage("assets/Foreground/Trees.png")
    arenaImages.tileset = love.graphics.newImage("assets/Foreground/Tileset.png")
    images.gladiator = {
      left = images.gladiatorLeft,
      right = images.gladiatorRight
    }
    loadLevel(1)

end

local function drawTrees()
    local treeSheet = arenaImages.trees

    local smallTree = love.graphics.newQuad(34,51,57,77,treeSheet:getDimensions())

    local largeTree = love.graphics.newQuad(
        167,20,62,108, treeSheet:getDimensions()
    )

    love.graphics.setColor(1,1,1)
    love.graphics.draw(treeSheet,smallTree,1050,FLOOR_Y - 154, 0, 2, 2)
    love.graphics.draw(treeSheet,largeTree,35,FLOOR_Y - 216, 0, 2, 2)
    love.graphics.draw(treeSheet, smallTree, 250, FLOOR_Y - 154, 0, 1.5, 1.5)
    love.graphics.draw(
        treeSheet, largeTree,
        850, FLOOR_Y - 216,
        0, 1.5, 1.5
    )
end

local function drawArenaFloor()
    local sheet = arenaImages.tileset
    local grassTile = love.graphics.newQuad(103,29,49,13, sheet:getDimensions())
    love.graphics.setColor(1,1,1)
    local titleWidth = 90
    local tileY = FLOOR_Y - 5
    local groundX = ARENA_LEFT
    local groundWidth = ARENA_RIGHT - ARENA_LEFT

    love.graphics.setColor(0.24,0.13,0.10)
    love.graphics.rectangle("fill", groundX, FLOOR_Y +  18, groundWidth, HEIGHT - FLOOR_Y - 18)

    --earth ground--
    love.graphics.setColor(0.32,0.20,0.15)
    love.graphics.rectangle("fill", groundX, FLOOR_Y + 15, groundWidth,8)

    love.graphics.setColor(1,1,1)
    for x = ARENA_LEFT, ARENA_RIGHT - titleWidth, titleWidth do
        love.graphics.draw(sheet,grassTile,x,tileY,0,2,2)
    end
end

function love.draw()
    love.graphics.clear(0, 0, 0)

    Levels.drawArena(arenaImages, WIDTH,HEIGHT)
    drawArenaFloor()
    drawTrees()
    

    Gladiator.draw(images.gladiator)
    Player.draw(images.player)

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("LEVEL " .. currentLevel, 55, 55)
    love.graphics.print(
        "GLADIATOR HP: " .. Gladiator.data.hp,
        55,
        80
    )


    love.graphics.setColor(1, 0, 0)
    love.graphics.line(0, FLOOR_Y, WIDTH, FLOOR_Y)
    love.graphics.setColor(1, 1, 1)
end



function love.update(dt)
    cupid.update(dt)

    Player.update(dt, currentWalls, WIDTH, HEIGHT)
    Player.data.y = FLOOR_Y - Player.data.h

    Combat.update(dt)
    Gladiator.update(dt, Player.data)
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
