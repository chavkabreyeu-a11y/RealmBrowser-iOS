source 'https://cocoapods.org'
platform :ios, '12.0'

target 'RealmBrowserExample' do
  use_frameworks!

  pod 'Realm', '~> 10.40.0'
  pod 'TORoundedTableView'
  pod 'TOSplitViewController'
  pod 'TODocumentPickerViewController'
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
      config.build_settings['CODE_SIGNING_ALLOWED'] = 'NO'
    end
  end
end
