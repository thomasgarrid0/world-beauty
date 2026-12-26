#!/usr/bin/env bash
# Genera dist-cloudflare/ a partir de index.html.
# Cloudflare Pages no admite archivos de más de 25 MB: el video se parte en segmentos HLS sin recomprimir.
# Uso: bash cloudflare-build.sh && npx wrangler pages deploy dist-cloudflare --project-name instant-prime-peru --branch main
set -euo pipefail
cd "$(dirname "$0")"
D=dist-cloudflare; V=$D/assets/video/hls
mkdir -p "$V"
cp -r assets/img assets/fonts "$D/assets/"
if [ ! -f "$V/video.m3u8" ]; then
  (cd "$V" && ffmpeg -v error -i ../../../../assets/video/instant-prime.mp4 -c copy -f hls -hls_time 10 \
    -hls_playlist_type vod -hls_segment_type fmp4 -hls_fmp4_init_filename init.mp4 -hls_segment_filename 's%03d.m4s' video.m3u8)
fi
[ -f "$D/assets/hls.min.js" ] || curl -fsSL https://cdn.jsdelivr.net/npm/hls.js@1.5.20/dist/hls.light.min.js -o "$D/assets/hls.min.js"
cat > "$D/_headers" <<'H'
/assets/video/hls/*.m3u8
  Content-Type: application/vnd.apple.mpegurl
/assets/video/hls/*.m4s
  Content-Type: video/mp4
  Cache-Control: public, max-age=31536000, immutable
H
python -X utf8 - <<'P'
s=open('index.html',encoding='utf-8',newline='').read()
def r(a,b):
    global s
    assert s.count(a)==1,(a,s.count(a)); s=s.replace(a,b)
r(' src="assets/video/instant-prime.mp4"','')
r('<script>\n/* ===== DATOS','<script src="assets/hls.min.js"></script>\n<script>\n/* ===== DATOS')
r('function ver(t){\n','''const HLS_URL="assets/video/hls/video.m3u8";
let cargado=false;
function cargarVideo(){
  if(cargado)return;cargado=true;
  const safari=/Apple/.test(navigator.vendor)&&v.canPlayType("application/vnd.apple.mpegurl");
  if(!safari&&window.Hls&&Hls.isSupported()){
    const h=new Hls({maxBufferLength:40});
    h.on(Hls.Events.ERROR,(_,d)=>{if(d.fatal)d.type==="mediaError"?h.recoverMediaError():h.startLoad()});
    h.loadSource(HLS_URL);h.attachMedia(v);
  }else v.src=HLS_URL;
}
function ver(t){
  cargarVideo();
''')
open('dist-cloudflare/index.html','w',encoding='utf-8',newline='').write(s)
P
echo "archivos: $(find $D -type f | wc -l); mayor: $(find $D -type f -printf '%s %p\n' | sort -n | tail -1)"
