# O Caso da Vinheria Agnello — IoT e FIWARE

Sistema que monitora temperatura, umidade e luminosidade de uma adega, exibe as leituras em um dashboard e permite controlar um LED remotamente via MQTT. Projeto acadêmico da FIAP.

- ▶️ [Vídeo da demonstração](https://youtu.be/xHSDeSCnIpk)
- 🔌 [Simulação no Wokwi](https://wokwi.com/projects/483428708546271233)

Integrantes do grupo

- **João Nóbrega** — RM 570322

- **Kevin Simões** — RM 571942

- **Luan Sá** — RM 569136

- **Flávia Camerim** — RM 570979

## 1. Descrição do projeto

Este projeto implementa um sistema de monitoramento ambiental para uma adega da Vinheria Agnello, utilizando IoT, MQTT e a plataforma FIWARE.

O sistema coleta dados de sensores simulados no ESP32 por meio do Wokwi, transmite as informações via MQTT, exibe as medições em um dashboard e armazena o histórico para consulta.

## 2. Objetivos

- Monitorar temperatura, umidade relativa e luminosidade.
- Transmitir dados por MQTT.
- Integrar os dados à plataforma FIWARE.
- Visualizar as medições em tempo real por meio do Node-RED.
- Consultar dados históricos com o STH-Comet.
- Permitir o acionamento de um LED por comandos MQTT.

## 3. Tecnologias utilizadas

- **Wokwi e ESP32:** simulação do dispositivo IoT.
- **DHT22:** medição de temperatura e umidade relativa.
- **LDR:** leitura analógica de luminosidade, convertida pelo código em uma estimativa em lux.
- **MQTT:** comunicação entre os componentes.
- **Mosquitto:** broker MQTT local.
- **FIWARE Orion Context Broker:** gerenciamento do contexto dos dispositivos.
- **FIWARE IoT Agent UltraLight:** integração das mensagens MQTT ao Orion.
- **STH-Comet:** consulta ao histórico das medições.
- **Node-RED:** processamento e visualização dos dados.
- **Docker Compose:** execução dos serviços em containers.

## 4. Arquivos do projeto

- `sketch.ino`: código do ESP32.
- `diagram.json`: montagem dos componentes no Wokwi.
- `flows.json`: fluxo exportado do Node-RED.
- `docker-compose.yml`: configuração dos serviços Docker.
- `libraries.txt`: bibliotecas usadas na simulação.
- `configurar.sh`: cadastro do FIWARE e importação do fluxo.
- `mosquitto/mosquitto.conf`: configuração do broker local.
- `node-red/Dockerfile`: Node-RED com o pacote de dashboard.
- `README.md`: documentação e instruções de reprodução.

## 5. Arquitetura do sistema

O ESP32 simulado coleta as medições e publica mensagens no broker MQTT público. O Node-RED recebe essas mensagens, processa os valores e atualiza o dashboard. Os dados também são encaminhados ao broker local e integrados ao FIWARE pelo IoT Agent. O Orion gerencia as entidades de contexto, enquanto o STH-Comet permite consultar o histórico.

Os comandos MQTT enviados pelo aplicativo MyMQTT permitem controlar o LED conectado ao ESP32.

## 6. Configuração e execução

### 6.1. Pré-requisitos

Ubuntu com Git, curl, Docker e Docker Compose. O fluxo do Node-RED acessa o broker local e o Orion pelo endereço `172.17.0.1`, a rede padrão do Docker no Linux.

As portas 1026, 1880, 1883, 4041, 8666, 9001 e 27017 devem estar livres. Use este ambiente apenas em rede local: ele tem senhas de exemplo e acesso sem autenticação.

Para instalar os pré-requisitos no Ubuntu:

```bash
sudo apt update
sudo apt install -y docker.io docker-compose-v2 git curl
```

### 6.2. Subir e configurar o ambiente

```bash
git clone https://github.com/LuanSMF/Check-Point-05-Edge-Computing.git
cd Check-Point-05-Edge-Computing
sudo docker compose up -d --build
bash configurar.sh
```

O script cadastra o serviço e o dispositivo no IoT Agent, cria a entidade de demonstração e as assinaturas do STH-Comet e importa o `flows.json` no Node-RED. Ele substitui os fluxos existentes nesse Node-RED.

Confira se os contêineres estão ativos:

```bash
sudo docker compose ps
```

### 6.3. Acessar os serviços

| Serviço | Endereço |
|---|---|
| Node-RED | `http://localhost:1880` |
| Orion Context Broker | `http://localhost:1026` |
| IoT Agent UltraLight | `http://localhost:4041` |
| STH-Comet | `http://localhost:8666` |

Se o Docker estiver em uma máquina virtual e o navegador no Windows, substitua `localhost` pelo IP do Ubuntu.

### 6.4. Executar a simulação Wokwi

1. Abra o projeto no Wokwi.
2. Confira a montagem dos sensores no `diagram.json`.
3. Execute a simulação do ESP32.
4. Verifique se as mensagens MQTT estão sendo publicadas.

O dispositivo utiliza a rede `Wokwi-GUEST` e publica dados no tópico:

`/TEF/agnelloiris/attrs`

O broker público utilizado é `test.mosquitto.org`, na porta `1883`.

### 6.5. Visualizar os dados

O dashboard do Node-RED apresenta indicadores de temperatura, umidade e luminosidade.

Endereço do dashboard utilizado durante o desenvolvimento:

`http://localhost:1880/dashboard/page2`

A luminosidade exibida é uma estimativa em lux, calculada a partir da leitura analógica do LDR simulado.

## 7. Comunicação MQTT

### Como usar o MyMQTT

Com a simulação do Wokwi em execução:

1. Instale o aplicativo MyMQTT no celular.
2. Na tela de conexão, informe o broker `test.mosquitto.org` e a porta `1883`, e conecte.
3. Em **Subscribe**, adicione o tópico `/TEF/agnelloiris/attrs` para receber as leituras.
4. Abra o **Dashboard** do app para ver as mensagens.
5. Em **Publish**, informe o tópico `/TEF/agnelloiris/cmd`.
6. Envie `agnelloiris@on` para ligar o LED ou `agnelloiris@off` para desligá-lo.

O broker e o tópico são públicos: outras pessoas podem ler as mensagens ou enviar comandos.

A mensagem de telemetria utiliza o formato UltraLight, com identificadores para temperatura (`t`), umidade (`h`), luminosidade (`l`) e instante da medição (`TimeInstant`).

Exemplo ilustrativo:

```text
t|25.6|h|40.0|l|24|TimeInstant|2026-10-23T22:28:09Z
```

Os valores acima são apenas um exemplo de formato; as medições reais variam durante a simulação.

## 8. Integração FIWARE

O dispositivo integrado pelo IoT Agent utiliza a entidade:

`urn:ngsi-ld:VinheriaAgnello:agnelloiris`

Tipo:

`VinheriaAgnello`

O serviço utiliza o identificador de serviço `openiot`, a chave de API `TEF` e o caminho de serviço `/`.

Também foi utilizada uma entidade de demonstração baseada no Smart Data Model `IndoorEnvironmentObserved`, com identificador:

`urn:ngsi-ld:IndoorEnvironmentObserved:adega-demo`

Essa entidade organiza informações ambientais como temperatura, umidade relativa, instante da observação e localização.

A umidade relativa é representada como uma fração: por exemplo, `0.4` corresponde a 40%.

A localização demonstrativa não deve ser interpretada como a localização real da adega.

## 9. Histórico das medições

O STH-Comet é utilizado para consultar o histórico dos atributos associados às entidades integradas ao Orion.

Durante os testes, foram verificadas consultas históricas de temperatura, umidade e luminosidade da entidade original, além de temperatura, umidade relativa e data de observação na entidade ambiental de demonstração.

A disponibilidade do histórico depende do funcionamento das assinaturas, da configuração do STH-Comet e do recebimento contínuo de atualizações.

## 10. Validação do sistema

Os testes realizados durante o desenvolvimento incluíram:

- Recebimento das mensagens dos sensores via MQTT.
- Atualização dos indicadores do dashboard.
- Integração dos atributos com o Orion Context Broker.
- Consulta de dados históricos no STH-Comet.
- Leitura dos tópicos e envio de comandos pelo MyMQTT.
- Acionamento do LED conforme os comandos recebidos.

## 11. Limitações conhecidas

- Os sensores e o ESP32 são simulados no Wokwi.
- O valor em lux é uma estimativa baseada no modelo do LDR simulado e não foi calibrado com um sensor físico.
- O broker MQTT público é compartilhado e não deve ser tratado como ambiente seguro de produção.
- Os endereços e as portas dependem da configuração de rede da máquina virtual.
- Para reproduzir o ambiente em outra máquina, pode ser necessário ajustar credenciais, endereços de brokers, assinaturas e configurações dos nós.

## 12. Conclusão

O projeto demonstra a integração de sensores simulados, comunicação MQTT, processamento com Node-RED, gerenciamento de contexto com FIWARE e consulta histórica de dados.

A solução reúne os principais componentes de uma arquitetura IoT e permite acompanhar condições ambientais, visualizar as medições e testar comandos de controle remotamente.
