import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/pet.dart';

class PetService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get userId => _auth.currentUser!.uid;

  Future<void> addPet(Pet pet) async {
    await _db.collection('users').doc(userId).collection('pets').add(pet.toMap());
  }

  Future<void> updatePet(Pet pet) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('pets')
        .doc(pet.id)
        .update(pet.toMap());
  }

  Future<void> deletePet(String petId) async {
    await _db.collection('users').doc(userId).collection('pets').doc(petId).delete();
  }

  Stream<List<Pet>> getPets() {
    return _db
        .collection('users')
        .doc(userId)
        .collection('pets')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Pet.fromMap(doc.id, doc.data())).toList());
  }
}
