# linux-setup

Ubuntu / Debian 主機的設定檔與設定腳本，純 bash，clone 下來就能用。

## 設定主機

新主機或已設定過的主機都可以執行，重跑會套用目前版本的設定。預設會出現勾選選單，自己選要裝什麼：

```bash
sudo bash -c "$(
    cat <<'BOOTSTRAP'
set -euo pipefail

apt-get update
apt-get install -y ca-certificates curl
script="$(curl -fsSL "https://raw.githubusercontent.com/miyago9267/linux-setup/main/bootstrap.sh?t=$(date +%s%N)")"
bash -c "${script}"
BOOTSTRAP
)"
```

- repo 會 clone 到 `/scripts/linux-setup`（已存在就 `git pull --ff-only`）。
- 選單按鍵：上下或 `j`/`k` 移動，空白切換，`a` 全選，`n` 全不選，`Enter` 開始，`q` 或 `Esc` 取消（取消不會做任何事）。有裝 fzf 就改用 fzf 選單。
- 預設勾選 ★ 標示的 15 個基礎步驟；Docker、Nginx、MariaDB 等其他項目預設不勾。
- 選完會印出將執行的清單，再一次問完被勾選步驟需要的問題（SSH port、時區、主機名稱），然後依序執行。
- 某一步失敗不會中斷，其他步驟照跑，最後列出成功與失敗的摘要，有失敗時以非零結束。
- UFW 只放行 SSH port，不會啟用。
- 完成後請自行重開機。
- 只區分平台（Ubuntu、Debian），不檢查版本；目前只在 Ubuntu 24.04 實測過，Debian 尚未實測。

### 參數

`bootstrap.sh` 與 `setup.sh` 的參數相同，`bootstrap.sh` 會原樣轉給 `setup.sh`：

| 參數 | 用途 |
|---|---|
| （無） | 互動選單，需要 tty；用 `curl ... \| sudo bash` 時改從 `/dev/tty` 讀 |
| `--defaults` | 不出選單，直接執行預設勾選的項目 |
| `--select a,b,c` | 不出選單，只執行指定項目（短名即腳本檔名，例如 `docker`、`ssh-port`） |
| `--list` | 列出所有項目的短名、分類與是否預設，然後結束 |
| `--help` | 說明 |

沒有 tty 又沒給 `--defaults` 或 `--select` 會報錯。透過 curl 傳參數：

```bash
sudo bash -c "$(curl -fsSL https://raw.githubusercontent.com/miyago9267/linux-setup/main/bootstrap.sh)" _ --defaults
curl -fsSL https://raw.githubusercontent.com/miyago9267/linux-setup/main/bootstrap.sh | sudo bash -s -- --select docker,nginx
```

已經 clone 過的話直接執行：

```bash
cd /scripts/linux-setup
sudo ./setup.sh --list
sudo ./setup.sh --select ssh-port,ufw
```

### 不互動執行

設定下列環境變數就不會提問；沒有 tty 又缺值會報錯。只會問被勾選步驟需要的問題。變數寫在 `sudo` 後面即可：

| 變數 | 用途 | 何時會問 |
|---|---|---|
| `SSH_PORT` | sshd 的 port | 選了 `ssh-port` 或 `ufw` |
| `TIMEZONE` | 時區，例如 `Asia/Taipei` | 選了 `timezone` |
| `HOSTNAME_NEW` | 主機名稱 | 選了 `hostname` |
| `EMAIL` | acme.sh 帳號 email | 選了 `acme` |
| `REPO_URL`、`REPO_DIR` | 只給 `bootstrap.sh`，覆寫 repo 來源與存放位置（測試用） | |

```bash
sudo SSH_PORT=2222 TIMEZONE=Asia/Taipei HOSTNAME_NEW=web01 bash -c "$(curl -fsSL https://raw.githubusercontent.com/miyago9267/linux-setup/main/bootstrap.sh)" _ --defaults
```

沒有 systemd 的環境（例如容器）會略過時區、主機名稱、rc-local 與 THP 服務的啟用並印出警告。

## 單獨執行腳本

`scripts/` 下的腳本都能單獨執行，需要 root，`--help` 印出用途：

```bash
cd /scripts/linux-setup
sudo scripts/install/docker.sh --help
```

★ 為選單預設勾選的步驟，也是 `--defaults` 會執行的步驟（依序）。其餘項目要在選單勾選或用 `--select` 指定。`install/acme-issue-cert.sh` 需要輸入 Cloudflare 資料，不在選單內，要自己執行。

| 腳本 | 用途 |
|---|---|
| `install/base-packages.sh` ★ | 基本套件，並移除 open-vm-tools |
| `system/install-files.sh` ★ | 把 `files/` 的 `etc`、`root`、`scripts` 同步到 `/etc`、`/root`、`/scripts` |
| `security/ssh-port.sh` ★ | 設定 sshd 的 port |
| `install/ldu.sh` ★ | 安裝 `ldu` |
| `security/ufw.sh` ★ | UFW 關閉 IPv6、放行 SSH port（不啟用） |
| `system/locale.sh` ★ | 設定 en_US.UTF-8 |
| `system/timezone.sh` ★ | 設定時區 |
| `system/hostname.sh` ★ | 設定主機名稱 |
| `install/shfmt.sh` ★ | 依 CPU 架構安裝 shfmt |
| `system/rc-local.sh` ★ | 啟用 rc-local，開機時執行 `ensure-ssh-host-keys.sh` |
| `install/7zip.sh` ★ | 7-Zip |
| `install/cat-motd.sh` ★ | 貓咪 MOTD |
| `tuning/disable-ipv6.sh` ★ | 用 sysctl 關閉 IPv6 |
| `system/disable-motds.sh` ★ | 關閉預設的 MOTD 腳本 |
| `tuning/thp-service.sh` ★ | 安裝並啟用 setup-thp 服務 |
| `install/extra-packages.sh` | 編譯與監控用的額外套件 |
| `install/docker.sh` | Docker Engine |
| `install/ufw-docker.sh` | ufw-docker |
| `install/nginx.sh`、`install/nginx-legacy.sh` | 編譯安裝 Nginx（見下） |
| `install/acme.sh`、`install/acme-issue-cert.sh` | acme.sh、用 Cloudflare DNS 簽發憑證 |
| `install/nodejs.sh`、`install/python.sh`、`install/php8.sh` | Node.js 24、Python 3.12、PHP 8.4 |
| `install/mariadb.sh` | MariaDB 11.7.2 |
| `install/nvidia-dependencies.sh` | NVIDIA 驅動與 CUDA（僅 x86_64） |
| `install/cron-scripts.sh` | 逐一詢問並安裝 `assets/etc/cron.daily` 的排程 |
| `system/upgrade-packages.sh` | 更新並升級 apt 套件 |

設定主機時會把 `files/scripts/` 裝到 `/scripts/`：`ensure-ssh-host-keys.sh`、`expand-disk-space.sh`、`upgrade-packages.sh`、`purge-all-data-and-shutdown.sh`。`expand-disk-space.sh` 要自己執行。

架構：`install/nvidia-dependencies.sh` 只支援 x86_64，其餘腳本支援 amd64 與 arm64。

## 目錄

- `files/`：設定主機時一定會裝進系統的檔案，路徑對應 `/`。
- `assets/`：個別腳本才會用到的設定檔（nginx、cron.daily、systemd、sysctl、motd）。
- `lib/common.sh`：腳本共用函式。
- `lib/menu.sh`：`setup.sh` 的勾選選單。
- `data/services/`：docker compose 服務範例（MariaDB、MongoDB、Dragonfly 等），自行複製後改 `.env` 使用。

## 安裝 Nginx

```bash
sudo scripts/install/nginx.sh          # 含 HTTP/3
sudo scripts/install/nginx-legacy.sh   # 不含 HTTP/3，相容較舊的系統
```

> [!IMPORTANT]
> 只用在全新的系統。
