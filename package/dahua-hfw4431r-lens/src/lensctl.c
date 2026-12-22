/*
 * lensctl - zoom/focus control for the AN41908/MS41909 lens driver on the
 * Dahua IPC-HFW4431R-Z (Hi3516A/DV100) under OpenIPC.
 *
 * Wiring and protocol:
 *   SPI1 (/dev/spidev1.0), mode 0, 2 MHz, LSB-first (bytes bit-reversed here)
 *   CS    GPIO0_6  (driven by hand, active high; auto-detected at init)
 *   VD_FZ GPIO12_7 (20 us pulse latches a step burst)
 *   RSTB  GPIO15_2 (active low)
 *   focus = channel AB = reg 0x24, zoom = channel CD = reg 0x29,
 *   step word = (steps*8) | 0x0C00 | dir<<8, dir 0 = position increases.
 *
 * Freestanding: no libc, raw Linux ARM EABI syscalls, static.
 *
 * Usage:
 *   lensctl init              reset + program the chip, check read-back
 *   lensctl status            positions: "zoom Z focus F cs high"
 *   lensctl json              positions as JSON (for the web UI)
 *   lensctl zoom N|+N|-N      zoom to N (or by +-N), clamped to 0..1350; focus
 *                             follows the lens' tracking curve, keeping its
 *                             current offset from the curve (set by autofocus)
 *   lensctl focus N|+N|-N     focus to N (or by +-N), clamped to 0..3480
 *   lensctl track             focus to the curve value for the current zoom
 *   lensctl home [full]       drive both into the low end stops, call it 0 0;
 *                             without "full", only the saved position + 150
 *   lensctl raw zoom|focus +-N   move without clamping or tracking
 *   lensctl setpos Z F        overwrite the bookkeeping
 *   lensctl reg ADDR [VAL]    read (or write) a chip register, hex
 * Env: LENS_US_PER_COUNT (default 340) time per microstep count of a burst.
 * Moves are serialised with a lock on /var/lock/lensctl.lock.
 */

typedef unsigned int u32;
typedef unsigned short u16;
typedef unsigned char u8;
typedef unsigned long long u64;

/* ---------- syscalls ---------- */
static long sc(long n, long a, long b, long c, long d, long e, long f)
{
	register long r0 __asm__("r0") = a;
	register long r1 __asm__("r1") = b;
	register long r2 __asm__("r2") = c;
	register long r3 __asm__("r3") = d;
	register long r4 __asm__("r4") = e;
	register long r5 __asm__("r5") = f;
	register long r7 __asm__("r7") = n;
	__asm__ volatile("svc 0" : "+r"(r0) : "r"(r1), "r"(r2), "r"(r3), "r"(r4), "r"(r5), "r"(r7) : "memory");
	return r0;
}
#define SYS_exit 1
#define SYS_read 3
#define SYS_write 4
#define SYS_open 5
#define SYS_close 6
#define SYS_rename 38
#define SYS_ioctl 54
#define SYS_fsync 118
#define SYS_nanosleep 162
#define SYS_mmap2 192
#define SYS_clock_gettime 263

#define O_RDONLY 0
#define O_WRONLY 1
#define O_RDWR 2
#define O_CREAT 0100
#define O_TRUNC 01000
#define O_SYNC 04010000

static void sys_exit(int c) { sc(SYS_exit, c, 0, 0, 0, 0, 0); for (;;) ; }
static long sys_write(int fd, const void *b, long n) { return sc(SYS_write, fd, (long)b, n, 0, 0, 0); }
static long sys_read(int fd, void *b, long n) { return sc(SYS_read, fd, (long)b, n, 0, 0, 0); }
static int sys_open(const char *p, int fl, int m) { return sc(SYS_open, (long)p, fl, m, 0, 0, 0); }
static void sys_close(int fd) { sc(SYS_close, fd, 0, 0, 0, 0, 0); }
static long sys_ioctl(int fd, u32 req, void *arg) { return sc(SYS_ioctl, fd, req, (long)arg, 0, 0, 0); }

struct ts { long s, ns; };
static void usleep_(long us)
{
	struct ts t = { us / 1000000, (us % 1000000) * 1000 };
	sc(SYS_nanosleep, (long)&t, 0, 0, 0, 0, 0);
}
static u64 now_us(void)
{
	struct ts t;
	sc(SYS_clock_gettime, 1 /* MONOTONIC */, (long)&t, 0, 0, 0, 0);
	return (u64)t.s * 1000000 + t.ns / 1000;
}

/* ---------- tiny output ---------- */
static long slen(const char *s) { long n = 0; while (s[n]) n++; return n; }
static void out(const char *s) { sys_write(1, s, slen(s)); }
static void err(const char *s) { sys_write(2, s, slen(s)); }
static void outn(long v)
{
	char b[24]; int i = 23; int neg = v < 0; unsigned long u = neg ? -v : v;
	b[i] = 0;
	do { b[--i] = '0' + u % 10; u /= 10; } while (u);
	if (neg) b[--i] = '-';
	out(b + i);
}
static void outx(u32 v, int digits)
{
	char b[12]; int i;
	for (i = digits - 1; i >= 0; i--) { b[i] = "0123456789abcdef"[v & 15]; v >>= 4; }
	b[digits] = 0; out("0x"); out(b);
}
static void die(const char *s) { err("lensctl: "); err(s); err("\n"); sys_exit(1); }

static int seq(const char *a, const char *b) { while (*a && *a == *b) a++, b++; return *a == *b; }
static int parse_num(const char *s, long *v, int base)
{
	long r = 0; int neg = 0, any = 0;
	if (*s == '+') s++; else if (*s == '-') { neg = 1; s++; }
	if (base == 16 && s[0] == '0' && (s[1] == 'x' || s[1] == 'X')) s += 2;
	for (; *s; s++) {
		int d;
		if (*s >= '0' && *s <= '9') d = *s - '0';
		else if (base == 16 && *s >= 'a' && *s <= 'f') d = *s - 'a' + 10;
		else if (base == 16 && *s >= 'A' && *s <= 'F') d = *s - 'A' + 10;
		else return 0;
		r = r * base + d; any = 1;
	}
	*v = neg ? -r : r;
	return any;
}

/* ---------- registers via /dev/mem ---------- */
#define PINMUX 0x200F0000
#define GPIO_BASE(g) ((g) == 15 ? 0x20260000u : 0x20140000u + (g) * 0x10000u)

static volatile u32 *map(u32 pa)
{
	static int fd = -1;
	long p;
	if (fd < 0 && (fd = sys_open("/dev/mem", O_RDWR | O_SYNC, 0)) < 0) die("cannot open /dev/mem");
	p = sc(SYS_mmap2, 0, 4096, 3 /* RW */, 1 /* SHARED */, fd, pa >> 12);
	if ((unsigned long)p > 0xfffff000ul) die("mmap failed");
	return (volatile u32 *)p;
}

struct pin { int g, b; volatile u32 *base; };
static struct pin CS = { 0, 6, 0 }, VD = { 12, 7, 0 }, RST = { 15, 2, 0 }, EXT = { 15, 1, 0 };

static void pin_setup(struct pin *p, int output)
{
	if (!p->base) p->base = map(GPIO_BASE(p->g));
	if (output) p->base[0x400 / 4] |= 1u << p->b;
	else p->base[0x400 / 4] &= ~(1u << p->b);
}
/* data register with address mask: writes touch only this bit */
static void pin_set(struct pin *p, int v) { p->base[(1u << p->b)] = v ? 0xff : 0; }

static int cs_active = 1;

static void hw_setup(void)
{
	volatile u32 *mux = map(PINMUX);
	mux[0x004 / 4] = 0;	/* GPIO0_6 CS (stock scripts leave FLASH_TRIG = 1) */
	mux[0x1C8 / 4] = 0;	/* GPIO12_7 VD_FZ */
	mux[0x1A4 / 4] = 0;	/* GPIO15_1 */
	mux[0x1A8 / 4] = 0;	/* GPIO15_2 RSTB */
	mux[0x060 / 4] = 1;	/* SPI1 SCLK/SDO/SDI */
	mux[0x064 / 4] = 1;
	mux[0x068 / 4] = 1;
	pin_setup(&CS, 1);
	pin_setup(&VD, 1);
	pin_setup(&RST, 1);
	pin_setup(&EXT, 0);
	pin_set(&CS, !cs_active);
	pin_set(&VD, 0);
	pin_set(&RST, 1);
}

/* ---------- SPI ---------- */
struct spi_xfer {
	u64 tx, rx;
	u32 len, speed;
	u16 delay_us;
	u8 bits, cs_change, tx_nbits, rx_nbits;
	u16 pad;
};
#define SPI_IOC_MESSAGE1 0x40206b00u
#define SPI_IOC_WR_MODE 0x40016b01u
#define SPI_IOC_WR_BITS 0x40016b03u
#define SPI_IOC_WR_SPEED 0x40046b04u

static int spifd = -1;
static u8 rev8(u8 x)
{
	x = (x & 0xF0) >> 4 | (x & 0x0F) << 4;
	x = (x & 0xCC) >> 2 | (x & 0x33) << 2;
	x = (x & 0xAA) >> 1 | (x & 0x55) << 1;
	return x;
}
static void spi_open(void)
{
	u8 mode = 0, bits = 8; u32 speed = 2000000;
	if (spifd >= 0) return;
	if ((spifd = sys_open("/dev/spidev1.0", O_RDWR, 0)) < 0) die("cannot open /dev/spidev1.0");
	if (sys_ioctl(spifd, SPI_IOC_WR_MODE, &mode) < 0 || sys_ioctl(spifd, SPI_IOC_WR_BITS, &bits) < 0 ||
	    sys_ioctl(spifd, SPI_IOC_WR_SPEED, &speed) < 0) die("spidev setup failed");
}
static u16 chip_xfer(int addr, int rd, u16 val)
{
	u8 tx[3], rx[3] = { 0, 0, 0 };
	struct spi_xfer x;
	u8 *p = (u8 *)&x; unsigned i;
	for (i = 0; i < sizeof x; i++) p[i] = 0;
	tx[0] = rev8((addr & 0x3f) | (rd ? 0x40 : 0));
	tx[1] = rev8(val & 0xff);
	tx[2] = rev8(val >> 8);
	x.tx = (u32)tx; x.rx = (u32)rx; x.len = 3; x.speed = 2000000; x.bits = 8;
	spi_open();
	pin_set(&CS, cs_active);
	usleep_(2);
	if (sys_ioctl(spifd, SPI_IOC_MESSAGE1, &x) < 0) { pin_set(&CS, !cs_active); die("SPI transfer failed"); }
	usleep_(2);
	pin_set(&CS, !cs_active);
	usleep_(2);
	return rev8(rx[1]) | rev8(rx[2]) << 8;
}
static void wr(int a, u16 v) { chip_xfer(a, 0, v); }
static u16 rd(int a) { return chip_xfer(a, 1, 0); }

static void vd_pulse(void)
{
	pin_set(&VD, 0);
	usleep_(5);
	pin_set(&VD, 1);
	usleep_(20);
	pin_set(&VD, 0);
}

/* ---------- state ---------- */
#define POSFILE "/etc/lensctl.pos"
#define ZMAX 1350
#define FMAX 3480
static long zpos, fpos;
static int pos_known;	/* position file read with both values */

static void load_pos(void)
{
	char b[64]; long n, v; int fd, i = 0, f = 0; long vals[3] = { 0, 0, 1 };
	if ((fd = sys_open(POSFILE, O_RDONLY, 0)) < 0) return;
	n = sys_read(fd, b, sizeof b - 1); sys_close(fd);
	if (n <= 0) return;
	b[n] = 0;
	while (i < n && f < 3) {
		char t[24]; int k = 0;
		while (i < n && (b[i] == ' ' || b[i] == '\n')) i++;
		while (i < n && b[i] != ' ' && b[i] != '\n' && k < 23) t[k++] = b[i++];
		t[k] = 0;
		if (k && parse_num(t, &v, 10)) vals[f++] = v;
		else break;
	}
	zpos = vals[0]; fpos = vals[1]; cs_active = vals[2] ? 1 : 0;
	pos_known = f >= 2;
}
static void save_pos(void)
{
	int fd = sys_open(POSFILE ".tmp", O_WRONLY | O_CREAT | O_TRUNC, 0644);
	char b[64]; int k = 0; long vals[3]; int i;
	vals[0] = zpos; vals[1] = fpos; vals[2] = cs_active;
	if (fd < 0) { err("lensctl: cannot save " POSFILE "\n"); return; }
	for (i = 0; i < 3; i++) {
		char t[24]; int j = 23; long v = vals[i]; int neg = v < 0; unsigned long u = neg ? -v : v;
		t[j] = 0;
		do { t[--j] = '0' + u % 10; u /= 10; } while (u);
		if (neg) t[--j] = '-';
		while (t[j]) b[k++] = t[j++];
		b[k++] = i < 2 ? ' ' : '\n';
	}
	sys_write(fd, b, k);
	sc(SYS_fsync, fd, 0, 0, 0, 0, 0);
	sys_close(fd);
	sc(SYS_rename, (long)POSFILE ".tmp", (long)POSFILE, 0, 0, 0, 0);
}

/* ---------- chip ---------- */
static const u16 init_tab[][2] = {
	{ 0x10, 0x0000 }, { 0x20, 0x5201 }, { 0x21, 0x0087 }, { 0x22, 0x0001 },
	{ 0x23, 0x9090 }, { 0x24, 0x0000 }, { 0x25, 0x0177 }, { 0x27, 0x0001 },
	{ 0x28, 0x9090 }, { 0x29, 0x0000 }, { 0x2A, 0x0177 }, { 0x0B, 0x0080 },
};

static int chip_ok(void) { return rd(0x20) == 0x5201 && rd(0x25) == 0x0177; }

static int chip_init(void)
{
	unsigned i;
	pin_set(&RST, 1); usleep_(10000);
	pin_set(&RST, 0); usleep_(10000);
	pin_set(&RST, 1); usleep_(10000);
	for (i = 0; i < sizeof init_tab / sizeof init_tab[0]; i++) wr(init_tab[i][0], init_tab[i][1]);
	vd_pulse();
	return chip_ok();
}

static void ensure_chip(int force)
{
	int pol;
	hw_setup();
	if (!force && chip_ok()) return;
	for (pol = 0; pol < 2; pol++) {
		if (chip_init()) { if (force) { out("chip ok, CS active "); out(cs_active ? "high\n" : "low\n"); } return; }
		cs_active = !cs_active;
		pin_set(&CS, !cs_active);
	}
	err("lensctl: chip does not answer: reg 0x20 = ");
	{ u16 v = rd(0x20); char b[8]; int i; for (i = 3; i >= 0; i--) { b[i] = "0123456789abcdef"[v & 15]; v >>= 4; } b[4] = '\n'; sys_write(2, b, 5); }
	sys_exit(2);
}

static long us_per_count = 340;

/* The lens' tracking curve: the focus position that is sharp at infinity for a
 * zoom position, straight lines between the points. Within 8 focus steps of the
 * curve the vendor firmware uses for this lens; autofocus searches around it. */
static const short track_tab[][2] = {
	{ 0, 320 }, { 33, 408 }, { 105, 975 }, { 140, 1208 }, { 173, 1393 },
	{ 211, 1599 }, { 251, 1788 }, { 284, 1932 }, { 344, 2168 }, { 392, 2328 },
	{ 442, 2468 }, { 476, 2548 }, { 522, 2676 }, { 561, 2739 }, { 592, 2816 },
	{ 738, 3026 }, { 936, 3216 }, { 1010, 3248 }, { 1092, 3280 }, { 1350, 3280 },
};

static long clampl(long v, long lo, long hi) { return v < lo ? lo : v > hi ? hi : v; }
static long track(long z)
{
	const short (*p)[2] = track_tab;
	z = clampl(z, 0, ZMAX);
	while (z > p[1][0]) p++;
	return p[0][1] + (p[1][1] - p[0][1]) * (z - p[0][0]) / (p[1][0] - p[0][0]);
}

/* move zoom (reg 0x29) by dz and focus (reg 0x24) by df logical steps, both
 * channels in the same bursts so focus follows zoom smoothly */
static void move2(long dz, long df)
{
	int zdir = dz < 0, fdir = df < 0;
	long zl = zdir ? -dz : dz, fl = fdir ? -df : df;
	while (zl > 0 || fl > 0) {
		long zc = zl > 31 ? 31 : zl, fc, c;
		u64 t0;
		/* spread focus over the same number of bursts as zoom */
		if (zl > 0) { long bursts = (zl + 30) / 31; fc = (fl + bursts - 1) / bursts; }
		else fc = fl;
		if (fc > 31) fc = 31;
		if (zc) wr(0x29, (u16)((zc << 3) | 0x0C00 | (zdir << 8)));
		if (fc) wr(0x24, (u16)((fc << 3) | 0x0C00 | (fdir << 8)));
		vd_pulse();
		c = zc > fc ? zc : fc;
		t0 = now_us();
		while (now_us() - t0 < (u64)(c * 8 * us_per_count + 2000)) usleep_(1000);
		if (zc) wr(0x29, 0x0C00);
		if (fc) wr(0x24, 0x0C00);
		zl -= zc; fl -= fc;
	}
	vd_pulse();
}

static int lockfd = -1;
static void lock(void)
{
	if ((lockfd = sys_open("/var/lock/lensctl.lock", O_WRONLY | O_CREAT, 0644)) < 0)
		lockfd = sys_open("/tmp/lensctl.lock", O_WRONLY | O_CREAT, 0644);
	if (lockfd >= 0) sc(143 /* flock */, lockfd, 2 /* LOCK_EX */, 0, 0, 0, 0);
	load_pos();	/* re-read: another lensctl may have moved while we waited */
}

static void go(long z, long f)
{
	z = clampl(z, 0, ZMAX);
	f = clampl(f, 0, FMAX);
	if (z == zpos && f == fpos) return;
	{	/* if power is lost mid-move, the file must not under-state where the
		 * lens is, so that a short homing run (see "home") still reaches 0 */
		long z0 = zpos, f0 = fpos;
		zpos = z > z0 ? z : z0; fpos = f > f0 ? f : f0;
		save_pos();
		zpos = z0; fpos = f0;
	}
	move2(z - zpos, f - fpos);
	zpos = z; fpos = f;
	save_pos();
}

static int target(const char *arg, long cur, long *t)
{
	long v;
	if (!parse_num(arg, &v, 10)) return 0;
	*t = (arg[0] == '+' || arg[0] == '-') ? cur + v : v;
	return 1;
}

static void status(void)
{
	out("zoom "); outn(zpos); out(" focus "); outn(fpos);
	out(" cs "); out(cs_active ? "high" : "low"); out("\n");
}

static void json(void)
{
	out("{\"zoom\":"); outn(zpos); out(",\"focus\":"); outn(fpos);
	out(",\"track\":"); outn(track(zpos));
	out(",\"zoomMax\":"); outn(ZMAX); out(",\"focusMax\":"); outn(FMAX); out("}\n");
}

static void usage(void)
{
	out("usage: lensctl init | status | json | zoom N|+N|-N | focus N|+N|-N | track | home [full]\n"
	    "       | raw zoom|focus +-N | setpos Z F | reg ADDR [VAL]\n");
	sys_exit(1);
}

char **lens_envp;

static int lensmain(int argc, char **argv)
{
	char **p;
	long t;
	if (argc < 2) usage();
	for (p = lens_envp; p && *p; p++) {
		const char *k = "LENS_US_PER_COUNT=", *s = *p;
		while (*k && *k == *s) k++, s++;
		if (!*k) { long v; if (parse_num(s, &v, 10) && v > 0) us_per_count = v; }
	}
	load_pos();
	if (seq(argv[1], "status")) { status(); return 0; }
	if (seq(argv[1], "json")) { json(); return 0; }
	if (seq(argv[1], "setpos")) {
		long z, f;
		if (argc < 4 || !parse_num(argv[2], &z, 10) || !parse_num(argv[3], &f, 10)) usage();
		lock(); zpos = z; fpos = f; save_pos(); status(); return 0;
	}
	lock();
	if (seq(argv[1], "init")) { ensure_chip(1); save_pos(); status(); return 0; }
	ensure_chip(0);
	if (seq(argv[1], "reg")) {
		long a, v;
		if (argc < 3 || !parse_num(argv[2], &a, 16)) usage();
		if (argc > 3) { if (!parse_num(argv[3], &v, 16)) usage(); wr(a, v); }
		outx(a, 2); out(" = "); outx(rd(a), 4); out("\n");
		return 0;
	}
	if (seq(argv[1], "zoom") && argc > 2) {
		long off = fpos - track(zpos), z;
		if (!target(argv[2], zpos, &t)) usage();
		z = clampl(t, 0, ZMAX);
		go(z, track(z) + off);
		status(); return 0;
	}
	if (seq(argv[1], "focus") && argc > 2) {
		if (!target(argv[2], fpos, &t)) usage();
		go(zpos, t); status(); return 0;
	}
	if (seq(argv[1], "track")) { go(zpos, track(zpos)); status(); return 0; }
	if (seq(argv[1], "raw") && argc > 3) {
		long v;
		if (!parse_num(argv[3], &v, 10)) usage();
		if (seq(argv[2], "zoom")) { move2(v, 0); zpos += v; }
		else if (seq(argv[2], "focus")) { move2(0, v); fpos += v; }
		else usage();
		save_pos(); status(); return 0;
	}
	if (seq(argv[1], "home")) {
		/* with a known position only drive back that far plus a margin, so the
		 * motors do not sit grinding against the end stop; "home full" (or no
		 * position file) drives the whole range */
		long hz = ZMAX + 150, hf = FMAX + 150;
		if (pos_known && !(argc > 2 && seq(argv[2], "full"))) {
			hz = clampl(zpos, 0, ZMAX) + 150;
			hf = clampl(fpos, 0, FMAX) + 150;
		}
		move2(-hz, -hf);
		zpos = 0; fpos = 0; save_pos(); status(); return 0;
	}
	usage();
	return 1;
}

__attribute__((used)) static void cstart(long *sp)
{
	int argc = (int)sp[0];
	char **argv = (char **)(sp + 1);
	lens_envp = argv + argc + 1;
	sys_exit(lensmain(argc, argv));
}

__asm__(
	".text\n.global _start\n.type _start,%function\n_start:\n"
	"  mov r0, sp\n"
	"  bic sp, sp, #7\n"
	"  bl cstart\n");
