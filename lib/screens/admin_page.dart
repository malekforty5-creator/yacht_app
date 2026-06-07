import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  // 📸 الصور المتاحة داخل المشروع
  final List<String> images = [
    "s1.jpg",
    "s2.jpg",
    "s3.jpg",
    "luxury1.jpg",
    "luxury2.jpg",
    "luxury3.jpg",
    "yacht.jpg",
    "yacht3.jpg",
    "yachts.jpg",
  ];

  String? selectedImage;
  String? _selectedCategory = "Luxury";

  // 🗑️ Delete Product
  void _deleteProduct(BuildContext context, String docId, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Product"),
        content: Text("Are you sure you want to delete '$name'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('yachts')
                  .doc(docId)
                  .delete();

              Navigator.pop(context);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // ➕ Add / Edit Form
  void _openProductForm({String? docId, Map<String, dynamic>? currentData}) {
    final nameController = TextEditingController(
      text: currentData?['name'] ?? '',
    );
    final priceController = TextEditingController(
      text: currentData?['price'] ?? '',
    );
    final descriptionController = TextEditingController(
      text: currentData?['description'] ?? '',
    );

    final lengthController = TextEditingController(
      text: currentData?['length'] ?? '',
    );

    final capacityController = TextEditingController(
      text: currentData?['capacity'] ?? '',
    );

    selectedImage = currentData?['image'];
    _selectedCategory = currentData?['category'] ?? "Luxury";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Name"),
              ),

              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: "Price"),
              ),

              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: "Description"),
                maxLines: 3,
              ),

              TextField(
                controller: lengthController,
                decoration: const InputDecoration(labelText: "Length (m)"),
              ),

              TextField(
                controller: capacityController,
                decoration: const InputDecoration(labelText: "Capacity"),
              ),

              const SizedBox(height: 10),

              // 📸 Image Selector
              DropdownButtonFormField<String>(
                value: selectedImage,
                hint: const Text("Select Image"),
                items: images.map((img) {
                  return DropdownMenuItem(value: img, child: Text(img));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedImage = value;
                  });
                },
              ),
              if (selectedImage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Image.asset(
                    "assets/images/$selectedImage",
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: "Category"),
                items: const [
                  DropdownMenuItem(value: "Luxury", child: Text("Luxury")),
                  DropdownMenuItem(value: "Sport", child: Text("Sport")),
                  DropdownMenuItem(value: "Family", child: Text("Family")),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value!;
                  });
                },
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () async {
                  if (nameController.text.isEmpty ||
                      priceController.text.isEmpty ||
                      selectedImage == null) {
                    return;
                  }

                  final data = {
                    "name": nameController.text.trim(),
                    "price": priceController.text.trim(),
                    "image": selectedImage,
                    "description": descriptionController.text.trim(),
                    "length": lengthController.text.trim(),
                    "capacity": capacityController.text.trim(),
                    "category": _selectedCategory,
                  };

                  if (docId == null) {
                    await FirebaseFirestore.instance
                        .collection('yachts')
                        .add(data);
                  } else {
                    await FirebaseFirestore.instance
                        .collection('yachts')
                        .doc(docId)
                        .update(data);
                  }

                  Navigator.pop(context);
                },
                child: Text(docId == null ? "Add" : "Update"),
              ),
            ],
          ),
        );
      },
    );
  }

  // 🖼️ عرض الصورة
  Widget _buildProductImage(String imagePath) {
    if (imagePath.isEmpty) {
      return const Icon(Icons.image, size: 40);
    }

    return Image.asset(
      "assets/images/$imagePath",
      width: 80,
      height: 80,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.error, color: Colors.red);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFFD4AF37),
        title: const Text(
          "Yacht Management",
          style: TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: "Search Yacht",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('yachts')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allYachts = snapshot.data!.docs;

                final yachts = _selectedCategory == "All"
                    ? allYachts
                    : allYachts.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return data["category"] == _selectedCategory;
                      }).toList();

                return ListView.builder(
                  itemCount: yachts.length,
                  itemBuilder: (context, index) {
                    final data = yachts[index].data() as Map<String, dynamic>;
                    final docId = yachts[index].id;

                    return Card(
                      color: Colors.grey[900],
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        leading: _buildProductImage(data['image'] ?? ""),
                        title: Text(
                          data['name'] ?? "",
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          "${data['price'] ?? ''}",
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.amber),
                              onPressed: () => _openProductForm(
                                docId: docId,
                                currentData: data,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () =>
                                  _deleteProduct(context, docId, data['name']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xffFF6B00),
        onPressed: () => _openProductForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
