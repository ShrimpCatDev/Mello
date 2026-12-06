local shoot={}

function shoot:init(parent)
    self.parent=parent
    self.speed=45
    self.hp=6
    self.drops={
        "pear","pie","popsicle"
    }
    self.bulletTime=2

    initEnemyFramework(self)
end

function shoot:new(x,y,dir)
    local rnd={-1,1}
    local a={x=x,y=y,id="shoot",kind="enemy",w=8,h=8,vx=0,vy=0,prevY=0,kill=false,hp=self.hp,dir=dir or 1}
    self.parent.world:add(a,a.x,a.y,a.w,a.h)

    a.anim=anim.new({452,453},250,"loop")

    a.bt=0
    a.bullets={}

    initEnemy(a)
    table.insert(self.items,a)

    return a
end

local function filter(item,other)
    if other.flag then
        if other.flag==1 then
            return "slide"
        else
            return nil
        end
    end
    return "cross"
end

function shoot:update(dt)
    self.timer:update(dt)
    for k,v in pairs(self.items) do
        v.glow=v.glow-dt
        v.bt=v.bt+dt

        if v.bt>=self.bulletTime then
            v.bt=0
            local b={x=v.x+3,y=v.y+2,w=4,h=4,anim=anim.new({456,457},40,"loop"),kind="ebullet",vx=100*-v.dir,vy=0,kill=false,lt=3}
            self.parent.world:add(b,b.x,b.y,b.w,b.h)
            table.insert(v.bullets,b)

            local s=assets.sfx.shoot1
            s:stop()
            s:setPitch(love.math.random(80,100)/100)
            s:play()

            if v.squish then timer.cancel(v.squish) end
            v.squish=timer.tween(0.06,v,{bw=1.4,bh=0.6},"out-quad",function()
                v.squish=timer.tween(0.1,v,{bw=1,bh=1},"out-back")
            end)
        end

        if v.x+(v.w/2)>=self.parent.player.x+(self.parent.player.w/2) then
            v.dir=1
        else
            v.dir=-1
        end

        v.prevY=v.y
        v.vy=v.vy+self.parent.world.gravity*dt
        v.x=v.x+v.vx*dt
        v.y=v.y+v.vy*dt

        v.anim:update(dt)

        wrap(v,self.parent.world)

        local ax,ay,col,len=self.parent.world:move(v,v.x,v.y,self.parent.filter)
        v.x,v.y=ax,ay

        for _,h in ipairs(col) do
            if (h.other.flag==1 or h.other.flag==2) and h.normal.y<0 then
                v.vy=0
            end

            if h.other.flag==1 and h.normal.y>0 then
                v.vy=0
            end

            if h.other.kind=="pbullet" then
                damageEnemy(h,v,self)
            end

            if h.other.kind=="player" then
                h.other:damage()
            end
        end

        for _,b in ipairs(v.bullets) do
            b.lt=b.lt-dt
            b.anim:update(dt)
            b.x=b.x+b.vx*dt

            wrap(b,self.parent.world)

            local ax,ay,col,len=self.parent.world:move(b,b.x,b.y,filter)
            b.x,b.y=ax,ay

            for u,h in ipairs(col) do
                if h.other.flag==1 and h.normal.x~=0 then
                    b.kill=true
                end
                if h.other.kind=="player" then
                    b.kill=true
                    h.other:damage()
                end
            end
            if b.lt<=0 then b.kill=true end
        end
        killStuff(self.parent.world,v.bullets)
    end
    killStuff(self.parent.world,self.items)
end

function shoot:draw()
    dwrap(function()
        for k,v in pairs(self.items) do
            for _,b in ipairs(v.bullets) do
                sheet:draw(b.anim:get(),b.x,b.y)
            end
            drawEnemy(v,function(o) end)
        end
    end)
end

return shoot