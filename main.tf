terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = ">= 5.0.0"
    }
  }
}

provider "oci" {
  region = "ap-mumbai-1"
}

# Variables to hold our auth data
variable "tenancy_ocid" {}
variable "compartment_ocid" {}
variable "ssh_public_key" {}

# Fetch the latest Ubuntu 22.04 ARM image
data "oci_core_images" "ubuntu_arm" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "22.04"
  shape                    = "VM.Standard.A1.Flex"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

# Networking is already provisioned (managed locally); reference it by OCID
# so CI runs with empty state only need to create the instance.
locals {
  vcn_ocid    = "ocid1.vcn.oc1.ap-mumbai-1.amaaaaaai6eicraaa3x5py4b4j37hfoocqphgtd72wwebgmi5p4dlj3ncs6q"
  subnet_ocid = "ocid1.subnet.oc1.ap-mumbai-1.aaaaaaaai24qjiam4rgs7d2zd2huiqgayxn4okybwlsklrngonctoqqvtfaq"
}

# Create the Always Free ARM Instance
resource "oci_core_instance" "free_arm_vm" {
  # Try AD-1 first; if it fails, we can change this index to 1 or 2 for other ADs
  # Change to this
  availability_domain = "ESfE:AP-MUMBAI-1-AD-1"
  compartment_id      = var.compartment_ocid
  shape               = "VM.Standard.A1.Flex"
  
  shape_config {
    ocpus         = 2
    memory_in_gbs = 12
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu_arm.images[0].id
  }

  create_vnic_details {
    subnet_id = local.subnet_ocid
    assign_public_ip = true
  }

  metadata = {
    # This assumes you have an SSH key at ~/.ssh/id_rsa.pub in WSL
    ssh_authorized_keys = file("~/.ssh/id_rsa.pub") 
  }
}

# Output the public IP so you can SSH in
output "public_ip" {
  value = oci_core_instance.free_arm_vm.public_ip
}
