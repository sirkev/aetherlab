provider "google" {
  project = "washhub-prod-v2"
  region  = "africa-south1"
  zone    = "africa-south1-a"
}

# --- Network ---

resource "google_compute_network" "aetherlab_vpc" {
  name                    = "aetherlab-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "aetherlab_subnet" {
  name          = "aetherlab-subnet"
  ip_cidr_range = "10.10.0.0/24"
  network       = google_compute_network.aetherlab_vpc.id
  region        = "africa-south1"
}

# --- Firewall ---

# Allow Services (Web and Media)
resource "google_compute_firewall" "allow_services" {
  name    = "aetherlab-allow-services"
  network = google_compute_network.aetherlab_vpc.name

  allow {
    protocol = "tcp"
    ports    = ["80", "443", "8096", "8989", "7878", "9696", "8080", "6881"]
  }

  allow {
    protocol = "udp"
    ports    = ["6881"]
  }

  source_ranges = ["0.0.0.0/0"]
}

# Allow IAP for SSH
resource "google_compute_firewall" "allow_iap_ssh" {
  name    = "aetherlab-allow-iap-ssh"
  network = google_compute_network.aetherlab_vpc.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["35.235.240.0/20"]
}

# Allow Tailscale (UDP 41641)
resource "google_compute_firewall" "allow_tailscale" {
  name    = "aetherlab-allow-tailscale"
  network = google_compute_network.aetherlab_vpc.name

  allow {
    protocol = "udp"
    ports    = ["41641"]
  }

  source_ranges = ["0.0.0.0/0"]
}

# --- Storage ---

resource "google_compute_disk" "media_storage" {
  name = "aetherlab-media-storage"
  type = "pd-standard"
  zone = "africa-south1-a"
  size = 500
  labels = {
    environment = "homelab"
    project     = "aetherlab"
  }
}

# --- VM Instance ---

resource "google_compute_instance" "aetherlab_server" {
  name         = "aetherlab-server"
  machine_type = "e2-small"
  zone         = "africa-south1-a"

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
      size  = 20
    }
  }

  attached_disk {
    source      = google_compute_disk.media_storage.id
    device_name = "media-storage"
  }

  network_interface {
    subnetwork = google_compute_subnetwork.aetherlab_subnet.id
    access_config {
      # Ephemeral public IP to save cost over Cloud NAT
    }
  }

  metadata = {
    enable-oslogin = "TRUE"
  }

  labels = {
    environment = "homelab"
    project     = "aetherlab"
  }

  service_account {
    scopes = ["cloud-platform"]
  }
}

output "instance_self_link" {
  value = google_compute_instance.aetherlab_server.self_link
}

output "storage_disk_id" {
  value = google_compute_disk.media_storage.id
}
