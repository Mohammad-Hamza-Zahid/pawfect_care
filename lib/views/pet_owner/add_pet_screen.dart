import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/models/pet.dart';
import 'package:pawfect_care/controllers/pet_controller.dart';

class PetManagementScreen extends StatefulWidget {
  @override
  _PetManagementScreenState createState() => _PetManagementScreenState();
}

class _PetManagementScreenState extends State<PetManagementScreen> {
  final _searchController = TextEditingController();
  String _searchTerm = '';

  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _ageController = TextEditingController();
  String _selectedSpecies = 'Dog';
  String _selectedGender = 'Male';
  final _photoUrlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchTerm = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nameController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  List<Pet> _filterPets(List<Pet> pets) {
    if (_searchTerm.isEmpty) return pets;
    return pets.where((pet) =>
      pet.name.toLowerCase().contains(_searchTerm) ||
      pet.breed.toLowerCase().contains(_searchTerm)
    ).toList();
  }

  Future<void> _addPet(BuildContext context) async {
    final petController = Provider.of<PetController>(context, listen: false);

    final newPet = Pet(
      id: '', // Firestore will assign ID
      userId: FirebaseAuth.instance.currentUser!.uid,
      name: _nameController.text,
      species: _selectedSpecies,
      breed: _breedController.text,
      age: int.tryParse(_ageController.text) ?? 0,
      gender: _selectedGender,
      photoUrl: _photoUrlController.text.isEmpty
          ? 'https://placehold.co/300x300'
          : _photoUrlController.text,
    );

    await petController.addPet(newPet);
    Navigator.of(context).pop();
    _clearForm();
  }

  void _clearForm() {
    _nameController.clear();
    _breedController.clear();
    _ageController.clear();
    _photoUrlController.clear();
    _selectedSpecies = 'Dog';
    _selectedGender = 'Male';
  }

  Widget _buildPetCard(Pet pet, PetController petController) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 200,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(pet.photoUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pet.name,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      pet.species == 'Dog' ? Icons.pets : Icons.pets_outlined,
                      color: pet.species == 'Dog' ? Colors.blue : Colors.orange,
                    ),
                    SizedBox(width: 8),
                    Text('${pet.species} - ${pet.breed}'),
                  ],
                ),
                SizedBox(height: 4),
                Text('Age: ${pet.age} years'),
                SizedBox(height: 4),
                Text('Gender: ${pet.gender}'),
              ],
            ),
          ),
          ButtonBar(
            children: [
              IconButton(
                icon: Icon(Icons.delete, color: Colors.red),
                onPressed: () => petController.deletePet(pet.id),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddPetModal(BuildContext context) {
    return AlertDialog(
      title: Text('Add New Pet'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Pet Name', border: OutlineInputBorder()),
            ),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedSpecies,
              decoration: InputDecoration(labelText: 'Species', border: OutlineInputBorder()),
              items: ['Dog', 'Cat'].map((String value) {
                return DropdownMenuItem(value: value, child: Text(value));
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedSpecies = value!);
              },
            ),
            SizedBox(height: 16),
            TextField(
              controller: _breedController,
              decoration: InputDecoration(labelText: 'Breed', border: OutlineInputBorder()),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _ageController,
              decoration: InputDecoration(labelText: 'Age (years)', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedGender,
              decoration: InputDecoration(labelText: 'Gender', border: OutlineInputBorder()),
              items: ['Male', 'Female'].map((String value) {
                return DropdownMenuItem(value: value, child: Text(value));
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedGender = value!);
              },
            ),
            SizedBox(height: 16),
            TextField(
              controller: _photoUrlController,
              decoration: InputDecoration(labelText: 'Photo URL (optional)', border: OutlineInputBorder()),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            _clearForm();
          },
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => _addPet(context),
          child: Text('Add Pet'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PetController>(
      builder: (context, petController, child) {
        final pets = _filterPets(petController.pets);

        return Scaffold(
          appBar: AppBar(
            title: Text('Pet Management'),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
          body: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Search pets...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              Expanded(
                child: petController.isLoading
                    ? Center(child: CircularProgressIndicator())
                    : pets.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.pets, size: 64, color: Colors.grey),
                                SizedBox(height: 16),
                                Text('No pets found',
                                    style: TextStyle(fontSize: 18, color: Colors.grey)),
                                SizedBox(height: 8),
                                Text('Add your first pet to get started',
                                    style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: pets.length,
                            itemBuilder: (context, index) {
                              return _buildPetCard(pets[index], petController);
                            },
                          ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => _buildAddPetModal(context),
              );
            },
            child: Icon(Icons.add),
            backgroundColor: Colors.blue,
          ),
        );
      },
    );
  }
}
