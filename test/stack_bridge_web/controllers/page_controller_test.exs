defmodule StackBridgeWeb.PageControllerTest do
  use StackBridgeWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Your next chapter starts here."
  end
end
