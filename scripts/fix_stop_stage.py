p='/mnt/a/LinuxRMX3630/work/pf61/panfrost_drv.c'
s=open(p).read()
s=s.replace('module_param(stop_stage, int, 0644);','module_param_named(stop_stage, panfrost_stop_stage, int, 0644);')
open(p,'w').write(s)
print('ok')
