#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/io.h>
#include <linux/delay.h>

static int maxreg = 1000;
module_param(maxreg, int, 0644);

static const u32 regs[] = {
	0x004, 0x008, 0x00C, 0x010, 0x014, 0x018, 0x01C,
	0x0A0, 0x0A4, 0x0A8, 0x0AC, 0x300, 0x4C,
	0x0B0, 0x0B4, 0x0B8, 0x0BC,
	0x0C0, 0x0C4, 0x0C8, 0x0CC,
	0x100, 0x104, 0x110, 0x114, 0x120, 0x124,
	0xE00, 0xE04, 0x310,
	0x00,
};

static int __init gpufreq_test4_init(void)
{
	void __iomem *base;
	int i;

	pr_info("t4: start maxreg=%d\n", maxreg);
	base = ioremap(0x13000000, 0x2000);
	if (!base)
		return -ENOMEM;

	for (i = 0; i < ARRAY_SIZE(regs) && i < maxreg; i++) {
		u32 v = readl(base + regs[i]);
		pr_info("t4: [%d] reg 0x%03x = 0x%08x\n", i, regs[i], v);
	}
	pr_info("t4: done\n");
	iounmap(base);
	return 0;
}

static void __exit gpufreq_test4_exit(void) {}

module_init(gpufreq_test4_init);
module_exit(gpufreq_test4_exit);
MODULE_LICENSE("GPL");
