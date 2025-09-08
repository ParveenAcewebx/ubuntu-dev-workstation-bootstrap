# ubuntu-dev-workstation-bootstrap

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
![OS: Ubuntu](https://img.shields.io/badge/OS-Ubuntu-orange?logo=ubuntu)
![Shell: Bash](https://img.shields.io/badge/Shell-bash-lightgrey?logo=gnu-bash)
![PRs: welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)
![Maintained](https://img.shields.io/badge/maintained-yes-informational)

> **Open‑source Bash script to provision an Ubuntu workstation for web development.**  
> Automated Ubuntu setup script for developers — installs essential tools (Slack, Sublime Text, Visual Studio Code, Microsoft Teams for Linux, FileZilla,Postman and Google Chrome), Apache/MySQL stack, and GitHub SSH keys.

---

## What this script does

- Installs desktop/dev tools  
  - Slack (snap)  
  - Sublime Text (snap)  
  - Visual Studio Code (snap)  
  - Microsoft Teams for Linux (snap)  
  - FileZilla (apt)  
  - Postman (snap)  
  - Google Chrome (apt, via downloaded `.deb`)
- Installs and enables **Apache** (apt)
- Installs **MySQL Server** and **MySQL Client** (apt), plus common PHP extensions
- Creates a **MySQL user** with full privileges (configurable)
- Installs **MySQL Workbench Community** via the official MySQL APT repo
- Generates an **SSH key** and prints the public key to add to GitHub
- Fails fast with `set -euo pipefail`

## Requirements

- Ubuntu with `sudo` privileges (20.04+ recommended)
- Internet access
- Snap support (script installs `snapd` if missing)

## Quick start

```bash
git clone <YOUR_REPO_URL> ubuntu-dev-workstation-bootstrap
cd ubuntu-dev-workstation-bootstrap
chmod +x init.sh
./init.sh
```

> The script uses `sudo` where needed—no need to run it as root.

## Configuration

At the top of `init.sh`, set your values:

```bash
MYSQL_USER="db_user"
MYSQL_PASSWORD="DummyPass@^&*"
GITHUB_EMAIL="your_email@example.com"
```

- `MYSQL_USER` / `MYSQL_PASSWORD` — credentials for a local MySQL account the script creates.
- `GITHUB_EMAIL` — used as the comment on the generated SSH key.

## What gets installed (by source)

**Snap**
- slack, sublime-text, code (VS Code), teams-for-linux, postman

**APT**
- filezilla, apache2, mysql-server, mysql-client  
- php, libapache2-mod-php, php-mysql, php-mbstring, php-json, php-xml, php-curl, php-zip  
- google-chrome-stable (via downloaded `.deb` and `gdebi`)  
- mysql-workbench-community (via MySQL APT repo)

## SSH key flow

- Generates `~/.ssh/id_rsa` and `~/.ssh/id_rsa.pub` (4096‑bit RSA).
- Prints the public key and prompts you to add it to **GitHub → Settings → SSH and GPG keys**.

## Notes & caveats

- **Teams detection**: if Teams is installed but not detected, tweak the check to look for `teams-for-linux` explicitly.
- **Privileges**: grants `ALL PRIVILEGES` to the MySQL user on `*.*` for `localhost`. Restrict for production use.
- **Non‑interactive installs**: Chrome and MySQL Workbench are installed via `gdebi` and the MySQL APT repo.
- **Service status**: Apache service status is printed after install.

## Troubleshooting

- **Snap not available** — the script installs `snapd` if `snap` isn’t found.
- **MySQL user creation fails** — ensure MySQL is running:
  ```bash
  sudo systemctl status mysql
  ```
  If auth issues persist, consider:
  ```bash
  sudo mysql_secure_installation
  ```
- **Chrome install issues** — re‑try manually:
  ```bash
  sudo apt install -y wget gdebi-core
  wget -O /tmp/google-chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
  sudo gdebi -n /tmp/google-chrome.deb
  ```

## Uninstall / cleanup (optional)

```bash
# Remove some dev tools (examples)
sudo snap remove slack sublime-text code postman teams-for-linux
sudo apt remove -y filezilla google-chrome-stable mysql-workbench-community

# Remove Apache/MySQL (be careful!)
sudo apt remove -y apache2 mysql-server mysql-client
sudo apt autoremove -y
```

## Contributing

Contributions are welcome! Please open an issue or submit a PR with a clear description and test notes.

## License

This project is licensed under the **MIT License**. See `LICENSE` for details.
