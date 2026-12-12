import 'package:flutter_test/flutter_test.dart';
import 'package:san3a/core/localization/search_helpers.dart';
import 'package:san3a/data/models/technician.dart';

void main() {
  const Technician aswanPlumber = Technician(
    id: '10',
    name: 'Mahmoud Elsharkawy',
    categoryId: 'plumbing',
    profession: 'Leak & Pipe Repair',
    rating: 4.65,
    reviewCount: 20,
    distanceKm: 2.0,
    inspectionFee: 176,
    isVerified: true,
    isAvailable: true,
    area: 'أسوان، إدفو، وادي الصعايدة',
  );

  const Technician beheiraPainter = Technician(
    id: '7',
    name: 'Omar Ali',
    categoryId: 'painting',
    profession: 'Interior Room Painting',
    rating: 4.7,
    reviewCount: 110,
    distanceKm: 2.0,
    inspectionFee: 200,
    isVerified: true,
    isAvailable: true,
    area: 'Beheira، El-Mahmoudeya',
  );

  test('Arabic search matches Aswan names, cities, and specialty with/without ال', () {
    expect(ArabicSearchHelper.matchesTechnician(aswanPlumber, 'سباك'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(aswanPlumber, 'السباك'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(aswanPlumber, 'السباكة'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(aswanPlumber, 'أعمال السباكة'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(aswanPlumber, 'اسوان'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(aswanPlumber, 'إدفو'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(aswanPlumber, 'ادفو'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(aswanPlumber, 'محمود'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(aswanPlumber, 'الشرقاوي'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(aswanPlumber, 'سباك اسوان'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(aswanPlumber, 'محمود ادفو'), isTrue);
  });

  test('Arabic search matches Beheira painter across Arabic synonyms & transliteration', () {
    expect(ArabicSearchHelper.matchesTechnician(beheiraPainter, 'تلوين'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(beheiraPainter, 'نقاش'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(beheiraPainter, 'عمر'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(beheiraPainter, 'البحيرة'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(beheiraPainter, 'المحمودية'), isTrue);
    expect(ArabicSearchHelper.matchesTechnician(beheiraPainter, 'اسوان'), isFalse);
  });
}
