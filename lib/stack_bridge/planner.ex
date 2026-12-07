defmodule StackBridge.Planner do
  @moduledoc "Pure, deterministic prerequisite ordering and progress reconciliation."
  alias StackBridge.Catalog

  def new_profile do
    %{
      "name" => "Alex",
      "experience" => "Backend developer exploring a new stack",
      "goal" => "elixir",
      "weekly_hours" => 6,
      "skills" => [],
      "extra" => [],
      "excluded" => [],
      "completed" => %{},
      "revision" => 1
    }
  end

  def plan(profile) do
    index = Catalog.index()

    roots =
      Enum.uniq(Catalog.goal(profile["goal"]).skills ++ Enum.map(profile["extra"], & &1["id"]))

    custom =
      Map.new(profile["extra"], fn s ->
        {s["id"], %{id: s["id"], name: s["name"], prerequisites: [], source: "Custom skill"}}
      end)

    index = Map.merge(custom, index)

    {ids, _} =
      Enum.reduce(
        roots,
        {[], MapSet.new()},
        &visit(&1, &2, index, MapSet.new(profile["excluded"]))
      )

    known = Map.new(profile["skills"], &{&1["id"], &1["level"]})

    ids
    |> Enum.reject(&(Map.get(known, &1, 0) >= 2))
    |> Enum.map(fn id ->
      skill = Map.fetch!(index, id)
      {title, task, evidence, resource} = Catalog.exercise(id)
      done = Map.has_key?(profile["completed"], id)

      %{
        id: id,
        name: skill.name,
        source: skill.source,
        prerequisites: skill.prerequisites,
        level: Map.get(known, id, 0),
        title: title,
        task: task,
        evidence: evidence,
        resource: resource,
        done: done,
        hours: if(Map.get(known, id, 0) == 1, do: 2, else: 4)
      }
    end)
  end

  defp visit(id, {ordered, seen}, index, excluded) do
    cond do
      MapSet.member?(seen, id) or MapSet.member?(excluded, id) or not Map.has_key?(index, id) ->
        {ordered, seen}

      true ->
        seen = MapSet.put(seen, id)

        {ordered, seen} =
          Enum.reduce(index[id].prerequisites, {ordered, seen}, &visit(&1, &2, index, excluded))

        {ordered ++ [id], seen}
    end
  end

  def next(plan), do: Enum.find(plan, &(not &1.done))
  def progress([]), do: 100
  def progress(plan), do: round(Enum.count(plan, & &1.done) / length(plan) * 100)

  def remaining_hours(plan),
    do: plan |> Enum.reject(& &1.done) |> Enum.map(& &1.hours) |> Enum.sum()

  def weeks(plan, hours), do: max(1, ceil(remaining_hours(plan) / max(1, hours)))

  def replan(profile, attrs) do
    updated = profile |> Map.merge(attrs) |> Map.update!("revision", &(&1 + 1))
    old_ids = MapSet.new(plan(profile), & &1.id)
    new_plan = plan(updated)
    new_ids = MapSet.new(new_plan, & &1.id)
    kept = Enum.count(new_plan, & &1.done)

    summary =
      "Plan v#{updated["revision"]}: #{MapSet.size(MapSet.difference(new_ids, old_ids))} added, #{MapSet.size(MapSet.difference(old_ids, new_ids))} removed; #{kept} completed steps preserved."

    {updated, summary}
  end

  def complete(profile, id, evidence) do
    case next(plan(profile)) do
      %{id: ^id} ->
        if String.length(String.trim(evidence)) >= 10 do
          {:ok,
           put_in(profile, ["completed", id], %{
             "evidence" => String.slice(String.trim(evidence), 0, 600),
             "at" => DateTime.to_iso8601(DateTime.utc_now())
           })}
        else
          {:error, "Add at least 10 characters describing what you built or verified."}
        end

      _ ->
        {:error, "Complete the next available step first."}
    end
  end
end
