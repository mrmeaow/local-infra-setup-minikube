#!/bin/bash
minikube delete
echo "Minikube deleted."

rm -rf ~/.minikube
echo "Deleted .minikube dir"
