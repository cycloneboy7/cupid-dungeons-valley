local cupid = require("cupid")
local Utils = require("src.utils")

local Player = {}

Player.data = {x=384,y=284,w=64,h=64,speed=200,
    hp = 100,
    maxHp = 100,
    alive = true,
    invincibilityTimer = 0
}

function Player.load(spawn)
    local player = Player.data
    player.x = spawn.x
    player.y = spawn.y

    player.hp = player.maxHp
    player.alive = true
    player.invincibilityTimer = 0
    
end

function Player.takeDamage(amount)
    local player = Player.data

    if not player.alive or player.invincibilityTimer > 0 then
        return
    end

    player.hp = math.max(0, player.hp - amount)
    player.invincibilityTimer = 0.5

    if player.hp <= 0 then
        player.alive = false
    end
end
function Player.drawHealth()
    local player = Player.data

    local x = 40
    local y = 35
    local width = 300
    local height = 22

    love.graphics.setColor(0.15, 0.15, 0.15)
    love.graphics.rectangle("fill", x, y, width, height)

    love.graphics.setColor(0.1,0.85, 0.2)
    love.graphics.rectangle("fill", x, y, width * (player.hp / player.maxHp), height)

    love.graphics.setColor(1,1,1)
    love.graphics.rectangle("line", x, y, width, height)
    love.graphics.print("PLAYER", x, y - 20)
end
function Player.update(dt,walls,width,height)
    local player = Player.data
    if not player.alive then
        return
    end
    local dx = cupid.input.axis("left", "right") * player.speed * dt
    local dy = 0
    
    cupid.move(player,dx,dy,walls)
    
    player.x = Utils.clamp(player.x,0,width - player.w)
    player.y = Utils.clamp(player.y,0,height - player.h)

    player.invincibilityTimer = math.max(0, player.invincibilityTimer - dt)

    
end

function Player.draw(image)
  local player = Player.data

  local scaleX = player.w / image:getWidth()
  local scaleY = player.h / image:getHeight()

  love.graphics.setColor(1,1,1)
  love.graphics.draw(image,player.x,player.y,0,scaleX,scaleY)
end

return Player
