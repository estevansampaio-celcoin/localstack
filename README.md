
## Pré-requisitos

- [Docker](https://docs.docker.com/get-docker/)
- [Docker Compose](https://docs.docker.com/compose/install/)
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- [GIT](https://git-scm.com/downloads)

## Observação

O script `startup.sh` precisa ser executado a cada nova inicialização da sua
maquina local.

## Inicialização

```bash
. ./startup.sh
```

### Filas de Mensagens **SQS**

Adicionar o nome da fila SQS no arquivo `queues/sqs.txt`. Em caso de filas do
tipo `fifo`, adicione o sufixo `-fifo` no nome da fila.

### Armazenamento **S3**

Adicionar o nome do bucket S3 no arquivo `storage/s3.txt`.

### Emails **SES**

Adicionar o nome da conta de email no arquivo `mail/ses.txt`.

### Variáveis de Ambiente **SSM**

Crie um arquivo `.json` como o nome da sua aplicação, conforme configurado na AWS, adicione o sufixo `-local.json` e adicione as variáveis de ambiente no arquivo.

Exemplo: `example.json`

```json
{
  "APP_VERSION": "0.1.1",
  "APP_PORT": 5010
}
```