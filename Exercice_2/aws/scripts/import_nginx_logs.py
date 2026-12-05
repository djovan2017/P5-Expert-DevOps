#!/usr/bin/env python3

# ==========================================
# PROJET P5 - EXPERT DEVOPS
# Exercice 2 - Monitoring et logging
# Importation des logs Nginx dans OpenSearch
# ==========================================

import re
import json
from datetime import datetime
from pathlib import Path
from urllib.request import Request, urlopen


# ==========================================
# Configuration
# ==========================================

BASE_DIR = Path(__file__).resolve().parent.parent

LOG_FILE = BASE_DIR / "samples" / "nginx-access.log"

INDEX_NAME = "nginx-access"

OPENSEARCH_URL = "http://127.0.0.1:9201"

BATCH_SIZE = 1000


# ==========================================
# Expression reguliere des logs Nginx
# ==========================================

LOG_PATTERN = re.compile(
    r'^(?P<clientip>\S+)\s+'
    r'\S+\s+\S+\s+'
    r'\[(?P<timestamp>[^\]]+)\]\s+'
    r'"(?P<raw_request>[^"]*)"\s+'
    r'(?P<response>\d{3})\s+'
    r'(?P<bytes>\d+|-)\s+'
    r'"(?P<referrer>[^"]*)"\s*'
    r'"(?P<agent>.*)"\s*$'
)


# ==========================================
# Conversion des logs en documents JSON
# ==========================================

def parse_log(line):
    """Convertir une ligne Nginx en document JSON."""

    match = LOG_PATTERN.match(line)

    if not match:
        return None

    fields = match.groupdict()

    timestamp = datetime.strptime(
        fields["timestamp"],
        "%d/%b/%Y:%H:%M:%S %z"
    )

    document = {
        "@timestamp": timestamp.isoformat(),
        "clientip": fields["clientip"],
        "response": int(fields["response"]),
        "bytes": (
            int(fields["bytes"])
            if fields["bytes"] != "-"
            else 0
        ),
        "referrer": fields["referrer"],
        "agent": fields["agent"],
        "message": line
    }

    request_parts = fields["raw_request"].split()

    if len(request_parts) == 3:
        document["verb"] = request_parts[0]
        document["request"] = request_parts[1]
        document["httpversion"] = request_parts[2]

    return document


# ==========================================
# Importation via l'API Bulk OpenSearch
# ==========================================

def bulk_import(documents):
    """Importer un lot de documents dans OpenSearch."""

    lines = []

    for line_number, document in documents:

        action = {
            "index": {
                "_index": INDEX_NAME,
                "_id": str(line_number)
            }
        }

        lines.append(json.dumps(action))

        lines.append(
            json.dumps(
                document,
                ensure_ascii=False
            )
        )

    payload = ("\n".join(lines) + "\n").encode("utf-8")

    request = Request(
        f"{OPENSEARCH_URL}/_bulk",
        data=payload,
        headers={
            "Content-Type": "application/x-ndjson"
        },
        method="POST"
    )

    with urlopen(request, timeout=60) as response:
        result = json.load(response)

    if result["errors"]:

        for item in result["items"]:

            if "error" in item["index"]:
                print(item["index"]["error"])

        raise RuntimeError(
            "Erreur pendant l'importation Bulk"
        )

    return len(documents)


# ==========================================
# Fonction principale
# ==========================================

def main():

    total = 0
    imported = 0
    documents = []

    print("===== IMPORTATION DES LOGS NGINX =====")
    print(f"Fichier source : {LOG_FILE}")
    print(f"Serveur cible  : {OPENSEARCH_URL}")
    print(f"Index cible    : {INDEX_NAME}")
    print(f"Taille des lots : {BATCH_SIZE}")
    print()

    # Lecture et conversion du fichier source

    with LOG_FILE.open("r", encoding="utf-8") as file:

        for line_number, line in enumerate(file, start=1):

            total += 1

            document = parse_log(
                line.rstrip("\r\n")
            )

            if document is None:
                raise ValueError(
                    f"Ligne non reconnue : {line_number}"
                )

            documents.append(
                (line_number, document)
            )

    print(f"Lignes analysees : {total}")
    print("Analyse du fichier terminee.")
    print()

    # Importation des documents par lots

    for start in range(0, len(documents), BATCH_SIZE):

        batch = documents[start:start + BATCH_SIZE]

        imported += bulk_import(batch)

        print(
            f"Documents importes : {imported}/{total}"
        )

    # Actualisation de l'index

    request = Request(
        f"{OPENSEARCH_URL}/{INDEX_NAME}/_refresh",
        method="POST"
    )

    with urlopen(request, timeout=60) as response:
        json.load(response)

    # Affichage du bilan

    print("\n===== RESULTAT DE L'IMPORTATION =====")
    print(f"Index cible        : {INDEX_NAME}")
    print(f"Lignes analysees   : {total}")
    print(f"Documents importes : {imported}")
    print("Importation terminee avec succes.")


# ==========================================
# Point d'entree du programme
# ==========================================

if __name__ == "__main__":
    main()