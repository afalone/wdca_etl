require 'json'

class Transform01Author
  def call
    data = File.open('data/messages.json') { |f| JSON.parse(f.read, symbolize_names: true) }
    pp data[:messages].size
    authors = extract_authors(data[:messages])
    pp authors.size
    compact_authors(authors)
    pp authors.reduce(0) { |acc, (_k, arr)| acc + arr.size }
  end

  private

  def extract_authors(arr)
    arr.each_with_object({}) do |msg, obj|
      next if msg[:joined]

      next unless msg[:kind] == 'default'

      data = msg.slice(:from_name, :userpic_color, :userpic_initials, :userpic)
      obj[data[:from_name]] ||= []
      obj[data[:from_name]] << data
    end
  end

  def compact_authors(arr)

  end
end

Transform01Author.new.call
