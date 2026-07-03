import 'package:flutter/material.dart';
import '../services/library_service.dart';
import '../widgets/book_card.dart';
import '../services/theme_service.dart';

class BooksScreen extends StatefulWidget {
  final bool isInNavigation;

  const BooksScreen({Key? key, this.isInNavigation = false}) : super(key: key);

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'Tous';
  String _searchQuery = '';
  bool _isGridView = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = LibraryService();

    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final categories = ['Tous', ...library.categories];

        final filteredList = library.books.where((book) {
          final matchesCat = _selectedCategory == 'Tous' ||
              book.category == _selectedCategory;
          final q = _searchQuery.toLowerCase();
          final matchesSearch = q.isEmpty ||
              book.title.toLowerCase().contains(q) ||
              book.author.toLowerCase().contains(q);
          return matchesCat && matchesSearch;
        }).toList();

        return Scaffold(
          appBar: widget.isInNavigation
              ? null
              : AppBar(
                  title: const Text('Catalogue des Ouvrages'),
                ),
          body: Column(
            children: [
              if (!widget.isInNavigation)
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 60, 16, 12),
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
                  child: const Text(
                    'Catalogue des Ouvrages',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Rechercher par titre ou auteur...',
                    prefixIcon: const Icon(Icons.search,
                        color: ThemeService.primaryBlue),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 36,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: categories.length,
                          itemBuilder: (context, index) {
                            final cat = categories[index];
                            final isSelected = _selectedCategory == cat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(cat,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.black87,
                                      fontSize: 12,
                                    )),
                                selected: isSelected,
                                selectedColor: ThemeService.primaryBlue,
                                backgroundColor: Colors.grey[100],
                                onSelected: (_) =>
                                    setState(() => _selectedCategory = cat),
                                side: BorderSide.none,
                                visualDensity: VisualDensity.compact,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: Icon(
                          _isGridView ? Icons.list : Icons.grid_view,
                          color: ThemeService.primaryBlue,
                          size: 20,
                        ),
                        onPressed: () =>
                            setState(() => _isGridView = !_isGridView),
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filteredList.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.search_off, size: 64, color: Colors.grey),
                            SizedBox(height: 12),
                            Text(
                              'Aucun livre trouvé',
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : _isGridView
                        ? GridView.builder(
                            padding: const EdgeInsets.all(12),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.72,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: filteredList.length,
                            itemBuilder: (context, index) {
                              return BookCard(
                                book: filteredList[index],
                                compact: true,
                              );
                            },
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            itemCount: filteredList.length,
                            itemBuilder: (context, index) {
                              return BookCard(
                                book: filteredList[index],
                                compact: false,
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}
