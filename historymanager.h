#ifndef HISTORYMANAGER_H
#define HISTORYMANAGER_H

#include "Board.h"
#include <QStack>

class HistoryManager {
public:
    HistoryManager() = default;

    void save(const Board& board);

    Board undo(const Board& current);

    Board redo(const Board& current);

    bool canUndo() const;
    bool canRedo() const;

    void clear();

    int  undoCount() const;
    int  redoCount() const;

private:
    QStack<Board> m_undoStack;
    QStack<Board> m_redoStack;
};

#endif
