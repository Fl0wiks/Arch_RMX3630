#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/io.h>
#include <linux/delay.h>

static int __init gpufreq_test3_init(void)
{
	void __iomem *base;
	u32 val;
	int i;

	pr_info("t3: start\n");
	base = ioremap(0x13000000, 0x2000);
	if (!base)
		return -ENOMEM;

	pr_info("t3: GPU_ID=0x%08x\n", readl(base + 0x00));
	writel(0, base + 0x28);
	pr_info("t3: mask=0 ok\n");
	writel(BIT(8), base + 0x24);
	pr_info("t3: clear ok\n");
	writel(1, base + 0x30);
	pr_info("t3: cmd reset ok\n");
	val = 0;
	for (i = 0; i < 100; i++) {
		val = readl(base + 0x20);
		if (val & BIT(8))
			break;
		udelay(100);
	}
	pr_info("t3: rawstat=0x%08x after %d\n", val, i);
	pr_info("t3: l2_features=0x%08x core=0x%08x mmu=0x%08x\n",
		readl(base + 0x04), readl(base + 0x08), readl(base + 0x14));
	pr_info("t3: shader_present=0x%08x l2_present=0x%08x\n",
		readl(base + 0x100), readl(base + 0x120));
	pr_info("t3: done\n");
	iounmap(base);
	return 0;
}

static void __exit gpufreq_test3_exit(void) {}

module_init(gpufreq_test3_init);
module_exit(gpufreq_test3_exit);
MODULE_LICENSE("GPL");
