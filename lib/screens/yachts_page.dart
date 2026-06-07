import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'admin_page.dart';
import 'details_page.dart';

class YachtsPage extends StatefulWidget {
  const YachtsPage({super.key});

  @override
  State<YachtsPage> createState() => _YachtsPageState();
}

class _YachtsPageState extends State<YachtsPage> {
  String selectedCategory = "All";

  //  Toggle Favorite (FIXED)
  Future<void> toggleFavorite(Map<String, dynamic> yacht) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userId = user.uid;

    final favRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(yacht['name']);

    final doc = await favRef.get();

    if (doc.exists) {
      await favRef.delete();
    } else {
      await favRef.set({
        'name': yacht['name'],
        'price': yacht['price'],
        'image': yacht['image'],
        'length': yacht['length'],
        'capacity': yacht['capacity'],
        'category': yacht['category'],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    setState(() {});
  }

  
  Stream<QuerySnapshot> getYachtsStream() {
    if (selectedCategory == "All") {
      return FirebaseFirestore.instance.collection("yachts").snapshots();
    }

    return FirebaseFirestore.instance
        .collection("yachts")
        .where(
          "category",
          isEqualTo:
              selectedCategory[0].toUpperCase() +
              selectedCategory.substring(1).toLowerCase(),
        )
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08131F),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0A2342),
        centerTitle: true,
        title: const Text(
          "Luxury Yachts",
          style: TextStyle(
            color: Color(0xFFD4AF37),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      floatingActionButton:
          FirebaseAuth.instance.currentUser?.email == "admin@yachtlux.com"
          ? FloatingActionButton(
              backgroundColor: const Color(0xFFD4AF37),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminPage()),
                );
              },
              child: const Icon(Icons.add, color: Colors.black),
            )
          : null,

      body: StreamBuilder<QuerySnapshot>(
        stream: getYachtsStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final yachts = snapshot.data!.docs;

          return Column(
            children: [
              //  Categories (FIXED VALUES)
              Container(
                padding: const EdgeInsets.all(15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    categoryChip("All"),
                    categoryChip("Luxury"),
                    categoryChip("Sport"),
                    categoryChip("Family"),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  itemCount: yachts.length,
                  itemBuilder: (context, index) {
                    final data = yachts[index].data() as Map<String, dynamic>;

                    return Container(
                      margin: const EdgeInsets.all(15),
                      height: 250,
                      child: Stack(
                        children: [
                          // 🖼 Image
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: Image.asset(
                                "assets/images/${data['image']}",
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          // 🌑 Gradient
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.8),
                                ],
                              ),
                            ),
                          ),

                          //  FAVORITE ICON (FIXED)
                          Positioned(
                            top: 15,
                            right: 15,
                            child: GestureDetector(
                              onTap: () => toggleFavorite(data),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.favorite_border,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),

                          // 📄 INFO
                          Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['name'] ?? '',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  data['price'] ?? '',
                                  style: const TextStyle(
                                    color: Color(0xFFD4AF37),
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  "${data['length']} m • ${data['capacity']} Guests",
                                  style: const TextStyle(color: Colors.white70),
                                ),

                                const SizedBox(height: 10),

                                Align(
                                  alignment: Alignment.centerRight,
                                  child: GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => DetailsPage(
                                            yacht: {
                                              "name": data["name"],
                                              "price": data["price"],
                                              "image":
                                                  "assets/images/${data["image"]}",
                                              "description":
                                                  data["description"] ?? "",
                                              "length": data["length"],
                                              "capacity": data["capacity"],
                                            },
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 15,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD4AF37),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Text(
                                        "View Details",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  //  Category Chip (FIXED)
  Widget categoryChip(String title) {
    bool selected = selectedCategory == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = title;
        });
      },
      child: Text(
        title,
        style: TextStyle(
          color: selected ? const Color(0xFFD4AF37) : Colors.white60,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
