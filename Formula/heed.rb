# 由 .github/workflows/release.yml 从 packaging/homebrew/Formula/heed.rb.in 渲染生成。
# 不要手工改这个文件；改模板，然后重新发布一个 tag。
require_relative "../lib/custom_download_strategy"

class Heed < Formula
  desc "有证据的 AI 编程经验库（当前只有 version 子命令）"
  homepage "https://github.com/narrino/heed"
  version "0.1.3"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_darwin_arm64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "4abcaf509fbf197a0cdb29e56a2c6bc0ddfbc9f92417bcb6859dd0693d7620c4"
    else
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_darwin_amd64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "54e46f0a52eb674229301b2bb3acb95c58c008da3f7b2e9d98975f0426b79a9f"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_linux_arm64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "3e4ec6eeeb36f1737380ef8b03b0a7a7d3f72fbf14c41d2dae3d64f50df5884d"
    else
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_linux_amd64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "31369117c7e2ba34f660172915b1b23372e462d975a5b9568967e0fdbc3395c4"
    end
  end

  def install
    bin.install "heed"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/heed version")
  end
end
