FROM ubuntu:25.04

# Fix terminal colors/flicker
ENV TERM=xterm-256color
# Add Cargo and Bun to global path so scripts don't need to source them manually
ENV PATH="/root/.cargo/bin:/root/.bun/bin:$PATH"

# install packages
RUN apt-get update && apt-get install -y \
    tmux \
    gcc \
    make \
    coreutils \
    bash \
    git \
    ripgrep \
    fd-find \
    neofetch \
    python3 \
    curl \
    xz-utils \
    cmake \
    unzip \
    nodejs \
    npm \
    pkg-config \
    libssl-dev \
    fzf \
    bat \
    && rm -rf /var/lib/apt/lists/* \
    && ln -s $(which fdfind) /usr/local/bin/fd

# install latest stable neovim (apt ships 0.9.x, nvim-treesitter requires 0.10+)
RUN curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz \
    && tar xzf nvim-linux-x86_64.tar.gz -C /usr/local --strip-components=1 \
    && rm nvim-linux-x86_64.tar.gz

# bun
#RUN curl -fsSL https://bun.sh/install | BUN_INSTALL=/usr/local bash
RUN curl -fsSL https://bun.sh/install | bash

# copy
COPY bashrc /root/.bashrc
COPY install.sh /install.sh
COPY entrypoint.sh /entrypoint.sh
#COPY claude /root/.claude

# run the install script during build phase rather than up phase
RUN sed -i 's/\r//' /install.sh && chmod +x /install.sh && /install.sh

# entry
RUN sed -i 's/\r//' /entrypoint.sh && chmod +x /entrypoint.sh

WORKDIR /vdisk

ENTRYPOINT ["/entrypoint.sh"]
CMD ["bash"]
