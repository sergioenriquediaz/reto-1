-- =====================================================
-- Base de datos: Gestión de Empleados (Tercera Forma Normal - 3FN)
--
-- Para abrirlo como diagrama ER en MySQL Workbench:
--   File > Import > Reverse Engineer MySQL Create Script...
--   (marcar "Place imported objects on a diagram")
--   y luego File > Save Model As... para obtener el .mwb
-- =====================================================

-- -----------------------------------------------------
-- Esquema
-- -----------------------------------------------------
CREATE SCHEMA IF NOT EXISTS gestion_empleados
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE gestion_empleados;

-- -----------------------------------------------------
-- Paso 1: Tabla Departamentos
-- Cada departamento se guarda UNA sola vez.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Departamentos (
  ID_Departamento      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  Nombre_Departamento  VARCHAR(100) NOT NULL,
  PRIMARY KEY (ID_Departamento),
  UNIQUE KEY uq_nombre_departamento (Nombre_Departamento)
) ENGINE = InnoDB;

-- -----------------------------------------------------
-- Paso 2: Tabla Empleados
-- Referencia al departamento por su ID (clave foránea),
-- no por su nombre, para evitar redundancia.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS Empleados (
  ID_Empleado      INT UNSIGNED  NOT NULL,          -- número de identificación del empleado
  Nombre_Empleado  VARCHAR(150)  NOT NULL,
  Cargo            VARCHAR(100)  NOT NULL,
  Salario          DECIMAL(12,2) NOT NULL,
  ID_Departamento  INT UNSIGNED  NOT NULL,
  PRIMARY KEY (ID_Empleado),
  KEY idx_empleados_departamento (ID_Departamento),
  CONSTRAINT fk_empleados_departamentos
    FOREIGN KEY (ID_Departamento)
    REFERENCES Departamentos (ID_Departamento)
    ON DELETE RESTRICT      -- no se puede borrar un departamento que tenga empleados
    ON UPDATE CASCADE,
  CONSTRAINT chk_salario_positivo CHECK (Salario > 0)
) ENGINE = InnoDB;

-- -----------------------------------------------------
-- Datos de prueba
-- -----------------------------------------------------
INSERT INTO Departamentos (Nombre_Departamento) VALUES
  ('Recursos Humanos'),
  ('Tecnología'),
  ('Contabilidad'),
  ('Ventas');

INSERT INTO Empleados (ID_Empleado, Nombre_Empleado, Cargo, Salario, ID_Departamento) VALUES
  (1001, 'Laura Gómez',     'Analista de Selección', 3200000.00, 1),
  (1002, 'Carlos Pérez',    'Desarrollador Backend', 5500000.00, 2),
  (1003, 'Valentina Ruiz',  'Desarrolladora Frontend', 5200000.00, 2),
  (1004, 'Andrés Martínez', 'Contador',              4100000.00, 3),
  (1005, 'Sofía Herrera',   'Asesora Comercial',     2800000.00, 4),
  (1006, 'Julián Torres',   'Líder de Tecnología',   8000000.00, 2);

-- -----------------------------------------------------
-- Consultas de verificación
-- -----------------------------------------------------

-- Empleados con el nombre de su departamento (JOIN)
SELECT e.ID_Empleado,
       e.Nombre_Empleado,
       e.Cargo,
       e.Salario,
       d.Nombre_Departamento
FROM Empleados e
JOIN Departamentos d ON d.ID_Departamento = e.ID_Departamento
ORDER BY d.Nombre_Departamento, e.Nombre_Empleado;

-- Cantidad de empleados y salario promedio por departamento
SELECT d.Nombre_Departamento,
       COUNT(e.ID_Empleado) AS Total_Empleados,
       ROUND(AVG(e.Salario), 2) AS Salario_Promedio
FROM Departamentos d
LEFT JOIN Empleados e ON e.ID_Departamento = d.ID_Departamento
GROUP BY d.ID_Departamento, d.Nombre_Departamento;
