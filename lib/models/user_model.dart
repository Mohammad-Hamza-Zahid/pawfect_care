class UserModel {
  String? id;
  String name;
  String email;
  String? phone;
  String? role;


  UserModel({
    this.id,
    required this.name,
    required this.email,
    this.phone,
    this.role
  });


  // map to model
  factory UserModel.fromMap( Map<String,dynamic> map ){

    return UserModel(
      id: map['id'],
      name: map['name'], 
      email: map['email'],
      phone: map['phone'],
      role: map['role']
    );

  }

  // model to map
  Map<String,dynamic> toMap(){
    return {
      "id" : id,
      "name" : name,
      "email": email,
      "phone":phone,
      "role" : role
    };
  }



}