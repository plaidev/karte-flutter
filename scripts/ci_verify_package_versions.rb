#!/usr/bin/env ruby

require "yaml"

repo_root = File.expand_path("..", __dir__)
packages = {
  "karte_core" => "karte_core/ios/karte_core/Sources/karte_core/KarteCorePlugin.swift",
  "karte_variables" => "karte_variables/ios/karte_variables/Sources/karte_variables/KarteVariablesPlugin.swift",
  "karte_visual_tracking" => "karte_visual_tracking/ios/karte_visual_tracking/Sources/karte_visual_tracking/KarteVisualTrackingPlugin.swift"
}

# 各パッケージのpubspec.yamlとソースコード中のmoduleVersionが一致することを検査する。
packages.each do |package, file|
  pubspec_file = "#{package}/pubspec.yaml"
  pubspec_path = File.join(repo_root, pubspec_file)
  # pubspec.yamlが存在しない場合は、File.readでErrno::ENOENTが発生する。
  pubspec = YAML.safe_load(File.read(pubspec_path))
  package_version = pubspec["version"] if pubspec.is_a?(Hash)
  if package_version.nil? || package_version.empty?
    abort "::error file=#{pubspec_file}::Could not find the package version."
  end
  puts "#{pubspec_file}: #{package_version}"

  file_path = File.join(repo_root, file)
  matches = File.read(file_path).scan(/\bmoduleVersion\s*=\s*"([^"]+)"/)
  if matches.length != 1
    abort "::error file=#{file}::Expected exactly one moduleVersion, but found #{matches.length}."
  end

  version = matches.first.first
  if version != package_version
    abort "::error file=#{file}::Update moduleVersion to #{package_version} to match #{pubspec_file}."
  end
  puts "#{file}: #{version}"
end
