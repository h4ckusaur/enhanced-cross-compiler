#include <stdio.h>
#include <windows.h>

int main() {
    printf("Hello from Windows cross-compiled executable!\n");
    printf("Architecture: %zu-bit\n", sizeof(void*) * 8);
    printf("Process ID: %lu\n", GetCurrentProcessId());
    printf("Thread ID: %lu\n", GetCurrentThreadId());
    
    // Show some Windows-specific information
    SYSTEM_INFO sysInfo;
    GetSystemInfo(&sysInfo);
    printf("Number of processors: %lu\n", sysInfo.dwNumberOfProcessors);
    printf("Page size: %lu bytes\n", sysInfo.dwPageSize);
    
    return 0;
}
