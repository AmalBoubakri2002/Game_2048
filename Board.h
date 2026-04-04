#ifndef BOARD_H
#define BOARD_H

#include <QVector>

// ============================================================
// Board.h — Le damier de jeu
//
// CONCEPT C++ :
//   - Règle des 3/5 : constructeur de copie, opérateur d'affectation
//     et destructeur sont déclarés explicitement car Board gère
//     des données (la grille) qui doivent être copiées correctement.
//   - Méthodes const : garantissent qu'elles ne modifient pas l'objet.
// ============================================================

class Board {

public:
    explicit Board(int size = 4);
    Board(const Board& other);
    Board& operator=(const Board& other) = default;
    ~Board();

    // ── Déplacements ────────────────────────────────────────
    void moveLeft();
    void moveRight();
    void moveUp();
    void moveDown();

    // ── Gestion des tuiles ──────────────────────────────────
    void spawnTile();

    // ── Accesseurs ──────────────────────────────────────────
    int  getValue(int row, int col) const;
    int  getScore() const;
    int  getSize()  const;

    // ── Mutateurs (pour SaveManager) ────────────────────────
    void setValue(int row, int col, int value);
    void setScore(int score);

    // ── Tests d'état ────────────────────────────────────────
    bool isFull()   const;
    bool canMove()  const;
    bool hasWon()   const;

    // ── Reset ───────────────────────────────────────────────
    void reset();

private:
    int m_size;
    int m_score;
    QVector<QVector<int>> m_grid;

    bool mergeLine(QVector<int>& line);
};

#endif // BOARD_H
