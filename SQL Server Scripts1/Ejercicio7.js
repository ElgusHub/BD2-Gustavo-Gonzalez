// ===============================
// 7. MongoDB - estructura y datos
// ===============================
// Base de datos: deviceService
// Coleccion: reparacionesLog

use("deviceService");

db.reparacionesLog.drop();

// Documentos de ejemplo con eventos y adjuntos
const ejemplos = [
  {
    idRepara: 1,
    eventos: [
      { fecha: new Date("2025-04-10T09:30:00Z"), estado: "Iniciado", detalle: "Revision inicial" },
      { fecha: new Date("2025-04-10T11:00:00Z"), estado: "En testing", detalle: "Cambio de placa madre" },
      { fecha: new Date("2025-04-10T15:00:00Z"), estado: "Terminado", detalle: "Pruebas OK" },
    ],
    notasTecnico: ["Se revisó batería", "Pendiente QA"],
    adjuntos: [{ archivo: "img1.jpg", descripcion: "foto de placa madre dañada" }],
  },
  {
    idRepara: 2,
    eventos: [
      { fecha: new Date("2025-04-11T08:00:00Z"), estado: "Iniciado", detalle: "Diagnostico de pantalla" },
      { fecha: new Date("2025-04-11T14:30:00Z"), estado: "En testing", detalle: "Reemplazo de pieza" },
      { fecha: new Date("2025-04-12T10:00:00Z"), estado: "Terminado", detalle: "Pantalla funcionando correctamente" },
    ],
    notasTecnico: ["Pantalla completamente dañada", "Cliente notificado del costo"],
    adjuntos: [
      { archivo: "pantalla_antes.jpg", descripcion: "Estado inicial de la pantalla" },
      { archivo: "pantalla_despues.jpg", descripcion: "Pantalla reparada" },
    ],
  },
  {
    idRepara: 3,
    eventos: [
      { fecha: new Date("2025-04-12T09:15:00Z"), estado: "Iniciado", detalle: "Revision de conectores" },
      { fecha: new Date("2025-04-12T13:45:00Z"), estado: "Cancelado", detalle: "Cliente decidio no reparar" },
    ],
    notasTecnico: ["Costo muy alto para el cliente"],
    adjuntos: [],
  },
  {
    idRepara: 4,
    eventos: [
      { fecha: new Date("2025-04-13T10:30:00Z"), estado: "Iniciado", detalle: "Limpieza profunda de ventiladores" },
      { fecha: new Date("2025-04-13T12:00:00Z"), estado: "En testing", detalle: "Cambio de placa de red" },
      { fecha: new Date("2025-04-13T16:30:00Z"), estado: "Terminado", detalle: "Sistema funcionando optimo" },
    ],
    notasTecnico: ["Mucho polvo acumulado", "Placa de red en mal estado"],
    adjuntos: [{ archivo: "ventiladores_sucios.jpg", descripcion: "Estado inicial de ventiladores" }],
  },
  {
    idRepara: 5,
    eventos: [
      { fecha: new Date("2025-04-14T08:45:00Z"), estado: "Iniciado", detalle: "Diagnostico de bateria" },
      { fecha: new Date("2025-04-14T11:20:00Z"), estado: "En testing", detalle: "Reemplazo de pieza - bateria nueva" },
      { fecha: new Date("2025-04-14T14:00:00Z"), estado: "Terminado", detalle: "Bateria con carga completa" },
    ],
    notasTecnico: ["Bateria no mantenia carga", "Instalada bateria original"],
    adjuntos: [
      { archivo: "bateria_vieja.jpg", descripcion: "Bateria defectuosa" },
      { archivo: "manual_bateria.pdf", descripcion: "Manual de la nueva bateria" },
    ],
  },
  {
    idRepara: 6,
    eventos: [
      { fecha: new Date("2025-04-15T09:00:00Z"), estado: "Iniciado", detalle: "Revision de puertos USB" },
      { fecha: new Date("2025-04-15T15:30:00Z"), estado: "Terminado", detalle: "Puertos funcionando correctamente" },
    ],
    notasTecnico: ["Solo necesitaba limpieza de contactos"],
    adjuntos: [],
  },
  {
    idRepara: 7,
    eventos: [
      { fecha: new Date("2025-04-16T08:30:00Z"), estado: "Iniciado", detalle: "Problema con placa de sonido" },
      { fecha: new Date("2025-04-16T12:15:00Z"), estado: "En testing", detalle: "Actualizacion de drivers" },
      { fecha: new Date("2025-04-16T16:45:00Z"), estado: "Terminado", detalle: "Audio funcionando perfectamente" },
    ],
    notasTecnico: ["Drivers desactualizados", "Se actualizo firmware"],
    adjuntos: [{ archivo: "driver_log.txt", descripcion: "Log de actualizacion de drivers" }],
  },
  {
    idRepara: 8,
    eventos: [
      { fecha: new Date("2025-04-17T10:00:00Z"), estado: "Iniciado", detalle: "Revision de memoria RAM" },
      { fecha: new Date("2025-04-17T14:20:00Z"), estado: "En testing", detalle: "Reemplazo de pieza - modulo RAM" },
      { fecha: new Date("2025-04-18T09:30:00Z"), estado: "Terminado", detalle: "Sistema estable con nueva RAM" },
    ],
    notasTecnico: ["Modulo RAM defectuoso", "Instalado modulo de mayor capacidad"],
    adjuntos: [
      { archivo: "test_memoria.pdf", descripcion: "Reporte de pruebas de memoria" },
      { archivo: "ram_nueva.jpg", descripcion: "Nuevo modulo instalado" },
    ],
  },
  {
    idRepara: 9,
    eventos: [
      { fecha: new Date("2025-04-18T08:15:00Z"), estado: "Iniciado", detalle: "Cambio de placa base completa" },
      { fecha: new Date("2025-04-18T13:40:00Z"), estado: "En testing", detalle: "Configuracion de BIOS" },
      { fecha: new Date("2025-04-19T11:00:00Z"), estado: "Terminado", detalle: "Sistema completamente operativo" },
    ],
    notasTecnico: ["Placa base completamente dañada", "Migración de datos exitosa"],
    adjuntos: [
      { archivo: "placa_dañada.jpg", descripcion: "Estado de la placa original" },
      { archivo: "placa_nueva.jpg", descripcion: "Nueva placa instalada" },
      { archivo: "config_bios.txt", descripcion: "Configuracion aplicada en BIOS" },
    ],
  },
  {
    idRepara: 10,
    eventos: [
      { fecha: new Date("2025-04-19T09:45:00Z"), estado: "Iniciado", detalle: "Revision de sistema de refrigeracion" },
      { fecha: new Date("2025-04-19T12:30:00Z"), estado: "Cancelado", detalle: "Equipo muy antiguo para reparar" },
    ],
    notasTecnico: ["Repuestos descontinuados", "Se recomendo equipo nuevo"],
    adjuntos: [{ archivo: "cotizacion_nuevo.pdf", descripcion: "Cotizacion de equipo nuevo" }],
  },
];

db.reparacionesLog.insertMany(ejemplos);

// Consultas ejemplo
// a) Ver eventos por IdRepara
db.reparacionesLog.find({ idRepara: 1 });
// b) Reparaciones con eventos que mencionen "placa"
db.reparacionesLog.find({ "eventos.detalle": /placa/i });
// c) Reparaciones con imágenes adjuntas
db.reparacionesLog.find({ adjuntos: { $exists: true, $ne: [] } });
// d) Contar reparaciones con acción "Reemplazo de pieza"
db.reparacionesLog.countDocuments({ "eventos.detalle": /Reemplazo de pieza/i });
