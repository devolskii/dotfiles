/* pacman-candy: swaps ILoveCandy's ASCII Pac-Man for Nerd Font glyphs.
 * Loaded via LD_PRELOAD by the /usr/local/bin/pacman wrapper only. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>

#define OPEN_SRC   "\033[1;33mC\033[m"
#define CLOSED_SRC "\033[1;33mc\033[m"
#define PELLET_SRC "\033[0;37mo\033[m"

#define OPEN_DST   "\033[1;33m\xf3\xb0\xae\xaf\033[m" /* U+F0BAF nf-md-pac_man */
#define CLOSED_DST "\033[1;33m\xf3\xb0\x9d\xa5\033[m" /* U+F0765 nf-md-circle  */
#define PELLET_DST "\033[0;37m\xe2\x80\xa2\033[m"     /* U+2022 bullet         */

static const char *swap(const char *s, size_t n)
{
	if(n != sizeof(OPEN_SRC) - 1) return NULL;
	if(memcmp(s, OPEN_SRC, n) == 0)   return OPEN_DST;
	if(memcmp(s, CLOSED_SRC, n) == 0) return CLOSED_DST;
	if(memcmp(s, PELLET_SRC, n) == 0) return PELLET_DST;
	return NULL;
}

int fputs(const char *s, FILE *f)
{
	static int (*real)(const char *, FILE *);
	if(!real) real = dlsym(RTLD_NEXT, "fputs");
	const char *r = swap(s, strlen(s));
	return real(r ? r : s, f);
}

size_t fwrite(const void *p, size_t size, size_t n, FILE *f)
{
	static size_t (*real)(const void *, size_t, size_t, FILE *);
	if(!real) real = dlsym(RTLD_NEXT, "fwrite");
	const char *r = (size == 1 || n == 1) ? swap(p, size * n) : NULL;
	if(r) {
		size_t len = strlen(r);
		return real(r, 1, len, f) == len ? n : 0;
	}
	return real(p, size, n, f);
}
