import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/constants.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  test('names the app and links its repository', () {
    expect(AppConstants.appName, 'Freelexity');
    expect(
      AppConstants.githubUrl,
      'https://github.com/TheGuyDangerous/Freelexity',
    );
    expect(Uri.parse(AppConstants.githubUrl).isAbsolute, isTrue);
    expect(AppConstants.contactEmail, contains('@'));
    expect(AppConstants.kFirstLaunchKey, 'first_launch');
  });

  test('initialize reads the version from the installed package', () async {
    PackageInfo.setMockInitialValues(
      appName: 'Freelexity',
      packageName: 'com.sannidhya.freelexity',
      version: '1.2.3',
      buildNumber: '45',
      buildSignature: '',
    );

    await AppConstants.initialize();

    expect(AppConstants.appVersion, '1.2.3');
  });
}
