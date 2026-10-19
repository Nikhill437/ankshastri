import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/case_paper.dart';
import 'package:ankshastri/data/models/report_edit_json.dart';

void main() {
  group('CasePaper.fromApiJson', () {
    // The exact `GET /reports/case-paper/2730` response example.
    final json = <String, dynamic>{
      'case_id': 2730,
      'report_date': '13-10-2026',
      'record_type': 'casepaper',
      'first_name': 'dscsc',
      'middle_name': 'sdc',
      'last_name': 'sdc',
      'nick_name': 'sdc',
      'favourable_number': '',
      'color': null,
      'remedies': '{}',
      'business_name': '[]',
      'b_name_syn_opt': '{}',
      'opt_nick_name': null,
      'gender': 'male',
      'birth_date': '13-10-2026',
      'challenges': '["sd"]',
      'mobile_no': '[]',
      'name_syn_opt': '{}',
      'non_favourable_numbers': '',
      'report_layout': 'cover_4',
      'report_layout_border': 'border_4',
      'report_language': 'mr',
    };

    test('parses names, gender, language and dates', () {
      final paper = CasePaper.fromApiJson(json);
      expect(paper.name, 'dscsc');
      expect(paper.middleName, 'sdc');
      expect(paper.surname, 'sdc');
      expect(paper.nickname1, 'sdc');
      expect(paper.nickname2, isNull);
      expect(paper.gender, Gender.male);
      expect(paper.languageType, Language.marathi);
      expect(paper.dateOfBirth, DateTime(2026, 10, 13));
    });

    test('decodes the JSON-array-encoded-as-string list fields', () {
      final paper = CasePaper.fromApiJson(json);
      expect(paper.challenges, ['sd']);
      expect(paper.businessNames, isEmpty);
      expect(paper.mobileNumbers, isEmpty);
    });

    test('treats empty-string numbers as unset', () {
      final paper = CasePaper.fromApiJson(json);
      expect(paper.favourableNumbers, isEmpty);
      expect(paper.nonFavourableNumbers, isEmpty);
    });
  });

  group('report_edit_json helpers', () {
    test('parseApiTemplateIndex converts the template filename to 0-based',
        () {
      expect(parseApiTemplateIndex('report_layout_4.jpg'), 3);
      expect(parseApiTemplateIndex('report_layout_b_1.jpg'), 0);
      expect(parseApiTemplateIndex(null), 0);
    });

    test('parseApiTemplateIndex still tolerates the older cover_N/border_N',
        () {
      expect(parseApiTemplateIndex('cover_4'), 3);
      expect(parseApiTemplateIndex('border_1'), 0);
    });

    test('formatApiDate/formatApiCoverLayout round-trip for the update payload',
        () {
      expect(formatApiDate(DateTime(2026, 10, 13)), '13-10-2026');
      expect(formatApiCoverLayout(3), 'report_layout_4.jpg');
      expect(formatApiBorderLayout(3), 'report_layout_b_4.jpg');
    });

    test('parseApiStringList tolerates a plain comma-separated string too',
        () {
      expect(parseApiStringList('a, b ,c'), ['a', 'b', 'c']);
      expect(parseApiStringList('[]'), isEmpty);
      expect(parseApiStringList(null), isEmpty);
    });

    test(
        'parseApiStringList decodes a JSON-object-encoded-as-string list '
        '(the /summary endpoint\'s shape)', () {
      expect(parseApiStringList('{"0":"Mahesh Packings"}'), ['Mahesh Packings']);
      expect(
        parseApiStringList(
          '{"0": "9511634879", "1": "9423227749", "2": "9822295557"}',
        ),
        ['9511634879', '9423227749', '9822295557'],
      );
      expect(parseApiStringList('{}'), isEmpty);
    });
  });

  group('CasePaper.fromApiJson — /summary endpoint response', () {
    // The exact `GET /reports/case-paper/2579/summary` response example —
    // list fields come back as a JSON *object* keyed by stringified index,
    // unlike the plain edit-fetch endpoint's JSON array.
    final json = <String, dynamic>{
      'case_id': 2579,
      'report_date': '2026-04-16',
      'record_type': 'casepaper',
      'first_name': 'Mahesh',
      'middle_name': 'Maruti',
      'last_name': 'Kanse',
      'nick_name': 'Kaka',
      'favourable_number': '5,6,7',
      'color': '',
      'remedies': 'null',
      'business_name': '{"0":"Mahesh Packings"}',
      'b_name_syn_opt': '',
      'opt_nick_name': '',
      'gender': 'male',
      'birth_date': '04-04-1967',
      'challenges':
          '{"0": "Mfg of wooden box, industrial Packings", "1": "Problems with relationships,", "2": "Financial crisis, instability, and other"}',
      'mobile_no':
          '{"0": "9511634879", "1": "9423227749", "2": "9822295557"}',
      'name_syn_opt': 'null',
      'non_favourable_numbers': '1,2,8,9',
      'report_language': 'mr',
    };

    test('parses the basic fields', () {
      final paper = CasePaper.fromApiJson(json);
      expect(paper.name, 'Mahesh');
      expect(paper.middleName, 'Maruti');
      expect(paper.surname, 'Kanse');
      expect(paper.nickname1, 'Kaka');
      expect(paper.gender, Gender.male);
      expect(paper.dateOfBirth, DateTime(1967, 4, 4));
    });

    test('decodes the object-encoded list fields', () {
      final paper = CasePaper.fromApiJson(json);
      expect(paper.challenges, [
        'Mfg of wooden box, industrial Packings',
        'Problems with relationships,',
        'Financial crisis, instability, and other',
      ]);
      expect(paper.businessNames, ['Mahesh Packings']);
      expect(paper.mobileNumbers, ['9511634879', '9423227749', '9822295557']);
    });

    test('decodes the comma-separated number fields', () {
      final paper = CasePaper.fromApiJson(json);
      expect(paper.favourableNumbers, [5, 6, 7]);
      expect(paper.nonFavourableNumbers, [1, 2, 8, 9]);
    });
  });
}
