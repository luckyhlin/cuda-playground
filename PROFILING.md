# Profiling CUDA (ncu) – Permission & PATH

## Why you see ERR_NVGPUCTRPERM

From driver 418.43+ (Linux), **GPU performance counters are restricted** for security (see [NVIDIA ERR_NVGPUCTRPERM](https://developer.nvidia.com/ERR_NVGPUCTRPERM)). Only processes with admin privileges can use them. Nsight Compute (`ncu`) needs these counters, so without permission you get:

- `ERR_NVGPUCTRPERM`  
- `No kernels were profiled`

So the failure is **permission**, not your code.

---

## Why `sudo ncu` says "command not found"

`sudo` runs the command as root with root’s **PATH**, which usually does **not** include your user’s CUDA/Nsight path (e.g. `~/bin`, `/usr/local/cuda/bin`, or a Cursor/IDE path). So root has no `ncu` in PATH and the shell reports "command not found".

---

## Fix 1: Run ncu with sudo using full path

Use the same `ncu` your user runs, but with sudo:

```bash
# Find where ncu is (as your normal user)
which ncu
# Example: /usr/local/cuda/bin/ncu  or  /opt/nvidia/nsight-compute/2024.x.x/bin/ncu

# Run with sudo and that full path (replace with your path)
sudo /usr/local/cuda/bin/ncu --set full ./vector_add
# or
sudo $(which ncu) --set full ./vector_add
```

That gives ncu the privileges it needs to read the GPU performance counters.

---

## Fix 2: Allow all users (permanent, no sudo for profiling)

To run `ncu` (and similar tools) as your normal user without sudo:

1. **Create a modprobe config** (requires root once):

   ```bash
   echo 'options nvidia NVreg_RestrictProfilingToAdminUsers=0' | sudo tee /etc/modprobe.d/nvidia-profiling.conf
   ```

2. **Update initramfs** (Debian/Ubuntu):

   ```bash
   sudo update-initramfs -u -k all
   ```

3. **Reboot.**

After reboot, any user can use the GPU performance counters; `ncu --set full ./vector_add` should work without sudo.

**Security note:** This re-enables access to GPU performance counters for all users (same as older drivers). Only do this on machines you control. See [NVIDIA’s page](https://developer.nvidia.com/ERR_NVGPUCTRPERM) for details.

---

## Check current setting (optional)

To see if profiling is still restricted to admins:

```bash
cat /proc/driver/nvidia/params | grep RmProfilingAdminOnly
```

- `RmProfilingAdminOnly = 1` → only root/admin can profile (current default).  
- `RmProfilingAdminOnly = 0` → all users can profile (after Fix 2 + reboot).
