import 'package:flutter/foundation.dart';
import '../models/pet.dart';
import '../services/pet_service.dart';

class PetController extends ChangeNotifier {
  final PetService _petService = PetService();

  List<Pet> _pets = [];
  List<Pet> get pets => _pets;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  PetController() {
    fetchPets(); // load pets when controller is created
  }

  // ✅ Fetch pets
  void fetchPets() {
    _isLoading = true;
    notifyListeners();

    _petService.getPets().listen((petList) {
      _pets = petList;
      _isLoading = false;
      notifyListeners();
    });
  }

  // ✅ Add a new pet
  Future<void> addPet(Pet pet) async {
    await _petService.addPet(pet);
  }

  // ✅ Update a pet
  Future<void> updatePet(Pet pet) async {
    await _petService.updatePet(pet);
  }

  // ✅ Delete a pet
  Future<void> deletePet(String petId) async {
    await _petService.deletePet(petId);
  }
}
