require 'xcodeproj'

folder = __dir__
project = Xcodeproj::Project.new(File.join(folder, 'Finger.xcodeproj'))
target = project.new_target(:ui_test_bundle, 'Finger', :ios, '26.0')
target.add_file_references([project.new_file('Finger.swift')])
target.build_configurations.each do |config|
  config.build_settings.merge!(
    'CODE_SIGNING_ALLOWED' => 'NO',
    'GENERATE_INFOPLIST_FILE' => 'YES',
    'PRODUCT_BUNDLE_IDENTIFIER' => 'com.sannidhya.freelexity.finger',
    'SDKROOT' => 'iphoneos',
    'SWIFT_VERSION' => '5.0'
  )
end
scheme = Xcodeproj::XCScheme.new
scheme.add_build_target(target)
scheme.add_test_target(target)
scheme.save_as(project.path, 'Finger')
project.save
