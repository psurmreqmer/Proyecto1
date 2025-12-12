#!/bin/bash

TOPIC_OCUPACION="ocupacion-mesas"
TOPIC_PEDIDOS_SALA="pedidos-sala"
TOPIC_PEDIDOS_ONLINE="pedidos-online"

# Capturar Ctrl+C y salir limpio
trap "echo; echo 'Interrumpido por el usuario. Saliendo...'; exit 0" SIGINT

# Función para generar timestamp ISO 8601
timestamp() {
  date -u +"%Y-%m-%dT%H:%M:%SZ"
}

# Función para generar un evento de ocupación de mesa
generar_ocupacion() {
  MESA=$((1 + RANDOM % 10))
  OCUPADA=$([ $((RANDOM % 2)) -eq 0 ] && echo false || echo true)
  JSON="{\"numero_mesa\": $MESA, \"ocupada\": $OCUPADA, \"timestamp\": \"$(timestamp)\"}"
  echo "Ocupación generada: $JSON"
  echo "$JSON" | /opt/kafka/bin/kafka-console-producer.sh --bootstrap-server localhost:9092 --topic $TOPIC_OCUPACION >/dev/null 2>&1
}

# Función para generar un pedido en sala
generar_pedido_sala() {
  ID=$((RANDOM % 1000 + 1))
  MESA=$((1 + RANDOM % 10))
  ESTADO_ARR=("creado" "en_preparacion" "entregado")
  ESTADO=${ESTADO_ARR[$RANDOM % 3]}
  ITEMS=("pizza" "burger" "fries" "agua" "coke" "ensalada")
  ITEM1=${ITEMS[$RANDOM % ${#ITEMS[@]}]}
  ITEM2=${ITEMS[$RANDOM % ${#ITEMS[@]}]}
  TOTAL=$(awk -v min=10 -v max=30 'BEGIN{srand(); printf "%.2f", min+rand()*(max-min)}')
  JSON="{\"id_pedido\": \"sala-$ID\", \"numero_mesa\": $MESA, \"items\": [\"$ITEM1\", \"$ITEM2\"], \"total\": $TOTAL, \"estado\": \"$ESTADO\", \"timestamp\": \"$(timestamp)\"}"
  echo "Pedido sala generado: $JSON"
  echo "$JSON" | /opt/kafka/bin/kafka-console-producer.sh --bootstrap-server localhost:9092 --topic $TOPIC_PEDIDOS_SALA >/dev/null 2>&1
}

# Función para generar un pedido online
generar_pedido_online() {
  ID=$((RANDOM % 1000 + 1))
  USUARIO=$((RANDOM % 20 + 1))
  METODOS=("recoger" "domicilio")
  METODO=${METODOS[$RANDOM % 2]}
  ESTADO_ARR=("creado" "en_preparacion" "entregado")
  ESTADO=${ESTADO_ARR[$RANDOM % 3]}
  ITEMS=("pizza" "burger" "fries" "agua" "coke" "ensalada")
  ITEM1=${ITEMS[$RANDOM % ${#ITEMS[@]}]}
  ITEM2=${ITEMS[$RANDOM % ${#ITEMS[@]}]}
  TOTAL=$(awk -v min=10 -v max=30 'BEGIN{srand(); printf "%.2f", min+rand()*(max-min)}')
  JSON="{\"id_pedido\": \"online-$ID\", \"id_usuario\": \"user-$USUARIO\", \"metodo_entrega\": \"$METODO\", \"items\": [\"$ITEM1\", \"$ITEM2\"], \"total\": $TOTAL, \"estado\": \"$ESTADO\", \"timestamp\": \"$(timestamp)\"}"
  echo "Pedido online generado: $JSON"
  echo "$JSON" | /opt/kafka/bin/kafka-console-producer.sh --bootstrap-server localhost:9092 --topic $TOPIC_PEDIDOS_ONLINE >/dev/null 2>&1
}

# Loop principal
while true; do
  generar_ocupacion
  generar_pedido_sala
  generar_pedido_online
  sleep 2
done
