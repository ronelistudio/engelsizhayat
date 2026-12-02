import '../data/turkce.dart';
import '../models/mekan.dart';

typedef AramaSonucu = ({String kategori, Mekan mekan});

/// Bir ilin bütün hizmetlerinde arar. Yazılan her kelime ad, tür, adres veya
/// ilçede geçmelidir. Önce adı eşleşenler, eşitlikte erişilebilir olanlar gelir.
List<AramaSonucu> tumundeAra(Map<String, List<Mekan>> veri, String sorgu) {
  final q = aramaMetni(sorgu.trim());
  final kelimeler = q.split(RegExp(r'\s+')).where((k) => k.isNotEmpty).toList();
  if (kelimeler.isEmpty) return const [];
  final gruplar = List.generate(8, (_) => <AramaSonucu>[]);
  for (final MapEntry(:key, :value) in veri.entries) {
    for (final m in value) {
      if (!kelimeler.every(m.arama.contains)) continue;
      final ad = aramaMetni(m.ad);
      final puan = ad == q
          ? 0
          : ad.startsWith(q)
              ? 1
              : kelimeler.every(ad.contains)
                  ? 2
                  : 3;
      gruplar[puan * 2 + (m.erisilebilir ? 0 : 1)]
          .add((kategori: key, mekan: m));
    }
  }
  return [for (final g in gruplar) ...g];
}
