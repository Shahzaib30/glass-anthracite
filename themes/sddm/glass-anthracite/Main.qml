import QtQuick
import QtQuick.Effects

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#151719"

    property string ui: config.stringValue("font") || "JetBrainsMono Nerd Font"
    property int session: sessionModel.lastIndex
    property date now: new Date()

    // fade in when the screen appears
    opacity: 0
    NumberAnimation on opacity { to: 1; duration: 450; easing.type: Easing.OutCubic }

    function login() {
        message.text = ""
        sddm.login(user.text, password.text, root.session)
    }

    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Image {
        id: wallpaper
        anchors.fill: parent
        source: config.stringValue("background")
        fillMode: Image.PreserveAspectCrop
        visible: false
    }
    MultiEffect {
        anchors.fill: parent
        source: wallpaper
        blurEnabled: true
        blur: 0.35
        blurMax: 32
        brightness: -0.05
        autoPaddingEnabled: false
    }

    // frosted glass: a strongly blurred cut-out of the wallpaper behind the item
    component Glass: Item {
        id: glass
        property real px: x
        property real py: y
        property real radius: 22
        property color tint: "#59151719"

        Item {
            anchors.fill: parent
            layer.enabled: true
            layer.smooth: true
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: shape
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
            Image {
                x: -glass.px
                y: -glass.py
                width: root.width
                height: root.height
                source: config.stringValue("background")
                fillMode: Image.PreserveAspectCrop
                layer.enabled: true
                layer.effect: MultiEffect {
                    blurEnabled: true
                    blur: 1.0
                    blurMax: 64
                    saturation: 0.25
                    brightness: 0.02
                    autoPaddingEnabled: false
                }
            }
            Rectangle { anchors.fill: parent; color: glass.tint }
        }
        Rectangle {
            id: shape
            anchors.fill: parent
            radius: glass.radius
            antialiasing: true
            layer.enabled: true
            layer.smooth: true
            visible: false
        }
        Rectangle {
            anchors.fill: parent
            radius: glass.radius
            antialiasing: true
            color: "transparent"
            border { width: 1; color: "#38ffffff" }
        }
    }

    Repeater {
        id: sessions
        model: sessionModel
        delegate: Item { property string label: model.name }
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.13
        spacing: 4
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "hh:mm AP")
            color: "#ffffff"
            font { family: root.ui; pixelSize: 88; bold: true }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(root.now, "dddd, d MMMM")
            color: "#CCDBE3"
            font { family: root.ui; pixelSize: 20 }
        }
    }

    Glass {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 80
        width: 380
        height: form.height + 56

        Column {
            id: form
            anchors.centerIn: parent
            width: parent.width - 56
            spacing: 14

            Rectangle {
                width: parent.width; height: 44; radius: 10
                color: "#1affffff"
                border { width: 1; color: user.activeFocus ? "#82AAFF" : "#26ffffff" }
                Behavior on border.color { ColorAnimation { duration: 180 } }
                TextInput {
                    id: user
                    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: TextInput.AlignHCenter
                    text: userModel.lastUser
                    color: "#CCDBE3"
                    clip: true
                    font { family: root.ui; pixelSize: 16; bold: true }
                    KeyNavigation.tab: password
                    onAccepted: password.forceActiveFocus()
                }
            }

            Rectangle {
                width: parent.width; height: 44; radius: 10
                color: "#1affffff"
                border { width: 1; color: password.activeFocus ? "#82AAFF" : "#26ffffff" }
                Behavior on border.color { ColorAnimation { duration: 180 } }
                TextInput {
                    id: password
                    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: TextInput.AlignHCenter
                    echoMode: TextInput.Password
                    color: "#ffffff"
                    selectionColor: "#82AAFF"
                    clip: true
                    focus: true
                    font { family: root.ui; pixelSize: 18 }
                    KeyNavigation.tab: user
                    onAccepted: root.login()
                }
                Text {
                    anchors.centerIn: parent
                    visible: password.text === ""
                    text: "Password"
                    color: "#6B7479"
                    font { family: root.ui; pixelSize: 15 }
                }
            }

            Rectangle {
                width: parent.width; height: 44; radius: 10
                color: enter.containsMouse ? "#9ab9ff" : "#82AAFF"
                Behavior on color { ColorAnimation { duration: 180 } }
                Text {
                    anchors.centerIn: parent
                    text: "Log in"
                    color: "#151719"
                    font { family: root.ui; pixelSize: 16; bold: true }
                }
                MouseArea { id: enter; anchors.fill: parent; hoverEnabled: true; onClicked: root.login() }
            }

            Text {
                id: message
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                visible: text !== ""
                color: "#F07178"
                font { family: root.ui; pixelSize: 13 }
            }

            // click to switch between installed sessions
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: sessions.count > 0 && sessions.itemAt(root.session) ? sessions.itemAt(root.session).label : ""
                color: pick.containsMouse ? "#82AAFF" : "#AEBBC2"
                font { family: root.ui; pixelSize: 13 }
                MouseArea {
                    id: pick
                    anchors { fill: parent; margins: -8 }
                    hoverEnabled: true
                    onClicked: root.session = (root.session + 1) % sessions.count
                }
            }
        }
    }

    Row {
        id: power
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 48 }
        spacing: 16
        Repeater {
            model: [
                { label: "Suspend", run: function() { sddm.suspend() } },
                { label: "Restart", run: function() { sddm.reboot() } },
                { label: "Shut down", run: function() { sddm.powerOff() } }
            ]
            delegate: Glass {
                width: 130; height: 40; radius: 20
                px: power.x + x
                py: power.y
                tint: over.containsMouse ? "#8c343638" : "#59151719"
                Behavior on tint { ColorAnimation { duration: 180 } }
                Text {
                    anchors.centerIn: parent
                    text: modelData.label
                    color: "#CCDBE3"
                    font { family: root.ui; pixelSize: 14; bold: true }
                }
                MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; onClicked: modelData.run() }
            }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            message.text = "Wrong password, try again"
            password.text = ""
            password.forceActiveFocus()
        }
    }

    Component.onCompleted: (user.text === "" ? user : password).forceActiveFocus()
}
