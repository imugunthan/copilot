FROM cgr.dev/chainguard/minio-client@sha256:cc9ffb16e7edded457951b7a198c31c8e53b9ef4a47a2dc2c43078e98f8989a3 AS client
FROM cgr.dev/chainguard/minio@sha256:a9e0dbb756a51d4fdbf529f1b8918ef497578517cb964d9a1c57ab7978dacd4a
COPY --from=client /usr/bin/mc /usr/bin/mc
