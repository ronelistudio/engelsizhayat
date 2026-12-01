import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Engelli Araç Kartı: kullanıcının aracını ve park kartı bilgilerini
/// cihazda saklar, dijital kart olarak gösterir.
class AracKartiEkrani extends StatefulWidget {
  const AracKartiEkrani({super.key});

  @override
  State<AracKartiEkrani> createState() => _AracKartiEkraniState();
}

class _AracKartiEkraniState extends State<AracKartiEkrani> {
  static const _anahtar = 'arac_karti';
  static const _renk = Color(0xFF00695C);

  Map<String, String>? _kart;
  bool _yukleniyor = true;
  bool _duzenleniyor = false;

  final _formKey = GlobalKey<FormState>();
  final _plaka = TextEditingController();
  final _sahip = TextEditingController();
  final _kartNo = TextEditingController();
  final _gecerlilik = TextEditingController();

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  @override
  void dispose() {
    for (final c in [_plaka, _sahip, _kartNo, _gecerlilik]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _yukle() async {
    final prefs = await SharedPreferences.getInstance();
    final ham = prefs.getString(_anahtar);
    setState(() {
      _kart = ham == null
          ? null
          : Map<String, String>.from(jsonDecode(ham) as Map);
      _yukleniyor = false;
      _duzenleniyor = _kart == null;
    });
  }

  void _duzenle() {
    _plaka.text = _kart?['plaka'] ?? '';
    _sahip.text = _kart?['sahip'] ?? '';
    _kartNo.text = _kart?['kartNo'] ?? '';
    _gecerlilik.text = _kart?['gecerlilik'] ?? '';
    setState(() => _duzenleniyor = true);
  }

  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate()) return;
    final kart = {
      'plaka': _plaka.text.trim().toUpperCase(),
      'sahip': _sahip.text.trim(),
      'kartNo': _kartNo.text.trim(),
      'gecerlilik': _gecerlilik.text.trim(),
    };
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_anahtar, jsonEncode(kart));
    if (!mounted) return;
    setState(() {
      _kart = kart;
      _duzenleniyor = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Araç kartınız kaydedildi.'),
      ),
    );
  }

  Future<void> _sil() async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Kart silinsin mi?'),
        content: const Text('Kayıtlı araç kartı bilgileriniz silinecek.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Vazgeç')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Sil', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (onay != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_anahtar);
    setState(() => _kart = null);
    _duzenle();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      appBar: AppBar(
        title: const Text('Engelli Araç Kartı'),
        backgroundColor: _renk,
        foregroundColor: Colors.white,
      ),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: _duzenleniyor ? _form() : _kartGorunumu(),
                ),
              ),
            ),
    );
  }

  List<Widget> _kartGorunumu() {
    final k = _kart!;
    return [
      Semantics(
        label: 'Engelli araç kartı. Plaka ${k['plaka']}, '
            'sahibi ${k['sahip']}, kart numarası ${k['kartNo']}, '
            'geçerlilik ${k['gecerlilik']}',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF00695C), Color(0xFF26A69A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _renk.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.accessible, color: Colors.white, size: 30),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('ENGELLİ PARK KARTI',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1)),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(k['plaka']!,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2)),
              const SizedBox(height: 14),
              Text(k['sahip']!,
                  style: const TextStyle(color: Colors.white, fontSize: 17)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _kartBilgi('Kart No', k['kartNo']!)),
                  _kartBilgi('Geçerlilik', k['gecerlilik']!),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const ListTile(
          leading: Icon(Icons.info_outline, color: _renk),
          title: Text('Park hakkınız'),
          subtitle: Text(
              'Bu kartı otopark görevlisine göstererek engelli park '
              'yerlerini kullanabilirsiniz. Resmî kartınızı araçta '
              'görünür bir yerde bulundurmayı unutmayın.'),
        ),
      ),
      const SizedBox(height: 16),
      SizedBox(
        height: 52,
        child: FilledButton.icon(
          onPressed: _duzenle,
          style: FilledButton.styleFrom(backgroundColor: _renk),
          icon: const Icon(Icons.edit),
          label: const Text('Bilgileri düzenle'),
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 52,
        child: OutlinedButton.icon(
          onPressed: _sil,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: const BorderSide(color: Colors.red),
          ),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Kartı sil'),
        ),
      ),
    ];
  }

  Widget _kartBilgi(String baslik, String deger) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(baslik,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85), fontSize: 11)),
          Text(deger,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold)),
        ],
      );

  List<Widget> _form() {
    String? bos(String? v) =>
        (v == null || v.trim().isEmpty) ? 'Bu alan zorunludur' : null;

    return [
      Text(
        _kart == null ? 'Aracınızı kaydedin' : 'Bilgileri düzenleyin',
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 4),
      Text(
        'Bilgileriniz yalnızca bu cihazda saklanır.',
        style: TextStyle(color: Colors.grey.shade800),
      ),
      const SizedBox(height: 16),
      Form(
        key: _formKey,
        child: Column(
          children: [
            _alan(_plaka, 'Araç plakası', Icons.directions_car_outlined,
                ipucu: '34 ABC 123',
                dogrula: (v) {
                  if (bos(v) != null) return bos(v);
                  final temiz = v!.replaceAll(' ', '').toUpperCase();
                  if (!RegExp(r'^\d{2}[A-Z]{1,3}\d{2,4}$').hasMatch(temiz)) {
                    return 'Geçerli bir plaka girin (ör. 34 ABC 123)';
                  }
                  return null;
                }),
            _alan(_sahip, 'Kart sahibinin adı', Icons.person_outline,
                dogrula: bos),
            _alan(_kartNo, 'Engelli park kartı numarası', Icons.badge_outlined,
                dogrula: bos),
            _alan(_gecerlilik, 'Geçerlilik tarihi', Icons.event_outlined,
                ipucu: 'AA/YYYY',
                dogrula: (v) {
                  if (bos(v) != null) return bos(v);
                  if (!RegExp(r'^(0[1-9]|1[0-2])/\d{4}$')
                      .hasMatch(v!.trim())) {
                    return 'AA/YYYY biçiminde girin (ör. 05/2028)';
                  }
                  return null;
                }),
          ],
        ),
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: 52,
        child: FilledButton.icon(
          onPressed: _kaydet,
          style: FilledButton.styleFrom(backgroundColor: _renk),
          icon: const Icon(Icons.save_outlined),
          label: const Text('Kaydet'),
        ),
      ),
      if (_kart != null) ...[
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => setState(() => _duzenleniyor = false),
          child: const Text('Vazgeç'),
        ),
      ],
    ];
  }

  Widget _alan(TextEditingController c, String etiket, IconData ikon,
      {String? ipucu, required String? Function(String?) dogrula}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        validator: dogrula,
        decoration: InputDecoration(
          labelText: etiket,
          hintText: ipucu,
          prefixIcon: Icon(ikon),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
