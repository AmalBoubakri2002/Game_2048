#include "GameEngine.h"

GameEngine::GameEngine(QObject* parent)
    : QObject(parent), m_board(4), m_best(0)
{
}

void GameEngine::move(const QString& direction)
{
    if (!m_board.canMove()) return;

    if      (direction == "left")  m_board.moveLeft();
    else if (direction == "right") m_board.moveRight();
    else if (direction == "up")    m_board.moveUp();
    else if (direction == "down")  m_board.moveDown();

    m_board.spawnTile();

    if (m_board.getScore() > m_best) {
        m_best = m_board.getScore();
        emit bestChanged();
    }

    emit scoreChanged();
    emit boardUpdated();
    checkState();
}

void GameEngine::newGame()
{
    m_board.reset();
    emit scoreChanged();
    emit boardUpdated();
    emit gameOverChanged();
    emit wonChanged();
}

QVariantList GameEngine::getGrid()
{
    QVariantList list;
    int size = m_board.getSize();
    for (int r = 0; r < size; r++)
        for (int c = 0; c < size; c++)
            list.append(m_board.getValue(r, c));
    return list;
}

int  GameEngine::score()    const { return m_board.getScore(); }
int  GameEngine::best()     const { return m_best; }
bool GameEngine::gameOver() const { return !m_board.canMove(); }
bool GameEngine::won()      const { return m_board.hasWon(); }

void GameEngine::checkState()
{
    if (!m_board.canMove()) emit gameOverChanged();
    if (m_board.hasWon())   emit wonChanged();
}
