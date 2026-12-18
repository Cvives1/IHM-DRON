#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QUrl>

// Entrega 4. La aplicación solo abre la interfaz.
int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    engine.load(QUrl(QStringLiteral("qrc:/Main.qml")));
    if (engine.rootObjects().isEmpty())
        return 1;
    return app.exec();
}
