import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'trip_storage.dart';
import 'notification_page.dart';
import 'trip_budget_page.dart';
import 'expense_page.dart';
import 'report_page.dart';
import 'rss_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  String searchText = '';

  final Set<String> favourites = {};
  final List<Map<String, String>> trips = [];

  final Color blue = const Color(0xFF1565C0);
  final Color background = const Color(0xFFF5F8FF);

  final List<Map<String, dynamic>> destinations = [
    {
      'name': 'Ooty',
      'description': 'Beautiful hill station',
      'icon': Icons.landscape,
      'color': Colors.green,
      'image':
          'https://images.unsplash.com/photo-1544735716-392fe2489ffa?w=1000',
      'attractions':
          'Ooty Lake, Botanical Garden, Doddabetta Peak',
      'bestTime': 'October to June',
      'location': 'Tamil Nadu, India',
      'about':
          'Ooty is a beautiful hill station known for tea gardens, green mountains and peaceful lakes.',
    },
    {
      'name': 'Goa',
      'description': 'Enjoy beaches and sunsets',
      'icon': Icons.beach_access,
      'color': Colors.orange,
      'image':
          'https://images.unsplash.com/photo-1512343879784-a960bf40e7f2?w=1000',
      'attractions':
          'Baga Beach, Calangute Beach, Fort Aguada',
      'bestTime': 'November to February',
      'location': 'Goa, India',
      'about':
          'Goa is famous for beautiful beaches, seafood and amazing sunsets.',
    },
    {
      'name': 'Manali',
      'description': 'Explore the mountains',
      'icon': Icons.ac_unit,
      'color': Colors.blue,
      'image':
          'https://images.unsplash.com/photo-1626621341517-bbf3d9990a23?w=1000',
      'attractions':
          'Solang Valley, Hadimba Temple, Old Manali',
      'bestTime': 'March to June',
      'location': 'Himachal Pradesh, India',
      'about':
          'Manali is a mountain destination with snow-covered peaks, rivers and adventure activities.',
    },
    {
      'name': 'Kerala',
      'description': 'Gods own country',
      'icon': Icons.forest,
      'color': Colors.teal,
      'image':
          'https://images.unsplash.com/photo-1602216056096-3b40cc0c9944?w=1000',
      'attractions': 'Munnar, Alleppey, Wayanad',
      'bestTime': 'September to March',
      'location': 'Kerala, India',
      'about':
          'Kerala is known for backwaters, waterfalls, green landscapes and beautiful beaches.',
    },
    {
      'name': 'Jaipur',
      'description': 'The Pink City',
      'icon': Icons.castle,
      'color': Colors.pink,
      'image':
          'https://images.unsplash.com/photo-1599661046827-dacff0c0f09a?w=1000',
      'attractions':
          'Hawa Mahal, Amber Fort, City Palace',
      'bestTime': 'October to March',
      'location': 'Rajasthan, India',
      'about':
          'Jaipur is famous for royal palaces, forts and colourful markets.',
    },
    {
      'name': 'Mysore',
      'description': 'Palaces and culture',
      'icon': Icons.account_balance,
      'color': Colors.purple,
      'image':
          'https://images.unsplash.com/photo-1600112356915-089abb8fc71a?w=1000',
      'attractions':
          'Mysore Palace, Chamundi Hills, Brindavan Gardens',
      'bestTime': 'October to March',
      'location': 'Karnataka, India',
      'about':
          'Mysore is famous for royal heritage, palaces, gardens and cultural celebrations.',
    },
  ];

  @override
  void initState() {
    super.initState();
    loadTrips();
  }

  Future<void> loadTrips() async {
    final saved = await TripStorage.loadTrips();

    if (!mounted) return;

    setState(() {
      trips.clear();

      for (final trip in saved) {
        trips.add({
          'destination': '${trip['destination'] ?? ''}',
          'startDate': '${trip['startDate'] ?? ''}',
          'endDate': '${trip['endDate'] ?? ''}',
          'budget': '${trip['budget'] ?? ''}',
          'itinerary': '${trip['itinerary'] ?? ''}',
        });
      }
    });
  }

  Future<void> saveTripsToStorage() async {
    await TripStorage.saveTrips(
      trips.map((trip) {
        return Map<String, dynamic>.from(trip);
      }).toList(),
    );
  }

  void openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void toggleFavourite(String name) {
    setState(() {
      if (favourites.contains(name)) {
        favourites.remove(name);
      } else {
        favourites.add(name);
      }
    });
  }

  // GOOGLE MAPS

  Future<void> openGoogleMaps(
    Map<String, dynamic> place,
  ) async {
    final destination =
        '${place['name']}, ${place['location']}';

    final uri = Uri.https(
      'www.google.com',
      '/maps/search/',
      {
        'api': '1',
        'query': destination,
      },
    );

    try {
      final opened = await launchUrl(
        uri,
        webOnlyWindowName: '_blank',
      );

      if (!opened) {
        showMessage('Unable to open Google Maps');
      }
    } catch (_) {
      showMessage('Unable to open Google Maps');
    }
  }

  // CURRENT LOCATION

  Future<void> openCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        showMessage('Please enable location service');
        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission =
            await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission ==
              LocationPermission.deniedForever) {
        showMessage('Location permission denied');
        return;
      }

      final position =
          await Geolocator.getCurrentPosition();

      final uri = Uri.https(
        'www.google.com',
        '/maps/search/',
        {
          'api': '1',
          'query':
              '${position.latitude},${position.longitude}',
        },
      );

      await launchUrl(
        uri,
        webOnlyWindowName: '_blank',
      );
    } catch (_) {
      showMessage('Unable to get current location');
    }
  }

  // ADD AND EDIT TRIP

  void openTripForm([int? index]) {
    final destination = TextEditingController(
      text: index == null
          ? ''
          : trips[index]['destination'],
    );

    final startDate = TextEditingController(
      text: index == null
          ? ''
          : trips[index]['startDate'],
    );

    final endDate = TextEditingController(
      text: index == null
          ? ''
          : trips[index]['endDate'],
    );

    final budget = TextEditingController(
      text: index == null
          ? ''
          : trips[index]['budget'],
    );

    final itinerary = TextEditingController(
      text: index == null
          ? ''
          : trips[index]['itinerary'],
    );

    Future<void> selectDate(
      BuildContext context,
      TextEditingController controller,
    ) async {
      final date = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime(2100),
      );

      if (date != null) {
        controller.text =
            '${date.day.toString().padLeft(2, '0')}/'
            '${date.month.toString().padLeft(2, '0')}/'
            '${date.year}';
      }
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            index == null ? 'Add Trip' : 'Edit Trip',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: destination,
                  decoration: const InputDecoration(
                    labelText: 'Destination',
                    prefixIcon: Icon(Icons.place),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: startDate,
                  readOnly: true,
                  onTap: () => selectDate(
                    dialogContext,
                    startDate,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Start Date',
                    prefixIcon:
                        Icon(Icons.calendar_today),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: endDate,
                  readOnly: true,
                  onTap: () => selectDate(
                    dialogContext,
                    endDate,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'End Date',
                    prefixIcon:
                        Icon(Icons.calendar_month),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: budget,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Estimated Budget',
                    prefixIcon:
                        Icon(Icons.currency_rupee),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: itinerary,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Itinerary',
                    prefixIcon: Icon(Icons.description),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (destination.text.trim().isEmpty) {
                  showMessage('Enter a destination');
                  return;
                }

                final trip = {
                  'destination':
                      destination.text.trim(),
                  'startDate': startDate.text,
                  'endDate': endDate.text,
                  'budget': budget.text.trim(),
                  'itinerary': itinerary.text.trim(),
                };

                setState(() {
                  if (index == null) {
                    trips.add(trip);
                  } else {
                    trips[index] = trip;
                  }
                });

                Navigator.pop(dialogContext);

                await saveTripsToStorage();

                showMessage(
                  index == null
                      ? 'Trip added successfully'
                      : 'Trip updated successfully',
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // DELETE TRIP

  Future<void> deleteTrip(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Trip'),
          content: const Text(
            'Are you sure you want to delete this trip?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      setState(() {
        trips.removeAt(index);
      });

      await saveTripsToStorage();
      showMessage('Trip deleted');
    }
  }

  // SHARE TRIP

  void shareTrip(Map<String, String> trip) {
    final details = '''
TRIP ORGANIZER - TRAVEL PLAN

Destination: ${trip['destination']}
Start Date: ${trip['startDate']}
End Date: ${trip['endDate']}
Budget: Rs. ${trip['budget']}
Itinerary: ${trip['itinerary']}

Shared from Trip Organizer
''';

    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Share Trip',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.copy),
                title: const Text('Copy trip details'),
                onTap: () async {
                  Navigator.pop(sheetContext);

                  await Clipboard.setData(
                    ClipboardData(text: details),
                  );

                  showMessage('Trip details copied');
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.chat,
                  color: Colors.green,
                ),
                title:
                    const Text('Share on WhatsApp'),
                onTap: () async {
                  Navigator.pop(sheetContext);

                  final uri = Uri.https(
                    'wa.me',
                    '/',
                    {'text': details},
                  );

                  await launchUrl(
                    uri,
                    webOnlyWindowName: '_blank',
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.email),
                title:
                    const Text('Share through Email'),
                onTap: () async {
                  Navigator.pop(sheetContext);

                  final uri = Uri.parse(
                    'mailto:?subject='
                    '${Uri.encodeComponent('Trip Organizer - Travel Plan')}'
                    '&body=${Uri.encodeComponent(details)}',
                  );

                  final opened = await launchUrl(uri);

                  if (!opened) {
                    showMessage(
                      'No email application available',
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // HOME PAGE

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'TRIP ORGANIZER ✈️',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Travel Notifications',
            icon:
                const Icon(Icons.notifications_active),
            onPressed: () {
              openPage(const NotificationPage());
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: [
          explorePage(),
          myTripsPage(),
          favouritesPage(),
          profilePage(),
        ],
      ),
      floatingActionButton: selectedIndex == 1
          ? FloatingActionButton(
              backgroundColor: blue,
              foregroundColor: Colors.white,
              onPressed: () => openTripForm(),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: blue,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.luggage),
            label: 'My Trips',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favourites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // FEATURE CARD

  Widget featureCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 2,
        color: color.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color,
            child: Icon(icon, color: Colors.white),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(subtitle),
          trailing: Icon(
            Icons.arrow_forward_ios,
            color: color,
            size: 18,
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  // EXPLORE PAGE

  Widget explorePage() {
    final filtered = destinations.where((place) {
      return place['name']
          .toString()
          .toLowerCase()
          .contains(searchText.toLowerCase());
    }).toList();

    return SingleChildScrollView(
      key: const PageStorageKey('explorePage'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, Traveller! ✈️',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: blue,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Discover beautiful places and plan your next adventure.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 22),

          // EXPERIMENT 4

          featureCard(
            'Travel Reminders',
            'Stay updated about your trips',
            Icons.notifications_active,
            blue,
            () => openPage(const NotificationPage()),
          ),

          // EXPERIMENT 5

          featureCard(
            'Trip Budget Calculator',
            'Calculate food, hotel and travel expenses',
            Icons.account_balance_wallet,
            Colors.green,
            () => openPage(const TripBudgetPage()),
          ),

          // EXPERIMENT 6

          featureCard(
            'Travel Expense Tracker',
            'Track spending and remaining budget',
            Icons.receipt_long,
            Colors.purple,
            () => openPage(const ExpensePage()),
          ),

          // EXPERIMENT 7

          featureCard(
            'My Current Location',
            'Find your location on Google Maps',
            Icons.my_location,
            Colors.orange,
            openCurrentLocation,
          ),

          // EXPERIMENT 8

          featureCard(
            'Travel News & Tips',
            'Read the latest travel news and tourism updates',
            Icons.rss_feed,
            Colors.cyan.shade700,
            () => openPage(RSSPage()),
          ),

          // EXPERIMENT 9

          featureCard(
            'Trip Report',
            'View and share your travel report',
            Icons.assessment,
            blue,
            () => openPage(ReportPage()),
          ),

          const SizedBox(height: 10),

          TextField(
            onChanged: (value) {
              setState(() {
                searchText = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search destinations...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 25),

          Text(
            'Popular Destinations',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: blue,
            ),
          ),

          const SizedBox(height: 15),

          if (filtered.isEmpty)
            const Center(
              child: Text('No destinations found'),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics:
                  const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              gridDelegate:
                  const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 350,
                mainAxisExtent: 340,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
              ),
              itemBuilder: (context, index) {
                return destinationCard(
                  filtered[index],
                );
              },
            ),
        ],
      ),
    );
  }

  // DESTINATION CARD

  Widget destinationCard(
    Map<String, dynamic> place,
  ) {
    final name = place['name'].toString();

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              InkWell(
                onTap: () {
                  openDestinationDetails(place);
                },
                child: Image.network(
                  place['image'],
                  height: 175,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return Container(
                      height: 175,
                      color: Colors.blue.shade100,
                      child: Center(
                        child: Icon(
                          place['icon'],
                          size: 70,
                          color: blue,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    onPressed: () {
                      toggleFavourite(name);
                    },
                    icon: Icon(
                      favourites.contains(name)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: Colors.red,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: blue,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  place['description'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          openDestinationDetails(
                            place,
                          );
                        },
                        child:
                            const Text('View Details'),
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor: blue,
                          foregroundColor:
                              Colors.white,
                        ),
                        onPressed: () {
                          openTripForm();
                        },
                        child: const Text('Add Trip'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // DESTINATION DETAILS

  void openDestinationDetails(
    Map<String, dynamic> place,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          return Scaffold(
            backgroundColor: background,
            appBar: AppBar(
              title: Text(place['name']),
              backgroundColor: blue,
              foregroundColor: Colors.white,
            ),
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Image.network(
                    place['image'],
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return Container(
                        height: 250,
                        color: Colors.blue.shade100,
                        child: Center(
                          child: Icon(
                            place['icon'],
                            size: 90,
                            color: blue,
                          ),
                        ),
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          place['name'],
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: blue,
                          ),
                        ),
                        const SizedBox(height: 20),
                        detailSection(
                          'About',
                          place['about'],
                        ),
                        detailSection(
                          'Location',
                          place['location'],
                        ),
                        detailSection(
                          'Attractions',
                          place['attractions'],
                        ),
                        detailSection(
                          'Best Time to Visit',
                          place['bestTime'],
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style:
                                ElevatedButton.styleFrom(
                              backgroundColor: blue,
                              foregroundColor:
                                  Colors.white,
                              padding:
                                  const EdgeInsets.all(15),
                            ),
                            onPressed: () {
                              openGoogleMaps(place);
                            },
                            icon: const Icon(Icons.map),
                            label: const Text(
                              'View Location on Google Maps',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget detailSection(
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: blue,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  // MY TRIPS PAGE

  Widget myTripsPage() {
    if (trips.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              Icons.luggage,
              size: 90,
              color: blue,
            ),
            const SizedBox(height: 15),
            const Text(
              'No trips added yet',
              style: TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: () => openTripForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add Trip'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      key: const PageStorageKey('myTripsPage'),
      padding: const EdgeInsets.all(15),
      itemCount: trips.length,
      itemBuilder: (context, index) {
        final trip = trips[index];

        return Card(
          elevation: 3,
          margin: const EdgeInsets.only(bottom: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        trip['destination'] ?? '',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: blue,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.blue,
                      ),
                      onPressed: () {
                        openTripForm(index);
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        deleteTrip(index);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Start Date: ${trip['startDate']}',
                ),
                Text(
                  'End Date: ${trip['endDate']}',
                ),
                Text(
                  'Budget: ₹${trip['budget']}',
                ),
                Text(
                  'Itinerary: ${trip['itinerary']}',
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      shareTrip(trip);
                    },
                    icon: const Icon(Icons.share),
                    label: const Text('Share Trip'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // FAVOURITES PAGE

  Widget favouritesPage() {
    final favouritePlaces =
        destinations.where((place) {
      return favourites.contains(place['name']);
    }).toList();

    if (favouritePlaces.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.favorite_border,
              size: 90,
              color: Colors.red,
            ),
            const SizedBox(height: 15),
            const Text(
              'No favourite destinations',
              style: TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap the heart on any destination',
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: favouritePlaces.length,
      gridDelegate:
          const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 350,
        mainAxisExtent: 340,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
      ),
      itemBuilder: (context, index) {
        return destinationCard(
          favouritePlaces[index],
        );
      },
    );
  }

  // PROFILE PAGE

  Widget profilePage() {
    return ListView(
      key: const PageStorageKey('profilePage'),
      padding: const EdgeInsets.all(20),
      children: [
        CircleAvatar(
          radius: 55,
          backgroundColor: blue,
          child: const Icon(
            Icons.person,
            size: 65,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 15),
        Text(
          'Traveller',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: blue,
          ),
        ),
        const SizedBox(height: 25),

        // TRAVEL REMINDERS BUTTON

        featureCard(
          'Travel Reminders',
          'Manage your travel notifications',
          Icons.notifications_active,
          blue,
          () => openPage(const NotificationPage()),
        ),

        featureCard(
          'My Trips',
          '${trips.length} trips planned',
          Icons.luggage,
          blue,
          () {
            setState(() {
              selectedIndex = 1;
            });
          },
        ),

        featureCard(
          'My Favourites',
          '${favourites.length} favourite destinations',
          Icons.favorite,
          Colors.red,
          () {
            setState(() {
              selectedIndex = 2;
            });
          },
        ),

        featureCard(
          'Travel News & Tips',
          'Latest tourism updates',
          Icons.rss_feed,
          Colors.cyan.shade700,
          () => openPage(RSSPage()),
        ),

        featureCard(
          'Trip Report',
          'View and share travel report',
          Icons.assessment,
          blue,
          () => openPage(ReportPage()),
        ),

        const SizedBox(height: 25),

        const Text(
          'Trip Organizer\nSmart Travel Planning Assistant',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}