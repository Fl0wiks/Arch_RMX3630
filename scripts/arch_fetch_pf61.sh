#!/usr/bin/env bash
set -euo pipefail
mkdir -p "$HOME/pf61"
cd "$HOME/pf61"
for f in Kconfig Makefile TODO panfrost_devfreq.c panfrost_devfreq.h panfrost_device.c panfrost_device.h panfrost_drv.c panfrost_features.h panfrost_gem.c panfrost_gem.h panfrost_gem_shrinker.c panfrost_gpu.c panfrost_gpu.h panfrost_issues.h panfrost_job.c panfrost_job.h panfrost_mmu.c panfrost_mmu.h panfrost_perfcnt.c panfrost_perfcnt.h panfrost_regs.h; do
  if [ ! -s "$f" ]; then
    curl -sS -m 60 --retry 3 -o "$f" "https://raw.githubusercontent.com/torvalds/linux/v6.1/drivers/gpu/drm/panfrost/$f"
  fi
done
ls -la
echo "=== diff 6.0 vs 6.1 ==="
diff -ru "$HOME/pf60" "$HOME/pf61" | wc -l
echo "=== API usage 6.1 ==="
grep -n "iosys_map\|drm_gem_shmem_vmap\|drm_gem_shmem_vunmap\|drm_sched_init\|drm_sched_job_init\|drm_sched_entity_init\|drm_sched_job_add_dependency\|drm_sched_job_arm\|drm_dev_enter\|drm_gem_shmem_purge\|drm_gem_shmem_madvise\|drm_gem_shmem_mmap\|drm_gem_shmem_dumb_create\|drm_gem_shmem_get_pages_sgt\|drm_gem_shmem_free\|drm_gem_shmem_create" *.c *.h | head -60
