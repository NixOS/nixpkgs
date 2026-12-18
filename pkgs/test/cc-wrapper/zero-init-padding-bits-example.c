/* Checks that padding bits of initialised automatic variables are zeroed:
 * the bytes of a union outside its initialised member, and the padding
 * of a structure. Exits 0 when every such byte is zero, 1 otherwise. */
#include <stddef.h>
#include <stdio.h>

union u {
    char c;
    unsigned char raw[256];
};

struct s {
    char a;
    /* padding */
    long b;
    char c;
    /* tail padding */
};

__attribute__((noinline)) static void dirty_stack(void) {
    volatile unsigned char buf[2048];
    for (size_t i = 0; i < sizeof buf; i++)
        buf[i] = 0xAA;
}

static size_t count_nonzero(const volatile unsigned char *p, size_t from, size_t to) {
    size_t n = 0;
    for (size_t i = from; i < to; i++)
        n += p[i] != 0;
    return n;
}

__attribute__((noinline)) static size_t union_nonzero(void) {
    union u x = { 0 };
    return count_nonzero((const volatile unsigned char *)&x, sizeof x.c, sizeof x);
}

__attribute__((noinline)) static size_t struct_nonzero(void) {
    struct s y = { 1, 2, 3 };
    const volatile unsigned char *p = (const volatile unsigned char *)&y;
    return count_nonzero(p, offsetof(struct s, a) + 1, offsetof(struct s, b))
        + count_nonzero(p, offsetof(struct s, c) + 1, sizeof y);
}

int main(void) {
    dirty_stack();
    size_t un = union_nonzero();
    dirty_stack();
    size_t sn = struct_nonzero();

    printf("non-zero union bytes: %zu, non-zero struct padding bytes: %zu\n", un, sn);
    return un || sn;
}
