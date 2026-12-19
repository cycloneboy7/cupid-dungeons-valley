local cupid = require("cupid")
local Player = require("src.player")
local Gladiator = require("src.gladiator")
local Combat = require("src.combat")
local Levels = require("src.levels")

local images = {}

local WIDTH, HEIGHT = 1280, 720

local currentLevel = 1
local currentWalls = {}

local function loadLevel(index)
  local level = Levels.get(index)

  if not level then
      return
    end 

    currentLevel = index
    currentWalls = level.walls

    Player.load(level.spawn)
    Gladiator.load()
end

function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")
    images.player = love.graphics.newImage("sprites/player.png")
    images.gladiatorLeft = love.graphics.newImage("sprites/Gladiator-Sprite Sheet-Left.png")
    images.gladiatorRight = love.graphics.newImage("sprites/Gladiator-Sprite Sheet.png")

    images.gladiator = {
      left = images.gladiatorLeft,
      right = images.gladiatorRight
    }
    Player.data.y = 520
    Gladiator.data.y = 520
    loadLevel(1)
end

function love.update(dt)
    cupid.update(dt)

    Player.update(dt, currentWalls, WIDTH, HEIGHT)

    Combat.update(dt)
    Gladiator.update(dt, Player.data)
end

function love.draw()
    love.graphics.clear(0.55, 0.5, 0.7)

    love.graphics.setColor(0.25, 0.2, 0.35)

    for _, wall in ipairs(currentWalls) do
        love.graphics.rectangle(
            "fill",
            wall.x,
            wall.y,
            wall.w,
            wall.h
        )
    end

    Gladiator.draw(images.gladiator)
    Player.draw(images.player)

    love.graphics.setColor(1, 1, 1)

    love.graphics.print("LEVEL " .. currentLevel, 55, 55)

    love.graphics.print(
        "GLADIATOR HP: " .. Gladiator.data.hp,
        55,
        80
    )
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end

    if key == "space" then
        Combat.attack(Player.data, Gladiator.data)
    end
end
