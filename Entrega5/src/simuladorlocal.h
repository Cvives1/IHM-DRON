#pragma once
#include "fuentedron.h"
#include <QElapsedTimer>
#include <QSet>
#include <QTimer>

// Fuente para prácticas sin la clase de la asignatura. No pilota un dron.
class SimuladorLocal : public FuenteDron {
    Q_OBJECT
    Q_PROPERTY(QStringList fallos READ fallos NOTIFY pruebas)
    Q_PROPERTY(int ritmo READ ritmo NOTIFY pruebas)
  public:
    explicit SimuladorLocal(bool relojActivo = true);
    QVariantMap telemetria() const override;
    bool iniciar(const QVariantMap &plan) override;
    bool ordenar(const QString &orden) override;
    bool reconectar() override;
    QStringList fallos() const { return inyecciones.values(); }
    int ritmo() const { return factor; }
    Q_INVOKABLE void alternar(const QString &fallo);
    Q_INVOKABLE void velocidad(int escala);
    Q_INVOKABLE void limpiar();
    void avanzar(double segundos);
  signals:
    void pruebas();

  private:
    void actualizarRadio();
    double viento() const;
    void foto(int tramo, const QString &id);
    double x = 186, y = 456, altura = 0, rumbo = 0, rapidez = 0, energia = 1728;
    int factor = 4, siguiente = 0;
    bool conectado = true, activo = false;
    QString modo = "En tierra";
    QSet<QString> inyecciones;
    QVariantList puntos;
    QTimer reloj;
    QElapsedTimer tiempo;
    QVariantMap ultima;
};
