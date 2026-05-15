export class DeepLinkService {
  
  /**
   * Generates a Google Maps URL for directions.
   * If on a mobile device, this typically prompts to open the Maps app.
   */
  static getGoogleMapsRoute(
    destinationLat: number, 
    destinationLng: number, 
    originLat?: number, 
    originLng?: number
  ): string {
    const baseUrl = 'https://www.google.com/maps/dir/?api=1';
    let url = `${baseUrl}&destination=${destinationLat},${destinationLng}&travelmode=driving`;
    
    if (originLat && originLng) {
      url += `&origin=${originLat},${originLng}`;
    }
    return url;
  }

  /**
   * Generates an Apple Maps URL.
   */
  static getAppleMapsRoute(destinationLat: number, destinationLng: number): string {
    return `http://maps.apple.com/?daddr=${destinationLat},${destinationLng}&dirflg=d`;
  }

  /**
   * Generates a universal link for the Bolt app to request a ride/delivery.
   */
  static getBoltDeepLink(
    pickupLat: number, 
    pickupLng: number, 
    dropoffLat: number, 
    dropoffLng: number
  ): string {
    // Bolt's deep linking schema format
    return `bolt://explore?action=set_location&pickup_lat=${pickupLat}&pickup_lng=${pickupLng}&destination_lat=${dropoffLat}&destination_lng=${dropoffLng}`;
  }
}
