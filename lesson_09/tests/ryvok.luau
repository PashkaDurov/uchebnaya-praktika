local a,b=novyy(1),novyy(2)
local f=sklad.RequestDash.OnServerEvent.priem
local mozhno=sklad.DashReady.OnServerInvoke
assert(mozhno(a) and mozhno(b))
f(a) f(b)
assert(a.otvet and b.otvet)
chasy=0.25
f(a) assert(not a.otvet)
chasy=1.5
f(b,500) assert(not b.otvet)
a.gum.FloorMaterial=0
f(a) assert(not a.otvet)
a.gum.FloorMaterial=1
a.gum.Health=0
chasy=2
f(a) assert(not a.otvet)
chasy=3
a.gum.Health=100
f(a) assert(a.otvet)
print("DASH OK")
