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

@onready var audio=get_node("/root/AudioManager")
func _ready():
    halo.gradient=Gradient.new()
    halo.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
    halo.fill=GradientTexture2D.FILL_RADIAL
    halo.fill_from=Vector2(0.5,0.5)
    halo.fill_to=Vector2(1,0.5)
    start(0)
    state="menu"

func start(n):
    level=n
    audio.play_level(n)
    sparks.clear()
    fade=0.45
    state="play"
    hero=Vector2(50,MAPS[n][0][1])
    vel=Vector2.ZERO
    hp=100
    mana=100
    ground=true
    count=0
    cam=0
    hurt=0
    cooldown=0.25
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
    if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and state!="play":
        for i in (2 if settings else 3):
            if Rect2(154,113+30*i,172,25).has_point(e.position):
                select_option(i)
                return
    if e is InputEventKey and e.pressed and not e.echo:
        if e.keycode==KEY_ESCAPE:
            if settings: settings=false
            elif state=="play":
                resume=true
                state="menu"
            elif resume: select_option(0)
            return
        if state!="play":
            if e.keycode==KEY_ENTER: select_option(1 if settings else 0)
            return
    if e is InputEventKey and e.pressed and not e.echo:
        if e.keycode==KEY_SPACE: jump_buffer=0.13
        if e.keycode==KEY_R: start(0 if state=="win" else level)

func sound(key):
    audio.play(key)

func _physics_process(dt):
    if state=="play": time+=dt
    fade=maxf(0,fade-dt)
    for spark in sparks.duplicate():
        spark[0]+=spark[1]*dt
        spark[2]-=dt
        if spark[2]<=0: sparks.erase(spark)
    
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
                burst(s.p,"ff9250")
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
            burst(it.p,"61ffe0")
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
    scenery(cold)
    draw_set_transform(Vector2(-round(cam),0))
    for a in MAPS[level]:
        var x=a[0]
        var y=a[1]
        var w=a[2]
        decorate(a,cold)
        var depth=90 if y>=185 else 11
        box(x,y,w,depth,"100e20")
        for j in range(0,w-11,12):
            box(x+j,y+3,11,5,"395379" if cold else "794048")
            box(x+j,y+9,8,3+j%7,"24334d" if cold else "442337")
        box(x,y,w,3,accent)
        box(x,y,w,1,"fff5c3")
        if depth>20:
            for j in range(0,w-16,16):
                for k in range(18,depth,10):
                    box(x+j,y+k,14,8,"1d213d" if cold else "27162a")
    var px=portal.x
    var py=portal.y
    light(px,py-20,48,"9941ffd1" if count==4 else "776f40ac")
    for j in 15:
        var angle=j*TAU/15+time
        box(px+cos(angle)*14,py-20+sin(angle)*19,4,4,"5fffd7" if count==4 else "776284")
    label(px-20,py-49,"ВХОД" if count==4 else str(count)+" / 4")
    for it in items:
        var x=it.p.x
        var y=it.p.y+sin(time*3+x)*2
        light(x,y,17,"8036ffe4" if it.gem else "88ff3858")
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
        light(tip.x,tip.y,19,"88ff7927")
        gem(tip.x,tip.y,"ff923d")
    for s in shots:
        light(s.p.x,s.p.y,20,"aaff6637")
        draw_line(s.p,s.p-s.v*0.04,Color("fb5743"),3)
        draw_circle(s.p,3,Color("fff7a4"))
    for spark in sparks: box(spark[0].x,spark[0].y,2,2,spark[3])
    draw_set_transform(Vector2.ZERO)
    box(6,5,468,22,"100e20")
    label(11,14,"HP",8)
    label(11,24,"MP",8)
    for i in 2:
        box(27,9+i*9,99,5,"372440")
        box(27,9+i*9,maxi(0,roundi((hp if i==0 else mana)*0.99)),5,"fa5365" if i==0 else "55cafc")
    label(170,20,"02   Кристальные пещеры" if cold else "01   Заброшенная шахта")
    gem(425,15,"65ffe8")
    label(438,20,"%d / 4"%count)
    if fade>0: draw_rect(Rect2(0,0,480,270),Color(0,0,0,fade*2))
    if state!="play": panel()

var halo=GradientTexture2D.new()
var sparks=[]
var resume=false
var settings=false
var fade=0.0

func light(x,y,r,c):
    draw_texture_rect(halo,Rect2(x-r,y-r,r*2,r*2),false,Color(c))

func burst(p,c):
    for i in 12:
        sparks.append([p,Vector2.from_angle(i*TAU/12)*(26+i*4),0.38,c])

func scenery(cold):
    box(0,0,480,270,"0a0c20")
    var shift=int(cam*0.2)
    for i in range(-1,13):
        var x=i*84-shift
        if x < -100 or x>500: continue
        light(x+40,136,135,"704397" if cold else "a34251")
        for j in 9:
            var h=26+int(35*abs(sin(i*42+j*7)))
            box(x+10*j,0,11,h,"17132d")
            box(x+10*j,h,5,j*2,"17132d")
        for j in 14:
            box(x,45+j*16,15,15,"241d42" if cold else "40203c")
            box(x+2,46+j*16,2,14,"644373" if cold else "743248")
        for j in 5:
            box(x+14+j*6,45,6,56-j*10,"251932")
            box(x+78-j*6,45,6,56-j*10,"251932")
        for j in 7:
            box(x+20+j*8,180+int(19*sin(j+i)),9,100,"17162f" if cold else "31172d")
    for i in 22:
        var x=i*57-int(cam*0.48)
        if x < -80 or x>500: continue
        var h=20+(i*61)%75
        box(x,0,58,h*0.5,"100e23")
        for j in 5:
            box(x+j*12,h*0.5,12,(i*7+j*3)%14,"100e23")
        if cold:
            for j in 3:
                var b=x+j*12
                var y=228-((i*37+j*17)%65)
                draw_colored_polygon(PackedVector2Array([Vector2(b,260),Vector2(b+6,y),Vector2(b+14,y-13),Vector2(b+21,y+7),Vector2(b+18,260)]),Color("27436a"))
                draw_line(Vector2(b+14,y-12),Vector2(b+15,240),Color("4785a9"),3)
            light(x+12,196,54,"3928cbfc")
        else:
            box(x,102,5,160,"281027")
            box(x-6,99,66,6,"281027")
            draw_line(Vector2(x,137),Vector2(x+31,103),Color("281027"),4)
            if i%2==0:
                box(x+36,104,1,25,"200f24")
                light(x+36,132,42,"95ff6039")
                box(x+33,127,7,10,"472034")
                box(x+34,128,5,7,"ffb961")
    for i in 64:
        var x=fposmod(i*113-cam*0.72+sin(time+i)*4,480)
        var y=fposmod(i*47-time*(3+i%6),270)
        box(x,y,1+i%2,1+i%2,"86bbff" if cold else "ff9863")

func decorate(a,cold):
    var x=a[0]+22
    var y=a[1]
    if cold:
        for i in 4:
            var h=10+i*7%16
            var b=x+i*5
            box(b,y-h,4,h,"3d90ce")
            box(b,y-h,2,h-2,"71e5fc")
            gem(b+2,y-h,"acffff")
        light(x+8,y-10,32,"6842edff")
    else:
        for i in range(5,a[2]-5,20):
            box(a[0]+i,y-3,6,3,"a66642")
        box(x,y-26,3,26,"633542")
        box(x-3,y-20,9,3,"e68a48")
        light(x+2,y-25,48+sin(time*5+x)*4,"b8ff6627")
        box(x-2,y-28,7,8,"ff7929")
        box(x,y-26,3,6,"fff7a4")
        box(x+1,y-31+sin(time*9)*2,3,5,"ffad31")

func panel():
    box(0,0,480,270,"88070719")
    box(110,25,260,222,"151125")
    box(112,27,256,218,"382342")
    box(113,28,254,216,"181329")
    for i in [117,363]:
        gem(i,33,"ffb04d")
        gem(i,239,"ffb04d")
    light(240,58,98,"55e94a29")
    var title="EMBERFALL"
    if settings: title="НАСТРОЙКИ"
    elif state=="win": title="ПОБЕДА"
    elif state=="dead": title="ПОРАЖЕНИЕ"
    elif resume: title="ПАУЗА"
    draw_string(ThemeDB.fallback_font,Vector2(110,77),title,HORIZONTAL_ALIGNMENT_CENTER,260,30,Color("ffcc79"))
    var hint="Собери 4 кристалла и найди портал"
    if state=="win": hint="Обе пещеры пройдены!"
    if settings: hint="Общая громкость музыки и эффектов"
    draw_string(ThemeDB.fallback_font,Vector2(110,99),hint,HORIZONTAL_ALIGNMENT_CENTER,260,10,Color("d8bce7"))
    var first="Продолжить" if resume else "Начать игру"
    if state=="dead": first="Повторить уровень"
    if state=="win": first="Сыграть снова"
    var titles=[first,"Настройки","Выход"]
    if settings: titles=["−     %d %%     +"%roundi(audio.volume*100),"Назад"]
    for i in titles.size():
        var y=113+30*i
        var hover=Rect2(154,y,172,25).has_point(get_local_mouse_position())
        box(154,y,172,25,"ffa74f" if hover else "49335f")
        box(155,y+1,170,23,"863d42" if hover else "2c2241")
        draw_string(ThemeDB.fallback_font,Vector2(154,y+17),titles[i],HORIZONTAL_ALIGNMENT_CENTER,172,12,Color("fff1cc"))
    label(143,219,"A / D   Ходьба     Space   Прыжок     ЛКМ   Огонь",8)
    label(174,234,"Esc   Меню      R   Повтор",8,"c39bda")

func select_option(i):
    if settings:
        if i==0: audio.set_volume(audio.volume+(-0.1 if get_local_mouse_position().x<240 else 0.1))
        else: settings=false
    elif i==0:
        if resume: state="play"
        else: start(level if state=="dead" else 0)
        resume=false
    elif i==1: settings=true
    elif i==2:
        audio.music.stop()
        for player in audio.effects.values(): player.stop()
        await get_tree().create_timer(0.12).timeout
        get_tree().quit()
        return
    audio.play("click")

