local d={
    specialItems={
        items={"speedPotion","healPotion","healthPotion"},
        spawnRate=2
    },
    foods={
        "coconut","meat","turnip","popsicle"
    },
    zoneSongs={
        assets.music.zones.castle,
        assets.music.zones.winter,
        assets.music.zones.castle,
        assets.music.zones.castle,
        assets.music.zones.castle
    }
}
d.zoneSongs[999]=assets.music.zones.castle

return d