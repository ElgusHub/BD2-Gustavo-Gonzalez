/* ─── 1. Índices que optimizan los filtros y agregaciones de los puntos 3a‑g ─── */
USE DeviceService
/*‑‑- Productos más reparados, costo por producto, etc. → filtra/agrupa por IdProd */
CREATE INDEX IX_Repara_IdProd          ON Repara (IdProd);

 /*‑‑- Punto 3e y 3f agrupan por empleado; 3b ordena por cantidad */
CREATE INDEX IX_Repara_IdEmp           ON Repara (IdEmp);

 /*‑‑- Punto 3a diferencia reparaciones CON / SIN control de calidad */
CREATE INDEX IX_Repara_IdEmpQA         ON Repara (IdEmpQA);

 /*‑‑- Punto 3a requiere contar reparaciones caras (>100)             */
CREATE INDEX IX_Repara_IdProd_Costo    ON Repara (IdProd, CostoRepara);

 /*‑‑- Para filtrar los estados “Iniciado / En testing” en otros puntos */
CREATE INDEX IX_Repara_StsRepara       ON Repara (StsRepara);

 /*‑‑- Para búsquedas por número de serie                              */
CREATE INDEX IX_Repara_NumSerie        ON Repara (NumSerie);
GO