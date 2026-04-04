#ifndef SAVEMANAGER_H
#define SAVEMANAGER_H

#include "Board.h"
#include <QString>

// ============================================================
// SaveManager.h — Sauvegarde / chargement de partie sur disque
//
// CONCEPT C++ :
//   - Classe utilitaire avec méthodes statiques uniquement :
//     pas besoin d'instancier, on appelle SaveManager::save(...)
//   - Utilise Qt JSON (QJsonDocument, QJsonObject, QJsonArray)
//     pour un format lisible et portable.
//
// Format du fichier JSON généré :
// {
//   "size": 4,
//   "score": 1234,
//   "grid": [2, 0, 4, 8, ...]
// }
// ============================================================

class SaveManager {
public:
    // Sauvegarde le board dans un fichier JSON
    // Retourne true si succès
    static bool save(const Board& board, const QString& path = "save.json");

    // Charge un board depuis un fichier JSON
    // Retourne true si succès, modifie board en place
    static bool load(Board& board, const QString& path = "save.json");

    // Vérifie si un fichier de sauvegarde existe
    static bool hasSave(const QString& path = "save.json");
};

#endif // SAVEMANAGER_H
