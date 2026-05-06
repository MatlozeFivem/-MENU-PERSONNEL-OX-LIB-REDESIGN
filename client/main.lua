ESX = exports["es_extended"]:getSharedObject()

local menuOpen = false
local cinemaMode = false
local engineOff = false
local showId = false
local showMap = true
local savedPlayerData = {}


function getFilteredConfig(playerData)
    local filtered = {}
    for menuId, menuData in pairs(Config.Menus) do
        filtered[menuId] = { title = menuData.title, items = {} }
        for _, item in ipairs(menuData.items) do
            local show = true
            if item.bossOnly then
                if playerData.job_grade_name ~= 'boss' and playerData.job2_grade_name ~= 'boss' then
                    show = false
                end
            end
            if show then
                table.insert(filtered[menuId].items, item)
            end
        end
    end
    return filtered
end


RegisterCommand('openmenuf5', function()
    if not menuOpen then
        ESX.TriggerServerCallback('md_menuf5:getPlayerData', function(data)
            if data then
                menuOpen = true
                data.myId = GetPlayerServerId(PlayerId())
                savedPlayerData = data
                local filteredConfig = getFilteredConfig(data)
                SendNUIMessage({ 
                    action = 'openMenu',
                    config = filteredConfig,
                    playerData = data
                })
                SetNuiFocus(false, false)
            end
        end)
    else
        menuOpen = false
        SendNUIMessage({ action = 'closeMenu' })
        SetNuiFocus(false, false)
    end
end, false)

RegisterKeyMapping('openmenuf5', 'Ouvrir le menu personnel', 'keyboard', 'F5')

RegisterNUICallback('closeMenu', function(data, cb)
    menuOpen = false
    SetNuiFocus(false, false)
    cb({})
end)


RegisterNUICallback('setModalFocus', function(data, cb)
    SetNuiFocus(data.status, data.status)
    cb({})
end)

RegisterNUICallback('playSound', function(data, cb)
    if data.sound == 'UPDOWN' then
        PlaySoundFrontend(-1, "NAV_UP_DOWN", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
    elseif data.sound == 'SELECT' then
        PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
    elseif data.sound == 'BACK' then
        PlaySoundFrontend(-1, "QUIT", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
    end
    cb({})
end)

RegisterNUICallback('selectItem', function(data, cb)
    local action = data.action
    local value = data.value
    local playerPed = PlayerPedId()

    
    if action == 'anim' then
        local dict = value[1]
        local anim = value[2]
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do Wait(10) end
        TaskPlayAnim(playerPed, dict, anim, 8.0, -8.0, -1, 1, 0, false, false, false)
        RemoveAnimDict(dict)
    elseif action == 'anim_cancel' then
        ClearPedTasks(playerPed)

    
    elseif action == 'gps' then
        if value == "cancel" then
            ClearGpsPlayerWaypoint()
            SetWaypointOff()
            ESX.ShowNotification("~r~Point GPS supprimé")
        else
            ClearGpsPlayerWaypoint()
            SetNewWaypoint(value.x, value.y)
            ESX.ShowNotification("~g~Point GPS mis sur votre carte")
        end
        SendNUIMessage({ action = 'closeMenu' })
        menuOpen = false

    
    elseif action == 'copy_discord' then
        SendNUIMessage({ action = 'openUrl', url = value })
        
        TriggerEvent('chat:addMessage', {
            color = { 88, 101, 242 },
            multiline = true,
            args = { "Discord", "Lien de notre serveur : " .. value }
        })
        ESX.ShowNotification("~b~Lien envoyé dans votre chat (T)")

    
    elseif action == 'boss_recruit' then
        local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
        if closestPlayer ~= -1 and closestDistance <= 3.0 then
            TriggerServerEvent('md_menuf5:boss_recruit', GetPlayerServerId(closestPlayer))
        else
            ESX.ShowNotification("~r~Aucun joueur à proximité")
        end

    
    elseif action == 'submenu' and value == 'my_billing' then
        ESX.TriggerServerCallback('md_menuf5:getInvoices', function(invoices)
            local items = {}
            if #invoices > 0 then
                for i=1, #invoices do
                    table.insert(items, {
                        label = invoices[i].label,
                        rightLabel = invoices[i].amount .. "$",
                        action = "pay_invoice",
                        value = invoices[i].id,
                        desc = "Cliquez pour payer cette facture"
                    })
                end
            else
                table.insert(items, { label = "Aucune facture", action = "none", desc = "Vous êtes à jour !" })
            end
            SendNUIMessage({ action = 'updateSubmenu', menuId = 'my_billing', items = items })
        end)
    elseif action == 'pay_invoice' then
        TriggerServerEvent('md_menuf5:payInvoice', value)
        SendNUIMessage({ action = 'closeMenu' })
        menuOpen = false

    
    elseif action == 'veh_engine' then
        local vehicle = GetVehiclePedIsIn(playerPed, false)
        if vehicle ~= 0 then
            engineOff = not engineOff
            SetVehicleEngineOn(vehicle, not engineOff, false, true)
        end
    elseif action == 'veh_door' then
        local vehicle = GetVehiclePedIsIn(playerPed, false)
        if vehicle ~= 0 then
            local door = tonumber(value)
            if GetVehicleDoorAngleRatio(vehicle, door) > 0 then SetVehicleDoorShut(vehicle, door, false) else SetVehicleDoorOpen(vehicle, door, false, false) end
        end
    elseif action == 'veh_limit' then
        local vehicle = GetVehiclePedIsIn(playerPed, false)
        if vehicle ~= 0 then
            local speed = tonumber(value)
            if speed == 0 then SetEntityMaxSpeed(vehicle, GetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveMaxFlatVel")) else SetEntityMaxSpeed(vehicle, speed / 3.6) end
        end

   
    elseif action == 'toggle' then
        if value == 'cinema_mode' then
            cinemaMode = not cinemaMode
            SendNUIMessage({ action = 'setCinemaMode', status = cinemaMode })
            DisplayRadar(not cinemaMode)
            TriggerEvent('es:setMoneyDisplay', cinemaMode and 0.0 or 1.0)
            TriggerEvent('esx_status:setDisplay', cinemaMode and 0.0 or 1.0)
        elseif value == 'show_id' then
            showId = not showId
            ESX.ShowNotification("Affichage ID : "..(showId and "~g~Activé" or "~r~Désactivé"))
        elseif value == 'show_map' then
            showMap = not showMap
            DisplayRadar(showMap)
        end
    elseif action == 'walk' then
        if value == nil then
            ResetPedMovementClipset(playerPed, 0.0)
        else
            RequestAnimSet(value)
            while not HasAnimSetLoaded(value) do Wait(0) end
            SetPedMovementClipset(playerPed, value, 0.2)
        end
    end
    cb({})
end)


function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end


Citizen.CreateThread(function()
    while true do
        local wait = 500
        local playerPed = PlayerPedId()
        
        if engineOff then
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            if vehicle ~= 0 and GetPedInVehicleSeat(vehicle, -1) == playerPed then
                SetVehicleEngineOn(vehicle, false, false, true)
            end
        end

        if showId then
            wait = 0
            local coords = GetEntityCoords(playerPed)
            DrawText3D(coords.x, coords.y, coords.z + 1.0, "ID: "..GetPlayerServerId(PlayerId()))
        end

        if cinemaMode then
            wait = 0
            HideHudAndRadarThisFrame()
            HideHelpTextThisFrame()
        end

        if menuOpen then
            wait = 0
            if IsControlJustPressed(0, 172) then SendNUIMessage({ action = 'keyUp' }) end
            if IsControlJustPressed(0, 173) then SendNUIMessage({ action = 'keyDown' }) end
            if IsControlJustPressed(0, 18) or IsControlJustPressed(0, 176) then SendNUIMessage({ action = 'keyEnter' }) end
            if IsControlJustPressed(0, 177) or IsControlJustPressed(0, 200) then SendNUIMessage({ action = 'keyBack' }) end
        end
        Wait(wait)
    end
end)
