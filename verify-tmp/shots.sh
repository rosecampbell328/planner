for f in out/*.png; do n=$(basename $f .png); sips -s format jpeg -s formatOptions 70 --resampleWidth 1000 $f --out x.jpg >/dev/null; echo "IMGBEGIN $n"; base64 -b 3000 -i x.jpg; echo "IMGEND"; done
