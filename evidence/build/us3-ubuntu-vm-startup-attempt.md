# Clean Ubuntu VM startup attempt — November 29, 2026 (Central)

A dedicated VirtualBox VM on the Windows host booted a checksum-verified Ubuntu 24.04 cloud image, completed cloud-init, and reported Docker Engine 29.1.3 and Compose 2.40.3. The guest had 4 vCPUs, 2.5 GiB configured RAM, 6 GiB swap and a 64 GiB virtual disk. Its NAT adapter forwarded SSH to host loopback. A new checkout of fea8a9cb79a1a2c8556498bf831e011e673dcb1a had clean Git status.

Attempted `sudo bash scripts/start-cafe-lab.sh start baseline` in the guest. Before readiness was observed, VirtualBox reported a guest heartbeat flatline and repeated SSH connections reset or timed out. A graceful ACPI power-off did not complete during observation. VirtualBox successfully saved the guest state. The failure cause is undetermined. Baseline readiness, defended readiness and restart persistence remain unverified. The installed Windows demo was separate throughout.
