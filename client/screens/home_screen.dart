import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> _animals = [];
  List<dynamic> _filteredAnimals = [];
  final _searchController = TextEditingController();

  List<int> _favoriteAnimalIds = [];

  @override
  void initState() {
    super.initState();
    _fetchAnimals();
    _searchController.addListener(_filterAnimals);
  }

  void _fetchAnimals() async {
    final response = await http.get(Uri.parse('http://localhost:5000/api'));
    if (response.statusCode == 200) {
      setState(() {
        _animals = json.decode(response.body);
        _filteredAnimals = _animals;
      });
    }
  }

  void _filterAnimals() {
    setState(() {
      _filteredAnimals = _animals
          .where(
            (animal) => animal['title'].toLowerCase().contains(
              _searchController.text.toLowerCase(),
            ),
          )
          .toList();
    });
  }

  void _toggleFavorite(int animalId) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    setState(() {
      if (_favoriteAnimalIds.contains(animalId)) {
        _favoriteAnimalIds.remove(animalId);
      } else {
        _favoriteAnimalIds.add(animalId);
      }
    });

    await http.post(
      Uri.parse('http://localhost:5000/api/favorites'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'userId': auth.userId, 'animalId': animalId}),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0D0D0D),
      child: Column(
        children: [
          const SizedBox(height: 40),
          _buildSearchBar(),
          const SizedBox(height: 10),
          Expanded(child: _buildAnimalList()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white.withOpacity(0.07),
          labelText: 'Search',
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIcon: const Icon(Icons.search, color: Colors.white70),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildAnimalList() {
    return ListView.builder(
      itemCount: _filteredAnimals.length >= 4 ? 4 : _filteredAnimals.length,
      itemBuilder: (context, index) {
        final animal = _filteredAnimals[index];
        final isLeft = index % 2 == 0;
        return _buildAnimalBlock(animal, isLeft);
      },
    );
  }

  Widget _buildAnimalBlock(dynamic animal, bool isLeft) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.tealAccent.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(children: isLeft ? _leftLayout(animal) : _rightLayout(animal)),
    );
  }

  List<Widget> _leftLayout(animal) => [
    _animalInfo(animal),
    const SizedBox(width: 8),
    _animalImage(animal),
  ];

  List<Widget> _rightLayout(animal) => [
    _animalImage(animal),
    const SizedBox(width: 8),
    _animalInfo(animal),
  ];

  Widget _animalImage(animal) {
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(animal['image'], height: 160, fit: BoxFit.cover),
      ),
    );
  }

  Widget _animalInfo(animal) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            animal['title'],
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.tealAccent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Type: ${animal['type']}',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            animal['description'],
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  _favoriteAnimalIds.contains(animal['id'])
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: _favoriteAnimalIds.contains(animal['id'])
                      ? Colors.redAccent
                      : Colors.white70,
                  size: 26,
                ),
                onPressed: () => _toggleFavorite(animal['id']),
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.tealAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailScreen(animal: animal),
                  ),
                ),
                child: const Text('Read More'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
