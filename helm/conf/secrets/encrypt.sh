#!/bin/bash

# Script permettant de chiffrer des manifests Kubernetes via SOPS
# Parcourt le dossier courant (ou celui passé en argument) et chiffre les fichiers .dec en .enc
#
# Exemples :
#   bash encrypt.sh                              => chiffre tous les .dec récursivement
#   bash encrypt.sh scaleway                     => scaleway/dev/secrets.yml.dec
#   bash encrypt.sh scaleway/dev/secrets.yml.dec => scaleway/dev/secrets.yml.dec

export AGE_KEY=age1c75dd9tqa8m5qwma6tp5pt993taxp86jj7wfncu3dd83px535d9qzjzp84

encrypt_path="."

if [ $# -gt 0 ]; then
  if [ -d "$1" ] || [ -f "$1" ]; then
    encrypt_path="$1"
  else
    echo "Chemin non existant : $1"
    exit 1
  fi
fi

for current_file in $(find ${encrypt_path} -name "*.dec"); do
  filename="${current_file%.*}"
  encrypted_file_path="${filename}.enc"
  echo "Encrypt ${current_file} -> ${encrypted_file_path}"
  sops -e --age "$AGE_KEY" \
    --input-type yaml \
    --output-type yaml \
    --encrypted-regex '^(data|stringData)$' \
    "${current_file}" > "${encrypted_file_path}"
done
