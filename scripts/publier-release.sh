#!/bin/sh
# Publie une ISO de Sahel OS dans une « Release » GitHub permanente.
# GitHub limite chaque fichier de Release à 2 Go : l'ISO est donc découpée
# en morceaux de 1900 Mo, avec les empreintes SHA-256 et la façon de les recoller.
#
# Usage (dans GitHub Actions, avec GH_TOKEN défini) :
#   scripts/publier-release.sh chemin/vers/sahel-os-amd64.hybrid.iso NOM_DU_TAG
set -eu

ISO="$1"
TAG="$2"
NOM="$(basename "${ISO}")"
DOSSIER="$(mktemp -d)"

echo "Découpage de ${NOM}…"
split -b 1900M -d -a 2 "${ISO}" "${DOSSIER}/${NOM}.part"
( cd "$(dirname "${ISO}")" && sha256sum "${NOM}" ) > "${DOSSIER}/${NOM}.sha256"
( cd "${DOSSIER}" && sha256sum "${NOM}".part* ) > "${DOSSIER}/morceaux.sha256"
TAILLE="$(du -h "${ISO}" | cut -f1)"
EMPREINTE="$(cut -d' ' -f1 "${DOSSIER}/${NOM}.sha256")"
# shellcheck disable=SC2012
LISTE="$(cd "${DOSSIER}" && ls "${NOM}".part* | tr '\n' ' ')"
# shellcheck disable=SC2012
PLUS="$(cd "${DOSSIER}" && ls "${NOM}".part* | tr '\n' '+' | sed 's/+$//')"

cat > "${DOSSIER}/notes.md" <<NOTES
Version d'essai de **Sahel OS 1.0** (Debian 13, KDE Plasma), fabriquée automatiquement.
Commit : \`${GITHUB_SHA:-inconnu}\`. ISO complète : ${TAILLE}.

## Télécharger et recoller l'ISO

GitHub n'accepte pas les fichiers de plus de 2 Go : l'ISO est découpée en morceaux.
Téléchargez **tous** les fichiers \`.part..\` dans le même dossier, puis :

**Windows** (dans « Invite de commandes », ouvert dans ce dossier) :
\`\`\`
copy /b ${PLUS} ${NOM}
certutil -hashfile ${NOM} SHA256
\`\`\`

**Linux / macOS** :
\`\`\`
cat ${LISTE}> ${NOM}
sha256sum ${NOM}
\`\`\`

L'empreinte affichée doit être exactement :
\`${EMPREINTE}\`

Si elle est différente, un morceau est abîmé : téléchargez-le à nouveau
(les empreintes de chaque morceau sont dans \`morceaux.sha256\`).

## Code source (GPL / AGPL)

La recette est le code de ce dépôt à ce commit. Les sources des paquets Debian sont
sur https://sources.debian.org ; celles de RustDesk sur https://github.com/rustdesk/rustdesk.
NOTES

if gh release view "${TAG}" >/dev/null 2>&1; then
	echo "La Release ${TAG} existe déjà : rien à faire."
	exit 0
fi

gh release create "${TAG}" \
	--title "Sahel OS 1.0 – ${TAG}" \
	--notes-file "${DOSSIER}/notes.md" \
	--prerelease \
	--target "${GITHUB_SHA:-main}" \
	"${DOSSIER}/${NOM}".part* "${DOSSIER}/${NOM}.sha256" "${DOSSIER}/morceaux.sha256"

rm -rf "${DOSSIER}"
echo "Publié : Release ${TAG}"
