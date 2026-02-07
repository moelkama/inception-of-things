#!/bin/bash

sudo apt-get update -y
apt install net-tools
curl -sfL https://get.k3s.io | sh -