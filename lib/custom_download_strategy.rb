require "download_strategy"
require "json"
require "net/http"
require "uri"

# 从**私有** GitHub 仓库的 release 下载资产。
#
# Homebrew 自带的下载策略只支持公开的 GitHub release，所以私有仓库要用这个自定义策略。
#
# 令牌来源（按顺序）：
#   1. HOMEBREW_GITHUB_API_TOKEN
#   2. GITHUB_TOKEN
#   3. 之前缓存在 brew cache 里的令牌
#   4. macOS 钥匙串里 `gh auth login` 存的凭据
#   5. `gh auth token`
#
# 注意：brew 的**下载子进程跑在 macOS 沙箱里**，读不到 ~/Library/Keychains，
# 所以第 4、5 步只能在父进程里成功。父进程拿到令牌后会写进 brew cache，
# 沙箱里的子进程再从 cache 读（cache 目录在沙箱里是可读可写的）。
#
# 缓存里的令牌过期时（GitHub 返回 401/403），会丢掉缓存重新取一次，不会卡死。
class CustomGitHubPrivateRepositoryReleaseDownloadStrategy < CurlDownloadStrategy
  USER_AGENT = "Homebrew/heed-tap".freeze
  TOKEN_CACHE_NAME = "heed-github-token".freeze
  OPEN_TIMEOUT = 10
  READ_TIMEOUT = 30

  # GitHub 拒绝了令牌：可能是过期或被撤销。
  class TokenRejected < CurlDownloadStrategyError; end

  def initialize(url, name, version, **meta)
    super
    parse_url_pattern
    @github_token = resolve_token
    if @github_token.to_s.empty?
      raise CurlDownloadStrategyError,
            "需要 HOMEBREW_GITHUB_API_TOKEN 环境变量，或者先执行 `gh auth login`"
    end

    write_cached_token(@github_token)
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
    response = github_get(
      "/repos/#{@owner}/#{@repo}/releases/assets/#{asset_id}",
      accept: "application/octet-stream"
    )
    location = response["location"]
    return location unless location.nil?

    raise CurlDownloadStrategyError,
          "下载 #{@owner}/#{@repo}@#{@tag} 的 #{@filename} 失败: HTTP #{response.code}"
  end

  def asset_id
    @asset_id ||= resolve_asset_id
  end

  def resolve_asset_id
    response = github_get(
      "/repos/#{@owner}/#{@repo}/releases/tags/#{@tag}",
      accept: "application/vnd.github+json"
    )
    unless response.is_a?(Net::HTTPSuccess)
      raise CurlDownloadStrategyError,
            "读不到 release #{@owner}/#{@repo}@#{@tag}: HTTP #{response.code}（令牌要能读这个私有仓库）"
    end

    assets = JSON.parse(response.body).fetch("assets", [])
    asset = assets.find { |item| item["name"] == @filename }
    raise CurlDownloadStrategyError, "release #{@tag} 里没有资产 #{@filename}" if asset.nil?

    asset["id"]
  end

  # 调 GitHub API。令牌被拒时换一个再试一次。
  def github_get(path, accept:)
    attempts = 0
    begin
      attempts += 1
      response = request_json(path, accept: accept)
      if [401, 403].include?(response.code.to_i)
        raise TokenRejected, "GitHub 拒绝了令牌（HTTP #{response.code}）"
      end

      response
    rescue TokenRejected
      raise if attempts > 1

      refresh_token
      retry
    end
  end

  def request_json(path, accept:)
    uri = URI("https://api.github.com#{path}")
    request = Net::HTTP::Get.new(uri)
    request["Accept"] = accept
    request["Authorization"] = "Bearer #{@github_token}"
    request["User-Agent"] = USER_AGENT

    Net::HTTP.start(
      uri.hostname, uri.port,
      use_ssl: true, open_timeout: OPEN_TIMEOUT, read_timeout: READ_TIMEOUT
    ) { |http| http.request(request) }
  end

  def resolve_token
    from_env = ENV["HOMEBREW_GITHUB_API_TOKEN"]
    from_env = ENV["GITHUB_TOKEN"] if from_env.to_s.empty?
    return from_env unless from_env.to_s.empty?

    cached = read_cached_token
    return cached unless cached.empty?

    fresh = token_from_keychain
    fresh = token_from_gh if fresh.empty?
    fresh
  end

  # 缓存令牌失效后重新取：只走钥匙串和 gh，不再读缓存。
  def refresh_token
    drop_cached_token
    fresh = token_from_keychain
    fresh = token_from_gh if fresh.empty?
    if fresh.empty?
      raise CurlDownloadStrategyError,
            "GitHub 令牌已失效，而且重新获取失败：先执行 `gh auth login`，" \
            "或设置 HOMEBREW_GITHUB_API_TOKEN"
    end

    @github_token = fresh
    write_cached_token(fresh)
  end

  # brew cache 目录在下载沙箱里是可读可写的，所以用它传递令牌。
  def token_cache_path
    Pathname.new(HOMEBREW_CACHE.to_s) + TOKEN_CACHE_NAME
  end

  def read_cached_token
    path = token_cache_path
    return "" unless path.file?

    path.read.strip
  rescue SystemCallError
    ""
  end

  def write_cached_token(token)
    return if token.to_s.empty?

    path = token_cache_path
    return if path.file? && path.read.strip == token

    path.dirname.mkpath
    path.write(token)
    path.chmod(0o600)
  rescue SystemCallError
    nil
  end

  def drop_cached_token
    path = token_cache_path
    path.delete if path.file?
  rescue SystemCallError
    nil
  end

  # 钥匙串里 `gh auth login` 存的凭据。
  #
  # brew 的下载子进程在沙箱里读不到钥匙串（报 Operation not permitted），
  # 所以这一步通常只有父进程能成功。
  def token_from_keychain
    raw = `/usr/bin/security find-generic-password -s "gh:github.com" -w 2>/dev/null`.strip
    return "" if raw.empty?

    if raw.start_with?("go-keyring-base64:")
      decoded = raw.sub("go-keyring-base64:", "").unpack1("m").strip
      return decoded unless decoded.empty?
    end

    raw
  end

  # 用 gh CLI 拿令牌：先找 PATH 里的 gh，再找几个常见安装位置。
  def token_from_gh
    candidates = ENV["PATH"].to_s.split(File::PATH_SEPARATOR).map { |dir| File.join(dir, "gh") }
    candidates += ["/opt/homebrew/bin/gh", "/usr/local/bin/gh", File.expand_path("~/.local/bin/gh")]

    candidates.uniq.each do |path|
      next unless File.executable?(path)

      token = `#{path} auth token 2>/dev/null`.strip
      return token unless token.empty?
    end

    ""
  end
end
