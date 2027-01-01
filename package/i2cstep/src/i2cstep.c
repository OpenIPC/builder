// SPDX-License-Identifier: GPL-2.0
/*
 * i2cstep - pan/tilt head on a PCA9535-style I2C expander, behind the
 * /dev/motorDev ioctl of OpenIPC/firmware's gpiostep.
 *
 * Port 0 reads the end stops, port 1 drives the coils. Positive is right / up.
 */
#include <linux/delay.h>
#include <linux/fs.h>
#include <linux/miscdevice.h>
#include <linux/module.h>
#include <linux/mutex.h>
#include <linux/sched.h>
#include <linux/uaccess.h>

/* gpiostep.h: a step is one cycle of 8 half-steps */
struct gpiostep_move {
	int pan;
	int tilt;
	int delay_us;
};
#define GPIOSTEP_MOVE	_IOW('g', 1, struct gpiostep_move)

/* hi_i2c.ko */
int HI_I2C_Write(unsigned char dev, unsigned int reg, unsigned int reg_len,
		 unsigned int data, unsigned int data_len);
int HI_I2C_Read(unsigned char dev, unsigned int reg, unsigned int reg_len,
		unsigned int data_len);

#define ADDR		0x40
#define REG_STOPS	0
#define REG_COILS	3
#define REG_INVERT	4
#define REG_DIR		6

#define STOP_LEFT	0x01
#define STOP_RIGHT	0x02
#define STOP_DOWN	0x04
#define STOP_UP		0x08

#define MIN_DELAY_US	1000

static const u8 pan_seq[8] = { 0x01, 0x03, 0x02, 0x06, 0x04, 0x0c, 0x08, 0x09 };
static const u8 tilt_seq[8] = { 0x90, 0x80, 0xc0, 0x40, 0x60, 0x20, 0x30, 0x10 };

static DEFINE_MUTEX(lock);
static unsigned int pan_phase, tilt_phase;

static int wr(unsigned int reg, u8 val)
{
	return HI_I2C_Write(ADDR, reg, 1, val, 1) ? -EIO : 0;
}

/* Coil pins are outputs only while the head moves */
static int coils_on(bool on)
{
	return wr(REG_DIR + 1, on ? 0x00 : 0xff);
}

/* No high-resolution timers here: a sleep would round up to a 10 ms tick */
static void step_delay(int us)
{
	for (; us > 1000; us -= 1000)
		udelay(1000);
	udelay(us);
	cond_resched();
}

static int advance(int left, unsigned int *phase, int stops, int neg, int pos)
{
	if (!left || (stops & (left < 0 ? neg : pos)))
		return 0;
	*phase = (*phase + (left < 0 ? -1 : 1)) & 7;
	return left < 0 ? left + 1 : left - 1;
}

static int move(int pan, int tilt, int delay_us)
{
	int stops, ret;

	ret = wr(REG_COILS, pan_seq[pan_phase] | tilt_seq[tilt_phase]);
	if (!ret)
		ret = coils_on(true);

	while (!ret && (pan || tilt) && !fatal_signal_pending(current)) {
		stops = HI_I2C_Read(ADDR, REG_STOPS, 1, 1);
		if (stops < 0 || stops > 0xff) {
			ret = -EIO;
			break;
		}
		pan = advance(pan, &pan_phase, stops, STOP_LEFT, STOP_RIGHT);
		tilt = advance(tilt, &tilt_phase, stops, STOP_DOWN, STOP_UP);
		ret = wr(REG_COILS, pan_seq[pan_phase] | tilt_seq[tilt_phase]);
		step_delay(delay_us);
	}

	/* A coil left on overheats */
	if (coils_on(false) && coils_on(false))
		ret = -EIO;
	return ret;
}

static long i2cstep_ioctl(struct file *f, unsigned int cmd, unsigned long arg)
{
	struct gpiostep_move m;
	long ret;

	if (cmd != GPIOSTEP_MOVE)
		return -ENOTTY;
	if (copy_from_user(&m, (void __user *)arg, sizeof(m)))
		return -EFAULT;
	if (abs(m.pan) > 10000 || abs(m.tilt) > 10000 || m.delay_us < 0 ||
	    m.delay_us > 100000)
		return -EINVAL;
	if (!m.pan && !m.tilt)
		return 0;

	mutex_lock(&lock);
	ret = move(m.pan * 8, m.tilt * 8, max(m.delay_us, MIN_DELAY_US));
	mutex_unlock(&lock);
	return ret;
}

static const struct file_operations i2cstep_fops = {
	.owner = THIS_MODULE,
	.unlocked_ioctl = i2cstep_ioctl,
};

static struct miscdevice i2cstep_misc = {
	.minor = MISC_DYNAMIC_MINOR,
	.name = "motorDev",
	.fops = &i2cstep_fops,
};

static int __init i2cstep_init(void)
{
	/* Coils off first; the stops are active low */
	if (coils_on(false) || wr(REG_DIR, 0xff) || wr(REG_INVERT, 0xff) ||
	    wr(REG_INVERT + 1, 0x00)) {
		pr_err("i2cstep: no expander at 0x%02x\n", ADDR);
		return -ENODEV;
	}
	return misc_register(&i2cstep_misc);
}

static void __exit i2cstep_exit(void)
{
	misc_deregister(&i2cstep_misc);
}

module_init(i2cstep_init);
module_exit(i2cstep_exit);

MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Pan/tilt steppers on an I2C expander");
