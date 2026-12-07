defmodule StackBridgeWeb.ProfileSession do
  @moduledoc "Provides a signed, browser-specific identifier without storing profile data in cookies."
  import Plug.Conn
  def init(opts), do: opts

  def call(conn, _opts) do
    if get_session(conn, :profile_id) do
      conn
    else
      put_session(
        conn,
        :profile_id,
        Base.url_encode64(:crypto.strong_rand_bytes(24), padding: false)
      )
    end
  end
end
