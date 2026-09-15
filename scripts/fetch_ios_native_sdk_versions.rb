#!/usr/bin/env ruby

require "open3"

module IOSNativeSDKVersion
  VERSION = /\d+\.\d+\.\d+/
  private_constant :VERSION

  # 指定されたGitタグのkarte-ios-sdkにおける、指定されたモジュールのバージョンを取得する
  def self.module_version(spm_tag, module_name)
    unless /\A#{VERSION}\z/.match?(spm_tag)
      raise "Expected an SDK tag in x.y.z format, got #{spm_tag.inspect}."
    end
    unless module_name.start_with?("Karte")
      raise "Expected a module name beginning with Karte."
    end

    package_swift_url = "https://raw.githubusercontent.com/plaidev/karte-ios-sdk/#{spm_tag}/Package.swift"
    package_swift_text, curl_stderr_text, curl_process_status = Open3.capture3(
      "curl", "--fail", "--silent", "--show-error", "--location",
      "--connect-timeout", "10", "--max-time", "60", "--retry", "2", package_swift_url
    )
    unless curl_process_status.success?
      raise "Could not fetch #{package_swift_url}: #{curl_stderr_text.strip}"
    end

    # 指定moduleの`.binaryTarget`のURL `https://sdk.karte.io/ios/swiftpm/Core-x.y.z/KarteCore-6a83b84d.xcframework.zip`から`x.y.z`を抽出する（ハッシュなしにも対応）
    package_swift_module_version_matches = package_swift_text.scan(
      %r{^[ \t]*\.binaryTarget\s*\(\s*
        name:\s*"#{Regexp.escape(module_name)}"\s*,\s*
        url:\s*"https://sdk\.karte\.io/ios/swiftpm/#{Regexp.escape(module_name.delete_prefix("Karte"))}-(#{VERSION})/#{Regexp.escape(module_name)}(?:-[0-9a-f]+)?\.xcframework\.zip"\s*,
      }x
    ).flatten
    unless package_swift_module_version_matches.one?
      raise "#{package_swift_url}: expected exactly one #{module_name} binary target with a version URL, got #{package_swift_module_version_matches.inspect}."
    end
    package_swift_module_version_matches.first
  end
end

if $PROGRAM_NAME == __FILE__
  begin
    raise "Usage: ruby #{$PROGRAM_NAME} <spm-tag> <module>" unless ARGV.length == 2
    puts IOSNativeSDKVersion.module_version(ARGV[0], ARGV[1])
  rescue StandardError => exception
    warn exception.message
    exit 1
  end
end
