# Game Recommendation Bot – Setup, Changes & Execution Guide (AWS EC2)

This document clearly outlines **what and where** you need to make changes in the project files, followed by the **exact step-by-step commands** to run the complete infrastructure, deployment, and monitoring on AWS.

---

## 📌 Summary: What You Need to Change

You only need to configure **three specific files** before and during deployment:

| # | File to Change | What to Change | Why |
|---|----------------|----------------|-----|
| **1** | [`terraform/terraform.tfvars`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/terraform/terraform.tfvars.example) | Path to your SSH public key (`id_rsa.pub`) | Allows you to log in to the AWS EC2 instance via SSH. |
| **2** | [`ansible/inventory.ini`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/ansible/inventory.ini) | Replace `YOUR_AWS_PUBLIC_IP` with Terraform output IP | Tells Ansible which server to configure and deploy to. |
| **3** | [`nagios/services.cfg`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/nagios/services.cfg) | Set your email address (`email your_email@example.com`) | Delivers email notifications when website or backend goes DOWN or RECOVERS. |

---

## 📝 Part 1: Where & How to Make Changes

### File 1: `terraform/terraform.tfvars`
📁 Location: [`terraform/`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/terraform/)

1. Create `terraform.tfvars` from the provided example:
   ```bash
   cd terraform
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Open `terraform.tfvars` in any editor:
   ```hcl
   # Change these values if needed:
   aws_region          = "us-east-1"              # AWS region (e.g., us-east-1, us-west-2)
   instance_type       = "t2.micro"               # Free-tier eligible or low-cost instance
   key_name            = "gamebot-key"            # AWS SSH Key Pair name
   root_volume_size    = 30                       # Storage size in GB

   # ⚠️ MUST VERIFY: Path to your local public SSH key:
   # On Windows: "C:/Users/<YourUsername>/.ssh/id_rsa.pub"
   # On Linux/Mac/WSL: "~/.ssh/id_rsa.pub"
   ssh_public_key_path = "~/.ssh/id_rsa.pub"

   # Allowed IP for SSH (leave 0.0.0.0/0 or put your own IP):
   admin_ip_cidr       = "0.0.0.0/0"
   ```

> [!TIP]
> If you don't have an SSH key yet, create one by running:
> ```bash
> ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa
> ```

---

### File 2: `ansible/inventory.ini`
📁 Location: [`ansible/`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/ansible/)

After running `terraform apply`, Terraform prints your EC2 instance's `public_ip_address` (e.g., `54.210.12.34`).

Open [`ansible/inventory.ini`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/ansible/inventory.ini):
```ini
[gamebot]
# ⚠️ REPLACE YOUR_AWS_PUBLIC_IP with the IP output by Terraform:
aws-ec2 ansible_host=YOUR_AWS_PUBLIC_IP ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_rsa
```

**Example after changing:**
```ini
[gamebot]
aws-ec2 ansible_host=54.210.12.34 ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_rsa
```

---

### File 3: `nagios/services.cfg`
📁 Location: [`nagios/`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/nagios/)

Open [`nagios/services.cfg`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/nagios/services.cfg):
1. **Set your Alert Email** (Line 24):
   ```cfg
   email                           your_actual_email@gmail.com
   ```
2. **Set Monitored Server Address** (Line 41):
   - Leave `address 127.0.0.1` if Nagios is installed on the same server.
   - Or replace with `address YOUR_AWS_PUBLIC_IP` if Nagios is running on your local machine / WSL.

#### How Alert Notifications Work:
- **`notifications_enabled 1`**: Enables active email dispatching.
- **`notification_options w,u,c,r`**:
  - `c` (Critical): Triggers when the website or backend fails.
  - `r` (Recovery): Triggers when the service comes back online.
- **`notification_interval 30`**: Re-alerts every 30 minutes if the issue remains unresolved.

---

### File 4: `backend/.env` (Optional - Already Pre-configured)
📁 Location: [`backend/`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/backend/)

The RAWG API key is already configured in the code. If you wish to use your own free key from [rawg.io/apidocs](https://rawg.io/apidocs), update:
- `backend/.env` line 4: `RAWG_API_KEY=your_key_here`
- `ansible/deploy.yml` line 15: `rawg_api_key: "your_key_here"`

---

## 🚀 Part 2: Step-by-Step Execution Guide

### Step 0: Authenticate with AWS CLI
Before running Terraform, ensure AWS CLI is authenticated:

```bash
# 1. Configure AWS credentials
aws configure

# 2. Verify caller identity
aws sts get-caller-identity
```

---

### Step 1: Provision AWS EC2 Infrastructure with Terraform
Navigate to the `terraform` directory:

```bash
cd terraform

# 1. Initialize AWS provider plugins
terraform init

# 2. Check configuration syntax (should say: "Success! The configuration is valid.")
terraform validate

# 3. Preview resources to be created
terraform plan

# 4. Create the resources on AWS
terraform apply
```

Type `yes` when prompted.

**Outputs to Note Down:**
At the end of `terraform apply`, you will see:
```text
Apply complete! Resources: 3 added, 0 changed, 0 destroyed.

Outputs:

availability_zone = "us-east-1a"
instance_id = "i-0123456789abcdef0"
public_ip_address = "54.210.12.34"
ssh_connection_command = "ssh -i <private_key_path> ubuntu@54.210.12.34"
website_url = "http://54.210.12.34"
```
👉 Copy the `public_ip_address` value!

---

### Step 2: Deploy the Application with Ansible
Navigate to the `ansible` directory:

```bash
cd ../ansible

# 1. Edit inventory.ini and paste your public_ip_address:
# nano inventory.ini

# 2. Test SSH connectivity to the AWS EC2 instance
ansible -i inventory.ini all -m ping
```
*(Should return: `"ping": "pong"` and green SUCCESS).*

```bash
# 3. Deploy the Game Recommendation Bot
ansible-playbook -i inventory.ini deploy.yml
```

**What Ansible executes automatically:**
- Updates Ubuntu packages and installs `git`, `curl`, `ufw`.
- Installs Node.js 20.x and npm.
- Installs Nginx web server.
- Clones/syncs code to `/var/www/gamebot`.
- Installs backend dependencies (`npm install`).
- Builds the React frontend (`npm run build`).
- Configures Nginx reverse proxy (Port 80 -> Frontend, `/api/` -> Port 5000).
- Sets up systemd service `gamebot.service`.
- Starts and enables all services.

---

### Step 3: Configure Monitoring with Nagios Core
Nagios monitors two checks:
1. **Website HTTP Availability** (Port 80)
2. **Backend Health** (Port 5000 `/health`)

On your monitoring machine (or local Ubuntu WSL environment):

```bash
# 1. Copy services.cfg to Nagios configuration directory
sudo cp nagios/services.cfg /etc/nagios4/conf.d/gamebot.cfg

# 2. Edit /etc/nagios4/conf.d/gamebot.cfg to set your AWS public IP:
# sudo nano /etc/nagios4/conf.d/gamebot.cfg
# Change: address 127.0.0.1  -->  address YOUR_AWS_PUBLIC_IP

# 3. Verify Nagios syntax
sudo nagios4 -v /etc/nagios4/nagios.cfg

# 4. Restart Nagios
sudo systemctl restart nagios4
```

Open your browser and navigate to:
```text
http://localhost/nagios4   (or http://<MONITORING_IP>/nagios4)
```
Click **Services** in the sidebar. Both **1. Website HTTP Check** and **2. Backend Health Check** will show green **OK** badges.

---

## 🧪 Part 3: How to Test & Verify

### 1. Open the Live Website in Browser
Open `http://<YOUR_AWS_PUBLIC_IP>` in any web browser.
- You will see the **GameGuru** chatbot.
- Select your preferred Genres, Platforms, and Tags.
- Click **Get Recommendations** to see game cards loaded with cover art and descriptions.

### 2. Verify Backend Health Endpoint via Terminal
```bash
curl http://<YOUR_AWS_PUBLIC_IP>/health
```
**Expected Response:**
```json
{
  "status": "UP",
  "service": "game-recommendation-backend",
  "uptime": 180,
  "timestamp": "2026-11-20T12:00:00.000Z",
  "databases": {
    "mongodb": "connected",
    "redis": "connected"
  }
}
```

### 3. Check Services on the AWS EC2 Instance directly
```bash
ssh -i ~/.ssh/id_rsa ubuntu@<YOUR_AWS_PUBLIC_IP>

# Check backend systemd service status
sudo systemctl status gamebot

# Check Nginx status
sudo systemctl status nginx
```

---

## 🧹 Part 4: How to Tear Down Infrastructure (When Done)

To avoid consuming AWS free tier or cloud credits when you are done with your practical demonstration:

```bash
cd terraform
terraform destroy
```
Type `yes` when prompted. Terraform will cleanly delete the EC2 instance, security group, and key pair.

---

## ⚠️ Common Errors & Quick Fixes

| Issue | Cause | Fix |
|---|---|---|
| `aws: command not found` | AWS CLI is not installed | Install from [aws.amazon.com/cli](https://aws.amazon.com/cli/) or run `winget install -e --id Amazon.AWSCLI`. |
| `The security token included in the request is invalid` | Expired or incorrect AWS keys | Run `aws configure` and check `aws sts get-caller-identity`. |
| `Permission denied (publickey)` | SSH key mismatch | Check `ssh_public_key_path` in `terraform.tfvars`. Ensure private key `~/.ssh/id_rsa` matches the public key uploaded to `aws_key_pair`. |
| `Connection timed out` on SSH / HTTP | Security group rule or wrong IP | Verify that `admin_ip_cidr` in `terraform.tfvars` is `"0.0.0.0/0"` or matches your current public IP. |
| Ansible `host unreachable` | EC2 instance still booting | Wait 30–60 seconds after `terraform apply` before running Ansible so Ubuntu finishes cloud-init. |
