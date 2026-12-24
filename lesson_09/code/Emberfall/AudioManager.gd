extends Node

var muzyka=AudioStreamPlayer.new()
var effekty={}
var trek=-1
var gromkost=0.65

func _ready():
    add_child(muzyka)
    muzyka.volume_db=-6
    for klyuch in ["jump","shoot","hit","gem","click"]:
        var proigryvatel=AudioStreamPlayer.new()
        proigryvatel.stream=load("res://audio/"+klyuch+".wav")
        proigryvatel.max_polyphony=4
        add_child(proigryvatel)
        effekty[klyuch]=proigryvatel
    set_volume(gromkost)
    play_level(0)

func set_volume(znachenie):
    gromkost=clampf(znachenie,0,1)
    AudioServer.set_bus_volume_db(0,linear_to_db(gromkost))

func play_level(nomer):
    if trek==nomer: return
    trek=nomer
    var petlya:AudioStreamWAV=load("res://audio/cave%d.wav"%nomer)
    petlya.loop_mode=AudioStreamWAV.LOOP_FORWARD
    petlya.loop_end=roundi(petlya.get_length()*petlya.mix_rate)
    muzyka.stream=petlya
    if DisplayServer.get_name()!="headless": muzyka.play()

func play(klyuch):
    if DisplayServer.get_name()!="headless": effekty[klyuch].play()
