require "download_strategy"
require "json"
require "net/http"
require "uri"

# 从**私有** GitHub 仓库的 release 下载资产。
#
# Homebrew 自带的下载策略只支持公开的 GitHub release，所以私有仓库要用这个自定义策略。
# 认证顺序：
#   1. HOMEBREW_GITHUB_API_TOKEN
#   2. GITHUB_TOKEN
#   3. macOS 钥匙串里 `gh auth login` 存的凭据
#   4. `gh auth token`
class CustomGitHubPrivateRepositoryReleaseDownloadStrategy < CurlDownloadStrategy
  USER_AGENT = "Homebrew/heed-tap".freeze

  def initialize(url, name, version, **meta)
    super
    parse_url_pattern
    set_github_token
  end

  def parse_url_pattern
    pattern = %r{\Ahttps://github\.com/([^/]+)/([^/]+)/releases/download/([^/]+)/(\S+)\z}
    match = @url.match(pattern)
    raise CurlDownloadStrategyError, "无法识别的 GitHub release 地址: #{@url}" if match.nil?

    @owner = match[1]
    @repo = match[2]
    @tag = match[3]
    @filename = match[4]
  end

  # 最终下载地址是 GitHub 签名过的临时地址，不需要（也不能）再带 Authorization 头。
  def download_url
    @download_url ||= resolve_asset_url
  end

  private

  def _fetch(url:, resolved_url:, timeout: nil, **options)
    curl_download download_url, to: temporary_path, timeout: timeout
  end

  def resolve_asset_url
    uri = URI("https://api.github.com/repos/#{@owner}/#{@repo}/releases/assets/#{asset_id}")
    request = Net::HTTP::Get.new(uri)
    request["Accept"] = "application/octet-stream"
    request["Authorization"] = "Bearer #{@github_token}"
    request["User-Agent"] = USER_AGENT

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |http| http.request(request) }
    location = response["location"]
    if location.nil?
      raise CurlDownloadStrategyError,
            "下载 #{@owner}/#{@repo}@#{@tag} 的 #{@filename} 失败: HTTP #{response.code}"
    end

    location
  end

  def asset_id
    @asset_id ||= resolve_asset_id
  end

  def resolve_asset_id
    uri = URI("https://api.github.com/repos/#{@owner}/#{@repo}/releases/tags/#{@tag}")
    request = Net::HTTP::Get.new(uri)
    request["Accept"] = "application/vnd.github+json"
    request["Authorization"] = "Bearer #{@github_token}"
    request["User-Agent"] = USER_AGENT

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |http| http.request(request) }
    unless response.is_a?(Net::HTTPSuccess)
      raise CurlDownloadStrategyError,
            "读不到 release #{@owner}/#{@repo}@#{@tag}: HTTP #{response.code}（需要对该私有仓库的读权限）"
    end

    assets = JSON.parse(response.body).fetch("assets", [])
    asset = assets.find { |item| item["name"] == @filename }
    if asset.nil?
      raise CurlDownloadStrategyError, "release #{@tag} 里没有资产 #{@filename}"
    end

    asset["id"]
  end

  def set_github_token
    @github_token = ENV["HOMEBREW_GITHUB_API_TOKEN"]
    @github_token = ENV["GITHUB_TOKEN"] if @github_token.to_s.empty?
    @github_token = nil if @github_token.to_s.empty?

    if @github_token.nil?
      keychain = `/usr/bin/security find-generic-password -s "gh:github.com" -w 2>/dev/null`.strip
      if keychain.start_with?("go-keyring-base64:")
        @github_token = keychain.sub("go-keyring-base64:", "").unpack1("m").strip
      elsif !keychain.empty?
        @github_token = keychain
      end
    end

    if @github_token.nil?
      ["/opt/homebrew/bin/gh", "/usr/local/bin/gh", File.expand_path("~/.local/bin/gh")].each do |path|
        next unless File.executable?(path)

        token = `#{path} auth token 2>/dev/null`.strip
        unless token.empty?
          @github_token = token
          break
        end
      end
    end

    return unless @github_token.nil?

    raise CurlDownloadStrategyError,
          "需要 HOMEBREW_GITHUB_API_TOKEN 环境变量，或者先执行 `gh auth login`"
  end
end
