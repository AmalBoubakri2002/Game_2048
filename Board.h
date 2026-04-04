#ifndef BOARD_H
#define BOARD_H

#include <QVector>

class Board {

public:
    explicit Board(int size = 4);
    Board(const Board& other);
    Board& operator=(const Board& other) = default;
    ~Board();

    void moveLeft();
    void moveRight();
    void moveUp();
    void moveDown();

    void spawnTile();

    int  getValue(int row, int col) const;
    int  getScore() const;
    int  getSize()  const;

    void setValue(int row, int col, int value);
    void setScore(int score);

    bool isFull()   const;
    bool canMove()  const;
    bool hasWon()   const;

    void reset();

private:
    int m_size;
    int m_score;
    QVector<QVector<int>> m_grid;

    bool mergeLine(QVector<int>& line);
};

#endif
