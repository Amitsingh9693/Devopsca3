# Complete AWS Setup & Configuration Guide for WSL Ubuntu 24.04

This guide covers everything you need to set up Amazon Web Services (AWS), generate access credentials, install the AWS CLI in **WSL (Ubuntu 24.04 LTS)**, and configure authentication so Terraform and Ansible can provision your server without errors.

---

## 1. Setting Up Your AWS Account & IAM User Credentials

To provision resources with Terraform, you need an **AWS Access Key ID** and **Secret Access Key**. Using an IAM user with appropriate permissions is best practice.

### Step 1.1: Log in to AWS Console
1. Open the [AWS Management Console](https://aws.amazon.com/console/).
2. Sign in with your Root or IAM account.

### Step 1.2: Create an IAM User for Terraform
1. In the top search bar, type **IAM** and click **IAM**.
2. In the left navigation panel, click **Users** → **Create user**.
3. **User name**: `gamebot-devops-admin`.
4. Leave "Provide user access to the AWS Management Console" **unchecked** (this user is for CLI/Terraform automation). Click **Next**.
5. **Set permissions**:
   - Select **Attach policies directly**.
   - Search for and check `AdministratorAccess` (or `AmazonEC2FullAccess` and `IAMFullAccess`).
   - Click **Next** → **Create user**.

### Step 1.3: Generate Access Keys
1. In the Users list, click on `gamebot-devops-admin`.
2. Select the **Security credentials** tab.
3. Scroll down to **Access keys** and click **Create access key**.
4. Select **Command Line Interface (CLI)** as the use case.
5. Check the confirmation box and click **Next**.
6. (Optional) Set a description tag like `DevOps Project CLI`.
7. Click **Create access key**.
8. ⚠️ **IMPORTANT**:
   - Copy the **Access Key** (e.g., `AKIAIOSFODNN7EXAMPLE`).
   - Copy or show the **Secret Access Key** (e.g., `wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY`).
   - Click **Download .csv file** to save them safely. You will not be able to see the secret key again after closing this page!

---

## 2. Installing AWS CLI in WSL Ubuntu 24.04

Open your **Ubuntu 24.04 terminal** in WSL. Run the following commands:

```bash
# 1. Update package lists and install unzip & curl
sudo apt update && sudo apt install -y curl unzip

# 2. Download the official AWS CLI v2 Linux installer
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"

# 3. Unzip the installer
unzip -q awscliv2.zip

# 4. Install AWS CLI
sudo ./aws/install

# 5. Clean up installer files
rm -rf aws awscliv2.zip

# 6. Verify installation
aws --version
```
Expected output:
```text
aws-cli/2.x.x Python/3.x.x Linux/...
```

---

## 3. Configuring AWS CLI Authentication in WSL

Run the configuration wizard in WSL:

```bash
aws configure
```

Enter your details when prompted:
```text
AWS Access Key ID [None]: AKIA... (Paste your Access Key ID here)
AWS Secret Access Key [None]: wJal... (Paste your Secret Access Key here)
Default region name [None]: us-east-1
Default output format [None]: json
```

### Verify Authentication:
Run:
```bash
aws sts get-caller-identity
```

**Expected Successful Output:**
```json
{
    "UserId": "AIDAXXXXXXXXXXXXXXXXX",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/gamebot-devops-admin"
}
```
If you see your `UserId` and `Account`, AWS authentication is successfully configured!

---

## 4. SSH Key Pair Setup for EC2 in WSL

Terraform needs an SSH public key to authorize your connection to the EC2 instance, and Ansible needs the private key to connect.

### Check if you already have an SSH key in WSL:
```bash
ls -la ~/.ssh/id_rsa.pub
```

### If you do not have one, generate a new 4096-bit RSA key:
```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""
```
- This creates:
  - Private key: `~/.ssh/id_rsa`
  - Public key: `~/.ssh/id_rsa.pub`
- Set strict permissions for the private key:
  ```bash
  chmod 600 ~/.ssh/id_rsa
  ```

---

## 5. Installing Terraform & Ansible in WSL Ubuntu 24.04

If not already installed inside your WSL Ubuntu:

### Install Terraform:
```bash
# 1. Install prerequisites
sudo apt-get update && sudo apt-get install -y gnupg software-properties-common curl

# 2. Add HashiCorp GPG key
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg

# 3. Add official HashiCorp Linux repository
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list

# 4. Install Terraform
sudo apt-get update && sudo apt-get install -y terraform

# 5. Verify Terraform
terraform -version
```

### Install Ansible:
```bash
sudo apt update && sudo apt install -y ansible
ansible --version
```

---

## 6. AWS Security & Cost Control (AWS Free Tier)

1. **Instance Type**:
   - `t2.micro` or `t3.micro` is eligible under the AWS Free Tier (750 hours/month for the first 12 months).
   - In [`terraform/variables.tf`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/terraform/variables.tf), `instance_type` defaults to `t2.micro`.
2. **Security Rules**:
   - The provisioned Security Group only opens:
     - **Port 22**: SSH (restricted to your administrator IP CIDR).
     - **Port 80**: HTTP web application traffic.
     - **Port 443**: HTTPS web application traffic.
   - Internal ports (5000, 27017, 6379) are completely blocked from the internet.
3. **Clean Teardown**:
   - When you are done demonstrating the project, run `terraform destroy` to terminate the EC2 instance and delete the storage volume, ensuring zero unexpected cloud costs.
