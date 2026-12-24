extends Node

const PORT=27909
var kanal: ENetMultiplayerPeer
var vedushiy=false
var gost=false
var gotov=false
var parnyy=false
var nomer=0
var ozhidanie=0.0
var vremya_vhoda=0.0
var soobshchenie=""
var klyuch=""
var kod=""
var posledniy_vvod=0
var poslednyaya_pauza=-1000
var nomer_kadra=0
var prinyat=-1
var upravlenie=[0,Vector2.RIGHT,false,false]
@onready var igra=get_parent()
@onready var geroi=igra.get_node("Players")

func _ready():
    multiplayer.connected_to_server.connect(vhod)
    multiplayer.connection_failed.connect(oshibka)
    multiplayer.server_disconnected.connect(poterya)
    multiplayer.peer_disconnected.connect(vyhod)
    igra.get_node("MultiplayerSpawner").spawn_function=sozdat

func sozdat(i):
    var uzel=Node2D.new()
    uzel.name="Mag"+str(i)
    var sinhron=MultiplayerSynchronizer.new()
    sinhron.name="Pozitsiya"
    var nabor=SceneReplicationConfig.new()
    nabor.add_property(NodePath(".:position"))
    sinhron.replication_config=nabor
    sinhron.replication_interval=0.033
    uzel.add_child(sinhron)
    uzel.set_multiplayer_authority(1)
    return uzel

func zakryt():
    vedushiy=false
    gost=false
    gotov=false
    parnyy=false
    nomer=0
    ozhidanie=0
    vremya_vhoda=0
    klyuch=""
    prinyat=-1
    upravlenie=[0,Vector2.RIGHT,false,false]
    if kanal: kanal.close()
    kanal=null
    multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
    for uzel in geroi.get_children(): uzel.free()
    soobshchenie=""

func host_game():
    zakryt()
    kanal=ENetMultiplayerPeer.new()
    if kanal.create_server(PORT,1)!=OK:
        zakryt()
        soobshchenie="Порт 27909 занят"
        return
    multiplayer.multiplayer_peer=kanal
    vedushiy=true
    var adresa=[]
    for ip in IP.get_local_addresses():
        if lokalnyy(ip) and ip!="127.0.0.1": adresa.append(ip)
    soobshchenie="Ждём игрока • "+(", ".join(adresa) if adresa else "127.0.0.1")
    print("HOST ",soobshchenie)

func lokalnyy(ip):
    if not ip.is_valid_ip_address() or ip.contains(":"): return false
    return ip=="127.0.0.1" or ip.begins_with("192.168.") or ip.begins_with("10.") or (ip.begins_with("172.") and int(ip.get_slice(".",1)) in range(16,32))

func join_game(ip):
    zakryt()
    if not lokalnyy(ip):
        soobshchenie="Нужен локальный IPv4"
        return
    var fayl=ConfigFile.new()
    var put="user://komnata.cfg"
    fayl.load(put)
    kod=fayl.get_value("vhod",ip,"")
    if kod=="":
        kod=Crypto.new().generate_random_bytes(16).hex_encode()
        fayl.set_value("vhod",ip,kod)
        fayl.save(put)
    kanal=ENetMultiplayerPeer.new()
    if kanal.create_client(ip,PORT)!=OK:
        oshibka()
        return
    gost=true
    vremya_vhoda=7
    soobshchenie="Подключение…"
    multiplayer.multiplayer_peer=kanal

func vhod():
    privet.rpc_id(1,kod)

func oshibka():
    zakryt()
    soobshchenie="Нет ответа или комната занята"

@rpc("any_peer","call_remote","reliable")
func privet(bilet:String):
    var id=multiplayer.get_remote_sender_id()
    if not vedushiy or nomer!=0: return
    if not lokalnyy(kanal.get_peer(id).get_remote_address()):
        kanal.disconnect_peer(id)
        return
    if bilet.length()!=32 or (klyuch!="" and klyuch!=bilet):
        kanal.disconnect_peer(id)
        return
    nomer=id
    klyuch=bilet
    ozhidanie=0
    soobshchenie=""
    var spavner=igra.get_node("MultiplayerSpawner")
    if not parnyy:
        parnyy=true
        igra.start(0)
        spavner.spawn(0)
    spavner.spawn(1)
    gotov=true
    print("HOST JOIN ",id)
    peredat()

func vyhod(id):
    if not vedushiy or id!=nomer: return
    nomer=0
    gotov=false
    ozhidanie=60
    upravlenie=[0,Vector2.RIGHT,false,false]
    var uzel=geroi.get_node_or_null("Mag1")
    if uzel: uzel.queue_free()
    print("WAIT 60")

func poterya():
    if gost and gotov: odin(1)
    elif gost: oshibka()

func odin(i):
    var ostalsya=igra.magi[i]
    zakryt()
    igra.magi=[ostalsya]
    igra.spasenie=0
    igra.pauza=""
    if ostalsya.zdorove<=0: igra.perehod(igra.Rezhim.PORAZHENIE)
    elif igra.rezhim==igra.Rezhim.PAUZA: igra.perehod(igra.Rezhim.IGRA)
    igra.uvedomit("Связь потеряна • одиночная игра")
    print("SOLO ",ostalsya.zdorove)

func _process(dt):
    if vremya_vhoda>0:
        vremya_vhoda-=dt
        if vremya_vhoda<=0: oshibka()
    if ozhidanie>0:
        ozhidanie-=dt
        if ozhidanie<=0: odin(0)

@rpc("any_peer","call_remote","unreliable_ordered",1)
func vvod(os:int,kurs:Vector2,ogon:bool,pomoshch:bool):
    if not vedushiy or multiplayer.get_remote_sender_id()!=nomer: return
    if os < -1 or os>1 or not kurs.is_finite(): return
    upravlenie=[os,kurs.normalized(),ogon,pomoshch]
    posledniy_vvod=Time.get_ticks_msec()

@rpc("any_peer","call_remote","reliable")
func deystvie(komanda:String):
    if not vedushiy or multiplayer.get_remote_sender_id()!=nomer: return
    if komanda=="pauza":
        if Time.get_ticks_msec()-poslednyaya_pauza<250: return
        poslednyaya_pauza=Time.get_ticks_msec()
    igra.vypolnit(1,komanda)

func peredat():
    if not vedushiy or not gotov: return
    nomer_kadra+=1
    for i in 2:
        var uzel=geroi.get_node_or_null("Mag"+str(i))
        if uzel: uzel.position=igra.magi[i].geroy
    var snimok=var_to_bytes(igra.sostoyanie()).compress(FileAccess.COMPRESSION_FASTLZ)
    mir.rpc_id(nomer,nomer_kadra,snimok)
    igra.zvuki.clear()

@rpc("authority","call_remote","unreliable_ordered",2)
func mir(kadr:int,dannye:PackedByteArray):
    if not gost or kadr<=prinyat or dannye.size()>65536: return
    var snimok=bytes_to_var(dannye.decompress(65536,FileAccess.COMPRESSION_FASTLZ))
    if not snimok is Dictionary: return
    prinyat=kadr
    if not gotov: print("CLIENT JOIN ",kadr)
    gotov=true
    parnyy=true
    soobshchenie=""
    vremya_vhoda=0
    igra.prinyat(snimok)
