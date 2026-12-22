#define _POSIX_C_SOURCE 200809L

#include <CoreFoundation/CoreFoundation.h>
#include <SystemConfiguration/SystemConfiguration.h>

#include <arpa/inet.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* The caller only CFReleases this handle, so any CFType works as a store. */
static SCDynamicStoreRef fake_store_create(
    CFAllocatorRef allocator,
    CFStringRef name,
    CFDictionaryRef store_options,
    SCDynamicStoreCallBack callout,
    SCDynamicStoreContext *context)
{
    (void)name;
    (void)store_options;
    (void)callout;
    (void)context;

    return (SCDynamicStoreRef)CFStringCreateWithCString(
        allocator, "fake-store", kCFStringEncodingUTF8);
}

static int is_ip_address(const char *address)
{
    struct in6_addr parsed;
    return inet_pton(AF_INET, address, &parsed) == 1 ||
           inet_pton(AF_INET6, address, &parsed) == 1;
}

static void append_nameserver(CFMutableArrayRef servers, const char *address)
{
    if (!is_ip_address(address))
        return;

    CFStringRef server = CFStringCreateWithCString(
        kCFAllocatorDefault, address, kCFStringEncodingUTF8);
    if (server == NULL)
        return;

    CFArrayAppendValue(servers, server);
    CFRelease(server);
}

static CFMutableArrayRef read_resolv_conf_nameservers(void)
{
    CFMutableArrayRef servers = CFArrayCreateMutable(
        kCFAllocatorDefault, 0, &kCFTypeArrayCallBacks);
    if (servers == NULL)
        return NULL;

    FILE *file = fopen("/etc/resolv.conf", "r");
    if (file == NULL) {
        CFRelease(servers);
        return NULL;
    }

    char *line = NULL;
    size_t line_capacity = 0;

    while (getline(&line, &line_capacity, file) != -1) {
        char *saveptr = NULL;
        const char *keyword = strtok_r(line, " \t\r\n", &saveptr);
        const char *address = strtok_r(NULL, " \t\r\n", &saveptr);

        if (keyword != NULL && address != NULL &&
            strcmp(keyword, "nameserver") == 0)
            append_nameserver(servers, address);
    }

    free(line);
    fclose(file);
    return servers;
}

static CFDictionaryRef create_dns_config(CFArrayRef servers)
{
    const void *keys[] = { CFSTR("ServerAddresses") };
    const void *values[] = { servers };

    return CFDictionaryCreate(
        kCFAllocatorDefault,
        keys,
        values,
        1,
        &kCFTypeDictionaryKeyCallBacks,
        &kCFTypeDictionaryValueCallBacks);
}

static CFPropertyListRef fake_store_copy_value(
    SCDynamicStoreRef store,
    CFStringRef key)
{
    (void)store;

    if (!CFEqual(key, CFSTR("State:/Network/Global/DNS")))
        return NULL;

    CFMutableArrayRef servers = read_resolv_conf_nameservers();
    if (servers == NULL || CFArrayGetCount(servers) == 0) {
        if (servers != NULL)
            CFRelease(servers);
        return NULL;
    }

    CFDictionaryRef dns_config = create_dns_config(servers);
    CFRelease(servers);
    return dns_config;
}

/* Replace calls to `replacee` with calls to `replacement` at load time. */
#define DYLD_INTERPOSE(replacement, replacee) \
    __attribute__((used)) static struct { \
        const void *replacement; \
        const void *replacee; \
    } _interpose_##replacee \
        __attribute__((section("__DATA,__interpose"))) = { \
            (const void *)&replacement, \
            (const void *)&replacee \
        };

DYLD_INTERPOSE(fake_store_create, SCDynamicStoreCreateWithOptions)
DYLD_INTERPOSE(fake_store_copy_value, SCDynamicStoreCopyValue)
