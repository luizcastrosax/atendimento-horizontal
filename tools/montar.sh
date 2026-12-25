#!/usr/bin/env bash
# Monta atendimento.horizontalmodapraia.com a partir de radar-energia (SRC) em PUB.
# Mesmo mapa da antiga configuração da Vercel:
#   /            -> horizontal/   (raiz sem parâmetros de cliente vai para o site)
#   /config.js, /supabase.js, /data/ -> raiz do radar-energia
#   /fabrica/    -> fabrica/
#   /app/        -> horizontal/   (o app da equipe: Horizontal Company, com manifesto próprio)
set -euo pipefail
SRC=$1; PUB=$2
rsync -a --delete --exclude .git --exclude CNAME --exclude .nojekyll --exclude fabrica --exclude data \
  --exclude config.js --exclude supabase.js --exclude horizontal "$SRC/horizontal/" "$PUB/"
rsync -a --delete "$SRC/fabrica/" "$PUB/fabrica/"
mkdir -p "$PUB/app"
rsync -a --delete "$SRC/horizontal/" "$PUB/app/"
# a raiz é das páginas do cliente: sem manifesto, para não instalar como app
sed -i 's#<link rel="manifest" href="app.webmanifest">##' "$PUB/index.html"
rsync -a --delete "$SRC/data/" "$PUB/data/"
cp "$SRC/config.js" "$SRC/supabase.js" "$PUB/"
mkdir -p "$PUB/horizontal"
cat > "$PUB/horizontal/index.html" <<'H'
<!DOCTYPE html><meta charset="utf-8"><title>Horizontal Company</title>
<script>location.replace('/app/'+location.search+location.hash)</script>
H
# Raiz sem parâmetro de cliente (catálogo, orçamento, conversa...) leva ao site oficial.
python3 - "$PUB/index.html" <<'P'
import sys,re
f=sys.argv[1]; s=open(f,encoding='utf-8').read()
tag='<!--raiz-site-->'
if tag not in s:
    js=(tag+"<script>(function(){var q=new URLSearchParams(location.search),k=['catalogo','ref','chat','grade','sair','code','error','orcamento'];"
        "if(/^\\/(index\\.html)?$/.test(location.pathname)&&!k.some(function(x){return q.has(x)})&&!/access_token|error/.test(location.hash))"
        "location.replace('https://horizontalmodapraia.com/')})()</script>")
    s=re.sub(r'(<head[^>]*>)', lambda m:m.group(1)+js, s, count=1)
    open(f,'w',encoding='utf-8').write(s)
P
echo atendimento.horizontalmodapraia.com > "$PUB/CNAME"
touch "$PUB/.nojekyll"
