defmodule AgendaCli.Store do
  @contacts_file "contacts.json"

  def load do
    case File.read(@contacts_file) do
      {:ok, content} ->
        Jason.decode!(content, keys: :atoms)

      {:error, _} ->
        []
    end
  end

  def save(contacts) do
    contacts
    |> Jason.encode!(pretty: true)
    |> then(&File.write(@contacts_file, &1))
  end
end