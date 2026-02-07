#!/bin/bash

GITLAB_HOST="192.168.56.110"

apt update

# dont forget to install docker and kubectl first

# brew install k3d

# curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | sh

apt install -y curl openssh-server ca-certificates tzdata perl

curl https://packages.gitlab.com/install/repositories/gitlab/gitlab-ce/script.deb.sh | bash

apt install -y gitlab-ce

sed -i "s|^external_url .*|external_url 'http://${GITLAB_HOST}'|" /etc/gitlab/gitlab.rb

gitlab-ctl reconfigure

# cd confs/app/
# git init
# git remote add origin git@GITLAB_HOST:root/firstproject.git
