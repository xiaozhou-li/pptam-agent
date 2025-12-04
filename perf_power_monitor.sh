#!/usr/bin/env bash

OUTFILE="$1"
INTERVAL=1

if [ -z "$OUTFILE" ]; then
    echo "Usage: $0 output.csv"
    exit 1
fi

# RAPL paths
PKG="/sys/class/powercap/intel-rapl:0/energy_uj"
CORE="/sys/class/powercap/intel-rapl:0:0/energy_uj"
UNCORE="/sys/class/powercap/intel-rapl:0:1/energy_uj"
DRAM="/sys/class/powercap/intel-rapl:0:2/energy_uj"
PSYS="/sys/class/powercap/intel-rapl:1/energy_uj"

# CSV header
echo "timestamp_epoch,pkg_w,core_w,uncore_w,dram_w,psys_w" > "$OUTFILE"

cleanup() {
    exit 0
}
trap cleanup INT TERM

# Read energy function
read_energy() {
    cat "$1"
}

while true; do
    # Read initial energies
    e_pkg1=$(read_energy "$PKG")
    e_core1=$(read_energy "$CORE")
    e_uncore1=$(read_energy "$UNCORE")
    e_dram1=$(read_energy "$DRAM")
    e_psys1=$(read_energy "$PSYS")

    sleep "$INTERVAL"

    # Read energy again
    e_pkg2=$(read_energy "$PKG")
    e_core2=$(read_energy "$CORE")
    e_uncore2=$(read_energy "$UNCORE")
    e_dram2=$(read_energy "$DRAM")
    e_psys2=$(read_energy "$PSYS")

    # Convert to watts: (uj difference) / 1_000_000
    pkg_w=$(echo "scale=6; ($e_pkg2 - $e_pkg1)/1000000" | bc)
    core_w=$(echo "scale=6; ($e_core2 - $e_core1)/1000000" | bc)
    uncore_w=$(echo "scale=6; ($e_uncore2 - $e_uncore1)/1000000" | bc)
    dram_w=$(echo "scale=6; ($e_dram2 - $e_dram1)/1000000" | bc)
    psys_w=$(echo "scale=6; ($e_psys2 - $e_psys1)/1000000" | bc)

    ts=$(date +%s)

    # Write row
    echo "$ts,$pkg_w,$core_w,$uncore_w,$dram_w,$psys_w" >> "$OUTFILE"
done
