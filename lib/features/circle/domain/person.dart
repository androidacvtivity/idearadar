class Person {
  const Person({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.occupation = '',
    this.domain = '',
    this.locality = '',
    this.howMet = '',
    this.interests = '',
    this.skills = '',
    this.phone = '',
    this.email = '',
    this.notes = '',
  }) : assert(id != ''), assert(name != '');

  final String id;
  final String name;
  final String occupation;
  final String domain;
  final String locality;
  final String howMet;
  final String interests;
  final String skills;
  final String phone;
  final String email;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Person copyWith({
    String? name,
    String? occupation,
    String? domain,
    String? locality,
    String? howMet,
    String? interests,
    String? skills,
    String? phone,
    String? email,
    String? notes,
    DateTime? updatedAt,
  }) => Person(
    id: id,
    name: name ?? this.name,
    occupation: occupation ?? this.occupation,
    domain: domain ?? this.domain,
    locality: locality ?? this.locality,
    howMet: howMet ?? this.howMet,
    interests: interests ?? this.interests,
    skills: skills ?? this.skills,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    notes: notes ?? this.notes,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
