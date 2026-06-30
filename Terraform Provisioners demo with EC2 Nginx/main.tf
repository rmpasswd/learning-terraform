provider "aws" {
    region = "ap-southeast-1"
}


resource "aws_key_pair" "sshkey" {
    key_name        = "ssh_key"
    public_key      = file("~/.ssh/id_rsa.pub")
}


resource "aws_security_group" "mysg" {
    name_prefix     = "mysg1"
    vpc_id          = "vpc-0d8f4ce8d276edf82"

    ingress {
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress {
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
}

resource "aws_instance" "myec2" {
    ami             = "ami-071686d0dbc597090"
    instance_type   = "t2.micro"
    key_name        = aws_key_pair.sshkey.key_name
    subnet_id       = "subnet-02aeba1e074be420a"
    vpc_security_group_ids      =   [aws_security_group.mysg.id]
    associate_public_ip_address =   true


    provisioner "remote-exec" {
        connection {
            type        = "ssh"
            user        = "ubuntu"
            private_key = file("~/.ssh/id_rsa")
            host        = self.public_ip
        }

        inline =[
            "sudo apt update -y",
            "sudo apt install nginx -y",
            "sudo systemctl enable --now nginx"  
        ]
    }

    provisioner "local-exec" {
        command = "echo Instance ${self.public_ip} created! > instance_ip.txt"
    }
    # Provisioner block is intended inside aws_instance resource so that we can use self keyword

    provisioner "remote-exec" {
        when    =   destroy # quoted keywords are deprecated. "destroy" gives such warning.
        connection {
            type        = "ssh"
            user        = "ubuntu"
            private_key = file("~/.ssh/id_rsa")
            host        = self.public_ip
        }
        inline = [
            "sudo systemctl stop nginx",
            "sudo apt remove -y nginx"
        ]
    }

    provisioner "local-exec" {
        when    = destroy
        command =   "echo Instance ${self.public_ip} destroyed > instance_ip.txt"
    }

}