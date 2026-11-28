#include <CoreFoundation/CoreFoundation.h>
#include <Security/Security.h>
#include <stdio.h>
#include <string.h>

int main(int argc, char **argv) {
    if (argc != 2) {
        fprintf(stderr, "usage: %s path/to/Signal.app\n", argv[0]);
        return 1;
    }

    CFURLRef url = CFURLCreateFromFileSystemRepresentation(
        kCFAllocatorDefault, (const UInt8 *)argv[1], strlen(argv[1]), true);
    if (!url) {
        fprintf(stderr, "Invalid bundle path: %s\n", argv[1]);
        return 1;
    }

    SecStaticCodeRef code = NULL;
    OSStatus status = SecStaticCodeCreateWithPath(url, kSecCSDefaultFlags, &code);
    CFRelease(url);
    if (status != errSecSuccess) {
        fprintf(stderr, "Could not open bundle signature: %d\n", (int)status);
        return 1;
    }

    // Use Apple's Security framework, which is available in the Nix sandbox.
    CFErrorRef error = NULL;
    status = SecStaticCodeCheckValidityWithErrors(
        code, kSecCSCheckAllArchitectures | kSecCSCheckNestedCode | kSecCSStrictValidate,
        NULL, &error);
    CFRelease(code);
    if (error) {
        CFShow(error);
        CFRelease(error);
    }
    return status == errSecSuccess ? 0 : 1;
}
