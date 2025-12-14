import 'dart:io';

class ProfileData {
  String fullName;
  String email;

  String gender;
  int? age;
 int? heightCm;
  double? weightKg;
  
 
  String activityLevel;
  String goal;
  String dietType;


  List<String> allergies;
  List<String> dislikedFoods;

  File? profileImageFile;

  ProfileData({
    required this.fullName,
    required this.email,
    this.gender = 'Other',
    this.age,
    this.weightKg,
    this.heightCm,
    this.activityLevel = 'Moderately active (3-5 days/week)',
    this.goal = 'Maintain',
    this.dietType = 'Balanced',
    List<String>? allergies,
    List<String>? dislikedFoods,
    this.profileImageFile,
  })  : allergies = allergies ?? <String>[],
        dislikedFoods = dislikedFoods ?? <String>[];
}
