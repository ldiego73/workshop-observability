# DevOps Day - SSH Connection Script for Windows PowerShell

function Write-ColorText {
    param(
        [string]$Text,
        [string]$Color = "White"
    )
    Write-Host $Text -ForegroundColor $Color
}

function Create-PemFile {
    Write-ColorText "Creating PEM file..." "Yellow"
    Write-Host "Please paste your PEM content below."
    Write-Host "The content should start with '-----BEGIN RSA PRIVATE KEY-----'"
    Write-Host "After pasting all content, type 'END' on a new line and press Enter:"
    Write-Host ""
    
    # Read PEM content from user input
    $pemContent = @()
    do {
        $line = Read-Host
        if ($line -ne "END" -and $line -ne $null) {
            $pemContent += $line
        }
    } while ($line -ne "END")
    
    # Join lines and save to file
    $pemContent -join "`n" | Out-File -FilePath "devopsday.pem" -Encoding ASCII -NoNewline
    
    # Verify the file was created correctly
    if ((Test-Path "devopsday.pem") -and ((Get-Item "devopsday.pem").Length -gt 0)) {
        Write-ColorText "PEM file created successfully" "Green"
        
        # Check if it looks like a valid PEM file
        $content = Get-Content "devopsday.pem" -Raw
        if ($content -match "BEGIN.*PRIVATE KEY") {
            Write-ColorText "PEM file format appears correct" "Green"
        } else {
            Write-ColorText "Warning: PEM file might not have correct format" "Yellow"
            Write-ColorText "Make sure it starts with '-----BEGIN RSA PRIVATE KEY-----'" "Yellow"
        }
    } else {
        Write-ColorText "Failed to create PEM file" "Red"
        Read-Host "Press Enter to exit"
        exit 1
    }
    Write-Host ""
}

function Create-PemFile-Alternative {
    Write-ColorText "Creating PEM file (Alternative method)..." "Yellow"
    Write-Host "We'll create the PEM file step by step."
    Write-Host "Please enter the full path to your existing PEM file, or press Enter to input content manually:"
    
    $pemPath = Read-Host "PEM file path (or press Enter for manual input)"
    
    if ([string]::IsNullOrWhiteSpace($pemPath)) {
        # Manual input method
        Write-Host ""
        Write-Host "Manual input mode:"
        Write-Host "1. Open your PEM file in Notepad"
        Write-Host "2. Copy ALL the content (Ctrl+A, then Ctrl+C)"
        Write-Host "3. Come back here and we'll paste it line by line"
        Write-Host ""
        Read-Host "Press Enter when you're ready to continue"
        
        Write-Host "Now paste your PEM content and press Enter. When finished, type 'DONE' and press Enter:"
        
        $allContent = ""
        do {
            $line = Read-Host
            if ($line -ne "DONE") {
                $allContent += $line + "`n"
            }
        } while ($line -ne "DONE")
        
        # Save content
        $allContent | Out-File -FilePath "devopsday.pem" -Encoding ASCII -NoNewline
        
    } else {
        # Copy from existing file
        if (Test-Path $pemPath) {
            Copy-Item $pemPath "devopsday.pem"
            Write-ColorText "PEM file copied successfully" "Green"
        } else {
            Write-ColorText "File not found: $pemPath" "Red"
            return $false
        }
    }
    
    # Verify the file
    if ((Test-Path "devopsday.pem") -and ((Get-Item "devopsday.pem").Length -gt 0)) {
        Write-ColorText "PEM file ready" "Green"
        return $true
    } else {
        Write-ColorText "Failed to create PEM file" "Red"
        return $false
    }
}

Write-ColorText "DevOps Day - SSH Connection" "Green"
Write-ColorText "=========================================" "Blue"
Write-Host ""

# Check if PEM file exists
if (-not (Test-Path "devopsday.pem")) {
    Write-ColorText "PEM file not found. Let's create it." "Yellow"
    Write-Host ""
    Write-Host "Choose method to create PEM file:"
    Write-Host "1. Type/paste content manually"
    Write-Host "2. Copy from existing file"
    
    $choice = Read-Host "Enter choice (1 or 2)"
    
    if ($choice -eq "1") {
        Create-PemFile
    } else {
        $success = Create-PemFile-Alternative
        if (-not $success) {
            Write-ColorText "Failed to create PEM file. Exiting." "Red"
            Read-Host "Press Enter to exit"
            exit 1
        }
    }
} else {
    Write-ColorText "PEM file found" "Green"
    Write-Host ""
}

# Request user number
do {
    $UserNumber = Read-Host "Enter your user number (01-50)"
    
    # Validate number
    if ($UserNumber -match "^[0-9]{1,2}$" -and [int]$UserNumber -ge 1 -and [int]$UserNumber -le 50) {
        $ValidNumber = $true
    } else {
        Write-ColorText "Invalid user number. Please enter a number between 01 and 50" "Red"
        Write-Host ""
        $ValidNumber = $false
    }
} while (-not $ValidNumber)

# Format number
$UserNumber = $UserNumber.PadLeft(2, '0')
Write-ColorText "User number: devopsday$UserNumber" "Green"
Write-Host ""

# Request instance DNS
do {
    $InstanceDNS = Read-Host "Enter the instance DNS (provided with the PEM content)"
    
    # Validate DNS
    if (-not [string]::IsNullOrWhiteSpace($InstanceDNS)) {
        $ValidDNS = $true
    } else {
        Write-ColorText "Instance DNS cannot be empty" "Red"
        Write-Host ""
        $ValidDNS = $false
    }
} while (-not $ValidDNS)

Write-ColorText "Instance DNS: $InstanceDNS" "Green"
Write-Host ""

# Connection variables
$User = "devopsday$UserNumber"

Write-ColorText "=========================================" "Blue"
Write-ColorText "Connecting as: $User@$InstanceDNS" "Green"
Write-ColorText "Press Ctrl+C to cancel..." "Yellow"
Write-ColorText "=========================================" "Blue"
Write-Host ""
Start-Sleep -Seconds 3

# Check if SSH is available
try {
    $sshVersion = ssh -V 2>&1
    Write-ColorText "SSH client found" "Green"
} catch {
    Write-ColorText "SSH client not found. Please install OpenSSH or use PuTTY" "Red"
    Write-Host ""
    Write-ColorText "Alternative: Use WSL (Windows Subsystem for Linux)" "Yellow"
    Read-Host "Press Enter to exit"
    exit 1
}

# Test PEM file
Write-ColorText "Testing PEM file..." "Yellow"
$pemContent = Get-Content "devopsday.pem" -Raw
if ($pemContent -match "-----BEGIN.*PRIVATE KEY-----" -and $pemContent -match "-----END.*PRIVATE KEY-----") {
    Write-ColorText "PEM file format looks correct" "Green"
} else {
    Write-ColorText "Warning: PEM file format might be incorrect" "Yellow"
    Write-ColorText "Proceeding anyway..." "Yellow"
}
Write-Host ""

# Connect
try {
    ssh -i devopsday.pem -o StrictHostKeyChecking=no "$User@$InstanceDNS"
    
    if ($LASTEXITCODE -eq 0) {
        Write-ColorText "Connection closed successfully" "Green"
    } else {
        Write-ColorText "Connection failed" "Red"
        Write-ColorText "Troubleshooting tips:" "Yellow"
        Write-ColorText "1. Check that the PEM content was pasted correctly" "Yellow"
        Write-ColorText "2. Verify your user number (devopsday$UserNumber)" "Yellow"
        Write-ColorText "3. Confirm the instance DNS is correct" "Yellow"
        Write-ColorText "4. Try using WSL or PuTTY if native SSH fails" "Yellow"
        Write-ColorText "5. Contact the workshop instructor if issues persist" "Yellow"
    }
} catch {
    Write-ColorText "Connection error: $($_.Exception.Message)" "Red"
    Write-ColorText "Try using PuTTY or WSL as an alternative" "Yellow"
}

Write-Host ""
Read-Host "Press Enter to exit"