# 基础镜像（由工作流通过 --build-arg BASE_IMAGE 传入，默认 kali-rolling）
ARG BASE_IMAGE=kalilinux/kali-rolling
FROM ${BASE_IMAGE}

# 让后续 RUN 使用传入的 build-arg
ARG BASE_IMAGE

# 预置 debconf 答案，避免安装 kali-linux-headless 时
# keyboard-configuration / console-setup / tzdata 等包弹出交互式问答卡死
RUN export DEBIAN_FRONTEND=noninteractive && \
    echo 'keyboard-configuration keyboard-configuration/model string "Generic 105-key PC (intl.)"' | debconf-set-selections && \
    echo 'keyboard-configuration keyboard-configuration/layout string "Generic 105-key PC (intl.)"' | debconf-set-selections && \
    echo 'keyboard-configuration keyboard-configuration/variant string "English (US)"' | debconf-set-selections && \
    echo 'console-setup console-setup/charmap47 select "UTF-8"' | debconf-set-selections && \
    echo 'console-setup console-setup/font select "Fixed"' | debconf-set-selections && \
    echo 'tzdata tzdata/Areas select "Asia"' | debconf-set-selections && \
    echo 'tzdata tzdata/Zones/Asia select "Shanghai"' | debconf-set-selections

# 基础镜像 CA 证书不完整，先用 http 源完成更新与安装（http 不做证书校验）
RUN printf 'Types: deb\nURIs: http://mirrors.ustc.edu.cn/kali\nSuites: kali-rolling\nComponents: main contrib non-free non-free-firmware\n' > /etc/apt/sources.list.d/kali.sources

# 安装 ca-certificates（让后续 https 可用）+ 无界面工具集 kali-linux-headless
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y ca-certificates && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y kali-linux-headless && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# 装完证书后，将源切回 https（中科大），运行时更规范
RUN printf 'Types: deb\nURIs: https://mirrors.ustc.edu.cn/kali\nSuites: kali-rolling\nComponents: main contrib non-free non-free-firmware\n' > /etc/apt/sources.list.d/kali.sources
