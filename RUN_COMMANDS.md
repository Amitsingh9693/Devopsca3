# Complete Execution Commands Guide (WSL Ubuntu 24.04)

This file contains the exact, copy-paste commands to provision, deploy, monitor, and clean up the **Game Recommendation Bot** on **AWS EC2** using your **WSL Ubuntu 24.04 terminal**.

---

## 📍 Step 0: Open Project Directory in WSL

Open your **Ubuntu 24.04** terminal in WSL and navigate to your Windows project folder:

```bash
cd /mnt/c/Users/amits/OneDrive/Desktop/Devopsca3
```

Confirm that the project files are visible:
```bash
ls -la
```

---

## 🔑 Step 1: Verify AWS Authentication & SSH Key

Check that your AWS credentials and SSH key exist in WSL:

```bash
# 1. Verify AWS Identity (must show your account & IAM user)
aws sts get-caller-identity

# 2. Check for SSH key pair (creates one if missing)
if [ ! -f ~/.ssh/id_rsa ]; then
    ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""
    chmod 600 ~/.ssh/id_rsa
fi
ls -la ~/.ssh/id_rsa.pub
```

---

## 🏗️ Step 2: Provision AWS EC2 with Terraform

Navigate to the `terraform/` folder:

```bash
cd /mnt/c/Users/amits/OneDrive/Desktop/Devopsca3/terraform

# 1. Create your terraform.tfvars file
cp terraform.tfvars.example terraform.tfvars

# 2. Initialize the official AWS Terraform provider
terraform init

# 3. Validate configuration syntax
terraform validate
# Should display: "Success! The configuration is valid."

# 4. Preview the resources to be provisioned
terraform plan

# 5. Provision the EC2 instance, Security Group, and Key Pair
terraform apply -auto-approve
```

### 📋 Note Down the Outputs
When `terraform apply` finishes, it prints:
- `public_ip_address`: e.g. `54.210.12.34`
- `instance_id`: e.g. `i-0123456789abcdef0`
- `ssh_connection_command`: e.g. `ssh -i <private_key_path> ubuntu@54.210.12.34`
- `website_url`: e.g. `http://54.210.12.34`

> [!IMPORTANT]
> Save the `public_ip_address` value! You will use it in Step 3.
> Wait 30–60 seconds for Ubuntu on the EC2 instance to finish cloud-init booting before running Ansible.

---

## 🚀 Step 3: Deploy Application with Ansible

Navigate to the `ansible/` folder:

```bash
cd /mnt/c/Users/amits/OneDrive/Desktop/Devopsca3/ansible
```

### 1. Update `inventory.ini` with your EC2 Public IP:
Replace `YOUR_AWS_PUBLIC_IP` with your actual EC2 public IP. You can do this with `nano inventory.ini` or with this one-liner (replace `54.210.12.34` with your IP):

```bash
# Example one-liner to update inventory.ini (replace 54.210.12.34 with your actual EC2 IP):
EC2_IP="YOUR_ACTUAL_EC2_IP_HERE"
sed -i "s/YOUR_AWS_PUBLIC_IP/$EC2_IP/g" inventory.ini
```

### 2. Test SSH Connection to EC2:
```bash
ansible -i inventory.ini all -m ping --ssh-extra-args="-o StrictHostKeyChecking=no"
```
*Expected response: Green `"ping": "pong"` and `SUCCESS`.*

### 3. Run Application Deployment Playbook:
```bash
ansible-playbook -i inventory.ini deploy.yml --ssh-extra-args="-o StrictHostKeyChecking=no"
```

Ansible will automatically:
1. Update Ubuntu packages and install system tools (`git`, `curl`, `ufw`).
2. Install **Node.js 20.x** and **npm**.
3. Install **Nginx** web server.
4. Clone or sync the Game Recommendation Bot codebase to `/var/www/gamebot`.
5. Configure backend `.env` and install backend dependencies.
6. Build the React frontend (`npm run build`).
7. Configure Nginx reverse proxy (Port 80 -> React frontend, `/api/` -> Port 5000).
8. Configure and start the systemd service (`gamebot.service`).

---

## 🧪 Step 4: Verify Live Application & Backend Health

Replace `<PUBLIC_IP>` with your EC2 Public IP:

```bash
# 1. Test Backend Health API (Returns UP and JSON status)
curl http://<PUBLIC_IP>/health

# 2. Test Nginx Web Server (Returns HTTP 200)
curl -I http://<PUBLIC_IP>/
```

### Open in Browser:
Open your browser and navigate to:
```text
http://<PUBLIC_IP>
```
You should see the **GameGuru** interactive UI!

---

## 📊 Step 5: Configure Nagios Core Monitoring

If you have Nagios Core installed in your WSL Ubuntu environment:

```bash
# 1. Copy services.cfg to Nagios configuration directory
sudo cp /mnt/c/Users/amits/OneDrive/Desktop/Devopsca3/nagios/services.cfg /etc/nagios4/conf.d/gamebot.cfg

# 2. Update address to your EC2 public IP
sudo sed -i "s/address                 127.0.0.1/address                 <PUBLIC_IP>/g" /etc/nagios4/conf.d/gamebot.cfg

# 3. Verify Nagios syntax
sudo nagios4 -v /etc/nagios4/nagios.cfg

# 4. Restart Nagios service
sudo systemctl restart nagios4
```

### View Nagios Dashboard:
Open in browser:
```text
http://localhost/nagios4
```
Click **Services** in the sidebar:
- `1. Website HTTP Check` → Green **OK**
- `2. Backend Health Check` → Green **OK**

---

## 🧹 Step 6: Teardown & Clean Up (Destroy Infrastructure)

When you are done with your project viva or testing, terminate all AWS resources so you do not incur cloud charges:

```bash
cd /mnt/c/Users/amits/OneDrive/Desktop/Devopsca3/terraform
terraform destroy -auto-approve
```

---

## ⚡ Quick Copy-Paste One-Liner Cheatsheet

```bash
# --- 1. PROVISION INFRASTRUCTURE ---
cd /mnt/c/Users/amits/OneDrive/Desktop/Devopsca3/terraform
cp -n terraform.tfvars.example terraform.tfvars
terraform init
terraform apply -auto-approve

# Extract IP automatically:
EC2_IP=$(terraform output -raw public_ip_address)
echo "EC2 Public IP is: $EC2_IP"

# --- 2. DEPLOY WITH ANSIBLE ---
cd /mnt/c/Users/amits/OneDrive/Desktop/Devopsca3/ansible
sed -i "s/ansible_host=[^ ]*/ansible_host=$EC2_IP/g" inventory.ini
sleep 30  # Wait for EC2 SSH daemon to be ready
ansible -i inventory.ini all -m ping --ssh-extra-args="-o StrictHostKeyChecking=no"
ansible-playbook -i inventory.ini deploy.yml --ssh-extra-args="-o StrictHostKeyChecking=no"

# --- 3. VERIFY ---
curl http://$EC2_IP/health
echo "Website is live at: http://$EC2_IP"
```
