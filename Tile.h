#ifndef TILE_H
#define TILE_H

// ============================================================
// Tile.h — Une tesselle du damier 2048
//
// CONCEPT C++ (tr.34-39) :
//   - Encapsulation : données en "private", accès via "public"
//   - Constructeur avec valeurs par défaut (tr.39)
//   - Destructeur explicite (bonne pratique)
//   - Méthodes "const" : ne modifient pas l'objet (tr.36)
// ============================================================

class Tile {

public:
    // --- Constructeur avec valeurs par défaut (tr.39) ---
    // Tile()           → case vide en (0,0)
    // Tile(4, 0, 1)    → case valeur 4, ligne 0, colonne 1
    Tile(int value = 0, int row = 0, int col = 0);

    // --- Destructeur (tr.37) ---
    // Ici il ne fait rien de spécial (pas de pointeurs à libérer)
    // mais on le déclare quand même par bonne pratique
    ~Tile();

    // --- Accesseurs en lecture (getters) ---
    // Le mot-clé "const" garantit que ces méthodes ne modifient
    // pas l'objet. Le compilateur vérifie cela pour nous.
    int  getValue() const;
    int  getRow()   const;
    int  getCol()   const;

    // --- Accesseurs en écriture (setters) ---
    void setValue(int value);
    void setRow(int row);
    void setCol(int col);

    // --- Méthode utilitaire ---
    // Retourne true si la case est vide (valeur == 0)
    bool isEmpty() const;

private:
    // --- Données membres (tr.35) ---
    // Convention : préfixe "m_" pour les membres (member)
    // Cela évite la confusion avec les paramètres des méthodes
    int m_value;  // valeur de la tesselle (0 = vide, sinon 2,4,8,16...)
    int m_row;    // ligne   (0 à N-1)
    int m_col;    // colonne (0 à N-1)
};

#endif // TILE_H
