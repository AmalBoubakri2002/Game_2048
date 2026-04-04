#ifndef GAMEENGINE_H
#define GAMEENGINE_H

#include <QObject>
#include <QVariantList>
#include <QTimer>
#include <QElapsedTimer>
#include "Board.h"
#include "HistoryManager.h"

// ============================================================
// GameEngine.h — Moteur de jeu exposé à QML
//
// CONCEPT C++ / Qt :
//   - Q_PROPERTY relie les données C++ au binding QML
//   - Q_INVOKABLE permet d'appeler des méthodes C++ depuis QML
//   - Les signaux notifient QML des changements d'état
//   - QElapsedTimer mesure le temps écoulé avec précision
//   - QTimer déclenche le signal de mise à jour toutes les secondes
// ============================================================

class GameEngine : public QObject
{
    Q_OBJECT

    // ── Propriétés de jeu ───────────────────────────────────
    Q_PROPERTY(int  score     READ score     NOTIFY scoreChanged)
    Q_PROPERTY(int  best      READ best      NOTIFY bestChanged)
    Q_PROPERTY(bool gameOver  READ gameOver  NOTIFY gameOverChanged)
    Q_PROPERTY(bool won       READ won       NOTIFY wonChanged)

    // ── Historique ──────────────────────────────────────────
    Q_PROPERTY(bool canUndo   READ canUndo   NOTIFY historyChanged)
    Q_PROPERTY(bool canRedo   READ canRedo   NOTIFY historyChanged)

    // ── Taille du damier ────────────────────────────────────
    Q_PROPERTY(int  boardSize READ boardSize WRITE setBoardSize NOTIFY boardSizeChanged)

    // ── Sauvegarde ──────────────────────────────────────────
    Q_PROPERTY(bool hasSave   READ hasSave   NOTIFY saveStateChanged)

    // ── Statistiques ────────────────────────────────────────
    Q_PROPERTY(int     moveCount   READ moveCount   NOTIFY statsChanged)
    Q_PROPERTY(QString elapsedTime READ elapsedTime NOTIFY statsChanged)

public:
    explicit GameEngine(QObject* parent = nullptr);

    // ── Actions invocables depuis QML ───────────────────────
    Q_INVOKABLE void move(const QString& direction);
    Q_INVOKABLE void newGame();
    Q_INVOKABLE void undo();
    Q_INVOKABLE void redo();
    Q_INVOKABLE void saveGame();
    Q_INVOKABLE void loadGame();
    Q_INVOKABLE QVariantList getGrid();
    Q_INVOKABLE void setBoardSize(int size);

    // ── Accesseurs ──────────────────────────────────────────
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

    // ── Statistiques ────────────────────────────────────────
    int            m_moveCount;
    QElapsedTimer  m_elapsedTimer;   // mesure le temps écoulé
    QTimer         m_clockTimer;     // tick chaque seconde → statsChanged
    qint64         m_pausedMs;       // temps accumulé avant pause

    void checkState();
    void startClock();
    void stopClock();
    void resetStats();
};

#endif // GAMEENGINE_H
