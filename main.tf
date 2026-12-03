resource "aws_instance" "workstation" {
    ami = "ami-0220d79f3f480ecf5"
    instance_type = "t3.small"
    subnet_id   = "subnet-0915d5956f61fe4fa"
    vpc_security_group_ids = [aws_security_group.workstation.id]
    root_block_device {
        volume_size = 50
        volume_type = "gp3"
    }
    
    ebs_block_device {
    device_name = "/dev/sdf"
    volume_size = 5
    volume_type = "gp3"
  }

  user_data = <<-EOF
    #!/bin/bash
    set -e
    DEV=/dev/nvme1n1          # /dev/xvdf on non-Nitro instance types
    mkfs -t xfs $DEV
    UUID=$(blkid -s UUID -o value $DEV)
    echo "UUID=$UUID /tmp xfs defaults,nofail,noatime 0 0" >> /etc/fstab
    mount /tmp
    chmod 1777 /tmp
  EOF
}

}

resource "aws_security_group" "workstation" {
    name        = "allow-all-workstation"
    description = "Allow TLS inbound traffic and all outbound traffic"
    vpc_id = var.vpc_id

    egress {
        from_port           = 0
        to_port             = 0
        protocol            = "-1"
        cidr_blocks         = ["0.0.0.0/0"]
        ipv6_cidr_blocks    = ["::/0"]
    }

    ingress {
        from_port           = 0
        to_port             = 0
        protocol            = "-1"
        cidr_blocks         = ["0.0.0.0/0"]
    }

}
