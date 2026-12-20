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

    isWindingUp = false,
    windUpTimer = 0,
    windUpDuration = 0.7
}

function Gladiator.load()
    local boss = Gladiator.data
    
    boss.x = 900
    boss.y = 530
    boss.hp = boss.maxHp
    boss.alive = true
    boss.facing = "left"
    boss.animTimer = 0
    boss.frame = 0
    boss.animRow = 0
    boss.isAttacking = false
    boss.attackTimer = 0
    boss.attackCooldown = 0
    boss.isWindingUp = false
    boss.windUpTimer = 0
end


function Gladiator.update(dt, player)
    local boss = Gladiator.data

    if not boss.alive then return end

    local px = player.x + player.w / 2
    local bx = boss.x + boss.w / 2
    local dx = px - bx

    boss.attackCooldown = math.max(0, boss.attackCooldown - dt)
    boss.facing = dx < 0 and "left" or "right"

    -- WIND-UP
    if boss.isWindingUp then
        boss.windUpTimer = boss.windUpTimer + dt

        boss.animRow = 2
        boss.frame = 0
        local targetX
        if dx < 0 then
            targetX = player.x + player.w + 8
        else
            targetX = player.x - boss.w - 8
        end
        local difference = targetX - boss.x

        boss.x = boss.x + math.max(-boss.speed * 0.5 * dt, math.min(boss.speed * 0.5 * dt, difference))
        if boss.windUpTimer >= boss.windUpDuration then
            boss.isWindingUp = false
            boss.isAttacking = true
            boss.attackTimer = 0
        end
        return
    end

    -- ATTACK ANIMATION
    if boss.isAttacking then
        boss.attackTimer = boss.attackTimer + dt

        boss.animRow = 2

        local attackFrame = math.floor(boss.attackTimer / 0.1)
        boss.frame = math.min(5, attackFrame)

        if boss.attackTimer >= 0.6 then
            boss.isAttacking = false
            boss.attackTimer = 0
            boss.animTimer = 0
            boss.frame = 0
            boss.animRow = 0
            boss.attackCooldown = 0.5
        end
        return
    end

    -- MOVE INTO POSITION
    local targetX
    if dx < 0 then
        targetX = player.x + player.w + 23
    else
        targetX = player.x - boss.w - 23
    end
    local difference = targetX - boss.x

    if math.abs(difference) > 6 then
        local movement = boss.speed * dt

        boss.x = boss.x + math.max(-movement,math.min(movement, difference))

        boss.animRow = 1
        boss.animTimer = boss.animTimer + dt
        boss.frame = math.floor(boss.animTimer * 8) % 8

        return
    end
    -- START WIND-UP
    if boss.attackCooldown <= 0 then
        boss.isWindingUp = true
        boss.windUpTimer = 0
        boss.animRow = 2
        boss.frame = 0
        return
    end
    boss.animRow = 0
    boss.frame = 0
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

    local quad = love.graphics.newQuad(boss.frame * 32,boss.animRow * 32,32,32,sheet:getDimensions())

    -- Draw large sprite, keeping small hitbox
    love.graphics.setColor(1, 1, 1)

    local scaleX = boss.spriteW / 32
    local scaleY = boss.spriteH / 32

    love.graphics.draw(sheet,quad,boss.x - (boss.spriteW - boss.w) / 2,boss.y - (boss.spriteH - boss.h),0,scaleX,scaleY)

    -- Health bar background
    love.graphics.setColor(0.15, 0.15, 0.15)
    love.graphics.rectangle("fill",boss.x,boss.y - 12,boss.w,8)

    -- Health bar
    love.graphics.setColor(0.9, 0.1, 0.1)
    love.graphics.rectangle( "fill", boss.x, boss.y - 12, boss.w * (boss.hp / boss.maxHp), 8)
    love.graphics.setColor(1, 1, 1)
    
    
    
end

return Gladiator
