Config = {}

-- auto = rileva qbx_core, qb-core o es_extended in automatico.
-- Puoi forzarlo con: 'esx', 'qbcore', 'qbox' oppure 'standalone'.
Config.Framework = 'auto'

Config.Command = 'broadcastvideo'
Config.Debug = false

-- La NUI converte solo link YouTube in embed, quindi di default accetta solo YouTube.
Config.RequireHttps = true
Config.OnlyYoutube = true
Config.MaxUrlLength = 250
Config.AllowedYoutubeHosts = {
    'youtube.com',
    'www.youtube.com',
    'm.youtube.com',
    'music.youtube.com',
    'youtu.be',
    'www.youtu.be',
    'youtube-nocookie.com',
    'www.youtube-nocookie.com'
}

-- Permessi per framework.
-- ESX usa i gruppi interni ESX, come nello script originale: xPlayer.getGroup().
-- QBCore usa QBCore.Functions.HasPermission().
-- Qbox usa prima ACE permissions, perché i permessi QB in qbx_core sono deprecati.
Config.Permissions = {
    esx = {
        groups = { 'admin' },
        ace = { 'bg_video.broadcastvideo', 'command.broadcastvideo' }
    },

    qbcore = {
        permissions = { 'god', 'admin', 'mod' },
        ace = { 'bg_video.broadcastvideo', 'command.broadcastvideo' }
    },

    qbox = {
        ace = { 'bg_video.broadcastvideo', 'command.broadcastvideo', 'admin', 'god', 'mod' },

        -- Lasciato attivo come fallback per server Qbox che usano ancora il bridge/permessi QB.
        -- Qbox consiglia ACE/ox_lib per i permessi nuovi.
        useDeprecatedQbPermissions = true,
        permissions = { 'god', 'admin', 'mod' }
    },

    standalone = {
        ace = { 'bg_video.broadcastvideo', 'command.broadcastvideo', 'admin', 'god', 'mod' }
    }
}
