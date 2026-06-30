import json
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
TEST_SAVE_PATH = PROJECT_ROOT / "godot-prototype" / "tests" / "sample_save.json"


def validate_save_state(state: dict) -> None:
    assert isinstance(state, dict), "Save state must be a dictionary"
    assert "tile_grid" in state, "Save state missing tile_grid"
    assert isinstance(state["tile_grid"], list), "tile_grid must be a list of rows"
    assert len(state["tile_grid"]) > 0, "tile_grid must not be empty"
    for row in state["tile_grid"]:
        assert isinstance(row, list), "Each tile_grid row must be a list"
        assert all(cell in (0, 1) for cell in row), "Tiles must be 0 or 1"

    assert "player_position" in state, "Save state missing player_position"
    assert isinstance(state["player_position"], list), "player_position must be a list"
    assert len(state["player_position"]) == 2, "player_position must have two values"
    assert all(isinstance(v, (int, float)) for v in state["player_position"]), "player_position values must be numeric"

    assert "monsters" in state, "Save state missing monsters"
    assert isinstance(state["monsters"], list), "monsters must be a list"
    for monster in state["monsters"]:
        assert isinstance(monster, dict), "Each monster entry must be a dictionary"
        for key in ("id", "name", "hp", "atk", "def", "spd", "position"):
            assert key in monster, f"Monster entry missing {key}"
        assert isinstance(monster["position"], list), "Monster position must be a list"
        assert len(monster["position"]) == 2, "Monster position must have two values"
        assert all(isinstance(v, (int, float)) for v in monster["position"]), "Monster position values must be numeric"


def test_sample_save_format():
    state = {
        "tile_grid": [[1, 1, 1], [1, 0, 1], [1, 1, 1]],
        "player_position": [32, 48],
        "monsters": [
            {"id": "m001", "name": "Bramblepup", "hp": 40, "atk": 12, "def": 10, "spd": 8, "position": [48, 48]},
            {"id": "m002", "name": "Cinderwisp", "hp": 30, "atk": 16, "def": 8, "spd": 12, "position": [80, 48]},
        ],
    }
    validate_save_state(state)


def test_save_file_roundtrip(tmp_path):
    output_path = tmp_path / "roundtrip_save.json"
    state = {
        "tile_grid": [[1, 1, 1], [1, 0, 1], [1, 1, 1]],
        "player_position": [100.0, 128.0],
        "monsters": [
            {"id": "m001", "name": "Bramblepup", "hp": 40, "atk": 12, "def": 10, "spd": 8, "position": [48.0, 48.0]},
        ],
    }
    output_path.write_text(json.dumps(state))
    loaded = json.loads(output_path.read_text())
    validate_save_state(loaded)
