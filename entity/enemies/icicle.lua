local ice={}

function ice:init(parent)
    self.parent=parent
    self.speed=45
    self.hp=5
    self.drops={
        "cherry"
    }

    initEnemyFramework(self)
end

function ice:new(x,y,dir)
    local rnd={-1,1}
    local a={x=x,y=y,id="icicle",kind="enemy",w=8,h=8,vx=0,vy=0,prevY=0,kill=false,hp=self.hp,dir=dir or 1}
    a.ignore=true
    a.canFall=false
    self.parent.world:add(a,a.x,a.y,a.w,a.h)

    initEnemy(a)
    table.insert(self.items,a)

    return a
end

function ice:update(dt)
    self.timer:update(dt)
    for k,v in pairs(self.items) do
        v.glow=v.glow-dt

        v.prevY=v.y
        v.x=v.x+v.vx*dt

        if v.canFall then
            v.vy=v.vy+self.parent.world.gravity*dt
            v.y=v.y+v.vy*dt
        end

        wrap(v,self.parent.world)

        local ax,ay,col,len=self.parent.world:move(v,v.x,v.y,self.parent.filter)
        v.x,v.y=ax,ay

        local pl=self.parent.player
        if math.bet(v.x,v.w,pl.x,pl.w) and pl.y>v.y then
            v.canFall=true
        end

        for _,h in ipairs(col) do
            if (h.other.flag==1 or h.other.flag==2) and h.normal.y<0 then
                v.vy=0
                v.kill=true
            end

            if h.other.kind=="player" then
                h.other:damage()
                v.kill=true
            end
        end
    end

    killStuff(self.parent.world,self.items)
end

function ice:draw()
    dwrap(function()
        for k,v in pairs(self.items) do
            local o=0
            if v.dir==-1 then
                o=8
            end
            sheet:draw(473,v.x+v.w/2,v.y+v.h,0,v.dir*v.bw,v.bh,v.w/2,v.h)
        end
    end)
end

return ice