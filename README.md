# bugbox

This repository contains a small Kueue bug reproducer. It creates a test cluster on `kind`, installs KWOK fake nodes and Kueue, then creates and scales the Deployment in `tests/example.yaml` to check the behavior.

## Requirements

- `make`
- `bash`
- `kind`
- `kubectl`
- `kustomize`

## Usage

Run setup and the test together:

```sh
make
```

To run them separately, create the cluster and Kueue resources first:

```sh
make setup
make test
```

The kind cluster is named `kueue-kwok`, and the test namespace is `foo`.

Delete the kind cluster when finished:

```sh
make clean
```
