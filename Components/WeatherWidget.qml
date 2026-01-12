import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: weatherWidget
    
    width: weatherRow.width
    height: 60
    
    // Load Font Awesome from theme directory
    FontLoader {
        id: fontAwesome
        source: Qt.resolvedUrl("../Assets/fonts/Font Awesome 6 Free-Solid-900.otf")
    }
    
    // Configuration
    readonly property string apiKey: (config.WeatherApiKey || "").toString()
    readonly property string location: (config.WeatherLocation || "Berlin,DE").toString()
    readonly property string units: (config.WeatherUnits || "metric").toString() // metric or imperial
    readonly property bool weatherEnabledInConfig: config.WeatherEnabled === "true" || config.WeatherEnabled === true
    readonly property bool hasValidApiKey: apiKey.length > 0
    
    // Widget is only enabled when BOTH conditions are met
    readonly property bool enabled: weatherEnabledInConfig && hasValidApiKey
    
    readonly property int updateInterval: (config.WeatherUpdateInterval || 30) * 60000 // minutes to ms
    
    // Weather data
    property string temperature: ""
    property string description: ""
    property string iconCode: ""
    property string cityName: ""
    property bool loading: false
    property bool error: false
    
    // Only visible when both enabled AND has valid API key
    visible: enabled
    
    // Log warning if enabled but missing API key
    Component.onCompleted: {
        if (weatherEnabledInConfig && !hasValidApiKey) {
            console.warn("Weather Widget: Enabled but no API key found!")
            console.warn("Set SDDM_WEATHER_API_KEY environment variable or WeatherApiKey in theme.conf")
        }
        
        if (enabled) {
            console.log("Weather Widget: Enabled with location:", location)
            // Small delay to not block initial render
            Qt.callLater(fetchWeather)
        } else {
            console.log("Weather Widget: Disabled")
        }
    }
    
    // Weather icons mapping (OpenWeather codes to Font Awesome icons)
    function getWeatherIcon(code) {
        // Font Awesome Unicode characters for weather icons
        // Using Font Awesome 6 Free Solid
        const iconMap = {
            "01d": "\uf185",  // fa-sun - clear sky day
            "01n": "\uf186",  // fa-moon - clear sky night
            "02d": "\uf6c4",  // fa-cloud-sun - few clouds day
            "02n": "\uf6c3",  // fa-cloud-moon - few clouds night
            "03d": "\uf0c2",  // fa-cloud - scattered clouds
            "03n": "\uf0c2",  // fa-cloud
            "04d": "\uf0c2",  // fa-cloud - broken clouds
            "04n": "\uf0c2",  // fa-cloud
            "09d": "\uf73d",  // fa-cloud-showers-heavy - shower rain
            "09n": "\uf73d",  // fa-cloud-showers-heavy
            "10d": "\uf740",  // fa-cloud-sun-rain - rain day
            "10n": "\uf73d",  // fa-cloud-showers-heavy - rain night
            "11d": "\uf76c",  // fa-cloud-bolt - thunderstorm
            "11n": "\uf76c",  // fa-cloud-bolt
            "13d": "\uf2dc",  // fa-snowflake - snow
            "13n": "\uf2dc",  // fa-snowflake
            "50d": "\uf75f",  // fa-smog - mist
            "50n": "\uf75f"   // fa-smog
        }
        return iconMap[code] || "\uf2c9"  // fa-thermometer-half as fallback
    }
    
    // Main content
    Row {
        id: weatherRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
        opacity: loading ? 0.5 : 1.0
        
        Behavior on opacity {
            NumberAnimation { duration: 300 }
        }
        
        // Weather icon (Font Awesome)
        Text {
            id: weatherIcon
            anchors.verticalCenter: parent.verticalCenter
            text: error ? "\uf071" : (iconCode ? getWeatherIcon(iconCode) : "\uf2c9")  // fa-exclamation-triangle or fa-thermometer-half
            font.family: fontAwesome.name
            font.pixelSize: 28
            font.weight: Font.Black  // Required for Font Awesome Solid
            color: config.TextColor || "#DFE6E9"
            visible: !loading
        }
        
        // Loading indicator (Font Awesome spinner)
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "\uf110"  // fa-spinner
            font.family: fontAwesome.name
            font.pixelSize: 28
            font.weight: Font.Black
            color: config.TextColor || "#DFE6E9"
            visible: loading
            
            // Rotating animation
            RotationAnimator on rotation {
                running: loading
                loops: Animation.Infinite
                from: 0
                to: 360
                duration: 1000
            }
        }
        
        // Temperature and description
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            
            Text {
                id: tempText
                text: temperature ? temperature + (units === "metric" ? "°C" : "°F") : "--°"
                font.family: config.Font || "Inter"
                font.pixelSize: 24
                font.weight: Font.Medium
                color: config.TextColor || "#DFE6E9"
            }
            
            Text {
                id: descText
                text: error ? "No connection" : (description || cityName || "...")
                font.family: config.Font || "Inter"
                font.pixelSize: 12
                color: config.TextColor || "#DFE6E9"
                opacity: 0.7
            }
        }
    }
    
    // Tooltip with more info
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        
        onClicked: {
            if (!loading) {
                fetchWeather()
            }
        }
        
        ToolTip {
            id: weatherTooltip
            visible: parent.containsMouse && !loading && !error
            text: (cityName || "") + (cityName && description ? "\n" : "") + (description || "") + (cityName || description ? "\nClick to refresh" : "")
            delay: 500
            
            background: Rectangle {
                color: config.InputBackground || "#1A1A1A"
                radius: 8
                border.color: Qt.rgba(1, 1, 1, 0.2)
                border.width: 1
            }
            
            contentItem: Text {
                text: weatherTooltip.text
                font.family: config.Font || "Inter"
                font.pixelSize: 12
                color: config.TextColor || "#DFE6E9"
            }
        }
    }
    
    // Fetch weather data
    function fetchWeather() {
        // Safety check: Only fetch if both conditions are met
        if (!weatherEnabledInConfig) {
            console.log("Weather Widget: Not enabled in config")
            return
        }
        
        if (!hasValidApiKey) {
            console.warn("Weather Widget: Cannot fetch - no API key")
            return
        }
        
        if (!enabled) {
            console.warn("Weather Widget: Cannot fetch - widget not enabled")
            return
        }
        
        loading = true
        error = false
        
        const url = "https://api.openweathermap.org/data/2.5/weather?q=" + 
                    encodeURIComponent(location) + 
                    "&appid=" + apiKey + 
                    "&units=" + units
        
        const xhr = new XMLHttpRequest()
        
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                loading = false
                
                if (xhr.status === 200) {
                    try {
                        const data = JSON.parse(xhr.responseText)
                        temperature = Math.round(data.main.temp).toString()
                        description = data.weather[0].description
                        iconCode = data.weather[0].icon
                        cityName = data.name
                        error = false
                    } catch (e) {
                        console.log("Weather API parse error:", e)
                        error = true
                    }
                } else {
                    console.log("Weather API error:", xhr.status)
                    error = true
                }
            }
        }
        
        xhr.open("GET", url)
        xhr.send()
    }
    
    // Update timer - only runs when BOTH enabled AND has API key
    Timer {
        interval: updateInterval
        running: enabled && weatherWidget.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (enabled && hasValidApiKey) {
                weatherWidget.fetchWeather()
            }
        }
    }
}

