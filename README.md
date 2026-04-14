# 🎮 Jeu 2048 — Qt 6 / QML / C++17

---

## 👥 Concepteurs

| Nom | Pseudo GitLab |
|-----|--------------|
| *Amal BOUBAKRI * | `aboubakr` |
| *Maria Chahboune * | `mchahbou` |

Encadrant : **Stéphane Derrode** 

---

##  Captures d'écran

### Partie en cours
![Partie en cours](screenshots/gameplay.png)
*Damier 4×4 en cours de partie — score et meilleur score affichés en haut, tuiles colorées selon leur valeur*

### Game Over
![Game Over](screenshots/gameover.png)
*Overlay Game Over affiché lorsque la grille est pleine et qu'aucun déplacement n'est possible — score final, nombre de coups et temps écoulé visibles*

### Victoire — tuile 2048 atteinte
![Victoire](screenshots/victory.png)
*Overlay Victoire affiché dès qu'une tuile atteint 2048 — la partie peut être continuée*

### Panneau Paramètres ⚙️
![Paramètres](screenshots/settings.png)
*Panneau overlay permettant de changer la taille du damier (4×4, 5×5, 6×6), la police des chiffres et le thème de couleur*

### Thème alternatif
![Thème Nuit](screenshots/theme_nuit.png)
*Le même damier avec le thème "Nuit" activé*

---

##  Fonctionnalités implémentées

### Jeu de base
- Damier **4×4** (extensible 5×5, 6×6, …) avec déplacements par les **4 flèches directionnelles**
- **Fusion** des tuiles de même valeur : 2+2=4, 4+4=8, …
- Apparition d'une nouvelle tuile (**2** à 90 %, **4** à 10 %) après chaque coup valide
- Détection automatique de **Game Over** (grille pleine sans fusion possible)
- Détection de **victoire** (atteindre la tuile 2048)
- **Score** courant et **meilleur score** de la session

### Extension — Historique (Undo / Redo)
- **Annulation illimitée** des coups (`Ctrl+Z` ou bouton ↩ Undo)
- **Rejeu** des coups annulés (`Ctrl+Y` ou bouton ↪ Redo)
- Tout nouveau coup après un undo efface le futur (comportement standard)
- Le score est synchronisé avec l'état de la grille à chaque undo/redo

### Sauvegarde sur disque
- **Sauvegarde** de la partie en cours au format JSON (`💾 Sauver`)
- **Chargement** d'une partie sauvegardée (`📂 Charger`)
- Le fichier `save.json` contient la grille, le score et la taille du damier
- Le bouton Charger est désactivé visuellement si aucune sauvegarde n'existe

### Personnalisation (panneau ⚙️)
| Option | Valeurs disponibles |
|--------|-------------------|
| **Taille du damier** | 4×4 · 5×5 · 6×6 |
| **Police des chiffres** | Arial · Georgia · Courier New · Verdana · Impact |
| **Thème de couleurs** | Classique · Océan · Forêt · Nuit |

### Statistiques en temps réel
- **Compteur de coups** joués dans la partie en cours
- **Chronomètre** affiché en `mm:ss`, s'arrête automatiquement en fin de partie
- Statistiques affichées sous la grille et dans les overlays Game Over / Victoire

### UX & Ergonomie
- **Swipe souris** dans la grille (glissé ≥ 30 px)
- **Raccourcis clavier** `Ctrl+Z` / `Ctrl+Y` affichés dans l'interface
- Boutons avec effet **hover** animé
- Animation du **score** qui grossit à chaque point gagné
- Panneau paramètres en **overlay** se fermant en cliquant en dehors

---

##  Architecture du projet

```
Jeu/
├── main.cpp                — Point d'entrée, exposition de GameEngine à QML
├── Main.qml                — Interface graphique complète (QML)
│
├── Tile.h / Tile.cpp       — Classe représentant une tuile (valeur, position)
├── Board.h / Board.cpp     — Damier : logique de déplacement, fusion, spawn
├── GameEngine.h / .cpp     — Moteur exposé à QML via Q_PROPERTY / Q_INVOKABLE
│
├── HistoryManager.h / .cpp — Gestion undo/redo par double pile (QStack<Board>)
├── SaveManager.h / .cpp    — Sauvegarde/chargement JSON (QJsonDocument)
│
└── CMakeLists.txt          — Configuration CMake (Qt6 Quick + Core)
```

### Diagramme de classes

```mermaid
classDiagram
    direction TB

    class QObject {
        <<Qt>>
    }

    class GameEngine {
        -Board m_board
        -HistoryManager m_history
        -int m_best
        -int m_moveCount
        -QElapsedTimer m_elapsedTimer
        -QTimer m_clockTimer
        +move(direction: QString)
        +newGame()
        +undo()
        +redo()
        +saveGame()
        +loadGame()
        +getGrid() QVariantList
        +setBoardSize(size: int)
    }

    class Board {
        -int m_size
        -int m_score
        -QVector~QVector~int~~ m_grid
        +moveLeft()
        +moveRight()
        +moveUp()
        +moveDown()
        +spawnTile()
        +canMove() bool
        +hasWon() bool
        +isFull() bool
        -mergeLine(line) bool
    }

    class HistoryManager {
        -QStack~Board~ m_undoStack
        -QStack~Board~ m_redoStack
        +save(board: Board)
        +undo(current: Board) Board
        +redo(current: Board) Board
        +canUndo() bool
        +canRedo() bool
        +clear()
    }

    class SaveManager {
        <<static>>
        +save(board: Board, path: QString)$
        +load(board: Board, path: QString)$
        +hasSave(path: QString) bool$
    }

    class Tile {
        -int m_value
        -int m_row
        -int m_col
        +getValue() int
        +getRow() int
        +getCol() int
    }

    QObject <|-- GameEngine : hérite
    GameEngine *-- Board : composition
    GameEngine *-- HistoryManager : composition
    GameEngine ..> SaveManager : utilise
    HistoryManager o-- Board : stocke (pile)
    Board ..> Tile : utilise
```

---

## ️ Compilation et lancement

### Prérequis
- **Qt 6.8+** avec les modules `Quick` et `Core`
- **CMake 3.16+**
- Compilateur C++17 (GCC, Clang ou MSVC)

### Avec Qt Creator (recommandé)
1. Ouvrir `CMakeLists.txt` dans Qt Creator
2. **Build → Build All** (`Ctrl+B`)
3. **Run** (`Ctrl+R`)

### En ligne de commande
```bash
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build

./build/appJeu        # Linux / macOS
build\appJeu.exe      # Windows
```

---

##  Contrôles

| Action | Clavier | Souris |
|--------|---------|--------|
| Déplacer les tuiles | `← ↑ ↓ →` | Glisser dans la grille (≥ 30 px) |
| Annuler un coup | `Ctrl+Z` | Bouton ↩ Undo |
| Rejouer un coup annulé | `Ctrl+Y` | Bouton ↪ Redo |
| Nouvelle partie | — | Bouton **Nouvelle partie** |
| Sauvegarder | — | Bouton 💾 Sauver |
| Charger | — | Bouton 📂 Charger |
| Paramètres | — | Bouton ⚙️ |

---

##  Format de sauvegarde (`save.json`)

```json
{
    "grid":  [0, 0, 2, 0, 0, 4, 0, 0, 0, 0, 8, 0, 2, 0, 0, 0],
    "score": 16,
    "size":  4
}
```

| Champ | Description |
|-------|-------------|
| `grid` | Tableau plat de `size × size` entiers, ligne par ligne |
| `score` | Score au moment de la sauvegarde |
| `size` | Taille du damier (4, 5 ou 6) |

---

##  Concepts C++ illustrés

| Concept C++ | Où dans le code |
|-------------|----------------|
| Encapsulation (`private` / `public`) | `Tile`, `Board`, `GameEngine` |
| Constructeur avec valeurs par défaut | `Tile(int=0, int=0, int=0)`, `Board(int=4)` |
| Constructeur de recopie | `Board::Board(const Board&)` |
| Opérateur d'affectation | `Board::operator=(const Board&)` |
| Listes d'initialisation | Tous les constructeurs |
| Méthodes `const` | Getters de `Board`, `GameEngine` |
| Méthodes statiques | `SaveManager::save()`, `::load()`, `::hasSave()` |
| Patron de pile LIFO (double) | `HistoryManager` avec deux `QStack<Board>` |
| Signaux & slots Qt | `GameEngine` ↔ QML via `Q_PROPERTY` / `Q_INVOKABLE` |
| Mesure du temps | `QElapsedTimer` + `QTimer` (tick 1 s) |
| Sérialisation JSON | `QJsonDocument`, `QJsonObject`, `QJsonArray` |
| Conteneurs Qt | `QVector`, `QStack`, `QVariantList` |

---

##  Problèmes rencontrés & solutions

- **Spawn systématique même sans changement de plateau** : lorsque toutes les tuiles sont déjà calées dans la direction choisie, la grille ne change pas mais un spawn était tout de même déclenché. Résolu en faisant retourner un `bool` à `mergeLine()` pour conditionner le spawn.
- **Synchronisation score / undo** : à chaque undo, le score doit être restauré depuis l'état sauvegardé dans la pile, pas décrémenté manuellement. L'état `Board` encapsule le score pour éviter toute désynchronisation.
- **Chemin de sauvegarde cross-platform** : `save.json` est placé dans le répertoire courant, ce qui peut varier selon l'OS. À terme, `QStandardPaths::AppDataLocation` serait plus robuste.

---


*Projet réalisé dans le cadre du module **S8 PIG** — École Centrale de Lyon — 2025/2026*
