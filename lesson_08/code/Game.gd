extends Node2D

# x, высота поверхности, ширина
const KARTY = [
 [[0,220,330],[176,174,90],[308,136,98],[393,211,195],[525,159,80],[654,185,170],[816,135,90],[890,211,230],[1010,161,80],[1135,124,112],[1210,213,218],[1410,164,92],[1530,199,260]],
 [[0,224,204],[142,171,94],[276,132,90],[305,221,180],[443,172,78],[550,137,123],[691,187,154],[812,138,88],[895,224,149],[1000,177,73],[1108,135,72],[1204,186,164],[1325,137,100],[1465,164,88],[1540,217,250]]
]
const KAMNI = [[1,5,8,11],[2,5,9,13]]
var uroven=0
enum Rezhim { MENU, IGRA, PAUZA, PORAZHENIE, POBEDA }
var rezhim=Rezhim.MENU
signal pokazat_dannye(zdorove, energiya, kamni, karta)
var panel_dannyh: Node2D
var vypuski=0
var pryzhki=0
var popitki=0
var sobrano=0

func perehod(novyi):
    rezhim=novyi
    panel_dannyh.visible=rezhim==Rezhim.IGRA
    nastroyki=false
    queue_redraw()
    if rezhim in [Rezhim.PORAZHENIE,Rezhim.POBEDA]:
        print("Итог: ", Rezhim.keys()[rezhim], " секунд ", snappedf(vremya,0.01), " попытка ",popitki," прыжки ",pryzhki," выстрелы ",vypuski," кристаллы ",sobrano)

func vystrel(nachalo, kurs):
    for snaryad in snaryady:
        if snaryad.ttl<=0:
            snaryad.p=nachalo
            snaryad.v=kurs*330
            snaryad.ttl=1.3
            vypuski+=1
            return true
    return false

var geroy=Vector2.ZERO
var skorost=Vector2.ZERO
var na_zemle=false
var zdorove=100
var mana=100.0
var schet=0
var vremya=0.0
var kamera=0.0
var perezaryadka=0.0
var neuyazvimost=0.0
var vragi=[]
var predmety=[]
var snaryady=[]
var pricel=Vector2.RIGHT
var portal=Vector2.ZERO
var zapas_pryzhka=0.0
var dopusk=0.0

@onready var zvuk=get_node("/root/AudioManager")
func _ready():
    svechenie.gradient=Gradient.new()
    svechenie.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
    svechenie.fill=GradientTexture2D.FILL_RADIAL
    svechenie.fill_from=Vector2(0.5,0.5)
    svechenie.fill_to=Vector2(1,0.5)
    for nomer in 8:
        snaryady.append({"p":Vector2.ZERO,"v":Vector2.ZERO,"ttl":0.0})
    panel_dannyh=preload("res://Panel.gd").new()
    add_child(panel_dannyh)
    smena_zaryada.connect(panel_dannyh.obnovit_zaryad)
    pokazat_dannye.connect(panel_dannyh.obnovit)
    start(0)
    popitki=0
    perehod(Rezhim.MENU)

signal smena_zaryada(kolichestvo)
var zaryad=0:
    set(novyi):
        zaryad=novyi
        smena_zaryada.emit(novyi)
var sfera=Vector2.ZERO
var tsel={}
var vzryv=0.0
const RADIUS=72
const SHIRINA_LDA=48
var led=Vector2.ZERO
var do_padenia=0.0

func uron():
    if neuyazvimost>0: return
    zdorove-=20
    neuyazvimost=1.1
    sound("hit")

func ubit(vrag):
    vragi.erase(vrag)
    zaryad=mini(3,zaryad+1)
    burst(vrag.p,"ffa952")

func blizhayshiy(tochka):
    var luchshiy={}
    var minimum=INF
    for vrag in vragi:
        var dalnost=tochka.distance_squared_to(vrag.p)
        if dalnost<minimum:
            minimum=dalnost
            luchshiy=vrag
    return luchshiy

func zapusk():
    if zaryad<3 or vragi.is_empty() or tsel or vzryv>0: return
    sfera=geroy-Vector2(0,11)
    tsel=blizhayshiy(sfera)
    zaryad=0
    sound("shoot")

func magiya(dt):
    vzryv=maxf(0,vzryv-dt)
    if not tsel: return
    if not vragi.has(tsel): tsel=blizhayshiy(sfera)
    if tsel:
        sfera=sfera.move_toward(tsel.p,395*dt)
        if sfera.distance_to(tsel.p)>6: return
    tsel={}
    vzryv=0.32
    burst(sfera,"edd5ff")
    sound("hit")
    for vrag in vragi.duplicate():
        if sfera.distance_to(vrag.p)<=RADIUS: ubit(vrag)

func pogonya(vrag, seredina, dt):
    if not vrag.get("vidit",false):
        var faza=vremya*1.6+vrag.osnova.x
        vrag.p.x=vrag.osnova.x+sin(faza)*vrag.range
        if vrag.bat: vrag.p.y=vrag.osnova.y+sin(vremya*3)*17
        var do_geroya=seredina-vrag.p
        var vzglyad=Vector2(signf(cos(faza)),0)
        if do_geroya.length()>125 or vzglyad.dot(do_geroya.normalized())<0.35: return
        vrag.vidit=true
        vrag.faza=1.0
    if vrag.bat:
        vrag.p=vrag.p.move_toward(seredina,82*dt)
        return
    if vrag.faza>=1:
        vrag.nachalo=vrag.p
        vrag.konets=vrag.p
        var minimum=INF
        for polka in KARTY[uroven]:
            var mesto=Vector2(clampf(geroy.x,polka[0]+7,polka[0]+polka[2]-7),polka[1]-6)
            mesto.x=clampf(mesto.x,vrag.p.x-124,vrag.p.x+124)
            if mesto.x<polka[0]+7 or mesto.x>polka[0]+polka[2]-7: continue
            var dalnost=mesto.distance_to(seredina)
            if dalnost<minimum:
                minimum=dalnost
                vrag.konets=mesto
        vrag.faza=0.0
    vrag.faza+=dt/0.85
    var dolya=minf(1,vrag.faza*1.25)
    vrag.p=vrag.nachalo.lerp(vrag.konets,dolya)-Vector2(0,168*dolya*(1-dolya))

func sosulka(dt):
    do_padenia-=dt
    if do_padenia>0:
        if do_padenia>0.85: led.x=geroy.x
        return
    led.y+=345*dt
    if Rect2(led-Vector2(24,36),Vector2(SHIRINA_LDA,36)).intersects(Rect2(geroy-Vector2(6,20),Vector2(12,20))):
        uron()
        burst(led,"86ecff")
        led.y=306
    if led.y>305:
        led.y=0
        do_padenia=1.55

func effekty_boya():
    if tsel:
        light(sfera.x,sfera.y,30,"c5823dff")
        draw_circle(sfera,8,Color("be73ff"))
        draw_circle(sfera,5,Color("fff6ff"))
    if vzryv>0:
        var dolya=vzryv/0.32
        light(sfera.x,sfera.y,RADIUS,Color(0.7,0.3,1,dolya))
        draw_arc(sfera,RADIUS*(1-dolya),0,TAU,32,Color(1,0.8,1,dolya),3)
    if uroven!=1 or do_padenia>0.85: return
    if do_padenia>0:
        draw_rect(Rect2(led.x-24,28,SHIRINA_LDA,242),Color(1,0.3,0.3,0.14))
        box(led.x-24,29,48,2,"ff765a")
        box(led.x-6,34,13,17,"401727")
        label(led.x-3,48,"!",15,"ffd575")
    else:
        for i in [-16,0,16]:
            var pik=led+Vector2(i,0)
            draw_colored_polygon(PackedVector2Array([pik,pik+Vector2(-8,-36),pik+Vector2(8,-36)]),Color("70ceff"))
            draw_line(pik+Vector2(-3,-32),pik+Vector2(0,-7),Color.WHITE,2)

func start(n, prodolzhenie=false):
    led=Vector2.ZERO
    do_padenia=1.9
    tsel={}
    vzryv=0
    if not prodolzhenie: zaryad=0
    if not prodolzhenie:
        vremya=0
        pryzhki=0
        vypuski=0
        sobrano=0
        popitki+=1
    pricel=Vector2.RIGHT
    uroven=n
    zvuk.play_level(n)
    iskry.clear()
    zatemnenie=0.45
    perehod(Rezhim.IGRA)
    geroy=Vector2(50,KARTY[n][0][1])
    skorost=Vector2.ZERO
    zdorove=100
    mana=100
    na_zemle=true
    schet=0
    kamera=0
    neuyazvimost=0
    perezaryadka=0.25
    dopusk=0
    zapas_pryzhka=0
    vragi.clear()
    predmety.clear()
    for snaryad in snaryady: snaryad.ttl=0
    pokazat_dannye.emit(zdorove,mana,schet,uroven)
    portal=Vector2(1720,KARTY[n][-1][1])
    for i in KAMNI[n]:
        predmety.append({"p":center(i)-Vector2(0,16),"gem":true})
    for i in [3,10]:
        predmety.append({"p":center(i)-Vector2(0,14),"gem":false})
    for i in [0,3,6,8,11,KARTY[n].size()-1]:
        var osnova=center(i)-Vector2(0,6)
        vragi.append({"osnova":osnova,"p":osnova,"bat":false,"life":2,"range":KARTY[n][i][2]*0.26})
    for i in [2,5,9,12]:
        var osnova=center(i)-Vector2(0,40)
        vragi.append({"osnova":osnova,"p":osnova,"bat":true,"life":2,"range":46})

func center(i):
    var a=KARTY[uroven][i]
    return Vector2(a[0]+a[2]*0.5,a[1])

func _input(e):
    if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and rezhim!=Rezhim.IGRA:
        for i in (2 if nastroyki else 3):
            if Rect2(154,113+30*i,172,25).has_point(e.position):
                select_option(i)
                return
    if e is InputEventKey and e.pressed and not e.echo:
        if e.keycode==KEY_ESCAPE:
            if nastroyki: nastroyki=false
            elif rezhim==Rezhim.IGRA:
                perehod(Rezhim.PAUZA)
            elif rezhim==Rezhim.PAUZA: select_option(0)
            return
        if e.keycode==KEY_R and not nastroyki and rezhim!=Rezhim.MENU:
            start(0 if rezhim==Rezhim.POBEDA else uroven)
            return
        if rezhim!=Rezhim.IGRA:
            if e.keycode==KEY_ENTER: select_option(1 if nastroyki else 0)
            return
    if e is InputEventKey and e.pressed and not e.echo:
        if e.physical_keycode==KEY_Q or e.keycode==KEY_Q: zapusk()
        if e.keycode==KEY_SPACE: zapas_pryzhka=0.13


func sound(klyuch):
    zvuk.play(klyuch)

func _physics_process(dt):
    if rezhim!=Rezhim.IGRA:
        queue_redraw()
        return
    vremya+=dt
    zatemnenie=maxf(0,zatemnenie-dt)
    for iskra in iskry.duplicate():
        iskra[0]+=iskra[1]*dt
        iskra[2]-=dt
        if iskra[2]<=0: iskry.erase(iskra)
    
    queue_redraw()
    var prezhnee_zdorove=zdorove
    var prezhnyaya_mana=roundi(mana)
    var bylo=schet
    neuyazvimost-=dt
    perezaryadka-=dt
    mana=minf(100,mana+22*dt)
    var os=int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
    skorost.x=move_toward(skorost.x,os*146,1250*dt)
    dopusk=0.09 if na_zemle else dopusk-dt
    if zapas_pryzhka>0 and dopusk>0:
        skorost.y=-293
        dopusk=0
        zapas_pryzhka=0
        pryzhki+=1
        sound("jump")
    zapas_pryzhka-=dt
    var raneye=geroy.y
    skorost.y+=617*dt
    geroy+=skorost*dt
    geroy.x=clampf(geroy.x,7,1783)
    na_zemle=false
    for a in KARTY[uroven]:
        if raneye<=a[1] and geroy.y>=a[1] and geroy.x>=a[0]-4 and geroy.x<=a[0]+a[2]+4:
            geroy.y=a[1]
            skorost.y=0
            na_zemle=true
    if geroy.y>285:
        zdorove=0
    kamera=lerpf(kamera,clampf(geroy.x-195,0,1310),1.0-exp(-8.0*dt))
    var seredina=geroy-Vector2(0,11)
    pricel=(get_local_mouse_position()+Vector2(kamera,0)-seredina).normalized()
    if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and perezaryadka<=0 and mana>=10 and vystrel(seredina,pricel):
        mana-=10
        perezaryadka=0.19
        sound("shoot")
    for s in snaryady:
        if s.ttl<=0: continue
        s.p+=s.v*dt
        s.ttl-=dt
        if s.ttl<=0:
            continue
        for vrag in vragi:
            if vrag.p.distance_to(s.p)<13:
                vrag.life-=1
                burst(s.p,"ff9250")
                s.ttl=0
                sound("hit")
                if vrag.life==0: ubit(vrag)
                break
    magiya(dt)
    if uroven==1: sosulka(dt)
    for vrag in vragi:
        pogonya(vrag,seredina,dt)
        if vrag.p.distance_to(seredina)<17: uron()
    for predmet in predmety.duplicate():
        if seredina.distance_to(predmet.p)<18:
            if predmet.gem:
                schet+=1
                sobrano+=1
            elif zdorove<100: zdorove=mini(100,zdorove+30)
            else: continue
            burst(predmet.p,"61ffe0")
            predmety.erase(predmet)
            sound("gem")
    if zdorove!=prezhnee_zdorove or roundi(mana)!=prezhnyaya_mana or schet!=bylo:
        pokazat_dannye.emit(zdorove,roundi(mana),schet,uroven)
    if zdorove<=0: perehod(Rezhim.PORAZHENIE)
    elif schet==4 and geroy.distance_to(portal)<24:
        sound("gem")
        if uroven==0: start(1,true)
        else: perehod(Rezhim.POBEDA)

func box(x,y,w,h,c):
    draw_rect(Rect2(round(x),round(y),w,h),Color(c))

func label(x,y,t,razmer=9,c="ffe7b0"):
    draw_string(ThemeDB.fallback_font,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,-1,razmer,Color(c))

func gem(x,y,c):
    for j in 6:
        var w=mini(j+1,6-j)
        box(x-w,y+j-3,w*2,2,c)
    box(x-1,y-2,1,3,"ffffff")

func _draw():
    var holod=uroven==1
    var ottenok="67f6f7" if holod else "ffac52"
    scenery(holod)
    draw_set_transform(Vector2(-round(kamera),0))
    for a in KARTY[uroven]:
        if a[0]>kamera+520 or a[0]+a[2]<kamera-55: continue
        var x=a[0]
        var y=a[1]
        var w=a[2]
        decorate(a,holod)
        var glubina=90 if y>=185 else 11
        box(x,y,w,glubina,"100e20")
        for j in range(0,w-11,12):
            box(x+j,y+3,11,5,"395379" if holod else "794048")
            box(x+j,y+9,8,3+j%7,"24334d" if holod else "442337")
        box(x,y,w,3,ottenok)
        box(x,y,w,1,"fff5c3")
        if glubina>20:
            for j in range(0,w-16,16):
                for k in range(18,glubina,10):
                    box(x+j,y+k,14,8,"1d213d" if holod else "27162a")
    var px=portal.x
    var py=portal.y
    light(px,py-20,48,"9941ffd1" if schet==4 else "776f40ac")
    for j in 15:
        var ugol=j*TAU/15+vremya
        box(px+cos(ugol)*14,py-20+sin(ugol)*19,4,4,"5fffd7" if schet==4 else "776284")
    label(px-20,py-49,"ВХОД" if schet==4 else str(schet)+" / 4")
    for predmet in predmety:
        var x=predmet.p.x
        var y=predmet.p.y+sin(vremya*3+x)*2
        light(x,y,17,"8036ffe4" if predmet.gem else "88ff3858")
        if predmet.gem: gem(x,y,"65ffe8")
        else:
            box(x-4,y-3,8,8,"ff4665")
            box(x-2,y-6,4,3,"ffda91")
            box(x-2,y,5,1,"ffffff")
            box(x,y-2,1,5,"ffffff")
    for m in vragi:
        var x=m.p.x
        var y=m.p.y
        if m.get("vidit",false): label(x-2,y-10,"!",10,"ffba65")
        if m.bat:
            for d in [-1,1]:
                box(x+d*8-4,y-3+sin(vremya*14)*4,8,5,"ad6ec9")
                box(x+d*12-1,y-6+sin(vremya*14)*4,3,5,"e295eb")
        box(x-6,y-5,12,10,"9f4b99" if m.bat else "4cb586")
        box(x-8,y,16,6,"673873" if m.bat else "287267")
        for d in [-1,1]: box(x+d*3-1,y-2,2,3,"ffe67a")
    var x=geroy.x
    var y=geroy.y
    if neuyazvimost<=0 or int(vremya*12)%2==0:
        for i in 2: box(x-5+i*7,y-4,4,4 if skorost.x==0 or int(vremya*12)%2==i else 2,"d98464")
        box(x-7,y-12,14,9,"6235ae")
        box(x-5,y-20,11,12,"9962ed")
        box(x-7,y-16,15,7,"a376fa")
        box(x-4,y-15,10,6,"231636")
        box(x-1,y-14,2,3,"fff8a0")
        box(x+3,y-14,2,3,"fff8a0")
        box(x-7,y-9,15,2,"ffad40")
        box(x-11,y-20,11,3,"c895ff")
        var konchik=geroy-Vector2(0,11)+pricel*16
        draw_line(geroy-Vector2(0,7),konchik,Color("d29062"),2)
        light(konchik.x,konchik.y,19,"88ff7927")
        gem(konchik.x,konchik.y,"ff923d")
    for s in snaryady:
        if s.ttl<=0: continue
        light(s.p.x,s.p.y,20,"aaff6637")
        draw_line(s.p,s.p-s.v*0.04,Color("fb5743"),3)
        draw_circle(s.p,3,Color("fff7a4"))
    for iskra in iskry: box(iskra[0].x,iskra[0].y,2,2,iskra[3])
    effekty_boya()
    draw_set_transform(Vector2.ZERO)
    if neuyazvimost>0.94: draw_rect(Rect2(0,0,480,270),Color(1,0.1,0.15,(neuyazvimost-0.94)*1.3))
    if zatemnenie>0: draw_rect(Rect2(0,0,480,270),Color(0,0,0,zatemnenie*2))
    if rezhim!=Rezhim.IGRA: panel()

var svechenie=GradientTexture2D.new()
var iskry=[]

var nastroyki=false
var zatemnenie=0.0

func light(x,y,r,c):
    draw_texture_rect(svechenie,Rect2(x-r,y-r,r*2,r*2),false,Color(c))

func burst(p,c):
    for i in 12:
        iskry.append([p,Vector2.from_angle(i*TAU/12)*(26+i*4),0.38,c])

func scenery(holod):
    box(0,0,480,270,"0a0c20")
    var sdvig=int(kamera*0.2)
    for i in range(-1,13):
        var x=i*84-sdvig
        if x < -100 or x>500: continue
        light(x+40,136,135,"704397" if holod else "a34251")
        for j in 9:
            var h=26+int(35*abs(sin(i*42+j*7)))
            box(x+10*j,0,11,h,"17132d")
            box(x+10*j,h,5,j*2,"17132d")
        for j in 14:
            box(x,45+j*16,15,15,"241d42" if holod else "40203c")
            box(x+2,46+j*16,2,14,"644373" if holod else "743248")
        for j in 5:
            box(x+14+j*6,45,6,56-j*10,"251932")
            box(x+78-j*6,45,6,56-j*10,"251932")
        for j in 7:
            box(x+20+j*8,180+int(19*sin(j+i)),9,100,"17162f" if holod else "31172d")
    for i in 22:
        var x=i*57-int(kamera*0.48)
        if x < -80 or x>500: continue
        var h=20+(i*61)%75
        box(x,0,58,h*0.5,"100e23")
        for j in 5:
            box(x+j*12,h*0.5,12,(i*7+j*3)%14,"100e23")
        if holod:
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
        var x=fposmod(i*113-kamera*0.72+sin(vremya+i)*4,480)
        var y=fposmod(i*47-vremya*(3+i%6),270)
        box(x,y,1+i%2,1+i%2,"86bbff" if holod else "ff9863")

func decorate(a,holod):
    var x=a[0]+22
    var y=a[1]
    if holod:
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
        light(x+2,y-25,48+sin(vremya*5+x)*4,"b8ff6627")
        box(x-2,y-28,7,8,"ff7929")
        box(x,y-26,3,6,"fff7a4")
        box(x+1,y-31+sin(vremya*9)*2,3,5,"ffad31")

func panel():
    box(0,0,480,270,"88070719")
    box(110,25,260,222,"151125")
    box(112,27,256,218,"382342")
    box(113,28,254,216,"181329")
    for i in [117,363]:
        gem(i,33,"ffb04d")
        gem(i,239,"ffb04d")
    light(240,58,98,"55e94a29")
    var zagolovok="EMBERFALL"
    if nastroyki: zagolovok="НАСТРОЙКИ"
    elif rezhim==Rezhim.POBEDA: zagolovok="ПОБЕДА"
    elif rezhim==Rezhim.PORAZHENIE: zagolovok="ПОРАЖЕНИЕ"
    elif rezhim==Rezhim.PAUZA: zagolovok="ПАУЗА"
    draw_string(ThemeDB.fallback_font,Vector2(110,77),zagolovok,HORIZONTAL_ALIGNMENT_CENTER,260,30,Color("ffcc79"))
    var podskazka="Собери 4 кристалла и найди портал"
    if rezhim==Rezhim.POBEDA: podskazka="Обе пещеры пройдены!"
    if nastroyki: podskazka="Общая громкость музыки и эффектов"
    draw_string(ThemeDB.fallback_font,Vector2(110,99),podskazka,HORIZONTAL_ALIGNMENT_CENTER,260,10,Color("d8bce7"))
    var pervaya="Продолжить" if rezhim==Rezhim.PAUZA else "Начать игру"
    if rezhim==Rezhim.PORAZHENIE: pervaya="Повторить уровень"
    if rezhim==Rezhim.POBEDA: pervaya="Сыграть снова"
    var nazvaniya=[pervaya,"Настройки","Выход"]
    if nastroyki: nazvaniya=["−     %d %%     +"%roundi(zvuk.gromkost*100),"Назад"]
    for i in nazvaniya.size():
        var y=113+30*i
        var navedenie=Rect2(154,y,172,25).has_point(get_local_mouse_position())
        box(154,y,172,25,"ffa74f" if navedenie else "49335f")
        box(155,y+1,170,23,"863d42" if navedenie else "2c2241")
        draw_string(ThemeDB.fallback_font,Vector2(154,y+17),nazvaniya[i],HORIZONTAL_ALIGNMENT_CENTER,172,12,Color("fff1cc"))
    label(143,219,"A / D   Ходьба     Space   Прыжок     ЛКМ   Огонь",8)
    label(155,234,"Esc   Меню    R   Повтор    Q   Сфера",8,"c39bda")

func select_option(i):
    if nastroyki:
        if i==0: zvuk.set_volume(zvuk.gromkost+(-0.1 if get_local_mouse_position().x<240 else 0.1))
        else: nastroyki=false
    elif i==0:
        if rezhim==Rezhim.PAUZA: perehod(Rezhim.IGRA)
        else: start(uroven if rezhim==Rezhim.PORAZHENIE else 0)

    elif i==1: nastroyki=true
    elif i==2:
        zvuk.muzyka.stop()
        for proigryvatel in zvuk.effekty.values(): proigryvatel.stop()
        await get_tree().create_timer(0.12).timeout
        get_tree().quit()
        return
    zvuk.play("click")





