
local Levels = {}

Levels.data = {
    {
        name = "Dark Jungle",

        background = "assets/Background.png",

        spawn = {
            x = 150,
            y = 601
        },

        floorY = 637,

        boundaries = {
            left = 50,
            right = 1230
        },

        walls = {}
    }
}

function Levels.get(index)
    return Levels.data[index]
end

return Levels
