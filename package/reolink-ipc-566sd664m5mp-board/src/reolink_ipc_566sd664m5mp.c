// SPDX-License-Identifier: GPL-2.0
/*
 * Reolink IPC_566SD664M5MP (E340 and E1 Zoom, both 5MP; NT98566): the board
 * pieces that the device tree from the Reolink loader does not describe. The
 * motors are driven from userspace by majestic-af; this module only gives it
 * what it cannot set up itself.
 *
 * - The pan/tilt and IR-cut driver (MS32006 on I2C 2) steps from a 15 MHz
 *   reference on SP2_CLK. Nothing else claims that clock, so the clock
 *   framework gates it off at boot; it is held here.
 * - The zoom/focus lens driver (AN41908 family) is on SPI 1 with no device
 *   tree node. It is registered as spidev with the bus settings of the vendor's
 *   lens driver: mode 3, LSB first, chip select active high.
 */
#include <linux/clk.h>
#include <linux/module.h>
#include <linux/spi/spi.h>

static struct clk *sp2_clk;
static struct spi_device *lens;

static int __init reolink_ipc_566sd664m5mp_init(void)
{
	struct spi_board_info info = {
		.modalias = "spidev",
		.max_speed_hz = 4000000,
		.bus_num = 1,
		.chip_select = 0,
		.mode = SPI_MODE_3 | SPI_LSB_FIRST | SPI_CS_HIGH,
	};
	struct spi_master *master;
	int ret;

	sp2_clk = clk_get(NULL, "sp2_clk");
	if (IS_ERR(sp2_clk))
		return PTR_ERR(sp2_clk);
	ret = clk_prepare_enable(sp2_clk);
	if (ret)
		goto put_clk;

	master = spi_busnum_to_master(info.bus_num);
	if (!master) {
		ret = -ENODEV;
		goto disable_clk;
	}
	lens = spi_new_device(master, &info);
	put_device(&master->dev);
	if (!lens) {
		ret = -ENODEV;
		goto disable_clk;
	}
	return 0;

disable_clk:
	clk_disable_unprepare(sp2_clk);
put_clk:
	clk_put(sp2_clk);
	return ret;
}

static void __exit reolink_ipc_566sd664m5mp_exit(void)
{
	spi_unregister_device(lens);
	clk_disable_unprepare(sp2_clk);
	clk_put(sp2_clk);
}

module_init(reolink_ipc_566sd664m5mp_init);
module_exit(reolink_ipc_566sd664m5mp_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Reolink IPC_566SD664M5MP board: pan/tilt clock and lens on SPI 1");
