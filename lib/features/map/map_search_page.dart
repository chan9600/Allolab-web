import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:url_launcher/url_launcher.dart';

import 'package:savemom/api/requests/mapApi.dart';

class MapSearchPage extends StatefulWidget {
  @override
  _MapSearchPageState createState() => _MapSearchPageState();
}

class _MapSearchPageState extends State<MapSearchPage> {
  GoogleMapController? _mapController;
  TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  List<SearchResult> _searchResults = [];
  bool _isSearching = false;
  bool _showDropdown = false;
  FocusNode _searchFocusNode = FocusNode();
  SearchResult? _selectedUser; // Store selected user
  Set<Marker> _markers = {}; // Store map markers

  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(37.7749, -122.4194), // San Francisco coordinates
    zoom: 12.0,
  );

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _searchFocusNode.addListener(() {
      if (!_searchFocusNode.hasFocus) {
        setState(() {
          _showDropdown = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (_searchController.text.isNotEmpty) {
        _performSearch(_searchController.text);
      } else {
        setState(() {
          _searchResults.clear();
          _showDropdown = false;
        });
      }
    });
  }

  Future<void> _performSearch(String query) async {
    setState(() {
      _isSearching = true;
      _showDropdown = true;
    });

    try {
      final response = await Mapapi.searchUser(_searchController.text);

      if (response.success) {
        print(response.items);

        List<SearchResult> results = [];
        
        response.items.forEach((item) => results.add(SearchResult.fromJson(item)));

        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      } else {
        // Handle error response
        setState(() {
          _searchResults = [];
          _isSearching = false;
        });
        _showErrorSnackBar('Failed to fetch search results');
      }
    } catch (e) {
      print(e);

      setState(() {
        _isSearching = false;
      });
    }
  }

  void _onSearchResultTapped(SearchResult result) {
    setState(() {
      _searchController.text = result.name;
      _showDropdown = false;
      _selectedUser = result; // Set selected user
    });
    _searchFocusNode.unfocus();

    if(result.lat != null && result.lng != null){
      // Create marker for the selected mother
      final marker = Marker(
        markerId: MarkerId(result.id),
        position: LatLng(result.lat!, result.lng!),
        infoWindow: InfoWindow(
          title: result.name,
          snippet: 'ID: ${result.id}',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      );

      setState(() {
        _markers.clear(); // Clear previous markers
        _markers.add(marker); // Add new marker
      });

      // Animate camera to the location
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(result.lat!, result.lng!), 15.0)
      );
    } else {
      // Clear markers if no location
      setState(() {
        _markers.clear();
      });
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Selected: ${result.name}'.tr)),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message.tr),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchResults.clear();
      _showDropdown = false;
      _selectedUser = null; // Clear selected user
      _markers.clear(); // Clear markers when search is cleared
    });
  }

  // Function to make a phone call
  Future<void> _makePhoneCall(String phoneNumber) async {
    if (phoneNumber.isEmpty) {
      _showErrorSnackBar('Phone number not available');
      return;
    }
    
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    
    try {
      await launchUrl(launchUri);
    } catch (e) {
      _showErrorSnackBar('Could not launch phone dialer');
    }
  }

  // Function to open Google Maps
  Future<void> _openGoogleMaps(double? lat, double? lng) async {
    if (lat == null || lng == null) {
      _showErrorSnackBar('No location found');
      return;
    }
    
    final Uri googleMapsUri = Uri(
      scheme: 'https',
      host: 'www.google.com',
      path: '/maps/search/',
      queryParameters: {
        'api': '1',
        'query': '$lat,$lng',
      },
    );
    
    try {
      await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      _showErrorSnackBar('Could not open Google Maps');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        
      ),
      body: Stack(
        children: [
          // Google Maps (Full Screen)
          GoogleMap(
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
            },
            initialCameraPosition: _initialPosition,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            mapType: MapType.normal,
            zoomControlsEnabled: false,
            markers: _markers, // Add markers to the map
          ),
          
          // Search Bar Overlay
          SafeArea(
            child: Column(
              children: [
                Container(
                  margin: EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4.0,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    decoration: InputDecoration(
                      hintText: 'Search Mothers...'.tr,
                      prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: Colors.grey[600]),
                              onPressed: _clearSearch,
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 12.0,
                      ),
                    ),
                    onTap: () {
                      if (_searchResults.isNotEmpty) {
                        setState(() {
                          _showDropdown = true;
                        });
                      }
                    },
                  ),
                ),
                
                // Search Results Dropdown
                if (_showDropdown)
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 16.0),
                    constraints: BoxConstraints(maxHeight: 300),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 4.0,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: _isSearching
                        ? Container(
                            height: 60,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          )
                        : _searchResults.isEmpty
                            ? Container(
                                height: 60,
                                child: Center(
                                  child: Text(
                                    'No results found'.tr,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                itemCount: _searchResults.length,
                                itemBuilder: (context, index) {
                                  final result = _searchResults[index];
                                  return ListTile(
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: CachedNetworkImage(
                                        imageUrl: result.image,
                                        width: 40,
                                        height: 40,
                                        fit: BoxFit.cover,
                                        errorWidget: (context, error, stackTrace) {
                                          return Container(
                                            width: 40,
                                            height: 40,
                                            color: Colors.grey[300],
                                            child: Icon(
                                              Icons.place,
                                              color: Colors.grey[600],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    title: Text(
                                      result.name,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    subtitle: Text('ID: ${result.id}'.tr),
                                    onTap: () => _onSearchResultTapped(result),
                                  );
                                },
                              ),
                  ),
              ],
            ),
          ),
          
          // My Location Button (Bottom Right)
          Positioned(
            bottom: _selectedUser != null ? 180 : 100, // Adjust position when bottom tab is visible
            right: 16,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              onPressed: () {
                // Add functionality to go to current location
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('My Location feature'.tr)),
                );
              },
              child: Icon(Icons.my_location, color: Colors.grey[700]),
            ),
          ),
          
          // Bottom Tab for Selected User
          if (_selectedUser != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16.0),
                    topRight: Radius.circular(16.0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8.0,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      // User Image
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: CachedNetworkImage(
                          imageUrl: _selectedUser!.image,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorWidget: (context, error, stackTrace) {
                            return Container(
                              width: 60,
                              height: 60,
                              color: Colors.grey[300],
                              child: Icon(
                                Icons.person,
                                color: Colors.grey[600],
                                size: 30,
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(width: 16),
                      
                      // User Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _selectedUser!.name.tr,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'ID: ${_selectedUser!.id}'.tr,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Action Buttons
                      Row(
                        children: [
                          // Call Button
                          IconButton(
                            onPressed: () => _makePhoneCall(_selectedUser!.phone),
                            icon: Icon(Icons.phone, color: Colors.green),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.green.withOpacity(0.1),
                              padding: EdgeInsets.all(12),
                            ),
                          ),
                          SizedBox(width: 8),
                          
                          // Location Button
                          IconButton(
                            onPressed: () => _openGoogleMaps(_selectedUser!.lat, _selectedUser!.lng),
                            icon: Icon(Icons.location_on, color: Colors.blue),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.blue.withOpacity(0.1),
                              padding: EdgeInsets.all(12),
                            ),
                          ),
                          SizedBox(width: 8),
                          
                          // Close Button
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _selectedUser = null;
                                _markers.clear(); // Clear markers when closing bottom tab
                              });
                            },
                            icon: Icon(Icons.close, color: Colors.grey[600]),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.grey.withOpacity(0.1),
                              padding: EdgeInsets.all(12),
                            ),
                          ),
                        ],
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

class SearchResult {
  final String id;
  final String name;
  final String image;
  final double? lat;
  final double? lng;
  final String phone;

  SearchResult({
    required this.id,
    required this.name,
    required this.image,
    required this.lat,
    required this.lng,
    required this.phone,
  });

  factory SearchResult.fromJson(dynamic json) {
    return SearchResult(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      lat: json["lat"],
      lng: json["lng"],
      phone: json["phone"] ?? '',
    );
  }
}