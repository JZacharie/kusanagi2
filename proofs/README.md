# Proofs

Ce dossier accueillera les preuves formelles AnTT correspondant aux spécifications de `../specs/kusanagi2.antt`.

## État actuel

- **Mode initial** : `#![dialect(Rust)]` (sûreté mémoire par défaut via Rattle, compilation rapide avec `--unproved`).
- **Prochaine étape** : lever les contrats `requires` / `ensures` sur `ClusterSummary::record` et `plan_remediation` une fois le compilateur Rattle bootstrapé sur un runner x86-64 Linux (32 GiB RAM, AVX2).
