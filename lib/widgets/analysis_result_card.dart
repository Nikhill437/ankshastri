import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:respix/respix.dart';

import '../data/models/analysis_prediction.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import 'glass_card.dart';

/// The API wraps its insight copy in a `<table><tr><th class="n-h3">` cell
/// purely so the web client's CSS can target `.n-h3` for consistent font
/// sizing — it isn't tabular data. flutter_html's table layout is the
/// fragile part of that package (it sizes to intrinsic content width and
/// silently renders nothing for long unbroken text instead of wrapping), so
/// cell content is pulled out into plain `<p>` tags before rendering.
String _flattenInsightHtml(String rawHtml) {
  final cells =
      html_parser.parse(rawHtml).querySelectorAll('td, th');
  if (cells.isEmpty) return rawHtml;
  return cells.map((cell) => '<p>${cell.innerHtml}</p>').join();
}

/// Result of a `/analysis/predict` lookup — shared by the Name, Business
/// Name and Mobile Number calculators (same response shape for all three).
class AnalysisResultCard extends StatelessWidget {
  const AnalysisResultCard({
    super.key,
    required this.inputValue,
    required this.score,
    required this.prediction,
  });

  final String inputValue;
  final int score;
  final AnalysisPrediction prediction;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return GlassCard(
      glowColor: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 40.sp(context),
                width: 40.sp(context),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: AppColors.primaryGradient,
                ),
                child: Icon(Icons.auto_awesome,
                    color: Colors.white, size: 19.sp(context)),
              ),
              SizedBox(width: 12.sp(context)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Analysis Complete',
                      style: TextStyle(
                        fontSize: 15.sp(context),
                        fontWeight: FontWeight.w700,
                        color: cosmic.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.sp(context)),
                    Text(
                      'Numerology insight for "$inputValue"',
                      style: TextStyle(fontSize: 11.5.sp(context), color: cosmic.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 18.sp(context)),
          Row(
            children: [
              Expanded(child: _StatTile(label: 'Score', value: '$score')),
              SizedBox(width: 10.sp(context)),
              Expanded(
                  child: _StatTile(label: 'Value', value: prediction.value)),
            ],
          ),
          SizedBox(height: 18.sp(context)),
          if (prediction.text.trim().isNotEmpty)
            Container(
              padding: EdgeInsets.all(14.sp(context)),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.primary.withValues(alpha: 0.05),
                border: Border.all(color: cosmic.cardStroke),
              ),
              child: Html(
                data: _flattenInsightHtml(prediction.text),
                style: {
                  'body': Style(
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                    fontSize: FontSize(13.5.sp(context)),
                    color: cosmic.textPrimary,
                    lineHeight: const LineHeight(1.7),
                  ),
                  'p': Style(margin: Margins.only(bottom: 10)),
                },
              ),
            )
          else
            Text(
              'No insight text was returned for this score.',
              style: TextStyle(fontSize: 12.5.sp(context), color: cosmic.textMuted),
            ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.sp(context)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppColors.primary.withValues(alpha: 0.06),
        border: Border.all(color: cosmic.cardStroke),
      ),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10.sp(context),
              letterSpacing: 1,
              fontWeight: FontWeight.w600,
              color: cosmic.textMuted,
            ),
          ),
          SizedBox(height: 4.sp(context)),
          Text(
            value,
            style: TextStyle(
              fontSize: 18.sp(context),
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
