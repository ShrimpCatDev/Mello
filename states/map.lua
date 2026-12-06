local map={}

function map:enter()
    shove.createLayer("map")
    self.options=require("utils/settings")
    --self.options:init()

    self.reflection=lg.newCanvas(conf.gw,conf.gh)

    self.reflectionShader=love.graphics.newShader("shaders/wave.glsl")

    self.reflectionShader:send("ampX",0.007)
    self.reflectionShader:send("ampY",0.0)
    self.reflectionShader:send("freqX",80.0)
    self.reflectionShader:send("freqY",0.0)
    self.reflectionShader:send("speedX",3.0)
    self.reflectionShader:send("speedY",0.0)
    self.reflectionShader:send("col",color("#50b5f0",1))

    self.waveShader=love.graphics.newShader("shaders/wave.glsl")

    self.waveShader:send("ampX",0.04)
    self.waveShader:send("ampY",0.03)
    self.waveShader:send("freqX",40.0)
    self.waveShader:send("freqY",40.0)
    self.waveShader:send("speedX",3.0)
    self.waveShader:send("speedY",3.0)
    self.waveShader:send("ofsX",0)
    self.waveShader:send("ofsY",0)
    self.waveShader:send("col",color("#ffffff",1))
end

function map:update(dt)
    if not self.options.active then

    end
    self.options:update(dt)
    self.reflectionShader:send("time",love.timer.getTime())
    self.waveShader:send("time",love.timer.getTime())
end

function map:draw()
    local pos={
        0,10,-12,4,-3
    }
    local img=assets.sprites.islands.island1

    lg.setCanvas(self.reflection)
        lg.clear()
        for i=1,5 do
            lg.draw(img,i*24-8,conf.gh/2-8+pos[i]+(img:getHeight()/2),0,1,-0.8,0,img:getHeight())
        end
    lg.setCanvas()

    shove.beginDraw()
        shove.beginLayer("map")
            lg.clear(color("#1a98e0"))


            lg.setShader(self.waveShader)
                lg.draw(assets.bgs.wave)
            lg.setShader()

            lg.setShader(self.reflectionShader)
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