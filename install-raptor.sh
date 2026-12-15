#!/usr/bin/env bash
set -euo pipefail

wget -O velociraptor \
  "https://github.com/Velocidex/velociraptor/releases/download/v0.77.4/velociraptor-v0.77.4-linux-amd64.gz"
chmod +x velociraptor
echo "Downloaded: $(ls -lh velociraptor)"   
