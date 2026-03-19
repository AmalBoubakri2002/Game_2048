#ifndef GAMEENGINE_H
#define GAMEENGINE_H

#include <QObject>
#include <QVariantList>
#include "Board.h"

class GameEngine : public QObject
{
    Q_OBJECT

    Q_PROPERTY(int  score    READ score    NOTIFY scoreChanged)
    Q_PROPERTY(int  best     READ best     NOTIFY bestChanged)
    Q_PROPERTY(bool gameOver READ gameOver NOTIFY gameOverChanged)
    Q_PROPERTY(bool won      READ won      NOTIFY wonChanged)

public:
    explicit GameEngine(QObject* parent = nullptr);

    Q_INVOKABLE void move(const QString& direction);
    Q_INVOKABLE void newGame();
    Q_INVOKABLE QVariantList getGrid();

    int  score()    const;
    int  best()     const;
    bool gameOver() const;
    bool won()      const;

signals:
    void scoreChanged();
    void bestChanged();
    void gameOverChanged();
    void wonChanged();
    void boardUpdated();

private:
    Board m_board;
    int   m_best;
    void  checkState();
};

#endif // GAMEENGINE_H
