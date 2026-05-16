import { Request, Response } from 'express';
import { Pool } from 'pg';

export class CatalogController {
  constructor(private db: Pool) {}

  /**
   * Search for product suggestions in the master catalog
   */
  public searchCatalog = async (req: Request, res: Response): Promise<void> => {
    try {
      const { q, categoryId } = req.query;

      if (!q || q.toString().length < 2) {
        res.json([]);
        return;
      }

      let query = `
        SELECT name 
        FROM master_products 
        WHERE name ILIKE $1
      `;
      const params: any[] = [`%${q}%`];

      if (categoryId) {
        query += ` AND category_id = $2`;
        params.push(categoryId);
      }

      query += ` LIMIT 5`;

      const result = await this.db.query(query, params);
      res.json(result.rows.map(row => row.name));
    } catch (error) {
      console.error('Error searching catalog:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  };

  /**
   * Get all categories grouped by group_name
   */
  public getCategories = async (req: Request, res: Response): Promise<void> => {
    try {
      const query = `SELECT * FROM categories ORDER BY group_name, name`;
      const result = await this.db.query(query);
      
      // Grouping logic
      const grouped = result.rows.reduce((acc: any, cat) => {
        const group = cat.group_name;
        if (!acc[group]) acc[group] = [];
        acc[group].push(cat);
        return acc;
      }, {});

      res.json(grouped);
    } catch (error) {
      console.error('Error getting categories:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  };
}
