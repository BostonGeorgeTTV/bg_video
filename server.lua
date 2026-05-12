local ESX = nil
local QBCore = nil
local currentFramework = nil

local securityToken = ('%s%s%s'):format(math.random(111111, 999999), os.time(), math.random(111111, 999999))

local function debugPrint(message)
    if Config.Debug then
        print(('[bg_video] %s'):format(message))
    end
end

local function resourceActive(resourceName)
    local state = GetResourceState(resourceName)
    return state == 'started' or state == 'starting'
end

local function detectFramework()
    if Config.Framework and Config.Framework ~= 'auto' then
        return Config.Framework
    end

    if resourceActive('qbx_core') then
        return 'qbox'
    end

    if resourceActive('qb-core') then
        return 'qbcore'
    end

    if resourceActive('es_extended') then
        return 'esx'
    end

    return 'standalone'
end

local function initFramework()
    currentFramework = detectFramework()

    if currentFramework == 'esx' then
        local ok, obj = pcall(function()
            return exports['es_extended']:getSharedObject()
        end)

        if ok and obj then
            ESX = obj
        else
            TriggerEvent('esx:getSharedObject', function(obj)
                ESX = obj
            end)
        end
    elseif currentFramework == 'qbcore' then
        local ok, obj = pcall(function()
            return exports['qb-core']:GetCoreObject({ 'Functions' })
        end)

        if not ok or not obj then
            ok, obj = pcall(function()
                return exports['qb-core']:GetCoreObject()
            end)
        end

        if ok and obj then
            QBCore = obj
        end
    end

    debugPrint(('framework rilevato: %s'):format(currentFramework))
end

local function ensureFramework()
    if not currentFramework then
        initFramework()
    end
end

local function sendToken(src)
    src = tonumber(src)
    if not src or src <= 0 then return end

    TriggerClientEvent('bg_video:receiveToken', src, securityToken)
end

local function notify(src, description, notifyType)
    if not src or src <= 0 then
        print(('[bg_video] %s'):format(description))
        return
    end

    if resourceActive('ox_lib') then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Broadcast Video',
            description = description,
            type = notifyType or 'inform'
        })
        return
    end

    TriggerClientEvent('chat:addMessage', src, {
        args = { 'Broadcast Video', description }
    })
end

local function listHasValue(list, value)
    if type(list) ~= 'table' then return false end

    for _, item in pairs(list) do
        if item == value then
            return true
        end
    end

    return false
end

local function hasAcePermission(src, aces)
    if type(aces) ~= 'table' then return false end

    for _, ace in pairs(aces) do
        if IsPlayerAceAllowed(src, ace) then
            return true
        end
    end

    return false
end

local function hasQboxDeprecatedPermission(src, permissions)
    if type(permissions) ~= 'table' or not resourceActive('qbx_core') then return false end

    for _, permission in pairs(permissions) do
        local ok, allowed = pcall(function()
            return exports['qbx_core']:HasPermission(src, permission)
        end)

        if ok and allowed then
            return true
        end
    end

    return false
end

local function hasFrameworkPermission(src)
    ensureFramework()

    if src == 0 then
        return true
    end

    if currentFramework == 'esx' then
        local permissionConfig = Config.Permissions.esx or {}

        if hasAcePermission(src, permissionConfig.ace) then
            return true
        end

        if not ESX then return false end

        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer then return false end

        local group = xPlayer.getGroup and xPlayer.getGroup() or nil
        return listHasValue(permissionConfig.groups, group)
    end

    if currentFramework == 'qbcore' then
        local permissionConfig = Config.Permissions.qbcore or {}

        if hasAcePermission(src, permissionConfig.ace) then
            return true
        end

        if not QBCore or not QBCore.Functions then return false end

        local player = QBCore.Functions.GetPlayer(src)
        if not player then return false end

        for _, permission in pairs(permissionConfig.permissions or {}) do
            if QBCore.Functions.HasPermission(src, permission) then
                return true
            end
        end

        return false
    end

    if currentFramework == 'qbox' then
        local permissionConfig = Config.Permissions.qbox or {}

        if hasAcePermission(src, permissionConfig.ace) then
            return true
        end

        if permissionConfig.useDeprecatedQbPermissions and hasQboxDeprecatedPermission(src, permissionConfig.permissions) then
            return true
        end

        return false
    end

    local permissionConfig = Config.Permissions.standalone or {}
    return hasAcePermission(src, permissionConfig.ace)
end

local function isAllowedYoutubeHost(host)
    if type(host) ~= 'string' then return false end

    host = host:lower():gsub(':%d+$', '')

    for _, allowedHost in pairs(Config.AllowedYoutubeHosts or {}) do
        if host == allowedHost then
            return true
        end
    end

    return false
end

local function sanitizeUrl(url)
    if type(url) ~= 'string' then return nil end

    url = url:gsub('^%s+', ''):gsub('%s+$', '')

    if url == '' or #url > (Config.MaxUrlLength or 250) then
        return nil
    end

    if Config.RequireHttps and not url:match('^https://') then
        return nil
    end

    if not Config.RequireHttps and not url:match('^https?://') then
        return nil
    end

    if Config.OnlyYoutube then
        local host = url:match('^https?://([^/%?#]+)')
        if not isAllowedYoutubeHost(host) then
            return nil
        end
    end

    return url
end

CreateThread(function()
    Wait(500)
    initFramework()

    for _, playerId in pairs(GetPlayers()) do
        sendToken(playerId)
    end
end)

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= 'qbx_core' and resourceName ~= 'qb-core' and resourceName ~= 'es_extended' then return end

    Wait(500)
    initFramework()
end)

RegisterNetEvent('bg_video:requestToken', function()
    sendToken(source)
end)

AddEventHandler('playerJoining', function()
    local src = source

    CreateThread(function()
        Wait(2500)
        sendToken(src)
    end)
end)

AddEventHandler('esx:playerLoaded', function(playerId)
    sendToken(playerId)
end)

AddEventHandler('QBCore:Server:PlayerLoaded', function(player)
    local src = source

    if type(player) == 'table' and player.PlayerData and player.PlayerData.source then
        src = player.PlayerData.source
    end

    sendToken(src)
end)

RegisterNetEvent('QBCore:Server:OnPlayerLoaded', function()
    sendToken(source)
end)

RegisterCommand(Config.Command or 'broadcastvideo', function(source)
    if source == 0 then
        print('[bg_video] Questo comando deve essere eseguito in game da un player autorizzato.')
        return
    end

    if not hasFrameworkPermission(source) then
        notify(source, 'Non hai i permessi per questo comando.', 'error')
        return
    end

    sendToken(source)
    TriggerClientEvent('bg_video:openInput', source)
end, false)

RegisterNetEvent('bg_video:submitUrl', function(url)
    local src = source

    if not hasFrameworkPermission(src) then
        debugPrint(('submitUrl negato a source %s'):format(src))
        return
    end

    local cleanUrl = sanitizeUrl(url)
    if not cleanUrl then
        notify(src, 'Devi inserire un URL YouTube HTTPS valido.', 'error')
        return
    end

    TriggerClientEvent('bg_video:playAll', -1, cleanUrl, securityToken)
end)
