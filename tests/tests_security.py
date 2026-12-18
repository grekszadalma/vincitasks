import pytest

from app import create_app


@pytest.fixture
def client(tmp_path):
    app = create_app({
        "TESTING": True,
        "DATABASE": str(tmp_path / "test.sqlite"),
    })

    with app.test_client() as client:
        yield client


def test_search_sql_injection_returns_no_tasks(client):
    client.post("/tasks", json={"title": "Faire les courses"})

    response = client.get(
        "/tasks/search",
        query_string={"q": "' OR '1'='1"},
    )

    assert response.status_code == 200
    assert response.get_json() == []


def test_yaml_import_rejects_python_object(client):
    malicious_yaml = (
        "!!python/object/apply:os.system ['echo vulnerable']"
    )

    response = client.post(
        "/tasks/import",
        data=malicious_yaml,
        content_type="text/plain",
    )

    assert response.status_code == 400


def test_yaml_import_accepts_valid_yaml(client):
    response = client.post(
        "/tasks/import",
        data="- Première tâche\n- Deuxième tâche",
        content_type="text/plain",
    )

    assert response.status_code == 201
    assert response.get_json()["imported"] == 2


def test_development_server_is_not_debug_enabled():
    from wsgi import app

    assert app.debug is False


def test_development_server_does_not_listen_on_all_interfaces():
    from wsgi import app

    assert app.config["HOST"] == "127.0.0.1"
