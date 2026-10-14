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
    test('parseApiTemplateIndex converts cover_N/border_N to 0-based', () {
      expect(parseApiTemplateIndex('cover_4'), 3);
      expect(parseApiTemplateIndex('border_1'), 0);
      expect(parseApiTemplateIndex(null), 0);
    });

    test('formatApiDate/formatApiCoverLayout round-trip for the update payload',
        () {
      expect(formatApiDate(DateTime(2026, 10, 13)), '13-10-2026');
      expect(formatApiCoverLayout(3), 'cover_4');
      expect(formatApiBorderLayout(3), 'border_4');
    });

    test('parseApiStringList tolerates a plain comma-separated string too',
        () {
      expect(parseApiStringList('a, b ,c'), ['a', 'b', 'c']);
      expect(parseApiStringList('[]'), isEmpty);
      expect(parseApiStringList(null), isEmpty);
    });
  });
}
