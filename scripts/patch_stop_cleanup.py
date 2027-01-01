p='/mnt/a/LinuxRMX3630/work/pf61/panfrost_drv.c'
s=open(p).read()
s=s.replace('''	pr_info("PFDBG: device_init ok\n");
	if (panfrost_stop_stage == 2)
		return -EINVAL;
''','''	pr_info("PFDBG: device_init ok\n");
	if (panfrost_stop_stage == 2) {
		err = -EINVAL;
		goto err_out1;
	}
''')
s=s.replace('''	pr_info("PFDBG: pm_runtime ok\n");
	if (panfrost_stop_stage == 3)
		return -EINVAL;
''','''	pr_info("PFDBG: pm_runtime ok\n");
	if (panfrost_stop_stage == 3) {
		err = -EINVAL;
		goto err_out1;
	}
''')
s=s.replace('''	pr_info("PFDBG: drm_dev_register start\n");
	if (panfrost_stop_stage == 4)
		return -EINVAL;
''','''	pr_info("PFDBG: drm_dev_register start\n");
	if (panfrost_stop_stage == 4) {
		err = -EINVAL;
		goto err_out1;
	}
''')
s=s.replace('''	pr_info("PFDBG: drm_dev_register ok\n");
	if (panfrost_stop_stage == 5)
		return -EINVAL;
''','''	pr_info("PFDBG: drm_dev_register ok\n");
	if (panfrost_stop_stage == 5) {
		drm_dev_unregister(ddev);
		err = -EINVAL;
		goto err_out1;
	}
''')
open(p,'w').write(s)
print('ok')
