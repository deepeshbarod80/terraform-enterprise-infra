resource "aws_db_subnet_group" "this" {
  name       = "${var.env}-db-subnet-group"
  subnet_ids = var.subnet_ids
  tags       = var.tags
}

# Note: In a real Warm Standby, you would add an aws_db_instance here 
# with replicate_source_db = var.primary_db_arn
