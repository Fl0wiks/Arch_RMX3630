import re, os, shutil
src='/mnt/a/LinuxRMX3630/work/pf61'
bak='/mnt/a/LinuxRMX3630/work/pf61-debug'
if not os.path.exists(bak):
    shutil.copytree(src, bak)
    print('backed up to', bak)
for fn in sorted(os.listdir(src)):
    if not fn.endswith(('.c','.h')):
        continue
    p=os.path.join(src,fn)
    s=open(p).read()
    orig=s
    s=re.sub(r'^[ \t]*pr_info\("PFDBG:[^\n]*\n', '', s, flags=re.M)
    s=re.sub(r'^[ \t]*if \(panfrost_stop_stage == \d+\)\n[ \t]*return -EINVAL;\n', '', s, flags=re.M)
    s=re.sub(r'^[ \t]*if \(panfrost_stop_stage == \d+\) \{\n(?:[ \t]*(?:err = -EINVAL;|goto err_out1;|drm_dev_unregister\(ddev\);)\n)+[ \t]*\}\n', '', s, flags=re.M)
    s=s.replace('extern int panfrost_stop_stage;\n\n','')
    s=s.replace('int panfrost_stop_stage = -1;\nmodule_param_named(stop_stage, panfrost_stop_stage, int, 0644);\n\n','')
    if s!=orig:
        open(p,'w').write(s)
        print('stripped', fn)
