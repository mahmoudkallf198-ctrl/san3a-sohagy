import '../../data/models/technician.dart';
import 'app_localizations.dart';

/// Shared Arabic + English search normalizer, synonym expander, and
/// English<->Arabic Egyptian name transliterator across all discovery screens.
abstract final class ArabicSearchHelper {
  static final RegExp _arabicDiacritics =
      RegExp(r'[\u064B-\u065F\u0670\u0640]');

  /// Normalizes Arabic & English text for forgiving matching.
  static String normalize(String raw) {
    return raw
        .replaceAll(_arabicDiacritics, '')
        .trim()
        .toLowerCase()
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('،', ' ')
        .replaceAll(',', ' ');
  }

  /// Strips Arabic definite article "ال" when present on longer words so
  /// searching "السباك" or "الكهرباء" matches "سباك" / "كهرباء".
  static String _stripAl(String token) {
    if (token.length > 3 && token.startsWith('ال')) {
      return token.substring(2);
    }
    return token;
  }

  static String categorySynonyms(String categoryId) {
    return switch (categoryId.toLowerCase()) {
      'plumbing' =>
        'plumbing plumber pipe leak faucet sink toilet اعمال السباكه سباك سباكه مواسير حنفيه خلاط حوض صرف تسريب سيفون',
      'electrical' =>
        'electrical electrician electricity wire socket outlet switch light fan كهرباء كهربائي كهربا سلك فيشه بريزه مفتاح نجفه لمبه قاطع مروح',
      'carpentry' =>
        'carpentry carpenter wood door lock cabinet hinge نجاره نجار خشب باب كالون مفصلات دولاب درج مقبض اوكر',
      'painting' =>
        'painting painter paint wall ceiling crack نقاشه نقاش دهان دهانات تلوين بويه حائط حيطه سقف شروخ',
      'ac' || 'ac_repair' =>
        'ac repair air condition freon cooling split اصلاح مكيفات الهواء تكييف تكييفات مكيف فريون تبريد سبليت صيانه',
      'cleaning' =>
        'cleaning cleaner sanitize kitchen apartment تنظيف نظافه عامل نظافه غسيل تعقيم شقه مطبخ شبابيك',
      _ => '',
    };
  }

  static String areaSynonyms(String area) {
    final String n = normalize(area);
    final StringBuffer buf = StringBuffer(n);
    if (n.contains('اسوان') || n.contains('aswan')) {
      buf.write(' aswan اسوان');
    }
    if (n.contains('ادفو') || n.contains('edfu')) {
      buf.write(' edfu ادفو إدفو');
    }
    if (n.contains('كوم امبو') || n.contains('kom ombo')) {
      buf.write(' kom ombo كوم امبو');
    }
    if (n.contains('دراو') || n.contains('daraw')) {
      buf.write(' daraw دراو');
    }
    if (n.contains('نصر النوبه') || n.contains('nasr')) {
      buf.write(' nasr el noba نصر النوبه');
    }
    if (n.contains('ابو سمبل') || n.contains('abu simbel')) {
      buf.write(' abu simbel ابو سمبل');
    }
    if (n.contains('بحيره') || n.contains('beheira')) {
      buf.write(' beheira البحيره بحيره');
    }
    if (n.contains('محموديه') || n.contains('mahmoudeya')) {
      buf.write(' el-mahmoudeya mahmoudeya المحموديه محموديه');
    }
    if (n.contains('دمنهور') || n.contains('damanhour')) {
      buf.write(' damanhour دمنهور');
    }
    if (n.contains('قاهره') || n.contains('cairo')) {
      buf.write(' cairo القاهره قاهره');
    }
    if (n.contains('جيزه') || n.contains('giza')) {
      buf.write(' giza الجيزه جيزه');
    }
    return buf.toString();
  }

  static const Map<String, String> _nameTokensEnToAr = <String, String>{
    'abdelfattah': 'عبدالفتاح عبد الفتاح',
    'abdelrahman': 'عبدالرحمن عبد الرحمن',
    'abdullah': 'عبدالله عبد الله',
    'abubakr': 'ابوبكر ابو بكر',
    'adam': 'ادم',
    'adham': 'ادهم',
    'adel': 'عادل',
    'ahmed': 'احمد',
    'ali': 'علي',
    'amer': 'عامر',
    'ammar': 'عمار',
    'amr': 'عمرو',
    'anas': 'انس',
    'anasmon': 'انسمون',
    'ashmawy': 'عشماوي',
    'ayman': 'ايمن',
    'azab': 'عزب',
    'baraa': 'براء',
    'bassiouny': 'بسيوني',
    'bayan': 'بيان',
    'bayoumi': 'بيومي',
    'bilal': 'بلال',
    'desouky': 'دسوقي',
    'eldesouky': 'الدسوقي دسوقي',
    'elattar': 'العطار عطار',
    'elbadawy': 'البدوي بدوي',
    'elbanna': 'البنا بنا',
    'elbehairy': 'البحيري بحيري',
    'eldeeb': 'الديب ديب',
    'elgendy': 'الجندي جندي',
    'elharby': 'الحربي حربي',
    'elhelaly': 'الهلالي هلالي',
    'elhusseiny': 'الحسيني حسيني',
    'elkady': 'القاضي قاضي',
    'elkholy': 'الخولي خولي',
    'elmasry': 'المصري مصري',
    'elmorsy': 'المرسي مرسي',
    'elnahas': 'النحاس نحاس',
    'elsaidy': 'الصعيدي صعيدي',
    'elshafey': 'الشافعي شافعي',
    'elshahat': 'الشحات شحات',
    'elsharkawy': 'الشرقاوي شرقاوي',
    'elshenawy': 'الشناوي شناوي',
    'elsherbiny': 'الشربيني شربيني',
    'ezzeldin': 'عزالدين عز الدين',
    'fares': 'فارس',
    'fouda': 'فودة فوده',
    'hassan': 'حسن',
    'hazem': 'حازم',
    'hegazy': 'حجازي',
    'hendawy': 'هنداوي',
    'hossam': 'حسام',
    'ibrahim': 'ابراهيم',
    'islam': 'اسلام',
    'karam': 'كرم',
    'kareem': 'كريم',
    'karim': 'كريم',
    'khaled': 'خالد',
    'kirollos': 'كيرلس',
    'mahmoud': 'محمود',
    'marwan': 'مروان',
    'mazen': 'مازن',
    'mina': 'مينا',
    'moamen': 'مؤمن مومن',
    'moaz': 'معاذ',
    'mohab': 'مهاب',
    'mohamed': 'محمد',
    'mohannad': 'مهند',
    'mostafa': 'مصطفي مصطفى',
    'nabil': 'نبيل',
    'nour': 'نور',
    'omar': 'عمر',
    'philopater': 'فيلوباتير',
    'qarny': 'قرني',
    'raafat': 'رافت رأفت',
    'ramez': 'رامز',
    'saad': 'سعد',
    'saeed': 'سعيد',
    'sami': 'سامي',
    'sayed': 'سيد',
    'seif': 'سيف',
    'shaker': 'شاكر',
    'sobhy': 'صبحي',
    'tarek': 'طارق',
    'wael': 'وائل',
    'yasser': 'ياسر',
    'yassin': 'ياسين',
    'youssef': 'يوسف',
    'ziad': 'زياد',
    'abuzahry': 'ابو زهري ابوزهري',
    'abuzeid': 'ابو زيد ابوزيد',
    'abuomar': 'ابو عمر ابوعمر',
    'abuyoussef': 'ابو يوسف ابويوسف',
    'abuhassan': 'ابو حسن ابوحسن',
  };

  static String nameArabicTokens(String fullName) {
    final List<String> parts =
        normalize(fullName).split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    final StringBuffer buf = StringBuffer();
    for (final String p in parts) {
      final String? ar = _nameTokensEnToAr[p];
      if (ar != null) {
        buf.write(' $ar');
      }
      if (p.startsWith('abu') && p.length > 3) {
        final String rest = p.substring(3);
        final String restAr = _nameTokensEnToAr[rest] ?? rest;
        buf.write(' ابو $restAr ابو$restAr');
      }
    }
    return buf.toString();
  }

  /// Returns true when every word in [rawQuery] matches [technician]
  /// across English/Arabic name, profession, specialty synonyms, area/city, and bio.
  static bool matchesTechnician(Technician technician, String rawQuery) {
    final String q = normalize(rawQuery);
    if (q.isEmpty) return true;

    final List<String> words = q
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return true;

    final String cat = technician.categoryId.toLowerCase() == 'ac'
        ? 'ac_repair'
        : technician.categoryId.toLowerCase();

    final String haystack = normalize(
      '${technician.name} ${AppL10n.tr(technician.name)} '
      '${nameArabicTokens(technician.name)} '
      '${technician.profession} ${AppL10n.tr(technician.profession)} '
      '${categorySynonyms(cat)} '
      '${areaSynonyms(technician.area)} '
      '${AppL10n.tr(technician.area)} '
      '${technician.bio}',
    );

    return words.every((String w) {
      if (haystack.contains(w)) return true;
      final String stripped = _stripAl(w);
      return stripped != w && haystack.contains(stripped);
    });
  }
}
