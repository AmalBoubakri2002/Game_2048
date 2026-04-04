#include "Board.h"
#include <QRandomGenerator>
#include <algorithm>

// ============================================================
// Board.cpp — Implémentation du damier
// ============================================================

Board::Board(int size)
    : m_size(size), m_score(0)
{
    m_grid.resize(m_size);
    for (int r = 0; r < m_size; r++)
        m_grid[r].resize(m_size, 0);
    spawnTile();
    spawnTile();
}

Board::Board(const Board& other)
    : m_size(other.m_size),
    m_score(other.m_score),
    m_grid(other.m_grid)
{
}

Board::~Board() {}

// ── Logique de fusion d'une ligne ───────────────────────────
// Compacte les valeurs non-nulles vers la gauche,
// fusionne les paires identiques adjacentes, puis
// complète avec des zéros.
bool Board::mergeLine(QVector<int>& line)
{
    QVector<int> original = line;

    // Étape 1 : compacter (retirer les zéros)
    QVector<int> compacted;
    for (int val : line)
        if (val != 0) compacted.append(val);

    // Étape 2 : fusionner les paires
    for (int i = 0; i < compacted.size() - 1; i++) {
        if (compacted[i] == compacted[i + 1]) {
            compacted[i] *= 2;
            m_score += compacted[i];
            compacted.removeAt(i + 1);
        }
    }

    // Étape 3 : rembourrer avec des zéros
    while (compacted.size() < m_size) compacted.append(0);
    line = compacted;
    return line != original;
}

// ── Déplacements ────────────────────────────────────────────
void Board::moveLeft()
{
    for (int r = 0; r < m_size; r++)
        mergeLine(m_grid[r]);
}

void Board::moveRight()
{
    for (int r = 0; r < m_size; r++) {
        std::reverse(m_grid[r].begin(), m_grid[r].end());
        mergeLine(m_grid[r]);
        std::reverse(m_grid[r].begin(), m_grid[r].end());
    }
}

void Board::moveUp()
{
    for (int c = 0; c < m_size; c++) {
        QVector<int> col;
        for (int r = 0; r < m_size; r++) col.append(m_grid[r][c]);
        mergeLine(col);
        for (int r = 0; r < m_size; r++) m_grid[r][c] = col[r];
    }
}

void Board::moveDown()
{
    for (int c = 0; c < m_size; c++) {
        QVector<int> col;
        for (int r = 0; r < m_size; r++) col.append(m_grid[r][c]);
        std::reverse(col.begin(), col.end());
        mergeLine(col);
        std::reverse(col.begin(), col.end());
        for (int r = 0; r < m_size; r++) m_grid[r][c] = col[r];
    }
}

// ── Apparition d'une nouvelle tuile ─────────────────────────
void Board::spawnTile()
{
    if (isFull()) return;
    QVector<QPair<int,int>> empty;
    for (int r = 0; r < m_size; r++)
        for (int c = 0; c < m_size; c++)
            if (m_grid[r][c] == 0)
                empty.append({r, c});
    int idx = QRandomGenerator::global()->bounded(empty.size());
    auto [row, col] = empty[idx];
    m_grid[row][col] = (QRandomGenerator::global()->bounded(10) < 9) ? 2 : 4;
}

// ── Accesseurs ──────────────────────────────────────────────
int  Board::getValue(int row, int col) const { return m_grid[row][col]; }
int  Board::getScore() const { return m_score; }
int  Board::getSize()  const { return m_size;  }

// ── Mutateurs (pour SaveManager) ────────────────────────────
void Board::setValue(int row, int col, int value) { m_grid[row][col] = value; }
void Board::setScore(int score)                   { m_score = score; }

// ── Tests d'état ────────────────────────────────────────────
bool Board::isFull() const {
    for (int r = 0; r < m_size; r++)
        for (int c = 0; c < m_size; c++)
            if (m_grid[r][c] == 0) return false;
    return true;
}

bool Board::canMove() const {
    if (!isFull()) return true;
    for (int r = 0; r < m_size; r++)
        for (int c = 0; c < m_size; c++) {
            if (c+1 < m_size && m_grid[r][c] == m_grid[r][c+1]) return true;
            if (r+1 < m_size && m_grid[r][c] == m_grid[r+1][c]) return true;
        }
    return false;
}

bool Board::hasWon() const {
    for (int r = 0; r < m_size; r++)
        for (int c = 0; c < m_size; c++)
            if (m_grid[r][c] >= 2048) return true;
    return false;
}

// ── Reset ────────────────────────────────────────────────────
// Vide le damier, remet le score à 0, puis spawne 2 tuiles.
void Board::reset() {
    m_score = 0;
    for (int r = 0; r < m_size; r++)
        m_grid[r].fill(0);
    spawnTile();
    spawnTile();
}
