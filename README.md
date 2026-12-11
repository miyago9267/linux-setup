# linux-setup

我自己開新 VM 時用的設定腳本。純 bash，clone 下來就能跑，需要什麼在選單裡勾。

## 快速開始

```bash
curl -fsSL https://raw.githubusercontent.com/miyago9267/linux-setup/main/bootstrap.sh | sudo bash
```

`bootstrap.sh` 會裝好 git，把 repo 放到 `/scripts/linux-setup`（已存在就 `git pull`），然後打開選單。選單裡空白鍵勾選、Enter 開始、`q` 離開；按 `q` 什麼都不會裝。跑完記得重開機。

不想看選單：

```bash
# 只跑預設勾選的基礎設定
curl -fsSL https://raw.githubusercontent.com/miyago9267/linux-setup/main/bootstrap.sh | sudo SSH_PORT=2222 TIMEZONE=Asia/Taipei HOSTNAME_NEW=web01 bash -s -- --defaults

# 只裝指定項目
curl -fsSL https://raw.githubusercontent.com/miyago9267/linux-setup/main/bootstrap.sh | sudo bash -s -- --select docker,nodejs
```

已經 clone 過就直接跑 `setup.sh`，參數一樣：

```bash
cd /scripts/linux-setup
./setup.sh --list
sudo ./setup.sh --select ssh-port,ufw
```

## 參數與變數

| 參數 | 說明 |
|---|---|
| 無 | 開選單（`curl \| bash` 時從 `/dev/tty` 讀鍵盤） |
| `--defaults` | 跑預設勾選的項目 |
| `--select a,b` | 只跑指定項目，名稱看 `--list` |
| `--list` | 列出所有項目、預設值、支援平台 |

選完之後只會問勾到的項目需要的值。先設好環境變數就不會問：

| 變數 | 給誰用 |
|---|---|
| `SSH_PORT` | `ssh-port`、`ufw`、`firewalld` |
| `TIMEZONE` | `timezone`，預設 `Asia/Taipei` |
| `HOSTNAME_NEW` | `hostname` |
| `EMAIL` | `acme` |
| `REPO_URL`、`REPO_DIR` | 只有 `bootstrap.sh`，測試時換來源 |

某一步失敗不會停下來，最後會列出哪些成功、哪些失敗。

## 支援平台

只看套件管理器，不看發行版版本。

| 平台 | 測過的映像 | 備註 |
|---|---|---|
| apt | Ubuntu 24.04、Debian 12 | 全部項目都能用 |
| dnf | Rocky 9、Amazon Linux 2023 | 防火牆用 firewalld；SELinux 開著時會自動放行 SSH port |
| pacman | Arch | |

nginx、php8、mariadb、python、nvidia、ufw-docker、cat-motd 目前只有 apt。選單會自動藏起目前平台不支援的項目。

dnf 和 pacman 不會覆蓋系統原本的 `/etc/profile`、bashrc、`sshd_config`；SSH port 寫在 `/etc/ssh/sshd_config.d/00-linux-setup-port.conf`，寫完會跑 `sshd -t`，失敗就還原。

以上都是在容器裡測的，容器沒有 systemd，所以時區、主機名稱、開機服務那幾步沒有實際跑過；SELinux enforcing 和 firewalld 也還沒在真機上驗證。

## 目錄

```text
bootstrap.sh      下載 repo 並執行 setup.sh
setup.sh          選單與項目清單
lib/              共用函式（common.sh）、選單（menu.sh）
scripts/          每個項目一支腳本，可單獨執行，--help 看用途
files/            所有平台都會裝進系統的檔案，路徑對應 /
files-apt/        只裝在 apt 平台的設定檔（profile、bashrc、sshd_config 等）
assets/           個別腳本用的設定檔（nginx、cron、systemd、sysctl、motd）
data/services/    docker compose 服務範例，自己複製後改 .env
```

`files/scripts/` 會裝到主機的 `/scripts/`，其中 `expand-disk-space.sh`（磁碟加大後擴分割區）和 `purge-all-data-and-shutdown.sh` 要自己手動執行。`scripts/install/acme-issue-cert.sh` 需要 Cloudflare 資料，不在選單裡。
