import 'package:flutter/material.dart';
import '../services/library_service.dart';
import '../services/theme_service.dart';

class BookDetailScreen extends StatefulWidget {
  final String bookId;

  const BookDetailScreen({Key? key, required this.bookId}) : super(key: key);

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final _commentController = TextEditingController();
  bool _isLiking = false;
  bool _isDisliking = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = LibraryService();

    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final bIndex =
            library.books.indexWhere((b) => b.id == widget.bookId);
        if (bIndex == -1) {
          return const Scaffold(
            body: Center(child: Text('Livre introuvable')),
          );
        }
        final book = library.books[bIndex];
        final bookComments =
            library.comments.where((c) => c.bookId == book.id).toList();
        final isFav = library.isFavorite(book.id);
        final bookColor = ThemeService.bookColors[
            book.colorIndex % ThemeService.bookColors.length];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Détails'),
            actions: [
              IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : Colors.white70,
                ),
                onPressed: () {
                  library.toggleFavorite(book.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isFav ? 'Retiré des favoris' : 'Ajouté aux favoris',
                      ),
                      duration: const Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [bookColor, bookColor.withOpacity(0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: bookColor.withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 64,
                            height: 88,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.auto_stories,
                                size: 40,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book.title,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.person_outline,
                                        color: Colors.white70, size: 15),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        book.author,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today,
                                        color: Colors.white70, size: 13),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${book.year} • ${book.category}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: book.isAvailable
                              ? Colors.green.withOpacity(0.2)
                              : Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          book.isAvailable ? 'Disponible' : 'Emprunté',
                          style: TextStyle(
                            color: book.isAvailable
                                ? Colors.green[200]
                                : Colors.red[200],
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildLikeButton(
                              icon: book.userRecommendation == true
                                  ? Icons.thumb_up
                                  : Icons.thumb_up_outlined,
                              color: book.userRecommendation == true
                                  ? ThemeService.primaryBlue
                                  : Colors.grey,
                              count: book.likes,
                              isActive: _isLiking,
                              onTap: () async {
                                setState(() => _isLiking = true);
                                await Future.delayed(
                                    const Duration(milliseconds: 100));
                                library.toggleLikeDislike(book.id, true);
                                setState(() => _isLiking = false);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildLikeButton(
                              icon: book.userRecommendation == false
                                  ? Icons.thumb_down
                                  : Icons.thumb_down_outlined,
                              color: book.userRecommendation == false
                                  ? Colors.red
                                  : Colors.grey,
                              count: book.dislikes,
                              isActive: _isDisliking,
                              onTap: () async {
                                setState(() => _isDisliking = true);
                                await Future.delayed(
                                    const Duration(milliseconds: 100));
                                library.toggleLikeDislike(book.id, false);
                                setState(() => _isDisliking = false);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              icon: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: isFav ? Colors.red : Colors.grey,
                              ),
                              onPressed: () => library.toggleFavorite(book.id),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Synopsis',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: ThemeService.primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        book.description,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.6,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          icon: Icon(
                            book.isAvailable
                                ? Icons.bookmark_add
                                : Icons.bookmark_added,
                          ),
                          label: Text(
                            book.isAvailable
                                ? 'Emprunter cet ouvrage'
                                : 'Réserver cet ouvrage',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: book.isAvailable
                                ? ThemeService.success
                                : ThemeService.warning,
                          ),
                          onPressed: () {
                            if (book.isAvailable) {
                              library.borrowBook(book.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Emprunt validé avec succès !'),
                                  backgroundColor: ThemeService.success,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            } else {
                              library.reserveBook(book.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Réservation complétée !'),
                                  backgroundColor: ThemeService.warning,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Divider(),
                      ExpansionTile(
                        title: Text(
                          'Commentaires (${bookComments.length})',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: ThemeService.primaryBlue,
                          ),
                        ),
                        initiallyExpanded: true,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _commentController,
                                    decoration: const InputDecoration(
                                      hintText: 'Écrire un commentaire...',
                                    ),
                                    maxLines: 2,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    color: ThemeService.primaryBlue,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: IconButton(
                                    icon: const Icon(Icons.send,
                                        color: Colors.white),
                                    onPressed: () {
                                      if (_commentController.text.isNotEmpty) {
                                        library.addComment(
                                            book.id, _commentController.text);
                                        _commentController.clear();
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: const Text('Commentaire ajouté !'),
                                            duration: const Duration(seconds: 1),
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...bookComments.map(
                            (c) => Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      ThemeService.primaryBlue.withOpacity(0.1),
                                  child: Text(
                                    c.userName[0].toUpperCase(),
                                    style: const TextStyle(
                                      color: ThemeService.primaryBlue,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  c.userName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                subtitle: Text(
                                  c.text,
                                  style: const TextStyle(fontSize: 13),
                                ),
                                trailing: Text(
                                  c.date,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLikeButton({
    required IconData icon,
    required Color color,
    required int count,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return AnimatedScale(
      scale: isActive ? 1.15 : 1.0,
      duration: const Duration(milliseconds: 150),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
