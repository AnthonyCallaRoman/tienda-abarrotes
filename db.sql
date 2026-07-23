CREATE TYPE rol_usuario AS ENUM ('admin', 'empleado');
CREATE TYPE estado_compra AS ENUM ('pendiente', 'recibida', 'cancelada');
CREATE TYPE estado_caja AS ENUM ('abierta', 'cerrada');
CREATE TYPE estado_venta AS ENUM ('completada', 'anulada');
CREATE TYPE metodo_pago AS ENUM ('efectivo', 'tarjeta', 'yape_plin');
CREATE TYPE tipo_movimiento AS ENUM ('entrada', 'salida', 'ajuste');

CREATE TABLE usuario (
    id_usuario SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    rol rol_usuario NOT NULL DEFAULT 'empleado',
    es_activo BOOLEAN NOT NULL DEFAULT true,
    creado_en TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE categoria (
    id_categoria SERIAL PRIMARY KEY,
    nombre VARCHAR(100) UNIQUE NOT NULL,
    descripcion TEXT
);

CREATE TABLE proveedor (
    id_proveedor SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    contacto VARCHAR(150),
    telefono VARCHAR(30),
    direccion TEXT,
    es_activo BOOLEAN NOT NULL DEFAULT true
);

CREATE TABLE producto (
    id_producto SERIAL PRIMARY KEY,
    nombre VARCHAR(200) NOT NULL,
    id_categoria INTEGER REFERENCES categoria(id_categoria),
    id_proveedor INTEGER REFERENCES proveedor(id_proveedor),
    codigo_barras VARCHAR(50) UNIQUE,
    unidad_medida VARCHAR(30) NOT NULL,
    precio_compra DECIMAL(10,2) NOT NULL,
    precio_venta DECIMAL(10,2) NOT NULL,
    stock_actual INTEGER NOT NULL DEFAULT 0,
    stock_minimo INTEGER NOT NULL DEFAULT 0,
    es_activo BOOLEAN NOT NULL DEFAULT true,
    creado_en TIMESTAMP NOT NULL DEFAULT now(),
    actualizado_en TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE compra (
    id_compra SERIAL PRIMARY KEY,
    id_proveedor INTEGER NOT NULL REFERENCES proveedor(id_proveedor),
    id_usuario INTEGER NOT NULL REFERENCES usuario(id_usuario),
    fecha TIMESTAMP NOT NULL DEFAULT now(),
    total DECIMAL(10,2) NOT NULL,
    estado estado_compra NOT NULL DEFAULT 'pendiente'
);

CREATE TABLE compra_detalle (
    id_compra_detalle SERIAL PRIMARY KEY,
    id_compra INTEGER NOT NULL REFERENCES compra(id_compra),
    id_producto INTEGER NOT NULL REFERENCES producto(id_producto),
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    precio_unitario_compra DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL
);

CREATE TABLE caja (
    id_caja SERIAL PRIMARY KEY,
    id_usuario INTEGER NOT NULL REFERENCES usuario(id_usuario),
    fecha_apertura TIMESTAMP NOT NULL DEFAULT now(),
    monto_apertura DECIMAL(10,2) NOT NULL,
    fecha_cierre TIMESTAMP,
    monto_cierre_sistema DECIMAL(10,2),
    monto_cierre_real DECIMAL(10,2),
    diferencia DECIMAL(10,2),
    estado estado_caja NOT NULL DEFAULT 'abierta'
);

CREATE TABLE venta (
    id_venta SERIAL PRIMARY KEY,
    id_usuario INTEGER NOT NULL REFERENCES usuario(id_usuario),
    id_caja INTEGER NOT NULL REFERENCES caja(id_caja),
    fecha TIMESTAMP NOT NULL DEFAULT now(),
    total DECIMAL(10,2) NOT NULL,
    metodo_pago metodo_pago NOT NULL,
    estado estado_venta NOT NULL DEFAULT 'completada'
);

CREATE TABLE venta_detalle (
    id_venta_detalle SERIAL PRIMARY KEY,
    id_venta INTEGER NOT NULL REFERENCES venta(id_venta),
    id_producto INTEGER NOT NULL REFERENCES producto(id_producto),
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    precio_unitario_venta DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL
);

CREATE TABLE movimiento_stock (
    id_movimiento_stock SERIAL PRIMARY KEY,
    id_producto INTEGER NOT NULL REFERENCES producto(id_producto),
    tipo tipo_movimiento NOT NULL,
    cantidad INTEGER NOT NULL,
    referencia_tipo VARCHAR(30) NOT NULL,
    referencia_id INTEGER,
    stock_resultante INTEGER NOT NULL,
    fecha TIMESTAMP NOT NULL DEFAULT now()
);

-- Índices para las consultas más frecuentes
CREATE INDEX idx_productos_stock_bajo ON producto(stock_actual, stock_minimo) WHERE es_activo = true;
CREATE INDEX idx_ventas_caja ON venta(id_caja);
CREATE INDEX idx_movimientos_producto ON movimiento_stock(id_producto, fecha);