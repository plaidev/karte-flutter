#!/usr/bin/env ruby

module FlutterIOSSDKVersion
  VERSION = /\d+\.\d+\.\d+/
  # `.package(url: "https://github.com/plaidev/karte-ios-sdk", exact: "x.y.z")`から`x.y.z`を抽出する
  SDK_PIN = /^[ \t]*\.package\s*\(\s*
    url:\s*"https:\/\/github\.com\/plaidev\/karte-ios-sdk(?:\.git)?"\s*,\s*
    exact:\s*"(#{VERSION})"\s*,?\s*
  \)/x
  private_constant :VERSION, :SDK_PIN

  # Package.swiftから、参照されているkarte-ios-sdkのSPMバージョンを抽出する
  def self.spm_version(package_swift_path)
    package_swift_text = File.read(package_swift_path)
    package_swift_spm_tag_matches = package_swift_text.scan(SDK_PIN).flatten
    unless package_swift_spm_tag_matches.one?
      raise "#{package_swift_path}: expected exactly one karte-ios-sdk SPM dependency, got #{package_swift_spm_tag_matches.inspect}."
    end
    package_swift_spm_tag_matches.first
  end

  # podspecの`s.dependency 'KarteCore', '= x.y.z'`から`x.y.z`を抽出する
  def self.podspec_module_version(podspec_path, module_name)
    unless module_name.start_with?("Karte")
      raise "Expected a module name beginning with Karte."
    end

    podspec_text = File.read(podspec_path)
    # `s.dependency 'KarteCore', '= x.y.z'`から`x.y.z`を抽出する。
    podspec_module_version_matches = podspec_text.scan(
      /^[ \t]*\w+\.dependency[ \t]+['"]#{Regexp.escape(module_name)}['"][ \t]*,[ \t]*['"]=[ \t]*(#{VERSION})['"][ \t]*(?:#.*)?$/
    ).flatten
    unless podspec_module_version_matches.one?
      raise "#{podspec_path}: expected exactly one #{module_name} dependency with '= x.y.z', got #{podspec_module_version_matches.inspect}."
    end
    podspec_module_version_matches.first
  end
end
