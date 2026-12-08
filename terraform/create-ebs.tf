

resource "aws_ebs_volume" "example-ebs" {
  availability_zone = "us-west-2a"
  size              = 1

  tags = {
    Name = "HelloWorld-ebs"
  }
}
