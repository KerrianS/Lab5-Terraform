output "vpc_id" {
  value = data.aws_vpc.lab5.id
}

output "private_subnet_id" {
  value = aws_subnet.private.id
}

output "public_subnet_ids" {
  value = [aws_subnet.public_a.id, aws_subnet.public_b.id]
}

output "public_sg_id" {
  value = aws_security_group.public.id
}

output "internal_sg_id" {
  value = aws_security_group.internal.id
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "nginx_target_group_arn" {
  value = module.alb.nginx_target_group_arn
}

output "tomcat_target_group_arn" {
  value = module.alb.tomcat_target_group_arn
}
