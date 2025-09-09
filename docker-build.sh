#!/bin/bash

# Docker Build Script for Enhanced Cross-Compiler
# This script builds the Docker image and provides usage instructions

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
Docker Build Script for Enhanced Cross-Compiler

USAGE:
    $0 [OPTIONS]

OPTIONS:
    -b, --build          Build the Docker image
    -r, --run            Run the Docker container
    -s, --shell          Run shell in the container
    -c, --compile <file> Compile a file using the container
    -p, --push           Push image to registry (requires login)
    -h, --help           Show this help message

EXAMPLES:
    $0 -b                # Build the Docker image
    $0 -r                # Run the container interactively
    $0 -s                # Get a shell in the container
    $0 -c exploit.cpp    # Compile exploit.cpp using the container
    $0 -p                # Push image to registry

EOF
}

# Check if Docker is installed
check_docker() {
    if ! command -v docker >/dev/null 2>&1; then
        print_error "Docker is not installed or not in PATH"
        print_info "Please install Docker: https://docs.docker.com/get-docker/"
        exit 1
    fi
    
    if ! docker info >/dev/null 2>&1; then
        print_error "Docker daemon is not running"
        print_info "Please start Docker daemon"
        exit 1
    fi
    
    print_success "Docker is available"
}

# Build the Docker image
build_image() {
    print_info "Building Enhanced Cross-Compiler Docker image..."
    
    # Build the image
    if docker build -t h4ckusaur/h4ckusaur/enhanced-cross-compiler:latest .; then
        print_success "Docker image built successfully!"
        print_info "Image name: h4ckusaur/h4ckusaur/enhanced-cross-compiler:latest"
        
        # Show image size
        local size=$(docker images h4ckusaur/h4ckusaur/enhanced-cross-compiler:latest --format "table {{.Size}}" | tail -n 1)
        print_info "Image size: $size"
    else
        print_error "Failed to build Docker image"
        exit 1
    fi
}

# Run the Docker container
run_container() {
    print_info "Running Enhanced Cross-Compiler container..."
    
    # Check if image exists
    if ! docker images h4ckusaur/enhanced-cross-compiler:latest >/dev/null 2>&1; then
        print_warning "Docker image not found. Building it first..."
        build_image
    fi
    
    # Run the container
    docker run -it --rm \
        -v "$(pwd)":/workspace \
        -v "$(pwd)/output":/workspace/output \
        h4ckusaur/enhanced-cross-compiler:latest
}

# Get a shell in the container
run_shell() {
    print_info "Starting shell in Enhanced Cross-Compiler container..."
    
    # Check if image exists
    if ! docker images h4ckusaur/enhanced-cross-compiler:latest >/dev/null 2>&1; then
        print_warning "Docker image not found. Building it first..."
        build_image
    fi
    
    # Run shell in the container
    docker run -it --rm \
        -v "$(pwd)":/workspace \
        -v "$(pwd)/output":/workspace/output \
        h4ckusaur/enhanced-cross-compiler:latest /bin/bash
}

# Compile a file using the container
compile_file() {
    local file="$1"
    
    if [[ -z "$file" ]]; then
        print_error "No file specified for compilation"
        exit 1
    fi
    
    if [[ ! -f "$file" ]]; then
        print_error "File not found: $file"
        exit 1
    fi
    
    print_info "Compiling $file using Enhanced Cross-Compiler container..."
    
    # Check if image exists
    if ! docker images h4ckusaur/enhanced-cross-compiler:latest >/dev/null 2>&1; then
        print_warning "Docker image not found. Building it first..."
        build_image
    fi
    
    # Compile the file
    docker run --rm \
        -v "$(pwd)":/workspace \
        -v "$(pwd)/output":/workspace/output \
        h4ckusaur/enhanced-cross-compiler:latest \
        enhanced-cross-compile "$file"
}

# Push image to registry
push_image() {
    print_info "Pushing Enhanced Cross-Compiler image to registry..."
    
    # Check if image exists
    if ! docker images h4ckusaur/enhanced-cross-compiler:latest >/dev/null 2>&1; then
        print_warning "Docker image not found. Building it first..."
        build_image
    fi
    
    # Tag for Docker Hub (you can change this to your registry)
    local registry="your-registry/h4ckusaur/enhanced-cross-compiler:latest"
    
    print_info "Tagging image as $registry"
    docker tag h4ckusaur/enhanced-cross-compiler:latest "$registry"
    
    print_info "Pushing to registry..."
    if docker push "$registry"; then
        print_success "Image pushed successfully!"
        print_info "You can now pull it with: docker pull $registry"
    else
        print_error "Failed to push image"
        print_info "Make sure you're logged in to the registry: docker login"
        exit 1
    fi
}

# Parse command line arguments
BUILD="false"
RUN="false"
SHELL="false"
COMPILE=""
PUSH="false"

while [[ $# -gt 0 ]]; do
    case $1 in
        -b|--build)
            BUILD="true"
            shift
            ;;
        -r|--run)
            RUN="true"
            shift
            ;;
        -s|--shell)
            SHELL="true"
            shift
            ;;
        -c|--compile)
            COMPILE="$2"
            shift 2
            ;;
        -p|--push)
            PUSH="true"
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

# Check Docker availability
check_docker

# Execute requested actions
if [[ "$BUILD" == "true" ]]; then
    build_image
fi

if [[ "$RUN" == "true" ]]; then
    run_container
fi

if [[ "$SHELL" == "true" ]]; then
    run_shell
fi

if [[ -n "$COMPILE" ]]; then
    compile_file "$COMPILE"
fi

if [[ "$PUSH" == "true" ]]; then
    push_image
fi

# If no action specified, show usage
if [[ "$BUILD" == "false" && "$RUN" == "false" && "$SHELL" == "false" && -z "$COMPILE" && "$PUSH" == "false" ]]; then
    show_usage
fi
