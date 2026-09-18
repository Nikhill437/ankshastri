import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/paged_result.dart';

void main() {
  group('PagedResult.fromApiBody', () {
    test('parses well-formed integer fields', () {
      final result = PagedResult<int>.fromApiBody(
        body: const {
          'currentPage': 2,
          'limit': 10,
          'totalRecords': 41,
          'totalPages': 5,
        },
        items: const [1, 2, 3],
        requestedPage: 2,
        requestedLimit: 10,
      );

      expect(result.page, 2);
      expect(result.totalPages, 5);
      expect(result.totalRecords, 41);
      expect(result.hasMore, isTrue);
    });

    test('tolerates numeric fields sent as strings', () {
      final result = PagedResult<int>.fromApiBody(
        body: const {
          'currentPage': '2',
          'limit': '10',
          'totalRecords': '41',
          'totalPages': '5',
        },
        items: const [1, 2, 3],
        requestedPage: 2,
        requestedLimit: 10,
      );

      expect(result.page, 2);
      expect(result.totalPages, 5);
      expect(result.hasMore, isTrue);
    });

    test('derives totalPages from totalRecords/limit when missing', () {
      final result = PagedResult<int>.fromApiBody(
        body: const {'currentPage': 1, 'totalRecords': 41, 'limit': 10},
        items: List.filled(10, 0),
        requestedPage: 1,
        requestedLimit: 10,
      );

      // ceil(41 / 10) == 5
      expect(result.totalPages, 5);
      expect(result.hasMore, isTrue);
    });

    test(
        'infers another page exists when totalPages/totalRecords are both '
        'missing but this page came back full', () {
      final result = PagedResult<int>.fromApiBody(
        body: const {'currentPage': 1},
        items: List.filled(10, 0),
        requestedPage: 1,
        requestedLimit: 10,
      );

      expect(result.hasMore, isTrue);
    });

    test('infers no more pages when a partial page comes back and totals are '
        'missing', () {
      final result = PagedResult<int>.fromApiBody(
        body: const {'currentPage': 4},
        items: List.filled(8, 0),
        requestedPage: 4,
        requestedLimit: 10,
      );

      expect(result.hasMore, isFalse);
    });
  });
}
