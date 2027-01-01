p='/mnt/a/LinuxRMX3630/work/pf61/panfrost_gpu.c'
s=open(p).read()
old='''	/* MediaTek MT8188 Mali-G57 MC3 */
	GPU_MODEL(g57, 0x9093,
		GPU_REV(g57, 0, 0)),'''
new='''	/* MediaTek MT8192 Mali-G57 (0x9003) and MT8188 Mali-G57 MC3 (0x9093,
	 * which panfrost_model_cmp normalizes to 0x9003) */
	GPU_MODEL(g57, 0x9003,
		GPU_REV(g57, 0, 0)),
	GPU_MODEL(g57, 0x9093,
		GPU_REV(g57, 0, 0)),'''
assert old in s
s=s.replace(old,new)
open(p,'w').write(s)
print('ok')
