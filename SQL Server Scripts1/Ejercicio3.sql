USE DeviceService;

--EJERCICIO 3
--A 
/* 
Para todos los productos existentes, mostrar código y descripción, cantidad de
reparaciones con control de calidad realizado, cantidad sin control realizado y
cantidad de reparaciones cuyo valor fue superior a $100.
*/
--CON CASE
SELECT			p.IdProd,
				p.DscProd,
				COUNT(CASE WHEN r.IdEmpQA IS NOT NULL THEN 1 END) AS ReparacionesConQA,
				COUNT(CASE WHEN r.IdEmpQA IS NULL  THEN 1 END) AS ReparacionesSinQA,
				COUNT(CASE WHEN r.CostoRepara > 100 THEN 1 END) AS ReparacionesCostosas
FROM		Producto p LEFT JOIN Repara   r ON r.IdProd = p.IdProd
GROUP BY	p.IdProd, p.DscProd
ORDER BY	p.IdProd;

--CON SUB-CONSULTA
SELECT			p.IdProd,
				p.DscProd,
				(SELECT COUNT(IdRepara) 
				FROM	Repara r 
				WHERE	r.IdEmpQA IS NOT NULL AND
						p.IdProd = r.IdProd) AS ReparacionesConQA,
        
				(SELECT COUNT(IdRepara) 
				FROM	Repara r
				WHERE	r.IdEmpQA IS NULL AND
						p.IdProd = r.IdProd) AS ReparacionesSinQA,
        
				(SELECT COUNT(IdRepara)
				FROM	Repara r
				WHERE	r.CostoRepara > 100 AND
						p.IdProd = r.IdProd) AS ReparacionesCostosas
FROM		Producto p
ORDER BY	p.IdProd;


--B
/* 
Muestra los datos del Empleado con mayor cantidad de reparaciones realizadas.
*/
SELECT TOP (1) WITH TIES
			e.IdEmp, e.NomEmp, e.SueldoEmp, e.TipoEmp,
			COUNT(*) AS CantReparaciones
FROM		Empleado e LEFT JOIN   Repara   r ON r.IdEmp = e.IdEmp
GROUP  BY	e.IdEmp, e.NomEmp, e.SueldoEmp, e.TipoEmp
ORDER  BY	COUNT(*) DESC;

--SIN UTILIZAR JOINS
SELECT TOP (1) WITH TIES
				e.IdEmp,e.NomEmp,e.SueldoEmp,e.TipoEmp,
				/* subconsulta que cuenta las reparaciones del empleado */
				(SELECT COUNT(*) 
				FROM   Repara r
				WHERE  r.IdEmp = e.IdEmp) AS CantReparaciones
FROM		Empleado e
ORDER BY	CantReparaciones DESC;


--C
/* Muestra datos del producto y costo total de reparaciones por producto,
mostrando solo los productos con un costo total superior a $200.
 */
 SELECT			p.IdProd, p.DscProd,
				SUM(r.CostoRepara) AS CostoTotalReparaciones
FROM			Producto p JOIN	Repara r ON r.IdProd = p.IdProd
GROUP BY		p.IdProd, p.DscProd
HAVING			SUM(r.CostoRepara) > 200
ORDER  BY		CostoTotalReparaciones DESC;

--SIN UTILIZAR GROUP BY 
SELECT			p.IdProd, p.DscProd,(SELECT SUM(CostoRepara)
									FROM Repara r
									WHERE r.idProd = p.idProd) AS CostoTotalReparaciones
FROM		Producto p 
WHERE		(SELECT SUM(CostoRepara)
			FROM Repara r
			WHERE r.idProd = p.idProd) > 200
ORDER  BY	CostoTotalReparaciones DESC;
;

--D
/* Datos del producto más reparado. */
SELECT TOP (1) WITH TIES
				p.IdProd, p.DscProd,COUNT(*) AS CantReparaciones
FROM			Producto p JOIN Repara r ON r.IdProd = p.IdProd
GROUP  BY		p.IdProd, p.DscProd
ORDER  BY		COUNT(*) DESC;

--SIN UTILIZAR JOIN
select top (1) with ties
				p.IdProd, p.DscProd,COUNT(*) AS CantReparaciones
from			Producto p, Repara r
where			p.IdProd=r.IdProd
GROUP  BY		p.IdProd, p.DscProd
ORDER  BY		COUNT(*) DESC;


--E
/*  
Escribe una consulta que muestre información detallada de los empleados,
incluyendo:
Clasificación del salario en tres niveles (Alto, Medio, Bajo)
Categoría del empleado según su tipo (Tiempo Completo o Contratado) y nivel
salarial (Senior, Junior, Experimentado).
Cantidad de reparaciones realizadas por cada empleado.
Ordenar la consulta por salario en orden descendente y, en caso de empate, por
el número de reparaciones en orden descendente.
Elige los rangos de clasificación de acuerdo con tu criterio (justifica).
*/

/*
Criterio de rangos salariales (puedes ajustar):
‑ Bajo ≤ $2 000 (Junior)
‑ Medio $2 001 – $3 000 (Experimentado)
‑ Alto  > $3 000 (Senior)
*/

SELECT			e.IdEmp,
				e.NomEmp,
				e.SueldoEmp,
				CASE 
					WHEN e.SueldoEmp > 3000 THEN 'Alto'
					WHEN e.SueldoEmp BETWEEN 2001 AND 3000  THEN 'Medio'
					ELSE 'Bajo'
				END AS NivelSalarial,
				CASE e.TipoEmp WHEN 'T' THEN 'Tiempo Completo' -- Solo los técnicos pueden trabajar Tiempo Completo.
					ELSE 'Contratado' -- Los controladores (QA) son todos contratados.
				END AS CategoriaTipo,
				CASE 
					WHEN e.SueldoEmp > 3000 THEN 'Senior'
					WHEN e.SueldoEmp >=2000 THEN 'Experimentado'
					ELSE 'Junior'
				END AS CategoriaNivel,
				COUNT(r.IdRepara) AS CantReparaciones
FROM		Empleado e LEFT  JOIN Repara r ON r.IdEmp = e.IdEmp
GROUP BY	e.IdEmp, e.NomEmp, e.SueldoEmp, e.TipoEmp
ORDER BY	e.SueldoEmp DESC,
			COUNT(r.IdRepara) DESC;


--F
/*  Muestra el costo total de reparaciones por empleado y un resumen general. */
SELECT			ISNULL(e.IdEmp,0)  AS IdEmp,
				ISNULL(e.NomEmp,'TOTAL GENERAL') AS NomEmp,
				SUM(r.CostoRepara) AS CostoTotal
FROM		Repara r JOIN Empleado e ON e.IdEmp = r.IdEmp
GROUP BY	ROLLUP (e.IdEmp, e.NomEmp)
ORDER BY	GROUPING(e.IdEmp), CostoTotal DESC;

--G 
/* 
Muestra los datos de los Empleados Técnicos que repararon todos los
productos.
*/

SELECT		e.IdEmp, e.NomEmp
FROM		Empleado e
WHERE		e.TipoEmp = 'T' AND 
			NOT EXISTS (  -- hay algún producto que *no* haya reparado
										SELECT 1
										FROM   Producto p
										WHERE NOT EXISTS	(SELECT 1
															FROM   Repara r
															WHERE  r.IdProd = p.IdProd AND
																	r.IdEmp  = e.IdEmp ))
ORDER BY	e.IdEmp;

--Otra forma 
SELECT		e.IdEmp, e.NomEmp
FROM		Empleado e
WHERE		e.TipoEmp = 'T' AND
				(SELECT COUNT(DISTINCT r.idProd) 
				FROM Repara r 
				WHERE r.IdEmp  = e.IdEmp) = (SELECT COUNT(idProd) 
											FROM Producto)
ORDER BY e.IdEmp;