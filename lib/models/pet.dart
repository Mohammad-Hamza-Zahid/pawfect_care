class Pet {
  final String id;
  final String userId; // 🆕 Add userId
  final String name;
  final String species;
  final String breed;
  final int age;
  final String gender;
  final String photoUrl;

  Pet({
    required this.id,
    required this.userId, // 🆕 Add userId
    required this.name,
    required this.species,
    required this.breed,
    required this.age,
    required this.gender,
    required this.photoUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId, // 🆕 Save userId
      'name': name,
      'species': species,
      'breed': breed,
      'age': age,
      'gender': gender,
      'photoUrl': photoUrl,
    };
  }

  factory Pet.fromMap(String id, Map<String, dynamic> data) {
    return Pet(
      id: id,
      userId: data['userId'] ?? '', // 🆕 Read userId
      name: data['name'] ?? '',
      species: data['species'] ?? '',
      breed: data['breed'] ?? '',
      age: data['age'] ?? 0,
      gender: data['gender'] ?? '',
      photoUrl: data['photoUrl'] ?? '',
    );
  }
}
