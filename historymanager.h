#ifndef HISTORYMANAGER_H
#define HISTORYMANAGER_H

#include "Board.h"
#include <QStack>

// ============================================================
// HistoryManager.h — Gestionnaire d'historique (Undo / Redo)
//
// CONCEPT C++ :
//   - Utilise deux piles (QStack) pour implémenter le patron
//     de commande classique undo/redo.
//   - Chaque Board sauvegardé est une copie complète (snapshot)
//     grâce au constructeur de copie de Board.
// ============================================================

class HistoryManager {
public:
    HistoryManager() = default;

    // Sauvegarde l'état AVANT un coup (appelé par GameEngine)
    void save(const Board& board);

    // Annule le dernier coup — retourne l'état précédent
    Board undo(const Board& current);

    // Rejoue le coup annulé — retourne l'état suivant
    Board redo(const Board& current);

    bool canUndo() const;
    bool canRedo() const;

    // Vide les deux piles (nouvelle partie)
    void clear();

    int  undoCount() const;
    int  redoCount() const;

private:
    QStack<Board> m_undoStack;
    QStack<Board> m_redoStack;
};

#endif // HISTORYMANAGER_H
