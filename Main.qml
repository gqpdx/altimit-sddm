import QtQuick 2.0
import SddmComponents 2.0
import QtMultimedia 5.0

Rectangle {
    id: root
    width: 1280
    height: 720
    color: "#626368"

    property int sessionIndex: session.index
    property color brightInk: "#f5f4f0"
    property color softInk: "#c9c8c5"
    property color mutedInk: "#9f9fa0"
    property color accent: "#e9e8e3"
    property string statusText: ""
    property bool formVisible: false
    property bool settingsOpen: false
    property real layoutScale: Math.max(0.8, Math.min(1.6, Math.min(root.width / 1280, root.height / 720)))
    property int particleCount: Math.max(16, Math.min(36, Math.round(24 * root.layoutScale)))
    focus: primaryScreen
    Keys.onTabPressed: {
        if (root.formVisible) {
            userInput.forceActiveFocus()
            event.accepted = true
        }
    }


    function openLoginForm() {
        if (formVisible)
            return
        playSound(confirmAudio)
        formVisible = true
        statusText = ""
        root.forceActiveFocus()
    }

    function closeLoginForm() {
        if (!formVisible)
            return
        playSound(cancelAudio)
        formVisible = false
        statusText = ""
        passwordInput.text = ""
        connectionPrompt.forceActiveFocus()
    }

    function initializeAudio() {
        if (!primaryScreen)
            return
        ambientAudio.play()
    }

    function playSound(player) {
        if (!primaryScreen)
            return
        player.stop()
        player.play()
    }

    Audio {
        id: ambientAudio
        source: "sound/altimit-title-screen.mp3"
        autoLoad: true
        loops: Audio.Infinite
        volume: 0.28
        onErrorChanged: if (error !== Audio.NoError) console.warn("ALTIMIT ambience: " + errorString)
    }

    Audio {
        id: confirmAudio
        source: "sound/altimit-confirm.mp3"
        autoLoad: true
        volume: 0.72
        onErrorChanged: if (error !== Audio.NoError) console.warn("ALTIMIT confirm sound: " + errorString)
    }

    Audio {
        id: cancelAudio
        source: "sound/altimit-cancel.mp3"
        autoLoad: true
        volume: 0.72
        onErrorChanged: if (error !== Audio.NoError) console.warn("ALTIMIT cancel sound: " + errorString)
    }

    Audio {
        id: loggingAudio
        source: "sound/altimit-logging.mp3"
        autoLoad: true
        volume: 0.72
        onErrorChanged: if (error !== Audio.NoError) console.warn("ALTIMIT login sound: " + errorString)
    }

    Audio {
        id: selectAudio
        source: "sound/altimit-select.mp3"
        autoLoad: true
        volume: 0.72
        onErrorChanged: if (error !== Audio.NoError) console.warn("ALTIMIT failure sound: " + errorString)
    }

    Canvas {
        id: particleField
        anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var candidates = []
            for (var i = 0; i < particleNodes.count; ++i) {
                var a = particleNodes.itemAt(i)
                if (!a)
                    continue
                for (var j = i + 1; j < particleNodes.count; ++j) {
                    var b = particleNodes.itemAt(j)
                    if (!b)
                        continue
                    var dx = a.x - b.x
                    var dy = a.y - b.y
                    var distance = Math.sqrt(dx * dx + dy * dy)
                    if (distance < 220 * root.layoutScale)
                        candidates.push({ first: i, second: j, distance: distance })
                }
            }
            candidates.sort(function(left, right) { return left.distance - right.distance })
            var degree = []
            for (var k = 0; k < particleNodes.count; ++k)
                degree[k] = 0
            for (var e = 0; e < candidates.length; ++e) {
                var edge = candidates[e]
                if (degree[edge.first] >= 2 || degree[edge.second] >= 2)
                    continue
                var firstNode = particleNodes.itemAt(edge.first)
                var secondNode = particleNodes.itemAt(edge.second)
                var alpha = (1 - edge.distance / (220 * root.layoutScale)) * 0.15
                ctx.strokeStyle = "rgba(241, 241, 239, " + alpha + ")"
                ctx.lineWidth = 0.65 * root.layoutScale
                ctx.beginPath()
                ctx.moveTo(firstNode.x + firstNode.width / 2, firstNode.y + firstNode.height / 2)
                ctx.lineTo(secondNode.x + secondNode.width / 2, secondNode.y + secondNode.height / 2)
                ctx.stroke()
                degree[edge.first] += 1
                degree[edge.second] += 1
            }
        }
    }

    Repeater {
        id: particleNodes
        model: root.particleCount
        delegate: Item {
            width: 1 * root.layoutScale
            height: 1 * root.layoutScale
            x: Math.random() * root.width
            y: Math.random() * root.height

            Rectangle {
                anchors.centerIn: parent
                width: 1.8 * root.layoutScale
                height: 1.8 * root.layoutScale
                radius: 0.9 * root.layoutScale
                color: root.brightInk
                opacity: 0.68
            }

            onXChanged: particleField.requestPaint()
            onYChanged: particleField.requestPaint()

            SequentialAnimation on x {
                loops: Animation.Infinite
                NumberAnimation {
                    to: Math.random() * root.width
                    duration: 10000 + Math.random() * 12000
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    to: Math.random() * root.width
                    duration: 10000 + Math.random() * 12000
                    easing.type: Easing.InOutSine
                }
            }
            SequentialAnimation on y {
                loops: Animation.Infinite
                NumberAnimation {
                    to: Math.random() * root.height
                    duration: 10000 + Math.random() * 12000
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    to: Math.random() * root.height
                    duration: 10000 + Math.random() * 12000
                    easing.type: Easing.InOutSine
                }
            }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            if (!primaryScreen)
                return
            root.playSound(selectAudio)
            passwordInput.text = ""
            root.statusText = "LOGIN FAILED — TRY AGAIN"
            passwordInput.forceActiveFocus()
        }
        function onLoginSucceeded() {
            if (!primaryScreen)
                return
            root.playSound(loggingAudio)
            root.statusText = "LOGIN ACCEPTED"
        }
        function onInformationMessage(message) {
            if (!primaryScreen)
                return
            root.statusText = message
        }
    }

    Item {
        id: brandGroup
        width: Math.min(380 * root.layoutScale, root.width * 0.9)
        height: 118 * root.layoutScale
        anchors.horizontalCenter: parent.horizontalCenter
        property real centeredY: (root.height - height) / 2
        property real liftDistance: Math.min(56 * root.layoutScale, centeredY * 0.5)
        y: root.formVisible ? centeredY - liftDistance : centeredY
        Behavior on y { NumberAnimation { duration: 700; easing.type: Easing.InOutCubic } }
        visible: primaryScreen

        Image {
            id: wordmark
            source: "assets/wordmark-white-4x.png"
            width: Math.min(parent.width * 0.87, root.width * 0.72)
            height: width * 164 / 760
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        Text {
            id: connectionPrompt
            anchors.top: wordmark.bottom
            anchors.topMargin: 16 * root.layoutScale
            anchors.horizontalCenter: parent.horizontalCenter
            text: "> CONNECT: // -"
            color: root.softInk
            font.family: "monospace"
            font.pixelSize: 12 * root.layoutScale
            font.letterSpacing: 2.1 * root.layoutScale
            focus: !root.formVisible
            opacity: root.formVisible ? 0 : 1
            enabled: !root.formVisible
            KeyNavigation.tab: userInput
            Keys.onReturnPressed: root.openLoginForm()
            Keys.onEnterPressed: root.openLoginForm()
            Keys.onSpacePressed: root.openLoginForm()
            Behavior on opacity { NumberAnimation { duration: 300 } }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.openLoginForm()
            }
        }
    }

    Rectangle {
        id: usernameField
        width: Math.min(150 * root.layoutScale, root.width * 0.8)
        height: 20 * root.layoutScale
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: root.top
        anchors.topMargin: brandGroup.centeredY + 48 * root.layoutScale
        visible: root.formVisible && primaryScreen
        color: userInput.activeFocus ? "#303136" : "transparent"
        border.color: userInput.activeFocus ? "#929397" : "transparent"
        border.width: 1 * root.layoutScale

        TextInput {
            id: userInput
            anchors.fill: parent
            anchors.leftMargin: 7 * root.layoutScale
            anchors.rightMargin: 7 * root.layoutScale
            text: userModel.lastUser
            color: root.brightInk
            selectionColor: "#879da2"
            selectedTextColor: "white"
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            font.family: "monospace"
            font.pixelSize: 11 * root.layoutScale
            font.letterSpacing: 2.4 * root.layoutScale
            font.capitalization: Font.AllUppercase
            selectByMouse: true
            KeyNavigation.tab: passwordInput
        }
        Text {
            anchors.centerIn: parent
            text: "USERNAME"
            color: root.mutedInk
            font.family: "monospace"
            font.pixelSize: 9 * root.layoutScale
            font.letterSpacing: 2 * root.layoutScale
            visible: userInput.text.length === 0
        }
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1 * root.layoutScale
            color: "#c4c4c0"
            opacity: 0.72
            visible: !userInput.activeFocus
        }
    }

    Column {
        id: loginForm
        width: Math.min(230 * root.layoutScale, root.width * 0.8)
        spacing: 7 * root.layoutScale
        anchors.top: usernameField.bottom
        anchors.topMargin: 18 * root.layoutScale
        anchors.horizontalCenter: parent.horizontalCenter
        opacity: root.formVisible ? 1 : 0
        enabled: root.formVisible && primaryScreen
        visible: root.formVisible && primaryScreen
        Behavior on opacity { NumberAnimation { duration: 450; easing.type: Easing.InOutQuad } }

        Rectangle {
            id: passwordField
            width: Math.min(150 * root.layoutScale, parent.width * 0.7)
            height: 20 * root.layoutScale
            anchors.horizontalCenter: parent.horizontalCenter
            color: passwordInput.activeFocus ? "#303136" : "transparent"
            border.color: passwordInput.activeFocus ? "#929397" : "transparent"
            border.width: 1 * root.layoutScale

            TextInput {
                id: passwordInput
                anchors.fill: parent
                anchors.leftMargin: 8 * root.layoutScale
                anchors.rightMargin: 8 * root.layoutScale
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                color: root.brightInk
                selectionColor: "#879da2"
                selectedTextColor: "white"
                font.family: "monospace"
                font.pixelSize: 14 * root.layoutScale
                echoMode: TextInput.Password
                clip: true
                font.letterSpacing: 3 * root.layoutScale
                selectByMouse: true
                KeyNavigation.backtab: userInput
                KeyNavigation.tab: loginButtonLabel
                Keys.onReturnPressed: root.submitLogin()
                Keys.onEnterPressed: root.submitLogin()
            }
            Text {
                anchors.centerIn: parent
                text: "PASSWORD"
                color: root.mutedInk
                font.family: "monospace"
                font.pixelSize: 9 * root.layoutScale
                font.letterSpacing: 3 * root.layoutScale
                visible: passwordInput.text.length === 0
            }
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1 * root.layoutScale
                color: "#c4c4c0"
                opacity: 0.72
                visible: !passwordInput.activeFocus
            }
        }

        Rectangle {
            id: loginButton
            width: 112 * root.layoutScale
            height: 28 * root.layoutScale
            radius: 1
            color: buttonMouse.containsMouse ? "#f3f2ee" : "#d8d7d2"
            anchors.horizontalCenter: parent.horizontalCenter
            Text {
                id: loginButtonLabel
                anchors.centerIn: parent
                text: "> LOGIN _"
                color: "#303136"
                font.family: "monospace"
                font.pixelSize: 10 * root.layoutScale
                font.letterSpacing: 1 * root.layoutScale
                Keys.onReturnPressed: root.submitLogin()
                Keys.onEnterPressed: root.submitLogin()
                KeyNavigation.backtab: passwordInput
            }
            MouseArea {
                id: buttonMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.submitLogin()
            }
        }

        Text {
            width: parent.width
            text: root.statusText
            color: root.statusText.indexOf("FAILED") >= 0 ? "#efaaa2" : root.softInk
            font.family: "monospace"
            font.pixelSize: 10 * root.layoutScale
            font.letterSpacing: 1 * root.layoutScale
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            visible: text.length > 0
        }

        Text {
            id: backLabel
            width: parent.width
            height: 13 * root.layoutScale
            text: "BACK"
            color: backMouse.containsMouse ? root.brightInk : root.mutedInk
            font.family: "monospace"
            font.pixelSize: 8 * root.layoutScale
            font.letterSpacing: 2 * root.layoutScale
            horizontalAlignment: Text.AlignHCenter
            MouseArea {
                id: backMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.closeLoginForm()
            }
        }
    }

    Rectangle {
        id: settingsMenu
        width: 218 * root.layoutScale
        height: 82 * root.layoutScale
        radius: 2
        anchors.right: settingsButton.right
        anchors.bottom: settingsButton.top
        anchors.bottomMargin: 10 * root.layoutScale
        color: "#37383c"
        border.color: "#85868a"
        opacity: root.settingsOpen ? 1 : 0
        visible: primaryScreen
        enabled: root.settingsOpen && primaryScreen
        Behavior on opacity { NumberAnimation { duration: 140 } }

        Column {
            anchors.fill: parent
            anchors.margins: 12 * root.layoutScale
            spacing: 7 * root.layoutScale
            Text {
                text: "SESSION"
                color: root.softInk
                font.family: "monospace"
                font.pixelSize: 9 * root.layoutScale
                font.letterSpacing: 2 * root.layoutScale
            }
            ComboBox {
                id: session
                width: parent.width
                height: 34 * root.layoutScale
                model: sessionModel
                index: sessionModel.lastIndex
                font.pixelSize: 12 * root.layoutScale
                color: "#44454a"
                textColor: root.brightInk
                borderColor: "#88898d"
                focusColor: "#aab8b9"
                hoverColor: "#515258"
                menuColor: "#36373b"
                arrowColor: root.brightInk
                arrowIcon: "qrc:///theme/angle-down.png"
            }
        }
    }

    Item {
        id: settingsButton
        width: 44 * root.layoutScale
        height: 44 * root.layoutScale
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 16 * root.layoutScale
        anchors.bottomMargin: 14 * root.layoutScale
        Accessible.name: "Session settings"
        visible: primaryScreen

        Text {
            id: settingsGlyph
            anchors.centerIn: parent
            text: "⚙"
            color: settingsMouse.containsMouse ? root.brightInk : root.softInk
            font.family: "DejaVu Sans"
            font.pixelSize: 22 * root.layoutScale
        }
        MouseArea {
            id: settingsMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.settingsOpen = !root.settingsOpen
        }
    }

    function submitLogin() {
        sddm.login(userInput.text, passwordInput.text, root.sessionIndex)
    }

    Component.onCompleted: {
        initializeAudio()
        if (primaryScreen)
            connectionPrompt.forceActiveFocus()
    }
}
