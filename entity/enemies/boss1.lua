local boss={}

function boss:init(parent)
    self.parent=parent
    self.speed=45
    self.hp=5
    self.drops={
        "cherry"
    }

    initEnemyFramework(self)
end

function boss:new(x,y,dir)
    local rnd={-1,1}
    local a={x=x,y=y,id="boss1",kind="enemy",w=16,h=16,vx=0,vy=0,prevY=0,kill=false,hp=self.hp,dir=dir or 1}
    self.parent.world:add(a,a.x,a.y,a.w,a.h)

    initEnemy(a)
    table.insert(self.items,a)

    return a
end

function boss:update(dt)
    self.timer:update(dt)
    for k,v in pairs(self.items) do
        v.glow=v.glow-dt

        v.prevY=v.y
        v.vy=v.vy+self.parent.world.gravity*dt
        v.x=v.x+v.vx*dt
        v.y=v.y+v.vy*dt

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
    end

    killStuff(self.parent.world,self.items)
end

function boss:draw()
    dwrap(function()
        for k,v in pairs(self.items) do
            lg.setShader(shaders.white)
            shaders.white:send("WhiteFactor",math.ceil(math.max(v.glow,0)))
                local o=0
                if v.dir==-1 then
                    o=8
                end
                sheet:draw(v.anim:get(),v.x+v.w/2,v.y+v.h,0,v.dir*v.bw,v.bh,v.w/2,v.h)
                --func(o,v)
            lg.setShader()
        end
    end)
end

return boss