defmodule StackBridge.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      StackBridgeWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:stack_bridge, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: StackBridge.PubSub},
      {StackBridge.Store,
       path: Application.get_env(:stack_bridge, :data_path, "data/profiles.json")},
      # Start a worker by calling: StackBridge.Worker.start_link(arg)
      # {StackBridge.Worker, arg},
      # Start to serve requests, typically the last entry
      StackBridgeWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: StackBridge.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    StackBridgeWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
