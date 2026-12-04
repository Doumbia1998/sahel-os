// Disposition par défaut du bureau Sahel OS, inspirée de Windows :
// une seule barre des tâches en bas de l'écran avec, de gauche à droite,
// le menu Démarrer, les applications épinglées/ouvertes, la zone de
// notification, l'horloge et le bouton « Afficher le bureau ».

// Fond d'écran sur tous les bureaux
var bureaux = desktopsForActivity(currentActivity());
for (var i = 0; i < bureaux.length; i++) {
    var d = bureaux[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/SahelOS/");
}

// Barre des tâches
var barre = new Panel;
barre.location = "bottom";
barre.height = 2 * Math.floor(gridUnit * 2.6 / 2);
try { barre.floating = false; } catch (e) { /* ancienne version de Plasma */ }

// Menu Démarrer, avec le logo Sahel OS
var menu = barre.addWidget("org.kde.plasma.kickoff");
menu.currentConfigGroup = ["General"];
menu.writeConfig("icon", "sahel-os");
menu.writeConfig("favoritesPortedToKAstats", "true");

// Applications épinglées (comme sur Windows)
var taches = barre.addWidget("org.kde.plasma.icontasks");
taches.currentConfigGroup = ["General"];
taches.writeConfig("launchers", [
    "applications:org.kde.dolphin.desktop",
    "applications:firefox-esr.desktop",
    "applications:libreoffice-writer.desktop",
    "applications:org.kde.discover.desktop",
    "applications:systemsettings.desktop"
]);

barre.addWidget("org.kde.plasma.marginsseparator");
barre.addWidget("org.kde.plasma.systemtray");

var horloge = barre.addWidget("org.kde.plasma.digitalclock");
horloge.currentConfigGroup = ["Appearance"];
horloge.writeConfig("showDate", "true");
horloge.writeConfig("dateDisplayFormat", "BelowTime");

barre.addWidget("org.kde.plasma.showdesktop");
