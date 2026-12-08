# HiveOS Installation Guide for cpuminer-opt-supr

## Quick Install

1. Upload the miner package to your HiveOS rig or use wget:
```bash
cd /hive/miners/custom
mkdir cpuminer-opt-supr
cd cpuminer-opt-supr
# Copy or download the miner files here
```

2. Extract and set permissions:
```bash
chmod +x cpuminer-opt-supr h-*.sh
```

3. In HiveOS web interface:
   - Go to Flight Sheets
   - Create new flight sheet
   - Select "Custom miner"
   - Configure as follows:

## Flight Sheet Configuration

**Miner name:** cpuminer-opt-supr

**Installation URL:** (leave empty if manually installed)

**Hash algorithm:** xelishashv3

**Wallet and worker template:** %WAL%.%WORKER_NAME%

**Pool URL:** stratum+tcp://xel.suprnova.cc:3333

**Password:** x

**Extra config arguments:** (optional)
- `-t 64` for thread count
- `--cpu-affinity` for CPU pinning
- Add any other cpuminer-opt parameters

## Directory Structure

```
/hive/miners/custom/cpuminer-opt-supr/
├── cpuminer-opt-supr     # Main binary
├── h-manifest.conf       # Miner metadata
├── h-config.sh          # Configuration script
├── h-run.sh             # Startup script
├── h-stats.sh           # Stats for dashboard
└── cpuminer-opt-supr.conf  # Generated config (auto)
```

## Recommended Settings for XelisHash

### Thread Count by Platform:
- **TR PRO / EPYC (8-channel):** `-t <2x physical cores>` (e.g., -t 64 for 32-core)
- **TR / Xeon (4-channel):** `-t <2.5x physical cores>` (e.g., -t 80 for 32-core)
- **Consumer Ryzen (2-channel):** `-t <1.5x physical cores>`

### HugePages (Recommended):
```bash
# Add to /etc/sysctl.conf or run:
sudo sysctl -w vm.nr_hugepages=256
```

## Troubleshooting

**Miner not starting:**
- Check permissions: `chmod +x cpuminer-opt-supr h-*.sh`
- Check logs: `journalctl -u hive -f`

**Low hashrate:**
- Enable HugePages
- Check BIOS settings (memory interleaving)
- Try different thread counts

**Stats not showing:**
- Verify API is enabled (--api-bind=127.0.0.1:4048)
- Check h-stats.sh output manually

## Support

- Author: ocminer (admin@suprnova.cc)
- Pool: https://suprnova.cc
