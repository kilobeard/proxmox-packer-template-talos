build {
  name    = "release"
  sources = ["source.proxmox-iso.talos-builder"]

  provisioner "file" {
    source      = "./schematics-args.yaml"
    destination = "/tmp/args.yaml"
  }

  provisioner "shell" {
    inline = [
      "wget --post-file /tmp/args.yaml https://factory.talos.dev/schematics",
      "export ID=`sed -E 's/^.*:\"(.+)\".*$/\\1/' schematics`",
      "wget https://factory.talos.dev/image/$ID/${var.talos_version}/nocloud-amd64.raw.xz",
      "unxz -c nocloud-amd64.raw.xz | dd of=/dev/sda && sync"
    ]
  }
}
