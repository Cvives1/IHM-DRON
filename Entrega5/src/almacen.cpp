#include "almacen.h"
#include <QDir>
#include <QFile>
#include <QJsonDocument>
#include <QSaveFile>

Almacen::Almacen(QString carpeta) : ruta(carpeta + "/") {
    if (!QDir().mkpath(ruta))
        fallo("la carpeta local");
}
bool Almacen::fallo(const QString &nombre) {
    error = "Error de almacenamiento en " + nombre + ". Comprueba la carpeta de datos.";
    return false;
}
QVariantList Almacen::leer(const QString &nombre) {
    QFile f(ruta + nombre);
    if (!f.exists())
        return {};
    if (f.open(QIODevice::ReadOnly)) {
        const auto doc = QJsonDocument::fromJson(f.readAll());
        if (doc.isArray())
            return doc.toVariant().toList();
    }
    fallo(nombre);
    return {};
}
bool Almacen::guardar(const QString &nombre, const QVariantList &lista) {
    if (!error.isEmpty())
        return false; // No sobrescribir una lectura fallida.
    QSaveFile f(ruta + nombre);
    auto bytes = QJsonDocument::fromVariant(lista).toJson(QJsonDocument::Compact);
    if (!f.open(QIODevice::WriteOnly) || f.write(bytes) != bytes.size() || !f.commit())
        return fallo(nombre);
    return true;
}
bool Almacen::registrar(const QVariantMap &evento) {
    QFile f(ruta + "eventos.jsonl");
    const auto linea = QJsonDocument::fromVariant(evento).toJson(QJsonDocument::Compact) + '\n';
    if (!f.open(QIODevice::Append) || f.write(linea) != linea.size() || !f.flush())
        return fallo("eventos.jsonl");
    return true;
}
QVariantList Almacen::historico() {
    QFile f(ruta + "eventos.jsonl");
    QVariantList lista;
    if (!f.exists())
        return lista;
    if (!f.open(QIODevice::ReadOnly))
        fallo("eventos.jsonl");
    else
        while (!f.atEnd()) {
            auto doc = QJsonDocument::fromJson(f.readLine());
            if (doc.isObject())
                lista.prepend(doc.toVariant());
            else
                fallo("eventos.jsonl");
        }
    return lista;
}
