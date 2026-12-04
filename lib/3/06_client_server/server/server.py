"""Учебный HTTP API. Только стандартная библиотека Python; данные в JSON."""

import argparse
import hashlib
import hmac
import json
import os
from pathlib import Path
import secrets
import sys
import tempfile
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit
from uuid import uuid4

DATA_FILE = Path(__file__).with_name("data.json")
MAX_BODY = 64 * 1024
ITERATIONS = 200_000


def console(message):
    # В некоторых терминалах Windows кодировка вывода не поддерживает кириллицу.
    encoding = sys.stdout.encoding or "utf-8"
    safe_message = str(message).encode(encoding, errors="backslashreplace").decode(encoding)
    print(safe_message, flush=True)


class ApiError(Exception):
    def __init__(self, status, message):
        super().__init__(message)
        self.status = status
        self.message = message


class JsonStore:
    """Каждый запрос заново читает файл, поэтому ручные изменения видны сразу."""

    def __init__(self, path):
        self.path = Path(path)
        self.lock = threading.RLock()

    def read(self):
        if not self.path.exists():
            return {"users": [], "sessions": []}
        with self.path.open("r", encoding="utf-8") as file:
            data = json.load(file)
        if not isinstance(data, dict) or not isinstance(data.get("users"), list) or not isinstance(data.get("sessions"), list):
            raise ValueError("В файле нужны списки users и sessions")
        return data

    def write(self, data):
        # Сначала записываем соседний временный файл, затем заменяем оригинал.
        self.path.parent.mkdir(parents=True, exist_ok=True)
        temporary = None
        try:
            with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=self.path.parent, delete=False) as file:
                temporary = file.name
                json.dump(data, file, ensure_ascii=False, indent=2)
                file.write("\n")
            os.replace(temporary, self.path)
        finally:
            if temporary and os.path.exists(temporary):
                os.unlink(temporary)


def password_hash(password, salt):
    return hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), bytes.fromhex(salt), ITERATIONS).hex()


def public_user(user):
    # Хэш пароля и соль никогда не отправляются в приложение.
    return {"id": user["id"], "username": user["username"], "tasks": user["tasks"]}


def credentials(body):
    username, password = body.get("username"), body.get("password")
    if not isinstance(username, str) or not 1 <= len(username.strip()) <= 40:
        raise ApiError(400, "Имя пользователя должно содержать от 1 до 40 символов")
    if not isinstance(password, str) or not 4 <= len(password) <= 128:
        raise ApiError(400, "Пароль должен содержать от 4 до 128 символов")
    return username.strip(), password


class Handler(BaseHTTPRequestHandler):
    def send_json(self, status, data):
        body = json.dumps(data, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        # Учебный CORS для браузерного Flutter-клиента.
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, PATCH, DELETE, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, Authorization")
        self.end_headers()
        self.wfile.write(body)

    def read_json(self):
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if not 0 < length <= MAX_BODY:
                raise ValueError()
            body = json.loads(self.rfile.read(length).decode("utf-8"))
            if not isinstance(body, dict):
                raise ValueError()
            return body
        except (ValueError, UnicodeDecodeError):
            raise ApiError(400, "Ожидается корректный JSON-объект") from None

    def current_user(self, data):
        header = self.headers.get("Authorization", "")
        token = header.removeprefix("Bearer ") if header.startswith("Bearer ") else ""
        token_hash = hashlib.sha256(token.encode("utf-8")).hexdigest() if token else ""
        session = next((s for s in data["sessions"] if s["token_hash"] == token_hash), None)
        user = next((u for u in data["users"] if session and u["id"] == session["user_id"]), None)
        if user is None:
            raise ApiError(401, "Войдите в аккаунт заново")
        return user, token_hash

    def route(self):
        path = urlsplit(self.path).path
        method = self.command
        store = self.server.store
        # Блокировка защищает последовательность чтение → изменение → запись.
        with store.lock:
            data = store.read()
            if method == "POST" and path in ("/api/register", "/api/login"):
                username, password = credentials(self.read_json())
                user = next((u for u in data["users"] if u["username"].casefold() == username.casefold()), None)
                if path == "/api/register":
                    if user:
                        raise ApiError(409, "Такое имя пользователя уже занято")
                    salt = secrets.token_hex(16)
                    user = {"id": uuid4().hex, "username": username, "salt": salt,
                            "password_hash": password_hash(password, salt), "tasks": []}
                    data["users"].append(user)
                elif not user or not hmac.compare_digest(user["password_hash"], password_hash(password, user["salt"])):
                    raise ApiError(401, "Неверное имя пользователя или пароль")
                token = secrets.token_urlsafe(32)
                data["sessions"].append({"token_hash": hashlib.sha256(token.encode("utf-8")).hexdigest(), "user_id": user["id"]})
                store.write(data)
                return (201 if path == "/api/register" else 200), {"token": token, "user": public_user(user)}

            user, token_hash = self.current_user(data)
            if method == "GET" and path == "/api/me":
                return 200, {"user": public_user(user)}
            if method == "POST" and path == "/api/logout":
                data["sessions"] = [s for s in data["sessions"] if s["token_hash"] != token_hash]
                store.write(data)
                return 200, {"message": "Выход выполнен"}
            if method == "POST" and path == "/api/tasks":
                title = self.read_json().get("title")
                if not isinstance(title, str) or not 1 <= len(title.strip()) <= 200:
                    raise ApiError(400, "Название задачи должно содержать от 1 до 200 символов")
                user["tasks"].append({"id": uuid4().hex, "title": title.strip(), "done": False})
                store.write(data)
                return 201, {"user": public_user(user)}
            if path.startswith("/api/tasks/") and method in ("PATCH", "DELETE"):
                task_id = path.removeprefix("/api/tasks/")
                task = next((t for t in user["tasks"] if t["id"] == task_id), None)
                if task is None:
                    raise ApiError(404, "Задача не найдена")
                if method == "PATCH":
                    done = self.read_json().get("done")
                    if not isinstance(done, bool):
                        raise ApiError(400, "Поле done должно быть true или false")
                    task["done"] = done
                else:
                    user["tasks"].remove(task)
                store.write(data)
                return 200, {"user": public_user(user)}
            raise ApiError(404, "Адрес не найден")

    def handle_api(self):
        try:
            status, result = self.route()
            self.send_json(status, result)
        except ApiError as error:
            self.send_json(error.status, {"error": error.message})
        except (OSError, ValueError, KeyError, TypeError, AttributeError) as error:
            console(f"Ошибка чтения или записи JSON: {error}")
            self.send_json(500, {"error": "Ошибка данных сервера. Проверьте JSON-файл и журнал сервера."})

    def do_OPTIONS(self):
        self.send_json(200, {})

    do_GET = handle_api
    do_POST = handle_api
    do_PATCH = handle_api
    do_DELETE = handle_api


def create_server(host="127.0.0.1", port=8000, data_file=DATA_FILE):
    server = ThreadingHTTPServer((host, port), Handler)
    server.store = JsonStore(data_file)
    return server


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Учебный сервер задач")
    parser.add_argument("--host", default="127.0.0.1", help="Адрес прослушивания (по умолчанию 127.0.0.1)")
    parser.add_argument("--port", type=int, default=8000)
    args = parser.parse_args()
    server = create_server(args.host, args.port)
    console(f"Сервер: http://{args.host}:{args.port}; файл: {DATA_FILE}")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        console("\nСервер остановлен.")
    finally:
        server.server_close()
