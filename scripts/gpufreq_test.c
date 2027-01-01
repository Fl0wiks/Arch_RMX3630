#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/io.h>
#include <linux/delay.h>

extern int gpufreq_power_control(int power);
extern int gpufreq_commit(int target, int oppidx);

static int __init gpufreq_test_init(void)
{
	void __iomem *base;
	u32 id, val;
	int ret;

	pr_info("gpufreq_test: start\n");
	ret = gpufreq_power_control(1);
	pr_info("gpufreq_test: power_control(ON) = %d\n", ret);
	ret = gpufreq_commit(0, 44);
	pr_info("gpufreq_test: commit(0,44) = %d\n", ret);
	msleep(10);

	base = ioremap(0x13000000, 0x1000);
	if (!base) {
		pr_err("gpufreq_test: ioremap failed\n");
		return -ENOMEM;
	}
	pr_info("gpufreq_test: reading GPU_ID...\n");
	id = readl(base + 0x0);
	pr_info("gpufreq_test: GPU_ID = 0x%08x\n", id);
	pr_info("gpufreq_test: writing GPU_INT_MASK...\n");
	writel(0, base + 0x28);
	val = readl(base + 0x28);
	pr_info("gpufreq_test: GPU_INT_MASK readback = 0x%08x\n", val);
	iounmap(base);
	pr_info("gpufreq_test: done\n");
	return 0;
}

static void __exit gpufreq_test_exit(void)
{
	pr_info("gpufreq_test: exit\n");
}

module_init(gpufreq_test_init);
module_exit(gpufreq_test_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("gpufreq test");
