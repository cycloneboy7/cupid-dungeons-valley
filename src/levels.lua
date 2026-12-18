local Levels = {}

Levels.data = {
  {
    name = "Arena",
    spawn = {x = 80, y = 80},
    exit = { x = 1100, y = 600, w = 70, h = 70 },
    walls = {}
  }
}

function Levels.get(index)
  return Levels.data[index]
end

return Levels