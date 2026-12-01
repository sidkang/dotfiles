# dotfiles

jj 管版本，`mise dot` 管部署。根 `mise.toml` 保存部署映射；各应用的安装要求和操作放在自己的目录。

## 新 Mac 恢复

每项先检查，缺少才安装；一项验证通过再继续。不改默认 shell，不在安装时部署配置、登录账号或启动服务。

1. **系统前置**：`xcode-select -p` 未配置时，在桌面运行 `xcode-select --install`，完成后检查 `git --version`。Homebrew 未安装时用[官方安装器](https://brew.sh/)，再检查 `/opt/homebrew/bin/brew --version`。Apple Silicon 上如果 SSH 找不到 `brew`，先用绝对路径或在当前会话执行 `eval "$(/opt/homebrew/bin/brew shellenv)"`。
2. **恢复入口**：`brew install git jj mise`。检查三个版本，确认 mise 满足根 `mise.toml` 的 `min_version`。将仓库检出到 `~/config/dotfiles`，审查后再运行 `mise trust`。
3. **命令行工作底座**：按下面的能力逐批安装，不为首轮恢复执行整份 Fish 或 Pi 安装任务。

   | 能力 | 首轮 Homebrew 软件 |
   |---|---|
   | 仓库操作与发布检查 | `gh`、`hunk`、`gitleaks` |
   | Shell、搜索与编辑 | `fish`、`starship`、`zoxide`、`neovim`、`ripgrep`、`fd`、`bat`、`eza` |
   | 脚本、迁移与磁盘检查 | `node`、`python`、`uv`、`yq`、`rsync`、`smartmontools` |
   | AI 与密码库 | `pi-coding-agent`、`rbw`、`pinentry-mac` |

   只补表中的包可用 `brew install <package ...>`；安装后先检查命令版本，再按应用预览和部署配置。`pi` 不依赖 zmx；需要 `zpi` 才单独运行 `mise zmx:install`。`rbw` 的账号和密码库在本机另行配置。
4. **桌面底座**：Rex 本体手动安装，仓库只管字体依赖与配置。Chrome 如需安装，用 `mise apps:install google-chrome`。在桌面验证启动及权限，不把设备权限或账号状态复制进仓库。

### Mac App Store 底座

不随 Homebrew 应用任务安装。先在桌面登录 App Store；确认本机缺少且当前账户已获取的应用，再从 App Store 安装，或用 `mas install <ID>` 逐项恢复。Safari 扩展装好后还需在 Safari 中启用。

| 类别 | 应用（App Store ID） |
|---|---|
| 开发 | Xcode（完整版）`497799835` |
| Safari 扩展 | Tampermonkey `6738342400`、uBlacklist for Safari `1547912640`、uBlock Origin Lite `6745342698`、Vimlike `1584519802` |
| 创作 | Final Cut Pro `424389933`、Compressor `424390742`、Motion `434290957`、Logic Pro `634148309`、Pixelmator Pro `1289583905` |
| 日常工具 | Bitwarden `1352778147`、Bob `1630034110`、Keka `470158793`、Xnip `1221250572`、Actions `1586435171`、PDF Viewer `1120099014`、Dictionaries `1380563956` |
| 沟通与远程 | 微信 `836500024`、Telegram `747648890`、Windows App `1295203466` |

## 按应用操作

每个应用包含：

- `Brewfile`：该应用的安装依赖，共享依赖由各使用方重复声明，Homebrew 去重。
- `tasks.toml`：该应用独立的安装、部署和维护任务。

以 Goku 为例：

```sh
# 先看依赖，再看命令与实际部署差异；这些步骤都不安装。
less goku/Brewfile
mise run --dry-run goku:install
mise goku:plan

# 按需要分别执行，没有自动串联。
mise goku:install
mise goku:apply
```

其他应用使用相同的 `<app>:install`、`<app>:plan`、`<app>:apply` 命名。没有配置的软件不单独建目录：命令行工具在 `tools/Brewfile`，GUI 应用在 `apps/Brewfile`，用 `mise tools:install` / `mise apps:install` 安装全部，或追加名称只装指定项（如 `mise tools:install go rustup`）。`mise tasks` 查看全部任务。

**不要为了单个配置运行全量 bootstrap 或通配符安装任务。** 没有全局包安装 hook，也没有通用 bootstrap 初始化任务。`mise dot apply` 不带目标仍会部署全部映射，日常优先用应用的 `:plan` / `:apply`。

系统包只调用真正的 `brew bundle install --no-upgrade`。缺少 Homebrew、安装失败或 tap 未获信任时停止，不使用 mise 的 Homebrew 后端，不自动信任 tap，不切换安装器。任务执行、`mise exec` 和命令缺失均禁止自动安装工具。显式运行 `mise install` 仍是安装行为，不属于检查。

每个应用只维护一份 `Brewfile`，包含该配置所用的安装依赖，不再区分默认和 extras。`:install` 会安装该文件里的全部项目，执行前先审查；只补某一项时可直接用 `brew install <package>`。

## 配置与维护

多数配置是软链接，编辑源文件会立即影响本机。新增文件或改映射后，先运行对应应用的 `:plan`，再选择 `:apply`。遇到目标冲突先处理，不加 `--force`。

下列操作与部署分开，必须显式执行：

| 任务 | 副作用 |
|---|---|
| `mise bat:cache` | 重建 Bat 缓存 |
| `mise hammerspoon:setup` | 修改 Hammerspoon 的 `MJConfigFile` 偏好 |
| `mise pi:extensions` | 更新 Pi 扩展，可能执行 npm 生命周期脚本，要求确认 |

安装任务本身也可能执行 Homebrew formula/cask 的安装脚本；应用首次启动还可能由 Lazy、Mason、SpoonInstall 等下载插件。任务拆分不代表这些操作天然安全。

- 新增程序：建 `<app>/Brewfile` 和 `<app>/tasks.toml`；有配置部署时在根 `[dotfiles]` 增加映射。不要把安装元数据部署到应用配置目录。
- Node、Go、uv 默认由 Homebrew 提供；mise 只保留需要时由项目显式选择的旧版 Node。其他现有 mise 工具选择见 `mise/config.toml`，不随任务自动安装。
- **IPython**：Fish 设置 `IPYTHONDIR=~/.config/ipython`；只部署默认 profile 的配置，历史数据库和其他运行状态留在本机。启动时尝试加载 `icecream.ic`，未安装则跳过。
- pi 的 `subagent-manager/` 使用复制；本机修改后用 `mise dot add ~/.config/pi/agent/subagent-manager` 收回仓库。部署前检查，不自动覆盖。
- SSH 配置和密钥只在本地维护，不归档、部署或与仓库同步。
- `mise dot unapply` 不会恢复部署前的文件。

依赖审计及待决定项见 [DEPENDENCIES.md](DEPENDENCIES.md)。纳管例外和私有数据边界见 [CONFIG-POLICY.md](CONFIG-POLICY.md)。

## 发布

```sh
jj status
jj diff
# 若缺少检查依赖，先审查 scripts/Brewfile，再显式 mise scripts:install。
mise check                 # 任务校验、工作树及历史泄密扫描
jj commit -m "feat(<程序>): ..."
jj bookmark move master --to @-
jj git push
```

私有文件先加入 `.gitignore`，再运行 jj。泄密检查直接使用已有 `gitleaks`，不自动安装。

## 获取更新

rebase 会影响已链接的配置，先审查差异并确认，再执行变基：

```sh
jj git fetch
jj log -r '@-..master'
jj diff --from @- --to master
# 确认后才执行 jj rebase -d master
# 根据实际变更选择相应 <app>:plan / :install / :apply。
```

## 第三方内容

`bat/themes/Catppuccin Latte.tmTheme` 来自 https://github.com/catppuccin/bat ，Copyright (c) 2021 Catppuccin，MIT License。
