extends SceneTree
func _initialize():
    start.call_deferred()

func start():
    var igra=load("res://Game.tscn").instantiate()
    root.add_child(igra)
    var setka=igra.setka
    setka.join_game("127.0.0.1")
    for i in 180:
        await physics_frame
        if setka.gotov: break
    assert(setka.gotov)
    var levaya=igra.magi[0].geroy
    var e=InputEventKey.new()
    e.physical_keycode=KEY_D
    e.pressed=true
    Input.parse_input_event(e)
    igra.komanda("pryzhok")
    for i in 21: await physics_frame
    print("GUEST ",igra.magi[1].geroy," NODES ",igra.get_node("Players").get_child_count())
    assert(igra.magi[1].geroy.x>80 and igra.magi[1].geroy.y<215)
    assert(igra.magi[0].geroy==levaya)
    e.pressed=false
    Input.parse_input_event(e)
    igra.komanda("pauza")
    for i in 23: await physics_frame
    assert(igra.rezhim==igra.Rezhim.PAUZA)
    var t=igra.vremya
    for i in 20: await physics_frame
    assert(t==igra.vremya)
    igra.komanda("pauza")
    for i in 22: await physics_frame
    assert(igra.rezhim==igra.Rezhim.IGRA)
    print("NET PAUSE OK")
    setka.zakryt()
    igra.start(0)
    igra.perehod(igra.Rezhim.MENU)
    for i in 35: await physics_frame
    setka.join_game("127.0.0.1")
    for i in 140:
        await physics_frame
        if setka.gotov: break
    assert(setka.gotov and igra.magi[1].geroy.x>80)
    print("REJOIN OK")
    for i in 460:
        await physics_frame
        if not setka.gost: break
    assert(not setka.gost and igra.magi.size()==1)
    print("FAILOVER OK")
    igra.queue_free()
    root.get_node("AudioManager").muzyka.stop()
    await create_timer(0.2).timeout
    quit()

