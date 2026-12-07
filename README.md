# narrino/homebrew-tap

narrino 组织的 Homebrew tap（`brew tap narrino/tap`）。

| Formula | 说明 | 源码仓库 |
| :--- | :--- | :--- |
| **heed** | 有证据的 AI 编程经验库（当前只有 `heed version`） | `narrino/heed` |

## 安装

```bash
brew tap narrino/tap
brew trust narrino/tap      # Homebrew 7 要求：第三方 tap 必须显式信任
brew install heed
```

`brew install narrino/tap/heed` 等价。

### 私有 release 需要 GitHub 凭据

`narrino/heed` 是私有仓库，release 的产物匿名下载不到。tap 自带
`lib/custom_download_strategy.rb`，按下面的顺序找令牌：

1. `HOMEBREW_GITHUB_API_TOKEN`
2. `GITHUB_TOKEN`
3. `~/Library/Caches/Homebrew/heed-github-token`（上次成功下载时缓存的）
4. macOS 钥匙串里 `gh auth login` 存的凭据
5. `gh auth token`

已经装过 GitHub CLI 并登录过的话，什么都不用配。

否则放一个带 `repo`（只读即可）权限的令牌：

```bash
export HOMEBREW_GITHUB_API_TOKEN="ghp_xxx"   # 写进 ~/.zshrc
```

### 为什么要缓存令牌

Homebrew 7 把**下载**放在 macOS 沙箱里跑，沙箱读不到 `~/Library/Keychains`，
也读不到 `gh` 的配置。所以父进程拿到令牌后写到 brew cache（权限 0600），
沙箱里的下载子进程从 cache 读。删掉缓存文件不影响下次安装（会重新取一次）：

```bash
rm -f ~/Library/Caches/Homebrew/heed-github-token
```

## 验证

```bash
heed version
heed version --json
```

## 这个仓库是自动维护的

`Formula/heed.rb`、`lib/custom_download_strategy.rb`、`README.md` 三个文件由
`narrino/heed` 的 `.github/workflows/release.yml` 在发布 `v*` tag 后从
`packaging/homebrew/` 渲染并提交。**不要在这里手工改**，改了下次发布会覆盖。
