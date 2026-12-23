# The build machine's image (AMI). `aws-builder/spot-build image` runs this; see ../README.md.
# Nothing secret goes in: a runner's one-job registration arrives at launch, never here.
packer {
  required_version = ">= 1.11.0"
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = "~> 1.8"
    }
  }
}

variable "region" {
  type    = string
  default = "us-west-2"
}

variable "subnet_id" {
  type        = string
  description = "A subnet of the builder's own network (the stack's Subnets output)."
}

# The two Rust versions come from SolidCraft's rust-toolchain.toml files. A build whose commit pins
# another one installs it then, which is slower but right: update the image after a change.
variable "rust_toolchains" {
  type    = list(string)
  default = ["1.99.1"]
}

variable "runner_version" {
  type    = string
  default = "2.339.1"
}

variable "runner_sha256" {
  type    = string
  default = "54f810059f43463d2caf9d57fec2fc04fab8f57fd207c6d77be57ff7f07ba11f"
}

# Canonical's current Ubuntu 26.04, as SC-Builder runs.
data "amazon-parameterstore" "ubuntu" {
  region = var.region
  name   = "/aws/service/canonical/ubuntu/server/26.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

locals {
  tags = {
    Project = "routing-builder"
    Name    = "routing-builder"
    Rust    = join(" ", var.rust_toolchains)
    Runner  = var.runner_version
  }
}

source "amazon-ebs" "builder" {
  region        = var.region
  source_ami    = data.amazon-parameterstore.ubuntu.value
  ami_name      = "routing-builder-${formatdate("YYYYMMDD-hhmmss", timestamp())}"
  instance_type = "m5.large" # Only installs software; the image then runs on m5.4xlarge.
  ssh_username  = "ubuntu"

  subnet_id                                 = var.subnet_id
  associate_public_ip_address               = true
  temporary_security_group_source_public_ip = true # SSH from this computer's address only.

  # If Packer itself is lost, the machine still goes when it is shut down.
  shutdown_behavior = "terminate"

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }
  imds_support = "v2.0"

  launch_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_type           = "gp3"
    volume_size           = 16
    encrypted             = true
    delete_on_termination = true
  }

  tags            = local.tags
  snapshot_tags   = local.tags
  run_tags        = local.tags
  run_volume_tags = local.tags
}

build {
  sources = ["source.amazon-ebs.builder"]

  provisioner "file" {
    source      = "${path.root}/files"
    destination = "/tmp/routing"
  }

  provisioner "shell" {
    script          = "${path.root}/provision.sh"
    execute_command = "sudo env {{ .Vars }} bash {{ .Path }}"
    env = {
      RUST_TOOLCHAINS = join(" ", var.rust_toolchains)
      RUNNER_VERSION  = var.runner_version
      RUNNER_SHA256   = var.runner_sha256
    }
  }
}
