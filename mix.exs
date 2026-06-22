defmodule ElixirRelease.MixProject do
  use Mix.Project

  def project do
    [
      app: :elixir_release,
      version: "0.0.2",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      releases: releases()
    ]
  end

  def application do
    [
      extra_applications: [:logger],
      mod: {ElixirRelease.Application, []}
    ]
  end

  defp deps do
    [
      {:plug, "~> 1.16"},
      {:bandit, "~> 1.5"}
    ]
  end

  defp releases do
    [
      elixir_release: [
        include_executables_for: [:unix],
        steps: [:assemble, :tar]
      ]
    ]
  end
end
