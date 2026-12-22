import QtQuick

// Textknopf der Fusszeile, per Maus, Tab und Enter bedienbar
Text {
    id: link
    signal activated()
    property real s: 1
    color: hover.hovered || activeFocus ? "#ffffff" : "#c8c9cd"
    font { family: "Geist"; pixelSize: 24 * s; underline: link.activeFocus }
    activeFocusOnTab: visible
    Keys.onReturnPressed: activated()
    Keys.onEnterPressed: activated()
    Keys.onSpacePressed: activated()
    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: link.activated() }
}
