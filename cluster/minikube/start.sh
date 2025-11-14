#!/bin/bash
set -e

minikube start \
  --driver=docker \
  --memory=6144 \
  --cpus=4 \
  --disk-size=36g \
  --kubernetes-version=stable

echo "Minikube started!"
