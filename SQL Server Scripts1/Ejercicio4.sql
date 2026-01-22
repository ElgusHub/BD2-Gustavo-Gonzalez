USE DeviceService;

/*
EJERCICIO 4
*/
--A

IF OBJECT_ID('sp_RegistrarReparacion','P') IS NOT NULL DROP PROCEDURE sp_RegistrarReparacion;
GO
CREATE PROCEDURE dbo.sp_RegistrarReparacion
    @NumSerie    CHAR(10),
    @IdProd      INT,
    @IdEmp       INT,
    @CostoRepara MONEY,
    @Mensaje     NCHAR(50) OUTPUT    
AS
BEGIN
    SET NOCOUNT ON; --Para no mostrar las filas afectadas 
    SET DATEFORMAT DMY;  -- formateo de fechas D/M/Y

    BEGIN TRY
        /*----------- Validaciones -----------*/
        IF @CostoRepara < 0
        BEGIN
            SET @Mensaje = 'El costo no puede ser negativo.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1
                       FROM Unidad
                       WHERE NumSerie = @NumSerie
                         AND IdProd   = @IdProd)
        BEGIN
            SET @Mensaje = 'La unidad no existe.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1
                       FROM Empleado
                       WHERE IdEmp = @IdEmp)
        BEGIN
            SET @Mensaje = 'El empleado no existe.';
            RETURN;
        END

        IF EXISTS (SELECT 1
                   FROM Repara
                   WHERE NumSerie = @NumSerie
                     AND IdProd   = @IdProd
                     AND IdEmp    = @IdEmp
                     AND CAST(FchRepara AS date) = CAST(GETDATE() AS date))
        BEGIN
            SET @Mensaje = 'Reparación duplicada para hoy.';
            RETURN;
        END

        INSERT INTO Repara (NumSerie, IdProd, IdEmp, FchRepara,
                            CostoRepara, StsRepara, IdEmpQA)
        VALUES (@NumSerie, @IdProd, @IdEmp, GETDATE(),
                @CostoRepara, 'Iniciado', NULL);

        SET @Mensaje = 'Reparacion registrada con éxito.';
    END TRY
    BEGIN CATCH
        /* Capturamos cualquier error inesperado */
        SET @Mensaje = 'Ha habido un error';
    END CATCH
END;
GO

DECLARE @Msg NCHAR(50);

EXEC dbo.sp_RegistrarReparacion
     @NumSerie    = 'TBZ1001',
     @IdProd      = 2,         
     @IdEmp       = 3,           
     @CostoRepara = 175,        
     @Mensaje     = @Msg OUTPUT; -- ? captura mensaje
SELECT 'Resultado 4.1' AS Prueba, @Msg AS MensajeDeSalida;

EXEC dbo.sp_RegistrarReparacion
     @NumSerie    = 'TBZ1001',
     @IdProd      = 2,
     @IdEmp       = 3,         
     @CostoRepara = 200,
     @Mensaje     = @Msg OUTPUT;
SELECT 'Resultado 4.2' AS Prueba, @Msg AS MensajeDeSalida;



/*==============================================================
  4.b  
==============================================================*/

IF OBJECT_ID('fn_CalcularTiempoReparacion','FN') IS NOT NULL DROP FUNCTION fn_CalcularTiempoReparacion;

GO
CREATE FUNCTION dbo.fn_CalcularTiempoReparacion(@NumSerie CHAR(10), @IdProd INT)
RETURNS INT
AS
BEGIN
    DECLARE @Dias INT;

    SELECT	@Dias = COUNT(DISTINCT CAST(FchRepara AS date))
    FROM	Repara
    WHERE	NumSerie = @NumSerie AND
			IdProd   = @IdProd;

    IF @Dias = 0
        SET @Dias = NULL;

    RETURN @Dias;
END;
GO

-- Consultas de prueba
SELECT dbo.fn_CalcularTiempoReparacion('SWX0001', 1) AS Dias_SWX0001; 
SELECT dbo.fn_CalcularTiempoReparacion('TBZ1001', 2) AS Dias_TBZ1001;  
SELECT dbo.fn_CalcularTiempoReparacion('DRN9002', 3) AS Dias_DRN9002; 
SELECT dbo.fn_CalcularTiempoReparacion('TBZ1002', 2) AS Dias_TBZ1002; 
SELECT dbo.fn_CalcularTiempoReparacion('SWX0003', 1) AS Dias_SWX0003; 