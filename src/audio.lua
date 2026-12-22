local Audio = {}

local sounds = {}

function Audio.load()
    sounds.hammer = love.audio.newSource("audio/explosion.wav", "static")
    sounds.music = love.audio.newSource("audio/time_for_adventure.mp3", "stream")

    sounds.music:setLooping(true)
    sounds.music:setVolume(0.35)

    sounds.music:play()
end

function Audio.hammer()
    sounds.hammer:stop()
    sounds.hammer: play()
end

function Audio.toggleMusic(muted)
    if muted then
        sounds.music:pause()
    else
        sounds.music:play()
    end
end

return Audio