#!/usr/bin/env bash
set -euo pipefail

environment=${1-}
case "$environment" in
  dev|staging|production) ;;
  *) printf 'unknown environment %s\n' "$environment" >&2; exit 2 ;;
esac

if [[ $# -lt 4 || -z ${2-} || ${!#} != --dry-run ]]; then
  printf 'usage: %s {dev|staging|production} IMAGE SERVICE [SERVICE ...] --dry-run\n' "$0" >&2
  exit 2
fi

image=$2
shift 2
services=()
while (( $# > 1 )); do
  if [[ ! $1 =~ ^[a-zA-Z0-9][a-zA-Z0-9_-]*$ ]]; then
    printf 'invalid ECS service name: %s\n' "$1" >&2
    exit 2
  fi
  services+=("$1")
  shift
done

printf 'Dry run: roll out ECS services in %s after migrations succeed\n' "$environment"
printf '  image: %s\n' "$image"
printf '  update service and wait for stability: %s\n' "${services[@]}"
