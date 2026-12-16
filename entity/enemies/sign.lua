local sign={}

function sign:init(parent)
    self.parent=parent
    self.speed=45
    self.hp=50000
    self.drops={
        "cherry"
    }

    initEnemyFramework(self)
    self.time=0
end

function sign:new(x,y,dir,data)
    local rnd={-1,1}
    local a={x=x,y=y,id="sign",kind="enemy",w=8,h=8,vx=0,vy=0,prevY=0,kill=false,hp=self.hp,dir=dir or 1,ignore=true}
    a.data=data or {}
    a.colliding=false
    self.parent.world:add(a,a.x,a.y,a.w,a.h)

    initEnemy(a)
    table.insert(self.items,a)

    return a
end

function sign:update(dt)
    self.time=self.time+dt
    self.timer:update(dt)
    for k,v in pairs(self.items) do
        v.glow=v.glow-dt

        wrap(v,self.parent.world)

        local ax,ay,col,len=self.parent.world:move(v,v.x,v.y,self.parent.filter)
        v.x,v.y=ax,ay

        v.colliding=false
        for _,h in ipairs(col) do
            if h.other.kind=="player" then
                v.colliding=true
                if input:pressed("up") then
                    dialog:say(v.data.text or "BLANK TEXT LOL :3")
                end
            end
        end
    end

    killStuff(self.parent.world,self.items)
end

function sign:draw()
    dwrap(function()
        for k,v in pairs(self.items) do
            local o=0
            if v.dir==-1 then
                o=8
            end
            sheet:draw(503,v.x+v.w/2,v.y+v.h,0,v.dir*v.bw,v.bh,v.w/2,v.h)

            if v.colliding then
                sheet:draw(547,v.x+v.w/2+1,v.y-6+math.cos(self.time*6),0,v.dir*v.bw,v.bh,v.w/2,0)
            end
        end
    end)
end

return sign