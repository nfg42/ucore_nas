# uBlue uCore NAS — Ansible deployment (home server)

This repository deploys a **uBlue uCore** home server with:
- Push-only Ansible orchestration
- SELinux enforcing
- Btrfs + MergerFS (SSD cache + HDD pool), SnapRAID, ZFS (user-data-only)
- Podman quadlets, Traefik proxy
- ACME via acme.sh (DuckDNS DNS-01 using DNS-alias)
- DIUN notifications via Fastmail SMTP

## Quickstart

```bash
cd ansible
just bootstrap
just galaxy
just ping
just check         # dry-run
just run           # apply
```

### Inventory
Edit `inventories/prod/hosts.yml` for `compute1` and `storage1` IPs and per-host `network.uplink_iface`.

### Networking (safe mode)
- We **do not** change active NICs by default. `network.dry_run: true` writes NM profiles with `autoconnect=no` and prints the exact `nmcli con up ...` commands.
- Bridges have **no host IPs**. Containers attach via **ipvlan L2** networks.

### Storage
- MergerFS `category.create=epmfs` keeps “like paths” on the same disk; **no auto-rebalance**.
- SSD **mover** runs **02:40**, SnapRAID **03:05** (America/Chicago).
- SnapRAID **content files** live in dedicated Btrfs subvols on multiple disks.

### Certificates
- Use `_acme-challenge.<domain> CNAME _acme-challenge.<duck>.duckdns.org`.
- acme.sh writes certs to `{{ acme.out_dir }}`; Traefik reads files from `proxy.tls_cert_dir`.

### SELinux
- Keep **enforcing**. Our volumes use proper `:z` labels in quadlets; mover restores contexts after moves.

## Next steps
- Add stacks roles (`stacks_infra`, `stacks_media`) with per-service quadlets.
- Fill **by-id** devices for SnapRAID & recordings.
- Replace demo secrets with SOPS.
