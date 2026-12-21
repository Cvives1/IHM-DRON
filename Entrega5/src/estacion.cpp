#include "estacion.h"
#include <QDateTime>
#include <QPoint>
#include <QUuid>
#include <cmath>

static QString id() {
    return QUuid::createUuid().toString(QUuid::WithoutBraces);
}
static QString fecha() {
    return QDateTime::currentDateTime().toString("dd/MM/yyyy HH:mm:ss");
}
static QVariantMap punto(double x, double y) {
    return {{"id", id()}, {"x", x}, {"y", y}, {"altura", 30}, {"foto", true}};
}
static QString gps(double x, double y) {
    // Aproximación local de la planta ficticia. Origen H = (186,456).
    return QString("%1° N    %2° O")
        .arg(39.48 + (456 - y) / 111111, 0, 'f', 5)
        .arg(.34 - (x - 186) / 85700, 0, 'f', 5);
}
static double distanciaBorde(double x, double y, int borde) {
    return std::min({x - borde, 1200 - borde - x, y - borde, 600 - borde - y});
}
static QVariantMap buscar(const QVariantList &lista, const QString &codigo) {
    for (const auto &a : lista)
        if (a.toMap()["codigo"] == codigo)
            return a.toMap();
    return {};
}
Estacion::Estacion(FuenteDron &fuente, const QString &directorio) : dron(fuente), disco(directorio) {
    tiempo.start();
    historial = disco.historico();
    vuelos = disco.leer("inspecciones.json");
    planes = disco.leer("planes.json");
    if (planes.isEmpty()) {
        QVariantList ruta;
        for (auto xy : {QPoint(252, 414), QPoint(252, 180), QPoint(564, 180), QPoint(564, 414),
                        QPoint(888, 414), QPoint(888, 180)})
            ruta.append(punto(xy.x(), xy.y()));
        planes.append(QVariantMap{{"id", id()},
                                  {"nombre", "Planta Solar Sur"},
                                  {"fecha", fecha()},
                                  {"borde", 90},
                                  {"techo", 120},
                                  {"puntos", ruta}});
        disco.guardar("planes.json", planes);
    }
    borrador = planes.first().toMap();
    connect(&dron, &FuenteDron::muestra, this, &Estacion::actualizar);
    connect(&dron, &FuenteDron::captura, this, &Estacion::anadirFoto);
    connect(&pitido, &QTimer::timeout, this, &Estacion::sonido);
    connect(&perdida, &QTimer::timeout, this, &Estacion::actualizar);
    actualizar();
}

void Estacion::editar() {
    listo = false;
    emit planesCambiados();
    emit marcasCambiadas();
    actualizar();
}
void Estacion::cargar(int indice) {
    if (datos["activo"].toBool() || indice < 0 || indice >= planes.size())
        return;
    borrador = planes[indice].toMap();
    listo = true;
    emit planesCambiados();
    emit marcasCambiadas();
    actualizar();
    emit mensaje("Plantilla cargada");
}
void Estacion::duplicar() {
    if (datos["activo"].toBool())
        return;
    borrador["id"] = id();
    borrador["nombre"] = borrador["nombre"].toString().left(28) + " · copia";
    editar();
}
void Estacion::nueva() {
    if (datos["activo"].toBool())
        return;
    borrador = {
        {"id", id()}, {"nombre", "Nueva misión"}, {"borde", 90}, {"techo", 120}, {"puntos", QVariantList{}}};
    editar();
}
void Estacion::nombre(QString texto) {
    if (datos["activo"].toBool() || texto == borrador["nombre"])
        return;
    borrador["nombre"] = texto.left(36);
    editar();
}
void Estacion::limites(int borde, int techo) {
    if (datos["activo"].toBool())
        return;
    borrador["borde"] = qBound(30, borde, 140);
    borrador["techo"] = qBound(20, techo, 150);
    editar();
}
void Estacion::situar(int indice, double x, double y) {
    if (datos["activo"].toBool() || x < 0 || y < 0 || x > 1200 || y > 600)
        return;
    auto ruta = borrador["puntos"].toList();
    if (indice < 0)
        ruta.append(punto(qRound(x), qRound(y)));
    else if (indice < ruta.size()) {
        auto p = ruta[indice].toMap();
        p["x"] = qRound(x);
        p["y"] = qRound(y);
        ruta[indice] = p;
    } else
        return;
    borrador["puntos"] = ruta;
    editar();
}
void Estacion::modificar(int indice, QString accion) {
    auto ruta = borrador["puntos"].toList();
    if (datos["activo"].toBool() || indice < 0 || indice >= ruta.size())
        return;
    auto p = ruta[indice].toMap();
    if (accion == "quitar")
        ruta.removeAt(indice);
    else {
        if (accion == "foto")
            p["foto"] = !p["foto"].toBool();
        else
            p["altura"] = qBound(5, p["altura"].toInt() + (accion == "+" ? 5 : -5), 180);
        ruta[indice] = p;
    }
    borrador["puntos"] = ruta;
    editar();
}
bool Estacion::guardar() {
    if (datos["activo"].toBool() || borrador["puntos"].toList().isEmpty() ||
        borrador["nombre"].toString().trimmed().isEmpty())
        return false;
    auto lista = planes;
    for (int i = 0; i < lista.size(); i++)
        if (lista[i].toMap()["id"] == borrador["id"]) {
            lista.removeAt(i);
            break;
        }
    borrador["fecha"] = fecha();
    lista.prepend(borrador);
    if (!disco.guardar("planes.json", lista)) {
        emit errorCambiado();
        return false;
    }
    listo = true;
    planes = lista;
    emit planesCambiados();
    emit mensaje("Misión guardada en el equipo");
    return true;
}

bool Estacion::iniciar(bool viento, bool permisos) {
    actualizar();
    if (!listo || datos["activo"].toBool() || !datos["check"].toBool() || !viento || !permisos)
        return false;
    sesion = borrador["nombre"].toString() + " · " + fecha();
    fotos.clear();
    traza = {QVariantMap{{"x", 186}, {"y", 456}}};
    if (!dron.iniciar(borrador)) {
        sesion.clear();
        return false;
    }
    evento("Misión", "Seis comprobaciones correctas", "Despegue en automático");
    return true;
}

void Estacion::actualizar() {
    const auto antes = datos;
    datos = dron.telemetria();
    const bool enlace = datos["conectado"].toBool(), activo = datos["activo"].toBool();
    const double x = datos["x"].toDouble(), y = datos["y"].toDouble();
    int limite = borrador["borde"].toInt(), techo = borrador["techo"].toInt();
    datos["techo"] = techo;
    datos["borde"] = distanciaBorde(x, y, limite);
    datos["gps"] = gps(x, y);
    const double distancia = std::hypot(x - 186, y - 456);
    const double v = qMax(3., 10. - datos["viento"].toDouble() * .12);
    datos["distancia"] = qRound(distancia);
    datos["vuelta"] = int(std::ceil(distancia / v + datos["altura"].toDouble() / 3.));
    datos["margen"] = int(datos["autonomia"].toDouble()) - datos["vuelta"].toInt();
    bool dentro = !datos["intrusion"].toBool();
    for (auto wp : borrador["puntos"].toList()) {
        const auto p = wp.toMap();
        if (distanciaBorde(p["x"].toDouble(), p["y"].toDouble(), limite) < 0 || p["altura"].toInt() > techo)
            dentro = false;
    }
    datos["rutaOk"] = dentro;
    datos["bateriaOk"] = datos["bateria"].toDouble() >= 25 && datos["tension"].toDouble() > 13.2;
    datos["gpsOk"] = datos["sat"].toInt() >= 6;
    datos["radioOk"] = enlace && datos["enlace"].toInt() >= 40;
    datos["vientoOk"] = datos["viento"].toDouble() < 35;
    datos["check"] = dentro && datos["bateriaOk"].toBool() && datos["gpsOk"].toBool() &&
                     datos["radioOk"].toBool() && datos["vientoOk"].toBool();
    if (!enlace && corte < 0) {
        corte = tiempo.elapsed();
        perdida.start(250);
        cancelar();
        evento("Respaldo", "Enlace perdido",
               activo ? (datos["sat"].toInt() < 6 || datos["modo"] == "Aterrizando" ? "Aterrizaje de respaldo"
                                                                                    : "Retorno de respaldo")
                      : "Despegue bloqueado",
               "Sin enlace", "Crítica");
    } else if (enlace && corte >= 0) {
        corte = -1;
        perdida.stop();
        evento("Respaldo", "Señal recuperada", "Reconexión manual");
        emit mensaje("Enlace recuperado");
    }
    datos["sinDatos"] = corte < 0 ? 0 : int((tiempo.elapsed() - corte) / 1000);
    if (activo && enlace && !traza.isEmpty()) {
        auto ant = traza.last().toMap();
        if (std::hypot(x - ant["x"].toDouble(), y - ant["y"].toDouble()) >= 5)
            traza.append(QVariantMap{{"x", x}, {"y", y}});
    }
    if (antes["activo"].toBool() && datos["modo"] != antes["modo"])
        evento("Cambio de modo", antes["modo"].toString(), datos["modo"].toString());
    evaluar();
    if (antes["activo"].toBool() && !activo)
        finalizar();
    emit actualizado();
}

void Estacion::evento(QString tipo, QString causa, QString accion, QString estado, QString prioridad,
                      QString codigo) {
    QVariantMap e{
        {"hora", fecha()},        {"tipo", tipo},
        {"causa", causa},         {"accion", accion},
        {"prioridad", prioridad}, {"estado", estado},
        {"codigo", codigo},       {"mision", sesion.isEmpty() ? borrador["nombre"].toString() : sesion}};
    if (!disco.registrar(e))
        emit errorCambiado();
    historial.prepend(e);
    emit registro();
}

void Estacion::registrarAlarma(const QVariantMap &a, QString estado, QString accion) {
    evento("Alarma", a["causa"].toString(), accion, estado, a["prioridad"].toString(),
           a["codigo"].toString());
}

void Estacion::evaluar() {
    auto nuevas = motor.evaluar(datos, tiempo.elapsed());
    // Mientras no hay enlace, el estado de los demás avisos es desconocido.
    // Conservamos los últimos hasta que llegue una muestra válida.
    if (!datos["conectado"].toBool())
        for (auto v : activas)
            if (v.toMap()["codigo"] != "ALM-02")
                nuevas.append(v);
    bool criticaNueva = false, advertencia = false;
    for (auto &v : nuevas) {
        auto a = v.toMap();
        const auto anterior = buscar(activas, a["codigo"].toString());
        if (!anterior.isEmpty()) {
            auto previa = anterior;
            previa["causa"] = a["causa"];
            previa["accion"] = a["accion"];
            v = previa;
            continue;
        }
        a["reconocida"] = false;
        a["hora"] = fecha();
        a["respuesta"] = "";
        v = a;
        if (a["prioridad"] == "Crítica")
            criticaNueva = true;
        else
            advertencia = true;
        registrarAlarma(a, "Activa", "Recomendación · " + a["accion"].toString());
    }
    for (auto v : activas) {
        auto a = v.toMap();
        if (buscar(nuevas, a["codigo"].toString()).isEmpty()) {
            auto accion = a["respuesta"].toString();
            if (accion.isEmpty())
                accion = a["reconocida"].toBool() ? "Reconocida sin maniobra" : "Sin intervención del piloto";
            if (a["codigo"] == "ALM-02")
                accion = "Reconexión manual tras el respaldo";
            registrarAlarma(a, "Resuelta", accion);
        }
    }
    if (activas == nuevas) {
        if (!eleccion.isEmpty() && !permite(eleccion))
            cancelar();
        return;
    }
    activas = nuevas;
    if (criticaNueva || !permite(eleccion) || activas.isEmpty())
        cancelar();
    emit avisos();
    if (criticaNueva)
        emit emergencia();
    actualizarSonido();
    if (advertencia && !pitido.isActive()) {
        emit sonido();
        QTimer::singleShot(240, this, [this] {
            for (auto v : activas)
                if (v.toMap()["prioridad"] == "Advertencia" && !v.toMap()["reconocida"].toBool()) {
                    emit sonido();
                    break;
                }
        });
    }
}
void Estacion::actualizarSonido() {
    for (auto v : activas) {
        auto a = v.toMap();
        if (a["prioridad"] == "Crítica" && !a["reconocida"].toBool()) {
            if (!pitido.isActive()) {
                emit sonido();
                pitido.start(950);
            }
            return;
        }
    }
    pitido.stop();
}

void Estacion::reconocer(QString codigo) {
    for (auto &v : activas) {
        auto a = v.toMap();
        if ((codigo.isEmpty() || a["codigo"] == codigo) && !a["reconocida"].toBool()) {
            a["reconocida"] = true;
            v = a;
            registrarAlarma(a, "Reconocida", "Aviso silenciado");
        }
    }
    actualizarSonido();
    emit avisos();
}

bool Estacion::permite(const QString &orden) const {
    if (!datos["activo"].toBool() || !datos["conectado"].toBool() || datos["modo"] == "Aterrizando")
        return false;
    if (orden == "Aterrizando")
        return true;
    if (!datos["gpsOk"].toBool())
        return orden == "Manual";
    return orden == "Retorno" || orden == "En pausa";
}
void Estacion::elegir(QString orden) {
    if (!permite(orden))
        return;
    eleccion = orden;
    emit seleccion();
}
void Estacion::cancelar() {
    if (eleccion.isEmpty())
        return;
    eleccion.clear();
    emit seleccion();
}
bool Estacion::confirmar() {
    const auto orden = eleccion;
    cancelar();
    if (!permite(orden))
        return false;
    if (!dron.ordenar(orden))
        return false;
    for (auto &v : activas) {
        auto a = v.toMap();
        a["reconocida"] = true;
        a["respuesta"] = orden;
        v = a;
        registrarAlarma(a, "Reconocida", "Maniobra confirmada · " + orden);
    }
    evento("Maniobra", "Confirmación del piloto", orden);
    actualizarSonido();
    emit avisos();
    emit mensaje("Orden confirmada · " + orden);
    return true;
}
bool Estacion::ordenar(QString orden) {
    if (!datos["activo"].toBool() || !datos["conectado"].toBool() || datos["modo"] == "Aterrizando" ||
        datos["modo"] == "Retorno" || !eleccion.isEmpty())
        return false;
    const bool manual = datos["modo"] == "Manual";
    const bool movimiento = manual && QStringList{"N", "S", "E", "O", "+", "-"}.contains(orden);
    const bool control = QStringList{"En pausa", "Automático", "Manual", "Foto"}.contains(orden);
    if (!activas.isEmpty() && activas.first().toMap()["prioridad"] == "Crítica" &&
        !(movimiento && activas.first().toMap()["reconocida"].toBool()))
        return false;
    if (!control && !movimiento)
        return false;
    return dron.ordenar(orden);
}
void Estacion::reconectar() {
    if (!dron.reconectar())
        emit mensaje("Todavía no hay señal disponible");
}

void Estacion::anadirFoto(QVariantMap foto) {
    foto["gps"] = gps(foto["x"].toDouble(), foto["y"].toDouble());
    foto["notas"] = QVariantList{};
    fotos.append(foto);
    evento("Captura", "Tramo " + foto["tramo"].toString(), foto["gps"].toString());
    emit mensaje("Captura " + QString::number(fotos.size()) + " registrada");
}

void Estacion::finalizar() {
    cancelar();
    evento("Misión", "Aterrizaje completado", QString::number(fotos.size()) + " capturas", "Finalizada");
    traza.append(QVariantMap{{"x", datos["x"]}, {"y", datos["y"]}});
    vuelos.prepend(QVariantMap{{"nombre", sesion}, {"plan", borrador}, {"fotos", fotos}, {"traza", traza}});
    if (!disco.guardar("inspecciones.json", vuelos))
        emit errorCambiado();
    sesion.clear();
    emit archivo();
    emit mensaje("Aterrizaje completado. Inspección disponible en Revisión.");
}

bool Estacion::anotar(int m, int i, QString tipo, QString nota) {
    if (m < 0 || m >= vuelos.size() || nota.trimmed().isEmpty())
        return false;
    auto lista = vuelos;
    auto vuelo = lista[m].toMap();
    auto tomas = vuelo["fotos"].toList();
    if (i < 0 || i >= tomas.size())
        return false;
    auto f = tomas[i].toMap();
    auto notas = f["notas"].toList();
    notas.prepend(QVariantMap{{"tipo", tipo}, {"texto", nota.trimmed().left(160)}, {"hora", fecha()}});
    f["notas"] = notas;
    tomas[i] = f;
    vuelo["fotos"] = tomas;
    lista[m] = vuelo;
    if (!disco.guardar("inspecciones.json", lista)) {
        emit errorCambiado();
        return false;
    }
    vuelos = lista;
    emit archivo();
    emit marcasCambiadas();
    emit mensaje("Incidencia guardada en la captura");
    return true;
}

QVariantList Estacion::marcas() const {
    QVariantList lista;
    const auto puntos = borrador["puntos"].toList();

    for (const auto &m : vuelos) {
        const auto vuelo = m.toMap();

        // Solo considerar vuelos de la plantilla actual
        if (vuelo["plan"].toMap()["id"] != borrador["id"])
            continue;

        for (auto f : vuelo["fotos"].toList()) {
            auto foto = f.toMap();

            if (foto["notas"].toList().isEmpty())
                continue;

            for (int i = 0; i < puntos.size(); ++i) {
                auto p = puntos.at(i).toMap();

                if (p["id"] == foto["punto"] &&
                    p["x"] == foto["x"] &&
                    p["y"] == foto["y"] &&
                    !lista.contains(i))
                    lista.append(i);
            }
        }
    }

    return lista;
}
QVariantList Estacion::filtrar(QString prioridad, QString tipo) const {
    QVariantList lista;
    for (auto e : historial) {
        const auto v = e.toMap();
        if ((prioridad.isEmpty() || v["prioridad"] == prioridad) && (tipo.isEmpty() || v["tipo"] == tipo))
            lista.append(e);
    }
    return lista;
}
