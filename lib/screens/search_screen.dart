import 'package:flutter/material.dart';
import '../models/hairdresser.dart';
import '../data/mock_data.dart';
import '../widgets/salon_card.dart';
import 'detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Hairdresser> _filteredSalons = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _filteredSalons = MockData.getHairdressers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    setState(() {
      _isSearching = query.isNotEmpty;
      if (query.isEmpty) {
        _filteredSalons = MockData.getHairdressers();
      } else {
        _filteredSalons = MockData.getHairdressers()
            .where((salon) =>
                salon.name.toLowerCase().contains(query.toLowerCase()) ||
                salon.district.toLowerCase().contains(query.toLowerCase()) ||
                salon.location.toLowerCase().contains(query.toLowerCase()) ||
                salon.category.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: _searchController,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Salon, hizmet veya kategori ara...',
              prefixIcon: Icon(Icons.search),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: _performSearch,
          ),
        ),
      ),
      body: _isSearching && _filteredSalons.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Sonuç bulunamadı',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: _filteredSalons.length,
              itemBuilder: (context, index) {
                return SalonCard(
                  salon: _filteredSalons[index],
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(
                          salon: _filteredSalons[index],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}


