# Build with:
#	docker build -t ghcr.io/termux/package-builder .
# Push to GitHub registry with:
#	docker push ghcr.io/termux/package-builder
# This is done after changing this file or any of the
# scripts/setup-{ubuntu,android-sdk,cgct}.sh setup scripts.
FROM ubuntu:26.04

# Fix locale to avoid warnings:
ENV LANG=en_US.UTF-8

# Needed for setup:
RUN rm -rf /tmp/termux-packages
RUN mkdir -p /tmp/termux-packages
RUN mkdir -p /tmp/termux-packages/scripts
COPY ./llvm-snapshot.gpg.key ./properties.sh ./setup-android-sdk.sh ./setup-cgct.sh ./setup-ubuntu.sh /tmp/termux-packages/scripts/
RUN mkdir -p /tmp/termux-packages/scripts/build
COPY ./build/termux_download.sh /tmp/termux-packages/scripts/build/

# Setup needed packages and the Android SDK and NDK and the CGCT:
# Fail and retry if Ubuntu mirrors return a partial index while syncing.
# The minimal base image may not include the CA bundle needed for snapshot.ubuntu.com.
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates
RUN snapshot_id="$(date -u +%Y%m%dT%H%M%SZ)" && \
	sed -i \
		-e "s|^URIs: http://archive.ubuntu.com/ubuntu/*$|URIs: https://snapshot.ubuntu.com/ubuntu/${snapshot_id}|" \
		-e "s|^URIs: http://security.ubuntu.com/ubuntu/*$|URIs: https://snapshot.ubuntu.com/ubuntu/${snapshot_id}|" \
		/etc/apt/sources.list.d/ubuntu.sources && \
	test "$(grep -c "^URIs: https://snapshot.ubuntu.com/ubuntu/${snapshot_id}$" \
		/etc/apt/sources.list.d/ubuntu.sources)" -eq 2
RUN set -eu; \
	update_apt_indexes() { \
		attempt=1; \
		while :; do \
			if apt-get --error-on=any -o Acquire::Retries=3 update; then \
				return 0; \
			fi; \
			if [ "$attempt" -ge 5 ]; then \
				echo "apt-get update failed after $attempt attempts" >&2; \
				return 1; \
			fi; \
			echo "apt-get update failed; clearing package lists before retry $((attempt + 1))/5" >&2; \
			rm -rf /var/lib/apt/lists/*; \
			sleep $((attempt * 10)); \
			attempt=$((attempt + 1)); \
		done; \
	}; \
	update_apt_indexes && \
	apt-get -yq upgrade && \
	apt-get install -yq sudo lsb-release software-properties-common && \
	userdel ubuntu && \
	useradd -u 1001 -U -m -s /bin/bash builder && \
	echo "builder ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/builder && \
	chmod 0440 /etc/sudoers.d/builder && \
	chmod a+rx /tmp/termux-packages/scripts/*.sh /tmp/termux-packages/scripts/build/termux_download.sh && \
	su - builder -c "TERMUX_PKGS__BUILD__IS_DOCKER_BUILD='true' /tmp/termux-packages/scripts/setup-ubuntu.sh" && \
	su - builder -c "TERMUX_PKGS__BUILD__IS_DOCKER_BUILD='true' /tmp/termux-packages/scripts/setup-android-sdk.sh" && \
	# Removed unused parts to make a smaller Docker image:
	apt-get remove -yq --autoremove lsb-release software-properties-common && \
	apt-get clean && \
	rm -rf /var/lib/apt/lists/* && \
	su - builder -c "rm ~/lib/*.zip" && \
	su - builder -c "rm -r ~/.android/cache/"

# Switch User
USER builder:builder

# We expect this to be mounted with '-v $PWD:/home/builder/termux-packages':
WORKDIR /home/builder/termux-packages
