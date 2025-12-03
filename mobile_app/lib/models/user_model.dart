import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class User extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String email;

  @HiveField(3)
  String contact;

  @HiveField(4)
  int age;

  @HiveField(5)
  String location;

  @HiveField(6)
  String nextOfKin;

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  bool isLoggedIn;

  @HiveField(9)
  String? pin;

  @HiveField(10)
  bool isFirstTime;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.contact,
    required this.age,
    required this.location,
    required this.nextOfKin,
    required this.createdAt,
    this.isLoggedIn = false,
    this.pin,
    this.isFirstTime = true,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? contact,
    int? age,
    String? location,
    String? nextOfKin,
    DateTime? createdAt,
    bool? isLoggedIn,
    String? pin,
    bool? isFirstTime,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      contact: contact ?? this.contact,
      age: age ?? this.age,
      location: location ?? this.location,
      nextOfKin: nextOfKin ?? this.nextOfKin,
      createdAt: createdAt ?? this.createdAt,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      pin: pin ?? this.pin,
      isFirstTime: isFirstTime ?? this.isFirstTime,
    );
  }
}