import 'package:material_ui/material_ui.dart';

import '../data/haklar.dart';
import '../data/turkce.dart';
import 'ortak.dart';

const _renk = Color(0xFF1565C0);

const _ikonlar = {
  'İlk adım': Icons.badge_outlined,
  'Maddi destek': Icons.payments_outlined,
  'Ulaşım': Icons.directions_bus_outlined,
  'Vergi': Icons.receipt_long_outlined,
  'İş': Icons.work_outline,
  'Eğitim': Icons.school_outlined,
  'Bakım': Icons.volunteer_activism_outlined,
  'Yaşam': Icons.home_outlined,
};

/// Engelli hakları rehberi: arama, konu filtresi, sesli okuma ve kaynak.
class HaklarEkrani extends StatefulWidget {
  const HaklarEkrani({super.key});

  @override
  State<HaklarEkrani> createState() => _HaklarEkraniState();
}

class _HaklarEkraniState extends State<HaklarEkrani> {
  String _arama = '';
  String? _grup; // null = Tümü

  @override
  Widget build(BuildContext context) {
    final q = aramaMetni(_arama);
    final liste = haklar
        .where((h) =>
            (_grup == null || h.grup == _grup) &&
            (q.isEmpty || h.arama.contains(q)))
        .toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      appBar: AppBar(
        title: const Text('Haklarım'),
        backgroundColor: _renk,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 160),
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Ör. araç, emeklilik, uçak...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (s) => setState(() => _arama = s.trim()),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final g in [null, ...hakGruplari])
                    ChoiceChip(
                      label: Text(g ?? 'Tümü'),
                      selected: _grup == g,
                      showCheckmark: false,
                      selectedColor: _renk,
                      labelStyle: TextStyle(
                          color: _grup == g ? Colors.white : _renk,
                          fontWeight: FontWeight.w600),
                      onSelected: (_) => setState(() => _grup = g),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              if (liste.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('Sonuç bulunamadı. Farklı bir kelime deneyin.',
                      textAlign: TextAlign.center),
                ),
              for (final h in liste)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    leading: CircleAvatar(
                      backgroundColor: _renk.withValues(alpha: 0.1),
                      child: Icon(_ikonlar[h.grup], color: _renk),
                    ),
                    title: Text(h.baslik,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(h.ozet),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => HakDetayEkrani(h))),
                  ),
                ),
              const _Uyari(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Uyari extends StatelessWidget {
  const _Uyari();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          'Aile ve Sosyal Hizmetler Bakanlığının sayfalarından özetlenmiştir '
          '(son kontrol: $haklarTarihi). Koşullar değişebilir; başvurmadan önce '
          'ilgili kuruma veya Alo 183\'e sorun.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
        ),
      );
}

/// Tek bir hakkın koşulları ve başvuru yeri.
class HakDetayEkrani extends StatelessWidget {
  final Hak hak;

  const HakDetayEkrani(this.hak, {super.key});

  @override
  Widget build(BuildContext context) {
    final h = hak;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      appBar: AppBar(
        title: Text(h.grup),
        backgroundColor: _renk,
        foregroundColor: Colors.white,
        actions: [
          SesDugmesi(h.metin, renk: Colors.white),
          Builder(
            builder: (c) => IconButton(
              tooltip: 'Paylaş',
              icon: const Icon(Icons.share),
              onPressed: () => paylas(c, '${h.metin}\nKaynak: ${h.kaynak}'),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 160),
            children: [
              Text(h.baslik,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(h.ozet, style: const TextStyle(fontSize: 17, height: 1.45)),
              _baslik('Koşullar'),
              for (final k in h.kosullar)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle_outline,
                          color: _renk, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(k,
                            style: const TextStyle(fontSize: 16, height: 1.4)),
                      ),
                    ],
                  ),
                ),
              _baslik('Nereye başvurulur?'),
              Text(h.basvuru,
                  style: const TextStyle(fontSize: 16, height: 1.4)),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () => baglantiAc(context, Uri.parse(h.kaynak)),
                style: FilledButton.styleFrom(
                  backgroundColor: _renk,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Resmî kaynağı aç'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => baglantiAc(context, telefonUri('183')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _renk,
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.call),
                label: const Text('Alo 183\'e sor'),
              ),
              const _Uyari(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _baslik(String s) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 10),
        child: Semantics(
          header: true,
          child: Text(s,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      );
}
