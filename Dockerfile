FROM python:3.12-alpine3.20
RUN apk add --update --no-cache libgcc ffmpeg
# beets==2.2.0 + patches
RUN set -eux; \
	BUILD_DEPS='git cargo'; \
	apk add --update --no-cache $BUILD_DEPS; \
	python3 -m pip install \
		flask==2.3.3 \
		flask-cors==4.0.2 \
		Werkzeug==2.3.8 \
		git+https://github.com/beetbox/beets.git@a1c0ebdeef267e227c26f9defc93799c86c8fe54#egg=beets \
		beetstream==1.4.0 \
		ffmpeg-python==0.2.0 \
		beets-webm3u==0.6.4 \
		beets-webrouter==0.4.0; \
	apk del --purge $BUILD_DEPS
#git+https://github.com/mgoltzsche/beets-webrouter.git@23cc3d6f871299fb42986c99c683960be91f80b2#egg=beets-webrouter

RUN set -eux; \
	addgroup -g 1000 beets; \
	adduser -Su 1000 -G beets beets; \
	mkdir -m750 /data; \
	chown beets:beets /data; \
	mkdir /entrypoint.d; \
	printf '#!/bin/sh\n' > /entrypoint.d/00.sh; \
	chmod +x /entrypoint.d/00.sh
COPY config.web.yaml /etc/beets/config.yaml
COPY entrypoint.sh /
ENV BEETSDIR=/etc/beets
USER beets:beets
WORKDIR /data
ENTRYPOINT ["/entrypoint.sh"]
CMD ["webrouter"]
