#!/usr/bin/env bash
# Configura o ambiente depois do "docker compose up -d --build".
set -euo pipefail
cd "$(dirname "$0")"

H=(-H 'fiware-service: openiot' -H 'fiware-servicepath: /')
J=(-H 'Content-Type: application/json')

esperar() {
  echo "Aguardando $1..."
  for _ in $(seq 60); do
    curl -sf -o /dev/null "$2" && return 0
    sleep 3
  done
  echo "Erro: $1 não respondeu." >&2; exit 1
}

# enviar <descrição> <código aceito se já existir> <url> <json>
enviar() {
  local code
  code=$(curl -s -o /tmp/resposta.txt -w '%{http_code}' -X POST "$3" "${H[@]}" "${J[@]}" -d "$4")
  case "$code" in
    201) echo "OK: $1" ;;
    "$2") echo "Já existe: $1" ;;
    *) echo "Erro $code em $1:" >&2; cat /tmp/resposta.txt >&2; exit 1 ;;
  esac
}

esperar "Orion" http://localhost:1026/version
esperar "IoT Agent" http://localhost:4041/iot/about
esperar "STH-Comet" http://localhost:8666/version
esperar "Node-RED" http://localhost:1880/

enviar "serviço do IoT Agent" 409 http://localhost:4041/iot/services '{
  "services": [{"apikey": "TEF", "resource": "/iot/ul", "entity_type": "VinheriaAgnello"}]
}'

enviar "dispositivo agnelloiris" 409 http://localhost:4041/iot/devices '{
  "devices": [{
    "device_id": "agnelloiris",
    "entity_name": "urn:ngsi-ld:VinheriaAgnello:agnelloiris",
    "entity_type": "VinheriaAgnello",
    "protocol": "PDI-IoTA-UltraLight",
    "transport": "MQTT",
    "attributes": [
      {"object_id": "t", "name": "temperature", "type": "Number"},
      {"object_id": "h", "name": "humidity", "type": "Number"},
      {"object_id": "l", "name": "luminosity", "type": "Number"}
    ]
  }]
}'

enviar "entidade de demonstração" 422 http://localhost:1026/v2/entities '{
  "id": "urn:ngsi-ld:IndoorEnvironmentObserved:adega-demo",
  "type": "IndoorEnvironmentObserved",
  "temperature": {"type": "Number", "value": 0},
  "relativeHumidity": {"type": "Number", "value": 0},
  "dateObserved": {"type": "DateTime", "value": "2026-01-01T00:00:00Z"}
}'

assinar() {
  if curl -s "http://localhost:1026/v2/subscriptions?limit=100" "${H[@]}" | grep -qF "$1"; then
    echo "Já existe: assinatura $1"
  else
    enviar "assinatura $1" - http://localhost:1026/v2/subscriptions "$2"
  fi
}

assinar "Historico dos sensores da Vinheria Agnello" '{
  "description": "Historico dos sensores da Vinheria Agnello",
  "subject": {
    "entities": [{"id": "urn:ngsi-ld:VinheriaAgnello:agnelloiris", "type": "VinheriaAgnello"}],
    "condition": {"attrs": ["temperature", "humidity", "luminosity"]}
  },
  "notification": {
    "http": {"url": "http://fiware-sth-comet:8666/notify"},
    "attrs": ["temperature", "humidity", "luminosity"],
    "attrsFormat": "legacy"
  }
}'

assinar "Historico Smart Data Model - Vinheria Agnello LEGACY" '{
  "description": "Historico Smart Data Model - Vinheria Agnello LEGACY",
  "subject": {
    "entities": [{"id": "urn:ngsi-ld:IndoorEnvironmentObserved:adega-demo", "type": "IndoorEnvironmentObserved"}],
    "condition": {"attrs": ["temperature", "relativeHumidity", "dateObserved"]}
  },
  "notification": {
    "http": {"url": "http://fiware-sth-comet:8666/notify", "timeout": 15000},
    "attrs": ["temperature", "relativeHumidity", "dateObserved"],
    "attrsFormat": "legacy"
  },
  "throttling": 5
}'

code=$(curl -s -o /tmp/resposta.txt -w '%{http_code}' -X POST http://localhost:1880/flows "${J[@]}" --data-binary @flows.json)
[ "$code" = 204 ] || { echo "Erro $code ao importar o fluxo:" >&2; cat /tmp/resposta.txt >&2; exit 1; }
echo "OK: fluxo importado. Dashboard: http://localhost:1880/dashboard/page2"
