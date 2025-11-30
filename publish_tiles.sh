#!/bin/bash

rsync -av \
  --exclude='*.osm.pbf' \
  style build data \
  verma@docker:/home/verma/data/docker/noami.us/tileserver

