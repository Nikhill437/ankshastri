import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/main_report.dart';

void main() {
  group('MainReport.fromApiJson', () {
    test('parses name_syn_opt as a real JSON array of objects', () {
      final report = MainReport.fromApiJson({
        'report_date': '14-10-2026',
        'name_syn_opt': [
          {'firstName': 'qwdc', 'middleName': 'qwc', 'lastName': 'cwd'},
        ],
      });

      expect(report.nameSynOptions, hasLength(1));
      expect(report.nameSynOptions.first.firstName, 'qwdc');
      expect(report.nameSynOptions.first.middleName, 'qwc');
      expect(report.nameSynOptions.first.surname, 'cwd');
    });

    test('parses name_syn_opt when it is JSON-encoded as a string', () {
      final report = MainReport.fromApiJson({
        'report_date': '14-10-2026',
        'name_syn_opt':
            '[{"firstName":"qwdc","middleName":"qwc","lastName":"cwd"}]',
      });

      expect(report.nameSynOptions, hasLength(1));
      expect(report.nameSynOptions.first.firstName, 'qwdc');
      expect(report.nameSynOptions.first.middleName, 'qwc');
      expect(report.nameSynOptions.first.surname, 'cwd');
    });

    test('parses b_name_syn_opt as a real JSON array of objects', () {
      final report = MainReport.fromApiJson({
        'report_date': '14-10-2026',
        'b_name_syn_opt': [
          {'name': 'wdcwc'},
          {'name': ''},
        ],
      });

      expect(report.businessNameSyncs, ['wdcwc']);
    });

    test('parses b_name_syn_opt when it is JSON-encoded as a string', () {
      final report = MainReport.fromApiJson({
        'report_date': '14-10-2026',
        'b_name_syn_opt': '[{"name":"wdcwc"},{"name":""}]',
      });

      expect(report.businessNameSyncs, ['wdcwc']);
    });

    test('treats "{}" as empty for both fields', () {
      final report = MainReport.fromApiJson({
        'report_date': '14-10-2026',
        'name_syn_opt': '{}',
        'b_name_syn_opt': '{}',
      });

      expect(report.nameSynOptions, isEmpty);
      expect(report.businessNameSyncs, isEmpty);
    });

    test('parses remedies as a real JSON object', () {
      final report = MainReport.fromApiJson({
        'report_date': '14-10-2026',
        'remedies': {
          'physical': '',
          'vastu': 'Remedy A, Remedy B',
          'vedic': '',
        },
      });

      expect(report.physicalRemedy, isEmpty);
      expect(report.vastuRemedy, ['Remedy A', 'Remedy B']);
      expect(report.vedicRemedy, isEmpty);
    });

    test('parses remedies when it is JSON-encoded as a string', () {
      // The exact shape a real GET /reports/main-paper/{id} response sent
      // back: the `remedies` object JSON-encoded as a string, not real JSON.
      final report = MainReport.fromApiJson({
        'report_date': '14-10-2026',
        'remedies':
            '{"physical":"","vastu":"पश्चिम दिशेला ब्रह्मदेवाचा फोटो लावावी, घरात ईशान्य दिशेला चांदीचा चंद्र ठेवावा","vedic":""}',
      });

      expect(report.physicalRemedy, isEmpty);
      expect(report.vastuRemedy, [
        'पश्चिम दिशेला ब्रह्मदेवाचा फोटो लावावी',
        'घरात ईशान्य दिशेला चांदीचा चंद्र ठेवावा',
      ]);
      expect(report.vedicRemedy, isEmpty);
    });

    test('treats "{}" as empty for remedies', () {
      final report = MainReport.fromApiJson({
        'report_date': '14-10-2026',
        'remedies': '{}',
      });

      expect(report.physicalRemedy, isEmpty);
      expect(report.vastuRemedy, isEmpty);
      expect(report.vedicRemedy, isEmpty);
    });
  });
}
