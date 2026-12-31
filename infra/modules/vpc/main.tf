data "aws_availability_zones" "azs" {
  state = "available"
}

resource "vpc" "gatus-vpc" {
  cidr_block = "10.0.0.0/16"
}

# ==========================================
# SUBNETS
# ==========================================

#PUBLIC SUBNETS 
resource "aws_subnet" "public_subnet" {
  vpc_id            = aws_vpc.gatus.id
  cidr_block        = "10.0.${count.index}.0/24"
  availability_zone = data.aws_availability_zones.azs.names[count.index]
  count             = 2

  tags = {
    Name = "public-subnet-${count.index + 1}"
  }
}


#PRIVATE SUBNETS
resource "aws_subnet" "private_subnet" {
  vpc_id            = aws_vpc.gatus.id
  cidr_block        = "10.0.${count.index + 3}.0/24"
  availability_zone = data.aws_availability_zones.azs.names[count.index]
  count             = 2

  tags = {
    Name = "private-subnet-${count.index + 1}"
  }
}

# ==========================================
# INTERNET GATEWAY
# ==========================================

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.gatus.id

  tags = {
    Name = "gatus-igw"
  }
}

# ==========================================
# ROUTE TABLES
# ==========================================

resource "aws_route_table" "public_route" {
  vpc_id = aws_vpc.gatus.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "public-route"
  }
}

resource "aws_route_table" "private_route" {
  vpc_id = aws_vpc.gatus.id

  tags = {
    Name = "private-route"
  }
}


# ==========================================
# ROUTE TABLE ASSOCIATION
# ==========================================

resource "aws_route_table_association" "public-assoc" {
  count          = 2
  subnet_id      = aws_subnet.public_subnet
  route_table_id = aws_route_table.public_route
}

resource "aws_route_table_association" "private-assoc" {
  count          = 2
  subnet_id      = aws_subnet.private_subnet
  route_table_id = aws_route_table.private_route
}


