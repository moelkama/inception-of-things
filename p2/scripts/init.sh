#!/bin/bash

apt-get update && apt-get upgrade -y
apt-get install -y curl
curl -sfL https://get.k3s.io | sh -s - \
  --node-ip=192.168.56.110 \
  --advertise-address=192.168.56.110 \
  --tls-san=192.168.56.110