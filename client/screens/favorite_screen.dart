import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'detail_screen.dart';

class FavoriteScreen extends StatefulWidget {
  @override
  _FavoriteScreenState createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  List<dynamic> _favorites = [];

  @override
  void initState() {
    super.initState();
    _fetchFavorites();
  }

  void _fetchFavorites() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await http.get(
      Uri.parse('http://localhost:5000/api/favorites/${auth.userId}'),
    );
    if (response.statusCode == 200) {
      setState(() => _favorites = json.decode(response.body));
    }
  }

  // 💔 REMOVE from favorites and refresh
  Future<void> _removeFavorite(int animalId) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    await http.delete(
      Uri.parse('http://localhost:5000/api/favorites/${auth.userId}/$animalId'),
    );

    // Remove from UI instantly
    setState(() {
      _favorites.removeWhere((item) => item['id'] == animalId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "My Favorites",
          style: TextStyle(color: Colors.tealAccent),
        ),
        centerTitle: true,
      ),

      body: _favorites.isEmpty
          ? const Center(
              child: Text(
                "No favorites yet 💔",
                style: TextStyle(color: Colors.white60, fontSize: 18),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _favorites.length,
              itemBuilder: (context, index) {
                final animal = _favorites[index];
                return _buildFavoriteCard(animal);
              },
            ),
    );
  }

  // ⭐ Neon Card UI
  Widget _buildFavoriteCard(dynamic animal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.tealAccent.withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            animal['image'],
            width: 60,
            height: 60,
            fit: BoxFit.cover,
          ),
        ),

        title: Text(
          animal['title'],
          style: const TextStyle(
            color: Colors.tealAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          animal['type'],
          style: const TextStyle(color: Colors.white60),
        ),

        // ❤️ Remove button
        trailing: IconButton(
          icon: const Icon(
            Icons.delete_forever,
            color: Colors.redAccent,
            size: 28,
          ),
          onPressed: () => _removeFavorite(animal['id']),
        ),

        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailScreen(animal: animal)),
        ),
      ),
    );
  }
}
