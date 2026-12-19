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

  spriteW = 256,
  spriteH = 256,

  facing = "left",

  animTimer = 0,
  frame = 0,
  animRow = 0,

  isAttacking = false,
  attackTimer = 0,
  attackCooldown = 0,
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
  boss.isAttacking = false
  boss.attackTimer = 0
  boss.attackCooldown = 0
end

function Gladiator.update(dt, player)
  local boss = Gladiator.data

  if not boss.alive then
    return
  end

  local px = player.x + player.w / 2
  local py = player.y + player.h / 2

  local bx = boss.x + boss.w / 2
  local by = boss.y + boss.h / 2

  local dx = px - bx
  local dy = py - by

  boss.attackCooldown = math.max(0,boss.attackCooldown - dt)

  if boss.isAttacking then
    boss.attackTimer = boss.attackTimer + dt

    boss.animRow = 2
    boss.frame = math.min(7,math.floor(boss.attackTimer / 0.1))

    if boss.attackTimer >= 0.8 then
      boss.isAttacking = false
      boss.attackTimer = 0
      boss.frame = 0
      boss.animRow = 0
    end

    return
  end

  boss.facing = dx < 0 and "left" or "right"
  
  local verticalTarget = player.y + player.h / 2 - boss.h / 2
  if math.abs(verticalTarget - boss.y) > 3 then
    local diffrence = verticalTarget - boss.y    
    local movement = boss.speed * dt

    boss.y = boss.y + math.max(-movement, math.min(movement,diffrence))
    
    boss.animRow = 1
    boss.animTimer = boss.animTimer + dt
    boss.frame = math.floor(boss.animTimer * 8) % 8

    return
  end

  local gap = 1
  local horizontalTarget

  if dx < 0 then
    horizontalTarget = player.x + player.w + (boss.spriteW - boss.w) / 2 + gap
  else
    horizontalTarget = player.x - boss.w - (boss.spriteW - boss.w) / 2 - gap
  end
  if math.abs(horizontalTarget - boss.x) > 6 then
    local diffrence = horizontalTarget - boss.x
    local movement = boss.speed * dt
    
    boss.x = boss.x + math.max(-movement, math.min(movement, diffrence))

    boss.animRow = 1 
    boss.animTimer = boss.animTimer + dt
    boss.frame = math.floor(boss.animTimer * 8) % 8

    return
  end

  if boss.attackCooldown <= 0 then
    boss.isAttacking = true
    boss.attackTimer = 0
    boss.attackCooldown = 1.2

    boss.animRow = 2
    boss.frame = 0
  else
    boss.animRow = 0
    boss.frame = 0
  end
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
  local scaleX = boss.spriteW / 32
  local scaleY = boss.spriteH / 32
  love.graphics.draw(sheet,quad, boss.x - (boss.spriteW - boss.w) / 2, boss.y - (boss.spriteH - boss.h), 0,scaleX,scaleY)

  love.graphics.setColor(0.15,0.15,0.15)
  love.graphics.rectangle("fill", boss.x, boss.y - 12, boss.w,8)

  love.graphics.setColor(0.9,0.1,0.1)
  love.graphics.rectangle("fill",boss.x,boss.y-12,boss.w * (boss.hp / boss.maxHp),8)

  love.graphics.setColor(1,1,1)

end

return Gladiator
