/* =============================================================
   DeviceRepair - Script Obligatorio
   Este script crea índices, inserta datos de ejemplo, incluye
   consultas solicitadas, procedimientos, funciones, triggers,
   vista y una sugerencia de estructura en MongoDB.
   Base de datos: SQL Server
   Fecha: marzo 2025
   ============================================================= */
GO

/* 0. Creación de la base y tablas principales */
IF DB_ID('DeviceService') IS NULL
    CREATE DATABASE DeviceService;
GO
USE DeviceService;
GO

-- Tabla de empleados
IF OBJECT_ID('Empleado','U') IS NOT NULL DROP TABLE Empleado;
CREATE TABLE Empleado(
    IdEmp     INT IDENTITY PRIMARY KEY,
    NomEmp    VARCHAR(30) NOT NULL,
    FchNacEmp DATE NOT NULL,
    SueldoEmp MONEY,
    TipoEmp   CHAR(1) NOT NULL CHECK (TipoEmp IN ('T','C'))
);

-- Tabla de productos
IF OBJECT_ID('Producto','U') IS NOT NULL DROP TABLE Producto;
CREATE TABLE Producto(
    IdProd   INT IDENTITY PRIMARY KEY,
    DscProd  VARCHAR(30) NOT NULL,
    StkProd  INT,
    CostoProd MONEY
);

-- Tabla de unidades
IF OBJECT_ID('Unidad','U') IS NOT NULL DROP TABLE Unidad;
CREATE TABLE Unidad(
    NumSerie CHAR(10) NOT NULL,
    IdProd   INT      NOT NULL,
    FchFab   DATE,
    FchVto   DATE,
    CONSTRAINT pk_Unidad PRIMARY KEY(NumSerie,IdProd),
    CONSTRAINT fk_ProdUnidad FOREIGN KEY(IdProd) REFERENCES Producto(IdProd)
);

-- Tabla de reparaciones
IF OBJECT_ID('Repara','U') IS NOT NULL DROP TABLE Repara;
CREATE TABLE Repara(
    IdRepara    INT IDENTITY PRIMARY KEY,
    NumSerie    CHAR(10) NOT NULL,
    IdProd      INT NOT NULL,
    IdEmp       INT NOT NULL,
    FchRepara   DATETIME NOT NULL,
    CostoRepara MONEY,
    StsRepara   VARCHAR(20) DEFAULT 'Iniciado' CHECK (StsRepara IN ('Iniciado','En testing','Terminado','Cancelado')),
    IdEmpQA     INT NULL,
    CONSTRAINT uk_Repara UNIQUE(NumSerie,IdProd,IdEmp,FchRepara),
    CONSTRAINT fk_UnidadRepara FOREIGN KEY(NumSerie,IdProd) REFERENCES Unidad(NumSerie,IdProd),
    CONSTRAINT fk_EmpRepara    FOREIGN KEY(IdEmp) REFERENCES Empleado(IdEmp),
    CONSTRAINT fk_EmpQA        FOREIGN KEY(IdEmpQA) REFERENCES Empleado(IdEmp)
);

/* Tablas auxiliares para triggers */
IF OBJECT_ID('HistoricoReparacion','U') IS NOT NULL DROP TABLE HistoricoReparacion;
CREATE TABLE HistoricoReparacion(
    IdHist      INT IDENTITY PRIMARY KEY,
    IdRepara    INT NOT NULL,
    StsAnterior VARCHAR(20),
    StsNuevo    VARCHAR(20),
    FchCambio   DATETIME DEFAULT GETDATE(),
    CONSTRAINT fk_Hist_Repara FOREIGN KEY(IdRepara) REFERENCES Repara(IdRepara)
);

IF OBJECT_ID('HistoricoEliminacionReparaciones','U') IS NOT NULL DROP TABLE HistoricoEliminacionReparaciones;
CREATE TABLE HistoricoEliminacionReparaciones(
    IdHist        INT IDENTITY PRIMARY KEY,
    IdRepara      INT,
    NumSerie      CHAR(10),
    IdProd        INT,
    IdEmp         INT,
    FchRepara     DATETIME,
    StsRepara     VARCHAR(20),
    FchEliminacion DATETIME DEFAULT GETDATE()
);
GO

/* =============================================================
   1. Índices para optimizar consultas
   ============================================================= */
CREATE INDEX IX_Repara_IdProd           ON Repara(IdProd);
CREATE INDEX IX_Repara_IdEmp            ON Repara(IdEmp);
CREATE INDEX IX_Repara_IdEmpQA          ON Repara(IdEmpQA);
CREATE INDEX IX_Repara_IdProd_Costo     ON Repara(IdProd, CostoRepara);
CREATE INDEX IX_Repara_StsRepara        ON Repara(StsRepara);
CREATE INDEX IX_Repara_NumSerie         ON Repara(NumSerie);
GO

/* =============================================================
   2. Datos de prueba
   ============================================================= */
SET NOCOUNT ON;

-- Empleados
INSERT INTO Empleado (NomEmp,FchNacEmp,SueldoEmp,TipoEmp) VALUES
('Ana Tech','1992-05-11',3500,'T'),   -- Id=1
('Bruno QA','1988-11-03',3200,'C'),   -- Id=2
('Clara Tech','1995-02-27',2800,'T'), -- Id=3
('Diego Tech','1990-07-15',1800,'T'), -- Id=4
('Erika QA','1985-09-08',2600,'C');   -- Id=5

-- Productos
INSERT INTO Producto (DscProd,StkProd,CostoProd) VALUES
('Smart-Watch X',50,120),
('Tablet Z-10',30,180),
('Drone Sky-Pro',20,250);

-- Unidades
INSERT INTO Unidad(NumSerie,IdProd,FchFab,FchVto) VALUES
('SWX0001',1,'2023-01-02','2026-01-02'),
('SWX0002',1,'2023-01-10','2026-01-10'),
('TBZ1001',2,'2022-12-05','2025-12-05'),
('TBZ1002',2,'2022-12-15','2025-12-15'),
('DRN9001',3,'2023-03-20','2026-03-20'),
('DRN9002',3,'2023-03-25','2026-03-25'),
('SWX0003',1,'2023-02-01','2026-02-01');

-- Reparaciones
INSERT INTO Repara(NumSerie,IdProd,IdEmp,FchRepara,CostoRepara,StsRepara,IdEmpQA) VALUES
('SWX0001',1,1,'2025-04-10 09:30', 80,'Terminado',2),
('SWX0002',1,3,'2025-04-12 14:10',150,'En testing',NULL),
('TBZ1001',2,1,'2025-04-11 10:00',220,'Terminado',2),
('TBZ1002',2,3,'2025-04-13 15:45', 90,'Cancelado',NULL),
('DRN9001',3,4,'2025-04-09 08:15',130,'Terminado',5),
('DRN9002',3,1,'2025-04-14 11:20',240,'Iniciado',NULL),
('SWX0001',1,4,'2025-04-14 11:20',115,'Iniciado',NULL);
GO

/* =============================================================
   3. Consultas solicitadas
   ============================================================= */
-- a) Por producto: código, descripción y conteos de reparaciones
SELECT  p.IdProd,
        p.DscProd,
        COUNT(CASE WHEN r.IdEmpQA IS NOT NULL THEN 1 END) AS ReparacionesConQA,
        COUNT(CASE WHEN r.IdEmpQA IS NULL THEN 1 END) AS ReparacionesSinQA,
        COUNT(CASE WHEN r.CostoRepara > 100 THEN 1 END) AS ReparacionesCostosas
FROM     Producto p
LEFT JOIN Repara r ON r.IdProd = p.IdProd
GROUP BY p.IdProd, p.DscProd
ORDER BY p.IdProd;

-- b) Empleado con más reparaciones
SELECT TOP (1) WITH TIES
       e.IdEmp, e.NomEmp, COUNT(*) AS CantReparaciones
FROM   Empleado e
LEFT JOIN Repara r ON r.IdEmp = e.IdEmp
GROUP BY e.IdEmp, e.NomEmp
ORDER BY COUNT(*) DESC;

-- c) Productos con costo total de reparaciones > 200
SELECT p.IdProd, p.DscProd, SUM(r.CostoRepara) AS CostoTotalReparaciones
FROM   Producto p
JOIN   Repara r ON r.IdProd = p.IdProd
GROUP BY p.IdProd, p.DscProd
HAVING SUM(r.CostoRepara) > 200
ORDER BY CostoTotalReparaciones DESC;

-- d) Producto más reparado
SELECT TOP (1) WITH TIES p.IdProd, p.DscProd, COUNT(*) AS CantReparaciones
FROM   Producto p
JOIN   Repara r ON r.IdProd = p.IdProd
GROUP BY p.IdProd, p.DscProd
ORDER BY COUNT(*) DESC;

-- e) Información detallada de empleados
/* Rango salarial:
   - Bajo  <= 2000
   - Medio 2001 - 3000
   - Alto  > 3000
   Clasificación Nivel:
   - Sueldo > 3000 -> Senior
   - Sueldo >=2000 -> Experimentado
   - Sueldo < 2000 -> Junior
*/
SELECT e.IdEmp,
       e.NomEmp,
       e.SueldoEmp,
       CASE WHEN e.SueldoEmp > 3000 THEN 'Alto'
            WHEN e.SueldoEmp BETWEEN 2001 AND 3000 THEN 'Medio'
            ELSE 'Bajo' END AS NivelSalarial,
       CASE WHEN e.TipoEmp = 'T' THEN 'Tiempo Completo' ELSE 'Contratado' END AS Categoria,
       CASE WHEN e.SueldoEmp > 3000 THEN 'Senior'
            WHEN e.SueldoEmp >= 2000 THEN 'Experimentado'
            ELSE 'Junior' END AS Nivel,
       COUNT(r.IdRepara) AS CantReparaciones
FROM   Empleado e
LEFT  JOIN Repara r ON r.IdEmp = e.IdEmp
GROUP BY e.IdEmp, e.NomEmp, e.SueldoEmp, e.TipoEmp
ORDER BY e.SueldoEmp DESC, COUNT(r.IdRepara) DESC;

-- f) Costo total de reparaciones por empleado y total general
SELECT ISNULL(e.IdEmp,0) AS IdEmp,
       ISNULL(e.NomEmp,'TOTAL GENERAL') AS NomEmp,
       SUM(r.CostoRepara) AS CostoTotal
FROM   Repara r
JOIN   Empleado e ON e.IdEmp = r.IdEmp
GROUP BY ROLLUP (e.IdEmp, e.NomEmp)
ORDER BY GROUPING(e.IdEmp), CostoTotal DESC;

-- g) Empleados técnicos que repararon todos los productos
SELECT e.IdEmp, e.NomEmp
FROM   Empleado e
WHERE  e.TipoEmp = 'T'
AND    NOT EXISTS (
        SELECT 1 FROM Producto p
        WHERE NOT EXISTS (
            SELECT 1 FROM Repara r
            WHERE r.IdProd = p.IdProd AND r.IdEmp = e.IdEmp ) )
ORDER BY e.IdEmp;
GO

/* =============================================================
   4. Procedimiento almacenado y función
   ============================================================= */
IF OBJECT_ID('sp_RegistrarReparacion','P') IS NOT NULL DROP PROCEDURE sp_RegistrarReparacion;
GO
CREATE PROCEDURE sp_RegistrarReparacion
    @NumSerie    CHAR(10),
    @IdProd      INT,
    @IdEmp       INT,
    @CostoRepara MONEY,
    @Mensaje     NVARCHAR(100) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @CostoRepara < 0
        BEGIN
            SET @Mensaje = N'El costo no puede ser negativo.';
            RETURN;
        END
        IF NOT EXISTS (SELECT 1 FROM Unidad WHERE NumSerie=@NumSerie AND IdProd=@IdProd)
        BEGIN
            SET @Mensaje = N'La unidad no existe.';
            RETURN;
        END
        IF NOT EXISTS (SELECT 1 FROM Empleado WHERE IdEmp=@IdEmp)
        BEGIN
            SET @Mensaje = N'El empleado no existe.';
            RETURN;
        END
        IF EXISTS (SELECT 1 FROM Repara
                   WHERE NumSerie=@NumSerie AND IdProd=@IdProd AND IdEmp=@IdEmp
                     AND CAST(FchRepara AS date)=CAST(GETDATE() AS date))
        BEGIN
            SET @Mensaje = N'Reparación duplicada para hoy.';
            RETURN;
        END
        INSERT INTO Repara(NumSerie,IdProd,IdEmp,FchRepara,CostoRepara,StsRepara,IdEmpQA)
        VALUES(@NumSerie,@IdProd,@IdEmp,GETDATE(),@CostoRepara,'Iniciado',NULL);
        SET @Mensaje = N'Reparación registrada con éxito.';
    END TRY
    BEGIN CATCH
        SET @Mensaje = N'Ha habido un error';
    END CATCH
END;
GO

IF OBJECT_ID('fn_CalcularTiempoReparacion','FN') IS NOT NULL DROP FUNCTION fn_CalcularTiempoReparacion;
GO
CREATE FUNCTION fn_CalcularTiempoReparacion(
    @NumSerie CHAR(10),
    @IdProd   INT
)
RETURNS INT
AS
BEGIN
    DECLARE @Dias INT;
    SELECT @Dias = COUNT(DISTINCT CAST(FchRepara AS date))
    FROM   Repara
    WHERE  NumSerie=@NumSerie AND IdProd=@IdProd;
    IF @Dias=0 SET @Dias=NULL;
    RETURN @Dias;
END;
GO

/* =============================================================
   5. Triggers
   ============================================================= */
IF OBJECT_ID('trg_ControlEstadoReparacion','TR') IS NOT NULL DROP TRIGGER trg_ControlEstadoReparacion;
GO
CREATE TRIGGER trg_ControlEstadoReparacion
ON Repara
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO HistoricoReparacion(IdRepara,StsAnterior,StsNuevo)
    SELECT i.IdRepara, d.StsRepara, i.StsRepara
    FROM inserted i
    JOIN deleted d ON d.IdRepara=i.IdRepara
    WHERE i.StsRepara IN ('Terminado','Cancelado')
      AND i.StsRepara<>d.StsRepara;
END;
GO

IF OBJECT_ID('trg_PrevenirEliminacionReparaciones','TR') IS NOT NULL DROP TRIGGER trg_PrevenirEliminacionReparaciones;
GO
CREATE TRIGGER trg_PrevenirEliminacionReparaciones
ON Repara
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM deleted WHERE StsRepara IN ('En testing','Terminado'))
    BEGIN
        RAISERROR('No se puede eliminar una reparación en testing o terminada.',16,1);
        RETURN;
    END
    INSERT INTO HistoricoEliminacionReparaciones(IdRepara,NumSerie,IdProd,IdEmp,FchRepara,StsRepara)
    SELECT IdRepara,NumSerie,IdProd,IdEmp,FchRepara,StsRepara
    FROM deleted WHERE StsRepara IN ('Iniciado','Cancelado');
    DELETE FROM Repara WHERE IdRepara IN (SELECT IdRepara FROM deleted WHERE StsRepara IN ('Iniciado','Cancelado'));
END;
GO

/* =============================================================
   6. Vista de reparaciones activas
   ============================================================= */
IF OBJECT_ID('vw_ReparacionesActivas','V') IS NOT NULL DROP VIEW vw_ReparacionesActivas;
GO
CREATE VIEW vw_ReparacionesActivas AS
SELECT r.IdRepara, r.NumSerie, r.IdProd, r.IdEmp, r.FchRepara,
       r.CostoRepara, r.StsRepara,
       p.DscProd, e.NomEmp
FROM   Repara r
JOIN   Producto p ON p.IdProd = r.IdProd
JOIN   Empleado e ON e.IdEmp  = r.IdEmp
WHERE  r.StsRepara IN ('Iniciado','En testing');
GO

/* =============================================================
   7. Estructura sugerida en MongoDB (JSON Schema)
   =============================================================
   La colección "reparacionesLog" almacena eventos y adjuntos.
*/
/*
{
  _id: ObjectId(),
  idRepara: Number,
  eventos: [
    { fecha: ISODate(), estado: "Iniciado", detalle: "Revision" },
    { fecha: ISODate(), estado: "En testing", detalle: "Cambio de placa" }
  ],
  notasTecnico: [ "Se revisó batería", "Pendiente QA" ],
  adjuntos: [
    { archivo: "img1.jpg", descripcion: "foto de placa" }
  ]
}

-- Consultas de ejemplo:
-- a) Ver eventos por IdRepara
--    db.reparacionesLog.find({ idRepara: 1 })
-- b) Reparaciones con eventos que mencionen "placa"
--    db.reparacionesLog.find({ "eventos.detalle": /placa/i })
-- c) Reparaciones con imágenes adjuntas
--    db.reparacionesLog.find({ adjuntos: { $exists: true, $ne: [] } })
-- d) Contar reparaciones con acción "Reemplazo de pieza"
--    db.reparacionesLog.countDocuments({ "eventos.detalle": "Reemplazo de pieza" })
*/
GO
