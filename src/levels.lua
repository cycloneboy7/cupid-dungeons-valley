local Levels = {}

Levels.data = {
  {
    name = "Arena",
    spawn = {x = 80, y = 520},
    walls = {}
  }
}

function Levels.get(index)
  return Levels.data[index]
end

return Levels