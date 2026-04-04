#include "HistoryManager.h"

// ============================================================
// HistoryManager.cpp — Implémentation de l'historique
// ============================================================

void HistoryManager::save(const Board& board)
{
    // On sauvegarde une copie du board avant le coup
    m_undoStack.push(board);
    // Un nouveau coup invalide le futur : on vide le redo
    m_redoStack.clear();
}

Board HistoryManager::undo(const Board& current)
{
    // On pousse l'état actuel dans le redo pour pouvoir revenir
    m_redoStack.push(current);
    // On retourne l'état précédent
    return m_undoStack.pop();
}

Board HistoryManager::redo(const Board& current)
{
    // On pousse l'état actuel dans le undo
    m_undoStack.push(current);
    // On retourne l'état suivant
    return m_redoStack.pop();
}

bool HistoryManager::canUndo() const { return !m_undoStack.isEmpty(); }
bool HistoryManager::canRedo() const { return !m_redoStack.isEmpty(); }

void HistoryManager::clear()
{
    m_undoStack.clear();
    m_redoStack.clear();
}

int HistoryManager::undoCount() const { return m_undoStack.size(); }
int HistoryManager::redoCount() const { return m_redoStack.size(); }
