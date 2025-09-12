import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'vet_services.dart';

class VetProfilePage extends StatefulWidget {
  const VetProfilePage({super.key});

  @override
  State<VetProfilePage> createState() => _VetProfilePageState();
}

class _VetProfilePageState extends State<VetProfilePage> {
  final Color accentColor = const Color.fromARGB(255, 248, 55, 87);
  final VetService _vetService = VetService();

  Map<String, dynamic>? _userData = {};
  Uint8List? _image;
  String? _imageName;
  bool _isUploading = false;

  final ImagePicker _picker = ImagePicker();

  // fetch data
  Future<void> getUserData() async {
    try {
      final data = await _vetService.getUsersDetails();
      setState(() => _userData = data);
    } catch (e) {
      print("Error fetching user data: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    getUserData();
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.all(20.w),
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Pick from Gallery"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Take a Photo"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedImage = await _picker.pickImage(source: source);
      if (pickedImage == null) return;

      setState(() => _isUploading = true);

      final bytes = await pickedImage.readAsBytes();
      final name = pickedImage.name;

      // Call service and get URL
      final publicUrl = await _vetService.updateVetProfile(bytes, name);

      // Update local state
      setState(() {
        _image = bytes;
        _imageName = name;
        _userData ??= {};
        _userData!['profile_pic'] = publicUrl;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile picture updated')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    } finally {
      setState(() => _isUploading = false);
    }
  }

  final List<String> cardtitle = [
    "Edit Profile",
    "My Orders",
    "Change Password",
    "Sign Out",
  ];
  final List<Icon> cartButton = [
    Icon(Icons.edit_note_rounded, color: Color.fromARGB(255, 73, 73, 73)),
    Icon(Icons.shopping_bag_outlined, color: Color.fromARGB(255, 73, 73, 73)),
    Icon(Icons.password, color: Color.fromARGB(255, 73, 73, 73)),
    Icon(Icons.logout, color: Color.fromARGB(255, 73, 73, 73)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Vet Profile Page")),
      backgroundColor: Colors.grey.shade100,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Top banner
                Container(
                  width: double.infinity,
                  height: 180.h,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [accentColor, accentColor.withOpacity(0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                // Header row
                Container(
                  height: 180.h,
                  width: double.infinity,
                  padding: EdgeInsets.only(left: 10.w, right: 10.w, top: 70.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "My Account",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        Icons.notifications_none_outlined,
                        color: Colors.white,
                        size: 26.sp,
                      ),
                    ],
                  ),
                ),
                // Profile card
                Positioned(
                  bottom: -50.h,
                  left: 20.w,
                  right: 20.w,
                  child: Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18.r),
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withOpacity(0.2),
                          blurRadius: 12.r,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: _showImageSourceDialog,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircleAvatar(
                                radius: 32.r,
                                backgroundColor: Colors.grey.shade300,
                                backgroundImage:
                                    (_userData?['profile_pic'] != null &&
                                        _userData!['profile_pic'] != '')
                                    ? NetworkImage(_userData!['profile_pic'])
                                    : null,
                                child:
                                    (_userData?['profile_pic'] == null ||
                                        _userData?['profile_pic'] == '')
                                    ? const Icon(
                                        Icons.person,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                              if (_isUploading)
                                SizedBox(
                                  height: 32.r,
                                  width: 32.r,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _userData?['name'] ?? "Anonymous",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                                color: accentColor,
                              ),
                            ),
                            Text(
                              _userData?['email'] ?? "Anonymous",
                              style: TextStyle(
                                color: const Color.fromARGB(255, 83, 83, 83),
                                fontSize: 14.sp,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Icon(
                          Icons.edit_outlined,
                          color: accentColor,
                          size: 22.sp,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 60.h),

            // General Section
            Padding(
              padding: EdgeInsets.only(left: 20.w, top: 5.h, bottom: 5.h),
              child: Text(
                "General",
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: accentColor,
                ),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cartButton.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 15.w,
                    vertical: 6.h,
                  ),
                  child: ListTile(
                    leading: cartButton[index],
                    title: Text(cardtitle[index]),
                    onTap: () async {
                      if (index == 3) {
                        // TODO: logout logic
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Logged out")),
                        );
                      }
                    },
                  ),
                );
              },
            ),

            // Help Section
            Padding(
              padding: EdgeInsets.only(left: 20.w, top: 10.h, bottom: 5.h),
              child: Text(
                "Help",
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: accentColor,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 6.h),
              child: ListTile(
                leading: const Icon(
                  Icons.person_outline,
                  color: Color.fromARGB(255, 73, 73, 73),
                ),
                title: const Text("Get in Touch With Us"),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Get in Touch clicked")),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
