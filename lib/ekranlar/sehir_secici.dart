import 'package:material_ui/material_ui.dart';

import '../data/sehirler.dart';
import '../data/turkce.dart';
import '../servisler/sehir_servisi.dart';

/// Seçili şehri gösteren, dokununca şehir seçtiren kart.
class SehirKarti extends StatelessWidget {
  const SehirKarti({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: SehirServisi.secili,
      builder: (context, kod, _) => Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.teal.shade100),
        ),
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFE0F2F1),
            child: Icon(Icons.location_on, color: Color(0xFF00695C)),
          ),
          title: Text(
            sehirAdi(kod),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: const Text('Hizmetler bu şehre göre listelenir'),
          trailing: const Text(
            'Değiştir',
            style: TextStyle(
                color: Color(0xFF00695C), fontWeight: FontWeight.bold),
          ),
          onTap: () => sehirSec(context),
        ),
      ),
    );
  }
}

/// Aranabilir il listesi gösterir; seçilen ili kaydeder.
Future<void> sehirSec(BuildContext context) async {
  final kod = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _SehirListesi(),
  );
  if (kod != null) await SehirServisi.sec(kod);
}

class _SehirListesi extends StatefulWidget {
  const _SehirListesi();

  @override
  State<_SehirListesi> createState() => _SehirListesiState();
}

class _SehirListesiState extends State<_SehirListesi> {
  String _arama = '';

  @override
  Widget build(BuildContext context) {
    final q = aramaMetni(_arama);
    final liste = sehirler
        .where((s) =>
            q.isEmpty || aramaMetni(s.ad).contains(q) || s.kod == q)
        .toList()
      ..sort((a, b) => aramaMetni(a.ad).compareTo(aramaMetni(b.ad)));
    final secili = SehirServisi.secili.value;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.8,
      child: Column(
        children: [
          const Text('Şehrinizi seçin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: false,
              decoration: InputDecoration(
                hintText: 'İl adı veya plaka kodu ara...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onChanged: (d) => setState(() => _arama = d.trim()),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: liste.length,
              itemBuilder: (context, i) {
                final s = liste[i];
                final sec = s.kod == secili;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        sec ? const Color(0xFF00695C) : const Color(0xFFE0F2F1),
                    child: Text(s.kod,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: sec ? Colors.white : const Color(0xFF00695C))),
                  ),
                  title: Text(s.ad,
                      style: TextStyle(
                          fontWeight: sec ? FontWeight.bold : FontWeight.normal)),
                  trailing: sec
                      ? const Icon(Icons.check_circle, color: Color(0xFF00695C))
                      : null,
                  selected: sec,
                  onTap: () => Navigator.pop(context, s.kod),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
