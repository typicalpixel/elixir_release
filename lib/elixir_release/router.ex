defmodule ElixirRelease.Router do
  @moduledoc false

  use Plug.Router

  @variant System.get_env("FIXTURE_VARIANT", "A")
  @body "still-fixture-plug v" <> @variant

  plug(:match)
  plug(:dispatch)

  get "/" do
    conn
    |> put_resp_content_type("text/plain")
    |> send_resp(200, @body)
  end

  get "/health" do
    conn
    |> put_resp_content_type("text/plain")
    |> send_resp(200, "ok")
  end

  match _ do
    send_resp(conn, 404, "not found")
  end
end
