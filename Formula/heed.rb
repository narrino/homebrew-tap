# 由 .github/workflows/release.yml 从 packaging/homebrew/Formula/heed.rb.in 渲染生成。
# 不要手工改这个文件；改模板，然后重新发布一个 tag。
require_relative "../lib/custom_download_strategy"

class Heed < Formula
  desc "有证据的 AI 编程经验库：卡片库 + 钩子，拦截、补救与检索"
  homepage "https://github.com/narrino/heed"
  version "0.3.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_darwin_arm64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "0e8b75dc93594c30ce975e9aec974af656a56b47b554d7e0f275ac2ea8a3ac1c"
    else
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_darwin_amd64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "1f088c43b408040ee331208b5ae68e38279320301292d287cedf09331effae74"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_linux_arm64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "6f12a9a51bbe7ef326bd0e34dd2ed687db0120aac6d086b7935461f8c29f8b3d"
    else
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_linux_amd64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "24b5cc7890817534eedd4512def99d1f8bd0dfb29ef7196fb492dc84f2b8db93"
    end
  end

  def install
    bin.install "heed"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/heed version")
  end
end
