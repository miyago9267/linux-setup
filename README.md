# linux-setup

Linux 主機初始化與設定腳本集。以 Bash 撰寫，無其他執行期依賴；clone 後即可執行，並透過互動式選單選擇要套用的項目。

## 安裝

```bash
curl -fsSL https://raw.githubusercontent.com/miyago9267/linux-setup/main/bootstrap.sh | sudo bash
```

`bootstrap.sh` 依序執行下列動作：

1. 確認以 root 身分執行，否則中止。
2. 以平台的套件管理器安裝 `ca-certificates` 與 `git`。
3. 將本 repo clone 至 `/scripts/linux-setup`；該目錄已存在時改為執行 `git pull --ff-only`。
4. 執行 `setup.sh`，並原樣傳遞所有參數。

`setup.sh` 預設顯示勾選選單，按鍵如下：

| 按鍵 | 動作 |
|---|---|
| `↑` `↓` 或 `k` `j` | 移動游標 |
| `Space` | 切換勾選 |
| `a` / `n` | 全選 / 全不選 |
| `Enter` | 執行已勾選項目 |
| `q` 或 `Esc` | 離開，不執行任何項目 |

系統已安裝 `fzf` 時改用 `fzf` 介面。執行完畢後應重新開機，以套用 sshd、THP 服務與開機腳本的變更。

## 參數

`bootstrap.sh` 與 `setup.sh` 接受相同參數。

| 參數 | 說明 |
|---|---|
| （無） | 顯示互動式選單。標準輸入非終端機時改由 `/dev/tty` 讀取。 |
| `--defaults` | 不顯示選單，執行所有預設勾選的項目。 |
| `--select <名稱,...>` | 不顯示選單，僅執行指定項目。名稱以逗號分隔，可用名稱見 `--list`。 |
| `--list` | 列出所有項目的名稱、分類、預設狀態與支援平台後結束。 |
| `--help` | 顯示用法後結束。 |

無可用終端機且未指定 `--defaults` 或 `--select` 時，`setup.sh` 以非零狀態結束。

透過管線執行時，以 `bash -s --` 傳遞參數：

```bash
curl -fsSL https://raw.githubusercontent.com/miyago9267/linux-setup/main/bootstrap.sh | sudo bash -s -- --select docker,nodejs
```

已 clone 的主機可直接執行 `setup.sh`：

```bash
cd /scripts/linux-setup
sudo ./setup.sh --select ssh-port,ufw
```

## 環境變數

項目選定後，`setup.sh` 僅詢問已選項目所需的值。下列環境變數已設定時不再詢問；無終端機且缺少必要值時以非零狀態結束。

| 變數 | 使用項目 | 說明 |
|---|---|---|
| `SSH_PORT` | `ssh-port`、`ufw`、`firewalld` | sshd 監聽的 port，範圍 1–65535 |
| `TIMEZONE` | `timezone` | IANA 時區名稱，預設 `Asia/Taipei` |
| `HOSTNAME_NEW` | `hostname` | 主機名稱，預設為目前值 |
| `EMAIL` | `acme` | acme.sh 註冊帳號 |
| `REPO_URL` | `bootstrap.sh` | repo 來源，預設為本 repo 的 GitHub URL |
| `REPO_DIR` | `bootstrap.sh` | repo 存放路徑，預設 `/scripts/linux-setup` |

非互動執行範例：

```bash
curl -fsSL https://raw.githubusercontent.com/miyago9267/linux-setup/main/bootstrap.sh \
  | sudo SSH_PORT=2222 TIMEZONE=Asia/Taipei HOSTNAME_NEW=web01 bash -s -- --defaults
```

## 執行行為

- 項目依 `setup.sh` 內定義的順序執行，與勾選順序無關。
- 單一項目失敗時繼續執行其餘項目；全部結束後列出成功與失敗的項目，存在失敗項目時以非零狀態結束。
- 所有項目可重複執行，重複執行的結果與首次執行相同。
- 防火牆項目（`ufw`、`firewalld`）僅新增 SSH port 的放行規則，不啟用防火牆。
- 偵測不到 systemd 時（例如容器環境），時區、主機名稱與服務啟用等步驟會略過並輸出警告。

## 支援平台

平台依套件管理器判定，不檢查發行版版本。

| 平台 | 判定依據（`/etc/os-release` 的 `ID` 或 `ID_LIKE`） | 已驗證映像 |
|---|---|---|
| apt | `debian`、`ubuntu` | Ubuntu 24.04、Debian 12 |
| dnf | `rhel`、`centos`、`fedora`、`amzn` | Rocky Linux 9、Amazon Linux 2023 |
| pacman | `arch` | Arch Linux |

不支援目前平台的項目不會出現在選單中；以 `--select` 指定時回報錯誤。下列項目僅支援 apt：`cat-motd`、`disable-motds`、`ufw-docker`、`nginx`、`nginx-legacy`、`python`、`php8`、`mariadb`、`nvidia-dependencies`。`cron-scripts` 支援 apt 與 dnf。

### 各平台差異

| 項目 | apt | dnf | pacman |
|---|---|---|---|
| 系統設定檔 | 以 `files-apt/` 覆蓋 `/etc/profile`、`/etc/bash.bashrc`、`/etc/ssh/sshd_config` 等 | 不修改系統原有設定檔 | 不修改系統原有設定檔 |
| SSH port | 修改 `/etc/ssh/sshd_config` 的 `Port` | 寫入 `/etc/ssh/sshd_config.d/00-linux-setup-port.conf` | 同 dnf |
| SELinux | 不適用 | 啟用時以 `semanage` 將 port 標記為 `ssh_port_t` | 不適用 |
| 防火牆 | UFW | firewalld（未安裝時略過） | UFW |
| 第三方套件來源 | 依各安裝腳本 | Rocky、Alma、RHEL 啟用 EPEL；Amazon Linux 2023 不使用 EPEL | 僅官方套件庫 |

dnf 與 pacman 平台寫入 drop-in 後會執行 `sshd -t`，驗證失敗時還原 drop-in 並中止；SELinux 標記失敗時亦中止，不修改 sshd 設定。

## 驗證範圍

上述平台皆於容器中執行 `--defaults` 兩次並全數成功。下列行為未於實體主機或 VM 上驗證：

- 需要 systemd 的步驟：時區、主機名稱、rc-local 與 THP 服務的啟用。
- SELinux 為 enforcing 時的 port 標記。
- firewalld 的放行規則。
- RHEL 9 與 Fedora。
- Arch Linux 僅於 amd64 模擬環境驗證。

## 目錄結構

| 路徑 | 內容 |
|---|---|
| `bootstrap.sh` | 取得 repo 並執行 `setup.sh` |
| `setup.sh` | 項目定義、參數處理與執行流程 |
| `lib/common.sh` | 共用函式：記錄、權限檢查、平台偵測、套件管理、提問 |
| `lib/menu.sh` | 勾選選單 |
| `scripts/` | 各項目的實作，依 `install`、`security`、`system`、`tuning` 分類 |
| `files/` | 所有平台皆安裝的檔案，路徑對應根目錄 `/` |
| `files-apt/` | 僅 apt 平台安裝的設定檔 |
| `assets/` | 特定項目使用的設定檔（nginx、cron、systemd unit、sysctl、motd） |
| `data/services/` | Docker Compose 服務範例，不由腳本安裝 |

`scripts/` 下的每支腳本皆可單獨執行，需 root 權限，`--help` 顯示用途：

```bash
sudo /scripts/linux-setup/scripts/install/docker.sh --help
```

`files/scripts/` 會安裝至主機的 `/scripts/`。其中 `expand-disk-space.sh`（擴充分割區、LVM 與檔案系統）與 `purge-all-data-and-shutdown.sh` 不在選單內，需手動執行。`scripts/install/acme-issue-cert.sh` 需提供 Cloudflare 憑證資訊，同樣不在選單內。
