/// The browser page's text in the app's six languages.
///
/// The page is read on someone else's computer or iPhone, so it follows that
/// browser's language when Quickie has it, then the phone's. Values may carry
/// `<b>` and the `{name}` placeholder; they are trusted constants, never user
/// input.
library;

/// Language codes, in the order the page's language menu lists them.
const kWebLanguages = ['en', 'bn', 'hi', 'id', 'ur', 'pt'];

/// What each language calls itself, for the menu.
const kWebLanguageNames = {
  'en': 'English',
  'bn': 'বাংলা',
  'hi': 'हिन्दी',
  'id': 'Bahasa Indonesia',
  'ur': 'اردو',
  'pt': 'Português',
};

/// Right-to-left languages.
const kWebRtl = {'ur'};

/// Picks the page language: an explicit [requested] one (the menu), else the
/// first of the browser's [acceptLanguage] list that Quickie has, else the
/// phone's [fallback], else English.
String pickWebLanguage({String? requested, String? acceptLanguage, String? fallback}) {
  String? norm(String? code) {
    if (code == null) return null;
    final primary = code.trim().toLowerCase().split(RegExp('[-_]')).first;
    return kWebLanguages.contains(primary) ? primary : null;
  }

  final asked = norm(requested);
  if (asked != null) return asked;
  if (acceptLanguage != null) {
    final ranked = <(double, int, String)>[];
    final parts = acceptLanguage.split(',');
    for (var i = 0; i < parts.length; i++) {
      final bits = parts[i].split(';');
      var q = 1.0;
      for (final b in bits.skip(1)) {
        final kv = b.trim().split('=');
        if (kv.length == 2 && kv[0] == 'q') q = double.tryParse(kv[1]) ?? 0;
      }
      final code = norm(bits.first);
      if (code != null && q > 0) ranked.add((q, i, code));
    }
    ranked.sort((a, b) => a.$1 != b.$1 ? b.$1.compareTo(a.$1) : a.$2.compareTo(b.$2));
    if (ranked.isNotEmpty) return ranked.first.$3;
  }
  return norm(fallback) ?? 'en';
}

/// The strings of [lang] (English for anything unknown).
Map<String, String> webStrings(String lang) => _strings[lang] ?? _strings['en']!;

const _strings = <String, Map<String, String>>{
  'en': {
    'connectedTo': 'Connected to {name}',
    'intro': 'Files move straight between this browser and the phone. Nothing is uploaded to the internet.',
    'download': 'Download from the phone',
    'loading': 'Loading…',
    'send': 'Send to the phone',
    'drop': 'Drop files here',
    'or': 'or',
    'choose': 'Choose files',
    'getQuickie': 'Have an Android phone? <b>Get Quickie</b> for faster transfers. No ads, no account.',
    'none': 'The phone has not picked any files to share yet. You can still send files to it below.',
    'save': 'Save',
    'waiting': 'Waiting',
    'sent': 'Sent',
    'failed': 'Failed',
    'language': 'Language',
  },
  'bn': {
    'connectedTo': '{name}-এর সাথে যুক্ত',
    'intro': 'ফাইল সরাসরি এই ব্রাউজার আর ফোনের মধ্যে যায়। ইন্টারনেটে কিছুই আপলোড হয় না।',
    'download': 'ফোন থেকে ডাউনলোড করুন',
    'loading': 'লোড হচ্ছে…',
    'send': 'ফোনে পাঠান',
    'drop': 'ফাইল এখানে ছেড়ে দিন',
    'or': 'অথবা',
    'choose': 'ফাইল বাছুন',
    'getQuickie': 'Android ফোন আছে? দ্রুত ট্রান্সফারের জন্য <b>Quickie নিন</b>। কোনো বিজ্ঞাপন নেই, অ্যাকাউন্ট লাগে না।',
    'none': 'ফোনটি এখনো শেয়ার করার জন্য কোনো ফাইল বাছেনি। তবু নিচে থেকে ফোনে ফাইল পাঠাতে পারেন।',
    'save': 'সেভ করুন',
    'waiting': 'অপেক্ষায়',
    'sent': 'পাঠানো হয়েছে',
    'failed': 'ব্যর্থ',
    'language': 'ভাষা',
  },
  'hi': {
    'connectedTo': '{name} से जुड़े हैं',
    'intro': 'फ़ाइलें सीधे इस ब्राउज़र और फ़ोन के बीच जाती हैं। इंटरनेट पर कुछ भी अपलोड नहीं होता।',
    'download': 'फ़ोन से डाउनलोड करें',
    'loading': 'लोड हो रहा है…',
    'send': 'फ़ोन पर भेजें',
    'drop': 'फ़ाइलें यहां छोड़ें',
    'or': 'या',
    'choose': 'फ़ाइलें चुनें',
    'getQuickie': 'Android फ़ोन है? तेज़ ट्रांसफ़र के लिए <b>Quickie पाएं</b>। कोई विज्ञापन नहीं, कोई अकाउंट नहीं।',
    'none': 'फ़ोन ने अभी शेयर करने के लिए कोई फ़ाइल नहीं चुनी है। आप फिर भी नीचे से फ़ोन पर फ़ाइलें भेज सकते हैं।',
    'save': 'सेव करें',
    'waiting': 'इंतज़ार',
    'sent': 'भेज दी',
    'failed': 'विफल',
    'language': 'भाषा',
  },
  'id': {
    'connectedTo': 'Terhubung ke {name}',
    'intro': 'File berpindah langsung antara browser ini dan ponsel. Tidak ada yang diunggah ke internet.',
    'download': 'Unduh dari ponsel',
    'loading': 'Memuat…',
    'send': 'Kirim ke ponsel',
    'drop': 'Letakkan file di sini',
    'or': 'atau',
    'choose': 'Pilih file',
    'getQuickie': 'Punya ponsel Android? <b>Pasang Quickie</b> untuk transfer yang lebih cepat. Tanpa iklan, tanpa akun.',
    'none': 'Ponsel belum memilih file untuk dibagikan. Anda tetap bisa mengirim file ke ponsel di bawah.',
    'save': 'Simpan',
    'waiting': 'Menunggu',
    'sent': 'Terkirim',
    'failed': 'Gagal',
    'language': 'Bahasa',
  },
  'ur': {
    'connectedTo': '{name} سے جڑے ہوئے ہیں',
    'intro': 'فائلیں سیدھی اس براؤزر اور فون کے درمیان جاتی ہیں۔ انٹرنیٹ پر کچھ بھی اپ لوڈ نہیں ہوتا۔',
    'download': 'فون سے ڈاؤن لوڈ کریں',
    'loading': 'لوڈ ہو رہا ہے…',
    'send': 'فون پر بھیجیں',
    'drop': 'فائلیں یہاں چھوڑیں',
    'or': 'یا',
    'choose': 'فائلیں منتخب کریں',
    'getQuickie': 'Android فون ہے؟ تیز ٹرانسفر کے لیے <b>Quickie حاصل کریں</b>۔ نہ اشتہار، نہ اکاؤنٹ۔',
    'none': 'فون نے ابھی شیئر کرنے کے لیے کوئی فائل نہیں چنی۔ آپ پھر بھی نیچے سے فون پر فائلیں بھیج سکتے ہیں۔',
    'save': 'محفوظ کریں',
    'waiting': 'انتظار',
    'sent': 'بھیج دی گئی',
    'failed': 'ناکام',
    'language': 'زبان',
  },
  'pt': {
    'connectedTo': 'Conectado a {name}',
    'intro': 'Os arquivos vão direto entre este navegador e o celular. Nada é enviado para a internet.',
    'download': 'Baixar do celular',
    'loading': 'Carregando…',
    'send': 'Enviar para o celular',
    'drop': 'Solte os arquivos aqui',
    'or': 'ou',
    'choose': 'Escolher arquivos',
    'getQuickie': 'Tem um celular Android? <b>Baixe o Quickie</b> para transferências mais rápidas. Sem anúncios, sem conta.',
    'none': 'O celular ainda não escolheu arquivos para compartilhar. Você ainda pode enviar arquivos para ele abaixo.',
    'save': 'Salvar',
    'waiting': 'Aguardando',
    'sent': 'Enviado',
    'failed': 'Falhou',
    'language': 'Idioma',
  },
};
