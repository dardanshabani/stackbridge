# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :stack_bridge,
  generators: [timestamp_type: :utc_datetime]

# Configure the endpoint
config :stack_bridge, StackBridgeWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: StackBridgeWeb.ErrorHTML, json: StackBridgeWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: StackBridge.PubSub,
  live_view: [signing_salt: "IP86+HdU"]

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason
config :phoenix, :filter_parameters, ["name", "experience", "evidence", "message", "api_key"]
config :phoenix_live_view, :colocated_js, disable_symlink_warning: true

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
