#!/bin/bash
set -euxo pipefail

# Docker, plus Ruby, which the CodeDeploy agent needs
dnf install -y docker ruby wget
systemctl enable --now docker

# CodeDeploy agent from the regional AWS bucket
cd /tmp
wget https://aws-codedeploy-eu-north-1.s3.eu-north-1.amazonaws.com/latest/install
chmod +x ./install
./install auto
systemctl enable --now codedeploy-agent