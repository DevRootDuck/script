-- KITSUNE HUB | Servidor
-- Coloque este Script e os ModuleScripts irmãos em ServerScriptService/KitsuneHub.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Config = require(script.Parent.Config)
local Permissions = require(script.Parent.Permissions)
local CommandService = require(script.Parent.CommandService)
local SkinCatalog = require(script.Parent.SkinCatalog)

local folder = ReplicatedStorage:FindFirstChild("KitsuneHubRemotes")
if not folder then
    folder = Instance.new("Folder")
    folder.Name = "KitsuneHubRemotes"
    folder.Parent = ReplicatedStorage
end

local function getRemote(className, name)
    local remote = folder:FindFirstChild(name)
    if remote and remote.ClassName ~= className then
        remote:Destroy()
        remote = nil
    end
    if not remote then
        remote = Instance.new(className)
        remote.Name = name
        remote.Parent = folder
    end
    return remote
end

local request = getRemote("RemoteFunction", "Request")
local broadcast = getRemote("RemoteEvent", "Broadcast")

local function safeSkinList()
    local list = {}
    for _, skin in ipairs(SkinCatalog) do
        table.insert(list, {
            Id = skin.Id,
            Name = skin.Name,
            Category = skin.Category,
            Description = skin.Description,
            Color = skin.Color,
            Accent = skin.Accent,
        })
    end
    return list
end

local function applySkin(player, skinId)
    if typeof(skinId) ~= "string" or #skinId > 40 then
        return false, "Skin inválida."
    end

    local selected
    for _, skin in ipairs(SkinCatalog) do
        if skin.Id == skinId then selected = skin break end
    end
    if not selected then return false, "Skin não encontrada no catálogo." end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false, "Personagem não encontrado." end

    local description
    local ok, err = pcall(function()
        description = humanoid:GetAppliedDescription()
        local color = selected.Color
        description.HeadColor = color
        description.LeftArmColor = color
        description.RightArmColor = color
        description.LeftLegColor = color
        description.RightLegColor = color
        description.TorsoColor = color
        description.BodyTypeScale = selected.BodyTypeScale
        description.HeightScale = selected.HeightScale
        description.WidthScale = selected.WidthScale
        description.DepthScale = selected.DepthScale
        description.HeadScale = selected.HeadScale
        humanoid:ApplyDescription(description)
    end)

    if description then description:Destroy() end
    if not ok then
        warn("[KITSUNE HUB] Falha ao aplicar skin: " .. tostring(err))
        return false, "Não foi possível aplicar esse visual."
    end
    return true, "Visual aplicado: " .. selected.Name .. "."
end

request.OnServerInvoke = function(player, action, payload)
    if typeof(action) ~= "string" or #action > 32 then
        return { Ok = false, Message = "Solicitação inválida." }
    end

    if action == "Init" then
        return {
            Ok = true,
            Version = Config.Version,
            Role = Permissions.GetRole(player),
            Commands = CommandService.GetCommands(player),
            Skins = safeSkinList(),
            History = CommandService.GetHistory(player),
        }
    elseif action == "RunCommand" then
        local ok, message = CommandService.Execute(player, payload, broadcast)
        return { Ok = ok, Message = tostring(message or "") }
    elseif action == "ApplySkin" then
        if typeof(payload) ~= "table" then
            return { Ok = false, Message = "Solicitação inválida." }
        end
        local ok, message = applySkin(player, payload.Id)
        return { Ok = ok, Message = message }
    elseif action == "Refresh" then
        return {
            Ok = true,
            Role = Permissions.GetRole(player),
            Commands = CommandService.GetCommands(player),
            Skins = safeSkinList(),
            History = CommandService.GetHistory(player),
        }
    end

    return { Ok = false, Message = "Ação desconhecida." }
end

broadcast.OnServerEvent:Connect(function()
    -- Clientes não podem usar esse evento para anunciar. Broadcast é somente servidor -> cliente.
end)

print("[KITSUNE HUB] Servidor iniciado. Versão " .. Config.Version)
