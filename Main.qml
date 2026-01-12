import QtQuick 2.15
import QtQuick.Controls 2.15
import QtMultimedia 5.15
import QtGraphicalEffects 1.15
import SddmComponents 2.0

import "Components"

Rectangle {
    id: root
    width: 1920
    height: 1080
    
    // Read configuration
    // Use file:// protocol for local files - SDDM needs absolute paths
    readonly property string background: {
        var bg = config.Background || "Assets/background.mp4"
        if (bg.indexOf("://") === -1) {
            // Relative path - resolve to file:// URL
            return Qt.resolvedUrl(bg).toString()
        }
        return bg
    }
    readonly property string backgroundFallback: {
        var fb = config.BackgroundFallback || "Assets/background.jpg"
        if (fb.indexOf("://") === -1) {
            return Qt.resolvedUrl(fb).toString()
        }
        return fb
    }
    readonly property string accentColor: config.AccentColor || "#7F8C8D"
    readonly property string primaryColor: config.PrimaryColor || "#2D3436"
    readonly property string textColor: config.TextColor || "#DFE6E9"
    readonly property int transitionDuration: config.TransitionDuration || 300
    
    // State management
    property bool loginFailed: false
    property string failedMessage: ""
    
    // SDDM Session and User models
    property variant geometry: screenModel.geometry(screenModel.primary)
    
    // Background layer with video and image fallback
    Item {
        id: backgroundLayer
        anchors.fill: parent
        
        // Fallback image (shown when video fails or doesn't exist)
        Image {
            id: backgroundImage
            anchors.fill: parent
            source: backgroundFallback
            fillMode: Image.PreserveAspectCrop
            visible: true
            asynchronous: true
            cache: false
            
            // Smooth fade-in
            opacity: 1
            Behavior on opacity {
                NumberAnimation { duration: transitionDuration }
            }
        }
        
        // Video background
        MediaPlayer {
            id: videoPlayer
            source: background
            autoPlay: true
            loops: MediaPlayer.Infinite
            volume: 0
            muted: true
            playbackRate: 1.0
            
            Component.onCompleted: {
                console.log("Video source:", background)
                console.log("Video source type:", typeof background)
                // Try to load the video explicitly
                if (source) {
                    console.log("Setting video source and attempting to load")
                }
            }
            
            onErrorChanged: {
                if (error !== MediaPlayer.NoError) {
                    console.log("Video playback error:", error, "errorString:", errorString, "- using fallback image")
                    videoOutput.visible = false
                    backgroundImage.visible = true
                }
            }
            
            onStatusChanged: {
                console.log("Video status:", status, "(0=NoMedia, 1=Loading, 2=Loaded, 3=Buffering, 4=Buffered, 5=EndOfMedia, 6=InvalidMedia)")
                if (status === MediaPlayer.Loaded) {
                    console.log("Video loaded, waiting for buffering...")
                    // Wait a bit for buffering
                } else if (status === MediaPlayer.Buffered) {
                    console.log("Video buffered successfully, starting playback")
                    videoOutput.visible = true
                    backgroundImage.opacity = 0.3 // Keep image slightly visible for blur effect
                    // Explicitly play to ensure video starts
                    play()
                } else if (status === MediaPlayer.InvalidMedia) {
                    console.log("Invalid video media - error:", error, "errorString:", errorString)
                    console.log("Falling back to image")
                    videoOutput.visible = false
                    backgroundImage.visible = true
                } else if (status === MediaPlayer.EndOfMedia) {
                    // Restart video when it ends (for looping)
                    console.log("Video ended, restarting...")
                    play()
                }
            }
        }
        
        VideoOutput {
            id: videoOutput
            anchors.fill: parent
            source: videoPlayer
            visible: false
            fillMode: VideoOutput.PreserveAspectCrop
            
            Behavior on opacity {
                NumberAnimation { duration: transitionDuration }
            }
        }
        
        // Darkening overlay
        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: 0.3
        }
    }
    
    // Main login panel container
    Item {
        id: loginContainer
        anchors.centerIn: parent
        width: config.LoginPanelWidth || 400
        height: loginPanel.height
        
        // Blur effect behind login panel - captures background and blurs it
        Item {
            id: blurContainer
            anchors.fill: loginPanel
            anchors.margins: -20
            clip: true
            
            ShaderEffectSource {
                id: blurSource
                sourceItem: backgroundLayer
                anchors.fill: parent
                // Capture larger area to ensure even blur at edges
                sourceRect: Qt.rect(
                    (root.width - loginContainer.width) / 2 - 40,
                    (root.height - loginContainer.height) / 2 - 40,
                    loginContainer.width + 80,
                    loginContainer.height + 80
                )
                live: true
                hideSource: false
            }
            
            FastBlur {
                id: blurEffect
                anchors.fill: parent
                radius: config.GlassBlurRadius || 64
                source: blurSource
                transparentBorder: false
                cached: false
            }
            
            // Rounded corners using layer effect - must match LoginPanel exactly
            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    x: 0
                    y: 0
                    width: blurContainer.width
                    height: blurContainer.height
                    radius: config.LoginPanelRadius || 20
                    color: "white"
                    antialiasing: true
                }
            }
        }
        
        // Glassmorphism effect
        LoginPanel {
            id: loginPanel
            width: parent.width
            z: 1  // Above blur effect
            
            onLoginRequested: {
                performLogin()
            }
        }
    }
    
    // Top bar with time and session info
    Item {
        id: topBar
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: 30
        }
        height: 60
        
        // Current time
        Text {
            id: timeLabel
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            font.family: config.Font || "Inter"
            font.pixelSize: 48
            font.weight: Font.Light
            color: textColor
            
            function updateTime() {
                text = Qt.formatDateTime(new Date(), "HH:mm")
            }
            
            Component.onCompleted: updateTime()
            
            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: timeLabel.updateTime()
            }
        }
        
        // Date
        Text {
            id: dateLabel
            anchors.left: parent.left
            anchors.top: timeLabel.bottom
            anchors.topMargin: 5
            font.family: config.Font || "Inter"
            font.pixelSize: 16
            color: textColor
            opacity: 0.8
            text: Qt.formatDateTime(new Date(), "dddd, MMMM d, yyyy")
        }
        
        // Weather widget
        WeatherWidget {
            id: weatherWidget
            anchors.right: sessionButton.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.rightMargin: 20
        }
        
        // Session selector button
        SessionButton {
            id: sessionButton
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
        }
    }
    
    // Bottom bar with power options
    Row {
        id: powerBar
        anchors {
            bottom: parent.bottom
            horizontalCenter: parent.horizontalCenter
            margins: 30
        }
        spacing: 20
        
        PowerButton {
            icon: Qt.resolvedUrl("Assets/icons/power_settings_new.svg")
            tooltip: "Shutdown"
            onClicked: sddm.powerOff()
        }
        
        PowerButton {
            icon: Qt.resolvedUrl("Assets/icons/restart_alt.svg")
            tooltip: "Restart"
            onClicked: sddm.reboot()
        }
        
        PowerButton {
            icon: Qt.resolvedUrl("Assets/icons/bedtime.svg")
            tooltip: "Suspend"
            onClicked: sddm.suspend()
        }
    }
    
    // Login logic
    function performLogin() {
        loginPanel.enabled = false
        sddm.login(loginPanel.username, loginPanel.password, sessionButton.currentIndex)
    }
    
    // Handle login response
    Connections {
        target: sddm
        
        function onLoginSucceeded() {
            // Login successful - SDDM will handle the transition
        }
        
        function onLoginFailed() {
            loginFailed = true
            failedMessage = "Login failed. Please try again."
            loginPanel.enabled = true
            loginPanel.showError(failedMessage)
            loginPanel.clearPassword()
            loginPanel.focusPassword()
        }
    }
    
    // Keyboard navigation
    Keys.onPressed: {
        if (event.key === Qt.Key_Escape) {
            loginPanel.clearAll()
        }
    }
    
    Component.onCompleted: {
        // Set initial focus to login panel
        loginPanel.forceActiveFocus()
    }
}

