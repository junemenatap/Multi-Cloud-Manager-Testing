# VPC
resource "google_compute_network" "vpc_network" {
    name = "multicloud-vpc"
    auto_create_subnetworks = true
}

# VM
resource "google_compute_instance" "vm_instance" {
    name = var.instance_name
    machine_type = "e2-micro" # free
    zone = "${var.gcp_region}-a"

    boot_disk {
        initialize_params {
            image = "debian-cloud/debian-11"
        }
    }

    network_interface {
        network = google_compute_network.vpc_network.name
        access_config {
            # no conf = public ip
        }
    }

    # Conn to Ansible
    metadata = {
        ssh-keys = "${var.ssh_user}:${file(var.public_key_path)}"
    }

    labels = {
        environment = "portfolio"
        managed_by = "terraform"
    }
}

# SSH for Ansible
resource "google_compute_firewall" "allow_ssh" {
    name = "allow-ssh"
    network = google_compute_network.vpc_network.name

    allow {
        protocol = "tcp"
        ports = ["22", "80"]
    }

    source_ranges = ["0.0.0.0/0"]
}

resource "local_file" "gcp_inventory" {
  content = <<EOT
[gcp_servers]
gcp_vm ansible_host=${google_compute_instance.vm_instance.network_interface.0.access_config.0.nat_ip} ansible_user=${var.ssh_user} ansible_ssh_private_key_file=./gcp/gcp_ssh_key
EOT
  filename = "../inventories/gcp.ini" # This places it in your inventories folder
}