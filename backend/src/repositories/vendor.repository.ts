import { Pool } from 'pg';

export class VendorRepository {
  constructor(private db: Pool) {}

  /**
   * Finds active vendors within a given radius (in meters) of a customer's location.
   * Prioritizes the nearest available provider.
   */
  async findNearbyVendors(
    longitude: number,
    latitude: number,
    category: string,
    radiusInMeters: number
  ) {
    const query = `
      SELECT 
        id, 
        name, 
        phone_number,
        ST_Distance(
          location, 
          ST_SetSRID(ST_MakePoint($1, $2), 4326),
          true
        ) as distance_meters
      FROM vendors
      WHERE 
        status = 'ACTIVE' 
        AND category = $3
        -- ST_DWithin uses the GIST spatial index to quickly filter by radius
        AND ST_DWithin(
          location, 
          ST_SetSRID(ST_MakePoint($1, $2), 4326),
          $4,
          true 
        )
      ORDER BY distance_meters ASC
      LIMIT 10;
    `;

    const result = await this.db.query(query, [longitude, latitude, category, radiusInMeters]);
    return result.rows;
  }
}
