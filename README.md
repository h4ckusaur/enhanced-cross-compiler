# 🎯 Enhanced Cross-Compiler for Windows Exploits

A comprehensive cross-compilation environment for developing Windows exploits from Linux, with full support for Windows APIs including CLFS (Common Log File System), automatic library detection, and both local and Docker deployment options.

## 📋 Table of Contents

- [Features](#-features)
- [Quick Start](#-quick-start)
- [Local Installation](#-local-installation)
- [Docker Usage](#-docker-usage)
- [Usage Examples](#-usage-examples)
- [Project Structure](#-project-structure)
- [Advanced Features](#-advanced-features)
- [Troubleshooting](#-troubleshooting)
- [Contributing](#-contributing)

## ✨ Features

### 🔧 **Core Functionality**
- **Dual Architecture Support**: Compile for both 32-bit (x86) and 64-bit (x64) Windows
- **Language Support**: Automatic detection of C and C++ source files
- **Windows API Coverage**: Full support for Windows APIs including CLFS, AdvAPI32, Kernel32, and more
- **Wine Integration**: Advanced Windows API access through Wine compatibility layer
- **Static Linking**: Option for fully static executables

### 🐳 **Docker Support**
- **Portable Environment**: Complete cross-compilation environment in a Docker container
- **Zero Setup**: Just pull and run - no local installation required
- **Consistent Builds**: Same environment across all systems
- **Easy Distribution**: Share with team members via Docker Hub

### 🔄 **Maintenance & Updates**
- **Auto-Update System**: Automated environment updates via cron jobs
- **Library Verification**: Comprehensive Windows library detection and testing
- **Health Checks**: System status monitoring and diagnostics

## 🚀 Quick Start

### Option 1: Docker (Recommended)
```bash
# Pull and use immediately
docker run --rm -v $(pwd):/workspace h4ckusaur/enhanced-cross-compiler:latest enhanced-cross-compile exploit.cpp
```

### Option 2: Local Installation
```bash
# Clone and setup
git clone <repository-url>
cd cross-compile-windows
chmod +x setup-windows-sdk.sh
./setup-windows-sdk.sh

# Compile an exploit
enhanced-cross-compile exploit.cpp
```

## 🏠 Local Installation

### Prerequisites
- **Operating System**: Linux (tested on Kali Linux, Ubuntu, Debian)
- **Dependencies**: `curl`, `wget`, `git`, `build-essential`
- **Permissions**: `sudo` access for package installation

### Step-by-Step Installation

#### 1. Clone the Repository
```bash
git clone <repository-url>
cd cross-compile-windows
```

#### 2. Run the Setup Script
```bash
chmod +x setup-windows-sdk.sh
./setup-windows-sdk.sh
```

The setup script will:
- ✅ Install MinGW-w64 cross-compilers
- ✅ Install and configure Wine
- ✅ Download and setup Windows SDK components
- ✅ Install the enhanced cross-compiler tool
- ✅ Verify all Windows libraries are available
- ✅ Test the compilation environment

#### 3. Verify Installation
```bash
# Check system status
setup-windows-sdk.sh -s

# Test compilation
enhanced-cross-compile example.c
```

#### 4. (Optional) Setup Auto-Updates
```bash
# Setup daily updates
./setup-auto-updates.sh -d

# Check auto-update status
./setup-auto-updates.sh -s
```

### Local Installation Output
After successful installation, you'll have:
- **`/usr/local/bin/enhanced-cross-compile`** - Main compilation tool
- **MinGW-w64 compilers** - Both 32-bit and 64-bit
- **Wine environment** - Configured for Windows API access
- **Windows libraries** - All necessary Windows API libraries

## 🐳 Docker Usage

### Building the Docker Image

#### 1. Build Locally
```bash
# Build the image
./docker-build.sh -b

# Or use Docker directly
docker build -t h4ckusaur/enhanced-cross-compiler:latest .
```

#### 2. Test the Build
```bash
# Run comprehensive tests
./test-docker.sh
```

### Using the Docker Image

#### 1. Pull from Docker Hub
```bash
# Pull the latest image
docker pull h4ckusaur/enhanced-cross-compiler:latest
```

#### 2. Compile Exploits
```bash
# Basic compilation
docker run --rm -v $(pwd):/workspace h4ckusaur/enhanced-cross-compiler:latest enhanced-cross-compile exploit.cpp

# With options
docker run --rm -v $(pwd):/workspace h4ckusaur/enhanced-cross-compiler:latest enhanced-cross-compile -O 3 -v -d exploit.cpp
```

#### 3. Interactive Development
```bash
# Start interactive container
docker run -it --rm -v $(pwd):/workspace h4ckusaur/enhanced-cross-compiler:latest

# Inside container:
enhanced-cross-compile exploit.cpp
enhanced-cross-compile -h  # Get help
```

#### 4. Docker Compose
```bash
# Build and run
docker-compose up --build

# Run in background
docker-compose up -d
```

### Docker Image Details
- **Base Image**: `kalilinux/kali-rolling:latest`
- **Size**: ~2-3GB (comprehensive environment)
- **Architecture**: x86_64
- **Working Directory**: `/workspace`
- **Default Command**: `welcome`

## 📖 Usage Examples

### Basic Compilation
```bash
# Compile for both architectures
enhanced-cross-compile exploit.cpp

# Compile for specific architecture
enhanced-cross-compile -a x64 exploit.cpp
enhanced-cross-compile -a x86 exploit.cpp
```

### Advanced Options
```bash
# High optimization with debug symbols
enhanced-cross-compile -O 3 -d exploit.cpp

# Static linking with verbose output
enhanced-cross-compile -s -v exploit.cpp

# Clean build (remove old outputs)
enhanced-cross-compile -c exploit.cpp

# Use Wine for Windows API access
enhanced-cross-compile -w exploit.cpp
```

### Language-Specific Compilation
```bash
# Force C compilation
enhanced-cross-compile -l c exploit.cpp

# Force C++ compilation
enhanced-cross-compile -l cpp exploit.c

# Auto-detect (default)
enhanced-cross-compile exploit.cpp
```

### Output Management
```bash
# Custom output directory
enhanced-cross-compile -o ./build exploit.cpp

# Default output directory: ./output/
ls -la output/
# exploit_x86.exe
# exploit_x64.exe
```

## 📁 Project Structure

```
cross-compile-windows/
├── 🐳 Docker Workflow
│   ├── Dockerfile              # Docker image definition
│   ├── docker-compose.yml      # Container management
│   ├── docker-build.sh         # Build and management script
│   ├── test-docker.sh          # Testing suite
│   └── .dockerignore           # Build optimization
├── 🛠️ Setup & Maintenance
│   ├── setup-windows-sdk.sh    # Main setup script
│   └── setup-auto-updates.sh   # Auto-update system
├── 📝 Source Files
│   ├── example.c               # Simple test file
│   ├── exploit.cpp             # Complex Windows exploit example
│   └── resource.h              # Windows resource header
├── 📁 Output
│   └── output/                 # Compiled executables
└── 📚 Documentation
    └── README.md               # This file
```

## 🔧 Advanced Features

### Windows API Support
The enhanced cross-compiler automatically detects and links Windows libraries:

#### Core Windows APIs
- **Kernel32** - Core Windows functions
- **User32** - User interface functions
- **AdvAPI32** - Advanced Windows API functions
- **PSAPI** - Process and system information

#### Specialized APIs
- **CLFS** - Common Log File System (for advanced exploits)
- **OLE32/OLEAUT32** - Object Linking and Embedding
- **WinHTTP/WinINET** - HTTP and internet functions
- **Crypt32** - Cryptographic functions
- **RPC** - Remote Procedure Call functions

#### Graphics & UI
- **GDI32** - Graphics Device Interface
- **ComCtl32** - Common Controls
- **ComDlg32** - Common Dialog Boxes

### Wine Integration
```bash
# Use Wine for advanced Windows API access
enhanced-cross-compile -w exploit.cpp

# Wine provides access to:
# - Windows Registry functions
# - COM interfaces
# - Advanced system calls
# - Windows-specific data structures
```

### Auto-Update System
```bash
# Setup automatic updates
./setup-auto-updates.sh -d    # Daily updates
./setup-auto-updates.sh -w    # Weekly updates
./setup-auto-updates.sh -m    # Monthly updates

# Check update status
./setup-auto-updates.sh -s

# Remove auto-updates
./setup-auto-updates.sh -r
```

### System Diagnostics
```bash
# Check system status
setup-windows-sdk.sh -s

# Force update check
setup-windows-sdk.sh -u

# Check for package updates
setup-windows-sdk.sh -c
```

## 🐛 Troubleshooting

### Common Issues

#### 1. Permission Denied
```bash
# Fix script permissions
chmod +x *.sh

# Fix output directory permissions
chmod 755 output/
```

#### 2. Missing Dependencies
```bash
# Update package lists
sudo apt update

# Install missing packages
sudo apt install mingw-w64 wine build-essential
```

#### 3. Wine Configuration Issues
```bash
# Reconfigure Wine
winecfg

# Or reset Wine environment
rm -rf ~/.wine
winecfg
```

#### 4. Library Linking Errors
```bash
# Check available libraries
ls /usr/x86_64-w64-mingw32/lib/
ls /usr/i686-w64-mingw32/lib/

# Verify library compilation
setup-windows-sdk.sh -s
```

#### 5. Docker Issues
```bash
# Check Docker status
docker info

# Rebuild image
./docker-build.sh -b

# Test Docker setup
./test-docker.sh
```

### Debug Mode
```bash
# Verbose compilation output
enhanced-cross-compile -v exploit.cpp

# Check system status
setup-windows-sdk.sh -s

# Test library compilation
setup-windows-sdk.sh -t
```

### Getting Help
```bash
# Enhanced cross-compiler help
enhanced-cross-compile -h

# Setup script help
setup-windows-sdk.sh -h

# Docker build help
./docker-build.sh -h
```

## 🤝 Contributing

### Development Setup
```bash
# Clone repository
git clone <repository-url>
cd cross-compile-windows

# Make changes
# Test locally
./test-docker.sh

# Test Docker build
./docker-build.sh -b
```

### Testing
```bash
# Test local installation
./setup-windows-sdk.sh -s

# Test Docker image
./test-docker.sh

# Test compilation
enhanced-cross-compile example.c
```

### Submitting Changes
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- **MinGW-w64** - Cross-compilation toolchain
- **Wine** - Windows compatibility layer
- **Kali Linux** - Base environment
- **Docker** - Containerization platform

---

## 🎯 Quick Reference

### Essential Commands
```bash
# Local setup
./setup-windows-sdk.sh

# Compile exploit
enhanced-cross-compile exploit.cpp

# Docker usage
docker run --rm -v $(pwd):/workspace h4ckusaur/enhanced-cross-compiler:latest enhanced-cross-compile exploit.cpp

# Check status
setup-windows-sdk.sh -s
```

### Output Files
- **`output/exploit_x86.exe`** - 32-bit Windows executable
- **`output/exploit_x64.exe`** - 64-bit Windows executable

### Key Features
- ✅ **Dual architecture** compilation
- ✅ **Windows API** support (including CLFS)
- ✅ **Wine integration** for advanced APIs
- ✅ **Docker support** for portability
- ✅ **Auto-update** system
- ✅ **Comprehensive** library coverage

**Ready to compile Windows exploits from Linux!** 🚀
