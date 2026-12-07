defmodule StackBridge.Store do
  @moduledoc "Single-node durable profile store. Writes are serialized and atomically replaced."
  use GenServer
  alias StackBridge.Planner

  def start_link(opts),
    do: GenServer.start_link(__MODULE__, opts, name: Keyword.get(opts, :name, __MODULE__))

  def get(id, server \\ __MODULE__), do: GenServer.call(server, {:get, id})
  def put(id, profile, server \\ __MODULE__), do: GenServer.call(server, {:put, id, profile})

  @impl true
  def init(opts) do
    path = Keyword.fetch!(opts, :path)

    case File.read(path) do
      {:ok, json} ->
        case Jason.decode(json) do
          {:ok, profiles} when is_map(profiles) -> {:ok, %{path: path, profiles: profiles}}
          _ -> {:stop, :invalid_profile_file}
        end

      {:error, :enoent} ->
        {:ok, %{path: path, profiles: %{}}}

      {:error, reason} ->
        {:stop, reason}
    end
  end

  @impl true
  def handle_call({:get, id}, _from, state),
    do: {:reply, Map.get(state.profiles, id, Planner.new_profile()), state}

  def handle_call({:put, id, profile}, _from, state) do
    profiles = Map.put(state.profiles, id, profile)

    result =
      with :ok <- File.mkdir_p(Path.dirname(state.path)),
           :ok <- File.write(state.path <> ".tmp", Jason.encode!(profiles)),
           :ok <- File.rename(state.path <> ".tmp", state.path),
           do: :ok

    case result do
      :ok -> {:reply, :ok, %{state | profiles: profiles}}
      {:error, _} -> {:reply, {:error, :storage_unavailable}, state}
    end
  end
end
