local Config = require(script.Parent.Config)

local Permissions = {}

local function contains(list, userId)
    for _, id in ipairs(list) do
        if id == userId then
            return true
        end
    end
    return false
end

function Permissions.GetRole(player)
    local id = player.UserId

    if contains(Config.Owners, id) then
        return "Owner"
    end
    if contains(Config.Admins, id) then
        return "Admin"
    end
    if contains(Config.Moderators, id) then
        return "Moderator"
    end

    if Config.GroupId and Config.GroupId > 0 then
        local ok, rank = pcall(function()
            return player:GetRankInGroup(Config.GroupId)
        end)
        if ok and rank >= Config.MinimumGroupRank then
            return "Admin"
        end
    end

    return "Player"
end

function Permissions.CanUse(player, requiredRole)
    local levels = { Player = 0, Moderator = 1, Admin = 2, Owner = 3 }
    return (levels[Permissions.GetRole(player)] or 0) >= (levels[requiredRole] or 99)
end

return Permissions
