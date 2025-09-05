local json = require("json")

local playerTags = {} -- Add a table to store the tags for each player

local function GetDiscordRoles(discordId, cb)
    local url = ("https://discord.com/api/guilds/%s/members/%s"):format(Config.GuildID, discordId)

    PerformHttpRequest(url, function(code, data, headers)
        if code ~= 200 then
            print(("^1[HeadTags]^0 Failed to fetch roles for %s, code %s"):format(discordId, code))
            cb({})
            return
        end

        local member = json.decode(data)
        cb(member.roles or {})
    end, "GET", "", {
        ["Authorization"] = "Bot " .. Config.BotToken
    })
end

local function GetDiscordIdentifier(src)
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:find("discord:") then
            return id:gsub("discord:", "")
        end
    end
    return nil
end

RegisterNetEvent("headtags:requestTags", function()
    local src = source
    local discordId = GetDiscordIdentifier(src)
    if not discordId then
        TriggerClientEvent("headtags:sendTags", src, {})
        return
    end

    GetDiscordRoles(discordId, function(roles)
        local tags = {}
        for _, roleId in ipairs(roles) do
            if Config.RoleTags[roleId] then
                table.insert(tags, Config.RoleTags[roleId])
            end
        end
        TriggerClientEvent("headtags:sendTags", src, tags)
    end)
end)

RegisterNetEvent("headtags:setTag", function(tag)
    local src = source
    print(("^2[HeadTags]^0 %s chose tag: %s"):format(GetPlayerName(src), tag))

    playerTags[src] = tag
    
    -- This event should now be triggered for all players, not just the one who set the tag.
    TriggerClientEvent("headtags:updateTag", -1, src, tag)
end)

RegisterCommand("refreshperms", function(src, args, raw)
    if src == 0 then
        print("^1[HeadTags]^0 You can't use this from console.")
        return
    end

    local discordId = GetDiscordIdentifier(src)
    if not discordId then
        TriggerClientEvent("headtags:sendTags", src, {})
        return
    end

    GetDiscordRoles(discordId, function(roles)
        local tags = {}
        for _, roleId in ipairs(roles) do
            if Config.RoleTags[roleId] then
                table.insert(tags, Config.RoleTags[roleId])
            end
        end

        TriggerClientEvent("headtags:sendTags", src, tags)
        TriggerClientEvent("ox_lib:notify", src, {
            title = "Headtags",
            description = "Your permissions have been refreshed.",
            type = "success"
        })
    end)
end, false)