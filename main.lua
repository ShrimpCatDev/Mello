--[[
    For Those Reading My Code:
    I was sick while working on this so WHO KNOWS what unholy spaghetti code i wrote
    Look at your own risk, ill try to clean things up later fs fs fs
]]

require("lib.love-extensions.love_extensions.LoveGraphics")
lg=love.graphics
if not unpack then unpack=table.unpack end --for lua 5.2 users lol

function saveData()
    local d=tostring(json.encode(save))
    love.filesystem.write("save.json",d)
end

function loadData()
    save.options=save.options or {}
    save.options.volume=save.options.volume or 100
    love.audio.setVolume(save.options.volume/100)

    save.options.crt=save.options.crt or false
    if save.options.crt then
        shove.addGlobalEffect(shaders.crt)
    else
        shove.removeGlobalEffect(shaders.crt)
    end

    if conf.build~="web" then
        save.options.fullscreen=save.options.fullscreen or false
        love.window.setFullscreen(save.options.fullscreen)
    end

    save.data=save.data or {}
end

function love.load()
    version="v0.5b"

    require('lib.require')
    json=require('lib.json')

    conf=require('config')
    require('lib.func')

    anim=require('lib.anim')
    color=require("lib.hex2color")
    lg.setLineStyle("rough")

    shove=require('lib.shove')
    shove.setResolution(conf.gw,conf.gh,{fitMethod=conf.fit,renderMode=conf.rendermode})
    shove.setWindowMode(conf.ww,conf.wh,{resizable=true})
    shove.setScalingFilter(conf.filter)

    assets=require('lib.cargo').init('assets')

    data=require("data")

    sheet=require('lib.sheet')
    tileset=sheet:init(assets.maps.tileset,8,8)

    local baton=require("lib/baton")
    input=baton.new(conf.input)

    shaders={
        white=lg.newShader("shaders/white.glsl"),
        crt=lg.newShader("shaders/crt-shader.frag")
    }

    shaders.crt:send("scanlineIntensity",0.2)
    shaders.crt:send("scanlineCount",conf.gh)
    shaders.crt:send("brightness",0.95)
    shaders.crt:send("contrast",1.0)
    shaders.crt:send("saturation",1.0)
    shaders.crt:send("bloomIntensity",0.5)
    shaders.crt:send("bloomThreshold",0.1)
    shaders.crt:send("rgbShift",0.2)
    shaders.crt:send("vignetteStrength",0.1)
    shaders.crt:send("curvature",0.05)
    shaders.crt:send("flickerStrength",0.001)

    fonts={
        monogram=assets.fonts.monogram.monogram(16),
        pixel=lg.newImageFont("assets/fonts/pixel/round_6x6.png",[==[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+-=()[]{}<>/*:#%!?.,'"@&$ ]==],1)
    }
    lg.setFont(fonts.pixel)

    --[[talkies=require('lib.talkies')
    talkies.textSpeed="medium"
    talkies.font=fonts.pixel
    talkies.padding=2
    talkies.thickness=1
    talkies.messageColor={1,1,1,1}
    talkies.messageBackgroundColor={0,0,0,1}
    talkies.messageBorderColor={1,1,1,1}]]
    
    states=require.tree('states')

    timer=require('lib.hump.timer')

    dialog=require("utils.dialog")
    dialog:init()

    local s=love.filesystem.read("save.json")
    if s then s=json.decode(s) end
    save=s or {}
    loadData()

    gs=require('lib.hump.gamestate')
    gs.registerEvents()
    gs.switch(states.title)
end

function love.update(dt)
    timer.update(dt)
    input:update()
    shaders.crt:send("time",love.timer.getTime())
end

function love.keypressed(k)
    if k=="f5" then
        assets.maps.tileset=lg.newImage("assets/maps/tileset.png")
        tileset=sheet:init(assets.maps.tileset,8,8)
    end
end