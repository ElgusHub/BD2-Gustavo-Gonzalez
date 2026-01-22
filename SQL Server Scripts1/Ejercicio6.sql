USE DeviceService;	
GO
CREATE VIEW vw_ReparacionesActivas AS
SELECT		r.IdRepara, r.NumSerie, r.IdProd, r.IdEmp, r.FchRepara,
			r.CostoRepara, r.StsRepara,
			p.DscProd, e.NomEmp
FROM		Repara r JOIN Producto p ON p.IdProd = r.IdProd JOIN Empleado e ON e.IdEmp  = r.IdEmp
WHERE		r.StsRepara IN ('Iniciado','En testing');


--SIN JOIN
CREATE VIEW vw_ReparacionesActivas2 AS
select		r.IdRepara, r.NumSerie, r.IdProd, r.IdEmp, r.FchRepara,
			r.CostoRepara, r.StsRepara
from		Repara r, Producto p, Empleado e
where		r.IdEmp=e.IdEmp and
			r.IdProd=p.IdProd and
			r.StsRepara in ('Iniciado', 'En testing');



select *
from	vw_ReparacionesActivas

select *
from	vw_ReparacionesActivas2