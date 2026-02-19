defmodule ContinuityWeb.PageController do
  use ContinuityWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
