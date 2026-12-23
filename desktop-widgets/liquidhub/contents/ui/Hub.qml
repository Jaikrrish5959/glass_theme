import QtCore
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Clock and weather.
Item {
    id: hub
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: hub.now = new Date() }

    Settings {
        id: saved
        location: StandardPaths.writableLocation(StandardPaths.ConfigLocation) + "/glass-weather.ini"
        property string city: ""
        property real lat: 0
        property real lon: 0
        property bool fahrenheit: false
    }
    property real temperature: NaN
    property int code: -1
    property bool day: true
    property string status: ""
    property bool editing: false

    function get(url, done) {
        const r = new XMLHttpRequest()
        r.onreadystatechange = () => {
            if (r.readyState !== XMLHttpRequest.DONE) return
            if (r.status !== 200) { hub.status = "Weather unavailable"; return }
            done(JSON.parse(r.responseText))
        }
        r.open("GET", url)
        r.send()
    }
    function refresh() {
        if (!saved.city) return
        status = "Updating…"
        get("https://api.open-meteo.com/v1/forecast?latitude=" + saved.lat.toFixed(2) + "&longitude=" + saved.lon.toFixed(2)
            + "&current=temperature_2m,weather_code,is_day", d => {
            temperature = d.current.temperature_2m
            code = d.current.weather_code
            day = d.current.is_day === 1
            status = ""
        })
    }
    function search(name) {
        if (!name.trim()) { editing = false; return }
        status = "Searching…"
        get("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + encodeURIComponent(name.trim()), d => {
            if (!d.results) { status = "City not found"; return }
            const c = d.results[0]
            saved.city = c.name; saved.lat = c.latitude; saved.lon = c.longitude; saved.sync()
            editing = false
            refresh()
        })
    }
    Timer { interval: 900000; running: true; repeat: true; triggeredOnStart: true; onTriggered: hub.refresh() }

    // WMO weather codes
    readonly property var look: code < 0 ? ["weather-none-available", "—"]
        : code === 0 ? [day ? "weather-clear" : "weather-clear-night", "Clear"]
        : code <= 2 ? [day ? "weather-few-clouds" : "weather-few-clouds-night", "Partly cloudy"]
        : code === 3 ? ["weather-overcast", "Overcast"]
        : code <= 48 ? ["weather-fog", "Fog"]
        : code <= 57 ? ["weather-showers-scattered", "Drizzle"]
        : code <= 67 ? ["weather-showers", "Rain"]
        : code <= 77 ? ["weather-snow", "Snow"]
        : code <= 82 ? ["weather-showers", "Showers"]
        : code <= 86 ? ["weather-snow", "Snow showers"]
        : ["weather-storm", "Thunderstorm"]

    component Label: Text { color: "white"; font.family: "Inter"; font.pixelSize: 12; style: Text.Raised; styleColor: "#73000000" }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 22
        spacing: 8

        Label { text: Qt.formatTime(hub.now, "HH:mm"); font.pixelSize: Math.round(Math.min(hub.width * 0.17, hub.height * 0.25)); font.weight: Font.Light }
        Label { text: Qt.formatDate(hub.now, "dddd, d MMMM"); opacity: 0.9 }

        RowLayout {
            Layout.topMargin: 6
            spacing: 10
            Kirigami.Icon { Layout.preferredWidth: 34; Layout.preferredHeight: 34; source: hub.look[0] }
            Label {
                font.pixelSize: 24
                text: isNaN(hub.temperature) ? "--°" : Math.round(saved.fahrenheit ? hub.temperature * 9 / 5 + 32 : hub.temperature) + "°"
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Label { Layout.fillWidth: true; elide: Text.ElideRight; text: saved.city || "No city set" }
                Label { Layout.fillWidth: true; elide: Text.ElideRight; font.pixelSize: 11; opacity: 0.85; text: hub.status || (saved.city ? hub.look[1] : "Press City to choose one") }
            }
        }

        Rectangle {
            visible: hub.editing
            Layout.fillWidth: true; implicitHeight: 28; radius: 14
            color: "#26ffffff"; border.width: 1; border.color: "#80ffffff"
            TextInput {
                id: field
                anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                verticalAlignment: TextInput.AlignVCenter
                color: "white"; font.family: "Inter"; font.pixelSize: 12; clip: true
                onAccepted: hub.search(text)
                Keys.onEscapePressed: hub.editing = false
                Label { visible: !field.text; anchors.verticalCenter: parent.verticalCenter; opacity: 0.6; text: "Type a city, press Enter" }
            }
        }

        RowLayout {
            spacing: 6
            Pill { text: saved.fahrenheit ? "°F" : "°C"; onClicked: { saved.fahrenheit = !saved.fahrenheit; saved.sync() } }
            Pill { text: "Refresh"; onClicked: hub.refresh() }
            Pill { text: "City"; onClicked: { hub.editing = !hub.editing; if (hub.editing) { field.text = ""; field.forceActiveFocus() } } }
        }

        Item { Layout.fillHeight: true }
    }
}
