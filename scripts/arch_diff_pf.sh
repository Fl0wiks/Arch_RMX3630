#!/usr/bin/env bash
set -uo pipefail
K="$HOME/rmx3630-build/kernel-209/drivers/gpu/drm/panfrost"
P="$HOME/pf60"
for f in panfrost_device.c panfrost_device.h panfrost_drv.c panfrost_features.h panfrost_gem.c panfrost_gem.h panfrost_gem_shrinker.c panfrost_gpu.c panfrost_gpu.h panfrost_issues.h panfrost_job.c panfrost_job.h panfrost_mmu.c panfrost_mmu.h panfrost_perfcnt.c panfrost_perfcnt.h panfrost_regs.h panfrost_devfreq.c panfrost_devfreq.h; do
  echo "=== $f ==="
  diff -u "$K/$f" "$P/$f" | wc -l
done
echo "=== total diff lines ==="
diff -ru "$K" "$P" --exclude='*.o' --exclude='*.cmd' --exclude='*.mod*' --exclude='*.ko' --exclude='*.lds' --exclude='Module.symvers' --exclude='modules.order' --exclude='built-in.a' --exclude='*.a' --exclude='.tmp*' --exclude='*.lto.o' | wc -l
