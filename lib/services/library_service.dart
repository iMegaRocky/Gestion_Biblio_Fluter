import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../models/comment_model.dart';
import 'auth_service.dart';

class HistoryItem {
  final String bookId;
  final String title;
  final String author;
  final String type;
  final String date;

  HistoryItem({
    required this.bookId,
    required this.title,
    required this.author,
    required this.type,
    required this.date,
  });
}

class LibraryService extends ChangeNotifier {
  static final LibraryService _instance = LibraryService._internal();
  factory LibraryService() => _instance;
  LibraryService._internal();

  final List<BookModel> _books = [
    BookModel(
      id: '1',
      title: 'Introduction aux Algorithmes',
      author: 'Thomas H. Cormen',
      category: 'Informatique',
      year: 2013,
      description: 'Le cours théorique de référence mondiale contenant l\'analyse rigoureuse d\'algorithmes complexes et structurés.',
      isAvailable: true,
      colorIndex: 0,
      likes: 12,
      dislikes: 1,
    ),
    BookModel(
      id: '2',
      title: 'Algèbre Linéaire Fondamentale',
      author: 'Gilbert Strang',
      category: 'Mathématiques',
      year: 2016,
      description: 'Une étude détaillée sur les vecteurs, espaces vectoriels et transformations de matrices essentielles pour l\'ingénieur.',
      isAvailable: false,
      colorIndex: 1,
      likes: 8,
      dislikes: 0,
    ),
    BookModel(
      id: '3',
      title: 'Deep Learning',
      author: 'Ian Goodfellow',
      category: 'Intelligence Artificielle',
      year: 2018,
      description: 'L\'ouvrage moderne incontournable qui formalise la théorie des réseaux neuronaux profonds et de la rétropropagation.',
      isAvailable: true,
      colorIndex: 2,
      likes: 33,
      dislikes: 2,
    ),
    BookModel(
      id: '4',
      title: 'Réseaux : Principes et Architectures',
      author: 'Andrew Tanenbaum',
      category: 'Réseaux',
      year: 2020,
      description: 'Mécanismes physiques et logiciels de télécommunications, de l\'adressage IP aux protocoles de routage avancés.',
      isAvailable: true,
      colorIndex: 3,
      likes: 15,
      dislikes: 1,
    ),
    BookModel(
      id: '5',
      title: 'Clean Code en Dart',
      author: 'Robert C. Martin',
      category: 'Programmation',
      year: 2021,
      description: 'L\'art incontournable d\'écrire du code propre, lisible et testable pour des architectures Flutter professionnelles.',
      isAvailable: true,
      colorIndex: 4,
      likes: 24,
      dislikes: 0,
    ),
    BookModel(
      id: '6',
      title: 'Bases de Données Relationnelles',
      author: 'Jeffrey Ullman',
      category: 'Base de données',
      year: 2014,
      description: 'Théorie de l\'algèbre relationnelle, indexation complexe et structuration optimisée via le langage SQL.',
      isAvailable: false,
      colorIndex: 5,
      likes: 11,
      dislikes: 3,
    ),
    BookModel(
      id: '7',
      title: 'Réseaux Sans Fil & IoT',
      author: 'Guy Pujolle',
      category: 'Réseaux',
      year: 2022,
      description: 'Évolutions du WiFi, protocoles légers Zigbee, MQTT et réseaux bas carbone pour l\'Internet des objets industriels.',
      isAvailable: true,
      colorIndex: 6,
      likes: 7,
      dislikes: 0,
    ),
    BookModel(
      id: '8',
      title: 'Introduction à l\'IA Générative',
      author: 'Yann LeCun',
      category: 'Intelligence Artificielle',
      year: 2023,
      description: 'Analyse conceptuelle de l\'apprentissage auto-supervisé, des GANs et des fondations technologiques des LLMs.',
      isAvailable: true,
      colorIndex: 7,
      likes: 42,
      dislikes: 1,
    ),
  ];

  final List<CommentModel> _comments = [
    CommentModel(
      id: 'c1',
      bookId: '1',
      userName: 'Marie Curie',
      userEmail: 'etudiant@test.com',
      text: 'Ouvrage d\'évaluation extrêmement dense mais l\'indexation des chapitres est formidable !',
      date: '04/06/2026',
    ),
    CommentModel(
      id: 'c2',
      bookId: '3',
      userName: 'Marie Curie',
      userEmail: 'etudiant@test.com',
      text: 'Excellent ouvrage pour comprendre les bases du Deep Learning. Très bien structuré.',
      date: '03/06/2026',
    ),
  ];

  final List<HistoryItem> _history = [
    HistoryItem(bookId: '2', title: 'Algèbre Linéaire Fondamentale', author: 'Gilbert Strang', type: 'Emprunt', date: '04/06/2026'),
  ];

  final List<String> _favorites = ['1', '3'];

  List<BookModel> get books => _books;
  List<CommentModel> get comments => _comments;
  List<HistoryItem> get history => _history;
  List<String> get favorites => _favorites;

  List<BookModel> get favoriteBooks =>
      _books.where((b) => _favorites.contains(b.id)).toList();

  List<BookModel> get borrowedBooks =>
      _books.where((b) => !b.isAvailable).toList();

  int get totalBooks => _books.length;
  int get activeBorrows => _books.where((b) => !b.isAvailable).length;
  int get availableBooks => _books.where((b) => b.isAvailable).length;
  int get totalComments => _comments.length;

  List<BookModel> getMostLikedBooks({int limit = 4}) {
    final sorted = List<BookModel>.from(_books)
      ..sort((a, b) => b.likes.compareTo(a.likes));
    return sorted.take(limit).toList();
  }

  List<String> get categories {
    final cats = _books.map((b) => b.category).toSet().toList();
    cats.sort();
    return cats;
  }

  bool toggleFavorite(String bookId) {
    if (_favorites.contains(bookId)) {
      _favorites.remove(bookId);
      notifyListeners();
      return false;
    } else {
      _favorites.add(bookId);
      notifyListeners();
      return true;
    }
  }

  bool isFavorite(String bookId) => _favorites.contains(bookId);

  bool borrowBook(String bookId) {
    final index = _books.indexWhere((b) => b.id == bookId);
    if (index != -1 && _books[index].isAvailable) {
      _books[index].isAvailable = false;
      _history.insert(
        0,
        HistoryItem(
          bookId: bookId,
          title: _books[index].title,
          author: _books[index].author,
          type: 'Emprunt',
          date: _getTodayDate(),
        ),
      );
      notifyListeners();
      return true;
    }
    return false;
  }

  bool returnBook(String bookId) {
    final index = _books.indexWhere((b) => b.id == bookId);
    if (index != -1 && !_books[index].isAvailable) {
      _books[index].isAvailable = true;
      _history.insert(
        0,
        HistoryItem(
          bookId: bookId,
          title: _books[index].title,
          author: _books[index].author,
          type: 'Retour',
          date: _getTodayDate(),
        ),
      );
      notifyListeners();
      return true;
    }
    return false;
  }

  bool reserveBook(String bookId) {
    final index = _books.indexWhere((b) => b.id == bookId);
    if (index != -1 && !_books[index].isAvailable) {
      _history.insert(
        0,
        HistoryItem(
          bookId: bookId,
          title: _books[index].title,
          author: _books[index].author,
          type: 'Réservation',
          date: _getTodayDate(),
        ),
      );
      notifyListeners();
      return true;
    }
    return false;
  }

  void addComment(String bookId, String text) {
    final currentStudent = AuthService().currentUser;
    if (currentStudent == null) return;

    _comments.add(CommentModel(
      id: 'comment_${DateTime.now().millisecondsSinceEpoch}',
      bookId: bookId,
      userName: currentStudent.name,
      userEmail: currentStudent.email,
      text: text,
      date: _getTodayDate(),
    ));
    notifyListeners();
  }

  void toggleLikeDislike(String bookId, bool isLike) {
    final index = _books.indexWhere((b) => b.id == bookId);
    if (index == -1) return;

    final book = _books[index];
    if (book.userRecommendation == null) {
      if (isLike) {
        book.likes++;
        book.userRecommendation = true;
      } else {
        book.dislikes++;
        book.userRecommendation = false;
      }
    } else if (book.userRecommendation == true) {
      if (isLike) {
        book.likes--;
        book.userRecommendation = null;
      } else {
        book.likes--;
        book.dislikes++;
        book.userRecommendation = false;
      }
    } else {
      if (!isLike) {
        book.dislikes--;
        book.userRecommendation = null;
      } else {
        book.dislikes--;
        book.likes++;
        book.userRecommendation = true;
      }
    }
    notifyListeners();
  }

  void addBook({
    required String title,
    required String author,
    required String category,
    required int year,
    required String description,
  }) {
    final colorIdx = _books.length % 8;
    _books.add(BookModel(
      id: 'book_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      author: author,
      category: category,
      year: year,
      description: description,
      isAvailable: true,
      colorIndex: colorIdx,
    ));
    notifyListeners();
  }

  void toggleAvailability(String bookId) {
    final index = _books.indexWhere((b) => b.id == bookId);
    if (index != -1) {
      _books[index].isAvailable = !_books[index].isAvailable;
      notifyListeners();
    }
  }

  void deleteBook(String bookId) {
    _books.removeWhere((b) => b.id == bookId);
    notifyListeners();
  }

  void removeHistoryItem(dynamic item) {
    if (item is HistoryItem) {
      _history.removeWhere((h) => h.bookId == item.bookId && h.date == item.date);
      notifyListeners();
    }
  }

  String _getTodayDate() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
  }
}
