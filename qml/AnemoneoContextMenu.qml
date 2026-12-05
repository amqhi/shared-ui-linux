import QtQuick
import QtQuick.Controls.Basic

Menu {
    palette.window: Theme.backgroundColor
    palette.windowText: Theme.textColorPrimary
    palette.highlight: Qt.alpha(Theme.textColorPrimary, 0.12)
    palette.highlightedText: Theme.textColorPrimary
    palette.dark: Theme.dividerColor

    background: Rectangle {
        implicitWidth: 180
        implicitHeight: 32
        radius: 8
        color: Theme.backgroundColor
        border.color: Theme.dividerColor
    }
}
