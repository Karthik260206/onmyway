import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:onmyway/features/budget_tracker/budget_tracker_page.dart';
import 'package:onmyway/features/notes/notes_page.dart';
import 'package:onmyway/features/safety_guide/safety_guide_page.dart';
import 'package:onmyway/features/memories/memories_page.dart';
import 'package:onmyway/features/emergency/emergency_page.dart';
import 'package:onmyway/features/live_location/live_location_page.dart';
import 'package:onmyway/features/live_location/live_location_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:onmyway/features/maps/map_page.dart';
import 'package:onmyway/features/chatbot/chatbot_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  bool showNotification = false;
  final LiveLocationService _liveLocationService = LiveLocationService();
  bool isLiveSharingActive = false;
  AnimationController? _animationController;
  Animation<double>? _fadeAnimation;

  final List<Map<String, dynamic>> features = [
    {"title": "Emergency", "icon": Icons.phone_in_talk},
    {"title": "Budget Tracker", "icon": Icons.account_balance_wallet},
    {"title": "Notes", "icon": Icons.note_alt_outlined},
    {"title": "Safety Guide", "icon": Icons.shield},
    {"title": "Live Location", "icon": Icons.location_on},
    {"title": "Memories", "icon": Icons.photo_album},
  ];

  @override
  void initState() {
    super.initState();
    try {
      _animationController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1000),
      );
      _fadeAnimation = CurvedAnimation(
        parent: _animationController!,
        curve: Curves.easeIn,
      );
      _animationController?.forward();
    } catch (e) {
      debugPrint("Error initializing animation: $e");
    }

    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user == null) {
        try {
          _liveLocationService.stopLiveLocation();
          setState(() {
            isLiveSharingActive = false;
          });
        } catch (e) {
          debugPrint("Error stopping live location: $e");
        }
      }
    });
  }

  void _onFeatureTapped(String featureTitle) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to use this feature.')),
      );
      return;
    }

    try {
      HapticFeedback.lightImpact();
      if (featureTitle == "Budget Tracker") {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const BudgetTrackerPage()));
      } else if (featureTitle == "Notes") {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const NotesPage()));
      } else if (featureTitle == "Safety Guide") {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const SafetyGuidePage()));
      } else if (featureTitle == "Memories") {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const MemoriesPage()));
      } else if (featureTitle == "Emergency") {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyPage()));
      } else if (featureTitle == "Live Location") {
        _toggleLiveLocation(user.uid);
      }
    } catch (e) {
      debugPrint("Error navigating to feature $featureTitle: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error accessing feature: $e')),
      );
    }
  }

  void _toggleLiveLocation(String userId) async {
    try {
      if (isLiveSharingActive) {
        _liveLocationService.stopLiveLocation();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Live location sharing stopped.')),
        );
      } else {
        await _liveLocationService.startLiveLocation(userId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Live location sharing started.')),
        );
      }
      setState(() {
        isLiveSharingActive = !isLiveSharingActive;
      });
    } catch (e) {
      debugPrint("Error toggling live location: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "OnMyWay",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 26,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.2),
                BlendMode.darken,
              ),
              child: Image.asset(
                'assets/images/bg2.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  debugPrint("Error loading background image: $error");
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.teal[50]!, Colors.blue[50]!],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: _animationController == null || _fadeAnimation == null
                ? Center(child: Text("Error initializing UI", style: TextStyle(color: Colors.white)))
                : FadeTransition(
              opacity: _fadeAnimation!,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        "Hello, ${user?.displayName ?? 'Traveler'}! Ready for your adventure? 🌍",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [Shadow(blurRadius: 4, color: Colors.black45)],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        try {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const MapPage()));
                        } catch (e) {
                          debugPrint("Error navigating to MapPage: $e");
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error accessing map: $e')),
                          );
                        }
                      },
                      child: Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.teal[100]!, Colors.blue[100]!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                          ],
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.map, size: 48, color: Colors.teal),
                              SizedBox(height: 12),
                              Text(
                                "Explore Nearby Places",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  shadows: [Shadow(blurRadius: 4, color: Colors.black45)],
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "Discover hidden gems around you",
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: InfoBox(title: "Pickup Time", value: "9:00 Mins", icon: Icons.timer)),
                        SizedBox(width: 12),
                        Expanded(child: InfoBox(title: "Total Price", value: "\$46.50", icon: Icons.monetization_on)),
                      ],
                    ),
                    SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: features.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.2,
                      ),
                      itemBuilder: (context, index) {
                        return AnimatedBuilder(
                          animation: _animationController!,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0, 20 * (1 - (_fadeAnimation?.value ?? 1))),
                              child: Opacity(
                                opacity: _fadeAnimation?.value ?? 1,
                                child: GestureDetector(
                                  onTap: () => _onFeatureTapped(features[index]['title']),
                                  child: Card(
                                    elevation: 4,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [Colors.teal[50]!, Colors.blue[50]!],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Stack(
                                        children: [
                                          Center(
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  features[index]['icon'],
                                                  color: features[index]['title'] == "Live Location" && isLiveSharingActive
                                                      ? Colors.red
                                                      : Colors.teal,
                                                  size: 36,
                                                ),
                                                SizedBox(height: 12),
                                                Text(
                                                  features[index]['title'],
                                                  style: TextStyle(
                                                    color: Colors.black87,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (features[index]['title'] == "Live Location" && isLiveSharingActive)
                                            Positioned(
                                              top: 8,
                                              right: 8,
                                              child: Container(
                                                width: 12,
                                                height: 12,
                                                decoration: BoxDecoration(
                                                  color: Colors.red,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(color: Colors.white, width: 2),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2))],
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          selectedItemColor: Colors.teal,
          unselectedItemColor: Colors.grey[600],
          showUnselectedLabels: true,
          elevation: 0,
          items: [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Chat"),
          ],
          onTap: (index) {
            try {
              if (index == 1) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => ChatbotPage()));
              }
            } catch (e) {
              debugPrint("Error navigating to ChatbotPage: $e");
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error accessing chatbot: $e')),
              );
            }
          },
        ),
      ),
    );
  }
}

class InfoBox extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const InfoBox({super.key, required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 500),
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.teal, size: 24),
          SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: Colors.teal,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}