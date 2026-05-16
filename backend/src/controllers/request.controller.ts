import { Request, Response } from 'express';
import { VendorRepository } from '../repositories/vendor.repository';
import { SocketManager } from '../socket/socket.manager';
import { DeepLinkService } from '../services/deeplink.service';
import { Pool } from 'pg';

export class RequestController {
  private vendorRepository: VendorRepository;

  constructor(private db: Pool, private socketManager: SocketManager) {
    this.vendorRepository = new VendorRepository(this.db);
  }

  /**
   * Handles a new request from a user.
   * 1. Finds nearby vendors.
   * 2. Generates deep links for logistics.
   * 3. Broadcasts the request to those vendors.
   */
  public createRequest = async (req: Request, res: Response): Promise<void> => {
    try {
      const { customerId, longitude, latitude, category, details, radiusInMeters } = req.body;

      if (!longitude || !latitude || !category) {
        res.status(400).json({ error: 'longitude, latitude, and category are required' });
        return;
      }

      console.log(`[New Request] Category: ${category}, Details: ${details}`);

      // 1. Find Nearby Vendors using PostGIS
      const radius = radiusInMeters || 15000; // Increased to 15km for easier testing
      const nearbyVendors = await this.vendorRepository.findNearbyVendors(
        longitude,
        latitude,
        category,
        radius
      );

      if (nearbyVendors.length === 0) {
        res.status(404).json({ message: 'No available vendors found in your area.' });
        return;
      }

      // Filter to only vendors who are currently online via WebSocket
      const onlineVendors = nearbyVendors.filter(v => 
        this.socketManager.isVendorOnline(v.id)
      );

      // Create a unique request ID
      const requestId = `req_${Date.now()}`;

      // 2. Broadcast the request to online vendors
      const vendorIds = onlineVendors.map(v => v.id);
      
      const payload = {
        requestId,
        customerId,
        category,
        details,
        customerLocation: { longitude, latitude },
        message: `New request for ${category}!`,
        // Send them a bolt deep link to easily route to the customer if they accept
        navigationLink: DeepLinkService.getGoogleMapsRoute(latitude, longitude)
      };

      this.socketManager.broadcastToVendors(vendorIds, 'new_demand_request', payload);

      // 3. Respond to the customer
      res.status(200).json({
        message: 'Request broadcasted successfully!',
        requestId,
        vendorsNotifiedCount: onlineVendors.length,
        totalNearbyVendors: nearbyVendors.length
      });
    } catch (error) {
      console.error('Error processing request:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  };
}
