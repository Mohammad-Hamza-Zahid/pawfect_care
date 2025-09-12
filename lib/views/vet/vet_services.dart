import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VetService {
  //for authentication
  FirebaseAuth _auth = FirebaseAuth.instance;

  // firebase database

  FirebaseFirestore _db = FirebaseFirestore.instance;

  //supabse
  SupabaseClient supabase = Supabase.instance.client;
  Future<Map<String, dynamic>?> getUsersDetails() async {
    try {
      var uid = _auth.currentUser!.uid;
      var userDoc = await _db.collection('users').doc(uid).get();
      return userDoc.data() as Map<String, dynamic>;
    } on FirebaseException catch (e) {
      throw e.message ?? "Something went wrong";
    }
  }

  // inside your VetService (or wherever you keep this function)
  Future<String> updateVetProfile(Uint8List image, String imageName) async {
    try {
      final uid = _auth.currentUser!.uid;

      // Make filename unique (so it won't clash)
      final filePath = 'profile_pic/${uid}_$imageName';

      // Upload (use the method that your supabase client supports)
      await supabase.storage
          .from('user_profile_pic')
          .uploadBinary(filePath, image); // keep your existing call if it works

      // Get a public URL for the uploaded file
      final String publicUrl = supabase.storage
          .from('user_profile_pic')
          .getPublicUrl(filePath);

      // Save only the public URL in Firestore under the same key your UI expects,
      // e.g. 'profile_pic' (make sure this key matches your getUserData() code)
      await _db.collection('users').doc(uid).update({'profile_pic': publicUrl});

      return publicUrl;
    } catch (e, st) {
      // Log for debugging & rethrow with readable message
      print('updateVetProfile error: $e\n$st');
      throw Exception('Failed to upload profile picture: $e');
    }
  }
}
