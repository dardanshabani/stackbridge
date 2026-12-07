defmodule StackBridgeWeb.PageController do
  use StackBridgeWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
