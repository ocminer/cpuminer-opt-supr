# MMPOS (Minerstat) Installation Guide for cpuminer-opt-supr

## Quick Install

1. Upload the miner package to your MMPOS rig:
```bash
cd /home/minerstat/minerstat-os/clients
mkdir cpuminer-opt-supr
cd cpuminer-opt-supr
# Copy or download the miner files here
```

2. Set permissions:
```bash
chmod +x cpuminer-opt-supr run.sh stats.sh
```

3. In Minerstat web interface:
   - Go to Workers → Config
   - Select your worker
   - Add custom miner configuration

## Configuration

### Basic Configuration

**Mining client:** Custom

**Config:** 
```
--algo xelishashv3 --pool stratum+tcp://xel.suprnova.cc:3333 --wallet YOUR_WALLET --worker %WORKER%
```

### Environment Variables (Alternative)

You can also set these environment variables:
```bash
export ALGO=xelishashv3
export POOL=stratum+tcp://xel.suprnova.cc:3333
export WALLET=your_wallet_address
export WORKER=your_worker_name
export THREADS=64
export PASS=x
```

## Directory Structure

```
/home/minerstat/minerstat-os/clients/cpuminer-opt-supr/
├── cpuminer-opt-supr  # Main binary
├── miner.json         # Miner metadata
├── run.sh            # Startup script
├── stats.sh          # Stats for dashboard
└── miner.log         # Log file (auto-generated)
```

## Command Line Options

```
--algo <algo>      Algorithm (xelishashv3)
--pool <url>       Pool URL
--wallet <addr>    Wallet address
--worker <name>    Worker name
--pass <pass>      Password (default: x)
--threads <n>      Number of threads (0 = auto)
--api-port <port>  API port (default: 4048)
--extra <args>     Extra arguments
```

## Recommended Settings for XelisHash

### Thread Count:
- **TR PRO / EPYC (8-channel):** `--threads 64` (for 32-core)
- **TR / Xeon (4-channel):** `--threads 80` (for 32-core)
- **Consumer Ryzen (2-channel):** `--threads 12` (for 8-core)

### HugePages Setup:
```bash
# Enable HugePages (recommended)
sudo sysctl -w vm.nr_hugepages=256
echo "vm.nr_hugepages=256" | sudo tee -a /etc/sysctl.conf
```

## Stats API

The miner exposes stats on port 4048 (configurable).

Query stats:
```bash
echo "summary" | nc 127.0.0.1 4048
```

Or use the stats script:
```bash
./stats.sh
```

## Troubleshooting

**Miner not starting:**
- Check permissions: `chmod +x cpuminer-opt-supr run.sh`
- Check log: `cat miner.log`

**Stats not showing in dashboard:**
- Verify API port is accessible
- Check `./stats.sh` output

**Low hashrate:**
- Enable HugePages
- Adjust thread count
- Check CPU governor: `cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor`
- Set to performance: `echo performance | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor`

## Support

- Author: ocminer (admin@suprnova.cc)
- Pool: https://suprnova.cc
