extends Node2D

# x, высота поверхности, ширина
const MAPS = [
 [[0,220,330],[176,174,90],[308,136,98],[393,211,195],[525,159,80],[654,185,170],[816,135,90],[890,211,230],[1010,161,80],[1135,124,112],[1210,213,218],[1410,164,92],[1530,199,260]],
 [[0,224,204],[142,171,94],[276,132,90],[305,221,180],[443,172,78],[550,137,123],[691,187,154],[812,138,88],[895,224,149],[1000,177,73],[1108,135,72],[1204,186,164],[1325,137,100],[1465,164,88],[1540,217,250]]
]
const GEMS = [[1,5,8,11],[2,5,9,13]]
var level=0
var state="play"
var hero=Vector2.ZERO
var vel=Vector2.ZERO
var ground=false
var hp=100
var mana=100.0
var count=0
var time=0.0
var cam=0.0
var cooldown=0.0
var hurt=0.0
var enemies=[]
var items=[]
var shots=[]
var aim=Vector2.RIGHT
var portal=Vector2.ZERO
var jump_buffer=0.0
var grace=0.0

func _ready():
    start(0)

func start(n):
    level=n
    state="play"
    hero=Vector2(50,MAPS[n][0][1])
    vel=Vector2.ZERO
    hp=100
    mana=100
    ground=true
    count=0
    cam=0
    hurt=0
    cooldown=0
    grace=0
    jump_buffer=0
    enemies.clear()
    items.clear()
    shots.clear()
    portal=Vector2(1720,MAPS[n][-1][1])
    for i in GEMS[n]:
        items.append({"p":center(i)-Vector2(0,16),"gem":true})
    for i in [3,10]:
        items.append({"p":center(i)-Vector2(0,14),"gem":false})
    for i in [0,3,6,8,11,MAPS[n].size()-1]:
        var base=center(i)-Vector2(0,6)
        enemies.append({"base":base,"p":base,"bat":false,"life":2,"range":MAPS[n][i][2]*0.26})
    for i in [2,5,9,12]:
        var base=center(i)-Vector2(0,40)
        enemies.append({"base":base,"p":base,"bat":true,"life":2,"range":46})

func center(i):
    var a=MAPS[level][i]
    return Vector2(a[0]+a[2]*0.5,a[1])

func _input(e):
    if e is InputEventKey and e.pressed and not e.echo:
        if e.keycode==KEY_SPACE: jump_buffer=0.13
        if e.keycode==KEY_R: start(0 if state=="win" else level)

func sound(_name):
    pass

func _physics_process(dt):
    time+=dt
    queue_redraw()
    if state!="play": return
    hurt-=dt
    cooldown-=dt
    mana=minf(100,mana+19*dt)
    var axis=int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
    vel.x=move_toward(vel.x,axis*146,1250*dt)
    grace=0.09 if ground else grace-dt
    if jump_buffer>0 and grace>0:
        vel.y=-293
        grace=0
        jump_buffer=0
        sound("jump")
    jump_buffer-=dt
    var prev=hero.y
    vel.y+=617*dt
    hero+=vel*dt
    hero.x=clampf(hero.x,7,1783)
    ground=false
    for a in MAPS[level]:
        if prev<=a[1] and hero.y>=a[1] and hero.x>=a[0]-4 and hero.x<=a[0]+a[2]+4:
            hero.y=a[1]
            vel.y=0
            ground=true
    if hero.y>285:
        hp=0
    cam=lerpf(cam,clampf(hero.x-195,0,1310),dt*8)
    var mid=hero-Vector2(0,11)
    aim=(get_local_mouse_position()+Vector2(cam,0)-mid).normalized()
    if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and cooldown<=0 and mana>=10:
        shots.append({"p":mid,"v":aim*330,"ttl":1.3})
        mana-=10
        cooldown=0.19
        sound("shoot")
    for s in shots.duplicate():
        s.p+=s.v*dt
        s.ttl-=dt
        if s.ttl<=0:
            shots.erase(s)
            continue
        for mob in enemies:
            if mob.p.distance_to(s.p)<13:
                mob.life-=1
                shots.erase(s)
                sound("hit")
                if mob.life==0: enemies.erase(mob)
                break
    for mob in enemies:
        mob.p.x=mob.base.x+sin(time*1.6+mob.base.x)*mob.range
        if mob.bat: mob.p.y=mob.base.y+sin(time*3)*17
        if mob.p.distance_to(mid)<17 and hurt<=0:
            hp-=20
            hurt=1.1
            sound("hit")
    for it in items.duplicate():
        if mid.distance_to(it.p)<18:
            if it.gem: count+=1
            elif hp<100: hp=mini(100,hp+30)
            else: continue
            items.erase(it)
            sound("gem")
    if hp<=0: state="dead"
    elif count==4 and hero.distance_to(portal)<24:
        sound("gem")
        if level==0: start(1)
        else: state="win"

func box(x,y,w,h,c):
    draw_rect(Rect2(round(x),round(y),w,h),Color(c))

func label(x,y,t,size=9,c="ffe7b0"):
    draw_string(ThemeDB.fallback_font,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(c))

func gem(x,y,c):
    for j in 6:
        var w=mini(j+1,6-j)
        box(x-w,y+j-3,w*2,2,c)
    box(x-1,y-2,1,3,"ffffff")

func _draw():
    var cold=level==1
    var accent="67f6f7" if cold else "ffac52"
    box(0,0,480,270,"0b1429" if cold else "1b1229")
    for i in 55:
        var x=i*27-int(cam*0.28)
        var h=20+(i*79)%110
        box(x,0,25,h,"182949" if cold else "32203c")
        box(x,270-h,25,h,"17223f" if cold else "2c1935")
    draw_set_transform(Vector2(-round(cam),0))
    for a in MAPS[level]:
        var x=a[0]
        var y=a[1]
        var w=a[2]
        var depth=90 if y>=185 else 11
        box(x,y,w,depth,"100e20")
        for j in range(0,w-11,12):
            box(x+j,y+3,11,5,"395379" if cold else "794048")
            box(x+j,y+9,8,3+j%7,"24334d" if cold else "442337")
        box(x,y,w,3,accent)
        box(x,y,w,1,"fff5c3")
    var px=portal.x
    var py=portal.y
    for j in 15:
        var angle=j*TAU/15+time
        box(px+cos(angle)*14,py-20+sin(angle)*19,4,4,"5fffd7" if count==4 else "776284")
    label(px-20,py-49,"ВХОД" if count==4 else str(count)+" / 4")
    for it in items:
        var x=it.p.x
        var y=it.p.y+sin(time*3+x)*2
        if it.gem: gem(x,y,"65ffe8")
        else:
            box(x-4,y-3,8,8,"ff4665")
            box(x-2,y-6,4,3,"ffda91")
            box(x-2,y,5,1,"ffffff")
            box(x,y-2,1,5,"ffffff")
    for m in enemies:
        var x=m.p.x
        var y=m.p.y
        if m.bat:
            for d in [-1,1]:
                box(x+d*8-4,y-3+sin(time*14)*4,8,5,"ad6ec9")
                box(x+d*12-1,y-6+sin(time*14)*4,3,5,"e295eb")
        box(x-6,y-5,12,10,"9f4b99" if m.bat else "4cb586")
        box(x-8,y,16,6,"673873" if m.bat else "287267")
        for d in [-1,1]: box(x+d*3-1,y-2,2,3,"ffe67a")
    var x=hero.x
    var y=hero.y
    if hurt<=0 or int(time*12)%2==0:
        for i in 2: box(x-5+i*7,y-4,4,4 if vel.x==0 or int(time*12)%2==i else 2,"d98464")
        box(x-7,y-12,14,9,"6235ae")
        box(x-5,y-20,11,12,"9962ed")
        box(x-7,y-16,15,7,"a376fa")
        box(x-4,y-15,10,6,"231636")
        box(x-1,y-14,2,3,"fff8a0")
        box(x+3,y-14,2,3,"fff8a0")
        box(x-7,y-9,15,2,"ffad40")
        box(x-11,y-20,11,3,"c895ff")
        var tip=hero-Vector2(0,11)+aim*16
        draw_line(hero-Vector2(0,7),tip,Color("d29062"),2)
        gem(tip.x,tip.y,"ff923d")
    for s in shots:
        draw_line(s.p,s.p-s.v*0.04,Color("fb5743"),3)
        draw_circle(s.p,3,Color("fff7a4"))
    draw_set_transform(Vector2.ZERO)
    box(6,5,468,22,"100e20")
    label(13,20,"HP %d   MP %d"%[hp,mana])
    label(170,20,"02   Кристальные пещеры" if cold else "01   Заброшенная шахта")
    gem(425,15,"65ffe8")
    label(438,20,"%d / 4"%count)
    if state!="play":
        box(80,90,320,85,"140f27")
        label(125,130,"Победа!" if state=="win" else "Вы погибли",19)
        label(125,155,"R   Начать заново")
