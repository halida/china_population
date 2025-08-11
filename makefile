run:
	ruby population_prediction.rb

host:
	python3 -m http.server 8888
	xdg-open localhost:8888
