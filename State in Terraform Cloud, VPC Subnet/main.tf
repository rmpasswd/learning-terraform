provider "aws" {
    region  =  "ap-southeast-1"
}

resource "aws_vpc" "vpc_tf" {
    cidr_block =  "10.0.0.0/16"
}

resource "aws_subnet"  main_subnet {

    vpc_id = aws_vpc.vpc_tf.id
    cidr_block =  "10.0.0.0/24"

}