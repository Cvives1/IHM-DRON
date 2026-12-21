#pragma once
#include <QVariantMap>

class Almacen {
  public:
    explicit Almacen(QString carpeta);
    QVariantList leer(const QString &nombre);
    bool guardar(const QString &nombre, const QVariantList &lista);
    bool registrar(const QVariantMap &evento);
    QVariantList historico();
    QString error;
    const QString ruta;

  private:
    bool fallo(const QString &nombre);
};
