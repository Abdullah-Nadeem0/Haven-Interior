import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:ui';
import 'database/db_helper.dart';

import 'package:testtt/createscreen.dart';
import 'package:testtt/profile.dart';
import 'package:testtt/ChatBotScreen.dart';
import 'community_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final List<String> favoriteItems = [];

  final List<Map<String, String>> assetItems = [
    {'title': 'Reference Style', 'image': 'assets/images/yellowsofa.png'},
    {'title': 'Wall Color', 'image': 'assets/images/peachback.png'},
    {'title': 'Interior Design', 'image': 'assets/images/interior_design.png'},
    {'title': 'Room Makeover', 'image': 'assets/images/wall.jpg'},
  ];

  final List<Map<String, String>> internetItems = [
    {
      'title': 'Modern Sofa',
      'image':
          'https://images.openai.com/static-rsc-1/89zhHHMb8x4Xyd9VxN2RwEHPxI7ncIlMHeeSy-xTC4B74nn6Qm9KKVxNK66gTHO2X3Ke2fiFZuXNg3JkjHHBQttfDbeMQnH4DayAa9Nxpl3PjPaXp6c5txSVfIRUYEitz8bhvDg-5xeAKb8Fwv0T6g',
    },
    {
      'title': 'Kitchen Design',
      'image': 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c',
    },
    {
      'title': 'White Living Room',
      'image': 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7',
    },
    {
      'title': 'Lighting Design',
      'image': 'https://images.unsplash.com/photo-1502005097973-6a7082348e28',
    },
    {
      'title': 'Small Apartment',
      'image': 'https://images.unsplash.com/photo-1567016432779-094069958ea5',
    },
  ];

  Future<List<Map<String, dynamic>>> getSavedDesigns() async {
    return await DBHelper().fetchDesigns();
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> screens = [
      buildHomeScreen(),
      buildFavouriteScreen(),
      const CommunityScreen(),
      const UploadScreen(),
      const ChatBotScreen(),
      buildSavedDesignScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Favourite',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.forum_outlined),
            label: 'Community',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: 'Create',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            activeIcon: Icon(Icons.chat_bubble_rounded),
            label: 'AI Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.save_alt_outlined),
            label: 'Save Design',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
      body: SafeArea(child: screens[_currentIndex]),
    );
  }

  Widget buildHomeScreen() {
    final allItems = [...assetItems, ...internetItems];

    return ListView(
      children: [
        Stack(
          children: [
            SizedBox(
              height: 250,
              width: double.infinity,
              child: Image.asset(
                'assets/images/toplink.png',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 3.5, sigmaY: 3.5),
                child: Container(color: Colors.black.withOpacity(0.15)),
              ),
            ),
            const Positioned(
              bottom: 20,
              left: 20,
              child: Text(
                "Set up your space easily",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            "AI Suggestions",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children:
                allItems
                    .map((item) => buildCard(item['title']!, item['image']!))
                    .toList(),
          ),
        ),

        const SizedBox(height: 20),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: getSavedDesigns(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const SizedBox();
            }

            final designs = snapshot.data!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    "Your Saved Designs",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),

                SizedBox(
                  height: 160,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: designs.length,
                    itemBuilder: (context, index) {
                      final item = designs[index];
                      final imgPath = item["imagePath"];

                      if (imgPath == null || !File(imgPath).existsSync()) {
                        return const SizedBox();
                      }

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => FullImagePreview(imagePath: imgPath),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          width: 140,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(File(imgPath), fit: BoxFit.cover),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget buildCard(String title, String imagePath) {
    bool isFavorite = favoriteItems.contains(title);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(15),
                ),
                child:
                    imagePath.startsWith("http")
                        ? Image.network(
                          imagePath,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                        : Image.asset(
                          imagePath,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      isFavorite
                          ? favoriteItems.remove(title)
                          : favoriteItems.add(title);
                    });
                  },
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
          ListTile(
            title: Text(title),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed:
                  () => ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Trying $title!'))),
              child: const Text("Try it"),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFavouriteScreen() {
    final favItems =
        [
          ...assetItems,
          ...internetItems,
        ].where((item) => favoriteItems.contains(item['title'])).toList();

    return Padding(
      padding: const EdgeInsets.all(20),
      child:
          favItems.isEmpty
              ? const Center(child: Text("No favorites yet"))
              : ListView(
                children:
                    favItems
                        .map(
                          (item) => buildCard(item['title']!, item['image']!),
                        )
                        .toList(),
              ),
    );
  }

  Widget buildSavedDesignScreen() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: getSavedDesigns(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("No saved designs yet!"));
        }

        final designs = snapshot.data!;

        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: designs.length,
          itemBuilder: (context, index) {
            final imgPath = designs[index]["imagePath"];
            if (imgPath == null || !File(imgPath).existsSync()) {
              return const SizedBox();
            }
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FullImagePreview(imagePath: imgPath),
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(imgPath), fit: BoxFit.cover),
              ),
            );
          },
        );
      },
    );
  }
}

class FullImagePreview extends StatelessWidget {
  final String imagePath;
  const FullImagePreview({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Preview")),
      body: Center(child: Image.file(File(imagePath))),
    );
  }
}
