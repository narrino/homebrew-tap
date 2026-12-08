# 由 .github/workflows/release.yml 从 packaging/homebrew/Formula/heed.rb.in 渲染生成。
# 不要手工改这个文件；改模板，然后重新发布一个 tag。
require_relative "../lib/custom_download_strategy"

class Heed < Formula
  desc "有证据的 AI 编程经验库：卡片库 + 钩子，拦截、补救与检索"
  homepage "https://github.com/narrino/heed"
  version "0.2.1"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_darwin_arm64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "e0e50ccc638cfe379d01162d40943302207e43c741d467e9bb472f342008838a"
    else
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_darwin_amd64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "f2392b5fd74db7125833cabfa3364386daa50c7a41ea3c60c32fe57bcfa2fe79"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_linux_arm64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "6abf90c780bd8d674df3bbbfd6d35dfe314317cd6762ca5a580d696a8945dc51"
    else
      url "https://github.com/narrino/heed/releases/download/v#{version}/heed_#{version}_linux_amd64.tar.gz",
          using: CustomGitHubPrivateRepositoryReleaseDownloadStrategy
      sha256 "0f9aeb7db17fe43b943fe08236e22aa63b8e2105ef91e3e85437321317a298e8"
    end
  end

  def install
    bin.install "heed"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/heed version")
  end
end
