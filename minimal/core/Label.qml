import QtQuick

Text {
    color: Theme.fg
    font.family: Theme.font
    font.pixelSize: Theme.fontSize
    textFormat: Text.PlainText   // window titles and SSIDs are untrusted text
    verticalAlignment: Text.AlignVCenter
    elide: Text.ElideRight
}
