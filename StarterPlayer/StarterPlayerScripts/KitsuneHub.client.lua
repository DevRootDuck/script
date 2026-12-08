-- KITSUNE HUB | Interface cliente
-- Coloque em StarterPlayer > StarterPlayerScripts como LocalScript.
-- Ações administrativas e aplicação de skins são sempre validadas no servidor.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("KitsuneHubRemotes", 15)
if not remotes then
    warn("[KITSUNE HUB] Remotes não encontrados. Instale o pacote do servidor.")
    return
end

local request = remotes:WaitForChild("Request")
local broadcast = remotes:WaitForChild("Broadcast")

local old = playerGui:FindFirstChild("KitsuneHub")
if old then old:Destroy() end

local C = {
    bg = Color3.fromRGB(7, 6, 12),
    panel = Color3.fromRGB(15, 13, 23),
    panel2 = Color3.fromRGB(25, 20, 37),
    purple = Color3.fromRGB(145, 55, 255),
    purpleDark = Color3.fromRGB(88, 31, 160),
    white = Color3.fromRGB(247, 244, 255),
    muted = Color3.fromRGB(157, 149, 174),
    green = Color3.fromRGB(83, 218, 151),
    red = Color3.fromRGB(238, 91, 112),
}

local state = {
    page = "Início",
    reducedMotion = false,
    glow = true,
    compact = false,
    visible = true,
    role = "Player",
    commands = {},
    skins = {},
    history = {},
    favorites = {},
    skinFilter = "Todas",
    commandEnabled = true,
}

local gui = Instance.new("ScreenGui")
gui.Name = "KitsuneHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 30
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function make(class, props, parent)
    local obj = Instance.new(class)
    for key, value in pairs(props or {}) do obj[key] = value end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 10)
    corner.Parent = obj
end

local function outline(obj, transparency)
    local s = Instance.new("UIStroke")
    s.Color = C.purple
    s.Transparency = transparency or 0.78
    s.Thickness = 1
    s.Parent = obj
end

local function animate(obj, duration, props)
    if state.reducedMotion then
        for k, v in pairs(props) do obj[k] = v end
        return
    end
    TweenService:Create(obj, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end

local function label(parent, text, size, pos, fontSize, color, bold)
    return make("TextLabel", {
        BackgroundTransparency = 1, Text = text, Size = size, Position = pos,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextSize = fontSize, TextColor3 = color or C.white,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
    }, parent)
end

local root = make("Frame", {
    Name = "Root", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(0.82, 0.78), BackgroundColor3 = C.bg, BorderSizePixel = 0,
    ClipsDescendants = true,
}, gui)
round(root, 16)
outline(root, 0.32)
make("UISizeConstraint", {MinSize = Vector2.new(280, 350), MaxSize = Vector2.new(1050, 760)}, root)
local uiScale = make("UIScale", {Scale = 1}, root)
local sidebar, main

local function fit()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    if viewport.X < 650 then
        root.Size = UDim2.fromScale(0.96, 0.82)
        uiScale.Scale = 1
        if sidebar and main then
            sidebar.Size = UDim2.new(0, 104, 1, -64)
            main.Position = UDim2.fromOffset(104, 64)
            main.Size = UDim2.new(1, -104, 1, -64)
        end
    else
        root.Size = UDim2.fromScale(0.82, 0.78)
        uiScale.Scale = math.clamp(math.min(viewport.X / 1080, viewport.Y / 800), 0.72, 1)
        if sidebar and main then
            sidebar.Size = UDim2.new(0, 178, 1, -64)
            main.Position = UDim2.fromOffset(178, 64)
            main.Size = UDim2.new(1, -178, 1, -64)
        end
    end
end
fit()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
end

local top = make("Frame", {Size = UDim2.new(1, 0, 0, 64), BackgroundTransparency = 1}, root)
local mark = make("Frame", {Position = UDim2.fromOffset(17, 12), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = C.panel2}, top)
round(mark, 12); outline(mark, 0.35)
label(mark, "狐", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), 24, C.white, true).TextXAlignment = Enum.TextXAlignment.Center
label(top, "KITSUNE", UDim2.fromOffset(190, 25), UDim2.fromOffset(67, 10), 20, C.white, true)
label(top, "H U B   •   v1.1", UDim2.fromOffset(170, 18), UDim2.fromOffset(68, 34), 10, C.purple, true)

local roleLabel = label(top, "CONECTANDO...", UDim2.fromOffset(140, 22), UDim2.new(1, -250, 0, 21), 10, C.muted, true)
roleLabel.TextXAlignment = Enum.TextXAlignment.Right

local minButton = make("TextButton", {Position = UDim2.new(1, -100, 0, 13), Size = UDim2.fromOffset(38, 36), BackgroundColor3 = C.panel2, Text = "—", TextColor3 = C.white, Font = Enum.Font.GothamBold, TextSize = 18, AutoButtonColor = false}, top)
round(minButton, 9)
local closeButton = make("TextButton", {Position = UDim2.new(1, -54, 0, 13), Size = UDim2.fromOffset(38, 36), BackgroundColor3 = C.panel2, Text = "×", TextColor3 = C.white, Font = Enum.Font.Gotham, TextSize = 24, AutoButtonColor = false}, top)
round(closeButton, 9)
make("Frame", {Position = UDim2.fromOffset(0, 63), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.purple, BackgroundTransparency = 0.78, BorderSizePixel = 0}, root)

sidebar = make("Frame", {Position = UDim2.fromOffset(0, 64), Size = UDim2.new(0, 178, 1, -64), BackgroundColor3 = C.panel, BorderSizePixel = 0}, root)
make("UIPadding", {PaddingTop = UDim.new(0, 14), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, sidebar)
local navLayout = make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, sidebar)

main = make("Frame", {Position = UDim2.fromOffset(178, 64), Size = UDim2.new(1, -178, 1, -64), BackgroundTransparency = 1}, root)
local search = make("TextBox", {
    Position = UDim2.fromOffset(20, 14), Size = UDim2.new(1, -40, 0, 39),
    BackgroundColor3 = C.panel, BorderSizePixel = 0, PlaceholderText = "Pesquisar recursos...",
    PlaceholderColor3 = C.muted, Text = "", TextColor3 = C.white, Font = Enum.Font.Gotham,
    TextSize = 12, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
}, main)
round(search, 9); outline(search, 0.82)
make("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 10)}, search)

local title = label(main, "Início", UDim2.new(1, -40, 0, 28), UDim2.fromOffset(21, 62), 21, C.white, true)
local subtitle = label(main, "Seu painel de ferramentas do jogo.", UDim2.new(1, -40, 0, 20), UDim2.fromOffset(21, 91), 11, C.muted)
local content = make("ScrollingFrame", {
    Position = UDim2.fromOffset(20, 122), Size = UDim2.new(1, -40, 1, -139),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.purple, CanvasSize = UDim2.new(),
}, main)
local contentLayout = make("UIListLayout", {Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder}, content)
fit()
contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    content.CanvasSize = UDim2.fromOffset(0, contentLayout.AbsoluteContentSize.Y + 12)
end)

local toastLayer = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 40}, root)
local toastSerial = 0
local function toast(message, success)
    toastSerial += 1
    local serial = toastSerial
    local card = make("Frame", {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, 65),
        Size = UDim2.fromOffset(260, 48), BackgroundColor3 = C.panel2, BorderSizePixel = 0, ZIndex = 41,
    }, toastLayer)
    round(card, 10); outline(card, 0.35)
    make("Frame", {Position = UDim2.fromOffset(8, 8), Size = UDim2.new(0, 3, 1, -16), BackgroundColor3 = success == false and C.red or C.purple, BorderSizePixel = 0, ZIndex = 42}, card)
    local txt = label(card, tostring(message), UDim2.new(1, -28, 1, 0), UDim2.fromOffset(19, 0), 11, C.white)
    txt.ZIndex = 42
    animate(card, 0.2, {Position = UDim2.new(1, -16, 1, -16)})
    task.delay(2.7, function()
        if card.Parent and serial <= toastSerial then
            animate(card, 0.18, {Position = UDim2.new(1, -16, 1, 60), BackgroundTransparency = 1})
            task.wait(0.2)
            if card.Parent then card:Destroy() end
        end
    end)
end

local function clearContent()
    for _, child in ipairs(content:GetChildren()) do
        if child:IsA("GuiObject") and child ~= contentLayout then child:Destroy() end
    end
end

local function card(name, description, tag, height)
    local box = make("Frame", {
        Size = UDim2.new(1, -3, 0, height or (state.compact and 66 or 76)),
        BackgroundColor3 = C.panel, BorderSizePixel = 0,
    }, content)
    round(box, 10); outline(box, 0.88)
    label(box, name, UDim2.new(1, -110, 0, 20), UDim2.fromOffset(13, 9), 12, C.white, true)
    label(box, description, UDim2.new(1, -26, 0, 34), UDim2.fromOffset(13, 32), 10, C.muted)
    if tag then
        local badge = make("TextLabel", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(80, 20), BackgroundColor3 = C.panel2, Text = tag, Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = C.purple}, box)
        round(badge, 6)
    end
    return box
end

local function actionButton(parent, text, callback, width)
    local button = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(width or 88, 30), BackgroundColor3 = C.purpleDark,
        Text = text, TextColor3 = C.white, Font = Enum.Font.GothamBold, TextSize = 10,
        AutoButtonColor = false,
    }, parent)
    round(button, 8)
    button.MouseButton1Click:Connect(callback)
    return button
end

local pages = {}
local renderPage -- forward declaration used by page callbacks
local navButtons = {}
local navNames = {"Início", "Skins", "Jogador", "Comandos", "Configurações", "Informações"}

local function remoteCall(action, payload)
    local ok, result = pcall(function()
        return request:InvokeServer(action, payload)
    end)
    if not ok or typeof(result) ~= "table" then
        return {Ok = false, Message = "Falha de conexão com o servidor."}
    end
    return result
end

local function renderHome()
    card("Bem-vindo ao KITSUNE HUB", "Interface nativa do seu jogo, com comandos e visuais validados pelo servidor.", "v1.1")
    card("Sua permissão", "Nível atual: " .. state.role .. ". Os comandos disponíveis dependem da configuração do servidor.", "ACESSO")
    local b = card("Atalho rápido", "Use RightShift para ocultar ou mostrar o painel. No celular, use o botão flutuante.", "DICA")
    actionButton(b, "Notificação", function() toast("KITSUNE HUB está funcionando.", true) end)
    local c = card("Sincronização", "Atualize a lista de comandos, skins e seu histórico.", "SERVER")
    actionButton(c, "Atualizar", function()
        local result = remoteCall("Refresh")
        if result.Ok then
            state.commands, state.skins, state.history = result.Commands or {}, result.Skins or {}, result.History or {}
            toast("Dados atualizados.", true)
            renderPage(state.page)
        else toast(result.Message, false) end
    end)
end

local function renderSkins()
    card("Catálogo oficial", "Somente visuais cadastrados no módulo SkinCatalog do servidor podem ser aplicados.", "SEGURO")
    local categories = {"Todas"}
    for _, skin in ipairs(state.skins) do
        if not table.find(categories, skin.Category) then table.insert(categories, skin.Category) end
    end
    local filterRow = make("Frame", {Size = UDim2.new(1, -3, 0, 34), BackgroundTransparency = 1}, content)
    local x = 0
    for _, categoryName in ipairs(categories) do
        local width = math.max(64, #categoryName * 7 + 18)
        local btn = make("TextButton", {Position = UDim2.fromOffset(x, 1), Size = UDim2.fromOffset(width, 28), BackgroundColor3 = state.skinFilter == categoryName and C.purpleDark or C.panel2, Text = categoryName, TextColor3 = C.white, Font = Enum.Font.GothamMedium, TextSize = 9, AutoButtonColor = false}, filterRow)
        round(btn, 7)
        btn.MouseButton1Click:Connect(function() state.skinFilter = categoryName; renderPage("Skins") end)
        x += width + 6
    end

    local query = string.lower(search.Text)
    local shown = 0
    for _, skin in ipairs(state.skins) do
        local matchesFilter = state.skinFilter == "Todas" or skin.Category == state.skinFilter
        local matchesQuery = query == "" or string.find(string.lower(skin.Name .. " " .. skin.Description .. " " .. skin.Category), query, 1, true)
        if matchesFilter and matchesQuery then
            shown += 1
            local row = card(skin.Name, skin.Description, skin.Category, 86)
            local favorite = state.favorites[skin.Id] == true
            local fav = make("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 9), Size = UDim2.fromOffset(26, 23), BackgroundColor3 = C.panel2, Text = favorite and "★" or "☆", TextColor3 = C.purple, Font = Enum.Font.GothamBold, TextSize = 15, AutoButtonColor = false}, row)
            round(fav, 6)
            fav.MouseButton1Click:Connect(function()
                state.favorites[skin.Id] = not state.favorites[skin.Id]
                renderPage("Skins")
            end)
            actionButton(row, "Aplicar", function()
                local result = remoteCall("ApplySkin", {Id = skin.Id})
                toast(result.Message or "Sem resposta.", result.Ok)
            end, 76)
        end
    end
    if shown == 0 then card("Nenhuma skin encontrada", "Tente remover o filtro ou alterar a pesquisa.", "VAZIO") end
end

local function renderPlayer()
    card("Ferramentas pessoais", "Estas ações afetam somente seu próprio personagem e respeitam os limites definidos pelo servidor.", "JOGADOR")
    local heal = card("Curar a si mesmo", "Restaura sua vida ao máximo.", "PLAYER", 76)
    actionButton(heal, "Executar", function()
        local r = remoteCall("RunCommand", {Id = "heal", Args = {}})
        toast(r.Message, r.Ok)
    end)
    local respawn = card("Renascimento", "Recarrega seu personagem.", "PLAYER", 76)
    actionButton(respawn, "Executar", function()
        local r = remoteCall("RunCommand", {Id = "respawn", Args = {}})
        toast(r.Message, r.Ok)
    end)
    local speed = card("Velocidade", "Define sua velocidade dentro do limite do servidor.", "PLAYER", 92)
    local speedBox = make("TextBox", {Position = UDim2.new(0, 13, 1, -35), Size = UDim2.fromOffset(76, 25), BackgroundColor3 = C.panel2, Text = "16", TextColor3 = C.white, PlaceholderText = "8–32", Font = Enum.Font.Gotham, TextSize = 10, ClearTextOnFocus = false}, speed)
    round(speedBox, 6)
    actionButton(speed, "Aplicar", function()
        local r = remoteCall("RunCommand", {Id = "speed", Args = {Value = speedBox.Text}})
        toast(r.Message, r.Ok)
    end, 78)
    local jump = card("Força do pulo", "Ajusta a força do pulo dentro do limite do servidor.", "PLAYER", 92)
    local jumpBox = make("TextBox", {Position = UDim2.new(0, 13, 1, -35), Size = UDim2.fromOffset(76, 25), BackgroundColor3 = C.panel2, Text = "50", TextColor3 = C.white, PlaceholderText = "25–80", Font = Enum.Font.Gotham, TextSize = 10, ClearTextOnFocus = false}, jump)
    round(jumpBox, 6)
    actionButton(jump, "Aplicar", function()
        local r = remoteCall("RunCommand", {Id = "jump", Args = {Value = jumpBox.Text}})
        toast(r.Message, r.Ok)
    end, 78)
end

local function renderCommands()
    local status = card("Sistema de comandos nativo", "Inspirado em painéis administrativos, sem carregar scripts externos. Permissão: " .. state.role .. ".", "LOCAL + SERVER")
    local toggle = actionButton(status, state.commandEnabled and "Ativado" or "Desativado", function()
        state.commandEnabled = not state.commandEnabled
        renderPage("Comandos")
    end, 90)
    toggle.BackgroundColor3 = state.commandEnabled and Color3.fromRGB(42, 100, 75) or C.panel2

    local query = string.lower(search.Text)
    local shown = 0
    for _, command in ipairs(state.commands) do
        if state.commandEnabled and string.find(string.lower(command.Name .. " " .. command.Description .. " " .. command.Category .. " " .. command.Id), query, 1, true) then
            shown += 1
            local row = card(command.Name, command.Description .. (command.Parameter ~= "" and " • " .. command.Parameter or ""), command.Role, 76)
            if command.Id == "speed" or command.Id == "jump" or command.Id == "announce" then
                local input = make("TextBox", {Position = UDim2.new(0, 13, 1, -35), Size = UDim2.new(1, -112, 0, 25), BackgroundColor3 = C.panel2, Text = command.Id == "announce" and "" or (command.Id == "speed" and "16" or "50"), PlaceholderText = command.Id == "announce" and "Digite o aviso..." or "Valor", TextColor3 = C.white, PlaceholderColor3 = C.muted, Font = Enum.Font.Gotham, TextSize = 10, ClearTextOnFocus = false}, row)
                round(input, 6)
                actionButton(row, "Executar", function()
                    local args = command.Id == "announce" and {Text = input.Text} or {Value = input.Text}
                    local result = remoteCall("RunCommand", {Id = command.Id, Args = args})
                    toast(result.Message, result.Ok)
                    if result.Ok then
                        local fresh = remoteCall("Refresh")
                        state.history = fresh.History or state.history
                    end
                end, 82)
            else
                actionButton(row, "Executar", function()
                    local result = remoteCall("RunCommand", {Id = command.Id, Args = {}})
                    toast(result.Message, result.Ok)
                    local fresh = remoteCall("Refresh")
                    state.history = fresh.History or state.history
                end, 82)
            end
        end
    end
    if shown == 0 then
        card("Nenhum comando disponível", state.commandEnabled and "Sua pesquisa não encontrou comandos autorizados." or "Ative o sistema para visualizar os comandos.", "VAZIO")
    end

    card("Histórico recente", "Registro das últimas execuções realizadas por você.", "LOG")
    if #state.history == 0 then
        card("Sem registros", "As execuções aparecerão aqui.", "HISTÓRICO")
    else
        for i = 1, math.min(#state.history, 8) do
            local item = state.history[i]
            local statusText = item.Success and "OK" or "ERRO"
            card(item.Command .. " • " .. statusText, item.Detail or "", os.date("%H:%M", item.Time or os.time()), 62)
        end
    end
end

local function renderSettings()
    card("Personalização", "As preferências abaixo alteram somente sua interface.", "LOCAL")
    local function toggleRow(name, description, key)
        local row = card(name, description, "CONFIG", 74)
        local button = actionButton(row, state[key] and "ON" or "OFF", function()
            state[key] = not state[key]
            if key == "glow" then
                -- Brilho de fundo é aplicado na raiz por transparência.
                root.BackgroundTransparency = state.glow and 0 or 0.04
            end
            renderPage("Configurações")
        end, 60)
        button.BackgroundColor3 = state[key] and C.purpleDark or C.panel2
    end
    toggleRow("Movimento reduzido", "Desativa animações não essenciais.", "reducedMotion")
    toggleRow("Brilho decorativo", "Mantém ou reduz o destaque visual.", "glow")
    toggleRow("Modo compacto", "Reduz a altura dos cartões.", "compact")
    local hint = card("Atalho", "Pressione RightShift para abrir ou ocultar o painel no PC.", "PC")
    actionButton(hint, "Fechar", function() gui.Enabled = false end)
end

local function renderInfo()
    card("KITSUNE HUB", "Painel nativo para experiências Roblox, com validação de ações no servidor.", "v1.1.0")
    card("Segurança", "Permissões e limites são definidos em ServerScriptService. O cliente nunca decide o próprio nível de acesso.", "SERVER")
    card("Compatibilidade", "Interface adaptável para mouse, teclado e toque. Teste em diferentes resoluções no Studio.", "PC + MOBILE")
    card("Créditos", "Projeto KITSUNE HUB. Personalize os créditos da sua equipe nesta seção.", "ABOUT")
end

pages["Início"] = { "Visão geral do projeto.", renderHome }
pages["Skins"] = { "Catálogo de visuais permitidos pelo jogo.", renderSkins }
pages["Jogador"] = { "Ferramentas do seu próprio personagem.", renderPlayer }
pages["Comandos"] = { "Comandos nativos com verificação no servidor.", renderCommands }
pages["Configurações"] = { "Ajustes de interface e acessibilidade.", renderSettings }
pages["Informações"] = { "Versão, segurança e créditos.", renderInfo }

renderPage = function(name)
    state.page = name
    clearContent()
    title.Text = name
    subtitle.Text = pages[name][1]
    pages[name][2]()
    content.CanvasPosition = Vector2.new(0, 0)
end

local function selectPage(name)
    for page, button in pairs(navButtons) do
        local selected = page == name
        button.BackgroundColor3 = selected and C.panel2 or C.panel
        button.TextColor3 = selected and C.white or C.muted
    end
    search.Text = ""
    renderPage(name)
end

for i, name in ipairs(navNames) do
    local button = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.panel,
        Text = "  " .. name, TextColor3 = C.muted, Font = Enum.Font.GothamMedium,
        TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false,
        LayoutOrder = i,
    }, sidebar)
    round(button, 8)
    navButtons[name] = button
    button.MouseButton1Click:Connect(function() selectPage(name) end)
end

local function searchAll(query)
    clearContent()
    local q = string.lower(query)
    if q == "" then
        renderPage(state.page)
        return
    end
    local entries = {
        {Name = "Catálogo de skins", Desc = "visuais aparência favoritos catálogo", Page = "Skins"},
        {Name = "Aplicar skin", Desc = "copiar aplicar visual preset personagem", Page = "Skins"},
        {Name = "Curar a si mesmo", Desc = "vida saúde heal jogador", Page = "Jogador"},
        {Name = "Renascimento", Desc = "respawn recarregar personagem", Page = "Jogador"},
        {Name = "Velocidade", Desc = "walkspeed correr movimento jogador", Page = "Jogador"},
        {Name = "Força do pulo", Desc = "jump altura pular jogador", Page = "Jogador"},
        {Name = "Comandos administrativos", Desc = "infinite yield comandos admin permissão histórico", Page = "Comandos"},
        {Name = "Aviso global", Desc = "anúncio broadcast mensagem servidor", Page = "Comandos"},
        {Name = "Movimento reduzido", Desc = "animações acessibilidade desempenho", Page = "Configurações"},
        {Name = "Brilho decorativo", Desc = "efeitos visuais aparência", Page = "Configurações"},
        {Name = "Informações e segurança", Desc = "versão créditos anti cheat", Page = "Informações"},
    }
    local count = 0
    for _, entry in ipairs(entries) do
        if string.find(string.lower(entry.Name .. " " .. entry.Desc .. " " .. entry.Page), q, 1, true) then
            count += 1
            local row = card(entry.Name, entry.Desc, entry.Page, 68)
            actionButton(row, "Abrir", function() selectPage(entry.Page) end, 65)
        end
    end
    if count == 0 then card("Nenhum resultado", "Não encontramos recursos com esse termo.", "PESQUISA") end
end

search:GetPropertyChangedSignal("Text"):Connect(function()
    if state.page == "Skins" or state.page == "Comandos" then
        renderPage(state.page)
    elseif search.Text == "" then
        renderPage(state.page)
    else
        searchAll(search.Text)
    end
end)

local mobileToggle = make("TextButton", {
    AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -18),
    Size = UDim2.fromOffset(54, 54), BackgroundColor3 = C.purpleDark, Text = "狐",
    TextColor3 = C.white, Font = Enum.Font.GothamBold, TextSize = 22,
    Visible = UserInputService.TouchEnabled, AutoButtonColor = false, ZIndex = 50,
}, gui)
round(mobileToggle, 18); outline(mobileToggle, 0.25)
mobileToggle.MouseButton1Click:Connect(function()
    root.Visible = not root.Visible
    state.visible = root.Visible
end)

minButton.MouseButton1Click:Connect(function()
    state.visible = not state.visible
    root.Visible = state.visible
end)
closeButton.MouseButton1Click:Connect(function()
    root.Visible = false
    state.visible = false
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        root.Visible = not root.Visible
        state.visible = root.Visible
    end
end)

broadcast.OnClientEvent:Connect(function(sender, message)
    toast("AVISO • " .. tostring(sender) .. ": " .. tostring(message), true)
end)

-- Introdução com progresso real de pré-carregamento dos recursos usados pela interface.
local intro = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.bg, BorderSizePixel = 0, ZIndex = 20}, gui)
local logo = make("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.new(0.9, 0, 0, 66), BackgroundTransparency = 1, Text = "KITSUNE", Font = Enum.Font.GothamBlack, TextSize = 44, TextColor3 = C.white, TextTransparency = 1, ZIndex = 21}, intro)
local hub = make("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.51), Size = UDim2.fromOffset(180, 28), BackgroundTransparency = 1, Text = "H  U  B", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.purple, TextTransparency = 1, ZIndex = 21}, intro)
local status = make("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.59), Size = UDim2.new(0.8, 0, 0, 20), BackgroundTransparency = 1, Text = "Preparando interface...", Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.muted, TextTransparency = 1, ZIndex = 21}, intro)
local barBack = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.68), Size = UDim2.new(0.48, 0, 0, 4), BackgroundColor3 = C.panel2, BorderSizePixel = 0, ZIndex = 21}, intro)
round(barBack, 4)
local bar = make("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.purple, BorderSizePixel = 0, ZIndex = 22}, barBack)
round(bar, 4)

task.spawn(function()
    animate(logo, 0.65, {TextTransparency = 0})
    task.wait(0.22)
    animate(hub, 0.45, {TextTransparency = 0})
    animate(status, 0.35, {TextTransparency = 0})
    local assets = {}
    local count = 0
    for _, item in ipairs(gui:GetDescendants()) do
        if item:IsA("ImageLabel") or item:IsA("ImageButton") then
            if item.Image ~= "" then table.insert(assets, item) end
        end
    end
    local total = math.max(#assets, 1)
    local loaded = 0
    if #assets > 0 then
        pcall(function()
            ContentProvider:PreloadAsync(assets, function()
                loaded += 1
                animate(bar, 0.12, {Size = UDim2.new(loaded / total, 0, 1, 0)})
            end)
        end)
    else
        loaded = 1
    end
    animate(bar, 0.25, {Size = UDim2.new(1, 0, 1, 0)})
    status.Text = "Tudo pronto."
    task.wait(0.45)
    local init = remoteCall("Init")
    if init.Ok then
        state.role = init.Role or "Player"
        state.commands = init.Commands or {}
        state.skins = init.Skins or {}
        state.history = init.History or {}
        roleLabel.Text = string.upper(state.role)
    else
        roleLabel.Text = "OFFLINE"
        toast(init.Message or "Não foi possível conectar ao servidor.", false)
    end
    selectPage("Início")
    animate(intro, 0.35, {BackgroundTransparency = 1})
    animate(logo, 0.2, {TextTransparency = 1})
    animate(hub, 0.2, {TextTransparency = 1})
    animate(status, 0.2, {TextTransparency = 1})
    task.wait(0.4)
    if intro.Parent then intro:Destroy() end
    toast("Bem-vindo ao KITSUNE HUB.", true)
end)
