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

## Instalar do zero no Mac

### Java 26

O projeto compila com o JDK 26. Baixe em [https://jdk.java.net/26/](https://jdk.java.net/26/), o pacote macOS/AArch64 se o Mac for Apple Silicon, ou x64 se for Intel. Abra o `.tar.gz` e coloque a pasta do JDK onde preferir, por exemplo `~/development/jdk-26`.

No Terminal:

Caso o Java não esteja instalado, utilize:
```
export JAVA_HOME="$HOME/development/jdk-26/Contents/Home"
export PATH="$JAVA_HOME/bin:$PATH"
java -version
```

### Flutter

O projeto atual foi desenvolvido no Flutter 3.50.3 localizado em [https://docs.flutter.dev/release/archive](https://docs.flutter.dev/release/archive) e extraia em `~/development/flutter`.

```
mkdir -p ~/development
cd ~/development
# extraia o zip baixado para ficar ~/development/flutter
export PATH="$HOME/development/flutter/bin:$PATH"
```
Para testar utilize `flutter --version`.

Para o Android, instale o Android Studio em [https://developer.android.com/studio](https://developer.android.com/studio),

```
flutter doctor
```

Aceite as licenças se o doctor pedir:

```
flutter doctor --android-licenses
```
Caso a versão do Java local seja diferente da versão do projeto, utilize: `flutter config --jdk-dir="$JAVA_HOME"`

### Projeto

```
git clone https://github.com/leandrozuliani/notas_lembrete.git
cd notas_lembrete
flutter pub get
```

## Rodar no emulador

Com o Android Studio instalado, crie um aparelho virtual no Device Manager. Depois:

```
flutter emulators
flutter emulators --launch <id_do_emulador>
flutter devices
flutter run
```

## Rodar no celular físico

Com o modo desenvolvedor já ativo no Android, abra as opções do desenvolvedor e ligue a Depuração USB. Conecte o cabo USB, aceite a pergunta de depuração no aparelho e confira se ele aparece:

```
flutter devices
flutter run -d <id_do_aparelho>
```

O `<id_do_aparelho>` é o código que o `flutter devices` mostra ao lado do nome do celular.

## Gerar o APK

```
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## Testes

Testes unitários:

```
flutter test
```

Testes de integração no aparelho ou no emulador conectado:

```
flutter test integration_test -d <id_do_aparelho>
```


