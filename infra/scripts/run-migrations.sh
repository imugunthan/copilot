#!/usr/bin/env bash
set -euo pipefail

environment=${1-}
case "$environment" in
  dev|staging|production) ;;
  *) printf 'unknown environment %s\n' "$environment" >&2; exit 2 ;;
esac

if [[ $# -ne 3 || -z ${2-} || ${3-} != --dry-run ]]; then
  printf 'usage: %s {dev|staging|production} IMAGE --dry-run\n' "$0" >&2
  exit 2
fi

printf 'Dry run: start a one-off ECS migration task in %s\n' "$environment"
printf '  image: %s\n' "$2"
printf '  command: alembic upgrade head\n'
printf '  rollout condition: the migration task exits successfully\n'
