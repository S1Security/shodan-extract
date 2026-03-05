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
> ip.txt
> domain_result.txt

echo "======================================"
echo "  Menjalankan Shodan untuk semua target"
echo "  Target file : $target_file"
echo "======================================"

while read -r target_domain; do
    if [ -z "$target_domain" ]; then
        continue
    fi

    echo ""
    echo "[*] Scanning: $target_domain"

    shodan search hostname:"$target_domain" --fields ip_str,hostnames --separator " " | while read ip domain; do

        if [[ $domain =~ ^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
            echo "$target_domain | $domain" >> result.txt

            if ! grep -qxF "$domain" domain_result.txt 2>/dev/null; then
                echo "$domain" >> domain_result.txt
                echo "    [DOMAIN] $domain"
            fi
        fi

        if [[ $ip =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
            echo "$target_domain | $ip" >> result.txt

            if ! grep -qxF "$ip" ip.txt 2>/dev/null; then
                echo "$ip" >> ip.txt
                echo "    [IP]     $ip"
            fi
        fi

    done

done < "$target_file"

echo ""
echo "────────────────────────────────────────────────────"
echo "  Completed"
echo "────────────────────────────────────────────────────"
echo "  [+] result.txt       -> semua hasil mentah"
echo "  [+] ip.txt           -> $(wc -l < ip.txt) IP unik"
echo "  [+] domain_result.txt -> $(wc -l < domain_result.txt) domain unik"
echo "======================================"
