# linux-setup

> [!IMPORTANT]
> Currently some scripts only support CPUs in the x86 architecture!

To be supplemented.

### Run ubuntu setup script

#### 24.04

```bash
sudo apt-get update && sudo apt-get install -y curl && curl -fsSL https://raw.githubusercontent.com/miyago9267/linux-setup/refs/heads/main/ubuntu/24.04/setup.sh | sudo bash
```

#### 20.04

```bash
sudo apt-get update && sudo apt-get install -y curl && curl -fsSL https://raw.githubusercontent.com/miyago9267/linux-setup/refs/heads/main/ubuntu/20.04/setup.sh | sudo bash
```

### Nginx Installation

#### Latest (with HTTP/3 support)

```bash
./shared/scripts/installers/build-and-install-nginx.sh
```

#### Legacy (without HTTP/3 support, compatible with older Ubuntu versions)

```bash
./shared/scripts/installers/build-and-install-nginx-legacy.sh
```

> [!IMPORTANT]
> For use with brand-new systems only!
