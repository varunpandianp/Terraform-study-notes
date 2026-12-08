
resource "aws_instance" "tf-example" {
  ami             =var.ami
  instance_type   = var.instance
  key_name        = "skoda-key-updated"
  security_groups = ["skoda-sg"]
  tags = {
    Name = "terraform-example-instance"
  }
}
