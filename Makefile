
.PHONY: all web

all: web

web:
	mkdir -p web
	pandoc --template=template.html --self-contained --toc --toc-depth=3 README.md metadata.yaml -o web/index.html
	cp prune.jpg web/
