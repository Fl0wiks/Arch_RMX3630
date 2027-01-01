p='/mnt/a/LinuxRMX3630/work/pf61/panfrost_drv.c'
s=open(p).read()
pairs=[
(r'''	pr_info("PFDBG: device_init ok\n");
	if (panfrost_stop_stage == 2)
		return -EINVAL;
''',
r'''	pr_info("PFDBG: device_init ok\n");
	if (panfrost_stop_stage == 2) {
		err = -EINVAL;
		goto err_out1;
	}
'''),
(r'''	pr_info("PFDBG: pm_runtime ok\n");
	if (panfrost_stop_stage == 3)
		return -EINVAL;
''',
r'''	pr_info("PFDBG: pm_runtime ok\n");
	if (panfrost_stop_stage == 3) {
		err = -EINVAL;
		goto err_out1;
	}
'''),
(r'''	pr_info("PFDBG: drm_dev_register start\n");
	if (panfrost_stop_stage == 4)
		return -EINVAL;
''',
r'''	pr_info("PFDBG: drm_dev_register start\n");
	if (panfrost_stop_stage == 4) {
		err = -EINVAL;
		goto err_out1;
	}
'''),
(r'''	pr_info("PFDBG: drm_dev_register ok\n");
	if (panfrost_stop_stage == 5)
		return -EINVAL;
''',
r'''	pr_info("PFDBG: drm_dev_register ok\n");
	if (panfrost_stop_stage == 5) {
		drm_dev_unregister(ddev);
		err = -EINVAL;
		goto err_out1;
	}
'''),
]
for old,new in pairs:
    assert old in s, old[:60]
    s=s.replace(old,new)
open(p,'w').write(s)
print('ok')
