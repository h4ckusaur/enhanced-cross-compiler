# Enhanced Cross-Compiler Docker Image
# This image provides a complete Windows cross-compilation environment
# with all the tools and libraries needed for exploit development

FROM kalilinux/kali-rolling:latest

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV WINEPREFIX=/root/.wine-dev
ENV WINDOWS_SDK_DIR=/opt/windows-sdk

# Install system dependencies and MinGW-w64
RUN apt-get update && apt-get install -y \
    # MinGW-w64 cross-compilers
    mingw-w64 \
    mingw-w64-tools \
    mingw-w64-common \
    # Wine for Windows API access
    wine \
    wine64 \
    libwine-dev \
    # Build tools
    build-essential \
    file \
    # Utilities
    curl \
    wget \
    git \
    # Clean up
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create Windows SDK directory structure
RUN mkdir -p "$WINDOWS_SDK_DIR"/{lib,include,bin}

# Set up Wine environment (non-interactive)
RUN winecfg /v 2>/dev/null || true

# Copy the enhanced cross-compiler script
COPY docker-enhanced-cross-compile.sh /usr/local/bin/enhanced-cross-compile
RUN chmod +x /usr/local/bin/enhanced-cross-compile

# Copy the Wine compilation script
COPY docker-wine-compile.sh /usr/local/bin/wine-compile
RUN chmod +x /usr/local/bin/wine-compile

# Copy the welcome script
COPY docker-welcome.sh /usr/local/bin/welcome
RUN chmod +x /usr/local/bin/welcome

# Set working directory
WORKDIR /workspace

# Create a default output directory
RUN mkdir -p /workspace/output

# Set the default command to show welcome message
CMD ["welcome"]
