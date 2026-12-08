defmodule StackBridgeWeb.WorkspaceLiveTest do
  use StackBridgeWeb.ConnCase
  import Phoenix.LiveViewTest

  test "reset demo clears only this browser's saved profile", %{conn: conn} do
    other_id = "other-reset-test-#{System.unique_integer([:positive])}"
    other = %{StackBridge.Planner.new_profile() | "name" => "Other learner"}
    :ok = StackBridge.Store.put(other_id, other)
    conn = get(conn, "/")
    {:ok, view, _} = live(conn)

    view
    |> form("#complete-form", step: %{evidence: "Verified list transformation output"})
    |> render_submit()

    view |> element("nav button[phx-value-tab=profile]") |> render_click()
    view |> form("#skill-form", skill: %{id: "7", level: "2", years: "3"}) |> render_submit()
    view |> element("#reset-demo") |> render_click()
    assert has_element?(view, "#step-ext-functional.current")
    refute has_element?(view, "#step-ext-functional.done")
    assert StackBridge.Store.get(other_id) == other
    {:ok, reloaded, _} = live(recycle(conn), "/")
    assert has_element?(reloaded, "#step-ext-functional.current")
  end

  test "edit goal opens the profile and focuses the goal selector, including repeated clicks", %{
    conn: conn
  } do
    {:ok, view, _} = live(conn, "/")
    refute has_element?(view, "#profile-form")
    view |> element("#edit-goal") |> render_click()
    assert has_element?(view, "#profile-form #goal")
    assert_push_event(view, "focus-goal", %{})
    view |> element("#edit-goal") |> render_click()
    assert_push_event(view, "focus-goal", %{})
  end

  test "profile, skill gaps, completion, goal change, and reload", %{conn: conn} do
    {:ok, view, _} = live(conn, "/")
    view |> element("nav button[phx-value-tab=profile]") |> render_click()

    view
    |> form("#profile-form",
      profile: %{
        name: "Test learner",
        experience: "Backend experience",
        goal: "elixir",
        weekly_hours: "5"
      }
    )
    |> render_submit()

    assert render(view) =~ "Profile saved"
    view |> form("#skill-form", skill: %{id: "7", level: "2", years: "3"}) |> render_submit()
    assert render(view) =~ "JavaScript"
    view |> element("button[phx-value-tab=path]") |> render_click()

    view
    |> form("#complete-form", step: %{evidence: "I tested immutable list transformations"})
    |> render_submit()

    assert render(view) =~ "Step completed"
    assert has_element?(view, "#step-ext-functional.done")
    view |> element("nav button[phx-value-tab=profile]") |> render_click()

    view
    |> form("#profile-form",
      profile: %{
        name: "Test learner",
        experience: "Backend experience",
        goal: "liveview",
        weekly_hours: "5"
      }
    )
    |> render_submit()

    assert render(view) =~ "1 completed steps preserved"
    view |> element("button[phx-value-tab=gaps]") |> render_click()
    view |> form("#gap-form", gap: %{id: "", custom: "Telemetry practice"}) |> render_submit()
    assert render(view) =~ "Telemetry practice"
    custom_html = view |> element(".gap-row", "Telemetry practice") |> render()
    [_, custom_id] = Regex.run(~r/phx-value-id="(custom-[^"]+)"/, custom_html)
    view |> element("button[phx-value-id='#{custom_id}']") |> render_click()
    refute has_element?(view, ".gap-row", "Telemetry practice")
    view |> element("button[phx-click=restore_gaps]") |> render_click()
    assert has_element?(view, ".gap-row", "Telemetry practice")
    view |> element("button[phx-click=exclude_gap][phx-value-id=ext-ecto]") |> render_click()
    assert render(view) =~ "1 skills excluded"
    view |> element("button[phx-click=restore_gaps]") |> render_click()
    assert render(view) =~ "Prerequisites restored"
  end

  test "coach failure leaves plan usable and completion persists on reconnect", %{conn: conn} do
    conn = get(conn, "/")
    {:ok, view, _} = live(conn)

    view
    |> form("#coach-form", coach: %{message: "Help me practice", mode: "failure"})
    |> render_submit()

    assert render_async(view) =~ "Simulated provider failure"
    assert has_element?(view, "#complete-form")

    view
    |> form("#complete-form", step: %{evidence: "Built and checked a runnable example"})
    |> render_submit()

    {:ok, reloaded, _} = live(recycle(conn), "/")
    assert has_element?(reloaded, "#step-ext-functional.done")
  end

  test "invalid profile cannot replace saved state", %{conn: conn} do
    {:ok, view, _} = live(conn, "/")
    view |> element("nav button[phx-value-tab=profile]") |> render_click()

    view
    |> form("#profile-form",
      profile: %{name: "", experience: "", goal: "elixir", weekly_hours: "0"}
    )
    |> render_submit()

    assert render(view) =~ "Enter a name"
    assert render(view) =~ "Alex"
  end
end
