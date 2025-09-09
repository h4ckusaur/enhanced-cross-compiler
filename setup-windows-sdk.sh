#!/bin/bash

# Setup script for Windows SDK + MinGW-w64 cross-compilation
# This provides access to all Windows APIs including CLFS functions
# Can be run periodically to keep environment up to date

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
SCRIPT_VERSION="1.2.0"
LAST_UPDATE_FILE="$HOME/.windows-sdk-setup-last-update"
UPDATE_CHECK_INTERVAL=7  # days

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

print_update() {
    echo -e "${CYAN}[UPDATE]${NC} $1"
}

# Function to show usage
show_usage() {
    cat << EOF
Windows SDK + MinGW-w64 Setup Script v${SCRIPT_VERSION}

USAGE:
    $0 [OPTIONS]

OPTIONS:
    -f, --force          Force update even if recently updated
    -c, --check-only     Only check for updates, don't install
    -u, --update         Update existing installation
    -s, --status         Show current status
    -h, --help           Show this help message

EXAMPLES:
    $0                   # Normal setup/update
    $0 -f                # Force update
    $0 -c                # Check for updates only
    $0 -s                # Show status

This script can be run periodically to keep your Windows cross-compilation
environment up to date. It will automatically check for updates and only
install what's needed.

EOF
}

# Function to check if update is needed
check_update_needed() {
    if [[ -f "$LAST_UPDATE_FILE" ]]; then
        local last_update=$(cat "$LAST_UPDATE_FILE")
        local current_time=$(date +%s)
        local time_diff=$((current_time - last_update))
        local days_diff=$((time_diff / 86400))
        
        if [[ $days_diff -lt $UPDATE_CHECK_INTERVAL ]]; then
            return 1  # No update needed
        fi
    fi
    return 0  # Update needed
}

# Function to record update time
record_update() {
    date +%s > "$LAST_UPDATE_FILE"
}

# Function to check Windows libraries
check_windows_libraries() {
    print_info "Checking Windows API libraries..."
    
    local missing_libs=()
    local total_libs=0
    local available_libs=0
    
    # Critical libraries for penetration testing
    local critical_libs=(
        "libclfsw32.a:CLFS (Common Log File System)"
        "libadvapi32.a:Advanced Windows API"
        "libkernel32.a:Windows Kernel API"
        "libuser32.a:Windows User API"
        "libole32.a:OLE 32-bit functions"
        "libwinhttp.a:Windows HTTP Services"
        "libwininet.a:Windows Internet API"
        "libcrypt32.a:Cryptographic Services"
        "libwmi.a:Windows Management Instrumentation"
        "libpsapi.a:Process Status API"
        "librpcrt4.a:RPC Runtime"
        "liboleaut32.a:OLE Automation"
        "libgdi32.a:Graphics Device Interface"
        "libcomctl32.a:Common Controls"
        "libcomdlg32.a:Common Dialog"
    )
    
    # Alternative library names for 32-bit
    local lib_alternatives=(
        "libwmi.a:libwmilib.a"
    )
    
    # Check 64-bit libraries
    print_info "Checking 64-bit libraries..."
    for lib_info in "${critical_libs[@]}"; do
        local lib_name="${lib_info%%:*}"
        local lib_desc="${lib_info##*:}"
        total_libs=$((total_libs + 1))
        
        if [[ -f "/usr/x86_64-w64-mingw32/lib/$lib_name" ]]; then
            print_success "  $lib_name: $lib_desc"
            available_libs=$((available_libs + 1))
        else
            print_warning "  $lib_name: $lib_desc (MISSING)"
            missing_libs+=("$lib_name")
        fi
    done
    
    # Check 32-bit libraries
    print_info "Checking 32-bit libraries..."
    for lib_info in "${critical_libs[@]}"; do
        local lib_name="${lib_info%%:*}"
        local lib_desc="${lib_info##*:}"
        local lib_found=false
        
        # Check primary library name
        if [[ -f "/usr/i686-w64-mingw32/lib/$lib_name" ]]; then
            print_success "  $lib_name: $lib_desc"
            lib_found=true
        else
            # Check for alternative names
            for alt_info in "${lib_alternatives[@]}"; do
                local primary="${alt_info%%:*}"
                local alternative="${alt_info##*:}"
                if [[ "$lib_name" == "$primary" ]] && [[ -f "/usr/i686-w64-mingw32/lib/$alternative" ]]; then
                    print_success "  $alternative: $lib_desc (alternative to $lib_name)"
                    lib_found=true
                    break
                fi
            done
        fi
        
        if [[ "$lib_found" == "false" ]]; then
            print_warning "  $lib_name: $lib_desc (MISSING)"
            missing_libs+=("$lib_name")
        fi
    done
    
    # Summary
    local coverage_percent=$((available_libs * 100 / total_libs))
    print_info "Library coverage: $available_libs/$total_libs ($coverage_percent%)"
    
    if [[ ${#missing_libs[@]} -gt 0 ]]; then
        print_warning "Missing libraries: ${missing_libs[*]}"
        return 1
    fi
    
    print_success "All critical Windows libraries available"
    return 0
}

# Function to test library compilation
test_library_compilation() {
    print_info "Testing library compilation..."
    
    local test_code='#include <windows.h>
#include <psapi.h>
int main() { 
    HANDLE hProcess = GetCurrentProcess();
    DWORD dwSize = 0;
    EnumProcessModules(hProcess, NULL, 0, &dwSize);
    return 0; 
}'
    
    echo "$test_code" > /tmp/test_libs.c
    
    # Test 64-bit compilation
    if x86_64-w64-mingw32-gcc -o /tmp/test_libs_x64.exe /tmp/test_libs.c \
        -lpsapi -lkernel32 -luser32 2>/dev/null; then
        print_success "64-bit library compilation test passed"
        rm -f /tmp/test_libs_x64.exe
    else
        print_warning "64-bit library compilation test failed"
    fi
    
    # Test 32-bit compilation
    if i686-w64-mingw32-gcc -o /tmp/test_libs_x86.exe /tmp/test_libs.c \
        -lpsapi -lkernel32 -luser32 2>/dev/null; then
        print_success "32-bit library compilation test passed"
        rm -f /tmp/test_libs_x86.exe
    else
        print_warning "32-bit library compilation test failed"
    fi
    
    rm -f /tmp/test_libs.c
}

# Function to check system status
check_system_status() {
    print_info "Checking system status..."
    
    local status_ok=true
    
    # Check MinGW installation
    if command -v i686-w64-mingw32-gcc >/dev/null 2>&1; then
        local mingw32_version=$(i686-w64-mingw32-gcc --version | head -n1)
        print_success "MinGW-w64 32-bit: $mingw32_version"
    else
        print_warning "MinGW-w64 32-bit: Not installed"
        status_ok=false
    fi
    
    if command -v x86_64-w64-mingw32-gcc >/dev/null 2>&1; then
        local mingw64_version=$(x86_64-w64-mingw32-gcc --version | head -n1)
        print_success "MinGW-w64 64-bit: $mingw64_version"
    else
        print_warning "MinGW-w64 64-bit: Not installed"
        status_ok=false
    fi
    
    # Check Wine installation
    if command -v wine >/dev/null 2>&1; then
        local wine_version=$(wine --version 2>/dev/null || echo "Installed")
        print_success "Wine: $wine_version"
    else
        print_warning "Wine: Not installed"
        status_ok=false
    fi
    
    # Check Windows libraries
    if ! check_windows_libraries; then
        status_ok=false
    fi
    
    # Test library compilation
    test_library_compilation
    
    # Check enhanced compiler
    if command -v enhanced-cross-compile >/dev/null 2>&1; then
        print_success "Enhanced cross-compiler: Available"
    else
        print_warning "Enhanced cross-compiler: Not installed"
        status_ok=false
    fi
    
    # Check last update
    if [[ -f "$LAST_UPDATE_FILE" ]]; then
        local last_update=$(cat "$LAST_UPDATE_FILE")
        local last_update_date=$(date -d "@$last_update" 2>/dev/null || echo "Unknown")
        print_info "Last update: $last_update_date"
    else
        print_info "Last update: Never"
    fi
    
    if [[ "$status_ok" == "true" ]]; then
        print_success "System status: All components available"
        return 0
    else
        print_warning "System status: Some components missing or outdated"
        return 1
    fi
}

# Function to check for package updates
check_package_updates() {
    print_info "Checking for package updates..."
    
    # Update package list
    sudo apt update >/dev/null 2>&1
    
    # Check for updates
    local updates=$(apt list --upgradable 2>/dev/null | grep -E "(mingw-w64|wine)" | wc -l)
    
    if [[ $updates -gt 0 ]]; then
        print_update "Found $updates package updates available"
        apt list --upgradable 2>/dev/null | grep -E "(mingw-w64|wine)" | while read -r line; do
            print_info "  - $line"
        done
        return 0
    else
        print_success "All packages are up to date"
        return 1
    fi
}

# Function to install/update packages
install_packages() {
    local force_update="$1"
    
    print_info "Installing/updating packages..."
    
    # Check if packages are already installed
    local packages_to_install=()
    local packages_to_update=()
    
    # Check MinGW-w64
    if ! command -v i686-w64-mingw32-gcc >/dev/null 2>&1 || ! command -v x86_64-w64-mingw32-gcc >/dev/null 2>&1; then
        packages_to_install+=("mingw-w64" "mingw-w64-tools" "mingw-w64-common")
    fi
    
    # Check Wine
    if ! command -v wine >/dev/null 2>&1; then
        packages_to_install+=("wine" "wine32" "wine64" "libwine-dev" "wine-development")
    fi
    
    # Check for updates if force update or packages need updating
    if [[ "$force_update" == "true" ]] || check_package_updates; then
        packages_to_update+=("mingw-w64" "wine" "libwine-dev")
    fi
    
    # Install new packages
    if [[ ${#packages_to_install[@]} -gt 0 ]]; then
        print_info "Installing new packages: ${packages_to_install[*]}"
        sudo apt install -y "${packages_to_install[@]}"
    fi
    
    # Update existing packages
    if [[ ${#packages_to_update[@]} -gt 0 ]]; then
        print_info "Updating packages: ${packages_to_update[*]}"
        sudo apt upgrade -y "${packages_to_update[@]}"
    fi
    
    if [[ ${#packages_to_install[@]} -eq 0 && ${#packages_to_update[@]} -eq 0 ]]; then
        print_success "All packages are already installed and up to date"
    fi
}

# Parse command line arguments
FORCE_UPDATE="false"
CHECK_ONLY="false"
UPDATE_ONLY="false"
SHOW_STATUS="false"

while [[ $# -gt 0 ]]; do
    case $1 in
        -f|--force)
            FORCE_UPDATE="true"
            shift
            ;;
        -c|--check-only)
            CHECK_ONLY="true"
            shift
            ;;
        -u|--update)
            UPDATE_ONLY="true"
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
    check_system_status
    exit $?
fi

# Check if update is needed
if [[ "$FORCE_UPDATE" != "true" ]] && ! check_update_needed; then
    print_info "Environment was recently updated. Use -f to force update."
    check_system_status
    exit 0
fi

# Check only mode
if [[ "$CHECK_ONLY" == "true" ]]; then
    print_info "Checking for updates..."
    check_package_updates
    check_system_status
    exit 0
fi

print_info "Windows SDK + MinGW-w64 Setup Script v${SCRIPT_VERSION}"
print_info "Setting up/updating Windows cross-compilation environment..."

# Check if running on Kali/Debian
if ! command -v apt >/dev/null 2>&1; then
    print_error "This script is designed for Debian-based systems (Kali Linux)"
    exit 1
fi

# Install/update packages
install_packages "$FORCE_UPDATE"

# Create Windows SDK directory structure
print_info "Setting up Windows SDK directory structure..."
WINDOWS_SDK_DIR="/opt/windows-sdk"
sudo mkdir -p "$WINDOWS_SDK_DIR"/{lib,include,bin}

# Set up Wine for Windows API access (only if not already configured)
if [[ ! -d "$HOME/.wine-dev" ]] || [[ "$FORCE_UPDATE" == "true" ]]; then
    print_info "Setting up Wine for Windows API access..."
    export WINEPREFIX="$HOME/.wine-dev"
    
    # Configure Wine (non-interactive)
    print_info "Configuring Wine environment..."
    winecfg /v 2>/dev/null || true
    
    print_info "Wine environment configured"
else
    print_info "Wine environment already configured"
fi

# Create wrapper scripts for cross-compilation (only if not exists or force update)
if [[ ! -f "/usr/local/bin/enhanced-cross-compile" ]] || [[ "$FORCE_UPDATE" == "true" ]]; then
    print_info "Creating/updating cross-compilation wrapper scripts..."
    
    # Create enhanced cross-compile script
    cat > /tmp/enhanced-cross-compile.sh << 'EOF'
#!/bin/bash

# Enhanced cross-compilation script with Windows SDK support
# This script can handle CLFS and other Windows-specific functions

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
    cat << 'USAGE_EOF'
Enhanced Cross-Compilation Script for Windows Targets

USAGE:
    $0 [OPTIONS] <source_file>

OPTIONS:
    -a, --arch <arch>    Target architecture (x86, x64, both) [default: both]
    -l, --lang <lang>    Language (c, cpp, auto) [default: auto-detect]
    -o, --output <dir>   Output directory [default: ./output]
    -O, --optimize <level> Optimization level (0, 1, 2, 3, s) [default: 2]
    -d, --debug          Include debug symbols
    -s, --static         Static linking
    -w, --wine           Use Wine for Windows API access
    -v, --verbose        Verbose output
    -c, --clean          Clean output directory before compilation
    -h, --help           Show this help message

EXAMPLES:
    $0 exploit.c                          # Compile for both x86 and x64
    $0 -a x64 -l cpp main.cpp             # Compile C++ for x64 only
    $0 -a x86 -d -s exploit.c             # Compile with debug symbols and static linking
    $0 -o ./build -O 3 -v exploit.c       # High optimization, verbose output
    $0 -w exploit.c                       # Use Wine for Windows API access
    $0 -c exploit.c                       # Clean output directory first

FEATURES:
    - Automatic Windows API library detection and linking
    - CLFS (Common Log File System) support
    - Comprehensive Windows library coverage
    - Wine integration for advanced Windows APIs
    - Both 32-bit and 64-bit compilation
    - Debug symbols and static linking support

USAGE_EOF
}

# Default values
ARCH="both"
LANGUAGE=""
OUTPUT_DIR="./output"
OPTIMIZATION="-O2"
DEBUG=""
STATIC=""
WINE=""
VERBOSE=""
CLEAN=""
SOURCE_FILE=""

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -a|--arch)
            ARCH="$2"
            shift 2
            ;;
        -l|--lang)
            LANGUAGE="$2"
            shift 2
            ;;
        -o|--output)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        -O|--optimize)
            OPTIMIZATION="-O$2"
            shift 2
            ;;
        -d|--debug)
            DEBUG="-g"
            shift
            ;;
        -s|--static)
            STATIC="-static"
            shift
            ;;
        -w|--wine)
            WINE="true"
            shift
            ;;
        -v|--verbose)
            VERBOSE="true"
            shift
            ;;
        -c|--clean)
            CLEAN="true"
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        -*)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
        *)
            if [[ -z "$SOURCE_FILE" ]]; then
                SOURCE_FILE="$1"
            else
                print_error "Multiple source files specified"
                exit 1
            fi
            shift
            ;;
    esac
done

# Check if source file is specified
if [[ -z "$SOURCE_FILE" ]]; then
    print_error "No source file specified"
    show_usage
    exit 1
fi

# Check if source file exists
if [[ ! -f "$SOURCE_FILE" ]]; then
    print_error "Source file not found: $SOURCE_FILE"
    exit 1
fi

# Auto-detect language if not specified
if [[ -z "$LANGUAGE" ]]; then
    case "$SOURCE_FILE" in
        *.c)
            LANGUAGE="c"
            ;;
        *.cpp|*.cxx|*.cc)
            LANGUAGE="cpp"
            ;;
        *)
            # Try to detect from content
            if grep -q "#include <iostream>" "$SOURCE_FILE" 2>/dev/null; then
                LANGUAGE="cpp"
            else
                LANGUAGE="c"
            fi
            ;;
    esac
fi

# Validate architecture
case "$ARCH" in
    x86|i686)
        ARCH="x86"
        ;;
    x64|x86_64)
        ARCH="x64"
        ;;
    both)
        ARCH="both"
        ;;
    *)
        print_error "Invalid architecture: $ARCH"
        exit 1
        ;;
esac

# Clean output directory if requested
if [[ "$CLEAN" == "true" ]]; then
    print_info "Cleaning output directory: $OUTPUT_DIR"
    if [[ -d "$OUTPUT_DIR" ]]; then
        rm -rf "$OUTPUT_DIR"/*
    fi
fi

# Create output directory
mkdir -p "$OUTPUT_DIR"

print_info "Starting enhanced cross-compilation..."
print_info "Source: $SOURCE_FILE"
print_info "Language: $LANGUAGE"
print_info "Architecture: $ARCH"
print_info "Output directory: $OUTPUT_DIR"
if [[ "$VERBOSE" == "true" ]]; then
    print_info "Optimization: $OPTIMIZATION"
    print_info "Debug symbols: $([ -n "$DEBUG" ] && echo "Yes" || echo "No")"
    print_info "Static linking: $([ -n "$STATIC" ] && echo "Yes" || echo "No")"
    print_info "Wine support: $([ "$WINE" == "true" ] && echo "Yes" || echo "No")"
fi

# Set up compiler and flags
if [[ "$LANGUAGE" == "cpp" ]]; then
    COMPILER_X86="i686-w64-mingw32-g++"
    COMPILER_X64="x86_64-w64-mingw32-g++"
    STD_FLAGS="-std=c++17"
else
    COMPILER_X86="i686-w64-mingw32-gcc"
    COMPILER_X64="x86_64-w64-mingw32-gcc"
    STD_FLAGS="-std=c99"
fi

# Base flags
BASE_FLAGS="$OPTIMIZATION -Wall -Wextra $DEBUG $STATIC $STD_FLAGS"

# Windows-specific libraries
WINDOWS_LIBS="-ladvapi32 -lkernel32 -luser32 -lpsapi -lole32 -loleaut32 -lwinhttp -lwininet -lcrypt32 -lrpcrt4 -lgdi32 -lcomctl32 -lcomdlg32"

# CLFS library (if available)
CLFS_LIBS=""
if [[ -f "/usr/x86_64-w64-mingw32/lib/libclfsw32.a" ]] && [[ -f "/usr/i686-w64-mingw32/lib/libclfsw32.a" ]]; then
    CLFS_LIBS="-lclfsw32"
    print_info "CLFS library detected - will attempt to link"
else
    print_warning "CLFS library not found - some functions may not be available"
fi

# Compilation function
compile_arch() {
    local arch="$1"
    local compiler="$2"
    local output_file="$3"
    
    print_info "Compiling for $arch ($LANGUAGE)..."
    print_info "Compiler: $compiler"
    print_info "Output: $output_file"
    
    # Build command
    local cmd="$compiler $BASE_FLAGS -o $output_file $SOURCE_FILE $WINDOWS_LIBS $CLFS_LIBS"
    
    # Add Wine support if requested
    if [[ "$WINE" == "true" ]]; then
        print_info "Using Wine for Windows API access..."
        export WINEPREFIX="$HOME/.wine-dev"
        cmd="$cmd -L$HOME/.wine-dev/drive_c/windows/system32"
    fi
    
    # Execute compilation
    if [[ "$VERBOSE" == "true" ]]; then
        print_info "Compilation command: $cmd"
    fi
    
    if eval "$cmd"; then
        print_success "Successfully compiled $arch version: $output_file"
        
        # Show file info
        if command -v file >/dev/null 2>&1; then
            print_info "File info: $(file "$output_file")"
        fi
        
        # Show file size
        local size=$(du -h "$output_file" | cut -f1)
        print_info "File size: $size"
        
        return 0
    else
        print_error "Failed to compile $arch version"
        if [[ "$VERBOSE" == "true" ]]; then
            print_info "Failed command: $cmd"
        fi
        return 1
    fi
}

# Compile based on architecture
SUCCESS_COUNT=0
TOTAL_COUNT=0

if [[ "$ARCH" == "x86" || "$ARCH" == "both" ]]; then
    TOTAL_COUNT=$((TOTAL_COUNT + 1))
    if compile_arch "x86" "$COMPILER_X86" "$OUTPUT_DIR/$(basename "$SOURCE_FILE" .c)_x86.exe"; then
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    fi
fi

if [[ "$ARCH" == "x64" || "$ARCH" == "both" ]]; then
    TOTAL_COUNT=$((TOTAL_COUNT + 1))
    if compile_arch "x64" "$COMPILER_X64" "$OUTPUT_DIR/$(basename "$SOURCE_FILE" .c)_x64.exe"; then
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    fi
fi

# Summary
if [[ $SUCCESS_COUNT -eq $TOTAL_COUNT ]]; then
    print_success "Cross-compilation completed!"
    print_info "Output files are in: $OUTPUT_DIR"
else
    print_warning "Cross-compilation completed with some failures"
    print_info "Successfully compiled: $SUCCESS_COUNT/$TOTAL_COUNT"
    print_info "Output files are in: $OUTPUT_DIR"
fi
EOF

    sudo mv /tmp/enhanced-cross-compile.sh /usr/local/bin/enhanced-cross-compile
    sudo chmod +x /usr/local/bin/enhanced-cross-compile
    
    print_success "Enhanced cross-compilation script installed at /usr/local/bin/enhanced-cross-compile"
else
    print_info "Enhanced cross-compilation script already exists"
fi

# Create a Wine-based compilation script for problematic code (only if not exists or force update)
if [[ ! -f "/usr/local/bin/wine-compile" ]] || [[ "$FORCE_UPDATE" == "true" ]]; then
    print_info "Creating/updating Wine compilation script..."
    
    cat > /tmp/wine-compile.sh << 'EOF'
#!/bin/bash

# Wine-based compilation for Windows exploits
# This script uses Wine to provide access to Windows APIs

set -e

SOURCE_FILE="$1"
OUTPUT_FILE="$2"

if [[ -z "$SOURCE_FILE" || -z "$OUTPUT_FILE" ]]; then
    echo "Usage: $0 <source_file> <output_file>"
    exit 1
fi

# Set up Wine environment
export WINEPREFIX="$HOME/.wine-dev"
export WINEDEBUG=-all

# Use Wine to run Windows compiler
# This would require installing Visual Studio or Windows SDK in Wine
echo "Wine-based compilation not yet implemented"
echo "This would require installing Windows development tools in Wine"
EOF

    sudo mv /tmp/wine-compile.sh /usr/local/bin/wine-compile
    sudo chmod +x /usr/local/bin/wine-compile
    
    print_success "Wine compilation script installed at /usr/local/bin/wine-compile"
else
    print_info "Wine compilation script already exists"
fi

# Record update time
record_update

print_success "Setup/update completed!"
print_info "You can now use:"
print_info "  enhanced-cross-compile exploit.c"
print_info "  enhanced-cross-compile -w exploit.c  # With Wine support"
print_info ""
print_info "For CLFS functions, the enhanced script will automatically detect and link the library if available."
print_info ""
print_info "To check for updates in the future, run:"
print_info "  $0 -c    # Check for updates only"
print_info "  $0 -s    # Show system status"
print_info "  $0 -f    # Force update"
