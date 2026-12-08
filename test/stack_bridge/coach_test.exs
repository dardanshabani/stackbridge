defmodule StackBridge.CoachTest do
  use ExUnit.Case, async: true
  alias StackBridge.{Coach, Planner}

  test "covered suggestions are not offered as additions and do not create redundant revisions" do
    profile = %{
      Planner.new_profile()
      | "skills" => [%{"id" => "92", "name" => "SQL", "level" => 2, "years" => 1}]
    }

    assert Coach.actionable_ids(profile, ["ext-elixir", "92"]) == []
    assert {:unchanged, message} = Coach.apply_suggestion(profile, ["ext-elixir", "92"])
    assert message =~ "already covered"
    assert profile["revision"] == 1
  end

  test "new suggestions add path steps, restore exclusions, and retain completion evidence" do
    {:ok, profile} =
      Planner.complete(
        Planner.new_profile(),
        "ext-functional",
        "Verified immutable input and output"
      )

    profile = %{profile | "excluded" => ["92"]}
    assert {:ok, updated, message} = Coach.apply_suggestion(profile, ["92", "92", "ext-elixir"])
    assert Enum.any?(Planner.plan(updated), &(&1.id == "92"))
    assert updated["extra"] == [%{"id" => "92", "name" => "SQL"}]
    assert updated["completed"] == profile["completed"]
    assert updated["revision"] == 2
    assert message =~ "Added to your learning path: SQL"
    assert message =~ "1 added"
    assert {:unchanged, _} = Coach.apply_suggestion(updated, ["92"])
  end

  test "provider schema matches local validation and bounds skill IDs to the real catalog" do
    schema = Coach.response_format().json_schema
    assert schema.strict
    assert schema.schema.additionalProperties == false
    assert schema.schema.required == ["summary", "add_skill_ids", "next_exercise"]
    assert schema.schema.properties.next_exercise.type == "string"
    assert schema.schema.properties.next_exercise.maxLength <= 1600
    assert schema.schema.properties.add_skill_ids.maxItems == 5

    assert MapSet.new(schema.schema.properties.add_skill_ids.items.enum) ==
             MapSet.new(StackBridge.Catalog.all(), & &1.id)
  end

  test "truncated responses and refusals are not passed through as malformed suggestions" do
    assert Coach.decode_response(
             {:ok,
              %{
                status: 200,
                body: %{
                  "choices" => [
                    %{"finish_reason" => "length", "message" => %{"content" => "partial"}}
                  ]
                }
              }}
           ) == {:error, :truncated}

    assert Coach.decode_response(
             {:ok, %{status: 200, body: %{"choices" => [%{"message" => %{"refusal" => "No"}}]}}}
           ) == {:error, :refused}
  end

  test "pasted key whitespace is removed without logging or storing credentials" do
    assert Coach.normalize_key("  demo-token_abc\r\n123\t ") == "demo-token_abc123"

    assert Coach.decode_response(
             {:error,
              %Req.HTTPError{protocol: :http1, reason: {:invalid_header_value, "private header"}}}
           ) == {:error, {:protocol_error, :http1, :invalid_header_value}}
  end

  test "connection and upstream failures have safe categories" do
    assert Coach.decode_response({:error, %RuntimeError{message: "private detail"}}) ==
             {:error, {:client_error, RuntimeError}}

    assert Coach.decode_response({:ok, %{status: 502, body: "proxy response"}}) ==
             {:error, {:http, 502}}

    assert Coach.decode_response({:error, %Req.TransportError{reason: :nxdomain}}) ==
             {:error, :network}

    assert Coach.decode_response({:error, %Req.TransportError{reason: {:tls_alert, :unknown_ca}}}) ==
             {:error, :tls}
  end

  test "safe failure categories explain billing and authentication without echoing provider details" do
    assert Coach.decode_response(
             {:ok,
              %{
                status: 429,
                body: %{
                  "error" => %{
                    "code" => "insufficient_quota",
                    "message" => "private provider detail"
                  }
                }
              }}
           ) == {:error, :quota}

    assert Coach.decode_response({:ok, %{status: 401, body: %{}}}) == {:error, :authentication}
    assert Coach.decode_response({:ok, %{status: 404, body: %{}}}) == {:error, :model_access}
    assert Coach.decode_response({:ok, %{status: 429, body: %{}}}) == {:error, :rate_limit}
    assert Coach.decode_response({:ok, %{status: 400, body: %{}}}) == {:error, :request_rejected}

    result =
      Coach.advise(Planner.new_profile(), "help", "live", transport: fn _ -> {:error, :quota} end)

    assert result.status =~ "credit or quota"
    refute result.status =~ "private provider detail"
  end

  test "valid provider response is bounded to catalog IDs" do
    result =
      Coach.advise(Planner.new_profile(), "Short sessions", "live",
        transport: fn messages ->
          assert Enum.at(messages, 1).content =~ "Short sessions"
          refute Enum.at(messages, 1).content =~ "Alex"

          {:ok,
           Jason.encode!(%{
             summary: "Practice with small examples",
             add_skill_ids: ["92"],
             next_exercise: "Write and verify a SELECT query."
           })}
        end
      )

    assert result.mode == :live
    assert result.ids == ["92"]
  end

  test "malformed, hallucinated, oversized, and failed responses fall back without modifying profile" do
    profile = Planner.new_profile()

    responses = [
      "not json",
      Jason.encode!(%{summary: "Hi", add_skill_ids: ["invented"], next_exercise: "Try it"}),
      String.duplicate("a", 20_001)
    ]

    for response <- responses do
      result = Coach.advise(profile, "help", "live", transport: fn _ -> {:ok, response} end)
      assert result.mode == :offline
      assert result.ids == []
      assert result.status =~ "invalid"
    end

    assert Coach.advise(profile, "help", "live", transport: fn _ -> {:error, :timeout} end).mode ==
             :offline

    assert Coach.advise(profile, "help", "live", transport: fn _ -> raise "provider failure" end).mode ==
             :offline

    assert profile == Planner.new_profile()
  end

  test "offline and failure simulation are explicitly labeled" do
    profile = Planner.new_profile()
    assert Coach.advise(profile, "help", "offline").status =~ "No LLM was called"
    assert Coach.advise(profile, "help", "failure").status =~ "Simulated provider failure"
  end
end
