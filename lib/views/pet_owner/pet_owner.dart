import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  final List<String> bannerImages = [
    "https://placekitten.com/800/400",
    "https://placebear.com/800/400",
    "https://picsum.photos/800/400",
  ];

  final List<Map<String, String>> products = [
    {"name": "Dog Food", "image": "https://place-puppy.com/200x200"},
    {"name": "Cat Toy", "image": "https://placekitten.com/200/200"},
    {"name": "Pet Shampoo", "image": "https://picsum.photos/200"},
  ];

  final List<Map<String, String>> vets = [
    {"name": "Dr. Smith", "image": "https://randomuser.me/api/portraits/men/1.jpg"},
    {"name": "Dr. Johnson", "image": "https://randomuser.me/api/portraits/women/2.jpg"},
    {"name": "Dr. Williams", "image": "https://randomuser.me/api/portraits/men/3.jpg"},
  ];

  final List<Map<String, String>> adoptablePets = [
    {"name": "Max", "image": "https://place-puppy.com/250x250"},
    {"name": "Luna", "image": "https://placekitten.com/250/250"},
    {"name": "Rocky", "image": "https://picsum.photos/250"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Pawfect Care")),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carousel
            CarouselSlider(
              options: CarouselOptions(
                height: 200,
                autoPlay: true,
                enlargeCenterPage: true,
              ),
              items: bannerImages.map((url) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(url, fit: BoxFit.cover, width: double.infinity),
                );
              }).toList(),
            ),

            SizedBox(height: 20),

            // Product Slider
            _buildSectionTitle("Pet Products"),
            SizedBox(
              height: 180,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: products.length,
                itemBuilder: (context, index) {
                  return _buildProductCard(products[index]);
                },
              ),
            ),

            SizedBox(height: 20),

            // Vet Profile Slider
            _buildSectionTitle("Our Vets"),
            SizedBox(
              height: 180,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: vets.length,
                itemBuilder: (context, index) {
                  return _buildVetCard(vets[index]);
                },
              ),
            ),

            SizedBox(height: 20),

            // Adoptable Pets Slider
            _buildSectionTitle("Adoptable Pets"),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: adoptablePets.length,
                itemBuilder: (context, index) {
                  return _buildPetCard(adoptablePets[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildProductCard(Map<String, String> product) {
    return Container(
      width: 140,
      margin: EdgeInsets.symmetric(horizontal: 8),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.network(product["image"]!, height: 100, width: 140, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(product["name"]!, style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVetCard(Map<String, String> vet) {
    return Container(
      width: 140,
      margin: EdgeInsets.symmetric(horizontal: 8),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundImage: NetworkImage(vet["image"]!),
            ),
            SizedBox(height: 8),
            Text(vet["name"]!, style: TextStyle(fontWeight: FontWeight.bold)),
            Text("Veterinarian", style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildPetCard(Map<String, String> pet) {
    return Container(
      width: 160,
      margin: EdgeInsets.symmetric(horizontal: 8),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.network(pet["image"]!, height: 120, width: 160, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(pet["name"]!, style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            Text("Adopt Me ❤️", style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
