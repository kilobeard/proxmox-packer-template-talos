source "proxmox-iso" "talos-builder" {
  boot_iso {
    iso_url          = var.builder_iso_url
    iso_checksum     = var.builder_iso_checksum
    iso_storage_pool = var.proxmox_iso_pool
    type             = "scsi"
    unmount          = true
  }
  proxmox_url              = var.proxmox_url
  insecure_skip_tls_verify = true
  username                 = var.proxmox_user
  token                    = var.proxmox_token
  node                     = "proxmox-0"
  ssh_username             = "root"
  ssh_password             = "packer"
  vm_id                    = 999
  memory                   = 8192
  cores                    = 2
  cpu_type                 = "host"
  rng0 {
    source    = "/dev/urandom"
    max_bytes = 1024
    period    = 1000
  }
  network_adapters {
    model  = "virtio"
    bridge = "vmbr0"
  }
  disks {
    type         = "scsi"
    storage_pool = var.proxmox_disk_pool
    disk_size    = "20G"
    format       = "raw"
  }
  qemu_agent           = true
  scsi_controller      = "virtio-scsi-pci"
  template_name        = "talos-node-qemu-guest-agent"
  template_description = "Talos for Proxmox with QEMU guest agent"

  boot_wait = "5s"
  boot_command = [
    "root<enter><wait>",
    "passwd<enter><wait>packer<enter><wait>packer<enter><wait>",
    "setup-interfaces<enter><wait><enter><wait><enter><wait><enter><wait>",
    "rc-service networking start<enter><wait5>",
    "setup-apkrepos -c<enter><wait>r<enter><wait5>",
    "apk update && apk add qemu-guest-agent openssh-server openssh-client-common<enter><wait10>",
    "rc-service qemu-guest-agent start<enter><wait>",
    "echo \"PermitRootLogin yes\" >> /etc/ssh/sshd_config<enter><wait>",
    "rc-service sshd start<enter><wait5>"
  ]
}
