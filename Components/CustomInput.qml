import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: customInput
    
    implicitHeight: 50
    
    property alias text: textInput.text
    property alias placeholderText: placeholder.text
    property alias echoMode: textInput.echoMode
    property string icon: ""
    property bool focused: textInput.activeFocus
    
    signal accepted()
    
    Rectangle {
        id: inputBackground
        anchors.fill: parent
        radius: config.ButtonRadius || 10
        color: config.InputBackground || "#1A1A1A80"
        border.color: textInput.activeFocus ? (config.AccentColor || "#7F8C8D") : Qt.rgba(1, 1, 1, 0.1)
        border.width: 2
        
        Behavior on border.color {
            ColorAnimation { duration: 200 }
        }
        
        TextInput {
            id: textInput
            anchors {
                left: parent.left
                right: parent.right
                verticalCenter: parent.verticalCenter
                leftMargin: 20
                rightMargin: 20
            }
            
            font.family: config.Font || "Inter"
            font.pixelSize: 14
            color: config.InputTextColor || "#DFE6E9"
            selectionColor: config.AccentColor || "#7F8C8D"
            selectByMouse: true
            
            clip: true
            
            onAccepted: customInput.accepted()
            
            Keys.onPressed: {
                // Clear error message on typing
                if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter) {
                    // Signal could be added here to clear errors
                }
            }
        }
        
        // Placeholder text
        Text {
            id: placeholder
            anchors {
                left: parent.left
                verticalCenter: parent.verticalCenter
                leftMargin: 20
            }
            
            font.family: config.Font || "Inter"
            font.pixelSize: 14
            color: config.TextColor || "#DFE6E9"
            opacity: 0.5
            visible: textInput.text.length === 0 && !textInput.activeFocus
            
            Behavior on opacity {
                NumberAnimation { duration: 150 }
            }
        }
    }
    
    // Helper functions
    function forceActiveFocus() {
        textInput.forceActiveFocus()
    }
    
    function clear() {
        textInput.text = ""
    }
}

