# SPDX-License-Identifier: Apache-2.0
#
# Build statique x86-64 Linux SANS glibc pour kusanagi2 (Rattle).
# Prérequis : un stage builder contenant le compilateur Rattle bootstrapé
# (cf. https://github.com/anthropics/rattle — 4 à 6h, 12 cores, 32 GiB RAM, AVX2).

ARG RATTLE_IMAGE=ghcr.io/jzacharie/rattle-toolchain:latest
FROM ${RATTLE_IMAGE} AS builder

WORKDIR /workspace/kusanagi2
COPY . .

# Compilation rapide sans preuves (mode sandbox / prototypage).
# Retirer `--unproved` pour la vérification formelle complète AnTT.
RUN rattle build --unproved \
    --crate-name kusanagi2 \
    --output /workspace/kusanagi2/build/kusanagi2 \
    --library-crates core,os,access,heap,global,alloc,std \
    kusanagi2=src/main.rt,core,std

# Image finale minimaliste : binaire statique pur, zéro glibc, zéro surface d'attaque.
FROM scratch
COPY --from=builder /workspace/kusanagi2/build/kusanagi2 /kusanagi2
USER 65532:65532
ENTRYPOINT ["/kusanagi2"]
