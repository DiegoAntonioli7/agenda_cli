defmodule AgendaCli do
  alias AgendaCli.Contacts
  alias AgendaCli.Store

  def main do
    contacts = Store.load()

    IO.puts("Agenda CLI iniciada")
    loop(contacts)
  end

  defp loop(contacts) do
    input =
      IO.gets("agenda> ")
      |> String.trim()

    updated_contacts =
      handle_command(input, contacts)

    loop(updated_contacts)
  end

  defp handle_command("exit", contacts) do
    IO.puts("Encerrando...")
    System.halt(0)
    contacts
  end

  defp handle_command("list", contacts) do
    contacts
    |> Contacts.list()
    |> Enum.each(&print_contact/1)

    contacts
  end

  defp handle_command("", contacts), do: contacts

  defp handle_command(command, contacts) do
    parts = String.split(command)

    parse_command(parts, contacts)
  end

  defp parse_command(["add" | args], contacts) do
    attrs = parse_flags(args)

    updated =
      Contacts.add(contacts, attrs)

    Store.save(updated)

    IO.puts("Contato adicionado")

    updated
  end

  defp parse_command(["del", id], contacts) do
    updated =
      Contacts.delete(contacts, String.to_integer(id))

    Store.save(updated)

    IO.puts("Contato removido")

    updated
  end

  defp parse_command(["show", id], contacts) do
    case Contacts.show(contacts, String.to_integer(id)) do
      nil ->
        IO.puts("Contato não encontrado")

      contact ->
        print_contact(contact)
    end

    contacts
  end

  defp parse_command(["search" | args], contacts) do
    args
    |> parse_search()
    |> then(&Contacts.search(contacts, &1))
    |> Enum.each(&print_contact/1)

    contacts
  end

  defp parse_command(["edit", id | args], contacts) do
    attrs = parse_flags(args)

    updated =
      Contacts.edit(
        contacts,
        String.to_integer(id),
        attrs
      )

    Store.save(updated)

    IO.puts("Contato atualizado")

    updated
  end

  defp parse_command(_, contacts) do
    IO.puts("Comando inválido")
    contacts
  end

  defp parse_search(["--name" | value]) do
    {:name, Enum.join(value, " ")}
  end

  defp parse_search(["--phone", value]) do
    {:phone, value}
  end

  defp parse_search(["--email", value]) do
    {:email, value}
  end

  defp parse_flags(args) do
    parse_flags(args, %{})
  end

  defp parse_flags([], acc), do: acc

  defp parse_flags(["--name" | rest], acc) do
    {value, remaining} = take_until_flag(rest)

    parse_flags(
      remaining,
      Map.put(acc, :name, Enum.join(value, " "))
    )
  end

  defp parse_flags(["--company" | rest], acc) do
    {value, remaining} = take_until_flag(rest)

    parse_flags(
      remaining,
      Map.put(acc, :company, Enum.join(value, " "))
    )
  end

  defp parse_flags(["--phone", value | rest], acc) do
    parse_flags(
      rest,
      Map.put(acc, :phone, value)
    )
  end

  defp parse_flags(["--email", value | rest], acc) do
    parse_flags(
      rest,
      Map.put(acc, :email, value)
    )
  end

  defp take_until_flag(list) do
    Enum.split_while(list, fn item ->
      not String.starts_with?(item, "--")
    end)
  end

  defp print_contact(contact) do
    IO.puts("""
    ID: #{contact.id}
    Nome: #{contact.name}
    Empresa: #{contact.company}
    Telefone: #{contact.phone}
    Email: #{contact.email}
    """)
  end
end

AgendaCli.main()