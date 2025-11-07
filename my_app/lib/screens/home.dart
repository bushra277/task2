import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:my_app/core/constant/appcolor.dart';
import 'package:my_app/model/advsmodel.dart';
import 'package:my_app/model/categorymodel.dart';
import 'package:my_app/screens/registration.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Appcolor.primaryColor,
        title: const Text('Home' , style: TextStyle(color: Colors.white),),
        centerTitle: true,
        leading: IconButton(onPressed: (){Navigator.push(context, MaterialPageRoute(builder: (context) => Registration(),));}, 
        icon: Icon(Icons.arrow_back , color: Colors.white,)),
        actions: [IconButton(onPressed: (){showNewDialog(context);}, icon: Icon(Icons.add , color: Colors.white,)),]
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ===== Carousel Slider =====
              StreamBuilder(
                stream: FirebaseFirestore.instance.collection('advs').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Text('لا توجد صور للسلايدر', textAlign: TextAlign.center);
                  }

                  final advs = snapshot.data!.docs;

                  return CarouselSlider.builder(
                    itemCount: advs.length,
                    itemBuilder: (context, index, realIndex) {
                      Advsmodel advsmodel = Advsmodel.fromJson(advs[index].data()!);
                      return Card(
                        elevation: 5,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.network(
                            advsmodel.image!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                      );
                    },
                    options: CarouselOptions(
                      height: 200,
                      autoPlay: true,
                      enlargeCenterPage: true,
                      viewportFraction: 0.85,
                      autoPlayInterval: const Duration(seconds: 3),
                      autoPlayAnimationDuration: const Duration(milliseconds: 800),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // ===== GridView Category =====
              StreamBuilder(
                stream: FirebaseFirestore.instance.collection('category').snapshots(),
                builder: (context, snapshot) {
                  final categories = snapshot.data?.docs ?? [];

                  if (categories.isEmpty) {
                    return const Text('لا توجد فئات', textAlign: TextAlign.center);
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      Categorymodel category = Categorymodel.fromJson(categories[index].data()!);
                      return Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                                child: Image.network(
                                  category.image!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                category.name!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.edit, color: Appcolor.primaryColor),
                                  onPressed: () {
                                    showUpdateDialog(context, categories[index].id);
                                  },
                                ),
                                Text('Edit' , style: TextStyle(color: Appcolor.primaryColor),),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () {
                                    showDeleteDialog(context, categories[index].id);
                                  },
                                ),
                                Text('Delete' , style: TextStyle(color: Colors.red),)
                              ],
                            ),
                          ],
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
    );
  }

  void showUpdateDialog(BuildContext context, String categoryId) {
    final TextEditingController titleController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(
              labelText: 'Enter new title', border: OutlineInputBorder(), prefixIcon: Icon(Icons.title)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final newTitle = titleController.text.trim();
              if (newTitle.isNotEmpty) {
                await FirebaseFirestore.instance
                    .collection('category')
                    .doc(categoryId)
                    .update({'name': newTitle});
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Appcolor.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void showNewDialog(BuildContext context) {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController imageController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                  labelText: 'Enter title', border: OutlineInputBorder(), prefixIcon: Icon(Icons.title)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: imageController,
              decoration: const InputDecoration(
                  labelText: 'Enter image URL', border: OutlineInputBorder(), prefixIcon: Icon(Icons.image)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final newTitle = titleController.text.trim();
              final newImage = imageController.text.trim();
              if (newTitle.isNotEmpty && newImage.isNotEmpty) {
                await FirebaseFirestore.instance
                    .collection('category')
                    .add({'name': newTitle, 'image': newImage});
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Appcolor.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void showDeleteDialog(BuildContext context, String categoryId) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete Category'),
      content: const Text('Are you sure you want to delete this category?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            await FirebaseFirestore.instance
                .collection('category')
                .doc(categoryId)
                .delete();
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Appcolor.primaryColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Text('Delete', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}

}
