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
    adres.visible=false
    queue_redraw()
    if rezhim in [Rezhim.PORAZHENIE,Rezhim.POBEDA]:
        print("Итог: ", Rezhim.keys()[rezhim], " секунд ", snappedf(vremya,0.01), " попытка ",popitki," прыжки ",pryzhki," выстрелы ",vypuski," кристаллы ",sobrano)

var magi=[]
var schet=0
var vremya=0.0
var kamera=0.0
var vragi=[]
var predmety=[]
var portal=Vector2.ZERO
var led=Vector2.ZERO
var do_padenia=0.0
var spasenie=0.0
var pauza=""
var vest=""
var srok=0.0
var zvuki=[]
var otkat=0.0
var kadr=0
var sled=[]
var adres=LineEdit.new()
const RADIUS=72
const SHIRINA_LDA=48
signal smena_zaryada(kolichestvo)
@onready var setka=$NetworkManager

func novyy_mag(i, n, zaryad):
    var mesto=Vector2(50+24*i,KARTY[n][0][1])
    var pul=[]
    for j in 8: pul.append({"p":Vector2.ZERO,"v":Vector2.ZERO,"ttl":0.0})
    return {"geroy":mesto,"opora":mesto,"skorost":Vector2.ZERO,"zdorove":100,"mana":100.0,
        "pricel":Vector2.RIGHT,"zaryad":zaryad,"na_zemle":true,"dopusk":0.0,
        "neuyazvimost":0.0,"perezaryadka":0.25,"zapas_pryzhka":0.0,"snaryady":pul,
        "sfera":Vector2.ZERO,"tsel":{},"vzryv":0.0,"cvet":i}

@onready var zvuk=get_node("/root/AudioManager")
func _ready():
    svechenie.gradient=Gradient.new()
    svechenie.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
    svechenie.fill=GradientTexture2D.FILL_RADIAL
    svechenie.fill_from=Vector2(0.5,0.5)
    svechenie.fill_to=Vector2(1,0.5)
    adres.position=Vector2(144,121)
    adres.size=Vector2(192,28)
    adres.text="127.0.0.1"
    adres.alignment=HORIZONTAL_ALIGNMENT_CENTER
    adres.max_length=15
    adres.text_submitted.connect(podklyuchit)
    add_child(adres)
    panel_dannyh=preload("res://Panel.gd").new()
    add_child(panel_dannyh)
    smena_zaryada.connect(panel_dannyh.obnovit_zaryad)
    pokazat_dannye.connect(panel_dannyh.obnovit)
    start(0)
    popitki=0
    perehod(Rezhim.MENU)

    var argumenty=OS.get_cmdline_user_args()
    if "--server" in argumenty: setka.host_game()
    if "--client" in argumenty: setka.join_game("127.0.0.1")

func podklyuchit(ip):
    adres.visible=false
    setka.join_game(ip.strip_edges())

func uvedomit(tekst):
    vest=tekst
    srok=3

func moi():
    return 1 if setka.gost and magi.size()==2 else 0

func sostoyanie():
    return {"magi":magi,"vragi":vragi,"predmety":predmety,"schet":schet,"vremya":vremya,
        "uroven":uroven,"portal":portal,"led":led,"do_padenia":do_padenia,"spasenie":spasenie,
        "rezhim":rezhim,"pauza":pauza,"zatemnenie":zatemnenie,"iskry":iskry,"zvuki":zvuki}

func prinyat(mir):
    if uroven!=mir.uroven:
        zvuk.play_level(mir.uroven)
        kamera=0
        sled.clear()
    if rezhim!=mir.rezhim: perehod(mir.rezhim)
    for imya in sostoyanie():
        if imya!="zvuki" and imya!="rezhim": set(imya,mir[imya])
    for imenovanie in mir.zvuki:
        if zvuk.effekty.has(imenovanie): zvuk.play(imenovanie)
    for mag in magi:
        if mag.tsel:
            var indeks=vragi.find(mag.tsel)
            if indeks>=0: mag.tsel=vragi[indeks]
    interfeys()

func interfeys():
    var mag=magi[moi()]
    pokazat_dannye.emit(mag.zdorove,roundi(mag.mana),schet,uroven)
    smena_zaryada.emit(mag.zaryad)

func vystrel(mag,nachalo, kurs):
    for snaryad in mag.snaryady:
        if snaryad.ttl<=0:
            snaryad.p=nachalo
            snaryad.v=kurs*330
            snaryad.ttl=1.3
            vypuski+=1
            return true
    return false

func uron(mag):
    if mag.zdorove<=0 or mag.neuyazvimost>0: return
    mag.zdorove-=20
    if spasenie>0: otkat=0.3
    mag.neuyazvimost=1.1
    sound("hit")

func ubit(mag,vrag):
    vragi.erase(vrag)
    mag.zaryad=mini(3,mag.zaryad+1)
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

func zapusk(mag):
    if mag.zaryad<3 or vragi.is_empty() or mag.tsel or mag.vzryv>0: return
    mag.sfera=mag.geroy-Vector2(0,11)
    mag.tsel=blizhayshiy(mag.sfera)
    mag.zaryad=0
    sound("shoot")

func magiya(mag,dt):
    mag.vzryv=maxf(0,mag.vzryv-dt)
    if not mag.tsel: return
    if not vragi.has(mag.tsel): mag.tsel=blizhayshiy(mag.sfera)
    if mag.tsel:
        mag.sfera=mag.sfera.move_toward(mag.tsel.p,395*dt)
        if mag.sfera.distance_to(mag.tsel.p)>6: return
    mag.tsel={}
    mag.vzryv=0.32
    burst(mag.sfera,"edd5ff")
    sound("hit")
    for vrag in vragi.duplicate():
        if mag.sfera.distance_to(vrag.p)<=RADIUS: ubit(mag,vrag)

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
            var mesto=Vector2(clampf(seredina.x,polka[0]+7,polka[0]+polka[2]-7),polka[1]-6)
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

func sosulka(dt,zhivye):
    do_padenia-=dt
    if do_padenia>0:
        if do_padenia>0.85: led.x=zhivye[int(vremya/2.5)%zhivye.size()].geroy.x
        return
    led.y+=345*dt
    var granitsy=Rect2(led-Vector2(24,36),Vector2(SHIRINA_LDA,36))
    var popal=false
    for mag in zhivye:
        if granitsy.intersects(Rect2(mag.geroy-Vector2(6,20),Vector2(12,20))):
            uron(mag)
            popal=true
    if popal: burst(led,"86ecff")
    if popal or led.y>305:
        led.y=0
        do_padenia=1.55

func effekty_boya(mag):
    if mag.tsel:
        light(mag.sfera.x,mag.sfera.y,30,"c5823dff")
        draw_circle(mag.sfera,8,Color("be73ff"))
        draw_circle(mag.sfera,5,Color("fff6ff"))
    if mag.vzryv>0:
        var dolya=mag.vzryv/0.32
        light(mag.sfera.x,mag.sfera.y,RADIUS,Color(0.7,0.3,1,dolya))
        draw_arc(mag.sfera,RADIUS*(1-dolya),0,TAU,32,Color(1,0.8,1,dolya),3)

func risovat_led():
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
    otkat=0.0
    do_padenia=1.9
    spasenie=0
    srok=0
    pauza=""
    var novye=[]
    for i in (2 if setka.parnyy else 1):
        novye.append(novyy_mag(i,n,magi[i].zaryad if prodolzhenie else 0))
    magi=novye
    sled.clear()
    if not prodolzhenie:
        vremya=0
        pryzhki=0
        vypuski=0
        sobrano=0
        popitki+=1
    uroven=n
    zvuk.play_level(n)
    iskry.clear()
    zatemnenie=0.45
    perehod(Rezhim.IGRA)
    schet=0
    kamera=0
    vragi.clear()
    predmety.clear()
    interfeys()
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

func komanda(tip):
    if setka.ozhidanie>0: return
    if setka.gost:
        if setka.gotov: setka.deystvie.rpc_id(1,tip)
    else: vypolnit(0,tip)

func vypolnit(i,tip):
    if i>=magi.size() or setka.ozhidanie>0: return
    if tip=="pauza" and rezhim in [Rezhim.IGRA,Rezhim.PAUZA]:
        pauza="Хост" if i==0 else "Гость"
        perehod(Rezhim.PAUZA if rezhim==Rezhim.IGRA else Rezhim.IGRA)
    elif tip=="povtor" and (i==0 or rezhim in [Rezhim.POBEDA,Rezhim.PORAZHENIE]):
        start(0 if rezhim==Rezhim.POBEDA else uroven)
    elif rezhim==Rezhim.IGRA and magi[i].zdorove>0:
        if tip=="pryzhok": magi[i].zapas_pryzhka=0.13
        if tip=="sfera": zapusk(magi[i])

func _input(e):
    if setka.ozhidanie>0: return
    if e is InputEventKey and e.pressed and not e.echo:
        if e.keycode==KEY_ESCAPE:
            if adres.visible: adres.visible=false
            elif nastroyki: nastroyki=false
            elif rezhim==Rezhim.MENU: setka.zakryt()
            else: komanda("pauza")
            return
        if adres.visible: return
        if rezhim!=Rezhim.IGRA:
            if e.keycode==KEY_ENTER: select_option(1 if nastroyki else 0)
            return
        if e.physical_keycode==KEY_R and not setka.parnyy: komanda("povtor")
        if e.physical_keycode==KEY_Q: komanda("sfera")
        if e.keycode==KEY_SPACE: komanda("pryzhok")
    if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and rezhim!=Rezhim.IGRA:
        for i in varianty().size():
            if pryamougolnik(i).has_point(e.position):
                select_option(i)
                return

func sound(klyuch):
    zvuk.play(klyuch)
    if setka.vedushiy and setka.gotov: zvuki.append(klyuch)

func _physics_process(dt):
    queue_redraw()
    srok-=dt
    if setka.ozhidanie>0 or rezhim==Rezhim.MENU: return
    if setka.vedushiy and setka.gotov:
        kadr+=1
        if kadr%3==0: setka.peredat()
    if rezhim!=Rezhim.IGRA: return
    var ya=magi[moi()]
    kamera=lerpf(kamera,clampf(ya.geroy.x-195,0,1310),1.0-exp(-8.0*dt))
    var kurs=(get_local_mouse_position()+Vector2(kamera,11)-ya.geroy).normalized()
    var os=int(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
    var ogon=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
    var pomoshch=Input.is_physical_key_pressed(KEY_E)
    if setka.gost:
        setka.vvod.rpc_id(1,os,kurs,ogon,pomoshch)
        for i in magi.size():
            if sled.size()<=i: sled.append(magi[i].geroy)
            var uzel=$Players.get_node_or_null("Mag"+str(i))
            var mesto=magi[i].geroy
            if uzel and uzel.position.distance_to(mesto)<12: mesto=uzel.position
            sled[i]=sled[i].lerp(mesto,1-exp(-42*dt))
        return
    var vvod=[[os,kurs,ogon,pomoshch],setka.upravlenie]
    if Time.get_ticks_msec()-setka.posledniy_vvod>350: vvod[1]=[0,Vector2.RIGHT,false,false]
    shag(dt,vvod)

func shag(dt,vvod):
    otkat=maxf(0,otkat-dt)
    vremya+=dt
    zatemnenie=maxf(0,zatemnenie-dt)
    for iskra in iskry.duplicate():
        iskra[0]+=iskra[1]*dt
        iskra[2]-=dt
        if iskra[2]<=0: iskry.erase(iskra)
    

    for i in magi.size():
        var mag=magi[i]
        if mag.zdorove>0: dvizhenie(mag,dt,vvod[i])
        snaryady_maga(mag,dt)
    var zhivye=magi.filter(func(m): return m.zdorove>0)
    if not zhivye.is_empty():
        if uroven==1: sosulka(dt,zhivye)
        for vrag in vragi:
            var blizhniy=zhivye[0]
            for mag in zhivye:
                if mag.geroy.distance_to(vrag.p)<blizhniy.geroy.distance_to(vrag.p): blizhniy=mag
            pogonya(vrag,blizhniy.geroy-Vector2(0,11),dt)
            for mag in zhivye:
                if vrag.p.distance_to(mag.geroy-Vector2(0,11))<17: uron(mag)
    for mag in magi:
        if mag.zdorove<=0:
            mag.geroy=mag.opora
            mag.skorost=Vector2.ZERO
    zhivye=magi.filter(func(m): return m.zdorove>0)
    if zhivye.is_empty():
        perehod(Rezhim.PORAZHENIE)
        return
    if magi.size()==2 and zhivye.size()==1:
        var i=0 if magi[0].zdorove>0 else 1
        var drug=magi[1-i]
        if vvod[i][3] and otkat<=0.00001 and magi[i].geroy.distance_to(drug.geroy)<32:
            spasenie+=dt
            if spasenie>=2.99999:
                drug.zdorove=25
                drug.neuyazvimost=2
                spasenie=0
                burst(drug.geroy,"5cfff7")
                sound("gem")
        else: spasenie=maxf(0,spasenie-dt*0.5)
    else: spasenie=0
    interfeys()
    if schet==4 and magi.all(func(m): return m.zdorove>0 and m.geroy.distance_to(portal)<24):
        sound("gem")
        if uroven==0: start(1,true)
        else: perehod(Rezhim.POBEDA)

func dvizhenie(mag,dt,vvod):
    var os=vvod[0]
    mag.neuyazvimost-=dt
    mag.perezaryadka-=dt
    mag.mana=minf(100,mag.mana+22*dt)
    mag.skorost.x=move_toward(mag.skorost.x,os*146,1250*dt)
    mag.dopusk=0.09 if mag.na_zemle else mag.dopusk-dt
    if mag.zapas_pryzhka>0 and mag.dopusk>0:
        mag.skorost.y=-293
        mag.dopusk=0
        mag.zapas_pryzhka=0
        pryzhki+=1
        sound("jump")
    mag.zapas_pryzhka-=dt
    var raneye=mag.geroy.y
    mag.skorost.y+=617*dt
    mag.geroy+=mag.skorost*dt
    mag.geroy.x=clampf(mag.geroy.x,7,1783)
    mag.na_zemle=false
    for a in KARTY[uroven]:
        if raneye<=a[1] and mag.geroy.y>=a[1] and mag.geroy.x>=a[0]-4 and mag.geroy.x<=a[0]+a[2]+4:
            mag.geroy.y=a[1]
            mag.skorost.y=0
            mag.na_zemle=true
            mag.opora=mag.geroy
    if mag.geroy.y>285:
        mag.zdorove=0
        return
    var seredina=mag.geroy-Vector2(0,11)
    mag.pricel=vvod[1]
    if vvod[2] and mag.perezaryadka<=0 and mag.mana>=10 and vystrel(mag,seredina,mag.pricel):
        mag.mana-=10
        mag.perezaryadka=0.19
        sound("shoot")
    for predmet in predmety.duplicate():
        if seredina.distance_to(predmet.p)<18:
            if predmet.gem:
                schet+=1
                sobrano+=1
            elif mag.zdorove<100: mag.zdorove=mini(100,mag.zdorove+30)
            else: continue
            burst(predmet.p,"61ffe0")
            predmety.erase(predmet)
            sound("gem")

func snaryady_maga(mag,dt):
    for s in mag.snaryady:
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
                if vrag.life==0: ubit(mag,vrag)
                break
    magiya(mag,dt)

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
    for i in magi.size(): risovat_maga(magi[i],i)
    for iskra in iskry: box(iskra[0].x,iskra[0].y,2,2,iskra[3])
    risovat_led()
    draw_set_transform(Vector2.ZERO)
    if magi[moi()].neuyazvimost>0.94 and magi[moi()].neuyazvimost<=1.1:
        draw_rect(Rect2(0,0,480,270),Color(1,0.1,0.15,0.12))
    if zatemnenie>0: draw_rect(Rect2(0,0,480,270),Color(0,0,0,zatemnenie*2))
    if rezhim!=Rezhim.IGRA: panel()
    elif magi.size()==2:
        var drug=magi[1-moi()]
        var tekst="Маг %d   •   %d HP"%[2-moi(),drug.zdorove]
        if drug.zdorove<=0: tekst="Помощь • держи E рядом"
        if magi[moi()].zdorove<=0: tekst="Жди помощи напарника"
        if schet==4 and magi[moi()].geroy.distance_to(portal)<24: tekst="Ожидание напарника"
        box(7,31,154,16,"171328")
        label(12,42,tekst,9,"92eceb")
        if spasenie>0: box(7,47,154*spasenie/3,3,"6af2d7")
    if srok>0: label(148,253,vest,10)
    if setka.ozhidanie>0:
        box(70,102,340,65,"151125")
        label(110,131,"Ожидание напарника • %d с"%ceili(setka.ozhidanie),14)
        label(119,149,"Затем игра продолжится в одиночку",10)

func risovat_maga(mag,i_maga):
    var mesto=mag.geroy
    if setka.gost and sled.size()>i_maga: mesto=sled[i_maga]
    var x=mesto.x
    var y=mesto.y
    if mag.zdorove<=0:
        box(x-10,y-6,20,6,"5edcca" if mag.cvet else "9660ec")
        label(x-4,y-11,"E",12)
    elif mag.neuyazvimost<=0 or int(vremya*12)%2==0:
        for i in 2: box(x-5+i*7,y-4,4,4 if mag.skorost.x==0 or int(vremya*12)%2==i else 2,"d98464")
        box(x-7,y-12,14,9,"20878f" if mag.cvet else "6235ae")
        box(x-5,y-20,11,12,"3abab9" if mag.cvet else "9962ed")
        box(x-7,y-16,15,7,"60e5d7" if mag.cvet else "a376fa")
        box(x-4,y-15,10,6,"231636")
        box(x-1,y-14,2,3,"fff8a0")
        box(x+3,y-14,2,3,"fff8a0")
        box(x-7,y-9,15,2,"ffad40")
        box(x-11,y-20,11,3,"c895ff")
        var konchik=mesto-Vector2(0,11)+mag.pricel*16
        draw_line(mesto-Vector2(0,7),konchik,Color("d29062"),2)
        light(konchik.x,konchik.y,19,"88ff7927")
        gem(konchik.x,konchik.y,"ff923d")
    for s in mag.snaryady:
        if s.ttl<=0: continue
        light(s.p.x,s.p.y,20,"aaff6637")
        draw_line(s.p,s.p-s.v*0.04,Color("fb5743"),3)
        draw_circle(s.p,3,Color("fff7a4"))
    effekty_boya(mag)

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

func varianty():
    if adres.visible: return ["Подключиться","Назад"]
    if nastroyki: return ["−     %d %%     +"%roundi(zvuk.gromkost*100),"Назад"]
    if rezhim==Rezhim.MENU:
        if setka.vedushiy or setka.gost: return ["Отмена"]
        return ["Одиночная игра","Создать комнату","Подключиться по IP","Настройки","Выход"]
    return ["Продолжить" if rezhim==Rezhim.PAUZA else "Сыграть снова","Настройки","В главное меню"]

func pryamougolnik(i):
    return Rect2(147,(153 if adres.visible else 93)+24*i,186,21)

func panel():
    box(0,0,480,270,"88070719")
    box(98,16,284,239,"f29c59")
    box(99,17,282,237,"171329")
    for x in [107,373]:
        gem(x,25,"ffd487")
        gem(x,246,"ffd487")
    light(240,48,100,"55e94a29")
    var nazvanie=["EMBERFALL","","ПАУЗА","ПОРАЖЕНИЕ","ПОБЕДА"][rezhim]
    var tekst="Две пещеры   •   Четыре кристалла на каждой карте"
    if rezhim==Rezhim.PAUZA: tekst="Пауза • "+pauza if setka.parnyy else "Игра приостановлена"
    if rezhim==Rezhim.POBEDA: tekst="Обе пещеры пройдены!"
    if rezhim==Rezhim.PORAZHENIE: tekst="Повторить текущую пещеру"
    if setka.soobshchenie!="": tekst=setka.soobshchenie
    if adres.visible: tekst="Введите локальный IPv4 хоста"
    if nastroyki:
        nazvanie="НАСТРОЙКИ"
        tekst="Общая громкость музыки и эффектов"
    po_centru(58,nazvanie,27,"ffcc79")
    po_centru(80,tekst,9,"b6ece5")
    var spisok=varianty()
    for i in spisok.size():
        var granitsy=pryamougolnik(i)
        var aktivna=granitsy.has_point(get_local_mouse_position())
        draw_rect(granitsy,Color("80405a" if aktivna else "312844"))
        draw_rect(granitsy,Color("ffb65c" if aktivna else "544064"),false,1)
        po_centru(granitsy.position.y+15,spisok[i],11,"ffedc9")
    po_centru(228,"A / D   Ходьба     Space   Прыжок     ЛКМ   Огонь",8,"f9dea1")
    po_centru(243,"Esc   Пауза      E   Помощь      Q   Сфера",8,"bbaddb")

func po_centru(y,tekst,razmer,cvet):
    draw_string(ThemeDB.fallback_font,Vector2(103,y),tekst,HORIZONTAL_ALIGNMENT_CENTER,274,razmer,Color(cvet))

func select_option(i):
    zvuk.play("click")
    if adres.visible:
        if i==0: podklyuchit(adres.text)
        else: adres.visible=false
    elif nastroyki:
        if i==0: zvuk.set_volume(zvuk.gromkost+(-0.1 if get_local_mouse_position().x<240 else 0.1))
        else: nastroyki=false
    elif rezhim==Rezhim.MENU:
        if setka.vedushiy or setka.gost:
            setka.zakryt()
            return
        setka.soobshchenie=""
        match i:
            0: start(0)
            1: setka.host_game()
            2:
                adres.visible=true
                adres.grab_focus()
                adres.select_all()
            3: nastroyki=true
            4:
                zvuk.muzyka.stop()
                for igrok in zvuk.effekty.values(): igrok.stop()
                await get_tree().create_timer(0.15).timeout
                get_tree().quit()
    elif i==0: komanda("pauza" if rezhim==Rezhim.PAUZA else "povtor")
    elif i==1: nastroyki=true
    else:
        setka.zakryt()
        start(0)
        perehod(Rezhim.MENU)
