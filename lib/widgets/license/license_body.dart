import 'package:material_ui/material_ui.dart';

import 'license_contact.dart';
import 'license_header.dart';
import 'license_text.dart';

class LicenseBody extends StatelessWidget {
  const LicenseBody({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16) + MediaQuery.paddingOf(context),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LicenseHeader(),
          SizedBox(height: 24),
          LicenseText(),
          SizedBox(height: 24),
          LicenseContact(),
        ],
      ),
    );
  }
}
