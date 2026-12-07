# 由 .github/workflows/release.yml 从 packaging/homebrew/Formula/heed.rb.in 渲染生成。
# 不要手工改这个文件；改模板，然后重新发布一个 tag。
require_relative "../lib/custom_download_strategy"

class Heed < Formula
  desc "有证据的 AI 编程经验库（当前只有 version 子命令）"
  homepage "https://github.com/narrino/heed"
  version "0.1.1"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_darwin_arm64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "67506d60906ae1ee649f17391298511a36d249ea433f371b1fb03a652289e794"
    else
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_darwin_amd64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "12d65b8fdc5d7aec8a2c34b8e8f5cdc837ff2a92fce163b2f249be62e3061fd9"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_linux_arm64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "fc1ecc7ea47649a66de840bc65dc575a7622980e067b95a80ed24fec6353dcb8"
    else
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_linux_amd64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "33de2f4bec2cb5a0b9dca4ab54f87a633cbb2e9e7b4eb0afe786488485a385c4"
    end
  end

  def install
    bin.install "heed"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/heed version")
  end
end
