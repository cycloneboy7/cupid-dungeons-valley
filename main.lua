local cupid = require("cupid")
local Player = require("src.player")
local Gladiator = require("src.gladiator")
local Combat = require("src.combat")
local Levels = require("src.levels")
local Utils = require("src.utils")

local images = {}
local WIDTH,HEIGHT = 1280,720

local currentLevel = 1
local currentWalls = {}
local currentExit = {}

local gameComplete = false


local function loadlevel(index)
  local level = Levels.get(index)
  if not level then 
    gameComplete = true
    return
  end
  currentLevel = index
  currentWalls = level.walls
  currentExit = level.exit

   Player.load(level.spawn)
  Gladiator.load()
  gameComplete = false
end

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  images.player = love.graphics.newImage("sprites/player.png")
  images.gladiatorLeft = love.graphics.newImage("sprites/Gladiator-Sprite Sheet-Left.png")
  images.gladiatorRight = love.graphics.newImage("sprites/Gladiator-Sprite Sheet.png")

  images.gladiator = { right = images.gladiatorRight, left = images.gladiatorLeft}
  loadlevel(1)
end

function love.update(dt)
  cupid.update(dt)

  if gameComplete then
    return
  end

  local player = Player.data
  local boss = Gladiator.data

  Player.update(dt,currentWalls,WIDTH,HEIGHT)
  Combat.update(dt)
  Gladiator.update(dt,player)

  if not boss.alive then
    if Utils.checkCollision(player,currentExit) then
      gameComplete = true
      print("Level Completed!!!")
    end
  end
end

function love.draw()
  love.graphics.clear(0.55,0.5,0.7)

  if gameComplete then
    love.graphics.setColor(1,1,1)
    love.graphics.printf(
            "GAME COMPLETE", 0, 300, WIDTH, "center"
        )
      return
  end

  local boss = Gladiator.data

  love.graphics.setColor(0.25,0.2,0.35)

  for _, wall in ipairs(currentWalls) do
    love.graphics.rectangle("fill", wall.x,wall.y,wall.w,wall.h)
  end

  if boss.alive then
    love.graphics.setColor(0.9,0.15,0.15)
  else
    love.graphics.setColor(0.2,1,0.3)
  end

  love.graphics.rectangle("fill", currentExit.x,currentExit.y,currentExit.w,currentExit.h)

  Gladiator.draw(images.gladiator)
  Player.draw(images.player)

  love.graphics.setColor(1,1,1)

  love.graphics.print("Level" .. currentLevel, 55,55)

  love.graphics.print("GLADIATOR HP: " ..boss.hp, 55,80)

  if not boss.alive then
    love.graphics.print("Exit Unlocked", 55,110)
  end
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end

  if key == "space" and not gameComplete then 
    Combat.attack(Player.data,Gladiator.data)
  end
end
