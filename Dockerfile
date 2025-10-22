# Use Stereolabs ZED SDK image for JetPack 6.1.0
FROM stereolabs/zed:5.0-devel-jetson-jp6.1.0

ENV DEBIAN_FRONTEND=noninteractive
SHELL ["/bin/bash", "-c"]

# Create a non-root user matching host UID/GID
ARG USERNAME=rosuser
ARG USER_UID=1000
ARG USER_GID=1000

RUN groupadd -g $USER_GID $USERNAME \
    && useradd -m -u $USER_UID -g $USER_GID -s /bin/bash $USERNAME \
    && apt-get update \
    && apt-get install -y sudo \
    && echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Switch to non-root user
USER $USERNAME
WORKDIR /home/$USERNAME

# Copy install script

COPY dependencies /tmp/dependencies
WORKDIR /tmp/dependencies

RUN chmod +x ./install.sh && ./install.sh

# Setup ROS2 workspace
ENV ROS_WS=/home/$USERNAME/ros2_ws
RUN mkdir -p $ROS_WS/src
WORKDIR $ROS_WS
