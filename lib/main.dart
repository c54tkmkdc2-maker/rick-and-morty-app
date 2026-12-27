import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rick and Morty',
      theme: ThemeData.dark(),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List chars = [];
  bool loading = true;
  String search = '';
  String statusFilter = 'All';

  @override
  void initState() {
    super.initState();
    fetchChars();
  }

  Future<void> fetchChars() async {
    setState(() => loading = true);
    final res = await http.get(Uri.parse('https://rickandmortyapi.com/api/character/?page=1'));
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      setState(() {
        chars = data['results'];
        loading = false;
      });
    }
  }

  List get filtered {
    return chars.where((c) {
      final matchName = c['name'].toString().toLowerCase().contains(search.toLowerCase());
      final matchStatus = statusFilter == 'All' || c['status'] == statusFilter;
      return matchName && matchStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rick and Morty - Variant 3')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(hintText: 'Search by name...', border: OutlineInputBorder(), prefixIcon: Icon(Icons.search)),
              onChanged: (v) => setState(() => search = v),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: ['All', 'Alive', 'Dead', 'unknown'].map((s) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(s),
                  selected: statusFilter == s,
                  onSelected: (_) => setState(() => statusFilter = s),
                ),
              );
            }).toList(),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final c = filtered[i];
                      return ListTile(
                        leading: CircleAvatar(backgroundImage: NetworkImage(c['image'])),
                        title: Text(c['name']),
                        subtitle: Text('${c['status']} - ${c['species']} - ${c['location']['name']}'),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(char: c))),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final dynamic char;
  const DetailPage({super.key, required this.char});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(char['name'])),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Image.network(char['image'])),
            const SizedBox(height: 16),
            Text('Name: ${char['name']}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text('Status: ${char['status']}'),
            Text('Species: ${char['species']}'),
            Text('Gender: ${char['gender']}'),
            Text('Origin: ${char['origin']['name']}'),
            Text('Location: ${char['location']['name']}'),
            Text('Episodes: ${char['episode'].length}'),
          ],
        ),
      ),
    );
  }
}
