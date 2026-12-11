require 'json'

class Transform02Topic
  attr_reader :idx, :replies

  def call
    data = File.open('data/messages_01.json') { |f| JSON.parse(f.read, symbolize_names: true) }

    @idx = indexate_messages(data[:messages]) # msgid => index in messages
    @replies = collect_reply(data[:messages]) # msgid => replyto
    extracted_topics = locate_topics(data[:messages])
    topics = filtrate_topics(extracted_topics) # msgid, topicid, name + general & all
    apply_topics(topics, data[:messages])
    data[:topics] = topics

    js = JSON.generate(data)
    File.open('data/messages_02.json', 'w') { |f| f.write(js) }
  end

  private

  def indexate_messages(messages)
    messages.each_with_object({}).with_index do |(msg, obj), idx|
      next if msg[:external_id].nil?

      obj[msg[:external_id]] = idx
    end
  end

  def collect_reply(messages)
    messages.each_with_object({}) do |msg, obj|
      next if msg[:external_id].nil?

      next if msg[:reply_to].nil?

      obj[msg[:external_id]] = msg[:reply_to]
    end
  end

  def locate_topics(messages)
    replies.each_with_object(Set.new) do |(msgid, reply), arr|
      next if idx[reply].nil?

      m = messages[idx[reply]]
      arr << [m[:external_id], m[:text]] if m[:reply_to].nil? && m[:kind] == 'service'
    end.to_a
  end

  def filtrate_topics(topics)
    index = 0
    topics.each_with_object([]) do |t, arr|
      /The topic "(.+)" was created/.match(t[1]) do |m|
        index += 1
        arr << { name: m[1], external_id: "topic#{format('%02i', index)}", message_id: t[0] }
      end
    end + [{ name: 'General', external_id: 'general', message_id: '' }]
  end

  def apply_topics(topics, messages)
    gen = []
    tts = topics.map { it[:message_id] }
    messages.each do |msg|
      next if msg[:external_id].nil?

      next unless tts.include?(msg[:external_id]) || replies[msg[:external_id]]

      root = find_root(msg[:external_id])
      next unless tts.include?(root)

      msg[:topic] = topics.find { it[:message_id] == root }[:external_id]
    end

    messages.each do |m|
      next if m[:topic]

      m[:topic] = 'general'
    end
  end

  def find_root(msg_id)
    return msg_id if replies[msg_id].nil?

    find_root(replies[msg_id])
  end
end

Transform02Topic.new.call
