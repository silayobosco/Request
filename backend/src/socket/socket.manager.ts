import { Server, Socket } from 'socket.io';

export class SocketManager {
  // Map to store connected vendors: vendorId -> socketId
  private activeVendors: Map<string, string> = new Map();

  constructor(private io: Server) {
    this.initialize();
  }

  private initialize() {
    this.io.on('connection', (socket: Socket) => {
      console.log('Client connected:', socket.id);

      // Vendor registers their ID when the app goes online
      socket.on('register_vendor', (vendorId: string) => {
        this.activeVendors.set(vendorId, socket.id);
        console.log(`Vendor ${vendorId} registered with socket ${socket.id}`);
        // Optionally notify the vendor they are online
        socket.emit('registered', { success: true, vendorId });
      });

      // Vendor goes offline
      socket.on('unregister_vendor', (vendorId: string) => {
        this.activeVendors.delete(vendorId);
        console.log(`Vendor ${vendorId} unregistered`);
      });

      // Vendor accepts a request
      socket.on('accept_request', (data: { requestId: string, vendorId: string }) => {
        console.log(`[Acceptance] Vendor ${data.vendorId} accepted request ${data.requestId}`);
        // In a real app, we would notify the customer here
      });

      socket.on('disconnect', () => {
        // Cleanup on disconnect
        for (const [vendorId, socketId] of this.activeVendors.entries()) {
          if (socketId === socket.id) {
            this.activeVendors.delete(vendorId);
            console.log(`Vendor ${vendorId} disconnected`);
            break;
          }
        }
      });
    });
  }

  /**
   * Broadcasts an urgent request to an array of specific vendor IDs.
   * Only vendors currently connected will receive the event.
   */
  public broadcastToVendors(vendorIds: string[], eventName: string, payload: any) {
    for (const vendorId of vendorIds) {
      const socketId = this.activeVendors.get(vendorId);
      if (socketId) {
        this.io.to(socketId).emit(eventName, payload);
        console.log(`Broadcasted ${eventName} to vendor ${vendorId}`);
      }
    }
  }

  /**
   * Check if a specific vendor is online
   */
  public isVendorOnline(vendorId: string): boolean {
    return this.activeVendors.has(vendorId);
  }
}
