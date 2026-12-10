# linux-setup

Ubuntu 24.04 主機的設定檔與設定腳本，純 bash，clone 下來就能用。

## 設定主機

新主機或已設定過的主機都可以執行，重跑會套用目前版本的設定：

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
- 一開始會問完三個問題：SSH port、時區（預設 `Asia/Taipei`）、主機名稱（預設目前名稱），從 `/dev/tty` 讀取。
- UFW 只放行 SSH port，不會啟用。
- 完成後請自行重開機。
- 目前只支援 Ubuntu 24.04，其他版本會直接報錯。

### 不互動執行

設定下列環境變數就不會提問；沒有 tty 又缺值會報錯。變數寫在 `sudo` 後面即可：

| 變數 | 用途 |
|---|---|
| `SSH_PORT` | sshd 的 port |
| `TIMEZONE` | 時區，例如 `Asia/Taipei` |
| `HOSTNAME_NEW` | 主機名稱 |
| `REPO_URL`、`REPO_DIR` | 只給 `bootstrap.sh`，覆寫 repo 來源與存放位置（測試用） |

```bash
sudo SSH_PORT=2222 TIMEZONE=Asia/Taipei HOSTNAME_NEW=web01 bash -c "$(curl -fsSL https://raw.githubusercontent.com/miyago9267/linux-setup/main/bootstrap.sh)"
```

沒有 systemd 的環境（例如容器）會略過時區、主機名稱、rc-local 與 THP 服務的啟用並印出警告。

## 單獨執行腳本

`scripts/` 下的腳本都能單獨執行，需要 root，`--help` 印出用途：

```bash
cd /scripts/linux-setup
sudo scripts/install/docker.sh --help
```

★ 為設定主機時會執行的步驟（依序）。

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

`setup.sh` 會把 `files/scripts/` 裝到 `/scripts/`：`ensure-ssh-host-keys.sh`、`expand-disk-space.sh`、`upgrade-packages.sh`、`purge-all-data-and-shutdown.sh`。`expand-disk-space.sh` 要自己執行。

架構：`install/nvidia-dependencies.sh` 只支援 x86_64，其餘腳本支援 amd64 與 arm64。

## 目錄

- `files/`：設定主機時一定會裝進系統的檔案，路徑對應 `/`。
- `assets/`：個別腳本才會用到的設定檔（nginx、cron.daily、systemd、sysctl、motd）。
- `lib/common.sh`：腳本共用函式。
- `data/services/`：docker compose 服務範例（MariaDB、MongoDB、Dragonfly 等），自行複製後改 `.env` 使用。

## 安裝 Nginx

```bash
sudo scripts/install/nginx.sh          # 含 HTTP/3
sudo scripts/install/nginx-legacy.sh   # 不含 HTTP/3，相容較舊的系統
```

> [!IMPORTANT]
> 只用在全新的系統。
