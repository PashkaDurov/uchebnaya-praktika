local chasy=0
local os={clock=function() return chasy end}
local Enum={Material={Air=0}}
local Vector3={new=function() return 1 end}
local function signal()
    return {Connect=function(self,f) self.priem=f end}
end
local sklad={RequestDash={OnServerEvent=signal()},DashReady={}}
function sklad:WaitForChild(imya) return self[imya] end
function sklad.RequestDash:FireClient(igrok,uspeh) igrok.otvet=uspeh end
local sluzhby={ReplicatedStorage=sklad,Players={PlayerRemoving=signal()}}
local game={GetService=function(_,k)return sluzhby[k] end}
local function novyy(i)
    local gum={Health=100,FloorMaterial=1}
    local koren={CFrame={LookVector=1},AssemblyMass=1,IsA=function()return true end,ApplyImpulse=function(self,s) self.s=s end}
    return {UserId=i,Name="Player"..i,Character={FindFirstChildOfClass=function()return gum end,FindFirstChild=function()return koren end},gum=gum}
end


