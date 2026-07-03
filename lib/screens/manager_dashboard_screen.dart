import 'package:flutter/material.dart';
import '../services/library_service.dart';
import '../services/auth_service.dart';
import '../services/theme_service.dart';
import 'book_detail_screen.dart';

class ManagerDashboardScreen extends StatefulWidget {
  final bool isInNavigation;

  const ManagerDashboardScreen({Key? key, this.isInNavigation = false})
      : super(key: key);

  @override
  State<ManagerDashboardScreen> createState() =>
      _ManagerDashboardScreenState();
}

class _ManagerDashboardScreenState extends State<ManagerDashboardScreen> {
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descController = TextEditingController();
  final _yearController = TextEditingController();
  String _category = 'Informatique';
  String _searchQuery = '';

  final List<String> _categories = [
    'Informatique',
    'Mathématiques',
    'Intelligence Artificielle',
    'Réseaux',
    'Programmation',
    'Base de données',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _descController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _showAddBookBottomSheet(BuildContext context, LibraryService library) {
    _titleController.clear();
    _authorController.clear();
    _descController.clear();
    _yearController.clear();
    _category = 'Informatique';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 24,
                left: 24,
                right: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              ThemeService.primaryBlue,
                              ThemeService.secondaryBlue,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.post_add,
                            color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Ajouter un Ouvrage',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: ThemeService.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Titre',
                      prefixIcon: Icon(Icons.title),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _authorController,
                    decoration: const InputDecoration(
                      labelText: 'Auteur',
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _yearController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Année',
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _category,
                    decoration: const InputDecoration(
                      labelText: 'Catégorie',
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: _categories
                        .map((c) =>
                            DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) =>
                        setSheetState(() => _category = v!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      prefixIcon: Icon(Icons.description),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text('Enregistrer'),
                      onPressed: () {
                        if (_titleController.text.isNotEmpty &&
                            _authorController.text.isNotEmpty) {
                          library.addBook(
                            title: _titleController.text,
                            author: _authorController.text,
                            category: _category,
                            year: int.tryParse(_yearController.text) ??
                                DateTime.now().year,
                            description: _descController.text,
                          );
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Ouvrage ajouté avec succès !'),
                              backgroundColor: ThemeService.success,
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
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = LibraryService();

    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final collectionList = library.books.where((book) {
          final q = _searchQuery.toLowerCase();
          return q.isEmpty ||
              book.title.toLowerCase().contains(q) ||
              book.author.toLowerCase().contains(q);
        }).toList();
        final totalBooks = library.totalBooks;
        final activeBorrows = library.activeBorrows;
        final availableBooks = library.availableBooks;
        final commentsCount = library.totalComments;

        final mostLiked = library.getMostLikedBooks(limit: 1).isNotEmpty
            ? library.getMostLikedBooks(limit: 1).first
            : null;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: widget.isInNavigation ? 180 : 240,
                pinned: false,
                floating: true,
                backgroundColor: ThemeService.primaryBlue,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          ThemeService.primaryDark,
                          ThemeService.primaryBlue,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20, widget.isInNavigation ? 50 : 70, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.admin_panel_settings,
                                      color: Colors.white, size: 22),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Tableau de Bord',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 13,
                                  ),
                                ),
                                const Spacer(),
                                Icon(Icons.bar_chart,
                                    color: Colors.white.withOpacity(0.8)),
                              ],
                            ),
                            const Spacer(),
                            const Text(
                              'Gestionnaire',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${AuthService().currentUser?.name ?? ""}',
                              style:
                                  const TextStyle(color: Colors.white70, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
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
                          _buildStatCard(
                            'Total',
                            '$totalBooks',
                            Icons.library_books,
                            ThemeService.primaryBlue,
                          ),
                          const SizedBox(width: 8),
                          _buildStatCard(
                            'Disponibles',
                            '$availableBooks',
                            Icons.check_circle,
                            ThemeService.success,
                          ),
                          const SizedBox(width: 8),
                          _buildStatCard(
                            'Empruntés',
                            '$activeBorrows',
                            Icons.bookmark,
                            ThemeService.warning,
                          ),
                          const SizedBox(width: 8),
                          _buildStatCard(
                            'Commentaires',
                            '$commentsCount',
                            Icons.comment,
                            Colors.purple,
                          ),
                        ],
                      ),
                      if (mostLiked != null) ...[
                        const SizedBox(height: 16),
                        Card(
                          color: ThemeService.accentGold.withOpacity(0.1),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const Icon(Icons.emoji_events,
                                    color: ThemeService.accentGold),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Plus apprécié',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => BookDetailScreen(
                                                bookId: mostLiked.id),
                                          ),
                                        ),
                                        child: Text(
                                          mostLiked.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: ThemeService.primaryBlue,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.thumb_up,
                                    color: ThemeService.primaryBlue),
                                const SizedBox(width: 4),
                                Text(
                                  '${mostLiked.likes}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: ThemeService.primaryBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      TextField(
                        decoration: const InputDecoration(
                          hintText: 'Rechercher dans le catalogue...',
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (v) => setState(() => _searchQuery = v),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Catalogue complet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: ThemeService.primaryBlue,
                            ),
                          ),
                          Text(
                            '${collectionList.length} livre(s)',
                            style: const TextStyle(
                                fontSize: 13, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final book = collectionList[index];
                    final bookColor = ThemeService.bookColors[
                        book.colorIndex % ThemeService.bookColors.length];

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: Container(
                          width: 44,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [bookColor, bookColor.withOpacity(0.6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Icon(Icons.auto_stories,
                                color: Colors.white.withOpacity(0.7), size: 24),
                          ),
                        ),
                        title: Text(
                          book.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${book.author} • ${book.category}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                book.isAvailable
                                    ? Icons.bookmark_remove
                                    : Icons.bookmark_add,
                                color: book.isAvailable
                                    ? ThemeService.warning
                                    : ThemeService.success,
                              ),
                              tooltip: book.isAvailable
                                  ? 'Marquer emprunté'
                                  : 'Marquer disponible',
                              onPressed: () =>
                                  library.toggleAvailability(book.id),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              tooltip: 'Supprimer',
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Confirmer'),
                                    content: Text(
                                        'Supprimer "${book.title}" ?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx),
                                        child: const Text('Annuler'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          library.deleteBook(book.id);
                                          Navigator.pop(ctx);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: const Text('Livre supprimé'),
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Text('Supprimer',
                                            style:
                                                TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: collectionList.length,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                sliver: SliverToBoxAdapter(
                  child: collectionList.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: Text(
                              'Aucun livre trouvé',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: ThemeService.accentGold,
            onPressed: () => _showAddBookBottomSheet(context, library),
            child: const Icon(Icons.add, color: ThemeService.primaryDark),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ThemeService.primaryBlue,
                ),
              ),
              Text(
                label,
                style: TextStyle(fontSize: 9, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
