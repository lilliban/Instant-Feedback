"""Adds test places in Olten through the public API of a local backend.

Addresses are checked by the backend against OpenStreetMap. No reviews are
created. Running the script twice creates no duplicates.
"""
import json
import time
import urllib.error
import urllib.request

API = 'http://127.0.0.1:8080/api/v1/companies'

PLACES = [
    ('Migros Sälipark', 'SUPERMARKET', 'Louis Giroud-Strasse 20'),
    ('Migros Hammer', 'SUPERMARKET', 'Solothurnerstrasse 21'),
    ('Coop Von Roll-Strasse', 'SUPERMARKET', 'Von Roll-Strasse 24'),
    ('Coop Wilerweg', 'SUPERMARKET', 'Wilerweg 10'),
    ('Coop Restaurant Olten', 'RESTAURANT', 'Baslerstrasse 10'),
]

for name, category, street in PLACES:
    body = json.dumps({'name': name, 'category': category, 'street': street,
                       'postalCode': '4600', 'city': 'Olten'}).encode()
    request = urllib.request.Request(API, body, {'Content-Type': 'application/json'})
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            print('added', name, json.load(response)['id'])
    except urllib.error.HTTPError as error:
        print('rejected', name, error.code)
    time.sleep(1.5)  # The map service allows one request per second.
