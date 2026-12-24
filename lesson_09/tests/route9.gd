extends SceneTree

func _initialize():
    test.call_deferred()

func test():
    var igra=load("res://Game.tscn").instantiate()
    root.add_child(igra)
    igra.set_physics_process(false)
    for n in [1,2]:
        igra.setka.parnyy=n==2
        igra.start(0)
        var trassy=[]
        var put=[[115,240,475,590,760,942,1064,1335,1450],[98,212,332,507,625,783,879,1040,1160,1254,1510]]
        for j in n: trassy.append(put.duplicate(true))
        for t in 1850:
            var vvod=[]
            for j in n:
                var mag=igra.magi[j]
                var ryad=trassy[j][igra.uroven]
                if ryad and mag.geroy.x>=ryad[0] and mag.na_zemle:
                    ryad.pop_front()
                    igra.vypolnit(j,"pryzhok")
                vvod.append([1 if mag.geroy.x<1705 else 0,Vector2.RIGHT,true,false])
            igra.shag(1.0/60,vvod)
            if igra.rezhim!=igra.Rezhim.IGRA: break
        print("PLAYERS ",n," ",igra.uroven," ",igra.schet," ",igra.rezhim," ",igra.magi[0].geroy)
        assert(igra.rezhim==igra.Rezhim.POBEDA)
    quit()
