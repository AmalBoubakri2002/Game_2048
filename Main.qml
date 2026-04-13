import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root
    width: 480
    height: 780
    minimumWidth: 420
    minimumHeight: 680
    visible: true
    title: "2048"
    color: themes[currentTheme].windowBg

    flags: Qt.Window | Qt.WindowStaysOnTopHint

    property string currentFont:  "Arial"
    property int    currentTheme: 0

    property var themes: [
        { name: "Classique", windowBg: "#faf8ef", bg: "#bbada0", empty: "#cdc1b4",
          colors: ["#eee4da","#ede0c8","#f2b179","#f59563","#f67c5f",
                   "#f65e3b","#edcf72","#edcc61","#edc850","#edc53f","#edc22e","#3c3a32"] },
        { name: "Ocean",     windowBg: "#e8f4f8", bg: "#2c6e8a", empty: "#3a8ab0",
          colors: ["#cce8f4","#99d1ea","#66bbdf","#33a4d5","#1a8fc0",
                   "#1278a3","#0a6187","#084e6e","#063c55","#042c3e","#021c27","#010e14"] },
        { name: "Foret",     windowBg: "#f0f4e8", bg: "#5a7a52", empty: "#6e9464",
          colors: ["#d4e8c2","#b8d99e","#9bc97a","#7fba56","#63aa32",
                   "#4e9028","#3c7520","#2c5a18","#1e4010","#122808","#091404","#040a02"] },
        { name: "Nuit",      windowBg: "#1a1a2e", bg: "#2d2d3f", empty: "#3a3a52",
          colors: ["#4a4a6a","#5a5a82","#7070a0","#8888c0","#a0a0e0",
                   "#b8b8ff","#c8a0ff","#d880ff","#e860ff","#f040ff","#ff20e0","#ff00c0"] }
    ]

    property var fonts: ["Arial", "Georgia", "Courier New", "Verdana", "Impact"]

    property color labelColor: currentTheme === 3 ? "#cccccc" : "#776e65"
    property color subColor:   currentTheme === 3 ? "#888899" : "#bbada0"

    Connections {
        target: gameEngine
        function onBoardUpdated()     { gridView.refresh() }
        function onBoardSizeChanged() { gridView.cols = gameEngine.boardSize; gridView.refresh() }
        function onGameOverChanged()  { if (gameEngine.gameOver) gameOverlay.visible = true }
        function onWonChanged()       { if (gameEngine.won)      winOverlay.visible  = true }
    }

    ColumnLayout {
        anchors { fill: parent; margins: 18 }
        spacing: 10

        // ── 1. HEADER ────────────────────────────────────────────────
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "2048"
                font.pixelSize: 52; font.bold: true
                color: labelColor
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                width: 90; height: 54; radius: 8
                color: themes[currentTheme].bg
                Column {
                    anchors.centerIn: parent; spacing: 2
                    Text { text: "SCORE"; font.pixelSize: 10; font.bold: true; color: "#eee4da"; anchors.horizontalCenter: parent.horizontalCenter }
                    Text {
                        id: scoreText
                        text: gameEngine.score
                        font.pixelSize: 18; font.bold: true; color: "white"
                        anchors.horizontalCenter: parent.horizontalCenter
                        onTextChanged: if (text !== "0") scoreAnim.restart()
                        SequentialAnimation {
                            id: scoreAnim
                            NumberAnimation { target: scoreText; property: "scale"; to: 1.25; duration: 80 }
                            NumberAnimation { target: scoreText; property: "scale"; to: 1.0;  duration: 80 }
                        }
                    }
                }
            }

            Rectangle {
                width: 90; height: 54; radius: 8
                color: themes[currentTheme].bg
                Column {
                    anchors.centerIn: parent; spacing: 2
                    Text { text: "BEST"; font.pixelSize: 10; font.bold: true; color: "#eee4da"; anchors.horizontalCenter: parent.horizontalCenter }
                    Text { text: gameEngine.best; font.pixelSize: 18; font.bold: true; color: "white"; anchors.horizontalCenter: parent.horizontalCenter }
                }
            }

            // Bouton engrenage
            Rectangle {
                width: 44; height: 54; radius: 8
                color: maGear.containsMouse ? Qt.darker(themes[currentTheme].windowBg, 1.05) : "transparent"
                Behavior on color { ColorAnimation { duration: 120 } }
                Text { anchors.centerIn: parent; text: "⚙️"; font.pixelSize: 26 }
                MouseArea {
                    id: maGear; anchors.fill: parent; hoverEnabled: true
                    onClicked: settingsPanel.visible = !settingsPanel.visible
                }
            }
        }

        // ── 2. BOUTONS : Nouvelle partie + Sauver + Charger ─────────
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.preferredWidth: 140; height: 34; radius: 6
                color: maNP.containsMouse ? "#7a6656" : "#8f7a66"
                Behavior on color { ColorAnimation { duration: 120 } }
                Text { anchors.centerIn: parent; text: "Nouvelle partie"; color: "white"; font.pixelSize: 12; font.bold: true }
                MouseArea {
                    id: maNP; anchors.fill: parent; hoverEnabled: true
                    onClicked: {
                        gameEngine.newGame()
                        gameOverlay.visible = false; winOverlay.visible = false
                        gridView.refresh(); keyHandler.forceActiveFocus()
                    }
                }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                Layout.preferredWidth: 96; height: 34; radius: 6
                color: maSave.containsMouse ? "#7a6656" : "#8f7a66"
                Behavior on color { ColorAnimation { duration: 120 } }
                Text { anchors.centerIn: parent; text: "💾 Sauver"; color: "white"; font.pixelSize: 12; font.bold: true }
                MouseArea { id: maSave; anchors.fill: parent; hoverEnabled: true; onClicked: { gameEngine.saveGame(); keyHandler.forceActiveFocus() } }
            }

            Rectangle {
                Layout.preferredWidth: 96; height: 34; radius: 6
                opacity: gameEngine.hasSave ? 1.0 : 0.45
                Behavior on opacity { NumberAnimation { duration: 150 } }
                color: (maLoad.containsMouse && gameEngine.hasSave) ? "#7a6656" : "#8f7a66"
                Behavior on color { ColorAnimation { duration: 120 } }
                Text { anchors.centerIn: parent; text: "📂 Charger"; color: "white"; font.pixelSize: 12; font.bold: true }
                MouseArea {
                    id: maLoad; anchors.fill: parent; hoverEnabled: true
                    onClicked: {
                        if (!gameEngine.hasSave) return
                        gameEngine.loadGame()
                        gameOverlay.visible = false; winOverlay.visible = false
                        gridView.refresh(); keyHandler.forceActiveFocus()
                    }
                }
            }
        }

        // ── 3. BOUTONS : Undo + Redo ─────────────────────────────────
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.preferredWidth: 78; height: 30; radius: 6
                opacity: gameEngine.canUndo ? 1.0 : 0.38
                Behavior on opacity { NumberAnimation { duration: 150 } }
                color: (maUndo.containsMouse && gameEngine.canUndo) ? "#7a6656" : "#8f7a66"
                Behavior on color { ColorAnimation { duration: 120 } }
                Text { anchors.centerIn: parent; text: "↩ Undo"; color: "white"; font.pixelSize: 12; font.bold: true }
                MouseArea {
                    id: maUndo; anchors.fill: parent; hoverEnabled: true
                    onClicked: { if (gameEngine.canUndo) { gameEngine.undo(); gridView.refresh(); keyHandler.forceActiveFocus() } }
                }
            }

            Rectangle {
                Layout.preferredWidth: 78; height: 30; radius: 6
                opacity: gameEngine.canRedo ? 1.0 : 0.38
                Behavior on opacity { NumberAnimation { duration: 150 } }
                color: (maRedo.containsMouse && gameEngine.canRedo) ? "#7a6656" : "#8f7a66"
                Behavior on color { ColorAnimation { duration: 120 } }
                Text { anchors.centerIn: parent; text: "↪ Redo"; color: "white"; font.pixelSize: 12; font.bold: true }
                MouseArea {
                    id: maRedo; anchors.fill: parent; hoverEnabled: true
                    onClicked: { if (gameEngine.canRedo) { gameEngine.redo(); gridView.refresh(); keyHandler.forceActiveFocus() } }
                }
            }

            Item { Layout.fillWidth: true }

            Text {
                text: "Ctrl+Z undo  •  Ctrl+Y redo"
                font.pixelSize: 10; color: subColor
                Layout.alignment: Qt.AlignVCenter
            }
        }

        // ── 4. GRILLE ─────────────────────────────────────────────────
        Rectangle {
            id: gridContainer
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: themes[currentTheme].bg
            radius: 8
            Behavior on color { ColorAnimation { duration: 300 } }

            ListModel { id: tileModel }

            GridView {
                id: gridView
                anchors { fill: parent; margins: 8 }
                property int cols: gameEngine.boardSize
                cellWidth:  Math.floor((gridContainer.width  - 16) / cols)
                cellHeight: Math.floor((gridContainer.height - 16) / cols)
                model: tileModel
                interactive: false

                delegate: Item {
                    width: gridView.cellWidth; height: gridView.cellHeight

                    Rectangle {
                        id: tileRect
                        anchors { fill: parent; margins: 4 }
                        radius: 6
                        color: tileValue === 0
                               ? root.themes[root.currentTheme].empty
                               : root.tileColor(tileValue)
                        Behavior on color { ColorAnimation { duration: 200 } }

                        scale: 0
                        Component.onCompleted: appearAnim.start()
                        SequentialAnimation {
                            id: appearAnim
                            NumberAnimation { target: tileRect; property: "scale"; to: 1.08; duration: 10; easing.type: Easing.OutQuad }
                            NumberAnimation { target: tileRect; property: "scale"; to: 1.0;  duration: 20; easing.type: Easing.InQuad }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: tileValue > 0 ? tileValue : ""
                            font.family: root.currentFont
                            font.pixelSize: {
                                var base = gridView.cellWidth * 0.33
                                if (tileValue >= 1024) return base * 0.70
                                if (tileValue >= 128)  return base * 0.85
                                return base
                            }
                            font.bold: true
                            color: tileValue <= 4 ? "#776e65" : "#f9f6f2"
                        }
                    }
                }

                function refresh() {
                    cols = gameEngine.boardSize
                    var grid = gameEngine.getGrid()
                    tileModel.clear()
                    for (var i = 0; i < grid.length; i++)
                        tileModel.append({ "tileValue": grid[i] })
                }

                Component.onCompleted: refresh()
            }

            MouseArea {
                anchors.fill: parent; z: -1
                property real startX: 0; property real startY: 0
                onPressed:  { startX = mouseX; startY = mouseY }
                onReleased: {
                    if (gameOverlay.visible || winOverlay.visible) return
                    var dx = mouseX - startX; var dy = mouseY - startY
                    if (Math.abs(dx) < 30 && Math.abs(dy) < 30) return
                    if (Math.abs(dx) > Math.abs(dy)) gameEngine.move(dx > 0 ? "right" : "left")
                    else gameEngine.move(dy > 0 ? "down" : "up")
                    keyHandler.forceActiveFocus()
                }
            }

            Rectangle {
                id: gameOverlay
                anchors.fill: parent; color: "#CC776e65"; radius: 8; visible: false
                opacity: visible ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 250 } }
                Column {
                    anchors.centerIn: parent; spacing: 14
                    Text { text: "Game Over !"; font.pixelSize: 40; font.bold: true; color: "#f9f6f2"; anchors.horizontalCenter: parent.horizontalCenter }
                    Text { text: "Score final : " + gameEngine.score; font.pixelSize: 18; color: "#f9f6f2"; anchors.horizontalCenter: parent.horizontalCenter }
                    Text { text: gameEngine.moveCount + " coups en " + gameEngine.elapsedTime; font.pixelSize: 14; color: "#eee4da"; anchors.horizontalCenter: parent.horizontalCenter }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 150; height: 40; radius: 8; color: "#8f7a66"
                        Text { anchors.centerIn: parent; text: "Rejouer"; color: "white"; font.pixelSize: 14; font.bold: true }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: { gameEngine.newGame(); gameOverlay.visible = false; gridView.refresh(); keyHandler.forceActiveFocus() }
                        }
                    }
                }
            }

            Rectangle {
                id: winOverlay
                anchors.fill: parent; color: "#CC8f7a66"; radius: 8; visible: false
                opacity: visible ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 250 } }
                Column {
                    anchors.centerIn: parent; spacing: 14
                    Text { text: "Vous avez gagne !"; font.pixelSize: 32; font.bold: true; color: "#f9f6f2"; anchors.horizontalCenter: parent.horizontalCenter }
                    Text { text: "Score : " + gameEngine.score; font.pixelSize: 18; color: "#f9f6f2"; anchors.horizontalCenter: parent.horizontalCenter }
                    Text { text: gameEngine.moveCount + " coups en " + gameEngine.elapsedTime; font.pixelSize: 14; color: "#eee4da"; anchors.horizontalCenter: parent.horizontalCenter }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter; spacing: 10
                        Rectangle {
                            width: 120; height: 38; radius: 8; color: "#776e65"
                            Text { anchors.centerIn: parent; text: "Continuer"; color: "white"; font.pixelSize: 13; font.bold: true }
                            MouseArea { anchors.fill: parent; onClicked: { winOverlay.visible = false; keyHandler.forceActiveFocus() } }
                        }
                        Rectangle {
                            width: 140; height: 38; radius: 8; color: "#f65e3b"
                            Text { anchors.centerIn: parent; text: "Nouvelle partie"; color: "white"; font.pixelSize: 12; font.bold: true }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: { gameEngine.newGame(); winOverlay.visible = false; gridView.refresh(); keyHandler.forceActiveFocus() }
                            }
                        }
                    }
                }
            }
        }

        // ── 5. SOUS LA GRILLE : chrono + coups ───────────────────────
        RowLayout {
            Layout.fillWidth: true

            Row {
                spacing: 5
                Text {
                    text: gameEngine.elapsedTime
                    font.pixelSize: 14; font.bold: true; font.family: "Courier New"
                    color: labelColor
                }
            }

            Item { Layout.fillWidth: true }

            Row {
                spacing: 5

                Text {
                    text: gameEngine.moveCount + " COUPS"
                    font.pixelSize: 14; font.bold: true
                    color: labelColor
                }
            }
        }

    } // ColumnLayout

    // ════════════════════════════════════════════════════════════════════
    // PANNEAU PARAMETRES (overlay)
    // ════════════════════════════════════════════════════════════════════
    Rectangle {
        id: settingsPanel
        visible: false
        z: 100
        anchors {
            top: parent.top
            right: parent.right
            topMargin: 86
            rightMargin: 18
        }
        width: 320
        height: settingsCol.implicitHeight + 24
        radius: 12
        color: themes[currentTheme].windowBg
        border.color: themes[currentTheme].bg
        border.width: 2

        ColumnLayout {
            id: settingsCol
            anchors { top: parent.top; left: parent.left; right: parent.right; margins: 14 }
            spacing: 12

            // Titre + fermer
            RowLayout {
                Layout.fillWidth: true
                Text { text: "Parametres"; font.pixelSize: 16; font.bold: true; color: labelColor }
                Item { Layout.fillWidth: true }
                Text {
                    text: "X"; font.pixelSize: 16; color: subColor
                    MouseArea { anchors.fill: parent; onClicked: settingsPanel.visible = false }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: subColor; opacity: 0.4 }

            // Taille
            Text { text: "Taille :"; font.pixelSize: 12; font.bold: true; color: labelColor }
            RowLayout {
                spacing: 8
                Repeater {
                    model: [4, 5, 6]
                    delegate: Rectangle {
                        Layout.preferredWidth: 72; height: 30; radius: 6
                        color: gameEngine.boardSize === modelData ? "#f65e3b" : (maSize.containsMouse ? "#ccb09a" : themes[currentTheme].bg)
                        Behavior on color { ColorAnimation { duration: 120 } }
                        Text { anchors.centerIn: parent; text: modelData + "x" + modelData; color: "white"; font.pixelSize: 11; font.bold: true }
                        MouseArea {
                            id: maSize; anchors.fill: parent; hoverEnabled: true
                            onClicked: {
                                gameEngine.setBoardSize(modelData)
                                gameOverlay.visible = false; winOverlay.visible = false
                                gridView.refresh(); keyHandler.forceActiveFocus()
                            }
                        }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: subColor; opacity: 0.4 }

            // Police
            Text { text: "Police :"; font.pixelSize: 12; font.bold: true; color: labelColor }
            Flow {
                Layout.fillWidth: true
                spacing: 6
                Repeater {
                    model: root.fonts
                    delegate: Rectangle {
                        width: 84; height: 28; radius: 6
                        color: root.currentFont === modelData ? "#f65e3b" : (maFont.containsMouse ? "#ccb09a" : themes[currentTheme].bg)
                        Behavior on color { ColorAnimation { duration: 120 } }
                        Text {
                            anchors.centerIn: parent
                            text: modelData; font.family: modelData
                            font.pixelSize: 10; font.bold: true; color: "white"
                        }
                        MouseArea {
                            id: maFont; anchors.fill: parent; hoverEnabled: true
                            onClicked: { root.currentFont = modelData; keyHandler.forceActiveFocus() }
                        }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: subColor; opacity: 0.4 }

            // Theme
            Text { text: "Theme :"; font.pixelSize: 12; font.bold: true; color: labelColor }
            Flow {
                Layout.fillWidth: true
                spacing: 6
                Repeater {
                    model: root.themes
                    delegate: Rectangle {
                        width: 84; height: 28; radius: 6
                        color: root.currentTheme === index ? "#f65e3b" : (maTheme.containsMouse ? "#ccb09a" : themes[currentTheme].bg)
                        Behavior on color { ColorAnimation { duration: 120 } }
                        Row {
                            anchors.centerIn: parent; spacing: 4
                            Rectangle {
                                width: 10; height: 10; radius: 3
                                color: root.themes[index].colors[2]
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: root.themes[index].name
                                font.pixelSize: 10; font.bold: true; color: "white"
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                        MouseArea {
                            id: maTheme; anchors.fill: parent; hoverEnabled: true
                            onClicked: { root.currentTheme = index; keyHandler.forceActiveFocus() }
                        }
                    }
                }
            }

            Item { height: 4 }
        }
    }

    // Clic en dehors ferme le panneau
    MouseArea {
        anchors.fill: parent
        z: 99
        visible: settingsPanel.visible
        onClicked: settingsPanel.visible = false
    }

    // ════════════════════════════════════════════════════════════════════
    // CLAVIER
    // ════════════════════════════════════════════════════════════════════
    Item {
        id: keyHandler; anchors.fill: parent; focus: true
        Keys.onPressed: function(event) {
            switch (event.key) {
                case Qt.Key_Left:  gameEngine.move("left");  event.accepted = true; break
                case Qt.Key_Right: gameEngine.move("right"); event.accepted = true; break
                case Qt.Key_Up:    gameEngine.move("up");    event.accepted = true; break
                case Qt.Key_Down:  gameEngine.move("down");  event.accepted = true; break
                case Qt.Key_Z:
                    if (event.modifiers & Qt.ControlModifier) { gameEngine.undo(); gridView.refresh(); event.accepted = true }
                    break
                case Qt.Key_Y:
                    if (event.modifiers & Qt.ControlModifier) { gameEngine.redo(); gridView.refresh(); event.accepted = true }
                    break
            }
        }
        Component.onCompleted: forceActiveFocus()
    }

    onActiveFocusItemChanged: { if (activeFocusItem !== keyHandler) keyHandler.forceActiveFocus() }

    function tileColor(val) {
        var palette = root.themes[root.currentTheme].colors
        switch(val) {
            case 2:    return palette[0]
            case 4:    return palette[1]
            case 8:    return palette[2]
            case 16:   return palette[3]
            case 32:   return palette[4]
            case 64:   return palette[5]
            case 128:  return palette[6]
            case 256:  return palette[7]
            case 512:  return palette[8]
            case 1024: return palette[9]
            case 2048: return palette[10]
            default:   return palette[11]
        }
    }
}
