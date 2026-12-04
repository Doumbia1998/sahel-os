#!/bin/sh
# Construit l'ISO de Sahel OS.
# À lancer sur Debian 13 (trixie), en administrateur :  sudo ./build.sh
set -e
cd "$(dirname "$0")"

if [ "$(id -u)" -ne 0 ]; then
	echo "Ce script doit être lancé en administrateur : sudo ./build.sh" >&2
	exit 1
fi

if ! command -v lb >/dev/null 2>&1; then
	echo "Installation des outils de construction (live-build)…"
	apt-get update
	apt-get install -y live-build debootstrap squashfs-tools xorriso \
		grub-efi-amd64-bin grub-pc-bin mtools dosfstools syslinux isolinux
fi

# Vérifie que tous les logiciels demandés existent dans Debian,
# pour signaler toutes les erreurs de nom d'un coup (avant 30 min de construction).
apt-get update -qq
manquants=""
for paquet in $(sed 's/#.*//' config/package-lists/*.list.chroot | tr -s ' \t' '\n' | grep -v '^$'); do
	if ! apt-cache show "${paquet}" >/dev/null 2>&1; then
		manquants="${manquants} ${paquet}"
	fi
done
if [ -n "${manquants}" ]; then
	echo "Paquets introuvables dans Debian :${manquants}" >&2
	echo "Corrigez leurs noms dans config/package-lists/." >&2
	exit 1
fi

# Nettoie une éventuelle construction précédente
if [ -d chroot ] || [ -d .build ]; then
	lb clean
fi

lb config
lb build

ISO="$(find . -maxdepth 1 -name 'sahel-os-*.iso' | head -n1)"
if [ -n "${ISO}" ]; then
	sha256sum "${ISO}" > "${ISO}.sha256"
	echo ""
	echo "Terminé ! Votre ISO : ${ISO} ($(du -h "${ISO}" | cut -f1))"
else
	echo "Échec : aucune ISO produite. Regardez la fin de build.log." >&2
	exit 1
fi
