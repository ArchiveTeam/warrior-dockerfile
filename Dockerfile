FROM atdr.meo.ws/archiveteam/grab-base:all

LABEL version="20261226.01"

RUN apt-get update \
 && apt-get install -y --no-install-recommends bash \
 && rm -rf /var/lib/apt/lists/*

COPY --from=gcr.io/go-containerregistry/crane:v0.22.1 /ko-app/crane /usr/local/bin/crane
COPY --from=atdr.meo.ws/archiveteam/grab-base:all /usr/local/lib /usr/local/lib
COPY --from=atdr.meo.ws/archiveteam/grab-base:all /etc/ssl/certs /etc/ssl/certs
COPY --from=atdr.meo.ws/archiveteam/grab-base:all /usr/local/etc/wgetrc /usr/local/etc/wgetrc
RUN ldconfig

RUN useradd -m warrior --uid 1000 \
 && echo "warrior ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers
COPY entrypoint.sh /entrypoint.sh
WORKDIR /home/warrior
USER 1000

RUN mkdir data projects \
 && ln -fs /usr/local/bin/wget-lua /home/warrior/data/wget-at
COPY --from=atdr.meo.ws/archiveteam/grab-base:openssl /usr/local/bin/wget-lua /home/warrior/data/wget-at-openssl
COPY --from=atdr.meo.ws/archiveteam/grab-base:gnutls /usr/local/bin/wget-lua /home/warrior/data/wget-at-gnutls
COPY --from=atdr.meo.ws/archiveteam/grab-base:nss /usr/local/bin/wget-lua /home/warrior/data/wget-at-nss
COPY --from=atdr.meo.ws/archiveteam/grab-base:all /usr/local/bin/wget-lua /home/warrior/data/wget-at-all

RUN git clone --depth 1 --recurse-submodules https://github.com/ArchiveTeam/warrior-code2.git

COPY --chown=warrior:warrior start.py .

EXPOSE 8001
STOPSIGNAL SIGINT

ENTRYPOINT [ "/entrypoint.sh" ]
HEALTHCHECK --interval=5s --timeout=3s CMD /home/warrior/data/wget-at -nv -t1 'http://localhost:8001/index.html' -O /dev/null || exit 1
