local playerTags = {} -- This table will now store tags for all players

RegisterCommand("tags", function()
    TriggerServerEvent("headtags:requestTags")
end)

RegisterNetEvent("headtags:sendTags", function(tags)
    if #tags == 0 then
        lib.notify({title = "Headtags", description = "No tags available for your roles.", type = "error"})
        return
    end

    local options = {}
    for _, tag in ipairs(tags) do
        table.insert(options, {label = tag, value = tag})
    end

    table.insert(options, {label = "Remove Tag", value = "remove"})

    local choice = lib.inputDialog("Select Your Headtag", {
        {type = 'select', label = 'Choose Tag', options = options, required = true}
    })

    if choice and choice[1] then
        if choice[1] == "remove" then
            TriggerServerEvent("headtags:setTag", nil)
        else
            TriggerServerEvent("headtags:setTag", choice[1])
        end
    end
end)

-- The event now receives the source and the tag
RegisterNetEvent("headtags:updateTag", function(src, tag)
    playerTags[src] = tag
    if GetPlayerServerId(PlayerId()) == src then
        if tag == nil then
            lib.notify({title = "Headtags", description = "Headtag has been removed.", type = "success"})
        else
            lib.notify({title = "Headtags", description = "Headtag set to: " .. tag, type = "success"})
        end
    end
end)

CreateThread(function()
    while true do
        Wait(0)
        -- Iterate over all players to draw their tags
        for _, playerId in ipairs(GetActivePlayers()) do
            local playerSrc = GetPlayerServerId(playerId)
            local ped = GetPlayerPed(playerId)
            
            -- Check if a tag exists for this player
            if playerTags[playerSrc] then
                local coords = GetEntityCoords(ped)
                DrawText3D(coords.x, coords.y, coords.z + 1.2, playerTags[playerSrc])
            end
        end
    end
end)

function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local camCoords = GetGameplayCamCoords()
    local dist = #(vec3(x, y, z) - camCoords)

    if onScreen then
        local scale = (1 / dist) * 2
        local fov = (1 / GetGameplayCamFov()) * 100
        scale = scale * fov

        SetTextScale(0.0 * scale, 0.80 * scale)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextCentre(true)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end