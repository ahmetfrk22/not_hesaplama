import 'package:flutter/material.dart';

void main() => runApp(const UniversiteNotAsistaniApp());

class UniversiteNotAsistaniApp extends StatelessWidget {
  const UniversiteNotAsistaniApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Not Asistanım',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          primary: Colors.teal.shade700,
          secondary: Colors.orangeAccent,
        ),
        // 1. HATA ÇÖZÜMÜ: CardTheme kelimesi CardThemeData olarak değiştirildi
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      home: const HesaplamaEkrani(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GradeItem {
  String name;
  double weight;
  double? score;

  GradeItem({required this.name, required this.weight, this.score});
}

class HesaplamaEkrani extends StatefulWidget {
  const HesaplamaEkrani({super.key});
  @override
  State<HesaplamaEkrani> createState() => _HesaplamaEkraniState();
}

class _HesaplamaEkraniState extends State<HesaplamaEkrani> {
  List<GradeItem> items = [
    GradeItem(name: "Vize", weight: 40),
    GradeItem(name: "Final", weight: 60),
  ];

  final Map<String, double> harfNotlari = {
    "AA": 90, "BA": 85, "BB": 80, "CB": 75,
    "CC": 65, "DC": 60, "DD": 55, "FF": 0
  };

  void _eksikNotIhtiyaciHesapla() {
    double toplamEtki = 0;
    double mevcutPuan = 0;
    GradeItem? eksikItem;
    int eksikSayisi = 0;

    for (var item in items) {
      toplamEtki += item.weight;
      if (item.score != null) {
        mevcutPuan += (item.score! * item.weight / 100);
      } else {
        eksikItem = item;
        eksikSayisi++;
      }
    }

    if (toplamEtki != 100) {
      _hataGoster("Yüzdelerin toplamı tam olarak 100 olmalı! (Şu an: $toplamEtki)");
      return;
    }
    if (eksikSayisi != 1 || eksikItem == null) {
      _hataGoster("Bu hesap için sadece BİR notu boş bırakmalısın (Örn: Finali boş bırak).");
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                // 2. HATA ÇÖZÜMÜ: EdgeInsets.bottom yerine EdgeInsets.only(bottom: 15) kullanıldı
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),
              Text("${eksikItem!.name} Sınav Hedeflerin", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal.shade900)),
              const SizedBox(height: 15),

              ...harfNotlari.entries.where((e) => e.key != "FF").map((entry) {
                double gereken = (entry.value - mevcutPuan) / (eksikItem!.weight / 100);

                String mesaj;
                Color renk = Colors.black87;
                if (gereken > 100) {
                  mesaj = "Bu harf notu imkansız";
                  renk = Colors.red.shade700;
                } else if (gereken <= 0) {
                  mesaj = "Finalden not gerekmiyor";
                  renk = Colors.green.shade700;
                } else {
                  mesaj = "Gereken: ${gereken.toStringAsFixed(2)}";
                }

                return Card(
                  color: (gereken > 100) ? Colors.red.shade50 : ((gereken <= 0) ? Colors.green.shade50 : Colors.white),
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.teal.shade100,
                      child: Text(entry.key, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal.shade900)),
                    ),
                    title: Text("Alt Sınır: ${entry.value}"),
                    trailing: Text(mesaj, style: TextStyle(fontWeight: FontWeight.bold, color: renk, fontSize: 16)),
                  ),
                );
              }),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _ortalamaVeHarfHesapla() {
    double toplamEtki = 0;
    double toplamPuan = 0;

    for (var item in items) {
      toplamEtki += item.weight;
      if (item.score == null) {
        _hataGoster("Ortalama için '${item.name}' notunu da girmelisin.");
        return;
      }
      toplamPuan += (item.score! * item.weight / 100);
    }

    if (toplamEtki != 100) {
      _hataGoster("Yüzdelerin toplamı tam olarak 100 olmalı! (Şu an: $toplamEtki)");
      return;
    }

    String alinanHarf = "FF";
    for (var entry in harfNotlari.entries) {
      if (toplamPuan >= entry.value) {
        alinanHarf = entry.key;
        break;
      }
    }

    bool kaldiMi = alinanHarf == "FF";

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(kaldiMi ? "Maalesef Kaldın" : "Tebrikler, Dönem Sonucun!", textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(toplamPuan.toStringAsFixed(2), style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold, color: Colors.teal)),
            const Text("Ortalama", style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: kaldiMi ? Colors.red.shade50 : Colors.green.shade50,
                  shape: BoxShape.circle,
                  border: Border.all(color: kaldiMi ? Colors.red : Colors.green, width: 3)
              ),
              child: Text(alinanHarf, style: TextStyle(fontSize: 40, color: kaldiMi ? Colors.red : Colors.green, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        actions: [Center(child: TextButton(onPressed: () => Navigator.pop(c), child: const Text("Kapat", style: TextStyle(fontSize: 16))))],
      ),
    );
  }

  void _hataGoster(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Not Asistanım"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.black87),
            tooltip: "Yeni Sınav/Ödev Ekle",
            onPressed: () => setState(() => items.add(GradeItem(name: "Yeni Kalem", weight: 0))),
          )
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF008080),
              Color(0xFFFFE0B2),
            ],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 100),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              initialValue: items[index].name,
                              decoration: const InputDecoration(labelText: "Sınav Adı", hintText: "Örn: Vize 1", border: InputBorder.none),
                              onChanged: (v) => items[index].name = v,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              initialValue: items[index].weight > 0 ? items[index].weight.toString() : "",
                              decoration: const InputDecoration(labelText: "Etki %", border: InputBorder.none),
                              keyboardType: TextInputType.number,
                              onChanged: (v) => items[index].weight = double.tryParse(v) ?? 0,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              decoration: const InputDecoration(labelText: "Notun", hintText: "Boş = Hedef", border: InputBorder.none),
                              keyboardType: TextInputType.number,
                              onChanged: (v) {
                                if (v.isEmpty) {
                                  items[index].score = null;
                                } else {
                                  items[index].score = double.tryParse(v);
                                }
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_sweep_outlined, color: Colors.red),
                            onPressed: () => setState(() => items.removeAt(index)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 15, offset: const Offset(0, -5))],
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _eksikNotIhtiyaciHesapla,
                      icon: const Icon(Icons.psychology_alt),
                      label: const Text("Finalden Kaç Almalıyım?"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal.shade50,
                        foregroundColor: Colors.teal.shade900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _ortalamaVeHarfHesapla,
                      icon: const Icon(Icons.workspace_premium),
                      label: const Text("Dönem Sonucumu Göster"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal.shade700,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}