defmodule Continuity.Repo do
  use Ecto.Repo,
    otp_app: :continuity,
    adapter: Ecto.Adapters.Postgres
end
