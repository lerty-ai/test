-- Налаштування
local FLING_SPEED = 99999 -- Швидкість обертання (чим вища, тим сильніший поштовх)

-- Сервіси
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

-- Функція для активації Флінгу
local function InitFling()
    local Character = LocalPlayer.Character
    local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
    local RootPart = Character and Character:FindFirstChild("HumanoidRootPart")
    
    if not Character or not Humanoid or not RootPart then return end
    
    -- Створюємо об'єкт для шаленого обертання торсу/ніг
    local BodyVelocity = Instance.new("AngularVelocity")
    BodyVelocity.Name = "FlingVelocity"
    BodyVelocity.AngularVelocity = Vector3.new(FLING_SPEED, FLING_SPEED, FLING_SPEED)
    BodyVelocity.MaxTorque = math.huge
    BodyVelocity.ReactionTorqueEnabled = false
    
    -- Прикріплюємо до RootPart або іншої частини тіла
    BodyVelocity.Attachment0 = RootPart:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", RootPart)
    BodyVelocity.Parent = RootPart
    
    -- Зміна хитбоксу для кращого контакту
    for _, part in pairs(Character:GetChildren()) do
        if part:IsA("BasePart") then
            part.CanCollide = false -- Вимикаємо колізію, щоб вас не відкидало назад
        end
    end
    RootPart.CanCollide = true -- Залишаємо тільки головну частину
    
    -- Тимчасово вимикаємо фізику падіння персонажа, щоб не впасти під текстури
    local HeartbeatConnection
    HeartbeatConnection = RunService.Heartbeat:Connect(function()
        if not Character or not Character:Parent() then
            HeartbeatConnection:Disconnect()
            return
        end
        -- Змушуємо гру думати, що ми стоїмо рівно, але з величезною кутовою швидкістю
        RootPart.Velocity = Vector3.new(RootPart.Velocity.X, 0, RootPart.Velocity.Z)
    end)
    
    -- Повернення нормального стану при смерті чи респавні
    Humanoid.Died:Connect(function()
        HeartbeatConnection:Disconnect()
        BodyVelocity:Destroy()
    end)
end

-- Запуск скрипта
InitFling()
