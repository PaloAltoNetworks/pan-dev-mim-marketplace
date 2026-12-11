# AWS Private CA Service

AWS Private Certificate Authority provides private CAs managed by AWS. Certificate Manager, SaaS connects to AWS Private CA as a certificate authority, so you can request and renew private certificates from your AWS CA and manage them alongside every other certificate in your inventory.

Request policies decide which teams can request certificates from which AWS Private CA products, so certificates issued in AWS follow the same rules as the rest of your PKI.

**Value Highlights**

- **Issue from AWS private CAs**: request and renew certificates from AWS Private CA through Certificate Manager, SaaS.
- **Import existing certificates**: bring certificates the CA has already issued into your inventory, with optional scheduled import.
- **Enforce policy**: map AWS Private CA products to request policies so only approved certificates are issued.
- **Reduce PKI overhead**: use AWS-managed CAs instead of running your own CA servers.

**How it Works**

You add an AWS Private CA Connector under **Integrations > Certificate Authorities**, choose a VSatellite, and enter the AWS region, the ARN of your private CA and an AWS access key and secret key. The AWS integration IAM role needs the AWS Private CA and ACM permissions listed in the documentation. After a connection test, you choose which CA products to map to request policies and whether to import revoked or expired certificates. You can also name an S3 bucket for AWS Private CA audit reports. The CA is then available to request policies. See the documentation link for setup steps.

**Applicability**

The AWS Private CA connector is a Preview feature and isn't yet generally available. Functionality and behavior can change before general availability.

**Solution Components**

- Certificate Manager, SaaS with at least one active VSatellite
- [AWS Private Certificate Authority](https://aws.amazon.com/private-ca/)

**Certificate Manager, SaaS is the product formerly known as Venafi TLS Protect Cloud**
