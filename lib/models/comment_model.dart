/// Modèle représentant un commentaire rédigé par un étudiant sur un ouvrage.
class CommentModel {
  final String id;
  final String bookId;
  final String userName;
  final String userEmail;
  final String text;
  final String date;

  CommentModel({
    required this.id,
    required this.bookId,
    required this.userName,
    required this.userEmail,
    required this.text,
    required this.date,
  });
}