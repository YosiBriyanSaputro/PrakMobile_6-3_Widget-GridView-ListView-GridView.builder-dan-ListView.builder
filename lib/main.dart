import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: true,
      title: 'Demo GridView.builder',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Demo GridView.builder'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<dynamic> dataBerita = [];
  bool loading = true;
  String? errorText;

  @override
  void initState() {
    super.initState();
    _ambilData();
  }

  Future<void> _ambilData() async {
    setState(() {
      loading = true;
      errorText = null;
    });
    try {
      final res = await http.get(
        Uri.parse('https://jakpost.vercel.app/api/category/business/tech'),
      );
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          dataBerita = (json['posts'] as List).cast<dynamic>();
          loading = false;
        });
      } else {
        throw Exception('Status: ${res.statusCode}');
      }
    } catch (e) {
      setState(() {
        loading = false;
        errorText = 'Gagal memuat data: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Builder(
          builder: (_) {
            if (loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (errorText != null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(errorText!, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: _ambilData,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              );
            }

            // ===============  DI SINI KITA PAKAI LISTVIEW.BUILDER  ===============
            return ListView.builder(
              itemCount: dataBerita.length,
              itemBuilder: (context, index) {
                final item = dataBerita[index] as Map<String, dynamic>;
                final title = (item['title'] ?? 'Tidak ada judul').toString();
                // beberapa field tanggal di API bisa bernama pubDate/published_at/date
                final published = (item['pubDate'] ??
                        item['published_at'] ??
                        item['date'] ??
                        'Tidak ada data')
                    .toString();
                final imageUrl = (item['image'] ??
                        'https://cdn.pixabay.com/photo/2018/03/17/20/51/white-buildings-3235135__340.jpg')
                    .toString();

                return Padding(
                  padding: const EdgeInsets.all(8),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color:
                            Theme.of(context).colorScheme.inversePrimary,
                        width: 1,
                      ),
                    ),
                    padding:
                        const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      title: Text(
                        title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        published,
                        maxLines: 1,
                        style: const TextStyle(fontSize: 16),
                      ),
                      leading: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        width: 100,
                        errorBuilder: (c, e, s) => const SizedBox(
                          width: 100,
                          child: Icon(Icons.broken_image),
                        ),
                      ),
                      onTap: () {
                        // opsional: aksi ketika item diklik
                        // final link = item['link']?.toString() ?? '';
                      },
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
