#pragma once
#include <QVariantMap>

// Recibe muestras ya normalizadas y el reloj monotónico en milisegundos.
class Alarmas {
  public:
    QVariantList evaluar(const QVariantMap &v, qint64 ahora);

  private:
    bool margenBajo = false, margenCritico = false;
    qint64 inicioViento = -1, inicioRadio = -1;
};
