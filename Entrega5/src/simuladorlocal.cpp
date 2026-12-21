#include "simuladorlocal.h"
#include <QDateTime>
#include <QtMath>
#include <cmath>

SimuladorLocal::SimuladorLocal(bool relojActivo) {
    connect(&reloj, &QTimer::timeout, this, [this] {
        const double dt = tiempo.restart() / 1000.0;
        if (activo)
            avanzar(qMin(0.5, dt) * factor);
    });
    tiempo.start();
    if (relojActivo)
        reloj.start(100);
}

double SimuladorLocal::viento() const {
    return inyecciones.contains("viento") ? 48 : inyecciones.contains("brisa") ? 37 : 9;
}

QVariantMap SimuladorLocal::telemetria() const {
    if (!conectado) {
        auto dato = ultima;
        dato["conectado"] = false;
        dato["disponible"] = !inyecciones.contains("radio");
        dato["enlace"] = 0;
        return dato;
    }
    const double carga = energia / 18;
    const bool baja = inyecciones.contains("bateria");
    double autonomia = (baja ? qMin(energia, 50.0) : energia) / (1 + viento() / 100);
    if (!baja && inyecciones.contains("margen")) {
        const double vuelta =
            std::ceil(std::hypot(x - 186, y - 456) / qMax(3., 10. - viento() * .12) + altura / 3.);
        autonomia = qMin(autonomia, 1.17 * vuelta);
    }
    return {{"x", x},
            {"y", y},
            {"altura", altura},
            {"rumbo", rumbo},
            {"velocidad", rapidez},
            {"bateria", baja ? qMin(carga, 3.0) : carga},
            {"tension", baja ? 13.1 : 13.2 + carga * .036},
            {"autonomia", autonomia},
            {"viento", viento()},
            {"sat", inyecciones.contains("gps") ? 4 : 14},
            {"enlace", inyecciones.contains("debil") ? 32 : 98},
            {"conectado", true},
            {"disponible", true},
            {"intrusion", inyecciones.contains("zona")},
            {"modo", modo},
            {"activo", activo},
            {"siguiente", siguiente + 1},
            {"total", puntos.size()}};
}

bool SimuladorLocal::iniciar(const QVariantMap &plan) {
    if (activo || !conectado || plan["puntos"].toList().isEmpty())
        return false;
    puntos = plan["puntos"].toList();
    activo = true;
    siguiente = 0;
    x = 186;
    y = 456;
    altura = 5;
    rapidez = 0;
    rumbo = 0;
    modo = "Automático";
    tiempo.restart();
    emit muestra();
    return true;
}

void SimuladorLocal::foto(int tramo, const QString &id) {
    emit captura({{"x", x},
                  {"y", y},
                  {"altura", altura},
                  {"tramo", tramo},
                  {"punto", id},
                  {"hora", QDateTime::currentDateTime().toString("dd/MM/yyyy HH:mm:ss")}});
}

bool SimuladorLocal::ordenar(const QString &orden) {
    if (!activo || !conectado || modo == "Aterrizando")
        return false;
    if (orden == "Foto") {
        foto(qMin(siguiente + 1, int(puntos.size())), "");
    } else if (orden == "Retorno" || orden == "Aterrizando" || orden == "En pausa" || orden == "Manual" ||
               orden == "Automático") {
        modo = orden;
        rapidez = 0;
    } else if (modo == "Manual") {
        if (orden == "N") {
            y -= 10;
            rumbo = 0;
        } else if (orden == "S") {
            y += 10;
            rumbo = 180;
        } else if (orden == "E") {
            x += 10;
            rumbo = 90;
        } else if (orden == "O") {
            x -= 10;
            rumbo = 270;
        } else if (orden == "+")
            altura = qMin(180.0, altura + 5);
        else if (orden == "-")
            altura = qMax(5.0, altura - 5);
        else
            return false;
        x = qBound(10.0, x, 1190.0);
        y = qBound(10.0, y, 590.0);
    } else
        return false;
    emit muestra();
    return true;
}

void SimuladorLocal::avanzar(double dt) {
    if (!activo || dt <= 0)
        return;
    energia = qMax(0., energia - dt * (1 + viento() / 100));
    if (energia == 0)
        modo = "Aterrizando";
    rapidez = 0;
    if (modo == "Aterrizando") {
        altura = qMax(0., altura - 3 * dt);
        if (altura == 0) {
            activo = false;
            modo = "En tierra";
            energia = 1728; // Batería nueva para la próxima práctica.
        }
    } else if (modo == "Retorno" || modo == "Automático") {
        const bool vuelta = modo == "Retorno" || siguiente >= puntos.size();
        const auto p = vuelta ? QVariantMap{} : puntos.at(siguiente).toMap();
        const double dx = (vuelta ? 186 : p["x"].toDouble()) - x;
        const double dy = (vuelta ? 456 : p["y"].toDouble()) - y;
        const double destino = vuelta ? altura : p["altura"].toDouble();
        const double d = std::hypot(dx, dy);
        const double paso = qMin(d, qMax(3., 10. - viento() * .12) * dt);
        rapidez = paso / dt;
        if (d > 0) {
            rumbo = std::fmod(qRadiansToDegrees(std::atan2(dx, -dy)) + 360, 360);
            x += dx * paso / d;
            y += dy * paso / d;
        }
        altura += qBound(-4 * dt, destino - altura, 4 * dt);
        if (paso >= d && qAbs(altura - destino) < .01) {
            if (vuelta)
                modo = "Aterrizando";
            else {
                if (p["foto"].toBool())
                    foto(siguiente + 1, p["id"].toString());
                if (++siguiente == puntos.size())
                    modo = "Retorno";
            }
        }
    }
    if (conectado)
        emit muestra();
}

void SimuladorLocal::actualizarRadio() {
    if (conectado && inyecciones.contains("radio")) {
        ultima = telemetria();
        conectado = false;
        if (activo && modo != "Aterrizando")
            modo = inyecciones.contains("gps") ? "Aterrizando" : "Retorno";
    }
    emit pruebas();
    emit muestra();
}

bool SimuladorLocal::reconectar() {
    if (conectado || inyecciones.contains("radio"))
        return false;
    conectado = true;
    emit muestra();
    return true;
}

void SimuladorLocal::alternar(const QString &fallo) {
    if (!inyecciones.remove(fallo)) {
        if (fallo == "viento")
            inyecciones.remove("brisa");
        if (fallo == "brisa")
            inyecciones.remove("viento");
        if (fallo == "margen")
            inyecciones.remove("bateria");
        if (fallo == "bateria")
            inyecciones.remove("margen");
        inyecciones.insert(fallo);
    }
    actualizarRadio();
}
void SimuladorLocal::limpiar() {
    inyecciones.clear();
    actualizarRadio();
}
void SimuladorLocal::velocidad(int escala) {
    if (escala == 1 || escala == 4 || escala == 12)
        factor = escala;
    emit pruebas();
}
