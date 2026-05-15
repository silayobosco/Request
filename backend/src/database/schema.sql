-- Enable PostGIS Extension
CREATE EXTENSION IF NOT EXISTS postgis;

-- Enum for vendor status
CREATE TYPE vendor_status AS ENUM ('ACTIVE', 'OFFLINE', 'BUSY');

-- Vendors Table
CREATE TABLE vendors (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    phone_number VARCHAR(50) NOT NULL UNIQUE,
    category VARCHAR(100) NOT NULL, -- e.g., 'gas_cylinder', 'fast_food'
    status vendor_status DEFAULT 'OFFLINE',
    location GEOMETRY(Point, 4326) NOT NULL, -- SRID 4326 is standard longitude/latitude
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Create a spatial index for blazing-fast geographic queries
CREATE INDEX vendors_location_gix ON vendors USING GIST (location);
