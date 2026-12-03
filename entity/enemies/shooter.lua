local shoot={}

function shoot:init(parent)
    self.parent=parent
    self.speed=45
    self.hp=6
    self.drops={
        "cherry"
    }

    initEnemyFramework(self)
end

function shoot:new(x,y)
    local rnd={-1,1}
    local a={x=x,y=y,id="shoot",kind="enemy",w=8,h=8,vx=0,vy=0,prevY=0,kill=false,hp=self.hp,dir=1}
    self.parent.world:add(a,a.x,a.y,a.w,a.h)

    a.anim=anim.new({452,453},250,"loop")

    initEnemy(a)
    table.insert(self.items,a)

    return a
end

function shoot:update(dt)
    self.timer:update(dt)
    for k,v in pairs(self.items) do
        v.glow=v.glow-dt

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
    end

    killStuff(self.parent.world,self.items)
end

function shoot:draw()
    dwrap(function()
        for k,v in pairs(self.items) do
            drawEnemy(v,function(o)

            end)
        end
    end)
end

return shoot