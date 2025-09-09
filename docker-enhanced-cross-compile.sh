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
