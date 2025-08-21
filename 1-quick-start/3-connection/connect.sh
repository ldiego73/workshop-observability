#!/bin/bash

# DevOps Day - SSH Connection Script for macOS/Linux
# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}🔗 DevOps Day - SSH Connection${NC}"
echo -e "${BLUE}===========================================${NC}"
echo ""

# Function to create PEM file
create_pem_file() {
    echo -e "${YELLOW}📝 Creating PEM file...${NC}"
    echo "Please paste your PEM content below."
    echo "The content should start with '-----BEGIN RSA PRIVATE KEY-----'"
    echo "Paste the content and press Ctrl+D when finished:"
    echo ""
    
    # Read PEM content from user input
    cat > devopsday.pem
    
    # Set correct permissions
    chmod 600 devopsday.pem
    
    # Verify the file was created correctly
    if [ -f "devopsday.pem" ] && [ -s "devopsday.pem" ]; then
        echo -e "${GREEN}✅ PEM file created successfully${NC}"
        
        # Check if it looks like a valid PEM file
        if grep -q "BEGIN.*PRIVATE KEY" devopsday.pem; then
            echo -e "${GREEN}✅ PEM file format appears correct${NC}"
        else
            echo -e "${YELLOW}⚠️  Warning: PEM file might not have correct format${NC}"
            echo -e "${YELLOW}   Make sure it starts with '-----BEGIN RSA PRIVATE KEY-----'${NC}"
        fi
    else
        echo -e "${RED}❌ Failed to create PEM file${NC}"
        exit 1
    fi
    echo ""
}

# Check if PEM file exists
if [ ! -f "devopsday.pem" ]; then
    echo -e "${YELLOW}📄 PEM file not found. Let's create it.${NC}"
    echo ""
    create_pem_file
else
    echo -e "${GREEN}✅ PEM file found${NC}"
    
    # Check permissions
    PERMS=$(stat -c "%a" devopsday.pem 2>/dev/null || stat -f "%A" devopsday.pem 2>/dev/null)
    if [ "$PERMS" != "600" ]; then
        echo -e "${YELLOW}🔧 Setting correct permissions...${NC}"
        chmod 600 devopsday.pem
    fi
    echo -e "${GREEN}✅ Permissions are correct${NC}"
    echo ""
fi

# Request user number
while true; do
    echo -n "Enter your user number (01-50): "
    read USER_NUMBER
    
    # Validate number format
    if [[ $USER_NUMBER =~ ^[0-9]{1,2}$ ]] && [ $USER_NUMBER -ge 1 ] && [ $USER_NUMBER -le 50 ]; then
        break
    else
        echo -e "${RED}❌ Invalid user number. Please enter a number between 01 and 50${NC}"
        echo ""
    fi
done

# Format number with leading zeros
USER_NUMBER=$(printf "%02d" $USER_NUMBER)
echo -e "${GREEN}✅ User number: devopsday$USER_NUMBER${NC}"
echo ""

# Request instance DNS
while true; do
    echo -n "Enter the instance DNS (provided with the PEM content): "
    read INSTANCE_DNS
    
    # Validate DNS format
    if [[ -n "$INSTANCE_DNS" ]]; then
        break
    else
        echo -e "${RED}❌ Instance DNS cannot be empty${NC}"
        echo ""
    fi
done

echo -e "${GREEN}✅ Instance DNS: $INSTANCE_DNS${NC}"
echo ""

# Connection variables
USER="devopsday$USER_NUMBER"

echo -e "${BLUE}===========================================${NC}"
echo -e "${GREEN}🚀 Connecting as: $USER@$INSTANCE_DNS${NC}"
echo -e "${YELLOW}Press Ctrl+C to cancel...${NC}"
echo -e "${BLUE}===========================================${NC}"
echo ""
sleep 3

# Test PEM file before connecting
echo -e "${YELLOW}🔍 Testing PEM file...${NC}"
if ssh-keygen -l -f devopsday.pem >/dev/null 2>&1; then
    echo -e "${GREEN}✅ PEM file is valid${NC}"
else
    echo -e "${YELLOW}⚠️  Warning: Could not validate PEM file format${NC}"
    echo -e "${YELLOW}   Proceeding anyway...${NC}"
fi
echo ""

# Connect
ssh -i devopsday.pem -o StrictHostKeyChecking=no $USER@$INSTANCE_DNS

# Check connection result
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Connection closed successfully${NC}"
else
    echo -e "${RED}❌ Connection failed${NC}"
    echo -e "${YELLOW}Troubleshooting tips:${NC}"
    echo -e "${YELLOW}1. Check that the PEM content was pasted correctly${NC}"
    echo -e "${YELLOW}2. Verify your user number (devopsday$USER_NUMBER)${NC}"
    echo -e "${YELLOW}3. Confirm the instance DNS is correct${NC}"
    echo -e "${YELLOW}4. Contact the workshop instructor if issues persist${NC}"
fi