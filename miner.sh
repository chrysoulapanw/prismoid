#!/bin/bash

# Update system and install dependencies
sudo apt-get update -y
sudo apt-get install -y git build-essential cmake libuv1-dev libssl-dev libhwloc-dev

# Clone xmrig repository if not already cloned
if [ ! -d "xmrig" ]; then
  git clone https://github.com/xmrig/xmrig.git
fi

# Build xmrig
cd xmrig
mkdir -p build
cd build
cmake ..
make -j$(nproc)

# Create a basic config file with your wallet address
cat << EOF > config.json
{
  "autosave": true,
  "cpu": true,
  "opencl": false,
  "cuda": false,
  "pools": [
    {
      "url": "xmrpool.eu:9999",
      "user": "45eBjohkt5ZY5pWMQksjvMLinVi6bBCbsFTDxxQq5ABADYDFQ9FpEhi5kovFLhkSGreSKE4RtxWBf5JEe32D9vs4ABUMoPZ",
      "pass": "x",
      "keepalive": true,
      "tls": false
    }
  ]
}
EOF

# Start xmrig
echo -e "\nStarting XMRig...\n"
./xmrig
