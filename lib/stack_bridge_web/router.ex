defmodule StackBridgeWeb.Router do
  use StackBridgeWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug StackBridgeWeb.ProfileSession
    plug :fetch_live_flash
    plug :put_root_layout, html: {StackBridgeWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", StackBridgeWeb do
    pipe_through :browser

    live "/", WorkspaceLive
  end

  # Other scopes may use custom stacks.
  # scope "/api", StackBridgeWeb do
  #   pipe_through :api
  # end
end
