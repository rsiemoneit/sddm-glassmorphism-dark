import QtQuick 2.15
import QtQuick.Controls 2.15
import QtGraphicalEffects 1.15
import SddmComponents 2.0

Item {
    id: loginPanel
    
    implicitHeight: mainColumn.height + 80
    
    property bool useDropdown: true
    property string username: useDropdown ? userButton.currentUser : userField.text
    property string password: passwordField.text
    property bool enabled: true
    
    signal loginRequested()
    
    // Glass background with blur
    Rectangle {
        id: glassBackground
        anchors.fill: parent
        anchors.margins: -20
        radius: config.LoginPanelRadius || 20
        color: config.InputBackground || "#1A1A1A80"
        opacity: config.GlassOpacity || 0.6
        
        // Border for glass effect
        border.color: Qt.rgba(1, 1, 1, 0.2)
        border.width: 1
        
        // Subtle shadow
        layer.enabled: true
        layer.effect: DropShadow {
            transparentBorder: true
            horizontalOffset: 0
            verticalOffset: 10
            radius: 30
            samples: 61
            color: "#80000000"
        }
    }
    
    // Content
    Column {
        id: mainColumn
        anchors.centerIn: parent
        width: parent.width - 80
        spacing: 20
        
        // Welcome text
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Welcome Back"
            font.family: config.Font || "Inter"
            font.pixelSize: 28
            font.weight: Font.Medium
            color: config.TextColor || "#DFE6E9"
        }
        
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Sign in to continue"
            font.family: config.Font || "Inter"
            font.pixelSize: 14
            color: config.TextColor || "#DFE6E9"
            opacity: 0.7
        }
        
        // Spacing
        Item { width: 1; height: 10 }
        
        // User avatar (optional - placeholder)
        Rectangle {
            id: avatar
            anchors.horizontalCenter: parent.horizontalCenter
            width: 80
            height: 80
            radius: 40
            color: config.AccentColor || "#7F8C8D"
            
            Text {
                anchors.centerIn: parent
                text: {
                    var name = loginPanel.useDropdown ? userButton.currentUser : userField.text
                    return name.length > 0 ? name.charAt(0).toUpperCase() : "?"
                }
                font.family: config.Font || "Inter"
                font.pixelSize: 36
                font.weight: Font.Bold
                color: "white"
            }
        }
        
        // Spacing
        Item { width: 1; height: 10 }
        
        // Username field with toggle
        Item {
            width: parent.width
            height: 50
            
            // User dropdown button (visible when useDropdown is true)
            UserButton {
                id: userButton
                width: parent.width - 60
                anchors.left: parent.left
                visible: loginPanel.useDropdown
                
                onUserSelected: {
                    // Focus password field after selection
                    passwordField.forceActiveFocus()
                }
            }
            
            // Username text input (visible when useDropdown is false)
            CustomInput {
                id: userField
                width: parent.width - 60
                anchors.left: parent.left
                placeholderText: "Username"
                icon: ""
                visible: !loginPanel.useDropdown
                
                Keys.onPressed: {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        passwordField.forceActiveFocus()
                    }
                }
                
                Component.onCompleted: {
                    // Try to get last logged in user
                    if (userModel.lastUser) {
                        text = userModel.lastUser
                    }
                }
            }
            
            // Toggle button
            Rectangle {
                id: toggleButton
                width: 50
                height: 50
                radius: config.ButtonRadius || 10
                anchors.right: parent.right
                color: toggleArea.pressed ? Qt.rgba(1, 1, 1, 0.2) : (toggleArea.containsMouse ? Qt.rgba(1, 1, 1, 0.15) : config.InputBackground || "#1A1A1A80")
                border.color: Qt.rgba(1, 1, 1, 0.2)
                border.width: 1
                
                Behavior on color {
                    ColorAnimation { duration: 150 }
                }
                
                Text {
                    anchors.centerIn: parent
                    text: loginPanel.useDropdown ? "⌨" : "☰"
                    font.pixelSize: 20
                    color: config.TextColor || "#DFE6E9"
                }
                
                MouseArea {
                    id: toggleArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    
                    onClicked: {
                        loginPanel.useDropdown = !loginPanel.useDropdown
                        // Focus appropriate field after toggle
                        if (loginPanel.useDropdown) {
                            passwordField.forceActiveFocus()
                        } else {
                            userField.forceActiveFocus()
                        }
                    }
                }
                
                // Tooltip
                ToolTip {
                    visible: toggleArea.containsMouse
                    text: loginPanel.useDropdown ? "Switch to manual input" : "Switch to user list"
                    delay: 500
                    
                    background: Rectangle {
                        color: config.InputBackground || "#1A1A1A"
                        radius: 5
                        border.color: Qt.rgba(1, 1, 1, 0.2)
                        border.width: 1
                    }
                    
                    contentItem: Text {
                        text: parent.text
                        font.family: config.Font || "Inter"
                        font.pixelSize: 12
                        color: config.TextColor || "#DFE6E9"
                    }
                }
            }
        }
        
        // Password field
        CustomInput {
            id: passwordField
            width: parent.width
            placeholderText: "Password"
            echoMode: TextInput.Password
            icon: ""
            
            Keys.onPressed: {
                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    if (loginPanel.enabled) {
                        loginPanel.loginRequested()
                    }
                }
            }
        }
        
        // Error message
        Text {
            id: errorMessage
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            font.family: config.Font || "Inter"
            font.pixelSize: 12
            color: config.ErrorColor || "#D63031"
            wrapMode: Text.WordWrap
            visible: text.length > 0
            opacity: 0
            
            Behavior on opacity {
                NumberAnimation { duration: 200 }
            }
        }
        
        // Login button
        Rectangle {
            id: loginButton
            width: parent.width
            height: 45
            radius: config.ButtonRadius || 10
            color: loginButtonArea.pressed ? Qt.darker(config.AccentColor || "#7F8C8D", 1.2) : config.AccentColor || "#7F8C8D"
            
            Behavior on color {
                ColorAnimation { duration: 150 }
            }
            
            Text {
                anchors.centerIn: parent
                text: "Sign In"
                font.family: config.Font || "Inter"
                font.pixelSize: 14
                font.weight: Font.Medium
                color: "white"
            }
            
            MouseArea {
                id: loginButtonArea
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                enabled: loginPanel.enabled
                
                onClicked: {
                    if (loginPanel.enabled) {
                        loginPanel.loginRequested()
                    }
                }
            }
            
            // Disabled state
            opacity: loginPanel.enabled ? 1.0 : 0.5
            
            Behavior on opacity {
                NumberAnimation { duration: 150 }
            }
        }
    }
    
    // Helper functions
    function showError(message) {
        errorMessage.text = message
        errorMessage.opacity = 1
        
        // Shake animation
        shakeAnimation.start()
    }
    
    function clearPassword() {
        passwordField.text = ""
    }
    
    function clearAll() {
        if (!loginPanel.useDropdown) {
            userField.text = ""
        }
        passwordField.text = ""
        errorMessage.text = ""
        errorMessage.opacity = 0
    }
    
    function focusPassword() {
        passwordField.forceActiveFocus()
    }
    
    function focusUsername() {
        if (loginPanel.useDropdown) {
            // Can't really focus the dropdown, so focus password instead
            passwordField.forceActiveFocus()
        } else {
            userField.forceActiveFocus()
        }
    }
    
    // Shake animation for errors
    SequentialAnimation {
        id: shakeAnimation
        
        NumberAnimation {
            target: mainColumn
            property: "anchors.horizontalCenterOffset"
            to: -10
            duration: 50
        }
        NumberAnimation {
            target: mainColumn
            property: "anchors.horizontalCenterOffset"
            to: 10
            duration: 50
        }
        NumberAnimation {
            target: mainColumn
            property: "anchors.horizontalCenterOffset"
            to: -10
            duration: 50
        }
        NumberAnimation {
            target: mainColumn
            property: "anchors.horizontalCenterOffset"
            to: 0
            duration: 50
        }
    }
    
    Component.onCompleted: {
        // Focus appropriate field based on mode
        if (loginPanel.useDropdown) {
            // In dropdown mode, always focus password (user is pre-selected)
            passwordField.forceActiveFocus()
        } else {
            // In input mode, focus username field if empty, otherwise password field
            if (userField.text.length === 0) {
                userField.forceActiveFocus()
            } else {
                passwordField.forceActiveFocus()
            }
        }
    }
}

