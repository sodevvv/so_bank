local MainConfig<const> = {
    cardPrice = 50,
    banks = {
        pedsConfig = {
            {
                pedModel = "s_m_y_devinsec_01",
                pedCoords = vec4(149.40734863281, -1042.1529541016, 28.367986679077, 337.79244995117),
            }
        },

        bankCoords = {
            vec3(149.77783203125, -1041.484375, 29.615829467773)
        }
    },
    webhooks = {
        AddMoney = {
            webhook = "METTEZ VOTRE WEBHOOK",
            format = function(data)
                return {
                    username = "Banque - Logs",
                    embeds = {{
                                  title = "Ajout d'argent ",
                                  description = ("**Nom du joueur :** %s (ID: %s)\n**Message :** %s") :format(data.playerName, data.playerId, data.message),
                                  color = 3066993
                              }}
                }
            end
        },

        RemoveMoney = {
            webhook = "METTEZ VOTRE WEBHOOK",
            format = function(data)
                return {
                    username = "Banque - Logs",
                    embeds = {{
                                  title = "Retrait d'argent",
                                  description = ("**Nom du joueur :** %s (ID: %s)\n**Message :** %s"):format(data.playerName, data.playerId, data.message), color = 15158332
                              }}
                }
            end
        },
    },

}

_ENV.MainConfig = MainConfig
