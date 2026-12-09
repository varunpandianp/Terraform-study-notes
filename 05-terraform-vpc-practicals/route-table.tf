resource "aws_route_table" "public-rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "Public-route-table"
  }
}

resource "aws_route_table_association" "public-association" {
  route_table_id = aws_route_table.public-rt.id
  subnet_id      = aws_subnet.public.id
}

resource "aws_route_table" "private-rt" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "Private route tabel"
  }
}

resource "aws_route_table_association" "private-association" {
  route_table_id = aws_route_table.private-rt.id
  subnet_id      = aws_subnet.private.id
}

