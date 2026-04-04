#include "GameEngine.h"
#include "SaveManager.h"

// ============================================================
// GameEngine.cpp — Implémentation du moteur de jeu
// ============================================================

GameEngine::GameEngine(QObject* parent)
    : QObject(parent), m_board(4), m_best(0),
    m_moveCount(0), m_pausedMs(0)
{
    // Le timer tick chaque seconde pour mettre à jour l'affichage
    connect(&m_clockTimer, &QTimer::timeout, this, &GameEngine::statsChanged);
    m_clockTimer.setInterval(1000);
    startClock();
}

// ── Déplacement principal ────────────────────────────────────
void GameEngine::move(const QString& direction)
{
    if (!m_board.canMove()) return;

    m_history.save(m_board);

    if      (direction == "left")  m_board.moveLeft();
    else if (direction == "right") m_board.moveRight();
    else if (direction == "up")    m_board.moveUp();
    else if (direction == "down")  m_board.moveDown();
    else {
        m_history.undo(m_board);
        return;
    }

    m_board.spawnTile();
    m_moveCount++;

    if (m_board.getScore() > m_best) {
        m_best = m_board.getScore();
        emit bestChanged();
    }

    emit scoreChanged();
    emit boardUpdated();
    emit historyChanged();
    emit statsChanged();
    checkState();
}

// ── Nouvelle partie ──────────────────────────────────────────
void GameEngine::newGame()
{
    m_board.reset();
    m_history.clear();
    resetStats();
    startClock();
    emit scoreChanged();
    emit boardUpdated();
    emit gameOverChanged();
    emit wonChanged();
    emit historyChanged();
    emit statsChanged();
}

// ── Undo ────────────────────────────────────────────────────
void GameEngine::undo()
{
    if (!m_history.canUndo()) return;
    m_board = m_history.undo(m_board);
    if (m_moveCount > 0) m_moveCount--;
    emit scoreChanged();
    emit boardUpdated();
    emit historyChanged();
    emit gameOverChanged();
    emit wonChanged();
    emit statsChanged();
}

// ── Redo ────────────────────────────────────────────────────
void GameEngine::redo()
{
    if (!m_history.canRedo()) return;
    m_board = m_history.redo(m_board);
    m_moveCount++;
    emit scoreChanged();
    emit boardUpdated();
    emit historyChanged();
    emit statsChanged();
    checkState();
}

// ── Sauvegarde ──────────────────────────────────────────────
void GameEngine::saveGame()
{
    SaveManager::save(m_board);
    emit saveStateChanged();
}

// ── Chargement ──────────────────────────────────────────────
void GameEngine::loadGame()
{
    if (!SaveManager::hasSave()) return;
    Board loaded = m_board;
    if (SaveManager::load(loaded)) {
        m_board = loaded;
        m_history.clear();
        resetStats();
        startClock();
        emit scoreChanged();
        emit boardUpdated();
        emit historyChanged();
        emit boardSizeChanged();
        emit statsChanged();
        checkState();
    }
}

// ── Grille pour QML ─────────────────────────────────────────
QVariantList GameEngine::getGrid()
{
    QVariantList list;
    int size = m_board.getSize();
    for (int r = 0; r < size; r++)
        for (int c = 0; c < size; c++)
            list.append(m_board.getValue(r, c));
    return list;
}

// ── Changement de taille ─────────────────────────────────────
void GameEngine::setBoardSize(int size)
{
    if (size == m_board.getSize() || size < 4 || size > 8) return;
    m_board = Board(size);
    m_history.clear();
    resetStats();
    startClock();
    emit boardSizeChanged();
    emit scoreChanged();
    emit boardUpdated();
    emit historyChanged();
    emit gameOverChanged();
    emit wonChanged();
    emit statsChanged();
}

// ── Accesseurs ──────────────────────────────────────────────
int  GameEngine::score()     const { return m_board.getScore(); }
int  GameEngine::best()      const { return m_best; }
bool GameEngine::gameOver()  const { return !m_board.canMove(); }
bool GameEngine::won()       const { return m_board.hasWon(); }
bool GameEngine::canUndo()   const { return m_history.canUndo(); }
bool GameEngine::canRedo()   const { return m_history.canRedo(); }
int  GameEngine::boardSize() const { return m_board.getSize(); }
bool GameEngine::hasSave()   const { return SaveManager::hasSave(); }
int  GameEngine::moveCount() const { return m_moveCount; }

QString GameEngine::elapsedTime() const
{
    // Calcule le temps total = temps pausé + temps actif
    qint64 totalMs = m_pausedMs;
    if (m_elapsedTimer.isValid())
        totalMs += m_elapsedTimer.elapsed();

    int totalSec = static_cast<int>(totalMs / 1000);
    int minutes  = totalSec / 60;
    int seconds  = totalSec % 60;

    // Format mm:ss avec zéro devant si nécessaire
    return QString("%1:%2")
        .arg(minutes, 2, 10, QChar('0'))
        .arg(seconds, 2, 10, QChar('0'));
}

// ── Horloge ─────────────────────────────────────────────────
void GameEngine::startClock()
{
    m_elapsedTimer.start();
    m_clockTimer.start();
}

void GameEngine::stopClock()
{
    if (m_elapsedTimer.isValid())
        m_pausedMs += m_elapsedTimer.elapsed();
    m_elapsedTimer.invalidate();
    m_clockTimer.stop();
}

void GameEngine::resetStats()
{
    m_moveCount = 0;
    m_pausedMs  = 0;
    m_elapsedTimer.invalidate();
    m_clockTimer.stop();
}

// ── État ────────────────────────────────────────────────────
void GameEngine::checkState()
{
    if (!m_board.canMove()) {
        stopClock();   // on arrête le chrono quand la partie est finie
        emit gameOverChanged();
    }
    if (m_board.hasWon()) {
        emit wonChanged();
    }
}
