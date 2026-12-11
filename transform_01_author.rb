require 'json'

class Transform01Author
  def call
    data = File.open('data/messages.json') { |f| JSON.parse(f.read, symbolize_names: true) }
    authors = extract_authors(data[:messages])
    rez = {}
    rez[:authors] = init_ids(authors)
    rez[:messages] = authorize(data[:messages], rez[:authors])

    js = JSON.generate(rez)
    File.open('data/messages_01.json', 'w') { |f| f.write(js) }
  end

  private

  def extract_authors(arr)
    arr.each_with_object({}) do |msg, obj|
      next if msg[:joined]

      next unless msg[:kind] == 'default'

      data = msg.slice(:from_name, :userpic_color, :userpic_initials, :userpic)
      obj[data[:from_name]] ||= Set.new
      obj[data[:from_name]] << data
    end
  end

  def init_ids(authors)
    authors.values.map(&:to_a).flatten.each_with_index.with_object([]) do |(hsh, idx), arr|
      arr << hsh.merge(external_id: "author_#{idx + 1}")
    end
  end

  def authorize(messages, authors)
    messages.each_with_object([]) do |msg, arr|
      data = msg.except(:from_name, :userpic_color, :userpic_initials, :userpic)
      if msg[:joined] || msg[:kind] != 'default'
        arr << data
        next
      end

      key = msg.slice(:from_name, :userpic_color, :userpic_initials, :userpic)
      a = authors.find { |author| author.slice(:from_name, :userpic_color, :userpic_initials, :userpic) == key }
      data[:from_key] = a[:external_id]
      arr << data
    end
  end
end

Transform01Author.new.call
