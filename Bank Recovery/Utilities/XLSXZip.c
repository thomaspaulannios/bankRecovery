//
//  XLSXZip.c
//  Bank Recovery
//
//  Created by Thomas Paul on 06/12/26.
//


#include "XLSXZip.h"
#include <zlib.h>
#include <limits.h>

int xlsx_inflate_raw(
    const uint8_t *input,
    size_t inputSize,
    uint8_t *output,
    size_t outputSize,
    size_t *actualSize
) {
    if (inputSize > UINT_MAX || outputSize > UINT_MAX) {
        return Z_MEM_ERROR;
    }

    z_stream stream = {0};

    stream.next_in = (Bytef *)input;
    stream.avail_in = (uInt)inputSize;

    stream.next_out = output;
    stream.avail_out = (uInt)outputSize;

    int result = inflateInit2(&stream, -MAX_WBITS);

    if (result != Z_OK) {
        return result;
    }

    result = inflate(&stream, Z_FINISH);

    if (result == Z_STREAM_END) {
        *actualSize = stream.total_out;
        result = Z_OK;
    }

    inflateEnd(&stream);

    return result;
}