Config = {}

Config.MenuTitle = "MENU PERSONNEL"
Config.Banner = "banner.png"

Config.Menus = {
    ['main'] = {
        title = "Menu Personnel",
        items = {
            { label = "Portefeuille", action = "submenu", value = "wallet", desc = "Voir votre argent, job et licences" },
            { label = "Animations", action = "submenu", value = "animations", desc = "Exprimer vos émotions" },
            { label = "Interactions", action = "submenu", value = "interaction", desc = "Mes factures, Citoyens, Monde" },
            { label = "Gestion Entreprise", action = "submenu", value = "boss_menu", desc = "Gérer vos employés et vos comptes", bossOnly = true },
            { label = "Véhicule", action = "submenu", value = "vehicle", desc = "Contrôles du véhicule actuel" },
            { label = "Préférences", action = "submenu", value = "settings", desc = "Paramètres du menu et ATH" },
        }
    },
    ['wallet'] = {
        title = "Portefeuille",
        items = {
            { label = "Argent Liquide", action = "info", value = "money", rightLabel = "0$" },
            { label = "Compte Bancaire", action = "info", value = "bank", rightLabel = "0$" },
            { label = "Argent Sale", action = "info", value = "black_money", rightLabel = "0$" },
            { label = "Métier", action = "info", value = "job", rightLabel = "Chômeur" },
            { label = "Organisation", action = "info", value = "job2", rightLabel = "Aucune" },
        }
    },
    ['interaction'] = {
        title = "Interactions",
        items = {
            { label = "Navigation GPS", action = "submenu", value = "gps_menu", desc = "Points d'intérêt importants" },
            { label = "Mes Factures", action = "submenu", value = "my_billing", desc = "Voir et payer vos factures impayées" },
            { label = "Donner de l'argent", action = "inter_give_money", desc = "Donner du cash au joueur en face" },
            { label = "Fouiller", action = "inter_search", desc = "Fouiller la personne en face" },
        }
    },
    ['gps_menu'] = {
        title = "Navigation GPS",
        items = {
            { label = "Hôpital Central", action = "gps", value = {x = 300.7, y = -584.6, z = 43.3}, desc = "Mettre un point vers l'hôpital" },
            { label = "Commissariat (Mission Row)", action = "gps", value = {x = 441.2, y = -982.5, z = 30.7}, desc = "Mettre un point vers la police" },
            { label = "Concessionnaire", action = "gps", value = {x = -56.7, y = -1096.3, z = 26.4}, desc = "Acheter un véhicule" },
            { label = "Magasin de vêtements", action = "gps", value = {x = 425.1, y = -806.2, z = 29.5}, desc = "Changer de tenue" },
            { label = "Garage Central", action = "gps", value = {x = 215.1, y = -791.2, z = 30.8}, desc = "Sortir vos véhicules" },
            { label = "Supprimer le point GPS", action = "gps", value = "cancel", desc = "Retirer le point actuel" },
        }
    },
    ['animations'] = {
        title = "Animations",
        items = {
            { label = "Annuler l'animation", action = "anim_cancel", desc = "S'arrêter immédiatement" },
            { label = "Croiser les bras", action = "anim", value = {"amb@world_human_hang_out_street@male_c@base", "base"}, desc = "" },
            { label = "Faire un signe", action = "anim", value = {"anim@mp_player_intupperwave", "idle_a"}, desc = "" },
            { label = "Danser (Disco)", action = "anim", value = {"anim@mp_player_intcelebrationmale@uncle_disco", "uncle_disco"}, desc = "" },
            { label = "Se rendre", action = "anim", value = {"random@arrests@busted", "idle_a"}, desc = "" },
            { label = "S'asseoir (Sol)", action = "anim", value = {"amb@world_human_picnic@male@base", "base"}, desc = "" },
            { label = "Se reposer (Sol)", action = "anim", value = {"amb@world_human_sunbathe@male@back@base", "base"}, desc = "" },
        }
    },
    ['boss_menu'] = {
        title = "Gestion Entreprise",
        items = {
            { label = "Recruter", action = "boss_recruit", desc = "Recruter la personne en face" },
            { label = "Promouvoir", action = "boss_promote", desc = "Promouvoir un employé" },
            { label = "Virer", action = "boss_fire", desc = "Renvoyer un employé" },
            { label = "Compte Entreprise", action = "info", value = "society_money", rightLabel = "0$", desc = "Argent disponible" },
        }
    },
    ['my_billing'] = {
        title = "Mes Factures",
        items = {
            { label = "Aucune facture", action = "none", desc = "Vous n'avez aucune dette à payer." },
        }
    },
    ['vehicle'] = {
        title = "Gestion Véhicule",
        items = {
            { label = "Démarrer/Arrêter le moteur", action = "veh_engine", desc = "Allumer ou éteindre le moteur" },
            { label = "Ouvrir/Fermer le Coffre", action = "veh_door", value = 5, desc = "Gérer l'ouverture du coffre" },
            { label = "Ouvrir/Fermer le Capot", action = "veh_door", value = 4, desc = "Gérer l'ouverture du capot" },
            { label = "Limiteur 50 km/h", action = "veh_limit", value = 50, desc = "Brider la vitesse en ville" },
            { label = "Limiteur 80 km/h", action = "veh_limit", value = 80, desc = "Brider la vitesse sur route" },
            { label = "Désactiver Limiteur", action = "veh_limit", value = 0, desc = "Retirer le bridage" },
        }
    },
    ['settings'] = {
        title = "Préférences",
        items = {
            { label = "Mode Cinématique", action = "toggle", value = "cinema_mode", desc = "Désactiver tout l'ATH pour l'immersion" },
            { label = "Afficher mon ID", action = "toggle", value = "show_id", desc = "Afficher votre ID au dessus de votre tête" },
            { label = "Afficher la Mini-Map", action = "toggle", value = "show_map", desc = "Afficher ou cacher le radar en bas à gauche" },
            { label = "Style de marche", action = "submenu", value = "walking_style", desc = "Changer votre façon de marcher" },
        }
    },
    ['walking_style'] = {
        title = "Styles de marche",
        items = {
            { label = "Normal", action = "walk", value = nil, desc = "Style de marche par défaut" },
            { label = "Gangster", action = "walk", value = "move_m@gangster@var_i", desc = "Style de marche gangster" },
            { label = "Pressé", action = "walk", value = "move_m@quick", desc = "Style de marche pressé" },
            { label = "Blessé", action = "walk", value = "move_m@injured", desc = "Style de marche blessé" },
            { label = "Costaud", action = "walk", value = "move_m@brave", desc = "Style de marche imposant" },
            { label = "Féminin", action = "walk", value = "move_f@sassy", desc = "Style de marche féminin" },
        }
    },
}
