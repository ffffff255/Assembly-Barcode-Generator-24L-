#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define DEFAULT_DIGITS "8711253001202"
#define DEFAULT_HEIGHT 400
#define DEFAULT_WIDTH 10
#define DEFAULT_FILENAME "barcode.bmp"
#define BASE_HEADER_SIZE 14
#define DIB_HEADER_SIZE 40
#define BMP_HEADER_SIZE 62
#define EAN_MODULES 95

void draw_ean13(void *img, unsigned int stride, unsigned int height, unsigned int modwidth, char *digits);
// img - file stream, stride - line length, height - barcode height, modwidth - barcode module (line) width, digits - string to be encoded

int main(int argc, char *argv[])
{
    char *digits = (argc > 1) ? argv[1] : DEFAULT_DIGITS;
    unsigned int height = (argc > 2) ? atoi(argv[2]) : DEFAULT_HEIGHT;
    unsigned int modwidth = (argc > 3) ? atoi(argv[3]) : DEFAULT_WIDTH;
    char *file_name = (argc > 4) ? argv[4] : DEFAULT_FILENAME;

    const unsigned int width = EAN_MODULES * modwidth;                // default = 950
    const unsigned int stride = (width + 3) & ~3;                     // default = 952
    const unsigned int file_size = BMP_HEADER_SIZE + height * stride; // default = 380862
    char contents[file_size];
    memset(contents, 0, file_size);
    // write header:
    contents[0] = 'B';
    contents[1] = 'M';
    for (__int8_t i = 0; i < 4; i++) // little endian conversion
    {
        contents[2 + i] = (file_size >> 8 * i) & 0xff; // file size
        contents[18 + i] = (width >> 8 * i) & 0xff;    // image width
        contents[22 + i] = (height >> 8 * i) & 0xff;   // image height
    }
    contents[10] = BMP_HEADER_SIZE; // offset
    contents[14] = DIB_HEADER_SIZE;
    contents[26] = 1; // color planes
    contents[28] = 8; // bits per pixel
    contents[38] = 0x13;
    contents[39] = 0x0B; // default pixels per metre: 2835 = 0xB13
    contents[42] = 0x13;
    contents[43] = 0x0B;
    contents[46] = 2;   // colour palette
    contents[50] = 2;   // important colours
    for (__int8_t i = 0; i < 3; i++) // color table
    {
        contents[54 + i] = 0xff;
    }

    FILE *file = fopen(file_name, "w");
    draw_ean13(contents+BMP_HEADER_SIZE, stride, height, modwidth, digits);
    fwrite(contents, 1, file_size, file);
    fclose(file);
    return 0;
}
