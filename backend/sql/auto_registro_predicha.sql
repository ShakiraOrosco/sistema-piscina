-- Agrega la columna `origen` a `medicion` para distinguir lecturas reales de sensores
-- ('sensor') de lecturas registradas automáticamente por predicción ('predicha').
ALTER TABLE medicion
ADD COLUMN IF NOT EXISTS origen VARCHAR(20) NOT NULL DEFAULT 'sensor';
