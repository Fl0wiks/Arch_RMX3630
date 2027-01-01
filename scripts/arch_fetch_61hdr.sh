#!/usr/bin/env bash
set -uo pipefail
cd "$HOME/pf61"
for f in drm_gem_shmem_helper.h drm_gem.h dma-resv.h gpu_scheduler.h drm_syncobj.h drm_drv.h pm_opp.h devfreq.h io-pgtable.h scatterlist.h drm_mm.h; do
  if [ ! -s "hdr_$f" ]; then
    curl -sS -m 60 --retry 3 -o "hdr_$f" "https://raw.githubusercontent.com/torvalds/linux/v6.1/include/$( [ "$f" = "drm_gem_shmem_helper.h" -o "$f" = "drm_gem.h" -o "$f" = "gpu_scheduler.h" -o "$f" = "drm_syncobj.h" -o "$f" = "drm_drv.h" -o "$f" = "drm_mm.h" ] && echo drm || echo linux )/$f" || true
  fi
done
ls -la hdr_* 2>&1
echo "=== 6.1 shmem ==="
grep -n "drm_gem_shmem_vmap\|drm_gem_shmem_vunmap\|drm_gem_shmem_free\|drm_gem_shmem_madvise\|drm_gem_shmem_purge\|drm_gem_shmem_get_pages_sgt\|drm_gem_shmem_mmap\|drm_gem_shmem_pin\|drm_gem_shmem_unpin\|drm_gem_shmem_get_pages\|drm_gem_shmem_put_pages\|drm_gem_shmem_create\|drm_gem_shmem_dumb_create\|drm_gem_shmem_prime_import\|drm_gem_shmem_print_info\|drm_gem_shmem_is_purgeable\|iosys_map" hdr_drm_gem_shmem_helper.h 2>/dev/null
