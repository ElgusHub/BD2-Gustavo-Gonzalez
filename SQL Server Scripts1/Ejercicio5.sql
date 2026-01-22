/*
  5. Triggers
*/
USE DeviceService;

IF OBJECT_ID('trg_ControlEstadoReparacion','TR') IS NOT NULL DROP TRIGGER trg_ControlEstadoReparacion;

GO
IF OBJECT_ID('trg_ControlEstadoReparacion','TR') IS NOT NULL DROP TRIGGER trg_ControlEstadoReparacion;
GO
CREATE TRIGGER trg_ControlEstadoReparacion
ON Repara
AFTER UPDATE
AS
BEGIN
    SET		NOCOUNT ON; --Para no mostrar las filas afectadas (Trigger mas limpio)
			INSERT INTO HistoricoReparacion(IdRepara,StsAnterior,StsNuevo)
    --Fuente de los datos: INSERTED y DELETED
	SELECT	i.IdRepara, d.StsRepara, i.StsRepara
    FROM	inserted i JOIN deleted d ON d.IdRepara=i.IdRepara
    WHERE	i.StsRepara IN ('Terminado','Cancelado')AND --Se ejecuta si contiende 'Terminado' o 'Cancelado'
			i.StsRepara<>d.StsRepara; --Verifico si hubo cambios
END;
GO

IF OBJECT_ID('trg_PrevenirEliminacionReparaciones','TR') IS NOT NULL DROP TRIGGER trg_PrevenirEliminacionReparaciones;
GO
CREATE TRIGGER trg_PrevenirEliminacionReparaciones
ON Repara
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON; --Para no mostrar las filas afectadas (Trigger mas limpio)
    IF EXISTS	(SELECT 1 
				FROM deleted 
				WHERE StsRepara IN ('En testing','Terminado'))
    BEGIN
        RAISERROR('No se puede eliminar una reparación en testing o terminada.',16,1); --Severidad y estado
        RETURN;
    END
    INSERT INTO HistoricoEliminacionReparaciones(IdRepara,NumSerie,IdProd,IdEmp,FchRepara,StsRepara)
		SELECT IdRepara,NumSerie,IdProd,IdEmp,FchRepara,StsRepara
		FROM deleted
		WHERE StsRepara IN ('Iniciado','Cancelado');
    DELETE FROM Repara
	WHERE IdRepara IN	(SELECT IdRepara
						FROM deleted
						WHERE StsRepara IN ('Iniciado','Cancelado'));
END;
GO
