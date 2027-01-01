import os
os.chdir('/mnt/a/LinuxRMX3630/work/pf61')

p='panfrost_gpu.c'
s=open(p).read()
old='''	GPU_MODEL(g57, 0x9001,
		GPU_REV(g57, 0, 0)),
};'''
new='''	GPU_MODEL(g57, 0x9001,
		GPU_REV(g57, 0, 0)),

	/* MediaTek MT8188 Mali-G57 MC3 */
	GPU_MODEL(g57, 0x9093,
		GPU_REV(g57, 0, 0)),
	{0},
};'''
assert old in s
s=s.replace(old,new)
old='''	irq = platform_get_irq_byname(to_platform_device(pfdev->dev), "gpu");
	if (irq <= 0)
		return -ENODEV;'''
new='''	irq = platform_get_irq_byname_optional(to_platform_device(pfdev->dev), "gpu");
	if (irq < 0)
		irq = platform_get_irq_byname_optional(to_platform_device(pfdev->dev), "GPU");
	if (irq <= 0)
		return -ENODEV;'''
assert old in s
s=s.replace(old,new)
open(p,'w').write(s)

p='panfrost_mmu.c'
s=open(p).read()
old='''	irq = platform_get_irq_byname(to_platform_device(pfdev->dev), "mmu");
	if (irq <= 0)
		return -ENODEV;'''
new='''	irq = platform_get_irq_byname_optional(to_platform_device(pfdev->dev), "mmu");
	if (irq < 0)
		irq = platform_get_irq_byname_optional(to_platform_device(pfdev->dev), "MMU");
	if (irq <= 0)
		return -ENODEV;'''
assert old in s
s=s.replace(old,new)
open(p,'w').write(s)

p='panfrost_job.c'
s=open(p).read()
old='''	js->irq = platform_get_irq_byname(to_platform_device(pfdev->dev), "job");
	if (js->irq <= 0)
		return -ENODEV;'''
new='''	js->irq = platform_get_irq_byname_optional(to_platform_device(pfdev->dev), "job");
	if (js->irq < 0)
		js->irq = platform_get_irq_byname_optional(to_platform_device(pfdev->dev), "JOB");
	if (js->irq <= 0)
		return -ENODEV;'''
assert old in s
s=s.replace(old,new)
open(p,'w').write(s)
print('patched g57 + irq names')
