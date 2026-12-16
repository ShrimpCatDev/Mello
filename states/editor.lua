local exp={}

function exp:init()
    shove.createLayer("map")
    
end

function exp:reset(name)
    self.map=require("map")
    self.map:init()
    self.selectedTile=1
    self.selectedFlag=1
    self.mouse={x=0,y=0}

    self.modes={"draw","select"}
    self.selectedMode=1
    self.mode=self.modes[self.selectedMode]

    self.name=name

    self.bar={
        y=-8,
        icons={
            558,
            559,
            540
        },
        modes={
            "terrain","flags","sprites"
        },
        mode=1
    }

    self.textInput=require('utils.textInput')
    self.textInput:init()

    self.spriteList={
        {id="shroom",sprite=468},
        {id="ghost",sprite=450},
        {id="temp",sprite=542},
        {id="shooter",sprite=452},

        {id="boss1",sprite=483},

        {id="icicle",sprite=473},
        {id="sign",sprite=503,func=function(s)
            self.textInput:spawn(function(output)
                s.data.text=output
            end)
        end}
    }
    self.selectedSprite=1


    self.ogSprites={
        {id="player",x=8,y=conf.gh-16,sprite=504,w=8,h=8,canRemove=false,kill=false},
        {id="spawner",x=16,y=conf.gh-16,sprite=541,w=8,h=8,canRemove=false,kill=false},
        {id="foodSpawner",x=24,y=conf.gh-16,sprite=543,w=8,h=8,canRemove=false,kill=false}
    }
    self.sprites={}
    self.drag={
        active=nil,
        ox=0,oy=0
    }

    self.bgs=require.tree("backgrounds")
    self.bgIndex={}
    for k,v in pairs(self.bgs) do
        table.insert(self.bgIndex,k)
    end

    self.map:load("levels/"..self.name..".json")
    
    if self.map.data.sprites then 
        --self.sprites=self.map.data.sprites 
        self.sprites=self.ogSprites
        local add={}
        for k,v in pairs(self.map.data.sprites) do
            local got=false
            for l,j in ipairs(self.sprites) do
                if v.id==j.id then
                    j.x=v.x
                    j.y=v.y

                    got=true
                end
            end
                        
            if not got then
                table.insert(add,v)
            end
        end

        for k,v in pairs(add) do
            table.insert(self.sprites,v)
        end
    else
        self.sprites=self.ogSprites
    end

    self.bg=self.bgs["checker"]
    if self.map.data.bg then 
        self.bg=self.bgs[self.map.data.bg] 
    else
        self.map.data.bg="checker"
    end
    self.bg:init()

    for k,v in ipairs(self.bgIndex) do
        if v==self.map.data.bg then
            self.selectedBg=k
        end
    end

    for k,v in pairs(self.sprites) do
        for _,definition in ipairs(self.spriteList) do
            if definition.id==v.id and definition.func then
                v.func=definition.func
                break
            end
        end
        if not v.dir then 
            v.dir=1 
            print("added dir")
        end
        if not v.data then
            v.data={}
            print("added data")
        end
    end
end

function exp:enter(prev,name,dontReset)
    if dontReset then

    else
        self:reset(name)
    end
end

function exp:update(dt)
    if not self.textInput.open then
        self.bg:update(dt)
        local inside,mx,my=shove.mouseToViewport()
        self.mouse.x,self.mouse.y=mx,my
        if inside then
            local col,row=math.floor(mx/8)+1,math.floor(my/8)+1
            if self.bar.mode==1 then
                if self.mode=="draw" then
                    if love.mouse.isDown(1) then
                        self.map:set(col,row,self.selectedTile)
                    elseif love.mouse.isDown(2) then
                        self.map:set(col,row,0)
                    end
                end
            elseif self.bar.mode==2 then
                if love.mouse.isDown(1) then
                    self.map:flag(col,row,self.selectedFlag)
                elseif love.mouse.isDown(2) then
                    self.map:flag(col,row,0)
                end
            elseif self.drag.active then
                local x=self.mouse.x-self.drag.ox
                local y=self.mouse.y-self.drag.oy

                self.drag.active.x=x
                self.drag.active.y=y

                if love.keyboard.isDown("g") then
                    self.drag.active.x=math.floor(x/4)*4
                    self.drag.active.y=math.floor(y/4)*4
                end
            end
        end
    end
end

function exp:draw()
    shove.beginDraw()
        shove.beginLayer("map")
            if self.mode=="draw" then
                self.bg:draw()

                lg.setColor(1,1,1,1)
                if self.bar.mode==3 then
                    lg.setColor(1,1,1,0.5)
                end
                self.map:draw()

                lg.setColor(1,1,1,0.4)
                local x,y=math.floor(self.mouse.x/8)*8,math.floor(self.mouse.y/8)*8

                if self.bar.modes[self.bar.mode]=="terrain" then
                    self.map:drawTile(self.selectedTile,x,y)
                else

                end
                lg.setColor(1,1,1,0.5)

                if self.bar.mode==3 then
                    lg.setColor(1,1,1,1)
                end

                for k,v in ipairs(self.sprites) do
                    local o=0
                    if v.dir==-1 then
                        o=8
                    end
                    sheet:draw(v.sprite,v.x+o,v.y,0,v.dir,1)
                end

                if self.bar.mode==3 and not self.drag.active then
                    lg.setColor(1,1,1,0.6)
                    self.map:drawTile(self.spriteList[self.selectedSprite].sprite,self.mouse.x,self.mouse.y)
                end

                lg.setColor(1,1,1,1)

                lg.push()
                lg.translate(0,self.bar.y)
                    lg.setColor(0,0,0,1)
                    lg.rectangle("fill",0,0,conf.gw,8)
                    lg.setColor(1,1,1,1)
                    self.map:drawTile(self.bar.icons[self.bar.mode],0,0)
                    lg.print(self.bar.modes[self.bar.mode],10,1)
                lg.pop()

                if self.bar.mode==2 then
                    self.map:drawFlags()
                    lg.print("Flag: "..tostring(self.selectedFlag),1,conf.gh-7)
                end
            end

            if self.mode=="select" then
                lg.clear(0.5,0.5,0.5)
                for i=0,#self.map.sheet.quads-1 do
                    self.map:drawTile(i,(i%(conf.gw/8))*8,math.floor(i/(conf.gw/8))*8)
                end
                lg.rectangle("line",(self.selectedTile%(conf.gw/8))*8+0.5,math.floor(self.selectedTile/(conf.gw/8))*8+0.5,7,7)
            end

            self.textInput:draw()
        shove.endLayer()
    shove.endDraw()
end

function exp:keypressed(k)
    if not self.textInput.open then
        if k=="f" then
            love.system.openURL("file://"..love.filesystem.getSaveDirectory())
        end
        if k=="c" then
            self.map:clear()
        end
        if k=="tab" then
            self.bar.mode=self.bar.mode+1
            self.bar.mode=((self.bar.mode-1)%#self.bar.modes)+1
            print(self.bar.mode)

            timer.tween(0.2,self.bar,{y=0},"out-cubic",function()
                timer.after(0.8,function()
                    timer.tween(0.2,self.bar,{y=-8},"out-cubic")
                end)
            end)
        end
        if k=="space" and self.bar.modes[self.bar.mode]=="terrain" then
            self.selectedMode=self.selectedMode+1
            self.selectedMode=((self.selectedMode-1)%#self.modes)+1
            self.mode=self.modes[self.selectedMode]
        end
        if k=="s" and love.keyboard.isDown("lctrl") then
            local savedSprites={}
            for i,sprite in ipairs(self.sprites) do
                local savedSprite={}
                for key,value in pairs(sprite) do
                    if type(value)~="function" then
                        savedSprite[key]=value
                    end
                end
                savedSprites[i]=savedSprite
            end
            self.map.data.sprites=savedSprites
            local data=json.encode(self.map.data)
            love.filesystem.write("levels/"..self.name..".json",data)
            print("saved "..self.name..".json")
        end
        if self.bar.mode==2 then
            if k=="up" then
                self.selectedFlag=self.selectedFlag+1
            end
            if k=="down" then
                self.selectedFlag=self.selectedFlag-1
            end
        elseif self.bar.mode==3 then
            if k=="up" then
                self.selectedSprite=self.selectedSprite+1
            end
            if k=="down" then
                self.selectedSprite=self.selectedSprite-1
            end
            if self.selectedSprite<1 then
                self.selectedSprite=#self.spriteList
            elseif self.selectedSprite>#self.spriteList then
                self.selectedSprite=1
            end

            if k=="q" then
                print("pressed")
                local inside,mx,my=shove.mouseToViewport()
                if inside then
                    for k,v in ipairs(self.sprites) do
                        if math.collision(v.x,v.y,v.w,v.h,mx,my,1,1) and v.func then
                            v:func()
                            print("didit")
                        end
                    end
                end
            end
        end
        if k=="escape" then
            gs.switch(states.title)
        end
        if k=="b" then
            self.selectedBg=self.selectedBg+1
            if self.selectedBg>#self.bgIndex then
                self.selectedBg=1
            end
            self.map.data.bg=self.bgIndex[self.selectedBg]
            self.bg=self.bgs[self.map.data.bg] 
            self.bg:init()
        end
        if k=="v" then
            self.selectedBg=self.selectedBg-1
            if self.selectedBg<1 then
                self.selectedBg=#self.bgIndex
            end
            self.map.data.bg=self.bgIndex[self.selectedBg]
            self.bg=self.bgs[self.map.data.bg] 
            self.bg:init()
        end
        if k=="r" and love.keyboard.isDown("lctrl") then
            local savedSprites={}
            for i,sprite in ipairs(self.sprites) do
                local savedSprite={}
                for key,value in pairs(sprite) do
                    if type(value)~="function" then
                        savedSprite[key]=value
                    end
                end
                savedSprites[i]=savedSprite
            end
            self.map.data.sprites=savedSprites
            local data=json.encode(self.map.data)
            love.filesystem.write("levels/level999-1.json",data)
            print("saved level999-1.json")
            gs.switch(states.level,1,999)
        end
    else
        self.textInput:key(k)
    end
end

function exp:mousepressed(x,y,b)
    if not self.textInput.open then
    local inside,mx,my=shove.screenToViewport(x,y)
        if inside then
            if b==1 then
                if self.mode=="select" then
                    local xx,yy=math.floor(mx/8),math.floor(my/8)
                    local col=conf.gw/8
                    local sel=yy*col+xx
                    if xx>=0 and xx<col and yy>=0 and sel<#self.map.sheet.quads then
                        self.selectedTile=sel
                        print(sel)
                    end
                end
                if self.bar.mode==3 then
                    local got=false
                    for k,v in ipairs(self.sprites) do
                        if math.collision(v.x,v.y,v.w,v.h,mx,my,1,1) then
                            self.drag.active=v
                            self.drag.ox=mx-v.x
                            self.drag.oy=my-v.y
                            got=true
                        end
                    end
                    if not got then
                        local s=self.spriteList[self.selectedSprite]
                        table.insert(self.sprites,{id=s.id,x=mx,y=my,sprite=s.sprite,w=8,h=8,canRemove=true,kill=false,dir=1,func=s.func or function() end,data={}})
                    end
                end
            elseif b==2 then
                if self.bar.mode==3 then
                    for k,v in ipairs(self.sprites) do
                        if math.collision(v.x,v.y,v.w,v.h,mx,my,1,1) and v.canRemove then
                            v.kill=true
                        end
                    end
                    for i=#self.sprites,1,-1 do
                        local b=self.sprites[i]
                        if b.kill then
                            table.remove(self.sprites,i)
                        end
                    end
                end
            elseif b==3 and self.bar.mode==3 then
                print("meow")
                for k,v in ipairs(self.sprites) do
                    if math.collision(v.x,v.y,v.w,v.h,mx,my,1,1) then
                        v.dir=v.dir*-1
                        print("meow (slowed)")
                    end
                end
            end
        end
    end
end

function exp:mousereleased(x,y,b)
    if not self.textInput.open then
        local inside,mx,my=shove.screenToViewport(x,y)
        if inside and b==1 then
            if self.bar.mode==3 and self.drag.active then
                self.drag.active=nil
            end
        end
    end
end

function exp:wheelmoved(x,y)
    if not self.textInput.open then
        if self.bar.mode==2 then
            if y>0 then
                self.selectedFlag=self.selectedFlag+1
            end
            if y<0 then
                self.selectedFlag=self.selectedFlag-1
            end
        elseif self.bar.mode==3 then
            if y>0 then
                self.selectedSprite=self.selectedSprite+1
            end
            if y<0 then
                self.selectedSprite=self.selectedSprite-1
            end
            if self.selectedSprite<1 then
                self.selectedSprite=#self.spriteList
            elseif self.selectedSprite>#self.spriteList then
                self.selectedSprite=1
            end
        end
    end
end

function exp:textinput(k)
    self.textInput:input(k)
end

return exp