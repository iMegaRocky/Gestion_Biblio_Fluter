class BookModel {
  final String id;
  final String title;
  final String author;
  final String category;
  final int year;
  final String description;
  final int colorIndex;
  bool isAvailable;
  int likes;
  int dislikes;
  bool? userRecommendation;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.year,
    required this.description,
    this.colorIndex = 0,
    this.isAvailable = true,
    this.likes = 0,
    this.dislikes = 0,
    this.userRecommendation,
  });

  BookModel copyWith({
    String? id,
    String? title,
    String? author,
    String? category,
    int? year,
    String? description,
    int? colorIndex,
    bool? isAvailable,
    int? likes,
    int? dislikes,
    bool? userRecommendation,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      year: year ?? this.year,
      description: description ?? this.description,
      colorIndex: colorIndex ?? this.colorIndex,
      isAvailable: isAvailable ?? this.isAvailable,
      likes: likes ?? this.likes,
      dislikes: dislikes ?? this.dislikes,
      userRecommendation: userRecommendation ?? this.userRecommendation,
    );
  }
}
