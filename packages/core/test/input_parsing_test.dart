import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseDistanceKm', () {
    test('prihvaća cijeli broj, decimalnu točku i decimalni zarez', () {
      expect(parseDistanceKm('5'), 5);
      expect(parseDistanceKm('5.2'), 5.2);
      expect(parseDistanceKm(' 5,2 '), 5.2);
    });

    test('odbija prazan, neispravan i nepozitivan unos', () {
      expect(parseDistanceKm(''), isNull);
      expect(parseDistanceKm('pet'), isNull);
      expect(parseDistanceKm('0'), isNull);
      expect(parseDistanceKm('-3'), isNull);
    });
  });

  group('parseDuration', () {
    test('prihvaća minute, mm:ss i h:mm:ss', () {
      expect(parseDuration('45'), const Duration(minutes: 45));
      expect(parseDuration('27:30'), const Duration(minutes: 27, seconds: 30));
      expect(
        parseDuration('1:05:30'),
        const Duration(hours: 1, minutes: 5, seconds: 30),
      );
    });

    test('odbija neispravne sekunde i minute', () {
      expect(parseDuration('27:75'), isNull);
      expect(parseDuration('1:75:00'), isNull);
    });

    test('odbija prazan, neispravan i nulti unos', () {
      expect(parseDuration(''), isNull);
      expect(parseDuration('27:'), isNull);
      expect(parseDuration('a:30'), isNull);
      expect(parseDuration('0:00'), isNull);
      expect(parseDuration('1:2:3:4'), isNull);
    });
  });

  group('parsePositiveInt', () {
    test('prihvaća samo cijele brojeve veće od nule', () {
      expect(parsePositiveInt('15'), 15);
      expect(parsePositiveInt(' 8 '), 8);
      expect(parsePositiveInt('0'), isNull);
      expect(parsePositiveInt('2.5'), isNull);
      expect(parsePositiveInt(''), isNull);
    });
  });
}
