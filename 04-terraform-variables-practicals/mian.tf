resource "aws_instance" "app" {
  ami           = "ami-xxxxxxxx"
  instance_type = var.instance_type

  tags = {
    Name        = "application"
    Environment = var.environment
  }
}