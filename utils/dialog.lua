local dlg={}

function dlg:init()
    self.queue={}
    self.open=false
    self.time=0
    self.speed=0.05
    self.timer=timer:new()

    self.w,self.h=conf.gw-2,math.floor(conf.gh/3)-2
    self.x,self.y=1,conf.gh-self.h-1
    self.arrow={x=conf.gw-9,y=self.y+self.h-5,opacity=0}

    self.dy=0
    self.frozen=false

    self.fade=0
end

function dlg:update(dt)
    self.timer:update(dt)
    if self.open and not self.frozen then
        local i=self.queue[1]
        self.time=self.time+dt
        if self.time>(i.data.speed or self.speed) and i.pos<string.len(i.txt) then
            self.time=0
            i.pos=i.pos+1

            if i.pos>=string.len(i.txt) then
                if self.arrow.tween then self.timer:cancel(self.arrow.tween) end
                self.arrow.tween=self.timer:tween(0.2,self.arrow,{opacity=1},"out-cubic")
            end
        end
    end
end

function dlg:draw()
    local o=math.floor(self.fade*4+0.5)/4
    lg.setColor(0,0,0,o)
        lg.rectangle("fill",0,0,conf.gw,conf.gh)
    lg.setColor(1,1,1,1)

    lg.push()
    lg.translate(0,self.dy)
        if self.open then
            local x,y=1,conf.gh-self.h-1

            lg.setColor(0,0,0,1)
            lg.rectangle("fill",x,y,self.w,self.h)
            lg.setColor(1,1,1,1)
            lg.rectangle("line",x+0.5,y+0.5,self.w-1,self.h-1)

            if not self.frozen then
                lg.setColor(1,1,1,1)
                local i=self.queue[1]
                lg.printf(string.sub(i.txt,1,i.pos),x+2,y+2,self.w-4,"left")
            end

            lg.setColor(1,1,1,self.arrow.opacity)
            sheet:draw(565,self.arrow.x,self.arrow.y)
        end
    lg.pop()
end

function dlg:say(txt,data)
    table.insert(self.queue,{txt=txt,data=data or {},pos=1})

    if not self.open then
        self.open=true
        self.frozen=true

        self.dy=self.h+1
        if self.moveTween then self.timer:cancel(self.moveTween) end
        self.moveTween=self.timer:tween(0.3,self,{dy=0},"out-back",function()
            self.frozen=false
        end)

        if self.fadeTween then self.timer:cancel(self.fadeTween) end
        self.fadeTween=self.timer:tween(0.3,self,{fade=0.5},"out-cubic",function()

        end)
    end
end

function dlg:advance()
    if #self.queue>0 then
        local i=self.queue[1]
        if i.pos<string.len(i.txt) then
            i.pos=string.len(i.txt)

            if self.arrow.tween then self.timer:cancel(self.arrow.tween) end
            self.arrow.tween=self.timer:tween(0.2,self.arrow,{opacity=1},"out-cubic")
        else
            if i.data.finish then i.data.finish() end
            table.remove(self.queue,1)
            if self.arrow.tween then self.timer:cancel(self.arrow.tween) end
            self.arrow.tween=self.timer:tween(0.2,self.arrow,{opacity=0},"out-cubic")
            if #self.queue<1 then
                self.frozen=true

                if self.moveTween then self.timer:cancel(self.moveTween) end
                self.moveTween=self.timer:tween(0.3,self,{dy=self.h+1},"out-cubic",function()
                    self.open=false
                    self.frozen=false
                end)
                if self.fadeTween then self.timer:cancel(self.fadeTween) end
                self.fadeTween=self.timer:tween(0.3,self,{fade=0},"out-cubic",function()

                end)
            end
        end
    end
end

function dlg:demo()
    self:say("Hi lol this is smol dialog system i made")
    self:say("Its pretty simple atm but ill expand it if need be :3")
    self:say("I can adjust the speed to whatever i want")
    self:say("Such as a really fast speed",{speed=0.001})
    self:say("Or a very s l o w speed",{speed=0.2})
    self:say("Other than that its just manually editing the code qwq")
end

return dlg