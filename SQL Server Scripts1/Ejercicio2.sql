/* ─── 2. Datos de prueba Test ─── */
USE DeviceService;

SET NOCOUNT ON;
-- 2.1 Empleados
INSERT INTO Empleado (NomEmp, FchNacEmp, SueldoEmp, TipoEmp) VALUES
('Ana Tech',  '1992‑05‑11', 3500, 'T'),   -- Id=1
('Bruno QA',  '1988‑11‑03', 3200, 'C'),   -- Id=2
('Clara Tech','1995‑02‑27', 2800, 'T'),   -- Id=3
('Diego Tech','1990‑07‑15', 1800, 'T'),   -- Id=4
('Erika QA',  '1985‑09‑08', 2600, 'C');   -- Id=5

-- 2.2 Productos
INSERT INTO Producto (DscProd, StkProd, CostoProd) VALUES
('Smart‑Watch X',   50, 120),
('Tablet Z‑10',     30, 180),
('Drone Sky‑Pro',   20, 250);

-- 2.3 Unidades (dos por producto)
INSERT INTO Unidad (NumSerie, IdProd, FchFab, FchVto) VALUES
('SWX0001', 1,'2023‑01‑02','2026‑01‑02'),
('SWX0002', 1,'2023‑01‑10','2026‑01‑10'),
('TBZ1001', 2,'2022‑12‑05','2025‑12‑05'),
('TBZ1002', 2,'2022‑12‑15','2025‑12‑15'),
('DRN9001', 3,'2023‑03‑20','2026‑03‑20'),
('DRN9002', 3,'2023‑03‑25','2026‑03‑25'),
 ('SWX0003', 1, '2023‑02‑01', '2026‑02‑01');


-- 2.4 Reparaciones (mezcla de costos, con y sin QA)
INSERT INTO Repara (NumSerie,IdProd,IdEmp,FchRepara,CostoRepara,StsRepara,IdEmpQA) VALUES
('SWX0001',1,1,'2025‑04‑10 09:30',  80,'Terminado', 2),
('SWX0002',1,3,'2025‑04‑12 14:10',150,'En testing',NULL),
('TBZ1001',2,1,'2025‑04‑11 10:00',220,'Terminado', 2),
('TBZ1002',2,3,'2025‑04‑13 15:45', 90,'Cancelado', NULL),
('DRN9001',3,4,'2025‑04‑09 08:15',130,'Terminado', 5),
('DRN9002',3,1,'2025‑04‑14 11:20',240,'Iniciado', NULL),
('SWX0001',1,4,'2025‑04‑14 11:20',115,'Iniciado', NULL);  -- otra reparación