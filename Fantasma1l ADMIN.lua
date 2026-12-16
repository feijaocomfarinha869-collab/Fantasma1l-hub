-- Ghost Hub Admin

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local SoundService = game:GetService("SoundService")
local InsertService = game:GetService("InsertService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local HubRuntime = PlayerGui:FindFirstChild("GhostHubRuntime")
if not HubRuntime then
    warn("[Ghost Hub Admin] Execute primeiro Ghost Hub Normal.")
    return
end

pcall(function()
    local old = CoreGui:FindFirstChild("GhostHubAdmin")
    if old then
        old:Destroy()
    end
end)

local COMMAND_WHITELIST = {
    ["fantasma1l40"] = true,
    ["darkadm_ofc"] = true,
}

local function isWhitelisted(player)
    if not player then return false end
    return COMMAND_WHITELIST[player.Name:lower()] == true
end

local HasAdminAccess = isWhitelisted(LocalPlayer)
local PanelActive = HubRuntime.Parent == PlayerGui

local WindUI
local Version = "1.4.0"

local success, result = pcall(function()
    local url = "https://github.com/Footagesus/WindUI/releases/download/" .. Version .. "/main.lua"
    local source = game:HttpGet(url, true)
    local loader = loadstring(source)
    if not loader then
        error("Falha ao preparar o carregador da WindUI.")
    end
    return loader()
end)

if success and result then
    WindUI = result
else
    warn("[Ghost Hub Admin] Nao foi possivel carregar a WindUI:", result)
    return
end

local function notifyAccessDenied()
    pcall(function()
        if WindUI and WindUI.Notify then
            WindUI:Notify({
                Title = "Acesso Negado",
                Content = "Apenas usuarios da whitelist podem usar os comandos.",
                Duration = 3
            })
        end
    end)
    warn("[Ghost Hub Admin] Apenas usuarios da whitelist podem usar os comandos.")
end

local function notifyDomain(title, content)
    pcall(function()
        if WindUI and WindUI.Notify then
            WindUI:Notify({
                Title = title,
                Content = content,
                Duration = 4
            })
        end
    end)
end

local Window = nil

local function getPlayersList()
    local list = {}
    for _, player in ipairs(Players:GetPlayers()) do
        table.insert(list, player.Name)
    end
    table.sort(list)
    return list
end

local registeredDropdowns = {}

local function registerDropdown(dropdown)
    table.insert(registeredDropdowns, dropdown)
end

local function updateAllDropdowns()
    local list = getPlayersList()
    for _, dropdown in ipairs(registeredDropdowns) do
        if dropdown then
            pcall(function()
                if dropdown.Refresh then
                    dropdown:Refresh(list)
                elseif dropdown.SetValues then
                    dropdown:SetValues(list)
                elseif dropdown.Set then
                    dropdown:Set(list)
                elseif dropdown.UpdateValues then
                    dropdown:UpdateValues(list)
                end
            end)
        end
    end
end

task.spawn(function()
    while task.wait(20) do
        updateAllDropdowns()
    end
end)

local TargetName = LocalPlayer.Name
local originalMovement = nil
local CASTIGO_PLAYERS = {}
local JAILED_PLAYERS = {}
local loopSitActive = false
local loopSitThread = nil
local loopKillActive = false
local loopKillThread = nil
local isTeleportingBackrooms = false
local previousBackroomsCFrame = nil

local function sendChatMessage(msg)
    pcall(function()
        if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            local channels = TextChatService:FindFirstChild("TextChannels")
            local general = channels and channels:FindFirstChild("RBXGeneral")
            if general then
                general:SendAsync(msg)
                return
            end
        end
        local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        local sayReq = chatEvents and chatEvents:FindFirstChild("SayMessageRequest")
        if sayReq then
            sayReq:FireServer(msg, "All")
        end
    end)
end

local function SendSlashCommand(command, targetName)
    local msg = "/" .. tostring(command)
    if targetName and targetName ~= "" then
        msg = msg .. " " .. tostring(targetName)
    end
    sendChatMessage(msg)
end

local function getLocalHumanoid()
    local character = LocalPlayer.Character
    if not character then return nil end
    return character:FindFirstChildOfClass("Humanoid")
end

local function getLocalRoot()
    local character = LocalPlayer.Character
    if not character then return nil end
    return character:FindFirstChild("HumanoidRootPart")
end

local function hasSelectedTarget()
    return TargetName ~= nil and TargetName ~= ""
end

local function resetLocalPlayer()
    local humanoid = getLocalHumanoid()
    if humanoid then
        humanoid.Health = 0
    end
end

local function kickLocalPlayer()
    pcall(function()
        LocalPlayer:Kick("Voce foi removido pelo Ghost Hub Admin.")
    end)
end

local function flingLocalPlayer()
    local hrp = getLocalRoot()
    if not hrp then return end
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.Velocity = Vector3.new(0, 1000, 0)
    bv.Parent = hrp
    Debris:AddItem(bv, 1)
end

local function bringToSender(senderName)
    local sender = Players:FindFirstChild(senderName)
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local senderChar = sender and sender.Character
    local senderRoot = senderChar and senderChar:FindFirstChild("HumanoidRootPart")
    if myRoot and senderRoot then
        myRoot.CFrame = senderRoot.CFrame * CFrame.new(0, 0, 3)
    end
end

local function killPlusPlayer(targetPlayer)
    local tp = targetPlayer or LocalPlayer
    local character = tp and tp.Character
    local targetHrp = character and character:FindFirstChild("HumanoidRootPart")
    if not targetHrp then
        warn("[Ghost Hub Admin] Personagem nao encontrado para o killPlus.")
        return
    end

    local targetPos = targetHrp.Position
    local parts = {}
    for i = 1, 5 do
        local part = Instance.new("Part")
        part.Name = "GhosthubKillPlusPart_" .. tp.Name .. "_" .. i
        part.Size = Vector3.new(2, 2, 2)
        part.Position = targetPos + Vector3.new(math.random(-10, 10), -5, math.random(-10, 10))
        part.Anchored = true
        part.CanCollide = true
        part.Material = Enum.Material.Neon
        part.Color = Color3.fromRGB(255, 0, 0)
        part.Parent = workspace
        Debris:AddItem(part, 5)
        table.insert(parts, part)
    end

    local speed = 50
    for _, part in ipairs(parts) do
        local distance = (targetPos - part.Position).Magnitude
        local duration = math.max(distance / speed, 0.05)
        local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
        local tween = TweenService:Create(part, tweenInfo, {
            Position = targetPos + Vector3.new(0, 1, 0)
        })
        part.Anchored = false
        tween:Play()

        part.Touched:Connect(function(hit)
            if tp.Character and hit:IsDescendantOf(tp.Character) and targetHrp.Parent then
                local bodyVelocity = Instance.new("BodyVelocity")
                bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                bodyVelocity.Velocity = Vector3.new(math.random(-50, 50), 100, math.random(-50, 50))
                bodyVelocity.Parent = targetHrp
                Debris:AddItem(bodyVelocity, 0.5)
            end
        end)
    end
end

local function startLoopKill()
    if loopKillActive then return end
    loopKillActive = true
    loopKillThread = task.spawn(function()
        while loopKillActive and PanelActive do
            resetLocalPlayer()
            task.wait(0.35)
        end
        loopKillActive = false
        loopKillThread = nil
    end)
end

local function stopLoopKill()
    loopKillActive = false
    if loopKillThread then
        pcall(function() task.cancel(loopKillThread) end)
        loopKillThread = nil
    end
end

local function sitLocalPlayer()
    local humanoid = getLocalHumanoid()
    if humanoid then
        humanoid.Sit = true
    end
end

local function startLoopSit()
    if loopSitActive then return end
    loopSitActive = true
    loopSitThread = task.spawn(function()
        while loopSitActive and PanelActive do
            local humanoid = getLocalHumanoid()
            if humanoid then
                humanoid.Sit = true
            end
            task.wait(0.2)
        end
        loopSitActive = false
        loopSitThread = nil
    end)
end

local function stopLoopSit()
    loopSitActive = false
    if loopSitThread then
        pcall(function() task.cancel(loopSitThread) end)
        loopSitThread = nil
    end
    local humanoid = getLocalHumanoid()
    if humanoid then
        humanoid.Sit = false
    end
end

local function runVerifyCheck()
    local code = math.random(1000, 9999)
    sendChatMessage("Ghost" .. tostring(code))
end

local function freezeLocalPlayer()
    local humanoid = getLocalHumanoid()
    if not humanoid then
        warn("[Ghost Hub Admin] Personagem nao encontrado.")
        return
    end
    if not originalMovement then
        originalMovement = {
            WalkSpeed = humanoid.WalkSpeed,
            JumpPower = humanoid.JumpPower,
            JumpHeight = humanoid.JumpHeight,
            UseJumpPower = humanoid.UseJumpPower
        }
    end
    humanoid.WalkSpeed = 0
    humanoid.JumpPower = 0
    humanoid.JumpHeight = 0
end

local function unfreezeLocalPlayer()
    local humanoid = getLocalHumanoid()
    if not humanoid then
        warn("[Ghost Hub Admin] Personagem nao encontrado.")
        return
    end
    if originalMovement then
        humanoid.UseJumpPower = originalMovement.UseJumpPower
        humanoid.WalkSpeed = originalMovement.WalkSpeed
        humanoid.JumpPower = originalMovement.JumpPower
        humanoid.JumpHeight = originalMovement.JumpHeight
        originalMovement = nil
    else
        humanoid.WalkSpeed = 16
        humanoid.JumpPower = 50
        humanoid.JumpHeight = 7.2
    end
end

local function CreateAndManageJail(player)
    if not player or not player.Character then return false end
    local e = workspace:FindFirstChild("Jail_" .. player.Name)
    if e then e:Destroy() end
    if JAILED_PLAYERS[player.Name] and JAILED_PLAYERS[player.Name].loop then
        task.cancel(JAILED_PLAYERS[player.Name].loop)
    end
    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
    local hum = player.Character:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return false end

    local m = Instance.new("Model", workspace)
    m.Name = "Jail_" .. player.Name
    local s = 8
    local p = hrp.Position
    local t = {
        Base  = Instance.new("Part", m),
        Roof  = Instance.new("Part", m),
        Wall1 = Instance.new("Part", m),
        Wall2 = Instance.new("Part", m),
        Wall3 = Instance.new("Part", m),
        Wall4 = Instance.new("Part", m)
    }

    t.Base.Size = Vector3.new(s, 0.5, s)
    t.Base.Position = p - Vector3.new(0, hum.HipHeight + 0.25, 0)
    t.Roof.Size = Vector3.new(s, 0.5, s)
    t.Roof.Position = t.Base.Position + Vector3.new(0, s, 0)
    t.Wall1.Size = Vector3.new(0.5, s, s)
    t.Wall1.Position = t.Base.Position + Vector3.new(s / 2, s / 2, 0)
    t.Wall2.Size = Vector3.new(0.5, s, s)
    t.Wall2.Position = t.Base.Position - Vector3.new(s / 2, -s / 2, 0)
    t.Wall3.Size = Vector3.new(s, s, 0.5)
    t.Wall3.Position = t.Base.Position + Vector3.new(0, s / 2, s / 2)
    t.Wall4.Size = Vector3.new(s, s, 0.5)
    t.Wall4.Position = t.Base.Position - Vector3.new(0, -s / 2, s / 2)

    for _, v in pairs(t) do
        v.Anchored = true
        v.CanCollide = true
        v.Material = Enum.Material.Neon
        v.Color = Color3.fromRGB(0, 0, 0)
        v.Transparency = 0.6
    end

    local l = task.spawn(function()
        local c = t.Base.Position + Vector3.new(0, hum.HipHeight, 0)
        while JAILED_PLAYERS[player.Name] and player.Parent and player.Character and player.Character.Parent do
            if player == LocalPlayer then
                local h = player.Character:FindFirstChild("HumanoidRootPart")
                if h and (h.Position - c).Magnitude > (s / 2) - 1 then
                    h.CFrame = CFrame.new(c)
                end
            end
            task.wait(0.1)
        end
    end)

    JAILED_PLAYERS[player.Name] = { loop = l }
    return true
end

local function RemoveJail(player)
    if not player then return false end
    local w = workspace:FindFirstChild("Jail_" .. player.Name)
    if w then w:Destroy() end
    if not JAILED_PLAYERS[player.Name] then return false end
    local d = JAILED_PLAYERS[player.Name]
    if d.loop then task.cancel(d.loop) end
    JAILED_PLAYERS[player.Name] = nil
    return true
end

local function CastigoPlayer(targetPlayer)
    if not targetPlayer or not targetPlayer.Character then return false end

    if CASTIGO_PLAYERS[targetPlayer.Name] then
        local cd = CASTIGO_PLAYERS[targetPlayer.Name]
        if cd.jailModel and cd.jailModel.Parent then cd.jailModel:Destroy() end
        if cd.loop then task.cancel(cd.loop) end
    end

    local hrp = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    local originalPosition = hrp.Position
    CASTIGO_PLAYERS[targetPlayer.Name] = { originalPosition = originalPosition, jailModel = nil, loop = nil }

    local castigoPosition = Vector3.new(1159, 1727, 421)
    local jailSize = 12

    local jailModel = Instance.new("Model", workspace)
    jailModel.Name = "Castigo_" .. targetPlayer.Name

    local parts = {
        Base  = Instance.new("Part", jailModel),
        Roof  = Instance.new("Part", jailModel),
        Wall1 = Instance.new("Part", jailModel),
        Wall2 = Instance.new("Part", jailModel),
        Wall3 = Instance.new("Part", jailModel),
        Wall4 = Instance.new("Part", jailModel)
    }

    parts.Base.Size = Vector3.new(jailSize, 0.5, jailSize)
    parts.Base.Position = castigoPosition - Vector3.new(0, 3, 0)
    parts.Base.Anchored = true; parts.Base.CanCollide = true

    parts.Roof.Size = Vector3.new(jailSize, 0.5, jailSize)
    parts.Roof.Position = parts.Base.Position + Vector3.new(0, jailSize, 0)
    parts.Roof.Anchored = true; parts.Roof.CanCollide = true

    local wallConfigs = {
        { size = Vector3.new(0.5, jailSize, jailSize), position = parts.Base.Position + Vector3.new( jailSize/2, jailSize/2, 0) },
        { size = Vector3.new(0.5, jailSize, jailSize), position = parts.Base.Position + Vector3.new(-jailSize/2, jailSize/2, 0) },
        { size = Vector3.new(jailSize, jailSize, 0.5), position = parts.Base.Position + Vector3.new(0, jailSize/2,  jailSize/2) },
        { size = Vector3.new(jailSize, jailSize, 0.5), position = parts.Base.Position + Vector3.new(0, jailSize/2, -jailSize/2) }
    }

    for i, config in ipairs(wallConfigs) do
        local wall = parts["Wall" .. i]
        wall.Size = config.size; wall.Position = config.position
        wall.Anchored = true; wall.CanCollide = true
    end

    local imageId = "rbxassetid://7409940017"
    for _, part in pairs(parts) do
        for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Top, Enum.NormalId.Bottom }) do
            local decal = Instance.new("Decal", part)
            decal.Face = face
            decal.Texture = imageId
            decal.Transparency = 0.1
        end
        part.Material = Enum.Material.Plastic
        part.Color = Color3.fromRGB(255, 255, 255)
    end

    local centerPosition = parts.Base.Position + Vector3.new(0, jailSize/2, 0)
    hrp.CFrame = CFrame.new(centerPosition)

    local monitorLoop = task.spawn(function()
        local center = parts.Base.Position + Vector3.new(0, jailSize/2, 0)
        while CASTIGO_PLAYERS[targetPlayer.Name] and targetPlayer.Parent and targetPlayer.Character and targetPlayer.Character.Parent do
            local currentHrp = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
            if currentHrp and (currentHrp.Position - center).Magnitude > (jailSize/2) - 1 then
                currentHrp.CFrame = CFrame.new(center)
            end
            task.wait(0.2)
        end
    end)

    CASTIGO_PLAYERS[targetPlayer.Name].jailModel = jailModel
    CASTIGO_PLAYERS[targetPlayer.Name].loop = monitorLoop
    return true
end

local function DescastigoPlayer(targetPlayer)
    if not targetPlayer or not CASTIGO_PLAYERS[targetPlayer.Name] then return false end
    local cd = CASTIGO_PLAYERS[targetPlayer.Name]
    if cd.jailModel and cd.jailModel.Parent then cd.jailModel:Destroy() end
    if cd.loop then task.cancel(cd.loop) end
    if targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
        targetPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(cd.originalPosition)
    end
    CASTIGO_PLAYERS[targetPlayer.Name] = nil
    return true
end

local function backrooms()
    if isTeleportingBackrooms then return end
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then
        warn("[Ghost Hub Admin] Personagem nao encontrado.")
        return
    end

    isTeleportingBackrooms = true
    previousBackroomsCFrame = root.CFrame

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "GhostHubBackroomsTransition"
    screenGui.DisplayOrder = 9999
    screenGui.IgnoreGuiInset = true
    screenGui.ResetOnSpawn = false
    screenGui.Parent = PlayerGui

    local blackFrame = Instance.new("Frame")
    blackFrame.Size = UDim2.fromScale(1, 1)
    blackFrame.BackgroundColor3 = Color3.new(0, 0, 0)
    blackFrame.BackgroundTransparency = 1
    blackFrame.BorderSizePixel = 0
    blackFrame.Parent = screenGui

    TweenService:Create(blackFrame, TweenInfo.new(0.5), {
        BackgroundTransparency = 0
    }):Play()
    task.wait(2)

    local mapId = 10581711055
    local existingMap = workspace:FindFirstChild("GhosthubBackroomsMap")
    if not existingMap then
        local loaded, map = pcall(function()
            return game:GetObjects("rbxassetid://" .. mapId)[1]
        end)
        if loaded and map then
            map.Name = "GhosthubBackroomsMap"
            map.Parent = workspace
            if map:IsA("Model") then
                map.PrimaryPart = map.PrimaryPart or map:FindFirstChildWhichIsA("BasePart", true)
                if map.PrimaryPart then
                    map:SetPrimaryPartCFrame(CFrame.new(0, 10000, 0))
                end
            elseif map:IsA("BasePart") then
                map.CFrame = CFrame.new(0, 10000, 0)
            end
        else
            warn("[Ghost Hub Admin] Nao foi possivel carregar o mapa Backrooms.")
            screenGui:Destroy()
            isTeleportingBackrooms = false
            return
        end
    end

    character = LocalPlayer.Character
    root = character and character:FindFirstChild("HumanoidRootPart")
    if root then
        character:MoveTo(Vector3.new(59, 9996, 19))
    end

    TweenService:Create(blackFrame, TweenInfo.new(0.5), {
        BackgroundTransparency = 1
    }):Play()
    task.wait(0.6)
    screenGui:Destroy()
    isTeleportingBackrooms = false
end

local function unbackrooms()
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    local screenGui
    local blackFrame

    if PlayerGui then
        screenGui = Instance.new("ScreenGui")
        screenGui.Name = "GhosthubUnbackroomsTransition"
        screenGui.DisplayOrder = 9999
        screenGui.IgnoreGuiInset = true
        screenGui.ResetOnSpawn = false
        screenGui.Parent = PlayerGui

        blackFrame = Instance.new("Frame")
        blackFrame.Size = UDim2.fromScale(1, 1)
        blackFrame.BackgroundColor3 = Color3.new(0, 0, 0)
        blackFrame.BackgroundTransparency = 1
        blackFrame.BorderSizePixel = 0
        blackFrame.Parent = screenGui

        TweenService:Create(blackFrame, TweenInfo.new(0.4), {
            BackgroundTransparency = 0
        }):Play()
        task.wait(0.5)
    end

    local existingMap = workspace:FindFirstChild("GhosthubBackroomsMap")
    if existingMap then
        pcall(function() existingMap:Destroy() end)
    end

    if root then
        if previousBackroomsCFrame then
            root.CFrame = previousBackroomsCFrame
            previousBackroomsCFrame = nil
        else
            character:MoveTo(Vector3.new(0, 5, 0))
        end
    end

    if screenGui and blackFrame then
        TweenService:Create(blackFrame, TweenInfo.new(0.4), {
            BackgroundTransparency = 1
        }):Play()
        task.wait(0.5)
        screenGui:Destroy()
    end
end

local commandMap = {
    ["KILL"] = "KILL",
    ["KILLPLUS"] = "KILLPLUS",
    ["LOOPKILL"] = "LOOPKILL",
    ["UNLOOPKILL"] = "UNLOOPKILL",
    ["SIT"] = "SIT",
    ["LOOPSIT"] = "LOOPSIT",
    ["UNLOOPSIT"] = "UNLOOPSIT",
    ["VERIFIQUE"] = "VERIFIQUE",
    ["FREEZE"] = "FREEZE",
    ["UNFREEZE"] = "UNFREEZE",
    ["BRING"] = "BRING",
    ["JAIL"] = "JAIL",
    ["UNJAIL"] = "UNJAIL",
    ["CASTIGO"] = "CASTIGO",
    ["UNCASTIGO"] = "UNCASTIGO",
    ["DESCASTIGO"] = "DESCASTIGO",
    ["KICK"] = "KICK",
    ["FLING"] = "FLING",
    ["BACKROOMS"] = "BACKROOMS",
    ["UNBACKROOMS"] = "UNBACKROOMS",
}

LocalPlayer.Chatted:Connect(function(message)
    local raw = tostring(message or ""):gsub("^/", "")
    local args = string.split(raw, " ")
    local cmdKey = string.upper(args[1] or "")
    local cmd = commandMap[cmdKey]
    if not cmd then return end

    local targetStr = args[2]
    local resolvedTarget = LocalPlayer.Name
    if targetStr and targetStr ~= "" then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Name:lower() == targetStr:lower() or plr.DisplayName:lower() == targetStr:lower() then
                resolvedTarget = plr.Name
                break
            end
        end
    end

    local targetPlayer = Players:FindFirstChild(resolvedTarget)
    if targetPlayer ~= LocalPlayer then return end

    if cmd == "KILL" then
        resetLocalPlayer()
    elseif cmd == "KILLPLUS" then
        killPlusPlayer(LocalPlayer)
    elseif cmd == "LOOPKILL" then
        startLoopKill()
    elseif cmd == "UNLOOPKILL" then
        stopLoopKill()
    elseif cmd == "SIT" then
        sitLocalPlayer()
    elseif cmd == "LOOPSIT" then
        startLoopSit()
    elseif cmd == "UNLOOPSIT" then
        stopLoopSit()
    elseif cmd == "VERIFIQUE" then
        runVerifyCheck()
    elseif cmd == "FREEZE" then
        freezeLocalPlayer()
    elseif cmd == "UNFREEZE" then
        unfreezeLocalPlayer()
    elseif cmd == "BRING" then
        bringToSender(message:match("^/bring%s+(%S+)") or "")
    elseif cmd == "JAIL" then
        CreateAndManageJail(LocalPlayer)
    elseif cmd == "UNJAIL" then
        RemoveJail(LocalPlayer)
    elseif cmd == "CASTIGO" then
        CastigoPlayer(LocalPlayer)
    elseif cmd == "UNCASTIGO" or cmd == "DESCASTIGO" then
        DescastigoPlayer(LocalPlayer)
    elseif cmd == "KICK" then
        kickLocalPlayer()
    elseif cmd == "FLING" then
        flingLocalPlayer()
    elseif cmd == "BACKROOMS" then
        task.spawn(backrooms)
    elseif cmd == "UNBACKROOMS" then
        task.spawn(unbackrooms)
    end
end)

if not HasAdminAccess then
    warn("[Ghost Hub Admin] Interface ocultada: usuario fora da whitelist.")
    return
end

Window = WindUI:CreateWindow({
    Title = "Ghost HUB | ADMIN",
    Icon = "shield",
    Author = "By Fantasma1l",
    Folder = "GhostHubAdmin",
    Size = UDim2.fromOffset(300, 300),
    Transparent = true,
    Theme = "Dark",
    Resizable = true,
    SideBarWidth = 175,
    HideSearchBar = false,
    ScrollBarEnabled = true,
    User = {
        Enabled = true,
        Anonymous = false,
        Callback = function() end
    }
})
WindUI:SetTheme("Dark")

task.spawn(function()
    task.wait(0.6)

    local roots = {}
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and h then table.insert(roots, h) end
    end
    table.insert(roots, CoreGui)
    if PlayerGui then table.insert(roots, PlayerGui) end

    local marks = {}
    for _, root in ipairs(roots) do
        for _, d in ipairs(root:GetDescendants()) do
            if (d:IsA("TextLabel") or d:IsA("TextButton")) and (
                tostring(d.Text):find("Ghost HUB", 1, true) or
                tostring(d.Text):find("By Fantasma1l", 1, true)
            ) then
                table.insert(marks, d)
            end
        end
    end
    if #marks == 0 then return end

    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1000, 600)
    local frame

    for _, mark in ipairs(marks) do
        local cur = mark.Parent
        while cur and not cur:IsA("ScreenGui") and cur ~= CoreGui do
            if cur:IsA("Frame") or cur:IsA("CanvasGroup") then
                local s = cur.AbsoluteSize
                if s.X >= 220 and s.Y >= 180 and s.X < vp.X * 0.95 and s.Y < vp.Y * 0.95 then
                    frame = cur
                end
            end
            cur = cur.Parent
        end
        if frame then break end
    end
    if not frame then return end

    local old = frame:FindFirstChild("FundoGhostAdmin", true)
    if old then old:Destroy() end

    if getgenv().GhostAdminBgConn then
        pcall(function() getgenv().GhostAdminBgConn:Disconnect() end)
        getgenv().GhostAdminBgConn = nil
    end

    local bg = Instance.new("ImageLabel")
    bg.Name = "FundoGhostAdmin"
    bg.Size = UDim2.fromScale(1, 1)
    bg.Position = UDim2.fromScale(0, 0)
    bg.BackgroundTransparency = 1
    bg.BorderSizePixel = 0
    bg.Image = "rbxassetid://106727648293359"
    bg.ScaleType = Enum.ScaleType.Crop
    bg.ImageTransparency = 0.25
    bg.ZIndex = 1
    bg.Parent = frame

    local corner = Instance.new("UICorner")
    local fc = frame:FindFirstChildOfClass("UICorner")
    corner.CornerRadius = fc and fc.CornerRadius or UDim.new(0, 12)
    corner.Parent = bg

    local function lift(d)
        if d ~= bg and (d:IsA("GuiObject") or d:IsA("CanvasGroup")) and d.ZIndex < 2 then
            d.ZIndex = 2
        end
    end

    for _, d in ipairs(frame:GetDescendants()) do
        lift(d)
    end

    getgenv().GhostAdminBgConn = frame.DescendantAdded:Connect(lift)
end)

task.spawn(function()
    local appliedTitles = {}
    local appliedAuthors = {}
    local appliedIcons = {}
    local appliedBg = {}
    local appliedGrad = {}
    local appliedStroke = {}

    local GRAY_ACCENT = Color3.fromRGB(175, 175, 180)
    local GRAY_BG_MIN, GRAY_BG_MAX = 0.13, 0.26

    local function isInsideWindUI(inst)
        local cur = inst
        while cur and cur ~= game do
            local n = tostring(cur.Name or ""):lower()
            if n:find("windui", 1, true) or n:find("ghosthubadmin", 1, true) then
                return true
            end
            cur = cur.Parent
        end
        return false
    end

    local function applyTitleGradient(titleLabel)
        if not titleLabel or appliedTitles[titleLabel] then return end
        local labelText = tostring(titleLabel.Text or ""):upper()
        if not (labelText:find("GHOST HUB", 1, true) and labelText:find("ADMIN", 1, true)) then
            return
        end
        appliedTitles[titleLabel] = true
        titleLabel.RichText = false
        titleLabel.TextColor3 = Color3.new(1, 1, 1)

        local oldGradient = titleLabel:FindFirstChild("GhostAdminTitleGradient")
        if oldGradient then oldGradient:Destroy() end

        local gradient = Instance.new("UIGradient")
        gradient.Name = "GhostAdminTitleGradient"
        gradient.Rotation = 0
        gradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 70, 75)),
            ColorSequenceKeypoint.new(0.22, Color3.fromRGB(120, 120, 126)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(215, 215, 220)),
            ColorSequenceKeypoint.new(0.78, Color3.fromRGB(120, 120, 126)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(70, 70, 75))
        })
        gradient.Parent = titleLabel

        task.spawn(function()
            while titleLabel.Parent and gradient.Parent do
                gradient.Offset = Vector2.new(-1, 0)
                local tween = TweenService:Create(gradient, TweenInfo.new(2.4, Enum.EasingStyle.Linear), {
                    Offset = Vector2.new(1, 0)
                })
                tween:Play()
                tween.Completed:Wait()
            end
        end)
    end

    local function toGray(c)
        local _, _, v = c:ToHSV()
        local g = math.clamp(v * 0.9 + 0.06, GRAY_BG_MIN, GRAY_BG_MAX)
        return Color3.new(g, g, g)
    end

    local function lockProperty(object, prop, value)
        object:GetPropertyChangedSignal(prop):Connect(function()
            if object[prop] ~= value then
                object[prop] = value
            end
        end)
    end

    local function applyGrayBackground(object)
        if appliedBg[object] then return end
        if not (object:IsA("Frame") or object:IsA("ScrollingFrame") or object:IsA("CanvasGroup")) then return end
        if not isInsideWindUI(object) then return end
        if object.BackgroundTransparency >= 0.95 then return end
        local sz = object.AbsoluteSize
        if sz.X < 60 or sz.Y < 20 then return end
        local _, _, v = object.BackgroundColor3:ToHSV()
        if v > 0.45 then return end
        appliedBg[object] = true
        local gray = toGray(object.BackgroundColor3)
        object.BackgroundColor3 = gray
        lockProperty(object, "BackgroundColor3", gray)
    end

    local function applyGrayDecor(object)
        if object:IsA("UIGradient") and not appliedGrad[object] and object.Name ~= "GhostAdminTitleGradient"
            and isInsideWindUI(object) then
            appliedGrad[object] = true
            local kps = {}
            for _, k in ipairs(object.Color.Keypoints) do
                local _, _, v = k.Value:ToHSV()
                table.insert(kps, ColorSequenceKeypoint.new(k.Time, Color3.new(v, v, v)))
            end
            if #kps >= 2 then object.Color = ColorSequence.new(kps) end
        elseif object:IsA("UIStroke") and not appliedStroke[object] and isInsideWindUI(object) then
            appliedStroke[object] = true
            object.Color = GRAY_ACCENT
            lockProperty(object, "Color", GRAY_ACCENT)
        end
    end

    local function applyGrayAuthorAndIcons(object)
        if object:IsA("TextLabel") or object:IsA("TextButton") then
            if not appliedAuthors[object] then
                local raw = tostring(object.Text or "")
                local lower = raw:lower()
                if lower:find("by fantasma1l", 1, true) or lower == "fantasma1l" then
                    appliedAuthors[object] = true
                    object.TextColor3 = GRAY_ACCENT
                    lockProperty(object, "TextColor3", GRAY_ACCENT)
                end
            end
        elseif object:IsA("ImageLabel") or object:IsA("ImageButton") then
            if not appliedIcons[object] and isInsideWindUI(object) then
                local img = tostring(object.Image or "")
                local sz = object.AbsoluteSize
                local isSmallIcon = (sz.X > 0 and sz.X <= 42 and sz.Y > 0 and sz.Y <= 42)
                    or tostring(object.Name):lower():find("icon", 1, true) ~= nil
                if img ~= "" and isSmallIcon then
                    appliedIcons[object] = true
                    object.ImageColor3 = GRAY_ACCENT
                    lockProperty(object, "ImageColor3", GRAY_ACCENT)
                end
            end
        end
    end

    local containers = {CoreGui, PlayerGui}
    if gethui then
        pcall(function() table.insert(containers, gethui()) end)
    end

    for _ = 1, 80 do
        for _, container in ipairs(containers) do
            for _, object in ipairs(container:GetDescendants()) do
                if object:IsA("TextLabel") or object:IsA("TextButton") then
                    applyTitleGradient(object)
                end
                applyGrayAuthorAndIcons(object)
                applyGrayBackground(object)
                applyGrayDecor(object)
            end
        end
        task.wait(0.25)
    end
end)

local TabComandos = Window:Tab({
    Title = "Comandos",
    Icon = "terminal"
})

Window:SelectTab(1)

local Dropdown = TabComandos:Dropdown({
    Title = "Selecionar Jogador",
    Values = getPlayersList(),
    Value = LocalPlayer.Name,
    Multi = false,
    AllowNone = true,
    Callback = function(option)
        TargetName = option or ""
    end
})

registerDropdown(Dropdown)

TabComandos:Section({
    Title = "Administracao",
    TextXAlignment = "Left",
    TextSize = 17
})

local function cmdButton(title, desc, cmd)
    TabComandos:Button({
        Title = title,
        Desc = desc,
        Callback = function()
            if not isWhitelisted(LocalPlayer) then
                notifyAccessDenied()
                return
            end
            if hasSelectedTarget() then
                SendSlashCommand(cmd, TargetName)
            end
        end
    })
end

cmdButton("/Kill", "Mata o jogador selecionado", "kill")
cmdButton("/KillPlus", "Mata e arremessa o jogador selecionado com blocos", "killplus")
cmdButton("/LoopKill", "Mata o jogador selecionado em loop", "loopkill")
cmdButton("/UnloopKill", "Desativa o LoopKill", "unloopkill")
cmdButton("/Sit", "Faz o jogador selecionado sentar", "sit")
cmdButton("/LoopSit", "Mantem o jogador selecionado sentado em loop", "loopsit")
cmdButton("/UnloopSit", "Desativa o LoopSit", "unloopsit")
cmdButton("/Verifique", "Verifica quem esta usando o Ghost Hub", "verifique")
cmdButton("/Freeze", "Freeze no jogador selecionado", "freeze")
cmdButton("/Unfreeze", "Remove o Freeze", "unfreeze")
cmdButton("/Bring", "Traz o jogador selecionado ate voce", "bring")
cmdButton("/Jail", "Prende o jogador selecionado", "jail")
cmdButton("/Unjail", "Remove a Jail", "unjail")
cmdButton("/Fling", "Arremessa o jogador selecionado", "fling")
cmdButton("/Castigo", "Manda o jogador selecionado para o castigo", "castigo")
cmdButton("/Uncastigo", "Remove o jogador selecionado do castigo", "uncastigo")
cmdButton("/Kick", "Remove o jogador selecionado da sessao", "kick")

task.delay(1, updateAllDropdowns)

print("Ghost Hub Admin Carregado.")
