ARG DEBIAN_TAG=sid-slim
FROM debian:sid-slim

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y locales && \
    echo "en_US.UTF-8 UTF-8" > /etc/locale.gen && \
    locale-gen
ENV LANG=en_US.UTF-8 LANGUAGE=en_US.UTF-8 LC_ALL=en_US.UTF-8

ENV PIP_BREAK_SYSTEM_PACKAGES=1
ENV CUDA_HOME=/usr/local/cuda-12.8
ENV TORCH_CUDA_ARCH_LIST="12.0"

ENV PATH=${CUDA_HOME}/bin:${PATH}
ENV LD_LIBRARY_PATH=${CUDA_HOME}/lib64:${LD_LIBRARY_PATH}

RUN apt-get update && \
    apt-get install --no-install-recommends -y \
        gcc-13 g++-13 build-essential chrpath \
        wget git wget ca-certificates \
        python3 python3-pip python3-dev \
        libgomp1 \
        libgl1 libglib2.0-0 && \
    rm -rf /var/lib/apt/lists/*

RUN ln -s /usr/bin/python3 /usr/bin/python

RUN update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-13 100 --slave /usr/bin/g++ g++ /usr/bin/g++-13 && \
    update-alternatives --set gcc /usr/bin/gcc-13

RUN wget https://developer.download.nvidia.com/compute/cuda/repos/debian12/x86_64/cuda-keyring_1.1-1_all.deb && \
    dpkg -i cuda-keyring_1.1-1_all.deb && \
    echo "deb [signed-by=/usr/share/keyrings/cuda-archive-keyring.gpg trusted=yes] https://developer.download.nvidia.com/compute/cuda/repos/debian12/x86_64/ /" > /etc/apt/sources.list.d/cuda-debian12-x86_64.list && \
    apt-get update && \
    apt-get install --no-install-recommends -y \
        cuda-nvcc-12-8 \
        cuda-cudart-dev-12-8 \
        cuda-libraries-dev-12-8 \
        libcublas-dev-12-8 && \
    rm cuda-keyring_1.1-1_all.deb

RUN update-alternatives --install /usr/bin/nvcc nvcc /usr/local/cuda-12.8/bin/nvcc 100 && \
    update-alternatives --set nvcc /usr/local/cuda-12.8/bin/nvcc

RUN mkdir -p /srv/ai

RUN python -m pip install --pre torch torchvision torchaudio --index-url https://download.pytorch.org/whl/nightly/cu128
RUN python -m pip install sqlalchemy
RUN python -m pip install triton

COPY 0001-nvidia-cuda-add-noexcept-math.patch /srv/ai/
RUN patch /usr/local/cuda-12.8/include/crt/math_functions.h /srv/ai/0001-nvidia-cuda-add-noexcept-math.patch

RUN cd /srv/ai && \
    git clone https://github.com/thu-ml/SageAttention.git && \
    cd SageAttention && \
    export CC=/usr/bin/gcc-13 && \
    export CXX=/usr/bin/g++-13 && \
    CUDA_HOME=/usr/local/cuda-12.8 \
    TORCH_CUDA_ARCH_LIST="12.0" \
    python setup.py install && \
    rm -rf SageAttention

WORKDIR /srv/ai
ADD entrypoint.sh /entrypoint.sh
ENTRYPOINT ["/bin/bash", "/entrypoint.sh"]
