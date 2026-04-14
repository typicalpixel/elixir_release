defmodule ElixirRelease.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    port = "PORT" |> System.get_env("4000") |> String.to_integer()

    children = [
      {Bandit, plug: ElixirRelease.Router, port: port}
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: ElixirRelease.Supervisor)
  end
end
