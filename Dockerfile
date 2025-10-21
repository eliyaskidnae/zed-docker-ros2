ARG UBUNTU


# === Ubuntu 20 ===
FROM ubuntu:20.04 AS base20
RUN apt-get update && apt-get install -y curl gnupg2 lsb-release

# No interactive prompts (e.g. in apt and correct timezone)
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

# Add the ROS GPG key safely (modern approach)
RUN mkdir -p /usr/share/keyrings
RUN curl -fsSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.asc | \
    gpg --dearmor -o /usr/share/keyrings/ros-archive-keyring.gpg

# Add the ROS repository with proper keyring reference
RUN echo "deb [signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros/ubuntu $(lsb_release -sc) main" \
    > /etc/apt/sources.list.d/ros-latest.list


# === Ubuntu 22 ===
FROM ubuntu:22.04 AS base22

# No interactive prompts (e.g. in apt and correct timezone)
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

# TODO: install ros-one
# Install dependencies for s3 access and apt
RUN apt-get update && apt-get install -y \
    apt-transport-s3 \
    gnupg \
    awscli
RUN apt-get update
RUN echo "deb [trusted=yes] s3://fr-debian-packages-ubuntu2204 binary/" > /etc/apt/sources.list.d/fr-custom-repo.list
COPY s3auth.conf /etc/apt/s3auth.conf
RUN apt-get update
RUN apt-get install -y ros-one-fr

# === Common for 20 and 22 ===
FROM base${UBUNTU} AS main


COPY dependencies /tmp/dependencies
WORKDIR /tmp/dependencies

RUN ./install.sh

# Create user 'build' (consistent with all robots / sim)
RUN useradd -ms /bin/bash build

USER build
WORKDIR /home/build

# Set environment variables for rust
ENV CARGO_HOME=/home/build/.cargo \
    RUSTUP_HOME=/home/build/.rustup \
    PATH=/home/build/.cargo/bin:$PATH


# Install rust
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | \
    sh -s -- --default-toolchain 1.86.0 -y --profile minimal

WORKDIR /home/build/catkin_ws

# Install git + bash-completion
RUN apt-get update && apt-get install -y \
    git \
    bash-completion \
    && rm -rf /var/lib/apt/lists/*
# Set up catkin workspace and give access to build (required because we sometimes write to src)
# NOTE: would be better to make catkin_ws/src read-only (issue with cargo and monitoring launch file)
RUN mkdir -p /home/build/catkin_ws/src && \
    chown -R build:build /home/build

RUN catkin init

# Need to copy catkin ws files because we need to write to src
COPY catkin_ws_src /home/build/catkin_ws/src
USER root
RUN chown -R build:build /home/build/catkin_ws/src
USER build
