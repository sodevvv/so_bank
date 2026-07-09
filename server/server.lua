function SendLog(logType, data)
    local cfg = MainConfig.webhooks[logType]

    if cfg then
        local payload = cfg.format(data)
        PerformHttpRequest(cfg.webhook, function(err, text, headers)
        end, 'POST', json.encode(payload), {
            ['Content-Type'] = 'application/json'
        })
    end
end

ESX.RegisterServerCallback(GetCurrentResourceName() .. ':isPlayerRegisterInBank', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        MySQL.scalar('SELECT has_card FROM users WHERE identifier = ?', {xPlayer.identifier}, function(hasCard)
            if hasCard == 1 or hasCard == true then
                cb(true)
            else
                cb(false)
            end
        end)
    end
end)


RegisterServerEvent(GetCurrentResourceName() .. ':BuyCard')
AddEventHandler(GetCurrentResourceName() .. ':BuyCard', function ()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer  then
        local playerMoney = xPlayer.getMoney()
        local cardPrice = MainConfig.cardPrice

        if playerMoney >= cardPrice then
            MySQL.query('SELECT has_card FROM users WHERE identifier = ?', {xPlayer.identifier}, function(result)
                if result and result[1] then
                    local hasCard = result[1].has_card

                    if hasCard == 1 then
                        TriggerClientEvent('esx:showNotification', source, "~r~Erreur:~s~ Vous avez déjà une carte.")
                        return
                    end

                    xPlayer.removeMoney(cardPrice)
                    MySQL.update('UPDATE users SET has_card = 1 WHERE identifier = ?', {xPlayer.identifier})
                    TriggerClientEvent('esx:showNotification', source, "~g~Succès:~s~ Vous avez acheté une carte.")
                end
            end)

        else
            TriggerClientEvent('esx:showNotification', source, "~r~Erreur:~s~ Vous n'avez pas assez d'argent.")
        end
    end
end)


RegisterServerEvent(GetCurrentResourceName() .. ':GetPlayerMoney')
AddEventHandler(GetCurrentResourceName() .. ':GetPlayerMoney', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        local bankMoney = xPlayer.getAccount('bank').money
        TriggerClientEvent('esx:showNotification', source, 'Vous avez (~b~' .. bankMoney .. '~g~$~w~) en banque')
    end
end)


RegisterServerEvent(GetCurrentResourceName() .. ':AddMoneyToBank')
AddEventHandler(GetCurrentResourceName() .. ':AddMoneyToBank', function (Money)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        if xPlayer.getMoney() >= Money then
            MySQL.scalar('SELECT has_card FROM users WHERE identifier = ?', {xPlayer.identifier}, function(hasCard)
                if hasCard == 1 or hasCard == true then

                    xPlayer.removeMoney(Money)
                    xPlayer.addAccountMoney('bank', Money)

                    SendLog("AddMoney", {
                        playerName = xPlayer.getName(),
                        playerId = source,
                        message = ("A déposé %s$ en banque"):format(Money)
                    })

                    TriggerClientEvent('esx:showNotification', source, 'Vous avez ajouté (~b~' .. Money .. '~g~$~w~) en banque')
                else
                    TriggerClientEvent('esx:showNotification', source, "~r~Erreur:~s~ Vous n'avez pas de carte bancaire.")
                end
            end)
        else
            TriggerClientEvent('esx:showNotification', source, "~r~Erreur:~s~ Vous n'avez pas assez d'argent.")
        end
    end
end)

RegisterServerEvent(GetCurrentResourceName()  .. ':RemmoveMoneyToBank')
AddEventHandler(GetCurrentResourceName() .. ':RemmoveMoneyToBank', function (Money)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer  then
        if xPlayer.getAccount('bank').money >= Money then
            MySQL.scalar('SELECT has_card FROM users WHERE identifier = ?', {xPlayer.identifier}, function(hasCard)
                if hasCard == 1 or hasCard == true then
                    xPlayer.removeAccountMoney('bank', Money)
                    xPlayer.addMoney(Money)

                    TriggerClientEvent('esx:showNotification', source, 'vous avez retirée (~b~' .. Money .. '~g~$~w~) de la  banque ')
                    SendLog("RemoveMoney", {
                        playerName = xPlayer.getName(),
                        playerId = source,
                        message = ("A retiré %s$ de la banque"):format(Money)
                    })

                else
                end
            end)

        else
            TriggerClientEvent('esx:showNotification', source, "~r~Erreur:~s~ La banque a pas assez d'argent.")
        end
    end
end)
