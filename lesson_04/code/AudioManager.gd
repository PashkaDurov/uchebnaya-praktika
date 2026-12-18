extends Node

var music=AudioStreamPlayer.new()
var effects={}
var track=-1
var volume=0.65

func _ready():
    add_child(music)
    music.volume_db=-6
    for key in ["jump","shoot","hit","gem","click"]:
        var player=AudioStreamPlayer.new()
        player.stream=load("res://audio/"+key+".wav")
        player.max_polyphony=4
        add_child(player)
        effects[key]=player
    set_volume(volume)
    play_level(0)

func set_volume(value):
    volume=clampf(value,0,1)
    AudioServer.set_bus_volume_db(0,linear_to_db(volume))

func play_level(index):
    if track==index: return
    track=index
    var loop:AudioStreamWAV=load("res://audio/cave%d.wav"%index)
    loop.loop_mode=AudioStreamWAV.LOOP_FORWARD
    loop.loop_end=roundi(loop.get_length()*loop.mix_rate)
    music.stream=loop
    music.play()

func play(key):
    effects[key].play()
