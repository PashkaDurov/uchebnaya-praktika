--!nonstrict
local obshcheeKhranilishche = game:GetService("ReplicatedStorage")
local sluzhbaVvoda = game:GetService("UserInputService")

local smenaTsveta = obshcheeKhranilishche:WaitForChild("ChangeColor") :: RemoteEvent
local ozhidanie = false

local function priVvode(vvod: InputObject, obrabotano: boolean)
    if obrabotano or ozhidanie then
        return
    end
    if vvod.KeyCode == Enum.KeyCode.E then
        ozhidanie = true
        smenaTsveta:FireServer()
        task.wait(0.25)
        ozhidanie = false
    end
end

sluzhbaVvoda.InputBegan:Connect(priVvode)
