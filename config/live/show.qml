/* Slides shown while DumoOS installs. */
import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation
{
    id: presentation

    Slide {
        Rectangle { anchors.fill: parent; color: "#0b1f3a" }
        Column {
            anchors.centerIn: parent
            spacing: 24
            Image {
                source: "dumoos.svg"
                width: 160; height: 160
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: "Installing DumoOS"
                color: "white"; font.pixelSize: 36
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: "This can take a while. You can keep using this computer."
                color: "#b8d4e3"; font.pixelSize: 18
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }
}
