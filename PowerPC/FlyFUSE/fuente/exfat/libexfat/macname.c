/*
	macname.c (22.12.26)
	Unicode normalization of file names for Mac OS X. Added by FlyFUSE; not
	part of the original libexfat.

	Mac OS X hands over decomposed names (n + tilde), while Windows and exFAT
	devices use precomposed ones. Names are stored precomposed, as Windows
	does, and listed decomposed, as Mac OS X does.

	This program is free software; you can redistribute it and/or modify
	it under the terms of the GNU General Public License as published by
	the Free Software Foundation, either version 2 of the License, or
	(at your option) any later version.

	This program is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
	GNU General Public License for more details.
*/

#include "exfat.h"

#if defined(__APPLE__)
#include <iconv.h>
#include <string.h>

/* FUSE runs single-threaded (-s), so the descriptors can be kept */
static size_t convert(iconv_t* cd, const char* to, const char* from,
		char* output, size_t outsize, const char* input, size_t insize)
{
	char* in = (char*) input;
	char* out = output;
	size_t inleft = insize;
	size_t outleft = outsize - 1;
	size_t i;

	for (i = 0; i < insize && !(input[i] & 0x80); i++);
	if (i < insize)
	{
		if (*cd == 0)
			*cd = iconv_open(to, from);
		if (*cd != 0 && *cd != (iconv_t) -1)
		{
			iconv(*cd, NULL, NULL, NULL, NULL);
			if (iconv(*cd, &in, &inleft, &out, &outleft) != (size_t) -1 &&
				iconv(*cd, NULL, NULL, &out, &outleft) != (size_t) -1)
			{
				*out = '\0';
				return out - output;
			}
		}
	}
	/* plain ASCII, or impossible to convert: leave it as is */
	if (insize > outsize - 1)
		insize = outsize - 1;
	memcpy(output, input, insize);
	output[insize] = '\0';
	return insize;
}

size_t exfat_mac_compose(char* output, size_t outsize, const char* input,
		size_t insize)
{
	static iconv_t cd;

	return convert(&cd, "UTF-8", "UTF-8-MAC", output, outsize, input, insize);
}

size_t exfat_mac_decompose(char* output, size_t outsize, const char* input,
		size_t insize)
{
	static iconv_t cd;

	return convert(&cd, "UTF-8-MAC", "UTF-8", output, outsize, input, insize);
}
#endif
