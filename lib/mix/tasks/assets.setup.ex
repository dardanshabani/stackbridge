defmodule Mix.Tasks.Assets.Setup do
  @shortdoc "Copies Phoenix browser clients; no Node build required"
  use Mix.Task

  def run(_) do
    File.mkdir_p!("priv/static/assets/vendor")

    for {app, filename} <- [
          {:phoenix, "phoenix.js"},
          {:phoenix_html, "phoenix_html.js"},
          {:phoenix_live_view, "phoenix_live_view.js"}
        ] do
      source = Path.join([Mix.Project.deps_path(), Atom.to_string(app), "priv/static", filename])
      File.cp!(source, Path.join("priv/static/assets/vendor", filename))
    end
  end
end
