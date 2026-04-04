import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root
    width: 560
    height: 780
    minimumWidth: 500
    minimumHeight: 700
    visible: true
    title: "2048"
    color: "#faf8ef"

    flags: Qt.Window | Qt.WindowStaysOnTopHint

    // ── Préférences visuelles (police + thème) ───────────────
    property string currentFont:  "Arial"
    property int    currentTheme: 0   // 0=classique 1=ocean 2=forêt 3=nuit

    // Thèmes de couleurs : [fond grille, tuile vide, couleurs val 2..2048+]
    property var themes: [
        // 0 — Classique (original 2048)
        { name: "Classique", bg: "#bbada0", empty: "#cdc1b4",
          colors: ["#eee4da","#ede0c8","#f2b179","#f59563","#f67c5f",
                   "#f65e3b","#edcf72","#edcc61","#edc850","#edc53f","#edc22e","#3c3a32"] },
        // 1 — Océan
        { name: "Océan", bg: "#2c6e8a", empty: "#3a8ab0",
          colors: ["#cce8f4","#99d1ea","#66bbdf","#33a4d5","#1a8fc0",
                   "#1278a3","#0a6187","#084e6e","#063c55","#042c3e","#021c27","#010e14"] },
        // 2 — Forêt
        { name: "Forêt", bg: "#5a7a52", empty: "#6e9464",
          colors: ["#d4e8c2","#b8d99e","#9bc97a","#7fba56","#63aa32",
                   "#4e9028","#3c7520","#2c5a18","#1e4010","#122808","#091404","#040a02"] },
        // 3 — Nuit
        { name: "Nuit", bg: "#2d2d3f", empty: "#3a3a52",
          colors: ["#4a4a6a","#5a5a82","#7070a0","#8888c0","#a0a0e0",
                   "#b8b8ff","#c8a0ff","#d880ff","#e860ff","#f040ff","#ff20e0","#ff00c0"] }
    ]

    // Polices disponibles
    property var fonts: ["Arial", "Georgia", "Courier New", "Verdana", "Impact"]

    // ── Connexions C++ ───────────────────────────────────────
    Connections {
        target: gameEngine
        function onBoardUpdated()    { gridView.refresh() }
        function onBoardSizeChanged(){ gridView.cols = gameEngine.boardSize; gridView.refresh() }
        function onGameOverChanged() { if (gameEngine.gameOver) gameOverlay.visible = true }
        function onWonChanged()      { if (gameEngine.won) winOverlay.visible = true }
    }

    // ════════════════════════════════════════════════════════
    // TITRE + SCORES
    // ════════════════════════════════════════════════════════
    RowLayout {
        id: topRow
        anchors { top: parent.top; left: parent.left; right: parent.right }
        anchors.margins: 18
        spacing: 8

        Column {
            Layout.fillWidth: true
            spacing: 2
            Text { text: "2048"; font.pixelSize: 54; font.bold: true; color: "#776e65" }
            Text { text: "Combinez les tuiles !"; font.pixelSize: 12; color: "#bbada0" }
        }

        Rectangle {
            width: 88; height: 52; radius: 6; color: "#bbada0"
            Column {
                anchors.centerIn: parent; spacing: 2
                Text { text: "SCORE"; font.pixelSize: 10; font.bold: true; color: "#eee4da"; anchors.horizontalCenter: parent.horizontalCenter }
                Text {
                    id: scoreText
                    text: gameEngine.score; font.pixelSize: 18; font.bold: true; color: "white"
                    anchors.horizontalCenter: parent.horizontalCenter
                    onTextChanged: if (text !== "0") scoreAnim.restart()
                    SequentialAnimation {
                        id: scoreAnim
                        NumberAnimation { target: scoreText; property: "scale"; to: 1.3; duration: 80 }
                        NumberAnimation { target: scoreText; property: "scale"; to: 1.0; duration: 80 }
                    }
                }
            }
        }

        Rectangle {
            width: 88; height: 52; radius: 6; color: "#bbada0"
            Column {
                anchors.centerIn: parent; spacing: 2
                Text { text: "BEST"; font.pixelSize: 10; font.bold: true; color: "#eee4da"; anchors.horizontalCenter: parent.horizontalCenter }
                Text { text: gameEngine.best; font.pixelSize: 18; font.bold: true; color: "white"; anchors.horizontalCenter: parent.horizontalCenter }
            }
        }
    }

    // ════════════════════════════════════════════════════════
    // STATISTIQUES : coups + chrono
    // ════════════════════════════════════════════════════════
    RowLayout {
        id: statsRow
        anchors { top: topRow.bottom; left: parent.left; right: parent.right }
        anchors.leftMargin: 18; anchors.rightMargin: 18; anchors.topMargin: 6
        spacing: 12

        // Coups joués
        Row {
            spacing: 5
            Text { text: "🎯"; font.pixelSize: 14 }
            Text {
                text: gameEngine.moveCount + " coup" + (gameEngine.moveCount > 1 ? "s" : "")
                font.pixelSize: 13; font.bold: true; color: "#776e65"
            }
        }

        // Chronomètre
        Row {
            spacing: 5
            Text { text: "⏱"; font.pixelSize: 14 }
            Text {
                text: gameEngine.elapsedTime
                font.pixelSize: 13; font.bold: true; color: "#776e65"
                font.family: "Courier New"
            }
        }

        Item { Layout.fillWidth: true }

        // Raccourcis clavier (info)
        Text {
            text: "Ctrl+Z undo  •  Ctrl+Y redo"
            font.pixelSize: 10; color: "#bbada0"
            Layout.alignment: Qt.AlignVCenter
        }
    }

    // ════════════════════════════════════════════════════════
    // BOUTONS LIGNE 1 : Nouvelle partie | Sauver | Charger
    // ════════════════════════════════════════════════════════
    RowLayout {
        id: btnRow1
        anchors { top: statsRow.bottom; left: parent.left; right: parent.right }
        anchors.leftMargin: 18; anchors.rightMargin: 18; anchors.topMargin: 8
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

    // ════════════════════════════════════════════════════════
    // BOUTONS LIGNE 2 : Undo | Redo | taille
    // ════════════════════════════════════════════════════════
    RowLayout {
        id: btnRow2
        anchors { top: btnRow1.bottom; left: parent.left; right: parent.right }
        anchors.leftMargin: 18; anchors.rightMargin: 18; anchors.topMargin: 8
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

        Text { text: "Taille :"; font.pixelSize: 12; font.bold: true; color: "#776e65"; Layout.alignment: Qt.AlignVCenter }

        Repeater {
            model: [4, 5, 6]
            delegate: Rectangle {
                Layout.preferredWidth: 44; height: 30; radius: 6
                color: gameEngine.boardSize === modelData ? "#f65e3b" : (maSize.containsMouse ? "#ccb09a" : "#bbada0")
                Behavior on color { ColorAnimation { duration: 120 } }
                Text { anchors.centerIn: parent; text: modelData + "×" + modelData; color: "white"; font.pixelSize: 11; font.bold: true }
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

    // ════════════════════════════════════════════════════════
    // BOUTONS LIGNE 3 : Police | Thème couleurs
    // ════════════════════════════════════════════════════════
    RowLayout {
        id: btnRow3
        anchors { top: btnRow2.bottom; left: parent.left; right: parent.right }
        anchors.leftMargin: 18; anchors.rightMargin: 18; anchors.topMargin: 8
        spacing: 8

        // ── Sélecteur de police ──────────────────────────────
        Text { text: "Police :"; font.pixelSize: 12; font.bold: true; color: "#776e65"; Layout.alignment: Qt.AlignVCenter }

        Repeater {
            model: root.fonts
            delegate: Rectangle {
                Layout.preferredWidth: 68; height: 28; radius: 6
                color: root.currentFont === modelData ? "#f65e3b" : (maFont.containsMouse ? "#ccb09a" : "#bbada0")
                Behavior on color { ColorAnimation { duration: 120 } }
                Text {
                    anchors.centerIn: parent
                    text: modelData
                    font.family: modelData
                    font.pixelSize: 10; font.bold: true; color: "white"
                }
                MouseArea {
                    id: maFont; anchors.fill: parent; hoverEnabled: true
                    onClicked: { root.currentFont = modelData; keyHandler.forceActiveFocus() }
                }
            }
        }

        Item { Layout.fillWidth: true }
    }

    RowLayout {
        id: btnRow4
        anchors { top: btnRow3.bottom; left: parent.left; right: parent.right }
        anchors.leftMargin: 18; anchors.rightMargin: 18; anchors.topMargin: 6
        spacing: 8

        // ── Sélecteur de thème ───────────────────────────────
        Text { text: "Thème :"; font.pixelSize: 12; font.bold: true; color: "#776e65"; Layout.alignment: Qt.AlignVCenter }

        Repeater {
            model: root.themes
            delegate: Rectangle {
                Layout.preferredWidth: 78; height: 28; radius: 6
                color: root.currentTheme === index ? "#f65e3b" : (maTheme.containsMouse ? "#ccb09a" : "#bbada0")
                Behavior on color { ColorAnimation { duration: 120 } }

                Row {
                    anchors.centerIn: parent; spacing: 4
                    // Aperçu couleur du thème
                    Rectangle {
                        width: 12; height: 12; radius: 3
                        color: root.themes[index].colors[2]  // couleur du 8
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

        Item { Layout.fillWidth: true }
    }

    // ════════════════════════════════════════════════════════
    // GRILLE DE JEU
    // ════════════════════════════════════════════════════════
    Rectangle {
        id: gridContainer
        anchors { top: btnRow4.bottom; left: parent.left; right: parent.right; bottom: parent.bottom }
        anchors.topMargin: 10; anchors.leftMargin: 18; anchors.rightMargin: 18; anchors.bottomMargin: 18
        color: root.themes[root.currentTheme].bg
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
                        NumberAnimation { target: tileRect; property: "scale"; to: 1.08; duration: 80; easing.type: Easing.OutQuad }
                        NumberAnimation { target: tileRect; property: "scale"; to: 1.0;  duration: 60; easing.type: Easing.InQuad }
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

        // ── Swipe tactile ────────────────────────────────────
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

        // ── Overlay Game Over ─────────────────────────────────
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

        // ── Overlay Victoire ──────────────────────────────────
        Rectangle {
            id: winOverlay
            anchors.fill: parent; color: "#CC8f7a66"; radius: 8; visible: false
            opacity: visible ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 250 } }
            Column {
                anchors.centerIn: parent; spacing: 14
                Text { text: "🎉 Vous avez gagné !"; font.pixelSize: 32; font.bold: true; color: "#f9f6f2"; anchors.horizontalCenter: parent.horizontalCenter }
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

    // ── Gestion clavier ──────────────────────────────────────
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

    // ── Couleur d'une tuile selon thème actif ────────────────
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
