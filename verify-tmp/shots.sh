#!/bin/bash
# usage: shots.sh name width...   emits JPEGs as base64 annotations
while [ $# -gt 0 ]; do
  f=out/$1.png; w=$2; shift 2
  [ -f $f ] || continue
  sips -s format jpeg -s formatOptions 55 --resampleWidth $w $f --out out/x.jpg >/dev/null
  echo "::notice title=img-$(basename $f .png)::$(base64 -i out/x.jpg | tr -d '\n')"
done
