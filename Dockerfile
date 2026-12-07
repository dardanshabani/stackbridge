FROM elixir:1.18.4
ENV MIX_ENV=prod
WORKDIR /app
RUN mix local.hex --force && mix local.rebar --force
COPY mix.exs mix.lock ./
COPY config config
RUN mix deps.get --only prod && mix deps.compile
COPY lib lib
COPY priv priv
COPY skills.json ./
RUN mix assets.setup && mix compile --warnings-as-errors && mix release
ENV PHX_SERVER=true PHX_HOST=localhost PORT=4000
EXPOSE 4000
CMD ["_build/prod/rel/stack_bridge/bin/stack_bridge", "start"]
