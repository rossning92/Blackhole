From debian:trixie

RUN apt update && \
    apt install -y cmake build-essential ninja-build curl meson && \
    curl -LsSf https://astral.sh/uv/install.sh | sh && \
    . $HOME/.local/bin/env && \
    uv tool install "conan<2"

RUN echo 'export PATH=$PATH:$HOME/.local/bin' >> "$HOME/.bashrc" && \
    echo '. $HOME/.local/bin/env' >> "$HOME/.profile"

RUN apt install -y libgl-dev libgl1-mesa-dev pkg-config libx11-xcb-dev && \
    . $HOME/.local/bin/env && \
    conan config init && \
    conan profile update conf.tools.system.package_manager:mode=install default
