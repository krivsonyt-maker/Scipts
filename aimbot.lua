-- Aimbot Script for Xeno Executor
local Settings = {
    ToggleKey = "E",
    FOV = 200,
    Smoothness = 0.2,
    HitPart = "Head",
    TeamCheck = true,
    VisibleCheck = false
}

local AimbotEnabled = false
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode[Settings.ToggleKey] then
        AimbotEnabled = not AimbotEnabled
    end
end)

RunService.RenderStepped:Connect(function()
    if not AimbotEnabled then return end
    
    local closestPlayer = nil
    local shortestDistance = Settings.FOV
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if Settings.TeamCheck and player.Team == LocalPlayer.Team then continue end
        
        local character = player.Character
        if not character or not character:FindFirstChild("HumanoidRootPart") then continue end
        
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then continue end
        
        local screenPos, onScreen = Camera:WorldToScreenPoint(character.HumanoidRootPart.Position)
        if not onScreen then continue end
        
        local distance = (Vector2.new(screenPos.X, screenPos.Y) - 
            Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)).Magnitude
        
        if distance < shortestDistance then
            shortestDistance = distance
            closestPlayer = player
        end
    end
    
    if closestPlayer then
        local character = closestPlayer.Character
        local hitPart = character:FindFirstChild(Settings.HitPart) or 
                       character:FindFirstChild("HumanoidRootPart")
        if hitPart then
            local aimPosition = hitPart.Position
            local direction = (aimPosition - Camera.CFrame.Position).Unit
            local smoothedDirection = Camera.CFrame.LookVector:Lerp(direction, Settings.Smoothness)
            Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, 
                Camera.CFrame.Position + smoothedDirection)
        end
    end
end)
