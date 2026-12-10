"""End-to-end check of approval, points and guest claims on a local backend.

Creates a throwaway account with fictional data.
"""
import json
import time
import urllib.error
import urllib.request

API = 'http://127.0.0.1:8080/api/v1'


def call(method, path, body=None, token=None, key=None):
    headers = {'Content-Type': 'application/json'}
    if token:
        headers['Authorization'] = 'Bearer ' + token
    if key:
        headers['Idempotency-Key'] = key
    data = None if body is None else json.dumps(body).encode()
    request = urllib.request.Request(API + path, data, headers, method=method)
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            text = response.read()
            return response.status, json.loads(text) if text else None
    except urllib.error.HTTPError as error:
        return error.code, None


stamp = str(int(time.time()))
_, companies = call('GET', '/companies?q=Test%20Company')
path = '/companies/' + companies[0]['id'] + '/feedbacks'

_, guest = call('POST', path, {'stars': 5}, key=stamp + 'g')
print('guest', guest['status'], guest['points'], '(expect APPROVED 5)')
_, again = call('POST', path, {'stars': 5}, key=stamp + 'g')
print('retry same token', again['claimToken'] == guest['claimToken'], '(expect True)')
_, junk = call('POST', path, {'stars': 1, 'comment': 'sdfghjkl'}, key=stamp + 'j')
print('random text', junk['status'], junk['points'], '(expect REJECTED 0)')

_, registered = call('POST', '/account/register', {
    'email': 'smoke' + stamp + '@example.test', 'displayName': 'Smoke Test', 'password': 'smoke-' + stamp})
token = registered['token']
for _ in range(2):
    status, _body = call('POST', '/account/claims', {'claimTokens': [guest['claimToken']]}, token)
print('after claim', status, call('GET', '/account/me', token=token)[1]['points'], '(expect 204 5)')
_, same = call('POST', path, {'stars': 4}, token, stamp + 's')
print('same place, same day', same['points'], '(expect 0)')
_, other = call('GET', '/companies?q=Coop%20Wilerweg')
_, second = call('POST', '/companies/' + other[0]['id'] + '/feedbacks', {'stars': 4}, token, stamp + 'o')
print('second place', second['points'], call('GET', '/account/me', token=token)[1]['points'], '(expect 10 15)')
