import QtQuick 2.15
import QtQuick.Controls 2.15
import QtGraphicalEffects 1.15

Item {
    id: powerButton
    
    width: 50
    height: 50
    
    property string icon: ""
    property string tooltip: ""
    
    signal clicked()
    
    Rectangle {
        id: buttonBackground
        anchors.fill: parent
        radius: 25
        color: config.InputBackground || "#1A1A1A80"
        border.color: Qt.rgba(1, 1, 1, 0.2)
        border.width: 1
        
        opacity: buttonArea.pressed ? 0.7 : (buttonArea.containsMouse ? 1.0 : 0.8)
        
        Behavior on opacity {
            NumberAnimation { duration: 150 }
        }
        
        Behavior on color {
            ColorAnimation { duration: 150 }
        }
        
        // Icon
        Image {
            id: iconImage
            anchors.centerIn: parent
            width: 24
            height: 24
            source: powerButton.icon
            sourceSize: Qt.size(24, 24)
            smooth: true
            visible: false
        }
        
        // Color overlay for icon
        ColorOverlay {
            anchors.fill: iconImage
            source: iconImage
            color: config.TextColor || "#DFE6E9"
            opacity: buttonArea.containsMouse ? 1.0 : 0.8
            
            Behavior on opacity {
                NumberAnimation { duration: 150 }
            }
        }
        
        MouseArea {
            id: buttonArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            
            onClicked: powerButton.clicked()
        }
        
        // Tooltip
        ToolTip {
            visible: buttonArea.containsMouse && tooltip.length > 0
            text: tooltip
            delay: 500
            
            background: Rectangle {
                color: config.InputBackground || "#1A1A1A"
                radius: 5
                border.color: Qt.rgba(1, 1, 1, 0.2)
                border.width: 1
            }
            
            contentItem: Text {
                text: powerButton.tooltip
                font.family: config.Font || "Inter"
                font.pixelSize: 12
                color: config.TextColor || "#DFE6E9"
            }
        }
    }
    
    // Hover glow effect
    Glow {
        anchors.fill: buttonBackground
        radius: 8
        samples: 17
        color: config.AccentColor || "#7F8C8D"
        source: buttonBackground
        opacity: buttonArea.containsMouse ? 0.3 : 0
        
        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }
    }
}

