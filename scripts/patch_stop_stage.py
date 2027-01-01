import os
os.chdir('/mnt/a/LinuxRMX3630/work/pf61')
p='panfrost_drv.c'
s=open(p).read()
s=s.replace('static bool unstable_ioctls;\nmodule_param_unsafe(unstable_ioctls, bool, 0600);\n',
 'static bool unstable_ioctls;\nmodule_param_unsafe(unstable_ioctls, bool, 0600);\n\nint panfrost_stop_stage = -1;\nmodule_param(stop_stage, int, 0644);\n')
s=s.replace('\tpr_info("PFDBG: probe start\\n");\n\terr = panfrost_device_init(pfdev);',
 '\tpr_info("PFDBG: probe start\\n");\n\tif (panfrost_stop_stage == 1)\n\t\treturn -EINVAL;\n\terr = panfrost_device_init(pfdev);')
s=s.replace('\tpr_info("PFDBG: device_init ok\\n");\n\n\tpm_runtime_set_active',
 '\tpr_info("PFDBG: device_init ok\\n");\n\tif (panfrost_stop_stage == 2)\n\t\treturn -EINVAL;\n\n\tpm_runtime_set_active')
s=s.replace('\tpr_info("PFDBG: pm_runtime ok\\n");\n',
 '\tpr_info("PFDBG: pm_runtime ok\\n");\n\tif (panfrost_stop_stage == 3)\n\t\treturn -EINVAL;\n')
s=s.replace('\tpr_info("PFDBG: drm_dev_register start\\n");\n\terr = drm_dev_register(ddev, 0);',
 '\tpr_info("PFDBG: drm_dev_register start\\n");\n\tif (panfrost_stop_stage == 4)\n\t\treturn -EINVAL;\n\terr = drm_dev_register(ddev, 0);')
s=s.replace('\tpr_info("PFDBG: drm_dev_register ok\\n");\n\n\tpanfrost_gem_shrinker_init(ddev);',
 '\tpr_info("PFDBG: drm_dev_register ok\\n");\n\tif (panfrost_stop_stage == 5)\n\t\treturn -EINVAL;\n\n\tpanfrost_gem_shrinker_init(ddev);')
open(p,'w').write(s)

p='panfrost_device.h'
s=open(p).read()
s=s.replace('struct panfrost_device {', 'extern int panfrost_stop_stage;\n\nstruct panfrost_device {',1)
open(p,'w').write(s)

p='panfrost_device.c'
s=open(p).read()
for marker,stage in [
 ('\tpr_info("PFDBG: clk_init ok\\n");\n','10'),
 ('\tpr_info("PFDBG: devfreq_init ok\\n");\n','11'),
 ('\tpr_info("PFDBG: regulator_init ok\\n");\n','12'),
 ('\tpr_info("PFDBG: reset_init ok\\n");\n','13'),
 ('\tpr_info("PFDBG: pm_domain_init ok\\n");\n','14'),
 ('\tpr_info("PFDBG: ioremap ok\\n");\n','15'),
 ('\tpr_info("PFDBG: gpu_init ok\\n");\n','16'),
 ('\tpr_info("PFDBG: mmu_init ok\\n");\n','17'),
 ('\tpr_info("PFDBG: job_init ok\\n");\n','18'),
 ('\tpr_info("PFDBG: perfcnt_init ok\\n");\n','19'),
]:
    assert marker in s, marker
    s=s.replace(marker, marker+'\tif (panfrost_stop_stage == %s)\n\t\treturn -EINVAL;\n'%stage)
open(p,'w').write(s)

p='panfrost_gpu.c'
s=open(p).read()
for marker,stage in [
 ('\tpr_info("PFDBG: gpu soft_reset ok\\n");\n','20'),
 ('\tpr_info("PFDBG: gpu features ok\\n");\n','21'),
 ('\tpr_info("PFDBG: gpu dma mask ok\\n");\n','22'),
 ('\tpr_info("PFDBG: gpu irq ok\\n");\n','23'),
 ('\tpr_info("PFDBG: gpu power_on ok\\n");\n','24'),
]:
    assert marker in s, marker
    s=s.replace(marker, marker+'\tif (panfrost_stop_stage == %s)\n\t\treturn -EINVAL;\n'%stage)
open(p,'w').write(s)
print("patched")
