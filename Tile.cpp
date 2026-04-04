#include "Tile.h"

Tile::Tile(int value, int row, int col)
    : m_value(value), m_row(row), m_col(col)
{

}

Tile::~Tile()
{

}

int Tile::getValue() const { return m_value; }
int Tile::getRow()   const { return m_row;   }
int Tile::getCol()   const { return m_col;   }

void Tile::setValue(int value) { m_value = value; }
void Tile::setRow(int row)     { m_row   = row;   }
void Tile::setCol(int col)     { m_col   = col;   }

bool Tile::isEmpty() const
{
    return m_value == 0;

}
