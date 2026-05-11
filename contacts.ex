defmodule AgendaCli.Contacts do
  def add(contacts, attrs) do
    contact =
      %{
        id: System.system_time(:millisecond),
        name: attrs[:name],
        company: attrs[:company],
        phone: attrs[:phone],
        email: attrs[:email]
      }

    contacts ++ [contact]
  end

  def delete(contacts, id) do
    Enum.reject(contacts, fn contact ->
      contact.id == id
    end)
  end

  def show(contacts, id) do
    Enum.find(contacts, fn contact ->
      contact.id == id
    end)
  end

  def list(contacts) do
    contacts
  end

  def search(contacts, {:name, value}) do
    filter_by(contacts, :name, value)
  end

  def search(contacts, {:phone, value}) do
    filter_by(contacts, :phone, value)
  end

  def search(contacts, {:email, value}) do
    filter_by(contacts, :email, value)
  end

  def edit(contacts, id, attrs) do
    Enum.map(contacts, fn contact ->
      if contact.id == id do
        Map.merge(contact, attrs)
      else
        contact
      end
    end)
  end

  defp filter_by(contacts, field, value) do
    value = String.downcase(value)

    Enum.filter(contacts, fn contact ->
      contact
      |> Map.get(field)
      |> String.downcase()
      |> String.contains?(value)
    end)
  end
end