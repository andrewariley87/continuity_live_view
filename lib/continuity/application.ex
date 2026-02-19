defmodule Continuity.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      ContinuityWeb.Telemetry,
      Continuity.Repo,
      {DNSCluster, query: Application.get_env(:continuity, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Continuity.PubSub},
      # Start a worker by calling: Continuity.Worker.start_link(arg)
      # {Continuity.Worker, arg},
      # Start to serve requests, typically the last entry
      ContinuityWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Continuity.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    ContinuityWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
