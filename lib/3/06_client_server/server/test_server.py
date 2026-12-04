import json
from pathlib import Path
import tempfile
import threading
import unittest
from urllib.error import HTTPError
from urllib.request import Request, urlopen

from server import create_server


class ServerTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.path = Path(self.temp.name) / "data.json"
        self.start_server()

    def start_server(self):
        self.server = create_server("127.0.0.1", 0, self.path)
        self.thread = threading.Thread(target=self.server.serve_forever, daemon=True)
        self.thread.start()
        self.url = f"http://127.0.0.1:{self.server.server_port}"

    def stop_server(self):
        self.server.shutdown()
        self.server.server_close()
        self.thread.join()

    def tearDown(self):
        self.stop_server()
        self.temp.cleanup()

    def request(self, method, path, body=None, token=None):
        headers = {}
        if token:
            headers["Authorization"] = f"Bearer {token}"
        data = None
        if body is not None:
            headers["Content-Type"] = "application/json"
            data = json.dumps(body, ensure_ascii=False).encode("utf-8")
        request = Request(self.url + path, data=data, headers=headers, method=method)
        try:
            with urlopen(request, timeout=5) as response:
                return response.status, json.load(response)
        except HTTPError as error:
            with error:
                return error.code, json.load(error)

    def test_registration_tasks_restart_manual_edit_and_logout(self):
        status, response = self.request("POST", "/api/register", {"username": "Анна", "password": "1234"})
        self.assertEqual(status, 201)
        token = response["token"]
        self.assertNotIn("password_hash", response["user"])
        status, response = self.request("POST", "/api/tasks", {"title": "Изучить JSON"}, token)
        self.assertEqual(status, 201)
        task_id = response["user"]["tasks"][0]["id"]
        status, response = self.request("PATCH", "/api/tasks/" + task_id, {"done": True}, token)
        self.assertEqual(status, 200)
        self.assertTrue(response["user"]["tasks"][0]["done"])

        # Редактирование файла вручную видно в следующем GET и после рестарта.
        data = json.loads(self.path.read_text(encoding="utf-8"))
        self.assertNotIn("1234", self.path.read_text(encoding="utf-8"))
        data["users"][0]["tasks"][0]["title"] = "Изменено вручную"
        self.path.write_text(json.dumps(data, ensure_ascii=False), encoding="utf-8")
        self.stop_server()
        self.start_server()
        status, response = self.request("GET", "/api/me", token=token)
        self.assertEqual(status, 200)
        self.assertEqual(response["user"]["tasks"][0]["title"], "Изменено вручную")
        status, response = self.request("DELETE", "/api/tasks/" + task_id, token=token)
        self.assertEqual(status, 200)
        self.assertEqual(response["user"]["tasks"], [])
        self.assertEqual(self.request("POST", "/api/logout", token=token)[0], 200)
        self.assertEqual(self.request("GET", "/api/me", token=token)[0], 401)
        self.assertEqual(self.request("POST", "/api/login", {"username": "Анна", "password": "1234"})[0], 200)

    def test_isolation_validation_and_corrupted_json(self):
        _, one = self.request("POST", "/api/register", {"username": "Первый", "password": "1234"})
        _, two = self.request("POST", "/api/register", {"username": "Второй", "password": "1234"})
        _, created = self.request("POST", "/api/tasks", {"title": "Личная задача"}, one["token"])
        task_id = created["user"]["tasks"][0]["id"]
        self.assertEqual(self.request("DELETE", "/api/tasks/" + task_id, token=two["token"])[0], 404)
        self.assertEqual(self.request("POST", "/api/login", {"username": "Первый", "password": "ошибка"})[0], 401)
        self.assertEqual(self.request("POST", "/api/register", {"username": "первый", "password": "1234"})[0], 409)
        self.assertEqual(self.request("PATCH", "/api/tasks/" + task_id, {"done": "true"}, one["token"])[0], 400)
        self.path.write_text("не JSON", encoding="utf-8")
        self.assertEqual(self.request("POST", "/api/tasks", {"title": "Не перезаписывать"}, one["token"])[0], 500)
        self.assertEqual(self.path.read_text(encoding="utf-8"), "не JSON")


if __name__ == "__main__":
    unittest.main()
