# kusanagi2 (SBX — Rattle)

Expérimentation **sandbox** de **Kusanagi2** écrite en [**Rattle**](https://github.com/anthropics/rattle), le langage système expérimental de type Rust vérifié formellement (AnTT, backend x86-64 Linux **sans glibc**) publié par Anthropic en décembre 2026.

> ⚠️ **Statut** : Research preview / Sandbox uniquement. Rattle n'est pas audité pour la sécurité et ne doit pas être utilisé en production.

## Pourquoi Rattle pour Kusanagi2 ?

- **Zéro glibc** : les binaires Rattle ciblent directement x86-64 Linux (`FROM scratch`), éliminant définitivement les erreurs de type `GLIBC_2.38/2.39 not found` rencontrées avec les builds dynamiques.
- **Vérification formelle des invariants critiques** : les règles d'auto-remédiation (non-destructivité, idempotence sur état `Healthy`, absence de boucle infinie de redémarrage) peuvent être prouvées mathématiquement via AnTT.
- **Sûreté mémoire par défaut** avec le dialecte `#![dialect(Rust)]`.

## Structure du dépôt

| Chemin | Contenu |
|---|---|
| `MODULE.bazel`, `BUILD.bazel`, `.bazelversion` | Configuration Bazel compatible `anthropics/rattle` (`9.3.1`) |
| `src/main.rt` | Prototype Kusanagi2 SBX (`HealthState`, `ClusterSummary`, `plan_remediation`) |
| `specs/kusanagi2.antt` | Spécifications formelles cibles (invariants AnTT) |
| `proofs/` | Preuves formelles AnTT à venir |
| `Dockerfile` | Build multi-stage statique vers `FROM scratch` |
| `deploy/jo3/kusanagi2-sbx.yaml` | Manifest Kubernetes durci (non-root `65532`, read-only rootfs) pour le namespace `kusanagi2-sbx` sur `jo3` |

## Prérequis pour compiler avec Rattle

Selon la documentation officielle de [`anthropics/rattle`](https://github.com/anthropics/rattle/blob/main/rattle/README.md) :

- **OS / CPU** : x86-64 Linux avec AVX2
- **Toolchain** : Bazelisk (`bazel` 9.3.1), `gcc`, `rustup`
- **Bootstrap du compilateur** : 4 à 6 heures sur 12 cœurs avec 32 GiB RAM (`./bootstrap.sh` dans `anthropics/rattle/rattle`)

### Compilation rapide (sans preuves)

```bash
bazel build --output_groups=code @rattle//library/{core,os,access,heap,global,alloc,std}
rattle build --unproved --crate-name kusanagi2 --output build/kusanagi2 \
  --library-crates core,os,access,heap,global,alloc,std \
  kusanagi2=src/main.rt,core,std
./build/kusanagi2
```

### Déploiement sandbox sur `jo3`

Une fois l'image `ghcr.io/jzacharie/kusanagi2:latest` construite et publiée par un runner Linux équipé du compilateur Rattle, appliquer le manifest `deploy/jo3/kusanagi2-sbx.yaml` (ou l'intégrer dans `JZacharie/jo3/Applications/sandbox/`).

## Licence

Apache-2.0
