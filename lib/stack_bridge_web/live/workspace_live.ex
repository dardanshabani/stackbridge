defmodule StackBridgeWeb.WorkspaceLive do
  use StackBridgeWeb, :live_view
  alias StackBridge.{Catalog, Coach, Planner, Store}

  @impl true
  def mount(_params, session, socket) do
    id = session["profile_id"]
    profile = Store.get(id)

    {:ok,
     socket
     |> assign(
       profile_id: id,
       tab: "path",
       catalog: Catalog.all(),
       goals: Catalog.goals(),
       notice: nil,
       error: nil,
       coach: nil,
       coaching: false,
       api_ready: Coach.configured?(),
       page_title: "Your next chapter"
     )
     |> load(profile)}
  end

  defp load(socket, profile) do
    plan = Planner.plan(profile)

    assign(socket,
      profile: profile,
      plan: plan,
      next: Planner.next(plan),
      progress: Planner.progress(plan),
      remaining: Planner.remaining_hours(plan),
      weeks: Planner.weeks(plan, profile["weekly_hours"]),
      goal: Catalog.goal(profile["goal"])
    )
  end

  defp save(socket, profile, notice) do
    case Store.put(socket.assigns.profile_id, profile) do
      :ok ->
        socket |> load(profile) |> assign(notice: notice, error: nil, coach: nil)

      {:error, _} ->
        assign(socket,
          error: "Could not save changes. Check that the local data folder is writable."
        )
    end
  end

  @impl true
  def handle_event("reset_demo", _params, socket) do
    saved =
      save(
        socket,
        Planner.new_profile(),
        "Demo profile reset. Skills, additions, exclusions, and completion evidence are cleared."
      )

    {:noreply, assign(saved, tab: "path")}
  end

  def handle_event("edit_goal", _params, socket) do
    {:noreply, socket |> assign(tab: "profile", error: nil) |> push_event("focus-goal", %{})}
  end

  def handle_event("tab", %{"tab" => tab}, socket) when tab in ["path", "profile", "gaps"],
    do: {:noreply, assign(socket, tab: tab, error: nil)}

  def handle_event("save_profile", %{"profile" => attrs}, socket) do
    name = String.trim(attrs["name"] || "")
    experience = String.trim(attrs["experience"] || "")

    with true <- String.length(name) in 1..60,
         true <- String.length(experience) <= 500,
         {hours, ""} when hours in 1..40 <- Integer.parse(attrs["weekly_hours"] || ""),
         true <- Enum.any?(Catalog.goals(), &(&1.id == attrs["goal"])) do
      {profile, summary} =
        Planner.replan(socket.assigns.profile, %{
          "name" => name,
          "experience" => experience,
          "weekly_hours" => hours,
          "goal" => attrs["goal"]
        })

      {:noreply, save(socket, profile, "Profile saved. " <> summary)}
    else
      _ ->
        {:noreply,
         assign(socket,
           error:
             "Enter a name (1–60 characters), experience (up to 500), and 1–40 hours per week."
         )}
    end
  end

  def handle_event("add_skill", %{"skill" => attrs}, socket) do
    with skill when not is_nil(skill) <- Catalog.find(attrs["id"]),
         {level, ""} when level in 0..3 <- Integer.parse(attrs["level"] || ""),
         {years, ""} when years in 0..50 <- Integer.parse(attrs["years"] || "") do
      entry = %{"id" => skill.id, "name" => skill.name, "level" => level, "years" => years}
      skills = [entry | Enum.reject(socket.assigns.profile["skills"], &(&1["id"] == skill.id))]
      {profile, summary} = Planner.replan(socket.assigns.profile, %{"skills" => skills})
      {:noreply, save(socket, profile, "Skill saved. " <> summary)}
    else
      _ ->
        {:noreply,
         assign(socket,
           error: "Choose a catalog skill, a valid level, and 0–50 years of experience."
         )}
    end
  end

  def handle_event("remove_skill", %{"id" => id}, socket) do
    {profile, summary} =
      Planner.replan(socket.assigns.profile, %{
        "skills" => Enum.reject(socket.assigns.profile["skills"], &(&1["id"] == id))
      })

    {:noreply, save(socket, profile, summary)}
  end

  def handle_event("add_gap", %{"gap" => attrs}, socket) do
    name = String.trim(attrs["custom"] || "")
    skill = Catalog.find(attrs["id"])

    cond do
      name != "" and String.length(name) <= 80 ->
        id =
          "custom-" <>
            Base.url_encode64(:crypto.hash(:sha256, String.downcase(name)), padding: false)

        add_extra(socket, %{"id" => id, "name" => name})

      skill != nil ->
        add_extra(socket, %{"id" => skill.id, "name" => skill.name})

      true ->
        {:noreply,
         assign(socket, error: "Choose a skill or enter a custom skill of up to 80 characters.")}
    end
  end

  def handle_event("exclude_gap", %{"id" => id}, socket) do
    profile = socket.assigns.profile

    if Enum.any?(socket.assigns.plan, &(&1.id == id)) do
      {profile, summary} =
        Planner.replan(profile, %{
          "excluded" => Enum.uniq([id | profile["excluded"]])
        })

      {:noreply, save(socket, profile, "Skill excluded by you. " <> summary)}
    else
      {:noreply, socket}
    end
  end

  def handle_event("restore_gaps", _, socket) do
    {profile, summary} = Planner.replan(socket.assigns.profile, %{"excluded" => []})
    {:noreply, save(socket, profile, "Prerequisites restored. " <> summary)}
  end

  def handle_event("complete", %{"step" => %{"id" => id, "evidence" => evidence}}, socket) do
    case Planner.complete(socket.assigns.profile, id, evidence) do
      {:ok, profile} ->
        {:noreply, save(socket, profile, "Step completed. Your next step is ready.")}

      {:error, error} ->
        {:noreply, assign(socket, error: error)}
    end
  end

  def handle_event("coach", %{"coach" => attrs}, socket) do
    if socket.assigns.coaching do
      {:noreply, socket}
    else
      profile = socket.assigns.profile
      request = String.slice(attrs["message"] || "", 0, 1500)
      mode = attrs["mode"] || "offline"

      {:noreply,
       socket
       |> assign(coaching: true, coach: nil, error: nil, coach_profile: profile)
       |> start_async(:coach, fn -> Coach.advise(profile, request, mode) end)}
    end
  end

  def handle_event("apply_coach", _, socket) do
    case socket.assigns.coach do
      %{mode: :live, ids: ids} when ids != [] ->
        suggestion = socket.assigns.coach

        case Coach.apply_suggestion(socket.assigns.profile, ids) do
          {:unchanged, message} ->
            {:noreply,
             assign(socket,
               coach: suggestion |> Map.put(:ids, []) |> Map.put(:application_message, message)
             )}

          {:ok, profile, message} ->
            saved = save(socket, profile, message)

            if saved.assigns.error do
              {:noreply, saved}
            else
              {:noreply,
               assign(saved,
                 coach: suggestion |> Map.put(:ids, []) |> Map.put(:application_message, message)
               )}
            end
        end

      _ ->
        {:noreply, socket}
    end
  end

  @impl true
  def handle_async(:coach, {:ok, suggestion}, socket) do
    if socket.assigns.coach_profile == socket.assigns.profile do
      {:noreply, assign(socket, coaching: false, coach: suggestion)}
    else
      {:noreply,
       assign(socket,
         coaching: false,
         coach: nil,
         notice:
           "Your profile changed while the coach was thinking. Ask again for advice on the current path."
       )}
    end
  end

  def handle_async(:coach, {:exit, _}, socket),
    do:
      {:noreply,
       assign(socket, coaching: false, coach: Coach.advise(socket.assigns.profile, "", "failure"))}

  defp add_extra(socket, entry) do
    profile = socket.assigns.profile
    extras = Enum.uniq_by(profile["extra"] ++ [entry], & &1["id"])

    {profile, summary} =
      Planner.replan(profile, %{
        "extra" => extras,
        "excluded" => List.delete(profile["excluded"], entry["id"])
      })

    {:noreply, save(socket, profile, summary)}
  end

  def level_name(0), do: "New"
  def level_name(1), do: "Exploring"
  def level_name(2), do: "Working"
  def level_name(3), do: "Advanced"
end
