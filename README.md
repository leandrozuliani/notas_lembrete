# Projeto 2 - Notas com Lembrete

O aplicativo Notas com Lembretes foi o escolhido para o Projeto Integrador do curso MIT em Mobile DevTechs. Neste app podemos criar notas com um alarme de notificação programado para aparecer para o usuário através de agendamento futuro.

## O que o app faz

O aplicativo permite o usuário criar, editar e visualizar notas de textos e criar lembretes.
Ele pode listar as notas existentes, adicionar lembrete a elas, com data e hora, editar o título e exibi-las por notificação no aplicativo.

As notas ficam salvas no SQLite do aparelho. O lembrete é opcional: se tiver data e hora futuras, o Android dispara uma notificação local mesmo com o app fechado.

## Dependências

Lidas do `pubspec.yaml`:

| Pacote | Para que serve |
| --- | --- |
| `sqflite` e `path` | O banco local para guardar cada anotação |
| `intl` | Lib que formata datas, como no formato `dd/MM/yyyy HH:mm` |
| `flutter_localizations` | Material de Widgets no idioma local do aparelho |
| `flutter_local_notifications` | Agenda e cancela uma notificação no dispositivo |
| `timezone` e `flutter_timezone` | Horário local na hora para agendar o alarme |

No Android também entra *core library desugaring* (`desugar_jdk_libs`) porque o plugin de notificação usa APIs mais novas do Java.

## Permissões (Android)

Permissões declaradas no `AndroidManifest.xml` que foram adicionadas:

- `POST_NOTIFICATIONS` — mostra o aviso (Android 13+ pede isso em tempo de execução, por isso foi restrito ao minSdk 29)
- `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` — permite disparar no horário marcado
- `RECEIVE_BOOT_COMPLETED` — reagenda os lembretes depois que o celular reinicia
- `WAKE_LOCK` — acorda o aparelho na hora do alarme, permite ligar a tela
- `VIBRATE` — vibração da notificação

Na primeira abertura (e de novo ao definir um lembrete) o app pede notificação. Sem aceitar, o lembrete poderá ser gravado na nota mas a notificação não chega.

## Como rodar

```
# 1. Clona do repositorio
git clone https://github.com/leandrozuliani/notas_lembrete.git
cd notas_lembrete

# 2. O flutter pub get vai baixar as dependências definidas no pubspec.yaml
flutter pub get

# 3. Verifica se há emulador ou aparelho externo conectado
flutter devices

# 4. Roda o aplicativo em modo debug, localmente.
flutter run

# 5. Para gerar o APK para instalacao direta no Android (usando adb)
flutter build apk --release
```

Instalar o APK gerado:

```
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## Testes Unitários

O projeto já contempla uma cobertura básica de testes unitário com a lib nativa flutter_tests, basta rodar:

```
flutter test
```


