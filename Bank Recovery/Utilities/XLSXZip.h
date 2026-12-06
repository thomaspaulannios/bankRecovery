#ifndef XLSXZip_h
#define XLSXZip_h

#include <stddef.h>
#include <stdint.h>

int xlsx_inflate_raw(
    const uint8_t *input,
    size_t inputSize,
    uint8_t *output,
    size_t outputSize,
    size_t *actualSize
);

#endif