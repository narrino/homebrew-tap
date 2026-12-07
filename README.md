# narrino/homebrew-tap

narrino 组织的 Homebrew tap（`brew tap narrino/tap`）。

| Formula | 说明 | 源码仓库 |
| :--- | :--- | :--- |
| **heed** | 有证据的 AI 编程经验库（当前只有 `heed version`） | `narrino/heed` |

## 安装

### 1. Tap 这个仓库

```bash
brew tap narrino/tap
```

### 2. 认证（私有 release 需要）

`narrino/heed` 是私有仓库，release 的产物匿名下载不到，`brew` 需要 GitHub 凭据。
已经装过 GitHub CLI 的话会自动生效：

```bash
gh auth login
```

或者在 `~/.zshrc` 里放一个带 `repo` 权限的令牌：

```bash
export HOMEBREW_GITHUB_API_TOKEN="ghp_xxx"
```

### 3. 安装

```bash
brew install heed
brew install narrino/tap/heed   # 等价写法
```

### 4. 验证

```bash
heed version
```

## 公式是怎么更新的

`narrino/heed` 的 `.github/workflows/release.yml` 在发布新 tag（`v*`）之后，
用仓库里的模板 `packaging/homebrew/Formula/heed.rb.in` 渲染出 `Formula/heed.rb`，
连同各平台的 sha256 一起提交到这里。**不要手工改这个文件**。
