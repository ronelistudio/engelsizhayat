import 'package:material_ui/material_ui.dart';

import '../models/mekan.dart';
import '../servisler/favori_servisi.dart';
import '../servisler/not_servisi.dart';
import 'mekan_liste_ekrani.dart' show erisimBilgisi;
import 'ortak.dart';

/// Yer sayfasındaki "Benim notum" kartı.
class NotKarti extends StatelessWidget {
  final Favori yer;
  final Color renk;

  const NotKarti({super.key, required this.yer, required this.renk});

  void _ac(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _NotFormu(yer),
      );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<List<YerNotu>>(
        valueListenable: NotServisi.liste,
        builder: (context, _, _) {
          final n = NotServisi.bul(yer.mekan.id);
          final e = n == null ? null : erisimBilgisi(n.erisim);
          return Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: Icon(e?.ikon ?? Icons.edit_note, color: e?.renk ?? renk),
              title: Text(n == null ? 'Buraya gittiniz mi?' : 'Benim notum'),
              subtitle: Text(n == null
                  ? 'Erişim durumunu kendinize not edin. Yalnızca bu cihazda saklanır.'
                  : [
                      if (n.erisim != Erisim.bilinmiyor) e!.metin,
                      if (n.metin.isNotEmpty) n.metin,
                    ].join('\n')),
              trailing: Icon(n == null ? Icons.add : Icons.edit),
              onTap: () => _ac(context),
            ),
          );
        },
      );
}

class _NotFormu extends StatefulWidget {
  final Favori yer;

  const _NotFormu(this.yer);

  @override
  State<_NotFormu> createState() => _NotFormuState();
}

class _NotFormuState extends State<_NotFormu> {
  late final _eski = NotServisi.bul(widget.yer.mekan.id);
  late final _metin = TextEditingController(text: _eski?.metin);
  late Erisim _erisim = _eski?.erisim ?? Erisim.bilinmiyor;

  @override
  void dispose() {
    _metin.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    final metin = _metin.text.trim();
    if (metin.isEmpty && _erisim == Erisim.bilinmiyor) {
      await NotServisi.sil(widget.yer.mekan.id);
    } else {
      await NotServisi.kaydet(
          (yer: widget.yer, erisim: _erisim, metin: metin));
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, 24 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.yer.mekan.ad,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            const Text('Sizce erişimi nasıl?'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final e in Erisim.values)
                  if (e != Erisim.bilinmiyor)
                    ChoiceChip(
                      avatar: Icon(erisimBilgisi(e).ikon,
                          size: 18,
                          color: _erisim == e
                              ? Colors.white
                              : erisimBilgisi(e).renk),
                      label: Text(erisimBilgisi(e).metin),
                      selected: _erisim == e,
                      showCheckmark: false,
                      selectedColor: erisimBilgisi(e).renk,
                      labelStyle: TextStyle(
                          color: _erisim == e
                              ? Colors.white
                              : erisimBilgisi(e).renk),
                      onSelected: (s) => setState(
                          () => _erisim = s ? e : Erisim.bilinmiyor),
                    ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _metin,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: 'Notunuz',
                hintText: 'Ör. Rampa arka girişte, asansör dar.',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                if (_eski != null)
                  TextButton.icon(
                    onPressed: () async {
                      await NotServisi.sil(widget.yer.mekan.id);
                      if (context.mounted) {
                        Navigator.of(context).pop();
                        bildir(context, 'Notunuz silindi.');
                      }
                    },
                    style: TextButton.styleFrom(
                        foregroundColor: Colors.red.shade800),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Sil'),
                  ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _kaydet,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Kaydet'),
                ),
              ],
            ),
          ],
        ),
      );
}
