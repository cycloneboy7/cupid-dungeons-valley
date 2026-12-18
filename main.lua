local cupid = require("cupid")
local image

local images = {}
local player = { x = 384, y = 284, w = 64, h = 64, speed = 200 }
local WIDTH,HEIGHT = 1280,720

local currentLevel = 1
local walls = {}
local exit = {}
local gameComplete = false
local attackCooldown = 0
local attackTimer = 0

local gladiator = {
    x = 900,
    y = 300,
    w = 64,
    h = 64,
    hp = 100,
    maxHp = 100,
    speed = 90,
    alive = true,
    facing = "left",
    animTimer = 0,
    frame = 1,
    animRow = 0
}

local levels = {
  {
    -- spawn point
    spawn = {x = 80, y = 80},
    -- exit
    exit = { x = 1100, y = 600, w = 70, h = 70 },

    walls = {}
  }
}

local function loadlevel(index)
  local level = levels[index]
  if not level then 
    gameComplete = true
    return
  end
  currentLevel = index
  walls = level.walls
  exit = level.exit

  player.x = level.spawn.x
  player.y = level.spawn.y

  gameComplete = false
end

local function checkExit()
    return player.x < exit.x + exit.w
        and player.x + player.w > exit.x
        and player.y < exit.y + exit.h
        and player.y + player.h > exit.y
end

local function drawSprite(image,box)
  local scaleX = box.w / image:getWidth()
  local scaleY = box.h / image:getHeight()
  love.graphics.draw(image,box.x,box.y,0,scaleX,scaleY)
end

local function attackGladiator()
  if not gladiator.alive or attackCooldown > 0 then
    return
  end

  attackCooldown = 0.45
  attackTimer = 0.15

  local px = player.x + player.w / 2
  local py = player.y + player.h / 2

  local gx = gladiator.x + gladiator.w / 2
  local gy = gladiator.y + gladiator.h / 2

  local dx = gx - px
  local dy = gy - py

  local distance = math.sqrt(dx * dx + dy * dy)

  if distance < 100 then
    gladiator.hp = gladiator.hp - 25

    print("hit ", gladiator.hp)

    if gladiator.hp <= 0 then
        gladiator.hp = 0
        gladiator.alive = false
  
        print("Exit Opened")
      end
  else
    print("Too far attack from closer")
  end
end

--gladiator
local function getFrame(sheet,column,row)
  return love.graphics.newQuad(
      column * 32 , row * 32 , 32 ,  32 , sheet:getDimensions()
    )
end
local function updateGladiatorAnimation(dt,moving) 
  if moving then
        gladiator.animRow = 1
  else
      gladiator.animRow = 0
  end
  gladiator.animTimer = gladiator.animTimer + dt
  local framecount = moving and 8 or 5
  gladiator.frame = math.floor(gladiator.animTimer * 8) % framecount
end
local function updateGladiator(dt)
  if not gladiator.alive then
    return
  end

  local dx = player.x - gladiator.x
  local dy = player.y - gladiator.y

  local distance = math.sqrt(dx * dx + dy * dy)
  local moving = false

  if distance > 75 then
    local nx = dx / distance
    local ny = dy / distance

    gladiator.x = gladiator.x + nx * gladiator.speed * dt
    gladiator.y = gladiator.y + ny * gladiator.speed * dt
    moving = true
  end
  if dx < 0 then
    gladiator.facing = "left"
  else
    gladiator.facing = "right"
  end

  updateGladiatorAnimation(dt, moving)
end

local function drawGladiator()
  if not gladiator.alive then
    return
  end
  local sheet

  if gladiator.facing == 'left' then
    sheet = images.gladiatorLeft
  else
    sheet = images.gladiatorRight
  end

  local quad = getFrame(sheet,gladiator.frame,gladiator.animRow)

  love.graphics.setColor(1,1,1)
  love.graphics.draw(sheet,quad,gladiator.x,gladiator.y, 0,2,2)
  
end


function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  images.player = love.graphics.newImage("sprites/player.png")

  loadlevel(1)

  images.gladiatorLeft = love.graphics.newImage("sprites/Gladiator-Sprite Sheet-Left.png")
  images.gladiatorRight = love.graphics.newImage("sprites/Gladiator-Sprite Sheet.png")
end


function love.update(dt)
  cupid.update(dt)

  if gameComplete then
    return
  end
  
  local dx = cupid.input.axis("left","right") * player.speed* dt 
  local dy = cupid.input.axis("up","down") * player.speed * dt
  cupid.move(player,dx,dy,walls)

  --gladiator
  attackCooldown = math.max(0,attackCooldown - dt)
  attackTimer = math.max(0,attackTimer - dt)

  if not gladiator.alive then 
    if checkExit() then
      gameComplete = true
    end
    return
  end
  updateGladiator(dt)

  if checkExit() then
    loadlevel(currentLevel + 1)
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

  love.graphics.print(
    "GLADIATOR HP: " .. gladiator.hp,
    55,
    80
  )
  if not gladiator.alive then
    love.graphics.print("EXIT UNLOCKED!", 55, 110)
  end
  love.graphics.setColor(0.25,0.2,0.35)
  for _, wall in ipairs(walls) do
    love.graphics.rectangle("fill", wall.x,wall.y,wall.w,wall.h)
  end

   if gladiator.alive then
    love.graphics.setColor(0.9,0.15,0.15)
  else
    love.graphics.setColor(0.2,1,0.3)
  end
  love.graphics.rectangle("fill", exit.x, exit.y, exit.w, exit.h)
  love.graphics.setColor(1,1,1)
  drawGladiator()
  drawSprite(images.player, player)

  love.graphics.print("LEVEL " .. currentLevel, 55, 55)

  
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end

  if key == "space" then 
    attackGladiator()
  end
end
