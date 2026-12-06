local map={}

function map:enter()
    shove.createLayer("map")
    self.options=require("utils/settings")
    --self.options:init()

    self.reflection=lg.newCanvas(conf.gw,conf.gh)

    self.shader=love.graphics.newShader("shaders/wave.glsl")

    self.shader:send("ampX",0.007)
    self.shader:send("ampY",0.0)
    self.shader:send("freqX",80.0)
    self.shader:send("freqY",0.0)
    self.shader:send("speedX",3.0)
    self.shader:send("speedY",0.0)
    self.shader:send("col",color("#50b5f0",1))
end

function map:update(dt)
    if not self.options.active then

    end
    self.options:update(dt)
    self.shader:send("time",love.timer.getTime())
end

function map:draw()
    local pos={
        0,10,-12,4,-3
    }
    local img=assets.sprites.islands.island1

    lg.setCanvas(self.reflection)
        for i=1,5 do
            lg.draw(img,i*24-8,conf.gh/2-8+pos[i]+(img:getHeight()/2),0,1,-0.8,0,img:getHeight())
        end
    lg.setCanvas()

    shove.beginDraw()
        shove.beginLayer("map")
            lg.clear(color("#1a98e0"))

            lg.setShader(self.shader)
                lg.draw(self.reflection)
            lg.setShader()

            for i=1,5 do
                lg.draw(img,i*24-8,conf.gh/2-8+pos[i])
            end

            self.options:draw()
        shove.endLayer()
    shove.endDraw()
end

return map