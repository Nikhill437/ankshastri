import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:respix/respix.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../theme/app_theme.dart';
import '../viewmodels/mobile_number_calculator_view_model.dart';
import '../widgets/analysis_result_card.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/entrance.dart';
import '../widgets/form_kit.dart';
import '../widgets/gradient_button.dart';

final List<TextInputFormatter> _mobileNumberOnly = [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(10),
];

/// Dashboard › Calculator › Mobile Number. Sums a mobile number's digits and
/// looks up its numerology insight from `/analysis/predict`.
class MobileNumberCalculatorScreen extends StatelessWidget {
  const MobileNumberCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<MobileNumberCalculatorViewModel>(
      viewModelBuilder: () => MobileNumberCalculatorViewModel(
          repository: Locator.analysisRepository),
      builder: (context, vm, _) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            leadingWidth: 78,
            leading: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Close', style: TextStyle(color: Colors.black)),
            ),
            title: ShaderMask(
              shaderCallback: (r) => AppColors.primaryGradient.createShader(r),
              child: Text(
                'Mobile Number Calculator',
                style: TextStyle(
                    fontSize: 16.sp(context),
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
              ),
            ),
          ),
          body: CosmicBackground(
            child: SafeArea(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  pageSidePadding(context),
                  8.sp(context),
                  pageSidePadding(context),
                  40.sp(context),
                ),
                children: [
                  Entrance(
                    child: CollapsibleSection(
                      title: 'Enter Mobile Number',
                      children: [
                        AppTextField(
                          label: 'Mobile Number',
                          required: true,
                          initialValue: vm.mobileNumber,
                          keyboardType: TextInputType.phone,
                          onChanged: vm.setMobileNumber,
                          inputFormatters: _mobileNumberOnly,
                        ),
                        if (vm.hasError) ...[
                          FormErrorText(
                              vm.errorMessage ?? 'Could not calculate.'),
                          SizedBox(height: 10.sp(context)),
                        ],
                        GradientButton(
                          label: vm.isBusy ? 'Analyzing…' : 'Calculate',
                          icon: Icons.auto_awesome,
                          onPressed: vm.isBusy
                              ? null
                              : () {
                                  FocusScope.of(context).unfocus();
                                  vm.calculate();
                                },
                        ),
                      ],
                    ),
                  ),
                  if (vm.prediction != null && vm.score != null) ...[
                    SizedBox(height: 14.sp(context)),
                    Entrance(
                      delay: const Duration(milliseconds: 80),
                      child: AnalysisResultCard(
                        inputValue: vm.mobileNumber.trim(),
                        score: vm.score!,
                        prediction: vm.prediction!,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
