local F1L = { IS_ADMIN = false, MY_ROLE = "Utilizador Comum", DETECT_REASON = "Sem Painel Admin",
    HUB_NAME = "Fantasma1l Hub", EXECUTOR = "desconhecido", sitPaused = false }
if not getgenv then getgenv = function() return _G end end

-- Marcador que o Admin procura para saber que o Fantasma1l Hub normal esta rodando
task.spawn(function()
    pcall(function()
        local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui", 15)
        if pg then
            local m = pg:FindFirstChild("NightHubRuntime") or Instance.new("Folder")
            m.Name = "NightHubRuntime"
            m:SetAttribute("Active", true)
            m.Parent = pg
        end
    end)

    -- abre o Painel Admin (so aparece para quem esta na lista de autorizados do Admin)
    local ADMIN_URL = "https://raw.githubusercontent.com/feijaocomfarinha869-collab/Fantasma1l-hub/refs/heads/main/Fantasma1l%20ADMIN.lua"
    task.wait(3)
    local okA, errA = pcall(function() loadstring(game:HttpGet(ADMIN_URL))() end)
    if not okA then warn("[Fantasma1l Hub] Nao consegui abrir o Painel Admin: " .. tostring(errA)) end
end)
do
    local Players      = game:GetService("Players")
    local StarterGui   = game:GetService("StarterGui")
    local HttpService  = game:GetService("HttpService")
    local TweenService = game:GetService("TweenService")
    local MarketplaceService = game:GetService("MarketplaceService")
    local LocalPlayer  = Players.LocalPlayer

    local WEBHOOK_URL = "https://discord.com/api/webhooks/1578891056395591710/pwq59MtrCWfao2eb0rsvTUjT8aAlXKOwEejdlYuzzMq1hjgNZADQfvnvIUvgyTrr3vfc"
    local DISCORD_URL = "https://discord.gg/bXuvVw76B"
    local BG_NUM      = "120800862856498"
    local BG_ID       = "rbxassetid://" .. BG_NUM

    pcall(function() if identifyexecutor then F1L.EXECUTOR = tostring(identifyexecutor()) end end)
    local EXECUTOR   = F1L.EXECUTOR
    local IS_ARCEUS  = EXECUTOR:lower():find("delta") ~= nil
    local HUB_NAME   = F1L.HUB_NAME

    -- ── notificacao propria (redonda, dark) ───────────────────
    -- a notificacao nativa do Roblox (StarterGui:SetCore) e desenhada pelo
    -- proprio Roblox e nao pode ser restilizada (sem cantos redondos, sem
    -- cor escura); por isso criamos uma popup nossa, num ScreenGui a parte.
    local NotifyGui
    local function getProtectedParent()
        local ok, hui = pcall(function() return gethui and gethui() end)
        if ok and hui then return hui end
        local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
        if ok2 and cg then return cg end
        return LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
    end
    local function ensureNotifyGui()
        if NotifyGui and NotifyGui.Parent then return NotifyGui end
        NotifyGui = Instance.new("ScreenGui")
        NotifyGui.Name = "F1L_Notify"
        NotifyGui.ResetOnSpawn = false
        NotifyGui.IgnoreGuiInset = true
        NotifyGui.DisplayOrder = 6000
        pcall(function() NotifyGui.Parent = getProtectedParent() end)
        local list = Instance.new("UIListLayout", NotifyGui)
        list.Name = "List"
        list.SortOrder = Enum.SortOrder.LayoutOrder
        list.Padding = UDim.new(0, 8)
        list.HorizontalAlignment = Enum.HorizontalAlignment.Right
        list.VerticalAlignment = Enum.VerticalAlignment.Top
        return NotifyGui
    end
    local function notify(title, text, duration)
        pcall(function()
            if F1L.tr then title = F1L.tr(title) text = F1L.tr(text) end
            local gui = ensureNotifyGui()
            duration = duration or 5

            local card = Instance.new("Frame")
            card.Size = UDim2.new(0, 300, 0, 0)
            card.AutomaticSize = Enum.AutomaticSize.Y
            card.Position = UDim2.new(1, -16, 0, 50)
            card.AnchorPoint = Vector2.new(1, 0)
            card.BackgroundColor3 = Color3.fromRGB(18, 14, 30)
            card.BackgroundTransparency = 1
            card.BorderSizePixel = 0
            card.ClipsDescendants = true
            card.Parent = gui

            local corner = Instance.new("UICorner", card)
            corner.CornerRadius = UDim.new(0, 14)
            local stroke = Instance.new("UIStroke", card)
            stroke.Color = Color3.fromRGB(140, 60, 240)
            stroke.Thickness = 1.2
            stroke.Transparency = 1
            local pad = Instance.new("UIPadding", card)
            pad.PaddingTop = UDim.new(0, 12) pad.PaddingBottom = UDim.new(0, 12)
            pad.PaddingLeft = UDim.new(0, 14) pad.PaddingRight = UDim.new(0, 14)
            local vlist = Instance.new("UIListLayout", card)
            vlist.SortOrder = Enum.SortOrder.LayoutOrder
            vlist.Padding = UDim.new(0, 4)

            local titleLbl = Instance.new("TextLabel")
            titleLbl.BackgroundTransparency = 1
            titleLbl.Size = UDim2.new(1, 0, 0, 18)
            titleLbl.Font = Enum.Font.GothamBold
            titleLbl.TextSize = 14
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left
            titleLbl.TextColor3 = Color3.fromRGB(210, 170, 255)
            titleLbl.TextTransparency = 1
            titleLbl.Text = tostring(title or HUB_NAME)
            titleLbl.Parent = card

            local textLbl = Instance.new("TextLabel")
            textLbl.BackgroundTransparency = 1
            textLbl.Size = UDim2.new(1, 0, 0, 0)
            textLbl.AutomaticSize = Enum.AutomaticSize.Y
            textLbl.Font = Enum.Font.Gotham
            textLbl.TextSize = 13
            textLbl.TextWrapped = true
            textLbl.TextXAlignment = Enum.TextXAlignment.Left
            textLbl.TextColor3 = Color3.fromRGB(225, 220, 235)
            textLbl.TextTransparency = 1
            textLbl.Text = tostring(text or "")
            textLbl.Parent = card

            local function fade(goal, time)
                TweenService:Create(card, TweenInfo.new(time, Enum.EasingStyle.Quad), { BackgroundTransparency = goal }):Play()
                TweenService:Create(stroke, TweenInfo.new(time, Enum.EasingStyle.Quad), { Transparency = goal == 1 and 1 or 0.2 }):Play()
                TweenService:Create(titleLbl, TweenInfo.new(time, Enum.EasingStyle.Quad), { TextTransparency = goal }):Play()
                TweenService:Create(textLbl, TweenInfo.new(time, Enum.EasingStyle.Quad), { TextTransparency = goal }):Play()
            end
            fade(0.08, 0.18)
            task.delay(duration, function()
                if card and card.Parent then
                    fade(1, 0.35)
                    task.delay(0.35, function() if card then card:Destroy() end end)
                end
            end)
        end)
    end
    F1L.notify = notify

    -- ── requisicao http / imagens ─────────────────────────────
    local imgCache = {}
    local function httpRequest(url)
        local req = syn and syn.request or http and http.request
            or http_request or fluxus and fluxus.request or request
        if not req then return nil end
        local ok, res = pcall(function() return req({ Url = url, Method = "GET" }) end)
        if ok and res and res.Body then return res.Body end
        return nil
    end
    local function resolveImage(id)
        local clean = tostring(id or ""):match("%d+")
        if not clean then return "" end
        if imgCache[clean] then return imgCache[clean] end
        local direct = "rbxassetid://" .. clean
        local result = direct
        local okInfo, info = pcall(function() return MarketplaceService:GetProductInfo(tonumber(clean)) end)
        if okInfo and info and info.AssetTypeId == 1 then
            result = direct
        else
            pcall(function()
                local objs = game:GetObjects(direct)
                local o = objs and objs[1]
                if o then
                    local tex
                    if o:IsA("Decal") or o:IsA("Texture") then tex = o.Texture
                    elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then tex = o.Image
                    else
                        local d = o:FindFirstChildWhichIsA("Decal", true) or o:FindFirstChildWhichIsA("Texture", true)
                        if d then tex = d.Texture end
                    end
                    if tex and tex ~= "" then result = tex end
                    pcall(function() o:Destroy() end)
                end
            end)
            if result == direct then
                pcall(function()
                    local body = httpRequest("https://www.roblox.com/asset-thumbnail/json?assetId=" .. clean .. "&w=420&h=420")
                    if body then
                        local okJ, d = pcall(function() return HttpService:JSONDecode(body) end)
                        if okJ and d and d.Url and d.Url ~= "" then result = d.Url end
                    end
                end)
            end
        end
        imgCache[clean] = result
        return result
    end
    F1L.resolveImage = resolveImage

    -- ── cargo ─────────────────────────────────────────────────
    local function detectarHub()
        local isOwner = string.lower(LocalPlayer.Name) == "renegado6661l"
        local temWind = false
        pcall(function()
            if (getgenv and getgenv().WindUI) or _G.WindUI then temWind = true end
        end)
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if not temWind and pg then
            for _, g in ipairs(pg:GetDescendants()) do
                local txt = ""
                if g:IsA("TextLabel") or g:IsA("TextButton") or g:IsA("TextBox") then
                    txt = g.Text:lower()
                end
                if txt:find("administrator version") or txt:find("renegado6661l")
                    or g.Name:lower():find("windui") or txt:find("fantasma1l hub") then
                    temWind = true break
                end
            end
        end
        if temWind then
            if isOwner then return true, "Painel Admin Ativo", "DONO (renegado6661l)" end
            return true, "Painel Admin Ativo", "Admin / VIP"
        end
        return false, "Sem Painel Admin", "Utilizador Comum"
    end
    F1L.IS_ADMIN, F1L.DETECT_REASON, F1L.MY_ROLE = detectarHub()
    local IS_ADMIN, MY_ROLE, DETECT_REASON = F1L.IS_ADMIN, F1L.MY_ROLE, F1L.DETECT_REASON

    local function getRoleColor()
        local n = string.lower(LocalPlayer.Name)
        if n == "renegado6661l"     then return 0xFFD700 end
        if MY_ROLE:find("SUB DONO") then return 0xC084FC end
        if IS_ADMIN                  then return 0xFF4444 end
        return 0x4ADE80
    end
    local function getRoleBadge()
        local n = string.lower(LocalPlayer.Name)
        if n == "renegado6661l"     then return "DONO SUPREMO"  end
        if MY_ROLE:find("SUB DONO") then return "SUB DONO"      end
        if IS_ADMIN                 then return "ADMINISTRADOR" end
        return "Utilizador"
    end
    F1L.getRoleBadge = getRoleBadge

    -- ── avatar + webhook ──────────────────────────────────────
    local function getAvatarUrl()
        local def = "https://www.roblox.com/headshot-thumbnail/image?userId="
            .. LocalPlayer.UserId .. "&width=420&height=420&format=png"
        local req = syn and syn.request or http and http.request
            or http_request or fluxus and fluxus.request or request
        if not req then return def end
        local ok, res = pcall(function()
            return req({ Url = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds="
                .. LocalPlayer.UserId .. "&size=420x420&format=Png", Method = "GET" })
        end)
        if ok and res and res.Body then
            local ok2, d = pcall(function() return HttpService:JSONDecode(res.Body) end)
            if ok2 and d and d.data and d.data[1] then return d.data[1].imageUrl end
        end
        return def
    end

    local function sendWebhook()
        if WEBHOOK_URL == "" or WEBHOOK_URL:find("COLE_SEU") then return end
        task.spawn(function()
            pcall(function()
                local exName = EXECUTOR
                local joinLink = "https://www.roblox.com/games/start?placeId="
                    .. game.PlaceId .. "&launchData=" .. tostring(game.JobId)
                local color   = getRoleColor()
                local badge   = getRoleBadge()
                local avatar  = getAvatarUrl()
                local isOwner = string.lower(LocalPlayer.Name) == "renegado6661l"
                -- tema de Natal: vermelho Papai Noel, emojis e textos festivos
                local SANTA_RED = 0xD42426
                local embedTitle
                if isOwner then
                    embedTitle = "🎅 FANTASMA1L HUB 🎄\n👑 O DONO entrou no jogo!"
                elseif IS_ADMIN then
                    embedTitle = "🎅 FANTASMA1L HUB 🎄\n🛡️ Administrador entrou no servidor!"
                else
                    embedTitle = "🎅 FANTASMA1L HUB 🎄\n🎁 Novo presente: execucao detectada!"
                end
                local data = {
                    username   = "🎅 Papai Noel · Fantasma1l Hub",
                    avatar_url = avatar,
                    embeds = {{
                        title       = embedTitle,
                        description = "❄️ ═══════ 🎄 ═══════ ❄️\n🔔 *Ho ho ho! Alguem abriu o hub!* 🔔",
                        color       = isOwner and 0xFFD700 or SANTA_RED,
                        thumbnail   = { url = avatar },
                        fields = {
                            { name = isOwner and "👑 Proprietario" or (IS_ADMIN and "🛡️ Administrador" or "🎅 Jogador"),
                              value = "**"..LocalPlayer.Name.."** *(@"..LocalPlayer.DisplayName..")*", inline = true },
                            { name = "🆔 User ID",   value = "`"..LocalPlayer.UserId.."`", inline = true },
                            { name = "⭐ Cargo",     value = badge, inline = false },
                            { name = "🎮 Executor",  value = "`"..exName.."`", inline = true },
                            { name = "🎄 Hub",       value = "`Fantasma1l Hub · BH v9.7`", inline = true },
                            { name = "🎁 Painel Admin", value = IS_ADMIN and ("Ativo — "..DETECT_REASON) or "Nao detectado", inline = false },
                            { name = "🦌 Place ID",  value = "`"..game.PlaceId.."`", inline = true },
                            { name = "⛄ Server Job", value = "`"..tostring(game.JobId):sub(1,24).."...`", inline = true },
                            { name = "🔔 Acesso Rapido",
                              value = "[🎅 Entrar no Servidor]("..joinLink..")  ·  [❄️ Discord]("..DISCORD_URL..")", inline = false },
                        },
                        footer = {
                            text     = "🎅 Feliz Natal! · Fantasma1l Hub · BH v9.7  |  "..os.date("!%d/%m/%Y %H:%M UTC"),
                            icon_url = "https://www.roblox.com/headshot-thumbnail/image?userId="..LocalPlayer.UserId.."&width=48&height=48&format=png"
                        },
                        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
                    }}
                }
                local req2 = syn and syn.request or http and http.request
                    or http_request or fluxus and fluxus.request or request
                if req2 then
                    req2({ Url = WEBHOOK_URL, Method = "POST",
                        Headers = { ["Content-Type"] = "application/json" },
                        Body    = HttpService:JSONEncode(data) })
                end
            end)
        end)
    end

    -- ── tela de carregamento (personagem do jogador + nome animado) ──
    local function buildCharacterView(parent)
        local vp = Instance.new("ViewportFrame")
        vp.Size = UDim2.fromOffset(180, 215)
        vp.AnchorPoint = Vector2.new(0.5, 0)
        vp.Position = UDim2.new(0.5, 0, 0, 20)
        vp.BackgroundTransparency = 1
        vp.Ambient = Color3.fromRGB(190, 185, 215)
        vp.LightColor = Color3.fromRGB(255, 255, 255)
        vp.ZIndex = 5
        vp.Parent = parent

        local ok = pcall(function()
            local cam = Instance.new("Camera")
            cam.FieldOfView = 34
            cam.Parent = vp
            vp.CurrentCamera = cam
            local world = Instance.new("WorldModel")
            world.Parent = vp

            local src = LocalPlayer.Character
            assert(src, "sem personagem")
            src.Archivable = true
            local model = src:Clone()
            assert(model, "sem clone")
            local kill = {}
            for _, d in ipairs(model:GetDescendants()) do
                if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("BillboardGui") then table.insert(kill, d) end
            end
            for _, d in ipairs(kill) do pcall(function() d:Destroy() end) end
            local hum = model:FindFirstChildOfClass("Humanoid")
            if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
            local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
            assert(root, "sem root")
            model.Parent = world
            root.Anchored = true
            model:PivotTo(CFrame.new(0, 0, 0))

            -- animacao de idle (se o rig deixar)
            pcall(function()
                local animator = hum and (hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum))
                local anim = Instance.new("Animation")
                anim.AnimationId = (hum.RigType == Enum.HumanoidRigType.R15)
                    and "rbxassetid://507766388" or "rbxassetid://180435571"
                local track = animator:LoadAnimation(anim)
                track.Looped = true
                track:Play()
            end)

            local bbCf, bbSize = model:GetBoundingBox()
            local center = bbCf.Position
            local dist = bbSize.Y * 1.75
            task.spawn(function()
                local t0 = os.clock()
                while vp.Parent do
                    local t = os.clock() - t0
                    local bob = math.sin(t * 2) * 0.22
                    local yaw = math.sin(t * 0.9) * 0.55
                    pcall(function() model:PivotTo(CFrame.new(0, bob, 0) * CFrame.Angles(0, yaw, 0)) end)
                    cam.CFrame = CFrame.lookAt(center + Vector3.new(0, bbSize.Y * 0.06, -dist), center)
                    task.wait()
                end
            end)
        end)

        if not ok then
            vp:Destroy()
            local img = Instance.new("ImageLabel")
            img.Size = UDim2.fromOffset(170, 170)
            img.AnchorPoint = Vector2.new(0.5, 0)
            img.Position = UDim2.new(0.5, 0, 0, 30)
            img.BackgroundTransparency = 1
            img.Image = "rbxthumb://type=AvatarBust&id=" .. LocalPlayer.UserId .. "&w=420&h=420"
            img.ZIndex = 5
            img.Parent = parent
            task.spawn(function()
                local t0 = os.clock()
                while img.Parent do
                    img.Position = UDim2.new(0.5, 0, 0, 30 + math.sin((os.clock() - t0) * 2) * 5)
                    task.wait()
                end
            end)
        end
    end

    local function createLoadingScreen()
        local pg = LocalPlayer:WaitForChild("PlayerGui", 10)
        if not pg then return nil, nil, nil, nil end
        for _, host in ipairs({ pg, (pcall(getProtectedParent) and getProtectedParent()) or pg }) do
            local o = host:FindFirstChild("F1L_LoadingScreen")
            if o then o:Destroy() end
        end

        local sg = Instance.new("ScreenGui")
        sg.Name = "F1L_LoadingScreen"
        sg.IgnoreGuiInset = true
        sg.ResetOnSpawn = false
        sg.DisplayOrder = 5000
        -- o hub (Redz) fica no CoreGui/gethui, que desenha POR CIMA do PlayerGui;
        -- por isso a tela de carregamento tem que ficar no mesmo lugar, senao o
        -- hub aparecia na frente dela antes de terminar de carregar
        pcall(function() sg.Parent = getProtectedParent() end)
        if not sg.Parent then sg.Parent = pg end

        -- fundo preto liso
        local bg = Instance.new("Frame")
        bg.Size = UDim2.fromScale(1, 1)
        bg.BackgroundColor3 = Color3.new(0, 0, 0)
        bg.BorderSizePixel = 0
        bg.Parent = sg

        local W, H = 320, 400
        local holder = Instance.new("Frame")
        holder.AnchorPoint = Vector2.new(0.5, 0.5)
        holder.Position = UDim2.fromScale(0.5, 0.5)
        holder.Size = UDim2.fromOffset(W, H)
        holder.BackgroundTransparency = 1
        holder.Parent = bg
        pcall(function()
            local vs = workspace.CurrentCamera.ViewportSize
            local sc = math.max(0.5, math.min(1, (vs.Y - 24) / H, (vs.X - 24) / W))
            Instance.new("UIScale", holder).Scale = sc
        end)

        buildCharacterView(holder)

        -- linha do chao
        local floorLine = Instance.new("Frame")
        floorLine.AnchorPoint = Vector2.new(0.5, 0)
        floorLine.Position = UDim2.new(0.5, 0, 0, 242)
        floorLine.Size = UDim2.fromOffset(0, 1)
        floorLine.BackgroundColor3 = Color3.new(1, 1, 1)
        floorLine.BackgroundTransparency = 0.35
        floorLine.BorderSizePixel = 0
        floorLine.Parent = holder
        TweenService:Create(floorLine, TweenInfo.new(0.9, Enum.EasingStyle.Quint), { Size = UDim2.fromOffset(150, 1) }):Play()

        -- nome: letras entram uma a uma
        local NAME = "FANTASMA1L"
        local nameRow = Instance.new("Frame")
        nameRow.Size = UDim2.new(1, 0, 0, 44)
        nameRow.Position = UDim2.new(0, 0, 0, 262)
        nameRow.BackgroundTransparency = 1
        nameRow.Parent = holder
        local nl = Instance.new("UIListLayout", nameRow)
        nl.FillDirection = Enum.FillDirection.Horizontal
        nl.HorizontalAlignment = Enum.HorizontalAlignment.Center
        nl.VerticalAlignment = Enum.VerticalAlignment.Center
        local letters = {}
        for i = 1, #NAME do
            local cell = Instance.new("Frame")
            cell.Size = UDim2.fromOffset(i == 9 and 17 or 26, 44)
            cell.BackgroundTransparency = 1
            cell.LayoutOrder = i
            cell.Parent = nameRow
            local l = Instance.new("TextLabel")
            l.Size = UDim2.fromScale(1, 1)
            l.BackgroundTransparency = 1
            l.Text = NAME:sub(i, i)
            l.Font = Enum.Font.GothamBlack
            l.TextSize = 34
            l.TextColor3 = Color3.new(1, 1, 1)
            l.TextTransparency = 1
            l.Position = UDim2.fromOffset(0, 14)
            l.Parent = cell
            letters[i] = l
            task.delay(0.35 + i * 0.08, function()
                if l and l.Parent then
                    TweenService:Create(l, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                        { TextTransparency = 0, Position = UDim2.fromOffset(0, 0) }):Play()
                end
            end)
        end

        local tag = Instance.new("TextLabel")
        tag.Size = UDim2.new(1, 0, 0, 14)
        tag.Position = UDim2.new(0, 0, 0, 308)
        tag.BackgroundTransparency = 1
        tag.Text = "BROOKHAVEN  EDITION"
        tag.Font = Enum.Font.GothamBold
        tag.TextSize = 11
        tag.TextColor3 = Color3.fromRGB(140, 140, 140)
        tag.Parent = holder

        -- barra fina
        local barBg = Instance.new("Frame")
        barBg.AnchorPoint = Vector2.new(0.5, 0)
        barBg.Position = UDim2.new(0.5, 0, 0, 350)
        barBg.Size = UDim2.fromOffset(230, 2)
        barBg.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        barBg.BorderSizePixel = 0
        barBg.Parent = holder

        local barFill = Instance.new("Frame")
        barFill.Size = UDim2.new(0.001, 0, 1, 0)
        barFill.BackgroundColor3 = Color3.new(1, 1, 1)
        barFill.BorderSizePixel = 0
        barFill.Parent = barBg

        local loadMsg = Instance.new("TextLabel")
        loadMsg.Size = UDim2.fromOffset(170, 16)
        loadMsg.Position = UDim2.new(0.5, -115, 0, 360)
        loadMsg.BackgroundTransparency = 1
        loadMsg.Text = F1L.tr("Iniciando...")
        loadMsg.TextColor3 = Color3.fromRGB(150, 150, 150)
        loadMsg.Font = Enum.Font.Gotham
        loadMsg.TextSize = 11
        loadMsg.TextXAlignment = Enum.TextXAlignment.Left
        loadMsg.Parent = holder

        local pctLbl = Instance.new("TextLabel")
        pctLbl.Size = UDim2.fromOffset(60, 16)
        pctLbl.Position = UDim2.new(0.5, 55, 0, 360)
        pctLbl.BackgroundTransparency = 1
        pctLbl.Text = "0%"
        pctLbl.TextColor3 = Color3.new(1, 1, 1)
        pctLbl.Font = Enum.Font.GothamBold
        pctLbl.TextSize = 11
        pctLbl.TextXAlignment = Enum.TextXAlignment.Right
        pctLbl.Parent = holder

        return sg, barFill, pctLbl, loadMsg
    end

    -- ── executa: webhook + notificacoes + tela de carregamento ─
    sendWebhook()

    -- ── idioma: dicionarios + tr() ────────────────────────────
    F1L.LANG = "pt"
    local EN2PT = {
        ["Join server"]="Entrar no servidor", ["Rejoin"]="Reentrar", ["Info"]="Info",
        ["Script Information"]="Informações do Script", ["Owner / Developer:"]="Dono / Desenvolvedor:",
        ["Collaborations:"]="Colaborações:", ["You are using:"]="Você está usando:", ["Your executor:"]="Seu executor:",
        ["Local Player"]="Jogador Local", ["Avatar"]="Avatar", ["Names"]="Nomes", ["Child"]="Criança",
        ["Troll Scripts"]="Scripts Troll", ["Troll Players"]="Trollar Jogadores", ["Car"]="Carro", ["Houses"]="Casas",
        ["Teleports"]="Teleportes", ["Items"]="Itens", ["Global Audio"]="Áudio Global", ["Lag Server"]="Lag no Servidor",
        ["Settings"]="Configurações",
        ["Speed, Gravity and Jump"]="Velocidade, Gravidade e Pulo", ["Speed"]="Velocidade", ["Reset speed"]="Resetar velocidade",
        ["Jump Height"]="Altura do pulo", ["Reset Jump"]="Resetar pulo", ["Gravity"]="Gravidade", ["Reset Gravity"]="Resetar gravidade",
        ["Spam Chat"]="Spam no Chat", ["Enter text"]="Digite o texto", ["Enter message"]="Digite a mensagem",
        ["Send Chat"]="Enviar no chat", ["Spam Delay"]="Intervalo do spam", ["Clear Chat"]="Limpar chat",
        ["Copy Outfit"]="Copiar roupa", ["Select Player"]="Selecionar jogador", ["Copy Avatar"]="Copiar avatar",
        ["RGB Name"]="Nome RGB", ["Activate RGB Name"]="Ativar nome RGB", ["RGB BIO"]="Bio RGB", ["Activate RGB BIO"]="Ativar bio RGB",
        ["Add Names to Player"]="Adicionar nomes ao jogador",
        ["Black Hole"]="Buraco Negro", ["Activating this will pull parts towards your character"]="Ativar isso puxa as peças até o seu personagem",
        ["Pull Parts"]="Puxar peças", ["To use, get close to the selected player"]="Para usar, chegue perto do jogador selecionado",
        ["Become Invisible"]="Ficar invisível", ["Become invisible FE"]="Ficar invisível FE", ["Invisible"]="Invisível",
        ["RGB Character"]="Personagem RGB", ["Makes your character RGB"]="Deixa seu personagem RGB",
        ["RGB Hair"]="Cabelo RGB", ["Makes your hair RGB"]="Deixa seu cabelo RGB", ["RGB Avatar"]="Avatar RGB",
        ["Anti Sit"]="Anti Sentar", ["Prevents your character from sitting"]="Impede seu personagem de sentar",
        ["Troll Player"]="Trollar jogador", ["Teleport to Player"]="Teleportar até o jogador", ["Spectate Player"]="Observar jogador",
        ["Methods"]="Métodos", ["Select Kill Method"]="Selecionar método de kill", ["Kill Player"]="Matar jogador",
        ["Kill All  (continuo)"]="Matar todos (contínuo)", ["Kill Prop All"]="Kill Prop em todos", ["Bring Player"]="Trazer jogador",
        ["House Ban Kill"]="Kill por ban de casa", ["Fling Ball"]="Fling Bola", ["Fling Boat"]="Fling Barco", ["Fling - Boat"]="Fling - Barco",
        ["Turn Off Fling - Boat"]="Desligar Fling - Barco", ["Click Kill Methods"]="Métodos de kill por clique",
        ["Click Fling Doors [Beta]"]="Fling com Portas por clique [Beta]",
        ["Click Fling Couch (Tool)"]="Fling com Sofá por clique (Tool)", ["Click Fling Ball (Tool)"]="Fling com Bola por clique (Tool)",
        ["Click Kill Couch (Tool)"]="Kill com Sofá por clique (Tool)", ["All methods"]="Todos os métodos",
        ["Auto Fling All"]="Auto Fling em todos", ["Remove All Cars"]="Remover todos os carros", ["Bring All Cars"]="Trazer todos os carros",
        ["Done, You can Move Now!"]="Pronto, você já pode se mover!", ["Error"]="Erro", ["Sit in car first!"]="Sente no carro primeiro!",
        ["Put a Car First!"]="Coloque um carro primeiro!", ["Apply Speed, Turbo and Drift"]="Aplicar Velocidade, Turbo e Drift",
        ["Turbo V2 [Best]"]="Turbo V2 [Melhor]", ["Speed V1"]="Velocidade V1",
        ["Music ID (Gamepass Required)"]="ID da música (precisa de Gamepass)", ["Enter Music ID"]="Digite o ID da música",
        ["Select Music (Gamepass Required)"]="Selecionar música (precisa de Gamepass)", ["Music for Cars, Houses"]="Música para carros e casas",
        ["Car RGB"]="Carro RGB", ["Spam Horn"]="Spam de buzina", ["Fly Car"]="Carro voador", ["Spam Cars"]="Spam de carros", ["Spam Car"]="Spam de carro",
        ["Select House"]="Selecionar casa", ["Refresh House List"]="Atualizar lista de casas", ["Teleport to House"]="Teleportar até a casa",
        ["Teleport to Safe"]="Teleportar ao local seguro", ["Noclip House Door"]="Atravessar porta da casa", ["Ring Doorbell"]="Tocar campainha",
        ["Knock on Door"]="Bater na porta", ["Teleport to Houses"]="Teleportar para casas", ["House RGB"]="Casa RGB",
        ["Red"]="Vermelho", ["Orange"]="Laranja", ["Yellow"]="Amarelo", ["Green"]="Verde", ["Cyan"]="Ciano", ["Blue"]="Azul",
        ["Purple"]="Roxo", ["Black"]="Preto", ["Rainbow"]="Arco-íris",
        ["Color Map Floor [Very OP]"]="Cor do chão do mapa [Muito OP]", ["Color Map Sky [Very OP]"]="Cor do céu do mapa [Muito OP]",
        ["Select Color"]="Selecionar cor", ["Choose a color to apply"]="Escolha uma cor para aplicar",
        ["Select Color Combination"]="Selecionar combinação de cores", ["Choose a color combination"]="Escolha uma combinação de cores",
        ["Items Control"]="Controle de itens", ["Clear All Tools"]="Limpar todas as ferramentas", ["Equip Items"]="Equipar itens",
        ["Equip all items"]="Equipar todos os itens", ["Cross Grip"]="Grip Cruz", ["Aura Grip"]="Grip Aura", ["Special Grip"]="Grip Especial",
        ["Insert Audio or Music ID"]="Insira o ID de áudio ou música", ["Type the audio ID"]="Digite o ID do áudio", ["Audio ID"]="ID do áudio",
        ["Select Audio"]="Selecionar áudio", ["Choose an audio from the list"]="Escolha um áudio da lista",
        ["Loop Play Audio"]="Tocar áudio em loop", ["Activates the audio loop"]="Ativa o loop do áudio", ["Audio Loop"]="Loop de áudio",
        ["Audio all client"]="Áudio para todos", ["Plays audio repeatedly for everyone"]="Toca o áudio repetidamente para todos",
        ["Audio for All Players"]="Áudio para todos os jogadores", ["Play Audio"]="Tocar áudio", ["Audio ID (Boombox)"]="ID do áudio (Boombox)",
        ["Shutdown Server"]="Derrubar servidor", ["Custom Shutdown"]="Derrubar personalizado",
        ["Lag with Laptop"]="Lag com Notebook", ["Lag with Phone"]="Lag com Celular", ["Lag with Bomb"]="Lag com Bomba",
        ["Universal Scripts"]="Scripts Universais",
    }
    local PT2EN = {
        ["Alvo"]="Target", ["Selecionar alvo"]="Select target", ["Atualizar lista"]="Refresh list",
        ["Enviar criança"]="Send child", ["Envia a criança pro jogador selecionado acima"]="Sends the child to the player selected above",
        ["Nome / Bio da criança"]="Child name / bio", ["Nome"]="Name", ["nome da criança"]="child name", ["Bio"]="Bio",
        ["bio da criança"]="child bio", ["Nome RGB"]="RGB name", ["O nome da criança fica trocando de cor (arco-iris)"]="The child's name keeps changing colors (rainbow)",
        ["Seu cargo:"]="Your role:", ["Atualizar Lista de Jogadores"]="Refresh Player List", ["coloca o id da musica aqui"]="put the music id here",
        ["Scripts Universais"]="Universal Scripts", ["Cor do fundo do hub"]="Hub background color", ["Tema"]="Theme",
        ["Protecao"]="Protection", ["Anti-Lag do Cliente"]="Client Anti-Lag", ["Anti-Colisao"]="Anti-Collision",
        ["Ativar Anti-Lag"]="Enable Anti-Lag", ["Ativar Anti-Sit"]="Enable Anti-Sit", ["Ativar Anti-Colisao"]="Enable Anti-Collision",
        ["Ativar Anti-Audio All (so o seu audio)"]="Enable Anti-Audio All (only your audio)", ["Ativar Anti-Void"]="Enable Anti-Void",
        ["Ativar Anti-Fling (usa Anti-Colisao)"]="Enable Anti-Fling (uses Anti-Collision)", ["Ativar Anti-Hack"]="Enable Anti-Hack",
        ["Enviar criança"]="Send child", ["Lista de jogadores"]="Player list", ["Utilizador"]="User", ["Em breve terá mais emojis!!! 🫡"]="More emojis coming soon!!! 🫡", ["Parar animação"]="Stop animation",
    }
    -- frases soltas (notificacoes, status do carregamento): trocadas dentro do texto
    local PHRASES_PT2EN = {
        {"Selecione um alvo primeiro", "Select a target first"}, {"Nao consegui achar a criança ou o alvo", "Could not find the child or the target"},
        {"Remote da criança nao encontrado", "Child remote not found"}, {"Criança enviada pra", "Child sent to"}, {"na lista", "in the list"},
        {"Nao achei a janela do hub pra trocar a cor", "Could not find the hub window to change the color"}, {"Fundo:", "Background:"},
        {"ja foi mandado pro void", "was already sent to the void"}, {"foi mandado pro void", "was sent to the void"},
        {"Aguarde, ja existe um kill em andamento", "Wait, a kill is already running"}, {"O alvo nao sentou, tente de novo", "The target did not sit, try again"},
        {"Nao deu pra confirmar o void de", "Could not confirm the void of"},
        {"Nenhum prop encontrado", "No props found"}, {"Nenhum prop no mapa", "No props on the map"}, {"Sem outros jogadores", "No other players"},
        {"Desativado! Voce esta livre", "Disabled! You are free"}, {"Interrompido! Voce esta livre", "Stopped! You are free"},
        {"Todos os props concluiram", "All props finished"}, {"Ja esta rodando! Use o ON/OFF", "Already running! Use ON/OFF"},
        {"Ligado: vai ficar matando todos sem parar ate voce desligar", "On: it will keep killing everyone until you turn it off"},
        {"Enviando prop para", "Sending prop to"}, {"Alvo sentado; puxando para o Void", "Target seated; pulling to the Void"},
        {"Servidor nao confirmou; cancelado", "Server did not confirm; cancelled"},
        {"Toda a protecao foi desativada", "All protection was turned off"}, {"Aba Protecao carregada", "Protection tab loaded"},
        {"Ativado: so o seu audio e ouvido", "Enabled: only your audio is heard"}, {"Ativado: ninguem te empurra mais", "Enabled: nobody pushes you anymore"},
        {"Ativado: voce volta ao ultimo local seguro", "Enabled: you return to the last safe spot"},
        {"Otimizacoes ativadas", "Optimizations enabled"}, {"Digite um ID de audio valido primeiro", "Type a valid audio ID first"},
        {"Pedido enviado a", "Request sent to"}, {"Encontrados:", "Found:"}, {"Bem-vindo", "Welcome"},
        {"Carregando Brookhaven Edition", "Loading Brookhaven Edition"}, {"detectado: modo compativel ativo", "detected: compatible mode on"},
        {"O metodo Prop so serve para Kill. Use Bus ou Couch", "The Prop method only works for Kill. Use Bus or Couch"},
        {"Nao consegui carregar a animacao", "Could not load the animation"}, {"Personagem nao encontrado", "Character not found"}, {"Erro ao carregar", "Failed to load"}, {"Carregando...", "Loading..."}, {"Desativado", "Disabled"}, {"Ativado", "Enabled"}, {"Desligado", "Off"},
        {"Iniciando o hub", "Starting the hub"}, {"Carregando recursos", "Loading resources"}, {"Preparando modulos", "Preparing modules"},
        {"Conectando servicos", "Connecting services"}, {"Carregando biblioteca UI", "Loading UI library"},
        {"Configurando paineis", "Setting up panels"}, {"Aplicando temas", "Applying themes"}, {"Iniciando", "Starting"}, {"Pronto!", "Ready!"},
        {"Protecao", "Protection"},
    }
    local PREFIX_EN2PT = { {"Name: ", "Nome: "} }
    local function plainGsub(s, from, to)
        return (s:gsub(from:gsub("%p", "%%%0"), (to:gsub("%%", "%%%%"))))
    end
    F1L.tr = function(s)
        if type(s) ~= "string" or s == "" then return s end
        if F1L.LANG == "en" then
            local hit = PT2EN[s]
            if hit then return hit end
            for _, p in ipairs(PHRASES_PT2EN) do
                if s:find(p[1], 1, true) then s = plainGsub(s, p[1], p[2]) end
            end
            return s
        end
        local hit = EN2PT[s]
        if hit then return hit end
        for _, p in ipairs(PREFIX_EN2PT) do
            if s:sub(1, #p[1]) == p[1] then return p[2] .. s:sub(#p[1] + 1) end
        end
        return s
    end

    -- ── tela de escolha de idioma ─────────────────────────────
    local LANG_BG = "rbxassetid://120800862856498"
    local function chooseLanguage()
        local pg = LocalPlayer:WaitForChild("PlayerGui", 10)
        if not pg then return "pt" end
        local old = pg:FindFirstChild("F1L_LangSelect")
        if old then old:Destroy() end

        local sg = Instance.new("ScreenGui")
        sg.Name = "F1L_LangSelect"
        sg.IgnoreGuiInset = true
        sg.ResetOnSpawn = false
        sg.DisplayOrder = 1001
        sg.Parent = pg

        local root = Instance.new("Frame")
        root.Size = UDim2.fromScale(1, 1)
        root.BackgroundColor3 = Color3.new(0, 0, 0)
        root.BorderSizePixel = 0
        root.ClipsDescendants = true
        root.Parent = sg

        local bg = Instance.new("ImageLabel")
        bg.AnchorPoint = Vector2.new(0.5, 0.5)
        bg.Position = UDim2.fromScale(0.5, 0.5)
        bg.Size = UDim2.fromScale(1.05, 1.05)
        bg.BackgroundTransparency = 1
        bg.Image = LANG_BG
        bg.ScaleType = Enum.ScaleType.Crop
        bg.Parent = root
        task.spawn(function()
            while sg and sg.Parent do
                TweenService:Create(bg, TweenInfo.new(16, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    { Size = UDim2.fromScale(1.14, 1.14) }):Play()
                task.wait(16)
                if not (sg and sg.Parent) then break end
                TweenService:Create(bg, TweenInfo.new(16, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    { Size = UDim2.fromScale(1.05, 1.05) }):Play()
                task.wait(16)
            end
        end)

        local shade = Instance.new("Frame")
        shade.Size = UDim2.fromScale(1, 1)
        shade.BackgroundColor3 = Color3.new(0, 0, 0)
        shade.BackgroundTransparency = 0.38
        shade.BorderSizePixel = 0
        shade.ZIndex = 2
        shade.Parent = root

        local CW, CH = 400, 290
        local box = Instance.new("Frame")
        box.AnchorPoint = Vector2.new(0.5, 0.5)
        box.Position = UDim2.fromScale(0.5, 0.5)
        box.Size = UDim2.fromOffset(CW, CH)
        box.BackgroundTransparency = 1
        box.ZIndex = 5
        box.Parent = root
        local fit = 1
        pcall(function()
            local vs = workspace.CurrentCamera.ViewportSize
            fit = math.max(0.5, math.min(1, (vs.Y - 30) / CH, (vs.X - 30) / CW))
        end)
        Instance.new("UIScale", box).Scale = fit

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, 0, 0, 34)
        title.BackgroundTransparency = 1
        title.Text = "SELECIONAR IDIOMA"
        title.Font = Enum.Font.GothamBlack
        title.TextSize = 27
        title.TextColor3 = Color3.new(1, 1, 1)
        title.TextTransparency = 1
        title.ZIndex = 6
        title.Parent = box

        local subt = Instance.new("TextLabel")
        subt.Size = UDim2.new(1, 0, 0, 18)
        subt.Position = UDim2.new(0, 0, 0, 36)
        subt.BackgroundTransparency = 1
        subt.Text = "Select language"
        subt.Font = Enum.Font.Gotham
        subt.TextSize = 14
        subt.TextColor3 = Color3.fromRGB(190, 190, 190)
        subt.TextTransparency = 1
        subt.ZIndex = 6
        subt.Parent = box

        local line = Instance.new("Frame")
        line.AnchorPoint = Vector2.new(0.5, 0)
        line.Position = UDim2.new(0.5, 0, 0, 70)
        line.Size = UDim2.fromOffset(0, 2)
        line.BackgroundColor3 = Color3.new(1, 1, 1)
        line.BorderSizePixel = 0
        line.ZIndex = 6
        line.Parent = box

        TweenService:Create(title, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
        task.delay(0.15, function()
            TweenService:Create(subt, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
            TweenService:Create(line, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { Size = UDim2.fromOffset(46, 2) }):Play()
        end)

        local chosen
        local function pick(lang)
            if chosen then return end
            chosen = lang
            local curtain = Instance.new("Frame")
            curtain.Size = UDim2.fromScale(1, 1)
            curtain.BackgroundColor3 = Color3.new(0, 0, 0)
            curtain.BackgroundTransparency = 1
            curtain.BorderSizePixel = 0
            curtain.ZIndex = 50
            curtain.Parent = root
            TweenService:Create(curtain, TweenInfo.new(0.45, Enum.EasingStyle.Quad), { BackgroundTransparency = 0 }):Play()
            task.delay(0.5, function() if sg then sg:Destroy() end end)
        end

        -- botao reto: faixa de cor na esquerda e preenchimento que corre no hover
        local function makeButton(y, order, mainTxt, subTxt, code, accent, lang)
            local b = Instance.new("TextButton")
            b.AutoButtonColor = false
            b.Text = ""
            b.Position = UDim2.new(0, 70, 0, y)
            b.Size = UDim2.new(1, 0, 0, 68)
            b.BackgroundColor3 = Color3.new(0, 0, 0)
            b.BackgroundTransparency = 0.3
            b.BorderSizePixel = 0
            b.ClipsDescendants = true
            b.ZIndex = 6
            b.Parent = box
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
            local st = Instance.new("UIStroke", b)
            st.Thickness = 1
            st.Color = Color3.new(1, 1, 1)
            st.Transparency = 0.75

            local fill = Instance.new("Frame")
            fill.Size = UDim2.new(0, 0, 1, 0)
            fill.BackgroundColor3 = accent
            fill.BackgroundTransparency = 0.1
            fill.BorderSizePixel = 0
            fill.ZIndex = 6
            fill.Parent = b

            local bar = Instance.new("Frame")
            bar.Size = UDim2.new(0, 6, 1, 0)
            bar.BackgroundColor3 = accent
            bar.BorderSizePixel = 0
            bar.ZIndex = 8
            bar.Parent = b

            local mt = Instance.new("TextLabel")
            mt.Size = UDim2.new(1, -110, 0, 24)
            mt.Position = UDim2.new(0, 26, 0, 12)
            mt.BackgroundTransparency = 1
            mt.Text = mainTxt
            mt.Font = Enum.Font.GothamBlack
            mt.TextSize = 20
            mt.TextXAlignment = Enum.TextXAlignment.Left
            mt.TextColor3 = Color3.new(1, 1, 1)
            mt.ZIndex = 9
            mt.Parent = b

            local sb = Instance.new("TextLabel")
            sb.Size = UDim2.new(1, -110, 0, 16)
            sb.Position = UDim2.new(0, 26, 0, 38)
            sb.BackgroundTransparency = 1
            sb.Text = subTxt
            sb.Font = Enum.Font.Gotham
            sb.TextSize = 12
            sb.TextXAlignment = Enum.TextXAlignment.Left
            sb.TextColor3 = Color3.fromRGB(205, 205, 205)
            sb.ZIndex = 9
            sb.Parent = b

            local cd = Instance.new("TextLabel")
            cd.Size = UDim2.fromOffset(70, 20)
            cd.Position = UDim2.new(1, -84, 0.5, -10)
            cd.BackgroundTransparency = 1
            cd.Text = code
            cd.Font = Enum.Font.GothamBold
            cd.TextSize = 13
            cd.TextXAlignment = Enum.TextXAlignment.Right
            cd.TextColor3 = Color3.fromRGB(230, 230, 230)
            cd.ZIndex = 9
            cd.Parent = b

            task.delay(0.3 + order * 0.12, function()
                if b and b.Parent then
                    TweenService:Create(b, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                        { Position = UDim2.new(0, 0, 0, y) }):Play()
                end
            end)

            local function hover(on)
                TweenService:Create(fill, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    { Size = UDim2.new(on and 1 or 0, 0, 1, 0) }):Play()
                TweenService:Create(st, TweenInfo.new(0.2), { Transparency = on and 0.2 or 0.75 }):Play()
            end
            b.MouseEnter:Connect(function() hover(true) end)
            b.MouseLeave:Connect(function() hover(false) end)
            b.Activated:Connect(function()
                hover(true)
                pick(lang)
            end)
        end

        makeButton(108, 0, "HUB BRASILEIRO", "Interface em português", "PT-BR", Color3.fromRGB(22, 150, 70), "pt")
        makeButton(190, 1, "HUB ENGLISH", "Interface in English", "EN", Color3.fromRGB(35, 85, 190), "en")

        local t0 = os.clock()
        while not chosen and sg.Parent and os.clock() - t0 < 180 do task.wait(0.1) end
        if not chosen then
            chosen = "pt"
            pcall(function() sg:Destroy() end)
        end
        task.wait(0.55)
        return chosen
    end

    F1L.LANG = chooseLanguage()

    notify("Executor", EXECUTOR .. (IS_ARCEUS and " detectado: modo compativel ativo." or ""), 3)
    notify(HUB_NAME, IS_ADMIN and (MY_ROLE .. " — Bem-vindo!") or "Carregando Brookhaven Edition...", 4)

    local loadSg, barFill, pctLbl, loadMsg = createLoadingScreen()
    local finished = false
    local function progress(pct, msg)
        pct = math.clamp(pct, 0, 1)
        if barFill and barFill.Parent then
            TweenService:Create(barFill, TweenInfo.new(0.45, Enum.EasingStyle.Quad),
                { Size = UDim2.new(pct, 0, 1, 0) }):Play()
        end
        if pctLbl and pctLbl.Parent then pctLbl.Text = math.floor(pct * 100) .. "%" end
        if loadMsg and loadMsg.Parent then loadMsg.Text = F1L.tr and F1L.tr(msg) or msg end
    end
    F1L.progress = progress

    task.spawn(function()
        progress(0.08, "Iniciando o hub...")      task.wait(0.35)
        if finished then return end
        progress(0.22, "Carregando recursos...")  task.wait(0.30)
        if finished then return end
        progress(0.38, "Preparando modulos...")   task.wait(0.28)
        if finished then return end
        progress(0.52, "Conectando servicos...")  task.wait(0.25)
        if finished then return end
        progress(0.65, "Carregando biblioteca UI...")
    end)

    -- chamada no FINAL do arquivo, quando o hub inteiro ja foi montado
    local loadStart = os.clock()
    F1L.finishLoading = function()
        finished = true
        local rem = 3.5 - (os.clock() - loadStart)
        if rem > 0 then
            progress(0.7, "Preparando modulos...")
            task.wait(rem)
        end
        progress(0.80, "Configurando paineis...") task.wait(0.20)
        progress(0.92, "Aplicando temas...")      task.wait(0.20)
        progress(1.00, "Pronto!")                 task.wait(0.55)
        if loadSg and loadSg.Parent then
            local fadeF = Instance.new("Frame")
            fadeF.Size = UDim2.fromScale(1, 1)
            fadeF.BackgroundColor3 = Color3.new(0, 0, 0)
            fadeF.BackgroundTransparency = 1
            fadeF.BorderSizePixel = 0
            fadeF.ZIndex = 200
            fadeF.Parent = loadSg
            TweenService:Create(fadeF, TweenInfo.new(0.4, Enum.EasingStyle.Quad),
                { BackgroundTransparency = 0 }):Play()
            task.wait(0.4)
            loadSg:Destroy()
        end
    end

    -- seguranca: se o hub travar no meio, a tela some sozinha
    task.delay(40, function()
        if loadSg and loadSg.Parent then loadSg:Destroy() end
    end)
end

-- Biblioteca de interface: Redz Library (o visual "redz Hub" escuro, com
-- barra lateral e cards organizados). Duas URLs de fallback, caso a primeira
-- esteja fora do ar.
local Libary
for _, url in ipairs({
    "https://raw.githubusercontent.com/minhdepzai-v/LibraryRobloc/refs/heads/main/RedzLibrary.lua",
    "https://raw.githubusercontent.com/REDzHUB/RedzLibV5/main/Source.Lua",
}) do
    local ok, lib = pcall(function() return loadstring(game:HttpGet(url))() end)
    if ok and lib then Libary = lib break end
end
if not Libary then
    -- se as duas fontes da Redz falharem, volta pra biblioteca anterior
    -- em vez de travar o hub inteiro sem interface nenhuma
    local okL, libL = pcall(function() return loadstring(game:HttpGet("https://raw.githubusercontent.com/darkDev667/Painel-/refs/heads/main/Library.txt"))() end)
    if okL then Libary = libL end
end
if not Libary then
    pcall(function() F1L.notify("Fantasma1l Hub", "Nao consegui baixar a interface (sem internet/HttpGet bloqueado no executor).", 8) end)
    warn("[Fantasma1l] Falha ao baixar a biblioteca de interface.")
    return
end
workspace.FallenPartsDestroyHeight = -math.huge

local Window = Libary:MakeWindow({
    Title      = "Fantasma1l Hub",
    SubTitle   = "Brookhaven RP" .. (F1L.IS_ADMIN and ("  |  " .. F1L.MY_ROLE) or ""),
    SaveFolder = "Fantasma1l_Brookhaven",
})
Window:AddMinimizeButton({
    Button = { Image = "rbxassetid://138196395702236", BackgroundTransparency = 0 },
    Corner = { CornerRadius = UDim.new(35, 1) },
})

-- chapeu preso na borda do hub: segue a borda superior direita do painel
-- aberto, OU a borda do botao flutuante (bolinha) quando o hub esta
-- minimizado, pra nunca sumir sozinho - ele acompanha o que estiver visivel
-- na hora, igual um adesivo colado na borda do que estiver na tela. Mora
-- numa ScreenGui propria, em coordenadas absolutas de tela, pra nao ser
-- cortado nem reorganizado por nenhum layout de dentro da library.
task.spawn(function()
    local targetImg = "rbxassetid://138196395702236"
    local logoImg = "rbxassetid://120580741479893"
    local HAT_SIZE_FRAC = 0.26  -- fracao da largura do hub (painel aberto)
    local HAT_MIN, HAT_MAX = 90, 170
    local HAT_BUBBLE_SCALE = 1.0 -- tamanho do chapeu quando preso na bolinha minimizada
    local HAT_TILT = -18         -- graus de inclinacao
    local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui", 10)
    local roots = {}
    pcall(function() if gethui then table.insert(roots, gethui()) end end)
    table.insert(roots, game:GetService("CoreGui"))
    if pg then table.insert(roots, pg) end

    local function findMainFrame()
        for _, root in ipairs(roots) do
            local okK, kids = pcall(function() return root:GetChildren() end)
            if okK then
                for _, g in ipairs(kids) do
                    if g:IsA("ScreenGui") and g.Name ~= "F1L_Notify" and g.Name ~= "F1L_LoadingScreen"
                        and g.Name ~= "F1L_LangSelect" and g.Name ~= "F1L_HatGui" then
                        local okD, desc = pcall(function() return g:GetDescendants() end)
                        if okD then
                            for _, d in ipairs(desc) do
                                if d:IsA("TextLabel") and d.Text == "Fantasma1l Hub" then
                                    local n = d
                                    while n.Parent and n.Parent ~= g do n = n.Parent end
                                    if n.Parent == g and n:IsA("GuiObject") then return n end
                                end
                            end
                        end
                    end
                end
            end
        end
        return nil
    end

    local function findButton()
        for _, root in ipairs(roots) do
            local okD, desc = pcall(function() return root:GetDescendants() end)
            if okD then
                for _, d in ipairs(desc) do
                    if (d:IsA("ImageButton") or d:IsA("ImageLabel")) and d.Image == targetImg then
                        return d
                    end
                end
            end
        end
        return nil
    end

    local frame, btn
    for _ = 1, 80 do
        if not frame then frame = findMainFrame() end
        if not btn then btn = findButton() end
        if frame and btn then break end
        task.wait(0.25)
    end
    if not frame and not btn then return end

    local hatGui = Instance.new("ScreenGui")
    hatGui.Name = "F1L_HatGui"
    hatGui.IgnoreGuiInset = true
    hatGui.ResetOnSpawn = false
    hatGui.DisplayOrder = 10000
    pcall(function() hatGui.Parent = gethui and gethui() or game:GetService("CoreGui") end)
    if not hatGui.Parent then hatGui.Parent = pg end

    local logo = Instance.new("ImageLabel")
    logo.Name = "F1L_CornerHat"
    logo.BackgroundTransparency = 1
    logo.Image = logoImg
    logo.AnchorPoint = Vector2.new(0.5, 0.5)
    logo.Rotation = HAT_TILT
    logo.ZIndex = 10000
    logo.Parent = hatGui

    -- hatGui comeca exatamente no canto (0,0) da tela (IgnoreGuiInset = true),
    -- entao Position em pixels == AbsolutePosition real de qualquer um dos dois
    game:GetService("RunService").Heartbeat:Connect(function()
        -- painel aberto e visivel: borda superior direita do painel
        if frame and frame.Parent and frame.Visible and frame.AbsoluteSize.X > 0 then
            local size = math.clamp(frame.AbsoluteSize.X * HAT_SIZE_FRAC, HAT_MIN, HAT_MAX)
            logo.Size = UDim2.fromOffset(size, size)
            logo.Position = UDim2.fromOffset(
                frame.AbsolutePosition.X + frame.AbsoluteSize.X, frame.AbsolutePosition.Y)
            logo.Visible = true
        -- hub minimizado: borda da bolinha flutuante, pra nao sumir
        elseif btn and btn.Parent and btn.Visible and btn.AbsoluteSize.X > 0 then
            local size = btn.AbsoluteSize.X * HAT_BUBBLE_SCALE
            logo.Size = UDim2.fromOffset(size, size)
            logo.Position = UDim2.fromOffset(
                btn.AbsolutePosition.X + btn.AbsoluteSize.X, btn.AbsolutePosition.Y)
            logo.Visible = true
        else
            logo.Visible = false
        end
    end)
end)

-- fundo (imagem) do proprio hub: a mesma imagem de fundo da tela de idioma,
-- encaixada atras de tudo no painel principal, com uma leve sombra por cima
-- pra nao atrapalhar a leitura dos textos
task.spawn(function()
    local HUB_BG = "rbxassetid://120800862856498"
    local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui", 10)
    if not pg then return end
    local roots = {}
    pcall(function() if gethui then table.insert(roots, gethui()) end end)
    table.insert(roots, game:GetService("CoreGui"))
    table.insert(roots, pg)

    local function findMainFrame()
        for _, root in ipairs(roots) do
            local okK, kids = pcall(function() return root:GetChildren() end)
            if okK then
                for _, g in ipairs(kids) do
                    if g:IsA("ScreenGui") and g.Name ~= "F1L_Notify" and g.Name ~= "F1L_LoadingScreen"
                        and g.Name ~= "F1L_LangSelect" then
                        local okD, desc = pcall(function() return g:GetDescendants() end)
                        if okD then
                            for _, d in ipairs(desc) do
                                if d:IsA("TextLabel") and d.Text == "Fantasma1l Hub" then
                                    local n = d
                                    while n.Parent and n.Parent ~= g do n = n.Parent end
                                    if n.Parent == g and n:IsA("GuiObject") then return n end
                                end
                            end
                        end
                    end
                end
            end
        end
        return nil
    end

    local frame
    for _ = 1, 80 do
        frame = findMainFrame()
        if frame then break end
        task.wait(0.25)
    end
    if not frame or frame:FindFirstChild("F1L_HubBG") then return end

    local bg = Instance.new("ImageLabel")
    bg.Name = "F1L_HubBG"
    bg.BackgroundTransparency = 1
    bg.Image = HUB_BG
    bg.ScaleType = Enum.ScaleType.Crop
    bg.Size = UDim2.fromScale(1, 1)
    bg.Position = UDim2.fromScale(0, 0)
    bg.ZIndex = 0
    bg.Parent = frame

    local shade = Instance.new("Frame")
    shade.Name = "F1L_HubBGShade"
    shade.BackgroundColor3 = Color3.new(0, 0, 0)
    shade.BackgroundTransparency = 0.45
    shade.BorderSizePixel = 0
    shade.Size = UDim2.fromScale(1, 1)
    shade.ZIndex = 0
    shade.Parent = frame
end)


-- idioma: traduz os textos de tudo que for criado nas abas (Brasileiro / English)
pcall(function()
    local tr = F1L.tr
    local METHODS = {"AddSection", "AddButton", "AddToggle", "AddDropdown", "AddTextBox",
        "AddSlider", "AddParagraph", "AddDiscordInvite"}
    local FIELDS = {"Name", "Title", "Description", "Desc", "Content", "PlaceholderText", "Placeholder"}
    local function trCfg(cfg, second)
        if type(cfg) ~= "table" then return cfg end
        for _, k in ipairs(FIELDS) do
            if type(cfg[k]) == "string" then cfg[k] = tr(cfg[k]) end
        end
        if type(cfg[1]) == "string" then cfg[1] = tr(cfg[1]) end
        if second and type(cfg[2]) == "string" then cfg[2] = tr(cfg[2]) end
        return cfg
    end
    local function wrapTab(tab)
        if type(tab) ~= "table" then return tab end
        for _, m in ipairs(METHODS) do
            pcall(function()
                local orig = tab[m]
                if type(orig) == "function" then
                    tab[m] = function(self, cfg, ...)
                        return orig(self, trCfg(cfg, m == "AddParagraph"), ...)
                    end
                end
            end)
        end
        return tab
    end
    local origMakeTab = Window.MakeTab
    Window.MakeTab = function(self, cfg, ...)
        return wrapTab(origMakeTab(self, trCfg(cfg), ...))
    end
end)

local InfoTab = Window:MakeTab({"Info", "info"})

pcall(function()
    InfoTab:AddDiscordInvite({
        Name = "FANTASMA1L - HUB",
        Description = "Join server",
        Logo = "rbxassetid://102668522264689",
        Invite = "https://discord.gg/jUbgTbJYh",
    })
end)

InfoTab:AddSection({ "Script Information" })
InfoTab:AddParagraph({ "Owner / Developer:", "fantasma1l. " })
InfoTab:AddParagraph({ "Collaborations:", "fantasma1l Hub" })
InfoTab:AddParagraph({ "You are using:", "fantasma1l hub " })
InfoTab:AddParagraph({"Your executor:", F1L.EXECUTOR})
InfoTab:AddParagraph({"Seu cargo:", F1L.getRoleBadge() .. "  |  " .. F1L.DETECT_REASON})

InfoTab:AddSection({ "Rejoin" })
InfoTab:AddButton({
    Name = "Rejoin",
    Callback = function()
        local TeleportService = game:GetService("TeleportService")
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, game.Players.LocalPlayer)
    end
})




local LocalPlayerTab = Window:MakeTab({"Local Player", "user-cog"})

local Section = LocalPlayerTab:AddSection({
    Name = "Speed, Gravity and Jump"
})

-- 'pl' era declarado como local MUITO mais abaixo no arquivo, entao aqui ele
-- era nil e o Speed/Jump nunca aplicava. Agora e definido antes de ser usado.
pl = game.Players.LocalPlayer

local function getMyHumanoid()
    local c = pl.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local speedValue, jumpValue = 16, 50

do -- F1L: escopo isolado (reduz locals)
local speedSlider = LocalPlayerTab:AddSlider({
    Name = "Speed",
    Min = 16,
    Max = 250,
    Increase = 1,
    Default = 16,
    Callback = function(Value)
        speedValue = Value
        local hum = getMyHumanoid()
        if hum then hum.WalkSpeed = Value end
    end
})

LocalPlayerTab:AddButton({
    Name = "Reset speed",
    Callback = function()
        speedValue = 16
        local hum = getMyHumanoid()
        if hum then hum.WalkSpeed = 16 end
        pcall(function() speedSlider:Set(16) end)
    end
})

local jumpSlider = LocalPlayerTab:AddSlider({
    Name = "Jump Height",
    Min = 50,
    Max = 400,
    Increase = 5,
    Default = 50,
    Callback = function(Value)
        jumpValue = Value
        local hum = getMyHumanoid()
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = Value
        end
    end
})

LocalPlayerTab:AddButton({
    Name = "Reset Jump",
    Callback = function()
        jumpValue = 50
        local hum = getMyHumanoid()
        if hum then hum.JumpPower = 50 end
        pcall(function() jumpSlider:Set(50) end)
    end
})

local gravitySlider = LocalPlayerTab:AddSlider({
    Name = "Gravity",
    Min = 0,
    Max = 400,
    Increase = 5,
    Default = 196,
    Callback = function(Value)
        workspace.Gravity = Value
    end
})

LocalPlayerTab:AddButton({
    Name = "Reset Gravity",
    Callback = function()
        workspace.Gravity = 196.2
        pcall(function() gravitySlider:Set(196) end)
    end
})

-- reaplica speed/jump quando voce renasce
pl.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid", 10)
    if not hum then return end
    task.wait(0.6)
    if speedValue ~= 16 then hum.WalkSpeed = speedValue end
    if jumpValue ~= 50 then hum.UseJumpPower = true hum.JumpPower = jumpValue end
end)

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

end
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

local Tab = Window:MakeTab({"Avatar", "user"})

Tab:AddSection({ Name = "Copy Outfit" })



local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local Target = nil

-- Function to get player names
local function GetPlayerNames()
    local PlayerNames = {}
    for _, player in ipairs(Players:GetPlayers()) do
        table.insert(PlayerNames, player.Name)
    end
    return PlayerNames
end

-- Player selection dropdown
local Dropdown = Tab:AddDropdown({
    Name = "Select Player",
    Options = GetPlayerNames(),
    Default = Target,
    Callback = function(Value)
        Target = Value
    end
})

-- Update dropdown options when someone joins or leaves
local function UpdateDropdown()
    Dropdown:Refresh(GetPlayerNames(), true)
end

Players.PlayerAdded:Connect(UpdateDropdown)
Players.PlayerRemoving:Connect(UpdateDropdown)

Tab:AddButton({
    Name = "Copy Avatar",
    Callback = function()
        if not Target then return end

        local LP = Players.LocalPlayer
        local LChar = LP.Character
        local TPlayer = Players:FindFirstChild(Target)

        if TPlayer and TPlayer.Character then
            local LHumanoid = LChar and LChar:FindFirstChildOfClass("Humanoid")
            local THumanoid = TPlayer.Character:FindFirstChildOfClass("Humanoid")

            if LHumanoid and THumanoid then
                -- RESET LOCALPLAYER
                local LDesc = LHumanoid:GetAppliedDescription()

                -- Remove current accessories, clothes, and face
                for _, acc in ipairs(LDesc:GetAccessories(true)) do
                    if acc.AssetId and tonumber(acc.AssetId) then
                        Remotes.Wear:InvokeServer(tonumber(acc.AssetId))
                        task.wait(0.2)
                    end
                end

                if tonumber(LDesc.Shirt) then
                    Remotes.Wear:InvokeServer(tonumber(LDesc.Shirt))
                    task.wait(0.2)
                end

                if tonumber(LDesc.Pants) then
                    Remotes.Wear:InvokeServer(tonumber(LDesc.Pants))
                    task.wait(0.2)
                end

                if tonumber(LDesc.Face) then
                    Remotes.Wear:InvokeServer(tonumber(LDesc.Face))
                    task.wait(0.2)
                end

                -- COPY FROM TARGET PLAYER
                local PDesc = THumanoid:GetAppliedDescription()

                -- Send body parts
                local argsBody = {
                    [1] = {
                        [1] = PDesc.Torso,
                        [2] = PDesc.RightArm,
                        [3] = PDesc.LeftArm,
                        [4] = PDesc.RightLeg,
                        [5] = PDesc.LeftLeg,
                        [6] = PDesc.Head
                    }
                }
                Remotes.ChangeCharacterBody:InvokeServer(unpack(argsBody))
                task.wait(0.5)

                if tonumber(PDesc.Shirt) then
                    Remotes.Wear:InvokeServer(tonumber(PDesc.Shirt))
                    task.wait(0.3)
                end

                if tonumber(PDesc.Pants) then
                    Remotes.Wear:InvokeServer(tonumber(PDesc.Pants))
                    task.wait(0.3)
                end

                if tonumber(PDesc.Face) then
                    Remotes.Wear:InvokeServer(tonumber(PDesc.Face))
                    task.wait(0.3)
                end

                for _, v in ipairs(PDesc:GetAccessories(true)) do
                    if v.AssetId and tonumber(v.AssetId) then
                        Remotes.Wear:InvokeServer(tonumber(v.AssetId))
                        task.wait(0.3)
                    end
                end

                local SkinColor = TPlayer.Character:FindFirstChild("Body Colors")
                if SkinColor then
                    Remotes.ChangeBodyColor:FireServer(tostring(SkinColor.HeadColor))
                    task.wait(0.3)
                end

                if tonumber(PDesc.IdleAnimation) then
                    Remotes.Wear:InvokeServer(tonumber(PDesc.IdleAnimation))
                    task.wait(0.3)
                end

                -- Name, bio, and color
                local Bag = TPlayer:FindFirstChild("PlayersBag")
                if Bag then
                    if Bag:FindFirstChild("RPName") and Bag.RPName.Value ~= "" then
                        Remotes.RPNameText:FireServer("RolePlayName", Bag.RPName.Value)
                        task.wait(0.3)
                    end
                    if Bag:FindFirstChild("RPBio") and Bag.RPBio.Value ~= "" then
                        Remotes.RPNameText:FireServer("RolePlayBio", Bag.RPBio.Value)
                        task.wait(0.3)
                    end
                    if Bag:FindFirstChild("RPNameColor") then
                        Remotes.RPNameColor:FireServer("PickingRPNameColor", Bag.RPNameColor.Value)
                        task.wait(0.3)
                    end
                    if Bag:FindFirstChild("RPBioColor") then
                        Remotes.RPNameColor:FireServer("PickingRPBioColor", Bag.RPBioColor.Value)
                        task.wait(0.3)
                    end
                end
            end
        end
    end
})

-- Define colors for RGB effect
local colors = {
    Color3.new(1, 0, 0),       -- Red
    Color3.new(0, 1, 0),       -- Green
    Color3.new(0, 0, 1),       -- Blue
    Color3.new(1, 1, 0),       -- Yellow
    Color3.new(0, 1, 1),       -- Cyan
    Color3.new(1, 0, 1)        -- Magenta
}

-- Variable to control the state of the House RGB toggle
local isHouseRGBActive = false

-- Function to change the house color
local function changeColor()
    local replicatedStorage = game:GetService("ReplicatedStorage")
    local remoteEvent = replicatedStorage:FindFirstChild("RE") and replicatedStorage.RE:FindFirstChild("1Player1sHous1e")
    
    if not remoteEvent then
        warn("RemoteEvent '1Player1sHous1e' not found.")
        return
    end

    while isHouseRGBActive do
        for _, color in ipairs(colors) do
            if not isHouseRGBActive then return end
            local args = {
                [1] = "ColorPickHouse",
                [2] = color
            }
            pcall(function()
                remoteEvent:FireServer(unpack(args))
            end)
            task.wait(0.8)
        end
    end
end

local function toggleHouseRGB(state)
    isHouseRGBActive = state
    if isHouseRGBActive then
        print("House RGB Activated")
        spawn(changeColor)
    else
        print("House RGB Deactivated")
    end
end

-- Global variables
local isUnbanActive = false

local Tab = Window:MakeTab({"Names", "signature"})

do -- F1L: escopo isolado (reduz locals)
local isNameActive = false
local isBioActive = false

local SectionRGBName = Tab:AddSection({
    Name = "RGB Name"
})

Tab:AddToggle({
    Name = "RGB Name",
    Description = "Activate RGB Name",
    Default = false,
    Callback = function(value)
        isNameActive = value
        print(value and "RGB Name activated" or "RGB Name deactivated")
    end
})


local SectionRGBBio = Tab:AddSection({
    Name = "RGB BIO"
})

Tab:AddToggle({
    Name = "RGB BIO",
    Description = "Activate RGB BIO",
    Default = false,
    Callback = function(value)
        isBioActive = value
        print(value and "RGB BIO activated" or "RGB BIO deactivated")
    end
})


local vibrantColors = {
    Color3.fromRGB(255, 0, 0),   -- Red
    Color3.fromRGB(0, 255, 0),   -- Green
    Color3.fromRGB(0, 0, 255),   -- Blue
    Color3.fromRGB(255, 255, 0), -- Yellow
    Color3.fromRGB(255, 0, 255), -- Magenta
    Color3.fromRGB(0, 255, 255), -- Cyan
    Color3.fromRGB(255, 165, 0), -- Orange
    Color3.fromRGB(128, 0, 128), -- Purple
    Color3.fromRGB(255, 20, 147) -- Hot Pink
}

spawn(function()
    while true do
        if isNameActive then
            local randomColor = vibrantColors[math.random(#vibrantColors)]
            local args = {
                [1] = "PickingRPNameColor",
                [2] = randomColor
            }
            game:GetService("ReplicatedStorage").RE:FindFirstChild("1RPNam1eColo1r"):FireServer(unpack(args))
        end
        wait(0.7)
    end
end)

spawn(function()
    while true do
        if isBioActive then
            local randomColor = vibrantColors[math.random(#vibrantColors)]
            local args = {
                [1] = "PickingRPBioColor",
                [2] = randomColor
            }
            game:GetService("ReplicatedStorage").RE:FindFirstChild("1RPNam1eColo1r"):FireServer(unpack(args))
        end
        wait(0.7)
    end
end)

end
local SectionNames = Tab:AddSection({
    Name = "Add Names to Player"
})

local names = {
    {"Anonymus", " Anonymus "},
    {"PRO", " PRO "},
    {"ERR0R_666", " ERR0R_666 "},
    {"DARKNE1SSS", " DARKNE1SSS "},
    {"GHOST", " GHOST "},
    {"JOKER", " JOKER "},
    {"ADMIN", " ADMIN "},
    {"TUBERS93", " TUBERS 93 "},
    {"CO0LKID", " CO0 LKID "},
    {"GAME ATTACKED BY MAFIA", " GAME ATTACKED BY MAFIA "},
    {"INC0MUN", " INC0MUN"},
    {"BAD BOY", " BAD BOY "}
}

for _, name in ipairs(names) do
    Tab:AddButton({
        Name = "Name: " .. name[1],
        Callback = function()
            game:GetService("ReplicatedStorage").RE["1RPNam1eTex1t"]:FireServer("RolePlayName", name[2])
        end
    })
end



local ChildTab = Window:MakeTab({"Child", "baby"})

do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local RS = game:GetService("ReplicatedStorage")
    local LP = Players.LocalPlayer

    local childTarget = nil
    local childConn = nil

    local function getNames()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then table.insert(list, p.Name) end
        end
        if #list == 0 then table.insert(list, "Ninguem") end
        return list
    end

    ChildTab:AddSection({ Name = "Alvo" })

    local childDropdown = ChildTab:AddDropdown({
        Name = "Selecionar alvo",
        Options = getNames(),
        Default = "",
        Callback = function(value)
            if value ~= "Ninguem" and Players:FindFirstChild(value) then
                childTarget = value
            else
                childTarget = nil
            end
        end
    })

    local function refreshChildList()
        local list = getNames()
        pcall(function() childDropdown:Refresh(list) end)
        if childTarget and not Players:FindFirstChild(childTarget) then
            childTarget = nil
            pcall(function() childDropdown:Set("") end)
        end
        return list
    end

    ChildTab:AddButton({
        Name = "Atualizar lista",
        Callback = function()
            local list = refreshChildList()
            F1L.notify("Child", #list .. " na lista.", 3)
        end
    })
    Players.PlayerAdded:Connect(function() task.delay(0.2, refreshChildList) end)
    Players.PlayerRemoving:Connect(function() task.delay(0.1, refreshChildList) end)
    task.delay(2, refreshChildList)

    ChildTab:AddSection({ Name = "Enviar criança" })

    local childActive = false   -- so e true depois de enviar a criança de verdade
    local childModel = nil
    local childName, childBio = "", ""
    local rgbName, rgbConn = false, nil
    local tagGui, nameLbl, bioLbl

    local function babyRemote()
        local re = RS:FindFirstChild("RE")
        return re and re:FindFirstChild("1Bab1yFollo1w")
    end

    -- ── nome / bio / RGB da criança (etiqueta em cima da cabeça dela) ──
    -- o remote de nome do Brookhaven (RolePlayName) so muda o nome do PROPRIO
    -- jogador (era isso que estava trocando o seu). A criança nao tem remote de
    -- nome, entao a etiqueta e criada no cliente, em cima da cabeça da criança.
    local function getChildModel()
        if childModel and childModel.Parent then return childModel end
        local mine = workspace:FindFirstChild(LP.Name)
        return mine and mine:FindFirstChild("FollowCharacter")
    end

    local function destroyTag()
        if tagGui then pcall(function() tagGui:Destroy() end) end
        tagGui, nameLbl, bioLbl = nil, nil, nil
    end

    local function refreshTag()
        local fc = getChildModel()
        if not fc or (childName == "" and childBio == "") then
            destroyTag()
            return
        end
        local adornee = fc:FindFirstChild("Head") or fc:FindFirstChild("Torso")
            or fc:FindFirstChildWhichIsA("BasePart")
        if not adornee then return end
        if not (tagGui and tagGui.Parent and tagGui.Adornee == adornee) then
            destroyTag()
            tagGui = Instance.new("BillboardGui")
            tagGui.Name = "F1L_ChildTag"
            tagGui.Adornee = adornee
            tagGui.Size = UDim2.new(0, 220, 0, 46)
            tagGui.StudsOffset = Vector3.new(0, 2.2, 0)
            tagGui.AlwaysOnTop = true
            tagGui.Parent = adornee

            nameLbl = Instance.new("TextLabel")
            nameLbl.BackgroundTransparency = 1
            nameLbl.Size = UDim2.new(1, 0, 0, 26)
            nameLbl.Font = Enum.Font.GothamBold
            nameLbl.TextSize = 20
            nameLbl.TextColor3 = Color3.new(1, 1, 1)
            nameLbl.TextStrokeTransparency = 0.3
            nameLbl.Parent = tagGui

            bioLbl = Instance.new("TextLabel")
            bioLbl.BackgroundTransparency = 1
            bioLbl.Position = UDim2.new(0, 0, 0, 26)
            bioLbl.Size = UDim2.new(1, 0, 0, 18)
            bioLbl.Font = Enum.Font.Gotham
            bioLbl.TextSize = 13
            bioLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
            bioLbl.TextStrokeTransparency = 0.5
            bioLbl.Parent = tagGui
        end
        nameLbl.Text = childName
        bioLbl.Text = childBio
    end

    local function setRgb(on)
        rgbName = on
        if rgbConn then rgbConn:Disconnect() rgbConn = nil end
        if on then
            rgbConn = RunService.Heartbeat:Connect(function()
                if nameLbl and nameLbl.Parent then
                    nameLbl.TextColor3 = Color3.fromHSV((tick() * 0.4) % 1, 1, 1)
                end
            end)
        elseif nameLbl then
            nameLbl.TextColor3 = Color3.new(1, 1, 1)
        end
    end

    -- ── enviar criança ────────────────────────────────────────
    local function stopChild()
        if childConn then childConn:Disconnect() childConn = nil end
        destroyTag()
        childModel = nil
        childActive = false
        local r = babyRemote()
        if r then
            -- a criança so existe enquanto a funcao esta ativa: ao desligar, some
            pcall(function() r:FireServer("DeleteFollowCharacter") end)
        end
    end

    ChildTab:AddToggle({
        Name = "Enviar criança",
        Description = "Envia a criança pro jogador selecionado acima",
        Default = false,
        Callback = function(on)
            if not on then
                -- o toggle dispara com false ao ser criado; sem isso a criança
                -- aparecia sozinha assim que o script era executado
                if childActive then stopChild() end
                return
            end
            if not childTarget or not Players:FindFirstChild(childTarget) then
                F1L.notify("Child", "Selecione um alvo primeiro.", 4)
                return
            end
            local r = babyRemote()
            if not r then
                F1L.notify("Child", "Remote da criança nao encontrado.", 4)
                return
            end
            local mine = workspace:FindFirstChild(LP.Name)
            if not mine or not mine:FindFirstChild("FollowCharacter") then
                pcall(function() r:FireServer("CharacterFollowSpawnPlayer", "BabyBoy") end)
                task.wait(0.4)
            end
            mine = workspace:FindFirstChild(LP.Name)
            local target = childTarget
            local tModel = workspace:FindFirstChild(target)
            if not (mine and tModel and mine:FindFirstChild("FollowCharacter")) then
                F1L.notify("Child", "Nao consegui achar a criança ou o alvo.", 4)
                return
            end
            for _, v in ipairs(mine:GetChildren()) do
                if v:IsA("BasePart") then v.CanCollide = true end
            end
            childModel = mine.FollowCharacter
            childModel.Parent = tModel
            childActive = true
            if childConn then childConn:Disconnect() end
            childConn = RunService.Heartbeat:Connect(function()
                local tm = workspace:FindFirstChild(target)
                local fc = tm and tm:FindFirstChild("FollowCharacter")
                local torso = fc and fc:FindFirstChild("Torso")
                local hrp = tm and tm:FindFirstChild("HumanoidRootPart")
                if torso and hrp and torso:FindFirstChild("BodyPosition") then
                    torso.BodyPosition.Position = hrp.Position - (hrp.CFrame.LookVector * 3)
                    if torso:FindFirstChild("BodyGyro") then torso.BodyGyro.CFrame = hrp.CFrame end
                end
            end)
            refreshTag()
            F1L.notify("Child", "Criança enviada pra " .. target .. ".", 3)
        end
    })

    ChildTab:AddSection({ Name = "Nome / Bio da criança" })

    ChildTab:AddTextBox({
        Name = "Nome",
        PlaceholderText = "nome da criança",
        Callback = function(text)
            childName = tostring(text or "")
            refreshTag()
        end
    })

    ChildTab:AddTextBox({
        Name = "Bio",
        PlaceholderText = "bio da criança",
        Callback = function(text)
            childBio = tostring(text or "")
            refreshTag()
        end
    })

    ChildTab:AddToggle({
        Name = "Nome RGB",
        Description = "O nome da criança fica trocando de cor (arco-iris)",
        Default = false,
        Callback = function(on)
            refreshTag()
            setRgb(on)
        end
    })
end

-- ==========================================================
-- ABA EMOJIS: toque na imagem pra o seu personagem fazer a animacao.
-- A animacao e carregada no Animator do SEU personagem, e o Roblox replica
-- isso pro servidor, entao os outros jogadores veem tambem.
-- ==========================================================
do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local LP = Players.LocalPlayer

    local EMOJIS = {
        { img = "rbxassetid://94889472542961",  anim = "rbxassetid://106708015414624" },
        { img = "rbxassetid://134633241268891", anim = "rbxassetid://79216795769647"  },
        { img = "rbxassetid://72114873708122",  anim = "rbxassetid://104131847054135" },
        { img = "rbxassetid://136462075773439", anim = "rbxassetid://128544253388570" },
        { img = "rbxassetid://107466750622578", anim = "rbxassetid://110944686324010" },
        { img = "rbxassetid://127454019482539", anim = "rbxassetid://99054845091457"  },
        { img = "rbxassetid://138840391497128", anim = "rbxassetid://110276251507187" },
        { img = "rbxassetid://105506662689787", anim = "rbxassetid://81420534734372"  },
    }
    local SOON_TXT = "Em breve terá mais emojis!!! 🫡"
    local STOP_TXT = "Parar animação"

    local EmojiTab = Window:MakeTab({"Emojis", "smile"})
    EmojiTab:AddParagraph({ SOON_TXT, "" })

    local current, currentTrack, moveConn
    local playToken = 0
    local cells = {}

    local function paintSelection()
        for i, c in pairs(cells) do
            local st = c:FindFirstChildOfClass("UIStroke")
            if st then st.Color = (i == current) and Color3.new(1, 1, 1) or Color3.fromRGB(60, 60, 60) end
        end
    end

    local function stopEmoji()
        playToken = playToken + 1
        if moveConn then moveConn:Disconnect() moveConn = nil end
        if currentTrack then
            pcall(function() currentTrack:Stop(0.2) end)
            currentTrack = nil
        end
        current = nil
        paintSelection()
    end

    -- ---------- carregador de animacao ----------
    -- Animacao de outro dono nao toca por AnimationId direto no Brookhaven.
    -- Entao tenta em 2 passos:
    --   1) AnimationId direto no Animator;
    --   2) se nao carregar (Length = 0), baixa o asset com game:GetObjects,
    --      registra o KeyframeSequence (KeyframeSequenceProvider) e toca pelo id novo.
    local function tryTrack(animator, id)
        local anim = Instance.new("Animation")
        anim.AnimationId = id
        local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
        if not ok or not track then return nil end
        track.Priority = Enum.AnimationPriority.Action4
        return track
    end

    local function waitLoaded(track, secs)
        local t0 = os.clock()
        while track.Length == 0 and os.clock() - t0 < secs do task.wait(0.1) end
        return track.Length > 0
    end

    local function safePlayAnimation(char, animId)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return nil end
        local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
        local id = tostring(animId)
        if tonumber(id) then id = "rbxassetid://" .. id end

        -- 1) direto
        local track = tryTrack(animator, id)
        if track then
            pcall(function() track:Play(0.15) end)
            if waitLoaded(track, 2) then return track end
            pcall(function() track:Stop(0) track:Destroy() end)
        end

        -- 2) baixa o asset e registra o KeyframeSequence
        local okO, objs = pcall(function() return game:GetObjects(id) end)
        local obj = okO and objs and objs[1]
        if obj then
            local newId
            local ks = obj:IsA("KeyframeSequence") and obj
                or obj:FindFirstChildWhichIsA("KeyframeSequence", true)
            if ks then
                local okR, res = pcall(function()
                    return game:GetService("KeyframeSequenceProvider"):RegisterKeyframeSequence(ks)
                end)
                if okR and res and tostring(res) ~= "" then newId = tostring(res) end
            elseif obj:IsA("Animation") and obj.AnimationId ~= "" then
                newId = obj.AnimationId
            end
            if newId then
                local t2 = tryTrack(animator, newId)
                if t2 then
                    pcall(function() t2:Play(0.15) end)
                    if waitLoaded(t2, 2.5) then return t2 end
                    pcall(function() t2:Stop(0) t2:Destroy() end)
                end
            end
        end
        return nil
    end
    F1L.safePlayAnimation = safePlayAnimation

    local function playEmoji(idx)
        if current == idx then stopEmoji() return end
        stopEmoji()
        local my = playToken
        if EMOJIS[idx].anim == "" then
            F1L.notify("Emojis", "Esse emoji ainda nao tem animacao configurada.", 3)
            return
        end
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then
            F1L.notify("Emojis", "Personagem nao encontrado.", 3)
            return
        end
        local track = safePlayAnimation(char, EMOJIS[idx].anim)
        -- tocou outro emoji / parou / respawnou enquanto carregava
        if my ~= playToken or LP.Character ~= char then
            if track then pcall(function() track:Stop(0) end) end
            return
        end
        if not track then
            F1L.notify("Emojis", "Nao consegui carregar a animacao.", 4)
            return
        end
        track.Looped = true
        currentTrack, current = track, idx
        paintSelection()

        -- ao andar ou pular, a animacao para (como emote normal)
        moveConn = RunService.Heartbeat:Connect(function()
            if not hum.Parent or hum.MoveDirection.Magnitude > 0.1 then stopEmoji() end
        end)
    end

    LP.CharacterAdded:Connect(function() stopEmoji() end)

    EmojiTab:AddButton({ Name = STOP_TXT, Callback = function() stopEmoji() end })

    -- localiza o elemento criado pela library pra encaixar a grade de imagens
    local function findElement(text)
        local roots = {}
        pcall(function() if gethui then table.insert(roots, gethui()) end end)
        table.insert(roots, game:GetService("CoreGui"))
        local pg = LP:FindFirstChild("PlayerGui")
        if pg then table.insert(roots, pg) end
        for _, root in ipairs(roots) do
            local okK, kids = pcall(function() return root:GetChildren() end)
            if okK then
                for _, g in ipairs(kids) do
                    if g:IsA("ScreenGui") and g.Name ~= "F1L_Notify" and g.Name ~= "F1L_LoadingScreen"
                        and g.Name ~= "F1L_LangSelect" then
                        local okD, desc = pcall(function() return g:GetDescendants() end)
                        if okD then
                            for _, d in ipairs(desc) do
                                if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text == text then
                                    local n = d
                                    while n.Parent and n.Parent ~= g and not n.Parent:IsA("ScrollingFrame") do
                                        n = n.Parent
                                    end
                                    if n.Parent and n.Parent:IsA("ScrollingFrame") then
                                        return n, n.Parent
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        return nil
    end

    local function buildGrid()
        local stopEl, container = findElement(F1L.tr(STOP_TXT))
        if not stopEl then return false end
        local grid = Instance.new("Frame")
        grid.Name = "F1L_EmojiGrid"
        grid.BackgroundTransparency = 1
        grid.Size = UDim2.new(1, 0, 0, 0)
        grid.AutomaticSize = Enum.AutomaticSize.Y
        grid.LayoutOrder = stopEl.LayoutOrder
        stopEl.LayoutOrder = stopEl.LayoutOrder + 1
        grid.Parent = container
        local pad = Instance.new("UIPadding", grid)
        pad.PaddingTop = UDim.new(0, 4)
        pad.PaddingBottom = UDim.new(0, 4)
        local gl = Instance.new("UIGridLayout", grid)
        gl.CellSize = UDim2.fromOffset(92, 92)
        gl.CellPadding = UDim2.fromOffset(8, 8)
        gl.SortOrder = Enum.SortOrder.LayoutOrder
        for i, e in ipairs(EMOJIS) do
            local b = Instance.new("ImageButton")
            b.LayoutOrder = i
            b.AutoButtonColor = true
            b.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
            b.BorderSizePixel = 0
            b.Image = e.img
            b.ScaleType = Enum.ScaleType.Fit
            b.Parent = grid
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
            local st = Instance.new("UIStroke", b)
            st.Thickness = 2
            st.Color = Color3.fromRGB(60, 60, 60)
            b.Activated:Connect(function() playEmoji(i) end)
            cells[i] = b
        end
        return true
    end

    -- a library cria os elementos de forma assincrona; tenta algumas vezes
    task.spawn(function()
        local placed = false
        for _ = 1, 20 do
            local ok, res = pcall(buildGrid)
            if ok and res then placed = true break end
            task.wait(0.25)
        end
        if not placed then
            -- plano B: botoes de texto na propria aba
            for i = 1, #EMOJIS do
                EmojiTab:AddButton({ Name = "Emoji " .. i, Callback = function() playEmoji(i) end })
            end
        end
    end)
end

-- Local Player Tab

local Troll = Window:MakeTab({"Troll Players", "skull"})


local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")
local RunService = game:GetService("RunService")
local cam = workspace.CurrentCamera


local selectedPlayerName = nil
local methodKill = nil
getgenv().Target = nil
local Character = LocalPlayer.Character
local Humanoid = Character and Character:WaitForChild("Humanoid")
local RootPart = Character and Character:WaitForChild("HumanoidRootPart")

-- VoidGuard: lembra quem ja foi mandado pro void (nao foca de novo ate ele respawnar)
local VoidGuard = { voided = {}, busy = false, VOID_Y = -450 }
function VoidGuard.notify(t, m)
    F1L.notify(t, m, 4)
end
function VoidGuard.isVoided(plr)
    if not plr then return false end
    if VoidGuard.voided[plr.UserId] then return true end
    local c = plr.Character
    local r = c and c:FindFirstChild("HumanoidRootPart")
    if r and r.Position.Y < VoidGuard.VOID_Y then
        VoidGuard.voided[plr.UserId] = true
        return true
    end
    return false
end
function VoidGuard.mark(plr)
    if plr then VoidGuard.voided[plr.UserId] = true end
end
local function vgWatch(p)
    p.CharacterAdded:Connect(function() VoidGuard.voided[p.UserId] = nil end)
end
for _, p in ipairs(Players:GetPlayers()) do vgWatch(p) end
Players.PlayerAdded:Connect(vgWatch)
Players.PlayerRemoving:Connect(function(p) VoidGuard.voided[p.UserId] = nil end)

-- ==========================================================
-- METODO PROP + KILL PROP ALL + BUS (portados do hub v9.7)
-- Tudo dentro de um do-block; so exporta o necessario em F1L
-- ==========================================================
do
    local Players           = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local RunService        = game:GetService("RunService")
    local LocalPlayer       = Players.LocalPlayer
    local notify            = F1L.notify

    local VOID_Y     = -500
    local FALL_SPEED = 8000

    local function getHRP()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end
    F1L.getHRP = getHRP

    local function applyNetworkBypass()
        if F1L.pauseNetBypass then return end -- Black Hole ligado: ele cuida do SimulationRadius sozinho (igual Night Hub)
        pcall(function()
            if sethiddenproperty then
                sethiddenproperty(LocalPlayer, "MaximumSimulationRadius", math.huge)
                sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
            end
            if setsimulationradius then setsimulationradius(math.huge, math.huge) end
        end)
    end
    task.spawn(function() while task.wait(0.1) do applyNetworkBypass() end end)
    F1L.applyNetworkBypass = applyNetworkBypass

    local function targetDead(pl)
        local ch = pl and pl.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local root = ch and ch:FindFirstChild("HumanoidRootPart")
        if not hum or not root then return true end
        return hum.Health <= 0 or root.Position.Y < -200
    end
    F1L.targetDead = targetDead

    local function restoreLocalCharacter(safeCF)
        if not safeCF then return end
        local c = LocalPlayer.Character
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        local root = getHRP()
        if not root then return end
        pcall(function()
            if hum then hum.Sit = false hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
            root.AssemblyLinearVelocity  = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.CFrame = safeCF + Vector3.new(0, 3, 0)
        end)
    end

    local function guardLocalCharacter(safeCF)
        local root = getHRP()
        if not root or not safeCF then return end
        if root.Position.Y < safeCF.Position.Y - 30 or root.Position.Y < -350 then
            restoreLocalCharacter(safeCF)
        end
    end

    -- ── props ─────────────────────────────────────────────────
    local function getPropPart(p)
        if not p then return nil end
        if p:IsA("BasePart") then return p end
        return p.PrimaryPart or p:FindFirstChildWhichIsA("BasePart", true)
    end
    F1L.getPropPart = getPropPart

    local function isBadProp(obj)
        if not obj or not obj.Parent then return true end
        local blocked = {baseplate=true,base=true,ground=true,floor=true,terrain=true,
            map=true,chao=true,piso=true,spawnlocation=true}
        local cur = obj
        while cur and cur ~= workspace do
            local ln = cur.Name:lower()
            if blocked[ln] or ln:find("baseplate") or ln:find("ground") or ln:find("terrain") then return true end
            if cur:IsA("Model") and (cur:FindFirstChildOfClass("Humanoid") or cur.Name:find("Car") or cur.Name:find("Bus")) then return true end
            if cur:IsA("Tool") or cur:IsA("Terrain") or cur.Name == "Vehicles" then return true end
            cur = cur.Parent
        end
        local root = getPropPart(obj)
        if root then local sz = root.Size if sz.X >= 200 or sz.Z >= 200 or sz.Y >= 150 then return true end end
        return false
    end

F1L.isBadProp = isBadProp

    local function scanProps()
        local mv = {}
        for _, o in ipairs(workspace:GetDescendants()) do
            if (o:IsA("Model") or o:IsA("BasePart")) and not isBadProp(o) then
                local hs = o:IsA("Seat") or o:IsA("VehicleSeat") or o:FindFirstChildWhichIsA("Seat", true) or o:FindFirstChildWhichIsA("VehicleSeat", true)
                if hs and o:FindFirstChild("SetCurrentCFrame") then table.insert(mv, o) end
            end
        end
        if #mv == 0 then
            for _, o in ipairs(workspace:GetDescendants()) do
                if (o:IsA("Model") or o:IsA("BasePart")) and not isBadProp(o) then
                    if o:FindFirstChildWhichIsA("Seat", true) or o:FindFirstChildWhichIsA("VehicleSeat", true) then table.insert(mv, o) end
                end
            end
        end
        return mv
    end

    local function getNearestProp()
        local props = scanProps()
        if #props == 0 then return nil end
        local hrp = getHRP()
        local best, bestD = props[1], math.huge
        for _, p in ipairs(props) do
            local r = getPropPart(p)
            if r and hrp then local d = (r.Position - hrp.Position).Magnitude if d < bestD then bestD = d best = p end end
        end
        return best
    end

    local function moveProp(prop, cf)
        if not prop or not prop.Parent then return end
        local rem = prop:FindFirstChild("SetCurrentCFrame")
        if rem and rem:IsA("RemoteFunction") then pcall(function() rem:InvokeServer(cf) end)
        elseif rem and rem:IsA("RemoteEvent") then pcall(function() rem:FireServer(cf) end) end
        pcall(function()
            if prop:IsA("Model") then
                if prop.PrimaryPart then prop:SetPrimaryPartCFrame(cf) else prop:PivotTo(cf) end
            else prop.CFrame = cf end
        end)
    end
    F1L.moveProp = moveProp
    F1L.getNearestProp = getNearestProp

    local function isTargetSeatedOn(prop, hum)
        if not prop or not prop.Parent or not hum or hum.Health <= 0 then return false end
        local sp = hum.SeatPart
        if sp and (sp == prop or sp:IsDescendantOf(prop)) then return true end
        if (prop:IsA("Seat") or prop:IsA("VehicleSeat")) and prop.Occupant == hum then return true end
        for _, d in ipairs(prop:GetDescendants()) do
            if (d:IsA("Seat") or d:IsA("VehicleSeat")) and d.Occupant == hum then return true end
        end
        return false
    end

    -- ── METODO PROP (1 alvo) ──────────────────────────────────
    local function executePropMakerKill(tp, selProp)
        if not tp or tp == LocalPlayer then return end
        applyNetworkBypass()
        local tc = tp.Character
        local tr = tc and tc:FindFirstChild("HumanoidRootPart")
        local th = tc and tc:FindFirstChildOfClass("Humanoid")
        if not tr or not th then return end
        local prop = selProp or getNearestProp()
        if not prop then notify("PropMaker", "Nenhum prop no mapa!", 3) return end
        local pr = getPropPart(prop)
        if not pr then return end
        local origCF = pr.CFrame
        notify("PropMaker", "Enviando prop para " .. tp.Name .. "...")
        local off = CFrame.new(0, -0.5, 0)
        pcall(function() local sz = tc:GetExtentsSize() if sz and sz.Y then off = CFrame.new(0, -sz.Y / 2, 0) end end)
        for _, p in ipairs(prop:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end

        local ss, seated = tick(), false
        while tick() - ss < 2.2 and tr.Parent and th.Health > 0 do
            applyNetworkBypass()
            pcall(function()
                if pr.Parent then pr.AssemblyAngularVelocity = Vector3.zero pr.AssemblyLinearVelocity = Vector3.zero end
                moveProp(prop, tr.CFrame * off)
            end)
            if isTargetSeatedOn(prop, th) then seated = true break end
            task.wait(0.03)
        end
        if not seated then
            pcall(function() moveProp(prop, origCF) end)
            notify("PropMaker", "Servidor nao confirmou; cancelado.", 4)
            return
        end

        notify("PropMaker", "Alvo sentado; puxando para o Void...")
        local ds, voidCF = tick(), CFrame.new(tr.Position.X, VOID_Y - 250, tr.Position.Z) * off
        while tick() - ds < 1.2 do
            if not prop.Parent or not tr.Parent or th.Health <= 0 then break end
            applyNetworkBypass()
            pcall(function()
                if pr.Parent then pr.AssemblyLinearVelocity = Vector3.new(0, -FALL_SPEED, 0) pr.AssemblyAngularVelocity = Vector3.zero end
                moveProp(prop, voidCF)
            end)
            task.wait(0.03)
        end
        -- marca como "ja mandado pro void" (nao foca de novo)
        if tr.Parent and tr.Position.Y < (VoidGuard and VoidGuard.VOID_Y or -200) then
            if VoidGuard then VoidGuard.mark(tp) end
            notify("PropMaker", tp.Name .. " foi mandado pro void.", 3)
        end
        if pr.Parent then
            pcall(function() pr.AssemblyLinearVelocity = Vector3.zero pr.AssemblyAngularVelocity = Vector3.zero moveProp(prop, origCF) end)
            task.wait(0.1)
        end
    end
    F1L.propKill = executePropMakerKill

    -- ── KILL PROP ALL ─────────────────────────────────────────
    local KillPropAll = { Stop = false, ProtActive = false, ProtConn = nil, SafeCF = nil, Finished = true }

    local function stopKillPropAll(silent)
        KillPropAll.Stop = true
        KillPropAll.ProtActive = false
        if KillPropAll.ProtConn then pcall(function() KillPropAll.ProtConn:Disconnect() end) KillPropAll.ProtConn = nil end
        restoreLocalCharacter(KillPropAll.SafeCF)
        if not silent then notify("Kill Prop All", "Desativado! Voce esta livre.") end
    end
    F1L.stopKillPropAll = stopKillPropAll

    local function executePropThroughTargets(prop, targets)
        if not prop or not prop.Parent then return end
        for _, tp in ipairs(targets) do
            if KillPropAll.Stop then break end
            if not prop or not prop.Parent then break end
            if not tp.Parent then continue end
            if VoidGuard and VoidGuard.isVoided(tp) then continue end   -- nao foca quem ja foi pro void
            local tc = tp.Character
            local tr = tc and tc:FindFirstChild("HumanoidRootPart")
            local th = tc and tc:FindFirstChildOfClass("Humanoid")
            if not tr or not th or th.Health <= 0 then continue end
            local pr = getPropPart(prop)
            if not pr or not pr.Parent then break end
            local off = CFrame.new(0, -0.5, 0)
            pcall(function() local sz = tc:GetExtentsSize() if sz and sz.Y then off = CFrame.new(0, -sz.Y / 2, 0) end end)
            pcall(function() for _, p in ipairs(prop:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end end)
            local ss, seated = tick(), false
            while tick() - ss < 2.2 and not KillPropAll.Stop do
                if not prop.Parent or not tr.Parent or th.Health <= 0 then break end
                applyNetworkBypass()
                pcall(function()
                    if pr.Parent then pr.AssemblyAngularVelocity = Vector3.zero pr.AssemblyLinearVelocity = Vector3.zero end
                    moveProp(prop, tr.CFrame * off)
                end)
                if isTargetSeatedOn(prop, th) then seated = true break end
                task.wait(0.03)
            end
            if not seated then task.wait(0.05) continue end
            if prop.Parent and tr.Parent and th.Health > 0 and not KillPropAll.Stop then
                local ds = tick()
                local vCF = CFrame.new(tr.Position.X, VOID_Y - 250, tr.Position.Z) * off
                while tick() - ds < 1.2 and not KillPropAll.Stop do
                    if not prop.Parent or not tr.Parent or th.Health <= 0 then break end
                    applyNetworkBypass()
                    pcall(function()
                        if pr.Parent then pr.AssemblyLinearVelocity = Vector3.new(0, -FALL_SPEED, 0) pr.AssemblyAngularVelocity = Vector3.zero end
                        moveProp(prop, vCF)
                    end)
                    task.wait(0.03)
                end
                if tr.Parent and VoidGuard and tr.Position.Y < VoidGuard.VOID_Y then VoidGuard.mark(tp) end
            end
            task.wait(0.05)
        end
    end

    local function executeKillPropAll()
        if not KillPropAll.Finished then notify("Kill Prop All", "Ja esta rodando! Use o ON/OFF.", 3) return end
        KillPropAll.Stop = false
        KillPropAll.Finished = false
        local props = scanProps()
        local uProps, seen = {}, {}
        for _, p in ipairs(props) do
            local hs = p and (p:IsA("Seat") or p:IsA("VehicleSeat") or p:FindFirstChildWhichIsA("Seat", true) or p:FindFirstChildWhichIsA("VehicleSeat", true))
            if p and p.Parent and getPropPart(p) and hs and not seen[p] then seen[p] = true table.insert(uProps, p) end
        end
        if #uProps == 0 then notify("Kill Prop All", "Nenhum prop encontrado!") KillPropAll.Finished = true return end
        local targets = {}
        for _, pl in ipairs(Players:GetPlayers()) do if pl ~= LocalPlayer then table.insert(targets, pl) end end
        if #targets == 0 then notify("Kill Prop All", "Sem outros jogadores.") KillPropAll.Finished = true return end
        local mr = getHRP()
        local safeCF = mr and mr.CFrame or nil
        KillPropAll.SafeCF = safeCF
        KillPropAll.ProtActive = true
        KillPropAll.ProtConn = RunService.Heartbeat:Connect(function()
            if not KillPropAll.ProtActive then return end
            guardLocalCharacter(KillPropAll.SafeCF)
        end)
        notify("Kill Prop All", "Movendo " .. #uProps .. " props contra " .. #targets .. " jogadores!")
        local done, total = 0, #uProps
        for _, p in ipairs(uProps) do
            task.spawn(function()
                local ok, err = pcall(function() executePropThroughTargets(p, targets) end)
                if not ok then warn("[F1L BH] " .. tostring(err)) end
                done += 1
                if done >= total or KillPropAll.Stop then
                    KillPropAll.ProtActive = false
                    if KillPropAll.ProtConn then KillPropAll.ProtConn:Disconnect() KillPropAll.ProtConn = nil end
                    restoreLocalCharacter(KillPropAll.SafeCF)
                    KillPropAll.Finished = true
                    notify("Kill Prop All", KillPropAll.Stop and "Interrompido! Voce esta livre." or "Todos os props concluiram!")
                end
            end)
        end
    end
    F1L.killPropAll = executeKillPropAll

    -- ── BUS (usado pelo Kill All) ─────────────────────────────
    local function GetBus()
        local v = workspace:FindFirstChild("Vehicles")
        if not v then return nil end
        local pre = LocalPlayer.Name
        for _, veh in ipairs(v:GetChildren()) do
            if veh.Name:sub(1, #pre) == pre then return veh end
        end
        return nil
    end

    local function SpawnBus()
        local v = workspace:FindFirstChild("Vehicles")
        local bus = v and (v:FindFirstChild(LocalPlayer.Name .. "Car") or v:FindFirstChild(LocalPlayer.Name .. "Bus"))
        if bus then return bus end
        local re = ReplicatedStorage:FindFirstChild("RE")
        local hrp = getHRP()
        if not hrp then return nil end
        if re and re:FindFirstChild("1Cair") then
            local had = {}
            if v then for _, veh in ipairs(v:GetChildren()) do had[veh] = true end end
            pcall(function() re["1Cair"]:FireServer("PickingCar", "SchoolBus") end) task.wait(0.4)
            pcall(function() re["1Cair"]:FireServer("PickingCar", "Bus") end)
            local s0 = tick()
            while not bus and tick() - s0 < 4 do
                task.wait(0.2)
                if v then
                    for _, veh in ipairs(v:GetChildren()) do
                        if not had[veh] and veh.Name:sub(1, #LocalPlayer.Name) == LocalPlayer.Name then
                            local ln = veh.Name:lower()
                            if ln:find("bus") or ln:find("car") then bus = veh end
                        end
                    end
                end
            end
            if bus then return bus end
        end
        local orig = hrp.CFrame
        hrp.CFrame = CFrame.new(1118.81, 75.998, -1138.61) task.wait(0.5)
        if re and re:FindFirstChild("1Cair") then
            pcall(function() re["1Cair"]:FireServer("PickingCar", "SchoolBus") end) task.wait(0.3)
            pcall(function() re["1Cair"]:FireServer("PickingCar", "Bus") end)
        end
        local s1 = tick()
        repeat bus = GetBus() task.wait(0.3) until bus or tick() - s1 > 5
        hrp.CFrame = orig
        return bus
    end

    local function doBusDriverKill(tp)
        if not tp or tp == LocalPlayer then return end
        applyNetworkBypass()
        local tc = tp.Character
        local tr = tc and tc:FindFirstChild("HumanoidRootPart")
        local th = tc and tc:FindFirstChildOfClass("Humanoid")
        if not tr or not th then return end
        local mc = LocalPlayer.Character
        local mr = getHRP()
        local mh = mc and mc:FindFirstChildOfClass("Humanoid")
        if not mr or not mh then return end
        local orig = mr.CFrame
        local bus = SpawnBus()
        if not bus then return end
        local ds = bus:FindFirstChildWhichIsA("VehicleSeat", true)
        if not ds then ds = bus:FindFirstChildWhichIsA("Seat", true) or bus.PrimaryPart end
        if not ds then return end
        F1L.sitPaused = true
        mr.CFrame = ds.CFrame * CFrame.new(0, 2, 0) task.wait(0.2)
        pcall(function() ds:Sit(mh) end) task.wait(0.4)
        local ang, s = 0, tick()
        while tick() - s < 4.5 do
            if not tr.Parent or th.Health <= 0 then break end
            applyNetworkBypass()
            ang += 45
            pcall(function()
                bus:PivotTo(tr.CFrame * CFrame.Angles(0, math.rad(ang), 0))
                ds.AssemblyLinearVelocity = Vector3.new(0, -10, 0)
            end)
            if th.Sit then break end
            task.wait()
        end
        local ds2 = tick()
        while tick() - ds2 < 3.5 do
            if not tr.Parent or th.Health <= 0 then break end
            applyNetworkBypass()
            pcall(function()
                ds.AssemblyLinearVelocity = Vector3.new(0, -FALL_SPEED, 0)
                tr.AssemblyLinearVelocity = Vector3.new(0, -FALL_SPEED, 0)
                bus:PivotTo(CFrame.new(tr.Position))
            end)
            task.wait()
            if tr.Position.Y <= VOID_Y then break end
        end
        if tr.Parent and VoidGuard and tr.Position.Y < VoidGuard.VOID_Y then VoidGuard.mark(tp) end
        F1L.sitPaused = false
        pcall(function() mh.Sit = false end) task.wait(0.1)
        if mr.Parent then mr.CFrame = orig mr.AssemblyLinearVelocity = Vector3.zero mr.AssemblyAngularVelocity = Vector3.zero end
        pcall(function()
            local re = ReplicatedStorage:FindFirstChild("RE")
            if re and re:FindFirstChild("1Cair") then re["1Cair"]:FireServer("DeleteAllVehicles") end
        end)
    end
    F1L.busKill = doBusDriverKill
end

-- ==========================================================
-- ABA PROP: Prop Orbit em VORTICE + PROP RGB
-- O Prop Orbit agora pega TODOS os props que voce bota no chao
-- e monta o vortice em aneis (igual nas imagens) em volta do
-- jogador selecionado (ou de voce, se nao selecionar ninguem).
-- "Prop RGB" deixa os props em RGB.
-- ==========================================================
do
    local Players     = game:GetService("Players")
    local RunService  = game:GetService("RunService")
    local Workspace   = game:GetService("Workspace")
    local RS          = game:GetService("ReplicatedStorage")
    local LocalPlayer = Players.LocalPlayer
    local notify      = F1L.notify

    local PropTab = Window:MakeTab({"Prop", "prop"})

    local MAX_PROPS     = 60
    local CAPTURE_RANGE = 70
    local propTargetName = nil
    local orbitActive    = false
    local rgbActive      = false
    local captured, capturedSet = {}, {}
    local orbitConn, rgbConn, addedConn
    local t0 = tick()

    -- ── selecionar jogador ──────────────────────────────────
    local function getPropPlayerList()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then table.insert(list, p.Name) end
        end
        if #list == 0 then table.insert(list, "Ninguem") end
        return list
    end

    local propDropdown = PropTab:AddDropdown({
        Name = "Select Player",
        Options = getPropPlayerList(),
        Default = "",
        Callback = function(value)
            if value == "Ninguem" or value == "" then propTargetName = nil
            else propTargetName = value end
        end
    })

    local function refreshPropPlayerList()
        local list = getPropPlayerList()
        pcall(function() propDropdown:Refresh(list) end)
        if propTargetName and not Players:FindFirstChild(propTargetName) then
            propTargetName = nil
            pcall(function() propDropdown:Set("") end)
        end
        return list
    end

    PropTab:AddButton({
        Name = "Atualizar Lista de Jogadores",
        Callback = function()
            local list = refreshPropPlayerList()
            notify("Prop", #list .. " na lista.", 3)
        end
    })

    Players.PlayerAdded:Connect(function() task.delay(0.2, refreshPropPlayerList) end)
    Players.PlayerRemoving:Connect(function() refreshPropPlayerList() end)
    task.delay(2, refreshPropPlayerList)

    -- ── captura dos props ───────────────────────────────────
    local function myRoot()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    -- centro do vortice: jogador selecionado, ou voce
    local function centerRoot()
        local tp = propTargetName and Players:FindFirstChild(propTargetName)
        local r = tp and tp.Character and tp.Character:FindFirstChild("HumanoidRootPart")
        return r or myRoot()
    end

    -- prop de verdade do Brookhaven = Model/Part com Seat e o remote SetCurrentCFrame
    local function isPropCandidate(o)
        if not o or not o.Parent or capturedSet[o] then return false end
        if not (o:IsA("Model") or o:IsA("BasePart")) then return false end
        if not o:FindFirstChild("SetCurrentCFrame") then return false end
        if F1L.isBadProp and F1L.isBadProp(o) then return false end
        local hasSeat = o:IsA("Seat") or o:IsA("VehicleSeat")
            or o:FindFirstChildWhichIsA("Seat", true) or o:FindFirstChildWhichIsA("VehicleSeat", true)
        return hasSeat and true or false
    end

    local function propParts(o)
        local list = {}
        if o:IsA("BasePart") then table.insert(list, o) end
        for _, d in ipairs(o:GetDescendants()) do
            if d:IsA("BasePart") then table.insert(list, d) end
        end
        return list
    end

    local function propPos(o)
        local r = F1L.getPropPart and F1L.getPropPart(o)
        return r and r.Position
    end

    local partsCache = setmetatable({}, {__mode = "k"})
    local function noCollide(o)
        local list = partsCache[o]
        if not list then list = propParts(o) partsCache[o] = list end
        for _, p in ipairs(list) do
            if p.Parent and p.CanCollide then p.CanCollide = false end
        end
    end

    local function capture(o)
        if #captured >= MAX_PROPS or not isPropCandidate(o) then return false end
        capturedSet[o] = true
        table.insert(captured, o)
        pcall(function()
            for _, p in ipairs(propParts(o)) do p.CanCollide = false end
        end)
        return true
    end

    local function cleanCaptured()
        for i = #captured, 1, -1 do
            local p = captured[i]
            if not p or not p.Parent or not p:IsDescendantOf(Workspace) then
                if p then capturedSet[p] = nil end
                table.remove(captured, i)
            end
        end
    end

    local function captureNearby(range)
        local root = myRoot()
        if not root then return 0 end
        local n = 0
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("Model") or d:IsA("BasePart") then
                local pos = propPos(d)
                if pos and (pos - root.Position).Magnitude <= (range or 30) and capture(d) then n = n + 1 end
            end
        end
        return n
    end

    -- pega sozinho cada prop novo que voce bota no chao perto de voce
    local function startListening()
        if addedConn then return end
        addedConn = Workspace.DescendantAdded:Connect(function(d)
            if not (orbitActive or rgbActive) then return end
            if not (d:IsA("Model") or d:IsA("BasePart")) then return end
            task.delay(0.5, function()
                local root = myRoot()
                local pos = d.Parent and propPos(d)
                if root and pos and (pos - root.Position).Magnitude <= CAPTURE_RANGE then
                    capture(d)
                end
            end)
        end)
    end
    local function stopListeningIfIdle()
        if not (orbitActive or rgbActive) and addedConn then
            addedConn:Disconnect()
            addedConn = nil
        end
    end

    -- ==========================================================
    -- PROP ORBIT (logica do PROP-ORBIT [NP], sem a GUI)
    -- * usa TODOS os seus props: Workspace.WorkspaceCom.<pasta>."Prop"..SeuNome
    -- * orbita em volta do jogador selecionado (ou de voce, se nao selecionar ninguem)
    -- * Revolve Geo / Rotate Geo / sliders aqui no hub
    -- ==========================================================
    local m_sin, m_cos, m_pi, m_rad, m_abs = math.sin, math.cos, math.pi, math.rad, math.abs
    local m_ceil, m_floor, m_sqrt, m_acos = math.ceil, math.floor, math.sqrt, math.acos

    local activeRevolve, activeRotate = "Spin", "Normal Rotate"
    local ORB = {Radius = 10, Speed = 10, CenterY = 0, RotX = 0, RotY = 0, RotZ = 0}
    local NETWORK_RATE = 1 / 16
    local docProps, lastDocCache = {}, 0   -- {prop=, remote=, main=, parts=}

    local function updateDocProps(force)
        local now = tick()
        if not force and now - lastDocCache < 0.5 then return end
        lastDocCache = now
        local list = {}
        local com = Workspace:FindFirstChild("WorkspaceCom")
        if com then
            local exact = "Prop" .. LocalPlayer.Name
            local function scan(matchFn)
                for _, folder in ipairs(com:GetChildren()) do
                    for _, child in ipairs(folder:GetChildren()) do
                        if matchFn(child.Name) then
                            local remote = child:FindFirstChild("SetCurrentCFrame")
                            if remote then
                                local parts = {}
                                for _, d in ipairs(child:GetDescendants()) do
                                    if d:IsA("BasePart") then table.insert(parts, d) end
                                end
                                if child:IsA("BasePart") then table.insert(parts, child) end
                                table.insert(list, {prop = child, remote = remote, main = parts[1], parts = parts})
                            end
                        end
                    end
                end
            end
            scan(function(nm) return nm == exact end)
            if #list == 0 then   -- plano B: nome que contem "Prop" + seu nome
                scan(function(nm) return nm:sub(1, 4) == "Prop" and nm:find(LocalPlayer.Name, 1, true) ~= nil end)
            end
        end
        docProps = list
    end

    local function getRevolveOffset(idx, totalProps, radius, localTime)
        local x, y, z = 0, 0, 0
        local pRatio = idx / totalProps
        local radRatio = pRatio * m_pi * 2

        if activeRevolve == "Spin" then x, z = m_cos(radRatio + localTime) * radius, m_sin(radRatio + localTime) * radius
        elseif activeRevolve == "Reverse Spin" then x, z = m_cos(radRatio - localTime) * radius, m_sin(radRatio - localTime) * radius
        elseif activeRevolve == "Bobbing Orbit" then x, z = m_cos(radRatio + localTime) * radius, m_sin(radRatio + localTime) * radius; y = m_sin((localTime * 2) + radRatio) * (radius / 1.5)
        elseif activeRevolve == "Vertical Halo" then z = (radius / 1.5) + 2; x, y = m_cos(radRatio + localTime) * radius, m_sin(radRatio + localTime) * radius
        elseif activeRevolve == "Back Chakra" then z = 3; x, y = m_cos(radRatio + localTime) * radius, m_sin(radRatio + localTime) * radius
        elseif activeRevolve == "Line Wise" then x = (idx - totalProps/2) * (radius/5); y = m_sin(localTime + idx) * (radius/3)
        elseif activeRevolve == "2 Ring" then
            local r2 = (idx % 2 == 0) and radius or radius/1.5
            local speedMult = (idx % 2 == 0) and 1 or -1
            x, z = m_cos(radRatio + (localTime * speedMult)) * r2, m_sin(radRatio + (localTime * speedMult)) * r2
        elseif activeRevolve == "3 Ring" then
            local ring, ang = idx % 3, radRatio + localTime
            if ring == 0 then x, z = m_cos(ang) * radius, m_sin(ang) * radius elseif ring == 1 then x, y = m_cos(ang) * radius, m_sin(ang) * radius else y, z = m_cos(ang) * radius, m_sin(ang) * radius end
        elseif activeRevolve == "Spiral" then
            local arm = (idx/totalProps) * m_pi * 4
            x, z = m_cos(arm + localTime) * radius, m_sin(arm + localTime) * radius
            y = ((totalProps - idx) - totalProps/2) * (radius/5)
        elseif activeRevolve == "Tornado" then
            local curRadius = radius * pRatio
            y = (pRatio * radius) - (radius / 2)
            x, z = m_cos(radRatio + localTime * 2) * curRadius, m_sin(radRatio + localTime * 2) * curRadius
        elseif activeRevolve == "Wheel" then
            x, y = m_cos(radRatio) * radius, m_sin(radRatio) * radius
            x, y = x * m_cos(localTime) - y * m_sin(localTime), x * m_sin(localTime) + y * m_cos(localTime)
        elseif activeRevolve == "Modern Spin" then
            x, z = m_cos(radRatio + localTime) * radius, m_sin(radRatio + localTime) * radius
            local tilt = m_rad(90); z, y = z * m_cos(tilt), z * m_sin(tilt)
        elseif activeRevolve == "Wave" then z = -radius + 2; x = (idx - totalProps/2) * (radius/3); y = m_sin(localTime + x) * (radius/2)
        elseif activeRevolve == "Cross" then
            local arm, dist = idx % 4, (m_ceil(idx/4) / (totalProps/4)) * radius
            if arm == 0 then x = dist elseif arm == 1 then x = -dist elseif arm == 2 then z = dist else z = -dist end
        elseif activeRevolve == "Atom" then
            local ring, ang = idx % 3, radRatio + localTime
            if ring == 0 then x, z = m_cos(ang)*radius, m_sin(ang)*radius elseif ring == 1 then x, y = m_cos(ang)*radius, m_sin(ang)*radius else y, z = m_cos(ang)*radius, m_sin(ang)*radius end
        elseif activeRevolve == "Galaxy Spiral" then
            local r, sAng = pRatio * radius + (radius * 0.2), pRatio * m_pi * 2 + localTime
            if idx % 2 == 1 then sAng = sAng + m_pi end
            x, z = m_cos(sAng) * r, m_sin(sAng) * r
        elseif activeRevolve == "Crown" then
            y = (radius / 1.5) + 3; x, z = m_cos(radRatio + localTime) * radius, m_sin(radRatio + localTime) * radius
            y = y + m_sin(radRatio) * (radius * 0.2)
        elseif activeRevolve == "DNA" then
            local phase = (idx % 2 == 0) and 0 or m_pi
            y = (idx - (totalProps/2)) * (radius/10); x, z = m_cos((idx * 0.5) + localTime + phase) * radius, m_sin((idx * 0.5) + localTime + phase) * radius
        elseif activeRevolve == "Wings" then
            local side, iOff = (idx % 2 == 0) and 1 or -1, m_ceil(idx / 2)
            x, y, z = side * (iOff * (radius/5)), iOff * (radius/10), iOff * (radius/5)
        elseif activeRevolve == "Discipline Army" then
            local cols = m_ceil(m_sqrt(totalProps))
            local col, row = (idx - 1) % cols, m_floor((idx - 1) / cols)
            x, z = (col - cols/2) * (radius/2), (row - cols/2) * (radius/2)
        elseif activeRevolve == "Flower" then
            local r = radius * m_cos(5 * radRatio + localTime)
            x, z = r * m_cos(radRatio), r * m_sin(radRatio)
        elseif activeRevolve == "Domain Expansion" then
            -- (corrigido: o original usava phi na mesma linha em que ele era criado => erro todo frame)
            local phi = m_acos(1 - 2 * pRatio)
            local theta = m_sqrt(totalProps * m_pi) * phi + localTime
            x, y, z = radius * m_sin(phi) * m_cos(theta), radius * m_sin(phi) * m_sin(theta), radius * m_cos(phi)
        elseif activeRevolve == "Snake Body" then x, z = m_sin(localTime - (idx * 0.2)) * radius, (idx * (radius/5)) end

        return Vector3.new(x, y, z)
    end

    local function getRotateCFrame(idx, radius, localTime)
        if activeRotate == "Normal Rotate" then return CFrame.Angles(0, localTime * 2, 0)
        elseif activeRotate == "Up Down" then return CFrame.new(0, m_sin(localTime * 4) * (radius/3), 0)
        elseif activeRotate == "Wave" then return CFrame.new(0, m_sin(localTime * 4 + (idx%2 == 0 and 0 or m_pi)) * (radius/3), 0)
        elseif activeRotate == "Side to Side" then return CFrame.new(0, 0, m_sin(localTime * 4) * (radius/3))
        elseif activeRotate == "Side Wave" then return CFrame.new(0, 0, m_sin(localTime * 4 + (idx%2 == 0 and 0 or m_pi)) * (radius/3))
        elseif activeRotate == "Glitchy" then return CFrame.new(math.random(-1,1)*(radius/10), math.random(-1,1)*(radius/10), math.random(-1,1)*(radius/10)) * CFrame.Angles(math.random(), math.random(), math.random())
        elseif activeRotate == "Tilt Axis" then return CFrame.Angles(localTime * 2, 0, 0)
        elseif activeRotate == "Roll Axis" then return CFrame.Angles(0, 0, localTime * 2)
        elseif activeRotate == "Chaos" then return CFrame.Angles(localTime * 3, localTime * 2.5, localTime * 3.5)
        elseif activeRotate == "Heartbeat" then return CFrame.new(0, 0, (m_sin(localTime * 8) > 0.8 and radius/2 or 0))
        elseif activeRotate == "Nodding" then return CFrame.Angles(m_sin(localTime * 4), 0, 0)
        elseif activeRotate == "Shaking" then return CFrame.Angles(0, m_sin(localTime * 8), 0)
        elseif activeRotate == "Orbit Self" then return CFrame.Angles(0, localTime * 5, 0)
        elseif activeRotate == "Propeller" then return CFrame.Angles(0, 0, localTime * 5)
        elseif activeRotate == "Pendulum" then return CFrame.Angles(0, 0, m_sin(localTime * 3)) * CFrame.new(0, -radius/4, 0)
        elseif activeRotate == "Breathing" then return CFrame.new(0, 0, m_sin(localTime * 2) * (radius/4))
        elseif activeRotate == "Tremor" then return CFrame.new(m_sin(localTime*20)*0.5, 0, m_cos(localTime*20)*0.5)
        elseif activeRotate == "Flipping" then return CFrame.Angles(localTime * 4, 0, 0)
        elseif activeRotate == "Bounce" then return CFrame.new(0, m_abs(m_sin(localTime * 4)) * (radius/2), 0)
        elseif activeRotate == "ZigZag" then return CFrame.new(0, (localTime * 5 % 2) - 1, (localTime * 3 % 2) - 1)
        elseif activeRotate == "Spiral Self" then return CFrame.new(0, m_sin(localTime*3)*(radius/4), 0) * CFrame.Angles(0, localTime * 4, 0)
        end
        return CFrame.new()
    end

    local function sendCF(remote, cf)
        task.spawn(function()
            pcall(function()
                if remote:IsA("RemoteFunction") then remote:InvokeServer(cf)
                else remote:FireServer(cf) end
            end)
        end)
    end

    local function stopOrbit()
        orbitActive = false
        if orbitConn then pcall(function() orbitConn:Disconnect() end) orbitConn = nil end
    end

    local orbitAngle, lastNet = 0, 0
    PropTab:AddToggle({
        Name = "Prop Orbit",
        Description = "Todos os seus props orbitam o jogador selecionado (ou voce)",
        Default = false,
        Callback = function(on)
            if not on then
                stopOrbit()
                notify("Prop Orbit", "Desativado.", 3)
                return
            end
            updateDocProps(true)
            if #docProps == 0 then
                notify("Prop Orbit", "Nenhum prop seu encontrado. Bote props no chao e ligue de novo.", 5)
            else
                notify("Prop Orbit", #docProps .. " props orbitando.", 3)
            end
            orbitActive = true
            local warned = false
            orbitConn = RunService.Heartbeat:Connect(function(dt)
                if not orbitActive or F1L.planeActive or F1L.snakeActive then return end
                updateDocProps()
                local n = #docProps
                if n == 0 then return end
                local tRoot = centerRoot()
                if not tRoot then return end
                if F1L.applyNetworkBypass then F1L.applyNetworkBypass() end

                local radius, speed, cY = ORB.Radius, ORB.Speed / 100, ORB.CenterY
                local rX, rY, rZ = m_rad(ORB.RotX), m_rad(ORB.RotY), m_rad(ORB.RotZ)
                orbitAngle = orbitAngle + speed * (dt * 60)

                local now = tick()
                local doNet = (now - lastNet) >= NETWORK_RATE
                if doNet then lastNet = now end

                local center = tRoot.CFrame * CFrame.new(0, cY, 0) * CFrame.Angles(rX, rY, rZ)
                for idx, item in ipairs(docProps) do
                    if item.prop and item.prop.Parent then
                        local cf = center * CFrame.new(getRevolveOffset(idx, n, radius, orbitAngle)) * getRotateCFrame(idx, radius, orbitAngle)
                        for _, p in ipairs(item.parts) do   -- nao empurra voce
                            if p.Parent and p.CanCollide then p.CanCollide = false end
                        end
                        if item.main then
                            item.main.AssemblyLinearVelocity = Vector3.zero
                            item.main.AssemblyAngularVelocity = Vector3.zero
                        end
                        pcall(function()
                            if item.prop:IsA("Model") then item.prop:PivotTo(cf) else item.prop.CFrame = cf end
                        end)
                        if doNet then sendCF(item.remote, cf) end
                    end
                end
            end)
        end
    })

    PropTab:AddDropdown({
        Name = "Revolve Geo",
        Options = {"Spin", "Reverse Spin", "Bobbing Orbit", "Vertical Halo", "Atom", "Galaxy Spiral", "Crown", "DNA", "Snake Body", "Wings", "Discipline Army", "Flower", "Domain Expansion", "Back Chakra", "Line Wise", "2 Ring", "3 Ring", "Spiral", "Tornado", "Wheel", "Modern Spin", "Wave", "Cross"},
        Default = "Spin",
        Callback = function(v) if v and v ~= "" then activeRevolve = v end end
    })
    PropTab:AddDropdown({
        Name = "Rotate Geo",
        Options = {"Normal Rotate", "Up Down", "Wave", "Side to Side", "Side Wave", "Glitchy", "Tilt Axis", "Roll Axis", "Chaos", "Heartbeat", "Nodding", "Shaking", "Orbit Self", "Propeller", "Pendulum", "Breathing", "Tremor", "Flipping", "Bounce", "ZigZag", "Spiral Self"},
        Default = "Normal Rotate",
        Callback = function(v) if v and v ~= "" then activeRotate = v end end
    })
    PropTab:AddSlider({Name = "Radius Spread", Min = 0, Max = 50, Increase = 1, Default = 10, Callback = function(v) ORB.Radius = v end})
    PropTab:AddSlider({Name = "Orbital Speed", Min = 0, Max = 50, Increase = 1, Default = 10, Callback = function(v) ORB.Speed = v end})
    PropTab:AddSlider({Name = "Center Up/Down", Min = -50, Max = 50, Increase = 1, Default = 0, Callback = function(v) ORB.CenterY = v end})
    PropTab:AddSlider({Name = "Center Rot X", Min = -180, Max = 180, Increase = 1, Default = 0, Callback = function(v) ORB.RotX = v end})
    PropTab:AddSlider({Name = "Center Rot Y", Min = -180, Max = 180, Increase = 1, Default = 0, Callback = function(v) ORB.RotY = v end})
    PropTab:AddSlider({Name = "Center Rot Z", Min = -180, Max = 180, Increase = 1, Default = 0, Callback = function(v) ORB.RotZ = v end})

    PropTab:AddButton({
        Name = "Auto Duplicar Prop",
        Description = "Duplica o seu prop (14x)",
        Callback = function()
            updateDocProps(true)
            local it = docProps[1]
            local dup = it and it.prop:FindFirstChild("DuplicateProp")
            if dup and dup:IsA("RemoteFunction") then
                for _ = 1, 14 do
                    task.spawn(function() pcall(function() dup:InvokeServer() end) end)
                    task.wait(0.05)
                end
                notify("Prop", "Duplicado.", 2)
            else
                notify("Prop", "Nenhum prop seu com DuplicateProp.", 3)
            end
        end
    })

    PropTab:AddButton({
        Name = "Pegar props proximos",
        Description = "Adiciona os props que ja estao no chao perto de voce",
        Callback = function()
            local n = captureNearby(40)
            notify("Prop", n .. " props adicionados (total " .. #captured .. ").", 3)
        end
    })

    PropTab:AddButton({
        Name = "Soltar props",
        Description = "Limpa a lista de props controlados",
        Callback = function()
            captured, capturedSet = {}, {}
            notify("Prop", "Lista de props limpa.", 3)
        end
    })

    -- ==========================================================
    -- PROP RGB (modos Dyna / Shift / Disco, como no PROP-ORBIT [NP])
    -- Pinta local na hora + manda o remote REAL de cor do jogo se voce o ensinar:
    --   1) aperte "Aprender remote de cor"
    --   2) escolha uma cor num prop com o seletor do jogo ("Cor do Item")
    -- O hub copia esse remote (e os argumentos) e repete em cada prop com cada cor.
    -- ==========================================================
    local rgbMode = "Dyna"
    local learned, learning, spyOk = nil, false, false

    pcall(function()
        if hookmetamethod and getnamecallmethod then
            local old
            old = hookmetamethod(game, "__namecall", (newcclosure or function(f) return f end)(function(self, ...)
                if learning then
                    local m = getnamecallmethod()
                    if (m == "FireServer" or m == "InvokeServer") and typeof(self) == "Instance" then
                        local a = table.pack(...)
                        local found
                        for i = 1, a.n do
                            local v = a[i]
                            if typeof(v) == "Color3" then found = {i = i}
                            elseif type(v) == "table" then
                                for k, vv in pairs(v) do
                                    if typeof(vv) == "Color3" then found = {i = i, k = k} break end
                                end
                            end
                            if found then break end
                        end
                        if found then
                            found.remote, found.args = self, a
                            learned, learning = found, false
                            local nm = self.Name
                            task.defer(function() notify("Prop RGB", "Remote aprendido: " .. nm, 6) print("[Prop RGB] remote:", self:GetFullName()) end)
                        end
                    end
                end
                return old(self, ...)
            end))
            spyOk = true
        end
    end)

    PropTab:AddButton({
        Name = "Aprender remote de cor",
        Description = "Aperte e escolha uma cor num prop com o seletor do jogo",
        Callback = function()
            if not spyOk then
                notify("Prop RGB", "Seu executor nao suporta hookmetamethod.", 5)
                return
            end
            learning = true
            notify("Prop RGB", "Agora escolha uma cor num prop (Cor do Item)...", 6)
        end
    })

    local function paintViaRemote(item, c)
        local L = learned
        if not (L and L.remote and L.remote.Parent) then return end
        local a = table.clone(L.args)
        if L.k then
            local t = table.clone(a[L.i]) t[L.k] = c a[L.i] = t
        else
            a[L.i] = c
        end
        for i = 1, a.n do
            local v = a[i]
            if typeof(v) == "Instance" and v ~= L.remote and not v:IsA("RemoteEvent") and not v:IsA("RemoteFunction") then
                if v:IsA("Model") then a[i] = item.prop
                elseif v:IsA("BasePart") then a[i] = item.main or v end
            end
        end
        pcall(function()
            if L.remote:IsA("RemoteFunction") then L.remote:InvokeServer(table.unpack(a, 1, a.n))
            else L.remote:FireServer(table.unpack(a, 1, a.n)) end
        end)
    end

    local rgbOn, rgbConn2 = false, nil
    local discoColors, lastDisco, lastRemote = {}, 0, 0
    local function PropRGB(on)
        rgbOn = on and true or false
        if rgbOn then
            updateDocProps(true)
            if not rgbConn2 then
                rgbConn2 = RunService.Heartbeat:Connect(function()
                    if not rgbOn then return end
                    updateDocProps()
                    local t = tick()
                    local sendRemote = (t - lastRemote) >= 0.25
                    if sendRemote then lastRemote = t end
                    if rgbMode == "Disco" and t - lastDisco >= 0.2 then
                        lastDisco = t
                        for i = 1, #docProps do discoColors[i] = Color3.fromHSV(math.random(), 1, 1) end
                    end
                    for i, item in ipairs(docProps) do
                        local c
                        if rgbMode == "Dyna" then c = Color3.fromHSV((t * 0.2) % 1, 1, 1)
                        elseif rgbMode == "Shift" then c = Color3.fromHSV((m_floor(t * 2) / 2) % 1, 1, 1)
                        else c = discoColors[i] or Color3.fromHSV(math.random(), 1, 1) end
                        for _, p in ipairs(item.parts) do
                            if p.Parent then
                                p.Color = c
                                if p:IsA("UnionOperation") then p.UsePartColor = true end
                            end
                        end
                        if sendRemote and learned then task.spawn(paintViaRemote, item, c) end
                    end
                end)
            end
            notify("Prop RGB", learned and ("RGB com remote " .. learned.remote.Name) or "RGB so local (use 'Aprender remote de cor' pra todos verem).", 5)
        else
            if rgbConn2 then rgbConn2:Disconnect() rgbConn2 = nil end
            notify("Prop RGB", "Desligado.", 3)
        end
    end
    F1L.PropRGB = PropRGB

    PropTab:AddDropdown({
        Name = "RGB Mode",
        Options = {"Dyna", "Shift", "Disco"},
        Default = "Dyna",
        Callback = function(v) if v and v ~= "" then rgbMode = v end end
    })
    PropTab:AddToggle({
        Name = "Prop RGB",
        Description = "Deixa os props em RGB",
        Default = false,
        Callback = function(on) PropRGB(on) end
    })

    -- ==========================================================
    -- ANACONDA PROP: seus props viram uma cobra que te segue
    -- (so a logica, sem a GUI do painel original). Ativa / desativa pelo toggle.
    -- Pega os props que tem o SEU nome em Workspace.WorkspaceCom.
    -- Ajuste os valores abaixo se quiser a cobra diferente.
    -- ==========================================================
    local SNAKE = {
        Gap = 15,          -- distancia entre os segmentos
        Omega = 0.7,       -- velocidade da onda
        Amplitude = 2.5,   -- tamanho da onda (lado a lado)
        WaveFrequency = 0.4,
        Scale = 11,        -- distancia da cabeca ate voce
        Smoothness = 0.6,  -- 0.05 (lento) ate 1 (instantaneo)
    }
    local RECORD_RESOLUTION, MAX_HISTORY = 0.4, 350

    local snakeConn
    local snakeProps, segCF, targetCF, pathHistory = {}, {}, {}, {}

    local function snakeCache()
        table.clear(snakeProps)
        local wc = Workspace:FindFirstChild("WorkspaceCom")
        if wc then
            for _, folder in ipairs(wc:GetChildren()) do
                for _, child in ipairs(folder:GetChildren()) do
                    if child.Name:sub(1, 4) == "Prop" and child.Name:find(LocalPlayer.Name, 1, true) then
                        table.insert(snakeProps, child)
                    end
                end
            end
        end
        if #snakeProps == 0 then   -- plano B: props que o hub ja capturou
            cleanCaptured()
            for _, p in ipairs(captured) do table.insert(snakeProps, p) end
        end
    end

    local function pathAt(dist)
        if #pathHistory == 0 then return CFrame.new() end
        if #pathHistory == 1 or dist <= 0 then return pathHistory[1] end
        local acc = 0
        for j = 1, #pathHistory - 1 do
            local p1, p2 = pathHistory[j], pathHistory[j + 1]
            local d = (p1.Position - p2.Position).Magnitude
            if d > 0 and acc + d >= dist then
                return p1:Lerp(p2, (dist - acc) / d)
            end
            acc = acc + d
        end
        return pathHistory[#pathHistory]
    end

    local function stopSnake()
        F1L.snakeActive = false
        if snakeConn then snakeConn:Disconnect() snakeConn = nil end
    end

    local function startSnake()
        local hum0 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        local hip = hum0 and hum0.HipHeight or 2
        snakeCache()
        if #snakeProps == 0 then return false end
        table.clear(segCF) table.clear(targetCF) table.clear(pathHistory)
        F1L.snakeActive = true

        local nextNet, traveled, lastPos = 0, 0, nil
        local nextCache = 0
        snakeConn = RunService.Heartbeat:Connect(function()
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not root then return end
            if F1L.applyNetworkBypass then F1L.applyNetworkBypass() end

            local t = tick()
            if t >= nextCache then nextCache = t + 2 snakeCache() end   -- pega props novos

            local pos = root.Position
            local v = root.AssemblyLinearVelocity
            local isMoving = Vector3.new(v.X, 0, v.Z).Magnitude > 1.5
            lastPos = lastPos or pos
            local moved = (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(lastPos.X, 0, lastPos.Z)).Magnitude
            lastPos = pos

            local _, yaw = root.CFrame:ToEulerAnglesYXZ()
            local base = CFrame.new(pos) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, -hip, 0)

            if #pathHistory == 0 then
                for k = 1, 100 do table.insert(pathHistory, base * CFrame.new(0, 1, k * RECORD_RESOLUTION)) end
            end

            if isMoving then
                traveled = traveled + moved
                local A, kw, om = SNAKE.Amplitude, SNAKE.WaveFrequency, SNAKE.Omega
                local waveX = A * math.sin(traveled * kw - t * om)
                local deriv = A * kw * math.cos(traveled * kw - t * om)
                local head = base * CFrame.new(waveX, 1, SNAKE.Scale * 0.8) * CFrame.Angles(0, math.atan(-deriv), 0)
                if (head.Position - pathHistory[1].Position).Magnitude >= RECORD_RESOLUTION then
                    table.insert(pathHistory, 1, head)
                    if #pathHistory > MAX_HISTORY then table.remove(pathHistory) end
                end
                for i = 1, #snakeProps do
                    targetCF[i] = (i == 1) and pathHistory[1] or pathAt((i - 1) * SNAKE.Gap)
                end
            end

            local sendNet = t >= nextNet
            if sendNet then nextNet = t + 0.1 end

            for i, prop in ipairs(snakeProps) do
                if prop and prop.Parent then
                    targetCF[i] = targetCF[i] or base
                    segCF[i] = segCF[i] or targetCF[i]
                    segCF[i] = segCF[i]:Lerp(targetCF[i], SNAKE.Smoothness)
                    local cf = segCF[i]
                    pcall(noCollide, prop)
                    pcall(function()
                        if prop:IsA("Model") then
                            if prop.PrimaryPart then prop:SetPrimaryPartCFrame(cf) else prop:PivotTo(cf) end
                        else prop.CFrame = cf end
                    end)
                    if sendNet then
                        local rem = prop:FindFirstChild("SetCurrentCFrame")
                        if rem and rem:IsA("RemoteFunction") then
                            task.spawn(function() pcall(function() rem:InvokeServer(cf) end) end)
                        elseif rem and rem:IsA("RemoteEvent") then
                            pcall(function() rem:FireServer(cf) end)
                        end
                    end
                end
            end
        end)
        return true
    end

    PropTab:AddToggle({
        Name = "Anaconda Prop",
        Description = "Seus props viram uma cobra que te segue (anda pra ela se mexer)",
        Default = false,
        Callback = function(on)
            if not on then
                stopSnake()
                notify("Anaconda Prop", "Desativada.", 3)
                return
            end
            if not startSnake() then
                notify("Anaconda Prop", "Nenhum prop seu encontrado. Bote props (Turbine/PropMaker) no chao e ligue de novo.", 5)
                return
            end
            notify("Anaconda Prop", #snakeProps .. " props na cobra. Ande pra ela se mexer.", 4)
        end
    })

    LocalPlayer.CharacterAdded:Connect(function() stopSnake() end)

    -- ==========================================================
    -- AVIAO B-2: os props se juntam no formato do bombardeiro B-2
    -- (asa voadora) e voce monta em cima e pilota.
    --   Analogico = anda/voa pra onde empurrar (relativo a camera)
    --   Botao pular = sobe   |   Botao "Descer" (na tela) = desce
    -- ==========================================================
    local planeActive, planeConn, planeGui = false, nil, nil
    local planeCF = CFrame.new()
    local planeSpeed = 70
    local descend = false
    F1L.planeActive = false

    -- contorno do B-2 (x = lado, z = frente negativa): nariz, asas, borda de tras em "W"
    local B2 = {
        {0,-16},{6,-10},{26,5},{27,8},{20,6.5},{14,10},{8,6},{3.5,11},{0,7},
        {-3.5,11},{-8,6},{-14,10},{-20,6.5},{-27,8},{-26,5},{-6,-10},
    }
    local function inB2(x, z)
        local inside, j = false, #B2
        for i = 1, #B2 do
            local xi, zi, xj, zj = B2[i][1], B2[i][2], B2[j][1], B2[j][2]
            if ((zi > z) ~= (zj > z)) and (x < (xj - xi) * (z - zi) / (zj - zi) + xi) then
                inside = not inside
            end
            j = i
        end
        return inside
    end

    -- distribui N props dentro do contorno (grade cada vez mais fina ate caber N)
    local function b2Slots(n)
        local best = {}
        local sp = 9
        while sp > 1.2 do
            local pts = {}
            local z = -16
            while z <= 12 do
                local x = -27
                while x <= 27 do
                    if inB2(x, z) then table.insert(pts, Vector3.new(x, -math.abs(x) * 0.02, z)) end
                    x = x + sp
                end
                z = z + sp
            end
            best = pts
            if #pts >= n then break end
            sp = sp - 0.4
        end
        if #best > n then   -- pega N pontos bem espalhados
            local out = {}
            for i = 1, n do out[i] = best[math.max(1, math.floor((i - 0.5) * #best / n + 0.5))] end
            return out
        end
        return best
    end

    local function makeDescendGui()
        local g = Instance.new("ScreenGui")
        g.Name = "F1L_B2Gui"
        g.ResetOnSpawn = false
        pcall(function() g.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
        if not g.Parent then g.Parent = LocalPlayer:WaitForChild("PlayerGui") end
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 90, 0, 90)
        b.Position = UDim2.new(1, -110, 1, -220)
        b.BackgroundColor3 = Color3.fromRGB(18, 14, 30)
        b.BackgroundTransparency = 0.15
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 16
        b.Text = "Descer"
        b.Parent = g
        Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
        b.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then descend = true end
        end)
        b.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then descend = false end
        end)
        return g
    end

    local function stopPlane()
        planeActive = false
        F1L.planeActive = false
        if planeConn then planeConn:Disconnect() planeConn = nil end
        if planeGui then planeGui:Destroy() planeGui = nil end
        local c = LocalPlayer.Character
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.PlatformStand = false end) end
        stopListeningIfIdle()
    end

    PropTab:AddToggle({
        Name = "Aviao B-2",
        Description = "Os props formam um B-2 e voce monta e pilota (pular = subir, Descer = descer)",
        Default = false,
        Callback = function(on)
            if not on then
                stopPlane()
                notify("Aviao B-2", "Desativado.", 3)
                return
            end
            if not (F1L.moveProp and F1L.getPropPart) then
                notify("Aviao B-2", "Modulo de props nao carregado.", 4)
                return
            end
            local root = myRoot()
            if not root then return end
            planeActive = true
            F1L.planeActive = true
            startListening()
            captureNearby(30)
            cleanCaptured()
            if #captured < 6 then
                notify("Aviao B-2", "Poucos props (" .. #captured .. "). Bote uns 30+ props no chao e ligue de novo.", 5)
                stopPlane()
                return
            end
            local look = workspace.CurrentCamera.CFrame.LookVector
            look = Vector3.new(look.X, 0, look.Z)
            if look.Magnitude < 0.01 then look = Vector3.new(0, 0, -1) end
            planeCF = CFrame.lookAt(root.Position + Vector3.new(0, 6, 0), root.Position + Vector3.new(0, 6, 0) + look)
            planeGui = makeDescendGui()

            local slots, slotCount = b2Slots(#captured), #captured
            local last = 0
            planeConn = RunService.Heartbeat:Connect(function(dt)
                if not planeActive then return end
                local hrp = myRoot()
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if not hrp or not hum then return end
                if F1L.applyNetworkBypass then F1L.applyNetworkBypass() end

                -- novos props entram no aviao (refaz o desenho)
                cleanCaptured()
                if #captured ~= slotCount then
                    slots, slotCount = b2Slots(#captured), #captured
                end

                -- pilotagem
                local move = hum.MoveDirection
                local pos = planeCF.Position
                if move.Magnitude > 0.1 then
                    pos = pos + move.Unit * planeSpeed * dt
                    local flat = Vector3.new(move.X, 0, move.Z)
                    if flat.Magnitude > 0.1 then
                        local target = CFrame.lookAt(pos, pos + flat.Unit)
                        planeCF = CFrame.new(pos) * (planeCF - planeCF.Position):Lerp(target - target.Position, math.min(1, dt * 4))
                    end
                end
                if hum.Jump then pos = pos + Vector3.new(0, planeSpeed * 0.6 * dt, 0) end
                if descend then pos = pos - Vector3.new(0, planeSpeed * 0.6 * dt, 0) end
                planeCF = CFrame.new(pos) * (planeCF - planeCF.Position)

                -- voce fica em cima, no meio do aviao
                pcall(function()
                    hum.PlatformStand = true
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                    hrp.CFrame = planeCF * CFrame.new(0, 3.5, -1)
                end)

                -- props vao pro lugar (~20x por segundo)
                local now = tick()
                if now - last < 0.05 then return end
                last = now
                for i, prop in ipairs(captured) do
                    local slot = slots[i]
                    pcall(noCollide, prop)
                    if slot then
                        local cf = planeCF * CFrame.new(slot)
                        task.spawn(function()
                            local pr = F1L.getPropPart(prop)
                            if pr then
                                pcall(function()
                                    pr.AssemblyLinearVelocity  = Vector3.zero
                                    pr.AssemblyAngularVelocity = Vector3.zero
                                end)
                            end
                            F1L.moveProp(prop, cf)
                        end)
                    end
                end
            end)
            notify("Aviao B-2", #captured .. " props no B-2. Analogico pilota, pular sobe, Descer desce.", 5)
        end
    })

    LocalPlayer.CharacterAdded:Connect(function()
        if planeActive then stopPlane() notify("Aviao B-2", "Desativado (respawn).", 3) end
    end)
end


-- Function to clean up the couch
local function cleanupCouch()
    local char = LocalPlayer.Character
    if char then
        local couch = char:FindFirstChild("Couch") or LocalPlayer.Backpack:FindFirstChild("Couch")
        if couch then
            couch:Destroy()
        end
    end
    -- Clean tools via remote
    ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Clea1rTool1s"):FireServer("ClearAllTools")
end

-- Connect CharacterAdded event
do -- F1L: escopo isolado (reduz locals)
LocalPlayer.CharacterAdded:Connect(function(newCharacter)
    Character = newCharacter
    Humanoid = newCharacter:WaitForChild("Humanoid")
    RootPart = newCharacter:WaitForChild("HumanoidRootPart")
    cleanupCouch()
    
    -- Connect Died event for the new Humanoid
    Humanoid.Died:Connect(function()
        cleanupCouch()
    end)
end)

-- Connect Died event for the initial Humanoid, if it exists
if Humanoid then
    Humanoid.Died:Connect(function()
        cleanupCouch()
    end)
end

-- KillPlayerCouch Function (melhorado: sentar confirmado, void confirmado, nao foca quem ja foi pro void)
local function KillPlayerCouch()
    if VoidGuard.busy then
        VoidGuard.notify("Kill Couch", "Aguarde, ja existe um kill em andamento.")
        return
    end
    if not selectedPlayerName then
        warn("Error: No player selected")
        return
    end
    local target = Players:FindFirstChild(selectedPlayerName)
    if not target or not target.Character then
        warn("Error: Target player not found or has no character")
        return
    end
    if VoidGuard.isVoided(target) then
        VoidGuard.notify("Kill Couch", target.Name .. " ja foi mandado pro void.")
        return
    end

    local char = LocalPlayer.Character
    if not char then
        warn("Error: Local player character not found")
        return
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    local tRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if not hum or not root or not tRoot then
        warn("Error: Required components not found")
        return
    end

    VoidGuard.busy = true
    local originalCF = root.CFrame
    local sitPos = Vector3.new(145.51, -350.09, 21.58)
    local align

    local function dropCouch()
        -- levanta do sofá e desequipa; sem isso o sofá ficava travado na mão/inventário
        pcall(function() hum.Sit = false end)
        task.wait(0.15)
        pcall(function() hum:UnequipTools() end)
        task.wait(0.1)
        local t = char:FindFirstChild("Couch")
        if t then t.Parent = LocalPlayer.Backpack end
    end

    task.spawn(function()
        local ok, err = pcall(function()
            ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Clea1rTool1s"):FireServer("ClearAllTools")
            task.wait(0.2)

            ReplicatedStorage.RE:FindFirstChild("1Too1l"):InvokeServer("PickingTools", "Couch")
            task.wait(0.3)

            local tool = LocalPlayer.Backpack:FindFirstChild("Couch")
            if tool then tool.Parent = char end
            task.wait(0.1)

            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)

            task.wait(0.1)

            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
            task.wait(0.1)

            hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
            hum.PlatformStand = false
            cam.CameraSubject = target.Character:FindFirstChild("Head") or tRoot or hum

            align = Instance.new("BodyPosition")
            align.Name = "BringPosition"
            align.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            align.D = 10
            align.P = 30000
            align.Position = root.Position
            align.Parent = tRoot

            -- 1) persegue ate o alvo sentar no sofa (maximo 8s)
            local sat = false
            local angle = 0
            local startTime = tick()
            while tick() - startTime < 8 do
                local tChar = target.Character
                local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
                local hrp = tChar and tChar:FindFirstChild("HumanoidRootPart")
                if not tHum or not hrp or tHum.Health <= 0 then break end
                if tHum.Sit then sat = true break end

                local adjustedPos = hrp.Position + (hrp.Velocity / 1.5)
                angle += 50
                root.CFrame = CFrame.new(adjustedPos + Vector3.new(0, 2, 0)) * CFrame.Angles(math.rad(angle), 0, 0)
                align.Position = root.Position + Vector3.new(2, 0, 0)
                task.wait()
            end

            align:Destroy()
            align = nil
            hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
            hum.PlatformStand = false
            cam.CameraSubject = hum

            for _, p in pairs(char:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.Velocity = Vector3.zero
                    p.RotVelocity = Vector3.zero
                end
            end

            -- 2) se nao sentou, NAO vai pro void sozinho: volta e avisa
            if not sat then
                dropCouch()
                ReplicatedStorage.RE:FindFirstChild("1Clea1rTool1s"):FireServer("ClearAllTools")
                root.CFrame = originalCF
                VoidGuard.notify("Kill Couch", "O alvo nao sentou, tente de novo.")
                return
            end

            -- 3) leva o alvo pro void e segura la ate confirmar
            task.wait(0.1)
            root.CFrame = CFrame.new(sitPos)
            local confirmed = false
            local t0 = tick()
            while tick() - t0 < 3 do
                local tr = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
                if not tr then break end
                if tr.Position.Y < VoidGuard.VOID_Y then confirmed = true break end
                root.CFrame = CFrame.new(sitPos)
                task.wait()
            end
            task.wait(0.3)

            if confirmed then
                VoidGuard.mark(target)
                VoidGuard.notify("Kill Couch", target.Name .. " foi mandado pro void.")
            else
                VoidGuard.notify("Kill Couch", "Nao deu pra confirmar o void de " .. target.Name .. ".")
            end

            -- 4) solta o sofa LA NO VOID e so volta quando o alvo ja se soltou e
            -- caiu. Antes voltava rapido demais, com o alvo ainda preso no sofa,
            -- e ele vinha junto de volta pro lugar.
            dropCouch()
            pcall(function()
                ReplicatedStorage.RE:FindFirstChild("1Clea1rTool1s"):FireServer("ClearAllTools")
            end)
            local rel = tick()
            while tick() - rel < 3 do
                local tc2 = target.Character
                local tr2 = tc2 and tc2:FindFirstChild("HumanoidRootPart")
                local th2 = tc2 and tc2:FindFirstChildOfClass("Humanoid")
                if not tr2 or not th2 or th2.Health <= 0 then break end                  -- morreu
                if tr2.Position.Y < -450 then break end                                 -- passou do limite do void
                if (tr2.Position - root.Position).Magnitude > 40 and not th2.Sit then break end -- soltou de voce
                root.CFrame = CFrame.new(sitPos)   -- fica la ate ele cair
                task.wait()
            end
            -- nao repede sofá: o ClearAllTools acima ja limpou; repedir deixava um sofá no inventário
            task.wait(0.1)
            root.CFrame = originalCF
        end)

        if not ok then
            warn("KillPlayerCouch erro: " .. tostring(err))
            pcall(function()
                if align then align:Destroy() end
                hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
                hum.PlatformStand = false
                cam.CameraSubject = hum
                root.CFrame = originalCF
            end)
        end
        VoidGuard.busy = false
    end)
end

-- BringPlayerLLL Function
local function BringPlayerLLL()
    if not selectedPlayerName then
        warn("Error: No player selected")
        return
    end
    local target = Players:FindFirstChild(selectedPlayerName)
    if not target or not target.Character then
        warn("Error: Target player not found or has no character")
        return
    end

    local char = LocalPlayer.Character
    if not char then
        warn("Error: Local player character not found")
        return
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    local tRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if not hum or not root or not tRoot then
        warn("Error: Required components not found")
        return
    end

    local originalPos = root.Position 
    ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Clea1rTool1s"):FireServer("ClearAllTools")
    task.wait(0.2)

    ReplicatedStorage.RE:FindFirstChild("1Too1l"):InvokeServer("PickingTools", "Couch")
    task.wait(0.3)

    local tool = LocalPlayer.Backpack:FindFirstChild("Couch")
    if tool then
        tool.Parent = char
    end
    task.wait(0.1)

    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)

    task.wait(0.1)

    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
    task.wait(0.1)

    hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
    hum.PlatformStand = false
    cam.CameraSubject = target.Character:FindFirstChild("Head") or tRoot or hum

    local align = Instance.new("BodyPosition")
    align.Name = "BringPosition"
    align.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    align.D = 10
    align.P = 30000
    align.Position = root.Position
    align.Parent = tRoot

    task.spawn(function()
        local angle = 0
        local startTime = tick()
        while tick() - startTime < 5 and target and target.Character and target.Character:FindFirstChildOfClass("Humanoid") do
            local tHum = target.Character:FindFirstChildOfClass("Humanoid")
            if not tHum or tHum.Sit then break end

            local hrp = target.Character.HumanoidRootPart
            local adjustedPos = hrp.Position + (hrp.Velocity / 1.5)

            angle += 50
            root.CFrame = CFrame.new(adjustedPos + Vector3.new(0, 2, 0)) * CFrame.Angles(math.rad(angle), 0, 0)
            align.Position = root.Position + Vector3.new(2, 0, 0)

            task.wait()
        end

        align:Destroy()
        hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
        hum.PlatformStand = false
        cam.CameraSubject = hum

        for _, p in pairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                p.Velocity = Vector3.zero
                p.RotVelocity = Vector3.zero
            end
        end

        task.wait(0.1)
        root.Anchored = true
        root.CFrame = CFrame.new(originalPos)
        task.wait(0.001)
        root.Anchored = false

        task.wait(0.7)
        local tool = char:FindFirstChild("Couch")
        if tool then
            tool.Parent = LocalPlayer.Backpack
        end

        task.wait(0.001)
        -- limpa em vez de repedir o sofá (senão ele fica sobrando no inventário)
        pcall(function()
            ReplicatedStorage.RE:FindFirstChild("1Clea1rTool1s"):FireServer("ClearAllTools")
        end)
    end)
end

    local PlayerSection = Troll:AddSection({ Name = "Troll Player" })

    -- Function to get list of players (sempre devolve algo; "Ninguem" quando vazio)
    local function getPlayerList()
        local playerNames = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                table.insert(playerNames, player.Name)
            end
        end
        if #playerNames == 0 then table.insert(playerNames, "Ninguem") end
        return playerNames
    end

    local killDropdown = Troll:AddDropdown({
        Name = "Select Player",
        Options = getPlayerList(),
        Default = "",
        Callback = function(value)
            if value == "Ninguem" or value == "" then
                selectedPlayerName = nil
                getgenv().Target = nil
                return
            end
            selectedPlayerName = value
            getgenv().Target = value
        end
    })

    local function refreshPlayerList()
        local list = getPlayerList()
        -- a Library atualiza as opcoes com :Refresh, nao :Set (Set so troca o valor selecionado)
        pcall(function() killDropdown:Refresh(list) end)
        if selectedPlayerName and not Players:FindFirstChild(selectedPlayerName) then
            selectedPlayerName = nil
            getgenv().Target = nil
            pcall(function() killDropdown:Set("") end)
        end
        return list
    end

    Troll:AddButton({
        Name = "Atualizar Lista de Jogadores",
        Callback = function()
            local list = refreshPlayerList()
            F1L.notify("Lista de jogadores", #list .. " na lista.", 3)
        end
    })

    -- atualiza sozinho e rapido quando alguem entra/sai + recarrega logo depois do hub abrir
    Players.PlayerAdded:Connect(function() task.delay(0.2, refreshPlayerList) end)
    Players.PlayerRemoving:Connect(function() refreshPlayerList() end)
    task.delay(2, refreshPlayerList)

    Troll:AddButton({
        Name = "Teleport to Player",
        Callback = function()
            if not selectedPlayerName or not Players:FindFirstChild(selectedPlayerName) then
                print("Error: Player not selected or does not exist")
                return
            end
            local character = LocalPlayer.Character
            local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
            if not humanoidRootPart then
                warn("Error: Local player's HumanoidRootPart not found")
                return
            end

            local targetPlayer = Players:FindFirstChild(selectedPlayerName)
            if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
                humanoidRootPart.CFrame = targetPlayer.Character.HumanoidRootPart.CFrame
            else
                print("Error: Target player not found or has no HumanoidRootPart")
            end
        end
    })

    Troll:AddToggle({
        Name = "Spectate Player",
        Default = false,
        Callback = function(value)
            local Camera = workspace.CurrentCamera

            local function UpdateCamera()
                if value then
                    local targetPlayer = Players:FindFirstChild(selectedPlayerName)
                    if targetPlayer and targetPlayer.Character then
                        local humanoid = targetPlayer.Character:FindFirstChild("Humanoid")
                        if humanoid then
                            Camera.CameraSubject = humanoid
                        end
                    end
                else
                    if LocalPlayer.Character then
                        local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
                        if humanoid then
                            Camera.CameraSubject = humanoid
                        end
                    end
                end
            end

            if value then
                if not getgenv().CameraConnection then
                    getgenv().CameraConnection = RunService.Heartbeat:Connect(UpdateCamera)
                end
            else
                if getgenv().CameraConnection then
                    getgenv().CameraConnection:Disconnect()
                    getgenv().CameraConnection = nil
                end
                UpdateCamera()
            end
        end
    })

    local MethodSection = Troll:AddSection({ Name = "Methods" })

    Troll:AddDropdown({
        Name = "Select Kill Method",
        Options = {"Bus", "Couch", "Prop"},
        Default = "",
        Callback = function(value)
            methodKill = value
            print("Method selected: " .. tostring(value))
        end
    })

    Troll:AddButton({
        Name = "Kill Player",
        Callback = function()
            if not selectedPlayerName or not Players:FindFirstChild(selectedPlayerName) then
                print("Error: Player not selected or does not exist")
                return
            end
            if methodKill == "Couch" then
                KillPlayerCouch()
            elseif methodKill == "Prop" then
                local tp = Players:FindFirstChild(selectedPlayerName)
                if tp and VoidGuard.isVoided(tp) then
                    VoidGuard.notify("Kill Prop", tp.Name .. " ja foi mandado pro void.")
                else
                    task.spawn(F1L.propKill, tp)
                end
            else
                -- Bus method
                local character = LocalPlayer.Character
                local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
                if not humanoidRootPart then
                    warn("Error: Local player's HumanoidRootPart not found")
                    return
                end

                local originalPosition = humanoidRootPart.CFrame

                local function GetBus()
                    local vehicles = game.Workspace:FindFirstChild("Vehicles")
                    if vehicles then
                        return vehicles:FindFirstChild(LocalPlayer.Name .. "Car")
                    end
                    return nil
                end

                local bus = GetBus()

                if not bus then
                    humanoidRootPart.CFrame = CFrame.new(1118.81, 75.998, -1138.61)
                    task.wait(0.5)
                    local remoteEvent = ReplicatedStorage:FindFirstChild("RE")
                    if remoteEvent and remoteEvent:FindFirstChild("1Ca1r") then
                        remoteEvent["1Ca1r"]:FireServer("PickingCar", "SchoolBus")
                    end
                    task.wait(1)
                    bus = GetBus()
                end

                if bus then
                    local seat = bus:FindFirstChild("Body") and bus.Body:FindFirstChild("VehicleSeat")
                    if seat and character:FindFirstChildOfClass("Humanoid") and not character.Humanoid.Sit then
                        repeat
                            humanoidRootPart.CFrame = seat.CFrame * CFrame.new(0, 2, 0)
                            task.wait()
                        until character.Humanoid.Sit or not bus.Parent
                        if character.Humanoid.Sit or not bus.Parent then
                            for k, v in pairs(bus.Body:GetChildren()) do
                                if v:IsA("Seat") then
                                    v.CanTouch = false
                                end
                            end
                        end
                    end
                end

                local function TrackPlayer()
                    while true do
                        if selectedPlayerName then
                            local targetPlayer = Players:FindFirstChild(selectedPlayerName)
                            if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
                                local targetHumanoid = targetPlayer.Character:FindFirstChildOfClass("Humanoid")
                                if targetHumanoid and targetHumanoid.Sit then
                                    if character.Humanoid then
                                        bus:SetPrimaryPartCFrame(CFrame.new(Vector3.new(9999, -450, 9999)))
                                        print("Player sat down, taking bus to the void!")
                                        task.wait(0.2)

                                        local function simulateJump()
                                            local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
                                            if humanoid then
                                                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                                            end
                                        end

                                        simulateJump()
                                        print("Simulating jump!")
                                        task.wait(0.5)
                                        humanoidRootPart.CFrame = originalPosition
                                        print("Player returned to initial position.")
                                    end
                                    break
                                else
                                    local targetRoot = targetPlayer.Character.HumanoidRootPart
                                    local time = tick() * 35
                                    local lateralOffset = math.sin(time) * 4
                                    local frontBackOffset = math.cos(time) * 20
                                    bus:SetPrimaryPartCFrame(targetRoot.CFrame * CFrame.new(lateralOffset, 0, frontBackOffset))
                                end
                            end
                        end
                        RunService.RenderStepped:Wait()
                    end
                end

                spawn(TrackPlayer)
            end
        end
    })

    -- ===== KILL ALL (usa o metodo escolhido em Select Kill Method) =====
    local KillAllState = { running = false, stop = false }

    local function execKillMethod(tp, method)
        if not tp or tp == LocalPlayer then return end
        if VoidGuard.isVoided(tp) or F1L.targetDead(tp) then return end   -- pula quem ja foi pro void / morto
        if method == "Prop" then
            F1L.propKill(tp)
        elseif method == "Bus" then
            F1L.busKill(tp)
        elseif method == "Couch" then
            local oldSel, oldTgt = selectedPlayerName, getgenv().Target
            selectedPlayerName = tp.Name
            getgenv().Target = tp.Name
            KillPlayerCouch()
            local t0 = tick()
            while VoidGuard.busy and tick() - t0 < 30 do task.wait() end
            selectedPlayerName, getgenv().Target = oldSel, oldTgt
        end
    end

    Troll:AddToggle({
        Name = "Kill All  (continuo)",
        Default = false,
        Callback = function(v)
            if v then
                if KillAllState.running then return end
                KillAllState.running = true
                KillAllState.stop = false
                F1L.notify("Kill All", "Ligado: vai ficar matando todos sem parar ate voce desligar.", 3)
                task.spawn(function()
                    while KillAllState.running and not KillAllState.stop do
                        local method = (methodKill and methodKill ~= "") and methodKill or "Bus"
                        -- pega a lista de novo a cada volta: assim pega quem entrou e ja ignora quem saiu
                        for _, pl in ipairs(Players:GetPlayers()) do
                            if not KillAllState.running or KillAllState.stop then break end
                            -- pl.Parent vira nil quando o jogador sai do servidor: nunca foca nele
                            if pl and pl.Parent and pl ~= LocalPlayer
                                and not VoidGuard.isVoided(pl) and not F1L.targetDead(pl) then
                                local ok, err = pcall(execKillMethod, pl, method)
                                if not ok then warn("Kill All erro: " .. tostring(err)) end
                            end
                        end
                    end
                    KillAllState.running = false
                    F1L.notify("Kill All", "Desligado.", 3)
                end)
            else
                KillAllState.stop = true
                KillAllState.running = false
            end
        end
    })

    Troll:AddToggle({
        Name = "Kill Prop All",
        Default = false,
        Callback = function(v)
            if v then task.spawn(F1L.killPropAll) else F1L.stopKillPropAll() end
        end
    })

    -- BLACK HOLE Fantasma1l (codigo ORIGINAL do Night Hub, so trocado o nome Night -> Fantasma1l)
    do
        local v26          = workspace
        local runService   = game:GetService("RunService")
        local localPlayer  = game:GetService("Players").LocalPlayer
        local v27          = F1L
        local f2           = function(msg) F1L.notify("Black Hole", msg, 3) end
        local v62, v63, v64 = false, false, 1
        local v110, v111, f40

                                          function v27.Fantasma1l_SetupBlackHole()
                                            local f99, v347, f100, f101

                                            if v62 then
                                              return
                                            elseif type(getgenv) ~= "function" then
                                              f2("Este executor não oferece suporte ao Black Hole.")
                                              return
                                            else
                                              v62 = true
                                              v26.FallenPartsDestroyHeight = -math.huge

                                              function f99()
                                                local humanoidRootPart21 = (localPlayer.Character
                                                  or localPlayer.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")

                                                local fantasma1lBlackHole = Instance.new(
                                                  "Folder", v26
                                                )

                                                fantasma1lBlackHole.Name = "Fantasma1lBlackHole"

                                                local instance3 = Instance.new(
                                                  "Part", fantasma1lBlackHole
                                                )

                                                local instance4 = Instance.new(
                                                  "Attachment", instance3
                                                )

                                                instance3.Anchored = true
                                                instance3.CanCollide = false
                                                instance3.Transparency = 1

                                                return humanoidRootPart21, instance4
                                              end

                                              local v348
                                              v110, v348 = f99()
                                              v111 = v348
                                              v347 = getgenv()

                                              if not v347.Network then
                                                v347.Network = {
                                                  BaseParts = {},
                                                  Velocity = Vector3.new(
                                                    14.46262424, 14.46262424, 14.46262424
                                                  ),
                                                }

                                                function v347.Network.RetainPart(p114)
                                                  if typeof(p114) == "Instance"
                                                    and p114:IsA("BasePart")
                                                    and p114:IsDescendantOf(v26) then
                                                    table.insert(v347.Network.BaseParts, p114)

                                                    p114.CustomPhysicalProperties = PhysicalProperties.new(
                                                      0, 0, 0, 0, 0
                                                    )

                                                    p114.CanCollide = false
                                                  end
                                                end

                                                local function f102()
                                                  localPlayer.ReplicationFocus = v26

                                                  runService.Heartbeat:Connect(function()
                                                    pcall(function()
                                                      sethiddenproperty(
                                                        localPlayer, "SimulationRadius",
                                                        math.huge
                                                      )
                                                    end)

                                                    for key10, value126 in pairs(v347.Network.BaseParts) do
                                                      if value126 and value126.Parent
                                                        and value126:IsA("BasePart") then
                                                        value126.Velocity = v347.Network.Velocity
                                                      end
                                                    end
                                                  end)
                                                end

                                                f102()
                                              end

                                              function f100(p115)
                                                if p115:IsA("Part") and not p115.Anchored
                                                  and p115.Parent
                                                  and not p115.Parent:FindFirstChild("Humanoid")
                                                  and not p115.Parent:FindFirstChild("Head")
                                                  and p115.Name ~= "Handle" then
                                                  local v349, v350 = p115:GetChildren()

                                                  for key11, value127 in next, v349, v350 do
                                                    if value127:IsA("BodyAngularVelocity")
                                                      or value127:IsA("BodyForce")
                                                      or value127:IsA("BodyGyro")
                                                      or value127:IsA("BodyPosition")
                                                      or value127:IsA("BodyThrust")
                                                      or value127:IsA("BodyVelocity")
                                                      or value127:IsA("RocketPropulsion") then
                                                      value127:Destroy()
                                                    end
                                                  end

                                                  if p115:FindFirstChild("Attachment") then
                                                    p115:FindFirstChild("Attachment"):Destroy()
                                                  end

                                                  if p115:FindFirstChild("AlignPosition") then
                                                    p115:FindFirstChild("AlignPosition"):Destroy()
                                                  end

                                                  if p115:FindFirstChild("Torque") then
                                                    p115:FindFirstChild("Torque"):Destroy()
                                                  end

                                                  p115.CanCollide = false

                                                  local instance5 = Instance.new("Torque", p115)

                                                  instance5.Torque = Vector3.new(
                                                    1000000, 1000000, 1000000
                                                  )

                                                  local instance6 = Instance.new(
                                                    "AlignPosition", p115
                                                  )

                                                  local instance7 = Instance.new(
                                                    "Attachment", p115
                                                  )

                                                  instance5.Attachment0 = instance7

                                                  instance6.MaxForce = math.huge
                                                  instance6.MaxVelocity = math.huge
                                                  instance6.Responsiveness = 500
                                                  instance6.Attachment0 = instance7
                                                  instance6.Attachment1 = v111
                                                end
                                              end

                                              function f101()
                                                task.spawn(function()
                                                  while v63 and v111 and v110
                                                    and runService.RenderStepped:Wait() do
                                                    v64 = v64 + math.rad(2)
                                                    local v351 = math.cos(v64)
                                                    local v352 = math.sin(v64)

                                                    v111.WorldCFrame = v110.CFrame * CFrame.new(
                                                      v351 * 10, 0, v352 * 10
                                                    )
                                                  end
                                                end)
                                              end

                                              localPlayer.CharacterAdded:Connect(function()
                                                local v353
                                                v110, v353 = f99()
                                                v111 = v353

                                                if v63 then
                                                  local v354, v355 = v26:GetDescendants()

                                                  for key12, value128 in next, v354, v355 do
                                                    f100(value128)
                                                  end

                                                  f101()
                                                end
                                              end)

                                              v26.DescendantAdded:Connect(function(descendant2)
                                                if v63 then
                                                  f100(descendant2)
                                                end
                                              end)

                                              function f40(p116)
                                                v63 = p116

                                                if v63 then
                                                  local v356, v357 = v26:GetDescendants()

                                                  for key13, value129 in next, v356, v357 do
                                                    f100(value129)
                                                  end

                                                  f101()
                                                elseif v111 then
                                                  v111.WorldCFrame = CFrame.new(0, -1000, 0)
                                                end
                                              end

                                              return
                                            end
                                          end

                                          function v27.Fantasma1l_BlackHole(p117)
                                            v27.Fantasma1l_SetupBlackHole()

                                            if f40 then
                                              f40(p117)

                                              f2(p117 and "Black Hole ativado!"
                                                or "Black Hole desativado!")
                                            end
                                          end

        Troll:AddSection({ Name = "Black Hole" })
        Troll:AddToggle({
            Name = "Black Hole",
            Default = false,
            Callback = function(value145)
                F1L.pauseNetBypass = value145 and true or false
                v27.Fantasma1l_BlackHole(value145)
            end,
        })
    end

    Troll:AddButton({
        Name = "Bring Player",
        Callback = function()
            if not selectedPlayerName or not Players:FindFirstChild(selectedPlayerName) then
                print("Error: Player not selected or does not exist")
                return
            end
            if methodKill == "Couch" then
                BringPlayerLLL()
            elseif methodKill == "Prop" then
                F1L.notify("Bring Player", "O metodo Prop so serve para Kill. Use Bus ou Couch.", 4)
            else
                -- Bus method
                local character = LocalPlayer.Character
                local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
                if not humanoidRootPart then
                    warn("Error: Local player's HumanoidRootPart not found")
                    return
                end

                local originalPosition = humanoidRootPart.CFrame

                local function GetBus()
                    local vehicles = game.Workspace:FindFirstChild("Vehicles")
                    if vehicles then
                        return vehicles:FindFirstChild(LocalPlayer.Name .. "Car")
                    end
                    return nil
                end

                local bus = GetBus()

                if not bus then
                    humanoidRootPart.CFrame = CFrame.new(1118.81, 75.998, -1138.61)
                    task.wait(0.5)
                    local remoteEvent = ReplicatedStorage:FindFirstChild("RE")
                    if remoteEvent and remoteEvent:FindFirstChild("1Ca1r") then
                        remoteEvent["1Ca1r"]:FireServer("PickingCar", "SchoolBus")
                    end
                    task.wait(1)
                    bus = GetBus()
                end

                if bus then
                    local seat = bus:FindFirstChild("Body") and bus.Body:FindFirstChild("VehicleSeat")
                    if seat and character:FindFirstChildOfClass("Humanoid") and not character.Humanoid.Sit then
                        repeat
                            humanoidRootPart.CFrame = seat.CFrame * CFrame.new(0, 2, 0)
                            task.wait()
                        until character.Humanoid.Sit or not bus.Parent
                    end
                end

                local function TrackPlayer()
                    while true do
                        if selectedPlayerName then
                            local targetPlayer = Players:FindFirstChild(selectedPlayerName)
                            if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
                                local targetHumanoid = targetPlayer.Character:FindFirstChildOfClass("Humanoid")
                                if targetHumanoid and targetHumanoid.Sit then
                                    if character.Humanoid then
                                        bus:SetPrimaryPartCFrame(originalPosition)
                                        task.wait(0.7)
                                        local args = { [1] = "DeleteAllVehicles" }
                                        ReplicatedStorage.RE:FindFirstChild("1Ca1r"):FireServer(unpack(args))
                                    end
                                    break
                                else
                                    local targetRoot = targetPlayer.Character.HumanoidRootPart
                                    local time = tick() * 35
                                    local lateralOffset = math.sin(time) * 4
                                    local frontBackOffset = math.cos(time) * 20
                                    bus:SetPrimaryPartCFrame(targetRoot.CFrame * CFrame.new(lateralOffset, 0, frontBackOffset))
                                end
                            end
                        end
                        RunService.RenderStepped:Wait()
                    end
                end

                spawn(TrackPlayer)
            end
        end
    })


end
local function houseBanKill()
    if not selectedPlayerName then
        print("No player selected!")
        return
    end

    local Player = game.Players.LocalPlayer
    local Backpack = Player.Backpack
    local Character = Player.Character
    local Humanoid = Character:FindFirstChildOfClass("Humanoid")
    local RootPart = Character:FindFirstChild("HumanoidRootPart")
    local Houses = game.Workspace:FindFirstChild("001_Lots")
    local OldPos = RootPart.CFrame
    local Angles = 0
    local Vehicles = Workspace.Vehicles
    local Pos

    function Check()
        if Player and Character and Humanoid and RootPart and Vehicles then
            return true
        else
            return false
        end
    end

    local selectedPlayer = game.Players:FindFirstChild(selectedPlayerName)
    if selectedPlayer and selectedPlayer.Character then
        if Check() then
            local House = Houses:FindFirstChild(Player.Name .. "House")
            if not House then
                local emptyHouse
                local availableHouses = {}
                
                -- Collect all available houses ("For Sale")
                for _, Lot in pairs(Houses:GetChildren()) do
                    if Lot.Name == "For Sale" then
                        for _, num in pairs(Lot:GetDescendants()) do
                            if num:IsA("NumberValue") and num.Name == "Number" and num.Value < 25 and num.Value > 10 then
                                table.insert(availableHouses, {Lot = Lot, Number = num.Value})
                                break
                            end
                        end
                    end
                end

                -- Choose a random house from the list
                if #availableHouses > 0 then
                    local randomHouse = availableHouses[math.random(1, #availableHouses)]
                    emptyHouse = randomHouse.Lot
                    local houseNumber = randomHouse.Number

                    -- Teleport to the BuyDetector and click
                    local BuyDetector = emptyHouse:FindFirstChild("BuyHouse")
                    Pos = BuyDetector.Position
                    if BuyDetector and BuyDetector:IsA("BasePart") then
                        RootPart.CFrame = BuyDetector.CFrame + Vector3.new(0, -6, 0)
                        task.wait(0.5)
                        local ClickDetector = BuyDetector:FindFirstChild("ClickDetector")
                        if ClickDetector then
                            fireclickdetector(ClickDetector)
                        end
                    end

                    -- Fire the new remote event to build the house
                    task.wait(0.5)
                    local args = {
                        houseNumber, -- Random house number
                        "056_House" -- House type
                    }
                    game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("Lot:BuildProperty"):FireServer(unpack(args))
                else
                    print("No available houses to buy!")
                    return
                end
            end

            task.wait(0.5)
            local PreHouse = Houses:FindFirstChild(Player.Name .. "House")
            if PreHouse then
                task.wait(0.5)
                local Number
                for i, x in pairs(PreHouse:GetDescendants()) do
                    if x.Name == "Number" and x:IsA("NumberValue") then
                        Number = x
                    end
                end
                task.wait(0.5)
                game:GetService("ReplicatedStorage").RE:FindFirstChild("1Gettin1gHous1e"):FireServer("PickingCustomHouse", "049_House", Number.Value)
            end

            task.wait(0.5)
            local PCar = Vehicles:FindFirstChild(Player.Name .. "Car")
            if not PCar then
                if Check() then
                    RootPart.CFrame = CFrame.new(1118.81, 75.998, -1138.61)
                    task.wait(0.5)
                    game:GetService("ReplicatedStorage").RE:FindFirstChild("1Ca1r"):FireServer("PickingCar", "SchoolBus")
                    task.wait(0.5)
                    local PCar = Vehicles:FindFirstChild(Player.Name .. "Car")
                    task.wait(0.5)
                    local Seat = PCar:FindFirstChild("Body") and PCar.Body:FindFirstChild("VehicleSeat")
                    if Seat then
                        repeat
                            task.wait()
                            RootPart.CFrame = Seat.CFrame * CFrame.new(0, math.random(-1, 1), 0)
                        until Humanoid.Sit
                    end
                end
            end

            task.wait(0.5)
            local PCar = Vehicles:FindFirstChild(Player.Name .. "Car")
            if PCar then
                if not Humanoid.Sit then
                    local Seat = PCar:FindFirstChild("Body") and PCar.Body:FindFirstChild("VehicleSeat")
                    if Seat then
                        repeat
                            task.wait()
                            RootPart.CFrame = Seat.CFrame * CFrame.new(0, math.random(-1, 1), 0)
                        until Humanoid.Sit
                    end
                end

                local Target = selectedPlayer
                local TargetC = Target.Character
                local TargetH = TargetC:FindFirstChildOfClass("Humanoid")
                local TargetRP = TargetC:FindFirstChild("HumanoidRootPart")
                if TargetC and TargetH and TargetRP then
                    if not TargetH.Sit then
                        while not TargetH.Sit do
                            task.wait()
                            local Fling = function(target, pos, angle)
                                PCar:SetPrimaryPartCFrame(CFrame.new(target.Position) * pos * angle)
                            end
                            Angles = Angles + 100
                            Fling(TargetRP, CFrame.new(0, 1.5, 0) + TargetH.MoveDirection * TargetRP.Velocity.Magnitude / 1.10, CFrame.Angles(math.rad(Angles), 0, 0))
                            Fling(TargetRP, CFrame.new(0, -1.5, 0) + TargetH.MoveDirection * TargetRP.Velocity.Magnitude / 1.10, CFrame.Angles(math.rad(Angles), 0, 0))
                            Fling(TargetRP, CFrame.new(2.25, 1.5, -2.25) + TargetH.MoveDirection * TargetRP.Velocity.Magnitude / 1.10, CFrame.Angles(math.rad(Angles), 0, 0))
                            Fling(TargetRP, CFrame.new(-2.25, -1.5, 2.25) + TargetH.MoveDirection * TargetRP.Velocity.Magnitude / 1.10, CFrame.Angles(math.rad(Angles), 0, 0))
                            Fling(TargetRP, CFrame.new(0, 1.5, 0) + TargetH.MoveDirection * TargetRP.Velocity.Magnitude / 1.10, CFrame.Angles(math.rad(Angles), 0, 0))
                            Fling(TargetRP, CFrame.new(0, -1.5, 0) + TargetH.MoveDirection * TargetRP.Velocity.Magnitude / 1.10, CFrame.Angles(math.rad(Angles), 0, 0))
                        end
                        task.wait(0.2)
                        local House = Houses:FindFirstChild(Player.Name .. "House")
                        PCar:SetPrimaryPartCFrame(CFrame.new(House.HouseSpawnPosition.Position))
                        task.wait(0.2)
                        local region = Region3.new(game.Players.LocalPlayer.Character.HumanoidRootPart.Position - Vector3.new(30, 30, 30), game.Players.LocalPlayer.Character.HumanoidRootPart.Position + Vector3.new(30, 30, 30))
                        local partsInRegion = workspace:FindPartsInRegion3(region, game.Players.LocalPlayer.Character.HumanoidRootPart, math.huge)
                        for i, v in pairs(partsInRegion) do
                            if v.Name == "HumanoidRootPart" then
                                local b = game:GetService("Players"):FindFirstChild(v.Parent.Name)
                                local args = {
                                    [1] = "BanPlayerFromHouse",
                                    [2] = b,
                                    [3] = v.Parent
                                }
                                game:GetService("ReplicatedStorage").RE:FindFirstChild("1Playe1rTrigge1rEven1t"):FireServer(unpack(args))
                                local args = {
                                    [1] = "DeleteAllVehicles"
                                }
                                game:GetService("ReplicatedStorage").RE:FindFirstChild("1Ca1r"):FireServer(unpack(args))
                            end
                        end
                    end
                end
            end
        end
    end
end

Troll:AddButton({
    Name = "House Ban Kill",
    Callback = houseBanKill
})

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local cam = workspace.CurrentCamera
local currentPlayers, selectedPlayer = {}, nil
local viewing = false
local flingActive = false
local AutoFlingPower = 300000      -- forca maxima, sem regulagem
local AutoFlingCatchSpeed = 150    -- captura no maximo, sem regulagem

Troll:AddToggle({
    Name = "Auto Fling ",
    Default = false,
    Callback = function(state)

        flingActive = state
        if state and selectedPlayerName then
            local target = Players:FindFirstChild(selectedPlayerName)
            if not target or not target.Character then return end
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local tRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
            if not root or not tRoot then return end
            local char = LocalPlayer.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local original = root.CFrame

local args = {
	"ClearAllTools"
}
game:GetService("ReplicatedStorage"):WaitForChild("RE"):WaitForChild("1Clea1rTool1s"):FireServer(unpack(args))

task.wait(0.2)


            local args = {
                [1] = "PickingTools",
                [2] = "Couch"
            }
            game:GetService("ReplicatedStorage").RE:FindFirstChild("1Too1l"):InvokeServer(unpack(args))

            task.wait(0.3)
            local tool = LocalPlayer.Backpack:FindFirstChild("Couch")
            if tool then
                tool.Parent = char
            end
				task.wait(0.2)
				game:GetService("VirtualInputManager"):SendKeyEvent(true, Enum.KeyCode.F, false, game)
				task.wait(0.1)
				game:GetService("VirtualInputManager"):SendKeyEvent(false, Enum.KeyCode.F, false, game)
task.wait(0.25)

            workspace.FallenPartsDestroyHeight = 0/0
            local bv = Instance.new("BodyVelocity")
            bv.Name = "FlingForce"
            bv.Velocity = Vector3.new(9e8, 9e8, 9e8)
            bv.MaxForce = Vector3.new(1/0, 1/0, 1/0)
            bv.Parent = root
            hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
            hum.PlatformStand = false
            cam.CameraSubject = target.Character:FindFirstChild("Head") or tRoot or hum

            task.spawn(function()
                local angle = 0
                local parts = {root}
                while flingActive and target and target.Character and target.Character:FindFirstChildOfClass("Humanoid") do
                    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
                    if tHum.Sit then break end
                    angle += 50

                    for _, part in ipairs(parts) do
                        local pos_x = target.Character.HumanoidRootPart.Position.X
                        local pos_y = target.Character.HumanoidRootPart.Position.Y
                        local pos_z = target.Character.HumanoidRootPart.Position.Z
                        pos_x = pos_x + (target.Character.HumanoidRootPart.Velocity.X / 1.5)
                        pos_y = pos_y + (target.Character.HumanoidRootPart.Velocity.Y / 1.5)
                        pos_z = pos_z + (target.Character.HumanoidRootPart.Velocity.Z / 1.5)
                        root.CFrame = CFrame.new(pos_x, pos_y, pos_z) * CFrame.Angles(math.rad(angle), 0, 0)
                    end

                    root.Velocity = Vector3.new(9e8, 9e8, 9e8)
                    root.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
                    task.wait()
                end
                flingActive = false
                bv:Destroy()
                hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
                hum.PlatformStand = false
                root.CFrame = original
                cam.CameraSubject = hum
                for _, p in pairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then
                        p.Velocity = Vector3.zero
                        p.RotVelocity = Vector3.zero
                    end
                end
                hum:UnequipTools()
                game:GetService("ReplicatedStorage").RE:FindFirstChild("1Too1l"):InvokeServer(unpack(args))
            end)
        end
    end
})



local function FlingBall(target)

    local players = game:GetService("Players")
    local player = players.LocalPlayer
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoid = character:WaitForChild("Humanoid")
    local hrp = character:WaitForChild("HumanoidRootPart")
    local backpack = player:WaitForChild("Backpack")
    local ServerBalls = workspace.WorkspaceCom:WaitForChild("001_SoccerBalls")

    local function GetBall()
        if not backpack:FindFirstChild("SoccerBall") then
            game:GetService("ReplicatedStorage").RE:FindFirstChild("1Too1l"):InvokeServer("PickingTools", "SoccerBall")
        end
        repeat task.wait() until backpack:FindFirstChild("SoccerBall")
        backpack.SoccerBall.Parent = character
        repeat task.wait() until ServerBalls:FindFirstChild("Soccer" .. player.Name)
        character.SoccerBall.Parent = backpack
        return ServerBalls:FindFirstChild("Soccer" .. player.Name)
    end

    local Ball = ServerBalls:FindFirstChild("Soccer" .. player.Name) or GetBall()
    -- com CanCollide=false a bola nunca de fato encostava no alvo: a fisica
    -- nunca aplicava a velocidade absurda nele, so parecia grudada do lado
    Ball.CanCollide = true
    Ball.Massless = true
    Ball.CustomPhysicalProperties = PhysicalProperties.new(0.0001, 0, 0)

    if target ~= player then
        local tchar = target.Character
        if tchar and tchar:FindFirstChild("HumanoidRootPart") and tchar:FindFirstChild("Humanoid") then
            local troot = tchar.HumanoidRootPart
            local thum = tchar.Humanoid

            if Ball:FindFirstChildWhichIsA("BodyVelocity") then
                Ball:FindFirstChildWhichIsA("BodyVelocity"):Destroy()
            end

            local bv = Instance.new("BodyVelocity")
            bv.Name = "FlingPower"
            bv.Velocity = Vector3.new(9e8, 9e8, 9e8)
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.P = 9e900
            bv.Parent = Ball

            workspace.CurrentCamera.CameraSubject = thum
            local StartTime = os.time()
            -- fica colada no alvo (nunca se afasta dele) e so balanca de leve ao redor do
            -- centro, pra garantir toque mesmo com ele andando ou pulando
            local angle = 0
            repeat
                angle = (angle + 55) % 360
                local predicted = troot.Position + (troot.Velocity / 1.2)
                local jitter = Vector3.new(
                    math.sin(math.rad(angle)) * 0.4,
                    math.cos(math.rad(angle * 1.3)) * 0.3,
                    math.cos(math.rad(angle)) * 0.4
                )
                Ball.CFrame = CFrame.new(predicted + jitter) * CFrame.Angles(math.rad(angle), math.rad(angle * 0.6), 0)
                task.wait(1/6000)
            until troot.Velocity.Magnitude > 1000 or thum.Health <= 0 or not tchar:IsDescendantOf(workspace) or target.Parent ~= players
            workspace.CurrentCamera.CameraSubject = humanoid
        end
    end
end

Troll:AddButton({
    Name = "Fling Ball",
    Callback = function()
        FlingBall(game:GetService("Players")[selectedPlayerName])
    end
})

local Players = game:GetService('Players')
do -- F1L: escopo isolado (reduz locals)
local lplayer = Players.LocalPlayer

local function isItemInInventory(itemName)
    for _, item in pairs(lplayer.Backpack:GetChildren()) do
        if item.Name == itemName then
            return true
        end
    end
    return false
end

local function equipItem(itemName)
    local item = lplayer.Backpack:FindFirstChild(itemName)
    if item then
        lplayer.Character.Humanoid:EquipTool(item)
    end
end

local function unequipItem(itemName)
    local item = lplayer.Character:FindFirstChild(itemName)
    if item then
        item.Parent = lplayer.Backpack
    end
end

local function ActiveAutoFling(targetPlayer)
    if not isItemInInventory("Couch") then
        local args = { [1] = "PickingTools", [2] = "Couch" }
        game:GetService("ReplicatedStorage").RE:FindFirstChild("1Too1l"):InvokeServer(unpack(args))
    end

    equipItem("Couch")
    getgenv().flingloop = true

    while getgenv().flingloop do
        local function flingloopfix()
            local Players = game:GetService("Players")
            local Player = Players.LocalPlayer
            local AllBool = false

            local SkidFling = function(TargetPlayer)
                local Character = Player.Character
                local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
                local RootPart = Humanoid and Humanoid.RootPart
                local TCharacter = TargetPlayer.Character
                local THumanoid, TRootPart, THead, Accessory, Handle

                if TCharacter:FindFirstChildOfClass("Humanoid") then
                    THumanoid = TCharacter:FindFirstChildOfClass("Humanoid")
                end
                if THumanoid and THumanoid.RootPart then
                    TRootPart = THumanoid.RootPart
                end
                if TCharacter:FindFirstChild("Head") then
                    THead = TCharacter.Head
                end
                if TCharacter:FindFirstChildOfClass("Accessory") then
                    Accessory = TCharacter:FindFirstChildOfClass("Accessory")
                end
                if Accessory and Accessory:FindFirstChild("Handle") then
                    Handle = Accessory.Handle
                end

                if Character and Humanoid and RootPart then
                    if RootPart.Velocity.Magnitude < 50 then
                        getgenv().OldPos = RootPart.CFrame
                    end
                    if THumanoid and THumanoid.Sit and not AllBool then
                        unequipItem("Couch")
                        getgenv().flingloop = false
                        return
                    end
                    if THead then
                        workspace.CurrentCamera.CameraSubject = THead
                    elseif not THead and Handle then
                        workspace.CurrentCamera.CameraSubject = Handle
                    elseif THumanoid and TRootPart then
                        workspace.CurrentCamera.CameraSubject = THumanoid
                    end

                    if not TCharacter:FindFirstChildWhichIsA("BasePart") then
                        return
                    end

                    local FPos = function(BasePart, Pos, Ang)
                        RootPart.CFrame = CFrame.new(BasePart.Position) * Pos * Ang
                        Character:SetPrimaryPartCFrame(CFrame.new(BasePart.Position) * Pos * Ang)
                        RootPart.Velocity = Vector3.new(9e7, 9e7 * 10, 9e7)
                        RootPart.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
                    end

                    local SFBasePart = function(BasePart)
                        local TimeToWait = 2
                        local Time = tick()
                        local Angle = 0
                        repeat
                            if RootPart and THumanoid then
                                if BasePart.Velocity.Magnitude < 50 then
                                    Angle = Angle + 100
                                    FPos(BasePart, CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle), 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle), 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(2.25, 1.5, -2.25) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle), 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(-2.25, -1.5, 2.25) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle), 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection, CFrame.Angles(math.rad(Angle), 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection, CFrame.Angles(math.rad(Angle), 0, 0))
                                    task.wait()
                                else
                                    FPos(BasePart, CFrame.new(0, 1.5, THumanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(0, -1.5, -THumanoid.WalkSpeed), CFrame.Angles(0, 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(0, 1.5, THumanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(0, 1.5, TRootPart.Velocity.Magnitude / 1.25), CFrame.Angles(math.rad(90), 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(0, -1.5, -TRootPart.Velocity.Magnitude / 1.25), CFrame.Angles(0, 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(0, 1.5, TRootPart.Velocity.Magnitude / 1.25), CFrame.Angles(math.rad(90), 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(90), 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(-90), 0, 0))
                                    task.wait()
                                    FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
                                    task.wait()
                                end
                            else
                                break
                            end
                        until BasePart.Velocity.Magnitude > 500 or BasePart.Parent ~= TargetPlayer.Character or TargetPlayer.Parent ~= Players or not TargetPlayer.Character == TCharacter or THumanoid.Sit or Humanoid.Health <= 0 or tick() > Time + TimeToWait or getgenv().flingloop == false
                    end

                    workspace.FallenPartsDestroyHeight = 0/0
                    local BV = Instance.new("BodyVelocity")
                    BV.Name = "SpeedDoPai"
                    BV.Parent = RootPart
                    BV.Velocity = Vector3.new(9e8, 9e8, 9e8)
                    BV.MaxForce = Vector3.new(1/0, 1/0, 1/0)
                    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)

                    if TRootPart and THead then
                        if (TRootPart.CFrame.p - THead.CFrame.p).Magnitude > 5 then
                            SFBasePart(THead)
                        else
                            SFBasePart(TRootPart)
                        end
                    elseif TRootPart and not THead then
                        SFBasePart(TRootPart)
                    elseif not TRootPart and THead then
                        SFBasePart(THead)
                    elseif not TRootPart and not THead and Accessory and Handle then
                        SFBasePart(Handle)
                    end
                    BV:Destroy()
                    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
                    workspace.CurrentCamera.CameraSubject = Humanoid

                    repeat
                        RootPart.CFrame = getgenv().OldPos * CFrame.new(0, .5, 0)
                        Character:SetPrimaryPartCFrame(getgenv().OldPos * CFrame.new(0, .5, 0))
                        Humanoid:ChangeState("GettingUp")
                        table.foreach(Character:GetChildren(), function(_, x)
                            if x:IsA("BasePart") then
                                x.Velocity, x.RotVelocity = Vector3.new(), Vector3.new()
                            end
                        end)
                        task.wait()
                    until (RootPart.Position - getgenv().OldPos.p).Magnitude < 25

                    workspace.FallenPartsDestroyHeight = getgenv().FPDH
                end
            end

            if AllBool then
                for _, x in next, Players:GetPlayers() do
                    SkidFling(x)
                end
            end

            if targetPlayer then
                SkidFling(targetPlayer)
            end

            task.wait()
        end

        wait()
        pcall(flingloopfix)
    end
end

end
local kill = Troll:AddSection({Name = "Fling Boat"})

Troll:AddButton({
    Name = "Fling - Boat",
    Callback = function()
        if not selectedPlayerName or not game.Players:FindFirstChild(selectedPlayerName) then
            warn("No player selected or player does not exist")
            return
        end

        local Player = game.Players.LocalPlayer
        local Character = Player.Character
        local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
        local RootPart = Character and Character:FindFirstChild("HumanoidRootPart")
        local Vehicles = game.Workspace:FindFirstChild("Vehicles")

        if not Humanoid or not RootPart then
            warn("Invalid Humanoid or RootPart")
            return
        end

        local function spawnBoat()
            RootPart.CFrame = CFrame.new(1754, -2, 58)
            task.wait(0.5)
            game:GetService("ReplicatedStorage").RE:FindFirstChild("1Ca1r"):FireServer("PickingBoat", "MilitaryBoatFree")
            task.wait(1)
            return Vehicles:FindFirstChild(Player.Name.."Car")
        end

        local PCar = Vehicles:FindFirstChild(Player.Name.."Car") or spawnBoat()
        if not PCar then
            warn("Failed to spawn boat")
            return
        end

        local Seat = PCar:FindFirstChild("Body") and PCar.Body:FindFirstChild("VehicleSeat")
        if not Seat then
            warn("Seat not found")
            return
        end

        repeat 
            task.wait(0.1)
            RootPart.CFrame = Seat.CFrame * CFrame.new(0, 1, 0)
        until Humanoid.SeatPart == Seat

        print("Boat spawned!")

        local TargetPlayer = game.Players:FindFirstChild(selectedPlayerName)
        if not TargetPlayer or not TargetPlayer.Character then
            warn("Player not found")
            return
        end

        local TargetC = TargetPlayer.Character
        local TargetH = TargetC:FindFirstChildOfClass("Humanoid")
        local TargetRP = TargetC:FindFirstChild("HumanoidRootPart")

        if not TargetRP or not TargetH then
            warn("Target's Humanoid or RootPart not found")
            return
        end

        local Spin = Instance.new("BodyAngularVelocity")
        Spin.Name = "Spinning"
        Spin.Parent = PCar.PrimaryPart
        Spin.MaxTorque = Vector3.new(0, math.huge, 0)
        Spin.AngularVelocity = Vector3.new(0, 369, 0) 

        print("Fling active!")

        local function moveCar(TargetRP, offset)
            if PCar and PCar.PrimaryPart then
                PCar:SetPrimaryPartCFrame(CFrame.new(TargetRP.Position + offset))
            end
        end

        task.spawn(function()
            while PCar and PCar.Parent and TargetRP and TargetRP.Parent do
                task.wait(0.01) 
                
                moveCar(TargetRP, Vector3.new(0, 1, 0))  
                moveCar(TargetRP, Vector3.new(0, -2.25, 5))  
                moveCar(TargetRP, Vector3.new(0, 2.25, 0.25))  
                moveCar(TargetRP, Vector3.new(-2.25, -1.5, 2.25))  
                moveCar(TargetRP, Vector3.new(0, 1.5, 0))  
                moveCar(TargetRP, Vector3.new(0, -1.5, 0))  

                if PCar and PCar.PrimaryPart then
                    local Rotation = CFrame.Angles(
                        math.rad(math.random(-369, 369)),  
                        math.rad(math.random(-369, 369)), 
                        math.rad(math.random(-369, 369))
                    )
                    PCar:SetPrimaryPartCFrame(CFrame.new(TargetRP.Position + Vector3.new(0, 1.5, 0)) * Rotation)
                end
            end

            if Spin and Spin.Parent then
                Spin:Destroy()
                print("Fling deactivated")
            end
        end)
    end
})
print("Fling - Boat button created")

Troll:AddButton({
    Name = "Turn Off Fling - Boat",
    Callback = function()
        local Player = game.Players.LocalPlayer
        local Character = Player.Character
        local RootPart = Character and Character:FindFirstChild("HumanoidRootPart")
        local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
        local Vehicles = game.Workspace:FindFirstChild("Vehicles")

        if not RootPart or not Humanoid then
            warn("No RootPart or Humanoid found!")
            return
        end

        Humanoid.PlatformStand = true
        print("Player frozen to reduce spin effects.")

        for _, obj in pairs(RootPart:GetChildren()) do
            if obj:IsA("BodyAngularVelocity") or obj:IsA("BodyVelocity") then
                obj:Destroy()
            end
        end
        print("Spin and forces removed from player.")

        game:GetService("ReplicatedStorage").RE:FindFirstChild("1Ca1r"):FireServer("DeleteAllVehicles")
        task.wait(0.5)

        local PCar = Vehicles and Vehicles:FindFirstChild(Player.Name.."Car")
        if PCar and PCar.PrimaryPart then
            for _, obj in pairs(PCar.PrimaryPart:GetChildren()) do
                if obj:IsA("BodyAngularVelocity") or obj:IsA("BodyVelocity") then
                    obj:Destroy()
                end
            end
            print("Spin removed from boat.")
        end

        task.wait(1)

        local safePos = Vector3.new(0, 1000, 0)
        local bp = Instance.new("BodyPosition", RootPart)
        bp.Position = safePos
        bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)

        local bg = Instance.new("BodyGyro", RootPart)
        bg.CFrame = RootPart.CFrame
        bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)

        print("Player is locked at a safe coordinate.")

        task.wait(3)

        bp:Destroy()
        bg:Destroy()
        Humanoid.PlatformStand = false

        print("Player released, safe at position.")
    end
})

local kill = Troll:AddSection({Name = "Click Kill Methods"})

Troll:AddButton({
  Name = "Click Fling Doors [Beta]",
Description = "To use, it's recommended to get close to other doors. After they come to you, click on the player you want to fling",
  Callback = function()
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HRP = Character:WaitForChild("HumanoidRootPart")

-- Invisible target (BlackHole)
local BlackHole = Instance.new("Part")
BlackHole.Size = Vector3.new(100000, 100000, 100000)
BlackHole.Transparency = 1
BlackHole.Anchored = true
BlackHole.CanCollide = false
BlackHole.Name = "BlackHoleTarget"
BlackHole.Parent = Workspace

-- Base attachment on the BlackHole
local baseAttachment = Instance.new("Attachment")
baseAttachment.Name = "Luscaa_BlackHoleAttachment"
baseAttachment.Parent = BlackHole

-- Update BlackHole position
RunService.Heartbeat:Connect(function()
	BlackHole.CFrame = HRP.CFrame
end)

-- List of controlled doors
local ControlledDoors = {}

-- Prepare a door to be controlled
local function SetupPart(part)
	if not part:IsA("BasePart") or part.Anchored or not string.find(part.Name, "Door") then return end
	if part:FindFirstChild("Luscaa_Attached") then return end

	part.CanCollide = false

	for _, obj in ipairs(part:GetChildren()) do
		if obj:IsA("AlignPosition") or obj:IsA("Torque") or obj:IsA("Attachment") then
			obj:Destroy()
		end
	end

	local marker = Instance.new("BoolValue", part)
	marker.Name = "Luscaa_Attached"

	local a1 = Instance.new("Attachment", part)

	local align = Instance.new("AlignPosition", part)
	align.Attachment0 = a1
	align.Attachment1 = baseAttachment
	align.MaxForce = 1e20
	align.MaxVelocity = math.huge
	align.Responsiveness = 99999

	local torque = Instance.new("Torque", part)
	torque.Attachment0 = a1
	torque.RelativeTo = Enum.ActuatorRelativeTo.World
	torque.Torque = Vector3.new(
		math.random(-10e5, 10e5) * 10000,
		math.random(-10e5, 10e5) * 10000,
		math.random(-10e5, 10e5) * 10000
	)

	table.insert(ControlledDoors, {Part = part, Align = align})
end

-- Detect and prepare existing doors
for _, obj in ipairs(Workspace:GetDescendants()) do
	if obj:IsA("BasePart") and string.find(obj.Name, "Door") then
		SetupPart(obj)
	end
end

-- New doors in the future
Workspace.DescendantAdded:Connect(function(obj)
	if obj:IsA("BasePart") and string.find(obj.Name, "Door") then
		SetupPart(obj)
	end
end)

-- Fling player with timeout and return
local function FlingPlayer(player)
	local char = player.Character
	if not char then return end
	local targetHRP = char:FindFirstChild("HumanoidRootPart")
	if not targetHRP then return end

	local targetAttachment = targetHRP:FindFirstChild("SHNMAX_TargetAttachment")
	if not targetAttachment then
		targetAttachment = Instance.new("Attachment", targetHRP)
		targetAttachment.Name = "SHNMAX_TargetAttachment"
	end

	for _, data in ipairs(ControlledDoors) do
		if data.Align then
			data.Align.Attachment1 = targetAttachment
		end
	end

	local start = tick()
	local flingDetected = false

	while tick() - start < 5 do
		if targetHRP.Velocity.Magnitude >= 20 then
			flingDetected = true
			break
		end
		RunService.Heartbeat:Wait()
	end

	-- Always return the doors
	for _, data in ipairs(ControlledDoors) do
		if data.Align then
			data.Align.Attachment1 = baseAttachment
		end
	end
end

-- Click (works on mobile)
UserInputService.TouchTap:Connect(function(touchPositions, processed)
	if processed then return end
	local pos = touchPositions[1]
	local camera = Workspace.CurrentCamera
	local unitRay = camera:ScreenPointToRay(pos.X, pos.Y)
	local raycast = Workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000)

	if raycast and raycast.Instance then
		local hit = raycast.Instance
		local player = Players:GetPlayerFromCharacter(hit:FindFirstAncestorOfClass("Model"))
		if player and player ~= LocalPlayer then
			FlingPlayer(player)
		end
	end
end)
  end
})


Troll:AddButton({
    Name = "Click Fling Couch (Tool)",
    Callback = function()

local players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local userInput = game:GetService("UserInputService")
local localPlayer = players.LocalPlayer
local camera = workspace.CurrentCamera

local canClick = true
local toolEquipped = false
local TOOL_NAME = "Click Fling Couch"

local backpack = localPlayer:WaitForChild("Backpack")

if not backpack:FindFirstChild(TOOL_NAME) and not (localPlayer.Character and localPlayer.Character:FindFirstChild(TOOL_NAME)) then
	local tool = Instance.new("Tool")
	tool.Name = TOOL_NAME
	tool.RequiresHandle = false
	tool.CanBeDropped = false

	tool.Equipped:Connect(function()
		toolEquipped = true
	end)

	tool.Unequipped:Connect(function()
		toolEquipped = false
	end)

	tool.Parent = backpack
end

local function flingWithCouch(target)
	if not toolEquipped then return end
	if not target or not target.Character or target == localPlayer then return end

	local isFlinging = true
	local rootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	local targetRootPart = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	if not rootPart or not targetRootPart then return end

	local character = localPlayer.Character
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local originalCFrame = rootPart.CFrame

	replicatedStorage:WaitForChild("RE"):WaitForChild("1Clea1rTool1s"):FireServer("ClearAllTools")
	task.wait(0.2)

	replicatedStorage.RE:FindFirstChild("1Too1l"):InvokeServer("PickingTools", "Couch")
	task.wait(0.3)

	local couch = localPlayer.Backpack:FindFirstChild("Couch")
	if couch then
		couch.Parent = character
	end
	task.wait(0.1)

	game:GetService("VirtualInputManager"):SendKeyEvent(true, Enum.KeyCode.F, false, game)
	task.wait(0.1)
	game:GetService("VirtualInputManager"):SendKeyEvent(false, Enum.KeyCode.F, false, game)
	task.wait(0.25)

	workspace.FallenPartsDestroyHeight = 0/0

	local force = Instance.new("BodyVelocity")
	force.Name = "FlingForce"
	force.Velocity = Vector3.new(9e8, 9e8, 9e8)
	force.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	force.Parent = rootPart

	humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
	humanoid.PlatformStand = false
	camera.CameraSubject = target.Character:FindFirstChild("Head") or targetRootPart or humanoid

	task.spawn(function()
		local angle = 0
		local parts = {rootPart}
		while isFlinging and target and target.Character and target.Character:FindFirstChildOfClass("Humanoid") do
			local targetHumanoid = target.Character:FindFirstChildOfClass("Humanoid")
			if targetHumanoid.Sit then break end
			angle += 50

			for _, part in ipairs(parts) do
				local hrp = target.Character.HumanoidRootPart
				local pos = hrp.Position + hrp.Velocity / 1.5
				rootPart.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(angle), 0, 0)
			end

			rootPart.Velocity = Vector3.new(9e8, 9e8, 9e8)
			rootPart.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
			task.wait()
		end

		isFlinging = false
		force:Destroy()
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
		humanoid.PlatformStand = false
		rootPart.CFrame = originalCFrame
		camera.CameraSubject = humanoid

		for _, p in pairs(character:GetDescendants()) do
			if p:IsA("BasePart") then
				p.Velocity = Vector3.zero
				p.RotVelocity = Vector3.zero
			end
		end

		humanoid:UnequipTools()
		replicatedStorage.RE:FindFirstChild("1Too1l"):InvokeServer("PickingTools", "Couch")
	end)

	while isFlinging do
		task.wait()
	end
end

userInput.TouchTap:Connect(function(touches, processed)
	if processed or not canClick or not toolEquipped then return end

	local pos = touches[1]
	local ray = camera:ScreenPointToRay(pos.X, pos.Y)
	local hitResult = workspace:Raycast(ray.Origin, ray.Direction * 1000)

	if hitResult and hitResult.Instance then
		local target = players:GetPlayerFromCharacter(hitResult.Instance:FindFirstAncestorOfClass("Model"))
		if target and target ~= localPlayer then
			canClick = false
			flingWithCouch(target)
			task.delay(2, function()
				canClick = true
			end)
		end
	end
end)
end
})

Troll:AddButton({
    Name = "Click Fling Ball (Tool)",
    Callback = function()
local players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local world = game:GetService("Workspace")
local userInput = game:GetService("UserInputService")
local camera = world.CurrentCamera
local localPlayer = players.LocalPlayer

local TOOL_NAME = "Click Fling Ball"
local toolEquipped = false

local backpack = localPlayer:WaitForChild("Backpack")
if not backpack:FindFirstChild(TOOL_NAME) then
	local tool = Instance.new("Tool")
	tool.Name = TOOL_NAME
	tool.RequiresHandle = false
	tool.CanBeDropped = false

	tool.Equipped:Connect(function()
		toolEquipped = true
	end)

	tool.Unequipped:Connect(function()
		toolEquipped = false
	end)

	tool.Parent = backpack
end

-- FlingBall function (ball)
local function FlingBall(target)
    

    local players = game:GetService("Players")
    local player = players.LocalPlayer
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoid = character:WaitForChild("Humanoid")
    local hrp = character:WaitForChild("HumanoidRootPart")
    local backpack = player:WaitForChild("Backpack")
    local ServerBalls = workspace.WorkspaceCom:WaitForChild("001_SoccerBalls")

    local function GetBall()
        if not backpack:FindFirstChild("SoccerBall") and not character:FindFirstChild("SoccerBall") then
            game:GetService("ReplicatedStorage").RE:FindFirstChild("1Too1l"):InvokeServer("PickingTools", "SoccerBall")
        end

        repeat task.wait() until backpack:FindFirstChild("SoccerBall") or character:FindFirstChild("SoccerBall")

        local ballTool = backpack:FindFirstChild("SoccerBall")
        if ballTool then
            ballTool.Parent = character
        end

        repeat task.wait() until ServerBalls:FindFirstChild("Soccer" .. player.Name)

        return ServerBalls:FindFirstChild("Soccer" .. player.Name)
    end

    local Ball = ServerBalls:FindFirstChild("Soccer" .. player.Name) or GetBall()
    -- com CanCollide=false a bola nunca de fato encostava no alvo: a fisica
    -- nunca aplicava a velocidade absurda nele, so parecia grudada do lado
    Ball.CanCollide = true
    Ball.Massless = true
    Ball.CustomPhysicalProperties = PhysicalProperties.new(0.0001, 0, 0)

    if target ~= player then
        local tchar = target.Character
        if tchar and tchar:FindFirstChild("HumanoidRootPart") and tchar:FindFirstChild("Humanoid") then
            local troot = tchar.HumanoidRootPart
            local thum = tchar.Humanoid

            if Ball:FindFirstChildWhichIsA("BodyVelocity") then
                Ball:FindFirstChildWhichIsA("BodyVelocity"):Destroy()
            end

            local bv = Instance.new("BodyVelocity")
            bv.Name = "FlingPower"
            bv.Velocity = Vector3.new(9e8, 9e8, 9e8)
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.P = 9e900
            bv.Parent = Ball

            workspace.CurrentCamera.CameraSubject = thum

            -- mesmo ajuste da outra Fling Ball: fica colada no alvo, so balanca de leve
            local angle = 0
            repeat
                angle = (angle + 55) % 360
                local predicted = troot.Position + (troot.Velocity / 1.2)
                local jitter = Vector3.new(
                    math.sin(math.rad(angle)) * 0.4,
                    math.cos(math.rad(angle * 1.3)) * 0.3,
                    math.cos(math.rad(angle)) * 0.4
                )
                Ball.CFrame = CFrame.new(predicted + jitter) * CFrame.Angles(math.rad(angle), math.rad(angle * 0.6), 0)
                task.wait(1/6000)
            until troot.Velocity.Magnitude > 1000 or thum.Health <= 0 or not tchar:IsDescendantOf(workspace) or target.Parent ~= players

            workspace.CurrentCamera.CameraSubject = humanoid
        end
    end
end

-- Touch screen to apply ball
userInput.TouchTap:Connect(function(touches, processed)
	if not toolEquipped or processed then return end
	local pos = touches[1]
	local ray = camera:ScreenPointToRay(pos.X, pos.Y)
	local hit = world:Raycast(ray.Origin, ray.Direction * 1000)
	if hit and hit.Instance then
		local model = hit.Instance:FindFirstAncestorOfClass("Model")
		local player = players:GetPlayerFromCharacter(model)
		if player and player ~= localPlayer then
			FlingBall(player)
		end
	end
end)

end
})

Troll:AddButton({
    Name = "Click Kill Couch (Tool)",
    Callback = function()

local players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local runService = game:GetService("RunService")
local world = game:GetService("Workspace")
local userInput = game:GetService("UserInputService")

local localPlayer = players.LocalPlayer
local camera = world.CurrentCamera

local TOOL_NAME = "Click Kill Couch"
local toolEquipped = false
local targetName = nil
local tpLoop = nil
local couchEquipped = false
local basePart = nil
local initialPos = nil
local rootPart = nil

local backpack = localPlayer:WaitForChild("Backpack")
if not backpack:FindFirstChild(TOOL_NAME) then
	local tool = Instance.new("Tool")
	tool.Name = TOOL_NAME
	tool.RequiresHandle = false
	tool.CanBeDropped = false

	tool.Equipped:Connect(function()
		toolEquipped = true
	end)

	tool.Unequipped:Connect(function()
		toolEquipped = false
		targetName = nil
		cleanupCouch()
	end)

	tool.Parent = backpack
end

function cleanupCouch()
	if tpLoop then
		tpLoop:Disconnect()
		tpLoop = nil
	end

	if couchEquipped then
		local character = localPlayer.Character
		if character then
			local couch = character:FindFirstChild("Couch")
			if couch then
				couch.Parent = localPlayer.Backpack
				couchEquipped = false
			end
		end
	end

	if basePart then
		basePart:Destroy()
		basePart = nil
	end

	if getgenv().AntiSit then
		getgenv().AntiSit:Set(false)
	end

	local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics, true)
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end

	if initialPos and rootPart then
		rootPart.CFrame = initialPos
		initialPos = nil
	end
end

function getCouch()
	local character = localPlayer.Character
	if not character then return end
	local backpack = localPlayer.Backpack

	if not backpack:FindFirstChild("Couch") and not character:FindFirstChild("Couch") then
		local args = { "PickingTools", "Couch" }
		replicatedStorage.RE["1Too1l"]:InvokeServer(unpack(args))
		task.wait(0.1)
	end

	local couch = backpack:FindFirstChild("Couch") or character:FindFirstChild("Couch")
	if couch then
		couch.Parent = character
		couchEquipped = true
	end
end

function getRandomPositionBelow(character)
	local rp = character:FindFirstChild("HumanoidRootPart")
	if not rp then return Vector3.new() end
	local offset = Vector3.new(math.random(-2, 2), -5.1, math.random(-2, 2))
	return rp.Position + offset
end

function tpBelow(target)
	if not target or not target.Character or not target.Character:FindFirstChild("HumanoidRootPart") then return end

	local myCharacter = localPlayer.Character
	local myRootPart = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
	local humanoid = myCharacter and myCharacter:FindFirstChildOfClass("Humanoid")

	if not myRootPart or not humanoid then return end

	humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics, false)

	if not basePart then
		basePart = Instance.new("Part")
		basePart.Size = Vector3.new(10, 1, 10)
		basePart.Anchored = true
		basePart.CanCollide = true
		basePart.Transparency = 0.5
		basePart.Parent = world
	end

	local destination = getRandomPositionBelow(target.Character)
	basePart.Position = destination
	myRootPart.CFrame = CFrame.new(destination)

	humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics, true)
end

function throwWithCouch(target)
	if not target then return end
	targetName = target.Name
	local character = localPlayer.Character
	if not character then return end

	initialPos = character:FindFirstChild("HumanoidRootPart") and character.HumanoidRootPart.CFrame
	rootPart = character:FindFirstChild("HumanoidRootPart")
	getCouch()

	tpLoop = runService.Heartbeat:Connect(function()
		local currentTarget = players:FindFirstChild(targetName)
		if not currentTarget or not currentTarget.Character or not currentTarget.Character:FindFirstChild("Humanoid") then
			cleanupCouch()
			return
		end
		if getgenv().AntiSit then
			getgenv().AntiSit:Set(true)
		end
		tpBelow(currentTarget)
	end)

	task.spawn(function()
		local currentTarget = players:FindFirstChild(targetName)
		while currentTarget and currentTarget.Character and currentTarget.Character:FindFirstChild("Humanoid") do
			task.wait(0.05)
			if currentTarget.Character.Humanoid.SeatPart then
				local voidPosition = CFrame.new(265.46, -450.83, -59.93)
				currentTarget.Character.HumanoidRootPart.CFrame = voidPosition
				localPlayer.Character.HumanoidRootPart.CFrame = voidPosition
				task.wait(0.4)
				cleanupCouch()
				task.wait(0.2)
				if initialPos then
					localPlayer.Character.HumanoidRootPart.CFrame = initialPos
				end
				break
			end
		end
	end)
end

userInput.TouchTap:Connect(function(touches, processed)
	if not toolEquipped or processed then return end
	local pos = touches[1]
	local ray = camera:ScreenPointToRay(pos.X, pos.Y)
	local hit = world:Raycast(ray.Origin, ray.Direction * 1000)
	if hit and hit.Instance then
		local model = hit.Instance:FindFirstAncestorOfClass("Model")
		local player = players:GetPlayerFromCharacter(model)
		if player and player ~= localPlayer then
			throwWithCouch(player)
		end
	end
end)
end
})

local kill = Troll:AddSection({Name = "All methods"})

print("Kill All Bus button created")

print("House Ban kill All button created")

print("Fling Boat All button created")

Troll:AddButton({
    Name = "Auto Fling All",
    Callback = function()
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local LocalPlayer = Players.LocalPlayer
    local cam = workspace.CurrentCamera


    local function ProcessPlayer(target)
        if not target or not target.Character or target == LocalPlayer then return end
        
        local flingActive = true
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local tRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        if not root or not tRoot then return end
        
        local char = LocalPlayer.Character
        local hum = char:FindFirstChildOfClass("Humanoid")
        local original = root.CFrame

    
        ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Clea1rTool1s"):FireServer("ClearAllTools")
        task.wait(0.2)

  
        ReplicatedStorage.RE:FindFirstChild("1Too1l"):InvokeServer("PickingTools", "Couch")
        task.wait(0.3)

        local tool = LocalPlayer.Backpack:FindFirstChild("Couch")
        if tool then
            tool.Parent = char
        end
task.wait(0.1)

game:GetService("VirtualInputManager"):SendKeyEvent(true, Enum.KeyCode.F, false, game)
task.wait(0.1)
game:GetService("VirtualInputManager"):SendKeyEvent(false, Enum.KeyCode.F, false, game)
task.wait(0.25)

        workspace.FallenPartsDestroyHeight = 0/0

        local bv = Instance.new("BodyVelocity")
        bv.Name = "FlingForce"
        bv.Velocity = Vector3.new(9e8, 9e8, 9e8)
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Parent = root

        hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
        hum.PlatformStand = false
        cam.CameraSubject = target.Character:FindFirstChild("Head") or tRoot or hum

 
        task.spawn(function()
            local angle = 0
            local parts = {root}
            while flingActive and target and target.Character and target.Character:FindFirstChildOfClass("Humanoid") do
                local tHum = target.Character:FindFirstChildOfClass("Humanoid")
                if tHum.Sit then break end
                angle += 50

                for _, part in ipairs(parts) do
                    local hrp = target.Character.HumanoidRootPart
                    local pos = hrp.Position + hrp.Velocity / 1.5
                    root.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(angle), 0, 0)
                end

                root.Velocity = Vector3.new(9e8, 9e8, 9e8)
                root.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
                task.wait()
            end

         
            flingActive = false
            bv:Destroy()
            hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
            hum.PlatformStand = false
            root.CFrame = original
            cam.CameraSubject = hum

            for _, p in pairs(char:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.Velocity = Vector3.zero
                    p.RotVelocity = Vector3.zero
                end
            end

            hum:UnequipTools()
            ReplicatedStorage.RE:FindFirstChild("1Too1l"):InvokeServer("PickingTools", "Couch")
        end)
       
        while flingActive do
            task.wait()
        end
    end


    for _, player in ipairs(Players:GetPlayers()) do
        ProcessPlayer(player)
			end
    end
})

print("Bring All Couch button created")

print("Kill All Couch button created")  




local CarTab = Window:MakeTab({"Car", "car"})

-- Colors for RGB
local colors = {
    Color3.new(1, 0, 0),     -- Red
    Color3.new(0, 1, 0),     -- Green
    Color3.new(0, 0, 1),     -- Blue
    Color3.new(1, 1, 0),     -- Yellow
    Color3.new(1, 0, 1),     -- Magenta
    Color3.new(0, 1, 1),     -- Cyan
    Color3.new(0.5, 0, 0.5), -- Purple
    Color3.new(1, 0.5, 0)    -- Orange
}

-- Replicated Storage Service
local replicatedStorage = game:GetService("ReplicatedStorage")
local remoteEvent = replicatedStorage:WaitForChild("RE"):WaitForChild("1Player1sCa1r")

-- RGB Color Change Logic
local isColorChanging = false
local colorChangeCoroutine = nil

local function changeCarColor()
    while isColorChanging do
        for _, color in ipairs(colors) do
            if not isColorChanging then return end
            local args = {
                [1] = "PickingCarColor",
                [2] = color
            }
            remoteEvent:FireServer(unpack(args))
            wait(1)
        end
    end
end

CarTab:AddButton({
    Name = "Remove All Cars",
    Callback = function()
        local ofnawufn = false

if ofnawufn == true then
    return
end
ofnawufn = true

local cawwfer = "MilitaryBoatFree" -- Changed to MilitaryBoatFree
local oldcfffff = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(1754, -2, 58) -- Updated coordinates
wait(0.3)

local args = {
    [1] = "PickingBoat", -- Changed to PickingBoat
    [2] = cawwfer
}

game:GetService("ReplicatedStorage").RE:FindFirstChild("1Ca1r"):FireServer(unpack(args))
wait(1)

local wrinfjn
for _, errb in pairs(game.workspace.Vehicles[game.Players.LocalPlayer.Name.."Car"]:GetDescendants()) do
    if errb:IsA("VehicleSeat") then
        wrinfjn = errb
    end
end

repeat
    if game.Players.LocalPlayer.Character.Humanoid.Health == 0 then return end
    if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
        if not game.Players.LocalPlayer.Character.Humanoid.SeatPart == wrinfjn then
            game.Players.LocalPlayer.Character.Humanoid.Sit = false
        end
    end
    game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = wrinfjn.CFrame
    task.wait()
    game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = wrinfjn.CFrame + Vector3.new(0,1,0)
    task.wait()
    game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = wrinfjn.CFrame + Vector3.new(0,-1,0)
    task.wait()
until game.Players.LocalPlayer.Character.Humanoid.SeatPart == wrinfjn

for _, wifn in pairs(game.workspace.Vehicles[game.Players.LocalPlayer.Name.."Car"]:GetDescendants()) do
    if wifn.Name == "PhysicalWheel" then
        wifn:Destroy()
    end
end

local FLINGED = Instance.new("BodyThrust", game.workspace.Vehicles[game.Players.LocalPlayer.Name.."Car"].Chassis.Mass) 
FLINGED.Force = Vector3.new(50000, 0, 50000) 
FLINGED.Name = "SUNTERIUM HUB FLING"
FLINGED.Location = game.workspace.Vehicles[game.Players.LocalPlayer.Name.."Car"].Chassis.Mass.Position

for _, wvwvwasc in pairs(game.workspace.Vehicles:GetChildren()) do
    for _, ascegr in pairs(wvwvwasc:GetDescendants()) do
        if ascegr.Name == "VehicleSeat" then
            local targetcar = ascegr
            local tet = Instance.new("BodyVelocity", game.workspace.Vehicles[game.Players.LocalPlayer.Name.."Car"].Chassis.Mass)
            tet.MaxForce = Vector3.new(math.huge,math.huge,math.huge)
            tet.P = 1250
            tet.Velocity = Vector3.new(0,0,0)
            tet.Name = "#mOVOOEPF$#@F$#GERE..>V<<<<EW<V<<W"
            for m=1,25 do
                local pos = {x=0, y=0, z=0}
                pos.x = targetcar.Position.X
                pos.y = targetcar.Position.Y
                pos.z = targetcar.Position.Z
                pos.x = pos.x + targetcar.Velocity.X / 2
                pos.y = pos.y + targetcar.Velocity.Y / 2
                pos.z = pos.z + targetcar.Velocity.Z / 2
                if pos.y <= -200 then
                    game.workspace.Vehicles[game.Players.LocalPlayer.Name.."Car"].Chassis.Mass.CFrame = CFrame.new(0,1000,0)
                else
                    game.workspace.Vehicles[game.Players.LocalPlayer.Name.."Car"].Chassis.Mass.CFrame = CFrame.new(Vector3.new(pos.x,pos.y,pos.z))
                    task.wait()
                    game.workspace.Vehicles[game.Players.LocalPlayer.Name.."Car"].Chassis.Mass.CFrame = CFrame.new(Vector3.new(pos.x,pos.y,pos.z)) + Vector3.new(0,-2,0)
                    task.wait()
                    game.workspace.Vehicles[game.Players.LocalPlayer.Name.."Car"].Chassis.Mass.CFrame = CFrame.new(Vector3.new(pos.x,pos.y,pos.z)) * CFrame.new(0,0,2)
                    task.wait()
                    game.workspace.Vehicles[
game.Players.LocalPlayer.Name.."Car"].Chassis.Mass.CFrame = CFrame.new(Vector3.new(pos.x,pos.y,pos.z)) * CFrame.new(2,0,0)
                    task.wait()
                end
                task.wait()
            end
        end
    end
end

task.wait()
local args = {
    [1] = "DeleteAllVehicles"
}

game:GetService("ReplicatedStorage").RE:FindFirstChild("1Ca1r"):FireServer(unpack(args))
game.Players.LocalPlayer.Character.Humanoid.Sit = false
wait()
local tet = Instance.new("BodyVelocity", game.Players.LocalPlayer.Character.HumanoidRootPart)
tet.MaxForce = Vector3.new(math.huge,math.huge,math.huge)
tet.P = 1250
tet.Velocity = Vector3.new(0,0,0)
tet.Name = "#mOVOOEPF$#@F$#GERE..>V<<<<EW<V<<W"
wait(0.1)
for m=1,2 do 
    task.wait()
    game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = oldcfffff
end
wait(1)
game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = oldcfffff
wait()
game.Players.LocalPlayer.Character.HumanoidRootPart:FindFirstChild("#mOVOOEPF$#@F$#GERE..>V<<<<EW<V<<W"):Destroy()
wait(0.2)
ofnawufn = false
    end
})

CarTab:AddParagraph({"Information:", "It's recommended to use this twice to ensure all vehicles are removed"})

CarTab:AddButton({
    Name = "Bring All Cars",
    Callback = function()
        for _, v in next, workspace.Vehicles:GetChildren() do
            v:SetPrimaryPartCFrame(game.Players.LocalPlayer.Character:GetPrimaryPartCFrame())
        end
    end
})

CarTab:AddParagraph({"Information:", "Brings all cars in the server to you"})

-- Speed V1 Section
local SpeedSection = CarTab:AddSection({"Speed V1"})

local Speed = 50
do -- F1L: escopo isolado (reduz locals)
local Turbo = 50

local function ChangeCarSpeedAndTurbo(speedValue, turboValue)
    local player = game.Players.LocalPlayer
    local car = workspace.Vehicles:FindFirstChild(player.Name .. "Car")

    if car then
        local body = car:FindFirstChild("Body").VehicleSeat
        if body then
            body.TopSpeed.Value = speedValue
            body.Turbo.Value = turboValue
            wait(0.1)
            Libary:MakeNotification({
                Name = "Mafia Hub",
                Content = "Done, You can Move Now!",
                Time = 5
            })
        else
            Libary:MakeNotification({
                Name = "Error",
                Content = "Sit in car first!",
                Time = 5
            })
        end
    else
        Libary:MakeNotification({
            Name = "Error",
            Content = "Put a Car First!",
            Time = 5
        })
    end
end

CarTab:AddTextBox({
    Name = "Speed",
    PlaceholderText = "50",
    Callback = function(value)
        local newSpeed = tonumber(value)
        if newSpeed then
            Speed = newSpeed
        end
    end
})

CarTab:AddTextBox({
    Name = "Turbo",
    PlaceholderText = "50",
    Callback = function(value)
        local newTurbo = tonumber(value)
        if newTurbo then
            Turbo = newTurbo
        end
    end
})

CarTab:AddTextBox({
    Name = "Drift",
    PlaceholderText = "50",
    Callback = function(value)
        local args = {
            [1] = "DriftingNumber",
            [2] = value
        }
        game:GetService("ReplicatedStorage").RE:FindFirstChild("1Player1sCa1r"):FireServer(unpack(args))
    end
})

CarTab:AddButton({
    Name = "Apply Speed, Turbo and Drift",
    Callback = function()
        ChangeCarSpeedAndTurbo(Speed, Turbo)
    end
})

-- Turbo V2 Section
local TurboSection = CarTab:AddSection({"Turbo V2"})

CarTab:AddButton({
    Name = "Turbo V2 [Best]",
    Callback = function()
     local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

local flying = false
local speed = 30

local screenGui = Instance.new("ScreenGui", player.PlayerGui)

local function createImageButton(name, position, imageId, rotation, action)
    local button = Instance.new("ImageButton", screenGui)
    button.Size = UDim2.new(0, 60, 0, 60)
    button.Position = position
    button.BackgroundTransparency = 1
    button.Image = "rbxassetid://" .. imageId
    button.Rotation = rotation
    button.MouseButton1Down:Connect(action)
    return button
end

local forwardButton = createImageButton("ForwardButton", UDim2.new(0, 10, 0.35, 0), "18478249606", 0, function()
    flying = true
    while flying do
        if humanoidRootPart then
            humanoidRootPart.Velocity = humanoidRootPart.CFrame.LookVector * speed
        end
        task.wait()
    end
end)

local backButton = createImageButton("BackButton", UDim2.new(0, 10, 0.5, 0), "18478249606", 180, function()
    flying = true
    while flying do
        if humanoidRootPart then
            humanoidRootPart.Velocity = -humanoidRootPart.CFrame.LookVector * speed
        end
        task.wait()
    end
end)

local leftButton = createImageButton("LeftButton", UDim2.new(1, -210, 0.3, 0), "18478249606", -90, function()
    flying = true
    while flying do
        if humanoidRootPart then
            humanoidRootPart.Velocity = -humanoidRootPart.CFrame.RightVector * speed
        end
        task.wait()
    end
end)

local rightButton = createImageButton("RightButton", UDim2.new(1, -140, 0.3, 0), "18478249606", 90, function()
    flying = true
    while flying do
        if humanoidRootPart then
            humanoidRootPart.Velocity = humanoidRootPart.CFrame.RightVector * speed
        end
        task.wait()
    end
end)

local function stopFlying()
    flying = false
    if humanoidRootPart then
        humanoidRootPart.Velocity = Vector3.new(0, 0, 0)
    end
end

forwardButton.MouseButton1Up:Connect(stopFlying)
backButton.MouseButton1Up:Connect(stopFlying)
leftButton.MouseButton1Up:Connect(stopFlying)
rightButton.MouseButton1Up:Connect(stopFlying)

local turboButton = Instance.new("ImageButton", screenGui)
turboButton.Size = UDim2.new(0, 60, 0, 60)
turboButton.Position = UDim2.new(1, -130, 0, 10)
turboButton.BackgroundTransparency = 1
turboButton.Image = "rbxassetid://97607579386418"
turboButton.MouseButton1Down:Connect(function()
    speed = 300
end)

-- Minimize button (with "+" or "-" depending on the state)
local minimizeButton = Instance.new("TextButton", screenGui)
minimizeButton.Size = UDim2.new(0, 60, 0, 60)
minimizeButton.Position = UDim2.new(0, 10, 0, 10)  -- Changed to top-left corner
minimizeButton.BackgroundTransparency = 1
minimizeButton.Text = "-"  -- Starts with "-" symbol
minimizeButton.TextSize = 40
minimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)

local buttons = {forwardButton, backButton, leftButton, rightButton, turboButton}

local minimized = false

local function toggleButtons()
    minimized = not minimized
    for _, button in ipairs(buttons) do
        button.Visible = not minimized
    end
    -- Change the text of the minimize button
    if minimized then
        minimizeButton.Text = "+"
    else
        minimizeButton.Text = "-"
    end
end

minimizeButton.MouseButton1Down:Connect(toggleButtons)    
    end
})

CarTab:AddParagraph({"Information:", "Both turbos do not require a Gamepass"})

-- Music Section
local MusicSection = CarTab:AddSection({"Music for Cars, Houses"})

end
do -- F1L: escopo isolado (reduz locals)
local musicIds = {
    "71373562243752", "138129019858244", "138480372357526", "122199933878670",
    "74187181906707", "82793916573031", "107421761958790", "91394092603440",
    "113198957973421", "81452315991527", "93786060174790", "74752089069476",
    "131592235762789", "132081774507495", "124394293950763", "83381647646350",
    "16190782181", "1841682637", "3148329638", "124928367733395",
    "106317184644394", "100247055114504", "107035638005233", "109351649716900",
    "84751398517083", "125259969174449", "89269071829332", "88094479399489",
    "72440232513341", "92893359226454", "111281710445018", "98677515506006",
    "105882833374061", "104541292443133", "105832154444494", "84733736048142",
    "94718473830640", "130324826943718", "123039027577735", "113312785512702",
    "139161205970637", "113768944849093", "135667903253566", "81335392002580",
    "77428091165211", "14145624031", "8080255618", "8654835474",
    "13530439502", "18841894272", "90323407842935", "136932193331774",
    "113504863495384", "1836175030", "79998949362539", "109188610023287",
    "134939857094956", "132245626038510", "124567809277408", "72591334498716",
    "76578817848504", "17422156627", "81902909302285", "130449561461006",
    "110519234838026", "106434295960535", "86271123924168", "85481949732828",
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

end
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

do -- F1L: escopo isolado (reduz locals)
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

end
CarTab:AddParagraph({"Information:", "Spam multiple cars"})



-- Global variables
local pl = game.Players.LocalPlayer
-- (sem 'local' de proposito: a aba Child, mais acima no arquivo, ja usa esse
-- nome antes desta linha rodar; se fosse local, aquele trecho enxergava uma
-- variavel global vazia e a lista nunca atualizava)
do -- F1L: escopo isolado (reduz locals)
players = {}

-- Function to update the player list
function updatePlayerList()
    players = {}
    for _, player in pairs(game.Players:GetPlayers()) do
        table.insert(players, player.Name)
    end
    return players
end

-- Initializes the player list
updatePlayerList()

-- Child Tab

local HouseTab = Window:MakeTab({"Houses", "home"})
local SelectHouse = nil
local NoclipDoor = nil

-- Function to get list of houses
local function getHouseList()
    local houseTable = {}
    local lots = workspace:FindFirstChild("001_Lots")
    if lots then
        for _, House in ipairs(lots:GetChildren()) do
            if House.Name ~= "For Sale" and House:IsA("Model") then
                table.insert(houseTable, House.Name)
            end
        end
    end
    return houseTable
end

-- Dropdown to select houses
local SelectHouseDropdown
pcall(function()
    SelectHouseDropdown = HouseTab:AddDropdown({
        Name = "Select House",
        Options = getHouseList(),
        Default = "...",
        Callback = function(Value)
            SelectHouse = Value
            if NoclipDoor then
                NoclipDoor:Set(false)
            end
            print("House selected: " .. tostring(Value))
        end
    })
end)

-- Function to update the house list
-- (ClearDropdown nao existe nessa Library, por isso a lista nunca atualizava:
-- o certo e usar :Refresh no mesmo dropdown, igual as outras listas do hub)
local function DropdownHouseUpdate()
    local houseTable = getHouseList()
    print("DropdownHouseUpdate called. Houses found:", #houseTable)
    pcall(function()
        if SelectHouseDropdown then
            SelectHouseDropdown:Refresh(houseTable)
        end
        if SelectHouse and not table.find(houseTable, SelectHouse) then
            SelectHouse = nil
            if SelectHouseDropdown then SelectHouseDropdown:Set("...") end
        end
    end)
end

-- Initialize dropdown
pcall(DropdownHouseUpdate)

-- Button to refresh house list
pcall(function()
    HouseTab:AddButton({
        Name = "Refresh House List",
        Callback = function()
            print("Refresh House List button clicked.")
            pcall(DropdownHouseUpdate)
        end
    })
end)

-- Button to teleport to house
pcall(function()
    HouseTab:AddButton({
        Name = "Teleport to House",
        Callback = function()
            local House = workspace["001_Lots"]:FindFirstChild(tostring(SelectHouse))
            if House and game.Players.LocalPlayer.Character then
                game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(House.WorldPivot.Position)
            else
                print("House not found: " .. tostring(SelectHouse))
            end
        end
    })
end)

-- Button to teleport to safe
pcall(function()
    HouseTab:AddButton({
        Name = "Teleport to Safe",
        Callback = function()
            local House = workspace["001_Lots"]:FindFirstChild(tostring(SelectHouse))
            if House and House:FindFirstChild("HousePickedByPlayer") and game.Players.LocalPlayer.Character then
                local safe = House.HousePickedByPlayer.HouseModel:FindFirstChild("001_Safe")
                if safe then
                    game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(safe.WorldPivot.Position)
                else
                    print("Safe not found in house: " .. tostring(SelectHouse))
                end
            else
                print("House not found: " .. tostring(SelectHouse))
            end
        end
    })
end)

-- Toggle to noclip through door
pcall(function()
    NoclipDoor = HouseTab:AddToggle({
        Name = "Noclip House Door",
        Description = "",
        Default = false,
        Callback = function(Value)
            pcall(function()
                local House = workspace["001_Lots"]:FindFirstChild(tostring(SelectHouse))
                if House and House:FindFirstChild("HousePickedByPlayer") then
                    local housepickedbyplayer = House.HousePickedByPlayer
                    local doors = housepickedbyplayer.HouseModel:FindFirstChild("001_HouseDoors")
                    if doors and doors:FindFirstChild("HouseDoorFront") then
                        for _, Base in ipairs(doors.HouseDoorFront:GetChildren()) do
                            if Base:IsA("BasePart") then
                                Base.CanCollide = not Value
                            end
                        end
                    end
                end
            end)
        end
    })
end)

-- Toggle to ring doorbell
pcall(function()
    HouseTab:AddToggle({
        Name = "Ring Doorbell",
        Description = "",
        Default = false,
        Callback = function(Value)
            getgenv().ChaosHubAutoSpawnDoorbellValue = Value
            spawn(function()
                while getgenv().ChaosHubAutoSpawnDoorbellValue do
                    local House = workspace["001_Lots"]:FindFirstChild(tostring(SelectHouse))
                    if House and House:FindFirstChild("HousePickedByPlayer") then
                        local doorbell = House.HousePickedByPlayer.HouseModel:FindFirstChild("001_DoorBell")
                        if doorbell and doorbell:FindFirstChild("TouchBell") then
                            pcall(function()
                                fireclickdetector(doorbell.TouchBell.ClickDetector)
                            end)
                        end
                    end
                    task.wait(0.5)
                end
            end)
        end
    })
end)

-- Toggle to knock on door
pcall(function()
    HouseTab:AddToggle({
        Name = "Knock on Door",
        Description = "",
        Default = false,
        Callback = function(Value)
            getgenv().ChaosHubAutoSpawnDoorValue = Value
            spawn(function()
                while getgenv().ChaosHubAutoSpawnDoorValue do
                    local House = workspace["001_Lots"]:FindFirstChild(tostring(SelectHouse))
                    if House and House:FindFirstChild("HousePickedByPlayer") then
                        local doors = House.HousePickedByPlayer.HouseModel:FindFirstChild("001_HouseDoors")
                        if doors and doors:FindFirstChild("HouseDoorFront") and doors.HouseDoorFront:FindFirstChild("Knock") then
                            pcall(function()
                                fireclickdetector(doors.HouseDoorFront.Knock.TouchBell.ClickDetector)
                            end)
                        end
                    end
                    task.wait(0.5)
                end
            end)
        end
    })
end)
pcall(function()
    HouseTab:AddSection({ Name = "Teleport to Houses" })
end)

-- List of houses for teleportation
local casas = {
    ["House 1"] = Vector3.new(260.29, 4.37, 209.32),
    ["House 2"] = Vector3.new(234.49, 4.37, 228.00),
    ["House 3"] = Vector3.new(262.79, 21.37, 210.84),
    ["House 4"] = Vector3.new(229.60, 21.37, 225.40),
    ["House 5"] = Vector3.new(173.44, 21.37, 228.11),
    ["House 6"] = Vector3.new(-43, 21, -137),
    ["House 7"] = Vector3.new(-40, 36, -137),
    ["House 11"] = Vector3.new(-21, 40, 436),
    ["House 12"] = Vector3.new(155, 37, 433),
    ["House 13"] = Vector3.new(255, 35, 431),
    ["House 14"] = Vector3.new(254, 38, 394),
    ["House 15"] = Vector3.new(148, 39, 387),
    ["House 16"] = Vector3.new(-17, 42, 395),
    ["House 17"] = Vector3.new(-189, 37, -247),
    ["House 18"] = Vector3.new(-354, 37, -244),
    ["House 19"] = Vector3.new(-456, 36, -245),
    ["House 20"] = Vector3.new(-453, 38, -295),
    ["House 21"] = Vector3.new(-356, 38, -294),
    ["House 22"] = Vector3.new(-187, 37, -295),
    ["House 23"] = Vector3.new(-410, 68, -447),
    ["House 24"] = Vector3.new(-348, 69, -496),
    ["House 28"] = Vector3.new(-103, 12, 1087),
    ["House 29"] = Vector3.new(-730, 6, 808),
    ["House 30"] = Vector3.new(-245, 7, 822),
    ["House 31"] = Vector3.new(639, 76, -361),
    ["House 32"] = Vector3.new(-908, 6, -361),
    ["House 33"] = Vector3.new(-111, 70, -417),
    ["House 34"] = Vector3.new(230, 38, 569),
    ["House 35"] = Vector3.new(-30, 13, 2209)
}

-- Create sorted list of house names
local houseNames = {}
for name, _ in pairs(casas) do
    table.insert(houseNames, name)
end

table.sort(houseNames, function(a, b)
    local numA = tonumber(a:match("%d+")) or 0
    local numB = tonumber(b:match("%d+")) or 0
    return numA < numB
end)

-- Dropdown for teleportation
pcall(function()
    HouseTab:AddDropdown({
        Name = "Select House",
        Options = houseNames,
        Callback = function(selectedHouse)
            local player = game.Players.LocalPlayer
            if player and player.Character then
                player.Character.HumanoidRootPart.CFrame = CFrame.new(casas[selectedHouse])
            end
        end
    })
end)

-- Label after dropdown
pcall(function()
    HouseTab:AddLabel("Teleport to any house you want")
end)

-- Section for Auto Unban
pcall(function()
    HouseTab:AddSection({ Name = "Auto Unban" })
end)

-- Toggle for Auto Unban
pcall(function()
    HouseTab:AddToggle({
        Name = "Auto Unban",
        Default = false,
        Callback = function(state)
            isUnbanActive = state
            if isUnbanActive then
                print("Auto Unban Activated")
                spawn(startAutoUnban)
            else
                print("Auto Unban Deactivated")
            end
        end
    })
end)

-- Label after Auto Unban
pcall(function()
    HouseTab:AddLabel("Automatically unbans you from houses")
end)

-- Section for House RGB
pcall(function()
    HouseTab:AddSection({ Name = "House RGB" })
end)

-- Toggle for House RGB
pcall(function()
    HouseTab:AddToggle({
        Name = "House RGB",
        Default = false,
        Callback = function(state)
            toggleHouseRGB(state)
        end
    })
end)

-- Label after House RGB
pcall(function()
    HouseTab:AddLabel("Makes your house RGB")
end)

-- Function for Auto Unban
end
function startAutoUnban()
    while isUnbanActive do
        pcall(function()
            for _, v in pairs(game:GetService("Workspace"):WaitForChild("001_Lots"):GetDescendants()) do
                if v.Name:match("^BannedBlock%d+$") then
                    v:Destroy()
                end
            end
        end)
        task.wait(1)
    end
end


local Tab = Window:MakeTab({"Teleports", "map-pin"})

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
do -- F1L: escopo isolado (reduz locals)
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
end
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
do -- F1L: escopo isolado (reduz locals)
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


local Tab = Window:MakeTab({"Global Audio", "volume-2"})

-- Create a section
Tab:AddSection({"Audio for All Players"})

-- Audio list
local audios = {
    {Name = "Yamete Kudasai", ID = 108494476595033},
    {Name = "Scream", ID = 5710016194},
    {Name = "Horror Jumpscare", ID = 85435253347146},
    {Name = "Loud Audio", ID = 6855150757},
    {Name = "Noise", ID = 120034877160791},
    {Name = "Jumpscare 2", ID = 110637995610528},
    {Name = "Minecraft Witch Laugh", ID = 116214940486087},
    {Name = "The Boiled One", ID = 137177653817621},
    {Name = "Crazy Hail Mary", ID = 128669424001766},
    {Name = "Mandrake Detected", ID = 9068077052},
    {Name = "Aaaaaaaaa", ID = 80156405968805},
    {Name = "AAAHHHH", ID = 9084006093},
    {Name = "amongus", ID = 6651571134},
    {Name = "Sus", ID = 6701126635},
    {Name = "Big Scream AAAAAAAAA", ID = 5853668794},
    {Name = "UHHHHH COFFCOFF", ID = 7056720271},
    {Name = "SUS", ID = 7153419575},
    {Name = "Sonic.exe", ID = 2496367477},
    {Name = "Tubers93 1", ID = 270145703},
    {Name = "Tubers93 2", ID = 18131809532},
    {Name = "John's Laugh", ID = 130759239},
    {Name = "No Idea LOL", ID = 6549021381},
    {Name = "Screaming", ID = 80156405968805},
    {Name = "Sus Audio", ID = 7705506391},
    {Name = "AAAH", ID = 7772283448},
    {Name = "Gay, gay", ID = 18786647417},
    {Name = "Bat Hit", ID = 7129073354},
    {Name = "Nuclear Siren", ID = 675587093},
    {Name = "No idea for a name LOL", ID = 7520729342},
    {Name = "Scream 2", ID = 91412024101709},
    {Name = "Eardrum Buster", ID = 268116333},
    {Name = "Annoying Moan", ID = 106835463235574},
    {Name = "Meme Sound Clip", ID = 132603645477541},
    {Name = "iFood Ad", ID = 133843750864059},
    {Name = "I Ghost The down", ID = 84663543883498},
    {Name = "Shop Online at Shopee", ID = 8747441609},
    {Name = "Uh, So Gross", ID = 103440368630269},
    {Name = "Get Out, Go Wash Dishes", ID = 101232400175829},
    {Name = "Meme Quote", ID = 78442476709262},
}

local selectedAudioID
local GunSoundRemote = game:GetService("ReplicatedStorage"):FindFirstChild("RE") and
    game:GetService("ReplicatedStorage").RE:FindFirstChild("1Gu1nSound1s")
    or game:GetService("ReplicatedStorage"):FindFirstChild("1Gu1nSound1s", true)

-- Dispara o remote de som de arma do Brookhaven: e o jeito que faz TODOS ouvirem,
-- mas o proprio jogo so deixa o audio tocar para o servidor por ~3 segundos.
-- O primeiro argumento certo e "workspace" (confirmado em varios scripts de audio FE
-- feitos so pra isso); na vez passada eu troquei errado pra game.Players, revertido aqui.
local function fireGlobalAudio(id)
    if type(id) ~= "number" then warn("ID de audio invalido!") return end
    if not GunSoundRemote then warn("Remote de audio nao encontrada (1Gu1nSound1s).") return end
    pcall(function() GunSoundRemote:FireServer(workspace, id, 1) end)
end

-- Add a textbox to insert the audio ID
Tab:AddTextBox({
    Name = "Insert Audio or Music ID",
    Description = "Type the audio ID",
    PlaceholderText = "Audio ID",
    Callback = function(value)
        selectedAudioID = tonumber(value)
    end
})

-- Add a dropdown to select the audio
local audioNames = {}
for _, audio in ipairs(audios) do
    table.insert(audioNames, audio.Name)
end

Tab:AddDropdown({
    Name = "Select Audio",
    Description = "Choose an audio from the list",
    Options = audioNames,
    Default = audioNames[1],
    Flag = "selected_audio",
    Callback = function(value)
        for _, audio in ipairs(audios) do
            if audio.Name == value then
                selectedAudioID = audio.ID
                break
            end
        end
    end
})

-- Loop control
local audioLoop = false

-- New section for audio loop
Tab:AddSection({"Audio Loop"})

-- Function to play audio repeatedly
local function playLoopedAudio()
    while audioLoop do
        if selectedAudioID then
            fireGlobalAudio(selectedAudioID)

            -- Create and play the audio (full duration, mas so para voce apos os 3s do servidor)
            local sound = Instance.new("Sound")
            sound.SoundId = "rbxassetid://" .. selectedAudioID
            sound.Parent = game.Players.LocalPlayer.Character.HumanoidRootPart
            sound:Play()
        else
            warn("No audio selected!")
        end

        task.wait(0.5) -- Small delay to avoid overload
    end
end

-- Toggle for audio loop
Tab:AddToggle({
    Name = "Loop Play Audio",
    Description = "Activates the audio loop",
    Default = false,
    Flag = "audio_loop",
    Callback = function(value)
        audioLoop = value
        if audioLoop then
            task.spawn(playLoopedAudio) -- Start the loop in a new thread
        end
    end
})

-- Add a paragraph as a label
Tab:AddParagraph({"Info", "Loop audio playback (All players in the server can hear)"})

-- Function to play normal audio
local function playAudio()
    if selectedAudioID then
        fireGlobalAudio(selectedAudioID)

        -- Create and play the audio (full duration, mas so para voce apos os 3s do servidor)
        local sound = Instance.new("Sound")
        sound.SoundId = "rbxassetid://" .. selectedAudioID
        sound.Parent = game.Players.LocalPlayer.Character.HumanoidRootPart
        sound:Play()
    else
        warn("No audio selected!")
    end
end

-- New section for playing audio
Tab:AddSection({"Play Audio"})

-- Button to play the audio
Tab:AddButton({"Play Audio", function()
    playAudio()
end})
Tab:AddParagraph({"Info", "Todos no servidor ouvem os primeiros ~3 segundos (limite do proprio Brookhaven); depois so voce continua ouvindo o resto."})

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local audioID = 6314880174 -- Fixed audio ID

local function Audio_All_ClientSide(ID)
    local function CheckFolderAudioAll()
        local FolderAudio = workspace:FindFirstChild("Audio all client")
        if not FolderAudio then
            FolderAudio = Instance.new("Folder")
            FolderAudio.Name = "Audio all client"
            FolderAudio.Parent = workspace
        end
        return FolderAudio
    end

    local function CreateSound(ID)
        if type(ID) ~= "number" then
            print("Insert a valid number!")
            return nil
        end

        local Folder_Audio = CheckFolderAudioAll()
        if Folder_Audio then
            local Sound = Instance.new("Sound")
            Sound.SoundId = "rbxassetid://" .. ID
            Sound.Volume = 1
            Sound.Looped = false
            Sound.Parent = Folder_Audio
            Sound:Play()
            task.wait(1) -- Wait time before removing the sound
            Sound:Destroy()
        end
    end

    CreateSound(ID)
end

local function Audio_All_ServerSide(ID)
    fireGlobalAudio(ID)
end

-- Toggle for "Burst everyone's eardrums"
Tab:AddToggle({
    Name = "Burst Eardrums LOL",
    Description = "Plays audio repeatedly for everyone",
    Default = false,
    Flag = "audio_spam",
    Callback = function(value)
        getgenv().Audio_All_loop_fast = value

        while getgenv().Audio_All_loop_fast do
            Audio_All_ServerSide(audioID)
            task.spawn(function()
                Audio_All_ClientSide(audioID)
            end)
            task.wait(0.03) -- Extremely fast delay (0.03 seconds)
        end
    end
})

Tab:AddParagraph({"Info", "Todos no servidor ouvem (o Brookhaven libera por ~3s por disparo; por isso repete rapido em loop)."})

Tab:AddParagraph({"Aviso", "Tudo que tem ACIMA (Burst Eardrums / Audio ID) e um truque: usa o som de arma do jogo, por isso e so visual/rapido, uns 3 segundos pra quem esta no servidor e depois so voce continua ouvindo."})

Tab:AddSection({"PREMIUM"})

Tab:AddParagraph({"Boombox Oficial", "Toca musica de verdade e continua pro servidor inteiro, pelo Boombox do proprio Brookhaven. Pesquisei antes de mexer: isso exige o Gamepass de Musica do jogo e estar com um carro, casa ou boombox equipado - e assim que o proprio Brookhaven funciona, o script nao contorna essa exigencia."})

local boomboxAudioID
Tab:AddTextBox({
    Name = "Audio ID (Boombox)",
    PlaceholderText = "coloca o id da musica aqui",
    Callback = function(value)
        boomboxAudioID = tonumber(value)
    end
})

-- Procura o remote do Boombox em TODO o ReplicatedStorage (nao so em RE) e
-- tambem dentro das ferramentas que voce esta segurando.
local function findMusicRemotes()
    local found = {}
    local function scan(root)
        if not root then return end
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
                local n = d.Name:lower()
                if n:find("boom") or n:find("music") or n:find("song") or n:find("radio") then
                    table.insert(found, d)
                end
            end
        end
    end
    scan(game:GetService("ReplicatedStorage"))
    local lp = game:GetService("Players").LocalPlayer
    scan(lp.Character)
    scan(lp:FindFirstChild("Backpack"))
    return found
end

Tab:AddButton({"Listar remotes de musica", function()
    local list = findMusicRemotes()
    if #list == 0 then
        F1L.notify("Boombox", "Nenhum remote de musica encontrado. Pelas fontes que achei, o Brookhaven removeu o campo de ID customizado e agora so toca a biblioteca propria (pass Music Unlocked).", 9)
        return
    end
    local names = {}
    for _, r in ipairs(list) do table.insert(names, r.Name) end
    F1L.notify("Boombox", "Encontrados: " .. table.concat(names, ", "), 9)
end})

-- Usa o Boombox ORIGINAL do Brookhaven (remote 1BoomBox), o mesmo das musicas la embaixo.
Tab:AddButton({"Tocar no Boombox", function()
    if not boomboxAudioID then
        F1L.notify("Boombox", "Digite um ID de audio valido primeiro.", 4)
        return
    end
    F1L.tocarMusica(boomboxAudioID)
end})

-- ==========================================================
-- MUSICAS (Boombox ORIGINAL do Brookhaven)
-- Mesmo metodo do "Audio ALL" do hub2: pede a ferramenta "Boombox" pelo
-- remote de ferramentas, equipa e manda o ID pelo remote 1BoomBox.
-- NAO usa o Boombox FE (aquele nao e o original do jogo).
-- Tudo dentro de do-block pra nao estourar o limite de locals do arquivo.
-- ==========================================================
do
    local RSv = game:GetService("ReplicatedStorage")
    local LPv = game:GetService("Players").LocalPlayer

    local function findBoombox()
        local c = LPv.Character
        local bp = LPv:FindFirstChild("Backpack")
        return (c and c:FindFirstChild("Boombox")) or (bp and bp:FindFirstChild("Boombox"))
    end

    local function callRemote(r, ...)
        local a = table.pack(...)
        return pcall(function()
            if r:IsA("RemoteFunction") then r:InvokeServer(table.unpack(a, 1, a.n))
            else r:FireServer(table.unpack(a, 1, a.n)) end
        end)
    end

    -- tocarMusica("123") toca pra todo mundo; tocarMusica("") para a musica
    local busy = false
    local function tocarMusica(rawId)
        local re = RSv:FindFirstChild("RE")

        if rawId == nil or tostring(rawId) == "" then
            -- parar: guarda o Boombox e limpa as ferramentas (a musica sai junto)
            local bb = findBoombox()
            local hum = LPv.Character and LPv.Character:FindFirstChildOfClass("Humanoid")
            if hum then pcall(function() hum:UnequipTools() end) end
            local clr = re and re:FindFirstChild("1Clea1rTool1s")
            if clr then callRemote(clr, "ClearAllTools") end
            F1L.notify("Boombox", bb and "Musica parada." or "Nenhum Boombox na mao.", 3)
            return
        end

        local id = tonumber(tostring(rawId):match("%d+") or "")
        if not id then F1L.notify("Boombox", "ID invalido.", 3) return end
        if busy then return end
        busy = true
        task.spawn(function()
            local bb = findBoombox()
            if not bb then
                local toolRemote = re and (re:FindFirstChild("1Too1l") or re:FindFirstChild("1Tool"))
                if toolRemote then callRemote(toolRemote, "PickingTools", "Boombox") end
                local t0 = os.clock()
                while not bb and os.clock() - t0 < 3 do
                    task.wait(0.1)
                    bb = findBoombox()
                end
            end
            local ch = LPv.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            if bb and hum and bb.Parent ~= ch then
                pcall(function() hum:EquipTool(bb) end)
                task.wait(0.35)
            end
            local ok, err = pcall(function()
                local bx = re and re:FindFirstChild("1BoomBox")
                if not bx then error("Remote 1BoomBox nao encontrada.") end
                if bx:IsA("RemoteFunction") then bx:InvokeServer(id) else bx:FireServer(id) end
            end)
            F1L.notify("Boombox", ok and "Musica enviada ao Boombox." or ("Erro: " .. tostring(err)), 4)
            busy = false
        end)
    end
    F1L.tocarMusica = tocarMusica

    Tab:AddSection({"Musicas (Boombox original)"})

    -- cria um dropdown a partir de { chave = { {name=, id=}, ... } }
    local function createMusicDropdown(title, categories, defaultOption)
        local musicNames, categoryMap = {}, {}
        for _, list in pairs(categories) do
            for _, e in ipairs(list) do
                if e.name and e.name ~= "" and e.id and e.id ~= "" then
                    local nm, n = e.name, 1
                    while categoryMap[nm] do n = n + 1 nm = e.name .. " (" .. n .. ")" end
                    categoryMap[nm] = { id = e.id }
                    table.insert(musicNames, nm)
                end
            end
        end

        local function playMusic(soundId)
            tocarMusica(tostring(soundId)) -- toca pelo Boombox original
        end

        Tab:AddDropdown({
            Name = title,
            Description = "all",
            Default = "",
            Multi = false,
            Options = musicNames,
            Callback = function(selectedSound)
                if selectedSound and categoryMap[selectedSound] then
                    local soundId = categoryMap[selectedSound].id
                    if soundId and soundId ~= "" and soundId ~= "4354908569" then
                        playMusic(soundId)
                    end
                end
            end
        })
    end

    -- Dropdown "Forró"
    createMusicDropdown("Forró", {
        ["forro"] = {
            {name = "forró ja cansou", id = "74812784884330"},
            {name = "lenbro ate hoje", id = "71531533552899"},
            {name = "escolha certa", id = "107088620814881"},
            {name = "forró da rezenha", id = "120973520531216"},
            {name = "forró dudu", id = "74404168179733"},
            {name = "forró sao joao", id = "106364874935196"},
            {name = "forró engraçado paia", id = "76524290482399"},
            {name = "100% forro vaquejada", id = "92295159623916"},

            {name = "PASTOR MIRIM E A LÍNGUA DOS ANJOS", id = "71153532555470"},
            {name = "PARA NÃO ESQUECER QUEM SOMOS", id = "88937498361674"},
            {name = "Uno zero", id = "112959083808887"},
            {name = "Iate do neymar", id = "135738534706063"},
            {name = "Batidao na aldeia", id = "79953696595578"},
        }
    }, "Option 1")

    -- Dropdown "Músicas e Memes Aleatório"
    createMusicDropdown("Músicas e Memes Aleatório", {
        ["forro"] = {
            {name = "ANXIETY (Amapiano Re-fix)", id = "101483901475189"},
            {name = "Meu corpo, minhas regras", id = "127587901595282"},
            {name = "$$$$gg$$$$gg", id = "137471775091253"},
            {name = "Megalovania but its only the melodies", id = "104500091160463"},
            {name = "androphono strikes back", id = "78312089943968"},
            {name = "Bamm Bamm", id = "128730685516895"},
            {name = "chupa cabra", id = "132890273173295"},
            {name = "longe de mais", id = "124478512057763"},
            {name = "Garoto de Copacabana", id = "135648634110254"},
            {name = "CELL!", id = "117634275895085"},
            {name = "Boa vibe em Ubatuba", id = "139059061493558"},
            {name = "SLIP AWAY", id = "126152928520174"},
            {name = "Alone in Motion", id = "122379348696948"},
            {name = "Fade Away", id = "81002139735874"},
            {name = "Wounds & Wishes", id = "109347979566607"},
            {name = "Ascensão do Monarca", id = "101864243033211"},
            {name = "carro do ovo", id = "3148329638"},
            {name = "ingles bus (fling ou kill bus)", id = "123268013026823"},
            {name = "MIKU MIKU HATSUNE", id = "112783541496955"},
            {name = "Five Nights at Freddy's", id = "110733765539890"},
            {name = "Rat Dance", id = "133496635668044"},
            {name = "Escalando a Seleção Brasileira para a Copa", id = "116546457407236"},
        }
    }, "Option 1")

    -- Dropdown "Funk"
    createMusicDropdown("Funk", {
        ["Funk"] = {
            {name = "sua mulher funk", id = "90844637105538"},
            {name = "fuga na viatura", id = "131891110268352"},
            {name = "funkphonk fumando verde", id = "112143944982807"},
            {name = "cauma xmara", id = "95664293972405"},
            {name = "que que sharke", id = "129546408528391"},
            {name = "Il Cacto Hipopotamo FUNK", id = "104491656009142"},
            {name = "Espressora Signora FUNK", id = "123394392737234"},
            {name = "trippi troop funk", id = "73049389767013"},
            {name = "bombini funkphonk", id = "88814770244609"},
            {name = "pre treino", id = "136869502216760"},
            {name = "CVRL", id = "124244582950595"},
            {name = "batida Brega Violino (Beat Brega Funk)", id = "99399643204701"},
            {name = "Dança do Canguru (Pke Gaz1nh)", id = "86876136192157"},
            {name = "espere 30segundos!! Ondas sonoras", id = "127757321382838"},
            {name = "MONTAGEM ARABIANA (Pke Gaz1nh)", id = "78076624091098"},
            {name = "Manda o papo (NGI)", id = "132642647937688"},
            {name = "Viver bem", id = "82805460494325"},
            {name = "Faixa estronda", id = "121187736532042"},
            {name = "Ritmo Pixelado", id = "93928823862203"},
            {name = "Viagem Sonora", id = "79349174602261"},
            {name = "Melodia Virtual", id = "139147474886402"},
            {name = "Melodia Serena", id = "97011217688307"},
            {name = "SENTA", id = "124085422276732"},
            {name = "TUNG TUNG TUNG TUNG SAHUR PHONK BRASILEIRO", id = "120353876640055"},
            {name = "crazy-lol", id = "106958630419629"},
            {name = "V7", id = "80348640826643"},
            {name = "UIUAH", id = "82894376737849"},
            {name = "meta ritmo", id = "110091098283354"},
            {name = "CAPPUCCINO ASSASSINO (SPEDUP)", id = "132733033157915"},
            {name = "haha (NGI)", id = "122114766584918"},
            {name = "DO PO", id = "114207745067816"},
        }
    }, "Option 1")

    -- Dropdown "Phonk"
    createMusicDropdown("Phonk", {
        ["phonk"] = {
            {name = "wyles", id = "85385155970460"},
            {name = "phonk kawai", id = "91502410121438"},
            {name = "querendo da a bucet@", id = "72720721570850"},
            {name = "vem no pocpoc", id = "102333419023382"},
            {name = "tatiu wim", id = "122871512353520"},
            {name = "novinha sapeca", id = "111668097052966"},
            {name = "novinha representa", id = "93786060174790"},
            {name = "phonk1", id = "77501611905348"},
            {name = "phonk2", id = "126887144190812"},
            {name = "phonk osadia", id = "88033569921555"},
            {name = "phonk sarra", id = "132436320685732"},
            {name = "relaionamento sem crush", id = "105832154444494"},
            {name = "phonk3", id = "90323407842935"},
            {name = "novinha dançapanpa", id = "132245626038510"},
            {name = "phonk sexoagreçivo", id = "111995323199676"},
            {name = "phonk4", id = "115016589376700"},
            {name = "phonk5", id = "118740708757685"},
            {name = "phonk6", id = "139435437308948"},
            {name = "phonk chapaquente", id = "109189438638906"},
            {name = "phonk rajada", id = "105126065014034"},
            {name = "rede globo", id = "138487820505005"},
            {name = "phonk indiano", id = "87968531262747"},
            {name = "vapo do vapo", id = "106317184644394"},
            {name = "tutatatutata", id = "112068892721408"},
            {name = "phonk slower", id = "122852029094656"},
            {name = "phonk9", id = "91760524161503"},
            {name = "phonk10", id = "73140398421340"},
            {name = "phonk11", id = "137962454483542"},
            {name = "phonk12", id = "84733736048142"},
            {name = "phonk13", id = "106322173003761"},
            {name = "phonk14", id = "94604796823780"},
            {name = "phonk15", id = "118063577904953"},
            {name = "phonk16", id = "115567432786512"},
            {name = "phonk toq", id = "71304501822029"},
            {name = "phonk hey", id = "132218979961283"},
            {name = "phonk17", id = "102708912256857"},
            {name = "phonk18", id = "140642559093189"},
            {name = "phonk neve", id = "13530439660"},
            {name = "phonk19", id = "87863924786534"},
            {name = "phonk20", id = "133135085604736"},
            {name = "phonk lento", id = "97258811783169"},
            {name = "phonk21", id = "92308400487695"},
            {name = "tipo wym", id = "88064647826500"},
            {name = "estouradassa1", id = "92175624643620"},
            {name = "estouradassa2", id = "108099943758978"},
            {name = "Naaaaa", id = "109784877184952"},
            {name = "trem", id = "114608169341947"},
            {name = "eoropa", id = "111346133543699"},
            {name = "atimosphekika", id = "77857496821844"},
            {name = "phonk ALL THE TIME", id = "123809083385992"},
            {name = "Lifelong Memory", id = "81929101024622"},
            {name = "Automotivo Blondie (Pke Gaz1nh)", id = "74564219749776"},
            {name = "สวัสดีคนไทย v2", id = "118225359190317"},
            {name = "MTG TU VAI SENTAR (Pke Gaz1nh)", id = "115317874112657"},
            {name = "SARRA FUNK", id = "96249826607044"},
            {name = "Catuquanvan", id = "88038595663211"},
            {name = "F-D-1 (slowed)", id = "124958445624871"},
            {name = "Sucessagem", id = "88551699463723"},
            {name = "ILOVE phonksla", id = "82148953715595"},
            {name = "SPEED SLIDE", id = "118959437310311"},
            {name = "TOMA FUNK PHONK", id = "126291069838831"},
            {name = "PASSO BEM SOLTO X NEW JAZZ", id = "122706595087279"},
            {name = "MONTAGEM BIONICA DIAMANTE", id = "122338822665007"},
            {name = "BALA SELVAGEM!", id = "96180057167470"},
            {name = "Luz <3", id = "74281337525581"},
            {name = "COMO TU", id = "86928685812280"},
            {name = "MONTAGEM SOLAR TROPICANO (SPEED UP)", id = "116461681407294"},
            {name = "MONTAGEM SOLAR TROPICANO (SLOWED)", id = "109308273341422"},
            {name = "YO DE TI", id = "125181345407169"},
            {name = "Beauty, (Phonk), Super sped up", id = "71123357599630"},
            {name = "MONTAGEM BOOMBOX DO MALA FUNK", id = "86537505028256"},
            {name = "BRAZIL DO FUNK", id = "133498554139200"},
            {name = "BRR BRR PATAPIM FUNK", id = "117170901476451"},
            {name = "MONTAGEM TERRA BELA FUNK", id = "134770548505933"},
            {name = "FUNK DO RAVE 1.0", id = "137135395010424"},

            {name = " Portao Funk", id = "70900514961735"},
            {name = " Espaço Funk", id = "110519906029322"},
            {name = " FUTABA", id = "91834632690710"},
            {name = " Melódica Explosão De Melodia", id = "98371771055411"},
            {name = " RASGO", id = "98267810117949"},
            {name = " HIPNOTIZA", id = "117668905142866"},
            {name = "CRISTAL NOTURNO", id = "103695219371872"},
            {name = " SKY HIGH", id = "123517126955383"},
            {name = "MIKU top", id = "102771149931910"},
            {name = " ACABU SO FUNK", id = "127870227978818"},
            {name = "CREATIFE FUNK", id = "130525387712209"},
            {name = "GOTH FUNK", id = "97662362226511"},
            {name = "PORTUGESE FUNK", id = "125858109122379"},
            {name = "SUBURBANA", id = "139825057894568"},
            {name = "ESPERA LA NOCHE FUNK", id = "139768056738146"},
            {name = "SIN PERMISO FUNK", id = "92572896648274"},
            {name = "MONTAGEM DACE RAT", id = "98711199754623"},
            {name = " LOVELY FUNK", id = "130633105268814"},
            {name = "STORYMODECOOL", id = "87115976125426"},
            {name = "BLACK COFFEE FUNK", id = "82705137378395"},
            {name = "KOBALT", id = "79381341943021"},
            {name = " andante bacterial", id = "105882833374061"},
            {name = "ANGEL Speed Up", id = "139593870988593"},
            {name = "LUTA ÉPICA", id = "73966367524216"},
            {name = "MALDITA", id = "133814632960968"},
            {name = "DA ZONA NTJ VERSON", id = "105770593501071"},
            {name = "HIPNOTIZA", id = "132015050363205"},
            {name = "MIDZUKI speed up", id = "129151948619922"},

            {name = "movimenta funk", id = "114994598691121"},
            {name = "CRISTAL", id = "103445348511856"},
            {name = "Letero funkphonk", id = "99409598156364"},
        }
    }, "Option 1")

    Tab:AddButton({
        Name = "Stop",
        Description = "ALL music",
        Callback = function()
            tocarMusica("")
        end
    })

    -- o botao "Tocar no Boombox" la de cima usa o mesmo Boombox original
    F1L.boomboxPlayById = function(id) tocarMusica(id) end
end


local Tab = Window:MakeTab({"Lag Server", "server-crash"})


-- Shutdown Custom Section
local Section = Tab:AddSection({
    Name = "Custom Shutdown"
})

-- Shutdown Server Button
Tab:AddButton({
    Name = "Shutdown Server",
    Callback = function()
        for m = 1, 495 do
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
        local oldcf = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -475, 999999999.414)
        local rootpart = game.Players.LocalPlayer.Character.HumanoidRootPart
        repeat wait() until rootpart.Parent == nil
        repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = oldcf
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Dupe Script",
            Text = "Shutdown Complete, Now It Will Shut Down",
            Button1 = "Ok",
            Duration = 5
        })
        wait()
        for _, ergeg in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
            if ergeg.Name == "FireHose" then
                ergeg.Parent = game.Players.LocalPlayer.Character
            end
        end
        wait(0.2)
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Dupe Script",
            Text = "Starting duplication, be patient",
            Button1 = "Ok",
            Duration = 5
        })
        wait(0.5)
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(9999, -475, 9999)
    end
})

-- Shutdown Server (Internet Error) Button
Tab:AddButton({
    Name = "Shutdown Server (Internet Error)",
    Callback = function()
        for m = 1, 535 do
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
        local oldcf = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(999999999.414, -475, 999999999.414)
        local rootpart = game.Players.LocalPlayer.Character.HumanoidRootPart
        repeat wait() until rootpart.Parent == nil
        repeat wait() until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = oldcf
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Dupe Script",
            Text = "Shutdown Complete, Now It Will Shut Down",
            Button1 = "Ok",
            Duration = 5
        })
        wait()
        for _, ergeg in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
            if ergeg.Name == "FireHose" then
                ergeg.Parent = game.Players.LocalPlayer.Character
            end
        end
        wait(0.2)
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Dupe Script",
            Text = "Starting duplication, be patient",
            Button1 = "Ok",
            Duration = 5
        })
        wait(0.5)
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(9999, -475, 9999)
    end
})

-- Shutdown Server (Timeout Error) Button
Tab:AddButton({
    Name = "Shutdown Server (Connection Timeout Error)",
    Callback = function()
        for m = 1, 635 do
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
        local oldcf = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = oldcf
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Dupe Script",
            Text = "Shutdown Complete, Now It Will Shut Down",
            Button1 = "Ok",
            Duration = 5
        })
        wait()
        for _, ergeg in pairs(game.Players.LocalPlayer.Backpack:GetChildren()) do
            if ergeg.Name == "FireHose" then
                ergeg.Parent = game.Players.LocalPlayer.Character
            end
        end
        wait(0.2)
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Dupe Script",
            Text = "Starting duplication, be patient",
            Button1 = "Ok",
            Duration = 5
        })
        wait(0.5)
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(9999, -475, 9999)
    end
})

-- Lag Laptop Section
local Section = Tab:AddSection({
    Name = "Lag with Laptop"
})

-- Toggle State for Lag Laptop
local toggles = { LagLaptop = false }

-- Function to Simulate Normal Click
local function clickNormally(object)
    local clickDetector = object:FindFirstChildWhichIsA("ClickDetector")
    if clickDetector then
        fireclickdetector(clickDetector)
    end
end

-- Function to Lag Game with Laptop
local function lagGameWithLaptop(laptopPath, maxTeleports)
    if laptopPath then
        local teleportCount = 0
        while teleportCount < maxTeleports and toggles.LagLaptop do
            game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = laptopPath.CFrame
            clickNormally(laptopPath)
            teleportCount = teleportCount + 1
            wait(0.0001)
        end
    else
        warn("Laptop not found.")
    end
end

-- Lag Laptop Toggle
Tab:AddToggle({
    Name = "Lag with Laptop",
    Default = false,
    Callback = function(state)
        toggles.LagLaptop = state
        if state then
            local laptopPath = workspace:FindFirstChild("WorkspaceCom"):FindFirstChild("001_GiveTools"):FindFirstChild("Laptop")
            if laptopPath then
                spawn(function()
                    lagGameWithLaptop(laptopPath, 999999999)
                end)
            else
                warn("Laptop not found.")
            end
        else
            print("Lag with Laptop deactivated.")
        end
    end
})

-- Lag Laptop Paragraph
Tab:AddParagraph({
    "Lag Information",
    "The lag effect starts after 35 seconds"
})

-- Lag Phone Section
local Section = Tab:AddSection({
    Name = "Lag with Phone"
})

-- Toggle State for Lag Phone
toggles.LagPhone = false

-- Function to Lag Game with Phone
local function lagGameWithPhone(phonePath, maxTeleports)
    if phonePath then
        local teleportCount = 0
        while teleportCount < maxTeleports and toggles.LagPhone do
            game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = phonePath.CFrame
            clickNormally(phonePath)
            teleportCount = teleportCount + 1
            wait(0.01)
        end
    else
        warn("Phone not found.")
    end
end

-- Lag Phone Toggle
Tab:AddToggle({
    Name = "Lag with Phone",
    Default = false,
    Callback = function(state)
        toggles.LagPhone = state
        if state then
            local phonePath = workspace:FindFirstChild("WorkspaceCom"):FindFirstChild("001_CommercialStores"):FindFirstChild("CommercialStorage1"):FindFirstChild("Store"):FindFirstChild("Tools"):FindFirstChild("Iphone")
            if phonePath then
                spawn(function()
                    lagGameWithPhone(phonePath, 999999)
                end)
            else
                warn("Phone not found.")
            end
        else
            print("Lag with Phone deactivated.")
        end
    end
})

-- Lag Phone Paragraph
Tab:AddParagraph({
    "Lag Information",
    "The script starts to cause lag after 35 seconds"
})

local Section = Tab:AddSection({
    Name = "Lag with Bomb"
})


local BombActive = false

Tab:AddToggle({
    Name = "Lag with Bomb",
    Default = false,
    Callback = function(Value)
        if Value then
            BombActive = true

            local Player = game.Players.LocalPlayer
            local Character = Player.Character or Player.CharacterAdded:Wait()
            local RootPart = Character:WaitForChild("HumanoidRootPart")
            local WorkspaceService = game:GetService("Workspace")
            local ReplicatedStorage = game:GetService("ReplicatedStorage")
            local Bomb = WorkspaceService:WaitForChild("WorkspaceCom"):WaitForChild("001_CriminalWeapons"):WaitForChild("GiveTools"):WaitForChild("Bomb")

            task.spawn(function()
                while BombActive do
                    if Bomb and RootPart then
                        RootPart.CFrame = Bomb.CFrame
                        fireclickdetector(Bomb.ClickDetector) -- Triggers the bomb's ClickDetector
                        task.wait(0.00001) -- Minimum delay to avoid crashes
                    else
                        task.wait(0.0001) 
                    end
                end
            end)

            task.spawn(function()
                while BombActive do
                    if Bomb and RootPart then
                        local VirtualInputManager = game:GetService("VirtualInputManager")
                        VirtualInputManager:SendMouseButtonEvent(500, 500, 0, true, game, 0) 
                        task.wait(1.5)
                        VirtualInputManager:SendMouseButtonEvent(500, 500, 0, false, game, 0) 

                        -- Executes the FireServer with the player's name
                        local args = {
                            [1] = "Bomb" .. Player.Name -- Uses the current player's name
                        }
                        ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Blo1wBomb1sServe1r"):FireServer(unpack(args))
                    end
                    task.wait(1.5) -- 1-second interval for click and FireServer
                end
            end)
        else
            -- Deactivating the functionality
            BombActive = false
        end
    end
})

Tab:AddParagraph({
    "Lag Information",
    "The script starts to cause lag after 35 seconds"
})


local UniversalTab = Window:MakeTab({"Scripts Universais", "layers"})

-- Seção para Scripts Universais
Section = UniversalTab:AddSection({
    Name = "Scripts Universais"
})

-- Hubs de Brookhaven (cada botao carrega o script e avisa se der erro)
do
local function runHub(name, url, noCache)
    F1L.notify(name, "Carregando...", 3)
    task.spawn(function()
        local ok, err = pcall(function()
            local src
            if noCache then src = game:HttpGet(url, true) else src = game:HttpGet(url) end
            loadstring(src)()
        end)
        if not ok then
            F1L.notify(name, "Erro ao carregar: " .. tostring(err), 6)
        end
    end)
end

UniversalTab:AddButton({
    Name = "KitK4t Hub",
    Callback = function()
        runHub("KitK4t Hub", "https://raw.githubusercontent.com/Slayerzxz/KitBrook/refs/heads/main/KitK4tHub.lua")
    end
})

UniversalTab:AddButton({
    Name = "Cartola Hub",
    Callback = function()
        runHub("Cartola Hub", "https://raw.githubusercontent.com/Davi999z/Cartola-Hub/refs/heads/main/Brookhaven", true)
    end
})

UniversalTab:AddButton({
    Name = "Dark Hub",
    Callback = function()
        runHub("Dark Hub", "https://raw.githubusercontent.com/Slayerzxz/DarkBrook/refs/heads/main/brookhaven.lua")
    end
})

UniversalTab:AddButton({
    Name = "Night Hub",
    Callback = function()
        runHub("Night Hub", "https://raw.githubusercontent.com/ShadowXxx666/Nighthublua/refs/heads/main/Brookhaven")
    end
})
end

--==================================================================--
-- ABA: PROTECAO
--==================================================================--
end
do
    local Players          = game:GetService("Players")
    local RunService       = game:GetService("RunService")
    local CoreGui          = game:GetService("CoreGui")
    local VirtualUser      = game:GetService("VirtualUser")
    local StarterGui       = game:GetService("StarterGui")
    local LP               = Players.LocalPlayer
    local HUB_NAME         = "Fantasma1l Hub"

    local function notify(t, m, d)
        F1L.notify(t, m, d or 4)
    end

    local TabProt = Window:MakeTab({"Protecao", "shield-check"})
    local Lighting = game:GetService("Lighting")
    local LocalPlayer = Players.LocalPlayer
    local function getHRP()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    -- PROTECAO
    local SoundService = game:GetService("SoundService")
    local PROT = { antiSit = false, antiFling = false, antiLag = false,
        antiCollide = false, antiAudio = false, antiVoid = false, antiHack = false, conns = {} }

    local function clearConns(key)
        local list = PROT.conns[key]
        if list then for _, c in ipairs(list) do pcall(function() c:Disconnect() end) end end
        PROT.conns[key] = {}
    end
    local function addConn(key, conn)
        PROT.conns[key] = PROT.conns[key] or {}
        table.insert(PROT.conns[key], conn)
    end

    -- ── Anti-Colisao (base do Anti-Fling) ─────────────────────
    -- desliga a colisao dos outros jogadores so no SEU cliente
    local noCollideOrig = setmetatable({}, { __mode = "k" })
    local collideOn = false
    local function startCollide()
        if collideOn then return end
        collideOn = true
        addConn("collide", RunService.Stepped:Connect(function()
            for _, pl in ipairs(Players:GetPlayers()) do
                local ch = pl ~= LocalPlayer and pl.Character
                if ch then
                    for _, p in ipairs(ch:GetDescendants()) do
                        if p:IsA("BasePart") and p.CanCollide then
                            noCollideOrig[p] = true
                            p.CanCollide = false
                        end
                    end
                end
            end
        end))
    end
    local function stopCollide()
        clearConns("collide")
        collideOn = false
        for part in pairs(noCollideOrig) do
            pcall(function() part.CanCollide = true end)
            noCollideOrig[part] = nil
        end
    end
    local function refreshCollide()
        if PROT.antiCollide or PROT.antiFling then startCollide() else stopCollide() end
    end

    -- ── Anti-Audio All (so o seu audio) ───────────────────────
    local audioOrig = setmetatable({}, { __mode = "k" })
    local function isMine(s)
        local ch = LocalPlayer.Character
        return ch ~= nil and s:IsDescendantOf(ch)
    end
    local function muteSound(s)
        if not s:IsA("Sound") or isMine(s) then return end
        if audioOrig[s] == nil then audioOrig[s] = s.Volume end
        if s.Volume ~= 0 then s.Volume = 0 end
        addConn("audio", s:GetPropertyChangedSignal("Volume"):Connect(function()
            if PROT.antiAudio and s.Volume ~= 0 and not isMine(s) then
                audioOrig[s] = s.Volume
                s.Volume = 0
            end
        end))
    end
    local function startAudio()
        clearConns("audio")
        local function scan(root)
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("Sound") then muteSound(d) end
            end
        end
        scan(workspace) scan(SoundService)
        local function onAdded(d) if PROT.antiAudio and d:IsA("Sound") then muteSound(d) end end
        addConn("audio", workspace.DescendantAdded:Connect(onAdded))
        addConn("audio", SoundService.DescendantAdded:Connect(onAdded))
        -- ao respawnar, devolve o volume dos sons do seu proprio personagem
        addConn("audio", LocalPlayer.CharacterAdded:Connect(function(ch)
            task.wait(1)
            for _, d in ipairs(ch:GetDescendants()) do
                if d:IsA("Sound") and audioOrig[d] then
                    d.Volume = audioOrig[d] audioOrig[d] = nil
                end
            end
        end))
    end
    local function stopAudio()
        clearConns("audio")
        for s, vol in pairs(audioOrig) do
            pcall(function() s.Volume = vol end)
            audioOrig[s] = nil
        end
    end

    -- ── Anti-Void ─────────────────────────────────────────────
    local function startVoid()
        clearConns("void")
        local lastSafe = nil
        addConn("void", LocalPlayer.CharacterAdded:Connect(function() lastSafe = nil end))
        addConn("void", RunService.Heartbeat:Connect(function()
            if not PROT.antiVoid then return end
            local hrp = getHRP()
            local ch = LocalPlayer.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            if not hrp or not hum or hum.Health <= 0 then return end
            local pos = hrp.Position
            local voidY = workspace.FallenPartsDestroyHeight
            local voidOk = (voidY == voidY) -- evita NaN
            if hum.FloorMaterial ~= Enum.Material.Air and pos.Y > (voidOk and voidY or -500) + 120 then
                lastSafe = hrp.CFrame
            end
            local belowVoid = voidOk and pos.Y < voidY + 80
            local deepFall  = lastSafe and pos.Y < lastSafe.Position.Y - 450
            if lastSafe and (belowVoid or deepFall) then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.CFrame = lastSafe + Vector3.new(0, 4, 0)
            end
        end))
    end

    -- ── Anti-Hack (efeitos indesejados no seu personagem) ─────
    local MOVERS = { BodyVelocity = true, BodyGyro = true, BodyPosition = true, BodyAngularVelocity = true,
        BodyThrust = true, BodyForce = true, RocketPropulsion = true, VectorForce = true, LinearVelocity = true,
        AngularVelocity = true, AlignPosition = true, AlignOrientation = true, Torque = true }
    local function startHack()
        clearConns("hack")
        local t = { anchored = 0, stand = 0, speed = 0, jump = 0 }
        local base = { WalkSpeed = 16, JumpPower = 50, JumpHeight = 7.2 }
        local function watchChar(ch)
            addConn("hack", ch.DescendantAdded:Connect(function(o)
                if PROT.antiHack and MOVERS[o.ClassName] then
                    task.defer(function() pcall(function() o:Destroy() end) end)
                end
            end))
        end
        if LocalPlayer.Character then watchChar(LocalPlayer.Character) end
        addConn("hack", LocalPlayer.CharacterAdded:Connect(watchChar))
        addConn("hack", RunService.Heartbeat:Connect(function(dt)
            if not PROT.antiHack then return end
            local ch = LocalPlayer.Character
            local hrp = getHRP()
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            if not hrp or not hum or hum.Health <= 0 then return end
            -- congelado (Anchored) por mais de 1s
            if hrp.Anchored then t.anchored = t.anchored + dt else t.anchored = 0 end
            if t.anchored > 1 then hrp.Anchored = false t.anchored = 0 end
            -- PlatformStand travado por mais de 1.5s
            if hum.PlatformStand then t.stand = t.stand + dt else t.stand = 0 end
            if t.stand > 1.5 then hum.PlatformStand = false t.stand = 0 end
            -- velocidade zerada por mais de 1.5s
            if hum.WalkSpeed > 0 then base.WalkSpeed = hum.WalkSpeed t.speed = 0
            else t.speed = t.speed + dt end
            if t.speed > 1.5 then hum.WalkSpeed = base.WalkSpeed t.speed = 0 end
            -- pulo zerado por mais de 1.5s
            local jp = hum.UseJumpPower and "JumpPower" or "JumpHeight"
            if hum[jp] > 0 then base[jp] = hum[jp] t.jump = 0
            else t.jump = t.jump + dt end
            if t.jump > 1.5 then hum[jp] = base[jp] t.jump = 0 end
        end))
    end

    -- ── UI ────────────────────────────────────────────────────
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
        clearConns("sit")
        if not v then return end
        addConn("sit", RunService.Heartbeat:Connect(function()
            if not PROT.antiSit or F1L.sitPaused then return end
            local character = LocalPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Sit then
                humanoid.Sit = false
                humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
        end))
    end })

    TabProt:AddSection({ "Anti-Colisao" })
    TabProt:AddToggle({ Name = "Ativar Anti-Colisao", Default = false, Callback = function(v)
        PROT.antiCollide = v
        refreshCollide()
        notify("Anti-Colisao", v and "Ativado: ninguem te empurra mais." or "Desativado.")
    end })

    TabProt:AddSection({ "Anti-Audio All" })
    TabProt:AddToggle({ Name = "Ativar Anti-Audio All (so o seu audio)", Default = false, Callback = function(v)
        PROT.antiAudio = v
        if v then
            startAudio()
            notify("Anti-Audio","Ativado: so o seu audio e ouvido.")
        else
            stopAudio()
            notify("Anti-Audio","Desativado.")
        end
    end })

    TabProt:AddSection({ "Anti-Void" })
    TabProt:AddToggle({ Name = "Ativar Anti-Void", Default = false, Callback = function(v)
        PROT.antiVoid = v
        if v then
            startVoid()
            notify("Anti-Void","Ativado: voce volta ao ultimo local seguro.")
        else
            clearConns("void")
            notify("Anti-Void","Desativado.")
        end
    end })

    TabProt:AddSection({ "Anti-Fling" })
    TabProt:AddToggle({ Name = "Ativar Anti-Fling (usa Anti-Colisao)", Default = false, Callback = function(v)
        PROT.antiFling = v
        clearConns("fling")
        refreshCollide()
        if not v then return end
        addConn("fling", RunService.Heartbeat:Connect(function()
            if not PROT.antiFling then return end
            local hrp = getHRP()
            if not hrp then return end
            local velocity = hrp.AssemblyLinearVelocity
            if velocity.Magnitude > 500 or velocity.Y < -300 or velocity.Y > 500
                or hrp.AssemblyAngularVelocity.Magnitude > 200 then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end
        end))
    end })

    TabProt:AddSection({ "Anti-Hack" })
    TabProt:AddToggle({ Name = "Ativar Anti-Hack", Default = false, Callback = function(v)
        PROT.antiHack = v
        if v then
            startHack()
            notify("Anti-Hack","Ativado.")
        else
            clearConns("hack")
            notify("Anti-Hack","Desativado.")
        end
    end })

    TabProt:AddButton({ "Desativar Toda a Protecao", function()
        PROT.antiSit = false PROT.antiFling = false PROT.antiLag = false PROT.antiCollide = false
        PROT.antiAudio = false PROT.antiVoid = false PROT.antiHack = false
        for key in pairs(PROT.conns) do clearConns(key) end
        stopCollide() stopAudio()
        notify("Protecao","Toda a protecao foi desativada.")
    end })

    notify(HUB_NAME, "Aba Protecao carregada!", 4)
end

-- ==========================================================
-- ABA SETTINGS: muda a cor do FUNDO do hub (Dark / Azul / Verde / Roxo)
-- Em vez de depender do SetTheme da library (que nao repinta tudo e
-- era muito escuro pra notar), pintamos direto os fundos da janela.
-- ==========================================================
do
    local CoreGuiS = game:GetService("CoreGui")
    local PlayersS = game:GetService("Players")
    local SettingsTab = Window:MakeTab({"Settings", "settings"})
    SettingsTab:AddSection({ Name = "Cor do fundo do hub" })

    -- deep = tom mais escuro (barra lateral/bordas), light = tom mais claro (conteudo)
    local PALETTES = {
        Azul  = { deep = Color3.fromRGB(10, 26, 66), light = Color3.fromRGB(24, 58, 128) },
        Verde = { deep = Color3.fromRGB(8, 44, 24),  light = Color3.fromRGB(20, 92, 50)  },
        Roxo  = { deep = Color3.fromRGB(30, 12, 58), light = Color3.fromRGB(66, 30, 120) },
        -- degrades de duas cores (deep/light = cor A, deep2/light2 = cor B), com preto nas pontas
        ["Roxo e Azul"]       = { deep = Color3.fromRGB(34, 10, 74),  light = Color3.fromRGB(96, 38, 176),
                                  deep2 = Color3.fromRGB(8, 26, 84),  light2 = Color3.fromRGB(34, 96, 206) },
        ["Rosa e Roxo"]       = { deep = Color3.fromRGB(74, 10, 54),  light = Color3.fromRGB(190, 52, 142),
                                  deep2 = Color3.fromRGB(30, 10, 66), light2 = Color3.fromRGB(104, 44, 190) },
        ["Azul e Ciano"]      = { deep = Color3.fromRGB(8, 26, 78),   light = Color3.fromRGB(32, 82, 190),
                                  deep2 = Color3.fromRGB(4, 56, 80),  light2 = Color3.fromRGB(24, 172, 196) },
        ["Verde e Azul"]      = { deep = Color3.fromRGB(6, 52, 34),   light = Color3.fromRGB(26, 150, 98),
                                  deep2 = Color3.fromRGB(8, 28, 78),  light2 = Color3.fromRGB(34, 96, 190) },
        ["Vermelho e Preto"]  = { deep = Color3.fromRGB(52, 6, 12),   light = Color3.fromRGB(168, 24, 44),
                                  deep2 = Color3.fromRGB(6, 6, 8),    light2 = Color3.fromRGB(44, 44, 54) },
        ["Laranja e Vermelho"] = { deep = Color3.fromRGB(70, 30, 6),  light = Color3.fromRGB(196, 92, 20),
                                  deep2 = Color3.fromRGB(60, 8, 14),  light2 = Color3.fromRGB(180, 30, 46) },
    }

    local orig = setmetatable({}, { __mode = "k" }) -- instancia -> cores originais
    local hubGui, addedConn
    local current = "Dark"

    local function isNeutralDark(c)
        local _, s, v = c:ToHSV()
        return v < 0.42 and s < 0.45
    end
    local function mapColor(c, pal)
        local _, _, v = c:ToHSV()
        local t = math.clamp((v - 0.06) / 0.16, 0, 1)
        return pal.deep:Lerp(pal.light, t)
    end

    local BLACK = Color3.new(0, 0, 0)
    local function removeOwnGradient(d)
        local g = d:FindFirstChild("F1L_BG")
        if g then g:Destroy() end
    end

    local function paint(d, pal)
        pcall(function()
            if d:IsA("GuiObject") then
                if d.BackgroundTransparency < 1 or orig[d] then
                    local rec = orig[d] or {}
                    orig[d] = rec
                    if rec.bg == nil then rec.bg = d.BackgroundColor3 end
                    if pal then
                        if isNeutralDark(rec.bg) then
                            local hasOther = false
                            for _, ch in ipairs(d:GetChildren()) do
                                if ch:IsA("UIGradient") and ch.Name ~= "F1L_BG" then hasOther = true break end
                            end
                            if pal.deep2 and not hasOther then
                                -- degrade bonito: cor A -> cor B, escurecendo para preto nas pontas
                                local A = mapColor(rec.bg, pal)
                                local B = mapColor(rec.bg, { deep = pal.deep2, light = pal.light2 })
                                d.BackgroundColor3 = Color3.new(1, 1, 1)
                                local g = d:FindFirstChild("F1L_BG") or Instance.new("UIGradient")
                                g.Name = "F1L_BG"
                                g.Rotation = 35
                                g.Color = ColorSequence.new({
                                    ColorSequenceKeypoint.new(0,    A:Lerp(BLACK, 0.55)),
                                    ColorSequenceKeypoint.new(0.35, A),
                                    ColorSequenceKeypoint.new(0.70, B),
                                    ColorSequenceKeypoint.new(1,    B:Lerp(BLACK, 0.55)),
                                })
                                g.Parent = d
                            else
                                removeOwnGradient(d)
                                d.BackgroundColor3 = mapColor(rec.bg, pal)
                            end
                        end
                    else
                        removeOwnGradient(d)
                        d.BackgroundColor3 = rec.bg
                    end
                end
            elseif d:IsA("UIGradient") then
                if d.Name == "F1L_BG" then return end
                local rec = orig[d] or {}
                orig[d] = rec
                if rec.grad == nil then rec.grad = d.Color end
                if pal then
                    local kps, any = {}, false
                    for _, kp in ipairs(rec.grad.Keypoints) do
                        if isNeutralDark(kp.Value) then
                            any = true
                            table.insert(kps, ColorSequenceKeypoint.new(kp.Time, mapColor(kp.Value, pal)))
                        else
                            table.insert(kps, kp)
                        end
                    end
                    if any then d.Color = ColorSequence.new(kps) end
                else
                    d.Color = rec.grad
                end
            elseif d:IsA("UIStroke") then
                local rec = orig[d] or {}
                orig[d] = rec
                if rec.stroke == nil then rec.stroke = d.Color end
                if pal then
                    if isNeutralDark(rec.stroke) then d.Color = mapColor(rec.stroke, pal) end
                else
                    d.Color = rec.stroke
                end
            end
        end)
    end

    -- acha a ScreenGui da janela do hub (ignora notificacao e tela de carregamento)
    local function findHubGui()
        if hubGui and hubGui.Parent then return hubGui end
        local roots = {}
        pcall(function() if gethui then table.insert(roots, gethui()) end end)
        table.insert(roots, CoreGuiS)
        local pg = PlayersS.LocalPlayer and PlayersS.LocalPlayer:FindFirstChild("PlayerGui")
        if pg then table.insert(roots, pg) end
        for _, root in ipairs(roots) do
            local okK, kids = pcall(function() return root:GetChildren() end)
            if okK then
                for _, g in ipairs(kids) do
                    if g:IsA("ScreenGui") and g.Name ~= "F1L_Notify" and g.Name ~= "F1L_LoadingScreen" then
                        local okD, desc = pcall(function() return g:GetDescendants() end)
                        if okD then
                            for _, d in ipairs(desc) do
                                if d:IsA("TextLabel") and d.Text == "Fantasma1l Hub" then
                                    return g
                                end
                            end
                        end
                    end
                end
            end
        end
        return nil
    end

    local function applyBackground(choice)
        local gui = findHubGui()
        if not gui then return false end
        if gui ~= hubGui then
            hubGui = gui
            if addedConn then addedConn:Disconnect() end
            -- elementos criados depois (abas novas, popups) tambem recebem a cor
            addedConn = gui.DescendantAdded:Connect(function(d)
                task.defer(function()
                    if current ~= "Dark" then paint(d, PALETTES[current]) end
                end)
            end)
        end
        current = choice
        local pal = PALETTES[choice] -- nil no "Dark" = restaura as cores originais
        for _, d in ipairs(gui:GetDescendants()) do paint(d, pal) end
        return true
    end

    -- tema padrao: UM so valor pro dropdown E pra cor aplicada (antes o dropdown
    -- mostrava "Vermelho e Preto", o hub abria vermelho e, 2s depois, outro codigo
    -- trocava sozinho pra "Roxo e Azul" - por isso a cor aparecia errada)
    local DEFAULT_THEME = "Vermelho e Preto"

    SettingsTab:AddDropdown({
        Name = "Tema",
        Options = {"Roxo e Azul", "Rosa e Roxo", "Azul e Ciano", "Verde e Azul", "Vermelho e Preto", "Laranja e Vermelho", "Azul", "Verde", "Roxo", "Dark"},
        Default = DEFAULT_THEME,
        Callback = function(value)
            local ok, res = pcall(applyBackground, value)
            if ok and res then
                if value ~= "Dark" or hubGui then
                    F1L.notify("Settings", "Fundo: " .. tostring(value), 3)
                end
            elseif value ~= "Dark" then
                F1L.notify("Settings", "Nao achei a janela do hub pra trocar a cor.", 5)
                warn("Tema: " .. tostring(res))
            end
        end
    })

    -- o dropdown so chama o Callback quando o USUARIO troca a opcao: o "Default"
    -- marcado aqui e so o que aparece escrito no dropdown, a cor dele nao e
    -- aplicada sozinha. Por isso, sem isso, o hub abria com a cor normal da
    -- library (nao a vermelha) ate a pessoa mexer no dropdown. Aplica aqui,
    -- tentando de novo por conta propria ate a janela do hub existir.
    task.spawn(function()
        for _ = 1, 80 do
            local ok, done = pcall(applyBackground, DEFAULT_THEME)
            if ok and done then break end
            task.wait(0.25)
        end
    end)

    -- reaplica o tema padrao uma vez depois que a janela terminou de montar,
    -- so se a pessoa ainda nao tiver escolhido outro no dropdown
    task.delay(2, function()
        if current == DEFAULT_THEME or current == "Dark" then
            pcall(applyBackground, DEFAULT_THEME)
        end
    end)
end

-- fecha a tela de carregamento (hub montado)
if F1L.finishLoading then task.spawn(F1L.finishLoading) end
