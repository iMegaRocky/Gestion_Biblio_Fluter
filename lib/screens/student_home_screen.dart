import 'package:flutter/material.dart';
import '../services/library_service.dart';
import '../services/auth_service.dart';
import '../services/theme_service.dart';
import 'book_detail_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  final void Function(int tabIndex)? onNavigateToTab;

  const StudentHomeScreen({Key? key, this.onNavigateToTab}) : super(key: key);

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {

  void _navigateToBookDetail(BuildContext context, String bookId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookDetailScreen(bookId: bookId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = LibraryService();
    final auth = AuthService();
    final user = auth.currentUser;

    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final popularBooks = library.getMostLikedBooks(limit: 5);
        final borrowedCount = library.activeBorrows;
        final availableCount = library.availableBooks;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 180,
                pinned: false,
                floating: true,
                backgroundColor: ThemeService.primaryBlue,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [ThemeService.primaryDark, ThemeService.primaryBlue],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(Icons.person, color: Colors.white.withOpacity(0.9), size: 24),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Bonjour,',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.7),
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        user?.name ?? 'Étudiant',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(Icons.notifications_outlined,
                                      color: Colors.white.withOpacity(0.8), size: 22),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  title: const Text(
                    'Tableau de Bord',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  centerTitle: true,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _buildStatCard(context, 'Disponibles', '$availableCount',
                              Icons.check_circle, Colors.green, Colors.green[50]!),
                          const SizedBox(width: 12),
                          _buildStatCard(context, 'Empruntés', '$borrowedCount',
                              Icons.bookmark, Colors.orange, Colors.orange[50]!),
                          const SizedBox(width: 12),
                          _buildStatCard(context, 'Total', '${library.totalBooks}',
                              Icons.library_books, ThemeService.primaryBlue, Colors.blue[50]!),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Les plus appréciés',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: ThemeService.primaryBlue,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              widget.onNavigateToTab?.call(1);
                            },
                            child: const Text(
                              'Voir tout',
                              style: TextStyle(color: ThemeService.secondaryBlue),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: popularBooks.length,
                          itemBuilder: (context, index) {
                            final book = popularBooks[index];
                            return SizedBox(
                              width: 180,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: _buildCompactBookCard(book, library, context),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Mes emprunts récents',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: ThemeService.primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...library.history.take(3).map((h) => _buildHistoryTile(h)),
                      if (library.history.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text('Aucun emprunt pour le moment',
                                style: TextStyle(color: Colors.grey)),
                          ),
                        ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value,
      IconData icon, Color color, Color bgColor) {
    return Expanded(
      child: Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: ThemeService.primaryBlue,
                ),
              ),
              Text(
                label,
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactBookCard(book, LibraryService library, BuildContext context) {
    final bookColor = ThemeService.bookColors[
        book.colorIndex % ThemeService.bookColors.length];

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _navigateToBookDetail(context, book.id),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 70,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [bookColor, bookColor.withOpacity(0.6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Icon(
                    Icons.auto_stories,
                    size: 36,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
              const Spacer(),
              Row(
                children: [
                  const Icon(Icons.thumb_up, size: 12, color: Colors.grey),
                  const SizedBox(width: 3),
                  Text('${book.likes}',
                      style: const TextStyle(fontSize: 11)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => library.toggleFavorite(book.id),
                    child: Icon(
                      library.isFavorite(book.id)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: library.isFavorite(book.id)
                          ? Colors.red
                          : Colors.grey,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryTile(h) {
    final isBorrow = h.type == 'Emprunt';
    final isReturn = h.type == 'Retour';
    Color iconColor;
    IconData icon;
    if (isReturn) {
      iconColor = Colors.green;
      icon = Icons.bookmark_remove;
    } else if (isBorrow) {
      iconColor = ThemeService.primaryBlue;
      icon = Icons.bookmark;
    } else {
      iconColor = ThemeService.warning;
      icon = Icons.bookmark_add;
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: iconColor.withOpacity(0.1),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        title: Text(h.title,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text('${h.author} • ${h.date}',
            style: const TextStyle(fontSize: 12)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            h.type,
            style: TextStyle(
                fontSize: 10,
                color: iconColor,
                fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
