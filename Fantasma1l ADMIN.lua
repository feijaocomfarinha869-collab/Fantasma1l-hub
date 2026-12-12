
local success, errorMessage = pcall(function()
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

    local HubRuntime = PlayerGui:FindFirstChild("NightHubRuntime")

    -- O Admin e um modulo do Fantasma1l Hub normal: sem o marcador ativo, ele nao inicia sozinho.
    if not HubRuntime or HubRuntime:GetAttribute("Active") ~= true then
        warn("[Fantasma1l Hub] Execute primeiro o Fantasma1l Hub normal.")
        return
    end

    -- Mesmo carregador WindUI usado pelo KitK4t Hub Admin (versão 1.4.0).
    local WindUIVersion = "1.4.0"
    local WindUISource = game:HttpGet(
        "https://github.com/Footagesus/WindUI/releases/download/" .. WindUIVersion .. "/main.lua",
        true
    )
    local WindUILoader = loadstring(WindUISource)
    if not WindUILoader then
        error("Não foi possível compilar a WindUI 1.4.0")
    end
    local WindUI = WindUILoader()
    if not WindUI then
        error("A WindUI 1.4.0 não retornou a biblioteca")
    end
    local TextChatService = game:GetService("TextChatService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Lighting = game:GetService("Lighting")
    local CoreGui = game:GetService("CoreGui")
    local UserInputService = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local TweenService = game:GetService("TweenService")
    local Debris = game:GetService("Debris")
    local Workspace = game:GetService("Workspace")
    local PathfindingService = game:GetService("PathfindingService")
    local TeleportService = game:GetService("TeleportService")
    local StarterGui = game:GetService("StarterGui")

    local Window


    local SelectedTarget = LocalPlayer.Name
    local SelectedEffectTarget = LocalPlayer.Name
    local TextToSay = ""
    local CustomRPName = ""
    local CustomRPBio = ""
    local KickCustomReason = "Você foi expulso por esta experiência ou seus moderadores."
    local LaggingActive = false
    local TagsEnabled = true
    local SendNetworkCommand -- declaração antecipada para callbacks criados antes da função

    local AdminAvatarRemotes = ReplicatedStorage:FindFirstChild("Remotes")
    local AdminAvatarWearRemote = AdminAvatarRemotes and AdminAvatarRemotes:FindFirstChild("Wear")
    local ADMIN_GONER_IDS = {
        11274394350, 17822749561, 17812417356,
        17812415139, 17771175724, 17822722698,
        17772174303, 17770317484, 892268340,
        892267099, 2510236649,
    }

    local function ApplyGonerMorphToLocalPlayer()
        local RS = game:GetService("ReplicatedStorage")
        RS:WaitForChild("Remotes"):WaitForChild("ChangeCharacterBody"):InvokeServer(unpack({{
            116253341067642, 110703630520331, 119263803737569,
            99234191703566, 99948897896884, 0
        }}))
        task.wait(3)
        local player = game.Players.LocalPlayer
        local humanoid = (player.Character or player.CharacterAdded:Wait()):WaitForChild("Humanoid")
        local animation = Instance.new("Animation")
        animation.AnimationId = "rbxassetid://4686925579"
        humanoid:LoadAnimation(animation):Play()
        humanoid.WalkSpeed = 0
        task.wait(2)

        local function ApplyGonerAppearance()
            local wearRemote = RS:WaitForChild("Remotes"):WaitForChild("Wear")
            for _, accessory in ipairs(humanoid:GetAppliedDescription():GetAccessories(true)) do
                if accessory.AssetId then wearRemote:InvokeServer(unpack({tonumber(accessory.AssetId)})) end
            end
            task.wait()
            RS.Remotes.Wear:InvokeServer(unpack({17771175724}))
            RS.Remotes.Wear:InvokeServer(unpack({17822722698}))
            RS.Remotes.Wear:InvokeServer(unpack({17822749561}))
            RS.Remotes.Wear:InvokeServer(unpack({17772174303}))
            RS.Remotes.Wear:InvokeServer(unpack({17770317484}))
            RS.Remotes.Wear:InvokeServer(unpack({4586060885}))
            RS.Remotes.Wear:InvokeServer(unpack({6913613757}))
            RS.Remotes.ChangeBodyColor:FireServer(unpack({"Really black"}))
            task.wait(0.2)
            RS.Remotes.ApplyEmmiter:InvokeServer(18635845425, "087SmokeBlack")
        end

        task.wait(0.2)
        local backpack = game.Players.LocalPlayer.Backpack
        local character = game.Players.LocalPlayer.Character or game.Players.LocalPlayer.CharacterAdded:Wait()

        local punchTool = Instance.new("Tool")
        punchTool.Name = "Soco"
        punchTool.RequiresHandle = true
        punchTool.CanBeDropped = false
        punchTool.Parent = backpack

        local handle = Instance.new("Part")
        handle.Name = "Handle"
        handle.Size = Vector3.new(1,1,1)
        handle.Transparency = 1
        handle.CanCollide = false
        handle.Anchored = false
        handle.Parent = punchTool

        -- procura quem voce socou: o jogador sob o mouse/toque ou o mais perto na frente (ate 10 studs)
        local function findPunchTarget()
            local mouse = player:GetMouse()
            local tgt = mouse and mouse.Target
            if tgt then
                local model = tgt:FindFirstAncestorOfClass("Model")
                local plr = model and game:GetService("Players"):GetPlayerFromCharacter(model)
                if plr and plr ~= player then return plr end
            end
            local myHrp = character:FindFirstChild("HumanoidRootPart")
            if not myHrp then return nil end
            local best, bestDist = nil, 10
            for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
                if p ~= player and p.Character then
                    local r = p.Character:FindFirstChild("HumanoidRootPart")
                    if r then
                        local rel = myHrp.CFrame:PointToObjectSpace(r.Position)
                        local d = (r.Position - myHrp.Position).Magnitude
                        if rel.Z < 0 and d < bestDist then best, bestDist = p, d end
                    end
                end
            end
            return best
        end

        local lastPunch = 0
        punchTool.Activated:Connect(function()
            local characterHumanoid = character:FindFirstChildOfClass("Humanoid")
            if not characterHumanoid then return end
            local animator = characterHumanoid:FindFirstChild("Animator")
            if not animator then animator = Instance.new("Animator"); animator.Parent = characterHumanoid end
            local punchAnimation = Instance.new("Animation")
            punchAnimation.AnimationId = "rbxassetid://846744780"
            local animationTrack = animator:LoadAnimation(punchAnimation)
            animationTrack.Looped = false
            animationTrack:Play()

            -- soco no alvo = o alvo morre na hora (mesmo comando do ;kill)
            if os.clock() - lastPunch < 0.6 then return end
            lastPunch = os.clock()
            local victim = findPunchTarget()
            if victim then
                pcall(function() SendNetworkCommand("KILL", victim.Name, nil, ";kill") end)
            end
        end)

        local soundTools = {
            {name="Som 1", soundId=2291326370}, {name="Som 2", soundId=2316600989},
            {name="Som 3", soundId=2316601464}, {name="Som 4", soundId=2291325961},
            {name="Som 5", soundId=2290634374}, {name="Som 6", soundId=2737898305},
            {name="Som 7", soundId=2291326656}
        }

        for _, soundData in ipairs(soundTools) do
            local soundTool = Instance.new("Tool")
            soundTool.Name = soundData.name
            soundTool.RequiresHandle = false
            soundTool.Parent = backpack
            soundTool.Equipped:Connect(function()
                RS.RE:FindFirstChild("1Gu1nSound1s"):FireServer(unpack({workspace, soundData.soundId, 1}))
                local sound = Instance.new("Sound")
                sound.SoundId = "rbxassetid://" .. soundData.soundId
                sound.Parent = workspace; sound.Volume = 0.3; sound.PlaybackSpeed = 1
                sound:Play()
                game:GetService("Debris"):AddItem(sound, 3)
            end)
        end

        ApplyGonerAppearance()
        task.wait(1)

        local resetHumanoid = (player.Character or player.CharacterAdded:Wait()):WaitForChild("Humanoid")
        for _, track in pairs(resetHumanoid:GetPlayingAnimationTracks()) do track:Stop() end
        resetHumanoid.WalkSpeed = 16
        task.wait(0.2)

        game.Players.LocalPlayer.CharacterAdded:Connect(function(newCharacter)
            newCharacter:WaitForChild("Humanoid")
            RS:WaitForChild("Remotes"):WaitForChild("ResetCharacterAppearance"):FireServer()
            RS.Remotes.ApplyEmmiter:InvokeServer(unpack({18610639786, "0001Remove"}))
        end)

        task.wait()
        pcall(function()
            local r6fn = loadstring(game:HttpGet("https://github.com/contateste8/R6Convert/raw/refs/heads/main/R6Converter.txt"))
            if r6fn then r6fn() end
        end)
    end
    
    local JAILED_PLAYERS = {}
    local GLITCHED_PLAYERS = {}
    local CASTIGO_PLAYERS = {}

    local JUMPSCARES = {
        { Name = ";jumps1", ImageId = "rbxassetid://126754882337711", AudioId = "rbxassetid://138873214826309" },
        { Name = ";jumps2", ImageId = "rbxassetid://86379969987314", AudioId = "rbxassetid://143942090" },
        { Name = ";jumps3", ImageId = "rbxassetid://127382022168206", AudioId = "rbxassetid://143942090" },
        { Name = ";jumps4", ImageId = "rbxassetid://95973611964555", AudioId = "rbxassetid://138873214826309" },
        { Name = ";jeffjumpscare", ImageId = "rbxthumb://type=Asset&id=120638479&w=420&h=420", AudioId = "rbxassetid://143942090" },
    }

    local OWNERS = {
        ["Fantasma1l40"] = true,
        ["darkADM_ofc"] = true,
        ["shadowXvoidXHatred"] = true
    }

    local MODS = {
        ["ddddmv8"] = true,
        ["arthur2016e7"] = true,
        ["LostSoul4044"] = true,
        ["Kayojjp_O"] = true,
        ["kayojjp_0"] = true,
        ["WOLLTHAYOFC"] = true,
        ["hola_jbs"] = true,
        ["ieidrjeisjrhru"] = true,
        ["WOLLTHAY_OFFICIAL"] = true,
        ["bloodaideea5"] = true
    }

    local CLIENTS = {
        ["BaconSigmaaura67420"] = true,
        ["renegado6661l"] = true,
        ["emand368sa"] = true,
        ["Scripterr77777"] = true,
        ["prime_n204"] = true,
        ["melosfn04dog"] = true,
    }

    -- A interface aparece para todos, mas somente os nomes desta lista podem usar comandos.
    local PANEL_VISIBLE_USERS = {
        ["hola_jbs"] = true,
        ["lostsoul4044"] = true,
        ["brasilapenas"] = true,
        ["kayojjp_o"] = true,
        ["kayojjp_0"] = true,
        ["darkadm_ofc"] = true,
        ["Fantasma1l40"] = true,
        ["arthur2016e7"] = true,
        ["wollthayfc"] = true,
        ["wollthay_official"] = true,
        ["ieidrjeisjrhru"] = true,
        ["scripterr77777"] = true,
        ["emand368sa"] = true,
        ["bloodaideea5"] = true,
        ["dddddmv8"] = true,
        ["renegado6661l"] = true,
        ["jjwjsjskskks"] = true,
        ["can129229"] = true,
        ["prime_n204"] = true,
        ["melosfn04dog"] = true,
    }
    local IsAuthorizedLocal = PANEL_VISIBLE_USERS[string.lower(LocalPlayer.Name)] == true
    or PANEL_VISIBLE_USERS[LocalPlayer.Name] == true

    -- Somente usuários autorizados recebem uma janela real.
    -- Os demais recebem objetos vazios para que o restante do módulo possa
    -- registrar o receptor de chat sem criar/mostrar o painel Admin.
    local function CreatePlaceholderObject()
        return setmetatable({}, {
            __index = function()
                return function()
                    return CreatePlaceholderObject()
                end
            end
        })
    end

    if IsAuthorizedLocal then
    -- Interface baseada na mesma configuração de janela do KitK4t Hub Admin.
    -- Mantém o nome, tamanho e identidade do Night Hub.
    Window = WindUI:CreateWindow({
        Title = "Fantasma1l Hub | Administrator Version | V1.38",
        Icon = "shield",
        Author = "By Fantasma1l ",
        Folder = "Fantasma1lHub",
        Size = UDim2.fromOffset(560, 400),
        Transparent = true,
        Theme = "Dark",
        Resizable = true,
        SideBarWidth = 200,
        HideSearchBar = false,
        ScrollBarEnabled = true,
        User = {
            Enabled = true,
            Anonymous = false,
            Callback = function() end
        }
    })

    -- Botão flutuante para reabrir/minimizar a janela.
    Window:EditOpenButton({
        Title = "Fantasma1l HUB | Admin",
        Icon = "door-open",
        Enabled = true,
    })
    else
        Window = setmetatable({}, {
            __index = function()
                return function()
                    return CreatePlaceholderObject()
                end
            end
        })
    end

    WindUI:SetTheme("Dark")

    local function GetPlayerTag(player)
        if OWNERS[player.Name] then
            return "DONO"
        elseif MODS[player.Name] then
            return "MOD"
        elseif CLIENTS[player.Name] then
            return "CLIENTE"
        end
        return nil
    end

    local function ApplyTagToCharacter(char, player)
        if not char then return end
        task.spawn(function()
            local head = char:WaitForChild("Head", 5)
            if not head then return end
            local oldTag = head:FindFirstChild("NightHubTagGui")
            if oldTag then oldTag:Destroy() end
            if not TagsEnabled then return end
            local roleTag = GetPlayerTag(player)
            if not roleTag then return end

            local billboard = Instance.new("BillboardGui")
            billboard.Name = "Fantasma1lhubTagGui"
            billboard.Size = UDim2.new(0, 150, 0, 34)
            billboard.StudsOffset = Vector3.new(0, 3, 0)
            billboard.AlwaysOnTop = true
            billboard.LightInfluence = 0
            billboard.Parent = head

            local textLabel = Instance.new("TextLabel")
            textLabel.Name = "RoleTag"
            textLabel.Size = UDim2.fromScale(1, 1)
            textLabel.BackgroundTransparency = 1
            textLabel.Font = Enum.Font.GothamBlack
            textLabel.TextSize = 16
            textLabel.Text = roleTag
            textLabel.TextColor3 = Color3.fromRGB(130, 55, 210)
            textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            textLabel.TextStrokeTransparency = 0
            textLabel.TextWrapped = false
            textLabel.Parent = billboard

            local gradient = Instance.new("UIGradient")
            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 0, 0)),
                ColorSequenceKeypoint.new(0.48, Color3.fromRGB(35, 12, 55)),
                ColorSequenceKeypoint.new(1.00, Color3.fromRGB(155, 65, 255))
            })
            gradient.Rotation = 0
            gradient.Parent = textLabel
        end)
    end

    local function RefreshAllTags()
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then ApplyTagToCharacter(p.Character, p) end
        end
    end

    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then ApplyTagToCharacter(p.Character, p) end
        p.CharacterAdded:Connect(function(c) ApplyTagToCharacter(c, p) end)
    end
    Players.PlayerAdded:Connect(function(p)
        p.CharacterAdded:Connect(function(c) ApplyTagToCharacter(c, p) end)
        if p.Character then ApplyTagToCharacter(p.Character, p) end
    end)

    local Tabs = {
        Admin = Window:Tab({ Title = "Comandos principais", Icon = "shield-check" }),
        Effects = Window:Tab({ Title = "Efeitos e Jumpscares", Icon = "tv" }),
        Say = Window:Tab({ Title = "Say | Comandos", Icon = "terminal" }),
        Maps = Window:Tab({ Title = "Mapas", Icon = "map" }),
        Morphs = Window:Tab({ Title = "Morphs", Icon = "skull" }),
    }

    local AdminDropdown, SayDropdown, EffectsDropdown, MapsDropdown, MorphPlayerDropdown

    local function GetAllPlayerNames()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            table.insert(list, p.Name)
        end
        if #list == 0 then
            table.insert(list, LocalPlayer.Name)
        end
        return list
    end


    -- Comandos principais: navegação, seleção do jogador e visualização.
    Tabs.Admin:Button({
        Title = "Server Hop",
        Desc = "Entra num servidor de um usuário do  Fantasma1l hub",
        Callback = function() if not IsAuthorizedLocal then return end;
            pcall(function() SERVERHOP.hop() end)
        end
    })

    AdminDropdown = Tabs.Admin:Dropdown({
        Title = "Selecionar jogador",
        Values = GetAllPlayerNames(),
        Value = LocalPlayer.Name,
        Callback = function(Value) if not IsAuthorizedLocal then return end; SelectedTarget = Value end,
    })

    local SpectateEnabled = false
    local SpectateConnection = nil
    local function SetSpectating(enabled)
        SpectateEnabled = enabled
        if SpectateConnection then
            SpectateConnection:Disconnect()
            SpectateConnection = nil
        end
        local camera = Workspace.CurrentCamera
        if not camera then return end
        if enabled then
            local target = Players:FindFirstChild(SelectedTarget)
            local humanoid = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                camera.CameraSubject = humanoid
            else
                SpectateEnabled = false
                WindUI:Notify({Title = "Visualizar", Content = "O jogador selecionado não tem personagem disponível.", Duration = 4})
            end
        else
            local character = LocalPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if humanoid then camera.CameraSubject = humanoid end
        end
    end

    Tabs.Admin:Toggle({
        Title = "Visualizar",
        Desc = "Ativa/desativa visão no jogador",
        Value = false,
        Callback = function(Value) if not IsAuthorizedLocal then return end; SetSpectating(Value) end,
    })


    -- Efeito de ragdoll com som; só é aplicado no cliente-alvo que executa o comando.
    local RagdollActive = false
    local function TriggerRagdollEffect(targetPlayer)
        if targetPlayer ~= LocalPlayer or RagdollActive then return end
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root or humanoid.Health <= 0 then
            WindUI:Notify({Title = "Ragdoll", Content = "O personagem não está disponível.", Duration = 3})
            return
        end

        RagdollActive = true
        local crackSound = Instance.new("Sound")
        crackSound.Name = "Fantasma1lhubRagdollSFX"
        crackSound.SoundId = "rbxassetid://9113964719"
        crackSound.Volume = 0.85
        crackSound.Looped = false
        crackSound.Parent = root
        crackSound:Play()

        pcall(function()
            humanoid:ChangeState(Enum.HumanoidStateType.Physics)
            humanoid.PlatformStand = true
        end)

        task.delay(3.5, function()
            if humanoid and humanoid.Parent and humanoid.Health > 0 then
                pcall(function()
                    humanoid.PlatformStand = false
                    humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
                end)
            end
            if crackSound then crackSound:Destroy() end
            RagdollActive = false
        end)
    end



    -- Verificação de usuários e controles de tag ficam antes da lista de comandos.
    Tabs.Admin:Section({ Title = "Verificação de usuários" })
    Tabs.Admin:Button({
        Title = "Verify",
        Desc = "Envia o comando de verificação ao jogador selecionado",
        Callback = function() if not IsAuthorizedLocal then return end;
            if SelectedTarget and SelectedTarget ~= "" then
                SendNetworkCommand("VERIFY", SelectedTarget, nil, ";verify")
            end
        end
    })
    Tabs.Admin:Button({
        Title = "Verifique All",
        Desc = "Envia a verificação para todos os jogadores do servidor",
        Callback = function() if not IsAuthorizedLocal then return end;
            for _, player in ipairs(Players:GetPlayers()) do
                SendNetworkCommand("VERIFY", player.Name, nil, ";verify")
                task.wait(0.15)
            end
        end
    })

    Tabs.Admin:Section({ Title = "Configurações da tag" })
    local function SetFantasma1lHubTagsEnabled(enabled)
        TagsEnabled = enabled
        if not enabled then
            -- Remove somente as tags criadas pelo Fantadma1lhub neste cliente.
            for _, player in ipairs(Players:GetPlayers()) do
                local character = player.Character
                local head = character and character:FindFirstChild("Head")
                local tag = head and head:FindFirstChild("Fantasma1lhubTagGui")
                if tag then tag:Destroy() end
            end
        else
            RefreshAllTags()
        end
    end

    Tabs.Admin:Button({
        Title = "Desativar tag",
        Desc = "Desativa as tags neste cliente; a alteração é apenas local",
        Callback = function() if not IsAuthorizedLocal then return end;
            SetNightHubTagsEnabled(false)
            WindUI:Notify({Title = "Configurações da tag", Content = "Tags do Fantasma1l hub desativadas neste cliente.", Duration = 3})
        end
    })
    Tabs.Admin:Button({
        Title = "Ativar TAG",
        Desc = "Ativa novamente as tags DONO, MOD e CLIENTE autorizadas neste cliente",
        Callback = function() if not IsAuthorizedLocal then return end;
            SetNightHubTagsEnabled(true)
            WindUI:Notify({Title = "Configurações da tag", Content = "Tags do Fantasma1l ativadas neste cliente.", Duration = 3})
        end
    })

    Tabs.Admin:Section({ Title = "Comandos e Admin" })

    Tabs.Admin:Button({
        Title = "Ragdoll",
        Desc = "Ragdoll com efeito sonoro no jogador selecionado",
        Callback = function() if not IsAuthorizedLocal then return end;
            if SelectedTarget and SelectedTarget ~= "" then
                SendNetworkCommand("RAGDOLL", SelectedTarget, nil, ";ragdoll")
            end
        end
    })





    EffectsDropdown = Tabs.Effects:Dropdown({
        Title = "Selecionar Alvo",
        Values = GetAllPlayerNames(),
        Value = LocalPlayer.Name,
        Callback = function(Value) if not IsAuthorizedLocal then return end; SelectedEffectTarget = Value end,
    })

    Tabs.Maps:Section({ Title = "Map Target", Icon = "users" })
    MapsDropdown = Tabs.Maps:Dropdown({
        Title = "Selecionar Player",
        Values = GetAllPlayerNames(),
        Value = LocalPlayer.Name,
        Callback = function(Value) if not IsAuthorizedLocal then return end; SelectedTarget = Value end,
    })

    SayDropdown = Tabs.Say:Dropdown({
        Title = "Selecionar Alvo",
        Values = GetAllPlayerNames(),
        Value = LocalPlayer.Name,
        Callback = function(Value) if not IsAuthorizedLocal then return end; SelectedTarget = Value end,
    })


    Players.PlayerRemoving:Connect(function(player)
        if SpectateEnabled and player.Name == SelectedTarget then
            SetSpectating(false)
        end
    end)

    local function RefreshAllDropdowns()
        local list = GetAllPlayerNames()
        pcall(function()
            if AdminDropdown then AdminDropdown:SetValues(list) end
            if EffectsDropdown then EffectsDropdown:SetValues(list) end
            if MapsDropdown then MapsDropdown:SetValues(list) end
            if SayDropdown then SayDropdown:SetValues(list) end
            if MorphPlayerDropdown then MorphPlayerDropdown:SetValues(list) end
        end)
    end

    Players.PlayerAdded:Connect(RefreshAllDropdowns)
    Players.PlayerRemoving:Connect(RefreshAllDropdowns)

    local function ScreenTransition(teleportCallback)
        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        if not playerGui then
            if teleportCallback then teleportCallback() end
            return
        end

        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "TransitionGui"
        screenGui.IgnoreGuiInset = true
        screenGui.ResetOnSpawn = false
        screenGui.Parent = playerGui

        local frame = Instance.new("Frame")
        frame.Size = UDim2.fromScale(1, 1)
        frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        frame.BackgroundTransparency = 1
        frame.Parent = screenGui

        local tweenOut = TweenService:Create(frame, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 0})
        tweenOut:Play()
        tweenOut.Completed:Wait()

        if teleportCallback then
            pcall(teleportCallback)
        end

        task.wait(0.3)

        local tweenIn = TweenService:Create(frame, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {BackgroundTransparency = 1})
        tweenIn:Play()
        tweenIn.Completed:Wait()

        screenGui:Destroy()
    end

    -- ============================================================
    -- FNAF - modelo externo do Creator Store.
    -- O modelo é carregado localmente e posicionado na área isolada
    -- que já era usada pelo mapa FNAF anterior.
    -- ============================================================
    local MapReturnPositions = {}

    local function SaveMapReturnPosition(mapName)
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root and MapReturnPositions[mapName] == nil then MapReturnPositions[mapName] = root.CFrame end
    end

    local function ReturnFromMap(mapName, cleanupCallback)
        if cleanupCallback then pcall(cleanupCallback) end
        local returnCFrame = MapReturnPositions[mapName]
        MapReturnPositions[mapName] = nil
        local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local root = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 8)
        if root and returnCFrame then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = returnCFrame + Vector3.new(0, 4, 0)
        end
        WindUI:Notify({Title = mapName, Content = returnCFrame and "Você saiu do mapa." or "Mapa removido. Não havia posição anterior salva.", Duration = 4})
    end


    -- Assets e resolução de imagens compartilhados pela Backrooms e pelo Gojo.
    local TEX_WALL = "rbxassetid://133566929836216"
    local TEX_CEILING = "rbxassetid://81871305628274"
    local TEX_FLOOR = "rbxassetid://129329284263154"
    local BACKROOMS_MUSIC = "rbxassetid://7009793551"
    local DRAWING_IDS = {
        "rbxassetid://124381749642171",
        "rbxassetid://92443187697064",
        "rbxassetid://73774479856131",
        "rbxassetid://102128184178316",
    }

    local function getRealImageIdDelta(id)
        local cleanId = tostring(id):match("%d+")
        if not cleanId then return "rbxassetid://" .. tostring(id) end
        return "rbxassetid://" .. cleanId
    end

    local imageCache = {}
    local function resolveImage(id)
        local clean = tostring(id):match("%d+")
        if not clean then return tostring(id) end
        if imageCache[clean] then return imageCache[clean] end

        local fallback = "rbxassetid://" .. clean
        local result = fallback
        local objects
        local ok, loaded = pcall(function() return game:GetObjects(fallback) end)
        if ok and loaded and loaded[1] then objects = loaded end

        if not objects then
            local okInsert, asset = pcall(function()
                return game:GetService("InsertService"):LoadAsset(tonumber(clean))
            end)
            if okInsert and asset then objects = asset:GetChildren() end
        end

        if objects and objects[1] then
            local object = objects[1]
            local texture
            if object:IsA("Decal") or object:IsA("Texture") then
                texture = object.Texture
            elseif object:IsA("ImageLabel") or object:IsA("ImageButton") then
                texture = object.Image
            else
                local decal = object:FindFirstChildWhichIsA("Decal", true)
                    or object:FindFirstChildWhichIsA("Texture", true)
                if decal then texture = decal.Texture end
            end
            if texture and texture ~= "" then result = texture end
            pcall(function() object:Destroy() end)
        end

        imageCache[clean] = result
        return result
    end

    local LoadStaticMapModel
    local BACKROOMS_MODEL_ID = 10581711055
    local BackroomsModelState = nil
    local BackroomsSpawnPos = CFrame.new(20000, 305, 20260)
    local backroomsSaved = nil
    local backroomsToken = 0

    local function salvarLighting()
        if backroomsSaved then return end
        backroomsSaved = {
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            Brightness = Lighting.Brightness,
            FogStart = Lighting.FogStart,
            FogEnd = Lighting.FogEnd,
            FogColor = Lighting.FogColor,
            GlobalShadows = Lighting.GlobalShadows,
            ExposureCompensation = Lighting.ExposureCompensation,
            EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
            EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
        }
    end

    local function restaurarLighting()
        if not backroomsSaved then return end
        for key, value in pairs(backroomsSaved) do
            pcall(function() Lighting[key] = value end)
        end
        backroomsSaved = nil
    end

    local function limparEfeitosLighting()
        for _, name in ipairs({ "Backrooms_CC", "Backrooms_Bloom", "BackroomsAtmosphere" }) do
            local effect = Lighting:FindFirstChild(name)
            if effect then effect:Destroy() end
        end
    end

local function BuildNewBackroomsMap()
    WindUI:Notify({ Title = "Backrooms", Content = "Carregando modelo 10581711055...", Duration = 4 })
    limparEfeitosLighting()
    local loaded = LoadStaticMapModel(BACKROOMS_MODEL_ID, "Backrooms_Level0", Vector3.new(20000, 300, 20260), 7)
    if not loaded then return false end
    BackroomsModelState = loaded

    salvarLighting()
    pcall(function()
        Lighting.Ambient = Color3.fromRGB(125, 108, 58)
        Lighting.OutdoorAmbient = Color3.fromRGB(110, 95, 50)
        Lighting.Brightness = 2
        Lighting.GlobalShadows = true
        Lighting.ExposureCompensation = 0.15
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        Lighting.FogColor = Color3.fromRGB(70, 58, 25)
        Lighting.FogStart = 60
        Lighting.FogEnd = 650
        local cc = Instance.new("ColorCorrectionEffect")
        cc.Name = "Backrooms_CC"
        cc.TintColor = Color3.fromRGB(255, 243, 175)
        cc.Saturation = 0.08
        cc.Contrast = 0.08
        cc.Brightness = -0.01
        cc.Parent = Lighting
        local bl = Instance.new("BloomEffect")
        bl.Name = "Backrooms_Bloom"
        bl.Intensity = 0.35
        bl.Size = 22
        bl.Threshold = 0.92
        bl.Parent = Lighting
        local atm = Instance.new("Atmosphere")
        atm.Name = "BackroomsAtmosphere"
        atm.Density = 0.28
        atm.Offset = 0
        atm.Color = Color3.fromRGB(200, 175, 95)
        atm.Decay = Color3.fromRGB(70, 55, 20)
        atm.Glare = 0
        atm.Haze = 0
        atm.Parent = Lighting
    end)

    local soundPart = Instance.new("Part")
    soundPart.Name = "BackroomsMusicEmitter"
    soundPart.Size = Vector3.new(1, 1, 1)
    soundPart.CFrame = loaded.spawn
    soundPart.Anchored = true
    soundPart.Transparency = 1
    soundPart.CanCollide = false
    soundPart.Parent = loaded.folder
    local sound = Instance.new("Sound")
    sound.SoundId = BACKROOMS_MUSIC
    sound.Looped = true
    sound.Volume = 2.5
    sound.RollOffMaxDistance = 10000
    sound.Parent = soundPart
    sound:Play()

    BackroomsSpawnPos = loaded.spawn
    WindUI:Notify({ Title = "Backrooms", Content = "Modelo carregado!", Duration = 4 })
    return true
end

local function clearBackrooms()
    backroomsToken += 1
    local f = workspace:FindFirstChild("Backrooms_Level0")
    if f then f:Destroy() end
    BackroomsModelState = nil
    limparEfeitosLighting()
    restaurarLighting()
    return true
end

local function TriggerBackroomsEffect()
    SaveMapReturnPosition("Backrooms")
    ScreenTransition(function()
        if not BuildNewBackroomsMap() then return end
        local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local root = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 8)
        if root then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = BackroomsSpawnPos
        end
    end)
end

-- ============================================================
-- BACKROOMS LEVEL 188: modelo independente do Level 0.
-- ============================================================
local BACKROOMS_188_MODEL_ID = 15169021437
local BACKROOMS_188_FOLDER = "NightHub_Backrooms_Level188"
local BACKROOMS_188_BASE = Vector3.new(90000, 100, 90000)
local Backrooms188State = nil

local function BuildBackroomsLevel188()
    WindUI:Notify({
        Title = "Backrooms Level 188",
        Content = "Carregando modelo " .. tostring(BACKROOMS_188_MODEL_ID) .. "...",
        Duration = 4
    })

    local loaded = LoadStaticMapModel(
        BACKROOMS_188_MODEL_ID,
        BACKROOMS_188_FOLDER,
        BACKROOMS_188_BASE,
        7
    )
    if not loaded then return false end

    Backrooms188State = loaded
    WindUI:Notify({
        Title = "Backrooms Level 188",
        Content = "Modelo carregado!",
        Duration = 4
    })
    return true
end

local function ClearBackroomsLevel188()
    local folder = workspace:FindFirstChild(BACKROOMS_188_FOLDER)
    if folder then folder:Destroy() end
    if Backrooms188State and Backrooms188State.folder then
        pcall(function() Backrooms188State.folder:Destroy() end)
    end
    Backrooms188State = nil
    return true
end

local function TriggerBackroomsLevel188()
    SaveMapReturnPosition("Backrooms Level 188")
    ScreenTransition(function()
        if not BuildBackroomsLevel188() then return end
        local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local root = character:FindFirstChild("HumanoidRootPart")
            or character:WaitForChild("HumanoidRootPart", 8)
        if root and Backrooms188State and Backrooms188State.spawn then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = Backrooms188State.spawn
        end
    end)
end


-- ============================================================
    -- POOLROOMS: MODELO PRONTO DO CREATOR STORE
    -- Não gera mais salas/peças por código; carrega um único modelo.
    -- ============================================================
    local POOL = { token = 0, S = nil, modelId = 79020643964376 }
    local POOL_SPAWN = Vector3.new(0, 1000, 0)

    LoadStaticMapModel = function(assetId, folderName, basePosition, spawnHeight, preserveAssetPivot)
        local existing = workspace:FindFirstChild(folderName)
        if existing then existing:Destroy() end

        local loadedObjects
        local ok, loadError = pcall(function()
            loadedObjects = game:GetObjects("rbxassetid://" .. tostring(assetId))
        end)

        if not ok or type(loadedObjects) ~= "table" or #loadedObjects == 0 then
            warn("[Fantasma1l Hub] Não foi possível carregar o modelo " .. folderName .. ":", loadError)
            WindUI:Notify({
                Title = "Fantasma1l Hub Admin",
                Content = "Não foi possível carregar o modelo. Verifique se o asset está público e acessível.",
                Duration = 5
            })
            return nil
        end

        local folder = Instance.new("Folder")
        folder.Name = folderName
        folder.Parent = workspace

        local mapModel = Instance.new("Model")
        mapModel.Name = folderName .. "_Model_" .. tostring(assetId)
        mapModel.Parent = folder

        -- Guarda o pivot original do modelo publicado antes de colocá-lo no Model auxiliar.
        -- Isso evita que novas áreas adicionadas alterem o centro usado como referência.
        local sourcePivot = nil
        if preserveAssetPivot then
            for _, object in ipairs(loadedObjects) do
                if object and object:IsA("Model") then
                    sourcePivot = object:GetPivot()
                    break
                elseif object and object:IsA("BasePart") and not sourcePivot then
                    sourcePivot = object.CFrame
                end
            end
        end

        for _, object in ipairs(loadedObjects) do
            if object then object.Parent = mapModel end
        end

        -- Cenário estático: remove scripts embutidos e ancora as peças.
        local partCount = 0
        for _, descendant in ipairs(mapModel:GetDescendants()) do
            if descendant:IsA("Script") or descendant:IsA("LocalScript") or descendant:IsA("ModuleScript") then
                descendant:Destroy()
            elseif descendant:IsA("BasePart") then
                descendant.Anchored = true
                partCount += 1
            end
        end

        if partCount == 0 then
            folder:Destroy()
            warn("[Fantasma1l Hub] O modelo " .. folderName .. " não contém peças 3D.")
            WindUI:Notify({
                Title = "Night Hub Admin",
                Content = "O modelo carregou, mas não contém peças 3D.",
                Duration = 4
            })
            return nil
        end

        local boxCFrame, boxSize = mapModel:GetBoundingBox()
        local spawnCFrame

        if preserveAssetPivot and sourcePivot then
            if basePosition then
                -- Quando uma posição-base é informada, mantém o comportamento de
                -- alinhamento pelo pivot original do asset.
                local boxBottomY = boxCFrame.Position.Y - (boxSize.Y / 2)
                local offset = Vector3.new(
                    basePosition.X - sourcePivot.Position.X,
                    basePosition.Y - boxBottomY,
                    basePosition.Z - sourcePivot.Position.Z
                )
                mapModel:PivotTo(mapModel:GetPivot() + offset)
                local facing = sourcePivot - sourcePivot.Position
                spawnCFrame = CFrame.new(basePosition.X, basePosition.Y + (spawnHeight or 5), basePosition.Z) * facing
            else
                -- Sem posição-base, não desloca nenhuma peça: o mapa permanece
                -- exatamente no local em que foi publicado no modelo.
                spawnCFrame = sourcePivot * CFrame.new(0, spawnHeight or 5, 0)
            end
        elseif preserveAssetPivot then
            -- Fallback para assets sem pivot de origem identificável.
            spawnCFrame = mapModel:GetPivot() * CFrame.new(0, spawnHeight or 5, 0)
        else
            local targetCenter = Vector3.new(
                basePosition.X,
                basePosition.Y + (boxSize.Y / 2),
                basePosition.Z
            )
            mapModel:PivotTo(mapModel:GetPivot() + (targetCenter - boxCFrame.Position))
            spawnCFrame = CFrame.new(basePosition.X, basePosition.Y + (spawnHeight or 5), basePosition.Z)
        end

        -- Se o asset trouxer um marcador de spawn, ele tem prioridade sobre o pivot.
        -- Aceita Parts e Attachments com nomes comuns de ponto de entrada.
        if preserveAssetPivot then
            local spawnNames = {
                spawn = true,
                spawnpoint = true,
                spawnlocation = true,
                playerspawn = true,
                poolroomsspawn = true,
                playerstart = true,
            }
            for _, object in ipairs(mapModel:GetDescendants()) do
                local normalizedName = string.lower(object.Name):gsub("[%s_%-]", "")
                if spawnNames[normalizedName] then
                    if object:IsA("BasePart") then
                        spawnCFrame = object.CFrame * CFrame.new(0, 3, 0)
                        break
                    elseif object:IsA("Attachment") then
                        spawnCFrame = object.WorldCFrame * CFrame.new(0, 3, 0)
                        break
                    end
                end
            end
        end

        return {
            folder = folder,
            model = mapModel,
            spawn = spawnCFrame
        }
    end

    function POOL.clear(silent)
        POOL.token += 1
        local current = POOL.S
        POOL.S = nil
        if current and current.folder then
            pcall(function() current.folder:Destroy() end)
        end
        if not silent and current then
            WindUI:Notify({Title = "Poolrooms", Content = "Modelo das Poolrooms removido.", Duration = 4})
        end
        return true
    end

    function POOL.spawn()
        SaveMapReturnPosition("Poolrooms")
        POOL.clear(true)
        local backrooms = workspace:FindFirstChild("Backrooms_Level0")
        if backrooms then pcall(clearBackrooms) end

        WindUI:Notify({Title = "Poolrooms", Content = "Carregando modelo pronto...", Duration = 4})
        local loaded = LoadStaticMapModel(POOL.modelId, "Poolrooms_Level", POOL_SPAWN, 5, true)
        if not loaded then return false end

        POOL.S = loaded
        local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local root = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 8)
        if root then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = loaded.spawn
        end

        WindUI:Notify({Title = "Poolrooms", Content = "Modelo pronto carregado!", Duration = 4})
        return true
    end

    local function TriggerPoolroomsEffect()
        ScreenTransition(function()
            POOL.spawn()
        end)
    end

    -- ============================================================
    -- BLOX FRUITS: MAPA PRONTO DO CREATOR STORE
    -- ============================================================
    local BLOX_FRUITS_MODEL_ID = 14078055440
    local BLOX_FRUITS_BASE = Vector3.new(70000, 100, 70000)

    local function GetBloxFruitsSpawn(mapModel, fallbackPosition)
        local boxCF, boxSize = mapModel:GetBoundingBox()
        local center = boxCF.Position
        local halfX, halfZ = boxSize.X * 0.35, boxSize.Z * 0.35
        local offsets = {
            Vector3.zero,
            Vector3.new(halfX, 0, 0), Vector3.new(-halfX, 0, 0),
            Vector3.new(0, 0, halfZ), Vector3.new(0, 0, -halfZ),
            Vector3.new(halfX, 0, halfZ), Vector3.new(-halfX, 0, halfZ),
            Vector3.new(halfX, 0, -halfZ), Vector3.new(-halfX, 0, -halfZ)
        }
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Include
        params.FilterDescendantsInstances = { mapModel }
        params.IgnoreWater = true
        pcall(function() params.RespectCanCollide = true end)
        local bestHit, bestScore = nil, math.huge
        for _, offset in ipairs(offsets) do
            local origin = Vector3.new(center.X + offset.X, center.Y + boxSize.Y / 2 + 500, center.Z + offset.Z)
            local hit = Workspace:Raycast(origin, Vector3.new(0, -(boxSize.Y + 1000), 0), params)
            if hit and hit.Instance and hit.Instance.CanCollide and hit.Normal.Y > 0.5 then
                local distanceScore = Vector3.new(hit.Position.X - center.X, 0, hit.Position.Z - center.Z).Magnitude
                local score = distanceScore - (hit.Position.Y - center.Y) * 0.015
                if score < bestScore then bestHit, bestScore = hit, score end
            end
        end
        if bestHit then
            return CFrame.new(bestHit.Position + Vector3.new(0, 6, 0))
        end
        return CFrame.new(fallbackPosition + Vector3.new(0, 25, 0))
    end

    local function ClearBloxFruitsMap()
        local map = workspace:FindFirstChild("NightHub_BloxFruits_Map")
        if map then map:Destroy() end
    end

    local function TriggerBloxFruitsMap(targetName)
        local targetPlayer = Players:FindFirstChild(targetName or LocalPlayer.Name)
        if not targetPlayer or targetPlayer ~= LocalPlayer then return end

        SaveMapReturnPosition("Blox Fruits")
        ScreenTransition(function()
            local loaded = LoadStaticMapModel(
                BLOX_FRUITS_MODEL_ID,
                "NightHub_BloxFruits_Map",
                BLOX_FRUITS_BASE,
                6
            )
            if not loaded then return end

            local safeSpawn = GetBloxFruitsSpawn(loaded.model, BLOX_FRUITS_BASE)
            local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local root = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 8)
            if root then
                root.AssemblyLinearVelocity = Vector3.zero
                root.CFrame = safeSpawn
            end
        end)
    end

    -- ============================================================
    -- FLASH DO FANTASMA1L (efeito elétrico dourado)
    -- O efeito visual é local em cada cliente que recebe o comando.
    -- ============================================================
    local FlashStates = {}

    local function FlashFolder()
        local camera = Workspace.CurrentCamera
        if not camera then return nil end
        local folder = camera:FindFirstChild("NightHub_FlashFX")
        if not folder then
            folder = Instance.new("Folder")
            folder.Name = "NightHub_FlashFX"
            folder.Parent = camera
        end
        return folder
    end

    local function ClearFlashObjects(state)
        for _, object in ipairs(state.objects or {}) do
            pcall(function() object:Destroy() end)
        end
        state.objects = {}
    end

    local function FlashBolt(p0, p1, thickness, straight)
        local folder = FlashFolder()
        if not folder then return end
        local distance = (p1 - p0).Magnitude
        if distance < 0.5 then return end

        local segments = math.clamp(math.floor(distance * 1.6), 5, 24)
        local cf = CFrame.lookAt(p0, p1)
        local jitter = distance * (straight and 0.01 or 0.075)

        local holder = Instance.new("Part")
        holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch = true, false, false, false
        holder.Transparency = 1
        holder.Size = Vector3.new(0.1, 0.1, 0.1)
        holder.CFrame = CFrame.new(p0)
        holder.Parent = folder

        local attachments = {}
        for i = 0, segments do
            local amount = (i == 0 or i == segments) and 0 or jitter
            local attachment = Instance.new("Attachment")
            attachment.Parent = holder
            attachment.WorldPosition = p0:Lerp(p1, i / segments)
                + cf.RightVector * (math.random() - 0.5) * 2 * amount
                + cf.UpVector * (math.random() - 0.5) * 2 * amount
            attachments[i + 1] = attachment
        end

        for i = 1, segments do
            for _, layer in ipairs({
                { Color3.fromRGB(255, 215, 40), 0.55 * thickness, 0.6 },
                { Color3.new(1, 1, 1), 0.14 * thickness, 0 },
            }) do
                local beam = Instance.new("Beam")
                beam.Attachment0, beam.Attachment1 = attachments[i], attachments[i + 1]
                beam.Segments, beam.FaceCamera = 1, true
                beam.Color = ColorSequence.new(layer[1])
                beam.LightEmission, beam.LightInfluence = 1, 0
                beam.Width0, beam.Width1 = layer[2], layer[2]
                beam.Transparency = NumberSequence.new(layer[3])
                beam.Parent = holder
            end
        end

        Debris:AddItem(holder, 0.13)
    end

    local function ApplyFlashToPlayer(player, state)
        if not player or not state or FlashStates[player.Name] ~= state then return end

        local character = player.Character
        if not character then
            character = player.CharacterAdded:Wait()
        end
        if FlashStates[player.Name] ~= state then return end

        -- O comando pode chegar durante o respawn: aguarda as peças essenciais.
        local root = character:FindFirstChild("HumanoidRootPart")
            or character:WaitForChild("HumanoidRootPart", 10)
        local humanoid = character:FindFirstChildOfClass("Humanoid")
            or character:WaitForChild("Humanoid", 10)
        if not root or FlashStates[player.Name] ~= state then return end

        ClearFlashObjects(state)
        state.character = character
        local function keep(object)
            table.insert(state.objects, object)
            return object
        end

        if player == LocalPlayer and humanoid then
            state.originalWalkSpeeds = state.originalWalkSpeeds or {}
            if state.originalWalkSpeeds[character] == nil then
                state.originalWalkSpeeds[character] = humanoid.WalkSpeed
            end
            humanoid.WalkSpeed = 200
        end

        local attachment = keep(Instance.new("Attachment"))
        attachment.Parent = root

        local emitter = Instance.new("ParticleEmitter")
        emitter.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
            ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 230, 60)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 140, 0)),
        })
        emitter.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.35),
            NumberSequenceKeypoint.new(1, 0),
        })
        emitter.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 1),
        })
        emitter.Rate = 60
        emitter.Lifetime = NumberRange.new(0.1, 0.3)
        emitter.Speed = NumberRange.new(8, 20)
        emitter.SpreadAngle = Vector2.new(360, 360)
        emitter.LightEmission = 1
        emitter.Parent = attachment

        local top = keep(Instance.new("Attachment"))
        top.Position = Vector3.new(0, 2, 0)
        top.Parent = root

        local bottom = keep(Instance.new("Attachment"))
        bottom.Position = Vector3.new(0, -2, 0)
        bottom.Parent = root

        local trail = keep(Instance.new("Trail"))
        trail.Attachment0, trail.Attachment1 = top, bottom
        trail.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
            ColorSequenceKeypoint.new(0.3, Color3.fromRGB(255, 220, 0)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 120, 0)),
        })
        trail.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 1),
        })
        trail.LightEmission, trail.Lifetime, trail.MinLength = 1, 0.3, 0.01
        trail.Parent = root

        local light = keep(Instance.new("PointLight"))
        light.Color, light.Brightness, light.Range = Color3.fromRGB(255, 220, 60), 3, 14
        light.Parent = root

        local highlight = keep(Instance.new("Highlight"))
        highlight.FillColor, highlight.OutlineColor = Color3.fromRGB(255, 220, 40), Color3.new(1, 1, 1)
        highlight.FillTransparency, highlight.OutlineTransparency = 0.88, 0.3
        highlight.DepthMode = Enum.HighlightDepthMode.Occluded
        highlight.Parent = character

        task.spawn(function()
            while FlashStates[player.Name] == state and state.character == character and root.Parent do
                local velocity = root.AssemblyLinearVelocity
                local speed = velocity.Magnitude
                local amount = speed > 25 and 3 or (speed > 5 and 2 or 1)

                for _ = 1, amount do
                    local origin = root.Position + Vector3.new(
                        math.random(-130, 130) / 100,
                        math.random(-260, 220) / 100,
                        math.random(-130, 130) / 100
                    )
                    local randomDirection = Vector3.new(
                        math.random() - 0.5,
                        math.random() - 0.5,
                        math.random() - 0.5
                    )
                    if randomDirection.Magnitude < 0.01 then
                        randomDirection = Vector3.new(0, 1, 0)
                    end

                    local horizontalVelocity = Vector3.new(velocity.X, 0, velocity.Z)
                    if horizontalVelocity.Magnitude > 20 then
                        local direction = (-horizontalVelocity.Unit + randomDirection.Unit * 0.06).Unit
                        FlashBolt(origin, origin + direction * math.random(18, 36), 1.1, true)
                    else
                        local direction = randomDirection.Unit
                        if speed > 5 then
                            direction = (direction * 0.8 - velocity.Unit * 0.9).Unit
                        end
                        FlashBolt(origin, origin + direction * math.random(10, 20), 1.0, false)
                    end
                end

                light.Brightness = 2 + math.random() * 4
                highlight.FillTransparency = 0.78 + math.random() * 0.15
                task.wait(0.03 + math.random() * 0.04)
            end
        end)
    end

    local function SetFlashForPlayer(player, enabled)
        if not player then return end

        if enabled then
            if FlashStates[player.Name] then return end
            local state = { objects = {} }
            FlashStates[player.Name] = state

            state.characterConnection = player.CharacterAdded:Connect(function(character)
                character:WaitForChild("HumanoidRootPart", 10)
                task.wait(0.15)
                if FlashStates[player.Name] == state then
                    ApplyFlashToPlayer(player, state)
                end
            end)

            ApplyFlashToPlayer(player, state)
        else
            local state = FlashStates[player.Name]
            if not state then return end
            FlashStates[player.Name] = nil

            if state.characterConnection then
                state.characterConnection:Disconnect()
            end
            ClearFlashObjects(state)

            if player == LocalPlayer then
                local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                local original = state.originalWalkSpeeds and state.originalWalkSpeeds[player.Character]
                if humanoid and original ~= nil then
                    humanoid.WalkSpeed = original
                end
            end
        end
    end

    local function ToggleFlashForPlayer(player)
        if not player then return end
        SetFlashForPlayer(player, FlashStates[player.Name] == nil)
    end

    Players.PlayerRemoving:Connect(function(player)
        if FlashStates[player.Name] then
            SetFlashForPlayer(player, false)
        end
    end)


    -- Efeitos 3D do Sukuna importados do Fantasma1l.
    local CLEAVE_LOW = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    local SHRINE_YAW = 0
    local SHRINE_Y = 13
    local SUK_SHRINE = "18726352770"
    local SUK_AUDIO = "rbxassetid://6590147536"



    -- ============================================================
    -- GOJO DOMAIN: VAZIO ILIMITADO v3 (Fantasma1l)
    -- Implementação visual e sequência originais do Fantasma, integrada ao receptor do Admin.
    -- ============================================================
-- ================== EXPANSÃO DE DOMÍNIO (GOJO) - VAZIO ILIMITADO v3 (estilo Jujutsu Shenanigans) ==================
-- Sequência (baseada no vídeo de referência):
--  1) pose do Gojo + esfera preta + brilho (bloom) branco
--  2) tela branca -> você e o alvo MAIS PRÓXIMO são teleportados pro domínio
--  3) riscos magenta/roxo/vermelho irradiando num cosmos roxo
--  4) transição pro cosmos azul-turquesa com fumaça, respingos brancos e o BURACO NEGRO distante
--  5) alvo paralisado (chão invisível) e morrendo devagar em 5s -> domínio colapsa e todos voltam
GOJO = { busy = false, cancelFlag = false, cdEnd = 0, token = 0 }

do
    local TweenService = game:GetService("TweenService")
    local Debris       = game:GetService("Debris")
    local CUSTOM_ANIM_ID = "rbxassetid://15489784732"

    local function safePlayAnimation(character, animId)
        if not character then return nil end
        local hum = character:FindFirstChildOfClass("Humanoid")
        local animator = hum and (hum:FindFirstChildOfClass("Animator") or hum:FindFirstChild("Animator"))
        if not animator then return nil end
        local animation = Instance.new("Animation")
        animation.AnimationId = animId
        local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
        if ok and track then
            pcall(function() track:Play() end)
            return track
        end
        return nil
    end

    local function notify(title, content)
        pcall(function()
            WindUI:Notify({ Title = tostring(title), Content = tostring(content), Duration = 3 })
        end)
    end

    -- ======== CONFIGURAÇÃO ========
    local COOLDOWN    = 20     -- recarga (s) depois que a expansão termina
    local HOLD_TIME   = 9.5    -- tempo do domínio depois da abertura (alvo paralisado até o fim) -> duração total ~15s
    local MAX_DIST    = 600    -- distância máxima pra achar o alvo mais próximo
    local HOLE_STUDS  = 150    -- diâmetro do buraco negro (como na imagem de referência)
    local GOJO_SOUND  = "rbxassetid://6667923288"   -- música que toca quando a expansão ativa
    local COSMOS_SKY  = "108682468477856"          -- skybox do domínio (some quando a expansão termina)
    local LOW         = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

    local C_WHITE  = Color3.new(1, 1, 1)
    local C_CYAN   = Color3.fromRGB(150, 220, 255)
    local WHITE, BLACK, OLIVE = C_WHITE, Color3.new(0, 0, 0), Color3.fromRGB(128, 128, 0)
    local LIGHT_KEYS = { "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "FogColor", "FogStart", "FogEnd", "ExposureCompensation" }
    local SMOKE_TEX = "rbxasset://textures/particles/smoke_main.dds"

    local RAINBOW = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.15, Color3.fromRGB(255, 220, 150)),
        ColorSequenceKeypoint.new(0.30, Color3.fromRGB(190, 255, 170)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(140, 220, 255)),
        ColorSequenceKeypoint.new(0.60, Color3.fromRGB(170, 140, 255)),
        ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 160, 220)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 255, 255)),
    })

    local function tw(obj, t, props, style, dir)
        local tween = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
        tween:Play()
        return tween
    end

    local function mkp(parent, size, cf, color, mat, transp, shape)
        local p = Instance.new("Part")
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
        if shape then p.Shape = shape end
        p.Size, p.CFrame, p.Color = size, cf, color
        p.Material = mat or Enum.Material.SmoothPlastic
        p.Transparency = transp or 0
        p.Parent = parent
        return p
    end

    -- ======== BURACO NEGRO (BillboardGui - o seu código, sempre encara a câmera) ========
    local function circle(parent, scale, color, z, transp)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(.5, .5)
        f.Position = UDim2.fromScale(.5, .5)
        f.Size = UDim2.fromScale(scale, scale)
        f.BackgroundColor3 = color
        f.BackgroundTransparency = transp or 0
        f.BorderSizePixel = 0
        f.ZIndex = z
        Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
        f.Parent = parent
        return f
    end
    local function ring(parent, scale, thickness, color, z, transp)
        local f = circle(parent, scale, color, z, 1)
        local s = Instance.new("UIStroke", f)
        s.Color = color; s.Thickness = thickness; s.Transparency = transp or 0
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        return f, s
    end

    local function buildBlackHoleBillboard(adornee, studs)
        local bb = Instance.new("BillboardGui")
        bb.Name = "VoidEye"
        bb.Adornee = adornee
        bb.Size = UDim2.fromScale(studs, studs)   -- tamanho em studs
        bb.LightInfluence = 0
        bb.AlwaysOnTop = false
        bb.MaxDistance = 100000
        bb.ResetOnSpawn = false
        bb.Parent = LocalPlayer:WaitForChild("PlayerGui")

        local rootF = Instance.new("Frame", bb)
        rootF.Size = UDim2.fromScale(1, 1)
        rootF.BackgroundTransparency = 1
        rootF.Name = "Root"

        local L = {}
        L.glow = circle(rootF, 1.0, Color3.fromRGB(120, 160, 255), 1, .85)
        local gg = Instance.new("UIGradient", L.glow)
        gg.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, .2), NumberSequenceKeypoint.new(.5, .7), NumberSequenceKeypoint.new(1, .2)
        })

        -- anel dourado fino (como no vídeo) + anéis bege/oliva (como na imagem)
        L.gold, L.goldStroke = ring(rootF, .95, 7, Color3.fromRGB(255, 225, 90), 2, .1)
        L.olive, L.oliveStroke = ring(rootF, .9, 18, OLIVE, 2, .15)
        local og = Instance.new("UIGradient", L.oliveStroke)
        og.Color = ColorSequence.new(Color3.fromRGB(230, 225, 190), Color3.fromRGB(150, 145, 100))
        L.oliveGrad = og
        L.olive2, L.olive2Stroke = ring(rootF, .82, 6, Color3.fromRGB(240, 236, 210), 2, .3)

        L.rainbow, L.rainbowStroke = ring(rootF, .74, 10, WHITE, 3, 0)
        L.rainbowGrad = Instance.new("UIGradient", L.rainbowStroke)
        L.rainbowGrad.Color = RAINBOW
        L.rainbowGrad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.35, .1),
            NumberSequenceKeypoint.new(.6, .75), NumberSequenceKeypoint.new(.85, .2), NumberSequenceKeypoint.new(1, 0)
        })
        L.rainbowThin, L.rainbowThinStroke = ring(rootF, .7, 3, WHITE, 3, 0)
        L.rainbowThinGrad = Instance.new("UIGradient", L.rainbowThinStroke)
        L.rainbowThinGrad.Color = RAINBOW

        L.swirl = circle(rootF, .68, Color3.fromRGB(150, 160, 210), 4, 0)
        L.swirlGrad = Instance.new("UIGradient", L.swirl)
        L.swirlGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 235, 255)),
            ColorSequenceKeypoint.new(.25, Color3.fromRGB(90, 100, 150)),
            ColorSequenceKeypoint.new(.5, Color3.fromRGB(200, 210, 245)),
            ColorSequenceKeypoint.new(.75, Color3.fromRGB(70, 80, 130)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(230, 235, 255)),
        })

        L.wisps = {}
        for i = 1, 6 do
            local w, ws = ring(rootF, .66 - i * .025, 4 + (i % 3) * 2, WHITE, 5, .35)
            local wg = Instance.new("UIGradient", ws)
            wg.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.2, .2),
                NumberSequenceKeypoint.new(.45, 1), NumberSequenceKeypoint.new(1, 1)
            })
            wg.Rotation = i * 60
            L.wisps[i] = { g = wg, speed = (40 + i * 18) * (i % 2 == 0 and -1 or 1) }
        end

        L.coreEdge = circle(rootF, .43, Color3.fromRGB(20, 22, 40), 6, .3)
        L.core = circle(rootF, .4, BLACK, 7, 0)

        L.splats = {}
        for i = 1, 26 do
            local ang = math.random() * math.pi * 2
            local d = .1 + math.random() * .32
            local s = .015 + math.random() * .05
            local sp = Instance.new("Frame", rootF)
            sp.AnchorPoint = Vector2.new(.5, .5)
            sp.Position = UDim2.fromScale(.5 + math.cos(ang) * d, .5 + math.sin(ang) * d)
            sp.Size = UDim2.fromScale(s * (1 + math.random() * 1.5), s)
            sp.Rotation = math.random(0, 360)
            sp.BackgroundColor3 = WHITE
            sp.BackgroundTransparency = 0
            sp.BorderSizePixel = 0
            sp.ZIndex = 8
            Instance.new("UICorner", sp).CornerRadius = UDim.new(1, 0)
            L.splats[i] = sp
        end

        -- mancha branca GRANDE no centro (aparece no impacto, como na imagem de referência)
        L.splash = {}
        local function blob(x, y, w, h, rot)
            local f = Instance.new("Frame")
            f.AnchorPoint = Vector2.new(.5, .5)
            f.Position = UDim2.fromScale(x, y)
            f.Size = UDim2.fromScale(0, 0)
            f.Rotation = rot or 0
            f.BackgroundColor3 = WHITE
            f.BorderSizePixel = 0
            f.ZIndex = 9
            Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
            f.Parent = rootF
            L.splash[#L.splash + 1] = { f = f, w = w, h = h }
        end
        for _ = 1, 26 do
            local a, d = math.random() * math.pi * 2, math.random() * .13
            local s = .05 + math.random() * .11
            blob(.5 + math.cos(a) * d, .5 + math.sin(a) * d, s * (1 + math.random()), s, math.random(0, 360))
        end
        for _ = 1, 34 do
            local a, d = math.random() * math.pi * 2, .12 + math.random() * .3
            local s = .01 + math.random() * .035
            blob(.5 + math.cos(a) * d, .5 + math.sin(a) * d, s * (1 + math.random() * 2), s, math.random(0, 360))
        end
        for _ = 1, 8 do
            local a, d = math.random() * math.pi * 2, .15 + math.random() * .25
            blob(.5 + math.cos(a) * d, .5 + math.sin(a) * d, .12 + math.random() * .1, .008, math.deg(a))
        end

        rootF.Size = UDim2.fromScale(0, 0)
        rootF.AnchorPoint = Vector2.new(.5, .5)
        rootF.Position = UDim2.fromScale(.5, .5)
        return bb, rootF, L
    end

    GOJO.buildHole = buildBlackHoleBillboard

    -- ======== CONTROLE ========
    function GOJO.cancel()
        if GOJO.busy then GOJO.cancelFlag = true end
    end

    function GOJO.cancelAll()
        GOJO.cancel()
        -- O cancelamento local é tratado pelo token da própria expansão.
    end

    function GOJO.cooldownLeft()
        return math.max(GOJO.cdEnd - os.clock(), 0)
    end

    -- alvo mais próximo entre quem usa o hub (só eles podem ser teleportados)
    function GOJO.findNearest()
        local myChar = LocalPlayer.Character
        local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myHrp then return nil end
        local best, bestD = nil, MAX_DIST
        for _, plr in ipairs(Players:GetPlayers()) do
            local name = plr.Name
            if name ~= LocalPlayer.Name then
                local c = plr and plr.Character
                local h = c and c:FindFirstChild("HumanoidRootPart")
                local hm = c and c:FindFirstChildOfClass("Humanoid")
                if h and hm and hm.Health > 0 then
                    local d = (h.Position - myHrp.Position).Magnitude
                    if d < bestD then best, bestD = name, d end
                end
            end
        end
        return best
    end

    -- target = "NEAREST" (alvo mais próximo) ou o nome de um jogador
    function GOJO.cast(target)
        if not target or target == "" then return false end
        if GOJO.busy then notify("Gojo", "A expansão já está ativa.") return false end
        local left = GOJO.cooldownLeft()
        if left > 0 then notify("Gojo", "Em recarga: " .. math.ceil(left) .. "s") return false end

        local name = target
        if string.upper(target) == "NEAREST" then
            name = GOJO.findNearest()
            if not name then
                notify("Gojo", "Nenhum jogador com o hub por perto.")
                return false
            end
        end
        task.spawn(function() pcall(GOJO.run, LocalPlayer.Name, name) end)
        -- O comando de rede é enviado pelo sistema de comandos do Night Hub Admin.
        return true
    end

    -- ======== A EXPANSÃO ========
    function GOJO.run(senderName, targetName)
        local sp = Players:FindFirstChild(senderName)
        local sc = sp and sp.Character
        local sh = sc and sc:FindFirstChild("HumanoidRootPart")
        local sHum = sc and sc:FindFirstChildOfClass("Humanoid")
        if GOJO.busy or not sh or not sHum or sHum.Health <= 0 then return end
        -- Domínio Gojo independente do sistema de Sukuna do Admin.
        GOJO.busy = true
        GOJO.cancelFlag = false
        GOJO.token += 1
        local token = GOJO.token

        local tname = string.lower(tostring(targetName or ""))
        GOJO.casterName = senderName
        GOJO.currentTarget = tname
        local iAmCaster = (senderName == LocalPlayer.Name)
        local nameIsMe = (string.lower(LocalPlayer.Name) == tname or string.lower(LocalPlayer.DisplayName) == tname)
        local selfCast = iAmCaster and nameIsMe          -- você escolheu o seu próprio nome: só pra ver o domínio (não paralisa nem mata você)
        local iAmTarget = nameIsMe and not iAmCaster     -- você é a vítima de outro jogador
        local participant = iAmCaster or iAmTarget

        local myChar = LocalPlayer.Character
        local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
        if participant and (not myHrp or not myHum or myHum.Health <= 0) then
            GOJO.busy = false
            return
        end
        local casterPos = sh.Position
        local near = participant or (myHrp ~= nil and (myHrp.Position - casterPos).Magnitude <= 300)

        local function alive()
            return GOJO.token == token and not GOJO.cancelFlag
                and sc.Parent ~= nil and sh.Parent ~= nil and sHum.Health > 0
        end

        -- layout do domínio (longe do mapa, no céu)
        local C = Vector3.new(((tonumber(sp.UserId) or 0) % 40) * 800, 6000, 0)
        local casterSpot = CFrame.lookAt(C + Vector3.new(-6, 4, -12), C + Vector3.new(-6, 4, 80))
        local targetSpot = CFrame.lookAt(C + Vector3.new(7, 4, 8), C + Vector3.new(7, 4, 90))
        local holeC = C + Vector3.new(0, 18, 118)

        local oldWS = myHum and myHum.WalkSpeed or 16
        local oldJP = myHum and myHum.JumpPower or 50
        local oldCasterWS = sHum.WalkSpeed

        local folder = Instance.new("Folder")
        folder.Name = "GojoDomain"
        folder.Parent = workspace

        local cam = workspace.CurrentCamera
        local oldFov = cam and cam.FieldOfView or 70
        local renderName = "GojoRender" .. tostring(math.random(1, 1000000))
        local saved, hiddenAtm, hiddenSky = {}, {}, {}
        local cc, bloom, gui, flash, domainSky, bb, domainSnd
        local running, paralyzed, teleported = true, false, false
        local frozen = {}
        local casterTrack
        local returnCF
        local aimFrames = 0
        local oldLook = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
        local T0 = os.clock()

        local function waitUntil(t)
            while alive() and os.clock() - T0 < t do task.wait() end
            return alive()
        end

        local ok, err = pcall(function()
            -- ===== 1) ESFERA PRETA no local original (todos que estão perto veem) =====
            if near then
                local sphere = mkp(folder, Vector3.new(1, 1, 1), CFrame.new(casterPos), BLACK, nil, 0, Enum.PartType.Ball)
                local shell = mkp(folder, Vector3.new(1, 1, 1), CFrame.new(casterPos), C_CYAN, Enum.Material.Neon, 0.85, Enum.PartType.Ball)
                tw(sphere, 0.8, { Size = Vector3.new(24, 24, 24) }, Enum.EasingStyle.Back)
                tw(shell, 0.8, { Size = Vector3.new(28, 28, 28) }, Enum.EasingStyle.Back)
                task.delay(1.15, function()
                    pcall(function()
                        tw(sphere, 0.35, { Size = Vector3.new(1, 1, 1) })
                        tw(shell, 0.35, { Size = Vector3.new(1, 1, 1), Transparency = 1 })
                    end)
                end)
                if casterTrack == nil then casterTrack = safePlayAnimation(sc, CUSTOM_ANIM_ID) end
            end
            if iAmCaster then sHum.WalkSpeed = 0 end

            if GOJO_SOUND ~= "" and near then
                domainSnd = Instance.new("Sound")
                domainSnd.SoundId, domainSnd.Volume = GOJO_SOUND, 4
                domainSnd.Looped = false
                -- quem vai pro domínio ouve sem perder volume pela distância; os outros ouvem do Gojo
                domainSnd.Parent = participant and game:GetService("SoundService") or sh
                domainSnd:Play()
                Debris:AddItem(domainSnd, 60)
            end

            -- ===== preparação de quem vai pro domínio (você e o alvo) =====
            local lineData, smokes, splashE, stars = {}, {}, {}, nil
            local inkGroup
            local holeOpened, linesOn, ringT0 = false, false, 0
            local L

            local function setLook(kind, t)
                local p
                if kind == "A" then
                    p = { Ambient = Color3.fromRGB(70, 25, 100), OutdoorAmbient = Color3.fromRGB(50, 20, 85), Brightness = 0.3,
                          ClockTime = 0, FogColor = Color3.fromRGB(22, 6, 40), FogStart = 120, FogEnd = 1000, ExposureCompensation = 0 }
                else
                    p = { Ambient = Color3.fromRGB(25, 55, 85), OutdoorAmbient = Color3.fromRGB(18, 40, 70), Brightness = 0.3,
                          ClockTime = 0, FogColor = Color3.fromRGB(3, 12, 22), FogStart = 250, FogEnd = 1800, ExposureCompensation = 0 }
                end
                pcall(function()
                    if t <= 0 then
                        for k, v in pairs(p) do Lighting[k] = v end
                    else
                        tw(Lighting, t, p)
                    end
                end)
            end

            if participant then
                for _, k in ipairs(LIGHT_KEYS) do pcall(function() saved[k] = Lighting[k] end) end
                pcall(function()
                    for _, c in ipairs(Lighting:GetChildren()) do
                        if c:IsA("Atmosphere") then table.insert(hiddenAtm, c) c.Parent = nil
                        elseif c:IsA("Sky") then table.insert(hiddenSky, c) c.Parent = nil end
                    end
                end)

                local pg = LocalPlayer:WaitForChild("PlayerGui", 3)
                gui = Instance.new("ScreenGui")
                gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "GojoDomainGui", true, false, 60
                gui.Parent = pg
                flash = Instance.new("Frame")
                flash.Size = UDim2.new(1, 0, 1, 0)
                flash.BackgroundColor3, flash.BorderSizePixel = C_WHITE, 0
                flash.BackgroundTransparency = 1
                flash.ZIndex = 100
                flash.Parent = gui

                cc = Instance.new("ColorCorrectionEffect")
                cc.Parent = Lighting
                bloom = Instance.new("BloomEffect")
                bloom.Intensity, bloom.Size, bloom.Threshold = 0, 40, 0.8
                bloom.Parent = Lighting
                tw(bloom, 1.0, { Intensity = 2.2, Size = 60 })   -- brilho branco da abertura
                if cam then tw(cam, 1.0, { FieldOfView = oldFov - 12 }) end

                -- --- céu/cosmos ---
                domainSky = Instance.new("Sky")
                domainSky.Name = "GojoCosmos"
                local face = ""
                if COSMOS_SKY ~= "" then face = resolveImage(COSMOS_SKY) end
                domainSky.SkyboxBk, domainSky.SkyboxDn, domainSky.SkyboxFt = face, face, face
                domainSky.SkyboxLf, domainSky.SkyboxRt, domainSky.SkyboxUp = face, face, face
                domainSky.StarCount = 4000
                domainSky.CelestialBodiesShown = false
                domainSky.Parent = Lighting
                task.spawn(function()
                    pcall(function()
                        game:GetService("ContentProvider"):PreloadAsync({ domainSky })
                    end)
                end)

                -- --- chão INVISÍVEL (mas sólido) e barreiras invisíveis ---
                local function solid(size, off)
                    local b = mkp(folder, size, CFrame.new(C + off), C_WHITE, nil, 1)
                    b.CanCollide = true
                end
                solid(Vector3.new(170, 4, 170), Vector3.new(0, -2, 0))
                solid(Vector3.new(4, 260, 170), Vector3.new(-85, 110, 0))
                solid(Vector3.new(4, 260, 170), Vector3.new(85, 110, 0))
                solid(Vector3.new(170, 260, 4), Vector3.new(0, 110, -85))
                solid(Vector3.new(170, 260, 4), Vector3.new(0, 110, 85))
                solid(Vector3.new(170, 4, 170), Vector3.new(0, 240, 0))

                -- --- estrelas ---
                local starPart = mkp(folder, Vector3.new(460, 460, 460), CFrame.new(C + Vector3.new(0, 100, 0)), C_WHITE, nil, 1)
                stars = Instance.new("ParticleEmitter")
                pcall(function()
                    stars.Shape = Enum.ParticleEmitterShape.Box
                    stars.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
                    stars.ShapeInOut = Enum.ParticleEmitterShapeInOut.InAndOut
                end)
                stars.Rate = LOW and 20 or 45
                stars.Lifetime = NumberRange.new(6, 10)
                stars.Speed = NumberRange.new(0, 2)
                stars.Size = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 5),
                    NumberSequenceKeypoint.new(0.8, 5), NumberSequenceKeypoint.new(1, 0) })
                stars.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, C_WHITE), ColorSequenceKeypoint.new(0.6, C_CYAN),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 150, 255)) })
                stars.LightEmission, stars.LightInfluence = 1, 0
                stars.Parent = starPart
                stars:Emit(LOW and 80 or 200)

                -- --- riscos magenta/roxo/vermelho (fase da ativação) ---
                local cols = { Color3.fromRGB(255, 40, 220), Color3.fromRGB(180, 50, 255), Color3.fromRGB(255, 45, 90), Color3.fromRGB(255, 170, 255) }
                for i = 1, (LOW and 36 or 70) do
                    local side = (i % 2 == 0) and 1 or -1
                    local V = C + Vector3.new(0, 20, 320 * side)
                    local d = Vector3.new((math.random() - 0.5) * 1.8, (math.random() - 0.5) * 1.2, -side * (0.5 + math.random() * 0.8)).Unit
                    local len = 60 + math.random() * 160
                    local p = mkp(folder, Vector3.new(0.5, 0.5, len), CFrame.new(V), cols[math.random(#cols)], Enum.Material.Neon, 1)
                    lineData[i] = { part = p, V = V, d = d, r = 60 + math.random() * 500, sp = 260 + math.random() * 420 }
                end

                -- --- fumaça azul-turquesa do cosmos (fase final) ---
                local teal = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 140, 170)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(30, 80, 115)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 30, 55)) })
                local nSmoke = LOW and 7 or 12
                for i = 1, nSmoke do
                    local a = (i / nSmoke) * math.pi * 2
                    local rad = 200 + math.random() * 120
                    local pos = C + Vector3.new(math.cos(a) * rad, 20 + math.random() * 120, math.sin(a) * rad)
                    local sPart = mkp(folder, Vector3.new(4, 4, 4), CFrame.new(pos), C_WHITE, nil, 1)
                    local e = Instance.new("ParticleEmitter")
                    e.Texture = SMOKE_TEX
                    e.Rate = LOW and 1.2 or 2.5
                    e.Lifetime = NumberRange.new(14, 20)
                    e.Speed = NumberRange.new(2, 6)
                    e.SpreadAngle = Vector2.new(180, 180)
                    e.Rotation = NumberRange.new(0, 360)
                    e.RotSpeed = NumberRange.new(-6, 6)
                    e.Drag = 0.5
                    e.LightEmission, e.LightInfluence = 0.35, 0
                    e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 160), NumberSequenceKeypoint.new(1, 320) })
                    e.Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.55),
                        NumberSequenceKeypoint.new(0.75, 0.7), NumberSequenceKeypoint.new(1, 1) })
                    e.Color = teal
                    e.Enabled = false
                    e.Parent = sPart
                    smokes[#smokes + 1] = e
                end

                -- --- respingos brancos (lado direito, como no vídeo) ---
                for _, off in ipairs({ Vector3.new(130, 30, 110), Vector3.new(105, -10, 135), Vector3.new(150, 60, 140) }) do
                    local sPart = mkp(folder, Vector3.new(4, 4, 4), CFrame.new(C + off), C_WHITE, nil, 1)
                    local e = Instance.new("ParticleEmitter")
                    e.Texture = SMOKE_TEX
                    e.Rate = LOW and 3 or 6
                    e.Lifetime = NumberRange.new(4, 7)
                    e.Speed = NumberRange.new(4, 14)
                    e.SpreadAngle = Vector2.new(180, 180)
                    e.Rotation = NumberRange.new(0, 360)
                    e.RotSpeed = NumberRange.new(-40, 40)
                    e.Drag = 1.2
                    e.LightEmission, e.LightInfluence = 0.8, 0
                    e.Size = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 14), NumberSequenceKeypoint.new(0.5, 32), NumberSequenceKeypoint.new(1, 44) })
                    e.Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.1),
                        NumberSequenceKeypoint.new(0.7, 0.45), NumberSequenceKeypoint.new(1, 1) })
                    e.Color = ColorSequence.new(C_WHITE, Color3.fromRGB(200, 225, 245))
                    e.Enabled = false
                    e.Parent = sPart
                    splashE[#splashE + 1] = e
                end

                -- --- tinta branca pintada ao fundo do domínio (manchas brancas como na referência) ---
                do
                    local backWall = mkp(folder, Vector3.new(900, 450, 1), CFrame.new(C + Vector3.new(0, 90, 360)), C_WHITE, nil, 1)
                    local sgui = Instance.new("SurfaceGui")
                    sgui.Face = Enum.NormalId.Front
                    sgui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
                    sgui.CanvasSize = Vector2.new(1800, 900)
                    sgui.LightInfluence = 0
                    sgui.AlwaysOnTop = false
                    sgui.Parent = backWall
                    inkGroup = Instance.new("CanvasGroup")
                    inkGroup.Size = UDim2.fromScale(1, 1)
                    inkGroup.BackgroundTransparency = 1
                    inkGroup.GroupTransparency = 1
                    inkGroup.Parent = sgui
                    local function blob(cx, cy, px, col, tr)
                        local f = Instance.new("Frame")
                        f.AnchorPoint = Vector2.new(0.5, 0.5)
                        f.Position = UDim2.fromScale(cx, cy)
                        f.Size = UDim2.fromOffset(px, px * (0.7 + math.random() * 0.6))
                        f.Rotation = math.random(0, 360)
                        f.BackgroundColor3 = col
                        f.BackgroundTransparency = tr
                        f.BorderSizePixel = 0
                        Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
                        f.Parent = inkGroup
                    end
                    for _ = 1, (LOW and 7 or 12) do
                        local cx, cy = 0.06 + math.random() * 0.88, 0.1 + math.random() * 0.8
                        for _ = 1, 9 do
                            local a, d = math.random() * math.pi * 2, math.random() * 0.07
                            local bx, by = cx + math.cos(a) * d * 0.5, cy + math.sin(a) * d
                            local px = 40 + math.random() * 150
                            blob(bx, by, px * 1.5, Color3.fromRGB(190, 225, 255), 0.6)   -- brilho azulado em volta
                            blob(bx, by, px, C_WHITE, 0.03)                                -- mancha branca
                        end
                    end
                end

                -- --- loop visual único ---
                local rt0 = os.clock()
                RunService:BindToRenderStep(renderName, Enum.RenderPriority.Camera.Value + 1, function(dt)
                    local t = os.clock() - rt0
                    if aimFrames > 0 and cam and myHrp and myHrp.Parent then
                        -- vira a câmera pro buraco negro (sem isso o alvo olhava pro lado errado e via só preto)
                        aimFrames -= 1
                        local p = myHrp.Position
                        cam.CFrame = CFrame.lookAt(p + Vector3.new(0, 4, -13), p + Vector3.new(0, 6, 40))
                    end
                    if linesOn then
                        for _, ln in ipairs(lineData) do
                            ln.r += ln.sp * dt
                            if ln.r > 650 then ln.r = 40 end
                            local pos = ln.V + ln.d * ln.r
                            ln.part.CFrame = CFrame.lookAt(pos, pos + ln.d)
                        end
                    end
                    if L then
                        L.rainbowGrad.Rotation = (L.rainbowGrad.Rotation + 22 * dt) % 360
                        L.swirlGrad.Rotation = (L.swirlGrad.Rotation - 12 * dt) % 360
                        for _, w in ipairs(L.wisps) do
                            w.g.Rotation = (w.g.Rotation + w.speed * dt) % 360
                        end
                    end
                    if iAmTarget and paralyzed and cam then
                        cam.FieldOfView = oldFov + math.sin(t * 7) * 3
                        cam.CFrame = cam.CFrame * CFrame.Angles(
                            (math.random() - 0.5) * 0.008, (math.random() - 0.5) * 0.008, (math.random() - 0.5) * 0.012)
                    end
                end)
            end

            -- ===== 2) BRILHO BRANCO -> TELA BRANCA -> TELEPORTE =====
            if not waitUntil(0.9) then return end
            if flash then tw(flash, 0.25, { BackgroundTransparency = 0 }) end

            if not waitUntil(1.15) then return end
            if participant then
                returnCF = myHrp.CFrame
                myHrp.AssemblyLinearVelocity = Vector3.zero
                myHrp.CFrame = iAmCaster and casterSpot or targetSpot
                teleported = true
                aimFrames = 12
                if iAmTarget then
                    myHrp.Anchored = true
                    myHum.WalkSpeed, myHum.JumpPower = 0, 0
                    pcall(function() myHum.JumpHeight = 0 end)
                    pcall(function()
                        local an = myHum:FindFirstChildOfClass("Animator") or myHum
                        for _, tr in ipairs(an:GetPlayingAnimationTracks()) do
                            tr:AdjustSpeed(0)
                            table.insert(frozen, tr)
                        end
                    end)
                    paralyzed = true
                end
                setLook("A", 0)
                tw(cc, 0.6, { TintColor = Color3.fromRGB(255, 190, 255), Saturation = 0.25, Contrast = 0.2 })
                tw(bloom, 0.6, { Intensity = 0.9, Size = 30 })
                linesOn = true
                for _, ln in ipairs(lineData) do tw(ln.part, 0.5, { Transparency = 0.1 }) end
                tw(flash, 1.1, { BackgroundTransparency = 1 })   -- a tela branca se dissolve nos riscos
                if cam then tw(cam, 1.1, { FieldOfView = oldFov }) end
            end

            -- ===== 3) RISCOS MAGENTA (pose do Gojo) até 4.0s =====
            if not waitUntil(4.0) then return end
            if casterTrack then pcall(function() casterTrack:Stop(0.5) end) end
            if iAmCaster then pcall(function() sHum.WalkSpeed = oldCasterWS end) end

            -- ===== 4) TRANSIÇÃO: névoa turquesa + buraco negro abrindo =====
            if participant then
                for _, ln in ipairs(lineData) do tw(ln.part, 0.9, { Transparency = 1 }) end
                task.delay(1.0, function() linesOn = false end)
                setLook("B", 1.2)
                tw(cc, 1.2, { TintColor = Color3.fromRGB(190, 225, 255), Saturation = 0.1, Contrast = 0.25 })
                for _, e in ipairs(smokes) do e.Enabled = true e:Emit(6) end
                for _, e in ipairs(splashE) do e.Enabled = true e:Emit(4) end

                local holeAnchor = mkp(folder, Vector3.new(1, 1, 1), CFrame.new(holeC), C_WHITE, nil, 1)
                local rootF
                bb, rootF, L = buildBlackHoleBillboard(holeAnchor, HOLE_STUDS)
                tw(rootF, 0.9, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Back)   -- abertura com impacto
                if inkGroup then tw(inkGroup, 1.4, { GroupTransparency = 0 }) end
                if cam then
                    tw(cam, 0.3, { FieldOfView = oldFov - 8 })
                    task.delay(0.35, function()
                        if running and cam then tw(cam, 1.2, { FieldOfView = oldFov }, Enum.EasingStyle.Quint) end
                    end)
                end
            end

            -- ===== 5) ALVO PARALISADO, MORRENDO EM HOLD_TIME SEGUNDOS =====
            if not waitUntil(5.2) then return end
            if participant and L then
                task.delay(0.4, function()
                    if not running then return end
                    for _, s in ipairs(L.splash) do
                        task.delay(math.random() * 0.25, function()
                            if running and s.f.Parent then
                                tw(s.f, 0.35, { Size = UDim2.fromScale(s.w, s.h) }, Enum.EasingStyle.Back)
                            end
                        end)
                    end
                end)
            end
            local h0 = (iAmTarget and myHum) and myHum.Health or 0
            local st = os.clock()
            while alive() and os.clock() - st < HOLD_TIME do
                if iAmTarget and myHum and myHum.Parent and myHum.Health > 0 then
                    local a = (os.clock() - st) / HOLD_TIME
                    myHum.Health = math.min(myHum.Health, h0 * (1 - a))
                end
                task.wait()
            end
            if alive() and iAmTarget and myHum and myHum.Parent then
                if myHrp then myHrp.Anchored = false end
                paralyzed = false
                myHum.Health = 0
            end
        end)
        if not ok then warn("[Gojo] " .. tostring(err)) end

        -- ===== 6) FINAL: clarão, todo mundo volta pro lugar, tudo é limpo =====
        running = false
        pcall(function() RunService:UnbindFromRenderStep(renderName) end)
        pcall(function()
            if flash then
                flash.BackgroundColor3, flash.BackgroundTransparency = C_WHITE, 0.15
            end
            task.wait(0.2)
            if participant and teleported and returnCF and myHrp and myHrp.Parent and myHum and myHum.Health > 0 then
                myHrp.AssemblyLinearVelocity = Vector3.zero
                myHrp.CFrame = returnCF
                if cam then
                    for _ = 1, 6 do
                        local p = myHrp.Position
                        cam.CFrame = CFrame.lookAt(p - oldLook * 12 + Vector3.new(0, 3, 0), p + oldLook * 40)
                        RunService.RenderStepped:Wait()
                    end
                end
            end
        end)
        pcall(function()
            if iAmTarget then
                if myHrp and myHrp.Parent and paralyzed then myHrp.Anchored = false end
                if myHum and myHum.Parent then myHum.WalkSpeed, myHum.JumpPower = oldWS, oldJP end
                for _, tr in ipairs(frozen) do pcall(function() tr:AdjustSpeed(1) end) end
                paralyzed = false
            end
            if iAmCaster then sHum.WalkSpeed = oldCasterWS end
            if casterTrack then casterTrack:Stop(0.3) end
        end)
        pcall(function() if cam then cam.FieldOfView = oldFov end end)
        pcall(function() folder:Destroy() end)
        pcall(function() if bb then bb:Destroy() end end)
        pcall(function() if domainSky then domainSky:Destroy() end end)
        pcall(function()
            if domainSnd then
                tw(domainSnd, 0.8, { Volume = 0 })
                Debris:AddItem(domainSnd, 1)
            end
        end)
        pcall(function() if cc then cc:Destroy() end end)
        pcall(function() if bloom then bloom:Destroy() end end)
        for k, v in pairs(saved) do pcall(function() Lighting[k] = v end) end
        for _, a in ipairs(hiddenAtm) do pcall(function() a.Parent = Lighting end) end
        for _, a in ipairs(hiddenSky) do pcall(function() a.Parent = Lighting end) end
        if flash then pcall(function() tw(flash, 0.9, { BackgroundTransparency = 1 }) end) end
        task.delay(1.0, function() pcall(function() if gui then gui:Destroy() end end) end)
        if iAmCaster then GOJO.cdEnd = os.clock() + COOLDOWN end
        GOJO.busy = false
    end
end



    local HollowPurpleFolder = nil
    local HollowPurpleSpawnPos = CFrame.new(50000, 303, 50000)

    local function BuildHollowPurpleMap()
        if HollowPurpleFolder and HollowPurpleFolder.Parent then return end
        HollowPurpleFolder = Instance.new("Folder")
        HollowPurpleFolder.Name = "HollowPurpleMap"
        HollowPurpleFolder.Parent = workspace

        Lighting.Ambient = Color3.fromRGB(10, 10, 25)
        Lighting.OutdoorAmbient = Color3.fromRGB(5, 5, 15)
        Lighting.Brightness = 0.8
        Lighting.FogEnd = 500
        Lighting.FogStart = 20
        Lighting.FogColor = Color3.fromRGB(10, 15, 35)

        local sky = Instance.new("Sky")
        sky.Name = "GalacticSky"
        sky.SkyboxBk = "rbxassetid://155146039"
        sky.SkyboxDn = "rbxassetid://155146039"
        sky.SkyboxFt = "rbxassetid://155146039"
        sky.SkyboxLf = "rbxassetid://155146039"
        sky.SkyboxRt = "rbxassetid://155146039"
        sky.SkyboxUp = "rbxassetid://155146039"
        sky.Parent = Lighting

        local mapSize = 400
        local baseY = 300

        local floorPart = Instance.new("Part")
        floorPart.Name = "HollowPurpleFloor"
        floorPart.Size = Vector3.new(mapSize, 1, mapSize)
        floorPart.Position = Vector3.new(50000, baseY, 50000)
        floorPart.Color = Color3.fromRGB(0, 180, 255)
        floorPart.Material = Enum.Material.Neon
        floorPart.Anchored = true
        floorPart.Parent = HollowPurpleFolder
    end

    local function TriggerHollowPurpleEffect(targetName)
        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        if not playerGui then return end

        local targetPlayer = Players:FindFirstChild(targetName)
        if not targetPlayer or not targetPlayer.Character then return end
        local targetHrp = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
        local localChar = LocalPlayer.Character
        if not localChar or not localChar:FindFirstChild("HumanoidRootPart") then return end
        local localHrp = localChar.HumanoidRootPart

        local localHum = localChar:FindFirstChildOfClass("Humanoid")
        local targetHum = targetPlayer.Character:FindFirstChildOfClass("Humanoid")

        localHrp.CFrame = targetHrp.CFrame * CFrame.new(0, 0, -4) * CFrame.Angles(0, math.rad(180), 0)
        task.wait(0.2)

        BuildHollowPurpleMap()

        localHrp.CFrame = HollowPurpleSpawnPos + Vector3.new(-3, 3, 0)
        if targetHrp then
            targetHrp.CFrame = HollowPurpleSpawnPos + Vector3.new(3, 3, 0)
        end

        local sound = Instance.new("Sound", workspace)
        sound.SoundId = "rbxassetid://82386158155875"
        sound.Volume = 10
        sound:Play()

        local sg = Instance.new("ScreenGui")
        sg.Name = "HollowPurpleGui"
        sg.IgnoreGuiInset = true
        sg.ResetOnSpawn = false
        sg.Parent = playerGui

        local textLabel = Instance.new("TextLabel")
        textLabel.Size = UDim2.fromScale(1, 1)
        textLabel.BackgroundTransparency = 1
        textLabel.Font = Enum.Font.GothamBlack
        textLabel.Text = "Domain Expansion"
        textLabel.TextColor3 = Color3.fromRGB(0, 200, 255)
        textLabel.TextStrokeTransparency = 0
        textLabel.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
        textLabel.TextSize = 50
        textLabel.TextTransparency = 0
        textLabel.Parent = sg

        task.spawn(function()
            task.wait(2.5)
            TweenService:Create(textLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
            task.wait(0.5)
            pcall(function() sound:Destroy() end)
        end)

        task.wait(1)

        local orbHolder = Instance.new("Model", workspace)
        orbHolder.Name = "HollowPurpleOrbs"

        local redBall = Instance.new("Part", orbHolder)
        redBall.Shape = Enum.PartType.Ball
        redBall.Size = Vector3.new(2, 2, 2)
        redBall.Position = localHrp.Position + Vector3.new(-2, 3, -3)
        redBall.Color = Color3.fromRGB(255, 0, 0)
        redBall.Material = Enum.Material.Neon
        redBall.Anchored = true
        redBall.CanCollide = false

        local blueBall = Instance.new("Part", orbHolder)
        blueBall.Shape = Enum.PartType.Ball
        blueBall.Size = Vector3.new(2, 2, 2)
        blueBall.Position = localHrp.Position + Vector3.new(2, 3, -3)
        blueBall.Color = Color3.fromRGB(0, 100, 255)
        blueBall.Material = Enum.Material.Neon
        blueBall.Anchored = true
        blueBall.CanCollide = false

        local chargeSound = Instance.new("Sound", workspace)
        chargeSound.SoundId = "rbxassetid://9063717772"
        chargeSound.Volume = 8
        chargeSound:Play()

        local tweenInfo = TweenInfo.new(1.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
        TweenService:Create(redBall, tweenInfo, {Position = localHrp.Position + Vector3.new(0, 3, -4), Size = Vector3.new(6, 6, 6), Color = Color3.fromRGB(138, 43, 226)}):Play()
        local blueTween = TweenService:Create(blueBall, tweenInfo, {Position = localHrp.Position + Vector3.new(0, 3, -4), Size = Vector3.new(6, 6, 6), Color = Color3.fromRGB(138, 43, 226)})
        blueTween:Play()

        blueTween.Completed:Wait()
        redBall:Destroy()
        blueBall:Destroy()

        local purpleBall = Instance.new("Part", workspace)
        purpleBall.Shape = Enum.PartType.Ball
        purpleBall.Size = Vector3.new(7, 7, 7)
        purpleBall.Position = localHrp.Position + Vector3.new(0, 3, -4)
        purpleBall.Color = Color3.fromRGB(140, 0, 255)
        purpleBall.Material = Enum.Material.Neon
        purpleBall.Anchored = true
        purpleBall.CanCollide = false

        task.wait(0.3)
        if targetHrp then
            local launchTween = TweenService:Create(purpleBall, TweenInfo.new(0.4, Enum.EasingStyle.Linear), {Position = targetHrp.Position})
            launchTween:Play()
            launchTween.Completed:Wait()
        end

        purpleBall:Destroy()

        if targetHrp then
            local bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = Vector3.new(math.random(-80000, 80000), 150000, math.random(-80000, 80000))
            bv.Parent = targetHrp
            task.wait(0.2)
            pcall(function() bv:Destroy() end)
        end

        pcall(function()
            if targetHum then
                targetHum.Health = 0
            else
                targetPlayer.Character:BreakJoints()
            end
        end)

        pcall(function() sg:Destroy() end)
    end

    local function TriggerSharinganEffect()
        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        if not playerGui then return end

        local sg = Instance.new("ScreenGui")
        sg.Name = "SharinganGui"
        sg.IgnoreGuiInset = true
        sg.ResetOnSpawn = false
        sg.Parent = playerGui

        local bgFrame = Instance.new("Frame")
        bgFrame.Size = UDim2.fromScale(1, 1)
        bgFrame.BackgroundColor3 = Color3.fromRGB(120, 0, 180)
        bgFrame.BackgroundTransparency = 0.2
        bgFrame.Parent = sg

        local imageLabel = Instance.new("ImageLabel")
        imageLabel.Size = UDim2.fromOffset(400, 400)
        imageLabel.Position = UDim2.new(0.5, -200, 0.5, -200)
        imageLabel.BackgroundTransparency = 1
        imageLabel.Image = "rbxassetid://94089399829471"
        imageLabel.ScaleType = Enum.ScaleType.Fit
        imageLabel.Parent = sg

        local sound = Instance.new("Sound", workspace)
        sound.SoundId = "rbxassetid://9063717772"
        sound.Volume = 10
        sound:Play()

        task.spawn(function()
            local startTime = tick()
            while tick() - startTime < 3 do
                if not imageLabel or not imageLabel.Parent then break end
                imageLabel.Rotation = imageLabel.Rotation + 12
                task.wait(0.02)
            end

            pcall(function() sound:Destroy() end)

            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart
                local bv = Instance.new("BodyVelocity")
                bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                bv.Velocity = Vector3.new(math.random(-150000, 150000), 300000, math.random(-150000, 150000))
                bv.Parent = hrp
                
                task.wait(0.15)
                pcall(function() bv:Destroy() end)
            end

            pcall(function()
                LocalPlayer.Character:BreakJoints()
            end)

            pcall(function()
                sg:Destroy()
            end)
        end)
    end

    local function TriggerC00lkiddMapEffect(targetName)
        local targetPlayer = Players:FindFirstChild(targetName)
        if not targetPlayer or not targetPlayer.Character then return end

        local sound = Instance.new("Sound")
        sound.SoundId = "rbxassetid://142930434"
        sound.Volume = 5
        sound.Looped = true
        sound.Parent = Workspace
        sound:Play()

        for _, desc in ipairs(Workspace:GetDescendants()) do
            if desc:IsA("BasePart") then
                for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
                    local exists = false
                    for _, child in ipairs(desc:GetChildren()) do
                        if child:IsA("Decal") and child.Texture == "rbxassetid://77872142365910" and child.Face == face then
                            exists = true
                            break
                        end
                    end

                    if not exists then
                        local decal = Instance.new("Decal")
                        decal.Texture = "rbxassetid://77872142365910"
                        decal.Face = face
                        decal.Parent = desc
                    end
                end
            end
        end
    end

    -- ============================================================
    -- LOOPKILL / FLOAT
    -- LoopKill repete o Kill no alvo enquanto estiver ativo.
    -- Float faz o alvo subir continuamente em direcao ao ceu.
    -- ============================================================
    local LoopKillActive = {}
    local FloatActive = {}
    local FloatVelocity = {}

    local function StopLoopKill(targetName)
        LoopKillActive[targetName] = nil
    end

    local function TriggerLoopKill(targetPlayer)
        if not targetPlayer then return end

        local targetName = targetPlayer.Name
        if LoopKillActive[targetName] then
            StopLoopKill(targetName)
            return
        end

        LoopKillActive[targetName] = true

        task.spawn(function()
            while LoopKillActive[targetName] and targetPlayer.Parent do
                local character = targetPlayer.Character
                if character then
                    pcall(function()
                        character:BreakJoints()
                    end)
                end
                task.wait(0.25)
            end
        end)
    end

    local function UnLoopKill(targetPlayer)
        if not targetPlayer then return end
        StopLoopKill(targetPlayer.Name)
    end

    local function TriggerFloat(targetPlayer)
        if not targetPlayer then return end

        local targetName = targetPlayer.Name
        if FloatActive[targetName] then
            FloatActive[targetName] = nil
            if FloatVelocity[targetName] then
                pcall(function() FloatVelocity[targetName]:Destroy() end)
                FloatVelocity[targetName] = nil
            end
            return
        end

        FloatActive[targetName] = true

        task.spawn(function()
            while FloatActive[targetName] and targetPlayer.Parent do
                local character = targetPlayer.Character
                local hrp = character and character:FindFirstChild("HumanoidRootPart")
                local hum = character and character:FindFirstChildOfClass("Humanoid")

                if hrp and hum and hum.Health > 0 then
                    local bv = FloatVelocity[targetName]
                    if not bv or not bv.Parent then
                        bv = Instance.new("BodyVelocity")
                        bv.Name = "NightHubFloat"
                        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                        bv.Velocity = Vector3.new(0, 65, 0)
                        bv.Parent = hrp
                        FloatVelocity[targetName] = bv
                    else
                        bv.Velocity = Vector3.new(0, 65, 0)
                    end
                end

                task.wait(0.1)
            end

            if FloatVelocity[targetName] then
                pcall(function() FloatVelocity[targetName]:Destroy() end)
                FloatVelocity[targetName] = nil
            end
        end)
    end

    local function UnFloat(targetPlayer)
        if not targetPlayer then return end

        local targetName = targetPlayer.Name
        FloatActive[targetName] = nil

        if FloatVelocity[targetName] then
            pcall(function() FloatVelocity[targetName]:Destroy() end)
            FloatVelocity[targetName] = nil
        end
    end

    -- ============================================================
    -- C00LKIDD RUSH
    -- C00lkidd em tamanho aproximado de um player, perseguindo o alvo.
    -- Spawn: 50 studs | Velocidade do C00lkidd: 22 | Speed do alvo: +2
    -- Ao encostar: jumpscare fullscreen + som de proximidade/jumpscare + kill.
    -- ============================================================
    local C00lkiddRushActive = false
    local C00lkiddRushConnection = nil
    local C00lkiddRushModel = nil
    local C00lkiddRushSpeedBoost = nil
    local C00LKIDD_RUSH_IMAGE = "rbxassetid://77872142365910"
    local C00LKIDD_RUSH_MUSIC = "rbxassetid://118324869664952"
    local C00LKIDD_RUSH_NEAR_SOUND = "rbxassetid://82347871291422"

    local function StopC00lkiddRush()
        C00lkiddRushActive = false

        if C00lkiddRushConnection then
            pcall(function() C00lkiddRushConnection:Disconnect() end)
            C00lkiddRushConnection = nil
        end

        if C00lkiddRushSpeedBoost then
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function()
                    hum.WalkSpeed = C00lkiddRushSpeedBoost
                end)
            end
            C00lkiddRushSpeedBoost = nil
        end

        if C00lkiddRushModel then
            pcall(function() C00lkiddRushModel:Destroy() end)
            C00lkiddRushModel = nil
        end
    end

    local function TriggerC00lkiddRushJumpscare()
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if not playerGui then return end

        local sg = Instance.new("ScreenGui")
        sg.Name = "NightHubC00lkiddRushJumpscare"
        sg.IgnoreGuiInset = true
        sg.ResetOnSpawn = false
        sg.DisplayOrder = 999999
        sg.Parent = playerGui

        local image = Instance.new("ImageLabel")
        image.Name = "C00lkidd"
        image.Size = UDim2.fromScale(1, 1)
        image.Position = UDim2.fromScale(0, 0)
        image.BackgroundTransparency = 1
        image.Image = C00LKIDD_RUSH_IMAGE
        image.ScaleType = Enum.ScaleType.Stretch
        image.Parent = sg

        local sound = Instance.new("Sound")
        sound.Name = "C00lkiddRushJumpscareSound"
        sound.SoundId = C00LKIDD_RUSH_NEAR_SOUND
        sound.Volume = 10
        sound.Parent = Workspace
        sound:Play()

        task.spawn(function()
            local started = tick()
            while tick() - started < 1.25 and image.Parent do
                image.ImageTransparency = (math.random(1, 5) == 1) and 0.15 or 0
                image.Rotation = math.random(-2, 2)
                task.wait(0.05)
            end
        end)

        task.wait(1.25)
        pcall(function() sound:Destroy() end)
        pcall(function() sg:Destroy() end)

        local char = LocalPlayer.Character
        if char then
            pcall(function() char:BreakJoints() end)
        end
    end

    local function TriggerC00lkiddRush()
        StopC00lkiddRush()

        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return end

        C00lkiddRushActive = true
        C00lkiddRushSpeedBoost = hum.WalkSpeed
        hum.WalkSpeed = C00lkiddRushSpeedBoost + 2

        local angle = math.random() * math.pi * 2
        local spawnOffset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * 50
        local spawnPos = hrp.Position + spawnOffset + Vector3.new(0, 2.5, 0)

        local model = Instance.new("Model")
        model.Name = "NightHubC00lkiddRush"
        model.Parent = Workspace
        C00lkiddRushModel = model

        local root = Instance.new("Part")
        root.Name = "C00lkiddRoot"
        root.Size = Vector3.new(2.4, 5.2, 0.2)
        root.Transparency = 1
        root.Anchored = true
        root.CanCollide = false
        root.CanTouch = false
        root.CanQuery = false
        root.CFrame = CFrame.lookAt(spawnPos, hrp.Position)
        root.Parent = model
        model.PrimaryPart = root

        local surface = Instance.new("SurfaceGui")
        surface.Name = "C00lkiddImage"
        surface.Face = Enum.NormalId.Front
        surface.AlwaysOnTop = true
        surface.LightInfluence = 0
        surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
        surface.PixelsPerStud = 45
        surface.Parent = root

        local image = Instance.new("ImageLabel")
        image.Size = UDim2.fromScale(1, 1)
        image.BackgroundTransparency = 1
        image.Image = C00LKIDD_RUSH_IMAGE
        image.ScaleType = Enum.ScaleType.Stretch
        image.Parent = surface

        local light = Instance.new("PointLight")
        light.Name = "C00lkiddRedLight"
        light.Color = Color3.fromRGB(255, 0, 0)
        light.Brightness = 3
        light.Range = 16
        light.Shadows = true
        light.Parent = root

        local music = Instance.new("Sound")
        music.Name = "C00lkiddRushMusic"
        music.SoundId = C00LKIDD_RUSH_MUSIC
        music.Volume = 4
        music.Looped = true
        music.Parent = root
        music:Play()

        local nearSound = Instance.new("Sound")
        nearSound.Name = "C00lkiddRushNearSound"
        nearSound.SoundId = C00LKIDD_RUSH_NEAR_SOUND
        nearSound.Volume = 8
        nearSound.Parent = root

        local lastRushSound = 0
        local rushSoundInterval = 2
        local catchDistance = 2.8

        C00lkiddRushConnection = RunService.Heartbeat:Connect(function(dt)
            if not C00lkiddRushActive then return end

            local currentChar = LocalPlayer.Character
            local currentHrp = currentChar and currentChar:FindFirstChild("HumanoidRootPart")
            local currentHum = currentChar and currentChar:FindFirstChildOfClass("Humanoid")
            if not currentHrp or not currentHum or currentHum.Health <= 0 or not root.Parent then
                StopC00lkiddRush()
                return
            end

            local enemyPos = root.Position
            local targetPos = currentHrp.Position + Vector3.new(0, 2.5, 0)
            local delta = targetPos - enemyPos
            local distance = delta.Magnitude

            if distance <= catchDistance then
                C00lkiddRushActive = false
                if C00lkiddRushConnection then
                    pcall(function() C00lkiddRushConnection:Disconnect() end)
                    C00lkiddRushConnection = nil
                end
                pcall(function() music:Stop() end)
                pcall(function() nearSound:Stop() end)
                task.spawn(function()
                    TriggerC00lkiddRushJumpscare()
                    StopC00lkiddRush()
                end)
                return
            end

            if distance > 0.05 then
                local direction = delta.Unit
                local nextPos = enemyPos + direction * math.min(22 * dt, distance)
                root.CFrame = CFrame.lookAt(nextPos, targetPos)
            end

            if tick() - lastRushSound >= rushSoundInterval then
                lastRushSound = tick()
                pcall(function()
                    nearSound.TimePosition = 0
                    nearSound:Play()
                end)
            end
        end)
    end

    local function CopyAvatarFrom(senderName)
        local senderPlayer = Players:FindFirstChild(senderName)
        local localChar = LocalPlayer.Character
        if not senderPlayer or not localChar then return false end

        local localHum = localChar:FindFirstChildOfClass("Humanoid")
        if not localHum then return false end

        local ok, desc = pcall(function()
            return Players:GetHumanoidDescriptionFromUserIdAsync(senderPlayer.UserId)
        end)

        if not ok or not desc then
            ok, desc = pcall(function()
                local senderChar = senderPlayer.Character
                local senderHum = senderChar and senderChar:FindFirstChildOfClass("Humanoid")
                return senderHum and senderHum:GetAppliedDescription()
            end)
        end

        if not desc then return false end

        local applied = pcall(function()
            if localHum.ApplyDescriptionReset then
                localHum:ApplyDescriptionReset(desc)
            else
                localHum:ApplyDescription(desc)
            end
        end)

        return applied
    end

    local function ApplyC00lkiddAvatar()
        local char = LocalPlayer.Character
        if not char then return false end

        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return false end

        local C00LKIDD_SHIRT = 14544753223
        local red = BrickColor.new("Really red")

        -- Primeiro aplica a aparência blocky e a camisa pelo HumanoidDescription.
        pcall(function()
            local desc = hum:GetAppliedDescription()

            desc.HatAccessory = ""
            desc.HairAccessory = ""
            desc.FaceAccessory = ""
            desc.NeckAccessory = ""
            desc.ShouldersAccessory = ""
            desc.FrontAccessory = ""
            desc.BackAccessory = ""
            desc.WaistAccessory = ""
            desc.EyebrowAccessory = ""
            desc.EyelashAccessory = ""

            desc.Shirt = C00LKIDD_SHIRT
            desc.Pants = 0
            desc.GraphicTShirt = 0

            desc.BodyTypeScale = 0
            desc.ProportionScale = 0
            desc.WidthScale = 1
            desc.HeightScale = 1
            desc.DepthScale = 1
            desc.HeadScale = 1

            desc.HeadColor = Color3.fromRGB(196, 0, 0)
            desc.TorsoColor = Color3.fromRGB(196, 0, 0)
            desc.LeftArmColor = Color3.fromRGB(196, 0, 0)
            desc.RightArmColor = Color3.fromRGB(196, 0, 0)
            desc.LeftLegColor = Color3.fromRGB(196, 0, 0)
            desc.RightLegColor = Color3.fromRGB(196, 0, 0)

            if hum.ApplyDescriptionReset then
                hum:ApplyDescriptionReset(desc)
            else
                hum:ApplyDescription(desc)
            end
        end)

        -- Aguarda a atualização do personagem antes da limpeza final.
        task.wait(0.35)
        char = LocalPlayer.Character or char

        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("Accessory")
                or child:IsA("Pants")
                or child:IsA("ShirtGraphic")
                or child:IsA("CharacterMesh") then
                child:Destroy()
            end
        end

        -- Garante que a camisa C00lkidd continue equipada depois do ApplyDescription.
        local shirt = char:FindFirstChildOfClass("Shirt")
        if not shirt then
            shirt = Instance.new("Shirt")
            shirt.Name = "C00lkidd"
            shirt.Parent = char
        end
        shirt.ShirtTemplate = "rbxassetid://" .. tostring(C00LKIDD_SHIRT)

        -- Reforça o corpo vermelho no BodyColors.
        local bodyColors = char:FindFirstChildOfClass("BodyColors")
        if not bodyColors then
            bodyColors = Instance.new("BodyColors")
            bodyColors.Parent = char
        end
        bodyColors.HeadColor = red
        bodyColors.TorsoColor = red
        bodyColors.LeftArmColor = red
        bodyColors.RightArmColor = red
        bodyColors.LeftLegColor = red
        bodyColors.RightLegColor = red

        return true
    end

        local function CreateAndManageJail(player)
        if not player or not player.Character then return false end
        local e = Workspace:FindFirstChild("Jail_" .. player.Name)
        if e then e:Destroy() end
        if JAILED_PLAYERS[player.Name] and JAILED_PLAYERS[player.Name].loop then
             task.cancel(JAILED_PLAYERS[player.Name].loop)
        end
        local hrp = player.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        local m = Instance.new("Model", Workspace)
        m.Name = "Jail_" .. player.Name
        local s = 8
        local p = hrp.Position
        local t = {
             Base = Instance.new("Part", m),
             Roof = Instance.new("Part", m),
             Wall1 = Instance.new("Part", m),
             Wall2 = Instance.new("Part", m),
             Wall3 = Instance.new("Part", m),
             Wall4 = Instance.new("Part", m)
        }
        t.Base.Size = Vector3.new(s, 0.5, s)
        t.Base.Position = p - Vector3.new(0, player.Character.Humanoid.HipHeight + 0.25, 0)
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
             v.Color = Color3.fromRGB(0, 200, 255)
             v.Transparency = 0.6
        end
        
        local l = task.spawn(function()
             local c = t.Base.Position + Vector3.new(0, player.Character.Humanoid.HipHeight, 0)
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
        local w = Workspace:FindFirstChild("Jail_" .. player.Name)
        if w then w:Destroy() end
        if not player or not JAILED_PLAYERS[player.Name] then return false end
        local d = JAILED_PLAYERS[player.Name]
        if d.loop then task.cancel(d.loop) end
        JAILED_PLAYERS[player.Name] = nil
        return true
    end

    local function KillPlus(player)
        if not player or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return false end
        local targetHrp = player.Character.HumanoidRootPart
        local targetPos = targetHrp.Position

        local parts = {}
        local numParts = 5
        for i = 1, numParts do
            local part = Instance.new("Part", Workspace)
            part.Name = "KillPlusPart_" .. player.Name .. "_" .. i
            part.Size = Vector3.new(2, 2, 2)
            part.Position = targetPos + Vector3.new(math.random(-10, 10), -5, math.random(-10, 10))
            part.Anchored = true
            part.CanCollide = true
            part.Material = Enum.Material.Neon
            part.Color = Color3.fromRGB(255, 0, 0)
            table.insert(parts, part)
        end

        local speed = 50
        for _, part in ipairs(parts) do
            local distance = (targetPos - part.Position).Magnitude
            local duration = distance / speed
            local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
            local tween = TweenService:Create(part, tweenInfo, { Position = targetPos + Vector3.new(0, 1, 0) })
            part.Anchored = false
            tween:Play()

            part.Touched:Connect(function(hit)
                 if hit.Parent == player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                     local bodyVelocity = Instance.new("BodyVelocity", targetHrp)
                     bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                     bodyVelocity.Velocity = Vector3.new(math.random(-50, 50), 100, math.random(-50, 50))
                     game:GetService("Debris"):AddItem(bodyVelocity, 0.5)
                 end
            end)
        end

        local folder = Instance.new("Folder", Workspace)
        folder.Name = "KillPlusFolder_" .. player.Name
        for _, p in ipairs(parts) do p.Parent = folder end
        game:GetService("Debris"):AddItem(folder, 5)
        return true
    end

    local function ApplyFling()
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local hrp = char.HumanoidRootPart
            local bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = Vector3.new(math.random(-50000, 50000), 100000, math.random(-50000, 50000))
            bv.Parent = hrp
            task.wait(0.2)
            pcall(function() bv:Destroy() end)
        end
    end

    local function ApplyAnonny()
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local hrp = char.HumanoidRootPart
            local bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = Vector3.new(math.random(-2500, 2500), 1500, math.random(-2500, 2500))
            bv.Parent = hrp
            
            local bg = Instance.new("BodyAngularVelocity")
            bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            bg.AngularVelocity = Vector3.new(math.random(-15, 15), math.random(-25, 25), math.random(-15, 15))
            bg.Parent = hrp

            task.wait(0.4)
            pcall(function() bv:Destroy() end)
            pcall(function() bg:Destroy() end)
        end
    end

    local function StartGlitch(player)
        if not player or not player.Character then return end
        if GLITCHED_PLAYERS[player.Name] and GLITCHED_PLAYERS[player.Name].loop then
            task.cancel(GLITCHED_PLAYERS[player.Name].loop)
        end

        local loopTask = task.spawn(function()
            while GLITCHED_PLAYERS[player.Name] and player.Parent and player.Character do
                pcall(function()
                    local hum = player.Character:FindFirstChildOfClass("Humanoid")
                    if hum then
                        local desc = hum:GetAppliedDescription()
                        if desc then
                            desc.RigType = Enum.HumanoidRigType.R6
                            hum:ApplyDescription(desc)
                        end
                    end
                end)
                task.wait(0.2)
                pcall(function()
                    local hum = player.Character:FindFirstChildOfClass("Humanoid")
                    if hum then
                        local desc = hum:GetAppliedDescription()
                        if desc then
                            desc.RigType = Enum.HumanoidRigType.R15
                            hum:ApplyDescription(desc)
                        end
                    end
                end)
                task.wait(0.2)
            end
        end)
        GLITCHED_PLAYERS[player.Name] = { loop = loopTask }
    end

    local function StopGlitch(player)
        if not player then return end
        if GLITCHED_PLAYERS[player.Name] then
            if GLITCHED_PLAYERS[player.Name].loop then
                task.cancel(GLITCHED_PLAYERS[player.Name].loop)
            end
            GLITCHED_PLAYERS[player.Name] = nil
        end
    end


    local function TriggerAdvancedNukeEffect()
        -- NUKE REWORK: efeito visual pesado somente no Player selecionado.
        -- O comando NUKE já chama esta função apenas quando targetPlayer == LocalPlayer.
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end

        local camera = Workspace.CurrentCamera
        if not camera then return end

        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        if not playerGui then return end

        local targetPos = hrp.Position
        local oldFOV = camera.FieldOfView
        local oldAmbient = Lighting.Ambient
        local oldOutdoor = Lighting.OutdoorAmbient
        local oldBrightness = Lighting.Brightness

        -- ============================================================
        -- 1. ALARME + DISTORÇÃO INICIAL
        -- Usa o mesmo ID de alarme que a Nuke antiga já possuía.
        -- ============================================================
        local alarm = Instance.new("Sound")
        alarm.Name = "NightHubNukeAlarm"
        alarm.SoundId = "rbxassetid://792323017"
        alarm.Volume = 8
        alarm.Looped = true
        alarm.Parent = workspace
        alarm:Play()

        local nukeGui = Instance.new("ScreenGui")
        nukeGui.Name = "NightHubNukeEffect"
        nukeGui.IgnoreGuiInset = true
        nukeGui.ResetOnSpawn = false
        nukeGui.DisplayOrder = 999999
        nukeGui.Parent = playerGui

        local distortion = Instance.new("Frame")
        distortion.Size = UDim2.fromScale(1, 1)
        distortion.BackgroundColor3 = Color3.fromRGB(255, 225, 90)
        distortion.BackgroundTransparency = 0.92
        distortion.BorderSizePixel = 0
        distortion.Parent = nukeGui

        -- AVISO VISÍVEL DURANTE A APROXIMAÇÃO; removido no instante do impacto.
        local nukeWarning = Instance.new("TextLabel")
        nukeWarning.Name = "NightHubNukeWarning"
        nukeWarning.AnchorPoint = Vector2.new(0.5, 0)
        nukeWarning.Position = UDim2.new(0.5, 0, 0.08, 0)
        nukeWarning.Size = UDim2.new(0.9, 0, 0, 96)
        nukeWarning.BackgroundColor3 = Color3.fromRGB(190, 0, 0)
        nukeWarning.BackgroundTransparency = 0.25
        nukeWarning.BorderSizePixel = 0
        nukeWarning.Text = "☢️ AVISO DE NUKE: UMA NUKE FOI LANÇADO A SUA DIREÇÃO, CORRA POR SUAS VIDAS DE BONECO 3D DE LEGO☢️"
        nukeWarning.TextColor3 = Color3.fromRGB(255, 255, 255)
        nukeWarning.TextStrokeColor3 = Color3.fromRGB(70, 0, 0)
        nukeWarning.TextStrokeTransparency = 0.15
        nukeWarning.TextWrapped = true
        nukeWarning.TextScaled = true
        nukeWarning.Font = Enum.Font.GothamBlack
        nukeWarning.ZIndex = 10
        nukeWarning.Parent = nukeGui

        local warningCorner = Instance.new("UICorner")
        warningCorner.CornerRadius = UDim.new(0, 4)
        warningCorner.Parent = nukeWarning

        local blur = Lighting:FindFirstChild("NightHubNukeBlur")
        if blur then blur:Destroy() end
        blur = Instance.new("BlurEffect")
        blur.Name = "Fantasma1lhubNukeBlur"
        blur.Size = 0
        blur.Parent = Lighting

        local colorFx = Lighting:FindFirstChild("NightHubNukeColor")
        if colorFx then colorFx:Destroy() end
        colorFx = Instance.new("ColorCorrectionEffect")
        colorFx.Name = "NightHubNukeColor"
        colorFx.Brightness = 0
        colorFx.Contrast = 0
        colorFx.Saturation = 0
        colorFx.TintColor = Color3.fromRGB(255, 255, 255)
        colorFx.Parent = Lighting

        Lighting.Ambient = Color3.fromRGB(120, 95, 25)
        Lighting.OutdoorAmbient = Color3.fromRGB(100, 75, 18)
        Lighting.Brightness = 1.15

        -- FOV vai quebrando gradualmente, junto com a distorção.
        local fovTween = TweenService:Create(
            camera,
            TweenInfo.new(4.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
            {FieldOfView = 138}
        )
        fovTween:Play()

        TweenService:Create(
            blur,
            TweenInfo.new(4.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            {Size = 10}
        ):Play()

        TweenService:Create(
            colorFx,
            TweenInfo.new(4.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            {Contrast = 0.35, Saturation = -0.15, Brightness = 0.12, TintColor = Color3.fromRGB(255, 225, 130)}
        ):Play()

        -- Pequena oscilação contínua da tela durante a aproximação.
        -- O efeito começa ANTES da Nuke aparecer/explodir.
        local preShake = true
        local preShakeStart = os.clock()
        local preShakeConnection
        preShakeConnection = RunService.RenderStepped:Connect(function()
            if not preShake or not camera or not camera.Parent then return end
            local elapsed = os.clock() - preShakeStart
            local strength = 0.25 + math.clamp(elapsed / 4.2, 0, 1) * 1.1
            camera.FieldOfView = math.clamp(camera.FieldOfView + math.sin(elapsed * 13) * strength, 70, 145)
        end)

        -- Pequena antecipação: FOV, distorção, blur e cor já começam
        -- sozinhos por um instante ANTES da Nuke entrar em cena.
        task.wait(0.85)

        -- ============================================================
        -- 2. NUKE GIGANTE DESCENDO DO CÉU
        -- ============================================================
        local model = Instance.new("Model")
        model.Name = "NightHubGiantNuke"
        model.Parent = workspace

        local spawnCF = CFrame.new(targetPos + Vector3.new(0, 300, 0))

        -- Nuke rework: esfera gigante com visual clássico nuclear.
        local body = Instance.new("Part")
        body.Name = "NukeBody"
        body.Shape = Enum.PartType.Ball
        body.Size = Vector3.new(92, 92, 92)
        body.CFrame = spawnCF
        body.Anchored = true
        body.CanCollide = false
        body.Material = Enum.Material.Metal
        body.Color = Color3.fromRGB(232, 184, 32)
        body.Parent = model

        -- Faixa escura ao redor da esfera.
        local band = Instance.new("Part")
        band.Name = "NukeBand"
        band.Shape = Enum.PartType.Cylinder
        band.Size = Vector3.new(94, 13, 94)
        band.CFrame = spawnCF * CFrame.Angles(0, 0, math.rad(90))
        band.Anchored = true
        band.CanCollide = false
        band.Material = Enum.Material.Metal
        band.Color = Color3.fromRGB(35, 35, 30)
        band.Parent = model

        -- Aro amarelo/neon para destacar a silhueta da Nuke.
        local ring = Instance.new("Part")
        ring.Name = "NukeRing"
        ring.Shape = Enum.PartType.Cylinder
        ring.Size = Vector3.new(96, 4, 96)
        ring.CFrame = spawnCF * CFrame.Angles(0, 0, math.rad(90))
        ring.Anchored = true
        ring.CanCollide = false
        ring.Material = Enum.Material.Neon
        ring.Color = Color3.fromRGB(255, 205, 35)
        ring.Parent = model

        -- Símbolo nuclear grande no centro da esfera.
        local symbolGui = Instance.new("BillboardGui")
        symbolGui.Name = "NukeSymbol"
        symbolGui.Adornee = body
        symbolGui.Size = UDim2.fromOffset(310, 310)
        symbolGui.StudsOffset = Vector3.new(0, 0, -47)
        symbolGui.AlwaysOnTop = true
        symbolGui.LightInfluence = 0
        symbolGui.Parent = body

        local symbol = Instance.new("TextLabel")
        symbol.Name = "RadiationSymbol"
        symbol.Size = UDim2.fromScale(1, 1)
        symbol.BackgroundTransparency = 1
        symbol.Text = "☢"
        symbol.TextColor3 = Color3.fromRGB(28, 28, 24)
        symbol.TextStrokeColor3 = Color3.fromRGB(255, 225, 70)
        symbol.TextStrokeTransparency = 0.15
        symbol.TextScaled = true
        symbol.Font = Enum.Font.GothamBlack
        symbol.Parent = symbolGui

        local nukeLight = Instance.new("PointLight")
        nukeLight.Name = "NukeLight"
        nukeLight.Color = Color3.fromRGB(255, 185, 40)
        nukeLight.Brightness = 12
        nukeLight.Range = 90
        nukeLight.Parent = body

        -- Queda lenta e cinematográfica.
        local fallTime = 4.2
        local started = os.clock()
        while os.clock() - started < fallTime and model.Parent do
            local alpha = math.clamp((os.clock() - started) / fallTime, 0, 1)
            local eased = alpha * alpha * (3 - 2 * alpha)
            local y = 300 * (1 - eased)
            local spin = math.rad(540) * alpha
            local cf = CFrame.new(targetPos + Vector3.new(0, y, 0)) * CFrame.Angles(0, spin, 0)

            body.CFrame = cf
            band.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
            ring.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))

            RunService.RenderStepped:Wait()
        end

        if preShakeConnection then preShakeConnection:Disconnect() end
        preShake = false
        pcall(function() alarm:Stop(); alarm:Destroy() end)
        pcall(function() model:Destroy() end)
        -- A mensagem some exatamente quando a Nuke chega ao impacto.
        pcall(function() nukeWarning:Destroy() end)

        -- ============================================================
        -- 3. IMPACTO: FLASH + ONDA DE CHOQUE + TREMOR EXTREMO
        -- ============================================================
        -- Explosão mais intensa: áudio principal no volume máximo + camadas curtas.
        local boom = Instance.new("Sound")
        boom.Name = "NightHubNukeImpact"
        boom.SoundId = "rbxassetid://105844494615983"
        boom.Volume = 10
        boom.PlaybackSpeed = 1
        boom.Parent = workspace
        boom:Play()

        -- Camadas sobrepostas dão um impacto mais pesado/estourado sem trocar o ID.
        local boomLayerLow = Instance.new("Sound")
        boomLayerLow.Name = "Fantasma1lhubNukeImpactLayerLow"
        boomLayerLow.SoundId = "rbxassetid://105844494615983"
        boomLayerLow.Volume = 8
        boomLayerLow.PlaybackSpeed = 0.92
        boomLayerLow.Parent = workspace
        boomLayerLow:Play()

        local boomLayerHigh = Instance.new("Sound")
        boomLayerHigh.Name = "NightHubNukeImpactLayerHigh"
        boomLayerHigh.SoundId = "rbxassetid://105844494615983"
        boomLayerHigh.Volume = 8
        boomLayerHigh.PlaybackSpeed = 1.06
        boomLayerHigh.Parent = workspace
        task.delay(0.04, function()
            if boomLayerHigh and boomLayerHigh.Parent then
                boomLayerHigh:Play()
            end
        end)

        task.delay(8, function()
            pcall(function() boom:Destroy() end)
            pcall(function() boomLayerLow:Destroy() end)
            pcall(function() boomLayerHigh:Destroy() end)
        end)

        local flash = Instance.new("Part")
        flash.Name = "NukeFlash"
        flash.Shape = Enum.PartType.Ball
        flash.Size = Vector3.new(8, 8, 8)
        flash.Position = targetPos
        flash.Anchored = true
        flash.CanCollide = false
        flash.Material = Enum.Material.Neon
        flash.Color = Color3.fromRGB(255, 230, 100)
        flash.Transparency = 0.05
        flash.Parent = workspace

        local shockwave = Instance.new("Part")
        shockwave.Name = "NukeShockwave"
        shockwave.Shape = Enum.PartType.Ball
        shockwave.Size = Vector3.new(12, 12, 12)
        shockwave.Position = targetPos
        shockwave.Anchored = true
        shockwave.CanCollide = false
        shockwave.Material = Enum.Material.Neon
        shockwave.Color = Color3.fromRGB(255, 110, 20)
        shockwave.Transparency = 0.25
        shockwave.Parent = workspace

        local explosion = Instance.new("Explosion")
        explosion.Position = targetPos
        explosion.BlastRadius = 70
        explosion.BlastPressure = 0
        explosion.DestroyJointRadiusPercent = 0
        explosion.Visible = false
        explosion.Parent = workspace

        TweenService:Create(
            flash,
            TweenInfo.new(1.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
            {Size = Vector3.new(190, 190, 190), Transparency = 1}
        ):Play()

        TweenService:Create(
            shockwave,
            TweenInfo.new(1.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
            {Size = Vector3.new(260, 260, 260), Transparency = 1}
        ):Play()

        -- Tremor MUITO mais forte no momento do impacto.
        local impactStart = os.clock()
        local impactDuration = 2.8
        local impactConnection
        impactConnection = RunService.RenderStepped:Connect(function()
            if not camera or not camera.Parent then return end
            local elapsed = os.clock() - impactStart
            local alpha = math.clamp(elapsed / impactDuration, 0, 1)
            local strength = 3.5 * (1 - alpha) + 0.25
            local x = math.noise(elapsed * 34, 0, 0) * strength
            local y = math.noise(0, elapsed * 39, 0) * strength
            local roll = math.rad(math.noise(0, 0, elapsed * 31) * strength * 0.9)
            camera.CFrame = camera.CFrame * CFrame.new(x, y, 0) * CFrame.Angles(0, 0, roll)
            camera.FieldOfView = math.clamp(138 + math.sin(elapsed * 22) * 10 * (1 - alpha), 100, 155)
        end)

        TweenService:Create(blur, TweenInfo.new(0.25), {Size = 28}):Play()
        TweenService:Create(colorFx, TweenInfo.new(0.25), {
            Brightness = 0.45,
            Contrast = 0.8,
            Saturation = -0.35,
            TintColor = Color3.fromRGB(255, 205, 120)
        }):Play()

        -- Arremesso + ragdoll apenas no Player selecionado (LocalPlayer).
        pcall(function()
            hum.PlatformStand = true
            -- Arremesso mais forte no impacto para intensificar o ragdoll.
            hrp.AssemblyLinearVelocity = Vector3.new(
                math.random(-180, 180),
                165,
                math.random(-180, 180)
            )
            hrp.AssemblyAngularVelocity = Vector3.new(
                math.random(-26, 26),
                math.random(-26, 26),
                math.random(-26, 26)
            )
        end)

        task.wait(2.2)
        if impactConnection then impactConnection:Disconnect() end

        -- Tela fica embaçada por mais um instante antes do respawn.
        TweenService:Create(blur, TweenInfo.new(0.45), {Size = 32}):Play()
        task.wait(0.8)

        -- O respawn acontece somente para o Player selecionado.
        pcall(function()
            hum.Health = 0
        end)

        -- Aguarda o novo personagem para restaurar tudo.
        local newChar
        local ok = pcall(function()
            newChar = LocalPlayer.CharacterAdded:Wait()
        end)

        if ok and newChar then
            task.wait(0.35)
        end

        pcall(function()
            camera.FieldOfView = oldFOV
            Lighting.Ambient = oldAmbient
            Lighting.OutdoorAmbient = oldOutdoor
            Lighting.Brightness = oldBrightness
            if blur then blur:Destroy() end
            if colorFx then colorFx:Destroy() end
            if nukeGui then nukeGui:Destroy() end
            if flash then flash:Destroy() end
            if shockwave then shockwave:Destroy() end
            if boom then boom:Destroy() end
        end)
    end

    local function TriggerCustomJumpscare(jumpscareData)
        local sg = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
        sg.IgnoreGuiInset = true
        sg.ResetOnSpawn = false
        
        local imageLabel = Instance.new("ImageLabel", sg)
        imageLabel.Size = UDim2.new(1, 0, 1, 0)
        imageLabel.Position = UDim2.new(0, 0, 0, 0)
        imageLabel.BackgroundTransparency = 1
        imageLabel.ScaleType = Enum.ScaleType.Stretch
        imageLabel.Image = jumpscareData.ImageId

        local sound = Instance.new("Sound", workspace)
        sound.SoundId = jumpscareData.AudioId
        sound.Volume = 10
        sound:Play()

        task.spawn(function()
            local startTime = tick()
            while tick() - startTime < 3 do
                if not sg or not imageLabel then break end
                imageLabel.ImageTransparency = (math.random() > 0.5) and 0.2 or 0
                task.wait(0.05)
            end
        end)
        task.wait(3)
        pcall(function() sg:Destroy(); sound:Destroy() end)
    end

    -- ============================================================
    -- FLASHBANG
    -- Flash visual curto no alvo, com blur temporário.
    -- ============================================================
    local function TriggerFlashBangEffect()
        local playerGui = LocalPlayer:WaitForChild("PlayerGui")

        local sg = Instance.new("ScreenGui")
        sg.Name = "NightHubFlashBang"
        sg.IgnoreGuiInset = true
        sg.ResetOnSpawn = false
        sg.DisplayOrder = 999999
        sg.Parent = playerGui

        local flash = Instance.new("Frame")
        flash.Name = "Flash"
        flash.Size = UDim2.fromScale(1, 1)
        flash.Position = UDim2.fromScale(0, 0)
        flash.BackgroundColor3 = Color3.new(1, 1, 1)
        flash.BackgroundTransparency = 0.02
        flash.BorderSizePixel = 0
        flash.Parent = sg

        local blur = Instance.new("BlurEffect")
        blur.Name = "NightHubFlashBangBlur"
        blur.Size = 0
        blur.Parent = Lighting

        local flashIn = TweenService:Create(
            flash,
            TweenInfo.new(0.08, Enum.EasingStyle.Linear),
            {BackgroundTransparency = 0}
        )
        flashIn:Play()

        local blurIn = TweenService:Create(
            blur,
            TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {Size = 24}
        )
        blurIn:Play()

        task.wait(0.12)

        local flashOut = TweenService:Create(
            flash,
            TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {BackgroundTransparency = 1}
        )
        flashOut:Play()

        local blurOut = TweenService:Create(
            blur,
            TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {Size = 0}
        )
        blurOut:Play()

        task.wait(0.9)

        pcall(function()
            sg:Destroy()
            blur:Destroy()
        end)
    end

    local function ExecuteVerifyCommand()
        local randomDigits = math.random(1000, 9999)
        local verifyMessage = "Fantasma1lhub" .. tostring(randomDigits)
        
        pcall(function()
            local chatServiceOk, textChatService = pcall(function() return game:GetService("TextChatService") end)
            if chatServiceOk and textChatService and textChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                local channels = textChatService:FindFirstChild("TextChannels")
                local generalChannel = channels and channels:FindFirstChild("RBXGeneral")
                if generalChannel then generalChannel:SendAsync(verifyMessage); return end
            end
            local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
            if chatEvents then
                local sayRequest = chatEvents:FindFirstChild("SayMessageRequest")
                if sayRequest then sayRequest:FireServer(verifyMessage, "All") end
            end
        end)
    end

    -- ============================================================
    -- THE LIFEFORM | sequência de invocação nas Backrooms
    -- Entidade visual e perseguição local baseadas no Fantasma1l.lua.
    -- ============================================================
    local LIFEFORM_IMAGE = "rbxassetid://92640402847884"
    local LIFEFORM_SOUND = "rbxassetid://1840320106"
    local LIFEFORM_JUMPSCARE_SOUND = JUMPSCARES[3].AudioId -- Mesmo áudio usado pelo comando Jumpscare 3
    local LIFEFORM_ALARM_SOUND = "rbxassetid://792323017"

    local LifeformSequenceToken = 0
    local LifeformModel = nil
    local LifeformActive = false

    local function StopLifeform()
        LifeformActive = false
        if LifeformModel then
            pcall(function() LifeformModel:Destroy() end)
            LifeformModel = nil
        end
    end

    local function SpawnTheLifeform(spawnPosition)
        StopLifeform()

        local backroomsFolder = Workspace:FindFirstChild("Backrooms_Level0")
        local parentFolder = backroomsFolder or Workspace

        local model = Instance.new("Model")
        model.Name = "TheLifeform"
        model.Parent = parentFolder

        local body = Instance.new("Part")
        body.Name = "Body"
        body.Size = Vector3.new(2, 5, 1)
        body.CFrame = CFrame.new(spawnPosition)
        body.Anchored = true
        body.CanCollide = false
        body.Transparency = 1
        body.Material = Enum.Material.SmoothPlastic
        body.CastShadow = false
        body.Massless = true
        body.Parent = model
        model.PrimaryPart = body

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "LifeformImage"
        billboard.Size = UDim2.new(0, 170, 0, 240)
        billboard.StudsOffset = Vector3.new(0, 2.5, 0)
        billboard.AlwaysOnTop = false
        billboard.LightInfluence = 0
        billboard.MaxDistance = 250
        billboard.Parent = body

        local image = Instance.new("ImageLabel")
        image.Name = "EntityArtwork"
        image.Size = UDim2.fromScale(1, 1)
        image.BackgroundTransparency = 1
        image.Image = LIFEFORM_IMAGE
        image.ScaleType = Enum.ScaleType.Fit
        image.Parent = billboard

        task.spawn(function()
            local ok, resolved = pcall(function() return resolveImage(LIFEFORM_IMAGE) end)
            if ok and resolved and image.Parent then image.Image = resolved end
        end)

        local chaseSound = Instance.new("Sound")
        chaseSound.Name = "ChaseSound"
        chaseSound.SoundId = LIFEFORM_SOUND
        chaseSound.Looped = true
        chaseSound.Volume = 10
        chaseSound.RollOffMaxDistance = 200
        chaseSound.RollOffMode = Enum.RollOffMode.InverseTapered
        chaseSound.Parent = body

        local entityLight = Instance.new("PointLight")
        entityLight.Color = Color3.fromRGB(180, 0, 0)
        entityLight.Brightness = 3
        entityLight.Range = 30
        entityLight.Shadows = true
        entityLight.Parent = body

        LifeformModel = model
        LifeformActive = true

        task.spawn(function()
            local path = PathfindingService:CreatePath({
                AgentRadius = 2,
                AgentHeight = 5,
                AgentCanJump = false,
                AgentMaxSlope = 45,
            })

            local waypoints = {}
            local waypointIndex = 1
            local lastPathUpdate = 0
            local speed = 22
            local detectRange = 500
            local warningShown = false

            local function ShowLifeformWarning()
                if warningShown then return end
                warningShown = true

                local warningGui = Instance.new("ScreenGui")
                warningGui.Name = "NightHubLifeformWarning"
                warningGui.IgnoreGuiInset = true
                warningGui.ResetOnSpawn = false
                warningGui.DisplayOrder = 1000000
                warningGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

                local warningText = Instance.new("TextLabel")
                warningText.Name = "BloodWarning"
                warningText.AnchorPoint = Vector2.new(0.5, 0.5)
                warningText.Position = UDim2.fromScale(0.5, 0.82)
                warningText.Size = UDim2.fromScale(0.78, 0.075)
                warningText.BackgroundTransparency = 1
                warningText.Text = "VOCÊ NÃO PODE ESCAPAR"
                warningText.TextColor3 = Color3.fromRGB(235, 20, 28)
                warningText.TextStrokeColor3 = Color3.fromRGB(35, 0, 0)
                warningText.TextStrokeTransparency = 0.15
                warningText.TextScaled = true
                warningText.Font = Enum.Font.Fantasy
                warningText.Parent = warningGui
                task.delay(4, function()
                    if warningGui and warningGui.Parent then warningGui:Destroy() end
                end)
            end

            while LifeformActive and model.Parent and body.Parent do
                local character = LocalPlayer.Character
                local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")

                if targetRoot and humanoid and humanoid.Health > 0 then
                    local currentPosition = body.Position
                    local targetPosition = targetRoot.Position
                    local distance = (targetPosition - currentPosition).Magnitude

                    if distance <= detectRange then
                        if distance <= 10 then
                            ShowLifeformWarning()
                        end
                        if not chaseSound.IsPlaying then
                            pcall(function() chaseSound:Play() end)
                        end

                        if os.clock() - lastPathUpdate > 0.45 then
                            lastPathUpdate = os.clock()
                            pcall(function() path:ComputeAsync(currentPosition, targetPosition) end)
                            if path.Status == Enum.PathStatus.Success then
                                waypoints = path:GetWaypoints()
                                waypointIndex = math.min(2, #waypoints)
                            else
                                waypoints = {}
                                waypointIndex = 1
                            end
                        end

                        local moveTarget = targetPosition
                        if waypointIndex <= #waypoints then
                            local waypoint = waypoints[waypointIndex]
                            moveTarget = waypoint.Position
                            local flatDistance = (Vector3.new(currentPosition.X, 0, currentPosition.Z)
                                - Vector3.new(waypoint.Position.X, 0, waypoint.Position.Z)).Magnitude
                            if flatDistance < 3 then waypointIndex += 1 end
                        end

                        local direction = moveTarget - currentPosition
                        direction = Vector3.new(direction.X, 0, direction.Z)
                        if direction.Magnitude > 0.5 and distance > 3.5 then
                            local nextPosition = currentPosition + direction.Unit * speed * 0.05
                            nextPosition = Vector3.new(nextPosition.X, currentPosition.Y, nextPosition.Z)
                            body.CFrame = CFrame.lookAt(nextPosition, Vector3.new(targetPosition.X, nextPosition.Y, targetPosition.Z))
                        end

                        -- Mantém o comportamento original do Fantasma1l:
                        -- ao alcançar o alvo, encerra a perseguição derrotando o Humanoid.
                        if distance < 4 then
                            humanoid.Health = 0
                            task.wait(2)
                        end
                    elseif chaseSound.IsPlaying then
                        pcall(function() chaseSound:Stop() end)
                    end
                elseif chaseSound.IsPlaying then
                    pcall(function() chaseSound:Stop() end)
                end

                task.wait(0.05)
            end
        end)

        WindUI:Notify({
            Title = "The Lifeform",
            Content = "A entidade apareceu nas Backrooms.",
            Duration = 4
        })
        return model
    end

    local function StartLifeformEventShake()
        local shakeName = "NightHubLifeformEventShake_" .. tostring(math.random(100000, 999999))
        local shakeStarted = os.clock()
        local shakeStrength = 0.65
        local shakeActive = true

        RunService:BindToRenderStep(shakeName, Enum.RenderPriority.Camera.Value + 1, function()
            if not shakeActive then return end
            local camera = Workspace.CurrentCamera
            if not camera then return end
            local elapsed = os.clock() - shakeStarted
            local intensity = shakeStrength
            local x = math.noise(elapsed * 27, 1, 0) * 0.11 * intensity
            local y = math.noise(0, elapsed * 31, 2) * 0.09 * intensity
            local roll = math.noise(3, 0, elapsed * 24) * math.rad(2.2) * intensity
            camera.CFrame = camera.CFrame * CFrame.new(x, y, 0) * CFrame.Angles(0, 0, roll)
        end)

        return function(strength)
            if strength then
                shakeStrength = strength
            else
                shakeActive = false
                pcall(function() RunService:UnbindFromRenderStep(shakeName) end)
            end
        end
    end

    local function InvokeTheLifeform()
        LifeformSequenceToken += 1
        local thisSequence = LifeformSequenceToken

        local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local root = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 8)
        if not root then
            WindUI:Notify({Title = "The Lifeform", Content = "Não foi possível localizar seu personagem.", Duration = 4})
            return
        end

        local backroomsFolder = Workspace:FindFirstChild("Backrooms_Level0")
        local insideBackrooms = backroomsFolder
            and math.abs(root.Position.X - 20000) <= 205
            and math.abs(root.Position.Z - 20260) <= 205
            and math.abs(root.Position.Y - 305) <= 80

        if not insideBackrooms then
            if not backroomsFolder then
                local ok, err = pcall(TriggerBackroomsEffect)
                if not ok then
                    warn("[Fantasma1lHub] Falha ao carregar Backrooms: " .. tostring(err))
                    WindUI:Notify({Title = "The Lifeform", Content = "Não foi possível carregar as Backrooms.", Duration = 5})
                    return
                end
            else
                ScreenTransition(function()
                    local currentCharacter = LocalPlayer.Character
                    local currentRoot = currentCharacter and currentCharacter:FindFirstChild("HumanoidRootPart")
                    if currentRoot then
                        currentRoot.AssemblyLinearVelocity = Vector3.zero
                        currentRoot.CFrame = BackroomsSpawnPos
                    end
                end)
            end
        end

        task.wait(3)
        if thisSequence ~= LifeformSequenceToken then return end

        backroomsFolder = Workspace:FindFirstChild("Backrooms_Level0")
        character = LocalPlayer.Character
        root = character and character:FindFirstChild("HumanoidRootPart")
        if not backroomsFolder or not root then
            WindUI:Notify({Title = "The Lifeform", Content = "As Backrooms não estão prontas para a invocação.", Duration = 4})
            return
        end

        -- O tremor começa junto com o início do evento e continua até a entidade surgir.
        local setLifeformShake = StartLifeformEventShake()

        -- A iluminação vermelha fica aplicada nas Backrooms após a invocação.
        -- Não salvamos/restauramos os valores antigos: o cenário deve permanecer vermelho.
        for _, object in ipairs(backroomsFolder:GetDescendants()) do
            if object:IsA("PointLight") or object:IsA("SurfaceLight") or object:IsA("SpotLight") then
                object.Color = Color3.fromRGB(255, 18, 24)
                object.Brightness = math.max(object.Brightness, 2.8)
            end
        end

        Lighting.Ambient = Color3.fromRGB(125, 12, 18)
        Lighting.OutdoorAmbient = Color3.fromRGB(85, 5, 10)
        Lighting.Brightness = 0.75
        Lighting.FogColor = Color3.fromRGB(95, 0, 8)
        Lighting.FogStart = 8
        Lighting.FogEnd = 260
        Lighting.ExposureCompensation = -0.1

        local previousRedCorrection = Lighting:FindFirstChild("NightHubLifeformRedAtmosphere")
        if previousRedCorrection then previousRedCorrection:Destroy() end
        local redCorrection = Instance.new("ColorCorrectionEffect")
        redCorrection.Name = "NightHubLifeformRedAtmosphere"
        redCorrection.TintColor = Color3.fromRGB(255, 125, 125)
        redCorrection.Contrast = 0.12
        redCorrection.Saturation = -0.12
        redCorrection.Parent = Lighting

        local playerGui = LocalPlayer:WaitForChild("PlayerGui")
        local redGui = Instance.new("ScreenGui")
        redGui.Name = "Fantasma1lhubLifeformRedTint"
        redGui.IgnoreGuiInset = true
        redGui.ResetOnSpawn = false
        redGui.DisplayOrder = 999996
        redGui.Parent = playerGui

        local redOverlay = Instance.new("Frame")
        redOverlay.Name = "RedAtmosphere"
        redOverlay.Size = UDim2.fromScale(1, 1)
        redOverlay.BackgroundColor3 = Color3.fromRGB(150, 0, 8)
        redOverlay.BackgroundTransparency = 0.91
        redOverlay.BorderSizePixel = 0
        redOverlay.Parent = redGui

        TweenService:Create(
            redOverlay,
            TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
            {BackgroundTransparency = 0.82}
        ):Play()

        local alarm = Instance.new("Sound")
        alarm.Name = "Fantasma1lHubLifeformAlarm"
        alarm.SoundId = LIFEFORM_ALARM_SOUND
        alarm.Volume = 2.5
        alarm.Looped = true
        alarm.Parent = Workspace
        pcall(function() alarm:Play() end)

        task.wait(2.4)
        if thisSequence ~= LifeformSequenceToken then
            setLifeformShake()
            pcall(function() alarm:Stop(); alarm:Destroy() end)
            pcall(function() redGui:Destroy() end)
            return
        end

        -- Jumpscare com o mesmo visual do TriggerCustomJumpscare/Jumpscare 3:
        -- fundo transparente, imagem em tela cheia e piscadas rápidas por 3 segundos.
        local scareGui = Instance.new("ScreenGui")
        scareGui.Name = "Fantasma1lhubLifeformJumpscare"
        scareGui.IgnoreGuiInset = true
        scareGui.ResetOnSpawn = false
        scareGui.DisplayOrder = 999999
        scareGui.Parent = playerGui

        local scareImage = Instance.new("ImageLabel")
        scareImage.Size = UDim2.new(1, 0, 1, 0)
        scareImage.Position = UDim2.new(0, 0, 0, 0)
        scareImage.BackgroundTransparency = 1
        scareImage.ScaleType = Enum.ScaleType.Stretch
        scareImage.Image = LIFEFORM_IMAGE
        scareImage.ImageTransparency = 0
        scareImage.Parent = scareGui

        local jumpscareSound = Instance.new("Sound")
        jumpscareSound.Name = "Fantasma1lhubLifeformJumpscareSound"
        jumpscareSound.SoundId = LIFEFORM_JUMPSCARE_SOUND
        jumpscareSound.Volume = 10
        jumpscareSound.Parent = Workspace
        pcall(function() jumpscareSound:Play() end)

        -- Intensifica a tremida enquanto a imagem do Lifeform pisca na tela.
        setLifeformShake(1.45)
        task.spawn(function()
            local flickerStart = os.clock()
            while os.clock() - flickerStart < 3 do
                if not scareGui.Parent or not scareImage.Parent then break end
                scareImage.ImageTransparency = (math.random() > 0.5) and 0.2 or 0
                task.wait(0.05)
            end
            if scareImage and scareImage.Parent then scareImage.ImageTransparency = 0 end
        end)

        task.wait(3)
        if thisSequence ~= LifeformSequenceToken then
            setLifeformShake()
            pcall(function() alarm:Stop(); alarm:Destroy() end)
            pcall(function() jumpscareSound:Stop(); jumpscareSound:Destroy() end)
            pcall(function() scareGui:Destroy(); redGui:Destroy() end)
            return
        end

        local spawnPosition = root.Position - root.CFrame.LookVector * 34
        SpawnTheLifeform(spawnPosition)
        setLifeformShake()

        pcall(function() alarm:Stop(); alarm:Destroy() end)
        pcall(function() jumpscareSound:Stop(); jumpscareSound:Destroy() end)
        pcall(function() scareGui:Destroy() end)
        -- Remove apenas a película sobre a tela. A iluminação vermelha do mapa
        -- e o ColorCorrection permanecem ativos nas Backrooms.
        if redGui and redGui.Parent then redGui:Destroy() end
    end

    -- Castigo/Descastigo inspirado no KitAdmin: a cela é criada no cliente do alvo.
    local function CastigoPlayer(targetPlayer)
        if not targetPlayer or targetPlayer ~= LocalPlayer or not targetPlayer.Character then return false end

        if CASTIGO_PLAYERS[targetPlayer.Name] then
            local previous = CASTIGO_PLAYERS[targetPlayer.Name]
            if previous.jailModel and previous.jailModel.Parent then previous.jailModel:Destroy() end
            if previous.loop then pcall(function() task.cancel(previous.loop) end) end
        end

        local character = targetPlayer.Character
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end

        local originalPosition = hrp.Position
        CASTIGO_PLAYERS[targetPlayer.Name] = { originalPosition = originalPosition, jailModel = nil, loop = nil }

        local castigoPosition = Vector3.new(1159, 1727, 421)
        local jailSize = 12
        local jailModel = Instance.new("Model")
        jailModel.Name = "Fantasma1lhub_Castigo_" .. targetPlayer.Name
        jailModel.Parent = Workspace

        local parts = {
            Base = Instance.new("Part", jailModel),
            Roof = Instance.new("Part", jailModel),
            Wall1 = Instance.new("Part", jailModel),
            Wall2 = Instance.new("Part", jailModel),
            Wall3 = Instance.new("Part", jailModel),
            Wall4 = Instance.new("Part", jailModel),
        }

        parts.Base.Size = Vector3.new(jailSize, 0.5, jailSize)
        parts.Base.Position = castigoPosition - Vector3.new(0, 3, 0)
        parts.Base.Anchored = true
        parts.Base.CanCollide = true

        parts.Roof.Size = Vector3.new(jailSize, 0.5, jailSize)
        parts.Roof.Position = parts.Base.Position + Vector3.new(0, jailSize, 0)
        parts.Roof.Anchored = true
        parts.Roof.CanCollide = true

        local wallConfigs = {
            { size = Vector3.new(0.5, jailSize, jailSize), position = parts.Base.Position + Vector3.new(jailSize/2, jailSize/2, 0) },
            { size = Vector3.new(0.5, jailSize, jailSize), position = parts.Base.Position + Vector3.new(-jailSize/2, jailSize/2, 0) },
            { size = Vector3.new(jailSize, jailSize, 0.5), position = parts.Base.Position + Vector3.new(0, jailSize/2, jailSize/2) },
            { size = Vector3.new(jailSize, jailSize, 0.5), position = parts.Base.Position + Vector3.new(0, jailSize/2, -jailSize/2) },
        }

        for i, config in ipairs(wallConfigs) do
            local wall = parts["Wall" .. i]
            wall.Size = config.size
            wall.Position = config.position
            wall.Anchored = true
            wall.CanCollide = true
        end

        local imageId = "rbxassetid://7409940017"
        for _, part in pairs(parts) do
            for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Top, Enum.NormalId.Bottom }) do
                local decal = Instance.new("Decal")
                decal.Face = face
                decal.Texture = imageId
                decal.Transparency = 0.1
                decal.Parent = part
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
        if not targetPlayer or targetPlayer ~= LocalPlayer or not CASTIGO_PLAYERS[targetPlayer.Name] then return false end
        local punishment = CASTIGO_PLAYERS[targetPlayer.Name]
        if punishment.jailModel and punishment.jailModel.Parent then punishment.jailModel:Destroy() end
        if punishment.loop then pcall(function() task.cancel(punishment.loop) end) end
        local character = targetPlayer.Character
        local hrp = character and character:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.CFrame = CFrame.new(punishment.originalPosition) end
        CASTIGO_PLAYERS[targetPlayer.Name] = nil
        return true
    end

    -- Efeitos locais recebidos pelos comandos do Fantasma1l Hub.
    -- Fire é somente visual: não causa dano ao jogador.
    local function ApplyFireVisual(targetPlayer)
        if not targetPlayer or not targetPlayer.Character then return false end
        local root = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
            or targetPlayer.Character:FindFirstChildWhichIsA("BasePart")
        if not root then return false end
        local oldFire = root:FindFirstChild("NightHubFireEffect")
        if oldFire then oldFire:Destroy() end
        local fire = Instance.new("Fire")
        fire.Name = "Fantasma1lhubFireEffect"
        fire.Heat = 8
        fire.Size = 6
        fire.Parent = root
        return true
    end

    local function RemoveFireVisual(targetPlayer)
        if not targetPlayer or not targetPlayer.Character then return false end
        local removed = false
        for _, obj in ipairs(targetPlayer.Character:GetDescendants()) do
            if obj:IsA("Fire") and obj.Name == "NightHubFireEffect" then
                obj:Destroy()
                removed = true
            end
        end
        return removed
    end

    local FloppaRainActive = false
    local FloppaRainFolder = nil
    local FloppaRainSky = nil
    local FloppaRainSound = nil

    local function StopFloppaRain()
        FloppaRainActive = false
        if FloppaRainFolder then pcall(function() FloppaRainFolder:Destroy() end) end
        if FloppaRainSky then pcall(function() FloppaRainSky:Destroy() end) end
        if FloppaRainSound then
            pcall(function() FloppaRainSound:Stop(); FloppaRainSound:Destroy() end)
        end
        FloppaRainFolder, FloppaRainSky, FloppaRainSound = nil, nil, nil
    end

    local function StartFloppaRain()
        if FloppaRainActive then return end
        FloppaRainActive = true

        FloppaRainFolder = Instance.new("Folder")
        FloppaRainFolder.Name = "NightHubFloppaRain"
        FloppaRainFolder.Parent = Workspace

        FloppaRainSky = Instance.new("Sky")
        FloppaRainSky.Name = "fantasma1lhubFloppaSky"
        local floppaTexture = "rbxassetid://123446364161879"
        FloppaRainSky.SkyboxBk = floppaTexture
        FloppaRainSky.SkyboxDn = floppaTexture
        FloppaRainSky.SkyboxFt = floppaTexture
        FloppaRainSky.SkyboxLf = floppaTexture
        FloppaRainSky.SkyboxRt = floppaTexture
        FloppaRainSky.SkyboxUp = floppaTexture
        FloppaRainSky.Parent = Lighting

        FloppaRainSound = Instance.new("Sound")
        FloppaRainSound.Name = "NightHubFloppaRainSound"
        FloppaRainSound.SoundId = "rbxassetid://8772968188"
        FloppaRainSound.Volume = 0.65
        FloppaRainSound.Looped = true
        FloppaRainSound.Parent = Workspace
        FloppaRainSound:Play()

        task.spawn(function()
            local textureId = "rbxassetid://123446364161879"
            while FloppaRainActive and FloppaRainFolder and FloppaRainFolder.Parent do
                local character = LocalPlayer.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if root then
                    for _ = 1, 2 do
                        if not FloppaRainActive then break end
                        local part = Instance.new("Part")
                        part.Name = "NightHubFloppa"
                        part.Size = Vector3.new(3, 3, 3)
                        part.Anchored = true
                        part.CanCollide = false
                        part.CanTouch = false
                        part.CanQuery = false
                        part.Material = Enum.Material.SmoothPlastic
                        part.Color = Color3.fromRGB(255, 255, 255)
                        part.CFrame = CFrame.new(
                            root.Position + Vector3.new(math.random(-65, 65), 65, math.random(-65, 65))
                        )
                        part.Parent = FloppaRainFolder
                        for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Top, Enum.NormalId.Bottom}) do
                            local decal = Instance.new("Decal")
                            decal.Texture = textureId
                            decal.Face = face
                            decal.Parent = part
                        end
                        local destination = part.CFrame - Vector3.new(0, 85, 0)
                        local tween = TweenService:Create(part, TweenInfo.new(4.5, Enum.EasingStyle.Linear), {CFrame = destination})
                        tween:Play()
                        Debris:AddItem(part, 5)
                    end
                end
                task.wait(0.35)
            end
        end)
    end

    local function ExecuteCommandLocally(cmd, targetName, senderName, extraArgs)
        local targetPlayer = Players:FindFirstChild(targetName)
        if not targetPlayer then return end

        if cmd == "RAGDOLL" then
            if targetPlayer == LocalPlayer then task.spawn(function() TriggerRagdollEffect(targetPlayer) end) end
        elseif cmd == "FIRE" then
            if targetPlayer == LocalPlayer then ApplyFireVisual(targetPlayer) end
        elseif cmd == "UNFIRE" then
            if targetPlayer == LocalPlayer then RemoveFireVisual(targetPlayer) end
        elseif cmd == "FLOPPARAIN" then
            if targetPlayer == LocalPlayer then task.spawn(StartFloppaRain) end
        elseif cmd == "UNFLOPPA" then
            if targetPlayer == LocalPlayer then StopFloppaRain() end
        elseif cmd == "KILL" then pcall(function() targetPlayer.Character:BreakJoints() end)
        elseif cmd == "LOOPKILL" then if targetPlayer == LocalPlayer then TriggerLoopKill(targetPlayer) end
        elseif cmd == "UNLOOPKILL" then if targetPlayer == LocalPlayer then UnLoopKill(targetPlayer) end
        elseif cmd == "FLOAT" then if targetPlayer == LocalPlayer then TriggerFloat(targetPlayer) end
        elseif cmd == "UNFLOAT" then if targetPlayer == LocalPlayer then UnFloat(targetPlayer) end
        elseif cmd == "REJOIN" then
            if targetPlayer == LocalPlayer then
                pcall(function()
                    TeleportService:Teleport(game.PlaceId, LocalPlayer)
                end)
            end
        elseif cmd == "KILLPLUS" then if targetPlayer == LocalPlayer then KillPlus(targetPlayer) end
        elseif cmd == "FREEZE" then pcall(function() targetPlayer.Character.HumanoidRootPart.Anchored = true end)
        elseif cmd == "UNFREEZE" then pcall(function() targetPlayer.Character.HumanoidRootPart.Anchored = false end)
        elseif cmd == "JAIL" then CreateAndManageJail(targetPlayer)
        elseif cmd == "UNJAIL" then RemoveJail(targetPlayer)
        elseif cmd == "CASTIGO" then if targetPlayer == LocalPlayer then CastigoPlayer(targetPlayer) end
        elseif cmd == "UNCASTIGO" or cmd == "DESCASTIGO" then if targetPlayer == LocalPlayer then DescastigoPlayer(targetPlayer) end
        elseif cmd == "FLING" then if targetPlayer == LocalPlayer then ApplyFling() end
        elseif cmd == "ANONNY" then if targetPlayer == LocalPlayer then ApplyAnonny() end
        elseif cmd == "GLITCH" then if targetPlayer == LocalPlayer then StartGlitch(targetPlayer) end
        elseif cmd == "UNGLITCH" then if targetPlayer == LocalPlayer then StopGlitch(targetPlayer) end
        elseif cmd == "EXPLODE" then
            pcall(function()
                local hrp = targetPlayer.Character.HumanoidRootPart
                local explosion = Instance.new("Explosion", workspace)
                explosion.Position = hrp.Position
                explosion.BlastRadius = 15
                explosion.BlastPressure = 500000
                targetPlayer.Character:BreakJoints()
            end)
        elseif cmd == "KICK" then
            if targetPlayer == LocalPlayer then
                local reason = (extraArgs and extraArgs ~= "") and extraArgs or KickCustomReason
                pcall(function() LocalPlayer:Kick(reason) end)
            end
        elseif cmd == "CRASH" then if targetPlayer == LocalPlayer then while true do end end
        elseif cmd == "JUMPS1" then if targetPlayer == LocalPlayer then task.spawn(function() TriggerCustomJumpscare(JUMPSCARES[1]) end) end
        elseif cmd == "JUMPS2" then if targetPlayer == LocalPlayer then task.spawn(function() TriggerCustomJumpscare(JUMPSCARES[2]) end) end
        elseif cmd == "JUMPS3" then if targetPlayer == LocalPlayer then task.spawn(function() TriggerCustomJumpscare(JUMPSCARES[3]) end) end
        elseif cmd == "JUMPS4" then if targetPlayer == LocalPlayer then task.spawn(function() TriggerCustomJumpscare(JUMPSCARES[4]) end) end
        elseif cmd == "JEFFJUMPSCARE" then if targetPlayer == LocalPlayer then task.spawn(function() TriggerCustomJumpscare(JUMPSCARES[5]) end) end
        elseif cmd == "FLASHBANG" then if targetPlayer == LocalPlayer then task.spawn(TriggerFlashBangEffect) end
        elseif cmd == "FLASH" then task.spawn(function() pcall(function() ToggleFlashForPlayer(targetPlayer) end) end)
        elseif cmd == "NUKE" then if targetPlayer == LocalPlayer then task.spawn(TriggerAdvancedNukeEffect) end
        elseif cmd == "BACKROOMS_ALL" then task.spawn(TriggerBackroomsEffect)
        elseif cmd == "SHARINGAN_ALL" then task.spawn(TriggerSharinganEffect)
        elseif cmd == "BACKROOMS" then if targetPlayer == LocalPlayer then task.spawn(TriggerBackroomsEffect) end
        elseif cmd == "UNBACKROOMS" then if targetPlayer == LocalPlayer then task.spawn(function() ReturnFromMap("Backrooms", clearBackrooms) end) end
        elseif cmd == "BACKROOMS188" then if targetPlayer == LocalPlayer then task.spawn(TriggerBackroomsLevel188) end
        elseif cmd == "UNBACKROOMS188" then if targetPlayer == LocalPlayer then task.spawn(function() ReturnFromMap("Backrooms Level 188", ClearBackroomsLevel188) end) end
        elseif cmd == "POOLROOMS" then if targetPlayer == LocalPlayer then task.spawn(TriggerPoolroomsEffect) end
        elseif cmd == "UNPOOLROOMS" then if targetPlayer == LocalPlayer then task.spawn(function() ReturnFromMap("Poolrooms", function() POOL.clear(true) end) end) end
        elseif cmd == "UNBLOXFRUITS" then if targetPlayer == LocalPlayer then task.spawn(function() ReturnFromMap("Blox Fruits", ClearBloxFruitsMap) end) end
        elseif cmd == "UNLIFEFORM" then if targetPlayer == LocalPlayer then task.spawn(StopLifeform) end
        elseif cmd == "SUKUNA_DOMAIN" then task.spawn(function() pcall(function() TriggerSukunaDomainEffect(targetName) end) end)
        elseif cmd == "GOJO_DOMAIN" then
            task.spawn(function()
                pcall(function() GOJO.run(senderName, targetName) end)
            end)
        elseif cmd == "BLOXFRUITS" then if targetPlayer == LocalPlayer then task.spawn(function() TriggerBloxFruitsMap(targetName) end) end
        elseif cmd == "ILHABLOX" then if targetPlayer == LocalPlayer then task.spawn(function() pcall(function() WORLD.enter("ILHABLOX", senderName) end) end) end
        elseif cmd == "UNILHABLOX" then if targetPlayer == LocalPlayer then task.spawn(function() pcall(function() WORLD.exit("ILHABLOX") end) end) end
        elseif cmd == "FNAF2" then if targetPlayer == LocalPlayer then task.spawn(function() pcall(function() WORLD.enter("FNAF2", senderName) end) end) end
        elseif cmd == "UNFNAF2" then if targetPlayer == LocalPlayer then task.spawn(function() pcall(function() WORLD.exit("FNAF2") end) end) end
        elseif cmd == "NOLI_SPAWN" then if senderName ~= LocalPlayer.Name then task.spawn(function() pcall(function() NOLI.run(senderName, targetName) end) end) end
        elseif cmd == "NOLI_CLEAR" then if senderName ~= LocalPlayer.Name then pcall(function() NOLI.clearLocal(true) end) end
        elseif cmd == "NOLI_FEINT" then if senderName ~= LocalPlayer.Name then pcall(function() NOLI.feintLocal() end) end
        elseif cmd == "HOLLOWPURPLE" then if targetPlayer == LocalPlayer then task.spawn(function() TriggerHollowPurpleEffect(senderName) end) end
        elseif cmd == "SHARINGAN" then if targetPlayer == LocalPlayer then task.spawn(TriggerSharinganEffect) end
        elseif cmd == "C00LKIDDMAPEFFECT" then if targetPlayer == LocalPlayer then task.spawn(function() TriggerC00lkiddMapEffect(targetName) end) end
        elseif cmd == "C00LKIDDRUSH" then if targetPlayer == LocalPlayer then task.spawn(TriggerC00lkiddRush) end
        elseif cmd == "GONER" then
            if targetPlayer == LocalPlayer then task.spawn(ApplyGonerMorphToLocalPlayer) end
        elseif cmd == "LIFEFORM" then
            if targetPlayer == LocalPlayer then
                task.spawn(function()
                    local ok, err = pcall(InvokeTheLifeform)
                    if not ok then
                        warn("[Night Hub The Lifeform] " .. tostring(err))
                        WindUI:Notify({Title = "The Lifeform", Content = "Ocorreu um erro ao iniciar a sequência.", Duration = 5})
                    end
                end)
            end
        elseif cmd == "VERIFY" then if targetPlayer == LocalPlayer then task.spawn(ExecuteVerifyCommand) end
        elseif cmd == "COPYAVATAR" then if targetPlayer == LocalPlayer then CopyAvatarFrom(senderName) end
        elseif cmd == "RPNAME" then
            if targetPlayer == LocalPlayer and extraArgs and extraArgs ~= "" then
                local reFolder = ReplicatedStorage:FindFirstChild("RE")
                local rpTextRemote = reFolder and reFolder:FindFirstChild("1RPNam1eTex1t")
                if rpTextRemote then
                    pcall(function()
                        rpTextRemote:FireServer("RolePlayName", string.sub(tostring(extraArgs), 1, 20))
                    end)
                end
            end
        elseif cmd == "RPBIO" then
            if targetPlayer == LocalPlayer and extraArgs and extraArgs ~= "" then
                local reFolder = ReplicatedStorage:FindFirstChild("RE")
                local rpTextRemote = reFolder and reFolder:FindFirstChild("1RPNam1eTex1t")
                if rpTextRemote then
                    pcall(function()
                        rpTextRemote:FireServer("RolePlayBio", string.sub(tostring(extraArgs), 1, 30))
                    end)
                end
            end
        elseif cmd == "SAY" then
            if targetPlayer == LocalPlayer and extraArgs and extraArgs ~= "" then
                pcall(function()
                    local chatServiceOk, textChatService = pcall(function() return game:GetService("TextChatService") end)
                    if chatServiceOk and textChatService and textChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                        local channels = textChatService:FindFirstChild("TextChannels")
                        local generalChannel = channels and channels:FindFirstChild("RBXGeneral")
                        if generalChannel then generalChannel:SendAsync(extraArgs); return end
                    end
                    local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
                    if chatEvents then
                        local sayRequest = chatEvents:FindFirstChild("SayMessageRequest")
                        if sayRequest then sayRequest:FireServer(extraArgs, "All") end
                    end
                end)
            end
        elseif cmd == "C00LKIDDSKIN" or cmd == "C00LKIDDAVATAR" then
            if targetPlayer == LocalPlayer then
                task.spawn(ApplyC00lkiddAvatar)
            end
        elseif cmd == "LAG" then
            if targetPlayer == LocalPlayer then
                LaggingActive = not LaggingActive
                if LaggingActive then task.spawn(function() while LaggingActive do local x = 0 for i=1,1500000 do x = math.sin(i) end task.wait(0.01) end end) end
            end
        elseif cmd == "BRING" then
            if targetPlayer == LocalPlayer then
                local senderPlayer = Players:FindFirstChild(senderName)
                if senderPlayer and senderPlayer.Character and senderPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    local myChar = LocalPlayer.Character
                    if myChar and myChar:FindFirstChild("HumanoidRootPart") then
                        myChar.HumanoidRootPart.CFrame = senderPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(3, 0, 0)
                    end
                end
            end
        end
    end

    local function ParseAndExecuteChatCommand(speakerPlayer, message)
        message = message:match("^%s*(.-)%s*$")
        if message:sub(1, 1) ~= ";" then return end
        if not OWNERS[speakerPlayer.Name] and not MODS[speakerPlayer.Name] and not CLIENTS[speakerPlayer.Name] then return end

        local spaceIndex = message:find(" ")
        local cmdStr, targetStr, extraArgs
        if spaceIndex then
            cmdStr = message:sub(2, spaceIndex - 1):upper()
            local remainder = message:sub(spaceIndex + 1):match("^%s*(.-)%s*$")
            
            if cmdStr == "SAY" or cmdStr == "KICK" or cmdStr == "RPNAME" or cmdStr == "RPBIO" then
                local nextSpace = remainder:find(" ")
                if nextSpace then
                    targetStr = remainder:sub(1, nextSpace - 1)
                    extraArgs = remainder:sub(nextSpace + 1):match("^%s*(.-)%s*$")
                else
                    targetStr = remainder
                    extraArgs = ""
                end
            else
                local nextSpace = remainder:find(" ")
                if nextSpace then
                    targetStr = remainder:sub(1, nextSpace - 1)
                else
                    targetStr = remainder
                end
            end
        else
            cmdStr = message:sub(2):upper()
            targetStr = speakerPlayer.Name
        end

        if cmdStr == "BACKROOMSALL" or cmdStr == "BACKROOMS_ALL"
            or cmdStr == "SHARINGANALL" or cmdStr == "SHARINGAN_ALL"
            or cmdStr == "NOLI_CLEAR" or cmdStr == "NOLI_FEINT" then
            targetStr = speakerPlayer.Name
        end

        if not cmdStr or cmdStr == "" then return end
        
        local realTargetName = nil
        if targetStr and targetStr ~= "" then
            for _, p in ipairs(Players:GetPlayers()) do
                if p.Name:lower() == targetStr:lower() or p.DisplayName:lower() == targetStr:lower() then
                    realTargetName = p.Name
                    break
                end
            end
            if not realTargetName then realTargetName = targetStr end
        else
            realTargetName = speakerPlayer.Name
        end

        local commandMap = {
            ["KILL"]="KILL", ["REJOIN"]="REJOIN", ["KILLPLUS"]="KILLPLUS", ["LOOPKILL"]="LOOPKILL", ["UNLOOPKILL"]="UNLOOPKILL", ["FLOAT"]="FLOAT", ["UNFLOAT"]="UNFLOAT", ["FREEZE"]="FREEZE", ["UNFREEZE"]="UNFREEZE", 
            ["JAIL"]="JAIL", ["UNJAIL"]="UNJAIL", ["CASTIGO"]="CASTIGO", ["DESCASTIGO"]="DESCASTIGO", ["UNCASTIGO"]="UNCASTIGO", ["BRING"]="BRING", ["FLING"]="FLING", ["ANONNY"]="ANONNY",
            ["GLITCH"]="GLITCH", ["UNGLITCH"]="UNGLITCH",
            ["EXPLODE"]="EXPLODE", ["KICK"]="KICK", ["CRASH"]="CRASH", ["LAG"]="LAG", 
            ["NUKE"]="NUKE", ["JUMPS1"]="JUMPS1", ["JUMPS2"]="JUMPS2", ["JUMPS3"]="JUMPS3", 
            ["JUMPS4"]="JUMPS4", ["FLASHBANG"]="FLASHBANG", ["FLASH"]="FLASH", ["C00LKIDDRUSH"]="C00LKIDDRUSH", ["BACKROOMS"]="BACKROOMS", ["UNBACKROOMS"]="UNBACKROOMS", ["BACKROOMS188"]="BACKROOMS188", ["UNBACKROOMS188"]="UNBACKROOMS188", ["BACKROOMSALL"]="BACKROOMS_ALL", ["BACKROOMS_ALL"]="BACKROOMS_ALL", ["POOLROOMS"]="POOLROOMS", ["UNPOOLROOMS"]="UNPOOLROOMS",
            ["SUKUNADOMAIN"]="SUKUNA_DOMAIN", ["SUKUNA_DOMAIN"]="SUKUNA_DOMAIN", ["GOJODOMAIN"]="GOJO_DOMAIN", ["GOJO_DOMAIN"]="GOJO_DOMAIN", ["UNLIMITEDVOID"]="GOJO_DOMAIN", ["BLOXFRUITS"]="BLOXFRUITS", ["UNBLOXFRUITS"]="UNBLOXFRUITS", ["UNLIFEFORM"]="UNLIFEFORM", ["BLOXFRUITS_MAP"]="BLOXFRUITS", ["HOLLOWPURPLE"]="HOLLOWPURPLE", ["SHARINGAN"]="SHARINGAN", ["SHARINGANALL"]="SHARINGAN_ALL", ["SHARINGAN_ALL"]="SHARINGAN_ALL", ["C00LKIDDMAPEFFECT"]="C00LKIDDMAPEFFECT", ["VERIFY"]="VERIFY", ["COPYAVATAR"]="COPYAVATAR", 
            ["SAY"]="SAY", ["RPNAME"]="RPNAME", ["RPBIO"]="RPBIO", ["C00LKIDD"]="C00LKIDDSKIN", ["C00LKIDDAVATAR"]="C00LKIDDAVATAR",
            ["GONER"]="GONER", ["ILHABLOX"]="ILHABLOX", ["UNILHABLOX"]="UNILHABLOX", ["ILHADOBLOX"]="ILHABLOX", ["FNAF2"]="FNAF2", ["UNFNAF2"]="UNFNAF2", ["FNAF"]="FNAF2", ["UNFNAF"]="UNFNAF2", ["NOLI_SPAWN"]="NOLI_SPAWN", ["NOLI_CLEAR"]="NOLI_CLEAR", ["NOLI_FEINT"]="NOLI_FEINT", ["LIFEFORM"]="LIFEFORM",
            ["RAGDOLL"]="RAGDOLL", 
            ["JEFFJUMPSCARE"]="JEFFJUMPSCARE", ["FIRE"]="FIRE", ["UNFIRE"]="UNFIRE", ["FLOPPARAIN"]="FLOPPARAIN", ["UNFLOPPA"]="UNFLOPPA"
        }
        local mappedCmd = commandMap[cmdStr]
        if mappedCmd then ExecuteCommandLocally(mappedCmd, realTargetName, speakerPlayer.Name, extraArgs) end
    end

    local function SendBroadcastCommand(commandSyntax)
        if not IsAuthorizedLocal then return end
        local fullMessage = commandSyntax
        pcall(function()
            local chatServiceOk, textChatService = pcall(function() return game:GetService("TextChatService") end)
            if chatServiceOk and textChatService and textChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                local channels = textChatService:FindFirstChild("TextChannels")
                local generalChannel = channels and channels:FindFirstChild("RBXGeneral")
                if generalChannel then generalChannel:SendAsync(fullMessage); return end
            end
            local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
            if chatEvents then
                local sayRequest = chatEvents:FindFirstChild("SayMessageRequest")
                if sayRequest then sayRequest:FireServer(fullMessage, "All") end
            end
        end)
    end

    SendNetworkCommand = function(cmd, target, extra, commandSyntax)
        if not IsAuthorizedLocal then return end
        local carriesText = (cmd == "KICK" or cmd == "RPNAME" or cmd == "RPBIO")
        local fullMessage = commandSyntax .. " " .. target .. ((carriesText and extra and extra ~= "") and (" " .. tostring(extra)) or "")
        pcall(function()
            local chatServiceOk, textChatService = pcall(function() return game:GetService("TextChatService") end)
            if chatServiceOk and textChatService and textChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                local channels = textChatService:FindFirstChild("TextChannels")
                local generalChannel = channels and channels:FindFirstChild("RBXGeneral")
                if generalChannel then generalChannel:SendAsync(fullMessage); return end
            end
            local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
            if chatEvents then
                local sayRequest = chatEvents:FindFirstChild("SayMessageRequest")
                if sayRequest then sayRequest:FireServer(fullMessage, "All") end
            end
        end)
    end

    local function SpeakCustomText(targetName, text)
        if not IsAuthorizedLocal then return end
        local fullMessage = ";say " .. tostring(targetName) .. " " .. tostring(text)
        pcall(function()
            local chatServiceOk, textChatService = pcall(function() return game:GetService("TextChatService") end)
            if chatServiceOk and textChatService and textChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                local channels = textChatService:FindFirstChild("TextChannels")
                local generalChannel = channels and channels:FindFirstChild("RBXGeneral")
                if generalChannel then generalChannel:SendAsync(fullMessage); return end
            end
            local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
            if chatEvents then
                local sayRequest = chatEvents:FindFirstChild("SayMessageRequest")
                if sayRequest then sayRequest:FireServer(fullMessage, "All") end
            end
        end)
    end

    -- O receptor permanece ativo em todos os clientes com o Night Hub Runtime.
    -- Apenas a janela visual depende de IsAuthorizedLocal (definido acima).
    pcall(function()
        if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            TextChatService.MessageReceived:Connect(function(msg)
                if msg.TextSource then
                    local p = Players:GetPlayerByUserId(msg.TextSource.UserId)
                    if p then ParseAndExecuteChatCommand(p, msg.Text) end
                end
            end)
        else
            Players.PlayerChatted:Connect(function(player, message)
                ParseAndExecuteChatCommand(player, message)
            end)
        end
    end)

    -- Idioma fixo: Português do Brasil.
    local NightHubLanguage = "Brazil"

    local function GetAdminDescription(v)
        if NightHubLanguage == "Brazil" then
            return "Execute " .. v.title .. " no Jogador"
        end
        return "Execute " .. v.title .. " to the Player"
    end

    local function GetEffectDescription(v)
        local command = string.upper(v.cmd or "")
        if command == "JUMPS1" or command == "JUMPS2" or command == "JUMPS3" or command == "JUMPS4" then
            if NightHubLanguage == "Brazil" then
                return "Faça um Jumpscare no Jogador"
            end
            return "Make a Jumpscare For Player"
        elseif command == "BACKROOMS" then
            if NightHubLanguage == "Brazil" then
                return "Teleporte o Jogador para backrooms"
            end
            return "Teleport The Player to backrooms"
        elseif command == "POOLROOMS" then
            if NightHubLanguage == "Brazil" then
                return "Teleporte o Jogador para Poolrooms"
            end
            return "Teleport The Player to Poolrooms"
        elseif command == "FLASHBANG" then
            if NightHubLanguage == "Brazil" then
                return "FlashBang visual no Jogador"
            end
            return "FlashBang visual on the Player"
        elseif command == "FLASH" then
            if NightHubLanguage == "Brazil" then
                return "Alterna o efeito elétrico dourado do Fantasma no jogador selecionado"
            end
            return "Toggles Fantasma's golden lightning effect on the selected player"
        elseif command == "SUKUNA_DOMAIN" then
            if NightHubLanguage == "Brazil" then
                return "Aplica um efeito ao jogador"
            end
            return "Fantasma1l domain with shrine, dark enclosure, red moon and slashes"
        end

        if NightHubLanguage == "Brazil" then
            return "Crie um Efeito no Jogador"
        end
        return "Make a Effect to the Player"
    end

    RefreshAllDropdowns()

    -- ============================================================
    -- MAPS TAB
    -- Somente mapas/locais que movem o jogador para uma área própria.
    -- ============================================================
    Tabs.Maps:Section({ Title = "Fantasma1l Hub Map", Icon = "map" })

    local mapCmds = {
        {title = "Backrooms", desc = "Teleporta o Player selecionado para as Backrooms", cmd = "BACKROOMS", unTitle = "unbackrooms", unCmd = "UNBACKROOMS"},
        {title = "Backrooms Level 188", desc = "Teleporta o Player selecionado para o Level 188 (modelo 15169021437)", cmd = "BACKROOMS188", unTitle = "unbackrooms188", unCmd = "UNBACKROOMS188"},
        {title = "Poolrooms", desc = "Teleporta o Player selecionado para as Poolrooms", cmd = "POOLROOMS", unTitle = "unpoolrooms", unCmd = "UNPOOLROOMS"},
        {title = "Ilha do Blox", desc = "Teleporta o Player selecionado para a Ilha do Blox", cmd = "ILHABLOX", unTitle = "unilhablox", unCmd = "UNILHABLOX"},
        {title = "FNAF 2", desc = "Teleporta o Player selecionado para o FNAF 2", cmd = "FNAF2", unTitle = "unfnaf2", unCmd = "UNFNAF2"},
        {title = "Blox Fruits", desc = "Teleporta o Player selecionado para o mapa Blox Fruits", cmd = "BLOXFRUITS", unTitle = "unbloxfruits", unCmd = "UNBLOXFRUITS"},
        {title = "The Lifeform", desc = "VOCÊ NÃO PODE ESCAPAR", cmd = "LIFEFORM", unTitle = "unlifeform", unCmd = "UNLIFEFORM"},
    }

    for _, v in ipairs(mapCmds) do
        Tabs.Maps:Button({
            Title = v.title,
            Desc = v.desc,
            Callback = function() if not IsAuthorizedLocal then return end;
                if SelectedTarget ~= "" then
                    SendNetworkCommand(v.cmd, SelectedTarget, nil, ";" .. v.cmd:lower())
                end
            end
        })
        if v.unCmd then
            Tabs.Maps:Button({
                Title = v.unTitle,
                Desc = v.cmd == "LIFEFORM" and "Encerra a entidade The Lifeform" or "Remove o mapa e retorna o jogador à posição anterior",
                Callback = function() if not IsAuthorizedLocal then return end;
                    if SelectedTarget ~= "" then
                        SendNetworkCommand(v.unCmd, SelectedTarget, nil, ";" .. v.unTitle)
                    end
                end
            })
        end
    end

    Tabs.Admin:Button({
        Title = ";Kick",
        Desc = (NightHubLanguage == "Brazil" and "Executa ;Kick NomeDoJogador Motivo" or "Runs ;Kick PlayerName Reason"),
        Callback = function() if not IsAuthorizedLocal then return end;
            if SelectedTarget ~= "" then SendNetworkCommand("KICK", SelectedTarget, KickCustomReason, ";Kick") end
        end
    })

    Tabs.Admin:Input({
        Title = "Motivo do Kick",
        Desc = "Mensagem que será exibida ao jogador expulso",
        Default = KickCustomReason,
        Placeholder = "Digite o motivo do Kick...",
        Callback = function(Value) if not IsAuthorizedLocal then return end;
            KickCustomReason = tostring(Value or "")
        end
    })
    
    local adminCmds = {
        {title = ";kill", desc = "Kill the Target", cmd = "KILL"},
        {title = ";rejoin", desc = "Make the Target rejoin the server", cmd = "REJOIN"},
        {title = ";loopkill", desc = "Kill the Target in loop", cmd = "LOOPKILL"},
        {title = ";unloopkill", desc = "Stop the LoopKill on the Target", cmd = "UNLOOPKILL"},
        {title = ";float", desc = "Make the Target float to the sky", cmd = "FLOAT"},
        {title = ";unfloat", desc = "Stop the Float on the Target", cmd = "UNFLOAT"},
        {title = ";killplus", desc = "KillPlus the Target", cmd = "KILLPLUS"},
        {title = ";freeze", desc = "Freeze the Target", cmd = "FREEZE"},
        {title = ";unfreeze", desc = "Unfreeze the Target", cmd = "UNFREEZE"},
        {title = ";jail", desc = "Jail the Target", cmd = "JAIL"},
        {title = ";unjail", desc = "Unjail the Target", cmd = "UNJAIL"},
        {title = ";castigo", desc = "Envia o jogador para a cela de castigo do KitAdmin", cmd = "CASTIGO"},
        {title = ";uncastigo", desc = "Remove a cela de castigo e restaura a posição anterior", cmd = "UNCASTIGO"},
        {title = ";fire", desc = "Aplica um efeito visual de fogo no jogador", cmd = "FIRE"},
        {title = ";unfire", desc = "Remove o efeito visual de fogo do jogador", cmd = "UNFIRE"},
        {title = ";bring", desc = "Bring the Target", cmd = "BRING"},
        {title = ";fling", desc = "Fling the Target", cmd = "FLING"},
        {title = ";anonny", desc = "Anonny (Sliding and light fling)", cmd = "ANONNY"},
        {title = ";glitch", desc = "Glitch target (R6/R15 loop)", cmd = "GLITCH"},
        {title = ";unglitch", desc = "Stop target glitch", cmd = "UNGLITCH"},
        {title = ";explode", desc = "Explode the Target", cmd = "EXPLODE"},
        {title = ";lag", desc = "Lag the Target", cmd = "LAG"},
        {title = ";crash", desc = "Crash the Target", cmd = "CRASH"},
        {title = ";verify", desc = "Verify with Night_#### in chat", cmd = "VERIFY"},
    }

    for _, v in ipairs(adminCmds) do
        Tabs.Admin:Button({
            Title = v.title,
            Desc = GetAdminDescription(v),
            Callback = function() if not IsAuthorizedLocal then return end;
                if SelectedTarget ~= "" then SendNetworkCommand(v.cmd, SelectedTarget, nil, v.title) end
            end
        })
    end

    Tabs.Admin:Button({
        Title = "Goner",
        Desc = "Envia o morph Goner para o jogador selecionado",
        Callback = function() if not IsAuthorizedLocal then return end;
            if SelectedTarget ~= "" then SendNetworkCommand("GONER", SelectedTarget, nil, ";goner") end
        end
    })

    local effectCmds = {
        {title = ";flopparain", command = ";flopparain", desc = "Ativa a chuva visual de Floppas", cmd = "FLOPPARAIN"},
        {title = ";unfloppa", command = ";unfloppa", desc = "Encerra a chuva de Floppas", cmd = "UNFLOPPA"},
        {title = ";nuke", desc = "Advanced Nuke the Target", cmd = "NUKE"},
        {title = "Jumpscare 1", command = ";jumps1", desc = "", cmd = "JUMPS1"},
        {title = "Jumpscare 2", command = ";jumps2", desc = "", cmd = "JUMPS2"},
        {title = "Jumpscare 3", command = ";jumps3", desc = "", cmd = "JUMPS3"},
        {title = "Jumpscare 4", command = ";jumps4", desc = "", cmd = "JUMPS4"},
        {title = "Novo Jeff The Killer Jumpscare", command = ";JeffJumpscare", desc = "Jumpscare do Jeff The Killer com áudio do Jumpscare 3", cmd = "JEFFJUMPSCARE"},
        {title = "FlashBang", command = ";flashbang", desc = "", cmd = "FLASHBANG"},
        {title = ";flash", command = ";flash", desc = "Efeito elétrico dourado do Fantasma1l: raios, partículas, rastro e velocidade 200", cmd = "FLASH"},
        {title = ";holowpurple", desc = "Hollow Purple Effect & Teleport", cmd = "HOLLOWPURPLE"},
        {title = ";sharingan", desc = "Ativa o Sharingan", cmd = "SHARINGAN"},
        {title = ";sukunadomain", desc = "Expansão do Fantasma1l: caixa escura, santuário, lua vermelha, brasas e cortes", cmd = "SUKUNA_DOMAIN"},
        {title = ";gojodomain", desc = "Vazio Ilimitado v3 do Fantasma: cosmos roxo/azul, buraco negro e sequência cinematográfica", cmd = "GOJO_DOMAIN"},
        {title = "Sharingan All", command = ";sharinganall", desc = "Sharingan para todos os usuários do Night Hub", cmd = "SHARINGAN_ALL"},
        {title = ";c00lkiddmapeffect", desc = "C00lkidd Map Effect (Musica 142930434 e Decals pelo mapa)", cmd = "C00LKIDDMAPEFFECT"},
        {title = "C00lkiddRush", command = ";c00lkiddrush", desc = "C00lkidd persegue o jogador com 22 de Speed e jumpscare ao alcançar", cmd = "C00LKIDDRUSH"},
        {title = ";copymeavatar", desc = "Copia o avatar inteiro do player selecionado", cmd = "COPYAVATAR"},
        {title = ";c00lkidd", desc = "C00lkidd the Target", cmd = "C00LKIDDSKIN"},
        {title = "C00lkiddAvatar", command = ";c00lkiddavatar", desc = "Transforma o jogador no avatar C00lkidd", cmd = "C00LKIDDAVATAR"},
    }

    for _, v in ipairs(effectCmds) do
        Tabs.Effects:Button({
            Title = v.title,
            Desc = GetEffectDescription(v),
            Callback = function() if not IsAuthorizedLocal then return end;
                if v.cmd == "BACKROOMS_ALL" then
                    SendBroadcastCommand(";backroomsall")
                elseif v.cmd == "SHARINGAN_ALL" then
                    SendBroadcastCommand(";sharinganall")
                elseif SelectedEffectTarget ~= "" then
                    SendNetworkCommand(v.cmd, SelectedEffectTarget, nil, v.command or v.title)
                end
            end
        })
    end

    Tabs.Say:Section({ Title = "Nome + bio", Icon = "user-round" })
    Tabs.Say:Input({
        Title = "Nome ex Fantasma1l",
        Default = "",
        Placeholder = "Digite o RP Name (máx. 20 caracteres)",
        Callback = function(Value) if not IsAuthorizedLocal then return end;
            CustomRPName = string.sub(tostring(Value or ""), 1, 20)
        end,
    })
    Tabs.Say:Input({
        Title = "Bio",
        Default = "",
        Placeholder = "Digite a RP Bio (máx. 30 caracteres)",
        Callback = function(Value) if not IsAuthorizedLocal then return end;
            CustomRPBio = string.sub(tostring(Value or ""), 1, 30)
        end,
    })
    Tabs.Say:Button({
        Title = "Nome/bio personalizada",
        Desc = "Muda o nome e a bio do jogador selecionado.",
        Callback = function() if not IsAuthorizedLocal then return end;
            if SelectedTarget == "" or not Players:FindFirstChild(SelectedTarget) then
                WindUI:Notify({Title = "Nome + bio", Content = "Selecione um jogador que esteja na partida.", Duration = 3})
                return
            end
            if CustomRPName == "" and CustomRPBio == "" then
                WindUI:Notify({Title = "Nome + bio", Content = "Preencha o Nome ou a Bio antes de aplicar.", Duration = 3})
                return
            end
            if CustomRPName ~= "" then
                SendNetworkCommand("RPNAME", SelectedTarget, CustomRPName, ";rpname")
            end
            if CustomRPBio ~= "" then
                SendNetworkCommand("RPBIO", SelectedTarget, CustomRPBio, ";rpbio")
            end
        end,
    })

    Tabs.Say:Input({
        Title = "Texto da Mensagem",
        Default = "",
        Placeholder = "Digite a frase...",
        Callback = function(Value) if not IsAuthorizedLocal then return end; TextToSay = Value end,
    })

    Tabs.Say:Button({
        Title = ";say",
        Desc = "Say with the Target",
        Callback = function() if not IsAuthorizedLocal then return end;
            if SelectedTarget ~= "" and TextToSay ~= "" then SpeakCustomText(SelectedTarget, TextToSay) end  
        end
    })

    -- ============================================================
    -- MONSTROS MORPH | GONER NO JOGADOR SELECIONADO
    -- O comando é recebido pelo cliente-alvo e aplicado localmente nele.
    -- ============================================================
    local SelectedMorphTarget = LocalPlayer.Name
    MorphPlayerDropdown = Tabs.Morphs:Dropdown({
        Title = "Selecionar jogador para Morph",
        Values = GetAllPlayerNames(),
        Value = LocalPlayer.Name,
        Callback = function(Value) if not IsAuthorizedLocal then return end;
            SelectedMorphTarget = tostring(Value or "")
        end,
    })

    Tabs.Morphs:Button({
        Title = "Goner",
        Desc = "Envia o morph Goner para o jogador selecionado",
        Callback = function() if not IsAuthorizedLocal then return end;
            if SelectedMorphTarget == "" or not Players:FindFirstChild(SelectedMorphTarget) then
                WindUI:Notify({Title = "Goner", Content = "Selecione um jogador que esteja na partida.", Duration = 3})
                return
            end
            SendNetworkCommand("GONER", SelectedMorphTarget, nil, ";goner")
        end,
    })

    Tabs.Morphs:Button({
        Title = ";noli",
        Desc = "Manda o Noli perseguir e atacar o jogador selecionado",
        Callback = function() if not IsAuthorizedLocal then return end;
            pcall(function() NOLI.cast(SelectedMorphTarget) end)
        end,
    })
    Tabs.Morphs:Button({
        Title = ";unnoli",
        Desc = "Faz o Noli ir embora",
        Callback = function() if not IsAuthorizedLocal then return end;
            pcall(function() NOLI.cancelAll() end)
        end,
    })
    Tabs.Morphs:Button({
        Title = ";nolifinta",
        Desc = "Finta: mostra o aviso sem teleportar e deixa o proximo teleporte mais rapido",
        Callback = function() if not IsAuthorizedLocal then return end;
            pcall(function() NOLI.feint() end)
        end,
    })

    -- Não alterar UICorners globais: Brookhaven, Delta e outras GUIs ficam intactas.

    -- ============================================================
    -- MODULO TEXT67: Configuracao, Denuncia, Server Hop, FNAF 2, Ilha do Blox,
    -- Noli, Dominio do Sukuna e degrade azul (portado do text67).
    -- Cada parte roda isolada: se uma falhar, o resto do hub continua.
    -- ============================================================
    pcall(function()
        local Players = game:GetService("Players")
        local Lighting = game:GetService("Lighting")
        local TweenService = game:GetService("TweenService")
        local RunService = game:GetService("RunService")
        local UserInputService = game:GetService("UserInputService")
        local HttpService = game:GetService("HttpService")
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local StarterGui = game:GetService("StarterGui")
        local CoreGui = game:GetService("CoreGui")
        local Debris = game:GetService("Debris")
        local SoundService = game:GetService("SoundService")
        local TeleportService = game:GetService("TeleportService")
        local PathfindingService = game:GetService("PathfindingService")
        local ContentProvider = game:GetService("ContentProvider")
        local TextChatService = game:GetService("TextChatService")
        local MarketplaceService = game:GetService("MarketplaceService")
        local CollectionService = game:GetService("CollectionService")
        local Workspace = game:GetService("Workspace")
        local LocalPlayer = Players.LocalPlayer
        local IS_ADMIN = IsAuthorizedLocal
        local ICON_ID = "rbxassetid://96158245519599"
        local WHITELIST = {}
        for n in pairs(OWNERS) do WHITELIST[n] = { Role = "DONO" } WHITELIST[string.lower(n)] = { Role = "DONO" } end
        local activeScriptUsers = { [LocalPlayer.Name] = true }
        local FantasmaTag = { enabled = true, peers = {}, aliases = {}, myColor = function() return 1 end, refreshAll = function() end }
        local function sendNetCmd(text) pcall(function() SendBroadcastCommand(text) end) end
        local function runBlock(name, fn)
            local ok, err = pcall(fn)
            if not ok then warn("[Fantasma1l/" .. name .. "] " .. tostring(err)) end
        end

        local SUK_SHRINE       = "18726352770"
        local SUK_CUTS         = "17225837968"
        local SUK_AUDIO        = "rbxassetid://6590147536"
        local SHRINE_Y         = 13
        local SUK_SHRINE_MODEL = 16303278003
        local SUK_MESH_BASE    = "14741511539"
        local SUK_TEX_BASE     = "14741577814"
        local SUK_MESH_TEETH   = "14741511361"
        local SUK_TEX_TEETH    = "14741606287"
        local SUK_MESH_SKULLS  = "14741511460"
        local SUK_TEX_SKULLS   = "14741593918"
        local SUK_MESH_HORNS   = "14741511478"
        local SUK_TEX_HORNS    = "14741553001"
        local SUK_SKYBOX         = "95851846624912"
        local function notify(t, txt)
            pcall(function() StarterGui:SetCore("SendNotification", { Title = t, Text = txt, Duration = 5 }) end)
        end

        local function getRealImageIdDelta(id)
            local cleanId = tostring(id):match("%d+")
            if not cleanId then return "rbxassetid://" .. id end
            return "rbxassetid://" .. cleanId
        end

        -- >>> CORREÇÃO DAS IMAGENS: converte ID de Decal em textura de imagem <<<
        local imageCache = {}
        local function resolveImage(id)
            local clean = tostring(id):match("%d+")
            if not clean then return tostring(id) end
            if imageCache[clean] then return imageCache[clean] end

            local fallback = "rbxassetid://" .. clean
            local result = fallback
            local objs
            local ok, r = pcall(function() return game:GetObjects(fallback) end)
            if ok and r and r[1] then objs = r end
            if not objs then
                local ok2, m = pcall(function() return game:GetService("InsertService"):LoadAsset(tonumber(clean)) end)
                if ok2 and m then objs = m:GetChildren() end
            end
            if objs and objs[1] then
                local o = objs[1]
                local tex
                if o:IsA("Decal") or o:IsA("Texture") then
                    tex = o.Texture
                elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then
                    tex = o.Image
                else
                    local d = o:FindFirstChildWhichIsA("Decal", true) or o:FindFirstChildWhichIsA("Texture", true)
                    if d then tex = d.Texture end
                end
                if tex and tex ~= "" then result = tex end
                pcall(function() o:Destroy() end)
            end

            imageCache[clean] = result
            return result
        end
        local function fetchAssetAsModel(id)
            local s, objs = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(id)) end)
            if s and objs and #objs > 0 then
                local m = Instance.new("Model")
                for _, o in ipairs(objs) do o.Parent = m end
                if not m.PrimaryPart then m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart", true) end
                return m
            end
            return nil
        end

        runBlock("AntiLag", function()
            -- ================== ANTI-LAG (desempenho) ==================
            FantasmaPerf = { level = "Desligado", saved = nil }
            function FantasmaPerf.save()
                if FantasmaPerf.saved then return end
                local sv = { shadows = Lighting.GlobalShadows, fx = {} }
                pcall(function() sv.quality = settings().Rendering.QualityLevel end)
                for _, e in ipairs(Lighting:GetChildren()) do
                    if e:IsA("BloomEffect") or e:IsA("BlurEffect") or e:IsA("SunRaysEffect") or e:IsA("DepthOfFieldEffect") then
                        sv.fx[e] = e.Enabled
                    end
                end
                local t = workspace:FindFirstChildOfClass("Terrain")
                if t then sv.deco = t.Decoration end
                FantasmaPerf.saved = sv
            end
            function FantasmaPerf.set(level)
                FantasmaPerf.save()
                local sv = FantasmaPerf.saved
                FantasmaPerf.level = level
                local t = workspace:FindFirstChildOfClass("Terrain")
                if level == "Desligado" then
                    pcall(function() Lighting.GlobalShadows = sv.shadows end)
                    for e, v in pairs(sv.fx) do if e.Parent then e.Enabled = v end end
                    if t and sv.deco ~= nil then pcall(function() t.Decoration = sv.deco end) end
                    if sv.quality then pcall(function() settings().Rendering.QualityLevel = sv.quality end) end
                    return
                end
                -- Leve / Forte: só reduz gráficos do mapa (nenhuma função do hub é removida)
                pcall(function() Lighting.GlobalShadows = false end)
                for e in pairs(sv.fx) do if e.Parent then e.Enabled = false end end
                if level == "Forte" then
                    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
                    if t then pcall(function() t.Decoration = false end) end
                else
                    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level05 end)
                end
            end

        end)


        runBlock("Sukuna", function()
            -- ================== SUKUNA: CORTES (CLEAVE) + CENÁRIO SOMBRIO (usados no domínio e no choque) ==================
            SHRINE_YAW = 0   -- ajuste da direção do santuário (0/90/180/270) — também no painel > Configuração
            CLEAVE_LOW = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

            -- corte do Sukuna: núcleo branco/prateado + rastro preto + brilho vermelho, risca o ar e deixa rastro
            function cleaveLine(parent, a, b, w, life)
                life = life or 0.4
                local TSv = game:GetService("TweenService")
                local DBv = game:GetService("Debris")
                local holder = Instance.new("Part")
                holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch, holder.CastShadow = true, false, false, false, false
                holder.Transparency = 1
                holder.Size = Vector3.new(0.2, 0.2, 0.2)
                holder.CFrame = CFrame.new(a)
                holder.Parent = parent
                local function att(pos)
                    local at = Instance.new("Attachment")
                    at.Parent = holder
                    at.WorldPosition = pos
                    return at
                end
                local a0, am, a1 = att(a), att(a), att(a)
                local beams = {}
                local function bm(x0, x1, w0, w1, color, emis, tr)
                    local m = Instance.new("Beam")
                    m.Attachment0, m.Attachment1 = x0, x1
                    m.Width0, m.Width1 = w0, w1
                    m.FaceCamera, m.Segments = true, 1
                    m.Color = ColorSequence.new(color)
                    m.Transparency = NumberSequence.new(tr)
                    m.LightEmission, m.LightInfluence = emis, 0
                    m.Parent = holder
                    beams[#beams + 1] = m
                end
                local RED, BLK, WHT = Color3.fromRGB(235, 0, 12), Color3.new(0, 0, 0), Color3.fromRGB(245, 248, 255)
                bm(a0, am, 0, w * 4, RED, 1, 0.6)
                bm(am, a1, w * 4, 0, RED, 1, 0.6)
                bm(a0, am, 0, w * 2.2, BLK, 0, 0.05)
                bm(am, a1, w * 2.2, 0, BLK, 0, 0.05)
                bm(a0, am, 0, w, WHT, 1, 0)
                bm(am, a1, w, 0, WHT, 1, 0)
                local trail
                if not CLEAVE_LOW then
                    trail = Instance.new("Beam")
                    trail.Attachment0, trail.Attachment1 = a0, a1
                    trail.Width0, trail.Width1 = w * 0.5, w * 0.5
                    trail.FaceCamera, trail.Segments = true, 1
                    trail.Color = ColorSequence.new(Color3.fromRGB(150, 0, 10))
                    trail.Transparency = NumberSequence.new(0.4)
                    trail.LightEmission, trail.LightInfluence = 0, 0
                    trail.Parent = holder
                end
                DBv:AddItem(holder, life + 1.6)
                task.spawn(function()
                    pcall(function()
                        for i = 1, 5 do
                            local p1 = a + (b - a) * (i / 5)
                            a1.WorldPosition = p1
                            am.WorldPosition = (a + p1) / 2
                            RunService.Heartbeat:Wait()
                        end
                        -- faíscas no fim do corte
                        local sp = Instance.new("Part")
                        sp.Anchored, sp.CanCollide, sp.CanQuery, sp.CanTouch, sp.CastShadow = true, false, false, false, false
                        sp.Transparency = 1
                        sp.Size = Vector3.new(0.2, 0.2, 0.2)
                        sp.Position = b
                        sp.Parent = parent
                        local e = Instance.new("ParticleEmitter")
                        e.Rate = 0
                        e.Lifetime = NumberRange.new(0.3, 0.7)
                        e.Speed = NumberRange.new(10, 35)
                        e.SpreadAngle = Vector2.new(180, 180)
                        e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 0) })
                        e.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(255, 30, 30))
                        e.LightEmission, e.LightInfluence = 1, 0
                        e.Parent = sp
                        e:Emit(CLEAVE_LOW and 4 or 10)
                        DBv:AddItem(sp, 1)
                        for _, m in ipairs(beams) do
                            TSv:Create(m, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Width0 = 0, Width1 = 0 }):Play()
                        end
                        if trail then
                            TSv:Create(trail, TweenInfo.new(life + 0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Width0 = 0, Width1 = 0 }):Play()
                        end
                    end)
                end)
            end

            -- cenário do Santuário Malevolente: chão rachado brilhando, entulho, pilares e montanhas cortados ao meio
            function buildSukunaScenery(parent, center, halfX, halfZ, count, avoid)
                avoid = avoid or 0
                local function mk(size, cf, color, mat, transp)
                    local p = Instance.new("Part")
                    p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, true
                    p.Size, p.CFrame, p.Color = size, cf, color
                    p.Material = mat or Enum.Material.Slate
                    p.Transparency = transp or 0
                    p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
                    p.Parent = parent
                    return p
                end
                local function rpos()
                    local pos
                    for _ = 1, 8 do
                        pos = center + Vector3.new((math.random() * 2 - 1) * halfX, 0, (math.random() * 2 - 1) * halfZ)
                        if (Vector3.new(pos.X - center.X, 0, pos.Z - center.Z)).Magnitude >= avoid then break end
                    end
                    return pos
                end
                local ROCK, ROCK2 = Color3.fromRGB(34, 28, 30), Color3.fromRGB(22, 18, 20)
                local GLOW = Color3.fromRGB(255, 25, 25)

                -- rachaduras brilhando no chão
                for _ = 1, count * 5 do
                    local p = rpos()
                    local c = mk(Vector3.new(0.5 + math.random() * 0.8, 0.15, 18 + math.random() * 60),
                        CFrame.new(p + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, math.random() * math.pi, 0), GLOW, Enum.Material.Neon, 0.1)
                    c.CastShadow = false
                end
                -- entulho espalhado
                for _ = 1, count * 12 do
                    local p = rpos()
                    local s = 0.8 + math.random() * 4
                    mk(Vector3.new(s * (0.6 + math.random()), s * (0.4 + math.random() * 0.8), s * (0.6 + math.random())),
                        CFrame.new(p + Vector3.new(0, s * 0.3, 0)) * CFrame.Angles(math.random() * 0.8, math.random() * 6.28, math.random() * 0.8),
                        (math.random() < 0.5) and ROCK or ROCK2)
                end
                -- bloco cortado ao meio (parte de cima desliza), com a linha do corte brilhando
                local function sliced(p, w, h, d)
                    local base = CFrame.new(p) * CFrame.Angles(0, math.random() * math.pi, 0)
                    local cutH = h * (0.35 + math.random() * 0.3)
                    mk(Vector3.new(w, cutH, d), base * CFrame.new(0, cutH / 2, 0), ROCK)
                    local slide = (math.random() < 0.5 and 1 or -1) * (w * 0.06 + math.random() * 4)
                    mk(Vector3.new(w * 0.97, h - cutH, d * 0.97),
                        base * CFrame.new(slide, cutH + (h - cutH) / 2 + 1.5, slide * 0.4) * CFrame.Angles(0, 0, math.rad(slide * 0.8)), ROCK)
                    local g = mk(Vector3.new(w * 1.02, 0.35, d * 1.02), base * CFrame.new(0, cutH + 0.2, 0), GLOW, Enum.Material.Neon, 0.1)
                    g.CastShadow = false
                end
                for _ = 1, count do
                    sliced(rpos(), 12 + math.random() * 16, 40 + math.random() * 70, 12 + math.random() * 16)
                end
                -- montanhas cortadas ao fundo
                for _ = 1, 3 do
                    local ang = math.random() * math.pi * 2
                    local p = center + Vector3.new(math.cos(ang) * halfX * 0.9, 0, math.sin(ang) * halfZ * 0.9)
                    sliced(p, 90 + math.random() * 60, 110 + math.random() * 80, 90 + math.random() * 60)
                end
                -- pedaços de terra flutuando
                for _ = 1, count * 2 do
                    local p = rpos() + Vector3.new(0, 15 + math.random() * 55, 0)
                    local s = 2 + math.random() * 7
                    mk(Vector3.new(s * 1.3, s * 0.7, s), CFrame.new(p) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6), ROCK2)
                end
            end

            SUKUNA_BUSY, SUKUNA_ABORT, SUKUNA_CASTER = false, false, nil
            DOMAIN_BATTLE = { active = false, token = 0, count = 0 }

            -- ================== EXPANSÃO DE DOMÍNIO (SUKUNA) - SANTUÁRIO MALEVOLENTE ==================
            -- Igual ao jeito que a expansão do Gojo é feita: o lançador é teleportado para um domínio
            -- isolado, longe do mapa, em vez de um efeito preso no mesmo lugar. Antes de teleportar,
            -- aparece a bolinha preta/ciano (igual a do Gojo). Lá dentro: fundo com a skybox vermelha,
            -- chão azul escuro, o santuário sobe primeiro, depois cortes brancos finos, e a câmera treme
            -- como se o personagem estivesse sendo cortado. Afeta só o próprio lançador: ninguém mais é
            -- teleportado, atingido ou perde vida por esse domínio.
            local function buildMalevolentShrine(parent)
                local built
                local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. SUK_SHRINE_MODEL) end)
                if ok and objs and objs[1] then
                    built = objs[1]
                    if not built:IsA("Model") then
                        local wrap = Instance.new("Model")
                        for _, o in ipairs(objs) do o.Parent = wrap end
                        built = wrap
                    end
                end
                if not built then
                    -- modelo unificado não carregou: monta na mão com as 4 partes (base, dentes, crânios, chifres)
                    built = Instance.new("Model")
                    local function meshPart(meshId, texId, size, cf)
                        local mp = Instance.new("MeshPart")
                        mp.MeshId = "rbxassetid://" .. meshId
                        mp.TextureID = "rbxassetid://" .. texId
                        mp.Size = size
                        mp.CFrame = cf
                        mp.Anchored = true
                        mp.CanCollide = false
                        mp.Parent = built
                        return mp
                    end
                    local base = meshPart(SUK_MESH_BASE, SUK_TEX_BASE, Vector3.new(70, 45, 70), CFrame.new(0, 25, 0))
                    built.PrimaryPart = base
                    meshPart(SUK_MESH_TEETH, SUK_TEX_TEETH, Vector3.new(55, 22, 12), CFrame.new(0, 12, -28))
                    meshPart(SUK_MESH_SKULLS, SUK_TEX_SKULLS, Vector3.new(60, 2, 60), CFrame.new(0, 0.5, 0))
                    for _, ang in ipairs({ 0, 90, 180, 270 }) do
                        meshPart(SUK_MESH_HORNS, SUK_TEX_HORNS, Vector3.new(4, 34, 4), CFrame.new(0, 17, 0) * CFrame.Angles(0, math.rad(ang), 0) * CFrame.new(28, 0, 0))
                    end
                end
                for _, p in ipairs(built:GetDescendants()) do
                    if p:IsA("BasePart") then p.Anchored, p.CanCollide = true, false end
                end
                if not built.PrimaryPart then built.PrimaryPart = built:FindFirstChildWhichIsA("BasePart", true) end
                built.Parent = parent
                return built
            end

            -- domo esférico (bola), em vez da Sky tradicional em caixa/hexaedro
            local function buildSkyDome(parent, center, radius, imageId)
                local ball = Instance.new("Part")
                -- sem Shape = Ball: a forma nativa de bola competia com o SpecialMesh e escondia
                -- o decal por dentro (você via de fora, mas nada de dentro). Deixando o Shape padrão,
                -- só o SpecialMesh desenha a esfera, e a textura aparece certinho por dentro.
                ball.Anchored, ball.CanCollide, ball.CanQuery, ball.CanTouch, ball.CastShadow = true, false, false, false, false
                ball.Size = Vector3.new(radius * 2, radius * 2, radius * 2)
                ball.CFrame = CFrame.new(center)
                ball.Color = Color3.new(1, 1, 1)
                ball.Material = Enum.Material.SmoothPlastic
                ball.Transparency = 0
                ball.Parent = parent
                local mesh = Instance.new("SpecialMesh")
                mesh.MeshType = Enum.MeshType.Sphere
                mesh.Scale = Vector3.new(-1, 1, 1)   -- inverte a normal pra ficar visível por dentro
                mesh.Parent = ball
                local tex = "rbxassetid://" .. tostring(imageId):gsub("%D", "")
                for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left,
                    Enum.NormalId.Right, Enum.NormalId.Top, Enum.NormalId.Bottom }) do
                    local dec = Instance.new("Decal")
                    dec.Face = face
                    dec.Texture = tex
                    dec.Parent = ball
                end
                return ball
            end

            -- ===== CONFIG DE DANO (coloque no topo do script) =====
            HUB_ACEITAR_DANO = true        -- false = você não toma dano de domínio dos outros
            SUKUNA_DANO_PERCENT = 0.5      -- 0.5 = 50% da vida máxima do alvo; 1 = mata
            SUKUNA_RAIO = 600              -- quem usa o hub dentro desse raio (studs) é PUXADO pro domínio via rede
            SUKUNA_RECOVER = nil           -- (interno) limpeza de emergência caso a expansão dê erro no meio

            function runSukunaDomainInner(senderName)
                local sp = Players:FindFirstChild(senderName)
                local sc = sp and sp.Character
                local sh = sc and sc:FindFirstChild("HumanoidRootPart")
                local sHum = sc and sc:FindFirstChildOfClass("Humanoid")
                if not sh or not sHum or sHum.Health <= 0 then return end

                if type(GOJO) == "table" and GOJO.busy and not DOMAIN_BATTLE.active then
                    SUKUNA_CASTER = senderName
                    startDomainBattle(GOJO.casterName, senderName, GOJO.currentTarget)
                    return
                end
                if DOMAIN_BATTLE.active or SUKUNA_BUSY then return end
                SUKUNA_BUSY = true
                SUKUNA_ABORT = false
                SUKUNA_CASTER = senderName

                local TweenService = game:GetService("TweenService")
                local Debris = game:GetService("Debris")
                local iAmCaster = (senderName == LocalPlayer.Name)
                local casterPos = sh.Position

                -- personagem de quem roda o script (caster OU usuário do hub que recebeu o comando pela rede)
                local myChar = LocalPlayer.Character
                local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
                local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
                if iAmCaster and (not myHrp or not myHum or myHum.Health <= 0) then
                    SUKUNA_BUSY = false
                    return
                end
                local dist = myHrp and (myHrp.Position - casterPos).Magnitude or math.huge
                local near = iAmCaster or dist <= 80                       -- só pra bolinha de invocação
                -- >>> CORREÇÃO: usuário do hub dentro do raio TAMBÉM é teleportado pro domínio (antes só tomava dano parado no mapa)
                local participant = iAmCaster or (dist <= SUKUNA_RAIO and HUB_ACEITAR_DANO ~= false
                    and myHum ~= nil and myHum.Health > 0)
                local oldWS = 16
                if iAmCaster and sHum.WalkSpeed > 0 then oldWS = sHum.WalkSpeed end

                local function mkp(parent, size, cf, color, mat, transp, shape)
                    local p = Instance.new("Part")
                    p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
                    if shape then p.Shape = shape end
                    p.Size, p.CFrame, p.Color = size, cf, color
                    p.Material = mat or Enum.Material.SmoothPlastic
                    p.Transparency = transp or 0
                    p.Parent = parent
                    return p
                end
                local function tw(obj, t, props, style, dir)
                    local tween = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
                    tween:Play()
                    return tween
                end

                local folder = Instance.new("Folder")
                folder.Name = "SukunaDomain"
                folder.Parent = workspace

                -- Bolinha preta/ciano de invocação
                if near then
                    local sphere = mkp(folder, Vector3.new(1, 1, 1), CFrame.new(casterPos), Color3.new(0, 0, 0), nil, 0, Enum.PartType.Ball)
                    local shell  = mkp(folder, Vector3.new(1, 1, 1), CFrame.new(casterPos), Color3.fromRGB(150, 220, 255), Enum.Material.Neon, 0.85, Enum.PartType.Ball)
                    tw(sphere, 0.7, { Size = Vector3.new(22, 22, 22) }, Enum.EasingStyle.Back)
                    tw(shell, 0.7, { Size = Vector3.new(26, 26, 26) }, Enum.EasingStyle.Back)
                    task.delay(1.1, function()
                        pcall(function()
                            tw(sphere, 0.3, { Size = Vector3.new(1, 1, 1) })
                            tw(shell, 0.3, { Size = Vector3.new(1, 1, 1), Transparency = 1 })
                        end)
                    end)
                end
                if iAmCaster then sHum.WalkSpeed = 0 end
                pcall(function()
                    local snd = Instance.new("Sound", sh)
                    snd.SoundId, snd.Volume = SUK_AUDIO, 5
                    snd:Play()
                    Debris:AddItem(snd, 20)
                end)

                task.wait(1.1)
                if SUKUNA_ABORT then
                    pcall(function() folder:Destroy() end)
                    if iAmCaster then sHum.WalkSpeed = oldWS end
                    SUKUNA_BUSY = false
                    return
                end

                if not participant then
                    -- longe demais (ou com HUB_ACEITAR_DANO = false): não é puxado, só assiste o efeito e libera
                    task.wait(3)
                    pcall(function() folder:Destroy() end)
                    SUKUNA_BUSY = false
                    return
                end

                local saved, hiddenAtm, hiddenSky = {}, {}, {}
                local atm, sky
                local returnCF = myHrp.CFrame
                local C = Vector3.new(((tonumber(sp.UserId) or 0) % 40) * 800, 9503, 500)
                local spawnSpot = CFrame.lookAt(C + Vector3.new(0, 8, 40), C + Vector3.new(0, 4, 0))

                for _, k in ipairs({ "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "FogColor", "FogStart", "FogEnd", "ExposureCompensation" }) do
                    pcall(function() saved[k] = Lighting[k] end)
                end
                pcall(function()
                    for _, c in ipairs(Lighting:GetChildren()) do
                        if c:IsA("Atmosphere") then table.insert(hiddenAtm, c) c.Parent = nil
                        elseif c:IsA("Sky") then table.insert(hiddenSky, c) c.Parent = nil end
                    end
                end)

                -- Chão do domínio
                local floorPart = mkp(folder, Vector3.new(500, 4, 500), CFrame.new(C), Color3.fromRGB(8, 14, 40), Enum.Material.SmoothPlastic, 0)
                floorPart.CanCollide = true
                for _, off in ipairs({ Vector3.new(-250, 120, 0), Vector3.new(250, 120, 0), Vector3.new(0, 120, -250), Vector3.new(0, 120, 250), Vector3.new(0, 245, 0) }) do
                    local b = mkp(folder, Vector3.new(500, 500, 4), CFrame.new(C + off), Color3.new(1, 1, 1), nil, 1)
                    b.CanCollide = true
                end

                -- ===== 1. SOMENTE O CÉU VERMELHO =====
                -- Offset = 1 faz a atmosfera afetar só o céu, sem pintar o resto do mapa
                pcall(function() Lighting.ClockTime = 0 end)
                pcall(function() Lighting.Ambient = Color3.fromRGB(90, 90, 110) end)
                pcall(function() Lighting.OutdoorAmbient = Color3.fromRGB(90, 90, 110) end)

                sky = Instance.new("Sky")
                sky.Name = "SukunaSky"
                sky.StarCount = 0
                sky.CelestialBodiesShown = false
                sky.Parent = Lighting

                atm = Instance.new("Atmosphere")
                atm.Name = "SukunaAtmosphere"
                atm.Color = Color3.fromRGB(255, 0, 0)
                atm.Decay = Color3.fromRGB(190, 0, 0)
                atm.Density, atm.Offset, atm.Glare, atm.Haze = 0.6, 1, 0, 10
                atm.Parent = Lighting

                -- ===== LIMPEZA (idempotente: roda no fim normal OU se a expansão der erro no meio) =====
                local shakeName = "SukunaShake" .. tostring(math.random(1, 1000000))
                local domainOn = true
                local function cleanupAll()
                    domainOn = false
                    pcall(function() RunService:UnbindFromRenderStep(shakeName) end)
                    pcall(function()
                        myHrp.Anchored = false
                        myHrp.AssemblyLinearVelocity = Vector3.zero
                        myChar:PivotTo(returnCF)
                    end)
                    pcall(function() atm:Destroy() end)
                    pcall(function() sky:Destroy() end)
                    for k, v in pairs(saved) do pcall(function() Lighting[k] = v end) end
                    for _, a in ipairs(hiddenAtm) do pcall(function() a.Parent = Lighting end) end
                    for _, a in ipairs(hiddenSky) do pcall(function() a.Parent = Lighting end) end
                    if iAmCaster then pcall(function() sHum.WalkSpeed = oldWS end) end
                    pcall(function() folder:Destroy() end)
                    SUKUNA_BUSY = false
                    SUKUNA_RECOVER = nil
                end
                SUKUNA_RECOVER = cleanupAll

                -- ===== TELEPORTE PRO DOMÍNIO (reforçado: se o jogo puxar de volta, teleporta de novo) =====
                local function goDomain()
                    pcall(function()
                        myHum.Sit = false
                        myHrp.Anchored = false
                        myHrp.AssemblyLinearVelocity = Vector3.zero
                        myChar:PivotTo(spawnSpot)
                    end)
                end
                goDomain()
                task.spawn(function()
                    local t0 = os.clock()
                    while domainOn and os.clock() - t0 < 1.5 and myHrp.Parent do
                        task.wait(0.1)
                        if (myHrp.Position - C).Magnitude > 400 then goDomain() end
                    end
                end)
                notify("Sukuna", "Você entrou no Santuário Malevolente!")

                -- quem foi puxado pela rede (não é o Sukuna) leva dano durante a expansão
                if not iAmCaster then
                    task.spawn(function()
                        local total = myHum.MaxHealth * SUKUNA_DANO_PERCENT
                        for _ = 1, 20 do
                            if SUKUNA_ABORT or not domainOn or myHum.Health <= 0 then break end
                            pcall(function() myHum:TakeDamage(total / 20) end)
                            task.wait(0.5)
                        end
                    end)
                end

                -- Santuário do Sukuna
                local shrine = buildMalevolentShrine(folder)
                if shrine and shrine.PrimaryPart then
                    local floorTop = C.Y + 2
                    local bcf, bs = shrine:GetBoundingBox()
                    local bo = shrine:GetPivot().Position.Y - (bcf.Position.Y - bs.Y / 2)
                    local tcf = CFrame.new(C.X, floorTop + bo + 0, C.Z - 40)
                    local scf = tcf * CFrame.new(0, -45, 0)
                    shrine:PivotTo(scf)
                    for i = 1, 50 do
                        local a = i / 50
                        shrine:PivotTo(scf:Lerp(tcf, a * a * (3 - 2 * a)))
                        task.wait(0.015)
                    end
                    shrine:PivotTo(tcf)
                end

                -- Tremor de câmera
                local cam = workspace.CurrentCamera
                local shake = 0
                RunService:BindToRenderStep(shakeName, Enum.RenderPriority.Camera.Value + 1, function()
                    if shake > 0.01 and cam then
                        local s = shake
                        cam.CFrame = cam.CFrame
                            * CFrame.Angles((math.random() - 0.5) * 0.05 * s, (math.random() - 0.5) * 0.05 * s, (math.random() - 0.5) * 0.08 * s)
                            + Vector3.new((math.random() - 0.5) * 0.6 * s, (math.random() - 0.5) * 0.6 * s, 0)
                        shake *= 0.9
                    end
                end)

                -- ===== 2. CORTES (EFEITO DO MODELO 18618934824, TAMANHO AJUSTADO) =====
                local SUKUNA_CUT_ID = 18618934824
                local cutTemplate
                local cok, cobjs = pcall(function() return game:GetObjects("rbxassetid://" .. SUKUNA_CUT_ID) end)
                if cok and cobjs and cobjs[1] then
                    cutTemplate = cobjs[1]
                    if not cutTemplate:IsA("Model") then
                        local wrap = Instance.new("Model")
                        for _, o in ipairs(cobjs) do o.Parent = wrap end
                        cutTemplate = wrap
                    end
                else
                    notify("Sukuna", "Não consegui carregar o efeito dos cortes.")
                end

                -- tamanho original do efeito (maior dimensão), para ajustar pelo tamanho desejado em studs
                local cutBaseSize = 1
                if cutTemplate then
                    pcall(function()
                        local s = cutTemplate:GetExtentsSize()
                        cutBaseSize = math.max(s.X, s.Y, s.Z, 0.01)
                    end)
                end

                local function spawnNewCut(pos, dir)
                    if not cutTemplate then return end
                    local m = cutTemplate:Clone()
                    for _, p in ipairs(m:GetDescendants()) do
                        if p:IsA("BasePart") then
                            p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
                        elseif p:IsA("ParticleEmitter") or p:IsA("Trail") or p:IsA("Beam") then
                            p.Enabled = true
                        elseif p:IsA("Script") or p:IsA("LocalScript") then
                            p:Destroy()
                        end
                    end
                    -- ajuste o tamanho aqui: (mín, máx) em studs da maior dimensão do corte
                    local targetSize = math.random(45, 95)
                    pcall(function() m:ScaleTo(targetSize / cutBaseSize) end)
                    m:PivotTo(CFrame.lookAt(pos, pos + dir))
                    m.Parent = folder
                    Debris:AddItem(m, 1.2)
                end

                local DOMAIN_R = 230
                local st = os.clock()
                while os.clock() - st < 10 and not SUKUNA_ABORT and myHrp.Parent and myHum.Health > 0 do
                    shake = math.min(shake + 0.12, 1.4)
                    -- cortes espalhados por TODO o domínio (chão, ar e altura)
                    for _ = 1, 6 do
                        local ang = math.random() * math.pi * 2
                        local r = math.sqrt(math.random()) * DOMAIN_R
                        local pos = C + Vector3.new(math.cos(ang) * r, 5 + math.random() * 120, math.sin(ang) * r)
                        local dir = Vector3.new(math.random() - 0.5, (math.random() - 0.5) * 0.8, math.random() - 0.5)
                        if dir.Magnitude < 0.05 then dir = Vector3.new(1, 0, 0) end
                        spawnNewCut(pos, dir.Unit)
                    end
                    -- alguns bem em volta de você
                    for _ = 1, 2 do
                        local pos = myHrp.Position + Vector3.new(math.random(-25, 25), math.random(0, 15), math.random(-25, 25))
                        local dir = Vector3.new(math.random() - 0.5, (math.random() - 0.5) * 0.6, math.random() - 0.5)
                        if dir.Magnitude < 0.05 then dir = Vector3.new(1, 0, 0) end
                        spawnNewCut(pos, dir.Unit)
                    end
                    task.wait(0.12)
                end

                -- ===== 3. LIMPEZA =====
                cleanupAll()
            end

            -- wrapper: se a expansão der erro em qualquer ponto, desfaz tudo (antes o SUKUNA_BUSY ficava preso e nunca mais rodava)
            local function runSukunaDomain(senderName)
                local ok, err = pcall(runSukunaDomainInner, senderName)
                if not ok then
                    warn("[Sukuna] " .. tostring(err))
                    if SUKUNA_RECOVER then pcall(SUKUNA_RECOVER) end
                    SUKUNA_RECOVER = nil
                    SUKUNA_BUSY = false
                    pcall(function()
                        local f = workspace:FindFirstChild("SukunaDomain")
                        if f then f:Destroy() end
                    end)
                end
            end


            function startDomainBattle() end
            TriggerSukunaDomainEffect = function(casterName) return runSukunaDomain(casterName) end
        end)

        runBlock("IlhaDoBlox", function()
            -- ================== ILHA DO BLOX (mapa do Blox Fruits + águas) ==================
            ILHABLOX = {
                token = 0, S = nil, saved = nil, hidden = {},
                MODEL_ID = "89625645114556",     -- ilha (mapa do Blox Fruits)
                WATER_ID = "11387489894",        -- águas / mar em volta da ilha
            }

            do
                local BASE = Vector3.new(14000, 6000, 0)   -- bem longe do mapa, lá em cima

                local LIGHT_PROPS = {
                    "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "FogColor", "FogStart", "FogEnd",
                    "GlobalShadows", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale",
                }

                function ILHABLOX.clear(silent)
                    ILHABLOX.token += 1
                    local S = ILHABLOX.S
                    ILHABLOX.S = nil
                    if S and S.folder then pcall(function() S.folder:Destroy() end) end
                    for _, a in ipairs(ILHABLOX.hidden) do pcall(function() a.Parent = Lighting end) end
                    ILHABLOX.hidden = {}
                    if ILHABLOX.saved then
                        for k, v in pairs(ILHABLOX.saved) do pcall(function() Lighting[k] = v end) end
                        ILHABLOX.saved = nil
                    end
                    if S and not silent then notify("Ilha do Blox", "Você saiu da Ilha do Blox.") end
                    return true
                end

                -- carrega um asset como Model (GetObjects + fallback InsertService)
                local function loadModel(id)
                    local m
                    local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(id)) end)
                    if ok and objs and objs[1] then
                        m = objs[1]
                        if not m:IsA("Model") then
                            local wrap = Instance.new("Model")
                            for _, o in ipairs(objs) do o.Parent = wrap end
                            m = wrap
                        end
                    end
                    if not m then
                        local ok2, m2 = pcall(function() return game:GetService("InsertService"):LoadAsset(tonumber(id)) end)
                        if ok2 and m2 then m = m2 end
                    end
                    return m
                end

                function ILHABLOX.spawn(partnerName)
                    notify("Ilha do Blox", "Carregando o mapa do Blox Fruits...")
                    ILHABLOX.clear(true)
                    local myToken = ILHABLOX.token

                    local S = {}
                    ILHABLOX.S = S
                    local folder = Instance.new("Folder")
                    folder.Name = "IlhaDoBlox"
                    folder.Parent = workspace
                    S.folder = folder

                    -- ===== carrega a ILHA =====
                    local model = loadModel(ILHABLOX.MODEL_ID)
                    if ILHABLOX.token ~= myToken then return end
                    if not model then
                        notify("Ilha do Blox", "Não consegui carregar o mapa (ID " .. ILHABLOX.MODEL_ID .. ").")
                        pcall(function() folder:Destroy() end)
                        ILHABLOX.S = nil
                        return
                    end

                    for _, p in ipairs(model:GetDescendants()) do
                        if p:IsA("BasePart") then p.Anchored = true p.CanCollide = true end
                    end
                    if not model.PrimaryPart then model.PrimaryPart = model:FindFirstChildWhichIsA("BasePart", true) end
                    model.Parent = folder

                    -- posiciona a ilha (base encostando em BASE)
                    local spawnCF = CFrame.new(BASE + Vector3.new(0, 50, 0))
                    if model.PrimaryPart then
                        local bcf, bs = model:GetBoundingBox()
                        local bo = model:GetPivot().Position.Y - (bcf.Position.Y - bs.Y / 2)
                        model:PivotTo(CFrame.new(BASE.X, BASE.Y + bo, BASE.Z))

                        local bcf2, bs2 = model:GetBoundingBox()
                        local rp = RaycastParams.new()
                        rp.FilterType = Enum.RaycastFilterType.Include
                        rp.FilterDescendantsInstances = { model }
                        local topY = bcf2.Position.Y + bs2.Y / 2
                        local res = workspace:Raycast(Vector3.new(bcf2.Position.X, topY + 400, bcf2.Position.Z), Vector3.new(0, -3000, 0), rp)
                        local landY = res and res.Position.Y or topY
                        spawnCF = CFrame.new(bcf2.Position.X, landY + 6, bcf2.Position.Z)
                    end

                    -- ===== carrega as ÁGUAS em volta da ilha =====
                    if ILHABLOX.WATER_ID and ILHABLOX.WATER_ID ~= "" then
                        local waterModel = loadModel(ILHABLOX.WATER_ID)
                        if ILHABLOX.token ~= myToken then return end
                        if waterModel then
                            for _, p in ipairs(waterModel:GetDescendants()) do
                                if p:IsA("BasePart") then
                                    p.Anchored = true
                                    p.CanCollide = true
                                    p.CanQuery = true
                                    p.CanTouch = true
                                end
                            end
                            if not waterModel.PrimaryPart then
                                waterModel.PrimaryPart = waterModel:FindFirstChildWhichIsA("BasePart", true)
                            end
                            waterModel.Parent = folder

                            if waterModel.PrimaryPart and model.PrimaryPart then
                                -- centraliza as águas no X/Z da ilha, com a base alinhada ao mesmo
                                -- nível vertical (BASE.Y) — assim o mar fica em volta da terra
                                local ibcf = model:GetBoundingBox()
                                local wbcf, wbs = waterModel:GetBoundingBox()
                                local wbo = waterModel:GetPivot().Position.Y - (wbcf.Position.Y - wbs.Y / 2)
                                waterModel:PivotTo(CFrame.new(ibcf.Position.X, BASE.Y + wbo, ibcf.Position.Z))
                            end
                        else
                            notify("Ilha do Blox", "Aviso: não carregou as águas (ID " .. ILHABLOX.WATER_ID .. "). A ilha continua.")
                        end
                    end

                    -- ===== iluminação =====
                    ILHABLOX.saved = {}
                    for _, k in ipairs(LIGHT_PROPS) do pcall(function() ILHABLOX.saved[k] = Lighting[k] end) end
                    local function set(k, v) pcall(function() Lighting[k] = v end) end
                    set("ClockTime", 13)
                    set("Brightness", 2)
                    set("GlobalShadows", true)
                    -- deixa o céu/fog bonitos pra combinar com o mar
                    set("FogColor", Color3.fromRGB(180, 215, 235))
                    set("FogStart", 200)
                    set("FogEnd", 5000)
                    set("Ambient", Color3.fromRGB(140, 170, 190))
                    set("OutdoorAmbient", Color3.fromRGB(150, 180, 200))

                    -- ===== teleporte =====
                    local function teleportMe()
                        local chr = LocalPlayer.Character
                        local hrp = chr and chr:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            hrp.Anchored = true
                            hrp.CFrame = spawnCF
                            task.wait(0.3)
                            hrp.Anchored = false
                        end
                    end
                    teleportMe()
                    if partnerName and partnerName ~= "" then
                        local partner = Players:FindFirstChild(partnerName)
                        if partner and partner.Character and partner.Character:FindFirstChild("HumanoidRootPart") then
                            partner.Character.HumanoidRootPart.CFrame = spawnCF + Vector3.new(6, 0, 0)
                        end
                    end

                    S.charConn = LocalPlayer.CharacterAdded:Connect(function(c)
                        local h = c:WaitForChild("HumanoidRootPart", 10)
                        if h and ILHABLOX.token == myToken then
                            task.wait(0.5)
                            h.AssemblyLinearVelocity = Vector3.zero
                            h.CFrame = spawnCF
                        end
                    end)

                    notify("Ilha do Blox", "Pronto! Mapa do Blox Fruits + águas carregados.")
                    return true
                end
            end


            WORLD = { CLEARERS = {
                ILHABLOX = function() ILHABLOX.clear(true) end,
                FNAF2    = function() FNAF2.clear(true) end,
            } }
            function WORLD.localChat(text)
                pcall(function()
                    local tc = TextChatService:FindFirstChild("TextChannels")
                    local ch = tc and tc:FindFirstChild("RBXGeneral")
                    if ch and TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                        ch:DisplaySystemMessage(text)
                    else
                        StarterGui:SetCore("ChatMakeSystemMessage", { Text = text })
                    end
                end)
            end
            function WORLD.active()
                return (ILHABLOX and ILHABLOX.S ~= nil) or (FNAF2 and FNAF2.S ~= nil)
            end
            function WORLD.remember()
                if WORLD.returnCF and WORLD.active() then return end
                local chr = LocalPlayer.Character
                local hrp = chr and chr:FindFirstChild("HumanoidRootPart")
                if hrp then WORLD.returnCF = hrp.CFrame end
            end
            function WORLD.fade(toBlack, t)
                local pg = LocalPlayer:WaitForChild("PlayerGui")
                local gui = pg:FindFirstChild("WorldExitFade")
                if not gui then
                    gui = Instance.new("ScreenGui")
                    gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "WorldExitFade", true, false, 1000
                    local f = Instance.new("Frame")
                    f.Name, f.Size, f.BackgroundColor3, f.BackgroundTransparency, f.BorderSizePixel = "F", UDim2.fromScale(1, 1), Color3.new(0, 0, 0), 1, 0
                    f.Parent = gui
                    gui.Parent = pg
                end
                local f = gui:FindFirstChild("F")
                local tw = TweenService:Create(f, TweenInfo.new(t or 0.7, Enum.EasingStyle.Quad), { BackgroundTransparency = toBlack and 0 or 1 })
                tw:Play()
                tw.Completed:Wait()
                if not toBlack then gui:Destroy() end
            end
            function WORLD.exit(w)
                if WORLD.busy then return end
                if not WORLD.returnCF and not WORLD.active() then
                    if w and WORLD.CLEARERS[w] then pcall(WORLD.CLEARERS[w]) end
                    return
                end
                WORLD.busy = true
                local ok, err = pcall(function()
                    WORLD.fade(true, 0.6)
                    if w and WORLD.CLEARERS[w] then
                        pcall(WORLD.CLEARERS[w])
                    else
                        for _, fn in pairs(WORLD.CLEARERS) do pcall(fn) end
                    end
                    task.wait(0.3)
                    local cf = WORLD.returnCF
                    if not WORLD.active() then WORLD.returnCF = nil end
                    local chr = LocalPlayer.Character
                    local hrp = chr and chr:FindFirstChild("HumanoidRootPart")
                    if hrp and cf then
                        hrp.Anchored = true
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        hrp.CFrame = cf + Vector3.new(0, 3, 0)
                        task.wait(0.3)
                        hrp.Anchored = false
                    end
                    task.wait(0.3)
                    WORLD.fade(false, 0.8)
                end)
                if not ok then
                    warn("[Mundo] " .. tostring(err))
                    pcall(function()
                        local g = LocalPlayer.PlayerGui:FindFirstChild("WorldExitFade")
                        if g then g:Destroy() end
                    end)
                end
                WORLD.busy = false
            end
            function WORLD.enter(w, partner)
                pcall(WORLD.remember)
                task.spawn(function()
                    local ok, err = pcall(function()
                        if w == "ILHABLOX" then ILHABLOX.spawn(partner)
                        elseif w == "FNAF2" then FNAF2.spawn(partner)
                        end
                    end)
                    if not ok then warn("[Mundo] " .. tostring(err)) end
                end)
            end

        end)

        runBlock("FNAF2", function()
            -- ================== FNAF 2 (mapa 134563815662337 + Freddy 13869142529 + Jumpscare 8765657361) ==================
            -- O mapa é construído no workspace (longe do mapa atual) igual às Backrooms/MeepCity4.
            -- Os animatrônicos (Freddy 13869142529) andam até VOCÊ e até o ALVO. Se pegarem você: animação + som e você morre.
            FNAF2 = {
                token = 0, S = nil, saved = nil,
                MAP_ID = "90038372438162", ANIM_ID = "13869142529",   -- MAPA do FNaF 2 / Freddy
                HIGHLIGHT = true,  -- contorno vermelho no Freddy (ajuda a achar no escuro; ponha false pra tirar)
                SINGLE = true,     -- o asset inteiro é UM animatrônico
                JUMP_ID    = "8765657361",                -- JUMPSCARE: modelo + script (usa a tela/som/modelo de dentro dele)
                WALK_ANIM  = "rbxassetid://135552757941237",  -- animação do Freddy ANDANDO/CORRENDO (toca enquanto ele se move, para quando ele para)
                JUMP_FLIP  = false,                            -- se o jumpscare aparecer de costas, troque pra true
                JUMP_IMG   = "rbxassetid://134604574029060",  -- (reserva) imagem se o modelo acima não trouxer nada
                JUMP_SOUND = "rbxassetid://5111163553",       -- som do jumpscare (sempre usado)
                BASE = Vector3.new(-14000, 9000, 0),
                SPEED = 8,         -- velocidade do Freddy (studs/s) - menor = mais lento
                CATCH = 5,         -- distância pra "pegar"
                HOUR_SECONDS = 45, -- segundos reais de cada "hora" da noite (12 AM -> 6 AM = 6 horas)
                HOME = Vector3.new(-14032.9, 9006.7, 68.0),   -- onde o Freddy fica PARADO e CALMO (X, Y, Z do seu console)
                SPAWN_POS  = Vector3.new(-13941.9, 9003.9, -71.9),  -- ONDE VOCÊ NASCE no FNaF 2
                ATTACK_POS = Vector3.new(-13940.2, 9003.9, 3.0),    -- pra onde o Freddy TELEPORTA (depois da câmera) pra pegar/perseguir o alvo
                ERR_ID = "114583276912002",                   -- ERRO da câmera (imagem e/ou som)
                CAM_FIRST = 12,                -- segundos até o Freddy aparecer numa câmera pela 1ª vez
                CAM_MIN = 10, CAM_MAX = 20,    -- intervalo (s) entre uma aparição e outra (diminui conforme a noite avança)
                ERR_TIME = 3,                  -- quanto tempo a câmera fica com ERRO antes dele aparecer nela
                STARE_MIN = 7, STARE_MAX = 14, -- quanto tempo ele fica olhando pra câmera
                CHASE_HOUR = 0,                -- a partir dessa hora ele teleporta pro ATTACK_POS e persegue (0 = sempre; 4 = só de 4 AM em diante; 99 = nunca)
                CHASE_TIME = 20,               -- segundos perseguindo antes de voltar calmo pro lugar dele
                FLASH_ID = "14886536073",                      -- lanterna
                MONITOR_IMG = "194464827", MONITOR_TRANSP = 0.3,   -- adesivo do monitor (0 = opaco, 1 = invisível)
                CAM_MAP_IMG = "130782022950969",               -- mapa das câmeras (CAM 01, CAM 02...)
                SND_CAM_UP = "rbxassetid://6575973725",        -- som de abrir o monitor (FNAF Camera Up)
                SND_STATIC = "rbxassetid://98298255550047",    -- estática das câmeras (FNAF 2 Camera Static)
                MIN_ANIMS = 1,     -- se o modelo vier com 1 só, quantas cópias criar (suba pra 3-4 se quiser mais)
            }

            function FNAF2.loadAsset(id)
                local m
                local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
                if ok and objs and objs[1] then
                    m = Instance.new("Model")
                    for _, o in ipairs(objs) do o.Parent = m end
                end
                if not m then
                    local ok2, a = pcall(function() return game:GetService("InsertService"):LoadAsset(tonumber(id)) end)
                    if ok2 and a then m = a end
                end
                return m
            end

            function FNAF2.clear(silent)
                FNAF2.token += 1
                local S = FNAF2.S
                FNAF2.S = nil
                if S and S.hbConn then pcall(function() S.hbConn:Disconnect() end) end
                if S and S.charConn then pcall(function() S.charConn:Disconnect() end) end
                if S then pcall(FNAF2.cleanupHUD, S) end
                if S and S.sound then pcall(function() S.sound:Destroy() end) end
                if S and S.jumpHandle then pcall(function() S.jumpHandle:Destroy() end) end
                if S and S.folder then pcall(function() S.folder:Destroy() end) end
                pcall(function()
                    local g = LocalPlayer.PlayerGui:FindFirstChild("FNAF2Jump")
                    if g then g:Destroy() end
                end)
                if FNAF2.saved then
                    for k, v in pairs(FNAF2.saved) do pcall(function() Lighting[k] = v end) end
                    FNAF2.saved = nil
                end
                if S and not silent then notify("FNAF 2", "Você saiu do FNAF 2.") end
                return true
            end

            -- ponto livre (6 studs de altura) e com teto acima = chão de DENTRO do prédio
            function FNAF2.isIndoor(pos, rp)
                if workspace:Raycast(pos + Vector3.new(0, 0.5, 0), Vector3.new(0, 6, 0), rp) then return false end
                return workspace:Raycast(pos + Vector3.new(0, 6.5, 0), Vector3.new(0, 40, 0), rp) ~= nil
            end

            -- todos os chãos internos numa coluna (x, z), de cima pra baixo
            function FNAF2.floors(x, z, topY, len, rp)
                local out = {}
                local y = topY + 50
                local bottom = topY - len
                for _ = 1, 14 do
                    local res = workspace:Raycast(Vector3.new(x, y, z), Vector3.new(0, -(y - bottom), 0), rp)
                    if not res then break end
                    local p = res.Position
                    if res.Normal.Y >= 0.7 and FNAF2.isIndoor(p, rp) then table.insert(out, p) end
                    y = p.Y - 0.5
                end
                return out
            end

            -- acha onde você nasce no mapa (dentro do prédio)
            function FNAF2.findSpawn(model)
                local bcf, bs = model:GetBoundingBox()
                local rp = RaycastParams.new()
                rp.FilterType = Enum.RaycastFilterType.Include
                rp.FilterDescendantsInstances = { model }
                local topY = bcf.Position.Y + bs.Y / 2
                local len = bs.Y + 200

                -- 1) SpawnLocation do mapa, se estiver dentro
                for _, d in ipairs(model:GetDescendants()) do
                    if d:IsA("SpawnLocation") then
                        local p = d.Position + Vector3.new(0, d.Size.Y / 2, 0)
                        if FNAF2.isIndoor(p, rp) then return CFrame.new(p + Vector3.new(0, 4, 0)) end
                    end
                end

                -- 2) varre o mapa e pega o chão interno mais baixo perto do centro
                local step = math.max(8, math.min(bs.X, bs.Z) / 10)
                local nx = math.min(12, math.floor(bs.X / 2 / step))
                local nz = math.min(12, math.floor(bs.Z / 2 / step))
                local bottomY = bcf.Position.Y - bs.Y / 2
                local best, bestScore
                for ix = -nx, nx do
                    for iz = -nz, nz do
                        local x, z = bcf.Position.X + ix * step, bcf.Position.Z + iz * step
                        for _, p in ipairs(FNAF2.floors(x, z, topY, len, rp)) do
                            local score = Vector3.new(ix * step, 0, iz * step).Magnitude + (p.Y - bottomY) * 2
                            if not bestScore or score < bestScore then best, bestScore = p, score end
                        end
                    end
                    if ix % 4 == 0 then task.wait() end
                end
                if best then return CFrame.new(best + Vector3.new(0, 4, 0)) end

                -- 3) último recurso: chão no centro
                local res = workspace:Raycast(Vector3.new(bcf.Position.X, topY + 50, bcf.Position.Z), Vector3.new(0, -len, 0), rp)
                if res then return CFrame.new(res.Position + Vector3.new(0, 5, 0)) end
                return CFrame.new(bcf.Position + Vector3.new(0, bs.Y / 2 + 10, 0))
            end

            -- separa o asset dos animatrônicos em uma lista de modelos (1 por animatrônico)
            function FNAF2.splitAnims(container)
                if FNAF2.SINGLE then
                    local k = container:GetChildren()
                    if #k == 1 and k[1]:IsA("Model") then return { k[1] } end
                    return { container }
                end
                local function partCount(inst)
                    local n = 0
                    for _, d in ipairs(inst:GetDescendants()) do if d:IsA("BasePart") then n += 1 end end
                    return n
                end
                local root = container
                local kids = container:GetChildren()
                if #kids == 1 and kids[1]:IsA("Model") then root = kids[1] end

                local list = {}
                for _, c in ipairs(root:GetChildren()) do
                    if c:IsA("Model") and partCount(c) > 0 then table.insert(list, c) end
                end
                if #list >= 2 then return list end         -- o asset já tem vários animatrônicos
                if partCount(root) > 0 then                 -- senão o asset inteiro é UM animatrônico
                    if root == container then
                        local m = Instance.new("Model")
                        for _, c in ipairs(container:GetChildren()) do c.Parent = m end
                        return { m }
                    end
                    return { root }
                end
                return {}
            end

            -- ===== JUMPSCARE = modelo + script (asset FNAF2.JUMP_ID) =====
            -- Lê o modelo e separa o que interessa: telas (ScreenGui), sons, modelos 3D e ids dentro dos scripts.
            -- Os SCRIPTS do modelo NÃO rodam (o original sorteia 1/50 a cada 3s); só o visual/som é usado,
            -- e ele dispara EXATAMENTE quando o Freddy te pega.
            function FNAF2.scanJump(root)
                local J = { guis = {}, sounds = {}, models = {}, imgs = {}, sndIds = {}, scripts = 0 }
                if not root then return J end
                for _, d in ipairs(root:GetDescendants()) do
                    if d:IsA("ScreenGui") then
                        table.insert(J.guis, d)
                    elseif d:IsA("Sound") then
                        table.insert(J.sounds, d)
                    elseif d:IsA("ImageLabel") and not d:FindFirstAncestorWhichIsA("ScreenGui") then
                        if d.Image ~= "" then table.insert(J.imgs, d.Image) end
                    elseif d:IsA("LuaSourceContainer") then
                        J.scripts += 1
                        -- tenta ler o código pra achar imagem/som usados no jumpscare (depende do executor)
                        local okS, src = pcall(function() return (decompile and decompile(d)) or d.Source end)
                        if okS and type(src) == "string" then
                            for line in src:gmatch("[^\r\n]+") do
                                local id = line:match("rbxassetid://(%d+)")
                                if id then
                                    local low = line:lower()
                                    if low:find("sound") then
                                        table.insert(J.sndIds, "rbxassetid://" .. id)
                                    elseif low:find("image") or low:find("texture") then
                                        table.insert(J.imgs, "rbxassetid://" .. id)
                                    end
                                end
                            end
                        end
                    end
                end
                for _, d in ipairs(root:GetDescendants()) do
                    if d:IsA("Model") and not d:FindFirstAncestorWhichIsA("ScreenGui") and d:FindFirstChildWhichIsA("BasePart", true) then
                        local nested = false
                        for _, m in ipairs(J.models) do
                            if d:IsDescendantOf(m) then nested = true break end
                        end
                        if not nested then table.insert(J.models, d) end
                    end
                end
                if #J.models == 0 and #J.guis == 0 and root:FindFirstChildWhichIsA("BasePart", true) then J.models = { root } end
                print(string.format("[FNAF2 Jumpscare] telas=%d sons=%d modelos3D=%d imagens=%d scripts=%d",
                    #J.guis, #J.sounds, #J.models, #J.imgs, J.scripts))
                for i, d in ipairs(root:GetDescendants()) do
                    if i > 60 then break end
                    print("   " .. d.ClassName .. "  " .. d.Name)
                end
                return J
            end

            -- mostra o jumpscare pra VOCÊ. Devolve um objeto com :Destroy()
            function FNAF2.showJump(S)
                local J = S.jump
                local pg = LocalPlayer:WaitForChild("PlayerGui")
                local old = pg:FindFirstChild("Screamer")
                if old then old:Destroy() end
                local cleanups = {}
                local handle = { Destroy = function() for _, f in ipairs(cleanups) do pcall(f) end end }
                local function addClean(inst) table.insert(cleanups, function() inst:Destroy() end) end
                local function stripScripts(inst)
                    for _, d in ipairs(inst:GetDescendants()) do
                        if d:IsA("LuaSourceContainer") then pcall(function() d:Destroy() end) end
                    end
                end
                local function playSoundId(id)
                    local sn = Instance.new("Sound")
                    sn.SoundId, sn.Volume = id, 10
                    sn.Parent = game:GetService("SoundService")
                    sn:Play()
                    addClean(sn)
                end
                local function playLooseSound()
                    playSoundId(FNAF2.JUMP_SOUND)   -- som novo, sempre
                end
                local function shakeGui(root)
                    task.spawn(function()
                        local items = {}
                        for _, c in ipairs(root:GetChildren()) do
                            if c:IsA("GuiObject") and c.Name ~= "F1L_Black" then table.insert(items, { c, c.Position }) end
                        end
                        local st = tick()
                        while tick() - st < 2.5 and root.Parent do
                            for _, it in ipairs(items) do
                                local p = it[2]
                                pcall(function()
                                    it[1].Position = UDim2.new(p.X.Scale, p.X.Offset + math.random(-20, 20), p.Y.Scale, p.Y.Offset + math.random(-20, 20))
                                end)
                            end
                            task.wait(0.04)
                        end
                    end)
                end

                -- A) o modelo trouxe uma TELA (ScreenGui): usa ela
                local function routeGui()
                    local g = J.guis[1]:Clone()
                    stripScripts(g)
                    g.Name, g.IgnoreGuiInset, g.ResetOnSpawn, g.DisplayOrder, g.Enabled = "Screamer", true, false, 1000, true
                    for _, d in ipairs(g:GetDescendants()) do
                        if d:IsA("GuiObject") then
                            d.Visible = true
                            if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.ImageTransparency >= 0.99 then d.ImageTransparency = 0 end
                        elseif d:IsA("Sound") then
                            d.Looped, d.Volume = false, math.max(d.Volume, 5)
                        end
                    end
                    local bgf = Instance.new("Frame")
                    bgf.Name, bgf.Size, bgf.BackgroundColor3, bgf.BorderSizePixel, bgf.ZIndex = "F1L_Black", UDim2.new(1, 0, 1, 0), Color3.new(0, 0, 0), 0, 0
                    bgf.Parent = g
                    g.Parent = pg
                    addClean(g)
                    for _, d in ipairs(g:GetDescendants()) do
                        if d:IsA("Sound") then pcall(function() d:Destroy() end) end
                    end
                    playLooseSound()
                    shakeGui(g)
                    return true
                end

                -- B) o modelo trouxe um MODELO 3D: fundo PRETO + o modelo bem de perto, pulando pra cima da tela
                local function route3D()
                    local m = J.models[1]:Clone()
                    stripScripts(m)
                    for _, d in ipairs(m:GetDescendants()) do
                        if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanTouch = true, false, false end
                    end
                    local bcf, sz = m:GetBoundingBox()
                    m.WorldPivot = bcf
                    local ng = Instance.new("ScreenGui")
                    ng.Name, ng.IgnoreGuiInset, ng.ResetOnSpawn, ng.DisplayOrder = "Screamer", true, false, 1000
                    local bg = Instance.new("Frame", ng)
                    bg.Size, bg.BackgroundColor3, bg.BorderSizePixel = UDim2.new(1, 0, 1, 0), Color3.new(0, 0, 0), 0
                    local vp = Instance.new("ViewportFrame", bg)
                    vp.Size, vp.BackgroundTransparency = UDim2.new(1, 0, 1, 0), 1
                    vp.Ambient, vp.LightColor = Color3.fromRGB(210, 210, 210), Color3.fromRGB(255, 255, 255)
                    m.Parent = vp
                    local cam = Instance.new("Camera")
                    cam.FieldOfView = 70
                    cam.Parent = vp
                    vp.CurrentCamera = cam
                    -- foco: a cabeça (se tiver), senão o modelo inteiro
                    local focus, h = bcf.Position, math.max(sz.Y, 0.5)
                    local head = m:FindFirstChild("Head", true)
                    if head and head:IsA("BasePart") then
                        focus, h = head.Position, math.max(head.Size.X, head.Size.Y) * 1.6
                    end
                    local look = bcf.LookVector * (FNAF2.JUMP_FLIP and -1 or 1)
                    local nearD = (h / 2) / math.tan(math.rad(35)) * 0.85   -- MUITO perto: enche a tela
                    ng.Parent = pg
                    addClean(ng)
                    local t0 = tick()
                    local conn = RunService.RenderStepped:Connect(function()
                        local k = math.min((tick() - t0) / 0.18, 1)         -- avanço rápido pra cima da tela
                        local dist = nearD * (2.6 - 1.6 * k)
                        local pos = focus + look * dist
                        cam.CFrame = CFrame.lookAt(pos, focus) * CFrame.new(math.random(-10, 10) / 60, math.random(-10, 10) / 60, 0)
                    end)
                    table.insert(cleanups, function() conn:Disconnect() end)
                    playLooseSound()
                    return true
                end

                -- C/D) imagem em tela cheia (achada nos scripts do modelo; senão a imagem de reserva)
                local function routeImage()
                    local img = (J and J.imgs[1]) or FNAF2.JUMP_IMG
                    local ng = Instance.new("ScreenGui", pg)
                    ng.Name, ng.IgnoreGuiInset, ng.ResetOnSpawn, ng.DisplayOrder = "Screamer", true, false, 1000
                    local bg = Instance.new("Frame", ng)
                    bg.Size, bg.BackgroundColor3, bg.BorderSizePixel = UDim2.new(1, 0, 1, 0), Color3.new(0, 0, 0), 0
                    local im = Instance.new("ImageLabel", bg)
                    im.AnchorPoint, im.Size, im.BackgroundTransparency = Vector2.new(0.5, 0.5), UDim2.new(1.12, 0, 1.12, 0), 1
                    im.Position = UDim2.new(0.5, 0, 0.5, 0)
                    im.Image, im.ScaleType = resolveImage(img), Enum.ScaleType.Crop
                    addClean(ng)
                    playLooseSound()
                    task.spawn(function()
                        local st = tick()
                        while tick() - st < 2.5 do
                            if not im.Parent then break end
                            im.Position = UDim2.new(0.5, math.random(-25, 25), 0.5, math.random(-25, 25))
                            im.Rotation = math.random(-3, 3)
                            task.wait(0.04)
                        end
                    end)
                    return true
                end

                local routes = {}
                if J and #J.guis > 0 then table.insert(routes, routeGui) end
                if J and #J.models > 0 then table.insert(routes, route3D) end
                table.insert(routes, routeImage)
                for _, r in ipairs(routes) do
                    local ok, res = pcall(r)
                    if ok and res then return handle end
                    handle:Destroy()   -- deu erro nessa opção: limpa e tenta a próxima
                    cleanups = {}
                    handle.Destroy = function() for _, f in ipairs(cleanups) do pcall(f) end end
                end
                return handle
            end

            -- Freddy pegou alguém: jumpscare (modelo + script do asset FNAF2.JUMP_ID) e, se foi VOCÊ, você morre
            function FNAF2.catch(S, a, t, myToken, spawnCF)
                if S.catching then return end
                S.catching = true
                task.spawn(function()
                    local m = a.model
                    pcall(function()
                        local pos = m:GetPivot().Position
                        local tp = t.hrp.Position
                        m:PivotTo(CFrame.lookAt(pos, Vector3.new(tp.X, pos.Y, tp.Z)))   -- Freddy vira pra quem ele pegou
                    end)

                    local ng
                    if t.me then
                        pcall(FNAF2.closeMonitor, S)                  -- fecha o monitor pra aparecer o jumpscare
                        pcall(function() t.hrp.Anchored = true end)   -- você fica parado durante o jumpscare
                        local okj, h = pcall(FNAF2.showJump, S)
                        if okj then
                            ng = h
                            S.jumpHandle = h
                        else
                            warn("[FNAF2] jumpscare: " .. tostring(h))
                        end
                    elseif S.sound then
                        pcall(function() S.sound.TimePosition = 0 S.sound:Play() end)   -- som aqui na sua tela
                        -- >>> o JUMPSCARE aparece na tela do ALVO: manda o comando pra ele pela rede
                        if IS_ADMIN and t.name then pcall(sendNetCmd, ";FNAF2_SCARE " .. string.lower(t.name)) end
                    end

                    task.wait(2.8)
                    if ng then pcall(function() ng:Destroy() end) end
                    if FNAF2.token ~= myToken then return end
                    if t.me then
                        pcall(function()
                            t.hrp.Anchored = false
                            local chr = LocalPlayer.Character
                            local hum = chr and chr:FindFirstChildOfClass("Humanoid")
                            if hum then hum.Health = 0 end
                        end)
                    end
                    pcall(function() m:PivotTo(CFrame.new(a.home)) end)
                    S.chasing = false
                    S.catching = false
                    -- (depois do ataque ele volta pro lugar dele e o "diretor" decide a próxima aparição)
                end)
            end

            -- roda na tela do ALVO quando o Freddy (do admin) pega ele: mostra o jumpscare (modelo) na tela dele
            function FNAF2.scareMe()
                local S = FNAF2.S
                if not S or S.catching then return end
                S.catching = true
                pcall(FNAF2.closeMonitor, S)
                local myToken = FNAF2.token
                task.spawn(function()
                    local chr = LocalPlayer.Character
                    local hrp = chr and chr:FindFirstChild("HumanoidRootPart")
                    if hrp then pcall(function() hrp.Anchored = true end) end
                    local okj, h = pcall(FNAF2.showJump, S)
                    if okj then S.jumpHandle = h end
                    task.wait(2.8)
                    if okj and h then pcall(function() h:Destroy() end) end
                    if hrp then pcall(function() hrp.Anchored = false end) end
                    if FNAF2.token == myToken then S.catching = false end
                end)
            end

            -- ===== animação de andar =====
            -- 1) usa a animação do asset (Animator.LoadAnimation, Looped + Priority Movement): toca ao andar, para ao parar
            -- 2) se o ID da animação não carregar (bloqueado pra sua conta), balança braços/pernas por código
            function FNAF2.limbs(a, on, now)
                if not a.limbList then
                    a.limbList = {}
                    local idx = 0
                    for _, d in ipairs(a.model:GetDescendants()) do
                        if d:IsA("Motor6D") and d.Part0 and d.Part1 then
                            local n = (d.Name .. " " .. d.Part1.Name):lower()
                            local kind
                            if n:find("leg") or n:find("thigh") or n:find("hip") then
                                kind = "leg"
                            elseif n:find("arm") or n:find("shoulder") then
                                kind = "arm"
                            end
                            if kind then
                                idx += 1
                                local side = n:find("left") and 1 or (n:find("right") and -1 or ((idx % 2 == 0) and 1 or -1))
                                table.insert(a.limbList, { m = d, kind = kind, side = side })
                            end
                        end
                    end
                end
                for _, l in ipairs(a.limbList) do
                    pcall(function()
                        if on then
                            local amp = (l.kind == "leg") and 0.7 or 0.5
                            local sgn = (l.kind == "leg") and l.side or -l.side
                            l.m.Transform = CFrame.Angles(math.sin(now * 8) * amp * sgn, 0, 0)
                        else
                            l.m.Transform = CFrame.new()
                        end
                    end)
                end
            end

            function FNAF2.setWalk(a, on, now, ratio)
                if not a then return end
                local w = a.walk
                if w and not a.walkFailed then
                    if on and not w.IsPlaying then
                        pcall(function() w:Play() end)
                    elseif not on and w.IsPlaying then
                        pcall(function() w:Stop() end)
                    end
                    if on and ratio then pcall(function() w:AdjustSpeed(math.clamp(ratio, 0.8, 1.8)) end) end   -- anda/corre mais rápido conforme a hora
                    return
                end
                FNAF2.limbs(a, on, now or tick())
            end

            -- ===== helpers de UI/som =====
            function FNAF2.mk(class, props, parent)
                local o = Instance.new(class)
                for k, v in pairs(props) do o[k] = v end
                o.Parent = parent
                return o
            end

            function FNAF2.snd(id, vol, life)
                local sn = Instance.new("Sound")
                sn.SoundId, sn.Volume = id, vol or 5
                sn.Parent = game:GetService("SoundService")
                sn:Play()
                game:GetService("Debris"):AddItem(sn, life or 6)
                return sn
            end

            -- ===== câmeras nos CANTOS do mapa (+ uma na sala onde você nasce) =====
            function FNAF2.buildCams(S, map, spawnCF)
                local bcf, bs = map:GetBoundingBox()
                local c = bcf.Position
                local floorY = spawnCF.Position.Y - 4
                local cams = {}
                for _, sg in ipairs({ Vector3.new(-1, 0, -1), Vector3.new(1, 0, -1), Vector3.new(1, 0, 1), Vector3.new(-1, 0, 1) }) do
                    local cx, cz = c.X + sg.X * bs.X / 2, c.Z + sg.Z * bs.Z / 2
                    local found
                    for f = 0.06, 0.5, 0.05 do
                        local x, z = cx + (c.X - cx) * f, cz + (c.Z - cz) * f
                        for _, fp in ipairs(FNAF2.floors(x, z, S.topY, S.rayLen, S.rp)) do
                            if math.abs(fp.Y - floorY) < 12 then
                                local h = 10
                                local hit = workspace:Raycast(fp + Vector3.new(0, 1, 0), Vector3.new(0, h, 0), S.rp)
                                if hit then h = math.max(hit.Distance - 1.5, 4) end   -- câmera de teto: nunca dentro do teto
                                found = Vector3.new(x, fp.Y + h, z)
                                break
                            end
                        end
                        if found then break end
                    end
                    if found then
                        table.insert(cams, { cf = CFrame.lookAt(found, Vector3.new(c.X, found.Y - 4, c.Z)) })
                    end
                end
                local sp = spawnCF.Position + Vector3.new(0, 6, 0)
                table.insert(cams, { cf = CFrame.lookAt(sp, sp + Vector3.new(0, -2, 30)) })
                return cams
            end

            function FNAF2.switchCam(S, i)
                if not S.cams or not S.cams[i] then return end
                S.curCam = i
                if S.camLabel then S.camLabel.Text = string.format("CAM %02d", i) end
                for k, b in pairs(S.camBtns or {}) do
                    b.BackgroundColor3 = (k == i) and Color3.fromRGB(30, 140, 50) or Color3.fromRGB(30, 30, 30)
                end
                -- estática ao trocar de câmera
                local token = (S.staticT or 0) + 1
                S.staticT = token
                FNAF2.snd(FNAF2.SND_STATIC, 4, 1.2)
                task.spawn(function()
                    local t0 = tick()
                    while tick() - t0 < 0.7 and S.staticT == token and S.static and S.static.Parent do
                        S.static.BackgroundTransparency = 0.15 + math.random() * 0.5
                        task.wait(0.05)
                    end
                    if S.static and S.static.Parent and S.staticT == token then S.static.BackgroundTransparency = 1 end
                end)
            end

            function FNAF2.openMonitor(S)
                if not S or S.monitorOpen or S.catching then return end
                if not S.cams or #S.cams == 0 then
                    notify("FNAF 2", "Esse mapa não tem câmeras.")
                    return
                end
                S.monitorOpen = true
                FNAF2.snd(FNAF2.SND_CAM_UP, 5, 4)
                local chr = LocalPlayer.Character
                local hum = chr and chr:FindFirstChildOfClass("Humanoid")
                if hum then
                    S.saveWS = hum.WalkSpeed
                    hum.WalkSpeed = 0     -- você fica parado vendo as câmeras
                end
                if S.monitorGui then S.monitorGui.Enabled = true end
                if S.camBtn then S.camBtn.Text = "FECHAR" end
                FNAF2.switchCam(S, S.curCam or 1)
                S.camConn = RunService.RenderStepped:Connect(function()
                    local c = S.cams[S.curCam or 1]
                    if not c then return end
                    local cam = workspace.CurrentCamera
                    cam.CameraType = Enum.CameraType.Scriptable
                    cam.CFrame = c.cf * CFrame.Angles(0, math.sin(tick() * 0.5) * 0.3, 0)   -- câmera varrendo devagar, igual ao FNaF
                    if S.errFrame then
                        local e = (S.errCam ~= nil and S.errCam == (S.curCam or 1))   -- a câmera que vai receber o Freddy mostra ERRO
                        S.errFrame.Visible = e
                        if e then S.errFrame.BackgroundTransparency = math.random() * 0.25 end
                    end
                end)
            end

            function FNAF2.closeMonitor(S)
                if not S or not S.monitorOpen then return end
                S.monitorOpen = false
                if S.camConn then pcall(function() S.camConn:Disconnect() end) S.camConn = nil end
                if S.monitorGui then S.monitorGui.Enabled = false end
                if S.camBtn then S.camBtn.Text = "CÂMERA" end
                local cam = workspace.CurrentCamera
                local chr = LocalPlayer.Character
                local hum = chr and chr:FindFirstChildOfClass("Humanoid")
                cam.CameraType = Enum.CameraType.Custom
                if hum then
                    cam.CameraSubject = hum
                    if S.saveWS then hum.WalkSpeed = S.saveWS end
                end
            end

            -- ===== lanterna =====
            function FNAF2.toggleFlash(S)
                S.flashOn = not S.flashOn
                if S.flashBtn then
                    S.flashBtn.Text = S.flashOn and "LANTERNA ON" or "LANTERNA"
                    S.flashBtn.BackgroundColor3 = S.flashOn and Color3.fromRGB(150, 130, 20) or Color3.fromRGB(25, 25, 25)
                end
                if S.flashOn then
                    if not S.flashLight then
                        local p = Instance.new("Part")
                        p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.Transparency = "F1LFlash", true, false, false, 1
                        p.Size = Vector3.new(0.5, 0.5, 0.5)
                        p.Parent = S.folder
                        local sl = Instance.new("SpotLight")
                        sl.Range, sl.Angle, sl.Brightness, sl.Face = 75, 70, 8, Enum.NormalId.Front
                        sl.Parent = p
                        S.flashPart, S.flashLight = p, sl
                        S.flashConn = RunService.RenderStepped:Connect(function()
                            local cam = workspace.CurrentCamera
                            if S.flashPart then S.flashPart.CFrame = cam.CFrame end
                            if S.flashLight then S.flashLight.Enabled = S.flashOn and not S.monitorOpen end
                        end)
                    end
                    -- se o asset da lanterna trouxe uma Tool, equipa também
                    if S.flashTool and not S.flashEquipped then
                        pcall(function()
                            local t = S.flashTool:Clone()
                            for _, d in ipairs(t:GetDescendants()) do
                                if d:IsA("LuaSourceContainer") then d:Destroy() elseif d:IsA("Light") then d.Enabled = true end
                            end
                            t.Parent = LocalPlayer.Backpack
                            local chr = LocalPlayer.Character
                            local hum = chr and chr:FindFirstChildOfClass("Humanoid")
                            if hum then hum:EquipTool(t) end
                            S.flashEquipped = t
                        end)
                    end
                else
                    if S.flashEquipped then
                        pcall(function() S.flashEquipped:Destroy() end)
                        S.flashEquipped = nil
                    end
                end
            end

            -- ===== HUD: relógio (canto de baixo), CÂMERA, LANTERNA e o MONITOR =====
            function FNAF2.buildHUD(S)
                local mk = FNAF2.mk
                local pg = LocalPlayer:WaitForChild("PlayerGui")
                for _, n in ipairs({ "FNAF2HUD", "FNAF2Monitor" }) do
                    local o = pg:FindFirstChild(n)
                    if o then o:Destroy() end
                end
                local WHITE = Color3.new(1, 1, 1)

                -- monitor (só aparece quando você abre a câmera)
                local mon = mk("ScreenGui", { Name = "FNAF2Monitor", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 950, Enabled = false }, pg)
                local sticker = mk("ImageLabel", { Name = "Sticker", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
                    ImageTransparency = FNAF2.MONITOR_TRANSP, ScaleType = Enum.ScaleType.Stretch, ZIndex = 1 }, mon)
                local static = mk("Frame", { Name = "Static", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(190, 190, 190),
                    BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2 }, mon)
                local errFrame = mk("Frame", { Name = "Err", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0),
                    BorderSizePixel = 0, ZIndex = 3, Visible = false }, mon)
                local errImg = mk("ImageLabel", { Size = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.42, 0), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ZIndex = 4,
                    Image = "rbxassetid://" .. FNAF2.ERR_ID }, errFrame)
                S.errFrame = errFrame
                mk("TextLabel", { Name = "ErrTxt", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.72, 0),
                    Size = UDim2.new(0.8, 0, 0, 44), BackgroundTransparency = 1, Font = Enum.Font.Arcade, TextSize = 34,
                    TextColor3 = Color3.fromRGB(255, 60, 60), Text = "ERRO DE CÂMERA", ZIndex = 5 }, errFrame)
                local camLabel = mk("TextLabel", { Name = "CamLabel", Position = UDim2.new(0, 18, 0, 14), Size = UDim2.new(0, 200, 0, 34),
                    BackgroundTransparency = 1, Font = Enum.Font.Arcade, TextSize = 28, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left,
                    TextStrokeTransparency = 0.4, Text = "CAM 01", ZIndex = 5 }, mon)
                mk("TextLabel", { Name = "Rec", Position = UDim2.new(0, 18, 0, 46), Size = UDim2.new(0, 120, 0, 24), BackgroundTransparency = 1,
                    Font = Enum.Font.Arcade, TextSize = 20, TextColor3 = Color3.fromRGB(255, 50, 50), TextXAlignment = Enum.TextXAlignment.Left,
                    Text = "● REC", ZIndex = 5 }, mon)
                local closeB = mk("TextButton", { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 14),
                    Size = UDim2.new(0, 110, 0, 40), BackgroundColor3 = Color3.fromRGB(20, 20, 20), BackgroundTransparency = 0.2,
                    Font = Enum.Font.Arcade, TextSize = 20, TextColor3 = WHITE, Text = "FECHAR", ZIndex = 8 }, mon)
                closeB.Activated:Connect(function() FNAF2.closeMonitor(S) end)

                -- mapa das câmeras: quadradinhos CAM 01, CAM 02, CAM 03... do lado do monitor
                local panel = mk("Frame", { Name = "Panel", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -78),
                    Size = UDim2.new(0, 210, 0, 190), BackgroundColor3 = Color3.fromRGB(10, 10, 10), BackgroundTransparency = 0.35,
                    BorderSizePixel = 0, ZIndex = 6 }, mon)
                local mapImg = mk("ImageLabel", { Name = "Map", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
                    ImageTransparency = 0.25, ScaleType = Enum.ScaleType.Fit, ZIndex = 6 }, panel)
                S.camBtns = {}
                for i = 1, #S.cams do
                    local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
                    local b = mk("TextButton", { Name = "Cam" .. i, Size = UDim2.new(0.44, 0, 0.27, 0),
                        Position = UDim2.new(0.04 + col * 0.5, 0, 0.05 + row * 0.31, 0), BackgroundColor3 = Color3.fromRGB(30, 30, 30),
                        BackgroundTransparency = 0.2, BorderSizePixel = 2, BorderColor3 = WHITE, Font = Enum.Font.Arcade, TextSize = 16,
                        TextColor3 = WHITE, Text = string.format("CAM %02d", i), ZIndex = 8 }, panel)
                    b.Activated:Connect(function() FNAF2.switchCam(S, i) end)
                    S.camBtns[i] = b
                end

                -- HUD fixo (fica por cima do monitor)
                local hud = mk("ScreenGui", { Name = "FNAF2HUD", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 960 }, pg)
                S.clock = mk("TextLabel", { Name = "Clock", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14),
                    Size = UDim2.new(0, 150, 0, 46), BackgroundTransparency = 1, Font = Enum.Font.Arcade, TextSize = 38, TextColor3 = WHITE,
                    TextStrokeTransparency = 0.3, TextXAlignment = Enum.TextXAlignment.Right, Text = "12 AM" }, hud)
                local bar = mk("Frame", { Name = "Bar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14),
                    Size = UDim2.new(0, 270, 0, 52), BackgroundTransparency = 1 }, hud)
                mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12),
                    HorizontalAlignment = Enum.HorizontalAlignment.Center }, bar)
                local camBtn = mk("TextButton", { Name = "CamBtn", Size = UDim2.new(0, 128, 0, 52), BackgroundColor3 = Color3.fromRGB(25, 25, 25),
                    BackgroundTransparency = 0.25, Font = Enum.Font.Arcade, TextSize = 20, TextColor3 = WHITE, Text = "CÂMERA" }, bar)
                mk("UIStroke", { Color = WHITE, Thickness = 2 }, camBtn)
                local flashBtn = mk("TextButton", { Name = "FlashBtn", Size = UDim2.new(0, 128, 0, 52), BackgroundColor3 = Color3.fromRGB(25, 25, 25),
                    BackgroundTransparency = 0.25, Font = Enum.Font.Arcade, TextSize = 18, TextColor3 = WHITE, Text = "LANTERNA" }, bar)
                mk("UIStroke", { Color = WHITE, Thickness = 2 }, flashBtn)
                camBtn.Activated:Connect(function()
                    if S.monitorOpen then FNAF2.closeMonitor(S) else FNAF2.openMonitor(S) end
                end)
                flashBtn.Activated:Connect(function() FNAF2.toggleFlash(S) end)

                S.hud, S.monitorGui, S.camBtn, S.flashBtn, S.camLabel, S.static = hud, mon, camBtn, flashBtn, camLabel, static

                -- imagens (adesivo do monitor, mapa das câmeras) e lanterna carregam em segundo plano
                task.spawn(function()
                    local ok1, img1 = pcall(resolveImage, FNAF2.MONITOR_IMG)
                    if ok1 and sticker.Parent then sticker.Image = img1 end
                    local ok2, img2 = pcall(resolveImage, FNAF2.CAM_MAP_IMG)
                    if ok2 and mapImg.Parent then mapImg.Image = img2 end
                    local ok3, img3 = pcall(resolveImage, FNAF2.ERR_ID)
                    if ok3 and errImg.Parent then errImg.Image = img3 end
                    local box = FNAF2.loadAsset(FNAF2.FLASH_ID)
                    if box and S.hud then
                        S.flashTool = box:FindFirstChildWhichIsA("Tool", true)
                    end
                end)
            end

            -- ===== relógio: 12 AM -> 6 AM. Nas primeiras horas eles ficam parados; às 6 AM ficam parados de novo =====
            function FNAF2.runClock(S, myToken)
                S.hour = 0
                task.spawn(function()
                    while FNAF2.token == myToken and FNAF2.S == S and S.hour < 6 do
                        if S.clock then S.clock.Text = (S.hour == 0 and "12" or tostring(S.hour)) .. " AM" end
                        task.wait(FNAF2.HOUR_SECONDS)
                        S.hour += 1
                    end
                    if FNAF2.token ~= myToken or FNAF2.S ~= S then return end
                    S.frozen, S.chasing = true, false   -- 6 AM: ficam PARADOS, imóveis
                    if S.clock then S.clock.Text = "6 AM" end
                    notify("FNAF 2", "6 AM! Você sobreviveu. Os animatrônicos pararam.")
                    if S.hud then
                        local big = FNAF2.mk("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.4, 0),
                            Size = UDim2.new(0, 400, 0, 90), BackgroundTransparency = 1, Font = Enum.Font.Arcade, TextSize = 64,
                            TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.2, Text = "6 AM" }, S.hud)
                        game:GetService("Debris"):AddItem(big, 5)
                    end
                end)
            end

            -- a câmera sorteada dá ERRO (imagem + som do ERR_ID) antes do Freddy aparecer nela
            function FNAF2.camError(S, ci, myToken)
                S.errCam = ci
                FNAF2.snd("rbxassetid://" .. FNAF2.ERR_ID, 4, 4)   -- se o ID for um som, toca; se for imagem, só aparece na tela
                local t0, on = tick(), false
                while tick() - t0 < FNAF2.ERR_TIME do
                    if FNAF2.token ~= myToken or FNAF2.S ~= S then return end
                    on = not on
                    local b = S.camBtns and S.camBtns[ci]
                    if b then b.BackgroundColor3 = on and Color3.fromRGB(170, 20, 20) or Color3.fromRGB(30, 30, 30) end   -- botão da CAM pisca vermelho
                    task.wait(0.3)
                end
                local b = S.camBtns and S.camBtns[ci]
                if b then b.BackgroundColor3 = (S.curCam == ci) and Color3.fromRGB(30, 140, 50) or Color3.fromRGB(30, 30, 30) end
            end

            -- teleporta o animatrônico pra frente da câmera ci (com chão e sem parede no meio), virado pra câmera
            function FNAF2.stareAt(S, a, ci)
                local c = S.cams and S.cams[ci]
                if not c or not a.model or not a.model.Parent then return false end
                local cpos = c.cf.Position
                local fwd = Vector3.new(c.cf.LookVector.X, 0, c.cf.LookVector.Z)
                if fwd.Magnitude < 0.1 then fwd = Vector3.new(0, 0, -1) end
                fwd = fwd.Unit
                local wallRp = RaycastParams.new()
                wallRp.FilterType = Enum.RaycastFilterType.Include
                wallRp.FilterDescendantsInstances = { S.map }
                wallRp.RespectCanCollide = true
                local spot
                for _, dist in ipairs({ 24, 18, 12, 8 }) do
                    local px, pz = cpos.X + fwd.X * dist, cpos.Z + fwd.Z * dist
                    local g = workspace:Raycast(Vector3.new(px, cpos.Y, pz), Vector3.new(0, -60, 0), S.rp)
                    if g and cpos.Y - g.Position.Y < 16 then
                        local eye = Vector3.new(px, g.Position.Y + 4, pz)
                        if not workspace:Raycast(cpos, eye - cpos, wallRp) then   -- sem parede entre a câmera e ele
                            spot = Vector3.new(px, g.Position.Y + a.hOff, pz)
                            break
                        end
                    end
                end
                if not spot then return false end
                a.model:PivotTo(CFrame.lookAt(spot, Vector3.new(cpos.X, spot.Y, cpos.Z)))   -- olhando pra câmera
                return true
            end

            -- teleporta o animatrônico pro corredor de ataque (FNAF2.ATTACK_POS), virado pra onde você nasce
            function FNAF2.teleportAttack(S, a, i)
                local ap = FNAF2.ATTACK_POS
                local x, z = ap.X + (i - 1) * 6, ap.Z
                local g = workspace:Raycast(Vector3.new(x, ap.Y + 8, z), Vector3.new(0, -40, 0), S.rp)
                local y = (g and g.Position.Y or (ap.Y - 3)) + a.hOff
                pcall(function()
                    a.model:PivotTo(CFrame.lookAt(Vector3.new(x, y, z), Vector3.new(S.spawnCF.X, y, S.spawnCF.Z)))
                end)
            end

            -- Freddy fica CALMO no lugar dele. De tempos em tempos: câmera aleatória dá erro -> ele aparece nela e fica olhando.
            -- Depois da câmera ele teleporta pro ATTACK_POS e persegue o alvo (a partir da hora CHASE_HOUR).
            function FNAF2.runDirector(S, myToken)
                task.spawn(function()
                    local function alive() return FNAF2.token == myToken and FNAF2.S == S and not S.frozen end
                    local function wait2(t)
                        local t0 = tick()
                        while tick() - t0 < t do
                            if not alive() then return false end
                            task.wait(0.25)
                        end
                        return alive()
                    end
                    if not wait2(FNAF2.CAM_FIRST) then return end
                    while alive() do
                        local hour = S.hour or 0
                        local n = S.cams and #S.cams or 0
                        if n > 0 and S.anims[1] and not S.catching then
                            local ci = math.random(1, n)
                            FNAF2.camError(S, ci, myToken)                  -- 1) a câmera dá ERRO
                            if not alive() then S.errCam = nil return end
                            for _, a in ipairs(S.anims) do FNAF2.stareAt(S, a, ci) end   -- 2) ele teleporta e fica olhando
                            S.errCam = nil
                            if not wait2(math.random(FNAF2.STARE_MIN, FNAF2.STARE_MAX)) then return end
                            if hour >= FNAF2.CHASE_HOUR and not S.catching then          -- 3) teleporta pro corredor e vai atrás do alvo
                                for i, a in ipairs(S.anims) do FNAF2.teleportAttack(S, a, i) end
                                S.chasing = true
                                local t0 = tick()
                                while alive() and S.chasing and tick() - t0 < FNAF2.CHASE_TIME do task.wait(0.25) end
                                S.chasing = false
                            end
                            for _, a in ipairs(S.anims) do                                 -- 4) volta calmo pro lugar dele
                                pcall(function()
                                    a.model:PivotTo(CFrame.lookAt(a.home, Vector3.new(S.spawnCF.X, a.home.Y, S.spawnCF.Z)))
                                end)
                            end
                        end
                        local gap = math.random(FNAF2.CAM_MIN, FNAF2.CAM_MAX) * math.max(0.4, 1 - 0.1 * hour)
                        if not wait2(gap) then return end
                    end
                end)
            end

            function FNAF2.cleanupHUD(S)
                pcall(FNAF2.closeMonitor, S)
                for _, k in ipairs({ "camConn", "flashConn" }) do
                    if S[k] then pcall(function() S[k]:Disconnect() end) S[k] = nil end
                end
                if S.flashEquipped then pcall(function() S.flashEquipped:Destroy() end) S.flashEquipped = nil end
                for _, k in ipairs({ "hud", "monitorGui" }) do
                    if S[k] then pcall(function() S[k]:Destroy() end) S[k] = nil end
                end
                S.flashOn = false
            end

            function FNAF2.spawn(partnerName)
                notify("FNAF 2", "Carregando o mapa do FNAF 2...")
                FNAF2.clear(true)
                local myToken = FNAF2.token
                local S = { anims = {}, chasing = false, lastCatch = 0 }
                FNAF2.S = S
                local folder = Instance.new("Folder")
                folder.Name = "FNAF2_World"
                folder.Parent = workspace
                S.folder = folder

                local jsnd = Instance.new("Sound")
                jsnd.Name, jsnd.SoundId, jsnd.Volume = "FNAF2JumpSound", FNAF2.JUMP_SOUND, 10
                jsnd.Parent = game:GetService("SoundService")
                S.sound = jsnd
                task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({ jsnd }) end) end)
                -- jumpscare (modelo + script): carrega e analisa em segundo plano
                task.spawn(function()
                    local okj, J = pcall(function() return FNAF2.scanJump(FNAF2.loadAsset(FNAF2.JUMP_ID)) end)
                    if okj and J and FNAF2.token == myToken then
                        S.jump = J
                        notify("FNAF 2", string.format("Jumpscare carregado: %d tela(s), %d som(ns), %d modelo(s) 3D.", #J.guis, #J.sounds, #J.models))
                    elseif not okj then
                        warn("[FNAF2] jumpscare: " .. tostring(J))
                    end
                end)

                -- ===== mapa =====
                local model = FNAF2.loadAsset(FNAF2.MAP_ID)
                if FNAF2.token ~= myToken then return end
                if not model then
                    notify("FNAF 2", "Não consegui carregar o mapa (ID " .. FNAF2.MAP_ID .. ").")
                    pcall(function() folder:Destroy() end)
                    FNAF2.S = nil
                    return
                end
                for _, d in ipairs(model:GetDescendants()) do
                    if d:IsA("BasePart") then
                        d.Anchored = true
                    elseif d:IsA("LuaSourceContainer") then
                        pcall(function() d:Destroy() end)
                    end
                end
                local bcf, bs = model:GetBoundingBox()
                model.WorldPivot = bcf
                model:PivotTo(CFrame.new(FNAF2.BASE.X, FNAF2.BASE.Y + bs.Y / 2, FNAF2.BASE.Z))
                model.Parent = folder
                S.map = model
                -- você nasce SEMPRE em FNAF2.SPAWN_POS (virado pro corredor); se o mapa não tiver chão ali, usa o spawn automático
                local rp0 = RaycastParams.new()
                rp0.FilterType = Enum.RaycastFilterType.Include
                rp0.FilterDescendantsInstances = { model }
                local sres = workspace:Raycast(FNAF2.SPAWN_POS + Vector3.new(0, 8, 0), Vector3.new(0, -40, 0), rp0)
                local spawnCF
                if sres then
                    local sp0 = Vector3.new(FNAF2.SPAWN_POS.X, sres.Position.Y + 4, FNAF2.SPAWN_POS.Z)
                    spawnCF = CFrame.lookAt(sp0, sp0 + Vector3.new(0, 0, 30))
                else
                    spawnCF = FNAF2.findSpawn(model)
                end
                S.spawnCF = spawnCF

                -- ===== animatrônicos =====
                local rp = RaycastParams.new()
                rp.FilterType = Enum.RaycastFilterType.Include
                rp.FilterDescendantsInstances = { model }
                S.rp = rp
                local mbcf, mbs = model:GetBoundingBox()
                S.topY = mbcf.Position.Y + mbs.Y / 2
                S.rayLen = mbs.Y + 200

                local animContainer = FNAF2.loadAsset(FNAF2.ANIM_ID)
                local list = animContainer and FNAF2.splitAnims(animContainer) or {}
                if #list == 0 then
                    notify("FNAF 2", "Não consegui carregar os animatrônicos (ID " .. FNAF2.ANIM_ID .. "). O mapa vai abrir sem eles.")
                else
                    local n = #list
                    while #list < FNAF2.MIN_ANIMS do
                        local c = list[(#list % n) + 1]:Clone()
                        table.insert(list, c)
                    end
                    for i, a in ipairs(list) do
                        -- acha a peça-raiz do rig (Motor6D): só ela fica travada, o resto solto pra animação mexer
                        local part1s, root = {}, nil
                        for _, d in ipairs(a:GetDescendants()) do
                            if d:IsA("Motor6D") and d.Part1 then part1s[d.Part1] = true end
                        end
                        for _, d in ipairs(a:GetDescendants()) do
                            if d:IsA("Motor6D") and d.Part0 and not part1s[d.Part0] then root = d.Part0 break end
                        end
                        for _, d in ipairs(a:GetDescendants()) do
                            if d:IsA("BasePart") then
                                d.Anchored = (root == nil) or (d == root)
                                d.CanCollide = false
                            elseif d:IsA("LuaSourceContainer") then
                                pcall(function() d:Destroy() end)
                            end
                        end
                        a.Parent = folder
                        -- peças fora do rig ficam travadas (senão caem no vazio e o Freddy "some")
                        if root then
                            local conn = { [root] = true }
                            for _, cp in ipairs(root:GetConnectedParts(true)) do conn[cp] = true end
                            for _, d in ipairs(a:GetDescendants()) do
                                if d:IsA("BasePart") and not conn[d] then d.Anchored = true end
                            end
                        end
                        pcall(function()
                            local hum0 = a:FindFirstChildWhichIsA("Humanoid", true)
                            if hum0 then
                                hum0.BreakJointsOnDeath = false
                                hum0.RequiresNeck = false
                                hum0.MaxHealth = 1e9
                                hum0.Health = 1e9
                                hum0.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                            end
                        end)
                        -- normaliza o tamanho (se vier minúsculo ou gigante)
                        pcall(function()
                            local _, sz0 = a:GetBoundingBox()
                            if sz0.Y < 3 or sz0.Y > 14 then a:ScaleTo(a:GetScale() * 7 / math.max(sz0.Y, 0.05)) end
                        end)
                        local animator
                        pcall(function()
                            local hum = a:FindFirstChildWhichIsA("Humanoid", true)
                            local holder = hum or a:FindFirstChildWhichIsA("AnimationController", true)
                            if not holder then
                                holder = Instance.new("AnimationController")
                                holder.Parent = a
                            end
                            animator = holder:FindFirstChildOfClass("Animator")
                            if not animator then
                                animator = Instance.new("Animator")
                                animator.Parent = holder
                            end
                        end)
                        -- animação de andar: carregada no Animator do Freddy (Looped + Priority Movement)
                        local walk
                        pcall(function()
                            local an = Instance.new("Animation")
                            an.AnimationId = FNAF2.WALK_ANIM
                            local ok1, tr = pcall(function() return animator:LoadAnimation(an) end)
                            if ok1 and tr then
                                walk = tr
                            else
                                local hum = a:FindFirstChildWhichIsA("Humanoid", true)
                                if hum then pcall(function() walk = hum:LoadAnimation(an) end) end
                            end
                            if walk then
                                walk.Looped = true
                                walk.Priority = Enum.AnimationPriority.Movement
                            end
                        end)
                        local acf, asz = a:GetBoundingBox()
                        if root then a.PrimaryPart = root end
                        if not a.PrimaryPart then a.PrimaryPart = a:FindFirstChildWhichIsA("BasePart", true) end
                        pcall(function()
                            local nParts = 0
                            for _, d in ipairs(a:GetDescendants()) do if d:IsA("BasePart") then nParts += 1 end end
                            notify("FNAF 2", string.format("Freddy carregado: %d peças, altura %.1f", nParts, asz.Y))
                            if a.PrimaryPart then
                                local pl = Instance.new("PointLight")
                                pl.Range, pl.Brightness, pl.Color = 18, 2, Color3.fromRGB(255, 230, 200)
                                pl.Parent = a.PrimaryPart
                            end
                            if FNAF2.HIGHLIGHT then
                                local hl = Instance.new("Highlight")
                                hl.FillTransparency, hl.OutlineTransparency = 1, 0.2
                                hl.OutlineColor = Color3.fromRGB(255, 60, 60)
                                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                hl.Parent = a
                            end
                        end)
                        local hOff = a:GetPivot().Position.Y - (acf.Position.Y - asz.Y / 2)   -- distância do pivô até o pé

                        -- posição FIXA e calma do Freddy (FNAF2.HOME). Mais de um animatrônico: lado a lado
                        local hx, hz = FNAF2.HOME.X + (i - 1) * 6, FNAF2.HOME.Z
                        local gres = workspace:Raycast(Vector3.new(hx, FNAF2.HOME.Y + 8, hz), Vector3.new(0, -40, 0), rp)
                        local placed = Vector3.new(hx, (gres and gres.Position.Y or (FNAF2.HOME.Y - 3)) + hOff, hz)
                        a:PivotTo(CFrame.lookAt(placed, Vector3.new(spawnCF.X, placed.Y, spawnCF.Z)))
                        a.Parent = folder
                        local entry = { model = a, hOff = hOff, home = placed, animator = animator, walk = walk, height = asz.Y,
                            radius = math.max(2.5, math.min(asz.X, asz.Z) * 0.35) }
                        table.insert(S.anims, entry)
                        task.spawn(function()
                            local t0 = tick()
                            while walk and walk.Length == 0 and tick() - t0 < 4 do task.wait(0.1) end
                            if not walk or walk.Length == 0 then
                                entry.walkFailed = true
                                if not S.walkWarned then
                                    S.walkWarned = true
                                    notify("FNAF 2", "A animação de andar não carregou (ID bloqueado?). Usando animação por código.")
                                end
                            end
                        end)
                    end
                end

                -- ===== ambiente escuro =====
                FNAF2.saved = {}
                for _, k in ipairs({ "ClockTime", "Brightness", "Ambient", "OutdoorAmbient" }) do
                    pcall(function() FNAF2.saved[k] = Lighting[k] end)
                end
                pcall(function()
                    Lighting.ClockTime = 0
                    Lighting.Brightness = 0.6
                    Lighting.Ambient = Color3.fromRGB(65, 65, 75)
                    Lighting.OutdoorAmbient = Color3.fromRGB(65, 65, 75)
                end)

                -- ===== tela preta -> teleporta (você + alvo) -> clareia =====
                pcall(WORLD.fade, true, 0.8)
                if FNAF2.token ~= myToken then pcall(WORLD.fade, false, 0.3) return end
                local chr = LocalPlayer.Character
                local hrp = chr and chr:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.Anchored = true
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.CFrame = spawnCF
                    task.wait(0.3)
                    hrp.Anchored = false
                end
                if partnerName and partnerName ~= "" then
                    local partner = Players:FindFirstChild(partnerName)
                    if partner and partner.Character and partner.Character:FindFirstChild("HumanoidRootPart") then
                        partner.Character.HumanoidRootPart.CFrame = spawnCF + Vector3.new(4, 0, 4)
                    end
                end
                task.wait(0.6)
                pcall(WORLD.fade, false, 1)

                -- ===== HUD + câmeras nos cantos + relógio =====
                S.cams = FNAF2.buildCams(S, model, spawnCF)
                FNAF2.buildHUD(S)
                FNAF2.runClock(S, myToken)
                FNAF2.runDirector(S, myToken)

                -- ===== perseguição com PATHFINDING: contorna paredes, não atravessa =====
                local PathfindingService = game:GetService("PathfindingService")
                local wallRp = RaycastParams.new()
                wallRp.FilterType = Enum.RaycastFilterType.Include
                wallRp.FilterDescendantsInstances = { model }
                wallRp.RespectCanCollide = true
                S.hbConn = RunService.Heartbeat:Connect(function(dt)
                    if FNAF2.token ~= myToken then return end
                    local now = tick()
                    if not S.chasing or S.catching then
                        for _, a in ipairs(S.anims) do FNAF2.setWalk(a, false, now) end   -- parado = animação para
                        return
                    end
                    local targets = {}
                    local myChar = LocalPlayer.Character
                    local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
                    if myHrp then table.insert(targets, { hrp = myHrp, me = true }) end
                    if partnerName and partnerName ~= "" then
                        local p = Players:FindFirstChild(partnerName)
                        local ph = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                        if ph and p ~= LocalPlayer then table.insert(targets, { hrp = ph, me = false, name = partnerName }) end
                    end
                    if #targets == 0 then return end
                    local spd = FNAF2.SPEED * (1 + 0.12 * math.max(0, (S.hour or 0) - FNAF2.CHASE_HOUR))   -- fica mais rápido a cada hora

                    for _, a in ipairs(S.anims) do
                        local m = a.model
                        if m and m.Parent then
                            local pos = m:GetPivot().Position
                            local best, bestD
                            for _, t in ipairs(targets) do
                                local d = (Vector3.new(t.hrp.Position.X, 0, t.hrp.Position.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
                                if not bestD or d < bestD then best, bestD = t, d end
                            end
                            if best then
                                if bestD <= FNAF2.CATCH then
                                    -- pegou VOCÊ ou o ALVO -> jumpscare (se foi você, você morre)
                                    FNAF2.setWalk(a, false, now)
                                    FNAF2.catch(S, a, best, myToken, spawnCF)
                                    break
                                else
                                    -- caminho até o alvo (recalcula a cada ~1s)
                                    local tpos = best.hrp.Position
                                    if not a.busy and now >= (a.nextPath or 0) then
                                        a.busy = true
                                        local foot = pos - Vector3.new(0, a.hOff, 0)
                                        local goal = tpos - Vector3.new(0, 3, 0)
                                        task.spawn(function()
                                            pcall(function()
                                                local path = PathfindingService:CreatePath({
                                                    AgentRadius = a.radius, AgentHeight = math.max(a.height, 5), AgentCanJump = false,
                                                })
                                                path:ComputeAsync(foot, goal)
                                                if path.Status == Enum.PathStatus.Success then
                                                    a.wps, a.wi = path:GetWaypoints(), 2
                                                else
                                                    a.wps = nil
                                                end
                                            end)
                                            a.busy = false
                                            a.nextPath = tick() + 1
                                        end)
                                    end
                                    local goalPos, hasPath = tpos, false
                                    if a.wps and a.wps[a.wi] then
                                        goalPos, hasPath = a.wps[a.wi].Position, true
                                        if (Vector3.new(goalPos.X, 0, goalPos.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude < 3 then a.wi += 1 end
                                    end
                                    local dvec = Vector3.new(goalPos.X - pos.X, 0, goalPos.Z - pos.Z)
                                    local moved = false
                                    if dvec.Magnitude > 0.1 then
                                        local dir = dvec.Unit
                                        -- sem caminho: só anda reto se NÃO houver parede na frente
                                        local blocked = false
                                        if not hasPath then
                                            local chest = pos + Vector3.new(0, math.max(a.height * 0.4, 2), 0)
                                            blocked = workspace:Raycast(chest, dir * (a.radius + 3), wallRp) ~= nil
                                        end
                                        if not blocked then
                                            local np = pos + dir * math.min(spd * dt, dvec.Magnitude)
                                            -- acompanha o chão (escadas/rampas)
                                            local res = workspace:Raycast(Vector3.new(np.X, np.Y + 2, np.Z), Vector3.new(0, -40, 0), S.rp)
                                            local y = res and (res.Position.Y + a.hOff) or np.Y
                                            local newPos = Vector3.new(np.X, y, np.Z)
                                            m:PivotTo(CFrame.lookAt(newPos, Vector3.new(goalPos.X, y, goalPos.Z)))
                                            moved = true
                                        else
                                            a.nextPath = 0   -- bateu na parede: pede caminho novo já
                                        end
                                    end
                                    FNAF2.setWalk(a, moved, now, spd / FNAF2.SPEED)
                                end
                            end
                        end
                    end
                end)

                -- se morrer e renascer, volta pro mapa
                S.charConn = LocalPlayer.CharacterAdded:Connect(function(c)
                    local h = c:WaitForChild("HumanoidRootPart", 10)
                    if h and FNAF2.token == myToken then
                        task.wait(0.5)
                        h.AssemblyLinearVelocity = Vector3.zero
                        h.CFrame = spawnCF
                    end
                end)
                notify("FNAF 2", "Pronto! Você está no FNAF 2. O Freddy está calmo no lugar dele; olhe as câmeras.")
                return true
            end

        end)

        runBlock("Noli", function()
            -- ================== MONSTRO: NOLI (modelo 140625681515398) ==================
            -- Poderes: Stab (ataque básico), Nova (projétil Void Star), Void Rush (investida),
            -- Observant (aviso antes de chegar) e Alucinações (efeito só na tela de quem é perseguido).
            NOLI = { busy = false, cancelFlag = false, cdEnd = 0, token = 0, S = nil,
                MODEL_ID  = "140625681515398",                              -- modelo do Noli
                JUMP_IDS  = { "110927500079647", "85842282862173" },        -- jumpscares (aparecem com glitch na tela do alvo)
                LOAD_BG   = "117917201966243",                              -- fundo da tela de carregamento
                -- Temas de perseguição (tocam em sequência pra quem está sendo perseguido e pra quem invocou)
                CHASE_THEMES = {
                    "109558868684723",   -- Dignity (Noli Skin Chase Theme)
                    "127672367782566",   -- This Thing of Darkness (Noli)
                    "113714328522660",   -- New Noli Chase Theme
                    "86791661269539",    -- Noli Song (Forsaken)
                },
                -- Hitsound (toca quando ele acerta o Stab / a Nova explode)
                HIT_SOUND = "136359184618580",   -- What the Boom
                -- Falas do Noli (saem dele, de vez em quando)
                VOICES = {
                    "93497904418284",    -- "OH, MY STOMACH HURTS!"
                    "86771275626153",    -- "ARE YOU KIDDING?"
                    "76010660262817",    -- Noli Voiceline (Geral)
                } }

            do
                local TweenService = game:GetService("TweenService")
                local Debris       = game:GetService("Debris")

                local COOLDOWN    = 15     -- recarga (s) depois que o Noli vai embora
                local DURATION    = 40     -- tempo que ele persegue (s)
                local SPEED       = 15     -- velocidade normal de aproximação
                local MELEE_RANGE = 9      -- distância do Stab
                local NOVA_RANGE  = 70     -- distância máxima da Nova (Void Star)
                local RUSH_DIST   = 45     -- distância a partir da qual ele faz o Void Rush (corrida, NÃO é teleporte)
                local RUSH_SPEED  = 55     -- studs/s durante o Void Rush (corrida rápida no chão, não um "pulo" instantâneo)
                local STAB_CD, NOVA_CD, RUSH_CD = 1.4, 6, 7
                -- Observant = o ÚNICO teleporte real do Noli, e tem recarga de verdade (como no Forsaken):
                local OBSERVANT_INITIAL_CD = 25   -- recarga logo no início (a entrada já conta como o 1º uso)
                local OBSERVANT_CD         = 30   -- recarga normal depois de cada teleporte real
                local OBSERVANT_FEINT_CD   = 15   -- recarga reduzida se ele fingiu antes (finta)
                local OBSERVANT_DIST       = 90   -- só teleporta de verdade se o alvo estiver bem longe (tipo "sumiu")
                local TELEGRAPH_TIME       = 1.1  -- aviso no chão antes do teleporte

                local PURPLE = Color3.fromRGB(168, 85, 247)
                local DARK   = Color3.fromRGB(18, 8, 28)
                local VOIDW  = Color3.new(1, 1, 1)

                local function fetchObjects(id)
                    for _, url in ipairs({ "rbxassetid://" .. id, "http://www.roblox.com/asset/?id=" .. id }) do
                        local ok, objs = pcall(function() return game:GetObjects(url) end)
                        if ok and objs and #objs > 0 then return objs end
                    end
                    local ok2, mdl = pcall(function() return game:GetService("InsertService"):LoadAsset(tonumber(id)) end)
                    if ok2 and mdl then
                        local kids = mdl:GetChildren()
                        if #kids > 0 then return kids end
                    end
                    return nil
                end

                local cache
                local function loadNoliTemplate()
                    if cache ~= nil then return cache or nil end
                    local objs = fetchObjects(NOLI.MODEL_ID)
                    local tpl
                    if objs then
                        local m = Instance.new("Model")
                        for _, o in ipairs(objs) do o.Parent = m end
                        for _, d in ipairs(m:GetDescendants()) do
                            if d:IsA("LuaSourceContainer") or d:IsA("ProximityPrompt") then pcall(function() d:Destroy() end) end
                        end
                        for _, d in ipairs(m:GetDescendants()) do
                            if d:IsA("BasePart") then tpl = m break end
                        end
                    end
                    cache = tpl or false
                    if not tpl then notify("Noli", "Não consegui carregar o modelo (ID " .. NOLI.MODEL_ID .. ").") end
                    return tpl
                end

                -- acha o chão abaixo de um ponto (pra ele andar/teleportar grudado no chão, não flutuando)
                local groundRP = RaycastParams.new()   -- reaproveitado (criar um novo por frame pesa no GC e trava o jogo)
                groundRP.FilterType = Enum.RaycastFilterType.Exclude
                local function groundY(pos, ignoreFolder, fallbackY)
                    groundRP.FilterDescendantsInstances = { ignoreFolder }
                    local res = workspace:Raycast(pos + Vector3.new(0, 6, 0), Vector3.new(0, -60, 0), groundRP)
                    if res then return res.Position.Y end
                    return fallbackY
                end

                -- aviso roxo/branco no chão antes dele chegar (Observant)
                local function warningMark(pos, parent)
                    local p = Instance.new("Part")
                    p.Shape, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = Enum.PartType.Cylinder, true, false, false, false
                    p.Material, p.Color, p.Transparency = Enum.Material.Neon, PURPLE, 0.25
                    p.Size = Vector3.new(0.2, 1, 1)
                    p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
                    p.Parent = parent
                    local l = Instance.new("PointLight", p)
                    l.Color, l.Range, l.Brightness = PURPLE, 14, 3
                    TweenService:Create(p, TweenInfo.new(1.1, Enum.EasingStyle.Quad), { Size = Vector3.new(0.2, 22, 22), Transparency = 1 }):Play()
                    Debris:AddItem(p, 1.3)
                end

                -- rastro roxo/preto do Void Rush
                local function rushTrail(model)
                    local root = model.PrimaryPart
                    if not root then return end
                    local a0 = Instance.new("Attachment", root)
                    local tr = Instance.new("Trail")
                    tr.Attachment0, tr.Attachment1 = a0, a0
                    tr.Lifetime, tr.MinLength = 0.35, 0
                    tr.Color = ColorSequence.new(PURPLE, DARK)
                    tr.Transparency = NumberSequence.new(0.2, 1)
                    tr.WidthScale = NumberSequence.new(1, 0)
                    tr.Parent = root
                end

                -- tentáculo de sombra (Stab)
                local function stabFX(origin, target)
                    local dist = (target - origin).Magnitude
                    if dist < 0.3 then return end
                    local p = Instance.new("Part")
                    p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
                    p.Material, p.Color, p.Transparency = Enum.Material.Neon, Color3.fromRGB(60, 10, 90), 0.1
                    p.Size = Vector3.new(0.6, 0.6, 0.2)
                    p.CFrame = CFrame.lookAt(origin, target)
                    p.Parent = workspace
                    local goal = p.CFrame * CFrame.new(0, 0, -dist)
                    TweenService:Create(p, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Size = Vector3.new(0.6, 0.6, dist), CFrame = goal }):Play()
                    task.delay(0.16, function()
                        local okt, t = pcall(function() return TweenService:Create(p, TweenInfo.new(0.15), { Transparency = 1 }) end)
                        if okt then t:Play() end
                    end)
                    Debris:AddItem(p, 0.4)
                end

                -- Void Star arremessada + onda de choque (Nova)
                local function novaFX(origin, dest)
                    local star = Instance.new("Part")
                    star.Shape, star.Anchored, star.CanCollide, star.CanQuery, star.CanTouch = Enum.PartType.Ball, true, false, false, false
                    star.Material, star.Color, star.Size = Enum.Material.Neon, VOIDW, Vector3.new(1.4, 1.4, 1.4)
                    star.CFrame = CFrame.new(origin)
                    star.Parent = workspace
                    local l = Instance.new("PointLight", star)
                    l.Color, l.Range, l.Brightness = PURPLE, 18, 4
                    local trw = TweenService:Create(star, TweenInfo.new(0.55, Enum.EasingStyle.Linear), { CFrame = CFrame.new(dest) })
                    trw:Play()
                    trw.Completed:Connect(function()
                        pcall(function() star:Destroy() end)
                        for _, cfg in ipairs({
                            { VOIDW, 0.1, 10 },
                            { PURPLE, 0.3, 16 },
                        }) do
                            local ball = Instance.new("Part")
                            ball.Shape, ball.Anchored, ball.CanCollide, ball.CanQuery, ball.CanTouch = Enum.PartType.Ball, true, false, false, false
                            ball.Material, ball.Color, ball.Transparency = Enum.Material.Neon, cfg[1], cfg[2]
                            ball.Size, ball.CFrame = Vector3.new(1, 1, 1), CFrame.new(dest)
                            ball.Parent = workspace
                            TweenService:Create(ball, TweenInfo.new(0.4, Enum.EasingStyle.Quad), { Size = Vector3.new(1, 1, 1) * cfg[3], Transparency = 1 }):Play()
                            Debris:AddItem(ball, 0.5)
                        end
                    end)
                end

                -- Alucinações: só na tela de quem está sendo perseguido
                local function startHallucinations(S)
                    local pg = LocalPlayer:WaitForChild("PlayerGui")
                    local old = pg:FindFirstChild("NoliHallucination")
                    if old then old:Destroy() end
                    local gui = Instance.new("ScreenGui")
                    gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "NoliHallucination", true, false, 500
                    local tint = Instance.new("Frame", gui)
                    tint.Size, tint.BackgroundColor3, tint.BorderSizePixel = UDim2.new(1, 0, 1, 0), Color3.fromRGB(40, 0, 60), 0
                    tint.BackgroundTransparency = 0.9
                    local clockLbl = Instance.new("TextLabel", gui)
                    clockLbl.AnchorPoint, clockLbl.Position = Vector2.new(1, 0), UDim2.new(1, -16, 0, 12)
                    clockLbl.Size, clockLbl.BackgroundTransparency = UDim2.new(0, 140, 0, 32), 1
                    clockLbl.Font, clockLbl.TextSize, clockLbl.TextColor3 = Enum.Font.Code, 22, PURPLE
                    clockLbl.TextXAlignment, clockLbl.Text = Enum.TextXAlignment.Right, "00:00"
                    local clones = {}
                    for i = 1, 3 do
                        local c = Instance.new("Frame", gui)
                        c.Size = UDim2.new(0, 46, 0, 120)
                        c.BackgroundColor3, c.BackgroundTransparency = DARK, 1
                        local strk = Instance.new("UIStroke", c)
                        strk.Color, strk.Thickness, strk.Transparency = PURPLE, 2, 0.3
                        clones[i] = c
                    end
                    gui.Parent = pg
                    S.hallucGui = gui
                    local hallucAcc = 0
                    S.hallucConn = RunService.Heartbeat:Connect(function(dt)
                        hallucAcc = hallucAcc + dt
                        if hallucAcc < 0.05 then return end   -- ~20x/s: suave o bastante e bem mais leve que todo frame
                        hallucAcc = 0
                        tint.BackgroundTransparency = (math.random() < 0.06) and (0.75 + math.random() * 0.2) or 0.94
                        if math.random() < 0.03 then
                            clockLbl.Text = string.format("%02d:%02d", math.random(0, 99), math.random(0, 99))
                            clockLbl.TextColor3 = (math.random() < 0.5) and PURPLE or Color3.new(1, 1, 1)
                        end
                        for _, c in ipairs(clones) do
                            if math.random() < 0.015 then
                                c.Position = UDim2.new(math.random(), math.random(-40, 40), math.random(), math.random(-40, 40))
                                c.BackgroundTransparency = 0
                                task.delay(0.12 + math.random() * 0.2, function() if c.Parent then c.BackgroundTransparency = 1 end end)
                            end
                        end
                    end)
                end

                local function stopHallucinations(S)
                    if S.hallucConn then pcall(function() S.hallucConn:Disconnect() end) S.hallucConn = nil end
                    if S.hallucGui then pcall(function() S.hallucGui:Destroy() end) S.hallucGui = nil end
                end


                local LOADING_TIME = 4.5   -- tempo mínimo da tela de carregamento (s)
                local JUMP_MIN, JUMP_MAX = 8, 16   -- intervalo (s) entre jumpscares aleatórios na tela do alvo
                local JUMP_STAB_CHANCE = 0.2       -- chance de dar jumpscare junto com um Stab

                local SoundService    = game:GetService("SoundService")
                local ContentProvider = game:GetService("ContentProvider")

                -- som 3D que sai de uma peça (o Noli, ou o alvo) e se apaga sozinho
                local function playAt(parent, id, vol, maxDist)
                    if not parent or not parent.Parent then return end
                    local sd = Instance.new("Sound")
                    sd.SoundId, sd.Volume, sd.RollOffMaxDistance = "rbxassetid://" .. id, vol or 1, maxDist or 90
                    sd.Parent = parent
                    sd.Ended:Connect(function() pcall(function() sd:Destroy() end) end)
                    sd:Play()
                    Debris:AddItem(sd, 15)
                end

                -- imagem (resolve Decal -> textura quando precisa)
                local function imgOf(id)
                    local ok, r = pcall(resolveImage, id)
                    if ok and r and r ~= "" then return r end
                    return "rbxassetid://" .. tostring(id)
                end

                -- TELA DE CARREGAMENTO: fundo com imagem + barra bonita embaixo. Mostra o progresso real (pré-carga) e um tempo mínimo.
                local function loadingScreen(S, myToken, steps, minTime)
                    local pg = LocalPlayer:WaitForChild("PlayerGui")
                    local old = pg:FindFirstChild("NoliLoading")
                    if old then old:Destroy() end
                    local gui = Instance.new("ScreenGui")
                    gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "NoliLoading", true, false, 2000
                    local root = Instance.new("CanvasGroup", gui)
                    root.Size, root.BackgroundColor3, root.BorderSizePixel, root.GroupTransparency = UDim2.new(1, 0, 1, 0), Color3.new(0, 0, 0), 0, 1
                    local bg = Instance.new("ImageLabel", root)
                    bg.Size, bg.BackgroundTransparency, bg.ScaleType = UDim2.new(1, 0, 1, 0), 1, Enum.ScaleType.Crop
                    local dim = Instance.new("Frame", root)
                    dim.Size, dim.BackgroundColor3, dim.BackgroundTransparency, dim.BorderSizePixel = UDim2.new(1, 0, 1, 0), Color3.new(0, 0, 0), 0.5, 0
                    local shade = Instance.new("Frame", root)
                    shade.AnchorPoint, shade.Position, shade.Size = Vector2.new(0, 1), UDim2.new(0, 0, 1, 0), UDim2.new(1, 0, 0.38, 0)
                    shade.BackgroundColor3, shade.BorderSizePixel = Color3.new(0, 0, 0), 0
                    local sg = Instance.new("UIGradient", shade)
                    sg.Rotation = 90
                    sg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.1) })

                    local title = Instance.new("TextLabel", root)
                    title.AnchorPoint, title.Position, title.Size = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.4, 0), UDim2.new(0.9, 0, 0, 90)
                    title.BackgroundTransparency, title.Font, title.TextSize = 1, Enum.Font.GothamBlack, 78
                    title.TextColor3, title.Text = Color3.new(1, 1, 1), "NOLI"
                    local ts = Instance.new("UIStroke", title)
                    ts.Color, ts.Thickness = PURPLE, 3
                    local sub = Instance.new("TextLabel", root)
                    sub.AnchorPoint, sub.Position, sub.Size = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0), UDim2.new(0.9, 0, 0, 30)
                    sub.BackgroundTransparency, sub.Font, sub.TextSize = 1, Enum.Font.GothamMedium, 20
                    sub.TextColor3, sub.Text = Color3.fromRGB(210, 180, 255), "Algo está se aproximando..."

                    local label = Instance.new("TextLabel", root)
                    label.AnchorPoint, label.Position, label.Size = Vector2.new(0, 1), UDim2.new(0.2, 0, 0.915, 0), UDim2.new(0.4, 0, 0, 24)
                    label.BackgroundTransparency, label.Font, label.TextSize = 1, Enum.Font.GothamBold, 16
                    label.TextColor3, label.TextXAlignment, label.Text = Color3.new(1, 1, 1), Enum.TextXAlignment.Left, "Carregando..."
                    local pct = Instance.new("TextLabel", root)
                    pct.AnchorPoint, pct.Position, pct.Size = Vector2.new(1, 1), UDim2.new(0.8, 0, 0.915, 0), UDim2.new(0.2, 0, 0, 24)
                    pct.BackgroundTransparency, pct.Font, pct.TextSize = 1, Enum.Font.GothamBold, 16
                    pct.TextColor3, pct.TextXAlignment, pct.Text = PURPLE, Enum.TextXAlignment.Right, "0%"

                    local barBg = Instance.new("Frame", root)
                    barBg.AnchorPoint, barBg.Position, barBg.Size = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0.95, 0), UDim2.new(0.6, 0, 0, 20)
                    barBg.BackgroundColor3, barBg.BorderSizePixel = Color3.fromRGB(16, 6, 28), 0
                    Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)
                    local bs = Instance.new("UIStroke", barBg)
                    bs.Color, bs.Thickness = PURPLE, 2
                    local fill = Instance.new("Frame", barBg)
                    fill.Size, fill.BorderSizePixel = UDim2.new(0, 0, 1, 0), 0
                    fill.BackgroundColor3 = Color3.new(1, 1, 1)
                    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
                    local fg = Instance.new("UIGradient", fill)
                    fg.Color = ColorSequence.new(Color3.fromRGB(110, 40, 200), Color3.fromRGB(235, 210, 255))

                    gui.Parent = pg
                    S.loadGui = gui
                    TweenService:Create(root, TweenInfo.new(0.35), { GroupTransparency = 0 }):Play()
                    task.spawn(function()
                        local im = imgOf(NOLI.LOAD_BG)
                        if bg.Parent then bg.Image = im end
                    end)

                    local done, total = 0, #steps
                    for _, fn in ipairs(steps) do
                        task.spawn(function() pcall(fn) done = done + 1 end)
                    end
                    local t0, shown = os.clock(), 0
                    while NOLI.token == myToken do
                        local el = os.clock() - t0
                        local real = (total > 0) and (done / total) or 1
                        local goal = math.min(real, math.clamp(el / minTime, 0, 1))
                        if el > minTime + 10 then goal = 1 end   -- trava de segurança: nunca prende pra sempre
                        local dt = RunService.Heartbeat:Wait()
                        shown = shown + (goal - shown) * math.min(1, dt * 6)
                        fill.Size = UDim2.new(shown, 0, 1, 0)
                        pct.Text = string.format("%d%%", math.floor(shown * 100 + 0.5))
                        if goal >= 1 and shown > 0.995 then break end
                    end
                    if NOLI.token == myToken then
                        fill.Size, pct.Text, label.Text = UDim2.new(1, 0, 1, 0), "100%", "Pronto!"
                        task.wait(0.3)
                        TweenService:Create(root, TweenInfo.new(0.45), { GroupTransparency = 1 }):Play()
                        task.wait(0.5)
                    end
                    pcall(function() gui:Destroy() end)
                    S.loadGui = nil
                end

                -- JUMPSCARE com GLITCH na tela do alvo: a imagem some e volta várias vezes e não fica parada
                local function jumpscareGlitch(S)
                    if not S.jumpImgs or #S.jumpImgs == 0 then return end
                    if os.clock() - (S.lastJump or 0) < 2.5 then return end
                    S.lastJump = os.clock()
                    local pg = LocalPlayer:WaitForChild("PlayerGui")
                    local old = pg:FindFirstChild("NoliJumpscare")
                    if old then old:Destroy() end
                    local gui = Instance.new("ScreenGui")
                    gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "NoliJumpscare", true, false, 1500
                    local bgf = Instance.new("Frame", gui)
                    bgf.Size, bgf.BackgroundColor3, bgf.BorderSizePixel, bgf.BackgroundTransparency = UDim2.new(1, 0, 1, 0), Color3.new(0, 0, 0), 0, 0.2
                    local im = Instance.new("ImageLabel", gui)
                    im.AnchorPoint, im.Position, im.Size = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0), UDim2.new(1.1, 0, 1.1, 0)
                    im.BackgroundTransparency, im.ScaleType = 1, Enum.ScaleType.Crop
                    im.Image = S.jumpImgs[math.random(1, #S.jumpImgs)]
                    gui.Parent = pg
                    S.jumpGui = gui
                    task.spawn(function()
                        local tints = { Color3.new(1, 1, 1), Color3.fromRGB(255, 130, 255), Color3.fromRGB(255, 70, 70), Color3.fromRGB(140, 255, 255) }
                        for _ = 1, math.random(12, 18) do
                            if not gui.Parent then return end
                            local on = math.random() < 0.6
                            gui.Enabled = on
                            if on then
                                local sc = 1.05 + math.random() * 0.25
                                im.Size = UDim2.new(sc, 0, sc, 0)
                                im.Position = UDim2.new(0.5, math.random(-35, 35), 0.5, math.random(-35, 35))
                                im.Rotation = math.random(-4, 4)
                                im.ImageColor3 = tints[math.random(1, #tints)]
                                if #S.jumpImgs > 1 and math.random() < 0.3 then im.Image = S.jumpImgs[math.random(1, #S.jumpImgs)] end
                            end
                            task.wait(0.03 + math.random() * 0.09)
                        end
                        pcall(function() gui:Destroy() end)
                        if S.jumpGui == gui then S.jumpGui = nil end
                    end)
                end

                function NOLI.cooldownLeft()
                    return math.max(NOLI.cdEnd - os.clock(), 0)
                end

                -- limpa o Noli no cliente atual (roda em todo mundo com o script)
                function NOLI.clearLocal(silent)
                    NOLI.token = NOLI.token + 1
                    local S = NOLI.S
                    NOLI.S, NOLI.busy = nil, false
                    if S then
                        if S.conn then pcall(function() S.conn:Disconnect() end) end
                        stopHallucinations(S)
                        for _, k in ipairs({ "loadGui", "jumpGui", "theme" }) do
                            if S[k] then pcall(function() S[k]:Destroy() end) S[k] = nil end
                        end
                        if S.folder then pcall(function() S.folder:Destroy() end) end
                    end
                    if S and not silent then notify("Noli", "O Noli foi embora.") end
                end

                function NOLI.cancelAll()
                    NOLI.clearLocal(true)
                    sendNetCmd(";NOLI_CLEAR ALL")
                end

                -- ADMIN: manda o Noli perseguir `target`
                function NOLI.cast(target)
                    if not target or target == "" then return false end
                    if NOLI.busy then notify("Noli", "O Noli já está ativo.") return false end
                    local left = NOLI.cooldownLeft()
                    if left > 0 then notify("Noli", "Em recarga: " .. math.ceil(left) .. "s") return false end
                    task.spawn(function() pcall(NOLI.run, LocalPlayer.Name, target) end)
                    sendNetCmd(";NOLI_SPAWN " .. target)
                    return true
                end

                -- roda em TODO cliente com o hub (admin direto + os outros via rede)
                function NOLI.run(senderName, targetName)
                    -- trava ANTES de qualquer espera (evita 2 Nolis quando duas chamadas chegam quase juntas)
                    if NOLI.busy then return end
                    NOLI.busy = true
                    NOLI.cancelFlag, NOLI.token = false, NOLI.token + 1
                    local myToken = NOLI.token
                    local targetPlr = Players:FindFirstChild(targetName)
                    if not targetPlr then NOLI.clearLocal(true) return end
                    local tChar = targetPlr.Character or targetPlr.CharacterAdded:Wait()
                    local tHrp = tChar:WaitForChild("HumanoidRootPart", 5)
                    local tHum = tChar:FindFirstChildOfClass("Humanoid")
                    if not tHrp or not tHum then NOLI.clearLocal(true) return end
                    if NOLI.token ~= myToken then return end

                    -- limpa qualquer Noli esquecido de uma corrida antiga, se sobrou algum
                    for _, f in ipairs(workspace:GetChildren()) do
                        if f.Name:sub(1, 5) == "NOLI_" then pcall(function() f:Destroy() end) end
                    end

                    local iAmTarget = (LocalPlayer.Name == targetName)
                    local hearing = iAmTarget or senderName == LocalPlayer.Name   -- quem vê a tela de carregamento / ouve o som

                    local folder = Instance.new("Folder")
                    folder.Name = "NOLI_" .. myToken
                    folder.Parent = workspace
                    local S = { folder = folder, tHrp = tHrp, feinted = false, jumpImgs = {} }
                    NOLI.S = S

                    -- ===== CARREGAMENTO (barra) + pré-carga do modelo, jumpscares e som/animação extra =====
                    local tpl
                    local steps = {
                        function() tpl = loadNoliTemplate() end,
                        function() for _, id in ipairs(NOLI.JUMP_IDS) do table.insert(S.jumpImgs, imgOf(id)) end end,
                        function()
                            local objs = {}
                            local function add(id)
                                local sd = Instance.new("Sound")
                                sd.SoundId = "rbxassetid://" .. id
                                table.insert(objs, sd)
                            end
                            for _, id in ipairs(NOLI.CHASE_THEMES) do add(id) end
                            add(NOLI.HIT_SOUND)
                            for _, id in ipairs(NOLI.VOICES) do add(id) end
                            local fin = false
                            task.spawn(function() pcall(function() ContentProvider:PreloadAsync(objs) end) fin = true end)
                            local t0 = os.clock()
                            while not fin and os.clock() - t0 < 6 do task.wait(0.1) end   -- no máximo 6s, nunca prende
                            for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
                        end,
                    }
                    if hearing then
                        loadingScreen(S, myToken, steps, LOADING_TIME)
                    else
                        local done = 0
                        for _, fn in ipairs(steps) do task.spawn(function() pcall(fn) done = done + 1 end) end
                        local t0 = os.clock()
                        while (done < #steps or os.clock() - t0 < LOADING_TIME) and os.clock() - t0 < LOADING_TIME + 10 do
                            task.wait(0.1)
                            if NOLI.token ~= myToken then return end
                        end
                    end
                    if NOLI.token ~= myToken then return end
                    if iAmTarget then startHallucinations(S) end

                    -- ===== ENTRADA = o 1º uso do Observant (teleporte real): aviso no chão, depois ele aparece =====
                    local behind = -tHrp.CFrame.LookVector
                    local groundNear = groundY(tHrp.Position + behind * 28, folder, tHrp.Position.Y - 3)
                    local curPos = Vector3.new(tHrp.Position.X + behind.X * 28, groundNear, tHrp.Position.Z + behind.Z * 28)
                    warningMark(tHrp.Position, folder)
                    task.wait(TELEGRAPH_TIME)
                    if NOLI.token ~= myToken then return end
                    S.nextObservant = os.clock() + OBSERVANT_INITIAL_CD

                    local model = Instance.new("Model")
                    model.Name = "Noli"
                    local root = Instance.new("Part")
                    root.Name, root.Size, root.Transparency = "Root", Vector3.new(2, 2, 2), 1
                    root.Anchored, root.CanCollide, root.CanTouch = true, false, false
                    root.Parent = model
                    model.PrimaryPart = root
                    local hOff, cloneRef = 0, nil
                    if tpl then
                        local clone = tpl:Clone()
                        for _, d in ipairs(clone:GetDescendants()) do
                            if d:IsA("BasePart") then d.Anchored, d.CanCollide = true, false end
                        end
                        clone.Parent = model
                        local cf, size = clone:GetBoundingBox()
                        root.CFrame = CFrame.new(cf.Position.X, cf.Position.Y - size.Y / 2, cf.Position.Z)
                        hOff = size.Y / 2
                        cloneRef = clone
                    else
                        root.Transparency, root.Size, root.Color, root.Material = 0.2, Vector3.new(3, 7, 3), Color3.fromRGB(20, 5, 35), Enum.Material.Neon
                        hOff = 3.5
                    end
                    local function draw(lookTarget)
                        model:PivotTo(CFrame.lookAt(curPos + Vector3.new(0, hOff, 0), lookTarget + Vector3.new(0, hOff, 0)))
                    end
                    draw(tHrp.Position)
                    model.Parent = folder
                    rushTrail(model)

                    -- TEMAS DE PERSEGUIÇÃO: tocam em sequência (só pra quem foi atacado e pra quem invocou)
                    if hearing and #NOLI.CHASE_THEMES > 0 then
                        local order = {}
                        for _, id in ipairs(NOLI.CHASE_THEMES) do table.insert(order, id) end
                        for i = #order, 2, -1 do local j = math.random(1, i) order[i], order[j] = order[j], order[i] end
                        local idx, fails = 0, 0
                        local function nextTheme()
                            if NOLI.token ~= myToken or fails >= #order then return end
                            idx = idx % #order + 1
                            local th = Instance.new("Sound")
                            th.SoundId, th.Volume = "rbxassetid://" .. order[idx], 0.7
                            th.Parent = SoundService
                            S.theme = th
                            local started = os.clock()
                            th.Ended:Connect(function()
                                pcall(function() th:Destroy() end)
                                if os.clock() - started < 1 then fails = fails + 1 end   -- terminou na hora = som que não carregou
                                task.delay(0.5, nextTheme)
                            end)
                            th:Play()
                        end
                        nextTheme()
                    end
                    -- FALAS do Noli: uma ao chegar e outras de vez em quando
                    task.spawn(function()
                        task.wait(2)
                        while NOLI.token == myToken and #NOLI.VOICES > 0 do
                            playAt(root, NOLI.VOICES[math.random(1, #NOLI.VOICES)], 1.4, 120)
                            task.wait(10 + math.random() * 10)
                        end
                    end)

                    local rushUntil, nextStab, nextNova = 0, 0, os.clock() + 2
                    local telegraphing = false
                    local startT = os.clock()
                    S.conn = RunService.Heartbeat:Connect(function(dt)
                        if NOLI.token ~= myToken then return end
                        if os.clock() - startT > DURATION then NOLI.clearLocal() return end
                        if not tChar.Parent or tHum.Health <= 0 or not tHrp.Parent then NOLI.clearLocal() return end
                        if telegraphing then return end

                        local dist = (Vector3.new(tHrp.Position.X, curPos.Y, tHrp.Position.Z) - curPos).Magnitude
                        local now = os.clock()

                        if now < rushUntil then
                            -- Void Rush: CORRIDA rápida (não teleporte), sempre grudado no chão
                            local dir = Vector3.new(tHrp.Position.X - curPos.X, 0, tHrp.Position.Z - curPos.Z)
                            if dir.Magnitude > 0.1 then
                                dir = dir.Unit
                                local nx, nz = curPos.X + dir.X * RUSH_SPEED * dt, curPos.Z + dir.Z * RUSH_SPEED * dt
                                curPos = Vector3.new(nx, groundY(Vector3.new(nx, curPos.Y, nz), folder, curPos.Y), nz)
                                draw(tHrp.Position)
                            end
                        elseif dist > OBSERVANT_DIST and now >= (S.nextObservant or 0) then
                            -- OBSERVANT: o único teleporte real, com a recarga de verdade (telegrafa antes de chegar)
                            telegraphing = true
                            warningMark(tHrp.Position, folder)
                            task.delay(TELEGRAPH_TIME, function()
                                if NOLI.token ~= myToken then return end
                                local b2 = -tHrp.CFrame.LookVector
                                local gy = groundY(tHrp.Position + b2 * (MELEE_RANGE + 6), folder, tHrp.Position.Y - 3)
                                curPos = Vector3.new(tHrp.Position.X + b2.X * (MELEE_RANGE + 6), gy, tHrp.Position.Z + b2.Z * (MELEE_RANGE + 6))
                                draw(tHrp.Position)
                                S.nextObservant = os.clock() + (S.feinted and OBSERVANT_FEINT_CD or OBSERVANT_CD)
                                S.feinted = false
                                telegraphing = false
                            end)
                        elseif dist > RUSH_DIST and now >= (S.nextRush or 0) then
                            rushUntil, S.nextRush = now + 1.1, now + RUSH_CD
                        elseif dist <= MELEE_RANGE then
                            if now >= nextStab then
                                nextStab = now + STAB_CD
                                stabFX(curPos + Vector3.new(0, hOff, 0), tHrp.Position)
                                playAt(tHrp, NOLI.HIT_SOUND, 2, 80)
                                if iAmTarget then
                                    pcall(function() tHum:TakeDamage(18) end)
                                    if math.random() < JUMP_STAB_CHANCE then jumpscareGlitch(S) end
                                end
                            end
                        else
                            local dir = Vector3.new(tHrp.Position.X - curPos.X, 0, tHrp.Position.Z - curPos.Z)
                            if dir.Magnitude > 0.1 then
                                dir = dir.Unit
                                local nx, nz = curPos.X + dir.X * SPEED * dt, curPos.Z + dir.Z * SPEED * dt
                                curPos = Vector3.new(nx, groundY(Vector3.new(nx, curPos.Y, nz), folder, curPos.Y), nz)
                                draw(tHrp.Position)
                            end
                            if dist <= NOVA_RANGE and now >= nextNova then
                                nextNova = now + NOVA_CD
                                local from = curPos + Vector3.new(0, hOff + 1, 0)
                                novaFX(from, tHrp.Position + Vector3.new(0, 2, 0))
                                task.delay(0.55, function()
                                    if NOLI.token == myToken then playAt(tHrp, NOLI.HIT_SOUND, 2.5, 100) end
                                end)
                                if iAmTarget then
                                    task.delay(0.55, function()
                                        if NOLI.token == myToken then pcall(function() tHum:TakeDamage(22) end) end
                                    end)
                                end
                            end
                        end
                    end)

                    -- jumpscares aleatórios (com glitch) na tela do alvo
                    if iAmTarget then
                        task.spawn(function()
                            while NOLI.token == myToken do
                                task.wait(JUMP_MIN + math.random() * (JUMP_MAX - JUMP_MIN))
                                if NOLI.token ~= myToken then break end
                                jumpscareGlitch(S)
                            end
                        end)
                    end

                    task.delay(DURATION + 1, function()
                        if NOLI.token == myToken then NOLI.clearLocal() end
                    end)
                    if senderName == LocalPlayer.Name then NOLI.cdEnd = os.clock() + COOLDOWN + DURATION end
                end

                -- FINTA: mostra o aviso do Observant sem teleportar de verdade. Se o próximo teleporte vier logo
                -- depois de uma finta, a recarga dele fica mais curta (15s), igual no Forsaken.
                function NOLI.feintLocal()
                    local S = NOLI.S
                    if not S or not S.tHrp then return end
                    warningMark(S.tHrp.Position, S.folder)
                    S.feinted = true
                end

                function NOLI.feint()
                    if not NOLI.busy then notify("Noli", "O Noli não está ativo.") return end
                    task.spawn(NOLI.feintLocal)
                    sendNetCmd(";NOLI_FEINT ALL")
                end
            end
        end)

        runBlock("Denuncia", function()
            TLPORTSER_URL         = "https://raw.githubusercontent.com/feijaocomfarinha869-collab/Fantasma1l-hub/refs/heads/main/tlportser.json"
            TLPORTSER_REPO        = "feijaocomfarinha869-collab/Fantasma1l-hub"   -- usuario/repositorio
            TLPORTSER_BRANCH      = "main"
            TLPORTSER_ARQUIVO     = "tlportser.json"
            TLPORTSER_TOKEN       = nil   -- NÃO cole o token aqui; salve no arquivo fantasma_tlportser_token.txt (pasta workspace do executor)
            TLPORTSER_POLL        = 15    -- segundos entre cada checagem do arquivo
            TLPORTSER_VALIDADE    = 600   -- um comando só vale por 10 min (não puxa ninguém com comando velho)
            HUB_ACEITAR_TLPORTSER = true  -- false = você não aceita ser puxado por ninguém

            function TLPORTSER_MATCH(alvo)
                alvo = string.lower(tostring(alvo or ""))
                if alvo == "" then return false end
                if alvo == "all" or alvo == "todos" then return true end
                local n, dn = string.lower(LocalPlayer.Name), string.lower(LocalPlayer.DisplayName)
                return n == alvo or dn == alvo
            end

            -- base64 simples (a API do GitHub exige o conteúdo do arquivo em base64)
            function TLPORTSER_B64(data)
                local B = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
                local out = {}
                for i = 1, #data, 3 do
                    local a, b, c = string.byte(data, i, i + 2)
                    local n = a * 65536 + (b or 0) * 256 + (c or 0)
                    local i1, i2, i3, i4 = math.floor(n / 262144) % 64, math.floor(n / 4096) % 64, math.floor(n / 64) % 64, n % 64
                    out[#out + 1] = B:sub(i1 + 1, i1 + 1) .. B:sub(i2 + 1, i2 + 1)
                        .. (b and B:sub(i3 + 1, i3 + 1) or "=") .. (c and B:sub(i4 + 1, i4 + 1) or "=")
                end
                return table.concat(out)
            end

            -- grava o tlportser.json no GitHub sozinho (precisa do token + executor com request/http_request)
            function TLPORTSER_PUBLICAR(json)
                local req = (syn and syn.request) or http_request or request or (http and http.request)
                if not req then return false, "executor sem request" end
                local token = TLPORTSER_TOKEN
                if (not token or token == "") and readfile then
                    local okR, t = pcall(readfile, "fantasma_tlportser_token.txt")
                    if okR and type(t) == "string" then token = (t:gsub("%s+", "")) end
                end
                if not token or token == "" then return false, "sem token" end
                local HttpService = game:GetService("HttpService")
                local api = "https://api.github.com/repos/" .. TLPORTSER_REPO .. "/contents/" .. TLPORTSER_ARQUIVO
                local headers = {
                    ["Authorization"] = "Bearer " .. token,
                    ["Accept"] = "application/vnd.github+json",
                    ["User-Agent"] = "FantasmaHub",
                    ["Content-Type"] = "application/json",
                }
                local sha
                local okG, resG = pcall(req, { Url = api .. "?ref=" .. TLPORTSER_BRANCH, Method = "GET", Headers = headers })
                if okG and resG and resG.StatusCode == 200 then
                    local okJ, j = pcall(function() return HttpService:JSONDecode(resG.Body) end)
                    if okJ and type(j) == "table" then sha = j.sha end
                end
                local body = { message = "tlportser", content = TLPORTSER_B64(json), branch = TLPORTSER_BRANCH }
                if sha then body.sha = sha end
                local okP, resP = pcall(req, { Url = api, Method = "PUT", Headers = headers, Body = HttpService:JSONEncode(body) })
                if okP and resP and (resP.StatusCode == 200 or resP.StatusCode == 201) then return true end
                return false, "GitHub respondeu " .. tostring(okP and resP and resP.StatusCode or "erro")
            end

            -- ADMIN: gera o comando pra puxar `alvo` (nome do jogador ou "ALL") pro servidor onde você está agora
            function tlportser(alvo)
                if not IS_ADMIN then return false end
                if type(alvo) ~= "string" or alvo == "" then
                    notify("tlportser", "Use: tlportser(\"NomeDoJogador\")  ou  ;tlportser NomeDoJogador")
                    return false
                end
                local low = string.lower(alvo)
                if low ~= "all" and low ~= "todos" then
                    for _, p in ipairs(Players:GetPlayers()) do
                        if string.lower(p.Name) == low or string.lower(p.DisplayName) == low then
                            notify("tlportser", p.Name .. " já está no seu servidor.")
                            return false
                        end
                    end
                end
                local json = game:GetService("HttpService"):JSONEncode({
                    id = tostring(os.time()) .. "-" .. tostring(math.random(1000, 9999)),
                    ts = os.time(),
                    alvo = alvo,
                    placeId = game.PlaceId,
                    jobId = game.JobId,
                })
                notify("tlportser", "Enviando comando pro GitHub...")
                task.spawn(function()
                    local ok, why = TLPORTSER_PUBLICAR(json)
                    if ok then
                        notify("tlportser", "Comando enviado! O alvo é puxado em instantes.")
                    else
                        local copiou = pcall(function() setclipboard(json) end)
                        print("[tlportser] conteúdo do tlportser.json:\n" .. json)
                        notify("tlportser", "Envio automático falhou (" .. tostring(why) .. "). "
                            .. (copiou and "JSON copiado: cole no GitHub." or "Veja o F9 (console)."))
                    end
                end)
                return true
            end
            _G.tlportser = tlportser
            -- ┌──────────────────────────────────────────────────────────────────────────────┐
            -- │ tlportser(alvo)  — O QUE ELA FAZ                                              │
            -- │  Puxa um usuário do hub que está em OUTRO servidor para o SEU servidor.       │
            -- │  1) Você chama tlportser("Nome") (ou digita ;tlportser Nome / ;tlportser all).│
            -- │  2) Ela monta um comando com o SEU servidor atual (placeId + jobId) e grava   │
            -- │     sozinha o tlportser.json no seu GitHub (precisa do token, ver abaixo).    │
            -- │  3) O hub do alvo (em qualquer servidor) lê o arquivo em segundos e teleporta │
            -- │     ele pro seu servidor com TeleportToPlaceInstance, sem ele clicar em nada. │
            -- │  - alvo = nome ou apelido exato do jogador, ou "ALL" pra puxar todos.         │
            -- │  - Só ADMIN usa. Se o alvo já está no seu servidor, avisa.                    │
            -- │  - Comando vale 10 min, não repete, e ignora quem já está no mesmo servidor.  │
            -- │  - O alvo pode recusar com HUB_ACEITAR_TLPORTSER = false.                     │
            -- │  - TOKEN: crie um token fine-grained do GitHub só pro repositório do hub, com │
            -- │    permissão "Contents: Read and write", e salve no arquivo                   │
            -- │    fantasma_tlportser_token.txt (pasta workspace do executor).                │
            -- │  - Sem token ou sem request no executor: copia o JSON pra você colar à mão.   │
            -- └──────────────────────────────────────────────────────────────────────────────┘

            -- receptor: roda em TODO cliente com o hub
            task.spawn(function()
                local HttpService = game:GetService("HttpService")
                local TeleportService = game:GetService("TeleportService")
                local visto = {}
                local primeira = true
                while true do
                    task.wait(primeira and 3 or TLPORTSER_POLL)
                    primeira = false
                    if HUB_ACEITAR_TLPORTSER ~= false then
                        local ok, cmd = pcall(function()
                            return HttpService:JSONDecode(game:HttpGet(TLPORTSER_URL .. "?t=" .. tostring(os.time())))
                        end)
                        if ok and type(cmd) == "table" and cmd.id and not visto[cmd.id] then
                            visto[cmd.id] = true
                            local fresco = tonumber(cmd.ts) and (os.time() - tonumber(cmd.ts)) <= TLPORTSER_VALIDADE
                            if fresco and TLPORTSER_MATCH(cmd.alvo) and cmd.jobId and cmd.jobId ~= game.JobId then
                                notify("Hub", "Você está sendo puxado para outro servidor...")
                                task.wait(1.5)
                                local pid = tonumber(cmd.placeId) or game.PlaceId
                                local ok2 = pcall(function()
                                    TeleportService:TeleportToPlaceInstance(pid, cmd.jobId, LocalPlayer)
                                end)
                                if not ok2 then notify("Hub", "Não consegui entrar no servidor (cheio ou fechado).") end
                            end
                        end
                    end
                end
            end)


            -- ================== DENÚNCIA / BAN ==================
            -- denúncia vai pro discord, só o dono vê os botões de ban. lista fica no hub_banidos.json (github)
            HUBMOD = {
                WEBHOOK   = "https://discord.com/api/webhooks/1576296240507785218/zSKymNes1vSIiZ-k4InUM59sgEhuLYYH0g_bd5vv95zY5xHvwbDRXyns9kQJdRUqfZBX",
                OWNER_DISCORD_ID = "1504979957632204900",   -- recebe a menção (@) no Discord a cada denúncia
                BAN_FILE  = "hub_banidos.json",
                BAN_URL   = "https://raw.githubusercontent.com/feijaocomfarinha869-collab/Fantasma1l-hub/refs/heads/main/hub_banidos.json",
                POLL      = 30,
                KICK_MSG  = "Você foi banido do Fantasma1l Hub e não poderá mais usar o hub.",
                banned    = {},          -- [nome em minúsculo] = true
                bannedIds = {},          -- [UserId] = true
                lastReport = 0,
            }

            function HUBMOD.isOwnerName(name)
                if not name then return false end
                local l = string.lower(tostring(name))
                for n, d in pairs(WHITELIST) do
                    if d.Role == "DONO" and string.lower(n) == l then return true end
                end
                return false
            end
            HUBMOD.IS_OWNER = HUBMOD.isOwnerName(LocalPlayer.Name)

            function HUBMOD.req()
                return (syn and syn.request) or http_request or request or (http and http.request)
            end

            function HUBMOD.clean(t, max)
                t = tostring(t or ""):gsub("[%c]", " "):gsub("@", "@\u{200B}"):gsub("`", "'")
                if #t > (max or 200) then t = t:sub(1, max or 200) end
                return t
            end

            function HUBMOD.kickIfBanned()
                if HUBMOD.IS_OWNER then return end
                if HUBMOD.banned[string.lower(LocalPlayer.Name)] or HUBMOD.bannedIds[LocalPlayer.UserId] then
                    LocalPlayer:Kick(HUBMOD.KICK_MSG)
                end
            end

            function HUBMOD.fetch()
                local HttpService = game:GetService("HttpService")
                -- banidos do painel html
                local fbOk = false
                if HUBTRACK and tostring(HUBTRACK.DB_URL or "") ~= "" then
                    local fb = tostring(HUBTRACK.DB_URL):gsub("/+$", "")
                    local okF, fd = pcall(function()
                        return HttpService:JSONDecode(game:HttpGet(fb .. "/banidos.json?t=" .. tostring(os.time())))
                    end)
                    if okF and type(fd) == "table" then
                        fbOk = true
                        for k, v in pairs(fd) do
                            HUBMOD.banned[string.lower(tostring(type(v) == "table" and v.nome or k))] = true
                            if type(v) == "table" and tonumber(v.id) and tonumber(v.id) > 0 then HUBMOD.bannedIds[tonumber(v.id)] = true end
                        end
                    elseif okF then
                        fbOk = true
                    end
                end
                local ok, data = pcall(function()
                    return HttpService:JSONDecode(game:HttpGet(HUBMOD.BAN_URL .. "?t=" .. tostring(os.time())))
                end)
                if not ok or type(data) ~= "table" then return fbOk end
                for _, n in ipairs(data.names or {}) do HUBMOD.banned[string.lower(tostring(n))] = true end
                for _, i in ipairs(data.ids or {}) do if tonumber(i) then HUBMOD.bannedIds[tonumber(i)] = true end end
                return true
            end

            -- salva a lista no github (precisa do token)
            function HUBMOD.publish()
                local req = HUBMOD.req()
                if not req then return false, "executor sem request" end
                local token = TLPORTSER_TOKEN
                if (not token or token == "") and readfile then
                    local okR, t = pcall(readfile, "fantasma_tlportser_token.txt")
                    if okR and type(t) == "string" then token = (t:gsub("%s+", "")) end
                end
                if not token or token == "" then return false, "sem token do GitHub" end
                local HttpService = game:GetService("HttpService")
                local names, ids = {}, {}
                for n in pairs(HUBMOD.banned) do names[#names + 1] = n end
                for i in pairs(HUBMOD.bannedIds) do ids[#ids + 1] = i end
                table.sort(names) table.sort(ids)
                local json = HttpService:JSONEncode({ names = names, ids = ids })
                local api = "https://api.github.com/repos/" .. TLPORTSER_REPO .. "/contents/" .. HUBMOD.BAN_FILE
                local headers = {
                    ["Authorization"] = "Bearer " .. token,
                    ["Accept"] = "application/vnd.github+json",
                    ["User-Agent"] = "FantasmaHub",
                    ["Content-Type"] = "application/json",
                }
                local sha
                local okG, resG = pcall(req, { Url = api .. "?ref=" .. TLPORTSER_BRANCH, Method = "GET", Headers = headers })
                if okG and resG and resG.StatusCode == 200 then
                    local okJ, j = pcall(function() return HttpService:JSONDecode(resG.Body) end)
                    if okJ and type(j) == "table" then sha = j.sha end
                end
                local body = { message = "banlist", content = TLPORTSER_B64(json), branch = TLPORTSER_BRANCH }
                if sha then body.sha = sha end
                local okP, resP = pcall(req, { Url = api, Method = "PUT", Headers = headers, Body = HttpService:JSONEncode(body) })
                if okP and resP and (resP.StatusCode == 200 or resP.StatusCode == 201) then return true end
                return false, "GitHub respondeu " .. tostring(okP and resP and resP.StatusCode or "erro")
            end

            -- bane: kick na hora e salva a lista
            function HUBMOD.ban(name)
                if not HUBMOD.IS_OWNER then return end
                name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
                if name == "" then notify("Ban", "Selecione um jogador.") return end
                local low = string.lower(name)
                if HUBMOD.isOwnerName(name) or low == string.lower(LocalPlayer.Name) then
                    notify("Ban", "Não dá pra banir o dono.") return
                end
                HUBMOD.banned[low] = true
                local p = Players:FindFirstChild(name)
                if p then HUBMOD.bannedIds[p.UserId] = true end
                sendNetCmd(";HUBBAN " .. low)
                notify("Ban", name .. " banido do hub. Salvando a lista...")
                task.spawn(function()
                    local ok, why = HUBMOD.publish()
                    notify("Ban", ok and "Lista de banidos salva no GitHub." or ("Banido só neste momento (" .. tostring(why) .. ")."))
                end)
            end

            function HUBMOD.unban(name)
                if not HUBMOD.IS_OWNER then return end
                name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
                if name == "" then notify("Desbanir", "Digite o nome de quem vai ser desbanido.") return end
                local low = string.lower(name)
                HUBMOD.banned[low] = nil
                local p = Players:FindFirstChild(name)
                if p then HUBMOD.bannedIds[p.UserId] = nil end
                sendNetCmd(";HUBUNBAN " .. low)
                notify("Desbanir", name .. " desbanido. Salvando a lista...")
                task.spawn(function()
                    local ok, why = HUBMOD.publish()
                    notify("Desbanir", ok and "Lista de banidos salva no GitHub." or ("Não consegui salvar (" .. tostring(why) .. ")."))
                end)
            end

            -- ;HUBBAN / ;HUBUNBAN, só vale se vier do dono
            function HUBMOD.onNet(action, senderName, target)
                if not target or not HUBMOD.isOwnerName(senderName) then return end
                local low = string.lower(target)
                if action == "HUBBAN" then
                    HUBMOD.banned[low] = true
                    HUBMOD.kickIfBanned()
                else
                    HUBMOD.banned[low] = nil
                end
            end

            -- denúncia pro discord
            function HUBMOD.report(targetName, reason, extra)
                if os.clock() - HUBMOD.lastReport < 60 then
                    notify("Denúncia", "Espere " .. math.ceil(60 - (os.clock() - HUBMOD.lastReport)) .. "s pra enviar outra.") return
                end
                targetName = tostring(targetName or "")
                if targetName == "" then notify("Denúncia", "Selecione o alvo da denúncia.") return end
                local motivo = reason
                if reason == "Outros" then
                    extra = tostring(extra or ""):gsub("^%s+", ""):gsub("%s+$", "")
                    if extra == "" then notify("Denúncia", "Escreva o motivo no campo 'Outros'.") return end
                    motivo = "Outros: " .. extra
                end
                HUBMOD.lastReport = os.clock()
                task.spawn(function()
                    local HttpService = game:GetService("HttpService")
                    local req = HUBMOD.req()
                    if not req then notify("Denúncia", "Seu executor não tem request/http_request.") HUBMOD.lastReport = 0 return end
                    local uid
                    local tp = Players:FindFirstChild(targetName)
                    if tp then uid = tp.UserId else pcall(function() uid = Players:GetUserIdFromNameAsync(targetName) end) end
                    local img
                    if uid then
                        pcall(function()
                            local r = HttpService:JSONDecode(game:HttpGet(
                                "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. uid .. "&size=150x150&format=Png"))
                            img = r and r.data and r.data[1] and r.data[1].imageUrl
                        end)
                    end
                    local embed = {
                        title = "🚨 Nova denúncia",
                        color = 15158332,
                        fields = {
                            { name = "Jogador denunciado", value = "`" .. HUBMOD.clean(targetName, 50) .. "`" .. (uid and (" (ID " .. uid .. ")") or ""), inline = true },
                            { name = "Denunciado por", value = "`" .. HUBMOD.clean(LocalPlayer.Name, 50) .. "`", inline = true },
                            { name = "Motivo da denúncia", value = HUBMOD.clean(motivo, 300), inline = false },
                        },
                        footer = { text = "Fantasma1l Hub" },
                        timestamp = DateTime.now():ToIsoDate(),
                    }
                    if img then embed.thumbnail = { url = img } end
                    local payload = {
                        username = "Denúncias - Fantasma1l Hub",
                        content = "<@" .. HUBMOD.OWNER_DISCORD_ID .. ">",
                        allowed_mentions = { users = { HUBMOD.OWNER_DISCORD_ID } },
                        embeds = { embed },
                    }
                    if HUBTRACK and tostring(HUBTRACK.DB_URL or "") ~= "" then
                        local fb = tostring(HUBTRACK.DB_URL):gsub("/+$", "")
                        pcall(req, { Url = fb .. "/denuncias.json", Method = "POST",
                            Headers = { ["Content-Type"] = "application/json" },
                            Body = HttpService:JSONEncode({
                                alvo = targetName, alvoId = uid or 0, por = LocalPlayer.Name,
                                motivo = HUBMOD.clean(motivo, 300), jogo = game.PlaceId,
                                ts = { [".sv"] = "timestamp" },
                            }) })
                    end
                    local ok, res = pcall(req, {
                        Url = HUBMOD.WEBHOOK, Method = "POST",
                        Headers = { ["Content-Type"] = "application/json" },
                        Body = HttpService:JSONEncode(payload),
                    })
                    local code = ok and res and res.StatusCode
                    if code == 200 or code == 204 then
                        notify("Denúncia", "Denúncia enviada!")
                    else
                        HUBMOD.lastReport = 0
                        notify("Denúncia", "Falhou ao enviar (" .. tostring(code or "erro") .. ").")
                    end
                end)
            end

            -- confere os banidos de tempos em tempos
            task.spawn(function()
                task.wait(2)
                while true do
                    if HUBMOD.fetch() then HUBMOD.kickIfBanned() end
                    task.wait(HUBMOD.POLL)
                end
            end)


            -- ================== REGISTRO DE USO ==================
            -- manda nick/jogo pro firebase, o painel html lê daí. sem DB_URL fica desligado
            HUBTRACK = {
                DB_URL = "https://fantasma1l-hub-default-rtdb.firebaseio.com",
                BEAT   = 60,
            }
        end)

        runBlock("ServerHop", function()
            -- ================== PRESENÇA + SERVER HOP ==================
            -- cada usuário do hub grava o servidor atual em /servidores/<UserId> no Firebase.
            -- Isso substitui o antigo ping/pong do chat: quem usa o hub é detectado por aqui (nada vai pro chat)
            -- e o botão "Server hop" usa a mesma lista pra entrar num servidor com outro usuário
            SERVERHOP = { PATH = "/servidores", BEAT = 20, FRESH = 75, POLL = 8, busy = false }

            function SERVERHOP.base()
                return (tostring(HUBTRACK.DB_URL or ""):gsub("/+$", ""))
            end

            function SERVERHOP.myUrl()
                return SERVERHOP.base() .. SERVERHOP.PATH .. "/" .. tostring(LocalPlayer.UserId) .. ".json"
            end

            function SERVERHOP.push()
                local req = HUBMOD.req()
                if SERVERHOP.base() == "" or not req then return end
                task.spawn(function()
                    local HttpService = game:GetService("HttpService")
                    pcall(req, {
                        Url = SERVERHOP.myUrl(), Method = "PUT",
                        Headers = { ["Content-Type"] = "application/json" },
                        Body = HttpService:JSONEncode({
                            nome = LocalPlayer.Name, placeId = game.PlaceId, jobId = game.JobId,
                            col = FantasmaTag.myColor(), tag = FantasmaTag.enabled and 1 or 0,
                            ts = { [".sv"] = "timestamp" },
                        }),
                    })
                end)
            end

            -- lê a lista; devolve (tabela, maior timestamp) ou nil se falhou
            function SERVERHOP.fetch()
                local base = SERVERHOP.base()
                if base == "" then return nil end
                local HttpService = game:GetService("HttpService")
                local ok, body = pcall(function()
                    return game:HttpGet(base .. SERVERHOP.PATH .. ".json?t=" .. tostring(os.time()))
                end)
                if not ok then return nil end
                local okJ, data = pcall(function() return HttpService:JSONDecode(body) end)
                if not okJ then return nil end
                if type(data) ~= "table" then data = {} end
                local maxTs = 0
                for _, v in pairs(data) do
                    if type(v) == "table" and (tonumber(v.ts) or 0) > maxTs then maxTs = tonumber(v.ts) end
                end
                return data, maxTs
            end

            local function svFresh(v, maxTs)
                return type(v) == "table" and v.jobId and maxTs - (tonumber(v.ts) or 0) <= SERVERHOP.FRESH * 1000
            end

            -- quem está NESTE servidor usando o hub (atualiza activeScriptUsers, cor e tag)
            function SERVERHOP.poll()
                local data, maxTs = SERVERHOP.fetch()
                if not data then return false end
                local present, changed = {}, false
                for _, v in pairs(data) do
                    if svFresh(v, maxTs) and v.jobId == game.JobId and v.nome
                        and v.nome ~= LocalPlayer.Name and Players:FindFirstChild(v.nome) then
                        present[v.nome] = true
                        local peer = FantasmaTag.peers[v.nome] or {}
                        FantasmaTag.peers[v.nome] = peer
                        local col, off = tonumber(v.col), (tonumber(v.tag) == 0)
                        if not activeScriptUsers[v.nome] or peer.color ~= col or peer.off ~= off then changed = true end
                        activeScriptUsers[v.nome] = true
                        peer.color, peer.off = col, off
                    end
                end
                for n in pairs(activeScriptUsers) do
                    if n ~= LocalPlayer.Name and not present[n] then
                        activeScriptUsers[n] = nil
                        FantasmaTag.peers[n] = nil
                        changed = true
                    end
                end
                if changed then pcall(FantasmaTag.refreshAll) end
                return true
            end

            task.spawn(function()
                while true do
                    SERVERHOP.push()
                    task.wait(SERVERHOP.BEAT)
                end
            end)
            task.spawn(function()
                task.wait(2)
                while true do
                    pcall(SERVERHOP.poll)
                    task.wait(SERVERHOP.POLL)
                end
            end)

            -- ao teleportar, apaga o próprio registro pra ninguém cair num servidor vazio
            pcall(function()
                LocalPlayer.OnTeleport:Connect(function()
                    local req = HUBMOD.req()
                    if req then pcall(req, { Url = SERVERHOP.myUrl(), Method = "DELETE" }) end
                end)
            end)

            function SERVERHOP.hop()
                if SERVERHOP.busy then return end
                if SERVERHOP.base() == "" then notify("Server hop", "Banco do hub não configurado.") return end
                SERVERHOP.busy = true
                task.spawn(function()
                    local data, maxTs = SERVERHOP.fetch()
                    if not data then
                        notify("Server hop", "Não consegui ler a lista (confira as regras do Firebase: /servidores precisa de .read).")
                        SERVERHOP.busy = false
                        return
                    end
                    local cands, seen = {}, {}
                    for _, v in pairs(data) do
                        if svFresh(v, maxTs) and v.jobId ~= game.JobId
                            and string.lower(tostring(v.nome)) ~= string.lower(LocalPlayer.Name)
                            and not seen[v.jobId] then
                            seen[v.jobId] = true
                            table.insert(cands, v)
                        end
                    end
                    if #cands == 0 then
                        notify("Server hop", "Nenhum servidor com usuário do hub encontrado agora.")
                        SERVERHOP.busy = false
                        return
                    end
                    local pick = cands[math.random(1, #cands)]
                    notify("Server hop", "Entrando no servidor de " .. tostring(pick.nome) .. "...")
                    local okT = pcall(function()
                        game:GetService("TeleportService"):TeleportToPlaceInstance(
                            tonumber(pick.placeId) or game.PlaceId, pick.jobId, LocalPlayer)
                    end)
                    if not okT then notify("Server hop", "Falha ao teleportar, tente de novo.") end
                    task.wait(5)
                    SERVERHOP.busy = false
                end)
            end


            task.spawn(function() task.wait(3) while true do pcall(SERVERHOP.push) task.wait(SERVERHOP.BEAT or 20) end end)
        end)

        runBlock("Configuracao", function()
                local function try(obj, name, ...)
                    local f = obj and obj[name]
                    if type(f) ~= "function" then return false end
                    local args = table.pack(...)
                    if pcall(f, obj, table.unpack(args, 1, args.n)) then return true end
                    return (pcall(f, table.unpack(args, 1, args.n)))
                end

                -- ================== TEMAS EM DEGRADÊ (com sombra) ==================
                local BLACK = Color3.new(0, 0, 0)
                local function addTheme(id, c1, c2, accent, light)
                    local bg = c1
                    pcall(function()
                        if WindUI.Gradient then
                            bg = WindUI:Gradient({
                                ["0"]   = { Color = c1, Transparency = 0 },
                                ["100"] = { Color = c2, Transparency = 0 },
                            }, { Rotation = 35 })
                        end
                    end)
                    local text = light and Color3.fromRGB(20, 20, 24) or Color3.fromRGB(255, 255, 255)
                    pcall(function()
                        WindUI:AddTheme({
                            Name        = id,
                            Accent      = accent,
                            Dialog      = c2:Lerp(BLACK, 0.3),
                            Outline     = accent,
                            Text        = text,
                            Placeholder = text:Lerp(c2, 0.5),
                            Background  = bg,
                            Button      = c1:Lerp(BLACK, 0.2),
                            Icon        = accent,
                        })
                    end)
                end

                local function shaded(base) return base:Lerp(BLACK, 0.3), base:Lerp(BLACK, 0.8) end

                local THEME_LIST = {
                    { "Padrão (atual)", "Dark" },
                }
                local function solid(label, base)
                    local c1, c2 = shaded(base)
                    addTheme("F1L_" .. label, c1, c2, base)
                    table.insert(THEME_LIST, { label, "F1L_" .. label })
                end
                solid("Azul",     Color3.fromRGB(40, 110, 255))
                solid("Vermelho", Color3.fromRGB(230, 30, 40))
                solid("Laranja",  Color3.fromRGB(255, 130, 20))
                solid("Roxo",     Color3.fromRGB(150, 60, 230))
                solid("Amarelo",  Color3.fromRGB(250, 200, 20))
                solid("Verde",    Color3.fromRGB(40, 200, 90))
                solid("Cinza",    Color3.fromRGB(130, 135, 145))
                addTheme("F1L_Branco", Color3.fromRGB(245, 245, 248), Color3.fromRGB(170, 175, 185), Color3.fromRGB(60, 60, 70), true)
                table.insert(THEME_LIST, { "Branco", "F1L_Branco" })
                addTheme("F1L_Preto", Color3.fromRGB(22, 22, 26), Color3.fromRGB(4, 4, 6), Color3.fromRGB(200, 200, 205))
                table.insert(THEME_LIST, { "Preto", "F1L_Preto" })
                addTheme("F1L_BrancoAzul", Color3.fromRGB(245, 245, 250), Color3.fromRGB(50, 110, 240), Color3.fromRGB(40, 90, 220), true)
                table.insert(THEME_LIST, { "Branco e Azul", "F1L_BrancoAzul" })
                addTheme("F1L_LilasVerde", Color3.fromRGB(176, 132, 235), Color3.fromRGB(40, 170, 110), Color3.fromRGB(130, 80, 220))
                table.insert(THEME_LIST, { "Lilás e Verde", "F1L_LilasVerde" })
                addTheme("F1L_PretoLilas", Color3.fromRGB(10, 10, 14), Color3.fromRGB(130, 80, 210), Color3.fromRGB(160, 110, 240))
                table.insert(THEME_LIST, { "Preto e Lilás", "F1L_PretoLilas" })

                local THEME_NAMES, THEME_IDS = {}, {}
                for _, t in ipairs(THEME_LIST) do
                    table.insert(THEME_NAMES, t[1])
                    THEME_IDS[t[1]] = t[2]
                end

                -- ================== JANELA ==================

            local dropdowns = {}
            local function getPlayerNames()
                local list = {}
                for _, p in ipairs(Players:GetPlayers()) do table.insert(list, p.Name) end
                table.sort(list)
                return list
            end

            local TabCfg = Window:Tab({ Title = "Configuração", Icon = "settings" })

                -- ---- Tag ----
                TabCfg:Section({ Title = "Tag" })
                TabCfg:Toggle({
                    Title = "Tag ativada",
                    Desc  = "Liga/desliga a tag (a sua e as que você vê)",
                    Value = true,
                    Callback = function(v) pcall(function() SetFantasma1lHubTagsEnabled(v) end) end,
                })

                -- ---- Desempenho ----
                TabCfg:Section({ Title = "Desempenho" })
                TabCfg:Dropdown({
                    Title  = "Anti-lag",
                    Desc   = "Reduz sombras/efeitos do mapa para não travar. Nenhuma função do hub é removida",
                    Values = { "Desligado", "Leve", "Forte" },
                    Value  = "Leve",
                    Callback = function(v) FantasmaPerf.set(v) end,
                })
                FantasmaPerf.set("Leve")

                -- ---- Aparência: transparência do painel ----
                TabCfg:Section({ Title = "Aparência" })
                local transparentOn, transparentVal = true, 0.12
                local function applyTransparency()
                    pcall(function() WindUI.TransparencyValue = transparentVal end)
                    try(Window, "ToggleTransparency", transparentOn)
                end
                applyTransparency()
                TabCfg:Toggle({
                    Title = "Painel transparente",
                    Desc  = "Liga/desliga a transparência do painel",
                    Value = true,
                    Callback = function(v) transparentOn = v applyTransparency() end,
                })
                TabCfg:Slider({
                    Title = "Transparência do painel",
                    Desc  = "0 = sólido | 0.9 = bem transparente",
                    Step  = 0.05,
                    Value = { Min = 0, Max = 0.9, Default = 0.12 },
                    Callback = function(v)
                        transparentVal = tonumber(v) or 0.12
                        applyTransparency()
                    end,
                })

                -- ---- Cor do painel (degradê com sombra) ----
                TabCfg:Section({ Title = "Cor do painel" })
                TabCfg:Dropdown({
                    Title  = "Tema / cor",
                    Desc   = "Azul, vermelho, laranja, roxo, amarelo, verde, cinza, branco, preto e combinações",
                    Values = THEME_NAMES,
                    Value  = "Padrão (atual)",
                    Callback = function(name)
                        local id = THEME_IDS[name]
                        if id then pcall(function() WindUI:SetTheme(id) end) end
                    end,
                })

                -- ---- Fundo (imagem) ----
                TabCfg:Section({ Title = "Fundo (imagem)" })
                local BG_IDS = {
                    ["Gojo"] = 99188277568430,
                    ["Toji"] = 99521340506230,
                    ["Halloween"] = 72671289611166,
                    ["Dragon"] = 123754864736277,
                    ["Ilustração"] = 121502907054918,
                    ["Fantasma1l hub"] = 123594325236260,
                }
                local BG_NAMES = { "Nenhum", "Fantasma1l hub", "Gojo", "Toji", "Halloween", "Dragon", "Ilustração" }
                local bgTransparency = 0.6
                local bgLabel

                -- acha o quadro principal do painel (o "corpo" da janela do WindUI)
                local function findMainFrame()
                    local main
                    pcall(function() main = Window.UIElements.Main end)
                    if typeof(main) == "Instance" then return main end

                    local roots = {}
                    pcall(function() table.insert(roots, gethui()) end)
                    pcall(function() table.insert(roots, game:GetService("CoreGui")) end)
                    table.insert(roots, LocalPlayer:WaitForChild("PlayerGui"))
                    local best, bestArea = nil, 0
                    for _, r in ipairs(roots) do
                        local okc, kids = pcall(function() return r:GetChildren() end)
                        if okc then
                            for _, g in ipairs(kids) do
                                if g:IsA("ScreenGui") and string.find(string.lower(g.Name), "windui") then
                                    for _, d in ipairs(g:GetDescendants()) do
                                        if d:IsA("Frame") and d.Name == "Main" then return d end
                                    end
                                    for _, d in ipairs(g:GetDescendants()) do
                                        if d:IsA("Frame") and d:FindFirstChildOfClass("UICorner") then
                                            local area = d.AbsoluteSize.X * d.AbsoluteSize.Y
                                            if d.AbsoluteSize.X < g.AbsoluteSize.X * 0.98 and area > bestArea then
                                                best, bestArea = d, area
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                    return best
                end

                local function setBackground(name)
                    if bgLabel then
                        pcall(function() bgLabel:Destroy() end)
                        bgLabel = nil
                    end
                    local id = BG_IDS[name]
                    if not id then return end
                    local host = findMainFrame()
                    for _ = 1, 6 do
                        if host then break end
                        task.wait(0.5)
                        host = findMainFrame()
                    end
                    if not host then
                        notify("Fundo", "Não achei o painel pra colocar a imagem.")
                        return
                    end
                    local src = resolveImage(id)   -- converte Decal -> imagem real
                    local lbl = Instance.new("ImageLabel")
                    lbl.Name = "F1L_Background"
                    lbl.Size = UDim2.new(1, 0, 1, 0)
                    lbl.BackgroundTransparency = 1
                    lbl.Image = src
                    lbl.ImageTransparency = bgTransparency
                    lbl.ScaleType = Enum.ScaleType.Crop
                    lbl.ZIndex = 50            -- por cima do fundo do painel, pra sempre aparecer
                    lbl.Active = false
                    pcall(function() lbl.Interactable = false end)
                    local corner = Instance.new("UICorner")
                    corner.CornerRadius = UDim.new(0, 8)
                    corner.Parent = lbl
                    lbl.Parent = host
                    bgLabel = lbl
                    -- plano B: se a imagem não carregar em 4s, usa a miniatura do asset
                    task.delay(4, function()
                        if bgLabel == lbl and lbl.Parent and not lbl.IsLoaded then
                            lbl.Image = "rbxthumb://type=Asset&id=" .. tostring(id) .. "&w=420&h=420"
                        end
                    end)
                end

                local okBG = pcall(function()
                    TabCfg:Dropdown({
                        Title  = "Imagem de fundo",
                        Desc   = "Fantasma1l hub, Gojo, Toji, Halloween, Dragon ou Ilustração",
                        Values = BG_NAMES,
                        Value  = "Nenhum",
                        Callback = function(name)
                            task.spawn(function() pcall(setBackground, name) end)
                        end,
                    })
                end)
                if not okBG then
                    -- plano B: se o dropdown não aparecer, cria um botão pra cada imagem
                    for _, n in ipairs(BG_NAMES) do
                        pcall(function()
                            TabCfg:Button({
                                Title = "Fundo: " .. n, Icon = "image",
                                Callback = function() task.spawn(function() pcall(setBackground, n) end) end,
                            })
                        end)
                    end
                end
                TabCfg:Slider({
                    Title = "Transparência da imagem",
                    Desc  = "0 = imagem forte | 1 = invisível",
                    Step  = 0.05,
                    Value = { Min = 0, Max = 1, Default = 0.6 },
                    Callback = function(v)
                        bgTransparency = tonumber(v) or 0.6
                        if bgLabel and bgLabel.Parent then bgLabel.ImageTransparency = bgTransparency end
                    end,
                })

                TabCfg:Section({ Title = "Santuário do Sukuna" })
                TabCfg:Dropdown({
                    Title  = "Direção do santuário",
                    Desc   = "Se o santuário aparecer de lado ou de costas, troque aqui",
                    Values = { "0°", "90°", "180°", "270°" },
                    Value  = "0°",
                    Callback = function(v)
                        SHRINE_YAW = tonumber(tostring(v):match("%d+")) or 0
                    end,
                })

                -- ---- Denúncia ----
                do
                TabCfg:Section({ Title = "Denúncia" })
                local repTarget, repReason, repExtra = nil, "Abusou do admin", ""
                do
                    local firstOther
                    for _, n in ipairs(getPlayerNames()) do
                        if n ~= LocalPlayer.Name then firstOther = n break end
                    end
                    repTarget = firstOther or LocalPlayer.Name
                    local repDD = TabCfg:Dropdown({
                        Title  = "Selecionar alvo",
                        Desc   = "Quem você quer denunciar",
                        Values = getPlayerNames(),
                        Value  = repTarget,
                        Callback = function(v) repTarget = v end,
                    })
                    table.insert(dropdowns, repDD)
                end
                TabCfg:Dropdown({
                    Title  = "Motivo da denúncia",
                    Desc   = "O que o jogador fez",
                    Values = { "Abusou do admin", "Palavrão", "Outros" },
                    Value  = "Abusou do admin",
                    Callback = function(v) repReason = v end,
                })
                TabCfg:Input({
                    Title = "Outros (escreva o motivo)",
                    Placeholder = "Só preencha se escolheu Outros...",
                    Callback = function(t) repExtra = t end,
                })
                TabCfg:Button({
                    Title = "Enviar denúncia",
                    Desc  = "Manda a denúncia pro Discord (foto de perfil, nick e motivo)",
                    Icon  = "send",
                    Callback = function() HUBMOD.report(repTarget, repReason, repExtra) end,
                })

                -- ---- Moderação (só o dono vê) ----
                if HUBMOD.IS_OWNER then
                    TabCfg:Section({ Title = "Moderação (só dono)" })
                    TabCfg:Button({
                        Title = "Banir do hub",
                        Desc  = "Bane o alvo selecionado na Denúncia: ele toma kick e não usa mais o hub",
                        Icon  = "ban",
                        Callback = function() HUBMOD.ban(repTarget) end,
                    })
                    local unbanName = ""
                    TabCfg:Input({
                        Title = "Nome de quem vai ser desbanido",
                        Placeholder = "Nick do Roblox...",
                        Callback = function(t) unbanName = t end,
                    })
                    TabCfg:Button({
                        Title = "Desbanir do hub",
                        Desc  = "Libera o nick digitado acima pra usar o hub de novo",
                        Icon  = "user-check",
                        Callback = function() HUBMOD.unban(unbanName) end,
                    })
                end
                end -- fim Denúncia
        end)


        -- ===== cores do painel (aplicadas direto, sem passar pelo sistema de temas) =====
    -- fundo principal #111827, detalhes/bordas #2563EB, transparencia ~12%
    task.spawn(function()
        local PANEL_BG     = Color3.fromRGB(17, 24, 39)
        local PANEL_BORDER = Color3.fromRGB(37, 99, 235)
        local function findMainFrame()
            local roots = {}
            pcall(function() if gethui then table.insert(roots, gethui()) end end)
            pcall(function() table.insert(roots, game:GetService("CoreGui")) end)
            local pg = LocalPlayer:FindFirstChild("PlayerGui")
            if pg then table.insert(roots, pg) end
            local best, bestArea = nil, 0
            for _, r in ipairs(roots) do
                local okc, kids = pcall(function() return r:GetChildren() end)
                if okc then
                    for _, g in ipairs(kids) do
                        if g:IsA("ScreenGui") and string.find(string.lower(g.Name), "windui") then
                            for _, d in ipairs(g:GetDescendants()) do
                                if d:IsA("Frame") and d.Name == "Main" then return d end
                            end
                            for _, d in ipairs(g:GetDescendants()) do
                                if d:IsA("Frame") and d:FindFirstChildOfClass("UICorner") then
                                    local area = d.AbsoluteSize.X * d.AbsoluteSize.Y
                                    if d.AbsoluteSize.X < g.AbsoluteSize.X * 0.98 and area > bestArea then
                                        best, bestArea = d, area
                                    end
                                end
                            end
                        end
                    end
                end
            end
            return best
        end
        local host
        for _ = 1, 10 do
            host = findMainFrame()
            if host then break end
            task.wait(0.5)
        end
        if host then
            pcall(function()
                host.BackgroundColor3 = PANEL_BG
                host.BackgroundTransparency = 0.12
            end)
            local stroke = host:FindFirstChildOfClass("UIStroke")
            if not stroke then
                stroke = Instance.new("UIStroke")
                stroke.Thickness = 1.5
                stroke.Parent = host
            end
            pcall(function() stroke.Color = PANEL_BORDER end)
        end
    end)

    -- ===== nome, titulo e icones em azul com degrade preto =====
        task.spawn(function()
            local GRAD = ColorSequence.new({
                ColorSequenceKeypoint.new(0,    Color3.fromRGB(0, 0, 0)),
                ColorSequenceKeypoint.new(0.30, Color3.fromRGB(37, 99, 235)),
                ColorSequenceKeypoint.new(0.70, Color3.fromRGB(96, 150, 250)),
                ColorSequenceKeypoint.new(1,    Color3.fromRGB(0, 0, 0)),
            })
            local function guis()
                local out = {}
                local roots = {}
                pcall(function() if gethui then table.insert(roots, gethui()) end end)
                table.insert(roots, CoreGui)
                local pg = LocalPlayer:FindFirstChild("PlayerGui")
                if pg then table.insert(roots, pg) end
                for _, r in ipairs(roots) do
                    local okc, kids = pcall(function() return r:GetChildren() end)
                    if okc then
                        for _, g in ipairs(kids) do
                            if g:IsA("ScreenGui") and string.find(string.lower(g.Name), "windui") then table.insert(out, g) end
                        end
                    end
                end
                return out
            end
            local function addGrad(obj)
                if obj:FindFirstChild("F1L_AzulGrad") then return end
                local g = Instance.new("UIGradient")
                g.Name = "F1L_AzulGrad"
                g.Color = GRAD
                g.Rotation = 0
                g.Parent = obj
            end
            for _ = 1, 8 do
                task.wait(1.5)
                for _, g in ipairs(guis()) do
                    for _, d in ipairs(g:GetDescendants()) do
                        pcall(function()
                            if d:IsA("TextLabel") then
                                local t = d.Text
                                if t == LocalPlayer.DisplayName or t == LocalPlayer.Name or string.find(t, "Fantasma1l Hub | Administrator", 1, true) then
                                    d.TextColor3 = Color3.new(1, 1, 1)
                                    addGrad(d)
                                end
                            elseif d:IsA("ImageLabel") and d.ImageRectSize ~= Vector2.zero and d.AbsoluteSize.X > 0 and d.AbsoluteSize.X <= 36 then
                                d.ImageColor3 = Color3.new(1, 1, 1)
                                addGrad(d)
                            end
                        end)
                    end
                end
            end
        end)

    end)

    WindUI:Notify({
        Title = "Fantasma1lHub v1.32",
        Content = "The Lifeform, Goner e Nome + bio personalizados carregados!",
        Duration = 4
    })

    -- A interface real existe somente para usuários autorizados.
    -- Clientes sem acesso mantêm apenas o receptor de chat, sem abrir o painel.
    -- A notificação de acesso é exibida pelo Night Hub normal.
end)

if not success then
    warn("Erro ao iniciar o Fantasma1l Hub: " .. tostring(errorMessage))
    print("[Fantasma1l Hub] ERRO: " .. tostring(errorMessage))
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Fantasma1l Hub - ERRO",
            Text = tostring(errorMessage):sub(1, 200),
            Duration = 15
        })
    end)
end

--[=====[ ===== TRECHO SEM CABECALHO (Redz/Brookhaven) DESATIVADO: comecava no meio de uma chamada e impedia o arquivo de rodar =====
end, "106434295960535", "86271123924168", "85481949732828",
    "106476166672589", "87968531262747", "73966367524216", "137962454483542",
    "98371771055411", "111668097052966", "140095882383991", "122873874738223",
    "105461615542794"
}

local function playCarMusic(musicId)
    if musicId and musicId ~= "" then
        local carArgs = {
            [1] = "PickingCarMusicText",
            [2] = musicId
        }
        game:GetService("ReplicatedStorage").RE:FindFirstChild("1Player1sCa1r"):FireServer(unpack(carArgs))
    end
end

local function playScooterMusic(musicId)
    if musicId and musicId ~= "" then
        local scooterArgs = {
            [1] = "PickingScooterMusicText",
            [2] = musicId
        }
        game:GetService("ReplicatedStorage"):WaitForChild("RE"):WaitForChild("1NoMoto1rVehicle1s"):FireServer(unpack(scooterArgs))
    end
end

local function playHouseMusic(musicId)
    if musicId and musicId ~= "" then
        local houseArgs = {
            [1] = "PickHouseMusicText",
            [2] = musicId
        }
        game:GetService("ReplicatedStorage"):WaitForChild("RE"):WaitForChild("1Player1sHous1e"):FireServer(unpack(houseArgs))
    end
end

CarTab:AddTextBox({
    Name = "Music ID (Gamepass Required)",
    PlaceholderText = "Enter Music ID",
    Callback = function(value)
        playCarMusic(value)
        playScooterMusic(value)
        playHouseMusic(value)
    end
})

CarTab:AddDropdown({
    Name = "Select Music (Gamepass Required)",
    Options = musicIds,
    Callback = function(value)
        playCarMusic(value)
        playScooterMusic(value)
        playHouseMusic(value)
    end
})

CarTab:AddParagraph({"Note", "The music script works in all cars and houses"})

-- Car RGB Section
local RGBSection = CarTab:AddSection({"Car RGB"})

CarTab:AddToggle({
    Name = "Car RGB",
    Default = false,
    Callback = function(state)
        isColorChanging = state
        if isColorChanging then
            colorChangeCoroutine = coroutine.create(changeCarColor)
            coroutine.resume(colorChangeCoroutine)
        end
    end
})

CarTab:AddParagraph({"Note", "Activating this will make your car RGB"})

-- Spam Horn Section
local HornSection = CarTab:AddSection({"Spam Horn"})

local spamming = false
local args = {"Horn"}

local function spamHorn()
    while spamming do
        remoteEvent:FireServer(unpack(args))
        wait(0.1)
    end
end

CarTab:AddToggle({
    Name = "Spam Horn",
    Default = false,
    Callback = function(value)
        spamming = value
        if spamming then
            spawn(spamHorn)
        end
    end
})

-- Fly Car Section
local FlySection = CarTab:AddSection({"Fly Car"})

CarTab:AddButton({
    Name = "Fly Car",
    Callback = function()
        --by Luscaa
-- Version: 4.1

-- Instances:
local Flymguiv2 = Instance.new("ScreenGui")
local Drag = Instance.new("Frame")
local FlyFrame = Instance.new("Frame")
local ddnsfbfwewefe = Instance.new("TextButton")
local Speed = Instance.new("TextBox")
local Fly = Instance.new("TextButton")
local Speeed = Instance.new("TextLabel")
local Stat = Instance.new("TextLabel")
local Stat2 = Instance.new("TextLabel")
local Unfly = Instance.new("TextButton")
local Vfly = Instance.new("TextLabel")
local Close = Instance.new("TextButton")
local Minimize = Instance.new("TextButton")
local Flyon = Instance.new("Frame")
local W = Instance.new("TextButton")
local S = Instance.new("TextButton")

--Properties:

Flymguiv2.Name = "Car Fly gui v2"
Flymguiv2.Parent = game.CoreGui
Flymguiv2.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

Drag.Name = "Drag"
Drag.Parent = Flymguiv2
Drag.Active = true
Drag.BackgroundColor3 = Color3.fromRGB(0, 150, 191)
Drag.BorderSizePixel = 0
Drag.Draggable = true
Drag.Position = UDim2.new(0.482438415, 0, 0.454874992, 0)
Drag.Size = UDim2.new(0, 237, 0, 27)

FlyFrame.Name = "FlyFrame"
FlyFrame.Parent = Drag
FlyFrame.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
FlyFrame.BorderSizePixel = 0
FlyFrame.Draggable = true
FlyFrame.Position = UDim2.new(-0.00200000009, 0, 0.989000022, 0)
FlyFrame.Size = UDim2.new(0, 237, 0, 139)

ddnsfbfwewefe.Name = "ddnsfbfwewefe"
ddnsfbfwewefe.Parent = FlyFrame
ddnsfbfwewefe.BackgroundColor3 = Color3.fromRGB(0, 150, 191)
ddnsfbfwewefe.BorderSizePixel = 0
ddnsfbfwewefe.Position = UDim2.new(-0.000210968778, 0, -0.00395679474, 0)
ddnsfbfwewefe.Size = UDim2.new(0, 237, 0, 27)
ddnsfbfwewefe.Font = Enum.Font.SourceSans
ddnsfbfwewefe.Text = "by Lusquinha_067"
ddnsfbfwewefe.TextColor3 = Color3.fromRGB(255, 255, 255)
ddnsfbfwewefe.TextScaled = true
ddnsfbfwewefe.TextSize = 14.000
ddnsfbfwewefe.TextWrapped = true

Speed.Name = "Speed"
Speed.Parent = FlyFrame
Speed.BackgroundColor3 = Color3.fromRGB(63, 63, 63)
Speed.BorderColor3 = Color3.fromRGB(0, 0, 191)
Speed.BorderSizePixel = 0
Speed.Position = UDim2.new(0.445025861, 0, 0.402877688, 0)
Speed.Size = UDim2.new(0, 111, 0, 33)
Speed.Font = Enum.Font.SourceSans
Speed.PlaceholderColor3 = Color3.fromRGB(255, 255, 255)
Speed.Text = "50"
Speed.TextColor3 = Color3.fromRGB(255, 255, 255)
Speed.TextScaled = true
Speed.TextSize = 14.000
Speed.TextWrapped = true

Fly.Name = "Fly"
Fly.Parent = FlyFrame
Fly.BackgroundColor3 = Color3.fromRGB(0, 150, 191)
Fly.BorderSizePixel = 0
Fly.Position = UDim2.new(0.0759493634, 0, 0.705797076, 0)
Fly.Size = UDim2.new(0, 199, 0, 32)
Fly.Font = Enum.Font.SourceSans
Fly.Text = "Enable"
Fly.TextColor3 = Color3.fromRGB(255, 255, 255)
Fly.TextScaled = true
Fly.TextSize = 14.000
Fly.TextWrapped = true
Fly.MouseButton1Click:Connect(function()
	local HumanoidRP = game.Players.LocalPlayer.Character.HumanoidRootPart
	Fly.Visible = false
	Stat2.Text = "On"
	Stat2.TextColor3 = Color3.fromRGB(0, 255, 0)
	Unfly.Visible = true
	Flyon.Visible = true
	local BV = Instance.new("BodyVelocity",HumanoidRP)
	local BG = Instance.new("BodyGyro",HumanoidRP)
	BV.MaxForce = Vector3.new(math.huge,math.huge,math.huge)
	game:GetService('RunService').RenderStepped:connect(function()
	BG.MaxTorque = Vector3.new(math.huge,math.huge,math.huge)
	BG.D = 5000
	BG.P = 100000
	BG.CFrame = game.Workspace.CurrentCamera.CFrame
	end)
end)

Speeed.Name = "Speeed"
Speeed.Parent = FlyFrame
Speeed.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
Speeed.BorderSizePixel = 0
Speeed.Position = UDim2.new(0.0759493634, 0, 0.402877688, 0)
Speeed.Size = UDim2.new(0, 87, 0, 32)
Speeed.ZIndex = 0
Speeed.Font = Enum.Font.SourceSans
Speeed.Text = "Speed:"
Speeed.TextColor3 = Color3.fromRGB(255, 255, 255)
Speeed.TextScaled = true
Speeed.TextSize = 14.000
Speeed.TextWrapped = true

Stat.Name = "Stat"
Stat.Parent = FlyFrame
Stat.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
Stat.BorderSizePixel = 0
Stat.Position = UDim2.new(0.299983799, 0, 0.239817441, 0)
Stat.Size = UDim2.new(0, 85, 0, 15)
Stat.Font = Enum.Font.SourceSans
Stat.Text = "Status:"
Stat.TextColor3 = Color3.fromRGB(255, 255, 255)
Stat.TextScaled = true
Stat.TextSize = 14.000
Stat.TextWrapped = true

Stat2.Name = "Stat2"
Stat2.Parent = FlyFrame
Stat2.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
Stat2.BorderSizePixel = 0
Stat2.Position = UDim2.new(0.546535194, 0, 0.239817441, 0)
Stat2.Size = UDim2.new(0, 27, 0, 15)
Stat2.Font = Enum.Font.SourceSans
Stat2.Text = "Off"
Stat2.TextColor3 = Color3.fromRGB(255, 0, 0)
Stat2.TextScaled = true
Stat2.TextSize = 14.000
Stat2.TextWrapped = true

Unfly.Name = "Unfly"
Unfly.Parent = FlyFrame
Unfly.BackgroundColor3 = Color3.fromRGB(0, 150, 191)
Unfly.BorderSizePixel = 0
Unfly.Position = UDim2.new(0.0759493634, 0, 0.705797076, 0)
Unfly.Size = UDim2.new(0, 199, 0, 32)
Unfly.Visible = false
Unfly.Font = Enum.Font.SourceSans
Unfly.Text = "Disable"
Unfly.TextColor3 = Color3.fromRGB(255, 255, 255)
Unfly.TextScaled = true
Unfly.TextSize = 14.000
Unfly.TextWrapped = true
Unfly.MouseButton1Click:Connect(function()
	local HumanoidRP = game.Players.LocalPlayer.Character.HumanoidRootPart
	Fly.Visible = true
	Stat2.Text = "Off"
	Stat2.TextColor3 = Color3.fromRGB(255, 0, 0)
	wait()
	Unfly.Visible = false
	Flyon.Visible = false
	HumanoidRP:FindFirstChildOfClass("BodyVelocity"):Destroy()
	HumanoidRP:FindFirstChildOfClass("BodyGyro"):Destroy()
end)

Vfly.Name = "Vfly"
Vfly.Parent = Drag
Vfly.BackgroundColor3 = Color3.fromRGB(0, 150, 191)
Vfly.BorderSizePixel = 0
Vfly.Size = UDim2.new(0, 57, 0, 27)
Vfly.Font = Enum.Font.SourceSans
Vfly.Text = "Car fly"
Vfly.TextColor3 = Color3.fromRGB(255, 255, 255)
Vfly.TextScaled = true
Vfly.TextSize = 14.000
Vfly.TextWrapped = true

Close.Name = "Close"
Close.Parent = Drag
Close.BackgroundColor3 = Color3.fromRGB(0, 150, 191)
Close.BorderSizePixel = 0
Close.Position = UDim2.new(0.875, 0, 0, 0)
Close.Size = UDim2.new(0, 27, 0, 27)
Close.Font = Enum.Font.SourceSans
Close.Text = "X"
Close.TextColor3 = Color3.fromRGB(255, 255, 255)
Close.TextScaled = true
Close.TextSize = 14.000
Close.TextWrapped = true
Close.MouseButton1Click:Connect(function()
	Flymguiv2:Destroy()
end)

Minimize.Name = "Minimize"
Minimize.Parent = Drag
Minimize.BackgroundColor3 = Color3.fromRGB(0, 150, 191)
Minimize.BorderSizePixel = 0
Minimize.Position = UDim2.new(0.75, 0, 0, 0)
Minimize.Size = UDim2.new(0, 27, 0, 27)
Minimize.Font = Enum.Font.SourceSans
Minimize.Text = "-"
Minimize.TextColor3 = Color3.fromRGB(255, 255, 255)
Minimize.TextScaled = true
Minimize.TextSize = 14.000
Minimize.TextWrapped = true
function Mini()
	if Minimize.Text == "-" then
		Minimize.Text = "+"
		FlyFrame.Visible = false
	elseif Minimize.Text == "+" then
		Minimize.Text = "-"
		FlyFrame.Visible = true
	end
end
Minimize.MouseButton1Click:Connect(Mini)

Flyon.Name = "Fly on"
Flyon.Parent = Flymguiv2
Flyon.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Flyon.BorderSizePixel = 0
Flyon.Position = UDim2.new(0.117647067, 0, 0.550284624, 0)
Flyon.Size = UDim2.new(0.148000002, 0, 0.314999998, 0)
Flyon.Visible = false
Flyon.Active = true
Flyon.Draggable = true

W.Name = "W"
W.Parent = Flyon
W.BackgroundColor3 = Color3.fromRGB(0, 150, 191)
W.BorderSizePixel = 0
W.Position = UDim2.new(0.134719521, 0, 0.0152013302, 0)
W.Size = UDim2.new(0.708999991, 0, 0.499000013, 0)
W.Font = Enum.Font.SourceSans
W.Text = "^"
W.TextColor3 = Color3.fromRGB(255, 255, 255)
W.TextScaled = true
W.TextSize = 14.000
W.TextWrapped = true
W.TouchLongPress:Connect(function()
	local HumanoidRP = game.Players.LocalPlayer.Character.HumanoidRootPart
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * 0
end)

W.MouseButton1Click:Connect(function()
	local HumanoidRP = game.Players.LocalPlayer.Character.HumanoidRootPart
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * 0
end)

S.Name = "S"
S.Parent = Flyon
S.BackgroundColor3 = Color3.fromRGB(0, 150, 191)
S.BorderSizePixel = 0
S.Position = UDim2.new(0.134000003, 0, 0.479999989, 0)
S.Rotation = 180.000
S.Size = UDim2.new(0.708999991, 0, 0.499000013, 0)
S.Font = Enum.Font.SourceSans
S.Text = "^"
S.TextColor3 = Color3.fromRGB(255, 255, 255)
S.TextScaled = true
S.TextSize = 14.000
S.TextWrapped = true
S.TouchLongPress:Connect(function()
	local HumanoidRP = game.Players.LocalPlayer.Character.HumanoidRootPart
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * 0
end)

S.MouseButton1Click:Connect(function()
	local HumanoidRP = game.Players.LocalPlayer.Character.HumanoidRootPart
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * -Speed.Text
	wait(.1)
	HumanoidRP.BodyVelocity.Velocity = game.Workspace.CurrentCamera.CFrame.LookVector * 0
end)
    end
})

CarTab:AddParagraph({"Note", "By activating this, you can fly with your car"})

-- Spam Cars Section
local SpamCarSection = CarTab:AddSection({"Spam Car"})

local carList = {
    "SchoolBus", "SmartCar", "FarmTruck", "Cadillac", "Excavator",
    "Jeep", "NascarTruck", "TowTruck", "Snowplow", "MilitaryTruck",
    "Tank", "Limo", "FireTruck"
}

local spamCarsActive = false

local function spawnCar(carName)
    local args = {
        [1] = "PickingCar",
        [2] = carName
    }
    game:GetService("ReplicatedStorage"):WaitForChild("RE"):WaitForChild("1Ca1r"):FireServer(unpack(args))
end

CarTab:AddToggle({
    Name = "Spam Cars",
    Default = false,
    Callback = function(state)
        spamCarsActive = state
        if spamCarsActive then
            task.spawn(function()
                while spamCarsActive do
                    for _, carName in ipairs(carList) do
                        if not spamCarsActive then break end
                        spawnCar(carName)
                        wait(0.4)
                    end
                end
            end)
        end
    end
})

CarTab:AddParagraph({"Information:", "Spam multiple cars"})



-- Global variables
local pl = game.Players.LocalPlayer
local players = {}

-- Function to update the player list
local function updatePlayerList()
    players = {}
    for _, player in pairs(game.Players:GetPlayers()) do
        table.insert(players, player.Name)
    end
    return players
end

-- Initializes the player list
updatePlayerList()

-- Child Tab
local ChildTab = Window:MakeTab({"Child", "baby"})

local Section = ChildTab:AddSection({
    Name = "Child"
})

local chasingplayer = nil
local playerChild = ChildTab:AddDropdown({
    Name = "Select a player to chase",
    Options = players,
    Default = "",
    Callback = function(selected)
        if game.Players:FindFirstChild(selected) then
            chasingplayer = selected
        else
            chasingplayer = nil
        end
    end
})

ChildTab:AddButton({
    Name = "Update Player List",
    Callback = function()
        local updatedPlayers = updatePlayerList()
        if playerChild and updatedPlayers then
            pcall(function()
                playerChild:Refresh(updatedPlayers)
            end)
            if chasingplayer and not game.Players:FindFirstChild(chasingplayer) then
                chasingplayer = nil
                pcall(function()
                    playerChild:Set("")
                end)
            end
        end
    end
})

-- Player join/leave events
game.Players.PlayerAdded:Connect(function()
    task.wait(0.1)
    local updatedPlayers = updatePlayerList()
    if playerChild and updatedPlayers then
        pcall(function()
            playerChild:Refresh(updatedPlayers)
        end)
    end
end)

game.Players.PlayerRemoving:Connect(function(player)
    task.wait(0.1)
    local updatedPlayers = updatePlayerList()
    if playerChild and updatedPlayers then
        pcall(function()
            playerChild:Refresh(updatedPlayers)
        end)
        if chasingplayer == player.Name then
            chasingplayer = nil
            pcall(function()
                playerChild:Set("")
            end)
        end
    end
end)

ChildTab:AddButton({
    Name = "Send Child",
    Callback = function()
        if not chasingplayer then
            warn("No player selected!")
            return
        end
        if not workspace:FindFirstChild(pl.Name) or not workspace[pl.Name]:FindFirstChild("FollowCharacter") then
            local args = {
                [1] = "CharacterFollowSpawnPlayer",
                [2] = "BabyBoy"
            }
            local success, err = pcall(function()
                game:GetService("ReplicatedStorage").RE:FindFirstChild("1Bab1yFollo1w"):FireServer(unpack(args))
            end)
            if not success then
                warn("Error sending child: " .. err)
            end
        end
        
        task.wait(0.2)
        
        if workspace:FindFirstChild(pl.Name) then
            for _, v in pairs(workspace[pl.Name]:GetChildren()) do
                if v:IsA("BasePart") then
                    v.CanCollide = true
                end
            end
        end

        local target = chasingplayer
        if workspace:FindFirstChild(target) and workspace:FindFirstChild(pl.Name) and workspace[pl.Name]:FindFirstChild("FollowCharacter") then
            workspace[pl.Name].FollowCharacter.Parent = workspace[target]

            if rawget(getgenv(), "RunService") then
                return
            end

            getgenv().RunService = game:GetService("RunService").Heartbeat:Connect(function()
                local followCharacter = workspace[target]:FindFirstChild("FollowCharacter")
                if followCharacter and followCharacter:FindFirstChild("Torso") and followCharacter.Torso:FindFirstChild("BodyPosition") then
                    local humanoidRootPart = workspace[target]:FindFirstChild("HumanoidRootPart")
                    if humanoidRootPart then
                        followCharacter.Torso.BodyPosition.Position = humanoidRootPart.Position - (humanoidRootPart.CFrame.LookVector * 3)
                        followCharacter.Torso.BodyGyro.CFrame = humanoidRootPart.CFrame
                    end
                end
            end)
        end
    end
})

ChildTab:AddButton({
    Name = "Return Child",
    Callback = function()
        if rawget(getgenv(), "RunService") then
            getgenv().RunService:Disconnect()
            getgenv().RunService = nil
        end

        local args = { [1] = "DeleteFollowCharacter" }
        local success, err = pcall(function()
            game:GetService("ReplicatedStorage").RE:FindFirstChild("1Bab1yFollo1w"):FireServer(unpack(args))
        end)
        if not success then
            warn("Error returning child: " .. err)
        end

        local args1 = { [1] = "CharacterFollowSpawnPlayer", [2] = "BabyBoy" }
        success, err = pcall(function()
            game:GetService("ReplicatedStorage").RE:FindFirstChild("1Bab1yFollo1w"):FireServer(unpack(args1))
        end)
        if not success then
            warn("Error spawning child: " .. err)
        end
    end
})

ChildTab:AddToggle({
    Name = "Spectate Player",
    Default = false,
    Callback = function(Value)
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local LocalPlayer = Players.LocalPlayer
        local Camera = workspace.CurrentCamera

        if Value then
            if not chasingplayer then
                warn("No player selected to spectate!")
                return false
            end

            if not rawget(getgenv(), "CameraConnection") then
                getgenv().CameraConnection = RunService.Heartbeat:Connect(function()
                    local targetPlayer = Players:FindFirstChild(chasingplayer)
                    if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("Humanoid") then
                        Camera.CameraSubject = targetPlayer.Character.Humanoid
                    else
                        if rawget(getgenv(), "CameraConnection") then
                            getgenv().CameraConnection:Disconnect()
                            getgenv().CameraConnection = nil
                        end
                        Camera.CameraSubject = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") or nil
                    end
                end)
            end
        else
            if rawget(getgenv(), "CameraConnection") then
                getgenv().CameraConnection:Disconnect()
                getgenv().CameraConnection = nil
            end
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                Camera.CameraSubject = LocalPlayer.Character.Humanoid
            end
        end
    end
})

ChildTab:AddParagraph({
    Title = "FE",
    Content = "FE Features"
})

-- Local Player Tab
local LocalPlayerTab = Window:MakeTab({"Local Player", "user"})

local Section = LocalPlayerTab:AddSection({
    Name = "Speed, Gravity and Jump"
})

LocalPlayerTab:AddTextBox({
    Name = "Player Speed",
    PlaceholderText = "Enter speed",
    Callback = function(value)
        local speed = tonumber(value)
        if speed and pl.Character and pl.Character:FindFirstChild("Humanoid") then
            pl.Character.Humanoid.WalkSpeed = speed
        else
            warn("Invalid speed or character not found!")
        end
    end
})

LocalPlayerTab:AddButton({
    Name = "Reset speed",
    Callback = function()
        if pl.Character and pl.Character:FindFirstChild("Humanoid") then
            pl.Character.Humanoid.WalkSpeed = 16
        end
    end
})

LocalPlayerTab:AddTextBox({
    Name = "Jump Height",
    PlaceholderText = "Enter jump height",
    Callback = function(value)
        local jumpHeight = tonumber(value)
        if jumpHeight and pl.Character and pl.Character:FindFirstChild("Humanoid") then
            pl.Character.Humanoid.JumpPower = jumpHeight
        else
            warn("Invalid jump height or character not found!")
        end
    end
})

LocalPlayerTab:AddButton({
    Name = "Reset Jump",
    Callback = function()
        if pl.Character and pl.Character:FindFirstChild("Humanoid") then
            pl.Character.Humanoid.JumpPower = 50
        end
    end
})

LocalPlayerTab:AddTextBox({
    Name = "Gravity",
    PlaceholderText = "Enter gravity",
    Callback = function(value)
        local gravity = tonumber(value)
        if gravity then
            workspace.Gravity = gravity
        else
            warn("Invalid gravity!")
        end
    end
})

LocalPlayerTab:AddButton({
    Name = "Reset Gravity",
    Callback = function()
        workspace.Gravity = 196.2
    end
})

Section = LocalPlayerTab:AddSection({
    Name = "Spam Chat"
})

local TextSave
local tcs = game:GetService("TextChatService")
local chat = tcs.ChatInputBarConfiguration and tcs.ChatInputBarConfiguration.TargetTextChannel

function sendchat(msg)
    if not msg or msg == "" then return end
    if tcs.ChatVersion == Enum.ChatVersion.LegacyChatService then
        local success, err = pcall(function()
            game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents").SayMessageRequest:FireServer(msg, "All")
        end)
        if not success then
            warn("Error sending chat: " .. err)
        end
    elseif chat then
        local success, err = pcall(function()
            chat:SendAsync(msg)
        end)
        if not success then
            warn("Error sending chat: " .. err)
        end
    end
end

LocalPlayerTab:AddTextBox({
    Name = "Enter text",
    PlaceholderText = "Enter message",
    Callback = function(text)
        TextSave = text
    end
})

LocalPlayerTab:AddButton({
    Name = "Send Chat",
    Callback = function()
        sendchat(TextSave)
    end
})

getgenv().ChaosHubSendDelay = 1

LocalPlayerTab:AddSlider({
    Name = "Spam Delay",
    Min = 0.4,
    Max = 10,
    Default = 1,
    Increment = 0.1,
    Callback = function(Value)
        getgenv().ChaosHubSendDelay = Value
    end
})

LocalPlayerTab:AddToggle({
    Name = "Spam Chat",
    Default = false,
    Flag = "Text Spawning",
    Callback = function(Value)
        getgenv().ChaosHubSpawnText = Value
        while getgenv().ChaosHubSpawnText do
            sendchat(TextSave)
            task.wait(getgenv().ChaosHubSendDelay)
        end
    end
})

LocalPlayerTab:AddButton({
    Name = "Spam chat Hacked By Mafia",
    Callback = function()
        if game:GetService("TextChatService").ChatVersion == Enum.ChatVersion.TextChatService then 
            game:GetService("TextChatService").TextChannels.RBXGeneral:SendAsync("hi\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\rServer: Hacked by Mafia Hub")
        else 
            print("Nothing")
    end
end
})

LocalPlayerTab:AddButton({
    Name = "Clear Chat",
    Callback = function()
        if game:GetService("TextChatService").ChatVersion == Enum.ChatVersion.TextChatService then 
            game:GetService("TextChatService").TextChannels.RBXGeneral:SendAsync("hi\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\rServer: Chat Cleared")
        else 
            print("Nothing")
    end
end
})

Section = LocalPlayerTab:AddSection({
    Name = "Headsit"
})

local selectedHeadSit = nil
local headSitConnection = nil

local headSitDropdown = LocalPlayerTab:AddDropdown({
    Name = "Select Player",
    Default = "",
    Options = players,
    Callback = function(Value)
        selectedHeadSit = Value
    end
})

LocalPlayerTab:AddToggle({
    Name = "Head Sit (Piggyback)",
    Default = false,
    Callback = function(bool)
        local player = game.Players.LocalPlayer
        local character = player.Character or player.CharacterAdded:Wait()
        local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
        local humanoid = character:WaitForChild("Humanoid")

        if not selectedHeadSit or selectedHeadSit == "" then
            warn("No player selected for Head Sit!")
            return false
        end

        local selectedPlayer = game.Players:FindFirstChild(selectedHeadSit)

        if bool then
            if selectedPlayer and selectedPlayer.Character then
                humanoid.Sit = true

                if headSitConnection then
                    headSitConnection:Disconnect()
                end

                headSitConnection = game:GetService("RunService").Heartbeat:Connect(function()
                    if selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("Head") and humanoid.Sit then
                        local targetHead = selectedPlayer.Character.Head
                        humanoidRootPart.CFrame = targetHead.CFrame * CFrame.Angles(0, 0, 0) * CFrame.new(0, 1.6, 0.4)
                    else
                        if headSitConnection then
                            headSitConnection:Disconnect()
                            headSitConnection = nil
                            humanoid.Sit = false
                        end
                    end
                end)
            else
                warn("Selected player not found or has no Character!")
                return false
            end
        else
            if headSitConnection then
                headSitConnection:Disconnect()
                headSitConnection = nil
            end
            humanoid.Sit = false
        end
    end
})

LocalPlayerTab:AddButton({
    Name = "Refresh list",
    Callback = function()
        local updatedPlayers = updatePlayerList()
        if headSitDropdown and updatedPlayers then
            pcall(function()
                headSitDropdown:Refresh(updatedPlayers)
            end)
            if selectedHeadSit and not game.Players:FindFirstChild(selectedHeadSit) then
                selectedHeadSit = nil
                pcall(function()
                    headSitDropdown:Set("")
                end)
            end
        end
    end
})

local Tab = Window:MakeTab({"Teleports", "tp"}) -- Icon name: 'portal' in lowercase for teleport

-- Teleport Buttons
local teleportButtons = {
    {"To the Backstage", CFrame.new(192, 4, 272)},
    {"To the City Center", CFrame.new(136, 4, 117)},
    {"To the Crime Area", CFrame.new(-119, -28, 235)},
    {"To the Deserted House", CFrame.new(986, 4, 63)},
    {"To the Agency Portal", CFrame.new(672, 4, -296)},
    {"To the Hideout", CFrame.new(505, -75, 143)},
    {"To the School", CFrame.new(-312, 4, 211)},
    {"To the Brook Cafe", CFrame.new(161, 8, 52)},
    {"To the Starting Point", CFrame.new(-26, 4, -23)},
    {"To the Main Arch", CFrame.new(-589, 141, -59)},
    {"To the Hospital", CFrame.new(-309, 4, 71)},
    {"To the Agency Base", CFrame.new(179, 4, -464)},
    {"To the Workshop's Hidden Room", CFrame.new(0, 4, -495)},
    {"To Secret Room 2", CFrame.new(-343, 4, -613)},
    {"To the Isolated Island", CFrame.new(-1925, 23, 127)},
    {"To the Hotel Square", CFrame.new(182, 4, 150)},
    {"Climb Mountain 1", CFrame.new(-670, 251, 765)},
    {"To the Main Bank", CFrame.new(2.28, 4.65, 254.58)},
    {"To the Clothing Store", CFrame.new(-46.15, 4.65, 253.20)},
    {"To the Refuge", CFrame.new(-88.48, 22.05, 262.34)},
    {"To the Dental Clinic", CFrame.new(-53.58, 22.15, 265.61)},
    {"To the Cafeteria", CFrame.new(-97.12, 4.65, 254.99)}
}

for _, btn in ipairs(teleportButtons) do
    Tab:AddButton({
        btn[1],
        function()
            game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = btn[2]
        end
    })
end


local ToolsTab = Window:MakeTab({"Items", "backpack"})

-- Color table
local colorsTable = {
    {Name = "Red", Color = Color3.fromRGB(255, 0, 0)},
    {Name = "Orange", Color = Color3.fromRGB(255, 165, 0)},
    {Name = "Yellow", Color = Color3.fromRGB(255, 255, 0)},
    {Name = "Green", Color = Color3.fromRGB(0, 255, 0)},
    {Name = "Cyan", Color = Color3.fromRGB(0, 255, 255)},
    {Name = "Blue", Color = Color3.fromRGB(0, 0, 255)},
    {Name = "Purple", Color = Color3.fromRGB(128, 0, 128)},
    {Name = "Black", Color = Color3.fromRGB(0, 0, 0)}
}

-- Button to color the map
ToolsTab:AddButton({
    Name = "Color Map Floor [Very OP]",
    Callback = function()
      local toolselected = "PaintRoller"
local dupeamot = 100
local picktoolremote = game:GetService("ReplicatedStorage").RE:FindFirstChild("1Too1l")
local cleartoolremote = game:GetService("ReplicatedStorage").RE:FindFirstChild("1Clea1rTool1s")
local duping = true
local oldcf = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame


local GripPosTable = {}
for i = 1, 100 do
    if i == 1 then
        table.insert(GripPosTable, Vector3.new(0, 5, 0)) 
    else
        table.insert(GripPosTable, Vector3.new((i - 1) * 1.2, 5, 0)) 
    end
end

local toolCount = 0
for _, tool in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
    if tool:IsA("Tool") and tool.Name == toolselected then
        toolCount = toolCount + 1
    end
end
for _, tool in pairs(game.Players.LocalPlayer.Character:GetChildren()) do
    if tool:IsA("Tool") and tool.Name == toolselected then
        toolCount = toolCount + 1
    end
end

if toolCount >= dupeamot then
    -- Unequips and moves the tools to the defined positions
    for i, tool in pairs(game.Players.LocalPlayer.Character:GetChildren()) do
        if tool:IsA("Tool") and tool.Name == toolselected then
            tool.Parent = game.Players.LocalPlayer.Backpack
        end
    end
    for i, tool in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
        if tool:IsA("Tool") and tool.Name == toolselected then
            tool.Parent = game.Players.LocalPlayer.Character
            local gripPosIndex = math.min(i, #GripPosTable)
            local gripPos = GripPosTable[gripPosIndex]
            tool.GripPos = gripPos
        end
    end
else
    
    local args = {
        [1] = "ClearAllTools"
    }
    
    game:GetService("ReplicatedStorage"):WaitForChild("RE"):WaitForChild("1Clea1rTool1s"):FireServer(unpack(args))
    
    wait(0.2)
    
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Mafia Hub Dupe",
        Text = "Don't click on anything while the tools are being duped",
        Button1 = "Got it",
        Duration = 3
    })
    
    if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
        task.wait()
        game.Players.LocalPlayer.Character.Humanoid.Sit = false
    end
    
    wait(0.1)
    
    if game:GetService("Workspace"):FindFirstChild("Camera") then
        game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
    end
    
    for m = 1, 2 do
        task.wait()
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -490, 999999999.414, 0.974360406, -0.175734088, 0.14049761, -0.133441404, 0.0514053069, 0.989722729, -0.181150302, -0.983094692, 0.0266370922)
    end
    
    task.wait(0.2)
    game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
    wait(0.5)
    
    for aidj, afh in pairs(game:GetService("Players").LocalPlayer.Character:GetChildren()) do
        if not afh.Name == toolselected then
            if afh:IsA("Tool") then
                afh.Parent = game.Players.LocalPlayer.Backpack
            end
        end
    end
    
    for aiefhiewhwf, dvjbvj in pairs(game:GetService("Players").LocalPlayer.Backpack:GetChildren()) do
        if dvjbvj:IsA("Tool") then
            if not dvjbvj.Name == toolselected then
                dvjbvj:Destroy()
            end
        end
    end
    
    for ttjtjutjutjjtj, ddvdvdsvdfbrnytytmvdv in pairs(game:GetService("Players").LocalPlayer.Character:GetChildren()) do
        if ddvdvdsvdfbrnytytmvdv:IsA("Tool") then
            if not ddvdvdsvdfbrnytytmvdv.name == toolselected then
                ddvdvdsvdfbrnytytmvdv:Destroy()
            end
        end
    end
    
    for findin, toollel in pairs(game:GetService("Players").LocalPlayer.Character:GetChildren()) do
        if toollel:IsA("Tool") then
            if toollel.Name == toolselected then
                toollllfoun2 = true
                for basc, aijfw in pairs(toollel:GetDescendants()) do
                    if aijfw.Name == "Handle" then
                        aijfw.Name = "Hâ¥aâ¥nâ¥dâ¥lâ¥e"
                        toollel.Parent = game.Players.LocalPlayer.Backpack
                        toollel.Parent = game.Players.LocalPlayer.Character
                        tolllahhhh = toollel
                        task.wait()
                    end
                end
            else
                toollllfoun2 = false
            end
        end
    end
    
    for fiifi, toollll in pairs(game:GetService("Players").LocalPlayer.Backpack:GetChildren()) do
        if toollll:IsA("Tool") then
            if toollll.Name == toolselected then
                toollllfoun = true
                for nana, jjsjsj in pairs(toollll:GetDescendants()) do
                    if jjsjsj.Name == "Handle" then
                        toollll.Parent = game.Players.LocalPlayer.Character
                        wait()
                        jjsjsj.Name = "Hâ¥aâ¥nâ¥dâ¥lâ¥e"
                        toollll.Parent = game.Players.LocalPlayer.Backpack
                        toollll.Parent = game.Players.LocalPlayer.Character
                        toolllffel = toollll
                    end
                end
            else
                toollllfoun = false
            end
        end
    end
    
    if toollllfoun == true then
        if game.Players.LocalPlayer.Character:FindFirstChild(toolllffel) == nil then
            toollllfoun = false
        end
        repeat
            wait()
        until game.Players.LocalPlayer.Character:FindFirstChild(toolllffel) == nil
        toollllfoun = false
    end
    
    if toollllfoun2 == true then
        if game.Players.LocalPlayer.Character:FindFirstChild(tollllahhhh) == nil then
            toollllfoun2 = false
        end
        repeat
            wait()
        until game.Players.LocalPlayer.Character:FindFirstChild(tollllahhhh) == nil
        toollllfoun2 = false
    end
    
    wait(0.1)
    
    for m = 1, dupeamot do
        if duping == false then
            game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
            return
        end
        if game:GetService("Workspace"):FindFirstChild("Camera") then
            game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
        end
        if m <= dupeamot then
        elseif m == dupeamot or m >= dupeamot - 1 then
        end
        local args = {
            [1] = "PickingTools",
            [2] = toolselected
        }
        picktoolremote:InvokeServer(unpack(args))
        game:GetService("Players").LocalPlayer.Backpack:WaitForChild(toolselected).Parent = game.Players.LocalPlayer.Character
        if duping == false then
            game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
            return
        end
        wait()
        game:GetService("Players").LocalPlayer.Character[toolselected]:FindFirstChild("Handle").Name = "Hâ¥aâ¥nâ¥dâ¥lâ¥e"
        game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolselected).Parent = game.Players.LocalPlayer.Backpack
        game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(toolselected).Parent = game.Players.LocalPlayer.Character
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Mafia Hub Tool",
            Text = "Tool Duped: " .. m .. " / " .. dupeamot,
            Duration = 1
        })
        repeat
            if game:GetService("Workspace"):FindFirstChild("Camera") then
                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
            end
            task.wait()
        until game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolselected) == nil
    end
    
    game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
    repeat
        wait()
    until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") == nil
    repeat
        wait()
    until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = oldcf
    
    for z, x in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
        if x.Name == toolselected then
            toolamouth = z
        end
    end
    
    wait()
    duping = false
    wait(0.1)
    
    for i, tool in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
        if tool:IsA("Tool") then
            tool.Parent = game.Players.LocalPlayer.Character
            local gripPosIndex = math.min(i, #GripPosTable)
            local gripPos = GripPosTable[gripPosIndex]
            if tool:IsDescendantOf(game.Players.LocalPlayer.Character) then
                tool.GripPos = gripPos
            else
                warn("Tool", tool.Name, "is not in character")
            end
        end
    end
    
    wait(1)
    
    function EquipEverything()
        
        local player = game:GetService("Players").LocalPlayer
        
        
        local function changeAnimation(tool)  
            if tool:FindFirstChild("CycleNextAnimation") then  
                tool.CycleNextAnimation:FireServer()  
            end  
        end
        
        
        for _, tool in ipairs(player.Backpack:GetChildren()) do  
            if tool:IsA("Tool") and tool.Name == "PaintRoller" then  
                changeAnimation(tool)  
            end  
        end
        
        
        local character = player.Character or player.CharacterAdded:Wait()  
        for _, tool in ipairs(character:GetChildren()) do  
            if tool:IsA("Tool") and tool.Name == "PaintRoller" then  
                changeAnimation(tool)  
            end  
        end
        
    end
    
    EquipEverything()
    wait(1)
    EquipEverything()
    wait(1)
    EquipEverything()
    
    function startSpin()
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local player = Players.LocalPlayer
        local character = player.Character or player.CharacterAdded:Wait()
        local rootPart = character:WaitForChild("HumanoidRootPart")
        
        task.wait(1)  
        
        local spinSpeed = math.rad(1750) 
  
        RunService.RenderStepped:Connect(function(dt)  
            rootPart.CFrame = rootPart.CFrame * CFrame.Angles(0, spinSpeed * dt, 0)  
        end)
        
    end
    
    startSpin()
end
    end
})

ToolsTab:AddButton({
    Name = "Color Map Sky [Very OP]",
    Callback = function()
       local toolselected = "PaintRoller"
local dupeamot = 100
local picktoolremote = game:GetService("ReplicatedStorage").RE:FindFirstChild("1Too1l")
local cleartoolremote = game:GetService("ReplicatedStorage").RE:FindFirstChild("1Clea1rTool1s")
local duping = true
local oldcf = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame


local GripPosTable = {}
for i = 1, 100 do
    if i == 1 then
        table.insert(GripPosTable, Vector3.new(2, 50, -50)) 
    else
        table.insert(GripPosTable, Vector3.new((i - 1) * 2, 50, -50)) 
    end
end

local toolCount = 0
for _, tool in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
    if tool:IsA("Tool") and tool.Name == toolselected then
        toolCount = toolCount + 1
    end
end
for _, tool in pairs(game.Players.LocalPlayer.Character:GetChildren()) do
    if tool:IsA("Tool") and tool.Name == toolselected then
        toolCount = toolCount + 1
    end
end

if toolCount >= dupeamot then
    -- Unequips and moves the tools to the defined positions
    for i, tool in pairs(game.Players.LocalPlayer.Character:GetChildren()) do
        if tool:IsA("Tool") and tool.Name == toolselected then
            tool.Parent = game.Players.LocalPlayer.Backpack
        end
    end
    for i, tool in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
        if tool:IsA("Tool") and tool.Name == toolselected then
            tool.Parent = game.Players.LocalPlayer.Character
            local gripPosIndex = math.min(i, #GripPosTable)
            local gripPos = GripPosTable[gripPosIndex]
            tool.GripPos = gripPos
        end
    end
else
    
    local args = {
        [1] = "ClearAllTools"
    }
    
    game:GetService("ReplicatedStorage"):WaitForChild("RE"):WaitForChild("1Clea1rTool1s"):FireServer(unpack(args))
    
    wait(0.2)
    
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Mafia Hub Dupe",
        Text = "Don't click on anything while the tools are being duped",
        Button1 = "Got it",
        Duration = 3
    })
    
    if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
        task.wait()
        game.Players.LocalPlayer.Character.Humanoid.Sit = false
    end
    
    wait(0.1)
    
    if game:GetService("Workspace"):FindFirstChild("Camera") then
        game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
    end
    
    for m = 1, 2 do
        task.wait()
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -490, 999999999.414, 0.974360406, -0.175734088, 0.14049761, -0.133441404, 0.0514053069, 0.989722729, -0.181150302, -0.983094692, 0.0266370922)
    end
    
    task.wait(0.2)
    game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
    wait(0.5)
    
    for aidj, afh in pairs(game:GetService("Players").LocalPlayer.Character:GetChildren()) do
        if not afh.Name == toolselected then
            if afh:IsA("Tool") then
                afh.Parent = game.Players.LocalPlayer.Backpack
            end
        end
    end
    
    for aiefhiewhwf, dvjbvj in pairs(game:GetService("Players").LocalPlayer.Backpack:GetChildren()) do
        if dvjbvj:IsA("Tool") then
            if not dvjbvj.Name == toolselected then
                dvjbvj:Destroy()
            end
        end
    end
    
    for ttjtjutjutjjtj, ddvdvdsvdfbrnytytmvdv in pairs(game:GetService("Players").LocalPlayer.Character:GetChildren()) do
        if ddvdvdsvdfbrnytytmvdv:IsA("Tool") then
            if not ddvdvdsvdfbrnytytmvdv.name == toolselected then
                ddvdvdsvdfbrnytytmvdv:Destroy()
            end
        end
    end
    
    for findin, toollel in pairs(game:GetService("Players").LocalPlayer.Character:GetChildren()) do
        if toollel:IsA("Tool") then
            if toollel.Name == toolselected then
                toollllfoun2 = true
                for basc, aijfw in pairs(toollel:GetDescendants()) do
                    if aijfw.Name == "Handle" then
                        aijfw.Name = "Hâ¥aâ¥nâ¥dâ¥lâ¥e"
                        toollel.Parent = game.Players.LocalPlayer.Backpack
                        toollel.Parent = game.Players.LocalPlayer.Character
                        tolllahhhh = toollel
                        task.wait()
                    end
                end
            else
                toollllfoun2 = false
            end
        end
    end
    
    for fiifi, toollll in pairs(game:GetService("Players").LocalPlayer.Backpack:GetChildren()) do
        if toollll:IsA("Tool") then
            if toollll.Name == toolselected then
                toollllfoun = true
                for nana, jjsjsj in pairs(toollll:GetDescendants()) do
                    if jjsjsj.Name == "Handle" then
                        toollll.Parent = game.Players.LocalPlayer.Character
                        wait()
                        jjsjsj.Name = "Hâ¥aâ¥nâ¥dâ¥lâ¥e"
                        toollll.Parent = game.Players.LocalPlayer.Backpack
                        toollll.Parent = game.Players.LocalPlayer.Character
                        toolllffel = toollll
                    end
                end
            else
                toollllfoun = false
            end
        end
    end
    
    if toollllfoun == true then
        if game.Players.LocalPlayer.Character:FindFirstChild(toolllffel) == nil then
            toollllfoun = false
        end
        repeat
            wait()
        until game.Players.LocalPlayer.Character:FindFirstChild(toolllffel) == nil
        toollllfoun = false
    end
    
    if toollllfoun2 == true then
        if game.Players.LocalPlayer.Character:FindFirstChild(tollllahhhh) == nil then
            toollllfoun2 = false
        end
        repeat
            wait()
        until game.Players.LocalPlayer.Character:FindFirstChild(tollllahhhh) == nil
        toollllfoun2 = false
    end
    
    wait(0.1)
    
    for m = 1, dupeamot do
        if duping == false then
            game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
            return
        end
        if game:GetService("Workspace"):FindFirstChild("Camera") then
            game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
        end
        if m <= dupeamot then
        elseif m == dupeamot or m >= dupeamot - 1 then
        end
        local args = {
            [1] = "PickingTools",
            [2] = toolselected
        }
        picktoolremote:InvokeServer(unpack(args))
        game:GetService("Players").LocalPlayer.Backpack:WaitForChild(toolselected).Parent = game.Players.LocalPlayer.Character
        if duping == false then
            game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
            return
        end
        wait()
        game:GetService("Players").LocalPlayer.Character[toolselected]:FindFirstChild("Handle").Name = "Hâ¥aâ¥nâ¥dâ¥lâ¥e"
        game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolselected).Parent = game.Players.LocalPlayer.Backpack
        game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(toolselected).Parent = game.Players.LocalPlayer.Character
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Mafia Hub Tool",
            Text = "Tool Duped: " .. m .. " / " .. dupeamot,
            Duration = 1
        })
        repeat
            if game:GetService("Workspace"):FindFirstChild("Camera") then
                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
            end
            task.wait()
        until game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolselected) == nil
    end
    
    game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
    repeat
        wait()
    until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") == nil
    repeat
        wait()
    until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = oldcf
    
    for z, x in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
        if x.Name == toolselected then
            toolamouth = z
        end
    end
    
    wait()
    duping = false
    wait(0.1)
    
    for i, tool in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
        if tool:IsA("Tool") then
            tool.Parent = game.Players.LocalPlayer.Character
            local gripPosIndex = math.min(i, #GripPosTable)
            local gripPos = GripPosTable[gripPosIndex]
            if tool:IsDescendantOf(game.Players.LocalPlayer.Character) then
                tool.GripPos = gripPos
            else
                warn("Tool", tool.Name, "is not in character")
            end
        end
    end
    
    wait(1)
    
    function EquipEverything()
        
        local player = game:GetService("Players").LocalPlayer
        
        
        local function changeAnimation(tool)  
            if tool:FindFirstChild("CycleNextAnimation") then  
                tool.CycleNextAnimation:FireServer()  
            end  
        end
        
        
        for _, tool in ipairs(player.Backpack:GetChildren()) do  
            if tool:IsA("Tool") and tool.Name == "PaintRoller" then  
                changeAnimation(tool)  
            end  
        end
        
        
        local character = player.Character or player.CharacterAdded:Wait()  
        for _, tool in ipairs(character:GetChildren()) do  
            if tool:IsA("Tool") and tool.Name == "PaintRoller" then  
                changeAnimation(tool)  
            end  
        end
        
    end
    
    EquipEverything()
    wait(1)
    EquipEverything()
    wait(1)
    EquipEverything()
    
    function startSpin()
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local player = Players.LocalPlayer
        local character = player.Character or player.CharacterAdded:Wait()
        local rootPart = character:WaitForChild("HumanoidRootPart")
        
        task.wait(1)  
        
        local spinSpeed = math.rad(1750) 
  
        RunService.RenderStepped:Connect(function(dt)  
            rootPart.CFrame = rootPart.CFrame * CFrame.Angles(0, spinSpeed * dt, 0)  
        end)
    
    
    end
    
    startSpin() end
end
})
-- Variable to store the selected color
local selectedColor = colorsTable[1].Color

-- Function to apply the selected color
local function applySelectedColor()
    local LocalPlayer = game:GetService("Players").LocalPlayer
    local backpack = LocalPlayer.Backpack
    local character = LocalPlayer.Character
    local args = {selectedColor}

    local function changeToolColor(tool)
        if tool:IsA("Tool") and tool.Name == "PaintRoller" then
            local SetColor = tool:FindFirstChild("SetColor", true)
            if SetColor then
                SetColor:FireServer(unpack(args))
            end
        end
    end

    for _, tool in ipairs(backpack:GetChildren()) do
        changeToolColor(tool)
    end
    for _, tool in ipairs(character:GetChildren()) do
        changeToolColor(tool)
    end
end

-- Function to equip and unequip tools
local function equipAndUnequipTools(callback)
    local LocalPlayer = game:GetService("Players").LocalPlayer
    local backpack = LocalPlayer.Backpack
    local character = LocalPlayer.Character

    local function unequipTools()
        for _, tool in ipairs(character:GetChildren()) do
            if tool:IsA("Tool") and tool.Name == "PaintRoller" then
                tool.Parent = backpack
            end
        end
    end

    local function equipTools()
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.Name == "PaintRoller" then
                tool.Parent = character
            end
        end
    end

    unequipTools()
    wait(0.7)
    if callback then callback() end
    wait(0.7)
    equipTools()
end

-- Dropdown to select the color
ToolsTab:AddDropdown({
    Name = "Select Color",
    Description = "Choose a color to apply",
    Options = (function()
        local colorNames = {}
        for _, color in ipairs(colorsTable) do
            table.insert(colorNames, color.Name)
        end
        return colorNames
    end)(),
    Default = colorsTable[1].Name,
    Callback = function(selected)
        for _, color in ipairs(colorsTable) do
            if color.Name == selected then
                selectedColor = color.Color
                equipAndUnequipTools(applySelectedColor)
                break
            end
        end
    end
})

-- Function to apply RGB cycle
local function applyRGBCycle()
    local LocalPlayer = game:GetService("Players").LocalPlayer
    local backpack = LocalPlayer.Backpack
    local character = LocalPlayer.Character
    local toolIndex = 0
    local totalColors = #colorsTable

    local function changeToolColor(tool, color)
        if tool:IsA("Tool") and tool.Name == "PaintRoller" then
            local SetColor = tool:FindFirstChild("SetColor", true)
            if SetColor then
                SetColor:FireServer(color)
            end
        end
    end

    for _, tool in ipairs(backpack:GetChildren()) do
        if tool.Name == "PaintRoller" then
            toolIndex = toolIndex + 1
            local color = colorsTable[(toolIndex - 1) % totalColors + 1].Color
            changeToolColor(tool, color)
        end
    end
    for _, tool in ipairs(character:GetChildren()) do
        if tool.Name == "PaintRoller" then
            toolIndex = toolIndex + 1
            local color = colorsTable[(toolIndex - 1) % totalColors + 1].Color
            changeToolColor(tool, color)
        end
    end
end

-- Button to apply color cycle
ToolsTab:AddButton({
    Name = "Rainbow",
    Callback = function()
        equipAndUnequipTools(applyRGBCycle)
    end
})

-- Color combinations
local colorCombinations = {}
for i, color1 in ipairs(colorsTable) do
    for j, color2 in ipairs(colorsTable) do
        if i ~= j then
            table.insert(colorCombinations, {Name = color1.Name .. " and " .. color2.Name, Colors = {color1.Color, color2.Color}})
        end
    end
end

-- Dropdown for color combinations
ToolsTab:AddDropdown({
    Name = "Select Color Combination",
    Description = "Choose a color combination",
    Options = (function()
        local combinationNames = {}
        for _, combination in ipairs(colorCombinations) do
            table.insert(combinationNames, combination.Name)
        end
        return combinationNames
    end)(),
    Default = colorCombinations[1].Name,
    Callback = function(selected)
        for _, combination in ipairs(colorCombinations) do
            if combination.Name == selected then
                local function applyDoubleColor()
                    local LocalPlayer = game:GetService("Players").LocalPlayer
                    local backpack = LocalPlayer.Backpack
                    local character = LocalPlayer.Character
                    local toolIndex = 0
                    local colors = combination.Colors

                    local function changeToolColor(tool, color)
                        if tool:IsA("Tool") and tool.Name == "PaintRoller" then
                            local SetColor = tool:FindFirstChild("SetColor", true)
                            if SetColor then
                                SetColor:FireServer(color)
                            end
                        end
                    end

                    for _, tool in ipairs(backpack:GetChildren()) do
                        if tool.Name == "PaintRoller" then
                            toolIndex = toolIndex + 1
                            local color = colors[(toolIndex - 1) % 2 + 1]
                            changeToolColor(tool, color)
                        end
                    end
                    for _, tool in ipairs(character:GetChildren()) do
                        if tool.Name == "PaintRoller" then
                            toolIndex = toolIndex + 1
                            local color = colors[(toolIndex - 1) % 2 + 1]
                            changeToolColor(tool, color)
                        end
                    end
                end
                equipAndUnequipTools(applyDoubleColor)
                break
            end
        end
    end
})

-- References to remotes
local cleartoolremote = game:GetService("ReplicatedStorage").RE:FindFirstChild("1Clea1rTool1s")
local picktoolremote = game:GetService("ReplicatedStorage").RE:FindFirstChild("1Too1l")

-- Item control section
local Section = ToolsTab:AddSection({
    Name = "Items Control"
})

-- Button to clear all tools
ToolsTab:AddButton({
    Name = "Clear All Tools",
    Callback = function()
        local args = {
            [1] = "ClearAllTools"
        }
        game:GetService("ReplicatedStorage"):WaitForChild("RE"):WaitForChild("1Clea1rTool1s"):FireServer(unpack(args))
    end
})

-- Section to equip items
Section = ToolsTab:AddSection({
    Name = "Equip Items"
})

-- Button to equip all items
ToolsTab:AddButton({
    Name = "Equip all items",
    Callback = function()
        for _, tool in pairs(game:GetService("Players").LocalPlayer.Backpack:GetChildren()) do
            if tool:IsA("Tool") then
                tool.Parent = game.Players.LocalPlayer.Character
            end
        end
    end
})

-- Section for Cross Grip
Section = ToolsTab:AddSection({
    Name = "Cross Grip"
})

-- Button for Giant Joust Blue Cross
ToolsTab:AddButton({
    Name = "Giant Joust Blue Cross",
    Callback = function()
       toolselcted = "JoustBlue"
        dupeamot = 175 --Put amouth to dupe
        picktoolremote = game:GetService("ReplicatedStorage").RE:FindFirstChild("1Too1l")
        cleartoolremote = game:GetService("ReplicatedStorage").RE:FindFirstChild("1Clea1rTool1s")
                                duping = true
                                oldcf = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
game:GetService("StarterGui"):SetCore("SendNotification",{Title="Dupe Script",Text="Please do not equip any tools or unequip tools or click tools on inventory. It will break the script.", Button1 = "I understand" ,Duration=5})
                                if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
                                        task.wait()
                                        game.Players.LocalPlayer.Character.Humanoid.Sit = false
                                end
                                wait(0.1)
                                if game:GetService("Workspace"):FindFirstChild("Camera") then
                                        game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                                        for m=1,2 do task.wait()
                                                game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -490, 999999999.414, 0.974360406, -0.175734088, 0.14049761, -0.133441404, 0.0514053069, 0.989722729, -0.181150302, -0.983094692, 0.0266370922)
                                                end
                                                task.wait(0.2)
                                                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
                                wait(0.5)
                                for aidj,afh in pairs(game:GetService("Players").LocalPlayer.Character:GetChildren()) do
                                        if afh.Name == toolselcted == false then
                                                if afh:IsA("Tool") then
                                                        afh.Parent = game.Players.LocalPlayer.Backpack
                                                end
                                        end
                                end
                                for aiefhiewhwf,dvjbvj in pairs(game:GetService("Players").LocalPlayer.Backpack:GetChildren()) do
                                        if dvjbvj:IsA("Tool") then
                                                if dvjbvj.Name == toolselcted == false then
                                                        dvjbvj:Destroy()
                                                end
                                        end
                                end
                                for ttjtjutjutjjtj,ddvdvdsvdfbrnytytmvdv in pairs(game:GetService("Players").LocalPlayer.Character:GetChildren()) do
                                        if ddvdvdsvdfbrnytytmvdv:IsA("Tool") then
                                                if ddvdvdsvdfbrnytytmvdv.name == toolselcted == false then
                                                        ddvdvdsvdfbrnytytmvdv:Destroy()
                                                end
                                        end
                                end
                                for findin,toollel in pairs(game:GetService("Players").LocalPlayer.Character:GetChildren()) do
                                        if toollel:IsA("Tool") then
                                                if toollel.Name == toolselcted then
                                                        toollllfoun2 = true
                                                        for basc,aijfw in pairs(toollel:GetDescendants()) do
                                                                if aijfw.Name == "Handle" then
                                                                        aijfw.Name = "Hâ ¥aâ ¥nâ ¥dâ ¥lâ ¥e"
                                                                        toollel.Parent = game.Players.LocalPlayer.Backpack
                                                                toollel.Parent = game.Players.LocalPlayer.Character
                                                                tollllahhhh = toollel
                                                                task.wait()
                                                        end
                                                end
                                        else toollllfoun2 = false
                                        end
                                end
                        end
                                for fiifi,toollll in pairs(game:GetService("Players").LocalPlayer.Backpack:GetChildren()) do
                                        if toollll:IsA("Tool") then
                                                if toollll.Name == toolselcted then
                                                        toollllfoun = true
                                                        for nana,jjsjsj in pairs(toollll:GetDescendants()) do
                                                                if jjsjsj.Name == "Handle" then
                                                                        toollll.Parent = game.Players.LocalPlayer.Character
                                                wait()
                                                jjsjsj.Name = "Hâ ¥aâ ¥nâ ¥dâ ¥lâ ¥e"
                                                toollll.Parent = game.Players.LocalPlayer.Backpack
                                                toollll.Parent = game.Players.LocalPlayer.Character
                                                toolllffel = toollll
                                                                end
                                                        end
                                                else toollllfoun = false
                                        end
                                end
                                end
                                if toollllfoun == true then
                                                                        if game.Players.LocalPlayer.Character:FindFirstChild(toolllffel) == nil then  toollllfoun = false end
                                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild(toolllffel) == nil
                                toollllfoun = false
                                end
                                if toollllfoun2 == true then
                                        if game.Players.LocalPlayer.Character:FindFirstChild(tollllahhhh) == nil then toollllfoun2 = false end
                                        repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild(tollllahhhh) == nil
                                        toollllfoun2 = false
                                end
                                wait(1)
                                for m=1, dupeamot do
                                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                                        if game:GetService("Workspace"):FindFirstChild("Camera") then
                                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                                                if m <= dupeamot then
                elseif m == dupeamot or m >= dupeamot - 1 then
                end
                                        local args = {
                                                [1] = "PickingTools",
                                                [2] = toolselcted
                                        }
                                        
                                        picktoolremote:InvokeServer(unpack(args))
                                        game:GetService("Players").LocalPlayer.Backpack:WaitForChild(toolselcted).Parent = game.Players.LocalPlayer.Character
                                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                                        wait()
                                        game:GetService("Players").LocalPlayer.Character[toolselcted]:FindFirstChild("Handle").Name = "Hâ ¥aâ ¥nâ ¥dâ ¥lâ ¥e"
                                        game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolselcted).Parent = game.Players.LocalPlayer.Backpack
                                        game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(toolselcted).Parent = game.Players.LocalPlayer.Character
                                        repeat         if game:GetService("Workspace"):FindFirstChild("Camera") then
                                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                                                 task.wait() until
                                                 game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolselcted) == nil
                                end
                                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") == nil
                                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                                game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = oldcf
                                for z,x in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
                                        if x.Name == toolselcted then
                                                toolamouth = z
                                        end
                                end
                                wait()
                                duping = false
   wait(1)


local GripPosTable = {
                      Vector3.new(0, 3, 6),
                      Vector3.new(1, 3, 6),
                      Vector3.new(2, 3, 6),
                      Vector3.new(3, 3, 6),
                      Vector3.new(4, 3, 6),
                      Vector3.new(5, 3, 6),
                      Vector3.new(6, 3, 6),
                      Vector3.new(0, 3, 17),
                      Vector3.new(1, 3, 17),
                      Vector3.new(2, 3, 17),
                      Vector3.new(3, 3, 17),
                      Vector3.new(4, 3, 17),
                      Vector3.new(5, 3, 17),
                      Vector3.new(6, 3, 17),
                      Vector3.new(0, 3, 30),
                      Vector3.new(1, 3, 30),
                      Vector3.new(2, 3, 30),
                      Vector3.new(3, 3, 30),
                      Vector3.new(4, 3, 30),
                      Vector3.new(5, 3, 30),
                      Vector3.new(6, 3, 30),
                      Vector3.new(0, 3, 43),
                      Vector3.new(1, 3, 43),
                      Vector3.new(2, 3, 43),
                      Vector3.new(3, 3, 43),
                      Vector3.new(4, 3, 43),
                      Vector3.new(5, 3, 43),
                      Vector3.new(6, 3, 43),
                      Vector3.new(0, 3, 55),
                      Vector3.new(1, 3, 55),
                      Vector3.new(2, 3, 55),
                      Vector3.new(3, 3, 55),
                      Vector3.new(4, 3, 55),
                      Vector3.new(5, 3, 55),
                      Vector3.new(6, 3, 55),
                      Vector3.new(-1 , 3, 6),
                      Vector3.new(-2 , 3, 6),
                      Vector3.new(-3 , 3, 6),
                      Vector3.new(-4 , 3, 6),
                      Vector3.new(-5 , 3, 6),
                      Vector3.new(-6 , 3, 6),
                      Vector3.new(-7 , 3, 6),
                      Vector3.new(-8 , 3, 6),
                      Vector3.new(-9 , 3, 6),
                      Vector3.new(-10 , 3, 6),
                      Vector3.new(-11 , 3, 6),
                      Vector3.new(-12 , 3, 6),
                      Vector3.new(-13 , 3, 6),
                      Vector3.new(-14 , 3, 6),
                      Vector3.new(-15 , 3, 6),
                      Vector3.new(-16 , 3, 6),
                      Vector3.new(-17 , 3, 6),
                      Vector3.new(-18 , 3, 6),
                      Vector3.new(-19 , 3, 6),
                      Vector3.new(-20 , 3, 6),
                      Vector3.new(-21 , 3, 6),
                      Vector3.new(1 , 3, 55),
                      Vector3.new(2 , 3, 55),
                      Vector3.new(3 , 3, 55),
                      Vector3.new(4 , 3, 55),
                      Vector3.new(5 , 3, 55),
                      Vector3.new(6 , 3, 55),
                      Vector3.new(7 , 3, 55),
                      Vector3.new(8 , 3, 55),
                      Vector3.new(9 , 3, 55),
                      Vector3.new(10 , 3, 55),
                      Vector3.new(11 , 3, 55),
                      Vector3.new(12 , 3, 55),
                      Vector3.new(13 , 3, 55),
                      Vector3.new(14 , 3, 55),
                      Vector3.new(15 , 3, 55),
                      Vector3.new(16 , 3, 55),
                      Vector3.new(17 , 3, 55),
                      Vector3.new(18 , 3, 55),
                      Vector3.new(19 , 3, 55),
                      Vector3.new(20 , 3, 55),
                      Vector3.new(21 , 3, 55),
                      Vector3.new(22 , 3, 55),
                      Vector3.new(-16, 3, 43),
                                   Vector3.new(-17, 3, 43),
                      Vector3.new(-18, 3, 43),
                      Vector3.new(-19, 3, 43),
                      Vector3.new(-20, 3, 43),
                      Vector3.new(-21, 3, 43),
                      Vector3.new(-16, 3, 43),
                      Vector3.new(-15, 3, 43),
                      Vector3.new(-16, 3, 43),
                                                Vector3.new(-17, 3, 55),
                      Vector3.new(-18, 3, 55),
                      Vector3.new(-19, 3, 55),
                      Vector3.new(-20, 3, 55),
                      Vector3.new(-21, 3, 55),
                      Vector3.new(-16, 3, 55),
                      Vector3.new(-15, 3, 55),
                      Vector3.new(0, 3, 55),
                      Vector3.new(1, 3, 55),
                      Vector3.new(2, 3, 55),
                      Vector3.new(3, 3, 55),
                      Vector3.new(4, 3, 55),
                      Vector3.new(5, 3, 55),
                      Vector3.new(6, 3, 55),
         Vector3.new(23 , 3, 55),
         Vector3.new(24 , 3, 55),
          Vector3.new(25 , 3, 55),
           Vector3.new(26 , 3, 55),
            Vector3.new(27 , 3, 55),
                         Vector3.new(-1 , 3, 30),
                      Vector3.new(-2 , 3, 30),
                      Vector3.new(-3 , 3, 30),
                      Vector3.new(-4 , 3, 30),
                      Vector3.new(-5 , 3, 30),
                      Vector3.new(-6 , 3, 30),
                      Vector3.new(-7 , 3, 30),
                      Vector3.new(-8 , 3, 30),
                      Vector3.new(-9 , 3, 30),
                      Vector3.new(-10 , 3, 30),
                      Vector3.new(-11 , 3, 30),
                      Vector3.new(-12 , 3, 30),
                      Vector3.new(-13 , 3, 30),
                      Vector3.new(-14 , 3, 30),
                      Vector3.new(-15 , 3, 30),
                      Vector3.new(-16 , 3, 30),
                      Vector3.new(-17 , 3, 30),
                      Vector3.new(-18 , 3, 30),
                      Vector3.new(-19 , 3, 30),
                      Vector3.new(-20 , 3, 30),
                      Vector3.new(-21 , 3, 30),
                          Vector3.new(1 , 3, 30),
                      Vector3.new(2 , 3, 30),
                      Vector3.new(3 , 3, 30),
                      Vector3.new(4 , 3, 30),
                      Vector3.new(5 , 3, 30),
                      Vector3.new(6 , 3, 30),
                      Vector3.new(7 , 3, 30),
                      Vector3.new(8 , 3, 30),
                      Vector3.new(9 , 3, 30),
                      Vector3.new(10 , 3, 30),
                      Vector3.new(11 , 3, 30),
                      Vector3.new(12 , 3, 30),
                      Vector3.new(13 , 3, 30),
                      Vector3.new(14 , 3, 30),
                      Vector3.new(15 , 3, 30),
                      Vector3.new(16 , 3, 30),
                      Vector3.new(17 , 3, 30),
                      Vector3.new(18 , 3, 30),
                      Vector3.new(19 , 3, 30),
                      Vector3.new(20 , 3, 30),
                      Vector3.new(21 , 3, 30),
                      Vector3.new(22 , 3, 30),
                      Vector3.new(23 , 3, 30),
                      Vector3.new(24 , 3, 30),
                      Vector3.new(25 , 3, 30),
                      Vector3.new(26 , 3, 30),
                      Vector3.new(27 , 3, 30),
                      Vector3.new(28 , 3, 30),
                      Vector3.new(28, 3, 6),
                      Vector3.new(27, 3, 6),
                      Vector3.new(26, 3, 6),
                      Vector3.new(25, 3, 6),
                      Vector3.new(24, 3, 6),
                      Vector3.new(23, 3, 6),
                      Vector3.new(22, 3, 6),
                      Vector3.new(21, 3, 6),
                      Vector3.new(21, 3, 17),
                      Vector3.new(22, 3, 17),
                      Vector3.new(23, 3, 17),
                      Vector3.new(24, 3, 17),
                      Vector3.new(25, 3, 17),
                      Vector3.new(26, 3, 17),
                      Vector3.new(27, 3, 17),
                      Vector3.new(28, 3, 17),
                         }
                          for i, tool in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
                              if tool:IsA("Tool") then
                                  -- Move the tool to the player character
                                  tool.Parent = game.Players.LocalPlayer.Character
                                  
                                  -- Setting the grip position index
                                  local gripPosIndex = math.min(i, #GripPosTable)
                                  local gripPos = GripPosTable[gripPosIndex]
                          
                                  -- Set the grip position (GripPos) if the tool is in the player's character
                                  if tool:IsDescendantOf(game.Players.LocalPlayer.Character) then
                                      tool.GripPos = gripPos
                                  else
                                      warn("Tool", tool.Name, "is not in character")
                                  end
                              end
                          end
    end
})

-- Button for Giant Joust Red Cross
ToolsTab:AddButton({
    Name = "Giant Joust Red Cross",
    Callback = function()
        toolselcted = "JoustRed"
        dupeamot = 175 --Put amouth to dupe
        picktoolremote = game:GetService("ReplicatedStorage").RE:FindFirstChild("1Too1l")
        cleartoolremote = game:GetService("ReplicatedStorage").RE:FindFirstChild("1Clea1rTool1s")
                                duping = true
                                oldcf = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
game:GetService("StarterGui"):SetCore("SendNotification",{Title="Dupe Script",Text="Please do not equip any tools or unequip tools or click tools on inventory. It will break the script.", Button1 = "I understand" ,Duration=5})
                                if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
                                        task.wait()
                                        game.Players.LocalPlayer.Character.Humanoid.Sit = false
                                end
                                wait(0.1)
                                if game:GetService("Workspace"):FindFirstChild("Camera") then
                                        game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                                        for m=1,2 do task.wait()
                                                game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -490, 999999999.414, 0.974360406, -0.175734088, 0.14049761, -0.133441404, 0.0514053069, 0.989722729, -0.181150302, -0.983094692, 0.0266370922)
                                                end
                                                task.wait(0.2)
                                                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
                                wait(0.5)
                                for aidj,afh in pairs(game:GetService("Players").LocalPlayer.Character:GetChildren()) do
                                        if afh.Name == toolselcted == false then
                                                if afh:IsA("Tool") then
                                                        afh.Parent = game.Players.LocalPlayer.Backpack
                                                end
                                        end
                                end
                                for aiefhiewhwf,dvjbvj in pairs(game:GetService("Players").LocalPlayer.Backpack:GetChildren()) do
                                        if dvjbvj:IsA("Tool") then
                                                if dvjbvj.Name == toolselcted == false then
                                                        dvjbvj:Destroy()
                                                end
                                        end
                                end
                                for ttjtjutjutjjtj,ddvdvdsvdfbrnytytmvdv in pairs(game:GetService("Players").LocalPlayer.Character:GetChildren()) do
                                        if ddvdvdsvdfbrnytytmvdv:IsA("Tool") then
                                                if ddvdvdsvdfbrnytytmvdv.name == toolselcted == false then
                                                        ddvdvdsvdfbrnytytmvdv:Destroy()
                                                end
                                        end
                                end
                                for findin,toollel in pairs(game:GetService("Players").LocalPlayer.Character:GetChildren()) do
                                        if toollel:IsA("Tool") then
                                                if toollel.Name == toolselcted then
                                                        toollllfoun2 = true
                                                        for basc,aijfw in pairs(toollel:GetDescendants()) do
                                                                if aijfw.Name == "Handle" then
                                                                        aijfw.Name = "Hâ ¥aâ ¥nâ ¥dâ ¥lâ ¥e"
                                                                        toollel.Parent = game.Players.LocalPlayer.Backpack
                                                                toollel.Parent = game.Players.LocalPlayer.Character
                                                                tollllahhhh = toollel
                                                                task.wait()
                                                        end
                                                end
                                        else toollllfoun2 = false
                                        end
                                end
                        end
                                for fiifi,toollll in pairs(game:GetService("Players").LocalPlayer.Backpack:GetChildren()) do
                                        if toollll:IsA("Tool") then
                                                if toollll.Name == toolselcted then
                                                        toollllfoun = true
                                                        for nana,jjsjsj in pairs(toollll:GetDescendants()) do
                                                                if jjsjsj.Name == "Handle" then
                                                                        toollll.Parent = game.Players.LocalPlayer.Character
                                                wait()
                                                jjsjsj.Name = "Hâ ¥aâ ¥nâ ¥dâ ¥lâ ¥e"
                                                toollll.Parent = game.Players.LocalPlayer.Backpack
                                                toollll.Parent = game.Players.LocalPlayer.Character
                                                toolllffel = toollll
                                                                end
                                                        end
                                                else toollllfoun = false
                                        end
                                end
                                end
                                if toollllfoun == true then
                                                                        if game.Players.LocalPlayer.Character:FindFirstChild(toolllffel) == nil then  toollllfoun = false end
                                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild(toolllffel) == nil
                                toollllfoun = false
                                end
                                if toollllfoun2 == true then
                                        if game.Players.LocalPlayer.Character:FindFirstChild(tollllahhhh) == nil then toollllfoun2 = false end
                                        repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild(tollllahhhh) == nil
                                        toollllfoun2 = false
                                end
                                wait(1)
                                for m=1, dupeamot do
                                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                                        if game:GetService("Workspace"):FindFirstChild("Camera") then
                                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                                                if m <= dupeamot then
                elseif m == dupeamot or m >= dupeamot - 1 then
                end
                                        local args = {
                                                [1] = "PickingTools",
                                                [2] = toolselcted
                                        }
                                        
                                        picktoolremote:InvokeServer(unpack(args))
                                        game:GetService("Players").LocalPlayer.Backpack:WaitForChild(toolselcted).Parent = game.Players.LocalPlayer.Character
                                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                                        wait()
                                        game:GetService("Players").LocalPlayer.Character[toolselcted]:FindFirstChild("Handle").Name = "Hâ ¥aâ ¥nâ ¥dâ ¥lâ ¥e"
                                        game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolselcted).Parent = game.Players.LocalPlayer.Backpack
                                        game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(toolselcted).Parent = game.Players.LocalPlayer.Character
                                        repeat         if game:GetService("Workspace"):FindFirstChild("Camera") then
                                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                                                 task.wait() until
                                                 game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolselcted) == nil
                                end
                                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") == nil
                                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                                game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = oldcf
                                for z,x in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
                                        if x.Name == toolselcted then
                                                toolamouth = z
                                        end
                                end
                                wait()
                                duping = false
   wait(1)


local GripPosTable = {
                      Vector3.new(0, 3, 6),
                      Vector3.new(1, 3, 6),
                      Vector3.new(2, 3, 6),
                      Vector3.new(3, 3, 6),
                      Vector3.new(4, 3, 6),
                      Vector3.new(5, 3, 6),
                      Vector3.new(6, 3, 6),
                      Vector3.new(0, 3, 17),
                      Vector3.new(1, 3, 17),
                      Vector3.new(2, 3, 17),
                      Vector3.new(3, 3, 17),
                      Vector3.new(4, 3, 17),
                      Vector3.new(5, 3, 17),
                      Vector3.new(6, 3, 17),
                      Vector3.new(0, 3, 30),
                      Vector3.new(1, 3, 30),
                      Vector3.new(2, 3, 30),
                      Vector3.new(3, 3, 30),
                      Vector3.new(4, 3, 30),
                      Vector3.new(5, 3, 30),
                      Vector3.new(6, 3, 30),
                      Vector3.new(0, 3, 43),
                      Vector3.new(1, 3, 43),
                      Vector3.new(2, 3, 43),
                      Vector3.new(3, 3, 43),
                      Vector3.new(4, 3, 43),
                      Vector3.new(5, 3, 43),
                      Vector3.new(6, 3, 43),
                      Vector3.new(0, 3, 55),
                      Vector3.new(1, 3, 55),
                      Vector3.new(2, 3, 55),
                      Vector3.new(3, 3, 55),
                      Vector3.new(4, 3, 55),
                      Vector3.new(5, 3, 55),
                      Vector3.new(6, 3, 55),
                      Vector3.new(-1 , 3, 6),
                      Vector3.new(-2 , 3, 6),
                      Vector3.new(-3 , 3, 6),
                      Vector3.new(-4 , 3, 6),
                      Vector3.new(-5 , 3, 6),
                      Vector3.new(-6 , 3, 6),
                      Vector3.new(-7 , 3, 6),
                      Vector3.new(-8 , 3, 6),
                      Vector3.new(-9 , 3, 6),
                      Vector3.new(-10 , 3, 6),
                      Vector3.new(-11 , 3, 6),
                      Vector3.new(-12 , 3, 6),
                      Vector3.new(-13 , 3, 6),
                      Vector3.new(-14 , 3, 6),
                      Vector3.new(-15 , 3, 6),
                      Vector3.new(-16 , 3, 6),
                      Vector3.new(-17 , 3, 6),
                      Vector3.new(-18 , 3, 6),
                      Vector3.new(-19 , 3, 6),
                      Vector3.new(-20 , 3, 6),
                      Vector3.new(-21 , 3, 6),
                      Vector3.new(1 , 3, 55),
                      Vector3.new(2 , 3, 55),
                      Vector3.new(3 , 3, 55),
                      Vector3.new(4 , 3, 55),
                      Vector3.new(5 , 3, 55),
                      Vector3.new(6 , 3, 55),
                      Vector3.new(7 , 3, 55),
                      Vector3.new(8 , 3, 55),
                      Vector3.new(9 , 3, 55),
                      Vector3.new(10 , 3, 55),
                      Vector3.new(11 , 3, 55),
                      Vector3.new(12 , 3, 55),
                      Vector3.new(13 , 3, 55),
                      Vector3.new(14 , 3, 55),
                      Vector3.new(15 , 3, 55),
                      Vector3.new(16 , 3, 55),
                      Vector3.new(17 , 3, 55),
                      Vector3.new(18 , 3, 55),
                      Vector3.new(19 , 3, 55),
                      Vector3.new(20 , 3, 55),
                      Vector3.new(21 , 3, 55),
                      Vector3.new(22 , 3, 55),
                      Vector3.new(-16, 3, 43),
                                   Vector3.new(-17, 3, 43),
                      Vector3.new(-18, 3, 43),
                      Vector3.new(-19, 3, 43),
                      Vector3.new(-20, 3, 43),
                      Vector3.new(-21, 3, 43),
                      Vector3.new(-16, 3, 43),
                      Vector3.new(-15, 3, 43),
                      Vector3.new(-16, 3, 43),
                                                Vector3.new(-17, 3, 55),
                      Vector3.new(-18, 3, 55),
                      Vector3.new(-19, 3, 55),
                      Vector3.new(-20, 3, 55),
                      Vector3.new(-21, 3, 55),
                      Vector3.new(-16, 3, 55),
                      Vector3.new(-15, 3, 55),
                      Vector3.new(0, 3, 55),
                      Vector3.new(1, 3, 55),
                      Vector3.new(2, 3, 55),
                      Vector3.new(3, 3, 55),
                      Vector3.new(4, 3, 55),
                      Vector3.new(5, 3, 55),
                      Vector3.new(6, 3, 55),
         Vector3.new(23 , 3, 55),
         Vector3.new(24 , 3, 55),
          Vector3.new(25 , 3, 55),
           Vector3.new(26 , 3, 55),
            Vector3.new(27 , 3, 55),
                         Vector3.new(-1 , 3, 30),
                      Vector3.new(-2 , 3, 30),
                      Vector3.new(-3 , 3, 30),
                      Vector3.new(-4 , 3, 30),
                      Vector3.new(-5 , 3, 30),
                      Vector3.new(-6 , 3, 30),
                      Vector3.new(-7 , 3, 30),
                      Vector3.new(-8 , 3, 30),
                      Vector3.new(-9 , 3, 30),
                      Vector3.new(-10 , 3, 30),
                      Vector3.new(-11 , 3, 30),
                      Vector3.new(-12 , 3, 30),
                      Vector3.new(-13 , 3, 30),
                      Vector3.new(-14 , 3, 30),
                      Vector3.new(-15 , 3, 30),
                      Vector3.new(-16 , 3, 30),
                      Vector3.new(-17 , 3, 30),
                      Vector3.new(-18 , 3, 30),
                      Vector3.new(-19 , 3, 30),
                      Vector3.new(-20 , 3, 30),
                      Vector3.new(-21 , 3, 30),
                          Vector3.new(1 , 3, 30),
                      Vector3.new(2 , 3, 30),
                      Vector3.new(3 , 3, 30),
                      Vector3.new(4 , 3, 30),
                      Vector3.new(5 , 3, 30),
                      Vector3.new(6 , 3, 30),
                      Vector3.new(7 , 3, 30),
                      Vector3.new(8 , 3, 30),
                      Vector3.new(9 , 3, 30),
                      Vector3.new(10 , 3, 30),
                      Vector3.new(11 , 3, 30),
                      Vector3.new(12 , 3, 30),
                      Vector3.new(13 , 3, 30),
                      Vector3.new(14 , 3, 30),
                      Vector3.new(15 , 3, 30),
                      Vector3.new(16 , 3, 30),
                      Vector3.new(17 , 3, 30),
                      Vector3.new(18 , 3, 30),
                      Vector3.new(19 , 3, 30),
                      Vector3.new(20 , 3, 30),
                      Vector3.new(21 , 3, 30),
                      Vector3.new(22 , 3, 30),
                      Vector3.new(23 , 3, 30),
                      Vector3.new(24 , 3, 30),
                      Vector3.new(25 , 3, 30),
                      Vector3.new(26 , 3, 30),
                      Vector3.new(27 , 3, 30),
                      Vector3.new(28 , 3, 30),
                      Vector3.new(28, 3, 6),
                      Vector3.new(27, 3, 6),
                      Vector3.new(26, 3, 6),
                      Vector3.new(25, 3, 6),
                      Vector3.new(24, 3, 6),
                      Vector3.new(23, 3, 6),
                      Vector3.new(22, 3, 6),
                      Vector3.new(21, 3, 6),
                      Vector3.new(21, 3, 17),
                      Vector3.new(22, 3, 17),
                      Vector3.new(23, 3, 17),
                      Vector3.new(24, 3, 17),
                      Vector3.new(25, 3, 17),
                      Vector3.new(26, 3, 17),
                      Vector3.new(27, 3, 17),
                      Vector3.new(28, 3, 17),
                         }
                          for i, tool in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
                              if tool:IsA("Tool") then
                                  -- Move the tool to the player character
                                  tool.Parent = game.Players.LocalPlayer.Character
                                  
                                  -- Setting the grip position index
                                  local gripPosIndex = math.min(i, #GripPosTable)
                                  local gripPos = GripPosTable[gripPosIndex]
                          
                                  -- Set the grip position (GripPos) if the tool is in the player's character
                                  if tool:IsDescendantOf(game.Players.LocalPlayer.Character) then
                                      tool.GripPos = gripPos
                                  else
                                      warn("Tool", tool.Name, "is not in character")
                                  end
                              end
                          end
    end
})

-- Button for Fire Cross
ToolsTab:AddButton({
    Name = "Fire Cross",
    Callback = function()
        local nametools = "crystal cross lel"
        local oldcframe = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Dupe Script",
            Text = "Please do not equip any tools or unequip tools or click tools on inventory. It will break the script.",
            Button1 = "I understand",
            Duration = 5
        })
        local toolthatiwanttodupe = "PaperbagFire"
        local tools = "PaperbagFire"
        if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
            task.wait()
            game.Players.LocalPlayer.Character.Humanoid.Sit = false
        end
        wait(0.1)
        local args = {
            [1] = "ClearAllTools"
        }
        cleartoolremote:FireServer(unpack(args))
        if game:GetService("Workspace"):FindFirstChild("Camera") then
            game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
        end
        for m = 1, 2 do
            task.wait()
            game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -490, 999999999.414, 0.974360406, -0.175734088, 0.14049761, -0.133441404, 0.0514053069, 0.989722729, -0.181150302, -0.983094692, 0.0266370922)
        end
        task.wait(0.2)
        game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
        wait(0.3)
        local duping = true
        for m = 1, 57 do
            if duping == false then
                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                return
            end
            if game:GetService("Workspace"):FindFirstChild("Camera") then
                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
            end
            local args = {
                [1] = "PickingTools",
                [2] = toolthatiwanttodupe
            }
            picktoolremote:InvokeServer(unpack(args))
            game:GetService("Players").LocalPlayer.Backpack:WaitForChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
            if duping == false then
                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                return
            end
            wait()
            game:GetService("Players").LocalPlayer.Character[toolthatiwanttodupe]:FindFirstChild("Handle").Name = "Hândlê"
            game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Backpack
            game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
            repeat
                if game:GetService("Workspace"):FindFirstChild("Camera") then
                    game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
                end
                wait()
            until game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe) == nil
        end
        game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
        repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") == nil
        repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local toolgrip = true
        duping = false
        wait()
        local gripBase = CFrame.new(-0.290086746, 0.0755810738, -0.0109872818, 0.0439560413, 0.509705901, -0.859225094, -0.0591450632, -0.857220173, -0.511542261, -0.997281134, 0.0733042806, -0.00753343105)
        local gripPositions = {
            Vector3.new(0, 0, 0), Vector3.new(0, 0.5, 0), Vector3.new(0, 1, 0), Vector3.new(0, 1.5, 0),
            Vector3.new(0, 2, 0), Vector3.new(0, 2.5, 0), Vector3.new(0, 3, 0), Vector3.new(0, 3.5, 0),
            Vector3.new(0, 4, 0), Vector3.new(0, 4.5, 0), Vector3.new(0, 5, 0), Vector3.new(0, 5, -1),
            Vector3.new(0, 5, -2), Vector3.new(0, 5, -3), Vector3.new(0, 5, -4), Vector3.new(0, 5, -5),
            Vector3.new(0, 5, -6), Vector3.new(0, 5, -7), Vector3.new(0, 5, -8), Vector3.new(0, 5, -9),
            Vector3.new(0, 5, -10), Vector3.new(0, 5.5, -10), Vector3.new(0, 6, -10), Vector3.new(0, 6.5, -10),
            Vector3.new(0, 7, -10), Vector3.new(0, 7.5, -10), Vector3.new(0, 8, -10), Vector3.new(0, 8.5, -10),
            Vector3.new(0, 9, -10), Vector3.new(0, 9.5, -10), Vector3.new(0, 10, -10), Vector3.new(0, 10, -5),
            Vector3.new(0, 10, -4.5), Vector3.new(0, 10, -4), Vector3.new(0, 10, -3.5), Vector3.new(0, 10, -3),
            Vector3.new(0, 10, -2.5), Vector3.new(0, 10, -2), Vector3.new(0, 10, -1.5), Vector3.new(0, 10, -1),
            Vector3.new(0, 10, -0.5), Vector3.new(0, 10, 0), Vector3.new(0, 9, -5), Vector3.new(0, 8, -5),
            Vector3.new(0, 7, -5), Vector3.new(0, 6, -5), Vector3.new(0, 5, -5), Vector3.new(0, 4, -5),
            Vector3.new(0, 3, -5), Vector3.new(0, 2, -5), Vector3.new(0, 1, -5), Vector3.new(0, 0, -5),
            Vector3.new(0, 0, -10), Vector3.new(0, 0, -9), Vector3.new(0, 0, -8), Vector3.new(0, 0, -7),
            Vector3.new(0, 0, -6)
        }
        for _, pos in ipairs(gripPositions) do
            game.Players.LocalPlayer.Backpack[tools].Grip = gripBase + pos
            game.Players.LocalPlayer.Backpack[tools].Name = nametools
        end
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = oldcframe
        wait(0.5)
        for _, tool in ipairs(game:GetService("Players").LocalPlayer.Backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.Name == nametools then
                tool.Parent = game:GetService("Players").LocalPlayer.Character
            end
        end
    end
})

-- Button for Crystal Cross
ToolsTab:AddButton({
    Name = "Crystal Cross",
    Callback = function()
        local nametools = "crystal cross lel"
        local oldcframe = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Dupe Script",
            Text = "Please do not equip any tools or unequip tools or click tools on inventory. It will break the script.",
            Button1 = "I understand",
            Duration = 5
        })
        local toolthatiwanttodupe = "Crystal"
        local tools = "Crystal"
        if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
            task.wait()
            game.Players.LocalPlayer.Character.Humanoid.Sit = false
        end
        wait(0.1)
        local args = {
            [1] = "ClearAllTools"
        }
        cleartoolremote:FireServer(unpack(args))
        if game:GetService("Workspace"):FindFirstChild("Camera") then
            game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
        end
        for m = 1, 2 do
            task.wait()
            game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -490, 999999999.414, 0.974360406, -0.175734088, 0.14049761, -0.133441404, 0.0514053069, 0.989722729, -0.181150302, -0.983094692, 0.0266370922)
        end
        task.wait(0.2)
        game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
        wait(0.3)
        local duping = true
        for m = 1, 57 do
            if duping == false then
                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                return
            end
            if game:GetService("Workspace"):FindFirstChild("Camera") then
                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
            end
            local args = {
                [1] = "PickingTools",
                [2] = toolthatiwanttodupe
            }
            picktoolremote:InvokeServer(unpack(args))
            game:GetService("Players").LocalPlayer.Backpack:WaitForChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
            if duping == false then
                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                return
            end
            wait()
            game:GetService("Players").LocalPlayer.Character[toolthatiwanttodupe]:FindFirstChild("Handle").Name = "Hândlê"
            game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Backpack
            game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
            repeat
                if game:GetService("Workspace"):FindFirstChild("Camera") then
                    game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
                end
                wait()
            until game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe) == nil
        end
        game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
        repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") == nil
        repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local toolgrip = true
        duping = false
        wait()
        local gripBase = CFrame.new(-0.290086746, 0.0755810738, -0.0109872818, 0.0439560413, 0.509705901, -0.859225094, -0.0591450632, -0.857220173, -0.511542261, -0.997281134, 0.0733042806, -0.00753343105)
        local gripPositions = {
            Vector3.new(0, 0, 0), Vector3.new(0, 0.5, 0), Vector3.new(0, 1, 0), Vector3.new(0, 1.5, 0),
            Vector3.new(0, 2, 0), Vector3.new(0, 2.5, 0), Vector3.new(0, 3, 0), Vector3.new(0, 3.5, 0),
            Vector3.new(0, 4, 0), Vector3.new(0, 4.5, 0), Vector3.new(0, 5, 0), Vector3.new(0, 5, -1),
            Vector3.new(0, 5, -2), Vector3.new(0, 5, -3), Vector3.new(0, 5, -4), Vector3.new(0, 5, -5),
            Vector3.new(0, 5, -6), Vector3.new(0, 5, -7), Vector3.new(0, 5, -8), Vector3.new(0, 5, -9),
            Vector3.new(0, 5, -10), Vector3.new(0, 5.5, -10), Vector3.new(0, 6, -10), Vector3.new(0, 6.5, -10),
            Vector3.new(0, 7, -10), Vector3.new(0, 7.5, -10), Vector3.new(0, 8, -10), Vector3.new(0, 8.5, -10),
            Vector3.new(0, 9, -10), Vector3.new(0, 9.5, -10), Vector3.new(0, 10, -10), Vector3.new(0, 10, -5),
            Vector3.new(0, 10, -4.5), Vector3.new(0, 10, -4), Vector3.new(0, 10, -3.5), Vector3.new(0, 10, -3),
            Vector3.new(0, 10, -2.5), Vector3.new(0, 10, -2), Vector3.new(0, 10, -1.5), Vector3.new(0, 10, -1),
            Vector3.new(0, 10, -0.5), Vector3.new(0, 10, 0), Vector3.new(0, 9, -5), Vector3.new(0, 8, -5),
            Vector3.new(0, 7, -5), Vector3.new(0, 6, -5), Vector3.new(0, 5, -5), Vector3.new(0, 4, -5),
            Vector3.new(0, 3, -5), Vector3.new(0, 2, -5), Vector3.new(0, 1, -5), Vector3.new(0, 0, -5),
            Vector3.new(0, 0, -10), Vector3.new(0, 0, -9), Vector3.new(0, 0, -8), Vector3.new(0, 0, -7),
            Vector3.new(0, 0, -6)
        }
        for _, pos in ipairs(gripPositions) do
            game.Players.LocalPlayer.Backpack[tools].Grip = gripBase + pos
            game.Players.LocalPlayer.Backpack[tools].Name = nametools
        end
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = oldcframe
        wait(0.5)
        for _, tool in ipairs(game:GetService("Players").LocalPlayer.Backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.Name == nametools then
                tool.Parent = game:GetService("Players").LocalPlayer.Character
            end
        end
    end
})

-- Button for FireX Cross
ToolsTab:AddButton({
    Name = "FireX Cross",
    Callback = function()
        local nametools = "cross firex lel"
        local oldcframe = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Dupe Script",
            Text = "Please do not equip any tools or unequip tools or click tools on inventory. It will break the script.",
            Button1 = "I understand",
            Duration = 5
        })
        local toolthatiwanttodupe = "FireX"
        local tools = "FireX"
        if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
            task.wait()
            game.Players.LocalPlayer.Character.Humanoid.Sit = false
        end
        wait(0.1)
        local args = {
            [1] = "ClearAllTools"
        }
        cleartoolremote:FireServer(unpack(args))
        if game:GetService("Workspace"):FindFirstChild("Camera") then
            game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
        end
        for m = 1, 2 do
            task.wait()
            game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -490, 999999999.414, 0.974360406, -0.175734088, 0.14049761, -0.133441404, 0.0514053069, 0.989722729, -0.181150302, -0.983094692, 0.0266370922)
        end
        task.wait(0.2)
        game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
        wait(0.3)
        local duping = true
        for m = 1, 71 do
            if duping == false then
                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                return
            end
            if game:GetService("Workspace"):FindFirstChild("Camera") then
                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
            end
            local args = {
                [1] = "PickingTools",
                [2] = toolthatiwanttodupe
            }
            picktoolremote:InvokeServer(unpack(args))
            game:GetService("Players").LocalPlayer.Backpack:WaitForChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
            if duping == false then
                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                return
            end
            wait()
            game:GetService("Players").LocalPlayer.Character[toolthatiwanttodupe]:FindFirstChild("Handle").Name = "Hândlê"
            game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Backpack
            game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
            repeat
                if game:GetService("Workspace"):FindFirstChild("Camera") then
                    game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
                end
                wait()
            until game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe) == nil
        end
        game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
        repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") == nil
        repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local toolgrip = true
        duping = false
        wait()
        local gripBase = CFrame.new(0.0538333468, -0.264812469, -0.0177594293, 0.999998629, 0, 0.00164011808, 0, 1, 0, -0.00164011808, 0, 0.999998629)
        local gripPositions = {
            Vector3.new(0, -2, 0), Vector3.new(0, -4, 0), Vector3.new(0, -6, 0), Vector3.new(0, -8, 0),
            Vector3.new(0, -10, 0), Vector3.new(0, -12, 0), Vector3.new(0, -14, 0), Vector3.new(1, -14, 0),
            Vector3.new(2, -14, 0), Vector3.new(3, -14, 0), Vector3.new(4, -14, 0), Vector3.new(5, -14, 0),
            Vector3.new(6, -14, 0), Vector3.new(7, -14, 0), Vector3.new(8, -14, 0), Vector3.new(9, -14, 0),
            Vector3.new(10, -14, 0), Vector3.new(11, -14, 0), Vector3.new(12, -14, 0), Vector3.new(13, -14, 0),
            Vector3.new(14, -14, 0), Vector3.new(15, -14, 0), Vector3.new(16, -14, 0), Vector3.new(17, -14, 0),
            Vector3.new(18, -14, 0), Vector3.new(19, -14, 0), Vector3.new(20, -14, 0), Vector3.new(20, -16, 0),
            Vector3.new(20, -18, 0), Vector3.new(20, -20, 0), Vector3.new(20, -22, 0), Vector3.new(20, -24, 0),
            Vector3.new(20, -26, 0), Vector3.new(20, -28, 0), Vector3.new(20, -30, 0), Vector3.new(10, -30, 0),
            Vector3.new(10, -28, 0), Vector3.new(10, -26, 0), Vector3.new(10, -24, 0), Vector3.new(10, -22, 0),
            Vector3.new(10, -20, 0), Vector3.new(10, -18, 0), Vector3.new(10, -16, 0), Vector3.new(10, -14, 0),
            Vector3.new(10, -12, 0), Vector3.new(10, -10, 0), Vector3.new(10, -8, 0), Vector3.new(10, -6, 0),
            Vector3.new(10, -4, 0), Vector3.new(10, -2, 0), Vector3.new(11, -2, 0), Vector3.new(12, -2, 0),
            Vector3.new(13, -2, 0), Vector3.new(14, -2, 0), Vector3.new(15, -2, 0), Vector3.new(16, -2, 0),
            Vector3.new(17, -2, 0), Vector3.new(18, -2, 0), Vector3.new(19, -2, 0), Vector3.new(20, -2, 0),
            Vector3.new(1, -30, 0), Vector3.new(0, -30, 0), Vector3.new(2, -30, 0), Vector3.new(3, -30, 0),
            Vector3.new(4, -30, 0), Vector3.new(5, -30, 0), Vector3.new(6, -30, 0), Vector3.new(7, -30, 0),
            Vector3.new(8, -30, 0), Vector3.new(9, -30, 0)
        }
        for _, pos in ipairs(gripPositions) do
            game.Players.LocalPlayer.Backpack[tools].Grip = gripBase + pos
            game.Players.LocalPlayer.Backpack[tools].Name = nametools
        end
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = oldcframe
        wait(0.5)
        for _, tool in ipairs(game:GetService("Players").LocalPlayer.Backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.Name == nametools then
                tool.Parent = game:GetService("Players").LocalPlayer.Character
            end
        end
    end
})

-- Section for Aura Grip
Section = ToolsTab:AddSection({
    Name = "Aura Grip"
})

-- Button for Couch Aura
ToolsTab:AddButton({
    Name = "Couch Aura",
    Callback = function()
    nametools = "Couch Spray lel"
                oldcframe = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
game:GetService("StarterGui"):SetCore("SendNotification",{Title="Dupe Script",Text="Please do not equip any tools or unequip tools or click tools on inventory. It will break the script.", Button1 = "I understand" ,Duration=5})
                toolthatiwanttodupe = "Couch"
                tools = "Couch"
                if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
                        task.wait()
                        game.Players.LocalPlayer.Character.Humanoid.Sit = false
                end
                wait(0.1)
                local args = {
                        [1] = "ClearAllTools"
                }
                
                cleartoolremote:FireServer(unpack(args))
                if game:GetService("Workspace"):FindFirstChild("Camera") then
                        game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                for m=1,2 do task.wait()
                        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -490, 999999999.414, 0.974360406, -0.175734088, 0.14049761, -0.133441404, 0.0514053069, 0.989722729, -0.181150302, -0.983094692, 0.0266370922)
                        end
                        task.wait(0.2)
                        game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
                wait(0.3)
                duping = true
                for m=1, 124 do
                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                        if game:GetService("Workspace"):FindFirstChild("Camera") then
                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                        local args = {
                                [1] = "PickingTools",
                                [2] = toolthatiwanttodupe
                        }
                        
                        picktoolremote:InvokeServer(unpack(args))
                        game:GetService("Players").LocalPlayer.Backpack:WaitForChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                        wait()
                        game:GetService("Players").LocalPlayer.Character[toolthatiwanttodupe]:FindFirstChild("Handle").Name = "HÃ¢Â Â¥aÃ¢Â Â¥nÃ¢Â Â¥dÃ¢Â Â¥lÃ¢Â Â¥e"
                        game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Backpack
                        game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
                        repeat                 if game:GetService("Workspace"):FindFirstChild("Camera") then
                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end wait() until game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe) == nil
                end
                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") == nil
                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                toolgrip = true
                duping = false
                wait()
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:FindFirstChildOfClass("Humanoid")


print("done")
wait(1)
local GripPosTable = {
       Vector3.new(0, 0, 0),
  Vector3.new(10, 0, 0),
  Vector3.new(20, 0, 0),
  Vector3.new(30, 0, 0),
  Vector3.new(40, 0, 0),
  Vector3.new(50, 0, 0),
  Vector3.new(60, 0, 0),                      
  Vector3.new(-0, 0, 0),
  Vector3.new(-10, 0, 0),
  Vector3.new(-20, 0, 0),
  Vector3.new(-30, 0, 0),
  Vector3.new(-40, 0, 0),
  Vector3.new(-50, 0, 0),
  Vector3.new(-60, 0, 0),
                      Vector3.new(0, 0, 30),
  Vector3.new(10, 0, 30),
  Vector3.new(20, 0, 30),
  Vector3.new(30, 0, 30),
  Vector3.new(40, 0, 30),
  Vector3.new(50, 0, 30),
  Vector3.new(60, 0, 30),
  Vector3.new(-0, 0, 30),
  Vector3.new(-10, 0, 30),
  Vector3.new(-20, 0, 30),
  Vector3.new(-30, 0, 30),
  Vector3.new(-40, 0, 30),
  Vector3.new(-50, 0, 30),
  Vector3.new(-60, 0, 30),
                          Vector3.new(0, 0, 45),
  Vector3.new(10, 0, 45),
  Vector3.new(20, 0, 45),
  Vector3.new(30, 0, 45),
  Vector3.new(40, 0, 45),
  Vector3.new(50, 0, 45),
  Vector3.new(60, 0, 45),
  Vector3.new(-0, 0, 45),
  Vector3.new(-10, 0, 45),
  Vector3.new(-20, 0, 45),
  Vector3.new(-30, 0, 45),
  Vector3.new(-40, 0, 45),
  Vector3.new(-50, 0, 45),
  Vector3.new(-60, 0, 45),
  Vector3.new(0, 0, 15),
  Vector3.new(10, 0, 15),
  Vector3.new(20, 0, 15),
  Vector3.new(30, 0, 15),
  Vector3.new(40, 0, 15),
  Vector3.new(50, 0, 15),
  Vector3.new(60, 0, 15),                          
  Vector3.new(-0, 0, 15),
  Vector3.new(-10, 0, 15),
  Vector3.new(-20, 0, 15),
  Vector3.new(-30, 0, 15),
  Vector3.new(-40, 0, 15),
  Vector3.new(-50, 0, 15),
  Vector3.new(-60, 0, 15),
Vector3.new(0, 0, -15),
  Vector3.new(10, 0, -15),
  Vector3.new(20, 0, -15),
  Vector3.new(30, 0, -15),
  Vector3.new(40, 0, -15),
  Vector3.new(50, 0, -15),
  Vector3.new(60, 0, -15),                      
  Vector3.new(-0, 0, -15),
  Vector3.new(-10, 0, -15),
  Vector3.new(-20, 0, -15),
  Vector3.new(-30, 0, -15),
  Vector3.new(-40, 0, -15),
  Vector3.new(-50, 0, -15),
  Vector3.new(-60, 0, -15),
  Vector3.new(0, 0, -30),
  Vector3.new(10, 0, -30),
  Vector3.new(20, 0, -30),
  Vector3.new(30, 0, -30),
  Vector3.new(40, 0, -30),
  Vector3.new(50, 0, -30),
  Vector3.new(60, 0, -30),                          
  Vector3.new(-0, 0, -30),
  Vector3.new(-10, 0, -30),
  Vector3.new(-20, 0, -30),
  Vector3.new(-30, 0, -30),
  Vector3.new(-40, 0, -30),
  Vector3.new(-50, 0, -30),
  Vector3.new(-60, 0, -30),
    Vector3.new(0, 0, -30),
  Vector3.new(10, 0, -45),
  Vector3.new(20, 0, -45),
  Vector3.new(30, 0, -45),
  Vector3.new(40, 0, -45),
  Vector3.new(50, 0, -45),
  Vector3.new(60, 0, -45),                          
  Vector3.new(-0, 0, -45),
  Vector3.new(-10, 0, -45),
  Vector3.new(-20, 0, -45),
  Vector3.new(-30, 0, -45),
  Vector3.new(-40, 0, -45),
  Vector3.new(-50, 0, -45),
  Vector3.new(-60, 0, -45),
    Vector3.new(10, 0, -60),
  Vector3.new(20, 0, -60),
  Vector3.new(30, 0, -60),
  Vector3.new(40, 0, -60),
  Vector3.new(50, 0, -60),
  Vector3.new(60, 0, -60),                          
  Vector3.new(-0, 0, -60),
  Vector3.new(-10, 0, -60),
  Vector3.new(-20, 0, -60),
  Vector3.new(-30, 0, -60),
  Vector3.new(-40, 0, -60),
  Vector3.new(-50, 0, -60),
  Vector3.new(-60, 0, -60),
  Vector3.new(10, 0, -75),
  Vector3.new(20, 0, -75),
  Vector3.new(30, 0, -75),
  Vector3.new(40, 0, -75),
  Vector3.new(50, 0, -75),
  Vector3.new(60, 0, -75),                          
  Vector3.new(-0, 0, -75),
  Vector3.new(-10, 0, -75),
  Vector3.new(-20, 0, -75),
  Vector3.new(-30, 0, -75),
  Vector3.new(-40, 0, -75),
  Vector3.new(-50, 0, -75),
  Vector3.new(-60, 0, -75),


     }
      for i, tool in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
          if tool:IsA("Tool") then
              tool.Parent = game.Players.LocalPlayer.Character
              local gripPosIndex = math.min(i, #GripPosTable)
              local gripPos = GripPosTable[gripPosIndex]
              
              if tool:IsDescendantOf(game.Players.LocalPlayer.Character) then
                  tool.GripPos = gripPos
              else
                  warn("Tool", tool.Name, "is not in character")
              end
          end
      end           
    end
})

-- Button for Fire Aura
ToolsTab:AddButton({
    Name = "Fire Aura",
    Callback = function()
        nametools = "fire Spray lel"
                oldcframe = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
game:GetService("StarterGui"):SetCore("SendNotification",{Title="Dupe Script",Text="Please do not equip any tools or unequip tools or click tools on inventory. It will break the script.", Button1 = "I understand" ,Duration=5})
                toolthatiwanttodupe = "PaperbagFire"
                tools = "PaperbagFire"
                if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
                        task.wait()
                        game.Players.LocalPlayer.Character.Humanoid.Sit = false
                end
                wait(0.1)
                local args = {
                        [1] = "ClearAllTools"
                }
                
                cleartoolremote:FireServer(unpack(args))
                if game:GetService("Workspace"):FindFirstChild("Camera") then
                        game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                for m=1,2 do task.wait()
                        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -490, 999999999.414, 0.974360406, -0.175734088, 0.14049761, -0.133441404, 0.0514053069, 0.989722729, -0.181150302, -0.983094692, 0.0266370922)
                        end
                        task.wait(0.2)
                        game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
                wait(0.3)
                duping = true
                for m=1, 124 do
                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                        if game:GetService("Workspace"):FindFirstChild("Camera") then
                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                        local args = {
                                [1] = "PickingTools",
                                [2] = toolthatiwanttodupe
                        }
                        
                        picktoolremote:InvokeServer(unpack(args))
                        game:GetService("Players").LocalPlayer.Backpack:WaitForChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                        wait()
                        game:GetService("Players").LocalPlayer.Character[toolthatiwanttodupe]:FindFirstChild("Handle").Name = "HÃ¢Â Â¥aÃ¢Â Â¥nÃ¢Â Â¥dÃ¢Â Â¥lÃ¢Â Â¥e"
                        game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Backpack
                        game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
                        repeat                 if game:GetService("Workspace"):FindFirstChild("Camera") then
                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end wait() until game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe) == nil
                end
                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") == nil
                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                toolgrip = true
                duping = false
                wait()
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:FindFirstChildOfClass("Humanoid")


print("done")
wait(1)
local GripPosTable = {
       Vector3.new(0, 0, 0),
  Vector3.new(10, 0, 0),
  Vector3.new(20, 0, 0),
  Vector3.new(30, 0, 0),
  Vector3.new(40, 0, 0),
  Vector3.new(50, 0, 0),
  Vector3.new(60, 0, 0),                      
  Vector3.new(-0, 0, 0),
  Vector3.new(-10, 0, 0),
  Vector3.new(-20, 0, 0),
  Vector3.new(-30, 0, 0),
  Vector3.new(-40, 0, 0),
  Vector3.new(-50, 0, 0),
  Vector3.new(-60, 0, 0),
                      Vector3.new(0, 0, 30),
  Vector3.new(10, 0, 30),
  Vector3.new(20, 0, 30),
  Vector3.new(30, 0, 30),
  Vector3.new(40, 0, 30),
  Vector3.new(50, 0, 30),
  Vector3.new(60, 0, 30),
  Vector3.new(-0, 0, 30),
  Vector3.new(-10, 0, 30),
  Vector3.new(-20, 0, 30),
  Vector3.new(-30, 0, 30),
  Vector3.new(-40, 0, 30),
  Vector3.new(-50, 0, 30),
  Vector3.new(-60, 0, 30),
                          Vector3.new(0, 0, 45),
  Vector3.new(10, 0, 45),
  Vector3.new(20, 0, 45),
  Vector3.new(30, 0, 45),
  Vector3.new(40, 0, 45),
  Vector3.new(50, 0, 45),
  Vector3.new(60, 0, 45),
  Vector3.new(-0, 0, 45),
  Vector3.new(-10, 0, 45),
  Vector3.new(-20, 0, 45),
  Vector3.new(-30, 0, 45),
  Vector3.new(-40, 0, 45),
  Vector3.new(-50, 0, 45),
  Vector3.new(-60, 0, 45),
  Vector3.new(0, 0, 15),
  Vector3.new(10, 0, 15),
  Vector3.new(20, 0, 15),
  Vector3.new(30, 0, 15),
  Vector3.new(40, 0, 15),
  Vector3.new(50, 0, 15),
  Vector3.new(60, 0, 15),                          
  Vector3.new(-0, 0, 15),
  Vector3.new(-10, 0, 15),
  Vector3.new(-20, 0, 15),
  Vector3.new(-30, 0, 15),
  Vector3.new(-40, 0, 15),
  Vector3.new(-50, 0, 15),
  Vector3.new(-60, 0, 15),
Vector3.new(0, 0, -15),
  Vector3.new(10, 0, -15),
  Vector3.new(20, 0, -15),
  Vector3.new(30, 0, -15),
  Vector3.new(40, 0, -15),
  Vector3.new(50, 0, -15),
  Vector3.new(60, 0, -15),                      
  Vector3.new(-0, 0, -15),
  Vector3.new(-10, 0, -15),
  Vector3.new(-20, 0, -15),
  Vector3.new(-30, 0, -15),
  Vector3.new(-40, 0, -15),
  Vector3.new(-50, 0, -15),
  Vector3.new(-60, 0, -15),
  Vector3.new(0, 0, -30),
  Vector3.new(10, 0, -30),
  Vector3.new(20, 0, -30),
  Vector3.new(30, 0, -30),
  Vector3.new(40, 0, -30),
  Vector3.new(50, 0, -30),
  Vector3.new(60, 0, -30),                          
  Vector3.new(-0, 0, -30),
  Vector3.new(-10, 0, -30),
  Vector3.new(-20, 0, -30),
  Vector3.new(-30, 0, -30),
  Vector3.new(-40, 0, -30),
  Vector3.new(-50, 0, -30),
  Vector3.new(-60, 0, -30),
    Vector3.new(0, 0, -30),
  Vector3.new(10, 0, -45),
  Vector3.new(20, 0, -45),
  Vector3.new(30, 0, -45),
  Vector3.new(40, 0, -45),
  Vector3.new(50, 0, -45),
  Vector3.new(60, 0, -45),                          
  Vector3.new(-0, 0, -45),
  Vector3.new(-10, 0, -45),
  Vector3.new(-20, 0, -45),
  Vector3.new(-30, 0, -45),
  Vector3.new(-40, 0, -45),
  Vector3.new(-50, 0, -45),
  Vector3.new(-60, 0, -45),
    Vector3.new(10, 0, -60),
  Vector3.new(20, 0, -60),
  Vector3.new(30, 0, -60),
  Vector3.new(40, 0, -60),
  Vector3.new(50, 0, -60),
  Vector3.new(60, 0, -60),                          
  Vector3.new(-0, 0, -60),
  Vector3.new(-10, 0, -60),
  Vector3.new(-20, 0, -60),
  Vector3.new(-30, 0, -60),
  Vector3.new(-40, 0, -60),
  Vector3.new(-50, 0, -60),
  Vector3.new(-60, 0, -60),
  Vector3.new(10, 0, -75),
  Vector3.new(20, 0, -75),
  Vector3.new(30, 0, -75),
  Vector3.new(40, 0, -75),
  Vector3.new(50, 0, -75),
  Vector3.new(60, 0, -75),                          
  Vector3.new(-0, 0, -75),
  Vector3.new(-10, 0, -75),
  Vector3.new(-20, 0, -75),
  Vector3.new(-30, 0, -75),
  Vector3.new(-40, 0, -75),
  Vector3.new(-50, 0, -75),
  Vector3.new(-60, 0, -75),


     }
      for i, tool in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
          if tool:IsA("Tool") then
              tool.Parent = game.Players.LocalPlayer.Character
              local gripPosIndex = math.min(i, #GripPosTable)
              local gripPos = GripPosTable[gripPosIndex]
              
              if tool:IsDescendantOf(game.Players.LocalPlayer.Character) then
                  tool.GripPos = gripPos
              else
                  warn("Tool", tool.Name, "is not in character")
              end
          end
      end           
    end
})

-- Button for Water Aura
ToolsTab:AddButton({
    Name = "Water Aura",
    Callback = function()
        nametools = "water Spray lel"
                oldcframe = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
game:GetService("StarterGui"):SetCore("SendNotification",{Title="Dupe Script",Text="Please do not equip any tools or unequip tools or click tools on inventory. It will break the script.", Button1 = "I understand" ,Duration=5})
                toolthatiwanttodupe = "WateringCan"
                tools = "WateringCan"
                if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
                        task.wait()
                        game.Players.LocalPlayer.Character.Humanoid.Sit = false
                end
                wait(0.1)
                local args = {
                        [1] = "ClearAllTools"
                }
                
                cleartoolremote:FireServer(unpack(args))
                if game:GetService("Workspace"):FindFirstChild("Camera") then
                        game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                for m=1,2 do task.wait()
                        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -490, 999999999.414, 0.974360406, -0.175734088, 0.14049761, -0.133441404, 0.0514053069, 0.989722729, -0.181150302, -0.983094692, 0.0266370922)
                        end
                        task.wait(0.2)
                        game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
                wait(0.3)
                duping = true
                for m=1, 124 do
                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                        if game:GetService("Workspace"):FindFirstChild("Camera") then
                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                        local args = {
                                [1] = "PickingTools",
                                [2] = toolthatiwanttodupe
                        }
                        
                        picktoolremote:InvokeServer(unpack(args))
                        game:GetService("Players").LocalPlayer.Backpack:WaitForChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                        wait()
                        game:GetService("Players").LocalPlayer.Character[toolthatiwanttodupe]:FindFirstChild("Handle").Name = "HÃ¢Â Â¥aÃ¢Â Â¥nÃ¢Â Â¥dÃ¢Â Â¥lÃ¢Â Â¥e"
                        game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Backpack
                        game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
                        repeat                 if game:GetService("Workspace"):FindFirstChild("Camera") then
                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end wait() until game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe) == nil
                end
                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") == nil
                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                toolgrip = true
                duping = false
                wait()
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:FindFirstChildOfClass("Humanoid")


print("done")
wait(1)
local GripPosTable = {
       Vector3.new(0, 0, 0),
  Vector3.new(10, 0, 0),
  Vector3.new(20, 0, 0),
  Vector3.new(30, 0, 0),
  Vector3.new(40, 0, 0),
  Vector3.new(50, 0, 0),
  Vector3.new(60, 0, 0),                      
  Vector3.new(-0, 0, 0),
  Vector3.new(-10, 0, 0),
  Vector3.new(-20, 0, 0),
  Vector3.new(-30, 0, 0),
  Vector3.new(-40, 0, 0),
  Vector3.new(-50, 0, 0),
  Vector3.new(-60, 0, 0),
                      Vector3.new(0, 0, 30),
  Vector3.new(10, 0, 30),
  Vector3.new(20, 0, 30),
  Vector3.new(30, 0, 30),
  Vector3.new(40, 0, 30),
  Vector3.new(50, 0, 30),
  Vector3.new(60, 0, 30),
  Vector3.new(-0, 0, 30),
  Vector3.new(-10, 0, 30),
  Vector3.new(-20, 0, 30),
  Vector3.new(-30, 0, 30),
  Vector3.new(-40, 0, 30),
  Vector3.new(-50, 0, 30),
  Vector3.new(-60, 0, 30),
                          Vector3.new(0, 0, 45),
  Vector3.new(10, 0, 45),
  Vector3.new(20, 0, 45),
  Vector3.new(30, 0, 45),
  Vector3.new(40, 0, 45),
  Vector3.new(50, 0, 45),
  Vector3.new(60, 0, 45),
  Vector3.new(-0, 0, 45),
  Vector3.new(-10, 0, 45),
  Vector3.new(-20, 0, 45),
  Vector3.new(-30, 0, 45),
  Vector3.new(-40, 0, 45),
  Vector3.new(-50, 0, 45),
  Vector3.new(-60, 0, 45),
  Vector3.new(0, 0, 15),
  Vector3.new(10, 0, 15),
  Vector3.new(20, 0, 15),
  Vector3.new(30, 0, 15),
  Vector3.new(40, 0, 15),
  Vector3.new(50, 0, 15),
  Vector3.new(60, 0, 15),                          
  Vector3.new(-0, 0, 15),
  Vector3.new(-10, 0, 15),
  Vector3.new(-20, 0, 15),
  Vector3.new(-30, 0, 15),
  Vector3.new(-40, 0, 15),
  Vector3.new(-50, 0, 15),
  Vector3.new(-60, 0, 15),
Vector3.new(0, 0, -15),
  Vector3.new(10, 0, -15),
  Vector3.new(20, 0, -15),
  Vector3.new(30, 0, -15),
  Vector3.new(40, 0, -15),
  Vector3.new(50, 0, -15),
  Vector3.new(60, 0, -15),                      
  Vector3.new(-0, 0, -15),
  Vector3.new(-10, 0, -15),
  Vector3.new(-20, 0, -15),
  Vector3.new(-30, 0, -15),
  Vector3.new(-40, 0, -15),
  Vector3.new(-50, 0, -15),
  Vector3.new(-60, 0, -15),
  Vector3.new(0, 0, -30),
  Vector3.new(10, 0, -30),
  Vector3.new(20, 0, -30),
  Vector3.new(30, 0, -30),
  Vector3.new(40, 0, -30),
  Vector3.new(50, 0, -30),
  Vector3.new(60, 0, -30),                          
  Vector3.new(-0, 0, -30),
  Vector3.new(-10, 0, -30),
  Vector3.new(-20, 0, -30),
  Vector3.new(-30, 0, -30),
  Vector3.new(-40, 0, -30),
  Vector3.new(-50, 0, -30),
  Vector3.new(-60, 0, -30),
    Vector3.new(0, 0, -30),
  Vector3.new(10, 0, -45),
  Vector3.new(20, 0, -45),
  Vector3.new(30, 0, -45),
  Vector3.new(40, 0, -45),
  Vector3.new(50, 0, -45),
  Vector3.new(60, 0, -45),                          
  Vector3.new(-0, 0, -45),
  Vector3.new(-10, 0, -45),
  Vector3.new(-20, 0, -45),
  Vector3.new(-30, 0, -45),
  Vector3.new(-40, 0, -45),
  Vector3.new(-50, 0, -45),
  Vector3.new(-60, 0, -45),
    Vector3.new(10, 0, -60),
  Vector3.new(20, 0, -60),
  Vector3.new(30, 0, -60),
  Vector3.new(40, 0, -60),
  Vector3.new(50, 0, -60),
  Vector3.new(60, 0, -60),                          
  Vector3.new(-0, 0, -60),
  Vector3.new(-10, 0, -60),
  Vector3.new(-20, 0, -60),
  Vector3.new(-30, 0, -60),
  Vector3.new(-40, 0, -60),
  Vector3.new(-50, 0, -60),
  Vector3.new(-60, 0, -60),
  Vector3.new(10, 0, -75),
  Vector3.new(20, 0, -75),
  Vector3.new(30, 0, -75),
  Vector3.new(40, 0, -75),
  Vector3.new(50, 0, -75),
  Vector3.new(60, 0, -75),                          
  Vector3.new(-0, 0, -75),
  Vector3.new(-10, 0, -75),
  Vector3.new(-20, 0, -75),
  Vector3.new(-30, 0, -75),
  Vector3.new(-40, 0, -75),
  Vector3.new(-50, 0, -75),
  Vector3.new(-60, 0, -75),


     }
      for i, tool in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
          if tool:IsA("Tool") then
              tool.Parent = game.Players.LocalPlayer.Character
              local gripPosIndex = math.min(i, #GripPosTable)
              local gripPos = GripPosTable[gripPosIndex]
              
              if tool:IsDescendantOf(game.Players.LocalPlayer.Character) then
                  tool.GripPos = gripPos
              else
                  warn("Tool", tool.Name, "is not in character")
              end
          end
      end
    end
})

-- Button for Light Aura
ToolsTab:AddButton({
    Name = "Light Aura",
    Callback = function()
        nametools = "light Spray lel"
                oldcframe = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
game:GetService("StarterGui"):SetCore("SendNotification",{Title="Dupe Script",Text="Please do not equip any tools or unequip tools or click tools on inventory. It will break the script.", Button1 = "I understand" ,Duration=5})
                toolthatiwanttodupe = "FlashLight"
                tools = "FlashLight"
                if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
                        task.wait()
                        game.Players.LocalPlayer.Character.Humanoid.Sit = false
                end
                wait(0.1)
                local args = {
                        [1] = "ClearAllTools"
                }
                
                cleartoolremote:FireServer(unpack(args))
                if game:GetService("Workspace"):FindFirstChild("Camera") then
                        game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                for m=1,2 do task.wait()
                        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -490, 999999999.414, 0.974360406, -0.175734088, 0.14049761, -0.133441404, 0.0514053069, 0.989722729, -0.181150302, -0.983094692, 0.0266370922)
                        end
                        task.wait(0.2)
                        game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
                wait(0.3)
                duping = true
                for m=1, 124 do
                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                        if game:GetService("Workspace"):FindFirstChild("Camera") then
                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                        local args = {
                                [1] = "PickingTools",
                                [2] = toolthatiwanttodupe
                        }
                        
                        picktoolremote:InvokeServer(unpack(args))
                        game:GetService("Players").LocalPlayer.Backpack:WaitForChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                        wait()
                        game:GetService("Players").LocalPlayer.Character[toolthatiwanttodupe]:FindFirstChild("Handle").Name = "HÃ¢Â Â¥aÃ¢Â Â¥nÃ¢Â Â¥dÃ¢Â Â¥lÃ¢Â Â¥e"
                        game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Backpack
                        game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
                        repeat                 if game:GetService("Workspace"):FindFirstChild("Camera") then
                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end wait() until game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe) == nil
                end
                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") == nil
                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                toolgrip = true
                duping = false
                wait()
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:FindFirstChildOfClass("Humanoid")


print("done")
wait(1)
local GripPosTable = {
       Vector3.new(0, 0, 0),
  Vector3.new(10, 0, 0),
  Vector3.new(20, 0, 0),
  Vector3.new(30, 0, 0),
  Vector3.new(40, 0, 0),
  Vector3.new(50, 0, 0),
  Vector3.new(60, 0, 0),                      
  Vector3.new(-0, 0, 0),
  Vector3.new(-10, 0, 0),
  Vector3.new(-20, 0, 0),
  Vector3.new(-30, 0, 0),
  Vector3.new(-40, 0, 0),
  Vector3.new(-50, 0, 0),
  Vector3.new(-60, 0, 0),
                      Vector3.new(0, 0, 30),
  Vector3.new(10, 0, 30),
  Vector3.new(20, 0, 30),
  Vector3.new(30, 0, 30),
  Vector3.new(40, 0, 30),
  Vector3.new(50, 0, 30),
  Vector3.new(60, 0, 30),
  Vector3.new(-0, 0, 30),
  Vector3.new(-10, 0, 30),
  Vector3.new(-20, 0, 30),
  Vector3.new(-30, 0, 30),
  Vector3.new(-40, 0, 30),
  Vector3.new(-50, 0, 30),
  Vector3.new(-60, 0, 30),
                          Vector3.new(0, 0, 45),
  Vector3.new(10, 0, 45),
  Vector3.new(20, 0, 45),
  Vector3.new(30, 0, 45),
  Vector3.new(40, 0, 45),
  Vector3.new(50, 0, 45),
  Vector3.new(60, 0, 45),
  Vector3.new(-0, 0, 45),
  Vector3.new(-10, 0, 45),
  Vector3.new(-20, 0, 45),
  Vector3.new(-30, 0, 45),
  Vector3.new(-40, 0, 45),
  Vector3.new(-50, 0, 45),
  Vector3.new(-60, 0, 45),
  Vector3.new(0, 0, 15),
  Vector3.new(10, 0, 15),
  Vector3.new(20, 0, 15),
  Vector3.new(30, 0, 15),
  Vector3.new(40, 0, 15),
  Vector3.new(50, 0, 15),
  Vector3.new(60, 0, 15),                          
  Vector3.new(-0, 0, 15),
  Vector3.new(-10, 0, 15),
  Vector3.new(-20, 0, 15),
  Vector3.new(-30, 0, 15),
  Vector3.new(-40, 0, 15),
  Vector3.new(-50, 0, 15),
  Vector3.new(-60, 0, 15),
Vector3.new(0, 0, -15),
  Vector3.new(10, 0, -15),
  Vector3.new(20, 0, -15),
  Vector3.new(30, 0, -15),
  Vector3.new(40, 0, -15),
  Vector3.new(50, 0, -15),
  Vector3.new(60, 0, -15),                      
  Vector3.new(-0, 0, -15),
  Vector3.new(-10, 0, -15),
  Vector3.new(-20, 0, -15),
  Vector3.new(-30, 0, -15),
  Vector3.new(-40, 0, -15),
  Vector3.new(-50, 0, -15),
  Vector3.new(-60, 0, -15),
  Vector3.new(0, 0, -30),
  Vector3.new(10, 0, -30),
  Vector3.new(20, 0, -30),
  Vector3.new(30, 0, -30),
  Vector3.new(40, 0, -30),
  Vector3.new(50, 0, -30),
  Vector3.new(60, 0, -30),                          
  Vector3.new(-0, 0, -30),
  Vector3.new(-10, 0, -30),
  Vector3.new(-20, 0, -30),
  Vector3.new(-30, 0, -30),
  Vector3.new(-40, 0, -30),
  Vector3.new(-50, 0, -30),
  Vector3.new(-60, 0, -30),
    Vector3.new(0, 0, -30),
  Vector3.new(10, 0, -45),
  Vector3.new(20, 0, -45),
  Vector3.new(30, 0, -45),
  Vector3.new(40, 0, -45),
  Vector3.new(50, 0, -45),
  Vector3.new(60, 0, -45),                          
  Vector3.new(-0, 0, -45),
  Vector3.new(-10, 0, -45),
  Vector3.new(-20, 0, -45),
  Vector3.new(-30, 0, -45),
  Vector3.new(-40, 0, -45),
  Vector3.new(-50, 0, -45),
  Vector3.new(-60, 0, -45),
    Vector3.new(10, 0, -60),
  Vector3.new(20, 0, -60),
  Vector3.new(30, 0, -60),
  Vector3.new(40, 0, -60),
  Vector3.new(50, 0, -60),
  Vector3.new(60, 0, -60),                          
  Vector3.new(-0, 0, -60),
  Vector3.new(-10, 0, -60),
  Vector3.new(-20, 0, -60),
  Vector3.new(-30, 0, -60),
  Vector3.new(-40, 0, -60),
  Vector3.new(-50, 0, -60),
  Vector3.new(-60, 0, -60),
  Vector3.new(10, 0, -75),
  Vector3.new(20, 0, -75),
  Vector3.new(30, 0, -75),
  Vector3.new(40, 0, -75),
  Vector3.new(50, 0, -75),
  Vector3.new(60, 0, -75),                          
  Vector3.new(-0, 0, -75),
  Vector3.new(-10, 0, -75),
  Vector3.new(-20, 0, -75),
  Vector3.new(-30, 0, -75),
  Vector3.new(-40, 0, -75),
  Vector3.new(-50, 0, -75),
  Vector3.new(-60, 0, -75),


     }
      for i, tool in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
          if tool:IsA("Tool") then
              tool.Parent = game.Players.LocalPlayer.Character
              local gripPosIndex = math.min(i, #GripPosTable)
              local gripPos = GripPosTable[gripPosIndex]
              
              if tool:IsDescendantOf(game.Players.LocalPlayer.Character) then
                  tool.GripPos = gripPos
              else
                  warn("Tool", tool.Name, "is not in character")
              end
          end
      end
    end
})

-- Button for Smoke Aura
ToolsTab:AddButton({
    Name = "Smoke Aura",
    Callback = function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Dupe Script",
            Text = "Please do not equip any tools or unequip tools or click tools on inventory. It will break the script.",
            Button1 = "I understand",
            Duration = 5
        })
        local args = {
            [1] = "ClearAllTools"
        }
        cleartoolremote:FireServer(unpack(args))
        if game:GetService("Workspace"):FindFirstChild("Camera") then
            game:GetService("Workspace"):FindFirstChild("Camera"):Destroy()
        end
        wait(0.3)
        for i = 1, 124 do
            local args = {
                [1] = "PickingTools",
                [2] = "FireHose"
            }
            game:GetService("ReplicatedStorage").RE:FindFirstChild("1Too1l"):InvokeServer(unpack(args))
            local args = {
                [1] = "FireHose",
                [2] = "DestroyFireHose"
            }
            game:GetService("Players").LocalPlayer.Backpack.FireHose.ToolSound:FireServer(unpack(args))
        end
        local player = game.Players.LocalPlayer
        local character = player.Character or player.CharacterAdded:Wait()
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Health = 0
        end
        wait(8)
        local GripPosTable = {
            Vector3.new(0, 0, 0), Vector3.new(10, 0, 0), Vector3.new(20, 0, 0), Vector3.new(30, 0, 0),
            Vector3.new(40, 0, 0), Vector3.new(50, 0, 0), Vector3.new(60, 0, 0), Vector3.new(-0, 0, 0),
            Vector3.new(-10, 0, 0), Vector3.new(-20, 0, 0), Vector3.new(-30, 0, 0), Vector3.new(-40, 0, 0),
            Vector3.new(-50, 0, 0), Vector3.new(-60, 0, 0), Vector3.new(0, 0, 30), Vector3.new(10, 0, 30),
            Vector3.new(20, 0, 30), Vector3.new(30, 0, 30), Vector3.new(40, 0, 30), Vector3.new(50, 0, 30),
            Vector3.new(60, 0, 30), Vector3.new(-0, 0, 30), Vector3.new(-10, 0, 30), Vector3.new(-20, 0, 30),
            Vector3.new(-30, 0, 30), Vector3.new(-40, 0, 30), Vector3.new(-50, 0, 30), Vector3.new(-60, 0, 30),
            Vector3.new(0, 0, 45), Vector3.new(10, 0, 45), Vector3.new(20, 0, 45), Vector3.new(30, 0, 45),
            Vector3.new(40, 0, 45), Vector3.new(50, 0, 45), Vector3.new(60, 0, 45), Vector3.new(-0, 0, 45),
            Vector3.new(-10, 0, 45), Vector3.new(-20, 0, 45), Vector3.new(-30, 0, 45), Vector3.new(-40, 0, 45),
            Vector3.new(-50, 0, 45), Vector3.new(-60, 0, 45), Vector3.new(0, 0, 15), Vector3.new(10, 0, 15),
            Vector3.new(20, 0, 15), Vector3.new(30, 0, 15), Vector3.new(40, 0, 15), Vector3.new(50, 0, 15),
            Vector3.new(60, 0, 15), Vector3.new(-0, 0, 15), Vector3.new(-10, 0, 15), Vector3.new(-20, 0, 15),
            Vector3.new(-30, 0, 15), Vector3.new(-40, 0, 15), Vector3.new(-50, 0, 15), Vector3.new(-60, 0, 15),
            Vector3.new(0, 0, -15), Vector3.new(10, 0, -15), Vector3.new(20, 0, -15), Vector3.new(30, 0, -15),
            Vector3.new(40, 0, -15), Vector3.new(50, 0, -15), Vector3.new(60, 0, -15), Vector3.new(-0, 0, -15),
            Vector3.new(-10, 0, -15), Vector3.new(-20, 0, -15), Vector3.new(-30, 0, -15), Vector3.new(-40, 0, -15),
            Vector3.new(-50, 0, -15), Vector3.new(-60, 0, -15), Vector3.new(0, 0, -30), Vector3.new(10, 0, -30),
            Vector3.new(20, 0, -30), Vector3.new(30, 0, -30), Vector3.new(40, 0, -30), Vector3.new(50, 0, -30),
            Vector3.new(60, 0, -30), Vector3.new(-0, 0, -30), Vector3.new(-10, 0, -30), Vector3.new(-20, 0, -30),
            Vector3.new(-30, 0, -30), Vector3.new(-40, 0, -30), Vector3.new(-50, 0, -30), Vector3.new(-60, 0, -30),
            Vector3.new(0, 0, -30), Vector3.new(10, 0, -45), Vector3.new(20, 0, -45), Vector3.new(30, 0, -45),
            Vector3.new(40, 0, -45), Vector3.new(50, 0, -45), Vector3.new(60, 0, -45), Vector3.new(-0, 0, -45),
            Vector3.new(-10, 0, -45), Vector3.new(-20, 0, -45), Vector3.new(-30, 0, -45), Vector3.new(-40, 0, -45),
            Vector3.new(-50, 0, -45), Vector3.new(-60, 0, -45), Vector3.new(10, 0, -60), Vector3.new(20, 0, -60),
            Vector3.new(30, 0, -60), Vector3.new(40, 0, -60), Vector3.new(50, 0, -60), Vector3.new(60, 0, -60),
            Vector3.new(-0, 0, -60), Vector3.new(-10, 0, -60), Vector3.new(-20, 0, -60), Vector3.new(-30, 0, -60),
            Vector3.new(-40, 0, -60), Vector3.new(-50, 0, -60), Vector3.new(-60, 0, -60), Vector3.new(10, 0, -75),
            Vector3.new(20, 0, -75), Vector3.new(30, 0, -75), Vector3.new(40, 0, -75), Vector3.new(50, 0, -75),
            Vector3.new(60, 0, -75), Vector3.new(-0, 0, -75), Vector3.new(-10, 0, -75), Vector3.new(-20, 0, -75),
            Vector3.new(-30, 0, -75), Vector3.new(-40, 0, -75), Vector3.new(-50, 0, -75), Vector3.new(-60, 0, -75)
        }
        for i, tool in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
            if tool:IsA("Tool") then
                tool.Parent = game.Players.LocalPlayer.Character
                local gripPosIndex = math.min(i, #GripPosTable)
                local gripPos = GripPosTable[gripPosIndex]
                if tool:IsDescendantOf(game.Players.LocalPlayer.Character) then
                    tool.GripPos = gripPos
                else
                    warn("Tool ", tool.Name, " is not in the character.")
                end
            end
        end
    end
})

-- Section for Special Grip
Section = ToolsTab:AddSection({
    Name = "Special Grip"
})

-- Button for Black Bar
ToolsTab:AddButton({
    Name = "Black Bar",
    Callback = function()
                        oldcframe = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
                toolthatiwanttodupe = "Box"
                tools = "Box"
                if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
                        task.wait()
                        game.Players.LocalPlayer.Character.Humanoid.Sit = false
                end
                wait(0.1)
                local args = {
                        [1] = "ClearAllTools"
                }
                
                cleartoolremote:FireServer(unpack(args))
                if game:GetService("Workspace"):FindFirstChild("Camera") then
                        game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                for m=1,2 do task.wait()
                        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -490, 999999999.414, 0.974360406, -0.175734088, 0.14049761, -0.133441404, 0.0514053069, 0.989722729, -0.181150302, -0.983094692, 0.0266370922)
                        end
                        task.wait(0.2)
                        game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
                wait(0.3)
                duping = true
                for m=1, 76 do
                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                        if game:GetService("Workspace"):FindFirstChild("Camera") then
                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end
                        local args = {
                                [1] = "PickingTools",
                                [2] = toolthatiwanttodupe
                        }
                        
                        picktoolremote:InvokeServer(unpack(args))
                        game:GetService("Players").LocalPlayer.Backpack:WaitForChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
                        if duping == false then game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false return end
                        wait()
                        game:GetService("Players").LocalPlayer.Character[toolthatiwanttodupe]:FindFirstChild("Handle").Name = "Hâ ¥aâ ¥nâ ¥dâ ¥lâ ¥e"
                        game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Backpack
                        game:GetService("Players").LocalPlayer.Backpack:FindFirstChild(toolthatiwanttodupe).Parent = game.Players.LocalPlayer.Character
                        repeat                 if game:GetService("Workspace"):FindFirstChild("Camera") then
                                game:GetService("Workspace"):FindFirstChild("Camera"):Destroy() end wait() until game:GetService("Players").LocalPlayer.Character:FindFirstChild(toolthatiwanttodupe) == nil
                end
                game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") == nil
                repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                toolgrip = true
                duping = false
                wait(1)
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -1.5, 0)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, 0, 2)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, 0, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, 0, 6)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, 0, 8)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, 0, -8)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, 0, -6)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, 0, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, 0, -2)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -1, -10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -2, -10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -3, -10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -4, -10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -5, -10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -6, -10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -7, -10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -8, -10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -9, -10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -10, -10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -10.5, -9)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -10.5, -8)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -10.5, -6)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -10, -5)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -10.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -11.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -12.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -13.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -14.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -15.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -16.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -17.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -18.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -19.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -20.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -21.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -22.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -23.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -24.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -25.5, -4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -26, -3.5)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -27, -2.5)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -27, -1.5)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -27, -1.5)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -1, 10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -2, 10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -3, 10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -4, 10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -5, 10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -6, 10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -7, 10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -8, 10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -9, 10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -10, 10)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -10.5, 9)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -10.5, 8)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -10.5, 6)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -10, 5)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -10.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -11.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -12.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -13.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -14.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -15.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -16.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -17.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -18.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -19.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -20.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -21.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -22.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -23.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -24.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -25.5, 4)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -26, 3)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -27, 2)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Backpack[tools].Grip = CFrame.new(-0.784089804, 0.623452663, 0.928474426, 0.611631632, 0.0202812403, -0.790882647, 0.107864097, 0.988198876, 0.108758211, 0.783755124, -0.151827812, 0.602226019) + Vector3.new(0, -27, 0)
                game.Players.LocalPlayer.Backpack[tools].Name = "Big Black Dick Lmao"
                game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = oldcframe
                wait(0.5)
                for _, tool in ipairs(game:GetService("Players").LocalPlayer.Backpack:GetChildren()) do
                        if tool:IsA("Tool") then
                                if tool.Name == nametools then
                                 tool.Parent = game:GetService("Players").LocalPlayer.Character
                                end
                        end
                end
    end
})

local UniversalTab = Window:MakeTab({"Scripts Universais", "plane"})

-- Seção para Scripts Universais
Section = UniversalTab:AddSection({
    Name = "Scripts Universais"
})

-- Botão para Rael Hub Brook
UniversalTab:AddButton({
    Name = "Rael Hub Brook",
    Callback = function()
        loadstring(game:HttpGet("https://rawscripts.net/raw/The-Mimic-Rael-Hub-20921"))()
    end
})

-- Botão para ShiftLock
UniversalTab:AddButton({
    Name = "ShiftLock",
    Callback = function()
        loadstring(game:HttpGet("https://pastebin.com/raw/N2tiHgyv"))()
    end
})

-- Botão para Ghost Hub
UniversalTab:AddButton({
    Name = "Ghost Hub",
    Callback = function()
        loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-GhostHub-16534"))()
    end
})

-- Botão para Infinite Yield
UniversalTab:AddButton({
    Name = "InfiniteYield - Cmd",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
    end
})

-- Botão para TP Tool
UniversalTab:AddButton({
    Name = "TP Tool",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/err0r129/KptHadesBlair/main/Bao.lua"))()
    end
})

-- Botão para Fly Gui
UniversalTab:AddButton({
    Name = "Fly Gui",
    Callback = function()
        loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Fly-v3-7412"))()
    end
})

-- Botão para Nameless Admin 
UniversalTab:AddButton({
    Name = "Nameless Admin - Cmd",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/FilteringEnabled/NamelessAdmin/main/Source"))()
    end
})


UniversalTab:AddButton({
    Name = "Telekinesis",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/SAZXHUB/Control-update/main/README.md", true))()
    end
})


--==================================================================--
-- ABAS NOVAS: EFEITOS VISUAIS / CONFIGURACAO / PROTECAO
--==================================================================--
do
    local Players          = game:GetService("Players")
    local RunService       = game:GetService("RunService")
    local CoreGui          = game:GetService("CoreGui")
    local VirtualUser      = game:GetService("VirtualUser")
    local StarterGui       = game:GetService("StarterGui")
    local LP               = Players.LocalPlayer
    local HUB_NAME         = "Fantasma1l Hub"

    local function notify(t, m, d)
        pcall(function() StarterGui:SetCore("SendNotification", {Title = t, Text = m, Duration = d or 4}) end)
    end

    ----------------------------------------------------------------
    -- UIC: helpers visuais (acham a janela do hub e aplicam efeitos)
    ----------------------------------------------------------------
    local UIC = { Redz = Libary, BgTransp = 0.35, ready = false }
    task.delay(4, function() UIC.ready = true end)
    local resolveImage = F1L.resolveImage

    local function guiRoots()
        local r = {}
        pcall(function() if gethui then table.insert(r, gethui()) end end)
        table.insert(r, CoreGui)
        pcall(function() table.insert(r, LP:FindFirstChild("PlayerGui")) end)
        return r
    end

    -- fallback: acha a janela pelo texto "fantasma1l" (maior Frame do ScreenGui)
    local function findMainByText()
        for _, root in ipairs(guiRoots()) do
            for _, g in ipairs(root:GetChildren()) do
                if g:IsA("ScreenGui") and g.Name ~= "F1L_LoadingScreen" then
                    local found = false
                    for _, d in ipairs(g:GetDescendants()) do
                        if d:IsA("TextLabel") and d.Text and string.find(d.Text:lower(), "fantasma1l") then
                            found = true break
                        end
                    end
                    if found then
                        local best, area = nil, 0
                        for _, d in ipairs(g:GetDescendants()) do
                            if d:IsA("Frame") then
                                local ar = d.AbsoluteSize.X * d.AbsoluteSize.Y
                                if ar > area then best, area = d, ar end
                            end
                        end
                        if best then return best, g end
                    end
                end
            end
        end
    end

    -- acha o "Hub" da Library (mesmo metodo do hub original); se nao achar, usa o fallback
    function UIC.getHub()
        for _, r in ipairs(guiRoots()) do
            if r then
                local d = r:FindFirstChild("redz Library V5")
                if d and d:FindFirstChild("Hub") then return d.Hub, d end
                for _, g in ipairs(r:GetDescendants()) do
                    if g:IsA("ScreenGui") and g:FindFirstChild("Hub") then return g.Hub, g end
                end
            end
        end
        return findMainByText()
    end

    local function warnNoHub()
        if UIC.ready then notify(HUB_NAME, "Janela do hub nao encontrada.", 3) end
    end

    function UIC.setBackground(id)
        local hub = UIC.getHub()
        if not hub then warnNoHub() return end
        local old = hub:FindFirstChild("FantasmaBackground")
        if old then old:Destroy() end
        if not id or id == "" then hub.BackgroundTransparency = 0.03 return end
        hub.BackgroundTransparency = 1
        hub.ClipsDescendants = false
        local img = Instance.new("ImageLabel")
        img.Name = "FantasmaBackground"
        img.Size = UDim2.fromScale(1, 1)
        img.Position = UDim2.fromScale(0, 0)
        img.BackgroundTransparency = 1
        img.Image = resolveImage(id)
        img.ImageTransparency = UIC.BgTransp
        img.ScaleType = Enum.ScaleType.Crop
        img.ZIndex = 0
        img.Active = false
        img.Parent = hub
        Instance.new("UICorner", img).CornerRadius = UDim.new(0, 16)
    end

    function UIC.setBgTransp(v)
        UIC.BgTransp = math.clamp(tonumber(v) or 0.35, 0, 0.95)
        local hub = UIC.getHub()
        local img = hub and hub:FindFirstChild("FantasmaBackground")
        if img then img.ImageTransparency = UIC.BgTransp end
    end

    function UIC.setTitleIcon(id)
        local hub = UIC.getHub()
        if not hub then return end
        local comp = hub:FindFirstChild("Components")
        local top = comp and comp:FindFirstChild("Top Bar")
        local ttl = top and top:FindFirstChild("Title")
        local parent = top or hub
        local old = parent:FindFirstChild("FantasmaTitleIcon")
        if old then old:Destroy() end
        local icon = Instance.new("ImageLabel")
        icon.Name = "FantasmaTitleIcon"
        icon.Size = UDim2.fromOffset(24, 24)
        if top then
            icon.Position = UDim2.new(0, 8, 0.5, 0)
            icon.AnchorPoint = Vector2.new(0, 0.5)
        else
            icon.Position = UDim2.new(0, 8, 0, 6)
        end
        icon.BackgroundTransparency = 1
        icon.Image = resolveImage(id)
        icon.ZIndex = 50
        icon.Parent = parent
        Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 6)
        if ttl then ttl.Position = UDim2.new(0, 42, 0.5, 0) end
    end

    function UIC.setEffect(id)
        local hub, scr = UIC.getHub()
        if not hub then warnNoHub() return end
        scr = scr or hub:FindFirstAncestorOfClass("ScreenGui")
        if scr then
            for _, o in ipairs(scr:GetDescendants()) do
                if o.Name == "FantasmaWindowEffect" then o:Destroy() end
            end
        end
        if not id or id == "" then return end
        local tex = resolveImage(id)
        local function dec(g, sc, z)
            local e = Instance.new("ImageLabel")
            e.Name = "FantasmaWindowEffect"
            e.AnchorPoint = Vector2.new(0.5, 0.5)
            e.Position = UDim2.fromScale(0.5, 0.5)
            e.Size = UDim2.fromScale(sc, sc)
            e.BackgroundTransparency = 1
            e.Image = tex
            e.ScaleType = Enum.ScaleType.Fit
            e.ZIndex = z
            e.Active = false
            e.Parent = g
        end
        hub.ClipsDescendants = false
        dec(hub, 1.22, 0)
        if scr then
            for _, o in ipairs(scr:GetChildren()) do
                if o:IsA("ImageButton") and o ~= hub then dec(o, 1.8, 0) end
            end
        end
    end

    -- aplica o degrade: via tema da Library E direto na janela (funciona nos dois casos)
    local function applyHubGradient(c1, c2, mid, light)
        local id = "F1L_G_" .. tostring(math.floor(c1.R * 255)) .. tostring(math.floor(c2.B * 255)) .. tostring(math.floor(c2.G * 255))
        if UIC.Redz and UIC.Redz.Themes and UIC.Redz.SetTheme then
            UIC.Redz.Themes[id] = {
                ["Color Hub 1"] = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, c1),
                    ColorSequenceKeypoint.new(0.5, mid),
                    ColorSequenceKeypoint.new(1, c2),
                }),
                ["Color Hub 2"] = c2:Lerp(Color3.new(0, 0, 0), 0.78),
                ["Color Stroke"] = c1:Lerp(Color3.new(0, 0, 0), 0.25),
                ["Color Theme"] = c1,
                ["Color Text"] = light and Color3.fromRGB(20, 20, 26) or Color3.fromRGB(245, 245, 245),
                ["Color Dark Text"] = light and Color3.fromRGB(70, 70, 80) or Color3.fromRGB(185, 185, 195),
            }
            pcall(function() UIC.Redz:SetTheme(id) end)
        end
        task.delay(0.3, function()
            local hub = UIC.getHub()
            if not hub then return end
            local seq = ColorSequence.new({
                ColorSequenceKeypoint.new(0, c1),
                ColorSequenceKeypoint.new(0.5, mid),
                ColorSequenceKeypoint.new(1, c2),
            })
            local old = hub:FindFirstChild("F1L_HubGrad")
            if old then old:Destroy() end
            -- se a Library ja tem um degrade proprio na janela, troca a cor dele (evita escurecer em dobro)
            local own
            for _, c in ipairs(hub:GetChildren()) do
                if c:IsA("UIGradient") then own = c break end
            end
            hub.BackgroundColor3 = Color3.new(1, 1, 1)
            if not hub:FindFirstChild("FantasmaBackground") then hub.BackgroundTransparency = 0 end
            if own then
                own.Color = seq
            else
                hub.BackgroundColor3 = c1
                local ug = Instance.new("UIGradient")
                ug.Name = "F1L_HubGrad"
                ug.Color = seq
                ug.Rotation = 135
                ug.Parent = hub
            end
        end)
    end

    local themeColors = {
        Vermelho = Color3.fromRGB(235, 25, 45),
        Azul     = Color3.fromRGB(35, 120, 255),
        Amarelo  = Color3.fromRGB(255, 205, 25),
        Preto    = Color3.fromRGB(75, 75, 85),
        Cinza    = Color3.fromRGB(145, 145, 155),
    }
    function UIC.applyTheme(name)
        local acc = themeColors[name]
        if not acc then return end
        local dark = Color3.fromRGB(5, 5, 8)
        applyHubGradient(acc, acc:Lerp(Color3.new(0, 0, 0), 0.55), dark, false)
    end

    UIC.GRADS = {
        { "Roxo e Azul",        Color3.fromRGB(125, 45, 225), Color3.fromRGB(30, 90, 235) },
        { "Vermelho e Laranja", Color3.fromRGB(230, 30, 55),  Color3.fromRGB(255, 145, 30) },
        { "Verde e Ciano",      Color3.fromRGB(30, 200, 110), Color3.fromRGB(20, 170, 225) },
        { "Rosa e Roxo",        Color3.fromRGB(240, 70, 170), Color3.fromRGB(130, 60, 230) },
        { "Dourado e Preto",    Color3.fromRGB(255, 200, 40), Color3.fromRGB(10, 10, 12) },
        { "Azul e Ciano",       Color3.fromRGB(30, 80, 235),  Color3.fromRGB(40, 220, 230) },
        { "Preto e Roxo",       Color3.fromRGB(8, 8, 12),     Color3.fromRGB(145, 70, 235) },
        { "Por do Sol",         Color3.fromRGB(255, 94, 98),  Color3.fromRGB(255, 195, 113) },
        { "Oceano",             Color3.fromRGB(0, 60, 130),   Color3.fromRGB(0, 205, 205) },
        { "Branco e Cinza",     Color3.fromRGB(245, 245, 250), Color3.fromRGB(120, 125, 140), true },
    }
    function UIC.gradNames()
        local n = {}
        for _, g in ipairs(UIC.GRADS) do table.insert(n, g[1]) end
        return n
    end
    function UIC.applyRealGradient(name)
        for _, g in ipairs(UIC.GRADS) do
            if g[1] == name then
                local mid = g[2]:Lerp(g[3], 0.5):Lerp(Color3.new(0, 0, 0), 0.3)
                applyHubGradient(g[2], g[3], mid, g[4])
                if UIC.ready then notify("Config", "Degrade aplicado: " .. name, 3) end
                return
            end
        end
    end

    ----------------------------------------------------------------
    -- ABA: EFEITOS VISUAIS
    ----------------------------------------------------------------
    local VisualsTab = Window:MakeTab({"Efeitos Visuais", "eye"})

    VisualsTab:AddSection({"Efeitos na Janela"})
    VisualsTab:AddDropdown({
        Name = "Efeito ao Redor",
        Options = {"Nenhum", "Kamui Roxo", "Efeito Azul"},
        Default = "Nenhum",
        Callback = function(v)
            local ids = {["Kamui Roxo"] = "110456504694881", ["Efeito Azul"] = "135653661483044"}
            UIC.setEffect(ids[v])
        end
    })
    VisualsTab:AddButton({"Efeito Kamui", function() UIC.setEffect("110456504694881") end})
    VisualsTab:AddButton({"Efeito Azul",  function() UIC.setEffect("135653661483044") end})
    VisualsTab:AddButton({"Remover Efeito", function() UIC.setEffect("") end})

    VisualsTab:AddSection({"Fundos"})
    VisualsTab:AddButton({"Fundo 1", function() UIC.setBackground("123754864736277") end})
    VisualsTab:AddButton({"Fundo 2", function() UIC.setBackground("121502907054918") end})
    VisualsTab:AddButton({"Janelas", function() UIC.setBackground("81149055236435") end})
    VisualsTab:AddButton({"Remover Fundo", function() UIC.setBackground("") end})

    task.delay(1.5, function() pcall(UIC.setTitleIcon, "81149055236435") end)

    ----------------------------------------------------------------
    -- ABA: CONFIGURACAO
    ----------------------------------------------------------------
    local ConfigTab = Window:MakeTab({"Configuracao", "settings"})

    ConfigTab:AddSection({"Tema do Hub"})
    ConfigTab:AddDropdown({
        Name = "Cor com Degrade de Preto",
        Options = {"Vermelho", "Azul", "Amarelo", "Preto", "Cinza"},
        Default = "Preto",
        Callback = function(v) UIC.applyTheme(v) end
    })

    ConfigTab:AddSection({"Cor de Fundo do Hub (Degrade)"})
    ConfigTab:AddDropdown({
        Name = "Degrade do fundo",
        Options = UIC.gradNames(),
        Default = "Roxo e Azul",
        Callback = function(v) UIC.applyRealGradient(v) end
    })
    ConfigTab:AddParagraph({"O que faz", "Muda a cor de fundo do hub com um degrade de duas cores. Escolha na lista."})

    ConfigTab:AddSection({"Fundo da Janela"})
    local function bgId(n)
        local ids = {["Fundo 1"] = "123754864736277", ["Fundo 2"] = "121502907054918", ["Janelas"] = "81149055236435"}
        return ids[n]
    end
    ConfigTab:AddDropdown({
        Name = "Imagem de Fundo",
        Options = {"Nenhum", "Fundo 1", "Fundo 2", "Janelas"},
        Default = "Nenhum",
        Callback = function(v) UIC.setBackground(bgId(v)) end
    })
    ConfigTab:AddSlider({
        Name = "Transparencia do Fundo",
        Min = 0, Max = 95, Default = 35,
        Callback = function(v) UIC.setBgTransp((tonumber(v) or 35) / 100) end
    })
    ConfigTab:AddButton({"Remover Fundo",   function() UIC.setBackground("") end})
    ConfigTab:AddButton({"Icone no Titulo", function() UIC.setTitleIcon("81149055236435") end})

    ----------------------------------------------------------------
    -- ABA: PROTECAO
    ----------------------------------------------------------------
    local TabProt = Window:MakeTab({"Protecao", "shield"})
    local Lighting = game:GetService("Lighting")
    local LocalPlayer = Players.LocalPlayer
    local function getHRP()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    -- PROTECAO
    local PROT = { antiSit = false, antiFling = false, antiLag = false, conns = {} }
    TabProt:AddSection({ "Anti-Lag do Cliente" })
    TabProt:AddToggle({ Name = "Ativar Anti-Lag", Default = false, Callback = function(v)
        PROT.antiLag = v
        if v then
            pcall(function()
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
                Lighting.GlobalShadows = false Lighting.FogEnd = 9e9
                for _, o in ipairs(workspace:GetDescendants()) do
                    if o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Smoke") or o:IsA("Fire") or o:IsA("Sparkles") then
                        o.Enabled = false
                    end
                end
            end)
            notify("Anti-Lag","Otimizacoes ativadas!")
        else
            pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic Lighting.GlobalShadows = true end)
            notify("Anti-Lag","Desativado.")
        end
    end })
    TabProt:AddSection({ "Anti-Sit" })
    TabProt:AddToggle({ Name = "Ativar Anti-Sit", Default = false, Callback = function(v)
        PROT.antiSit = v
        if not v then return end
        local conn = RunService.Heartbeat:Connect(function()
            if not PROT.antiSit or F1L.sitPaused then return end
            local character = LocalPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Sit then
                humanoid.Sit = false
                humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
        end)
        table.insert(PROT.conns, conn)
    end })
    TabProt:AddSection({ "Anti-Fling" })
    TabProt:AddToggle({ Name = "Ativar Anti-Fling", Default = false, Callback = function(v)
        PROT.antiFling = v
        if not v then return end
        local conn = RunService.Heartbeat:Connect(function()
            if not PROT.antiFling then return end
            local hrp = getHRP()
            if not hrp then return end
            local velocity = hrp.AssemblyLinearVelocity
            if velocity.Magnitude > 500 or velocity.Y < -300 or velocity.Y > 500 then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end
        end)
        table.insert(PROT.conns, conn)
    end })
    TabProt:AddButton({ "Desativar Toda a Protecao", function()
        for _, conn in ipairs(PROT.conns) do pcall(function() conn:Disconnect() end) end
        PROT.conns = {} PROT.antiSit = false PROT.antiFling = false PROT.antiLag = false
        notify("Protecao","Toda a protecao foi desativada.")
    end })

    notify(HUB_NAME, "Abas Efeitos Visuais, Configuracao e Protecao carregadas!", 4)
end

-- fecha a tela de carregamento (hub montado)
if F1L.finishLoading then task.spawn(F1L.finishLoading) end

]=====]
