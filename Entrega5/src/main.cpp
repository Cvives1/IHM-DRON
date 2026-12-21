#include "estacion.h"
#include "simuladorlocal.h"
#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QStandardPaths>

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    app.setOrganizationName("IHM");
    app.setApplicationName("Nadir");
    SimuladorLocal simulador;
    Estacion estacion(simulador, QStandardPaths::writableLocation(QStandardPaths::AppLocalDataLocation));
    QObject::connect(&estacion, &Estacion::sonido, &app, [] { QApplication::beep(); });
    QQmlApplicationEngine motor;
    motor.rootContext()->setContextProperty("estacion", &estacion);
    motor.rootContext()->setContextProperty("simulador", &simulador);
    motor.load(QUrl("qrc:/qml/Main.qml"));
    if (motor.rootObjects().isEmpty())
        return 1;
    return app.exec();
}
