#ifndef SAVEMANAGER_H
#define SAVEMANAGER_H

#include "Board.h"
#include <QString>

class SaveManager {
public:

    static bool save(const Board& board, const QString& path = "save.json");

    static bool load(Board& board, const QString& path = "save.json");

    static bool hasSave(const QString& path = "save.json");
};

#endif
