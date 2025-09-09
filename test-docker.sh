#!/bin/bash

# Test script for Docker setup
# This script tests the Docker image to ensure it works correctly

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

# Test if Docker is available
test_docker() {
    print_info "Testing Docker availability..."
    
    if ! command -v docker >/dev/null 2>&1; then
        print_error "Docker is not installed"
        return 1
    fi
    
    if ! docker info >/dev/null 2>&1; then
        print_error "Docker daemon is not running"
        return 1
    fi
    
    print_success "Docker is available"
    return 0
}

# Test if image exists
test_image() {
    print_info "Testing if Docker image exists..."
    
    if docker images h4ckusaur/enhanced-cross-compiler:latest >/dev/null 2>&1; then
        print_success "Docker image exists"
        return 0
    else
        print_warning "Docker image not found"
        return 1
    fi
}

# Test basic container functionality
test_container() {
    print_info "Testing basic container functionality..."
    
    # Test if container can run
    if docker run --rm h4ckusaur/enhanced-cross-compiler:latest welcome >/dev/null 2>&1; then
        print_success "Container can run successfully"
    else
        print_error "Container failed to run"
        return 1
    fi
    
    # Test if enhanced-cross-compile is available
    if docker run --rm h4ckusaur/enhanced-cross-compiler:latest enhanced-cross-compile -h >/dev/null 2>&1; then
        print_success "Enhanced cross-compiler is available"
    else
        print_error "Enhanced cross-compiler not found"
        return 1
    fi
    
    return 0
}

# Test compilation with example.c
test_compilation() {
    print_info "Testing compilation with example.c..."
    
    # Create a simple test file if it doesn't exist
    if [[ ! -f "example.c" ]]; then
        print_warning "example.c not found, creating a simple test file"
        cat > example.c << 'EOF'
#include <stdio.h>
#include <windows.h>

int main() {
    printf("Hello from Windows cross-compilation!\n");
    printf("Current process ID: %lu\n", GetCurrentProcessId());
    return 0;
}
EOF
    fi
    
    # Test compilation
    if docker run --rm -v "$(pwd)":/workspace h4ckusaur/enhanced-cross-compiler:latest enhanced-cross-compile example.c; then
        print_success "Compilation test passed"
        
        # Check if output files were created
        if [[ -f "output/example_x86.exe" ]] && [[ -f "output/example_x64.exe" ]]; then
            print_success "Output files created successfully"
            print_info "32-bit executable: $(du -h output/example_x86.exe | cut -f1)"
            print_info "64-bit executable: $(du -h output/example_x64.exe | cut -f1)"
        else
            print_warning "Output files not found"
        fi
    else
        print_error "Compilation test failed"
        return 1
    fi
    
    return 0
}

# Test Wine functionality
test_wine() {
    print_info "Testing Wine functionality..."
    
    if docker run --rm h4ckusaur/enhanced-cross-compiler:latest wine --version >/dev/null 2>&1; then
        print_success "Wine is available"
    else
        print_warning "Wine test failed (this is expected in some environments)"
    fi
}

# Test MinGW compilers
test_compilers() {
    print_info "Testing MinGW compilers..."
    
    # Test 32-bit compiler
    if docker run --rm h4ckusaur/enhanced-cross-compiler:latest i686-w64-mingw32-gcc --version >/dev/null 2>&1; then
        print_success "32-bit MinGW compiler is available"
    else
        print_error "32-bit MinGW compiler not found"
        return 1
    fi
    
    # Test 64-bit compiler
    if docker run --rm h4ckusaur/enhanced-cross-compiler:latest x86_64-w64-mingw32-gcc --version >/dev/null 2>&1; then
        print_success "64-bit MinGW compiler is available"
    else
        print_error "64-bit MinGW compiler not found"
        return 1
    fi
    
    return 0
}

# Main test function
main() {
    print_info "Starting Docker setup tests..."
    echo ""
    
    local tests_passed=0
    local tests_total=0
    
    # Test Docker availability
    tests_total=$((tests_total + 1))
    if test_docker; then
        tests_passed=$((tests_passed + 1))
    fi
    echo ""
    
    # Test image existence
    tests_total=$((tests_total + 1))
    if test_image; then
        tests_passed=$((tests_passed + 1))
    else
        print_info "Building Docker image..."
        if ./docker-build.sh -b; then
            tests_passed=$((tests_passed + 1))
        fi
    fi
    echo ""
    
    # Test container functionality
    tests_total=$((tests_total + 1))
    if test_container; then
        tests_passed=$((tests_passed + 1))
    fi
    echo ""
    
    # Test compilers
    tests_total=$((tests_total + 1))
    if test_compilers; then
        tests_passed=$((tests_passed + 1))
    fi
    echo ""
    
    # Test Wine
    test_wine
    echo ""
    
    # Test compilation
    tests_total=$((tests_total + 1))
    if test_compilation; then
        tests_passed=$((tests_passed + 1))
    fi
    echo ""
    
    # Summary
    print_info "Test Summary: $tests_passed/$tests_total tests passed"
    
    if [[ $tests_passed -eq $tests_total ]]; then
        print_success "All tests passed! Docker setup is working correctly."
        echo ""
        print_info "You can now use:"
        print_info "  ./docker-build.sh -c exploit.cpp    # Compile files"
        print_info "  ./docker-build.sh -r                # Run interactively"
        print_info "  ./docker-build.sh -s                # Get shell access"
    else
        print_warning "Some tests failed. Check the output above for details."
        exit 1
    fi
}

# Run tests
main
