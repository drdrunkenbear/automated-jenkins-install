#!/bin/sh
set -e

# Jenkins Installation script for linux
# all the links are from offical jenkins documents
# 
# The Script require 'sudo' access to run.
# - Attempts to detect your linux distribution and version and configure your package
#
# - Install dependencies and recommendations without asking for confirmation.
#
# - Install latest stable release of jenkins.
#

# Stop the script if not running as root with sudo
if [[ "$EUID" -ne 0 ]]; then
  echo "Error: Please run this script with sudo or as root." >&2
  exit 1
fi

# Detect the Linux distribution and version
if [ -f /etc/os-release ]; then
    . /etc/os-release
else
    echo "Cannot detect Linux distribution: /etc/os-release not found."
    exit 1
fi

#Check for systemd
if ! command -v systemctl &> /dev/null; then
    echo "Error: systemd is not installed or not available."
    exit 1
fi


#Debian Based Distro
DEB_PACK="openjdk-21-jre"
DEB_REPO_KEY="https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key"
DEB_REPO="https://pkg.jenkins.io/debian-stable"

#RPM Based Distro
RPM_PACK="java-21-openjdk"
RPM_REPO="https://pkg.jenkins.io/rpm-stable/jenkins.repo"

#Pre-req packages
PRE_REQ="wget"

#Common
PACKAGES="fontconfig jenkins"

#Systemd service
start_jenkins() {
    sudo systemctl enable jenkins && sudo systemctl start jenkins
}

echo "Detected distribution: $NAME ($ID)"

case "$ID" in
	fedora|rhel|centos|rocky|almalinux)
		echo "Using dnf..."
		sudo dnf install -y $PRE_REQ
		sudo wget -O /etc/yum.repos.d/jenkins.repo $RPM_REPO
		sudo dnf update -y
		sudo dnf install -y $PACKAGES $RPM_PACK
		sudo systemctl daemon-reload
		start_jenkins;;
	
	ubuntu|debian|linuxmint|pop)
		echo "Using apt..."
		sudo apt install -y $PRE_REQ
		sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc $DEB_REPO_KEY
		echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc]" $DEB_REPO binary/ | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
		sudo apt update -y
		sudo apt install -y $PACKAGES $DEB_PACK
		start_jenkins;;
	*)
		echo "Unsupported distribution: $ID"
		exit 1
		;;
esac

echo "Jenkins installation completed successfully. You can access Jenkins at http://localhost:8080 or http://<your-server-ip>:8080"
#print the initial admin password
echo "Initial admin password:"
cat /var/lib/jenkins/secrets/initialAdminPassword


