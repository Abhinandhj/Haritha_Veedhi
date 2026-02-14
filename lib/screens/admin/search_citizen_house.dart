import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SearchCitizenHousePage extends StatefulWidget {
  const SearchCitizenHousePage({super.key});

  @override
  State<SearchCitizenHousePage> createState() => _SearchCitizenHousePageState();
}

class _SearchCitizenHousePageState extends State<SearchCitizenHousePage> {
  final TextEditingController _searchController = TextEditingController();
  List<QueryDocumentSnapshot> _searchResults = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  void _searchCitizen() async {
    String houseNumber = _searchController.text.trim();
    if (houseNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a house number")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('citizens')
          .where('houseNumber', isEqualTo: houseNumber)
          .get();

      setState(() {
        _searchResults = snapshot.docs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error searching: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Search by House Number"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: "Enter House Number",
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _searchCitizen,
                ),
              ),
              onSubmitted: (_) => _searchCitizen(),
            ),
            const SizedBox(height: 20),
            if (_isLoading)
              const CircularProgressIndicator()
            else if (_hasSearched && _searchResults.isEmpty)
              const Text("No citizen found with this house number.")
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final data =
                        _searchResults[index].data() as Map<String, dynamic>;
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.person, color: Colors.green),
                        title: Text(data['name'] ?? "No Name"),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Phone: ${data['phone'] ?? "N/A"}"),
                            Text("Ward: ${data['ward'] ?? "N/A"}"),
                            Text("House No: ${data['houseNumber'] ?? "N/A"}"),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
