#!/bin/bash

# Setup script for automatic updates of Windows cross-compilation environment
# This creates a cron job to run the setup script periodically

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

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

# Function to show usage
show_usage() {
    cat << EOF
Auto-Update Setup Script for Windows Cross-Compilation Environment

USAGE:
    $0 [OPTIONS]

OPTIONS:
    -d, --daily          Set up daily updates (default)
    -w, --weekly         Set up weekly updates
    -m, --monthly        Set up monthly updates
    -r, --remove         Remove auto-updates
    -s, --status         Show current auto-update status
    -h, --help           Show this help message

EXAMPLES:
    $0                   # Set up daily updates
    $0 -w                # Set up weekly updates
    $0 -r                # Remove auto-updates
    $0 -s                # Show status

This script sets up automatic updates for your Windows cross-compilation
environment. It will run the setup script periodically to keep everything
up to date.

EOF
}

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SETUP_SCRIPT="$SCRIPT_DIR/setup-windows-sdk.sh"

# Check if setup script exists
if [[ ! -f "$SETUP_SCRIPT" ]]; then
    print_error "Setup script not found: $SETUP_SCRIPT"
    exit 1
fi

# Function to create cron job
create_cron_job() {
    local frequency="$1"
    local cron_schedule=""
    
    case "$frequency" in
        "daily")
            cron_schedule="0 2 * * *"  # 2 AM daily
            ;;
        "weekly")
            cron_schedule="0 2 * * 0"  # 2 AM every Sunday
            ;;
        "monthly")
            cron_schedule="0 2 1 * *"  # 2 AM on the 1st of every month
            ;;
        *)
            print_error "Invalid frequency: $frequency"
            exit 1
            ;;
    esac
    
    # Create cron job entry
    local cron_entry="$cron_schedule $SETUP_SCRIPT -c >> $HOME/.windows-sdk-update.log 2>&1"
    
    # Check if cron job already exists
    if crontab -l 2>/dev/null | grep -q "$SETUP_SCRIPT"; then
        print_warning "Auto-update cron job already exists"
        print_info "Removing existing cron job..."
        crontab -l 2>/dev/null | grep -v "$SETUP_SCRIPT" | crontab -
    fi
    
    # Add new cron job
    (crontab -l 2>/dev/null; echo "$cron_entry") | crontab -
    
    print_success "Auto-update cron job created for $frequency updates"
    print_info "Schedule: $cron_schedule"
    print_info "Log file: $HOME/.windows-sdk-update.log"
}

# Function to remove cron job
remove_cron_job() {
    if crontab -l 2>/dev/null | grep -q "$SETUP_SCRIPT"; then
        crontab -l 2>/dev/null | grep -v "$SETUP_SCRIPT" | crontab -
        print_success "Auto-update cron job removed"
    else
        print_info "No auto-update cron job found"
    fi
}

# Function to show status
show_status() {
    print_info "Auto-update status:"
    
    if crontab -l 2>/dev/null | grep -q "$SETUP_SCRIPT"; then
        print_success "Auto-updates are enabled"
        print_info "Current cron job:"
        crontab -l 2>/dev/null | grep "$SETUP_SCRIPT" | while read -r line; do
            print_info "  $line"
        done
        
        if [[ -f "$HOME/.windows-sdk-update.log" ]]; then
            print_info "Last update log entries:"
            tail -n 5 "$HOME/.windows-sdk-update.log" | while read -r line; do
                print_info "  $line"
            done
        fi
    else
        print_warning "Auto-updates are not enabled"
    fi
    
    # Show last update time
    if [[ -f "$HOME/.windows-sdk-setup-last-update" ]]; then
        local last_update=$(cat "$HOME/.windows-sdk-setup-last-update")
        local last_update_date=$(date -d "@$last_update" 2>/dev/null || echo "Unknown")
        print_info "Last manual update: $last_update_date"
    else
        print_info "Last manual update: Never"
    fi
}

# Parse command line arguments
FREQUENCY="daily"
REMOVE="false"
SHOW_STATUS="false"

while [[ $# -gt 0 ]]; do
    case $1 in
        -d|--daily)
            FREQUENCY="daily"
            shift
            ;;
        -w|--weekly)
            FREQUENCY="weekly"
            shift
            ;;
        -m|--monthly)
            FREQUENCY="monthly"
            shift
            ;;
        -r|--remove)
            REMOVE="true"
            shift
            ;;
        -s|--status)
            SHOW_STATUS="true"
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

# Show status if requested
if [[ "$SHOW_STATUS" == "true" ]]; then
    show_status
    exit 0
fi

# Remove cron job if requested
if [[ "$REMOVE" == "true" ]]; then
    remove_cron_job
    exit 0
fi

# Create cron job
print_info "Setting up auto-updates for Windows cross-compilation environment..."
print_info "Frequency: $FREQUENCY"
print_info "Setup script: $SETUP_SCRIPT"

create_cron_job "$FREQUENCY"

print_success "Auto-update setup completed!"
print_info ""
print_info "The system will now automatically check for updates $FREQUENCY."
print_info "Updates will be logged to: $HOME/.windows-sdk-update.log"
print_info ""
print_info "To manage auto-updates:"
print_info "  $0 -s    # Show status"
print_info "  $0 -r    # Remove auto-updates"
print_info "  $0 -w    # Change to weekly updates"
print_info ""
print_info "To run manual updates:"
print_info "  $SETUP_SCRIPT -c    # Check for updates only"
print_info "  $SETUP_SCRIPT -f    # Force update"
