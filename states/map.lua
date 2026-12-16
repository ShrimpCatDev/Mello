local map={}

function map:init()
    save.data.score=save.data.score or 0
    self.score=save.data.score
end

function map:enter(prev,score)
    shove.createLayer("map")
    self.options=require("utils/settings")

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

    self.timer=timer:new()

    self.waveLines={}

    for i=0,20 do
        local t={y=math.random(0,conf.gh-1),w=math.random(4,10),kill=false}
        t.x=math.random(0,conf.gw-t.w)
        t.spd=math.random(5,7)+(t.y/8)
        table.insert(self.waveLines,t)
    end

    self.timer:every(0.5,function()
        local t={y=math.random(0,conf.gh-1),w=math.random(4,10),spd=math.random(5,14),kill=false}
        t.x=conf.gw+t.w
        table.insert(self.waveLines,t)
    end)

    self.fade=require("utils/fade")
    self.fade:init()
    self.fade:fade(0.5,1,0)

    self.islands={}
    local pos={
        0,10,-12,4,-3
    }

    local n={
        "Castle Island", "Blizzard Island", "Sandy Island", "Coral Island", "Lava Island"
    }

    local imgs={
        assets.sprites.islands.island1,
        assets.sprites.islands.island2,
        assets.sprites.islands.island3,
        assets.sprites.islands.island4,
        assets.sprites.islands.island5
    }

    self.unlocked=2

    for i=1,5 do
        local x,y=i*24-8,conf.gh/2-8+pos[i]
        table.insert(self.islands,{x=x,y=y,name=n[i],img=imgs[i]})
    end

    self.sel={
        i=1
    }
    self.sel.x,self.sel.y=self.islands[self.sel.i].x,self.islands[self.sel.i].y

    self.introPlayed=false

    self.music=assets.music.mapIntro
    self.music:stop()
    --self.music:setLooping(true)
    self.music:setVolume(1-self.fade.opacity)
    self.music:play()

    self.birds={}
    self.timer:every(5,function()
        if #self.birds<2 then
            local t={y=conf.gh,w=5,spd=math.random(5,8),kill=false}
            t.x=math.random(0,conf.gw)
            table.insert(self.birds,t)
        end
    end)

    if score then
        self.score=self.score+score
        save.data.score=self.score
        saveData()
    end

    --dialog:demo()
end

function map:update(dt)
    self.music:setVolume(1-self.fade.opacity)

    if not self.introPlayed and self.music:tell()>=self.music:getDuration()-0.05 then
        self.introPlayed=true

        self.music=assets.music.map
        self.music:setLooping(true)
        self.music:setVolume(1-self.fade.opacity)
        self.music:play()
    end

    self.reflectionShader:send("time",love.timer.getTime())
    self.waveShader:send("time",love.timer.getTime())
    self.timer:update(dt)

    for k,v in pairs(self.waveLines) do
        v.x=v.x-v.spd*dt
        if v.x+v.w<0 then v.kill=true end
    end
    killStuff(nil,self.waveLines)

    for k,v in pairs(self.birds) do
        v.x=v.x-v.spd*dt
        v.y=v.y-v.spd*dt
        if v.x+v.w<0 then v.kill=true end
    end
    killStuff(nil,self.birds)
    
    local m=function()
        local x,y=self.islands[self.sel.i].x,self.islands[self.sel.i].y
        if self.sel.t then self.timer:cancel(self.sel.t) end
        self.sel.t=self.timer:tween(0.3,self.sel,{x=x,y=y},"out-cubic")
    end

    if not self.options.active and not self.fade.fading then
        if not dialog.open then
            if input:pressed("pause") then
                self.options:init()
            end
            if input:pressed("left") then
                self.sel.i=self.sel.i-1
                if self.sel.i<1 then self.sel.i=#self.islands end
                m()
            end
            if input:pressed("right") then
                self.sel.i=self.sel.i+1
                if self.sel.i>#self.islands then self.sel.i=1 end
                m()
            end
            if input:pressed("jump") then
                if self.sel.i<=self.unlocked then
                    self.fade:fade(0.5,0,1,"#000000",function()
                        gs.switch(states.level,nil,self.sel.i)
                    end)
                end
            end
            if input:pressed("shoot") then
                self.fade:fade(0.5,0,1,"#000000",function()
                    self.music:stop()
                    gs.switch(states.title)
                end)
            end
        else
            if input:pressed("jump") then
                dialog:advance()
            end
        end
    end

    dialog:update(dt)
    self.options:update(dt)
end

function map:draw()
    local pos={
        0,10,-12,4,-3
    }

    lg.setCanvas(self.reflection)
        lg.clear()
        for k,v in ipairs(self.islands) do
            if k<= self.unlocked then
                lg.setColor(1,1,1,1)
            else
                lg.setColor(0,0,0,0.3)
            end
            lg.draw(v.img,v.x,v.y+(v.img:getHeight()/2),0,1,-0.8,0,v.img:getHeight())
        end
        lg.setColor(1,1,1,1)

        local frames={548,549}
        local time=love.timer.getTime()*4
        for k,v in pairs(self.birds) do
            sheet:draw(frames[math.floor((time+k)%#frames)+1],v.x+3,v.y+32)
        end
    lg.setCanvas()

    shove.beginDraw()
        shove.beginLayer("map")
            lg.clear(color("#1e5bb0"))


            --[[lg.setShader(self.waveShader)
                lg.draw(assets.bgs.wave)
            lg.setShader()]]

            lg.setShader(self.reflectionShader)
                lg.draw(self.reflection)
            lg.setShader()

            lg.setColor(color("#1a98e0"))
            for k,v in pairs(self.waveLines) do
                lg.rectangle("fill",v.x,v.y,v.w,1)
            end

            lg.setColor(1,1,1,1)
            for k,v in ipairs(self.islands) do
                if k<= self.unlocked then
                    lg.setColor(1,1,1,1)
                else
                    lg.setColor(0,0,0,1)
                end

                lg.draw(v.img,v.x,v.y)

                lg.setColor(1,1,1,1)
                if k>self.unlocked then
                    --lg.print("?",v.x+8-2,v.y+8-2+math.cos((-love.timer.getTime()*3)+(k*2)))
                end
            end

            lg.setColor(1,1,1,1)

            local frames={550,551}
            local time=love.timer.getTime()*4
            for k,v in pairs(self.birds) do
                sheet:draw(frames[math.floor((time+k)%#frames)+1],v.x,v.y)
            end

            sheet:draw(565,self.sel.x+8-3,self.sel.y-8+(math.cos(love.timer.getTime()*4)))

            local t=self.islands[self.sel.i].name
            if self.sel.i>self.unlocked then
                t="???"
            end

            local f=lg.getFont()
            lg.setColor(0,0,0,1)
            local yy=20
            wprint(t,conf.gw/2-f:getWidth(t)/2+1,yy+1,3,0.5,2)
            lg.setColor(1,1,1,1)
            wprint(t,conf.gw/2-f:getWidth(t)/2,yy,3,0.5,2)

            lg.setColor(0,0,0,1)
            lg.rectangle("fill",0,conf.gh-f:getHeight()-1,conf.gw,16)

            lg.setColor(1,1,1,1)
            local t="Z: Confirm"
            local f=lg.getFont()
            lg.print(t,1,conf.gh-f:getHeight())

            local t="X: Back"
            local f=lg.getFont()
            lg.print(t,conf.gw-f:getWidth(t)-1,conf.gh-f:getHeight())

            lg.setColor(0,0,0,1)
            lg.rectangle("fill",0,0,conf.gw,f:getHeight()+1)

            lg.setColor(1,1,1,1)
            lg.print("Score: "..self.score,1,1)

            dialog:draw()

            self.fade:draw()

            self.options:draw()
        shove.endLayer()
    shove.endDraw()
end

return map