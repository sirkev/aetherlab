# AetherLab Maintenance & Troubleshooting Guide

Welcome to your AetherLab homelab! This guide provides essential commands and troubleshooting steps to keep your services running smoothly.

## 🔗 Service URLs

- **Jellyfin:** `http://34.35.135.89:8096`
- **Sonarr:** `http://34.35.135.89:8989`
- **Radarr:** `http://34.35.135.89:7878`
- **Prowlarr:** `http://34.35.135.89:9696`
- **qBittorrent:** `http://34.35.135.89:8080` (admin/adminadmin)

---

## 🛠️ Maintenance Commands

Run these on your VM (`aetherlab-server`) in the `~/aetherlab` directory:

### **Manage All Services**

- **Restart everything:** `docker compose restart`
- **Stop everything:** `docker compose down`
- **Start everything:** `docker compose up -d`
- **View status:** `docker ps`

### **Logs & Debugging**

- **View all logs:** `docker compose logs -f`
- **View specific logs:** `docker logs -f <service_name>` (e.g., `docker logs -f jellyfin`)

### **Update Services**

- **Pull latest versions:** `docker compose pull && docker compose up -d`

---

## 🩹 Troubleshooting

### **"Permission Denied" Errors**

If Jellyfin or others can't write to their config/cache:

```bash
sudo chown -R 1000:1000 ~/aetherlab/config ~/aetherlab/cache
```

### **Jellyfin Unreachable**

1. Check if the container is running: `docker ps`
2. Check firewall rules: `sudo ufw status` (8096 should be ALLOW)
3. Restart Jellyfin: `docker restart jellyfin`

### **Stuck Downloads (Radarr/Sonarr)**

1. Ensure qBittorrent is reachable at `http://qbittorrent:8080`.
2. Verify credentials in **Settings > Download Clients**.
3. Check the **Queue** in Radarr for specific error messages.

### **Tailscale Disconnected**

Run the authentication command manually:
```bash
docker exec -it tailscale tailscale up
```

---

## 💾 Storage Info

- **Host Path:** `/mnt/media` (500GB Disk)
- **Docker Path:** `/data` (Consistent across all apps)
- **Hardlinks:** Enabled and recommended for instant moves from Downloads to Libraries.

---

## 🔒 Security & DMCA Warning

### **Is torrenting allowed on GCP?**
- **Protocol:** The BitTorrent protocol itself is **not banned** by Google Cloud. You can safely use it for legal content (like Linux ISOs).
- **Copyright:** Using GCP to download or seed copyrighted material (movies, shows, etc.) violates the **GCP Acceptable Use Policy** and **DMCA** laws.
- **Risk:** If a copyright holder tracks your GCP IP address (`34.35.135.89`) in a swarm, they will send a notice to Google. Google's policy is to **suspend the instance or the entire account** upon receiving valid DMCA complaints.

### **Best Practices for Privacy**
1. **Use a VPN:** It is highly recommended to configure qBittorrent to use a VPN (e.g., Mullvad, NordVPN). This hides your GCP IP from the public swarm.
2. **Private Trackers:** Private trackers are generally lower risk than public ones (like 1337x), though not 100% safe without a VPN.
3. **Internal Only:** Keep your services behind **Tailscale** and only use the public IP for setup, then close those ports in the GCP Firewall once you're comfortable.
