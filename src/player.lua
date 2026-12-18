local cupid = require("cupid")
local Utils = require("src.utils")

local Player = {}

Player.data = {x=384,y=284,w=64,h=64,speed=200}

function Player.load(spawn)
  local player = Player.data
  player.x = spawn.x
  player.y = spawn.y
end

function Player.update(dt,walls,width,height)
  local player = Player.data

  local dx = cupid.input.axis("left", "right") * player.speed * dt
  local dy = cupid.input.axis("up","down") * player.speed * dt

  cupid.move(player,dx,dy,walls)

  player.x = Utils.clamp(player.x,0,width - player.w)
  player.y = Utils.clamp(player.y,0,height - player.h)
end

function Player.draw(image)
  local player = Player.data

  local scaleX = player.w / image:getWidth()
  local scaleY = player.h / image:getHeight()

  love.graphics.setColor(1,1,1)
  love.graphics.draw(image,player.x,player.y,0,scaleX,scaleY)
end

return Player
