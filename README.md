# Sahel OS

**Sahel OS** est un système d'exploitation basé sur **Debian 13 « trixie »**, avec un
bureau **KDE Plasma** organisé comme Windows : une barre des tâches en bas, un menu
Démarrer à gauche, l'horloge et les notifications à droite.

Ce dépôt ne contient pas le système lui‑même : il contient la **recette** qui permet
de le fabriquer. À partir de cette recette, l'outil officiel de Debian
**live-build** télécharge les paquets Debian, les assemble, applique la
personnalisation Sahel OS et produit un fichier **ISO** : une image que l'on peut
mettre sur une clé USB, essayer sans rien installer, puis installer sur un PC.

> Version actuelle : **1.0 (première version)**. Elle a été écrite et vérifiée
> (scripts, fichiers de configuration, images), mais l'ISO n'a pas encore été
> construite une première fois. Voir « Première construction » plus bas.

---

## Ce que contient Sahel OS 1.0

| Élément | Contenu |
|---|---|
| Base | Debian 13 « trixie » (stable), 64 bits (amd64), mises à jour de sécurité activées |
| Bureau | KDE Plasma 6, disposition « façon Windows » (thème global « Sahel OS ») |
| Écran de connexion | SDDM (thème Breeze) avec le fond d'écran Sahel OS |
| Démarrage | Écran de démarrage Plymouth « Sahel OS » (logo animé), menu GRUB nommé « Sahel OS » |
| Installateur | Calamares aux couleurs de Sahel OS, icône « Installer Sahel OS » sur le bureau |
| Internet | Firefox ESR (en français) |
| Bureautique | LibreOffice Writer, Calc, Impress (en français) |
| Multimédia | VLC, Elisa (musique), Gwenview (images), Okular (PDF) |
| Outils | Dolphin (fichiers), Konsole (terminal), Kate (texte), Ark (archives), Spectacle (captures), KCalc, Gestionnaire de partitions |
| Logiciels | Discover, la logithèque, avec Flatpak |
| Téléphone | KDE Connect (fichiers, notifications et presse-papiers partagés avec votre téléphone) |
| Assistance | RustDesk (prise en main à distance, pour aider ou se faire aider) |
| Langue | Français par défaut (clavier AZERTY, fuseau Europe/Paris) |
| Pilotes | Micrologiciels (firmware) non libres inclus pour le Wi‑Fi et les cartes graphiques courantes |

Le système se présente comme « Sahel OS » partout : nom du système (`/etc/os-release`),
nom de l'ordinateur (`sahel-os`), menu de démarrage, installateur, fond d'écran et logo.

---

## Organisation des fichiers

```
sahel-os/
├── build.sh                    ← le script à lancer pour fabriquer l'ISO
├── auto/
│   ├── config                  ← les réglages principaux (version de Debian, nom de l'ISO, langue…)
│   ├── build                   ← lance la construction et garde un journal (build.log)
│   └── clean                   ← remet tout à zéro
├── config/
│   ├── package-lists/          ← la liste des logiciels installés (un fichier par thème)
│   ├── hooks/normal/           ← scripts lancés pendant la construction (nom du système, Plymouth, Calamares)
│   └── includes.chroot/        ← fichiers copiés tels quels dans le système (thème, logo, réglages KDE…)
├── artwork/generate.py         ← fabrique le logo et les fonds d'écran (modifiez les couleurs ici)
└── .github/workflows/          ← construction automatique de l'ISO sur GitHub
```

Pour **ajouter un logiciel**, ajoutez son nom de paquet Debian sur une nouvelle ligne dans
un fichier de `config/package-lists/` (cherchez les noms sur https://packages.debian.org).

Pour **changer le logo ou les couleurs**, modifiez les couleurs en haut de
`artwork/generate.py`, puis lancez `python3 artwork/generate.py` (il faut le paquet
`python3-pil`). Les images sont régénérées automatiquement au bon endroit.

---

## Fabriquer l'ISO

Il y a deux façons de faire. La première est la plus simple si vous n'avez pas de
Debian sous la main.

### Méthode 1 : laisser GitHub construire l'ISO (sans rien installer)

1. Sur la page du dépôt GitHub, ouvrez l'onglet **Actions**.
2. Choisissez **Construire l'ISO** dans la liste de gauche, puis cliquez sur **Run workflow**.
3. Attendez environ 30 à 60 minutes.
4. Ouvrez le « run » terminé : en bas de la page, dans **Artifacts**, téléchargez
   `sahel-os-iso` (un fichier .zip qui contient l'ISO).

Chaque ISO réussie est aussi **publiée automatiquement et pour toujours** dans
l'onglet **Releases** du dépôt (nom `v1.0-essai-N`). Comme GitHub refuse les fichiers
de plus de 2 Go, l'ISO y est découpée en morceaux (`.part00`, `.part01`…) : la page
de chaque Release explique comment les recoller sous Windows ou Linux et vérifier
le résultat.

Dans **Artifacts**, l'ISO entière reste aussi téléchargeable pendant 5 jours. Pour
publier dans une Release l'ISO d'un ancien run (avant expiration), utilisez le
workflow **Publier une ISO existante** et donnez le numéro du run.

Si la construction échoue, téléchargez `journal-de-construction` : la fin du fichier
`build.log` explique l'erreur.

> Bon à savoir : pour un dépôt **privé**, GitHub offre un quota limité de minutes et
> de stockage gratuits pour les Actions (les Releases ne comptent pas dans ce quota).
> Si l'envoi de l'artifact échoue pour cette raison, la Release reste la bonne source.

### Méthode 2 : construire sur votre propre ordinateur

**Ce qu'il faut :**

- un ordinateur (ou une machine virtuelle) sous **Debian 13 « trixie »**, 64 bits ;
- au moins **20 Go d'espace libre** et **4 Go de mémoire** ;
- une bonne connexion Internet (environ 2 Go de téléchargement la première fois) ;
- un accès administrateur (`sudo`).

**Les commandes :**

```bash
sudo apt install git
git clone https://github.com/Doumbia1998/sahel-os.git
cd sahel-os
sudo ./build.sh
```

Le script installe lui‑même les outils nécessaires (live-build, etc.), puis construit
l'ISO. Comptez de 20 minutes à plus d'une heure selon votre machine et votre connexion.
À la fin, vous obtenez dans le dossier :

- `sahel-os-amd64.hybrid.iso` : l'image du système ;
- `sahel-os-amd64.hybrid.iso.sha256` : son empreinte, pour vérifier qu'elle n'est pas abîmée.

Pour tout recommencer de zéro : `sudo lb clean --purge`.

---

## Essayer Sahel OS

### Dans QEMU (Linux)

```bash
sudo apt install qemu-system-x86 ovmf
# Démarrage classique (BIOS)
qemu-system-x86_64 -enable-kvm -m 4096 -smp 2 -cdrom sahel-os-amd64.hybrid.iso -vga virtio
# Démarrage moderne (UEFI)
qemu-system-x86_64 -enable-kvm -m 4096 -smp 2 -cdrom sahel-os-amd64.hybrid.iso -vga virtio \
  -bios /usr/share/ovmf/OVMF.fd
```

Pour tester l'installation, créez d'abord un disque virtuel et ajoutez‑le :

```bash
qemu-img create -f qcow2 disque-sahel.qcow2 30G
qemu-system-x86_64 -enable-kvm -m 4096 -smp 2 -vga virtio \
  -cdrom sahel-os-amd64.hybrid.iso -drive file=disque-sahel.qcow2,if=virtio -boot d
```

### Dans VirtualBox (Windows, macOS, Linux)

1. **Nouvelle** machine : type « Linux », version « Debian (64‑bit) ».
2. Mémoire : **4096 Mo**, processeurs : **2**, disque : **30 Go**.
3. Dans **Affichage**, choisissez le contrôleur graphique **VMSVGA** et 128 Mo de mémoire vidéo.
4. Dans **Stockage**, mettez le fichier ISO dans le lecteur optique.
5. (Facultatif) Dans **Système**, cochez **Activer EFI** pour tester le démarrage UEFI.
6. Démarrez : vous arrivez sur le bureau Sahel OS en session « live ».
   Double‑cliquez sur **Installer Sahel OS** pour lancer l'installation.

### Sur un vrai PC

Copiez l'ISO sur une clé USB (cela **efface** la clé) avec
[balenaEtcher](https://etcher.balena.io/) ou [Rufus](https://rufus.ie/) (mode « image DD »),
ou sous Linux : `sudo dd if=sahel-os-amd64.hybrid.iso of=/dev/sdX bs=4M status=progress`
(remplacez `sdX` par votre clé, attention à ne pas vous tromper de disque).

**Session live :** utilisateur `sahel`, mot de passe `live` (règle de live-config de Debian).

---

## Licence et obligations (GPL)

Sahel OS est construit à partir de logiciels libres (noyau Linux, KDE, Debian…), dont
beaucoup sont sous licence **GNU GPL**. Vous avez le droit de les modifier et de
redistribuer Sahel OS, **à condition de respecter ces licences**. En pratique :

1. **Code source :** si vous distribuez l'ISO (téléchargement public, clés USB…),
   vous devez aussi permettre d'obtenir le code source de chaque logiciel GPL qu'elle
   contient, pendant au moins 3 ans. La façon la plus simple :
   construire aussi l'archive des sources avec live-build en ajoutant
   `--source true --source-images tar` dans `auto/config`, et la publier à côté de
   l'ISO. (Les sources de Debian restent aussi disponibles sur
   https://sources.debian.org et https://snapshot.debian.org.)
2. **Vos propres modifications** (ce dépôt) sont publiées sous GPL version 3
   (voir le fichier `LICENSE`). Rendre ce dépôt public est la manière la plus simple
   de respecter cette obligation.
3. **Licences et mentions :** ne supprimez pas les fichiers de licence des logiciels
   (`/usr/share/doc/*/copyright`).
4. **Marques :** n'utilisez pas les logos de Debian, de Windows ou d'autres projets
   comme logo de Sahel OS. Vous pouvez écrire « basé sur Debian », mais pas laisser croire
   que Sahel OS est un produit officiel de Debian. Les images de Sahel OS sont générées par
   `artwork/generate.py` et placées sous licence CC BY‑SA 4.0.
5. **RustDesk** est sous licence **AGPL-3.0** et ne vient pas de Debian : il est
   téléchargé depuis https://github.com/rustdesk/rustdesk pendant la construction.
   Si vous distribuez l'ISO, indiquez où trouver son code source (ce lien, avec le
   numéro de version noté dans `/usr/share/sahel-os/rustdesk-version`).
6. **Pilotes non libres :** les micrologiciels (firmware) inclus pour le matériel sont
   redistribuables, mais pas libres ; leurs conditions sont dans
   `/usr/share/doc/firmware-*/copyright`.

---

## Prochaines étapes possibles

- Personnaliser le menu de démarrage de la clé USB (aujourd'hui « Live system »,
  avec le thème par défaut de Debian).
- Créer un vrai logo et un thème graphique (couleurs, icônes) propres à Sahel OS.
- Ajouter un dépôt de paquets Sahel OS pour livrer vos propres mises à jour.
- Proposer une version « légère » pour les ordinateurs anciens.
