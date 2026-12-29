/* Sends one of the Wi-Fi driver's own commands to wlan0 and prints the answer, as
 * Android's "wpa_cli driver" does. Test tool for the Mi A2, no C library needed.
 * Usage: wifi-driver-command "GETROAMMODE"   (SETROAMMODE 0 = roaming on, 1 = off) */
typedef unsigned long ul;
static long sys(long n, long a, long b, long c) {
	register long x8 asm("x8") = n, x0 asm("x0") = a, x1 asm("x1") = b, x2 asm("x2") = c;
	asm volatile("svc 0" : "+r"(x0) : "r"(x8), "r"(x1), "r"(x2) : "memory");
	return x0;
}
static char buf[4096];
static struct { char *buf; int used, total; } cmd;
static struct { char name[16]; void *data; char pad[16]; } ifr = { "wlan0" };
__attribute__((noreturn, used)) static void run(long *sp) {
	char **argv = (char **)(sp + 1);
	int n = 0;
	long fd, ret;
	if (sp[0] != 2) sys(93, 2, 0, 0);
	while (argv[1][n] && n < 200) { buf[n] = argv[1][n]; n++; }
	cmd.buf = buf; cmd.used = n; cmd.total = sizeof(buf);
	ifr.data = &cmd;
	fd = sys(198, 2, 2, 0);                            /* socket(AF_INET, SOCK_DGRAM) */
	ret = fd < 0 ? fd : sys(29, fd, 0x89F1, (long)&ifr);  /* SIOCDEVPRIVATE + 1 */
	if (ret < 0) { sys(64, 2, (long)"refused\n", 8); sys(93, 1, 0, 0); }
	for (n = 0; buf[n] && n < 4000; n++);
	buf[n++] = '\n';
	sys(64, 1, (long)buf, n);
	sys(93, 0, 0, 0);
	__builtin_unreachable();
}
__attribute__((naked, noreturn)) void _start(void) { asm("mov x0, sp\n\tb run"); }
