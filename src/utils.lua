local Utils = {}

function Utils.distance(x1,y1,x2,y2)
  local dx = x2-x1
  local dy = y2-y1

  return math.sqrt(dx * dx + dy * dy)
end

function Utils.checkCollision(a,b)
  return a.x < b.x + b.w
    and a.x + a.w > b.x
    and a.y < b.y + b.h
    and a.y + a.h > b.y
end

function Utils.clamp(value, min, max)
  return math.max(min,math.min(max,value))
end

return Utils