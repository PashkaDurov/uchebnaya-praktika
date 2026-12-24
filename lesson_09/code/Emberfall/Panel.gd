extends Node2D

var zdorove=100
var mana=100
var schet=0
var holod=false
var zaryad=0

func obnovit_zaryad(novyi):
    zaryad=novyi
    queue_redraw()

func obnovit(zhizn, energiya, kamni, karta):
    zdorove=zhizn
    mana=energiya
    schet=kamni
    holod=karta==1
    queue_redraw()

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
    box(6,5,468,22,"100e20")
    label(11,14,"HP",8)
    label(11,24,"MP",8)
    for i in 2:
        box(27,9+i*9,99,5,"372440")
        box(27,9+i*9,maxi(0,roundi((zdorove if i==0 else mana)*0.99)),5,"fa5365" if i==0 else "55cafc")
    label(170,20,"02   Кристальные пещеры" if holod else "01   Заброшенная шахта")
    gem(425,15,"65ffe8")
    label(438,20,"%d / 4"%schet)
    label(338,19,"Q",10,"ffdc83" if zaryad==3 else "cea8f7")
    for i in 3:
        gem(357+13*i,15,"ffce65" if zaryad==3 else ("cd8eff" if i<zaryad else "47365e"))
