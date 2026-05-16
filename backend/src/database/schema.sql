-- Enable PostGIS Extension
CREATE EXTENSION IF NOT EXISTS postgis;

-- Categories Table (Gas, Grocery, etc.)
CREATE TABLE categories (
    id VARCHAR(50) PRIMARY KEY, -- e.g., 'gas_cylinder'
    name VARCHAR(100) NOT NULL,
    group_name VARCHAR(100) NOT NULL, -- e.g., 'Energy', 'Food & Drink'
    icon_name VARCHAR(50) -- Flutter icon name
);

-- Master Product Dictionary (to avoid typos)
CREATE TABLE master_products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    category_id VARCHAR(50) REFERENCES categories(id),
    name VARCHAR(255) NOT NULL,
    search_vector tsvector, -- For future full-text search
    UNIQUE(category_id, name)
);


-- Enum for vendor status
CREATE TYPE vendor_status AS ENUM ('ACTIVE', 'OFFLINE', 'BUSY');

-- Vendors Table
CREATE TABLE vendors (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    phone_number VARCHAR(50) NOT NULL UNIQUE,
    category VARCHAR(100) NOT NULL, -- e.g., 'gas_cylinder', 'fast_food'
    status vendor_status DEFAULT 'OFFLINE',
    bio TEXT,
    rating DECIMAL(3,2) DEFAULT 5.0,
    location GEOMETRY(Point, 4326) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Products Table (What vendors sell)
CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    vendor_id UUID REFERENCES vendors(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(12,2),
    is_available BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Create a spatial index for blazing-fast geographic queries
CREATE INDEX vendors_location_gix ON vendors USING GIST (location);
CREATE INDEX idx_products_vendor ON products(vendor_id);

