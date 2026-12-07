defmodule StackBridge.StoreTest do
  use ExUnit.Case, async: true
  alias StackBridge.{Planner, Store}

  @tag :tmp_dir
  test "durable updates, profile isolation, and restart", %{tmp_dir: dir} do
    path = Path.join(dir, "profiles.json")
    pid = start_supervised!({Store, path: path, name: nil})
    profile = %{Planner.new_profile() | "name" => "Test learner"}
    assert :ok = Store.put("one", profile, pid)
    assert :ok = Store.put("one", %{profile | "weekly_hours" => 9}, pid)
    assert Store.get("two", pid)["name"] == "Alex"
    stop_supervised(Store)
    restarted = start_supervised!({Store, path: path, name: nil})
    assert Store.get("one", restarted)["weekly_hours"] == 9
    assert Store.get("one", restarted)["name"] == "Test learner"
  end

  @tag :tmp_dir
  test "storage failure does not report a save or change in-memory data", %{tmp_dir: dir} do
    path = Path.join(dir, "blocked")
    File.write!(path, "not a directory")
    pid = start_supervised!({Store, path: Path.join(path, "profiles.json"), name: nil})

    assert {:error, :storage_unavailable} =
             Store.put("one", %{Planner.new_profile() | "name" => "Changed"}, pid)

    assert Store.get("one", pid)["name"] == "Alex"
  end
end
