#include <libvhdi.h>
#include <stdio.h>
#include <string.h>

int main(int argc, char *argv[])
{
    const char expected[] = "nixpkgs VHD\n";
    char data[sizeof(expected) - 1];
    size64_t media_size = 0;
    libvhdi_file_t *file = NULL;
    libvhdi_error_t *error = NULL;

    if (argc != 2) {
        fprintf(stderr, "Usage: %s IMAGE\n", argv[0]);
        return 1;
    }

    if (libvhdi_check_file_signature(argv[1], &error) != 1 ||
        libvhdi_file_initialize(&file, &error) != 1 ||
        libvhdi_file_open(file, argv[1], libvhdi_get_access_flags_read(), &error) != 1 ||
        libvhdi_file_get_media_size(file, &media_size, &error) != 1 ||
        libvhdi_file_read_buffer_at_offset(file, data, sizeof(data), 510, &error) != (ssize_t)sizeof(data) ||
        libvhdi_file_close(file, &error) != 0 ||
        libvhdi_file_free(&file, &error) != 1) {
        fprintf(stderr, "Unable to read the fixed VHD fixture\n");
        if (error != NULL) {
            libvhdi_error_backtrace_fprint(error, stderr);
            libvhdi_error_free(&error);
        }
        return 1;
    }

    if (media_size != 512 * 4 * 17 || memcmp(data, expected, sizeof(data)) != 0) {
        fprintf(stderr, "Fixed VHD media size or contents do not match the fixture\n");
        return 1;
    }

    return 0;
}
