#ifndef GAMEENGINE_H
#define GAMEENGINE_H

#include <QObject>
#include <QVariantList>
#include <QTimer>
#include <QElapsedTimer>
#include "Board.h"
#include "HistoryManager.h"

class GameEngine : public QObject
{
    Q_OBJECT

    Q_PROPERTY(int  score     READ score     NOTIFY scoreChanged)
    Q_PROPERTY(int  best      READ best      NOTIFY bestChanged)
    Q_PROPERTY(bool gameOver  READ gameOver  NOTIFY gameOverChanged)
    Q_PROPERTY(bool won       READ won       NOTIFY wonChanged)
    Q_PROPERTY(bool canUndo   READ canUndo   NOTIFY historyChanged)
    Q_PROPERTY(bool canRedo   READ canRedo   NOTIFY historyChanged)
    Q_PROPERTY(int  boardSize READ boardSize WRITE setBoardSize NOTIFY boardSizeChanged)
    Q_PROPERTY(bool hasSave   READ hasSave   NOTIFY saveStateChanged)
    Q_PROPERTY(int     moveCount   READ moveCount   NOTIFY statsChanged)
    Q_PROPERTY(QString elapsedTime READ elapsedTime NOTIFY statsChanged)

public:
    explicit GameEngine(QObject* parent = nullptr);

    Q_INVOKABLE void move(const QString& direction);
    Q_INVOKABLE void newGame();
    Q_INVOKABLE void undo();
    Q_INVOKABLE void redo();
    Q_INVOKABLE void saveGame();
    Q_INVOKABLE void loadGame();
    Q_INVOKABLE QVariantList getGrid();
    Q_INVOKABLE void setBoardSize(int size);

    int     score()       const;
    int     best()        const;
    bool    gameOver()    const;
    bool    won()         const;
    bool    canUndo()     const;
    bool    canRedo()     const;
    int     boardSize()   const;
    bool    hasSave()     const;
    int     moveCount()   const;
    QString elapsedTime() const;

signals:
    void scoreChanged();
    void bestChanged();
    void gameOverChanged();
    void wonChanged();
    void boardUpdated();
    void historyChanged();
    void boardSizeChanged();
    void saveStateChanged();
    void statsChanged();

private:
    Board          m_board;
    HistoryManager m_history;
    int            m_best;

    int            m_moveCount;
    QElapsedTimer  m_elapsedTimer;
    QTimer         m_clockTimer;
    qint64         m_pausedMs;

    void checkState();
    void startClock();
    void stopClock();
    void resetStats();
};

#endif
