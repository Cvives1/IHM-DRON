#include "alarmas.h"

static bool sostenido(bool condicion, qint64 &inicio, qint64 ahora) {
    if (!condicion)
        inicio = -1;
    else if (inicio < 0)
        inicio = ahora;
    return condicion && ahora - inicio >= 2000;
}

QVariantList Alarmas::evaluar(const QVariantMap &v, qint64 ahora) {
    QVariantList lista;
    auto agregar = [&](QString codigo, QString causa, QString accion) {
        lista.append(QVariantMap{{"codigo", codigo},
                                 {"causa", causa},
                                 {"accion", accion},
                                 {"prioridad", codigo.startsWith("ALM") ? "Crítica" : "Advertencia"}});
    };
    if (!v["activo"].toBool()) {
        margenBajo = margenCritico = false;
        inicioViento = inicioRadio = -1;
        return lista;
    }
    if (!v["conectado"].toBool()) {
        inicioViento = inicioRadio = -1;
        agregar("ALM-02", "Enlace perdido", "Respaldo activo. Espera la señal y reconecta.");
        return lista;
    }
    const auto autonomia = v["autonomia"].toDouble();
    const auto vuelta = v["vuelta"].toDouble();
    const auto viento = v["viento"].toDouble();
    const auto borde = v["borde"].toDouble();
    const bool gps = v["sat"].toInt() < 6;
    const bool fuera = v["intrusion"].toBool() || borde < 0 || v["altura"].toDouble() > v["techo"].toDouble();
    // Se exige una recuperación de tres puntos para cerrar cada nivel.
    margenBajo = autonomia <= vuelta * (margenBajo ? 1.23 : 1.20);
    margenCritico = autonomia <= vuelta * (margenCritico ? 1.13 : 1.10);
    const bool critica = margenCritico || v["tension"].toDouble() <= 13.2;
    const bool debil = sostenido(v["enlace"].toInt() < 40, inicioRadio, ahora);
    const bool brisa = sostenido(viento >= 35, inicioViento, ahora);

    // Prioridad entre fallos simultáneos. Sin GPS no se ofrece retorno automático.
    if (gps)
        agregar("ALM-04", "GPS insuficiente", "Aterriza o pasa a Manual. El retorno por GPS no es fiable.");
    if (critica)
        agregar("ALM-01", viento >= 35 ? "Batería crítica con viento en contra" : "Batería crítica",
                autonomia < vuelta ? "Margen negativo. Valora el aterrizaje inmediato."
                                   : "Comprueba el margen e inicia el regreso.");
    if (fuera)
        agregar("ALM-03", "Geovalla infringida", "Sal de la zona o desciende. Se recomienda volver.");
    if (viento >= 45)
        agregar("ALM-05", "Viento excesivo", "Regresa al origen o elige dónde aterrizar.");
    if (!critica && margenBajo)
        agregar("ADV-01", "Margen de batería bajo", "Valora terminar el tramo.");
    if (debil)
        agregar("ADV-02", "Señal de radio débil", "No alejes más el dron.");
    if (!fuera && borde < 15)
        agregar("ADV-03", "Geovalla a menos de 15 m", "Reduce la velocidad.");
    if (brisa && viento < 45)
        agregar("ADV-04", "Viento fuerte en contra", "Revisa el nuevo margen de vuelta.");
    return lista;
}
