#!/usr/bin/env bash
set -euo pipefail
mkdir -p "$HOME/pf60"
cd "$HOME/pf60"
for f in Kconfig Makefile TODO panfrost_devfreq.c panfrost_devfreq.h panfrost_device.c panfrost_device.h panfrost_drv.c panfrost_features.h panfrost_gem.c panfrost_gem.h panfrost_gem_shrinker.c panfrost_gpu.c panfrost_gpu.h panfrost_issues.h panfrost_job.c panfrost_job.h panfrost_mmu.c panfrost_mmu.h panfrost_perfcnt.c panfrost_perfcnt.h panfrost_regs.h; do
  curl -sS -m 30 -o "$f" "https://raw.githubusercontent.com/torvalds/linux/v6.0/drivers/gpu/drm/panfrost/$f"
done
ls -la
echo "=== API usage ==="
grep -n "iosys_map\|drm_gem_shmem_vmap\|drm_gem_shmem_vunmap\|drm_sched_init\|drm_sched_job_init\|drm_sched_entity_init\|drm_sched_job_add_dependency\|drm_sched_job_arm\|drm_dev_enter\|drm_gem_shmem_purge\|drm_gem_shmem_madvise\|drm_gem_shmem_mmap\|drm_gem_shmem_dumb_create\|drm_gem_shmem_get_pages_sgt\|drm_gem_shmem_vmap\|drm_gem_shmem_vunmap\|drm_gem_shmem_mmap\|drm_gem_shmem_create\|drm_gem_shmem_free" *.c *.h | head -80
