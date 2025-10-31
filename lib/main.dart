import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personel Takip',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      home: const PersonelPage(),
    );
  }
}

class Personel {
  int id;
  String isim;
  String departman;
  String girisSaati;
  String cikisSaati;

  Personel({
    required this.id,
    required this.isim,
    required this.departman,
    required this.girisSaati,
    required this.cikisSaati,
  });

  factory Personel.fromJson(Map<String, dynamic> json) {
    return Personel(
      id: json['id'],
      isim: json['isim'],
      departman: json['departman'],
      girisSaati: json['girisSaati'] ?? '',
      cikisSaati: json['cikisSaati'] ?? '',
    );
  }
}

class PersonelPage extends StatefulWidget {
  const PersonelPage({super.key});

  @override
  State<PersonelPage> createState() => _PersonelPageState();
}

class _PersonelPageState extends State<PersonelPage> {
  final String baseUrl = "https://backend-79tk.onrender.com/personeller";

  List<Personel> personeller = [];
  final TextEditingController isimController = TextEditingController();
  final TextEditingController departmanController = TextEditingController();

  final TextEditingController modalIsimController = TextEditingController();
  final TextEditingController modalDepartmanController = TextEditingController();

  Personel? selectedPersonel;

  @override
  void initState() {
    super.initState();
    fetchPersoneller();
  }
// ✅ SnackBar mesaj fonksiyonu
void showMessage(String message, [Color color = Colors.green]) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: color,
      duration: const Duration(seconds: 2),
    ),
  );
}
  Future<void> fetchPersoneller() async {
    try {
      final res = await http.get(Uri.parse(baseUrl));
      if (res.statusCode == 200) {
        final List data = json.decode(res.body);
        setState(() {
          personeller = data.map((e) => Personel.fromJson(e)).toList();
        });
      }
    } catch (e) {
      debugPrint("Hata: $e");
    }
  }

  Future<void> addPersonel() async {
    if (isimController.text.isEmpty || departmanController.text.isEmpty) return;

    final yeniPersonel = {
      'isim': isimController.text.trim(),
      'departman': departmanController.text.trim(),
      'girisSaati': TimeOfDay.now().format(context),
      'cikisSaati': '',
    };

    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(yeniPersonel),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      fetchPersoneller();
      isimController.clear();
      departmanController.clear();
      showMessage("Personel başarıyla eklendi ✅");
    }
    else {
  showMessage("Personel eklenemedi ❌", Colors.red);
    }
  }

  Future<void> updatePersonel(Personel p) async {
    final updatedData = {
      'isim': modalIsimController.text.trim(),
      'departman': modalDepartmanController.text.trim(),
    };

    final res = await http.put(
      Uri.parse('$baseUrl/${p.id}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(updatedData),
    );

    if (res.statusCode == 200) {
      fetchPersoneller();
      // ignore: use_build_context_synchronously
      Navigator.pop(context);
       showMessage("Personel güncellendi ✅");
    }
     else {
  showMessage("Güncelleme başarısız ❌", Colors.red);
}
  }
  Future<void> setCikisSaati(Personel p) async {
    final updatedData = {
      'cikisSaati': TimeOfDay.now().format(context),
    };

    final res = await http.put(
      Uri.parse('$baseUrl/${p.id}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(updatedData),
    );

    if (res.statusCode == 200) { fetchPersoneller();
     showMessage("Çıkış saati güncellendi ✅");
} else {
  showMessage("Çıkış saati güncellenemedi ❌", Colors.red);
     }
  }

  Future<void> deletePersonel(Personel p) async {
    final res = await http.delete(Uri.parse('$baseUrl/${p.id}'));
   if (res.statusCode == 200) {
      fetchPersoneller();
      showMessage("Personel silindi ✅");
    } else {
      showMessage("Silme işlemi başarısız ❌", Colors.red);
    }
  }

  void showUpdateModal(Personel p) {
    modalIsimController.text = p.isim;
    modalDepartmanController.text = p.departman;
    selectedPersonel = p;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Güncelle', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: modalIsimController,
              decoration: const InputDecoration(labelText: 'Yeni İsim'),
              style: const TextStyle(fontSize: 14),
            ),
            TextField(
              controller: modalDepartmanController,
              decoration: const InputDecoration(labelText: 'Yeni Departman'),
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
          ElevatedButton(onPressed: () => updatePersonel(selectedPersonel!), child: const Text('Kaydet')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('👷 Personel Takip'),
        backgroundColor: Colors.blue.shade800,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            SizedBox(
              height: 40,
              child: TextField(
                controller: isimController,
                decoration: InputDecoration(
                  labelText: 'İsim',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  fillColor: Colors.blue.shade50,
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
                style: const TextStyle(fontSize: 14),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: TextField(
                controller: departmanController,
                decoration: InputDecoration(
                  labelText: 'Departman',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  fillColor: Colors.blue.shade50,
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
                style: const TextStyle(fontSize: 14),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 36,
              child: ElevatedButton(
                onPressed: addPersonel,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  minimumSize: const Size(double.infinity, 36),
                ),
                child: const Text('Ekle'),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: personeller.length,
                      itemBuilder: (context, index) {
                        final p = personeller[index];
                        return Card(
                          color: Colors.blue.shade50,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          child: ListTile(
                            title: Text(p.isim, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(
                              '${p.departman} | Giriş: ${p.girisSaati} | Çıkış: ${p.cikisSaati.isEmpty ? "-" : p.cikisSaati}',
                              style: const TextStyle(fontSize: 13),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 20), onPressed: () => showUpdateModal(p)),
                                IconButton(icon: const Icon(Icons.exit_to_app, color: Colors.orange, size: 20), onPressed: () => setCikisSaati(p)),
                                IconButton(icon: const Icon(Icons.delete, color: Colors.red, size: 20), onPressed: () => deletePersonel(p)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Footer
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    color: Colors.transparent,
                    child: const Text(
                      '@2025 Aytaç Çamurlu || Web API ile Masaüstü/Web/Mobil Uygulama Entegrasyonu',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
