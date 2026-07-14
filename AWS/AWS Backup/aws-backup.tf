######## IAM Role for AWS Backup ########

resource "aws_iam_role" "backup_role" {
  name = "AWSBackupServiceRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "backup.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}

locals {
  backup_policies = [
    "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup",
    "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores",
    "arn:aws:iam::aws:policy/AWSBackupServiceRolePolicyForS3Backup",
    "arn:aws:iam::aws:policy/AWSBackupServiceRolePolicyForS3Restore"
  ]
}

resource "aws_iam_role_policy_attachment" "backup" {
  for_each = toset(local.backup_policies)

  role       = aws_iam_role.backup_role.name
  policy_arn = each.value
}

#########Backup Vault Code ############

resource "aws_backup_vault" "vault" {

  name = "tfstate-backup-vault"

}


resource "aws_backup_plan" "plan" {

  name = "tfstate-backup-plan"

  rule {

    rule_name = "daily-s3-backup"

    target_vault_name = aws_backup_vault.vault.name

    schedule = "cron(30 19 * * ? *)"

    lifecycle {
      delete_after = 7
    }
  }

  }


resource "aws_backup_selection" "s3" {

  iam_role_arn = aws_iam_role.backup_role.arn

  name = "s3-backup-selection"

  plan_id = aws_backup_plan.plan.id

  selection_tag {

    type = "STRINGEQUALS"

    key = "Backup"

    value = "True"
  }
}
