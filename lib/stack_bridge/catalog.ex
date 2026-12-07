defmodule StackBridge.Catalog do
  @moduledoc "Unmodified Proxify taxonomy plus explicitly marked learning prerequisites."
  @external_resource Path.expand("../../skills.json", __DIR__)
  @starter @external_resource |> File.read!() |> Jason.decode!()
  @extensions [
    {"ext-functional", "Functional programming", nil, []},
    {"ext-elixir", "Elixir", "ext-functional", []},
    {"ext-otp", "OTP & supervision", "ext-elixir", []},
    {"ext-exunit", "ExUnit testing", "ext-elixir", []},
    {"ext-phoenix", "Phoenix", "ext-elixir", ["ext-exunit"]},
    {"ext-liveview", "Phoenix LiveView", "ext-phoenix", ["ext-otp"]},
    {"ext-ecto", "Ecto & persistence", "ext-elixir", ["92"]},
    {"ext-release", "Elixir releases", "ext-otp", ["ext-exunit"]}
  ]

  def all do
    starter =
      Enum.map(@starter, fn s ->
        %{
          id: to_string(s["id"]),
          name: s["name"],
          prerequisites: if(s["parent_id"], do: [to_string(s["parent_id"])], else: []),
          source: "Starter graph"
        }
      end)

    extensions =
      Enum.map(@extensions, fn {id, name, parent, deps} ->
        %{
          id: id,
          name: name,
          prerequisites: Enum.reject([parent | deps], &is_nil/1),
          source: "StackBridge extension"
        }
      end)

    Enum.sort_by(starter ++ extensions, &String.downcase(&1.name))
  end

  def index, do: Map.new(all(), &{&1.id, &1})
  def find(id), do: Map.get(index(), id)

  def goals do
    [
      %{
        id: "elixir",
        name: "Build my first Elixir application",
        kind: "New stack",
        skills: ["ext-phoenix", "ext-otp", "ext-exunit", "233"]
      },
      %{
        id: "liveview",
        name: "Ship a real-time LiveView dashboard",
        kind: "Project",
        skills: ["ext-liveview", "ext-ecto", "ext-release"]
      },
      %{
        id: "backend",
        name: "Become an Elixir backend developer",
        kind: "Role",
        skills: ["ext-phoenix", "ext-ecto", "ext-release", "233"]
      }
    ]
  end

  def goal(id), do: Enum.find(goals(), &(&1.id == id)) || hd(goals())

  def exercise("ext-functional"),
    do:
      {"Think in transformations",
       "Transform a list of tasks using Enum.map/2 and Enum.filter/2 without mutating state.",
       "Explain immutability and show the input and output in IEx.",
       "https://elixir-lang.org/get-started/introduction.html"}

  def exercise("ext-elixir"),
    do:
      {"Model a learning step",
       "Write a module using pattern matching, pipelines, and tagged tuples to validate a learning step.",
       "Show both {:ok, step} and {:error, reason} cases with tests.",
       "https://hexdocs.pm/elixir/introduction.html"}

  def exercise("ext-otp"),
    do:
      {"Let it recover",
       "Build a supervised GenServer counter. Stop the worker and observe its supervisor restart it.",
       "Demonstrate a worker crash and recovery without restarting the application.",
       "https://hexdocs.pm/elixir/supervisor-and-application.html"}

  def exercise("ext-exunit"),
    do:
      {"Test the boundaries",
       "Write ExUnit cases for valid input, invalid input, and a failing dependency.",
       "Run mix test and explain what each assertion protects.",
       "https://hexdocs.pm/ex_unit/ExUnit.html"}

  def exercise("ext-phoenix"),
    do:
      {"Serve something useful",
       "Create a Phoenix route that accepts a goal and returns a validated learning plan.",
       "Show a successful request and a rejected invalid request.",
       "https://hexdocs.pm/phoenix/overview.html"}

  def exercise("ext-liveview"),
    do:
      {"Make progress live",
       "Build a LiveView that completes a task and updates progress without a page refresh.",
       "Show the event handler and a passing LiveView interaction test.",
       "https://hexdocs.pm/phoenix_live_view/Phoenix.LiveView.html"}

  def exercise("ext-ecto"),
    do:
      {"Persist a profile",
       "Model a profile with an Ecto changeset and reject invalid proficiency levels.",
       "Save a profile, reload it, and demonstrate validation errors.",
       "https://hexdocs.pm/ecto/getting-started.html"}

  def exercise("ext-release"),
    do:
      {"Ship a release", "Build an Elixir release and configure its port and secrets at runtime.",
       "Start the release and explain which settings belong outside source control.",
       "https://hexdocs.pm/phoenix/releases.html"}

  def exercise(id) do
    name =
      case find(id) do
        nil -> "your custom skill"
        skill -> skill.name
      end

    {"Practice #{name}", "Build a small, runnable example using #{name} in your target project.",
     "Show the example, one test or verification, and explain one trade-off.", nil}
  end
end
