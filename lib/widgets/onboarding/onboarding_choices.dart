import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../services/llm/llm_settings.dart';
import '../../services/llm/on_device/on_device_support.dart';
import '../model_picker/open_model_setup.dart';
import 'onboarding_choice.dart';

class OnboardingChoices extends StatelessWidget {
  const OnboardingChoices({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      children: [
        if (onDeviceInferenceSupported())
          OnboardingChoice(
            icon: Iconsax.mobile,
            title: l10n.onboardingOnPhone,
            text: l10n.onboardingOnPhoneHint,
            onTap: () =>
                openModelSetup(context, SummarizationProviderType.onDevice),
          ),
        OnboardingChoice(
          icon: Iconsax.magic_star,
          title: l10n.onboardingClaude,
          text: l10n.onboardingClaudeHint,
          onTap: () =>
              openModelSetup(context, SummarizationProviderType.claude),
        ),
      ],
    );
  }
}
