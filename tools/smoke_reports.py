"""Smoke test: my feedback list, eye per feedback, reports. Local test database only.

Usage: python tools/smoke_reports.py [base_url]
"""
import json
import sys
import urllib.error
import urllib.request
import uuid

BASE = (sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8081") + "/api/v1"


def call(method, path, body=None, token=None, headers=None):
    request = urllib.request.Request(
        BASE + path,
        method=method,
        data=json.dumps(body).encode() if body is not None else None,
        headers={
            **({"Content-Type": "application/json"} if body is not None else {}),
            **({"Authorization": f"Bearer {token}"} if token else {}),
            **(headers or {}),
        },
    )
    try:
        with urllib.request.urlopen(request) as response:
            text = response.read().decode()
            return response.status, json.loads(text) if text else None
    except urllib.error.HTTPError as error:
        return error.code, None


def check(label, actual, expected):
    print(("ok   " if actual == expected else "FAIL ") + f"{label}: {actual!r}")
    if actual != expected:
        raise SystemExit(1)


def register(name):
    email = f"{name}-{uuid.uuid4().hex[:8]}@example.test"
    status, tokens = call("POST", "/account/register",
                          {"email": email, "password": "local-report-test-1", "displayName": name})
    check(f"register {name}", status, 201 if status == 201 else 200)
    return tokens["token"]


_, companies = call("GET", "/companies")
company = companies[0]["id"]

author = register("Author")
status, sent = call("POST", f"/companies/{company}/feedbacks",
                    {"stars": 2, "comment": f"Slow service today {uuid.uuid4().hex[:6]}", "showName": True},
                    author, {"Idempotency-Key": str(uuid.uuid4())})
check("send feedback", status, 201)
check("approved", sent["status"], "APPROVED")
fid = sent["id"]

_, mine = call("GET", "/account/feedbacks", token=author)
check("my list has it", [m["id"] for m in mine if m["id"] == fid], [fid])
check("name shown", next(m for m in mine if m["id"] == fid)["showName"], True)

status, changed = call("PUT", f"/account/feedbacks/{fid}/visibility", {"showName": False}, author)
check("hide name", (status, changed["showName"]), (200, False))
_, public = call("GET", f"/companies/{company}/feedbacks")
check("public name hidden", next(p for p in public if p["id"] == fid)["authorName"], None)

other = register("Other")
check("someone else cannot change it",
      call("PUT", f"/account/feedbacks/{fid}/visibility", {"showName": True}, other)[0], 404)
check("list needs login", call("GET", "/account/feedbacks")[0], 401)

check("own feedback cannot be reported",
      call("POST", f"/feedbacks/{fid}/reports", {"reason": "SPAM"}, author)[0], 422)
check("guest needs device id", call("POST", f"/feedbacks/{fid}/reports", {"reason": "SPAM"})[0], 400)
check("bad reason", call("POST", f"/feedbacks/{fid}/reports", {"reason": "NOPE"}, other)[0], 400)

check("report 1", call("POST", f"/feedbacks/{fid}/reports", {"reason": "SPAM"}, other)[0], 204)
check("same reporter again", call("POST", f"/feedbacks/{fid}/reports", {"reason": "SPAM"}, other)[0], 204)
check("report 2 (guest device)",
      call("POST", f"/feedbacks/{fid}/reports", {"reason": "OFFENSIVE"}, None, {"X-Device-Id": "device-a"})[0], 204)
_, public = call("GET", f"/companies/{company}/feedbacks")
check("still public after 2 different reporters", fid in [p["id"] for p in public], True)
check("report 3", call("POST", f"/feedbacks/{fid}/reports", {"reason": "OTHER"}, register("Third"))[0], 204)
_, public = call("GET", f"/companies/{company}/feedbacks")
check("hidden after 3 reporters", fid in [p["id"] for p in public], False)
_, mine = call("GET", "/account/feedbacks", token=author)
check("author sees UNDER_REVIEW", next(m for m in mine if m["id"] == fid)["status"], "UNDER_REVIEW")
check("no longer reportable", call("POST", f"/feedbacks/{fid}/reports", {"reason": "SPAM"}, register("Late"))[0], 404)
print("all passed")
