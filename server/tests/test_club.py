import os
import secrets
import tempfile
import unittest
from unittest.mock import patch

from app import create_app
from app.models import ROLE_ADMIN, ROLE_LEADER, User, db


class ClubTests(unittest.TestCase):
    def setUp(self):
        logs = tempfile.TemporaryDirectory()
        self.addCleanup(logs.cleanup)
        env = patch.dict(os.environ, {"ALPHA_LOG_DIR": logs.name, "ALPHA_SEED": "0",
                                     "DATABASE_URL": "sqlite:///:memory:", "ALPHA_SECRET_KEY": secrets.token_hex()})
        env.start()
        self.addCleanup(env.stop)
        self.app = create_app()
        for handler in self.app.logger.handlers:
            self.addCleanup(handler.close)
        self.client = self.app.test_client()
        self.password = secrets.token_urlsafe(16)
        with self.app.app_context():
            for login, role in (("admin", ROLE_ADMIN), ("leader", ROLE_LEADER)):
                account = User(login=login, full_name=login.title(), role=role, is_approved=True)
                account.set_password(self.password)
                db.session.add(account)
            db.session.commit()
        self.headers = self.login("leader")

    def login(self, name):
        response = self.client.post("/api/auth/login", json={"login": name, "password": self.password})
        self.assertEqual(response.status_code, 200)
        return {"Authorization": "Bearer " + response.json["token"]}

    def post(self, path, **data):
        response = self.client.post("/api/" + path, headers=self.headers, json=data)
        self.assertIn(response.status_code, (200, 201), response.data)
        return response.json

    def peak(self):
        return self.post("peaks", name="Elbrus", height=5642, country="RU", region=" Кавказ ")

    def test_registration_approval(self):
        self.headers = self.login("admin")
        account = self.post("auth/register", login="guest", full_name="Guest", password=self.password)["user"]
        self.assertEqual(self.client.post("/api/auth/login", json={"login":"guest","password":self.password}).status_code, 403)
        self.assertEqual(self.client.get("/api/admin/requests", headers=self.headers).json[0]["id"], account["id"])
        self.post(f"admin/requests/{account['id']}/approve", role="climber")
        headers = self.login("guest")
        self.assertEqual(self.client.get("/api/auth/me", headers=headers).json["login"], "guest")
        self.assertEqual(self.client.post("/api/peaks", headers=headers, json={}).status_code, 403)

    def test_peak_catalog(self):
        peak = self.peak()
        self.assertEqual(peak["region"], "Кавказ")
        self.assertEqual(self.client.get("/api/peaks", query_string={"region":"Кавказ"}).json, [peak])
        self.assertEqual(self.client.get("/api/peaks?region=Other").json, [])
        response = self.client.put(f"/api/peaks/{peak['id']}", headers=self.headers,
                                   json={"name":"Elbrus", "height":5641, "country":"RU"})
        self.assertEqual((response.status_code, response.json["height"], response.json["region"]), (200, 5641, "Кавказ"))

    def test_club_membership(self):
        peak = self.peak()
        person = self.post("climbers", full_name="Test Climber", birth_year=2001)
        group = self.post("groups", name="North", peak_id=peak["id"], start_date="2020-06-01", end_date="2020-06-02")
        self.post(f"groups/{group['id']}/members", climber_id=person["id"])
        self.assertEqual(self.client.get("/api/groups").json[0]["members"][0]["id"], person["id"])
        self.assertEqual(self.client.get("/api/climbers").json[0]["ascents"], 1)
        self.assertEqual(self.client.put(f"/api/peaks/{peak['id']}", headers=self.headers, json={}).status_code, 409)

    def test_login_lockout(self):
        for _ in range(5):
            result = self.client.post("/api/auth/login", json={"login":"leader","password":"incorrect"})
            self.assertEqual(result.status_code, 401)
        self.assertEqual(self.client.post("/api/auth/login", json={"login":"leader","password":self.password}).status_code, 429)
