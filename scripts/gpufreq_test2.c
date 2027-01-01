#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/io.h>

static int __init gpufreq_test2_init(void)
{
	void __iomem *base;
	u32 id;

	pr_info("gpufreq_test2: start\n");
	base = ioremap(0x13000000, 0x1000);
	if (!base)
		return -ENOMEM;
	pr_info("gpufreq_test2: reading GPU_ID...\n");
	id = readl(base + 0x0);
	pr_info("gpufreq_test2: GPU_ID = 0x%08x\n", id);
	iounmap(base);
	pr_info("gpufreq_test2: done\n");
	return 0;
}

static void __exit gpufreq_test2_exit(void) {}

module_init(gpufreq_test2_init);
module_exit(gpufreq_test2_exit);
MODULE_LICENSE("GPL");
