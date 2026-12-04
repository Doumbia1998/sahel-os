/* Diaporama affiché pendant l'installation de Sahel OS */
import QtQuick
import calamares.slideshow 1.0

Presentation {
    id: presentation

    function nextSlide() { presentation.goToNextSlide(); }

    Timer {
        interval: 15000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: nextSlide()
    }

    Slide {
        Image {
            id: fond1
            source: "slide1.png"
            width: parent.width; height: parent.height
            fillMode: Image.PreserveAspectCrop
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom; anchors.bottomMargin: 40
            text: "Bienvenue dans Sahel OS !<br/>Installation en cours, merci de patienter."
            color: "white"; font.pixelSize: 22
            horizontalAlignment: Text.AlignHCenter
        }
    }

    Slide {
        Rectangle { anchors.fill: parent; color: "#1E1B4B" }
        Text {
            anchors.centerIn: parent
            width: parent.width * 0.8
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            color: "white"; font.pixelSize: 20
            text: "Un bureau familier : le menu Démarrer est en bas à gauche,<br/>"
                + "vos applications ouvertes dans la barre des tâches.<br/><br/>"
                + "Ajoutez des logiciels avec « Discover », la logithèque de Sahel OS."
        }
    }

    function onActivate() { presentation.currentSlide = 0; }
    function onLeave() { }
}
