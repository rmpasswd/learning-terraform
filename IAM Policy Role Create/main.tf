resource "aws_iam_policy" "policyBucket" {
    name    = "policyBucket1"
    description = "IAM policy to allow S3 access"

    policy = jsonencode({
        Version = "2012-10-17"
        Statement   =   [
            {
                Effect = "Allow"
                Action = [
                    "s3:ListBucket",
                    "s3:GetObject"
                ]
                Resource = "*"
            }
        ]
    })
}

resource "aws_iam_role" "myrole" {
    name = "myrole1"

    assume_role_policy  =   jsonencode({
        Version     =   "2012-10-17"
        Statement   = [
            {
                Effect  =   "Allow"
                Principal   =   {
                    Service =   "ec2.amazonaws.com"
                }
                Action  =   "sts:AssumeRole"
            }
        ]
    })
}

resource "aws_iam_role_policy_attachment" "attach123" {
    role        = aws_iam_policy.policyBucket.name
    policy_arn  = aws_iam_policy.policyBucket.arn
}

