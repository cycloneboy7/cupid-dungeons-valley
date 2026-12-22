local Combat = {}
local Audio = require("src.audio")

Combat.cooldown = 0
Combat.attackDuration = 0.15

function Combat.update(dt)
  Combat.cooldown = math.max(0,Combat.cooldown - dt)
end

function Combat.attack(player, gladiator)
  if not gladiator.alive then 
    return false
  end

  if Combat.cooldown > 0 then
    return false
  end
  Combat.cooldown = 0.5

  local px = player.x + player.w / 2
  local py = player.y + player.h / 2

  local gx = gladiator.x + gladiator.w /2
  local gy = gladiator.y + gladiator.h /2 

  local dx = gx - px
  local dy = gy - py

  local distance = math.sqrt(dx * dx + dy * dy)

  if distance <= 130 then
        Audio.player()
        gladiator.hp = math.max(0, gladiator.hp - 10)
        

    print("Hit!!!!", gladiator.hp - 10)

    if gladiator.hp == 0 then
      gladiator.alive = false
      print("GLADIATOR DEAFEATED!")
    end
    return ture
  end
  print("too far!!")
  return false
end

return Combat

