output "vpc_id" {
  value = aws_vpc.this.id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id

  # Nodes need the NAT route before they can join the cluster.
  depends_on = [aws_route_table_association.private]
}
