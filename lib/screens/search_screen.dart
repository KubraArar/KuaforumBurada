import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../main.dart';
import 'dart:convert';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final allHairdressers = state.allHairdressers;
    final filteredList = allHairdressers.where((h) {
      final nameLower = h.name.toLowerCase();
      final locationLower = h.location.toLowerCase();
      final districtLower = h.district.toLowerCase();
      final queryLower = _query.toLowerCase();
      return nameLower.contains(queryLower) ||
          locationLower.contains(queryLower) ||
          districtLower.contains(queryLower);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Arama'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Kuaför, ilçe veya semt ara...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (val) {
                setState(() {
                  _query = val;
                });
              },
            ),
          ),
          Expanded(
            child: filteredList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          _query.isEmpty
                              ? 'Aramaya başlayın'
                              : 'Sonuç bulunamadı',
                          style:
                              const TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final hairdresser = filteredList[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: hairdresser.imageUrl.startsWith('http')
                                ? Image.network(
                                    hairdresser.imageUrl,
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                        color: Colors.grey,
                                        width: 50,
                                        height: 50),
                                  )
                                : Image.memory(
                                    base64Decode(hairdresser.imageUrl),
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                        color: Colors.grey,
                                        width: 50,
                                        height: 50),
                                  ),
                          ),
                          title: Text(hairdresser.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              '${hairdresser.district}, ${hairdresser.location}'),
                          trailing: const Icon(Icons.arrow_forward_ios,
                              size: 16, color: Colors.grey),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HairdresserDetailScreen(
                                    hairdresser: hairdresser),
                              ),
                            );
                          },
                        ),
                      ).animate().fadeIn(delay: (50 * index).ms).slideX();
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
