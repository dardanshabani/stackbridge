defmodule StackBridge.PlannerTest do
  use ExUnit.Case, async: true
  alias StackBridge.{Catalog, Planner}

  test "prerequisites occur once and before their dependents" do
    plan = Planner.plan(%{Planner.new_profile() | "goal" => "liveview"})
    ids = Enum.map(plan, & &1.id)
    assert length(ids) == length(Enum.uniq(ids))
    positions = Map.new(Enum.with_index(ids))

    for step <- plan, dependency <- step.prerequisites do
      assert positions[dependency] < positions[step.id]
    end

    assert "92" in ids
    assert Catalog.find("92").source == "Starter graph"
    assert Catalog.find("ext-elixir").source == "StackBridge extension"
  end

  test "working skills are satisfied and exploring skills require less practice" do
    profile = Planner.new_profile()
    entry = %{"id" => "ext-elixir", "name" => "Elixir", "level" => 2, "years" => 1}
    refute Enum.any?(Planner.plan(%{profile | "skills" => [entry]}), &(&1.id == "ext-elixir"))
    plan = Planner.plan(%{profile | "skills" => [%{entry | "level" => 1}]})
    assert Enum.find(plan, &(&1.id == "ext-elixir")).hours == 2
  end

  test "completion requires evidence and the next step; replan preserves it across removal and restoration" do
    profile = Planner.new_profile()
    assert {:error, _} = Planner.complete(profile, "ext-phoenix", "I built a useful example")
    assert {:error, _} = Planner.complete(profile, "ext-functional", "short")

    assert {:ok, profile} =
             Planner.complete(profile, "ext-functional", "Verified transformations in IEx")

    assert Planner.progress(Planner.plan(profile)) > 0
    assert Planner.next(Planner.plan(profile)).id == "ext-elixir"
    {changed, summary} = Planner.replan(profile, %{"goal" => "liveview"})
    assert summary =~ "1 completed steps preserved"
    {removed, _} = Planner.replan(changed, %{"excluded" => ["ext-functional"]})
    refute Enum.any?(Planner.plan(removed), &(&1.id == "ext-functional"))
    {restored, _} = Planner.replan(removed, %{"excluded" => []})
    assert Enum.find(Planner.plan(restored), &(&1.id == "ext-functional")).done

    assert restored["completed"]["ext-functional"]["evidence"] ==
             "Verified transformations in IEx"
  end

  test "custom gaps are included and duplicate roots do not duplicate steps" do
    profile = %{
      Planner.new_profile()
      | "extra" => [
          %{"id" => "custom-a", "name" => "Observability"},
          %{"id" => "ext-phoenix", "name" => "Phoenix"}
        ]
    }

    plan = Planner.plan(profile)
    assert Enum.find(plan, &(&1.id == "custom-a")).source == "Custom skill"
    assert Enum.count(plan, &(&1.id == "ext-phoenix")) == 1
  end

  test "empty path is complete" do
    assert Planner.progress([]) == 100
    assert Planner.next([]) == nil
    assert Planner.remaining_hours([]) == 0
  end
end
