-- KITSUNE HUB | Configuração central
-- Troque os UserIds abaixo pelos IDs reais dos administradores do seu jogo.
return {
    Version = "1.1.0",
    GroupId = 0, -- opcional; 0 desativa permissões por grupo
    MinimumGroupRank = 200,

    -- UserIds explícitos. Não use nomes de usuário: eles podem mudar.
    Owners = {
        -- 123456789,
    },
    Admins = {
        -- 123456789,
    },
    Moderators = {
        -- 123456789,
    },

    -- Limites impostos pelo servidor; o cliente não consegue aumentá-los.
    MaxWalkSpeed = 32,
    MaxJumpPower = 80,
    CommandCooldown = 0.6,
    MaxAnnouncementLength = 140,
    MaxHistoryEntries = 40,
}
