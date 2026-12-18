local cupid = require("cupid")
local image

local images = {}
local player = { x = 384, y = 284, w = 64, h = 64, speed = 200 }
local WIDTH,HEIGHT = 1280,720

local walls = {
  -- outer border
  { x = 0, y = 0, w = WIDTH, h = 40 },
  { x = 0, y = HEIGHT - 40, w = WIDTH, h = 40 },
  { x = 0, y = 0, w = 40, h = HEIGHT },
  { x = WIDTH - 40, y = 0, w = 40, h = HEIGHT },
  -- interior walls
  { x = 120, y = 120, w = 200, h = 40 },
  { x = 480, y = 120, w = 200, h = 40 },
  { x = 120, y = 440, w = 200, h = 40 },
  { x = 480, y = 440, w = 200, h = 40 },
  { x = 200, y = 240, w = 40, h = 120 },
  { x = 560, y = 240, w = 40, h = 120 },
}

local function drawSprite(image,box)
  local scaleX = box.w / image:getWidth()
  local scaleY = box.h / image:getHeight()
  love.graphics.draw(image,box.x,box.y,0,scaleX,scaleY)
end

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  images.player = love.graphics.newImage("sprites/player.png")
end
function love.update(dt)
  cupid.update(dt)
  local dx = cupid.input.axis("left","right") * player.speed* dt 
  local dy = cupid.input.axis("up","down") * player.speed * dt
  cupid.move(player,dx,dy,walls)
end

function love.draw()
  love.graphics.clear(0.55,0.5,0.7)
  love.graphics.setColor(0.25,0.2,0.35)
  for _, wall in ipairs(walls) do
    love.graphics.rectangle("fill", wall.x,wall.y,wall.w,wall.h)
  end
  love.graphics.setColor(1,1,1)
  drawSprite(images.player, player)

end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end
