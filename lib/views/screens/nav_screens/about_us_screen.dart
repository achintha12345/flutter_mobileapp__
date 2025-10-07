import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class StoresScreen extends StatefulWidget {
  const StoresScreen({super.key});

  @override
  State<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends State<StoresScreen> {
  int batteryLevel = 0;
  BatteryState batteryState = BatteryState.unknown;
  final Battery _battery = Battery();

  // Connectivity only
  bool isConnected = true;
  List<ConnectivityResult> connectivityResult = [];

  // Google Map
  GoogleMapController? mapController;
  Set<Marker> markers = {};
  
  // Branch locations
  static const LatLng kandyBranch = LatLng(7.2906, 80.6337);
  static const LatLng colomboBranch = LatLng(6.9271, 79.8612);
  @override
  void initState() {
    super.initState();
    _getBatteryInfo();
    _getConnectivity();
    _createBranchMarkers(); 
  }

  Future<void> _getBatteryInfo() async {
    final level = await _battery.batteryLevel;
    final state = await _battery.batteryState;

    setState(() {
      batteryLevel = level;
      batteryState = state;
    });
  }

  String _getBatteryIcon() {
    if (batteryState == BatteryState.charging) {
      return '🔌';
    } else if (batteryLevel > 75) {
      return '🔋';
    } else if (batteryLevel > 50) {
      return '🔋';
    } else if (batteryLevel > 25) {
      return '🪫';
    } else {
      return '🪫';
    }
  }

  Color _getBatteryColor() {
    if (batteryState == BatteryState.charging) {
      return Colors.green;
    } else if (batteryLevel > 50) {
      return Colors.green;
    } else if (batteryLevel > 25) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  Future<void> _getConnectivity() async {
    // Check connectivity
    try {
      connectivityResult = await (Connectivity().checkConnectivity());
      setState(() {
        isConnected =
            connectivityResult.contains(ConnectivityResult.mobile) ||
            connectivityResult.contains(ConnectivityResult.wifi);
      });
    } catch (e) {
      setState(() {
        isConnected = false;
      });
    }
  }



  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    _fitMarkersInView();
  }

  void _createBranchMarkers() {
    markers = {
      // Kandy Branch with click functionality
      Marker(
        markerId: const MarkerId('kandy_branch'),
        position: kandyBranch,
        infoWindow: const InfoWindow(
          title: ' Kandy Branch (Main Store)',
          snippet: 'Tap to explore Kandy town',
        ),
        onTap: () => _focusOnKandy(),
      ),
      // Colombo Branch
      const Marker(
        markerId: MarkerId('colombo_branch'),
        position: colomboBranch,
        infoWindow: InfoWindow(
          title: '🏬 Colombo Branch',
          snippet: 'Laptops & accessories available',
        ),
      ),
    };
  }

  void _focusOnKandy() {
    if (mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          const CameraPosition(
            target: kandyBranch,
            zoom: 16.0, // Detailed view of Kandy town
          ),
        ),
      );
    }
  }

  void _focusOnColombo() {
    if (mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          const CameraPosition(
            target: colomboBranch,
            zoom: 16.0, // Detailed view of Colombo city
          ),
        ),
      );
    }
  }

  void _fitMarkersInView() {
    if (mapController != null && markers.isNotEmpty) {
    
      double minLat = double.infinity;
      double maxLat = -double.infinity;
      double minLng = double.infinity;
      double maxLng = -double.infinity;

      for (Marker marker in markers) {
        minLat = math.min(minLat, marker.position.latitude);
        maxLat = math.max(maxLat, marker.position.latitude);
        minLng = math.min(minLng, marker.position.longitude);
        maxLng = math.max(maxLng, marker.position.longitude);
      }

      LatLngBounds bounds = LatLngBounds(
        southwest: LatLng(minLat, minLng),
        northeast: LatLng(maxLat, maxLng),
      );

      mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 100.0), 
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header with Battery Status
          Container(
            padding: const EdgeInsets.only(top: 40, left: 20, right: 20, bottom: 20),
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 157, 25, 213), 
            ),
            child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'About Us',
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.3),
                                offset: const Offset(0, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _getBatteryIcon(),
                                style: const TextStyle(fontSize: 18),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '$batteryLevel%',
                                style: GoogleFonts.lato(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _getBatteryColor(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    
                  ],
                ),
              ),

              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFE3F2FD), 
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                      // Company Introduction Card
                      Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF667eea),
                                        Color(0xFF764ba2),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Icon(
                                    Icons.business,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Text(
                                  'Welcome to Ezy Mart',
                                  style: GoogleFonts.poppins(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF2D3748),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            Text(
                              'Welcome to Ezy Mart—your one-stop destination for laptops and accessories in Sri Lanka! Our main branches are located in Kandy and Colombo, offering a wide range of high-quality laptops and essential accessories to meet your tech needs. Whether you\'re a student, professional, or gamer, we have something for everyone.\n\nAt Ezy Mart, we pride ourselves on providing free delivery across the entire island, ensuring that your tech arrives at your doorstep with ease and convenience. Explore our selection, shop with confidence, and enjoy the best in tech, all from the comfort of your home.',
                              style: GoogleFonts.lato(
                                fontSize: 16,
                                height: 1.6,
                                color: const Color(0xFF4A5568),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Geolocation & Network Connectivity Section
                      Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFf093fb),
                                        Color(0xFFf5576c),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Icon(
                                    Icons.location_on,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Text(
                                  'Our Main Branches',
                                  style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF2D3748),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Branch Selection Buttons
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _focusOnKandy,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF8E44AD),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 15),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 3,
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.location_on, size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Kandy',
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _focusOnColombo,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF2196F3),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 15),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 3,
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.location_on, size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Colombo',
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 15),

                            // Google Map Section - Our Branches
                            Container(
                                height: 300,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: GoogleMap(
                                    onMapCreated: _onMapCreated,
                                    initialCameraPosition: const CameraPosition(
                                      target: LatLng(7.1097, 80.2444), // Center between Kandy and Colombo
                                      zoom: 8.5,
                                    ),
                                    markers: markers,
                                    mapType: MapType.normal,
                                    zoomControlsEnabled: true,
                                    myLocationEnabled: true,
                                    myLocationButtonEnabled: true,
                                    compassEnabled: true,
                                    mapToolbarEnabled: true,
                                  ),
                                ),
                              ),

                            const SizedBox(height: 15),
                            Center(
                              child: Text(
                                'Tap on Kandy marker to explore the town in detail',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.lato(
                                  fontSize: 14,
                                  color: const Color(0xFF718096),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Customer Reviews Section
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF764ba2),
                                        Color(0xFFf093fb),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Icon(
                                    Icons.reviews,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Text(
                                  'Customer Reviews',
                                  style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF2D3748),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Review 1
                            _buildReviewCard(
                              name: 'Chaminda Silva',
                              rating: 5,
                              review:
                                  'Excellent service! Got my gaming laptop delivered to Colombo within 2 days. Great quality and competitive prices.',
                              date: '2 weeks ago',
                            ),

                            // Review 2
                            _buildReviewCard(
                              name: 'Priya Fernando',
                              rating: 5,
                              review:
                                  'Amazing experience! The laptop I ordered for my studies came exactly as described. Free delivery was a huge plus!',
                              date: '1 month ago',
                            ),

                            // Review 3
                            _buildReviewCard(
                              name: 'Rashid Ahmed',
                              rating: 4,
                              review:
                                  'Good variety of laptops and accessories. Customer service was helpful in choosing the right laptop for my work.',
                              date: '3 weeks ago',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ),
            ],
          ),
      );
    }
  }

  Widget _buildReviewCard({
    required String name,
    required int rating,
    required String review,
    required String date,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: GoogleFonts.lato(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2D3748),
                ),
              ),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    color: const Color(0xFFFFD700),
                    size: 18,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review,
            style: GoogleFonts.lato(
              fontSize: 14,
              height: 1.5,
              color: const Color(0xFF4A5568),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            date,
            style: GoogleFonts.lato(
              fontSize: 12,
              color: const Color(0xFF718096),
            ),
          ),
        ],
      ),
    );
  }
