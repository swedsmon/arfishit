--[[
    Fish It - Auto Fishing Script
    Untuk game Fish It di Roblox
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- Configuration
local Config = {
    AutoFish = true,
    CastPower = 1,        -- Power cast (0-1)
    AutoCast = true,
    AutoMinigame = true,
    CastDelay = 1,
    LoopDelay = 0.1
}

--[[
    Get Fish It remotes
    Path: ReplicatedStorage.Packages._Index.sleitnick_net@0.2.0.net
]]
local function GetRemotes()
    local remotes = {}
    
    -- Fish It specific path
    local success, netFolder = pcall(function()
        return ReplicatedStorage
            :WaitForChild("Packages", 5)
            :WaitForChild("_Index", 5)
            :FindFirstChild("sleitnick_net@0.2.0")
    end)
    
    if success and netFolder then
        local net = netFolder:FindFirstChild("net")
        if net then
            -- RemoteFunctions (RF)
            remotes.ChargeFishingRod = net:FindFirstChild("RF/ChargeFishingRod") 
                or net:FindFirstChild("RF"):FindFirstChild("ChargeFishingRod")
            remotes.RequestMinigame = net:FindFirstChild("RF/RequestFishingMinigameStarted")
                or net:FindFirstChild("RF"):FindFirstChild("RequestFishingMinigameStarted")
            
            -- RemoteEvents (RE)  
            remotes.FishingCompleted = net:FindFirstChild("RE/FishingCompleted")
                or net:FindFirstChild("RE"):FindFirstChild("FishingCompleted")
        end
    end
    
    -- Fallback: Search all remotes
    if not remotes.ChargeFishingRod then
        for _, v in ipairs(ReplicatedStorage:GetDescendants()) do
            if v.Name == "ChargeFishingRod" then
                remotes.ChargeFishingRod = v
            elseif v.Name == "RequestFishingMinigameStarted" then
                remotes.RequestMinigame = v
            elseif v.Name == "FishingCompleted" then
                remotes.FishingCompleted = v
            end
        end
    end
    
    return remotes
end

--[[
    Cast fishing rod with power
]]
local function CastRod(remotes, power)
    power = power or Config.CastPower
    
    if remotes.ChargeFishingRod then
        local success, result = pcall(function()
            if remotes.ChargeFishingRod:IsA("RemoteFunction") then
                return remotes.ChargeFishingRod:InvokeServer(power)
            else
                remotes.ChargeFishingRod:FireServer(power)
                return true
            end
        end)
        
        if success then
            print("[Fish It] Rod cast with power:", power)
            return true
        else
            warn("[Fish It] Cast failed:", result)
        end
    end
    
    return false
end

--[[
    Handle fishing minigame (auto complete)
]]
local function HandleMinigame(remotes)
    if remotes.RequestMinigame then
        local success, result = pcall(function()
            if remotes.RequestMinigame:IsA("RemoteFunction") then
                return remotes.RequestMinigame:InvokeServer()
            else
                remotes.RequestMinigame:FireServer()
                return true
            end
        end)
        
        if success then
            print("[Fish It] Minigame handled")
            return true
        end
    end
    
    return false
end

--[[
    Check if player is currently fishing
]]
local function IsFishing()
    local character = player.Character
    if not character then return false end
    
    -- Check fishing attribute
    if character:GetAttribute("Fishing") or character:GetAttribute("IsFishing") then
        return true
    end
    
    -- Check for fishing tool equipped
    local tool = character:FindFirstChildOfClass("Tool")
    if tool and tool.Name:lower():find("rod") then
        return true
    end
    
    return false
end

--[[
    Check for fishing UI/minigame active
]]
local function IsMinigameActive()
    local playerGui = player:FindFirstChild("PlayerGui")
    if not playerGui then return false end
    
    -- Look for minigame UI
    for _, gui in ipairs(playerGui:GetChildren()) do
        if gui.Name:lower():find("fishing") or gui.Name:lower():find("minigame") then
            if gui:IsA("ScreenGui") and gui.Enabled then
                return true
            end
        end
    end
    
    return false
end

--[[
    Auto fishing loop
]]
local function StartAutoFish()
    local remotes = GetRemotes()
    
    if not remotes.ChargeFishingRod then
        warn("[Fish It] Could not find fishing remotes!")
        warn("[Fish It] Searching in ReplicatedStorage...")
        
        -- Debug: print structure
        for _, v in ipairs(ReplicatedStorage:GetDescendants()) do
            if v:IsA("RemoteFunction") or v:IsA("RemoteEvent") then
                print("Found remote:", v:GetFullName())
            end
        end
        return
    end
    
    print("[Fish It] Auto fishing started!")
    print("[Fish It] Press F to toggle on/off")
    
    while Config.AutoFish do
        -- Cast rod
        if Config.AutoCast and not IsFishing() then
            CastRod(remotes, Config.CastPower)
            task.wait(Config.CastDelay)
        end
        
        -- Handle minigame
        if Config.AutoMinigame and IsMinigameActive() then
            HandleMinigame(remotes)
            task.wait(0.5)
        end
        
        task.wait(Config.LoopDelay)
    end
    
    print("[Fish It] Auto fishing stopped!")
end

--[[
    Stop auto fishing
]]
local function StopAutoFish()
    Config.AutoFish = false
end

--[[
    Toggle auto fishing
]]
local function Toggle()
    Config.AutoFish = not Config.AutoFish
    
    if Config.AutoFish then
        task.spawn(StartAutoFish)
    end
    
    print("[Fish It] Auto fishing:", Config.AutoFish and "ON" or "OFF")
end

-- Keybind: Press F to toggle
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.F then
        Toggle()
    end
end)

-- Auto start
task.spawn(StartAutoFish)

-- Return module for external control
return {
    Start = StartAutoFish,
    Stop = StopAutoFish,
    Toggle = Toggle,
    Config = Config,
    Cast = function(power) 
        CastRod(GetRemotes(), power) 
    end
}
