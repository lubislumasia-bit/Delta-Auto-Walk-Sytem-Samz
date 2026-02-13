-- Auto Walk Mount Script for Delta Executor
-- Created by Xyn Technology
-- Version: 2.0 (Latest Delta Compatible)


local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("Auto Walk Mount System", "DarkTheme")


-- Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")


-- Variables
local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")


-- Configuration
local Settings = {
    Enabled = false,
    Speed = 16,
    AutoMount = true,
    MountDistance = 30,
    WalkStyle = "Random",
    AntiAfk = true,
    Notification = true
}


-- Mount Detection
local function FindNearestMount()
    local nearestMount = nil
    local shortestDistance = Settings.MountDistance
    
    for _, v in pairs(workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            local mountHumanoid = v:FindFirstChild("Humanoid")
            if mountHumanoid and mountHumanoid.RigType == Enum.HumanoidRigType.R6 then
                local mountRoot = v:FindFirstChild("HumanoidRootPart") or v:FindFirstChild("Torso")
                if mountRoot then
                    local distance = (RootPart.Position - mountRoot.Position).Magnitude
                    if distance < shortestDistance then
                        nearestMount = v
                        shortestDistance = distance
                    end
                end
            end
        end
    end
    
    return nearestMount
end


-- Auto Mount Function
local function AutoMount()
    if not Settings.AutoMount then return end
    
    local mount = FindNearestMount()
    if mount then
        local mountHumanoid = mount:FindFirstChild("Humanoid")
        if mountHumanoid and mountHumanoid.Sit then
            Character.Humanoid.Sit = true
            wait(0.5)
            
            local args = {
                [1] = mount,
                [2] = "Mount"
            }
            
            game:GetService("ReplicatedStorage"):FindFirstChild("MountEvent"):FireServer(unpack(args))
            
            if Settings.Notification then
                game:GetService("StarterGui"):SetCore("SendNotification", {
                    Title = "Mount System",
                    Text = "Auto-mounted to " .. mount.Name,
                    Duration = 3
                })
            end
        end
    end
end


-- Walk Patterns
local function GetRandomDirection()
    local directions = {
        Vector3.new(1,0,0),
        Vector3.new(-1,0,0),
        Vector3.new(0,0,1),
        Vector3.new(0,0,-1)
    }
    return directions[math.random(1, #directions)]
end


local function GetCirclePosition(radius)
    local angle = math.random() * 2 * math.pi
    return Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
end


-- Movement Handler
local function MoveCharacter()
    if not Settings.Enabled or not Character or not Humanoid then return end
    
    local moveDirection = Vector3.new(0,0,0)
    
    if Settings.WalkStyle == "Random" then
        moveDirection = GetRandomDirection()
    elseif Settings.WalkStyle == "Circle" then
        local targetPos = RootPart.Position + GetCirclePosition(10)
        moveDirection = (targetPos - RootPart.Position).Unit
    elseif Settings.WalkStyle == "Forward" then
        moveDirection = Character.PrimaryPart.CFrame.LookVector
    end
    
    Humanoid:Move(moveDirection, true)
    
    -- Speed control
    Humanoid.WalkSpeed = Settings.Speed
end


-- Anti-AFK System
local function AntiAfk()
    if not Settings.AntiAfk then return end
    
    Player.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
        
        if Settings.Notification then
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Anti-AFK",
                Text = "Prevented AFK kick",
                Duration = 2
            })
        end
    end)
end


-- UI Creation
local MainTab = Window:NewTab("Main")
local MainSection = MainTab:NewSection("Controls")


MainSection:NewToggle("Enable Auto Walk", "Toggle the auto walk system", function(state)
    Settings.Enabled = state
    if Settings.Notification then
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "System",
            Text = state and "Auto Walk Activated" or "Auto Walk Deactivated",
            Duration = 2
        })
    end
end)


MainSection:NewSlider("Walk Speed", "Adjust movement speed", 100, 16, function(speed)
    Settings.Speed = speed
end)


MainSection:NewDropdown("Walk Pattern", "Choose movement pattern", {"Random", "Circle", "Forward"}, function(option)
    Settings.WalkStyle = option
end)


local MountTab = Window:NewTab("Mount")
local MountSection = MountTab:NewSection("Mount Settings")


MountSection:NewToggle("Auto Mount", "Automatically mount nearby creatures", function(state)
    Settings.AutoMount = state
end)


MountSection:NewSlider("Mount Distance", "Distance to detect mounts", 100, 30, function(dist)
    Settings.MountDistance = dist
end)


MountSection:NewButton("Manual Mount", "Mount nearest creature", function()
    AutoMount()
end)


local MiscTab = Window:NewTab("Misc")
local MiscSection = MiscTab:NewSection("Additional Features")


MiscSection:NewToggle("Anti-AFK", "Prevent AFK kick", function(state)
    Settings.AntiAfk = state
    if state then
        AntiAfk()
    end
end)


MiscSection:NewToggle("Notifications", "Toggle notifications", function(state)
    Settings.Notification = state
end)


MiscSection:NewButton("Rejoin Game", "Rejoin current server", function()
    local ts = game:GetService("TeleportService")
    local placeId = game.PlaceId
    ts:Teleport(placeId, Player)
end)


-- Main Loop
RunService.Heartbeat:Connect(function()
    if Settings.Enabled then
        MoveCharacter()
    end
    
    if Settings.AutoMount then
        AutoMount()
    end
end)


-- Character Respawn Handler
Player.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid = newChar:WaitForChild("Humanoid")
    RootPart = newChar:WaitForChild("HumanoidRootPart")
    
    wait(1)
    if Settings.Notification then
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "System",
            Text = "Character respawned - Script reinitialized",
            Duration = 2
        })
    end
end)


-- Initial Setup
AntiAfk()


-- Instructions Display
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "Auto Walk Mount System",
    Text = "Loaded successfully! Use UI to configure.",
    Duration = 5
})


print("✅ Auto Walk Mount System loaded - Delta Executor Ready")
print("📌 Created by Xyn Technology")
print("⚙️ Press RightCtrl to toggle UI")