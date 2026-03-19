#include "Tile.h"

// ============================================================
// Tile.cpp — Implémentation de la classe Tile
//
// CONCEPT C++ :
//   - L'opérateur "::" (scope) relie chaque méthode à sa classe
//   - La liste d'initialisation ": m_value(v), ..." (tr.38)
//     initialise les membres AVANT le corps du constructeur
//     C'est plus efficace que d'assigner dans le corps {}
// ============================================================

// --- Constructeur ---
// La liste d'initialisation (après les :) est la bonne façon
// d'initialiser les membres en C++.
// Équivalent à : m_value = value; m_row = row; m_col = col;
// mais plus propre et plus performant pour les objets complexes.
Tile::Tile(int value, int row, int col)
    : m_value(value), m_row(row), m_col(col)
{
    // Corps vide : tout est fait dans la liste d'initialisation
}

// --- Destructeur ---
Tile::~Tile()
{
    // Rien à libérer : pas de new/delete ici
    // Si on avait des pointeurs alloués dynamiquement,
    // c'est ici qu'on ferait "delete ptr;"
}

// --- Getters ---
int Tile::getValue() const { return m_value; }
int Tile::getRow()   const { return m_row;   }
int Tile::getCol()   const { return m_col;   }

// --- Setters ---
void Tile::setValue(int value) { m_value = value; }
void Tile::setRow(int row)     { m_row   = row;   }
void Tile::setCol(int col)     { m_col   = col;   }

// --- isEmpty ---
bool Tile::isEmpty() const
{
    return m_value == 0;
    // Une case avec valeur 0 est considérée "vide" dans le jeu
}
