local Utils = require("src.utils")

local Gladiator = {}

Gladiator.data = {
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
  frame = 0,
  animRow = 0
}

function Gladiator.load()
  local boss = Gladiator.data

  boss.x = 900
  boss.y = 300
  boss.hp = boss.maxHp
  boss.alive = true
  boss.facing = "left"
  boss.animTimer = 0
  boss.frame = 0
  boss.animRow = 0
end

function Gladiator.update(dt, player)
  local boss = Gladiator.data

  if not boss.alive then
    return
  end

  local dx = player.x - boss.x
  local dy = player.y - boss.y

  local distance = Utils.distance(boss.x,boss.y,player.x,player.y)

  local moving = false

  if distance > 75 then
    local nx = dx / distance
    local ny = dy / distance

    boss.x = boss.x + nx * boss.speed * dt
    boss.y = boss.y + ny * boss.speed * dt

    moving = true
  end
  boss.facing = dx < 0 and "left" or "right"
  boss.animRow = moving and 1 or 0
  boss.animTimer = boss.animTimer + dt

  local frameCount = moving and 8 or 5

  boss.frame = math.floor(boss.animTimer * 8 ) % frameCount
  end

function Gladiator.draw(image) 
  local boss = Gladiator.data

  if not boss.alive then
    return
  end

  local sheet

  if boss.facing == "left" then 
    sheet = image.left
  else
    sheet = image.right
  end

  local quad = love.graphics.newQuad(boss.frame * 32, boss.animRow * 32, 32, 32, sheet:getDimensions())

  love.graphics.setColor(1,1,1)
  love.graphics.draw(sheet,quad,boss.x,boss.y,0,2,2)

  love.graphics.setColor(0.15,0.15,0.15)
  love.graphics.rectangle("fill", boss.x, boss.y - 12, boss.w,7)

  love.graphics.setColor(0.9,0.1,0.1)
  love.graphics.rectangle("fill",boss.x,boss.y-12,boss.w * (boss.hp / boss.maxHp),7)

  love.graphics.setColor(1,1,1)

end

return Gladiator