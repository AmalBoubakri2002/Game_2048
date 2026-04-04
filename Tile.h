#ifndef TILE_H
#define TILE_H

class Tile {

public:

    Tile(int value = 0, int row = 0, int col = 0);

    ~Tile();

    int  getValue() const;
    int  getRow()   const;
    int  getCol()   const;

    void setValue(int value);
    void setRow(int row);
    void setCol(int col);

    bool isEmpty() const;

private:
    int m_value;
    int m_row;
    int m_col;
};

#endif
