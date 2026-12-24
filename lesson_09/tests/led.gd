extends SceneTree
func _initialize():
    proba.call_deferred()

func proba():
    var igra=load("res://Game.tscn").instantiate()
    root.add_child(igra)
    igra.set_physics_process(false)
    igra.setka.parnyy=true
    var para=[[0,Vector2.RIGHT,false,true],[0,Vector2.RIGHT,false,false]]
    var dt=1.0/60
    for opyt in 3:
        igra.start(1)
        var a=igra.magi[0]
        var b=igra.magi[1]
        b.zdorove=0
        if opyt==2:
            igra.vragi.clear()
            for i in 30: igra.shag(dt,para)
            para[0][3]=false
            for i in 30: igra.shag(dt,para)
            assert(is_equal_approx(igra.spasenie,0.25))
            for i in 35: igra.shag(dt,para)
            assert(igra.spasenie==0)
            break
        if opyt==1:
            igra.vragi.clear()
            igra.do_padenia=0.5
            igra.led.x=a.geroy.x
        for n in 600:
            var hp=a.zdorove
            igra.shag(dt,para)
            if hp!=a.zdorove: print("hit ",(n+1)*dt," hp ",a.zdorove," progress ",igra.spasenie)
            if a.zdorove<=0: break
            if b.zdorove>0:
                print("revive ",(n+1)*dt," hp ",a.zdorove," + ",b.zdorove)
                break
        assert(b.zdorove==25)
        if opyt==1: assert(a.zdorove==60)
    print("LED OK")
    quit()
