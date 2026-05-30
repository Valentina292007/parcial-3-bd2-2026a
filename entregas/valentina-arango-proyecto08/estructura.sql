CREATE DATABASE IF NOT EXISTS hotel_marusya;
USE hotel_marusya;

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

CREATE TABLE habitaciones (
  id_habitacion INT NOT NULL AUTO_INCREMENT,
  numero INT NOT NULL,
  tipo VARCHAR(50) NOT NULL,
  precio_noche DECIMAL(10,2) NOT NULL,
  estado VARCHAR(25) NOT NULL,
  PRIMARY KEY (id_habitacion),
  UNIQUE KEY (numero)
);

CREATE TABLE reserva (
  id_reserva INT NOT NULL AUTO_INCREMENT,
  id_huesped INT NOT NULL,
  id_habitacion INT NOT NULL,
  fecha_ingreso DATE NOT NULL,
  fecha_salida DATE NOT NULL,
  estado VARCHAR(20) NOT NULL,
  PRIMARY KEY (id_reserva),
  FOREIGN KEY (id_huesped) REFERENCES huesped(id_huesped),
  FOREIGN KEY (id_habitacion) REFERENCES habitaciones(id_habitacion)
);

CREATE TABLE consumo (
  id_consumo INT NOT NULL AUTO_INCREMENT,
  id_reserva INT NOT NULL,
  concepto VARCHAR(100) NOT NULL,
  valor DECIMAL(10,2) NOT NULL,
  fecha DATETIME NOT NULL,
  PRIMARY KEY (id_consumo),
  FOREIGN KEY (id_reserva) REFERENCES reserva(id_reserva)
);

CREATE TABLE factura (
  id_factura INT NOT NULL AUTO_INCREMENT,
  id_reserva INT NOT NULL,
  fecha_emision DATETIME NOT NULL,
  total_habitacion DECIMAL(10,2) NOT NULL,
  total_consumos DECIMAL(10,2) NOT NULL,
  total_general DECIMAL(10,2) NOT NULL,
  metodo_pago VARCHAR(20) NOT NULL,
  PRIMARY KEY (id_factura),
  FOREIGN KEY (id_reserva) REFERENCES reserva(id_reserva)
);
