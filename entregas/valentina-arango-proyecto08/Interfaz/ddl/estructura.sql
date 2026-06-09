-- =============================================
-- HOTEL BRISA COLOMBIA
-- Script DDL - Creación de base de datos
-- Proyecto N°08 - Base de Datos II - 2026
-- =============================================

CREATE DATABASE IF NOT EXISTS hotel_brisa;
USE hotel_brisa;

-- =============================================
-- TABLA: tipo_habitacion
-- =============================================
CREATE TABLE tipo_habitacion (
  id_tipo INT NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(50) NOT NULL,
  descripcion VARCHAR(200),
  precio_base DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (id_tipo)
);

-- =============================================
-- TABLA: habitaciones
-- =============================================
CREATE TABLE habitaciones (
  id_habitacion INT NOT NULL AUTO_INCREMENT,
  numero INT NOT NULL,
  id_tipo INT NOT NULL,
  precio_noche DECIMAL(10,2) NOT NULL,
  estado VARCHAR(25) NOT NULL DEFAULT 'disponible',
  PRIMARY KEY (id_habitacion),
  UNIQUE KEY (numero),
  FOREIGN KEY (id_tipo) REFERENCES tipo_habitacion(id_tipo)
);

-- =============================================
-- TABLA: huesped
-- =============================================
CREATE TABLE huesped (
  id_huesped INT NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(50) NOT NULL,
  apellido VARCHAR(50) NOT NULL,
  documento VARCHAR(20) NOT NULL,
  telefono VARCHAR(15),
  email VARCHAR(100),
  PRIMARY KEY (id_huesped),
  UNIQUE KEY (documento)
);

-- =============================================
-- TABLA: reserva
-- =============================================
CREATE TABLE reserva (
  id_reserva INT NOT NULL AUTO_INCREMENT,
  id_huesped INT NOT NULL,
  id_habitacion INT NOT NULL,
  fecha_ingreso DATE NOT NULL,
  fecha_salida DATE NOT NULL,
  tipo_estadia VARCHAR(20) NOT NULL DEFAULT 'dia_completo',
  cupo_todo_incluido TINYINT(1) NOT NULL DEFAULT 0,
  estado VARCHAR(20) NOT NULL DEFAULT 'pendiente',
  PRIMARY KEY (id_reserva),
  FOREIGN KEY (id_huesped) REFERENCES huesped(id_huesped),
  FOREIGN KEY (id_habitacion) REFERENCES habitaciones(id_habitacion)
);

-- =============================================
-- TABLA: acompanante
-- =============================================
CREATE TABLE acompanante (
  id_acompanante INT NOT NULL AUTO_INCREMENT,
  id_reserva INT NOT NULL,
  nombre VARCHAR(50) NOT NULL,
  apellido VARCHAR(50) NOT NULL,
  documento VARCHAR(20) NOT NULL,
  PRIMARY KEY (id_acompanante),
  FOREIGN KEY (id_reserva) REFERENCES reserva(id_reserva)
);

-- =============================================
-- TABLA: servicio
-- =============================================
CREATE TABLE servicio (
  id_servicio INT NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(100) NOT NULL,
  precio DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (id_servicio)
);

-- =============================================
-- TABLA: consumo
-- =============================================
CREATE TABLE consumo (
  id_consumo INT NOT NULL AUTO_INCREMENT,
  id_reserva INT NOT NULL,
  id_servicio INT,
  concepto VARCHAR(100) NOT NULL,
  valor DECIMAL(10,2) NOT NULL,
  fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_consumo),
  FOREIGN KEY (id_reserva) REFERENCES reserva(id_reserva),
  FOREIGN KEY (id_servicio) REFERENCES servicio(id_servicio)
);

-- =============================================
-- TABLA: factura
-- =============================================
CREATE TABLE factura (
  id_factura INT NOT NULL AUTO_INCREMENT,
  id_reserva INT NOT NULL,
  fecha_emision DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  total_habitacion DECIMAL(10,2) NOT NULL,
  total_consumos DECIMAL(10,2) NOT NULL,
  total_general DECIMAL(10,2) NOT NULL,
  metodo_pago VARCHAR(20) NOT NULL,
  PRIMARY KEY (id_factura),
  FOREIGN KEY (id_reserva) REFERENCES reserva(id_reserva)
);

-- =============================================
-- TABLA: parqueadero
-- =============================================
CREATE TABLE parqueadero (
  id_parqueadero INT NOT NULL AUTO_INCREMENT,
  numero_espacio INT NOT NULL,
  id_reserva INT,
  placa VARCHAR(10),
  estado VARCHAR(15) NOT NULL DEFAULT 'libre',
  PRIMARY KEY (id_parqueadero),
  UNIQUE KEY (numero_espacio),
  FOREIGN KEY (id_reserva) REFERENCES reserva(id_reserva)
);