cask "solomd" do
  # Homebrew can evaluate a cask several times in one upgrade. Keep the last
  # valid response across runs, even when the Homebrew download cache is cleared.
  cache = Pathname(Dir.home)/"Library/Caches/homebrew-solomd/latest.json"
  installed = @cask.installed_version
  parse_release = lambda do |body|
    release = JSON.parse(body)
    next unless release.is_a?(Hash) && !release["draft"] && !release["prerelease"]

    number = release["tag_name"].to_s[/\Av(\d+\.\d+\.\d+)\z/, 1]
    next unless number && release["assets"].is_a?(Array)
    next if installed && ::Version.new(number) < ::Version.new(installed)

    filename = "SoloMD_#{number}_universal.dmg"
    asset = release["assets"].find { |item| item.is_a?(Hash) && item["name"] == filename }
    digest = asset&.dig("digest").to_s[/\Asha256:([a-f0-9]{64})\z/, 1]
    [number, digest] if digest
  rescue JSON::ParserError
    nil
  end

  cached = parse_release.call(cache.read) if cache.file?
  resolved = cached if cached && cache.mtime > Time.now - 300
  unless resolved
    response = ::Utils::Curl.curl_output(
      "--fail", "https://api.github.com/repos/zhitongblog/solomd/releases/latest",
      connect_timeout: 4, max_time: 10, retries: 0,
    )
    resolved = parse_release.call(response.stdout) if response.success?
    if resolved
      begin
        cache.dirname.mkpath
        cache.atomic_write(response.stdout)
      rescue SystemCallError => e
        opoo "Could not cache the SoloMD release: #{e.message}"
      end
    elsif cached
      opoo "SoloMD release lookup failed. Using cached version #{cached.first}."
      resolved = cached
    else
      raise "No usable SoloMD release or cached checksum. Check GitHub connectivity and retry."
    end
  end

  version resolved.first
  sha256 resolved.last

  url "https://github.com/zhitongblog/solomd/releases/download/v#{version}/SoloMD_#{version}_universal.dmg"
  name "SoloMD"
  desc "Markdown editor and bridge to your LLM"
  homepage "https://solomd.app/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :big_sur

  app "SoloMD.app"

  zap trash: [
    "~/Library/Application Support/app.solomd",
    "~/Library/Caches/app.solomd",
    "~/Library/Caches/homebrew-solomd",
    "~/Library/Preferences/app.solomd.plist",
    "~/Library/Saved Application State/app.solomd.savedState",
    "~/Library/WebKit/app.solomd",
  ]
end
