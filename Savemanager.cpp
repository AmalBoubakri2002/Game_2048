#include "SaveManager.h"
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>

// ============================================================
// SaveManager.cpp — Implémentation de la sauvegarde JSON
// ============================================================

bool SaveManager::save(const Board& board, const QString& path)
{
    QJsonObject obj;
    int size = board.getSize();
    obj["size"]  = size;
    obj["score"] = board.getScore();

    QJsonArray grid;
    for (int r = 0; r < size; r++)
        for (int c = 0; c < size; c++)
            grid.append(board.getValue(r, c));
    obj["grid"] = grid;

    QFile file(path);
    if (!file.open(QIODevice::WriteOnly)) return false;
    file.write(QJsonDocument(obj).toJson());
    return true;
}

bool SaveManager::load(Board& board, const QString& path)
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly)) return false;

    QJsonParseError err;
    QJsonDocument doc = QJsonDocument::fromJson(file.readAll(), &err);
    if (err.error != QJsonParseError::NoError) return false;

    QJsonObject obj = doc.object();
    int size  = obj["size"].toInt(4);
    int score = obj["score"].toInt(0);
    QJsonArray grid = obj["grid"].toArray();

    if (grid.size() != size * size) return false;

    // Board(size) spawne 2 tuiles dans le constructeur,
    // reset() en fait autant — on écrase tout ensuite avec setValue
    Board loaded(size);
    loaded.reset();

    for (int i = 0; i < grid.size(); i++) {
        int r = i / size;
        int c = i % size;
        loaded.setValue(r, c, grid[i].toInt());
    }
    loaded.setScore(score);

    board = loaded;
    return true;
}

bool SaveManager::hasSave(const QString& path)
{
    return QFile::exists(path);
}
