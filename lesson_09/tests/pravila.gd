extends SceneTree
func _initialize():
    proba.call_deferred()

func proba():
    var igra=load("res://Game.tscn").instantiate()
    root.add_child(igra)
    igra.set_physics_process(false)
    var setka=igra.setka
    setka.parnyy=true
    igra.start(0)
    var dt=1.0/60
    var para=[[0,Vector2.RIGHT,false,true],[0,Vector2.RIGHT,false,true]]
    igra.vragi.clear()
    for mag in igra.magi:
        mag.geroy=igra.predmety[0].p+Vector2(0,11)
    igra.shag(dt,para)
    assert(igra.schet==1 and igra.predmety.size()==5)
    var a=igra.magi[0]
    var b=igra.magi[1]
    b.geroy=Vector2(350,300)
    a.geroy=b.opora
    igra.shag(dt,para)
    assert(b.zdorove==0 and b.geroy==b.opora)
    for i in 155: igra.shag(dt,para)
    assert(igra.spasenie>2.5)
    var bylo=igra.spasenie
    igra.uron(a)
    for i in 15: igra.shag(dt,para)
    assert(igra.spasenie>0 and igra.spasenie<bylo)
    assert(b.zdorove==0)
    igra.vypolnit(1,"pauza")
    var do_pauzy=igra.sostoyanie().duplicate(true)
    for i in 60: igra._physics_process(dt)
    assert(igra.sostoyanie()==do_pauzy)
    igra.vypolnit(0,"pauza")
    for i in 90:
        igra.shag(dt,para)
        if b.zdorove>0: break
    assert(b.zdorove==25)
    igra.uron(b)
    assert(b.zdorove==25)
    for i in 121: igra.shag(dt,para)
    igra.uron(b)
    assert(b.zdorove==5)
    print("RESCUE PAUSE HP OK")
    a.geroy=igra.portal
    b.geroy=igra.portal
    igra.schet=3
    igra.shag(dt,para)
    assert(igra.uroven==0)
    b.geroy.x-=70
    igra.schet=4
    igra.shag(dt,para)
    assert(igra.uroven==0)
    b.geroy=igra.portal
    igra.shag(dt,para)
    assert(igra.uroven==1 and igra.schet==0)
    igra.schet=4
    for mag in igra.magi: mag.geroy=igra.portal
    igra.shag(dt,para)
    assert(igra.rezhim==igra.Rezhim.POBEDA)
    print("PORTALS OK")
    igra.start(0)
    setka.ozhidanie=60
    setka._process(59)
    assert(igra.magi.size()==2)
    setka._process(1)
    assert(igra.magi.size()==1)
    for i in 2:
        setka.parnyy=true
        igra.start(0)
        igra.magi[i].zdorove=0
        setka.odin(i)
        assert(igra.rezhim==igra.Rezhim.PORAZHENIE)
    print("SOLO OK")
    quit()
