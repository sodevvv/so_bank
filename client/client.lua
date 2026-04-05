local banks = {
    peds = {}
}

CreateThread(function ()
     for k,v in ipairs(MainConfig.banks.pedsConfig) do
         RequestModel(GetHashKey(v.pedModel))
         while not HasModelLoaded(GetHashKey(v.pedModel)) do
             Wait(1)
         end

         local ped = CreatePed(4, GetHashKey(v.pedModel), v.pedCoords, false, true)
         SetEntityInvincible(ped, true)
         SetBlockingOfNonTemporaryEvents(ped, true)
         FreezeEntityPosition(ped, true)

         table.insert(banks.peds, ped)
     end
end)


AddEventHandler("onResourceStop", function ()

    for _, ped in ipairs(banks.peds) do
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end
end)


function banks:MainMenu()
    local options = {}
    ESX.TriggerServerCallback(GetCurrentResourceName() .. ':isPlayerRegisterInBank', function (isRegister)
        if isRegister then
            table.insert(options, {
                title = 'Argent en banque',
                icon = 'fa-solid fa-credit-card',
                description = "Obtenir votre argent en banque",
                onSelect = function ()
                    TriggerServerEvent(GetCurrentResourceName() .. ':GetPlayerMoney')
                end
            })

         
            table.insert(options, {
                title = "Ajouter de l'argent en banque",
                icon = "fa-solid fa-money-bill-trend-up",
                description = "Ajouter de l'argent dans votre compte en banque",
                onSelect = function ()
                    local input =  lib.inputDialog('Ajouter de l\'argent a votre compte' ,{
                        {type = 'number', label = 'Argent a deposer', description = 'Exemple - 1000$', icon = 'fa-solid fa-wallet'},
                    })


                    if input then
                        local MoneyToDeposit  = input[1]
                        TriggerServerEvent(GetCurrentResourceName() ..':AddMoneyToBank', MoneyToDeposit)
                    end
                end
            })

            table.insert(options, {
                title = "Retirée de l'argent en banque",
                icon = "fa-solid fa-sack-dollar",
                description = "Retirée de l'argent de la banque",
                onSelect = function()
                    local input =  lib.inputDialog('Retirée de l\'argent a votre compte' ,{
                        {type = 'number', label = 'Argent a retirée', description = 'Exemple - 1000$', icon = 'fa-solid fa-wallet'},
                    })


                    if input then
                        local MoneyToRemove  = input[1]
                        TriggerServerEvent(GetCurrentResourceName() ..':RemmoveMoneyToBank', MoneyToRemove)
                    end
                end
            })
        else
            table.insert(options, {
                title = "Crée une carte",
                icon = "fa-brands fa-cc-visa",
                description = ("Crée votre carte bancaire au prix de : %s $ "):format(MainConfig.cardPrice),
                onSelect = function()
                    TriggerServerEvent(GetCurrentResourceName() .. ':BuyCard')
                end
            })
            end

        lib.registerContext({
            id = "Banks_MainMenu",
            title = "Banque - MainMenu",
            options = options
        })

        lib.showContext("Banks_MainMenu")
    end)
end

for k,v in ipairs(MainConfig.banks.bankCoords) do
    exports.ox_target:addBoxZone({
        name = "bank_target",
        coords = v,
        options = {
            {
                label = "Ouvrir le menu banque",
                icon = "fa-solid fa-building-columns",
                onSelect = function()
                    banks:MainMenu()
                end
            }
        }
    })
end