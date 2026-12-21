#pragma once
#include "alarmas.h"
#include "almacen.h"
#include "fuentedron.h"
#include <QElapsedTimer>
#include <QTimer>

class Estacion : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantMap plan READ plan NOTIFY planesCambiados)
    Q_PROPERTY(QVariantList plantillas READ plantillas NOTIFY planesCambiados)
    Q_PROPERTY(bool guardado READ guardado NOTIFY planesCambiados)
    Q_PROPERTY(QVariantMap vuelo READ vuelo NOTIFY actualizado)
    Q_PROPERTY(QVariantList alertas READ alertas NOTIFY avisos)
    Q_PROPERTY(QString pendiente READ pendiente NOTIFY seleccion)
    Q_PROPERTY(QVariantList eventos READ eventos NOTIFY registro)
    Q_PROPERTY(QVariantList misiones READ misiones NOTIFY archivo)
    Q_PROPERTY(QVariantList marcas READ marcas NOTIFY marcasCambiadas)
    Q_PROPERTY(QString error READ error NOTIFY errorCambiado)
    Q_PROPERTY(QString carpeta READ carpeta CONSTANT)
  public:
    Estacion(FuenteDron &fuente, const QString &directorio);
    QVariantMap plan() const { return borrador; }
    QVariantList plantillas() const { return planes; }
    bool guardado() const { return listo; }
    QVariantMap vuelo() const { return datos; }
    QVariantList alertas() const { return activas; }
    QString pendiente() const { return eleccion; }
    QVariantList eventos() const { return historial; }
    QVariantList misiones() const { return vuelos; }
    QVariantList marcas() const;
    QString error() const { return disco.error; }
    QString carpeta() const { return disco.ruta; }
    Q_INVOKABLE void cargar(int indice);
    Q_INVOKABLE void duplicar();
    Q_INVOKABLE void nueva();
    Q_INVOKABLE void nombre(QString texto);
    Q_INVOKABLE void limites(int borde, int techo);
    Q_INVOKABLE void situar(int indice, double x, double y);
    Q_INVOKABLE void modificar(int indice, QString accion);
    Q_INVOKABLE bool guardar();
    Q_INVOKABLE bool iniciar(bool viento, bool permisos);
    Q_INVOKABLE bool ordenar(QString orden);
    Q_INVOKABLE void reconocer(QString codigo);
    Q_INVOKABLE void elegir(QString orden);
    Q_INVOKABLE void cancelar();
    Q_INVOKABLE bool confirmar();
    Q_INVOKABLE void reconectar();
    Q_INVOKABLE bool anotar(int m, int i, QString tipo, QString nota);
    Q_INVOKABLE QVariantList filtrar(QString prioridad, QString tipo) const;
  signals:
    void actualizado();
    void avisos();
    void seleccion();
    void registro();
    void archivo();
    void marcasCambiadas();
    void planesCambiados();
    void errorCambiado();
    void emergencia();
    void sonido();
    void mensaje(QString texto);

  private:
    void actualizar();
    void editar();
    void anadirFoto(QVariantMap foto);
    void finalizar();
    void evaluar();
    void evento(QString tipo, QString causa, QString accion, QString estado = "Registrado",
                QString prioridad = "Informativa", QString codigo = "");
    bool permite(const QString &orden) const;
    void registrarAlarma(const QVariantMap &a, QString estado, QString accion);
    void actualizarSonido();
    FuenteDron &dron;
    Almacen disco;
    Alarmas motor;
    QVariantList planes, activas, historial, vuelos, fotos, traza;
    QVariantMap borrador, datos;
    bool listo = true;
    QString eleccion, sesion;
    QTimer pitido, perdida;
    QElapsedTimer tiempo;
    qint64 corte = -1;
};
