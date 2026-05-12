local authorizedToken = nil
local showingVideo = false


local function requestToken()
    TriggerServerEvent('bg_video:requestToken')
end

CreateThread(function()
    Wait(1000)
    requestToken()
end)

AddEventHandler('onClientResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end

    Wait(1000)
    requestToken()
end)

RegisterNetEvent('esx:playerLoaded', requestToken)
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', requestToken)

RegisterNetEvent('bg_video:receiveToken')
AddEventHandler('bg_video:receiveToken', function(token)
    authorizedToken = token
end)

RegisterNetEvent('bg_video:openInput')
AddEventHandler('bg_video:openInput', function()
    local input = lib.inputDialog('Broadcast Video', {
        { type = 'input', label = 'URL del video', placeholder = 'https://...', required = true }
    })

    if not input then return end
    TriggerServerEvent('bg_video:submitUrl', input[1])
end)

RegisterNetEvent('bg_video:playAll')
AddEventHandler('bg_video:playAll', function(url, token)
    if token ~= authorizedToken then
        --print('[PROTEZIONE] Tentativo di apertura UI video senza token valido!')
        return
    end

    SetNuiFocus(true, true)
    showingVideo = true

    SendNUIMessage({
        action = 'playVideo',
        video = url,
        token = token
    })
end)

RegisterNUICallback('close', function(data, cb)
    SetNuiFocus(false, false)
    showingVideo = false
    cb({})
end)

CreateThread(function()
    while true do
        if showingVideo then
            DisableAllControlActions(0)
        end
        Wait(0)
    end
end)
