all: data/messages_01.json

data/messages_02.json: data/messages_01.json
	ruby transform_02_topic.rb
data/messages_01.json: data/messages.json
	ruby transform_01_author.rb
data/messages.json: data/messages.html
	ruby extract_html.rb
