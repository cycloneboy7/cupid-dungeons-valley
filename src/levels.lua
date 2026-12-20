local Levels = {}

Levels.data = {
  {
        name = "Forest Arena",
        spawn = {x = 150, y = 520},
    
        floorY = 580,
        boundaries = {
                left = 100,
                right = 1180,
        },

        background = {
            cloudsBack = "assets/Background/CloudsBack.png",
            bgBack = "assets/Background/BGBack.png",
            bgFront = "assets/Background/BGFront.png",
            cloudsFront = "assets/Background/CloudsFront.png"
        },

        foreground = {
            tileset = "assets/Foreground/Tileset.png",
            trees = "assets/Foreground/Trees.png"
        },

        
        walls = {}
  }
}

function Levels.drawArena(images,width,height)
    love.graphics.setColor(1,1,1)
    -- distant 
    love.graphics.draw(
        images.bgBack,0,0,0, width / images.bgBack:getWidth(), height / images.bgBack:getHeight()
    )
    --near
    love.graphics.draw(
        images.bgFront,0,0,0, width / images.bgBack:getWidth(), height / images.bgBack:getHeight()
    )
    --clouds
    love.graphics.draw(
        images.cloudsBack,0,0,0, width / images.bgBack:getWidth(), height / images.bgBack:getHeight()
    )
    love.graphics.draw(
        images.cloudsFront,0,0,0, width / images.bgBack:getWidth(), height / images.bgBack:getHeight()
    )
end

function Levels.get(index)
  return Levels.data[index]
end

return Levels