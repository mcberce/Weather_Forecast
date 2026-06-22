# Previsao do Tempo

Aplicativo Flutter que:

- salva a localização atual ao iniciar e atualiza o banco local quando a posição mudar;
- busca a previsão em tempo real com base na localização obtida;
- exibe temperatura atual, velocidade do vento, mínima, máxima e umidade;
- permite pesquisar clima por cidade e estado.

## Estrutura

- `lib/models`
- `lib/pages`
- `lib/repository`
- `lib/services`
- `lib/main.dart`

## Dependências

Depois de criar o projeto Flutter completo, execute:

```bash
flutter pub get
```

## Observações

O app usa Open-Meteo para o clima e Nominatim para geocodificação, sem necessidade de chave de API.