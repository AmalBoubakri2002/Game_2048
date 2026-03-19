import QtQuick
import QtQuick.Controls

Window {
    id: root
    width: 500
    height: 600
    visible: true
    title: "2048"
    color: "#faf8ef"

    // Force le focus clavier sur la fenêtre principale
    flags: Qt.Window | Qt.WindowStaysOnTopHint

    Connections {
        target: gameEngine
        function onBoardUpdated()    { gridView.refresh() }
        function onGameOverChanged() { if (gameEngine.gameOver) gameOverlay.visible = true }
        function onWonChanged()      { if (gameEngine.won) winOverlay.visible = true }
    }

    // ── Titre ───────────────────────────────────────────────
    Text {
        id: titleText
        anchors { top: parent.top; left: parent.left }
        anchors.margins: 20
        anchors.topMargin: 20
        text: "2048"
        font.pixelSize: 52
        font.bold: true
        color: "#776e65"
    }

    // ── Score actuel ────────────────────────────────────────
    Rectangle {
        id: scoreBox
        anchors { top: parent.top; right: bestBox.left }
        anchors.topMargin: 20
        anchors.rightMargin: 10
        width: 100; height: 56; radius: 6
        color: "#bbada0"
        Column {
            anchors.centerIn: parent
            spacing: 2
            Text { text: "SCORE"; font.pixelSize: 11; color: "#eee4da"; anchors.horizontalCenter: parent.horizontalCenter }
            Text { text: gameEngine.score; font.pixelSize: 20; font.bold: true; color: "white"; anchors.horizontalCenter: parent.horizontalCenter }
        }
    }

    // ── Meilleur score ──────────────────────────────────────
    Rectangle {
        id: bestBox
        anchors { top: parent.top; right: parent.right }
        anchors.topMargin: 20
        anchors.rightMargin: 20
        width: 100; height: 56; radius: 6
        color: "#bbada0"
        Column {
            anchors.centerIn: parent
            spacing: 2
            Text { text: "BEST"; font.pixelSize: 11; color: "#eee4da"; anchors.horizontalCenter: parent.horizontalCenter }
            Text { text: gameEngine.best; font.pixelSize: 20; font.bold: true; color: "white"; anchors.horizontalCenter: parent.horizontalCenter }
        }
    }

    // ── Bouton Nouvelle Partie ──────────────────────────────
    Rectangle {
        id: newGameBtn
        anchors { top: titleText.bottom; right: parent.right }
        anchors.topMargin: 8
        anchors.rightMargin: 20
        width: 140; height: 38; radius: 6
        color: "#8f7a66"
        Text { anchors.centerIn: parent; text: "Nouvelle partie"; color: "white"; font.pixelSize: 13; font.bold: true }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                gameEngine.newGame()
                gameOverlay.visible = false
                winOverlay.visible  = false
                gridView.refresh()
                keyHandler.forceActiveFocus()
            }
        }
    }

    // ── Grille de jeu ───────────────────────────────────────
    Rectangle {
        id: gridContainer
        anchors { top: newGameBtn.bottom; left: parent.left; right: parent.right; bottom: parent.bottom }
        anchors.topMargin: 12
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        anchors.bottomMargin: 20
        color: "#bbada0"
        radius: 8

        ListModel { id: tileModel }

        GridView {
            id: gridView
            anchors { fill: parent; margins: 8 }
            cellWidth:  Math.floor((gridContainer.width  - 16) / 4)
            cellHeight: Math.floor((gridContainer.height - 16) / 4)
            model: tileModel
            interactive: false

            delegate: Item {
                width:  gridView.cellWidth
                height: gridView.cellHeight
                Rectangle {
                    anchors { fill: parent; margins: 4 }
                    radius: 6
                    color: tileColor(tileValue)
                    Text {
                        anchors.centerIn: parent
                        text: tileValue > 0 ? tileValue : ""
                        font.pixelSize: tileValue >= 1024 ? 20 : tileValue >= 128 ? 26 : 32
                        font.bold: true
                        color: tileValue <= 4 ? "#776e65" : "#f9f6f2"
                    }
                }
            }

            function refresh() {
                var grid = gameEngine.getGrid()
                tileModel.clear()
                for (var i = 0; i < grid.length; i++)
                    tileModel.append({ "tileValue": grid[i] })
            }

            Component.onCompleted: refresh()
        }

        // ── Overlay Game Over ───────────────────────────────
        Rectangle {
            id: gameOverlay
            anchors.fill: parent
            color: "#CC776e65"
            radius: 8
            visible: false
            Column {
                anchors.centerIn: parent; spacing: 16
                Text { text: "Game Over!"; font.pixelSize: 42; font.bold: true; color: "#f9f6f2"; anchors.horizontalCenter: parent.horizontalCenter }
                Text { text: "Score : " + gameEngine.score; font.pixelSize: 22; color: "#f9f6f2"; anchors.horizontalCenter: parent.horizontalCenter }
            }
        }

        // ── Overlay Victoire ────────────────────────────────
        Rectangle {
            id: winOverlay
            anchors.fill: parent
            color: "#CC8f7a66"
            radius: 8
            visible: false
            Column {
                anchors.centerIn: parent; spacing: 16
                Text { text: "You Win!"; font.pixelSize: 42; font.bold: true; color: "#f9f6f2"; anchors.horizontalCenter: parent.horizontalCenter }
                Text { text: "Score : " + gameEngine.score; font.pixelSize: 22; color: "#f9f6f2"; anchors.horizontalCenter: parent.horizontalCenter }
            }
        }
    }

    // ── Gestionnaire de touches ─────────────────────────────
    // Solution : on met les Keys directement sur la Window
    // via un Item transparent qui couvre tout
    Item {
        id: keyHandler
        anchors.fill: parent
        focus: true

        Keys.onPressed: function(event) {
            if      (event.key === Qt.Key_Left)  { gameEngine.move("left");  event.accepted = true }
            else if (event.key === Qt.Key_Right) { gameEngine.move("right"); event.accepted = true }
            else if (event.key === Qt.Key_Up)    { gameEngine.move("up");    event.accepted = true }
            else if (event.key === Qt.Key_Down)  { gameEngine.move("down");  event.accepted = true }
        }

        Component.onCompleted: forceActiveFocus()
    }

    // Reforce le focus si un autre élément le prend
    onActiveFocusItemChanged: {
        if (activeFocusItem !== keyHandler)
            keyHandler.forceActiveFocus()
    }

    // ── Couleurs des tesselles ──────────────────────────────
    function tileColor(val) {
        if (val === 0)    return "#cdc1b4"
        if (val === 2)    return "#eee4da"
        if (val === 4)    return "#ede0c8"
        if (val === 8)    return "#f2b179"
        if (val === 16)   return "#f59563"
        if (val === 32)   return "#f67c5f"
        if (val === 64)   return "#f65e3b"
        if (val === 128)  return "#edcf72"
        if (val === 256)  return "#edcc61"
        if (val === 512)  return "#edc850"
        if (val === 1024) return "#edc53f"
        if (val === 2048) return "#edc22e"
        return "#3c3a32"
    }
}
