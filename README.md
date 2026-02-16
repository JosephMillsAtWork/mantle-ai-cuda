# Mantle AI CUDA

A foundational Docker image built on **debian:sid-slim**. 
This image is designed to serve as a stable, pre-configured layer for applications requiring CUDA 12.8, PyTorch Nightly, and SageAttention.

## Core Stack

* **Base OS:** `debian:sid-slim`
* **CUDA Toolkit:** 12.8 (with `nvcc`, `cudart`, `cublas`)
* **Python:** 3.11+
* **Frameworks:** PyTorch Nightly (cu128), Triton, SQLAlchemy
* **Compiler:** GCC-13 / G++-13

## Alterations & Fixes

### 1. The `math_functions.h` Patch

This image includes a patch applied to `/usr/local/cuda-12.8/include/crt/math_functions.h`.

glibc (2.41+) shipped with Debian Sid have updated exception specifications for trigonometric functions (`cospi`, `sinpi`, etc.). Standard CUDA 12.8 headers do not yet include the `noexcept` qualifier for these specific declarations, causing a compilation "exception specification mismatch" error when building CUDA kernels (like SageAttention).

The patch adds `noexcept(true)` in places that SageAttention needs it.

### 2. SageAttention Integration

SageAttention is pre-compiled and installed into the Python environment.

* **Build Target:** `TORCH_CUDA_ARCH_LIST="12.0"` see using branches later on for updating this
* **Optimizations:** Compiled with `gcc-13` for compatibility with modern kernels.

## Usage
This image follows a branch-based tagging system: CUDA_VERSION-PYTORCH_VERSION.
Example: Branch 12.8-cu128 results in tag ghcr.io/josephmillsatwork/mantle-ai-cuda:12.8-cu128.

```FROM ghcr.io/josephmillsatwork/mantle-ai-cuda:12.8-cu128```
