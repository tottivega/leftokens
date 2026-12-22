/* host.c -- the seam between Chez Scheme (compiled to WebAssembly) and the page.
   Part of the 2026 browser restoration of Metacat.  GPL v2 or later. */
#include <emscripten.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include "scheme.h"

/* Emscripten's own sin, cos... sometimes differ from Linux's in the last bit, enough to move a dot
   by one pixel. Computing them in quad precision and rounding once gives what glibc gives. */
double sin(double x)  { return (double)sinl(x); }
double cos(double x)  { return (double)cosl(x); }
double tan(double x)  { return (double)tanl(x); }
double asin(double x) { return (double)asinl(x); }
double acos(double x) { return (double)acosl(x); }
double atan(double x) { return (double)atanl(x); }
double atan2(double y, double x) { return (double)atan2l(y, x); }

EM_JS(void, js_send, (const char *s), { Module.hostSend(UTF8ToString(s)); });
EM_JS(char *, js_ask, (const char *s), { return stringToNewUTF8(String(Module.hostAsk(UTF8ToString(s)))); });

/* Portable bytecode can only call C functions of a few fixed shapes, so a question
   is asked in two steps: host_ask returns the length, host_answer copies the text. */
static char *last = NULL;
static void host_send(void *s) { js_send((const char *)s); }
static int host_ask(void *s) { free(last); last = js_ask((const char *)s); return (int)strlen(last); }
static void host_answer(void *buf) { memcpy(buf, last, strlen(last)); }

static void symbols(void) {
  Sforeign_symbol("host_send", (void *)host_send);
  Sforeign_symbol("host_ask", (void *)host_ask);
  Sforeign_symbol("host_answer", (void *)host_answer);
}

extern void register_chunks(void);

EMSCRIPTEN_KEEPALIVE void mc_boot(void) {
  Sscheme_init(NULL);
  register_chunks();
  Sregister_boot_file("petite.boot");
  Sregister_boot_file("metacat.boot");
  Sbuild_heap(NULL, symbols);
}

static ptr proc(const char *name) { return Stop_level_value(Sstring_to_symbol(name)); }

EMSCRIPTEN_KEEPALIVE double mc_pump(double ms) {
  ptr r = Scall1(proc("host:pump"), Sflonum(ms));
  return Sflonum_value(r);
}

EMSCRIPTEN_KEEPALIVE void mc_event(const char *s) {
  Scall1(proc("host:event"), Sstring_utf8(s, -1));
}
