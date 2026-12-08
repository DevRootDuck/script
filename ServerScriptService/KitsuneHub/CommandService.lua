local Players = game:GetService("Players")
local Config = require(script.Parent.Config)
local Permissions = require(script.Parent.Permissions)

local CommandService = {}
local lastRun = {}
local history = {}

local function getHumanoid(player)
    local character = player.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function addHistory(player, commandName, success, detail)
    history[player.UserId] = history[player.UserId] or {}
    local list = history[player.UserId]
    table.insert(list, 1, {
        Time = os.time(),
        Command = commandName,
        Success = success,
        Detail = tostring(detail or ""),
    })
    while #list > Config.MaxHistoryEntries do
        table.remove(list)
    end
end

local commands = {
    {
        Id = "heal",
        Name = "Curar a si mesmo",
        Category = "Jogador",
        Description = "Restaura sua vida ao máximo.",
        Role = "Player",
        Run = function(player)
            local humanoid = getHumanoid(player)
            if not humanoid then return false, "Personagem não encontrado." end
            humanoid.Health = humanoid.MaxHealth
            return true, "Sua vida foi restaurada."
        end,
    },
    {
        Id = "respawn",
        Name = "Renascimento",
        Category = "Jogador",
        Description = "Recarrega seu próprio personagem.",
        Role = "Player",
        Run = function(player)
            player:LoadCharacter()
            return true, "Personagem recarregado."
        end,
    },
    {
        Id = "speed",
        Name = "Velocidade",
        Category = "Jogador",
        Description = "Define sua velocidade entre 8 e o limite do servidor.",
        Role = "Player",
        Parameter = "Número de 8 até " .. tostring(Config.MaxWalkSpeed),
        Run = function(player, args)
            local value = tonumber(args.Value)
            if not value or value < 8 or value > Config.MaxWalkSpeed then
                return false, "Valor inválido. Limite: 8 a " .. Config.MaxWalkSpeed .. "."
            end
            local humanoid = getHumanoid(player)
            if not humanoid then return false, "Personagem não encontrado." end
            humanoid.WalkSpeed = value
            return true, "Velocidade definida para " .. value .. "."
        end,
    },
    {
        Id = "jump",
        Name = "Força do pulo",
        Category = "Jogador",
        Description = "Define sua força de pulo dentro do limite do servidor.",
        Role = "Player",
        Parameter = "Número de 25 até " .. tostring(Config.MaxJumpPower),
        Run = function(player, args)
            local value = tonumber(args.Value)
            if not value or value < 25 or value > Config.MaxJumpPower then
                return false, "Valor inválido. Limite: 25 a " .. Config.MaxJumpPower .. "."
            end
            local humanoid = getHumanoid(player)
            if not humanoid then return false, "Personagem não encontrado." end
            humanoid.UseJumpPower = true
            humanoid.JumpPower = value
            return true, "Pulo definido para " .. value .. "."
        end,
    },
    {
        Id = "announce",
        Name = "Aviso global",
        Category = "Administração",
        Description = "Envia uma mensagem oficial para todos os jogadores.",
        Role = "Admin",
        Parameter = "Texto do aviso",
        Run = function(player, args)
            local message = tostring(args.Text or "")
            message = message:sub(1, Config.MaxAnnouncementLength)
            if message:gsub("%s", "") == "" then
                return false, "Digite uma mensagem."
            end
            return true, message, "BROADCAST"
        end,
    },
}

function CommandService.GetCommands(player)
    local result = {}
    for _, command in ipairs(commands) do
        if Permissions.CanUse(player, command.Role) then
            table.insert(result, {
                Id = command.Id,
                Name = command.Name,
                Category = command.Category,
                Description = command.Description,
                Parameter = command.Parameter or "",
                Role = command.Role,
            })
        end
    end
    return result
end

function CommandService.GetHistory(player)
    return history[player.UserId] or {}
end

function CommandService.Execute(player, payload, broadcastEvent)
    if typeof(payload) ~= "table" then
        return false, "Solicitação inválida."
    end

    local commandId = payload.Id
    if typeof(commandId) ~= "string" or #commandId > 32 then
        return false, "Comando inválido."
    end

    local now = os.clock()
    if lastRun[player.UserId] and now - lastRun[player.UserId] < Config.CommandCooldown then
        return false, "Aguarde um instante antes de executar outro comando."
    end
    lastRun[player.UserId] = now

    local selected
    for _, command in ipairs(commands) do
        if command.Id == commandId then
            selected = command
            break
        end
    end

    if not selected then
        addHistory(player, tostring(commandId), false, "Comando inexistente")
        return false, "Esse comando não existe."
    end

    if not Permissions.CanUse(player, selected.Role) then
        addHistory(player, commandId, false, "Sem permissão")
        return false, "Você não tem permissão para esse comando."
    end

    local args = payload.Args
    if typeof(args) ~= "table" then args = {} end

    local ok, success, message, action = pcall(selected.Run, player, args)
    if not ok then
        warn("[KITSUNE HUB] Erro no comando " .. commandId .. ": " .. tostring(success))
        addHistory(player, commandId, false, "Erro interno")
        return false, "O servidor encontrou um erro ao executar o comando."
    end

    if success and action == "BROADCAST" and broadcastEvent then
        broadcastEvent:FireAllClients(player.DisplayName, tostring(message))
        message = "Aviso enviado para todos."
    end

    addHistory(player, commandId, success, message)
    return success, message
end

Players.PlayerRemoving:Connect(function(player)
    lastRun[player.UserId] = nil
end)

return CommandService
