--!nonstrict
local igroki = game:GetService("Players")
local poiskPuti = game:GetService("PathfindingService")
local mir = game:GetService("Workspace")

local presledovatel = mir:WaitForChild("NPC") :: Model
local gumanoid = presledovatel:WaitForChild("Humanoid") :: Humanoid
local koren = presledovatel:WaitForChild("HumanoidRootPart") :: BasePart

local RADIUS_POGONI = 150
local PAUZA_POISKA = 0.5
local OTSTUP = 4

local put = poiskPuti:CreatePath({
    AgentRadius = 2,
    AgentHeight = 5,
    AgentCanJump = true,
    AgentCanClimb = false,
    WaypointSpacing = 4,
    Costs = { Water = 20 },
})

local zablokirovan = false
local podpiska = nil
local tekushchayaTochka = 1

local function naytiBlizhayshego(): (Player?, number)
    local blizhayshiy: Player? = nil
    local minimum = math.huge

    for _, igrok in igroki:GetPlayers() do
        local personazh = igrok.Character
        local korenIgroka = personazh and personazh:FindFirstChild("HumanoidRootPart") :: BasePart?
        local gumanoidTseli = personazh and personazh:FindFirstChildOfClass("Humanoid")
        if korenIgroka and gumanoidTseli and gumanoidTseli.Health > 0 then
            local rasstoyanie = (korenIgroka.Position - koren.Position).Magnitude
            if rasstoyanie < minimum then
                minimum = rasstoyanie
                blizhayshiy = igrok
            end
        end
    end

    return blizhayshiy, minimum
end

local function idtiK(punkt: Vector3)
    if gumanoid.Health <= 0 then
        return
    end

    local postroen = pcall(function()
        put:ComputeAsync(koren.Position, punkt)
    end)

    if not postroen or put.Status ~= Enum.PathStatus.Success then
        return
    end

    local tochki = put:GetWaypoints()
    if #tochki < 2 then
        return
    end

    zablokirovan = false
    tekushchayaTochka = 1

    if podpiska then
        podpiska:Disconnect()
    end
    podpiska = put.Blocked:Connect(function(nomerPrepyatstviya: number)
        if nomerPrepyatstviya >= tekushchayaTochka then
            zablokirovan = true
        end
    end)

    for shag = 2, #tochki do
        if zablokirovan or gumanoid.Health <= 0 then
            break
        end

        tekushchayaTochka = shag
        local tochka = tochki[shag]
        if (tochka.Position - punkt).Magnitude < OTSTUP then break end

        if tochka.Action == Enum.PathWaypointAction.Jump then
            gumanoid.Jump = true
        end

        gumanoid:MoveTo(tochka.Position)

        local doshel = gumanoid.MoveToFinished:Wait()
        if not doshel then
            break
        end
    end

    if podpiska then
        podpiska:Disconnect()
        podpiska = nil
    end
end

task.spawn(function()
    while gumanoid.Health > 0 do
        local tsel, rasstoyanie = naytiBlizhayshego()

        if tsel and rasstoyanie > OTSTUP and rasstoyanie <= RADIUS_POGONI then
            local personazh = tsel.Character
            local korenTseli = personazh and personazh:FindFirstChild("HumanoidRootPart") :: BasePart?
            if korenTseli then
                idtiK(korenTseli.Position)
            end
        end

        task.wait(PAUZA_POISKA)
    end
end)

gumanoid.Died:Connect(function()
    if podpiska then
        podpiska:Disconnect()
        podpiska = nil
    end
    print(presledovatel.Name, "погиб")
end)
