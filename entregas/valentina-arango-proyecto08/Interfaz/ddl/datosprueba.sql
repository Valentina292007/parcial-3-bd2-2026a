-- =============================================
-- HOTEL BRISA COLOMBIA
-- Script de datos de prueba
-- Proyecto N°08 - Base de Datos II - 2026
-- =============================================

USE hotel_brisa;

-- Tipos de habitación
INSERT INTO tipo_habitacion (nombre, descripcion, precio_base) VALUES
('Normal 1 Persona', 'Habitación estándar para una persona', 85000),
('Normal 2 Personas', 'Habitación estándar para dos personas', 170000),
('Normal Pareja', 'Habitación estándar para pareja', 230000),
('VIP 1 Persona', 'Habitación VIP para una persona', 200000),
('VIP 2 Personas', 'Habitación VIP para dos personas', 340000);

-- 20 Habitaciones
INSERT INTO habitaciones (numero, id_tipo, precio_noche, estado) VALUES
(101, 1, 85000, 'disponible'),
(102, 1, 85000, 'disponible'),
(103, 1, 85000, 'disponible'),
(104, 2, 170000, 'disponible'),
(105, 2, 170000, 'disponible'),
(106, 2, 170000, 'disponible'),
(107, 3, 230000, 'disponible'),
(108, 3, 230000, 'disponible'),
(109, 3, 230000, 'disponible'),
(110, 3, 230000, 'mantenimiento'),
(201, 4, 200000, 'disponible'),
(202, 4, 200000, 'disponible'),
(203, 4, 200000, 'disponible'),
(204, 5, 340000, 'disponible'),
(205, 5, 340000, 'disponible'),
(206, 1, 85000, 'disponible'),
(207, 2, 170000, 'disponible'),
(208, 3, 230000, 'disponible'),
(209, 4, 200000, 'mantenimiento'),
(210, 5, 340000, 'disponible');

-- Catálogo de servicios
INSERT INTO servicio (nombre, precio) VALUES
('Minibar / Bebidas', 0),
('Restaurante / Comidas', 0),
('Servicio de Lavandería', 0),
('Piscina', 20000),
('Gimnasio', 25000),
('Spa', 40000),
('Cupo Todo Incluido', 70000);

-- 30 espacios de parqueadero
INSERT INTO parqueadero (numero_espacio, estado) VALUES
(1,'libre'),(2,'libre'),(3,'libre'),(4,'libre'),(5,'libre'),
(6,'libre'),(7,'libre'),(8,'libre'),(9,'libre'),(10,'libre'),
(11,'libre'),(12,'libre'),(13,'libre'),(14,'libre'),(15,'libre'),
(16,'libre'),(17,'libre'),(18,'libre'),(19,'libre'),(20,'libre'),
(21,'libre'),(22,'libre'),(23,'libre'),(24,'libre'),(25,'libre'),
(26,'libre'),(27,'libre'),(28,'libre'),(29,'libre'),(30,'libre');

-- 15 Huéspedes
INSERT INTO huesped (nombre, apellido, documento, telefono, email) VALUES
('Carlos', 'Rodríguez', '1002345678', '3112345678', 'carlos@gmail.com'),
('Alexandra', 'Hernandez', '1096193500', '3222945023', 'aleherqui75@gmail.com'),
('Luis', 'García', '1004567890', '3134567890', 'luis@gmail.com'),
('Laura', 'López', '1005678901', '3145678901', 'laura@gmail.com'),
('Andrés', 'Hernández', '1006789012', '3156789012', 'andres@gmail.com'),
('Yireth', 'Arenas', '1096203233', '3144019616', 'arenasyireth50@gmail.com'),
('Diego', 'Sánchez', '1008901234', '3178901234', 'diego@gmail.com'),
('Valentina', 'Arango', '1097186483', '3045800688', 'valentinaarango067@gmail.com'),
('Sebastián', 'Ramírez', '1010123456', '3190123456', 'sebastian@gmail.com'),
('Camila', 'Flores', '1011234567', '3201234567', 'camila@gmail.com'),
('Julián', 'Vargas', '1012345678', '3212345678', 'julian@gmail.com'),
('Isabella', 'Castro', '1013456789', '3223456789', 'isabella@gmail.com'),
('Camilo', 'Galan', '1098822022', '3014650781', 'bydawn96@gmail.com'),
('Lina', 'Camacho', '1097184338', '3132624803', 'zowimontage@gmail.com'),
('Dayanna', 'Romero', '1096803039', '3043995410', 'dayanna.mercedes.romero08@gmail.com');

-- 20 Reservas en distintos estados
INSERT INTO reserva (id_huesped, id_habitacion, fecha_ingreso, fecha_salida, tipo_estadia, cupo_todo_incluido, estado) VALUES
(1, 1, '2026-05-01', '2026-05-03', 'dia_completo', 0, 'completada'),
(2, 4, '2026-05-02', '2026-05-05', 'dia_completo', 1, 'completada'),
(3, 7, '2026-05-05', '2026-05-07', 'dia_completo', 0, 'completada'),
(4, 11, '2026-05-08', '2026-05-10', 'dia_completo', 1, 'completada'),
(5, 14, '2026-05-10', '2026-05-12', 'dia_completo', 0, 'completada'),
(6, 2, '2026-05-12', '2026-05-14', 'medio_dia', 0, 'completada'),
(7, 5, '2026-05-15', '2026-05-17', 'dia_completo', 1, 'completada'),
(8, 8, '2026-05-18', '2026-05-20', 'dia_completo', 0, 'completada'),
(9, 12, '2026-05-20', '2026-05-22', 'dia_completo', 1, 'completada'),
(10, 15, '2026-05-22', '2026-05-25', 'dia_completo', 0, 'completada'),
(11, 3, '2026-06-01', '2026-06-03', 'dia_completo', 0, 'completada'),
(12, 6, '2026-06-02', '2026-06-04', 'medio_dia', 1, 'completada'),
(13, 9, '2026-06-03', '2026-06-06', 'dia_completo', 0, 'completada'),
(14, 13, '2026-06-04', '2026-06-07', 'dia_completo', 1, 'completada'),
(15, 16, '2026-06-05', '2026-06-08', 'dia_completo', 0, 'completada'),
(1, 17, '2026-06-10', '2026-06-13', 'dia_completo', 1, 'activa'),
(3, 18, '2026-06-11', '2026-06-14', 'dia_completo', 0, 'activa'),
(5, 19, '2026-06-12', '2026-06-15', 'medio_dia', 0, 'pendiente'),
(7, 20, '2026-06-13', '2026-06-16', 'dia_completo', 1, 'pendiente'),
(9, 7, '2026-06-14', '2026-06-17', 'dia_completo', 0, 'pendiente');

-- Acompañantes
INSERT INTO acompanante (id_reserva, nombre, apellido, documento) VALUES
(2, 'María', 'Rodríguez', '1001111111'),
(4, 'Pedro', 'García', '1002222222'),
(7, 'Sofía', 'Martínez', '1003333333'),
(9, 'Juan', 'López', '1004444444'),
(12, 'Lucía', 'Hernández', '1005555555'),
(14, 'Miguel', 'Torres', '1006666666'),
(16, 'Andrea', 'Ramírez', '1007777777');

-- Consumos
INSERT INTO consumo (id_reserva, id_servicio, concepto, valor) VALUES
(1, 4, 'Piscina', 20000),
(1, 5, 'Gimnasio', 25000),
(2, 6, 'Spa', 40000),
(3, 2, 'Restaurante / Comidas', 35000),
(4, 1, 'Minibar / Bebidas', 15000),
(5, 4, 'Piscina', 40000),
(6, 3, 'Servicio de Lavandería', 20000),
(7, 2, 'Restaurante / Comidas', 50000),
(8, 6, 'Spa', 80000),
(9, 5, 'Gimnasio', 25000),
(10, 1, 'Minibar / Bebidas', 18000),
(11, 4, 'Piscina', 20000),
(12, 2, 'Restaurante / Comidas', 45000);