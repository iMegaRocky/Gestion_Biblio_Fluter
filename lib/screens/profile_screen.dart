import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/library_service.dart';
import '../services/theme_service.dart';
import 'book_detail_screen.dart';

class ProfileScreen extends StatefulWidget {
  final bool isInNavigation;

  const ProfileScreen({Key? key, this.isInNavigation = false}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  bool _isEditingName = false;
  final _nameController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _nameController.text = AuthService().currentUser?.name ?? '';
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final library = LibraryService();

    return ListenableBuilder(
      listenable: Listenable.merge([auth, library]),
      builder: (context, _) {
        final profile = auth.currentUser;
        if (profile == null) {
          return const Scaffold(body: Center(child: Text('Non connecté')));
        }

        final userHistory = library.history;
        final favBooks = library.favoriteBooks;
        final borrowedBooks = library.borrowedBooks;

        return Scaffold(
          appBar: !widget.isInNavigation
              ? AppBar(
                  title: const Text('Mon Profil'),
                  actions: [
                    Consumer<ThemeService>(
                      builder: (context, themeService, _) {
                        return IconButton(
                          icon: Icon(themeService.isDark
                              ? Icons.light_mode
                              : Icons.dark_mode),
                          onPressed: () => themeService.toggleTheme(),
                        );
                      },
                    ),
                  ],
                )
              : null,
          body: Column(
            children: [
              Container(
                padding: EdgeInsets.fromLTRB(20, widget.isInNavigation ? 40 : 20, 20, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      ThemeService.primaryDark,
                      ThemeService.primaryBlue,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: ThemeService.accentGold,
                      child: Text(
                        profile.name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: ThemeService.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _isEditingName
                              ? Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _nameController,
                                        style:
                                            const TextStyle(color: Colors.white),
                                        decoration: const InputDecoration(
                                          hintText: 'Nouveau nom',
                                          hintStyle:
                                              TextStyle(color: Colors.white60),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.check,
                                          color: Colors.greenAccent),
                                      onPressed: () {
                                        auth.updateProfileName(
                                            _nameController.text.trim());
                                        setState(
                                            () => _isEditingName = false);
                                      },
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Text(
                                      profile.name,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () =>
                                          setState(() => _isEditingName = true),
                                      child: const Icon(
                                        Icons.edit,
                                        size: 16,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                          const SizedBox(height: 4),
                          Text(
                            profile.email,
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: ThemeService.accentGold.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              profile.role.toUpperCase(),
                              style: const TextStyle(
                                color: ThemeService.accentGold,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.isInNavigation)
                      Consumer<ThemeService>(
                        builder: (context, themeService, _) {
                          return IconButton(
                            icon: Icon(
                              themeService.isDark
                                  ? Icons.light_mode
                                  : Icons.dark_mode,
                              color: Colors.white70,
                            ),
                            onPressed: () => themeService.toggleTheme(),
                          );
                        },
                      ),
                  ],
                ),
              ),
              TabBar(
                controller: _tabController,
                labelColor: ThemeService.primaryBlue,
                unselectedLabelColor: Colors.grey,
                indicatorColor: ThemeService.primaryBlue,
                tabs: [
                  Tab(
                    icon: const Icon(Icons.history, size: 18),
                    text: 'Historique (${userHistory.length})',
                  ),
                  Tab(
                    icon: const Icon(Icons.favorite, size: 18),
                    text: 'Favoris (${favBooks.length})',
                  ),
                  Tab(
                    icon: const Icon(Icons.bookmark, size: 18),
                    text: 'Emprunts (${borrowedBooks.length})',
                  ),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildHistoryTab(userHistory, library),
                    _buildFavoritesTab(favBooks, library),
                    _buildBorrowedTab(borrowedBooks, library),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistoryTab(List<dynamic> history, LibraryService library) {
    if (history.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('Aucune activité', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final h = history[index];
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
        return Dismissible(
          key: Key('${h.bookId}_${h.date}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) {
            library.removeHistoryItem(h);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Élément supprimé')),
            );
          },
          child: Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              dense: true,
              leading: CircleAvatar(
                backgroundColor: iconColor.withOpacity(0.1),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              title: Text(h.title,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${h.author} • ${h.date}'),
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
          ),
        );
      },
    );
  }

  Widget _buildFavoritesTab(List<dynamic> favBooks, LibraryService library) {
    if (favBooks.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('Aucun favori', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: favBooks.length,
      itemBuilder: (context, index) {
        final book = favBooks[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: ThemeService.primaryBlue.withOpacity(0.1),
              child: const Icon(Icons.book, color: ThemeService.primaryBlue),
            ),
            title: Text(book.title,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(book.author),
            trailing: IconButton(
              icon: const Icon(Icons.favorite, color: Colors.red),
              onPressed: () => library.toggleFavorite(book.id),
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BookDetailScreen(bookId: book.id),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBorrowedTab(List<dynamic> borrowedBooks, LibraryService library) {
    if (borrowedBooks.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_border, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('Aucun emprunt en cours',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: borrowedBooks.length,
      itemBuilder: (context, index) {
        final book = borrowedBooks[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.orange.withOpacity(0.1),
              child: const Icon(Icons.bookmark, color: Colors.orange),
            ),
            title: Text(book.title,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(book.author),
            trailing: ElevatedButton.icon(
              icon: const Icon(Icons.bookmark_remove, size: 16),
              label: const Text('Retourner', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: ThemeService.success,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: Size.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                library.returnBook(book.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Livre retourné avec succès !'),
                    backgroundColor: ThemeService.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
