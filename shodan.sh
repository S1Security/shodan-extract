#!/bin/bash

if [ "$#" -ne 1 ]; then
    echo "Usage: bash run.sh target.txt"
    exit 1
fi

target_file="$1"

if [ ! -f "$target_file" ]; then
    echo "File $target_file tidak ditemukan!"
    exit 1
fi

> result.txt

echo "Menjalankan Shodan untuk semua target di $target_file..."

while read -r target_domain; do
    if [ -z "$target_domain" ]; then
        continue
    fi

    echo "Scanning: $target_domain"

    shodan search hostname:"$target_domain" --fields ip_str,hostnames --separator " " | while read ip domain; do
        if [[ $domain =~ ^[a-zA-Z0-9.-]+$ ]]; then
            echo "$target_domain | $domain" >> result.txt
        fi
        if [[ $ip =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
            echo "$target_domain | $ip" >> result.txt
        fi
    done

done < "$target_file"

echo "Proses selesai. Hasil tersimpan di result.txt"
