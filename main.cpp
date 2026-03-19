#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "GameEngine.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    GameEngine gameEngine;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("gameEngine", &gameEngine);
    engine.loadFromModule("Jeu", "Main");

    return app.exec();
}
