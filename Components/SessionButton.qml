import QtQuick 2.15
import QtQuick.Controls 2.15
import QtGraphicalEffects 1.15
import SddmComponents 2.0

Item {
    id: sessionButton
    
    width: sessionRow.width
    height: 50
    
    property int currentIndex: sessionModel.lastIndex
    
    Rectangle {
        id: sessionBackground
        anchors.fill: parent
        radius: config.ButtonRadius || 10
        color: config.InputBackground || "#1A1A1A80"
        border.color: Qt.rgba(1, 1, 1, 0.2)
        border.width: 1
        
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: sessionPopup.open()
        }
        
        Row {
            id: sessionRow
            anchors.centerIn: parent
            spacing: 10
            leftPadding: 15
            rightPadding: 15
            
            // Session icon
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "🖥️"
                font.pixelSize: 20
            }
            
            // Session name
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: sessionModel.data(sessionModel.index(currentIndex, 0), Qt.DisplayRole) || "Session"
                font.family: config.Font || "Inter"
                font.pixelSize: 14
                color: config.TextColor || "#DFE6E9"
            }
            
            // Dropdown arrow
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "▼"
                font.pixelSize: 10
                color: config.TextColor || "#DFE6E9"
                opacity: 0.7
            }
        }
    }
    
    // Session selector popup
    Popup {
        id: sessionPopup
        
        x: 0
        y: sessionButton.height + 5
        width: Math.max(200, sessionButton.width)
        height: Math.min(300, sessionList.contentHeight + 20)
        
        background: Rectangle {
            radius: config.ButtonRadius || 10
            color: config.InputBackground || "#1A1A1A80"
            border.color: Qt.rgba(1, 1, 1, 0.2)
            border.width: 1
            
            layer.enabled: true
            layer.effect: DropShadow {
                transparentBorder: true
                horizontalOffset: 0
                verticalOffset: 5
                radius: 15
                samples: 31
                color: "#80000000"
            }
        }
        
        contentItem: ListView {
            id: sessionList
            
            clip: true
            model: sessionModel
            currentIndex: sessionButton.currentIndex
            
            delegate: ItemDelegate {
                width: sessionList.width
                height: 45
                
                background: Rectangle {
                    color: parent.hovered ? Qt.rgba(1, 1, 1, 0.1) : "transparent"
                    radius: 5
                    
                    Behavior on color {
                        ColorAnimation { duration: 150 }
                    }
                }
                
                contentItem: Row {
                    spacing: 10
                    leftPadding: 15
                    
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: index === sessionButton.currentIndex ? "✓" : " "
                        font.pixelSize: 16
                        color: config.AccentColor || "#7F8C8D"
                    }
                    
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: model.name || ""
                        font.family: config.Font || "Inter"
                        font.pixelSize: 14
                        color: config.TextColor || "#DFE6E9"
                    }
                }
                
                onClicked: {
                    sessionButton.currentIndex = index
                    sessionPopup.close()
                }
            }
            
            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }
        }
    }
}

