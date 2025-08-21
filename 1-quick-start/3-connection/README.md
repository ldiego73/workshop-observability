# 🔗 SSH Connection to EC2 Instance

## 📋 Prerequisites

1. **Get the PEM content**: Scan the provided QR code to access the PEM file content from Bitwarden Send.
2. **Get your user number**: You will be assigned a number from 01 to 50.
3. **Instance DNS**: Will be provided along with the PEM content.

## 🚀 Quick Start (Recommended)

### 💻 Windows PowerShell (Easiest)
1. **Download and run the script**: `connect.ps1`
2. **If you get execution policy error**:
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```
3. **Run the script**: `.\connect.ps1`
4. **Follow the prompts** - the script will guide you through everything!

### 🍎 macOS / 🐧 Linux
1. **Download and run the script**: `connect.sh`
2. **Make executable**: `chmod +x connect.sh`
3. **Run**: `./connect.sh`
4. **Follow the prompts** - the script will guide you through everything!

---

## 🔧 Manual Setup (Alternative)

If you prefer to do it manually or the scripts don't work:

### Creating the PEM File

#### 💻 Windows

**Method 1: PowerShell (Recommended)**
```powershell
# Create the file with proper encoding
@"
-----BEGIN RSA PRIVATE KEY-----
[PASTE_YOUR_PEM_CONTENT_HERE]
-----END RSA PRIVATE KEY-----
"@ | Out-File -FilePath "devopsday.pem" -Encoding ASCII
```

**Method 2: Notepad**
1. Open Notepad
2. Paste the PEM content
3. Save as `devopsday.pem` (select "All Files" in file type)
4. ⚠️ **Important**: Make sure there's no `.txt` extension

#### 🍎 macOS / 🐧 Linux

**Method 1: Using nano/vi**
```bash
nano devopsday.pem
# Paste content, save with Ctrl+X, Y, Enter

# Set permissions
chmod 600 devopsday.pem
```

**Method 2: Using cat**
```bash
cat > devopsday.pem << 'EOF'
-----BEGIN RSA PRIVATE KEY-----
[PASTE_YOUR_PEM_CONTENT_HERE]
-----END RSA PRIVATE KEY-----
EOF

chmod 600 devopsday.pem
```

### SSH Connection

#### 💻 Windows
```powershell
ssh -i devopsday.pem -o StrictHostKeyChecking=no devopsday[YOUR_NUMBER]@[INSTANCE_DNS]
```

#### 🍎 macOS / 🐧 Linux
```bash
ssh -i devopsday.pem -o StrictHostKeyChecking=no devopsday[YOUR_NUMBER]@[INSTANCE_DNS]
```

**Example**: If your number is 15:
```bash
ssh -i devopsday.pem -o StrictHostKeyChecking=no devopsday15@ec2-xxx-xxx-xxx-xxx.region.compute.amazonaws.com
```

---

## 🆘 Common Issues & Solutions

### 🚨 PowerShell Script Issues (Windows)

**Error: "execution of scripts is disabled"**
```powershell
# Solution 1: Change policy temporarily
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Solution 2: Run with bypass (one-time)
powershell -ExecutionPolicy Bypass -File .\connect.ps1
```

**Error: "No se encuentra ningún parámetro"**
- This usually means encoding issues
- Re-create the script file using the provided PowerShell method above
- Make sure to save with UTF-8 encoding

### 🔑 SSH Connection Issues

**Error: "Permission denied (publickey)"**
- ✅ Check PEM format starts with `-----BEGIN RSA PRIVATE KEY-----`
- ✅ On Linux/macOS: `chmod 600 devopsday.pem`
- ✅ Verify you're using the correct user number

**Error: "Host key verification failed"**
- ✅ Add `-o StrictHostKeyChecking=no` to SSH command
- ✅ This is normal for first connection

**Error: "No such file or directory"**
- ✅ Make sure `devopsday.pem` is in current directory
- ✅ Use `ls` (Linux/macOS) or `dir` (Windows) to verify

### 📝 PEM File Issues

**File format problems:**
- ✅ Must start with `-----BEGIN RSA PRIVATE KEY-----`
- ✅ Must end with `-----END RSA PRIVATE KEY-----`
- ✅ No extra spaces or characters
- ✅ Use plain text editor (not Word)

## 🔍 Connection Verification

Once connected successfully:

```bash
# Verify you're connected as the right user
whoami
# Should show: devopsday[YOUR_NUMBER]

# Check system info
uname -a

# Test internet connectivity
ping -c 3 google.com
```

## 💻 Windows Alternative: PuTTY

If PowerShell SSH doesn't work:

1. **Download PuTTY and PuTTYgen**
2. **Convert PEM to PPK**:
   - Open PuTTYgen → Load → Select `devopsday.pem`
   - Save private key → Save as `devopsday.ppk`
3. **Configure PuTTY**:
   - Host: `devopsday[NUMBER]@[INSTANCE_DNS]`
   - Port: `22`
   - Connection → SSH → Auth → Browse → Select `devopsday.ppk`
   - Open

## 📞 Need Help?

1. ✅ Try the automated scripts first (`connect.ps1` for Windows, `connect.sh` for Linux/macOS)
2. ✅ Check your PEM content was copied correctly
3. ✅ Verify your user number and instance DNS
4. ✅ Contact the workshop instructor

---

**Welcome to the Observability Workshop! 🎉**