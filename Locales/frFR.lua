if GetLocale() ~= "frFR" then
    return
end

local _, ns = ...

ns.Translation = {
    ["/mye minimap: hide this icon"] = "/mye minimap : cacher cette icône",
    ["Commands: /mye (show or hide), lock, scale 0.5-2, reset, minimap, demo, options."] =
        "Commandes : /mye (afficher ou cacher), lock, scale 0.5-2, reset, minimap, demo, options.",
    ["DPS"] = "DPS",
    ["Damage meter unavailable."] = "Compteur de dégâts indisponible.",
    ["Damage"] = "Dégâts",
    ["Demo dungeon"] = "Donjon de démo",
    ["Demo off."] = "Démo désactivée.",
    ["Demo on: /mye demo again to turn it off."] = "Démo activée : /mye demo à nouveau pour l'arrêter.",
    ["Drag: move this icon"] = "Glisser : déplacer cette icône",
    ["Left-click: show or hide the window"] = "Clic gauche : afficher ou cacher la fenêtre",
    ["Minimap icon hidden. Type /mye minimap to bring it back."] =
        "Icône de la minicarte cachée. Tapez /mye minimap pour la faire revenir.",
    ["No damage yet."] = "Pas encore de dégâts.",
    ["No flask"] = "Sans flacon",
    ["No food"] = "Sans nourriture",
    ["Right-click: options"] = "Clic droit : options",
    ["Show the window"] = "Afficher la fenêtre",
    ["Shows or hides the window, like /mye and the minimap icon."] =
        "Affiche ou cache la fenêtre, comme /mye et l'icône de la minicarte.",
    ["Lock the window"] = "Verrouiller la fenêtre",
    ["Keeps the window from moving when dragged."] = "Empêche la fenêtre de bouger quand on la fait glisser.",
    ["Window scale"] = "Taille de la fenêtre",
    ["The window's size, in percent."] = "La taille de la fenêtre, en pourcentage.",
    ["Minimap icon"] = "Icône de la minicarte",
    ["Shows Mythic Essentials's icon on the edge of the minimap."] =
        "Affiche l'icône de Mythic Essentials au bord de la minicarte.",
    ["Class colours"] = "Couleurs de classe",
    ["Each DPS bar in its player's class colour. Off: every bar in the bar colour."] =
        "Chaque barre de DPS à la couleur de classe de son joueur. Décoché : toutes les barres à la couleur des barres.",
    ["Bar colour"] = "Couleur des barres",
    ["The colour of the enemy forces bar, and of the DPS bars when class colours are off."] =
        "La couleur de la barre des forces ennemies, et des barres de DPS quand les couleurs de classe sont décochées.",
    ["Consumables outside heroic"] = "Consommables hors héroïque",
    ["Shows the players without flask or food everywhere. Off: only in heroic and harder (mythic, Mythic+, heroic and mythic raids)."] =
        "Affiche partout les joueurs sans flacon ou sans nourriture. Décoché : seulement en héroïque et au-dessus (mythique, Mythique+, raids héroïques et mythiques).",
    ["Window locked."] = "Fenêtre verrouillée.",
    ["Window unlocked: drag it to move it."] = "Fenêtre déverrouillée : faites-la glisser pour la déplacer.",
}
