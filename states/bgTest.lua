local bg={}

function bg:init()
    shove.createLayer("bg")
end

function bg:enter(prev)
    local bgs=require.tree("backgrounds")
    self.bg=bgs.snow
    self.bg:init()
end

function bg:update(dt)
    if input:pressed("jump") or input:pressed("shoot") then
        gs.switch(states.title)
    end
    self.bg:update(dt)
end

function bg:draw()
    shove.beginDraw()
        shove.beginLayer("bg")
            self.bg:draw()
        shove.endLayer()
    shove.endDraw()
end

return bg