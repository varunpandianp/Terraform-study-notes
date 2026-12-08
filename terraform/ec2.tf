
resource "aws_instance" "tf-example" {
  ami             = "ami-0045c877f25366354"
  instance_type   = "t3.micro"
  key_name        = "skoda-key-updated"
  security_groups = ["skoda-sg"]
  tags = {
    Name = "terraform-example-instance"
  }
}
