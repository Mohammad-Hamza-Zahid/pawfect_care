import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/pet.dart';

class PetService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get userId => _auth.currentUser!.uid;

  // ✅ Add new pet to top-level "pets" collection
  Future<void> addPet(Pet pet) async {
    await _db.collection('pets').add(pet.toMap());
  }

  // ✅ Update pet
  Future<void> updatePet(Pet pet) async {
    await _db.collection('pets').doc(pet.id).update(pet.toMap());
  }

  // ✅ Delete pet
  Future<void> deletePet(String petId) async {
    await _db.collection('pets').doc(petId).delete();
  }

  // ✅ Get all pets for current user
  Stream<List<Pet>> getPets() {
    return _db
        .collection('pets')
        .where('userId', isEqualTo: userId) // filter pets by logged-in user
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Pet.fromMap(doc.id, doc.data())).toList());
  }
}
