resource "aws_kms_key" "this" {
  description             = "${var.env}-${var.description}"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  tags                    = var.tags
}

resource "aws_kms_alias" "this" {
  name          = "alias/${var.env}-app-key"
  target_key_id = aws_kms_key.this.key_id
}
