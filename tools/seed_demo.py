"""Fills a LOCAL backend with fictional demo data for the prototype.

What it creates, all through the public API:
- five invented places (three hairdressers, two restaurants) in Olten, with
  real street names so that the map check accepts them;
- six invented accounts with a first name, used for reviews that show a name;
- reviews for these places and for the Coop / Migros places of seed_olten.py.
  Ratings: two places very positive, most places around the middle, two low.

Everything is fictional. The accounts use a made-up password that only
matters on a local test database. Running the script twice creates no
duplicates: every review has a fixed idempotency key.

Start the backend with RATE_LIMIT_ENABLED=false, otherwise it stops the
script after a few requests.

Run seed_olten.py first, then this script. The reviews get the date of today;
run the SQL printed at the end to spread them over the last weeks.
"""
import json
import time
import urllib.error
import urllib.request

API = 'http://127.0.0.1:8080/api/v1'
PASSWORD = 'demo-password-1'

PEOPLE = [
    ('Kathi B.', 'demo.kathi@example.test'),
    ('Marco R.', 'demo.marco@example.test'),
    ('Lena S.', 'demo.lena@example.test'),
    ('Noah T.', 'demo.noah@example.test'),
    ('Mia K.', 'demo.mia@example.test'),
    ('Luca F.', 'demo.luca@example.test'),
]

NEW_PLACES = [
    ('Atelier Haarwerk', 'HAIRDRESSER', 'Kirchgasse 8'),
    ('Salon Salbei', 'HAIRDRESSER', 'Bahnhofstrasse 12'),
    ('Barber & Schere', 'HAIRDRESSER', 'Baslerstrasse 20'),
    ('Trattoria Il Mattarello', 'RESTAURANT', 'Hauptgasse 10'),
    ('Bowl & Soul', 'RESTAURANT', 'Aarburgerstrasse 14'),
]

# (stars, comment, who). who: index into PEOPLE (name shown) or None (anonymous).
REVIEWS = {
    'Atelier Haarwerk': [
        (5, 'Best cut I have had in years. They listened and took their time.', 0),
        (5, 'Bright salon, friendly team, and the colour is exactly what I wanted.', None),
        (5, 'Booked online, no waiting. Lovely atmosphere.', 2),
        (4, 'Very good result. A bit pricey, but worth it.', None),
        (5, 'The head massage while washing was a nice surprise.', 4),
        (5, '', None),
        (4, 'Careful work and good advice for my curls.', None),
    ],
    'Trattoria Il Mattarello': [
        (5, 'Fresh pasta made in front of you. The ragù is outstanding.', 1),
        (5, 'We came for lunch and stayed for dessert. Warm service.', None),
        (4, 'Great food, a little loud at the weekend.', 3),
        (5, 'Tiramisu like at my grandmother\'s.', None),
        (5, 'Quick service even when it was full.', 5),
        (4, '', None),
    ],
    'Salon Salbei': [
        (3, 'Nice cut, but I waited 25 minutes after my appointment time.', None),
        (4, 'Calm place with good products.', 2),
        (3, 'Okay. Not bad, not special.', None),
        (3, 'The colour was fine, the blow-dry could have been better.', None),
        (4, 'Friendly stylist, fair price.', 4),
        (3, '', None),
        (2, 'Rushed at the end and I had to ask for a second look.', None),
        (3, 'Average visit. Clean and polite.', None),
    ],
    'Bowl & Soul': [
        (3, 'Tasty broth, but the portion was small for the price.', None),
        (3, 'Nice room. The noodles were a bit soft.', 0),
        (4, 'Good lunch menu and quick.', None),
        (3, 'Service was slow when it got busy.', None),
        (2, 'Soup arrived lukewarm.', None),
        (4, 'Friendly staff. I would come again.', 5),
        (3, '', None),
    ],
    'Barber & Schere': [
        (1, 'Waited 40 minutes with an appointment and nobody said anything.', None),
        (2, 'The cut was uneven and I had to fix it elsewhere.', None),
        (1, 'Rude when I asked for a small change.', None),
        (3, 'Fine for a quick trim, nothing more.', 3),
        (2, 'Dirty combs on the counter. Not coming back.', None),
        (1, '', None),
    ],
    'Coop Von Roll-Strasse': [
        (3, 'Good range, but only two checkouts open at noon.', None),
        (4, 'Fresh bread in the morning.', 1),
        (3, 'Normal supermarket. Parking is tight.', None),
        (3, '', None),
        (4, 'Staff helped me find what I needed.', None),
        (3, 'Prices are fair, queues are long after work.', None),
    ],
    'Coop Wilerweg': [
        (3, 'Small but has everything for a quick shop.', None),
        (3, 'Shelves were half empty in the evening.', None),
        (2, 'Self checkout was out of order again.', None),
        (4, 'Nice team at the counter.', 4),
        (3, '', None),
        (3, 'Average, as expected.', None),
    ],
    'Migros Sälipark': [
        (4, 'Large and well organised. Easy to find things.', 2),
        (3, 'Busy on Saturday, but staff stay friendly.', None),
        (3, 'Good selection, long queue at the bakery.', None),
        (4, '', None),
        (3, 'Okay. I come here mostly because of the parking.', None),
        (4, 'Fresh vegetables and quick self checkout.', 5),
        (3, 'Nothing special.', None),
    ],
    'Migros Hammer': [
        (1, 'Waited 20 minutes at the checkout and nobody opened another one.', None),
        (2, 'Expired yoghurt on the shelf. I told the staff, no reaction.', None),
        (2, 'Dirty floor near the entrance.', None),
        (1, '', None),
        (3, 'The bakery part is fine, the rest is below average.', 0),
    ],
    'Coop Restaurant Olten': [
        (3, 'Solid lunch for a fair price.', None),
        (4, 'Salad bar was fresh and the staff were kind.', 3),
        (3, 'Crowded at noon, but quick.', None),
        (2, 'Food was cold by the time I sat down.', None),
        (3, '', None),
        (3, 'Average cafeteria food.', None),
    ],
}


def call(method, path, body=None, token=None, extra=None):
    headers = {'Content-Type': 'application/json'}
    if token:
        headers['Authorization'] = 'Bearer ' + token
    headers.update(extra or {})
    data = json.dumps(body).encode() if body is not None else None
    request = urllib.request.Request(API + path, data, headers, method=method)
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            raw = response.read()
            return response.status, json.loads(raw) if raw else None
    except urllib.error.HTTPError as error:
        return error.code, None


def find(name):
    _, found = call('GET', '/companies?q=' + urllib.request.quote(name))
    for company in found or []:
        if company['name'] == name:
            return company['id']
    return None


tokens = []
for display_name, email in PEOPLE:
    status, tokens_json = call('POST', '/account/register', {
        'email': email, 'password': PASSWORD, 'displayName': display_name})
    if status == 409:
        status, tokens_json = call('POST', '/account/login',
                                   {'email': email, 'password': PASSWORD})
    token = tokens_json['token'] if tokens_json else None
    if token:
        call('PUT', '/account/preferences', {'showName': True}, token)
    tokens.append(token)
    print('account', display_name, status)

for name, category, street in NEW_PLACES:
    if find(name):
        continue
    status, created = call('POST', '/companies', {
        'name': name, 'category': category, 'street': street,
        'postalCode': '4600', 'city': 'Olten'})
    print('place', name, status)
    time.sleep(1.5)  # The map service allows one request per second.

for name, reviews in REVIEWS.items():
    company_id = find(name)
    if not company_id:
        print('missing place', name)
        continue
    for i, (stars, comment, who) in enumerate(reviews):
        token = tokens[who] if who is not None else None
        status, _ = call(
            'POST', f'/companies/{company_id}/feedbacks',
            {'stars': stars, 'comment': comment, 'showName': who is not None,
             'answers': []},
            token,
            {'Idempotency-Key': f'demo-{company_id[:8]}-{i:02d}',
             'X-Device-Id': f'demo-device-{name[:6]}-{i}'})
        if status not in (200, 201):
            print('review rejected', name, i, status)
    print('reviews', name, len(reviews))

print('''
Spread the dates (optional), with the Docker test database:
docker exec instantfeedback-test-db psql -U instant_feedback -d instant_feedback -c \\
  "UPDATE feedback SET created_at = now() - random() * interval '45 days' \\
   WHERE idempotency_key LIKE 'demo-%'"''')
