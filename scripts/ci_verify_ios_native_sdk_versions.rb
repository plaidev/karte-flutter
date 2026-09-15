#!/usr/bin/env ruby

require_relative "fetch_ios_native_sdk_versions"
require_relative "extract_flutter_ios_sdk_versions"

FLUTTER_PLUGIN_MODULE_NAMES = {
  "karte_core" => "KarteCore",
  "karte_in_app_messaging" => "KarteInAppMessaging",
  "karte_notification" => "KarteRemoteNotification",
  "karte_variables" => "KarteVariables",
  "karte_visual_tracking" => "KarteVisualTracking"
}.freeze

if $PROGRAM_NAME == __FILE__
  begin
    repository_root = File.expand_path("..", __dir__)
    spm_tag_source_package_swift_file_path = File.join(
      repository_root, "karte_core", "ios", "karte_core", "Package.swift"
    )
    raise "Missing Package.swift: #{spm_tag_source_package_swift_file_path}" unless File.file?(spm_tag_source_package_swift_file_path)

    # NOTE: Flutter SDKからiOS SDKを参照するためのSPM用のGitタグ
    common_spm_tag = FlutterIOSSDKVersion.spm_version(spm_tag_source_package_swift_file_path)
    FLUTTER_PLUGIN_MODULE_NAMES.each do |plugin_name, module_name|
      plugin_package_swift_file_path = File.join(
        repository_root, plugin_name, "ios", plugin_name, "Package.swift"
      )
      plugin_podspec_file_path = File.join(
        repository_root, plugin_name, "ios", "#{plugin_name}.podspec"
      )
      raise "Missing podspec: #{plugin_podspec_file_path}" unless File.file?(plugin_podspec_file_path)

      plugin_spm_tag = FlutterIOSSDKVersion.spm_version(plugin_package_swift_file_path)
      # NOTE: 全モジュールで、同一のタグ (SPMのバージョン) が参照されている必要がある。
      unless plugin_spm_tag == common_spm_tag
        raise "#{plugin_name}: expected SPM tag #{common_spm_tag}, got #{plugin_spm_tag}."
      end

      podspec_module_version = FlutterIOSSDKVersion.podspec_module_version(
        plugin_podspec_file_path, module_name
      )
      package_swift_module_version = IOSNativeSDKVersion.module_version(common_spm_tag, module_name)
      puts "#{plugin_name}: #{module_name}: SPM Version=#{common_spm_tag}, Package.swift=#{package_swift_module_version}, podspec=#{podspec_module_version}"

      # NOTE: Package.swiftと*.podspecで、同一のバージョンのiOS SDKモジュールが入ることをチェックする。
      next if podspec_module_version == package_swift_module_version

      raise "#{plugin_name}: #{module_name}: version mismatch."
    end
  rescue StandardError => exception
    warn exception.message
    exit 1
  end
end
