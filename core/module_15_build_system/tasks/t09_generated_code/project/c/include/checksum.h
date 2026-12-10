#ifndef CHECKSUM_H
#define CHECKSUM_H

/* Returns a 32-bit checksum of the zero-terminated `text`, starting from CHECKSUM_SEED. */
unsigned int checksum(const char *text);

#endif
