# syntax=docker/dockerfile:1.29
FROM nginx:1.31.11 AS nginx

FROM redhat/ubi10:10.3 AS rpm-build
ARG NGINX
ARG NJS
ENV NGINX_VERSION=${NGINX}
ENV NJS_VERSION=${NJS}


RUN rpm --import https://nginx.org/keys/nginx_signing.key \
    && printf "%s\n" "[nginx]" "name=nginx src repo" \
    "baseurl=https://nginx.org/packages/mainline/centos/10/SRPMS" \
    "gpgcheck=1" "enabled=1" "module_hotfixes=true" >> /etc/yum.repos.d/nginx.repo

RUN dnf -y install rpm-build gcc make dnf-plugins-core which \
    && dnf clean all

RUN dnf -y install https://dl.fedoraproject.org/pub/epel/epel-release-latest-10.noarch.rpm \
    && dnf clean all

RUN nginxPackages=" \
    nginx-${NGINX_VERSION} \
    nginx-module-xslt-${NGINX_VERSION} \
    nginx-module-image-filter-${NGINX_VERSION} \
    nginx-module-njs-${NGINX_VERSION}+${NJS_VERSION} \
    " \
    && /usr/bin/crb enable \
    && dnf download --source ${nginxPackages} \
    && dnf builddep -y --srpm nginx*.rpm \
    && rpmbuild --rebuild --nodebuginfo nginx*.rpm \
    && mkdir -p /nginx/ \
    && cp /root/rpmbuild/RPMS/$(arch)/* /nginx/


FROM redhat/ubi10-minimal:10.3 AS final
ARG NGINX
ARG NJS
ENV NGINX_VERSION=${NGINX}
ENV NJS_VERSION=${NJS}

# First microdnf command below applies available OS package updates, including potential security fixes, while minimizing documentation and optional dependencies.
RUN --mount=type=bind,from=rpm-build,source=/nginx,target=/tmp/ \
    set -o pipefail \
    && microdnf --nodocs --setopt=install_weak_deps=0 update -y \
    && rpm -qa --queryformat "%{NAME}\n" | sort > installed \
    && microdnf --nodocs --setopt=install_weak_deps=0 install -y shadow-utils diffutils dnf \
    && rpm -qa --queryformat "%{NAME}\n" | sort > new \
    && groupadd --system --gid 101 nginx \
    && useradd --system --gid nginx --no-create-home --home-dir /nonexistent --comment "nginx user" --shell /bin/false --uid 101 nginx \
    && dnf install -y /tmp/*.rpm \
    && dnf -q repoquery --resolve --requires --recursive --whatrequires nginx --queryformat "%{NAME}" > nginx \
    && dnf --setopt=protected_packages= remove -y $(comm -13 installed new | comm -13 nginx -) \
    && rm -rf /var/cache/dnf \
    && microdnf -y clean all \
    && rm installed new nginx
