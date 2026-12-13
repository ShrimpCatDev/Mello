local bg={}

function bg:init()
    self.snow={}
    self.st=0.1
    self.t=0

    for i=1,20 do
        table.insert(self.snow,{x=math.random(0,conf.gw),y=math.random(0,conf.gh),s=math.random(1,3),kill=false})
    end
end

function bg:update(dt)
    self.t=self.t+dt
    if self.t>=self.st then
        self.t=0
        table.insert(self.snow,{x=math.random(0,conf.gw),y=-8,s=math.random(1,3),kill=false})
    end

    for k,v in ipairs(self.snow) do
        v.y=v.y+(v.s*8)*dt
        v.x=v.x+math.cos(love.timer.getTime()*0.5+k)*v.s*0.2
    end

    killStuff(nil,self.snow)
end

function bg:draw()
    --lg.draw(assets.bgs.mountains)
    lg.clear(color("#0c0c1a"))
    local colors={
        color("#3b3343"),
        color("#5f5666"),
        color("#b5a9a3")
    }
    
    for k,v in ipairs(self.snow) do
        lg.setColor(colors[v.s])
        lg.rectangle("fill",v.x,v.y,v.s,v.s)
    end
end

return bg