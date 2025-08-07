terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
      version = "0.95.0"  # Фиксируем версию
    }
  }
}

provider "yandex" {
	token = "***"
        cloud_id  = "***"
        folder_id = "***"
        zone	  = "ru-central1-a"  # Зона по умолчанию
}


# Используем существующую сеть и подсеть
data "yandex_vpc_network" "default" {
  name = "default"
}

data "yandex_vpc_subnet" "default" {
  subnet_id = "e9b2a1gjb53upjt2as3h"  # ID подсеты default-ru-central1-a
}

resource "yandex_compute_instance" "jenkins" {
  name        = "jenkins-ci11-2"
  platform_id = "standard-v2"
  zone        = "ru-central1-a"

  resources {
    cores  = 4
    memory = 8
  }

  boot_disk {
    initialize_params {
      image_id = "fd8vmcue7aajpmeo39kk"  # Ubuntu 22.04 LTS
      size     = 30
    }
  }

  network_interface {
    subnet_id = data.yandex_vpc_subnet.default.id
    nat       = true
  }

  metadata = {
	 ssh-keys = "ubuntu:${file("~/.ssh/id_ed25519.pub")}"
  }
}

output "jenkins_ip" {
  value = yandex_compute_instance.jenkins.network_interface.0.nat_ip_address
}

resource "local_file" "inventory" {
  filename             = "${path.module}/inventory.yml"
  file_permission      = "0644"
  directory_permission = "0755"

  content = templatefile("${path.module}/inventory.tpl", {
    ip = yandex_compute_instance.jenkins.network_interface.0.nat_ip_address
  })
}


