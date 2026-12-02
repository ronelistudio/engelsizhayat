const _harfler = {
  'ç': 'c', 'ğ': 'g', 'ı': 'i', 'ö': 'o', 'ş': 's', 'ü': 'u',
  'â': 'a', 'î': 'i', 'û': 'u', '\u0307': '',
};

/// 36207 → "36.207"
String sayiMetni(int n) => '$n'.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');

/// Aramada büyük/küçük harf ve Türkçe karakter farkını yok sayar
/// ("İZMİR", "izmir" ve "Izmir" aynı sayılır).
String aramaMetni(String s) => s
    .replaceAll('İ', 'i')
    .replaceAll('I', 'i')
    .toLowerCase()
    .split('')
    .map((h) => _harfler[h] ?? h)
    .join();
