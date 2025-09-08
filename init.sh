#!/usr/bin/env bash


MYSQL_USER="db_user"
MYSQL_PASSWORD="DummyPass@^&*"
GITHUB_EMAIL="parveen@example.com"

set -euo pipefail

echo "========================================================="
echo "=== Checking Slack installation (Snap method) ==="

# Check if Slack is installed via snap
if ! snap list | grep -qw slack; then
    echo "Slack is not installed. Installing via Snap..."

    # Ensure snapd exists
    if ! command -v snap &>/dev/null; then
        echo "Installing snapd..."
        sudo apt update -y
        sudo apt install -y snapd
    fi

    # Install Slack
    sudo snap install slack --classic

    echo "Slack installed successfully (Snap)."
else
    echo "Slack is already installed (Snap)."
fi

echo "========================================================="
echo "=== Checking Sublime Text installation (Snap method) ==="

# Check if Sublime Text is installed via snap
if ! snap list | grep -qw sublime-text; then
    echo "Sublime Text is not installed. Installing via Snap..."
    # Install Sublime Text
    sudo snap install sublime-text --classic

    echo "Sublime Text installed successfully (Snap)."
else
    echo "Sublime Text is already installed (Snap)."
fi

echo "========================================================="
echo "=== Checking Visual studio installation (Snap method) ==="

# Check if Sublime Text is installed via snap
if ! snap list | grep -qw code; then
    echo "Visual studio is not installed. Installing via Snap..."
    # Install Sublime Text
    sudo snap install code --classic

    echo "Visual studio installed successfully (Snap)."
else
    echo "Visual studio is already installed (Snap)."
fi


echo "========================================================="
echo "=== Checking teams-for-linux installation (Snap method) ==="

# Check if Sublime Text is installed via snap
if ! snap list | grep -qw install teams-for-linux; then
    echo "Visual studio is not installed. Installing via Snap..."
    # Install Sublime Text
    sudo snap install teams-for-linux --classic

    echo "teams-for-linux installed successfully (Snap)."
else
    echo "teams-for-linux is already installed (Snap)."
fi

echo "========================================================="
echo "=== Checking Filezila installation (Snap method) ==="

# Check if FileZilla is installed with dpkg
if ! dpkg -l | grep -qw filezilla; then
    echo "FileZilla is not installed. Installing via apt..."

    # Update repos
    sudo apt update -y

    # Install FileZilla
    sudo apt install -y filezilla

    echo "FileZilla installed successfully."
else
    echo "FileZilla is already installed."
fi


echo "========================================================="
echo "=== Checking Google Chrome installation (APT method) ==="

# Check if Chrome is installed with dpkg
if ! dpkg -l | grep -qw google-chrome-stable; then
    echo "Google Chrome is not installed. Installing..."

    # Install wget & gdebi if missing
    sudo apt install -y wget gdebi-core

    # Download the latest Google Chrome .deb
    wget -O /tmp/google-chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb

    # Install Chrome with dependency resolution
    sudo gdebi -n /tmp/google-chrome.deb

    # Clean up
    rm /tmp/google-chrome.deb

    echo "Google Chrome installed successfully."
else
    echo "Google Chrome is already installed."
fi


echo "========================================================="
echo "=== Checking Postman installation (Snap method) ==="

# Check if Postman is installed via snap
if ! snap list | grep -qw postman; then
    echo "Postman is not installed. Installing via Snap..."

    # Ensure snapd exists
    if ! command -v snap &>/dev/null; then
        echo "Installing snapd..."
        sudo apt update -y
        sudo apt install -y snapd
    fi

    # Install Postman
    sudo snap install postman

    echo "Postman installed successfully."
else
    echo "Postman is already installed."
fi


echo "=== Updating Package List ==="
sudo apt update

echo "=== Checking Apache installation (APT method) ==="

# Check if Apache is installed with dpkg
if ! dpkg -l | grep -qw apache2; then
    echo "Apache is not installed. Installing..."

    # Update system
    sudo apt update -y

    # Install Apache
    sudo apt install -y apache2

    # Enable Apache to start on boot
    sudo systemctl enable apache2

    # Start Apache service
    sudo systemctl start apache2

    echo "Apache installed and started successfully."
else
    echo "Apache is already installed."
fi

# Show Apache status
sudo systemctl status apache2 --no-pager

echo "=== Checking and Installing MySQL Server ==="
if ! dpkg -l | grep -qw mysql-server; then
    echo "Installing mysql-server..."
    sudo apt install -y mysql-server
    sudo systemctl enable mysql
    sudo systemctl start mysql
    sudo apt install php libapache2-mod-php php-mysql php-mbstring php-json php-xml php-curl php-zip
else
    echo "mysql-server is already installed."
fi

echo "=== Checking and Installing MySQL Client ==="
if ! dpkg -l | grep -qw mysql-client; then
    echo "Installing mysql-client..."
    sudo apt install -y mysql-client
else
    echo "mysql-client is already installed."
fi

# Check if user exists for localhost
USER_LOCAL_EXISTS=$(sudo mysql -N -s -e "SELECT user FROM mysql.user WHERE user='${MYSQL_USER}' AND host='localhost';")
if [[ -z "$USER_LOCAL_EXISTS" ]]; then
    echo "Creating MySQL user '$MYSQL_USER'@'localhost'..."
    sudo mysql -e "CREATE USER '$MYSQL_USER'@'localhost' IDENTIFIED BY '${MYSQL_PASSWORD}';"
    sudo mysql -e "GRANT ALL PRIVILEGES ON *.* TO '$MYSQL_USER'@'localhost';"
    sudo mysql -e "FLUSH PRIVILEGES;;"
else
    echo "MySQL user '$MYSQL_USER'@'localhost' already exists."
fi



# Check if MySQL Workbench is installed with dpkg
if ! dpkg -l | grep -qw mysql-workbench-community; then
    echo "MySQL Workbench is not installed. Installing..."

    # Update system
    sudo apt update -y

    # Install wget & gdebi if missing
    sudo apt install -y wget lsb-release gnupg gdebi-core

    # Add MySQL APT Repository (official)
    wget https://dev.mysql.com/get/mysql-apt-config_0.8.29-1_all.deb -O /tmp/mysql-apt-config.deb
    sudo gdebi -n /tmp/mysql-apt-config.deb
    rm /tmp/mysql-apt-config.deb

    # Update repo with MySQL sources
    sudo apt update -y

    # Install MySQL Workbench Community Edition
    sudo apt install -y mysql-workbench-community

    echo "MySQL Workbench installed successfully."
else
    echo "MySQL Workbench is already installed."
fi

echo "=== Creating SSH Key for GitHub ==="
if [ ! -f ~/.ssh/id_rsa ]; then
    echo "Generating new SSH key..."
    ssh-keygen -t rsa -b 4096 -C "${GITHUB_EMAIL}" -f ~/.ssh/id_rsa -N ""
else
    echo "SSH key already exists."
fi

echo "=== PUBLIC SSH KEY ==="
echo "Copy the following key and add it to GitHub SSH keys:"
echo "------------------------------------------------------"
cat ~/.ssh/id_rsa.pub
echo "------------------------------------------------------"
read -p "Have you added the SSH key to GitHub? (yes/no): " confirm
if [[ "$confirm" != "yes" ]]; then
    echo "Add the SSH key to GitHub and run the next script manually."
    exit 1
fi

echo "✅ DONE: System setup complete."