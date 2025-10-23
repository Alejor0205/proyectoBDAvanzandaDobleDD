-- Recomendado: crear un esquema dedicado
CREATE DATABASE IF NOT EXISTS tienda
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE tienda;

-- 1. categorias
CREATE TABLE categorias (
  idCategoria INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL UNIQUE,
  descripcion TEXT
) ENGINE=InnoDB;

-- 2. proveedores
CREATE TABLE proveedores (
  idProveedor INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(150) NOT NULL,
  emailContacto VARCHAR(120) UNIQUE,
  telefonoContacto VARCHAR(25)
) ENGINE=InnoDB;

-- 3. productos
CREATE TABLE productos (
  idProducto INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(150) NOT NULL UNIQUE,
  descripcion TEXT,
  precio DECIMAL(10,2) NOT NULL CHECK (precio > 0),
  costo  DECIMAL(10,2) NOT NULL CHECK (costo >= 0),
  stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
  sku VARCHAR(60) NOT NULL UNIQUE,
  fechaCreacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  activo BOOLEAN NOT NULL DEFAULT TRUE,
  idCategoria INT NOT NULL,
  idProveedor INT NOT NULL,
  CONSTRAINT fkProdCategoria
    FOREIGN KEY (idCategoria) REFERENCES categorias(idCategoria)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fkProdProveedor
    FOREIGN KEY (idProveedor) REFERENCES proveedores(idProveedor)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 4. clientes
CREATE TABLE clientes (
  idCliente INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  apellido VARCHAR(120) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  contrasena VARCHAR(255) NOT NULL,
  direccionEnvio TEXT,
  fechaRegistro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 5. ventas (encabezado)
CREATE TABLE ventas (
  idVenta INT AUTO_INCREMENT PRIMARY KEY,
  idCliente INT NOT NULL,
  fechaVenta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estado ENUM('Pendiente de Pago','Procesando','Enviado','Entregado','Cancelado') NOT NULL,
  total DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  CONSTRAINT fkVentaCliente
    FOREIGN KEY (idCliente) REFERENCES clientes(idCliente)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX (fechaVenta),
  INDEX (estado)
) ENGINE=InnoDB;

-- 6. detalleVentas (lÃneas)
CREATE TABLE detalleVentas (
  idDetalle INT AUTO_INCREMENT PRIMARY KEY,
  idVenta INT NOT NULL,
  idProducto INT NOT NULL,
  cantidad INT NOT NULL CHECK (cantidad > 0),
  precioUnitarioCongelado DECIMAL(10,2) NOT NULL,
  subtotal DECIMAL(12,2) AS (cantidad * precioUnitarioCongelado) STORED,
  CONSTRAINT fkDetVenta
    FOREIGN KEY (idVenta) REFERENCES ventas(idVenta)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fkDetProducto
    FOREIGN KEY (idProducto) REFERENCES productos(idProducto)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  UNIQUE KEY uqVentaProducto (idVenta, idProducto)
) ENGINE=InnoDB;