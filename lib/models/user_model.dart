/// Modèle représentant un utilisateur de l'application (Étudiant ou Gérant).
class UserModel {
  final String name;
  final String email;
  final String role; // 'étudiant' ou 'gérant'

  UserModel({
    required this.name,
    required this.email,
    required this.role,
  });

  // Utile pour cloner l'objet lors de mises à jour de profil
  UserModel copyWith({String? name, String? email, String? role}) {
    return UserModel(
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
    );
  }
}