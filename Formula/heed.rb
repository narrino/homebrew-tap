# 由 .github/workflows/release.yml 从 packaging/homebrew/Formula/heed.rb.in 渲染生成。
# 不要手工改这个文件；改模板，然后重新发布一个 tag。
require_relative "../lib/custom_download_strategy"

class Heed < Formula
  desc "有证据的 AI 编程经验库（当前只有 version 子命令）"
  homepage "https://github.com/narrino/heed"
  version "0.1.2"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_darwin_arm64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "e1b950ef4f9dbc825d1cd73fd901cedec1168e4dcca79dd93020eb9ef30016ff"
    else
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_darwin_amd64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "983c79875bfc1903c27f17099b54bd40b2f2a7c97ff16e3ec3701ad352ae20cc"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_linux_arm64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "b559f533ad21db5abf25fcab07b5a80967b4b288baba4fe22416a97c58e7b225"
    else
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_linux_amd64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "d34a3c0a465c1f4eaaa6c47af3e616ddd9a31025d6baf877b5b84fbdfb06cc51"
    end
  end

  def install
    bin.install "heed"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/heed version")
  end
end
