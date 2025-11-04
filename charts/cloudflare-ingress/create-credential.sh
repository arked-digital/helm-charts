#!/bin/bash
# Script to create a Cloudflare Tunnel credential for a website

# Check if required arguments are provided
if [ $# -lt 2 ]; then
    echo "Usage: $0 <website-name> <namespace>"
    echo "Example: $0 company cloudflared"
    exit 1
fi

WEBSITE_NAME=$1
NAMESPACE=$2
TUNNEL_NAME="${WEBSITE_NAME}-ingress"
CREDENTIALS_FILE="${WEBSITE_NAME}-credentials.json"

# Install cloudflared CLI
sudo mkdir -p --mode=0755 /usr/share/keyrings
curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | sudo tee /usr/share/keyrings/cloudflare-main.gpg >/dev/null

echo "deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/cloudflared.list

sudo apt-get update && sudo apt-get install cloudflared

# Login to cloudflared
cloudflared tunnel login

# Create a tunnel
cloudflared tunnel create $TUNNEL_NAME

# Get the tunnel ID
TUNNEL_ID=$(cloudflared tunnel list | grep $TUNNEL_NAME | awk '{print $1}')

# Rename credential file with website name prepended
mv $HOME/.cloudflared/$TUNNEL_ID.json ./$CREDENTIALS_FILE

# Create a kubernetes namespace
kubectl create namespace $NAMESPACE --dry-run=client -o yaml | kubectl apply -f -

# Delete the secret if it exists
kubectl delete secret -n $NAMESPACE cloudflared-credentials --ignore-not-found

# Create the secret
kubectl create secret generic -n $NAMESPACE cloudflared-credentials --from-file=credentials.json=$CREDENTIALS_FILE