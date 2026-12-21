#pragma once
#include <QObject>
#include <QVariantMap>

// Contrato interno. Una fuente traduce la API pública del simulador a muestras
// de la estación. Las posiciones locales se expresan en metros al este y al sur.
class FuenteDron : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantMap telemetria READ telemetria NOTIFY muestra)
  public:
    using QObject::QObject;
    virtual QVariantMap telemetria() const = 0;
    virtual bool iniciar(const QVariantMap &plan) = 0;
    virtual bool ordenar(const QString &orden) = 0;
    virtual bool reconectar() = 0;
  signals:
    void muestra();
    void captura(QVariantMap foto);
};
