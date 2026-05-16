-- Seed Categories
INSERT INTO categories (id, name, group_name, icon_name) VALUES
('gas_cylinder', 'Gas Cylinder', 'Energy', 'local_gas_station'),
('grocery', 'Grocery', 'Food & Drink', 'shopping_basket'),
('construction', 'Construction', 'Home & Build', 'build'),
('electronics', 'Electronics', 'Tech', 'electrical_services'),
('water', 'Water', 'Energy', 'water_drop'),
('pharmacy', 'Pharmacy', 'Health', 'local_pharmacy')
ON CONFLICT (id) DO NOTHING;

-- Seed Master Products for Gas
INSERT INTO master_products (category_id, name) VALUES
('gas_cylinder', '15kg Oryx Gas Cylinder'),
('gas_cylinder', '6kg Oryx Gas Cylinder'),
('gas_cylinder', '15kg Mihan Gas Cylinder'),
('gas_cylinder', '6kg Mihan Gas Cylinder'),
('gas_cylinder', '15kg Taifa Gas Cylinder'),
('gas_cylinder', '6kg Taifa Gas Cylinder'),
('gas_cylinder', '15kg Lake Gas Cylinder'),
('gas_cylinder', '6kg Lake Gas Cylinder')
ON CONFLICT DO NOTHING;

-- Seed Master Products for Grocery
INSERT INTO master_products (category_id, name) VALUES
('grocery', 'Azam Sugar 1kg'),
('grocery', 'Mo Extra Sugar 1kg'),
('grocery', 'Kilombero Rice 1kg'),
('grocery', 'Azam Wheat Flour 1kg'),
('grocery', 'Red Onions 1kg'),
('grocery', 'Cooking Oil 1L')
ON CONFLICT DO NOTHING;

-- Seed Master Products for Water
INSERT INTO master_products (category_id, name) VALUES
('water', 'Drinking Water 1.5L (6 Pack)'),
('water', 'Drinking Water 500ml (12 Pack)'),
('water', 'Large Water Dispenser Bottle 18L')
ON CONFLICT DO NOTHING;
