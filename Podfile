source 'https://github.com/CocoaPods/Specs.git'

platform :ios, '15.0'
inhibit_all_warnings!
use_frameworks!

def available_pods
    pod 'TelematicsSDK', '7.0.3'
    pod 'JSONModel', '1.8.0'
    pod 'CocoaLumberjack/Swift', '3.8.5'
    pod 'SDWebImage', '5.20.0'
    pod 'SystemServices', '2.0.1'
    pod 'KDLoadingView', '1.0.5'
    pod 'UICountingLabel', '1.4.1'
    pod 'UIActionSheet+Blocks', '0.9'
    pod 'UIAlertView+Blocks', '0.9'
    pod "RMessage", '2.3.4'
    pod 'GoogleMaps', '9.0.0'
    pod 'GooglePlaces', '9.0.0'
    pod 'MagicalRecord', :git => 'https://github.com/magicalpanda/MagicalRecord'
    pod 'DKImagePickerController', '4.3.9'
    pod 'Intercom', '18.6.1'
end


target 'TelematicsApp' do
    available_pods
end


post_install do |installer|
    installer.pods_project.targets.each do |target|
        target.build_configurations.each do |config|
            config.build_settings['DEBUG_INFORMATION_FORMAT'] = 'dwarf'
            config.build_settings['CLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF'] = 'NO'
            config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
        end
    end
end

