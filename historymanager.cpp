#include "HistoryManager.h"


void HistoryManager::save(const Board& board)
{

    m_undoStack.push(board);

    m_redoStack.clear();
}

Board HistoryManager::undo(const Board& current)
{

    m_redoStack.push(current);

    return m_undoStack.pop();
}

Board HistoryManager::redo(const Board& current)
{

    m_undoStack.push(current);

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
