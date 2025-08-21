#!/bin/bash

# Configuration
PREFIX="devopsday"
COUNT=50
KEY_NAME="devopsday"
ADD_DOCKER_PERMISSIONS=false  # Flag to control Docker permissions

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored messages
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if user exists
user_exists() {
    local username="$1"
    if id "$username" &>/dev/null; then
        return 0  # User exists
    else
        return 1  # User doesn't exist
    fi
}

# Function to generate SSH key if it doesn't exist
generate_ssh_key() {
    if [[ ! -f "${KEY_NAME}.pem" ]]; then
        print_info "Generating SSH key pair: ${KEY_NAME}"
        # Generate key in PEM format
        ssh-keygen -t rsa -b 2048 -f "${KEY_NAME}" -q -N "" -m PEM
        # Rename private key to .pem extension
        mv "${KEY_NAME}" "${KEY_NAME}.pem"
        print_success "SSH key pair generated successfully"
    else
        print_warning "SSH key ${KEY_NAME}.pem already exists, skipping generation"
    fi
}

# Function to add user to docker group
add_docker_permissions() {
    local user_name="$1"
    
    print_info "Adding Docker permissions for user: ${user_name}"
    
    # Check if docker group exists
    if ! getent group docker > /dev/null 2>&1; then
        print_warning "Docker group doesn't exist. Creating docker group..."
        if sudo groupadd docker; then
            print_success "Docker group created successfully"
        else
            print_error "Failed to create docker group"
            return 1
        fi
    fi
    
    # Add user to docker group
    if sudo usermod -aG docker "$user_name"; then
        print_success "User ${user_name} added to docker group"
        return 0
    else
        print_error "Failed to add ${user_name} to docker group"
        return 1
    fi
}

# Function to create a single user
create_user() {
    local user_name="$1"
    
    # Check if user already exists
    if user_exists "$user_name"; then
        print_warning "User ${user_name} already exists, skipping creation"
        # If user exists but we want to add docker permissions
        if [[ "$ADD_DOCKER_PERMISSIONS" == "true" ]]; then
            add_docker_permissions "$user_name"
        fi
        return 2  # Return 2 to indicate user already exists
    fi
    
    print_info "Creating user: ${user_name}"
    
    # Create user with home directory
    if sudo useradd -m -s /bin/bash "$user_name"; then
        print_success "User ${user_name} created successfully"
    else
        print_error "Failed to create user ${user_name}"
        return 1
    fi
    
    # Create .ssh directory
    local ssh_dir="/home/${user_name}/.ssh"
    if sudo mkdir -p "$ssh_dir"; then
        sudo chown -R "${user_name}:${user_name}" "$ssh_dir"
        sudo chmod 700 "$ssh_dir"
    else
        print_error "Failed to create SSH directory for ${user_name}"
        return 1
    fi
    
    # Setup SSH authorized_keys
    local auth_keys="${ssh_dir}/authorized_keys"
    if sudo cat "${KEY_NAME}.pub" > /tmp/temp_key && sudo mv /tmp/temp_key "$auth_keys"; then
        sudo chmod 600 "$auth_keys"
        sudo chown "${user_name}:${user_name}" "$auth_keys"
        print_success "SSH key configured for ${user_name}"
    else
        print_error "Failed to setup SSH key for ${user_name}"
        return 1
    fi
    
    # Add Docker permissions if requested
    if [[ "$ADD_DOCKER_PERMISSIONS" == "true" ]]; then
        add_docker_permissions "$user_name"
    fi
    
    return 0  # Success
}

# Function to add Docker permissions to all existing users with prefix
add_docker_to_all_users() {
    print_info "Adding Docker permissions to all users with prefix '${PREFIX}'"
    
    local users_list=$(getent passwd | grep "^${PREFIX}" | cut -d: -f1)
    
    if [[ -z "$users_list" ]]; then
        print_warning "No users found with prefix '${PREFIX}'"
        return 0
    fi
    
    local success_count=0
    local failed_count=0
    
    while IFS= read -r user; do
        if [[ -n "$user" ]]; then
            if add_docker_permissions "$user"; then
                ((success_count++))
            else
                ((failed_count++))
            fi
        fi
    done <<< "$users_list"
    
    print_info "Docker permissions summary:"
    echo "  - Successfully added: ${success_count}"
    echo "  - Failed: ${failed_count}"
}

# Function to create all users
create_all_users() {
    local created_count=0
    local skipped_count=0
    local failed_count=0
    
    print_info "Starting user creation process for ${COUNT} users"
    
    for i in $(seq -w 1 $COUNT); do
        local user_name="${PREFIX}${i}"
        
        # Call create_user and check return code
        create_user "$user_name"
        local result=$?
        
        case $result in
            0)
                ((created_count++))
                ;;
            1)
                ((failed_count++))
                ;;
            2)
                ((skipped_count++))
                ;;
        esac
    done
    
    print_info "User creation summary:"
    echo "  - Created: ${created_count}"
    echo "  - Skipped: ${skipped_count}"
    echo "  - Failed: ${failed_count}"
}

# Function to list users with prefix
list_users() {
    print_info "Listing users with prefix '${PREFIX}':"
    if getent passwd | grep "^${PREFIX}"; then
        local user_count=$(getent passwd | grep "^${PREFIX}" | wc -l)
        print_success "Found ${user_count} users with prefix '${PREFIX}'"
    else
        print_warning "No users found with prefix '${PREFIX}'"
    fi
}

# Function to remove all users with prefix
remove_all_users() {
    print_warning "Removing all users with prefix '${PREFIX}'"
    
    local users_to_remove=$(getent passwd | grep "^${PREFIX}" | cut -d: -f1)
    
    if [[ -z "$users_to_remove" ]]; then
        print_info "No users found with prefix '${PREFIX}' to remove"
        return 0
    fi
    
    local removed_count=0
    while IFS= read -r user; do
        if [[ -n "$user" ]]; then
            print_info "Removing user: ${user}"
            if sudo userdel -r "$user" 2>/dev/null; then
                print_success "User ${user} removed successfully"
                ((removed_count++))
            else
                print_error "Failed to remove user ${user}"
            fi
        fi
    done <<< "$users_to_remove"
    
    print_success "Removed ${removed_count} users"
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTION]"
    echo "Options:"
    echo "  create           Create users (default)"
    echo "  create-docker    Create users with Docker permissions"
    echo "  add-docker       Add Docker permissions to existing users"
    echo "  list             List existing users with prefix"
    echo "  remove           Remove all users with prefix"
    echo "  help             Show this help message"
}

# Main execution
main() {
    local action="${1:-create}"
    
    case "$action" in
        "create")
            generate_ssh_key
            create_all_users
            list_users
            ;;
        "create-docker")
            ADD_DOCKER_PERMISSIONS=true
            generate_ssh_key
            create_all_users
            list_users
            ;;
        "add-docker")
            add_docker_to_all_users
            ;;
        "list")
            list_users
            ;;
        "remove")
            remove_all_users
            ;;
        "help")
            show_usage
            ;;
        *)
            print_error "Unknown option: $action"
            show_usage
            exit 1
            ;;
    esac
}

# Execute main function with all arguments
main "$@"

# View users connected
# who