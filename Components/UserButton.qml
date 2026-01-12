import QtQuick 2.15
import QtQuick.Controls 2.15
import QtGraphicalEffects 1.15
import SddmComponents 2.0

Item {
    id: userButton
    
    width: userRow.width
    height: 50
    
    property string currentUser: userModel.lastUser || ""
    property int currentIndex: -1
    
    signal userSelected(string username)
    
    // Find index of current user in model
    Component.onCompleted: {
        if (currentUser) {
            for (var i = 0; i < userModel.count; i++) {
                if (userModel.data(userModel.index(i, 0), Qt.UserRole) === currentUser) {
                    currentIndex = i
                    break
                }
            }
        }
        if (currentIndex < 0 && userModel.count > 0) {
            currentIndex = 0
            currentUser = userModel.data(userModel.index(0, 0), Qt.UserRole)
        }
    }
    
    Rectangle {
        id: userBackground
        anchors.fill: parent
        radius: config.ButtonRadius || 10
        color: config.InputBackground || "#1A1A1A80"
        border.color: Qt.rgba(1, 1, 1, 0.2)
        border.width: 1
        
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: userPopup.open()
        }
        
        Row {
            id: userRow
            anchors.centerIn: parent
            spacing: 10
            leftPadding: 15
            rightPadding: 15
            
            // User icon
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "👤"
                font.pixelSize: 20
            }
            
            // User name
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: currentUser || "Select User"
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
    
    // User selector popup
    Popup {
        id: userPopup
        
        x: 0
        y: userButton.height + 5
        width: Math.max(200, userButton.width)
        height: Math.min(300, userList.contentHeight + 20)
        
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
            id: userList
            
            clip: true
            model: userModel
            currentIndex: userButton.currentIndex
            
            delegate: ItemDelegate {
                width: userList.width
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
                        text: index === userButton.currentIndex ? "✓" : " "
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
                    userButton.currentIndex = index
                    userButton.currentUser = model.name || ""
                    userButton.userSelected(userButton.currentUser)
                    userPopup.close()
                }
            }
            
            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }
        }
    }
}
