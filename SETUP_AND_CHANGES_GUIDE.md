# Game Recommendation Bot – Setup, Changes & Execution Guide

This document clearly outlines **what and where** you need to make changes in the project files, followed by the **exact step-by-step commands** to run the complete infrastructure, deployment, and monitoring.

---

## 📌 Summary: What You Need to Change

You only need to configure **three specific files** before and during deployment:

| # | File to Change | What to Change | Why |
|---|----------------|----------------|-----|
| **1** | [`terraform/terraform.tfvars`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/terraform/terraform.tfvars.example) | Path to your SSH public key (`id_rsa.pub`) | Allows you to log in to the Azure VM via SSH. |
| **2** | [`ansible/inventory.ini`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/ansible/inventory.ini) | Replace `YOUR_AZURE_PUBLIC_IP` with Terraform output IP | Tells Ansible which server to configure and deploy to. |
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
   azure_location      = "eastus"                 # Azure region (e.g., eastus, centralus)
   resource_group_name = "rg-gamebot-devops"      # Resource group name
   vm_name             = "gamebot-vm"             # VM name
   vm_size             = "Standard_B1s"           # VM size (Standard_B1s is free/cheap)
   admin_username      = "azureuser"              # Linux user name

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

After running `terraform apply`, Terraform prints your Azure VM's `public_ip_address` (e.g., `20.81.45.110`).

Open [`ansible/inventory.ini`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/ansible/inventory.ini):
```ini
[gamebot]
# ⚠️ REPLACE YOUR_AZURE_PUBLIC_IP with the IP output by Terraform:
azure-vm ansible_host=YOUR_AZURE_PUBLIC_IP ansible_user=azureuser ansible_ssh_private_key_file=~/.ssh/id_rsa
```

**Example after changing:**
```ini
[gamebot]
azure-vm ansible_host=20.81.45.110 ansible_user=azureuser ansible_ssh_private_key_file=~/.ssh/id_rsa
```

---

### File 3: `nagios/services.cfg`
📁 Location: [`nagios/`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/nagios/)

Open [`nagios/services.cfg`](file:///C:/Users/amits/OneDrive/Desktop/Devopsca3/nagios/services.cfg):
1. **Set your Alert Email** (Line 23):
   ```cfg
   email                           your_actual_email@gmail.com
   ```
2. **Set Monitored Server Address** (Line 38):
   - Leave `address 127.0.0.1` if Nagios is installed on the same server.
   - Or replace with `address YOUR_AZURE_PUBLIC_IP` if Nagios is running on your local machine / WSL.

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
- `ansible/deploy.yml` line 14: `rawg_api_key: "your_key_here"`

---

## 🚀 Part 2: Step-by-Step Execution Guide

### Step 0: Log in to Microsoft Azure
Before running Terraform, ensure Azure CLI is authenticated:

```bash
# 1. Log in to Azure (opens a browser window)
az login

# 2. Check your active subscription
az account show

# If you have multiple subscriptions, select the one you want to use:
# az account set --subscription "Your-Subscription-Name"
```

---

### Step 1: Provision Azure Infrastructure with Terraform
Navigate to the `terraform` directory:

```bash
cd terraform

# 1. Initialize Azure provider plugins
terraform init

# 2. Check configuration syntax (should say: "Success! The configuration is valid.")
terraform validate

# 3. Preview resources to be created
terraform plan

# 4. Create the resources on Microsoft Azure
terraform apply
```

Type `yes` when prompted.

**Output to Note Down:**
At the end of `terraform apply`, you will see:
```text
Apply complete! Resources: 7 added, 0 changed, 0 destroyed.

Outputs:

public_ip_address = "20.81.45.110"
resource_group_name = "rg-gamebot-devops"
ssh_connection_command = "ssh -i <private_key_path> azureuser@20.81.45.110"
vm_name = "gamebot-vm"
website_url = "http://20.81.45.110"
```
👉 Copy the `public_ip_address` value!

---

### Step 2: Deploy the Application with Ansible
Navigate to the `ansible` directory:

```bash
cd ../ansible

# 1. Edit inventory.ini and paste your public_ip_address:
# nano inventory.ini

# 2. Test SSH connectivity to the Azure VM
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

# 2. Edit /etc/nagios4/conf.d/gamebot.cfg to set your Azure public IP:
# sudo nano /etc/nagios4/conf.d/gamebot.cfg
# Change: address 127.0.0.1  -->  address YOUR_AZURE_PUBLIC_IP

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
Open `http://<YOUR_AZURE_PUBLIC_IP>` in any web browser.
- You will see the **GameGuru** chatbot.
- Select your preferred Genres, Platforms, and Tags.
- Click **Get Recommendations** to see game cards loaded with cover art and descriptions.

### 2. Verify Backend Health Endpoint via Terminal
```bash
curl http://<YOUR_AZURE_PUBLIC_IP>/health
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

### 3. Check Services on the Azure VM directly
```bash
ssh -i ~/.ssh/id_rsa azureuser@<YOUR_AZURE_PUBLIC_IP>

# Check backend systemd service status
sudo systemctl status gamebot

# Check Nginx status
sudo systemctl status nginx
```

---

### 4. How to Test & Simulate a Nagios Alert (Demo)

To demonstrate Nagios alert notifications to your professor or evaluator:

1. **Simulate a Failure (Trigger Critical Alert)**:
   ```bash
   ssh -i ~/.ssh/id_rsa azureuser@<YOUR_AZURE_PUBLIC_IP>
   sudo systemctl stop gamebot
   ```
   - Nagios will detect `/health` is unreachable.
   - The check transitions from **OK** to **CRITICAL**.
   - Nagios triggers a **CRITICAL Service Alert** notification!

2. **Simulate Service Recovery (Trigger Recovery Alert)**:
   ```bash
   sudo systemctl start gamebot
   ```
   - Nagios re-checks the endpoint and detects HTTP 200 with status `"UP"`.
   - The check transitions back to **OK**.
   - Nagios triggers a **RECOVERY Service Alert** notification!

---

## 🧹 Part 4: How to Tear Down Infrastructure (When Done)

To avoid consuming Azure cloud credits when you are done with your practical demonstration:

```bash
cd terraform
terraform destroy
```
Type `yes` when prompted. Terraform will cleanly delete all 7 Azure resources.

---

## ⚠️ Common Errors & Quick Fixes

| Issue | Cause | Fix |
|-------|-------|-----|
| `az: command not found` | Azure CLI is not installed | Install from [aka.ms/installazurecliwindows](https://learn.microsoft.com/cli/azure/install-azure-cli-windows) or run `winget install -e --id Microsoft.AzureCLI`. |
| `Permission denied (publickey)` | SSH key mismatch | Check `ssh_public_key_path` in `terraform.tfvars`. Ensure private key `~/.ssh/id_rsa` matches the public key uploaded. |
| `Connection timed out` on SSH / HTTP | NSG rule or wrong IP | Verify that `admin_ip_cidr` in `terraform.tfvars` is `"0.0.0.0/0"` or matches your current public IP. |
| Ansible `host unreachable` | VM still booting | Wait 30–60 seconds after `terraform apply` before running Ansible so Ubuntu finishes cloud-init. |
