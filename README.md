# 🎮 Jeu 2048 — Qt / QML / C++

Réplique complète du jeu [2048](https://play2048.co/) développée en **C++17 avec Qt 6 et QML**.  
Le joueur combine des tuiles numérotées sur un damier pour atteindre la tuile **2048**.

---

## Fonctionnalités implémentées

### Jeu de base
- Damier **4×4** (extensible 5×5, 6×6) avec déplacements par les **4 flèches directionnelles**
- **Fusion** des tuiles de même valeur (2+2=4, 4+4=8, …)
- Apparition d'une nouvelle tuile (**2** à 90 %, **4** à 10 %) uniquement si la grille a changé
- Détection automatique de **Game Over** (grille pleine sans fusion possible)
- Détection de **victoire** (atteindre 2048)
- **Score** courant et **meilleur score** de la session

### Historique — Undo / Redo
- **Annulation illimitée** des coups (`↩ Undo` ou `Ctrl+Z`)
- **Rejeu** des coups annulés (`↪ Redo` ou `Ctrl+Y`)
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
| **Taille du damier** | 4×4, 5×5, 6×6 |
| **Police des chiffres** | Arial, Georgia, Courier New, Verdana, Impact |
| **Thème de couleurs** | Classique, Océan, Forêt, Nuit |

### Statistiques en temps réel
- **Compteur de coups** joués dans la partie en cours
- **Chronomètre** affiché en `mm:ss`, s'arrête automatiquement en fin de partie
- Les stats sont affichées sous la grille et dans les overlays Game Over / Victoire

### UX
- **Swipe souris** dans la grille (glissé ≥ 30 px)
- **Raccourcis clavier** `Ctrl+Z` / `Ctrl+Y` affichés dans l'interface
- Boutons avec effet **hover** animé
- Animation du **score** qui grossit à chaque point gagné
- Panneau paramètres **overlay** qui se ferme en cliquant en dehors

---

## Architecture du projet

```
Jeu/
├── main.cpp                — Point d'entrée, exposition de GameEngine à QML
├── Main.qml                — Interface graphique (QML)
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

```
QObject
  └── GameEngine ──── Board           (composition)
                  ├── HistoryManager  (composition)
                  │       └── QStack<Board>  (undo + redo)
                  ├── QElapsedTimer   (chronomètre)
                  └── QTimer          (tick toutes les secondes)

Board ──── QVector<QVector<int>>      (grille N×N)

SaveManager   (méthodes statiques : save / load / hasSave)
Tile          (classe simple, indépendante)
```

---

## Compilation et lancement

### Prérequis
- **Qt 6.8+** avec les modules `Quick` et `Core`
- **CMake 3.16+**
- Compilateur C++17 (GCC, Clang ou MSVC)

### Avec Qt Creator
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

## Contrôles

| Action | Clavier | Souris |
|--------|---------|--------|
| Déplacer les tuiles | `← ↑ ↓ →` | Glisser dans la grille |
| Annuler un coup | `Ctrl+Z` | Bouton ↩ Undo |
| Rejouer un coup | `Ctrl+Y` | Bouton ↪ Redo |
| Nouvelle partie | — | Bouton **Nouvelle partie** |
| Sauvegarder | — | Bouton 💾 Sauver |
| Charger | — | Bouton 📂 Charger |
| Paramètres | — | Bouton ⚙️ |

---

## Format de sauvegarde (`save.json`)

```json
{
    "grid": [0, 0, 2, 0, 0, 4, 0, 0, 0, 0, 8, 0, 2, 0, 0, 0],
    "score": 16,
    "size": 4
}
```

- `grid` : tableau à plat de `size × size` entiers (ligne par ligne)
- `score` : score au moment de la sauvegarde
- `size` : taille du damier (4, 5 ou 6)

---

## Concepts C++ illustrés

| Concept | Où |
|---------|----|
| Encapsulation (`private` / `public`) | `Tile`, `Board`, `GameEngine` |
| Constructeur avec valeurs par défaut | `Tile(int=0, int=0, int=0)`, `Board(int=4)` |
| Constructeur de recopie | `Board::Board(const Board&)` |
| Opérateur d'affectation | `Board::operator=(const Board&)` |
| Liste d'initialisation | Tous les constructeurs |
| Méthodes `const` | Getters de `Board`, `GameEngine` |
| Méthodes statiques | `SaveManager::save()`, `::load()`, `::hasSave()` |
| Patron de pile LIFO | `HistoryManager` avec `QStack<Board>` |
| Signaux & slots Qt | `GameEngine` ↔ QML via `Q_PROPERTY` / `Q_INVOKABLE` |
| Mesure du temps | `QElapsedTimer` + `QTimer` |
| Sérialisation JSON | `QJsonDocument`, `QJsonObject`, `QJsonArray` |

---

*Projet réalisé dans le cadre du module S8 PIG — École Centrale de Lyon*
